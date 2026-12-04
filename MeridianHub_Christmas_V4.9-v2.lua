----------------------------------------------------------------------------------------------------
-- 🎄 MERIDIAN HUB // CHRISTMAS WINTER EDITION (V4.9 - APEX OVERDRIVE) ❄️
-- Upgraded Architecture: Modular Subsystems, Error Boundary (try/catch), Logger, TTL Cache,
-- Input/Instance Validation, Async Scheduling, Performance Guards & New FOV Head-Lock Aimbot
----------------------------------------------------------------------------------------------------
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

----------------------------------------------------------------------------------------------------
-- [0] โมดูลแกนกลาง: LOGGER, ERROR BOUNDARY (TRY/CATCH), CACHE, VALIDATOR & ASYNC SCHEDULER
----------------------------------------------------------------------------------------------------
local MeridianModuleRegistry = {}
local function registerSubsystem(name, moduleTable)
    MeridianModuleRegistry[name] = moduleTable
    return moduleTable
end

-- ระบบบันทึก Log ภายในสคริปต์ (Ring Buffer ป้องกันหน่วยความจำบวม)
local MeridianLogger = registerSubsystem("Logger", {
    MaxEntries = 250,
    Logs = {},
    LevelRank = { DEBUG = 1, INFO = 2, WARN = 3, ERROR = 4 },
    MinLevel = "INFO"
})

function MeridianLogger:Record(level, tag, message)
    local lvl = tostring(level or "INFO")
    local rank = self.LevelRank[lvl] or 2
    local minRank = self.LevelRank[self.MinLevel] or 2
    if rank < minRank then return end

    local entry = {
        Timestamp = os.clock(),
        Level = lvl,
        Tag = tostring(tag or "Core"),
        Message = tostring(message or "")
    }
    table.insert(self.Logs, entry)
    if #self.Logs > self.MaxEntries then
        table.remove(self.Logs, 1)
    end
end

function MeridianLogger:Debug(tag, msg) self:Record("DEBUG", tag, msg) end
function MeridianLogger:Info(tag, msg) self:Record("INFO", tag, msg) end
function MeridianLogger:Warn(tag, msg) self:Record("WARN", tag, msg) end
function MeridianLogger:Error(tag, msg) self:Record("ERROR", tag, msg) end

function MeridianLogger:GetRecentSummary(limit)
    local maxShow = math.clamp(tonumber(limit) or 10, 1, #self.Logs > 0 and #self.Logs or 1)
    local out = {}
    local startIdx = math.max(1, #self.Logs - maxShow + 1)
    for i = startIdx, #self.Logs do
        local item = self.Logs[i]
        table.insert(out, string.format("[%.2f][%s][%s] %s", item.Timestamp, item.Level, item.Tag, item.Message))
    end
    return table.concat(out, "\n")
end

-- ระบบจัดการ Error แบบ Try / Catch พร้อมบันทึกบริบทข้อผิดพลาด
local MeridianErrorBoundary = registerSubsystem("ErrorBoundary", {
    ErrorCount = 0,
    LastError = nil
})

local function tryCatch(contextLabel, tryFn, catchFn)
    if type(tryFn) ~= "function" then
        MeridianLogger:Warn("TryCatch", "Invalid tryFn for context: " .. tostring(contextLabel))
        return false, nil
    end

    local ok, resultOrErr = xpcall(tryFn, function(err)
        local trace = debug.traceback(tostring(err), 2)
        MeridianErrorBoundary.ErrorCount = MeridianErrorBoundary.ErrorCount + 1
        MeridianErrorBoundary.LastError = {
            Context = tostring(contextLabel or "Unknown"),
            Error = tostring(err),
            Trace = trace,
            Time = os.clock()
        }
        MeridianLogger:Error(tostring(contextLabel or "TryCatch"), tostring(err))
        return trace
    end)

    if not ok then
        if type(catchFn) == "function" then
            pcall(catchFn, resultOrErr)
        end
        return false, resultOrErr
    end

    return true, resultOrErr
end

local function safeExec(contextLabel, fn)
    local ok, res = tryCatch(contextLabel, fn, nil)
    return ok and res or nil
end

-- ระบบตรวจสอบข้อมูลและสถานะ Instance (Data & State Validator)
local MeridianValidator = registerSubsystem("Validator", {})

function MeridianValidator:IsValidNumber(val, minBound, maxBound)
    local num = tonumber(val)
    if not num or num ~= num or num == math.huge or num == -math.huge then
        return false, nil
    end
    if minBound ~= nil and num < minBound then
        return false, nil
    end
    if maxBound ~= nil and num > maxBound then
        return false, nil
    end
    return true, num
end

function MeridianValidator:ClampNumber(val, minBound, maxBound, fallback)
    local ok, num = self:IsValidNumber(val, nil, nil)
    if not ok then
        return fallback
    end
    if minBound ~= nil and maxBound ~= nil then
        return math.clamp(num, minBound, maxBound)
    elseif minBound ~= nil and num < minBound then
        return minBound
    elseif maxBound ~= nil and num > maxBound then
        return maxBound
    end
    return num
end

function MeridianValidator:IsAliveCharacter(plr)
    if not plr or not plr:IsA("Player") then return false end
    local char = plr.Character
    if not char or not char.Parent then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hrp ~= nil and hum.Health > 0
end

function MeridianValidator:IsLiveInstance(inst)
    return typeof(inst) == "Instance" and inst.Parent ~= nil
end

-- ระบบ Cache แบบกำหนดอายุข้อมูล (TTL Cache Store) เพื่อลดการสแกนซ้ำ
local MeridianCacheStore = registerSubsystem("CacheStore", {
    Entries = {}
})

function MeridianCacheStore:Get(key)
    local entry = self.Entries[key]
    if not entry then return nil, false end
    if os.clock() > entry.ExpiresAt then
        self.Entries[key] = nil
        return nil, false
    end
    return entry.Value, true
end

function MeridianCacheStore:Set(key, value, ttlSeconds)
    local ttl = MeridianValidator:ClampNumber(ttlSeconds, 0.01, 60, 0.25)
    self.Entries[key] = {
        Value = value,
        ExpiresAt = os.clock() + ttl
    }
    return value
end

function MeridianCacheStore:Invalidate(key)
    if key then
        self.Entries[key] = nil
    else
        table.clear(self.Entries)
    end
end

-- ระบบจัดตารางงาน Async / Thread Guard ป้องกันการสร้างเธรดซ้อนเกินจำเป็น
local MeridianAsyncScheduler = registerSubsystem("AsyncScheduler", {
    ActiveLoops = {}
})

function MeridianAsyncScheduler:SpawnOnce(loopKey, intervalSec, fn)
    if self.ActiveLoops[loopKey] then
        return false
    end
    self.ActiveLoops[loopKey] = true
    local waitTime = MeridianValidator:ClampNumber(intervalSec, 0.01, 3600, 0.2)

    task.spawn(function()
        tryCatch("AsyncLoop:" .. tostring(loopKey), function()
            while self.ActiveLoops[loopKey] do
                fn()
                task.wait(waitTime)
            end
        end, function()
            self.ActiveLoops[loopKey] = false
        end)
    end)
    return true
end

function MeridianAsyncScheduler:Stop(loopKey)
    self.ActiveLoops[loopKey] = false
end

-- ระบบช่วยดูแลประสิทธิภาพ (Performance Guard) คอยจำกัดจำนวนการค้นหาใน Workspace ต่อรอบ
local MeridianPerformanceGuard = registerSubsystem("PerformanceGuard", {
    MaxWorkspaceScanPerTick = 1200,
    LastCoinScanCache = nil,
    LastCoinScanAt = 0
})

local function getTouchableGunParts(gunInstance)
    local parts = {}
    if not gunInstance or not gunInstance.Parent then
        return parts
    end

    if gunInstance:IsA("BasePart") then
        table.insert(parts, gunInstance)
        return parts
    end

    local handle = gunInstance:FindFirstChild("Handle", true)
    if handle and handle:IsA("BasePart") then
        table.insert(parts, handle)
    end

    for _, desc in ipairs(gunInstance:GetDescendants()) do
        if desc:IsA("BasePart") and desc ~= handle then
            table.insert(parts, desc)
        end
    end

    return parts
end

local function triggerTouchOnParts(root, parts)
    if not root or not root.Parent then
        return
    end
    for _, part in ipairs(parts) do
        if part and part.Parent and part:IsA("BasePart") then
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(root, part, 0)
                    task.wait(0.02)
                    firetouchinterest(root, part, 1)
                end)
            end
            for _, child in ipairs(part:GetDescendants()) do
                if child:IsA("ProximityPrompt") and fireproximityprompt then
                    pcall(function()
                        fireproximityprompt(child)
                    end)
                end
            end
        end
    end
end

function MeridianPerformanceGuard:FindFirstGunDrop()
    local cachedGun, hit = MeridianCacheStore:Get("GunDropPart")
    if hit and MeridianValidator:IsLiveInstance(cachedGun) and cachedGun.Parent then
        return cachedGun
    end

    local foundPart = nil
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v.Name == "GunDrop" then
            local parts = getTouchableGunParts(v)
            if #parts > 0 then
                foundPart = parts[1]
                break
            end
        end
    end

    if foundPart then
        MeridianCacheStore:Set("GunDropPart", foundPart, 0.15)
    end
    return foundPart
end

----------------------------------------------------------------------------------------------------
-- [1] ระบบเซฟการตั้งค่าอัตโนมัติ (Config Manager)
----------------------------------------------------------------------------------------------------
local CONFIG_FILE = "MeridianHub_MM2_Config_V4.9.json"
local HubConfig = {
    WalkSpeed = 16,
    JumpPower = 50,
    FOVRadius = 150,
    FlySpeed = 16,
    FlyMode = "ปกติ",
    GunGrabMode = "วาปปืนเข้าตัว",
    HitboxSize = 12
}

-- โหลดไฟล์ Config เดิมหากมีอยู่และผ่านการตรวจสอบความถูกต้องของโครงสร้าง
tryCatch("ConfigLoad", function()
    if readfile and isfile and isfile(CONFIG_FILE) then
        local rawText = readfile(CONFIG_FILE)
        if type(rawText) == "string" and #rawText > 0 then
            local data = HttpService:JSONDecode(rawText)
            if type(data) == "table" then
                for k, v in pairs(data) do
                    if HubConfig[k] ~= nil then
                        if type(HubConfig[k]) == "number" then
                            local okNum, validNum = MeridianValidator:IsValidNumber(v, -10000, 10000)
                            if okNum then
                                HubConfig[k] = validNum
                            end
                        elseif type(HubConfig[k]) == "string" and type(v) == "string" then
                            HubConfig[k] = v
                        else
                            HubConfig[k] = v
                        end
                    end
                end
                MeridianLogger:Info("Config", "Loaded saved configuration from " .. CONFIG_FILE)
            end
        end
    end
end, function(err)
    MeridianLogger:Warn("ConfigLoad", "Fallback to default config: " .. tostring(err))
end)

-- บันทึกค่า Config ลงไฟล์อย่างปลอดภัย
local function saveConfig()
    tryCatch("ConfigSave", function()
        if writefile then
            local encoded = HttpService:JSONEncode(HubConfig)
            writefile(CONFIG_FILE, encoded)
            MeridianLogger:Info("Config", "Saved configuration successfully")
        else
            MeridianLogger:Warn("Config", "writefile API not available in current executor")
        end
    end, function(err)
        MeridianLogger:Error("ConfigSave", tostring(err))
    end)
end

-- ป้องกันซ้ำและเคลียร์ของเดิมทิ้งแบบปลอดภัย 100%
safeExec("CleanupExistingGuis", function()
    local legacyNames = {
        "MeridianApexStructuralContainer",
        "MM2FloatButtonsGui",
        "MeridianLoadingGui",
        "MeridianLangGui",
        "MeridianTracersGui",
        "MeridianToggleHubGui",
        "MeridianNewShootFovGui",
        "MeridianToastGui"
    }
    for _, guiName in ipairs(legacyNames) do
        local existing = CoreGui:FindFirstChild(guiName)
        if existing then
            existing:Destroy()
            MeridianLogger:Debug("Cleanup", "Destroyed existing GUI: " .. guiName)
        end
    end
end)

----------------------------------------------------------------------------------------------------
-- [2] รากฐาน GUI & ระบบหน้าต่าง
----------------------------------------------------------------------------------------------------
local function attachGuiParentSafe(guiInstance)
    pcall(function() guiInstance.Parent = CoreGui end)
    if not guiInstance.Parent then
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
        guiInstance.Parent = pg
    end
end

local vpNow = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)

local RootContainerNode = Instance.new("ScreenGui")
RootContainerNode.Name = "MeridianApexStructuralContainer"
RootContainerNode.IgnoreGuiInset = true
RootContainerNode.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
RootContainerNode.Enabled = true
attachGuiParentSafe(RootContainerNode)

local ToastGui = Instance.new("ScreenGui")
ToastGui.Name = "MeridianToastGui"
ToastGui.IgnoreGuiInset = true
ToastGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ToastGui.DisplayOrder = 200
ToastGui.Enabled = true
attachGuiParentSafe(ToastGui)

local FloatGui = Instance.new("ScreenGui")
FloatGui.Name = "MM2FloatButtonsGui"
FloatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
FloatGui.Enabled = true
attachGuiParentSafe(FloatGui)

local TracersGui = Instance.new("ScreenGui")
TracersGui.Name = "MeridianTracersGui"
TracersGui.IgnoreGuiInset = true
TracersGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
TracersGui.Enabled = true
attachGuiParentSafe(TracersGui)

local NewShootFovGui = Instance.new("ScreenGui")
NewShootFovGui.Name = "MeridianNewShootFovGui"
NewShootFovGui.IgnoreGuiInset = true
NewShootFovGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
NewShootFovGui.Enabled = true
attachGuiParentSafe(NewShootFovGui)

----------------------------------------------------------------------------------------------------
-- [3] ระบบ Toast แจ้งเตือนสไตล์คริสต์มาส (แสดงผล 1 วินาทีเป๊ะๆ ตามสั่ง)
----------------------------------------------------------------------------------------------------
local ToastNotificationHub = Instance.new("Frame")
ToastNotificationHub.Name = "ToastHub"
ToastNotificationHub.Parent = ToastGui
ToastNotificationHub.BackgroundTransparency = 1
ToastNotificationHub.Position = UDim2.new(1, -310, 0, 20)
ToastNotificationHub.Size = UDim2.new(0, 290, 0, 300)
ToastNotificationHub.ZIndex = 50

local toastLayout = Instance.new("UIListLayout")
toastLayout.Parent = ToastNotificationHub
toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
toastLayout.Padding = UDim.new(0, 6)
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Top

local function resolveToastAccentColor(notificationType)
    local accentColor = Color3.fromRGB(255, 140, 0)
    if notificationType == "SUCCESS" then
        accentColor = Color3.fromRGB(255, 140, 0)
    elseif notificationType == "WARNING" then
        accentColor = Color3.fromRGB(168, 85, 247)
    elseif notificationType == "ERROR" then
        accentColor = Color3.fromRGB(239, 68, 68)
    end
    return accentColor
end

local function triggerChristmasToast(messageTitle, messageBody, notificationType)
    MeridianLogger:Debug("Toast", tostring(messageTitle) .. " - " .. tostring(messageBody))
    task.spawn(function()
        tryCatch("ChristmasToast", function()
            local accentColor = resolveToastAccentColor(notificationType)

            local toastCard = Instance.new("Frame")
            toastCard.Parent = ToastNotificationHub
            toastCard.BackgroundColor3 = Color3.fromRGB(12, 8, 18)
            toastCard.Size = UDim2.new(1, 0, 0, 48)
            toastCard.Position = UDim2.new(1, 50, 0, 0)
            toastCard.ZIndex = 51
            Instance.new("UICorner", toastCard).CornerRadius = UDim.new(0, 8)

            local toastStroke = Instance.new("UIStroke")
            toastStroke.Color = accentColor
            toastStroke.Thickness = 1.5
            toastStroke.Transparency = 0.2
            toastStroke.Parent = toastCard

            local titleLabel = Instance.new("TextLabel")
            titleLabel.Parent = toastCard
            titleLabel.BackgroundTransparency = 1
            titleLabel.Position = UDim2.new(0, 10, 0, 6)
            titleLabel.Size = UDim2.new(1, -15, 0, 16)
            titleLabel.Font = Enum.Font.Code
            titleLabel.Text = "🎄 " .. tostring(messageTitle or "Notification")
            titleLabel.TextColor3 = accentColor
            titleLabel.TextSize = 10
            titleLabel.TextXAlignment = Enum.TextXAlignment.Left
            titleLabel.ZIndex = 52

            local bodyLabel = Instance.new("TextLabel")
            bodyLabel.Parent = toastCard
            bodyLabel.BackgroundTransparency = 1
            bodyLabel.Position = UDim2.new(0, 10, 0, 22)
            bodyLabel.Size = UDim2.new(1, -15, 0, 18)
            bodyLabel.Font = Enum.Font.Code
            bodyLabel.Text = tostring(messageBody or "")
            bodyLabel.TextColor3 = Color3.fromRGB(216, 180, 254)
            bodyLabel.TextSize = 9
            bodyLabel.TextXAlignment = Enum.TextXAlignment.Left
            bodyLabel.ZIndex = 52

            TweenService:Create(toastCard, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, 0)}):Play()
            task.wait(1.0) -- แสดงผล 1 วินาทีถ้วน
            TweenService:Create(toastCard, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, 50, 0, 0), BackgroundTransparency = 1}):Play()
            task.wait(0.2)
            if MeridianValidator:IsLiveInstance(toastCard) then
                toastCard:Destroy()
            end
        end)
    end)
end

----------------------------------------------------------------------------------------------------
local SakuraTheme = {
	bg = Color3.fromRGB(22, 16, 38),
	panel = Color3.fromRGB(34, 25, 58),
	panel2 = Color3.fromRGB(48, 35, 82),
	pink = Color3.fromRGB(220, 38, 38),
	purple = Color3.fromRGB(22, 163, 74),
	cyan = Color3.fromRGB(186, 230, 253),
	text = Color3.fromRGB(245, 238, 255),
	sub = Color3.fromRGB(176, 163, 210),
	green = Color3.fromRGB(110, 255, 170),
	red = Color3.fromRGB(255, 90, 120),
	off = Color3.fromRGB(70, 60, 100),
	orange = Color3.fromRGB(255, 140, 0),
}

local function sakuraTw(obj, dur, props, style, dir)
	if not obj or not obj.Parent then return end
	local tween = TweenService:Create(
		obj,
		TweenInfo.new(dur or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
end

local function sakuraMake(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

local function sakuraCorner(parent, radius)
	return sakuraMake("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function sakuraStroke(parent, color, thickness, transparency)
	return sakuraMake("UIStroke", {
		Color = color or SakuraTheme.purple,
		Thickness = thickness or 1,
		Transparency = transparency or 0.4,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function sakuraGradient(parent, c0, c1, rot)
	return sakuraMake("UIGradient", {
		Color = ColorSequence.new(c0 or SakuraTheme.pink, c1 or SakuraTheme.cyan),
		Rotation = rot or 0,
	}, parent)
end

local function sakuraRipple(btn, x, y)
	if not btn or not btn.AbsolutePosition then return end
	local absPos = btn.AbsolutePosition
	local px = (typeof(x) == "number") and (x - absPos.X) or (btn.AbsoluteSize.X * 0.5)
	local py = (typeof(y) == "number") and (y - absPos.Y) or (btn.AbsoluteSize.Y * 0.5)
	local rip = sakuraMake("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(px, py),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.7,
		ZIndex = (btn.ZIndex or 6) + 1,
	}, btn)
	sakuraCorner(rip, 999)
	local maxSide = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.3
	sakuraTw(rip, 0.45, { Size = UDim2.fromOffset(maxSide, maxSide), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
	task.delay(0.5, function()
		if rip and rip.Parent then rip:Destroy() end
	end)
end

----------------------------------------------------------------------------------------------------
-- [4] หน้าจอโหลดสคริปต์ 10-LAYER SAKURA CINEMATIC ENGINE (5 วินาที)
----------------------------------------------------------------------------------------------------
local LoadingGui = sakuraMake("ScreenGui", {
	Name = "MeridianLoadingGui",
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 150,
}, nil)
attachGuiParentSafe(LoadingGui)

local LoadBackdrop = sakuraMake("Frame", {
	Name = "SakuraNightBackdrop",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(16, 9, 28),
	BorderSizePixel = 0,
	ZIndex = 100,
}, LoadingGui)

sakuraMake("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 16, 56)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(20, 11, 35)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 7, 22)),
	}),
	Rotation = 135,
}, LoadBackdrop)

-- ระบบสร้าง 10-Layer Sakura Motion Stage (ใช้ซ้ำได้ทั้งหน้าโหลดและหน้าต่างหลัก)
local function buildSakuraTenLayerStage(parentContainer, baseZIndex, isCompact)
	local zBase = baseZIndex or 10
	local stage = sakuraMake("Frame", {
		Name = "SakuraTenLayerStage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = zBase,
	}, parentContainer)

	-- Layer 1: ท้องฟ้ายามค่ำคืนและแถบแสงออโรร่าซากุระเคลื่อนไหว
	local layer1Aurora = sakuraMake("Frame", {
		Name = "Layer1_AuroraSky",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromScale(1.35, 1.35),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = zBase + 1,
	}, stage)
	local l1Grad = sakuraMake("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 115, 198)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(145, 86, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(82, 226, 255)),
		}),
		Rotation = 25,
	}, layer1Aurora)

	-- Layer 2: ดวงจันทร์ซากุระเรืองแสงและวงแหวนรัศมี (Moon & Halo)
	local moonSize = isCompact and 82 or 136
	local layer2MoonHalo = sakuraMake("Frame", {
		Name = "Layer2_MoonHalo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.76, 0, 0.24, 0),
		Size = UDim2.fromOffset(moonSize * 1.55, moonSize * 1.55),
		BackgroundColor3 = Color3.fromRGB(255, 165, 222),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = zBase + 2,
	}, stage)
	sakuraCorner(layer2MoonHalo, 999)

	local layer2Moon = sakuraMake("Frame", {
		Name = "Layer2_SakuraMoon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(moonSize, moonSize),
		BackgroundColor3 = Color3.fromRGB(255, 232, 246),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = zBase + 3,
	}, layer2MoonHalo)
	sakuraCorner(layer2Moon, 999)
	local moonGlow = sakuraStroke(layer2Moon, Color3.fromRGB(255, 120, 205), 2.5, 0.25)

	-- Layer 3: กลุ่มดาวและละอองแสงระยิบระยับ (Twinkling Starlight)
	local layer3Stars = sakuraMake("Frame", {
		Name = "Layer3_Starlight",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zBase + 3,
	}, stage)
	local starList = {}
	local starCount = isCompact and 14 or 26
	for i = 1, starCount do
		local sSize = math.random(2, 5)
		local star = sakuraMake("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(math.random(), 0, math.random() * 0.72, 0),
			Size = UDim2.fromOffset(sSize, sSize),
			BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(140, 242, 255) or Color3.fromRGB(255, 215, 240),
			BackgroundTransparency = math.random(2, 7) / 10,
			Rotation = 45,
			BorderSizePixel = 0,
			ZIndex = zBase + 3,
		}, layer3Stars)
		sakuraCorner(star, 999)
		table.insert(starList, {
			obj = star,
			phase = math.random() * math.pi * 2,
			speed = 1.4 + math.random() * 2.2,
			baseTr = star.BackgroundTransparency,
		})
	end

	-- Layer 4: เนินเขาและทิวเขาซิลูเอตระยะไกล (Distant Mountain Silhouette)
	local layer4Mountain = sakuraMake("Frame", {
		Name = "Layer4_DistantMountain",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(-0.05, 0, 1.04, 0),
		Size = UDim2.new(1.1, 0, isCompact and 0.34 or 0.30, 0),
		BackgroundColor3 = Color3.fromRGB(26, 14, 42),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = zBase + 4,
	}, stage)
	sakuraCorner(layer4Mountain, isCompact and 48 or 90)
	sakuraStroke(layer4Mountain, Color3.fromRGB(168, 92, 255), 1, 0.65)

	-- Layer 5: หมอกซากุระลอยพริ้วกลางฉาก (Drifting Sakura Mist)
	local layer5Mist = sakuraMake("Frame", {
		Name = "Layer5_SakuraMist",
		Position = UDim2.new(-0.2, 0, 0.52, 0),
		Size = UDim2.new(1.4, 0, 0.34, 0),
		BackgroundColor3 = Color3.fromRGB(255, 130, 208),
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ZIndex = zBase + 5,
	}, stage)
	sakuraCorner(layer5Mist, 999)

	-- Layer 6: ลำต้นซากุระและกิ่งก้านโค้งพริ้ว (Sakura Tree Trunk & Branches)
	local layer6Tree = sakuraMake("Frame", {
		Name = "Layer6_SakuraTree",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = zBase + 6,
	}, stage)

	local trunkW = isCompact and 18 or 28
	local trunkH = isCompact and 155 or 245
	local trunk = sakuraMake("Frame", {
		Name = "MainTrunk",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.05, 0, 1.02, 0),
		Size = UDim2.fromOffset(trunkW, trunkH),
		BackgroundColor3 = Color3.fromRGB(43, 21, 39),
		Rotation = -11,
		BorderSizePixel = 0,
		ZIndex = zBase + 6,
	}, layer6Tree)
	sakuraCorner(trunk, 10)
	sakuraStroke(trunk, Color3.fromRGB(115, 52, 98), 1, 0.5)

	local branchSpecs = {
		{ pos = UDim2.new(0.08, 0, isCompact and 0.66 or 0.62, 0), sz = UDim2.fromOffset(isCompact and 76 or 128, isCompact and 9 or 13), rot = -24 },
		{ pos = UDim2.new(0.11, 0, isCompact and 0.54 or 0.48, 0), sz = UDim2.fromOffset(isCompact and 62 or 104, isCompact and 7 or 10), rot = -36 },
		{ pos = UDim2.new(0.14, 0, isCompact and 0.74 or 0.72, 0), sz = UDim2.fromOffset(isCompact and 54 or 88, isCompact and 6 or 9), rot = -12 },
	}
	local branches = {}
	for _, b in ipairs(branchSpecs) do
		local br = sakuraMake("Frame", {
			Position = b.pos,
			Size = b.sz,
			BackgroundColor3 = Color3.fromRGB(52, 25, 47),
			Rotation = b.rot,
			BorderSizePixel = 0,
			ZIndex = zBase + 6,
		}, layer6Tree)
		sakuraCorner(br, 6)
		table.insert(branches, { obj = br, baseRot = b.rot })
	end

	-- Layer 7: พุ่มดอกซากุระบานสะพรั่งบนกิ่งก้าน (Blooming Sakura Canopy Clusters)
	local layer7Canopy = sakuraMake("Frame", {
		Name = "Layer7_SakuraCanopy",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = zBase + 7,
	}, stage)

	local canopyClusters = {}
	local clusterPalette = {
		Color3.fromRGB(255, 128, 206),
		Color3.fromRGB(255, 168, 222),
		Color3.fromRGB(244, 104, 188),
		Color3.fromRGB(255, 202, 234),
	}
	local clusterCoords = {
		{ 0.04, 0.56, isCompact and 44 or 74 },
		{ 0.11, 0.46, isCompact and 52 or 88 },
		{ 0.18, 0.52, isCompact and 40 or 68 },
		{ 0.22, 0.39, isCompact and 46 or 78 },
		{ 0.08, 0.38, isCompact and 38 or 64 },
		{ 0.17, 0.65, isCompact and 34 or 56 },
	}
	for idx, c in ipairs(clusterCoords) do
		local cl = sakuraMake("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(c[1], 0, c[2], 0),
			Size = UDim2.fromOffset(c[3], c[3] * 0.72),
			BackgroundColor3 = clusterPalette[((idx - 1) % #clusterPalette) + 1],
			BackgroundTransparency = 0.18,
			Rotation = math.random(-18, 18),
			BorderSizePixel = 0,
			ZIndex = zBase + 7,
		}, layer7Canopy)
		sakuraCorner(cl, 999)
		sakuraStroke(cl, Color3.fromRGB(255, 220, 242), 1, 0.55)
		table.insert(canopyClusters, {
			obj = cl,
			basePos = cl.Position,
			phase = idx * 0.85,
		})
	end

	-- Layer 8: กลีบดอกซากุระร่วงหล่นพริ้วตามสายลม (Falling Sakura Petals)
	local layer8Petals = sakuraMake("Frame", {
		Name = "Layer8_FallingPetals",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zBase + 8,
	}, stage)

	local petalItems = {}
	local petalCount = isCompact and 14 or 28
	for i = 1, petalCount do
		local pW = math.random(isCompact and 6 or 8, isCompact and 10 or 14)
		local pH = math.max(4, math.floor(pW * 0.65))
		local pFrame = sakuraMake("Frame", {
			Position = UDim2.new(math.random(), 0, math.random(), 0),
			Size = UDim2.fromOffset(pW, pH),
			BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 214, 238) or Color3.fromRGB(255, 134, 208),
			BackgroundTransparency = math.random(10, 40) / 100,
			Rotation = math.random(0, 360),
			BorderSizePixel = 0,
			ZIndex = zBase + 8,
		}, layer8Petals)
		sakuraCorner(pFrame, 6)
		table.insert(petalItems, {
			obj = pFrame,
			x = math.random(),
			y = math.random(),
			fallSpeed = 0.08 + math.random() * 0.11,
			driftAmp = 0.03 + math.random() * 0.05,
			spinSpeed = (math.random() < 0.5 and -1 or 1) * (55 + math.random() * 95),
			phase = math.random() * math.pi * 2,
		})
	end

	-- Layer 9: แสงโคมไฟซากุระและประกายออร่าลอยขึ้น (Floating Lanterns & Rising Sparks)
	local layer9Sparks = sakuraMake("Frame", {
		Name = "Layer9_LanternSparks",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zBase + 9,
	}, stage)

	local sparkItems = {}
	local sparkCount = isCompact and 8 or 16
	for i = 1, sparkCount do
		local spSize = math.random(isCompact and 5 or 7, isCompact and 9 or 13)
		local sp = sakuraMake("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(math.random(), 0, math.random(), 0),
			Size = UDim2.fromOffset(spSize, spSize),
			BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(255, 196, 120) or Color3.fromRGB(255, 120, 206),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = zBase + 9,
		}, layer9Sparks)
		sakuraCorner(sp, 999)
		table.insert(sparkItems, {
			obj = sp,
			x = math.random(),
			y = math.random(),
			riseSpeed = 0.05 + math.random() * 0.08,
			phase = math.random() * math.pi * 2,
		})
	end

	-- Layer 10: ม่านแสงขอบจอและวิกเน็ตซากุระระดับบนสุด (Top Vignette & Rim Light)
	local layer10Vignette = sakuraMake("Frame", {
		Name = "Layer10_TopVignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		ZIndex = zBase + 10,
	}, stage)
	sakuraMake("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(0.5, 0.92),
			NumberSequenceKeypoint.new(1, 0.2),
		}),
		Rotation = 90,
	}, layer10Vignette)

	local active = true
	local conn = RunService.RenderStepped:Connect(function(dt)
		if not active or not stage or not stage.Parent then return end
		local t = os.clock()

		-- อัปเดต Layer 1 ออโรร่า
		l1Grad.Rotation = (t * 14) % 360
		l1Grad.Offset = Vector2.new(math.sin(t * 0.7) * 0.25, math.cos(t * 0.5) * 0.15)

		-- อัปเดต Layer 2 ดวงจันทร์เต้นชีพจรเบาๆ
		local pulse = 1 + math.sin(t * 1.8) * 0.04
		layer2MoonHalo.Size = UDim2.fromOffset(moonSize * 1.55 * pulse, moonSize * 1.55 * pulse)
		moonGlow.Transparency = 0.2 + (math.sin(t * 2.2) + 1) * 0.15

		-- อัปเดต Layer 3 ดวงดาวระยิบระยับ
		for _, st in ipairs(starList) do
			local wave = (math.sin(t * st.speed + st.phase) + 1) * 0.5
			st.obj.BackgroundTransparency = math.clamp(st.baseTr - wave * 0.35 + (1 - wave) * 0.2, 0.05, 0.95)
		end

		-- อัปเดต Layer 5 หมอกซากุระพริ้ว
		layer5Mist.Position = UDim2.new(-0.18 + math.sin(t * 0.45) * 0.06, 0, 0.52 + math.cos(t * 0.7) * 0.02, 0)

		-- อัปเดต Layer 6 กิ่งซากุระแกว่งตามลม
		for idx, br in ipairs(branches) do
			br.obj.Rotation = br.baseRot + math.sin(t * 1.5 + idx) * 2.4
		end

		-- อัปเดต Layer 7 พุ่มดอกซากุระไหวเบาๆ
		for _, cl in ipairs(canopyClusters) do
			local dx = math.sin(t * 1.3 + cl.phase) * 0.008
			local dy = math.cos(t * 1.7 + cl.phase) * 0.006
			cl.obj.Position = UDim2.new(cl.basePos.X.Scale + dx, 0, cl.basePos.Y.Scale + dy, 0)
		end

		-- อัปเดต Layer 8 กลีบซากุระร่วง
		for _, pt in ipairs(petalItems) do
			pt.y = pt.y + pt.fallSpeed * dt
			if pt.y > 1.08 then
				pt.y = -0.08
				pt.x = math.random()
			end
			local swayX = math.sin(t * 2.1 + pt.phase) * pt.driftAmp
			pt.obj.Position = UDim2.new(math.clamp(pt.x + swayX, -0.05, 1.05), 0, pt.y, 0)
			pt.obj.Rotation = (pt.obj.Rotation + pt.spinSpeed * dt) % 360
		end

		-- อัปเดต Layer 9 แสงโคมและประกายลอยขึ้น
		for _, sp in ipairs(sparkItems) do
			sp.y = sp.y - sp.riseSpeed * dt
			if sp.y < -0.08 then
				sp.y = 1.08
				sp.x = math.random()
			end
			local drift = math.cos(t * 1.6 + sp.phase) * 0.025
			sp.obj.Position = UDim2.new(math.clamp(sp.x + drift, 0.02, 0.98), 0, sp.y, 0)
		end
	end)

	return {
		Stage = stage,
		Destroy = function()
			active = false
			if conn then conn:Disconnect() end
			if stage and stage.Parent then stage:Destroy() end
		end
	}
end

local loadingStage = buildSakuraTenLayerStage(LoadBackdrop, 101, false)

local LoadCard = sakuraMake("Frame", {
	Name = "SakuraLoadingCard",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(math.min(430, (vpNow and vpNow.X or 1280) - 32), 232),
	BackgroundColor3 = Color3.fromRGB(26, 15, 44),
	BackgroundTransparency = 0.14,
	ZIndex = 115,
}, LoadBackdrop)
sakuraCorner(LoadCard, 18)
local loadCardStroke = sakuraStroke(LoadCard, Color3.new(1, 1, 1), 2, 0.1)
sakuraGradient(loadCardStroke, SakuraTheme.pink, SakuraTheme.cyan, 45)

local LoadTitle = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 20),
	Size = UDim2.new(1, -44, 0, 28),
	Font = Enum.Font.GothamBlack,
	Text = "🎄 MERIDIAN HUB // CHRISTMAS WINTER ✿",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 116,
}, LoadCard)
sakuraGradient(LoadTitle, SakuraTheme.pink, SakuraTheme.cyan, 0)

local LoadSub = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 50),
	Size = UDim2.new(1, -44, 0, 34),
	Font = Enum.Font.Gotham,
	Text = "กำลังปลุกฉากคริสต์มาส 10 เลเยอร์และระบบทั้งหมดของ V4.9...",
	TextColor3 = SakuraTheme.sub,
	TextSize = 11,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 116,
}, LoadCard)

local LayerStatusBadge = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 90),
	Size = UDim2.new(1, -44, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "✦ Layers 1-10: Aurora • Moon • Stars • Mountain • Mist • Tree • Bloom • Petals • Sparks • Rim",
	TextColor3 = SakuraTheme.cyan,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 116,
}, LoadCard)

local BarBg = sakuraMake("Frame", {
	BackgroundColor3 = Color3.fromRGB(14, 8, 25),
	Position = UDim2.new(0, 22, 0, 122),
	Size = UDim2.new(1, -44, 0, 26),
	ZIndex = 116,
}, LoadCard)
sakuraCorner(BarBg, 10)
sakuraStroke(BarBg, SakuraTheme.purple, 1.2, 0.35)

local BarFill = sakuraMake("Frame", {
	BackgroundColor3 = Color3.new(1, 1, 1),
	Size = UDim2.new(0, 0, 1, 0),
	ZIndex = 117,
}, BarBg)
sakuraCorner(BarFill, 10)
sakuraGradient(BarFill, SakuraTheme.pink, SakuraTheme.cyan, 0)

local PercentText = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = Enum.Font.GothamBold,
	Text = "0%",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 12,
	ZIndex = 118,
}, BarBg)

local LoadFooter = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 162),
	Size = UDim2.new(1, -44, 0, 44),
	Font = Enum.Font.Gotham,
	Text = "✿ 10-Layer Procedural Sakura Engine • Zero Video Dependency\nเตรียมพร้อมเข้าสู่ระบบเลือกภาษาและแดชบอร์ดหลัก",
	TextColor3 = SakuraTheme.sub,
	TextSize = 10,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 116,
}, LoadCard)

task.spawn(function()
	tryCatch("LoadingProgressBar10Layer", function()
		local duration = 5.0
		local startTime = tick()
		while true do
			local elapsed = tick() - startTime
			local progress = math.clamp(elapsed / duration, 0, 1)
			local percentage = math.floor(progress * 100)
			BarFill.Size = UDim2.new(progress, 0, 1, 0)
			PercentText.Text = percentage .. "%"
			if percentage < 25 then
				LoadSub.Text = "✿ Layer 1–3: กำลังจัดฉากท้องฟ้าซากุระ ดวงจันทร์ และหมู่ดาว..."
			elseif percentage < 55 then
				LoadSub.Text = "✿ Layer 4–7: กำลังวาดทิวเขา หมอก ลำต้นซากุระ และพุ่มดอกบาน..."
			elseif percentage < 85 then
				LoadSub.Text = "✿ Layer 8–10: กำลังปล่อยกลีบซากุระร่วง แสงโคม และม่านแสงขอบจอ..."
			else
				LoadSub.Text = "✿ สมบูรณ์ 100% — กำลังเปิดหน้าเลือกภาษา..."
			end
			if progress >= 1 then break end
			task.wait(0.03)
		end
		if loadingStage and loadingStage.Destroy then
			loadingStage.Destroy()
		end
		if MeridianValidator:IsLiveInstance(LoadingGui) then
			LoadingGui:Destroy()
		end
	end)
end)
task.wait(5.1)

----------------------------------------------------------------------------------------------------
-- [5] ระบบเลือกภาษา (SAKURA 10-LAYER LANGUAGE SELECTOR)
----------------------------------------------------------------------------------------------------
local selectedLanguage = "TH"
local LangGui = sakuraMake("ScreenGui", {
	Name = "MeridianLangGui",
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 140,
}, nil)
attachGuiParentSafe(LangGui)

local LangFrame = sakuraMake("Frame", {
	BackgroundColor3 = Color3.fromRGB(16, 9, 28),
	Size = UDim2.fromScale(1, 1),
	BorderSizePixel = 0,
	ZIndex = 100,
}, LangGui)
sakuraMake("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 16, 56)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 8, 24)),
	}),
	Rotation = 120,
}, LangFrame)

local langStage = buildSakuraTenLayerStage(LangFrame, 101, false)

local LangCard = sakuraMake("Frame", {
	BackgroundColor3 = Color3.fromRGB(26, 15, 44),
	BackgroundTransparency = 0.14,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(math.min(410, (vpNow and vpNow.X or 1280) - 32), 246),
	ZIndex = 115,
}, LangFrame)
sakuraCorner(LangCard, 18)
local langStroke = sakuraStroke(LangCard, Color3.new(1, 1, 1), 2, 0.1)
sakuraGradient(langStroke, SakuraTheme.pink, SakuraTheme.cyan, 45)

local LangTitle = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 20),
	Size = UDim2.new(1, -44, 0, 26),
	Font = Enum.Font.GothamBlack,
	Text = "✿ SELECT LANGUAGE // เลือกภาษา ✿",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 116,
}, LangCard)
sakuraGradient(LangTitle, SakuraTheme.pink, SakuraTheme.cyan, 0)

sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 48),
	Size = UDim2.new(1, -44, 0, 20),
	Font = Enum.Font.Gotham,
	Text = "เลือกภาษาสำหรับ Meridian Hub ธีมคริสต์มาส 10 เลเยอร์:",
	TextColor3 = SakuraTheme.sub,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 116,
}, LangCard)

local ThaiBtn = sakuraMake("TextButton", {
	BackgroundColor3 = SakuraTheme.panel2,
	BackgroundTransparency = 0.15,
	Position = UDim2.new(0, 22, 0, 86),
	Size = UDim2.new(1, -44, 0, 50),
	Font = Enum.Font.GothamBold,
Text = "✿ ภาษาไทย (Thai)",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 13,
	AutoButtonColor = false,
	ClipsDescendants = true,
	ZIndex = 116,
}, LangCard)
sakuraCorner(ThaiBtn, 12)
sakuraStroke(ThaiBtn, SakuraTheme.pink, 1.5, 0.25)

local EngBtn = sakuraMake("TextButton", {
	BackgroundColor3 = SakuraTheme.panel2,
	BackgroundTransparency = 0.15,
	Position = UDim2.new(0, 22, 0, 152),
	Size = UDim2.new(1, -44, 0, 50),
	Font = Enum.Font.GothamBold,
	Text = "✿ English (English)",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 13,
	AutoButtonColor = false,
	ClipsDescendants = true,
	ZIndex = 116,
}, LangCard)
sakuraCorner(EngBtn, 12)
sakuraStroke(EngBtn, SakuraTheme.cyan, 1.5, 0.25)

local langChosen = false
local function finishLangChoice(langCode, x, y)
	if langChosen then return end
	selectedLanguage = langCode
	sakuraRipple(langCode == "TH" and ThaiBtn or EngBtn, x, y)
	langChosen = true
	task.delay(0.12, function()
		if langStage and langStage.Destroy then
			langStage.Destroy()
		end
		if LangGui and LangGui.Parent then
			LangGui:Destroy()
		end
	end)
	MeridianLogger:Info("Language", "Selected " .. tostring(langCode))
end

ThaiBtn.MouseButton1Click:Connect(function(x, y) finishLangChoice("TH", x, y) end)
EngBtn.MouseButton1Click:Connect(function(x, y) finishLangChoice("EN", x, y) end)

repeat task.wait() until langChosen

RootContainerNode.Enabled = true
FloatGui.Enabled = true
TracersGui.Enabled = true
NewShootFovGui.Enabled = true

----------------------------------------------------------------------------------------------------
-- [6] พจนานุกรม 2 ภาษา (ครบถ้วนทุกหมวดหมู่)
----------------------------------------------------------------------------------------------------
local L = {
    TH = {
        hubTitle = "🎄 MERIDIAN HUB // V4.9 XMAS ❄️",
        hideUI = "✕ ซ่อน UI",
        showUI = "คืนชีพ UI",
        showUIToast = "เปิดหน้าต่างสำเร็จ",
        hideUIToast = "ย่อหน้าต่างเรียบร้อย",
        tabMain = "เมนูหลัก",
        tabESP = "มองผู้เล่น",
        tabGun = "นายอำเภอ",
        tabMurder = "ฆาตรกร",
        tabTeleport = "วาร์ป",
        tabFarm = "ฟาร์มของขวัญ",
        tabUpdate = "บันทึกอัพเดท",
        tabConfig = "ตั้งค่า",
        tabGuide = "วิธีใช้งาน",
        -- เมนูหลัก
        mMoveHead = ">> ⚡ ระบบปรับแต่งการเคลื่อนไหว",
        mWalk = "วิ่งเร็วพิเศษ",
        mJump = "กระโดดสูงพิเศษ",
        mInfJump = "กระโดดไม่จำกัด (Inf Jump)",
        mDashHead = ">> 🚀 ระบบพุ่งตัวโมเมนตัม",
        mDashToggle = "ปุ่มลอยพุ่งตัวด่วน",
        mDashPower = "ความแรงการพุ่ง",
        mUtilHead = ">> 🛡️ ระบบป้องกัน & ซัพพอร์ต",
        mWalkThrough = "เดินทะลุผู้เล่นอื่น",
        mAntiFling = "กันโปรดีด (Anti-Fling)",
        mFullbright = "เปิดแสงสว่างสูงสุด",
        mNoclip = "ทะลุกำแพงทั่วแมพ (Noclip)",
        mFpsBoost = "เพิ่มความลื่น (FPS Boost)",
        -- ESP
        espHead = ">> 👁️ ระบบ ESP ตาทิพย์ขั้นสูง",
        espInnocent = "มองผู้เล่นทั่วไป (Innocent)",
        espMurder = "มองฆาตรกร (Murderer)",
        espSheriff = "มองนายอำเภอ (Sheriff/Gun)",
        espGunDrop = "มองปืนตกบนพื้น (GunDrop ESP)",
        espTracer = "เส้นลากเป้า ESP (Tracer)",
        espBox = "กล่องครอบตัว ESP (Box)",
        -- นายอำเภอ
        gunHead = ">> 🔮 ระบบนายอำเภอ & เลือกโหมดเก็บปืน",
        gunGrabMode = "โหมดเก็บปืนอัตโนมัติ",
        gunGrabBtn = "ปุ่มลอยเก็บปืนด่วน",
        gunShootBtn = "ปุ่มลอยยิงดักหน้า (Aimbot)",
        gunNewShootHead = ">> 🎯 ระบบยิงแบบใหม่ (FOV Head-Lock)",
        gunNewShootToggle = "ยิงแบบใหม่",
        gunNewShootFov = "ขนาดวง FOV (10 - 1000)",
        gunAutoGrabToggle = "ออโต้เก็บปืนอัตโนมัติ (Auto Grab Gun)",
        gunAutoFovShootToggle = "ออโต้ยิงดักหน้าเมื่ออยู่ในวง FOV (Auto Fire)",
        -- ฆาตรกร
        murdHead = ">> 🔪 ขยายฮิตบล็อก (Hitbox Extender)",
        murdHitbox = "ขยายขนาดตัวศัตรู",
        murdMassHead = ">> 💀 ระบบฆ่าหมู่ (Mass Kill)",
        murdKillAll = "ฆ่าทุกคนทันที (Kill All)",
        murdAutoKill = "ออโต้ฆ่าทุกคน (Auto Kill)",
        -- วาร์ป
        tpHead = ">> 🚀 ระบบวาร์ปด่วน",
        tpSheriff = "วาร์ปไปหานายอำเภอ",
        tpMurder = "วาร์ปไปหาฆาตรกร",
        tpFriendHead = ">> 👥 วาร์ปหาเพื่อนระบุชื่อ",
        tpDropdown = "เลือกเพื่อน",
        tpButton = "วาร์ปไปหาเพื่อน",
        -- ฟาร์ม
        farmHead = ">> 💰 ระบบฟาร์มของขวัญอีเว้นท์เสถียรสูงสุด",
        farmWarnTitle = "⚠️ คำเตือนความปลอดภัย",
        farmWarnDesc = "ความเร็วแนะนำไม่เกิน 19 ป้องกันระบบตรวจจับแบน",
        farmSpeed = "ความเร็วฟาร์มลอย",
        farmMode = "ท่าทางตัวละครตอนฟาร์ม",
        farmReset = "รีตัวอัตโนมัติเมื่อเหรียญหมด",
        farmToggle = "เริ่มฟาร์มของขวัญอัตโนมัติ",
        farmSecHead = ">> 🛡️ ระบบป้องกันความปลอดภัย",
        farmAntiAfk = "ระบบป้องกันโดนเตะ AFK",
        -- Update Log
        upHead = ">> 📝 บันทึกการอัพเดทเวอร์ชันล่าสุด (V4.9 Apex)",
        up1Title = "🎯 ระบบยิงแบบใหม่ (FOV 10-1000 + เส้นล็อกหัวฆาตรกร)",
        up1Desc = "เพิ่มโหมดยิงแบบใหม่พร้อมวง FOV ปรับขนาดได้ โยงเส้นไปที่หัวฆาตรกรอัตโนมัติ และคำนวณดักหน้าจากความเร็ว ปิง และ FPS",
        up2Title = "🔫 คงระบบยิงดักหน้าเดิมไว้ครบ 100%",
        up2Desc = "เลือกใช้งานได้อิสระทั้ง ยิงแบบใหม่ (FOV Head-Lock) และ ยิงดักหน้า (เก่า) ในหมวดนายอำเภอ",
        up3Title = "🛡️ โครงสร้าง V4.9 เสถียรสูง ไร้บัค",
        up3Desc = "ปรับปรุงการเช็กสิ่งกีดขวาง Raycast, แคชบทบาทฆาตรกร และการจัดการ Error แบบ Try/Catch เต็มรูปแบบ",
        -- Config
        cfgHead = ">> ⚙️ ระบบบันทึกและจัดการการตั้งค่า",
        cfgSave = "บันทึกการตั้งค่าปัจจุบัน",
        cfgReset = "รีเซ็ตค่าเริ่มต้นทั้งหมด",
        -- Guide
        guHead = ">> 📖 คู่มือการใช้งาน V4.9",
        gu1Title = "1. การเปิด/ปิดหน้าต่างหลัก",
        gu1Desc = "กดปุ่ม '+' บนหน้าจอเพื่อเปิด/ปิดเมนู และลากย้ายตำแหน่งปุ่มลอยได้อิสระ",
        gu2Title = "2. ระบบยิงแบบใหม่ vs ยิงดักหน้า",
        gu2Desc = "เปิด 'ยิงแบบใหม่' เพื่อแสดงวง FOV (10-1000) และปุ่มลอย เส้นจะโยงไปที่หัวฆาตรกรอัตโนมัติเมื่ออยู่ในวง",
        gu3Title = "3. การแจ้งเตือนและระบบเซฟค่า",
        gu3Desc = "แจ้งเตือนรวดเร็วภายใน 1 วินาที และบันทึกค่าตั้งค่าอัตโนมัติทุกครั้งที่ใช้งาน"
    },
    EN = {
        hubTitle = "🎄 MERIDIAN HUB // V4.9 XMAS ❄️",
        hideUI = "✕ Hide UI",
        showUI = "Restore UI",
        showUIToast = "Window restored successfully",
        hideUIToast = "Window minimized successfully",
        tabMain = "Main Menu",
        tabESP = "Role ESP",
        tabGun = "Sheriff",
        tabMurder = "Murderer",
        tabTeleport = "Teleport",
        tabFarm = "Gift Farm",
        tabUpdate = "Update Log",
        tabConfig = "Config",
        tabGuide = "User Guide",
        -- Main
        mMoveHead = ">> ⚡ Movement Customization",
        mWalk = "WalkSpeed Booster",
        mJump = "JumpPower Booster",
        mInfJump = "Infinite Jump",
        mDashHead = ">> 🚀 Momentum Dash System",
        mDashToggle = "Dash Floating Button",
        mDashPower = "Dash Power",
        mUtilHead = ">> 🛡️ Protection & Utility",
        mWalkThrough = "Walk Through Players",
        mAntiFling = "Anti-Fling Protection",
        mFullbright = "Fullbright (Remove Darkness)",
        mNoclip = "Global Noclip",
        mFpsBoost = "FPS Boost & Clear Fog",
        -- ESP
        espHead = ">> 👁️ Advanced Role ESP",
        espInnocent = "Show Innocents",
        espMurder = "Show Murderer",
        espSheriff = "Show Sheriff/Gun",
        espGunDrop = "Show Dropped Gun (GunDrop ESP)",
        espTracer = "ESP Tracer Lines",
        espBox = "ESP Bounding Box",
        -- Sheriff
        gunHead = ">> 🔮 Sheriff & Gun Grab Modes",
        gunGrabMode = "Gun Grab Mode Selector",
        gunGrabBtn = "Gun Grab Floating Button",
        gunShootBtn = "Pro Prediction Aimbot Button",
        gunNewShootHead = ">> 🎯 New Shooting System (FOV Head-Lock)",
        gunNewShootToggle = "ยิงแบบใหม่",
        gunNewShootFov = "FOV Circle Radius (10 - 1000)",
        gunAutoGrabToggle = "Auto Grab Dropped Gun",
        gunAutoFovShootToggle = "Auto FOV Prediction Fire",
        -- Murderer
        murdHead = ">> 🔪 Hitbox Extender",
        murdHitbox = "Expand Enemy Hitbox Size",
        murdMassHead = ">> 💀 Mass Kill Systems",
        murdKillAll = "Mass Kill All",
        murdAutoKill = "Auto Kill All",
        -- Teleport
        tpHead = ">> 🚀 Quick Teleport",
        tpSheriff = "Teleport to Sheriff",
        tpMurder = "Teleport to Murderer",
        tpFriendHead = ">> 👥 Teleport to Specific Friend",
        tpDropdown = "Select Friend",
        tpButton = "Teleport to Friend",
        -- Farm
        farmHead = ">> 💰 Stable Event Gift Farm",
        farmWarnTitle = "⚠️ Safety Warning",
        farmWarnDesc = "Recommended speed below 19 to stay completely safe",
        farmSpeed = "Fly Speed",
        farmMode = "Fly Posture Mode",
        farmReset = "Auto Reset when coins deplete",
        farmToggle = "Start Auto Gift Farm",
        farmSecHead = ">> 🛡️ Security Systems",
        farmAntiAfk = "Anti-AFK Protection",
        -- Update Log
        upHead = ">> 📝 Latest Update Logs (V4.9 Apex)",
        up1Title = "🎯 New FOV Head-Lock Shooting System (FOV 10-1000)",
        up1Desc = "Added New Shoot mode with adjustable FOV ring, auto head tracer to Murderer only, and velocity/ping/FPS ballistic prediction.",
        up2Title = "🔫 Legacy Prediction Aimbot Preserved",
        up2Desc = "Both New Shoot (FOV Head-Lock) and Legacy Prediction Aimbot remain available in Sheriff tab.",
        up3Title = "🛡️ V4.9 Apex Stability & Performance",
        up3Desc = "Enhanced raycast checks, role caching, and full try/catch error boundary protection.",
        -- Config
        cfgHead = ">> ⚙️ Configuration Manager",
        cfgSave = "Save Current Configuration",
        cfgReset = "Reset to Default Settings",
        -- Guide
        guHead = ">> 📖 User Guide V4.9",
        gu1Title = "1. Main Menu Toggle",
        gu1Desc = "Click '+' floating button to open/close main UI. Drag anywhere on screen.",
        gu2Title = "2. New Shoot vs Legacy Aimbot",
        gu2Desc = "Toggle 'ยิงแบบใหม่' to show the FOV circle (10-1000) and floating button. Auto-draws line to Murderer's head inside FOV.",
        gu3Title = "3. Auto Config Saver & Toast",
        gu3Desc = "Settings save automatically, and notifications disappear smoothly in 1 second."
    }
}

local T = L[selectedLanguage]

----------------------------------------------------------------------------------------------------
-- [7] หน้าต่างหลักแดชบอร์ดสไตล์ SAKURA 10-LAYER (Primary Dashboard Window)
----------------------------------------------------------------------------------------------------
local FULL_SIZE = Vector2.new(math.min(590, math.max(340, vpNow.X - 34)), math.min(420, math.max(295, vpNow.Y - 34)))
local HEADER_H = 48
local isMinimizedState = false
local isMenuOpenState = true

local PrimaryWindowFrame = sakuraMake("Frame", {
	Name = "MeridianPrimaryInterface",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(FULL_SIZE.X, FULL_SIZE.Y),
	BackgroundColor3 = SakuraTheme.bg,
	BackgroundTransparency = 0.05,
	Visible = true,
	Active = true,
	ZIndex = 5,
}, RootContainerNode)
sakuraCorner(PrimaryWindowFrame, 18)

local mainScale = sakuraMake("UIScale", { Scale = 1 }, PrimaryWindowFrame)

local WindowBorderGlow = sakuraMake("UIStroke", {
	Color = Color3.new(1, 1, 1),
	Thickness = 2.2,
	Transparency = 0.08,
}, PrimaryWindowFrame)

local strokeGrad = sakuraMake("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, SakuraTheme.pink),
		ColorSequenceKeypoint.new(0.5, SakuraTheme.purple),
		ColorSequenceKeypoint.new(1, SakuraTheme.cyan),
	}),
	Rotation = 0,
}, WindowBorderGlow)

RunService.Heartbeat:Connect(function(dt)
	if strokeGrad and strokeGrad.Parent then
		strokeGrad.Rotation = (strokeGrad.Rotation + dt * 48) % 360
	end
end)

-- ฝังฉากอนิเมชันซากุระ 10 เลเยอร์ในหน้าต่างหลัก (ด้านหลัง Header / Sidebar / Pages)
local dashboardStage = buildSakuraTenLayerStage(PrimaryWindowFrame, 5, true)
sakuraCorner(dashboardStage.Stage, 18)

local HeaderNavigationPanel = sakuraMake("Frame", {
	Name = "HeaderPanel",
	Size = UDim2.new(1, 0, 0, HEADER_H),
	BackgroundColor3 = SakuraTheme.panel,
	BackgroundTransparency = 0.28,
	ZIndex = 20,
}, PrimaryWindowFrame)
sakuraCorner(HeaderNavigationPanel, 18)

local HeaderBottomBlocker = sakuraMake("Frame", {
	Position = UDim2.new(0, 0, 0.65, 0),
	Size = UDim2.new(1, 0, 0.35, 0),
	BackgroundColor3 = SakuraTheme.panel,
	BackgroundTransparency = 0.28,
	BorderSizePixel = 0,
	ZIndex = 20,
}, HeaderNavigationPanel)

sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(14, 0),
	Size = UDim2.fromOffset(24, HEADER_H),
	Text = "✿",
	Font = Enum.Font.GothamBlack,
	TextSize = 20,
	TextColor3 = SakuraTheme.pink,
	ZIndex = 21,
}, HeaderNavigationPanel)

local HeaderTitleLabel = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(40, 0),
	Size = UDim2.new(1, -156, 1, 0),
	Font = Enum.Font.GothamBold,
	Text = T.hubTitle,
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 21,
}, HeaderNavigationPanel)
sakuraGradient(HeaderTitleLabel, SakuraTheme.pink, SakuraTheme.cyan, 0)

local MinimizeWindowButton = sakuraMake("TextButton", {
	Name = "MinimizeBtn",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -90, 0.5, 0),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = SakuraTheme.panel2,
	AutoButtonColor = false,
	Font = Enum.Font.GothamBold,
	Text = "—",
	TextColor3 = SakuraTheme.text,
	TextSize = 14,
	ZIndex = 21,
}, HeaderNavigationPanel)
sakuraCorner(MinimizeWindowButton, 8)
sakuraStroke(MinimizeWindowButton, SakuraTheme.purple, 1, 0.35)

local HideWindowButton = sakuraMake("TextButton", {
	Name = "HideBtn",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.5, 0),
	Size = UDim2.fromOffset(70, 28),
	BackgroundColor3 = SakuraTheme.red,
	BackgroundTransparency = 0.15,
	AutoButtonColor = false,
	Font = Enum.Font.GothamBold,
	Text = T.hideUI,
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 10,
	ZIndex = 21,
}, HeaderNavigationPanel)
sakuraCorner(HideWindowButton, 8)

-- ลากย้ายหน้าต่างหลัก (รองรับทั้ง Mouse และ Touch บนมือถือ)
do
	local dragging, startInput, startPos
	HeaderNavigationPanel.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startInput = input.Position
			startPos = PrimaryWindowFrame.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - startInput
			PrimaryWindowFrame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- [8] ฝั่งซ้าย: โปรไฟล์ผู้เล่น & แท็บเมนูแนวตั้ง (SAKURA SIDEBAR)
----------------------------------------------------------------------------------------------------
local LeftProfileSidebar = sakuraMake("Frame", {
	Name = "LeftSidebar",
	Position = UDim2.fromOffset(10, HEADER_H + 8),
	Size = UDim2.new(0, 170, 1, -(HEADER_H + 18)),
	BackgroundColor3 = SakuraTheme.panel,
	BackgroundTransparency = 0.30,
	ZIndex = 20,
}, PrimaryWindowFrame)
sakuraCorner(LeftProfileSidebar, 14)
sakuraStroke(LeftProfileSidebar, SakuraTheme.purple, 1, 0.45)

local UserAvatarImage = sakuraMake("ImageLabel", {
	Position = UDim2.fromOffset(10, 10),
	Size = UDim2.fromOffset(44, 44),
	BackgroundColor3 = SakuraTheme.panel2,
	Image = "rbxassetid://0",
	ZIndex = 21,
}, LeftProfileSidebar)
sakuraCorner(UserAvatarImage, 22)
local avStroke = sakuraStroke(UserAvatarImage, Color3.new(1, 1, 1), 2, 0.1)
sakuraGradient(avStroke, SakuraTheme.pink, SakuraTheme.cyan, 45)

task.spawn(function()
	tryCatch("LoadUserThumbnail", function()
		local cachedThumb, hit = MeridianCacheStore:Get("PlayerHeadshot_" .. tostring(LocalPlayer.UserId))
		if hit and cachedThumb then
			UserAvatarImage.Image = cachedThumb
			return
		end
		local content, isReady = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if isReady and content then
			UserAvatarImage.Image = content
			MeridianCacheStore:Set("PlayerHeadshot_" .. tostring(LocalPlayer.UserId), content, 300)
		end
	end)
end)

local RealNameLabel = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(60, 10),
	Size = UDim2.new(1, -66, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "✿ @" .. LocalPlayer.Name,
	TextColor3 = SakuraTheme.text,
	TextSize = 10,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 21,
}, LeftProfileSidebar)

local DisplayNameLabel = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(60, 28),
	Size = UDim2.new(1, -66, 0, 18),
	Font = Enum.Font.Gotham,
	Text = "✦ " .. LocalPlayer.DisplayName,
	TextColor3 = SakuraTheme.pink,
	TextSize = 10,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 21,
}, LeftProfileSidebar)

local HealthBarBg = sakuraMake("Frame", {
	BackgroundColor3 = SakuraTheme.bg,
	Position = UDim2.fromOffset(10, 62),
	Size = UDim2.new(1, -20, 0, 18),
	ZIndex = 21,
}, LeftProfileSidebar)
sakuraCorner(HealthBarBg, 6)
sakuraStroke(HealthBarBg, SakuraTheme.purple, 1, 0.45)

local HealthBarFill = sakuraMake("Frame", {
	BackgroundColor3 = Color3.new(1, 1, 1),
	Size = UDim2.new(1, 0, 1, 0),
	ZIndex = 22,
}, HealthBarBg)
sakuraCorner(HealthBarFill, 6)
sakuraGradient(HealthBarFill, SakuraTheme.pink, SakuraTheme.cyan, 0)

local HealthText = sakuraMake("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 1, 0),
	Font = Enum.Font.GothamBold,
	Text = "HP: 100 / 100",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 10,
	ZIndex = 23,
}, HealthBarBg)

MeridianAsyncScheduler:SpawnOnce("HealthMonitorLoop", 0.2, function()
	safeExec("HealthMonitorTick", function()
		local char = LocalPlayer.Character
		if char then
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if humanoid then
				local hp = math.floor(humanoid.Health)
				local maxHp = math.max(1, math.floor(humanoid.MaxHealth))
				HealthText.Text = string.format("HP: %d / %d", hp, maxHp)
				HealthBarFill.Size = UDim2.new(math.clamp(hp / maxHp, 0, 1), 0, 1, 0)
			end
		end
	end)
end)

local TabMenuContainer = sakuraMake("ScrollingFrame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 88),
	Size = UDim2.new(1, -20, 1, -98),
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = SakuraTheme.pink,
	BorderSizePixel = 0,
	ZIndex = 21,
}, LeftProfileSidebar)

local tabLayout = sakuraMake("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
}, TabMenuContainer)

----------------------------------------------------------------------------------------------------
-- [9] UI Component Builder Library (สไตล์ SAKURA 10-LAYER + คง API เดิมครบถ้วน)
----------------------------------------------------------------------------------------------------
local PagesContainer = sakuraMake("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(190, HEADER_H + 8),
	Size = UDim2.new(1, -200, 1, -(HEADER_H + 18)),
	ZIndex = 20,
}, PrimaryWindowFrame)

local Pages = {}
local TabButtons = {}
local activeTabName = nil

local function createTabContent(tabName)
	local scrollingPage = sakuraMake("ScrollingFrame", {
		Name = tostring(tabName) .. "_Page",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = SakuraTheme.pink,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 20,
	}, PagesContainer)

	sakuraMake("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}, scrollingPage)

	sakuraMake("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 6),
	}, scrollingPage)

	Pages[tabName] = scrollingPage

	local menuBtn = sakuraMake("TextButton", {
		BackgroundColor3 = SakuraTheme.panel2,
		BackgroundTransparency = 0.25,
		Size = UDim2.new(1, 0, 0, 34),
		Font = Enum.Font.GothamBold,
		Text = "  ❄️ " .. tostring(tabName),
		TextColor3 = SakuraTheme.sub,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 21,
	}, TabMenuContainer)
	sakuraCorner(menuBtn, 8)
	sakuraStroke(menuBtn, SakuraTheme.purple, 1, 0.5)

	TabButtons[tabName] = menuBtn

	menuBtn.MouseButton1Click:Connect(function(x, y)
		tryCatch("SwitchTab:" .. tostring(tabName), function()
			sakuraRipple(menuBtn, x, y)
			activeTabName = tabName
			for name, page in pairs(Pages) do
				page.Visible = (name == tabName)
			end
			for name, btn in pairs(TabButtons) do
				if name == tabName then
					sakuraTw(btn, 0.2, { BackgroundColor3 = SakuraTheme.pink, BackgroundTransparency = 0.05, TextColor3 = Color3.new(1, 1, 1) })
				else
					sakuraTw(btn, 0.2, { BackgroundColor3 = SakuraTheme.panel2, BackgroundTransparency = 0.25, TextColor3 = SakuraTheme.sub })
				end
			end
		end)
	end)

	if not activeTabName then
		activeTabName = tabName
		scrollingPage.Visible = true
		menuBtn.BackgroundColor3 = SakuraTheme.pink
		menuBtn.BackgroundTransparency = 0.05
		menuBtn.TextColor3 = Color3.new(1, 1, 1)
	end

	return scrollingPage
end

local function addHeader(parent, text)
	local lbl = sakuraMake("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		Font = Enum.Font.GothamBold,
		Text = "🎄  " .. tostring(text or ""),
		TextColor3 = SakuraTheme.pink,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 20,
	}, parent)
	return lbl
end

local function addParagraph(parent, title, desc)
	local frame = sakuraMake("Frame", {
		BackgroundColor3 = SakuraTheme.panel,
		BackgroundTransparency = 0.26,
		Size = UDim2.new(1, 0, 0, 50),
		ZIndex = 20,
	}, parent)
	sakuraCorner(frame, 10)
	sakuraStroke(frame, SakuraTheme.purple, 1, 0.45)

	sakuraMake("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 5),
		Size = UDim2.new(1, -24, 0, 16),
		Font = Enum.Font.GothamBold,
		Text = tostring(title or ""),
		TextColor3 = SakuraTheme.cyan,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 21,
	}, frame)

	sakuraMake("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 22),
		Size = UDim2.new(1, -24, 0, 24),
		Font = Enum.Font.Gotham,
		Text = tostring(desc or ""),
		TextColor3 = SakuraTheme.sub,
		TextSize = 10,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 21,
	}, frame)
	return frame
end

local function addButton(parent, text, callback)
	local btn = sakuraMake("TextButton", {
		BackgroundColor3 = SakuraTheme.panel2,
		BackgroundTransparency = 0.22,
		Size = UDim2.new(1, 0, 0, 38),
		Font = Enum.Font.GothamBold,
		Text = "  ✦ " .. tostring(text or ""),
		TextColor3 = SakuraTheme.text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 20,
	}, parent)
	sakuraCorner(btn, 10)
	local st = sakuraStroke(btn, SakuraTheme.purple, 1, 0.45)

	btn.MouseEnter:Connect(function()
		sakuraTw(btn, 0.18, { BackgroundTransparency = 0.05 })
		sakuraTw(st, 0.18, { Color = SakuraTheme.pink, Transparency = 0.1 })
	end)
	btn.MouseLeave:Connect(function()
		sakuraTw(btn, 0.18, { BackgroundTransparency = 0.22 })
		sakuraTw(st, 0.18, { Color = SakuraTheme.purple, Transparency = 0.45 })
	end)
	btn.MouseButton1Click:Connect(function(x, y)
		sakuraRipple(btn, x, y)
		if callback then
			tryCatch("ButtonCallback:" .. tostring(text), function()
				callback(btn)
			end)
		end
	end)
	return btn
end

local function addToggleButton(parent, text, defaultState, callback)
	local state = defaultState and true or false
	local btn = sakuraMake("TextButton", {
		BackgroundColor3 = state and SakuraTheme.pink or SakuraTheme.panel2,
		BackgroundTransparency = state and 0.05 or 0.25,
		Size = UDim2.new(1, 0, 0, 38),
		Font = Enum.Font.GothamBold,
		Text = state and ("  [ เปิด ] " .. tostring(text or "")) or ("  [ ปิด ] " .. tostring(text or "")),
		TextColor3 = state and Color3.new(1, 1, 1) or SakuraTheme.text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 20,
	}, parent)
	sakuraCorner(btn, 10)
	sakuraStroke(btn, state and SakuraTheme.cyan or SakuraTheme.purple, 1, 0.4)

	btn.MouseButton1Click:Connect(function(x, y)
		tryCatch("ToggleButton:" .. tostring(text), function()
			sakuraRipple(btn, x, y)
			state = not state
			if state then
				sakuraTw(btn, 0.2, { BackgroundColor3 = SakuraTheme.pink, BackgroundTransparency = 0.05, TextColor3 = Color3.new(1, 1, 1) })
				btn.Text = "  [ เปิด ] " .. tostring(text or "")
			else
				sakuraTw(btn, 0.2, { BackgroundColor3 = SakuraTheme.panel2, BackgroundTransparency = 0.25, TextColor3 = SakuraTheme.text })
				btn.Text = "  [ ปิด ] " .. tostring(text or "")
			end
			if callback then callback(state) end
		end)
	end)
	return btn
end

local function addToggleWithInput(parent, text, defaultVal, callback)
	local activeState = false
	local currentNum = defaultVal or 0

	local frame = sakuraMake("Frame", {
		BackgroundColor3 = SakuraTheme.panel2,
		BackgroundTransparency = 0.25,
		Size = UDim2.new(1, 0, 0, 40),
		ZIndex = 20,
	}, parent)
	sakuraCorner(frame, 10)
	sakuraStroke(frame, SakuraTheme.purple, 1, 0.45)

	local toggleBtn = sakuraMake("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -74, 1, 0),
		Font = Enum.Font.GothamBold,
		Text = "  [ ปิด ] " .. tostring(text or ""),
		TextColor3 = SakuraTheme.text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		ZIndex = 21,
	}, frame)

	local inputBox = sakuraMake("TextBox", {
		BackgroundColor3 = SakuraTheme.bg,
		Size = UDim2.new(0, 58, 0, 26),
		Position = UDim2.new(1, -66, 0.5, -13),
		Font = Enum.Font.GothamBold,
		Text = tostring(defaultVal or ""),
		TextColor3 = SakuraTheme.cyan,
		TextSize = 11,
		ZIndex = 21,
	}, frame)
	sakuraCorner(inputBox, 7)
	sakuraStroke(inputBox, SakuraTheme.pink, 1, 0.4)

	toggleBtn.MouseButton1Click:Connect(function()
		tryCatch("ToggleWithInputClick:" .. tostring(text), function()
			activeState = not activeState
			if activeState then
				sakuraTw(frame, 0.2, { BackgroundColor3 = SakuraTheme.pink, BackgroundTransparency = 0.05 })
				toggleBtn.Text = "  [ เปิด ] " .. tostring(text or "")
				toggleBtn.TextColor3 = Color3.new(1, 1, 1)
				inputBox.TextColor3 = Color3.new(1, 1, 1)
			else
				sakuraTw(frame, 0.2, { BackgroundColor3 = SakuraTheme.panel2, BackgroundTransparency = 0.25 })
				toggleBtn.Text = "  [ ปิด ] " .. tostring(text or "")
				toggleBtn.TextColor3 = SakuraTheme.text
				inputBox.TextColor3 = SakuraTheme.cyan
			end
			if callback then callback(activeState, currentNum) end
		end)
	end)

	inputBox.FocusLost:Connect(function()
		tryCatch("ToggleWithInputFocusLost:" .. tostring(text), function()
			local isValid, val = MeridianValidator:IsValidNumber(inputBox.Text, -100000, 100000)
			if isValid and val then
				currentNum = val
				if activeState and callback then callback(activeState, currentNum) end
				triggerChristmasToast("SUCCESS", "Updated value to " .. tostring(currentNum), "SUCCESS")
			else
				inputBox.Text = tostring(currentNum)
			end
		end)
	end)
end

local function addSlider(parent, title, minVal, maxVal, defaultVal, callback)
	local currentSliderVal = defaultVal or minVal
	local frame = sakuraMake("Frame", {
		BackgroundColor3 = SakuraTheme.panel2,
		BackgroundTransparency = 0.25,
		Size = UDim2.new(1, 0, 0, 50),
		ZIndex = 20,
	}, parent)
	sakuraCorner(frame, 10)
	sakuraStroke(frame, SakuraTheme.purple, 1, 0.45)

	local lbl = sakuraMake("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -92, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = string.format("%s: [%d]", tostring(title or ""), currentSliderVal),
		TextColor3 = SakuraTheme.text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 21,
	}, frame)

	local inputBox = sakuraMake("TextBox", {
		BackgroundColor3 = SakuraTheme.bg,
		Size = UDim2.new(0, 66, 0, 24),
		Position = UDim2.new(1, -76, 0.5, -12),
		Font = Enum.Font.GothamBold,
		Text = tostring(currentSliderVal),
		TextColor3 = SakuraTheme.cyan,
		TextSize = 11,
		ZIndex = 21,
	}, frame)
	sakuraCorner(inputBox, 7)
	sakuraStroke(inputBox, SakuraTheme.pink, 1, 0.4)

	inputBox.FocusLost:Connect(function()
		tryCatch("SliderFocusLost:" .. tostring(title), function()
			local isValid, rawVal = MeridianValidator:IsValidNumber(inputBox.Text, nil, nil)
			if isValid and rawVal then
				local val = math.clamp(math.floor(rawVal), minVal, maxVal)
				currentSliderVal = val
				inputBox.Text = tostring(val)
				lbl.Text = string.format("%s: [%d]", tostring(title or ""), val)
				if callback then callback(val) end
			else
				inputBox.Text = tostring(currentSliderVal)
			end
		end)
	end)
end

local function addDropdown(parent, title, options, defaultVal, callback)
	local frame = sakuraMake("Frame", {
		BackgroundColor3 = SakuraTheme.panel2,
		BackgroundTransparency = 0.25,
		Size = UDim2.new(1, 0, 0, 38),
		ZIndex = 20,
	}, parent)
	sakuraCorner(frame, 10)
	sakuraStroke(frame, SakuraTheme.purple, 1, 0.45)

	local btn = sakuraMake("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Font = Enum.Font.GothamBold,
		Text = string.format("  %s: < %s >", tostring(title or ""), tostring(defaultVal or "None")),
		TextColor3 = SakuraTheme.cyan,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 21,
	}, frame)

	local currentIdx = 1
	options = options or {}
	for i, opt in ipairs(options) do
		if opt == defaultVal then currentIdx = i break end
	end

	local dropdownObj = {}
	function dropdownObj:Refresh(newOptions)
		options = newOptions or {}
		if #options > 0 then
			currentIdx = math.clamp(currentIdx, 1, #options)
			local selected = options[currentIdx]
			btn.Text = string.format("  %s: < %s >", tostring(title or ""), tostring(selected))
			if callback then callback(selected) end
		else
			currentIdx = 1
			btn.Text = string.format("  %s: < None >", tostring(title or ""))
			if callback then callback(nil) end
		end
	end

	btn.MouseButton1Click:Connect(function(x, y)
		tryCatch("DropdownClick:" .. tostring(title), function()
			sakuraRipple(btn, x, y)
			if #options == 0 then return end
			currentIdx = currentIdx + 1
			if currentIdx > #options then currentIdx = 1 end
			local selected = options[currentIdx]
			btn.Text = string.format("  %s: < %s >", tostring(title or ""), tostring(selected))
			if callback then callback(selected) end
		end)
	end)

	return dropdownObj
end

local function addFloatingToggle(parent, text, defaultPos, themeColor, borderColor, callback, onToggleStateChanged)
	local safeText = tostring(text or "Button")
	local btn = sakuraMake("TextButton", {
		BackgroundColor3 = SakuraTheme.panel2,
		BackgroundTransparency = 0.25,
		Size = UDim2.new(1, 0, 0, 38),
		Font = Enum.Font.GothamBold,
		Text = "  [ ปิด ] " .. safeText,
		TextColor3 = SakuraTheme.text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 20,
	}, parent)
	sakuraCorner(btn, 10)
	sakuraStroke(btn, borderColor or SakuraTheme.pink, 1, 0.45)

	local activeState = false
	local floatingButtonInstance = nil

	local function removeFloatBtn()
		if floatingButtonInstance then
			safeExec("RemoveFloatBtn", function()
				floatingButtonInstance:Destroy()
			end)
			floatingButtonInstance = nil
		end
	end

	local function createFloatBtn()
		removeFloatBtn()
		local fBtn = sakuraMake("TextButton", {
			Name = "Float_" .. safeText,
			BackgroundColor3 = SakuraTheme.bg,
			BackgroundTransparency = 0.05,
			Size = UDim2.fromOffset(148, 46),
			Position = defaultPos or UDim2.new(0.05, 0, 0.2, 0),
			Font = Enum.Font.GothamBold,
			Text = "❄️ " .. safeText,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 11,
			Active = true,
			Draggable = true,
			ZIndex = 100,
		}, FloatGui)
		sakuraCorner(fBtn, 14)
		sakuraStroke(fBtn, borderColor or SakuraTheme.pink, 2, 0.1)

		fBtn.MouseButton1Click:Connect(function()
			if callback then
				tryCatch("FloatBtnClick:" .. safeText, function()
					callback(fBtn)
				end)
			end
		end)
		floatingButtonInstance = fBtn
	end

	btn.MouseButton1Click:Connect(function(x, y)
		tryCatch("FloatingToggleClick:" .. safeText, function()
			sakuraRipple(btn, x, y)
			activeState = not activeState
			if activeState then
				sakuraTw(btn, 0.2, { BackgroundColor3 = themeColor or SakuraTheme.pink, BackgroundTransparency = 0.05, TextColor3 = Color3.new(1, 1, 1) })
				btn.Text = "  [ เปิด ] " .. safeText
				createFloatBtn()
				if onToggleStateChanged then onToggleStateChanged(true) end
				triggerChristmasToast("SUCCESS", "Spawned [" .. safeText .. "]", "SUCCESS")
			else
				sakuraTw(btn, 0.2, { BackgroundColor3 = SakuraTheme.panel2, BackgroundTransparency = 0.25, TextColor3 = SakuraTheme.text })
				btn.Text = "  [ ปิด ] " .. safeText
				removeFloatBtn()
				if onToggleStateChanged then onToggleStateChanged(false) end
				triggerChristmasToast("WARNING", "Removed [" .. safeText .. "]", "WARNING")
			end
		end)
	end)
	return btn
end

-- ตัวแปรนับ FPS ล่วงหน้า เพื่อให้โมดูลยิงแบบใหม่และ StatsWidget ดึงค่า FPS สดไปคำนวณได้แม่นยำ
local fpsAccumulator = 0
local fpsFrames = 0
local currentFpsDisplay = 60

RunService.RenderStepped:Connect(function(dt)
	fpsAccumulator = fpsAccumulator + dt
	fpsFrames = fpsFrames + 1
	if fpsAccumulator >= 0.25 then
		currentFpsDisplay = math.max(1, math.floor(fpsFrames / fpsAccumulator))
		fpsAccumulator = 0
		fpsFrames = 0
	end
end)

----------------------------------------------------------------------------------------------------
-- [10] การสร้างเนื้อหาแต่ละแท็บ
----------------------------------------------------------------------------------------------------

-- 1. เมนูหลัก
local tabMain = createTabContent(T.tabMain)
addHeader(tabMain, T.mMoveHead)

local walkSpeedEnabled = false
local currentWalkSpeed = 16
local jumpPowerEnabled = false
local currentJumpPower = 50
local infJumpEnabled = false

addToggleWithInput(tabMain, T.mWalk, 16, function(state, value)
    walkSpeedEnabled = state
    currentWalkSpeed = value
    HubConfig.WalkSpeed = value
end)

addToggleWithInput(tabMain, T.mJump, 50, function(state, value)
    jumpPowerEnabled = state
    currentJumpPower = value
    HubConfig.JumpPower = value
end)

addToggleButton(tabMain, T.mInfJump, false, function(state)
    infJumpEnabled = state
end)

addHeader(tabMain, T.mDashHead)
local dashPowerValue = 100
addSlider(tabMain, T.mDashPower, 1, 1000, 100, function(v)
    dashPowerValue = v
end)

addFloatingToggle(tabMain, T.mDashToggle, UDim2.new(0.05, 0, 0.35, 0), Color3.fromRGB(168, 85, 247), Color3.fromRGB(216, 180, 254), function(btn)
    tryCatch("ProDashAction", function()
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            local lookVector = Camera.CFrame.LookVector
            local flatDir = Vector3.new(lookVector.X, 0, lookVector.Z)
            if flatDir.Magnitude > 0.01 then
                flatDir = flatDir.Unit
            else
                flatDir = hrp.CFrame.LookVector
            end
            local desiredDist = dashPowerValue / 4
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Blacklist
            rayParams.FilterDescendantsInstances = { char }
            rayParams.IgnoreWater = true
            local hitWall = Workspace:Raycast(hrp.Position, flatDir * desiredDist, rayParams)
            local safeDist = hitWall and math.max(0, (hitWall.Position - hrp.Position).Magnitude - 2.5) or desiredDist
            hrp.CFrame = hrp.CFrame + (flatDir * safeDist)
            hrp.AssemblyLinearVelocity = flatDir * math.clamp(dashPowerValue * 0.45, 20, 140)
            triggerChristmasToast("SUCCESS", string.format("🚀 Pro Dash! (%.1f studs)", safeDist), "SUCCESS")
        end
    end)
end)

RunService.RenderStepped:Connect(function()
    safeExec("MovementRenderStep", function()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if walkSpeedEnabled then hum.WalkSpeed = currentWalkSpeed end
                if jumpPowerEnabled then
                    hum.UseJumpPower = true
                    hum.JumpPower = currentJumpPower
                end
            end
        end
    end)
end)

UserInputService.JumpRequest:Connect(function()
    if infJumpEnabled then
        safeExec("InfiniteJumpRequest", function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChildOfClass("Humanoid") then
                char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end)

addHeader(tabMain, T.mUtilHead)

local walkThrough = false
addToggleButton(tabMain, T.mWalkThrough, false, function(state)
    walkThrough = state
end)

RunService.Stepped:Connect(function()
    if not walkThrough then return end
    safeExec("WalkThroughStepped", function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end
    end)
end)

local antiFlingEnabled = false
addToggleButton(tabMain, T.mAntiFling, false, function(state)
    antiFlingEnabled = state
end)

RunService.Heartbeat:Connect(function()
    if not antiFlingEnabled then return end
    safeExec("AntiFlingHeartbeat", function()
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            if hrp.AssemblyLinearVelocity.Magnitude > 180 or hrp.AssemblyAngularVelocity.Magnitude > 180 then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            -- V4.9 Anti-Void Guard: ป้องกันตกแมพทะลุพื้น
            if hrp.Position.Y < -120 then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.CFrame = CFrame.new(hrp.Position.X, 40, hrp.Position.Z)
            end
        end
    end)
end)

addToggleButton(tabMain, T.mFullbright, false, function(state)
    safeExec("FullbrightToggle", function()
        if state then
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
        else
            Lighting.Brightness = 1
            Lighting.GlobalShadows = true
        end
    end)
end)

local globalNoclip = false
addToggleButton(tabMain, T.mNoclip, false, function(state)
    globalNoclip = state
end)

RunService.Stepped:Connect(function()
    if not globalNoclip then return end
    safeExec("GlobalNoclipStepped", function()
        local char = LocalPlayer.Character
        if char then
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end)
end)

addToggleButton(tabMain, T.mFpsBoost, false, function(state)
    safeExec("FpsBoostToggle", function()
        if state then
            Lighting.FogEnd = 999999
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then v.Enabled = false end
            end
        else
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then v.Enabled = true end
            end
        end
    end)
end)


-- 2. มองผู้เล่น (Role ESP & GunDrop ESP)
local tabESP = createTabContent(T.tabESP)
addHeader(tabESP, T.espHead)

local espInnocent = false
local espMurderer = false
local espSheriff = false
local espGunDrop = false
local espTracer = false
local espBox = false

addToggleButton(tabESP, T.espInnocent, false, function(state) espInnocent = state end)
addToggleButton(tabESP, T.espMurderer, false, function(state) espMurderer = state end)
addToggleButton(tabESP, T.espSheriff, false, function(state) espSheriff = state end)
addToggleButton(tabESP, T.espGunDrop, false, function(state) espGunDrop = state end)
addToggleButton(tabESP, T.espTracer, false, function(state) espTracer = state end)
addToggleButton(tabESP, T.espBox, false, function(state) espBox = state end)

local function getRole(plr)
    if not plr or not plr.Character then return "Good" end
    local cacheKey = "Role_" .. tostring(plr.UserId)
    local cachedRole, hit = MeridianCacheStore:Get(cacheKey)
    if hit and cachedRole then
        return cachedRole
    end

    local backpack = plr:FindFirstChild("Backpack")
    local char = plr.Character
    local hasKnife = (char and char:FindFirstChild("Knife")) or (backpack and backpack:FindFirstChild("Knife"))
    local hasGun = (char and (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver") or char:FindFirstChild("SheriffGun"))) or
                   (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver") or backpack:FindFirstChild("SheriffGun")))
    local resolved = "Good"
    if hasKnife then
        resolved = "Knife"
    elseif hasGun then
        resolved = "Gun"
    end

    MeridianCacheStore:Set(cacheKey, resolved, 0.12)
    return resolved
end

local tracerLines = {}
Players.PlayerRemoving:Connect(function(plr)
    MeridianCacheStore:Invalidate("Role_" .. tostring(plr.UserId))
    if tracerLines[plr] then
        safeExec("RemoveTracerLine", function()
            tracerLines[plr]:Remove()
        end)
        tracerLines[plr] = nil
    end
end)

local function removeESP(char)
    if not char then return end
    local hl = char:FindFirstChild("RoleESP")
    if hl then hl:Destroy() end
    local tag = char:FindFirstChild("RoleTag")
    if tag then tag:Destroy() end
end

local lastGunDropSweep = 0
local gunDropPartsCache = {}

RunService.RenderStepped:Connect(function()
    safeExec("RoleEspRenderStep", function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local char = plr.Character
                local line = tracerLines[plr]

                if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                    local role = getRole(plr)
                    local shouldShow = false

                    if role == "Good" and espInnocent then shouldShow = true end
                    if role == "Knife" and espMurderer then shouldShow = true end
                    if role == "Gun" and espSheriff then shouldShow = true end

                    local color = role == "Knife" and Color3.fromRGB(239, 68, 68) or (role == "Gun" and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(34, 197, 94))
                    local text = role == "Knife" and "🔪 Murderer" or (role == "Gun" and "🔫 Sheriff" or "👤 Innocent")

                    if shouldShow or espBox then
                        if not char:FindFirstChild("RoleESP") and espBox then
                            local hl = Instance.new("Highlight")
                            hl.Name = "RoleESP"
                            hl.FillTransparency = 0.6
                            hl.OutlineColor = color
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.Parent = char
                        elseif char:FindFirstChild("RoleESP") and not espBox then
                            char.RoleESP:Destroy()
                        elseif char:FindFirstChild("RoleESP") then
                            char.RoleESP.OutlineColor = color
                        end

                        if shouldShow then
                            local head = char:FindFirstChild("Head")
                            if head then
                                local bb = char:FindFirstChild("RoleTag")
                                if not bb then
                                    bb = Instance.new("BillboardGui")
                                    bb.Name = "RoleTag"
                                    bb.Size = UDim2.new(0, 160, 0, 30)
                                    bb.StudsOffset = Vector3.new(0, 2, 0)
                                    bb.AlwaysOnTop = true
                                    bb.Adornee = head
                                    bb.Parent = char

                                    local lbl = Instance.new("TextLabel")
                                    lbl.Name = "RoleLabel"
                                    lbl.Size = UDim2.new(1, 0, 1, 0)
                                    lbl.BackgroundTransparency = 1
                                    lbl.TextScaled = true
                                    lbl.Font = Enum.Font.Code
                                    lbl.Parent = bb
                                end
                                local lbl = bb:FindFirstChild("RoleLabel")
                                if lbl then
                                    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                    local distStuds = myRoot and math.floor((char.HumanoidRootPart.Position - myRoot.Position).Magnitude) or 0
                                    lbl.Text = string.format("%s [%dm]", text, distStuds)
                                    lbl.TextColor3 = color
                                end
                            end
                        else
                            if char:FindFirstChild("RoleTag") then char.RoleTag:Destroy() end
                        end
                    else
                        removeESP(char)
                    end

                    if espTracer and shouldShow then
                        local rootPart = char.HumanoidRootPart
                        local vector, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                        if onScreen then
                            if not line then
                                line = Drawing.new("Line")
                                line.Thickness = 1.5
                                line.Transparency = 0.8
                                tracerLines[plr] = line
                            end
                            line.From = Vector2.new(Camera.ViewportSize.X / 2, 0)
                            line.To = Vector2.new(vector.X, vector.Y)
                            line.Color = color
                            line.Visible = true
                        else
                            if line then line.Visible = false end
                        end
                    else
                        if line then line.Visible = false end
                    end
                else
                    removeESP(char)
                    if line then line.Visible = false end
                end
            end
        end

        -- GunDrop ESP (อัปเดตรายการปืนตกทุก 0.15 วินาที เพื่อลดภาระสแกน Workspace)
        local now = os.clock()
        if now - lastGunDropSweep >= 0.15 then
            lastGunDropSweep = now
            table.clear(gunDropPartsCache)
            local scanned = 0
            for _, obj in ipairs(Workspace:GetDescendants()) do
                scanned = scanned + 1
                if obj.Name == "GunDrop" then
                    local part = obj:IsA("Model") and (obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")) or (obj:IsA("BasePart") and obj)
                    if part then
                        table.insert(gunDropPartsCache, { Container = obj, Part = part })
                    end
                end
                if scanned >= MeridianPerformanceGuard.MaxWorkspaceScanPerTick then
                    break
                end
            end
        end

        for _, item in ipairs(gunDropPartsCache) do
            local obj = item.Container
            local part = item.Part
            if MeridianValidator:IsLiveInstance(obj) and MeridianValidator:IsLiveInstance(part) then
                if espGunDrop then
                    if not obj:FindFirstChild("GunDropTag") then
                        local bb = Instance.new("BillboardGui")
                        bb.Name = "GunDropTag"
                        bb.Size = UDim2.new(0, 160, 0, 30)
                        bb.StudsOffset = Vector3.new(0, 2, 0)
                        bb.AlwaysOnTop = true
                        bb.Adornee = part
                        bb.Parent = obj

                        local lbl = Instance.new("TextLabel")
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.TextScaled = true
                        lbl.Text = "🎯 [ ปืนตกบนพื้น ]"
                        lbl.TextColor3 = Color3.fromRGB(255, 165, 0)
                        lbl.Font = Enum.Font.Code
                        lbl.Parent = bb
                    end
                else
                    if obj:FindFirstChild("GunDropTag") then obj.GunDropTag:Destroy() end
                end
            end
        end
    end)
end)

----------------------------------------------------------------------------------------------------
-- 3. นายอำเภอ (พร้อม 4 โหมดเก็บปืน + ยิงดักหน้าเก่า + ยิงแบบใหม่ FOV Head-Lock)
local tabGun = createTabContent(T.tabGun)
addHeader(tabGun, T.gunHead)

local selectedGunGrabMode = "วาปปืนเข้าตัว"
addDropdown(tabGun, T.gunGrabMode, {
    "1. วาปไปเก็บปืน 0.1 วิ",
    "2. วาปปืนเข้าตัว",
    "3. ให้ปืนเคลื่อนที่มาหา",
    "4. มุดดินไปเก็บปืนแล้วกลับจุดเดิม"
}, "2. วาปปืนเข้าตัว", function(val)
    if not val then return end
    if string.find(val, "0.1") then selectedGunGrabMode = "วาปไปเก็บปืน 0.1 วิ"
    elseif string.find(val, "เข้าตัว") then selectedGunGrabMode = "วาปปืนเข้าตัว"
    elseif string.find(val, "เคลื่อนที่มาหา") then selectedGunGrabMode = "ให้ปืนเคลื่อนที่มาหา"
    elseif string.find(val, "มุดดิน") then selectedGunGrabMode = "มุดดินไปเก็บปืนแล้วกลับจุดเดิม" end
    HubConfig.GunGrabMode = selectedGunGrabMode
end)

local function hasGunInInventory()
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local gunNames = { Gun = true, Revolver = true, SheriffGun = true }

    if char then
        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") and gunNames[item.Name] then
                return true
            end
        end
    end
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item:IsA("Tool") and gunNames[item.Name] then
                return true
            end
        end
    end
    return false
end

local autoGrabGunEnabled = false
local isGrabbingGunNow = false

local function executeGunGrab(isAutoTrigger)
    if isGrabbingGunNow then return false end
    isGrabbingGunNow = true
    local grabbed = false

    local ok, err = tryCatch("ExecuteGunGrab", function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not char or not root or not hum or hum.Health <= 0 then
            if not isAutoTrigger then
                triggerChristmasToast("ERROR", "❌ ไม่พบตัวละคร", "ERROR")
            end
            return
        end

        if isAutoTrigger and hasGunInInventory() then
            return
        end

        local targetPart = MeridianPerformanceGuard:FindFirstGunDrop()
        if not targetPart or not targetPart.Parent then
            if not isAutoTrigger then
                triggerChristmasToast("WARNING", "⚠️ ไม่พบปืนตกอยู่บนพื้น!", "WARNING")
            end
            return
        end

        local gunContainer = targetPart
        local cur = targetPart.Parent
        while cur and cur ~= Workspace do
            if cur.Name == "GunDrop" then
                gunContainer = cur
                break
            end
            cur = cur.Parent
        end

        local touchParts = getTouchableGunParts(gunContainer)
        if #touchParts == 0 then
            touchParts = { targetPart }
        end

        local originalPos = root.CFrame

        if selectedGunGrabMode == "วาปไปเก็บปืน 0.1 วิ" then
            root.CFrame = targetPart.CFrame * CFrame.new(0, 1.5, 0)
            task.wait(0.03)
            triggerTouchOnParts(root, touchParts)
            task.wait(0.03)
            if root and root.Parent then
                root.CFrame = originalPos
            end
            MeridianCacheStore:Invalidate("GunDropPart")
            grabbed = true
            triggerChristmasToast("SUCCESS", isAutoTrigger and "⚡ [Auto] วาปเก็บปืนสำเร็จ!" or "🎯 [โหมด 1] วาปไปเก็บปืนสำเร็จ!", "SUCCESS")

        elseif selectedGunGrabMode == "วาปปืนเข้าตัว" then
            for _, p in ipairs(touchParts) do
                if p and p.Parent then
                    pcall(function() p.CFrame = root.CFrame * CFrame.new(0, 0, -2) end)
                end
            end
            task.wait(0.02)
            triggerTouchOnParts(root, touchParts)
            MeridianCacheStore:Invalidate("GunDropPart")
            grabbed = true
            triggerChristmasToast("SUCCESS", isAutoTrigger and "⚡ [Auto] ดึงปืนเข้าตัวสำเร็จ!" or "🎯 [โหมด 2] วาปปืนเข้าตัวสำเร็จ!", "SUCCESS")

        elseif selectedGunGrabMode == "ให้ปืนเคลื่อนที่มาหา" then
            task.spawn(function()
                tryCatch("PullGunAsync", function()
                    local startTime = tick()
                    while MeridianValidator:IsLiveInstance(targetPart) and MeridianValidator:IsLiveInstance(root) and (tick() - startTime) < 3 do
                        for _, p in ipairs(touchParts) do
                            if p and p.Parent then
                                pcall(function()
                                    p.CFrame = p.CFrame:Lerp(root.CFrame * CFrame.new(0, 0, -1.5), 0.25)
                                end)
                            end
                        end
                        triggerTouchOnParts(root, touchParts)
                        if (targetPart.Position - root.Position).Magnitude < 3.5 or hasGunInInventory() then
                            break
                        end
                        RunService.RenderStepped:Wait()
                    end
                    triggerTouchOnParts(root, touchParts)
                    MeridianCacheStore:Invalidate("GunDropPart")
                end)
            end)
            grabbed = true
            triggerChristmasToast("SUCCESS", isAutoTrigger and "⚡ [Auto] ดึงปืนวิ่งมาหา!" or "🎯 [โหมด 3] ดึงปืนวิ่งมาหาสำเร็จ!", "SUCCESS")

        elseif selectedGunGrabMode == "มุดดินไปเก็บปืนแล้วกลับจุดเดิม" then
            root.CFrame = targetPart.CFrame + Vector3.new(0, -10, 0)
            task.wait(0.2)
            triggerTouchOnParts(root, touchParts)
            task.wait(0.1)
            if root and root.Parent then
                root.CFrame = originalPos
            end
            MeridianCacheStore:Invalidate("GunDropPart")
            grabbed = true
            triggerChristmasToast("SUCCESS", isAutoTrigger and "⚡ [Auto] มุดดินเก็บปืนสำเร็จ!" or "🎯 [โหมด 4] มุดดินเก็บปืนสำเร็จ!", "SUCCESS")
        end
    end)

    isGrabbingGunNow = false
    if not ok then
        MeridianLogger:Warn("ExecuteGunGrab", tostring(err))
    end
    return grabbed
end

-- ระบบตรวจจับปืนตกอัตโนมัติ (V4.9-v2 Instant Trigger + High-Speed Watchdog)
Workspace.DescendantAdded:Connect(function(desc)
    if autoGrabGunEnabled and desc and desc.Name == "GunDrop" then
        task.spawn(function()
            if autoGrabGunEnabled and not hasGunInInventory() then
                MeridianCacheStore:Invalidate("GunDropPart")
                executeGunGrab(true)
            end
        end)
    end
end)

MeridianAsyncScheduler:SpawnOnce("AutoGrabGunWatchdog", 0.08, function()
    if not autoGrabGunEnabled or isGrabbingGunNow then return end
    if hasGunInInventory() then return end
    local dropPart = MeridianPerformanceGuard:FindFirstGunDrop()
    if dropPart and dropPart.Parent then
        executeGunGrab(true)
    end
end)

addFloatingToggle(tabGun, T.gunGrabBtn, UDim2.new(0.05, 0, 0.2, 0), Color3.fromRGB(255, 140, 0), Color3.fromRGB(255, 165, 0), function()
    executeGunGrab(false)
end)

addToggleButton(tabGun, T.gunAutoGrabToggle, false, function(state)
    autoGrabGunEnabled = state
    if state then
        triggerChristmasToast("SUCCESS", "⚡ เปิดออโต้เก็บปืนทันทีที่ปืนตก!", "SUCCESS")
        if not hasGunInInventory() then
            task.spawn(function() executeGunGrab(true) end)
        end
    else
        triggerChristmasToast("WARNING", "🛑 ปิดออโต้เก็บปืนแล้ว", "WARNING")
    end
end)

local function getBestTarget()
    local bestTarget = nil
    local shortestDist = math.huge
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr.Character:FindFirstChild("Humanoid") then
            if plr.Character.Humanoid.Health > 0 and getRole(plr) == "Knife" then
                local hrp = plr.Character.HumanoidRootPart
                local pos, visible = Camera:WorldToViewportPoint(hrp.Position)
                if visible then
                    local dist = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        bestTarget = plr
                    end
                end
            end
        end
    end
    return bestTarget
end

local CombatEngine = {
    BulletSpeed = 355,      -- ความเร็วกระสุนจำลองในเกม MM2 (V4.9 Tuned)
    MaxRange = 1200,        -- ระยะหวังผลสูงสุด (V4.9 Extended)
    PredictionFactor = 1.20,-- ตัวคูณชดเชยน้ำหนักการเคลื่อนที่
    GravityComp = 0.08      -- ชดเชยแรงโน้มถ่วงระยะไกล
}

local function getAdvancedBestTarget()
    local bestTarget = nil
    local highestScore = -math.huge
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")

            if hum and hrp and hum.Health > 0 and getRole(plr) == "Knife" then
                local dist = (hrp.Position - myRoot.Position).Magnitude
                if dist <= CombatEngine.MaxRange then
                    local pos, visible = Camera:WorldToViewportPoint(hrp.Position)
                    if visible then
                        -- คำนวณคะแนนความน่าจะเป็น (น้ำหนักจากระยะทางและความใกล้กลางจอ)
                        local screenDist = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                        local score = 1000 - (screenDist * 0.7) - (dist * 0.1)

                        if score > highestScore then
                            highestScore = score
                            bestTarget = plr
                        end
                    end
                end
            end
        end
    end
    return bestTarget
end

local function performAdvancedRaycast(origin, targetPos, ignoreList)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    rayParams.FilterDescendantsInstances = ignoreList
    rayParams.IgnoreWater = true

    local direction = targetPos - origin
    local result = Workspace:Raycast(origin, direction, rayParams)

    -- ถ้าไม่มีสิ่งกีดขวางขวางกั้น หรือชนตัวเป้าหมายถือว่าผ่าน
    if not result then return true end
    for _, instance in ipairs(ignoreList) do
        if result.Instance:IsDescendantOf(instance) then
            return true
        end
    end
    return false
end

-- [คงไว้ครบถ้วน] ปุ่มลอยยิงดักหน้า (Aimbot เก่า)
addFloatingToggle(tabGun, T.gunShootBtn, UDim2.new(0.05, 0, 0.35, 0), Color3.fromRGB(239, 68, 68), Color3.fromRGB(255, 140, 0), function()
    tryCatch("GunAimbotShoot", function()
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end

        local tool = char:FindFirstChild("Gun") or char:FindFirstChild("Revolver") or char:FindFirstChild("SheriffGun") or LocalPlayer.Backpack:FindFirstChild("Gun") or LocalPlayer.Backpack:FindFirstChild("Revolver") or LocalPlayer.Backpack:FindFirstChild("SheriffGun")
        if not tool then
            triggerChristmasToast("WARNING", "⚠️ ไม่พบปืนในตัว!", "WARNING")
            return
        end

        if tool.Parent ~= char then
            tool.Parent = char
            RunService.Heartbeat:Wait()
        end

        local remote = tool:FindFirstChild("Shoot")
        local root = char.HumanoidRootPart
        local att = root:FindFirstChild("GunRaycastAttachment")
        if not remote or not att then return end

        local target = getAdvancedBestTarget()
        if not target or not target.Character then
            triggerChristmasToast("WARNING", "🎯 ไม่พบเป้าหมายฆาตกรในระยะล็อก", "WARNING")
            return
        end

        local tChar = target.Character
        local tHead = tChar:FindFirstChild("Head")
        local tTorso = tChar:FindFirstChild("UpperTorso") or tChar:FindFirstChild("HumanoidRootPart")

        if not tHead or not tTorso then return end

        -- เลือกระหว่างหัวหรือลำตัว โดยเน้นจุดที่โล่งที่สุดไม่มีกำแพงบัง
        local targetPart = tTorso
        if performAdvancedRaycast(root.Position, tHead.Position, {char, tChar}) then
            targetPart = tHead -- ถ้าหัวโล่ง เล็งหัวคมๆ
        end

        -- ระบบคำนวณฟิสิกส์วิถีกระสุนขั้นสูง (Advanced Ballistic Prediction)
        local ping = MeridianValidator:ClampNumber(LocalPlayer:GetNetworkPing(), 0, 2, 0.05)
        local distance = (targetPart.Position - root.Position).Magnitude

        -- คำนวณเวลาเดินทางของกระสุน + ชดเชยปิงเครือข่ายแบบไดนามิก
        local timeToTarget = (distance / CombatEngine.BulletSpeed) + (ping * 0.85)

        -- ดึงค่าความเร็วและการเคลื่อนไหว (Velocity & Trajectory Vector)
        local velocity = tChar.HumanoidRootPart.AssemblyLinearVelocity

        -- คำนวณจุดดักหน้าล่วงหน้า (Predictive Vector Interpolation)
        local predictedPosition = targetPart.Position + (Vector3.new(velocity.X, 0, velocity.Z) * timeToTarget * CombatEngine.PredictionFactor)

        -- ตรวจสอบความปลอดภัยสิ่งกีดขวางรอบสุดท้ายก่อนลั่นไก
        if not performAdvancedRaycast(root.Position, predictedPosition, {char, tChar}) then
            triggerChristmasToast("ERROR", "❌ ติดกำแพง/สิ่งกีดขวาง ยิงไม่ผ่าน", "ERROR")
            return
        end

        -- ส่งคำสั่งยิงระยะประชิด/ระยะไกลแบบสมบูรณ์
        remote:FireServer(att.WorldCFrame, CFrame.new(predictedPosition))
        triggerChristmasToast("SUCCESS", "🎯 [Advanced Aimbot] ยิงสำเร็จ", "SUCCESS")
    end)
end)

----------------------------------------------------------------------------------------------------
-- [10.1] ระบบยิงแบบใหม่ (FOV 10 - 1000 + เส้นโยงหัวฆาตรกรอัตโนมัติ + ดักหน้าคำนวณ ความเร็ว/ปิง/FPS)
----------------------------------------------------------------------------------------------------
addHeader(tabGun, T.gunNewShootHead)

local NewShootEngine = registerSubsystem("NewShootEngine", {
    Enabled = false,
    AutoFireInFOV = false,
    LastAutoFireTime = 0,
    AutoFireCooldown = 0.16,
    FOVRadius = MeridianValidator:ClampNumber(HubConfig.FOVRadius, 10, 1000, 150),
    LockedMurderer = nil,
    LastTargetVel = Vector3.zero,
    TargetAccel = Vector3.zero,
    LastSampleTime = 0
})

-- สร้างวงกลม FOV กลางหน้าจอ (รองรับทั้ง UI Frame เพื่อความเสถียร 100% บนมือถือ และเส้นโยงหัวฆาตรกร)
local FovCircleFrame = Instance.new("Frame")
FovCircleFrame.Name = "NewShootFovCircle"
FovCircleFrame.Parent = NewShootFovGui
FovCircleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircleFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
FovCircleFrame.Size = UDim2.new(0, NewShootEngine.FOVRadius * 2, 0, NewShootEngine.FOVRadius * 2)
FovCircleFrame.BackgroundTransparency = 1
FovCircleFrame.Visible = false
FovCircleFrame.ZIndex = 30

local FovCircleCorner = Instance.new("UICorner")
FovCircleCorner.CornerRadius = UDim.new(1, 0)
FovCircleCorner.Parent = FovCircleFrame

local FovCircleStroke = Instance.new("UIStroke")
FovCircleStroke.Color = Color3.fromRGB(255, 140, 0)
FovCircleStroke.Thickness = 2
FovCircleStroke.Transparency = 0.15
FovCircleStroke.Parent = FovCircleFrame

-- สร้างเส้นโยงจากจุดกึ่งกลาง FOV ไปที่หัวของฆาตรกรอัตโนมัติ (ใช้ทั้ง GUI Line Frame และ Drawing Line สำรองให้ชัวร์ทุกตัวรัน)
local HeadLockLineFrame = Instance.new("Frame")
HeadLockLineFrame.Name = "MurdererHeadLockLine"
HeadLockLineFrame.Parent = NewShootFovGui
HeadLockLineFrame.AnchorPoint = Vector2.new(0.5, 0.5)
HeadLockLineFrame.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
HeadLockLineFrame.BorderSizePixel = 0
HeadLockLineFrame.Size = UDim2.new(0, 0, 0, 2)
HeadLockLineFrame.Visible = false
HeadLockLineFrame.ZIndex = 31

local HeadLockDot = Instance.new("Frame")
HeadLockDot.Name = "MurdererHeadLockDot"
HeadLockDot.Parent = NewShootFovGui
HeadLockDot.AnchorPoint = Vector2.new(0.5, 0.5)
HeadLockDot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
HeadLockDot.Size = UDim2.new(0, 8, 0, 8)
HeadLockDot.Visible = false
HeadLockDot.ZIndex = 32
Instance.new("UICorner", HeadLockDot).CornerRadius = UDim.new(1, 0)

local drawingHeadLine = nil
pcall(function()
    if Drawing and Drawing.new then
        drawingHeadLine = Drawing.new("Line")
        drawingHeadLine.Thickness = 2
        drawingHeadLine.Color = Color3.fromRGB(239, 68, 68)
        drawingHeadLine.Transparency = 0.9
        drawingHeadLine.Visible = false
    end
end)

local function hideNewShootVisuals()
    FovCircleFrame.Visible = false
    HeadLockLineFrame.Visible = false
    HeadLockDot.Visible = false
    if drawingHeadLine then
        pcall(function() drawingHeadLine.Visible = false end)
    end
end

-- ค้นหาเฉพาะผู้เล่นที่เป็น "ฆาตรกร (Knife)" เท่านั้น และหัวอยู่ในวง FOV (ห้ามตรวจผู้เล่นทั่วไปหรือนายอำเภอเด็ดขาด)
local function findMurdererInsideFOV()
    local viewportSize = Camera.ViewportSize
    local screenCenter = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5)
    local bestMurderer = nil
    local bestHeadPart = nil
    local bestScreenPos = nil
    local closestScreenDist = NewShootEngine.FOVRadius

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            -- ตรวจเฉพาะฆาตรกร (Knife) เท่านั้น ผู้เล่นอื่นห้ามตรวจ
            if getRole(plr) == "Knife" then
                local char = plr.Character
                if char and char.Parent then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    local head = char:FindFirstChild("Head")
                    if hum and head and hum.Health > 0 then
                        local headViewportPos, isOnScreen = Camera:WorldToViewportPoint(head.Position)
                        if isOnScreen and headViewportPos.Z > 0 then
                            local screenPoint = Vector2.new(headViewportPos.X, headViewportPos.Y)
                            local distFromCenter = (screenPoint - screenCenter).Magnitude
                            if distFromCenter <= closestScreenDist then
                                closestScreenDist = distFromCenter
                                bestMurderer = plr
                                bestHeadPart = head
                                bestScreenPos = screenPoint
                            end
                        end
                    end
                end
            end
        end
    end

    return bestMurderer, bestHeadPart, bestScreenPos
end

-- คำนวณจุดยิงดักหน้าหัวฆาตรกรแบบความแม่นยำสูงสุด (เช็กความเร็ว, ความเร่ง, ปิง, หน่วง FPS และสิ่งกีดขวาง)
local function computePrecisionHeadPrediction(myRoot, targetChar, targetHead)
    local now = os.clock()
    local hrp = targetChar:FindFirstChild("HumanoidRootPart") or targetHead
    local rawVel = hrp.AssemblyLinearVelocity

    -- คำนวณความเร่ง (Acceleration) จากความต่างความเร็วเพื่อรองรับจังหวะเปลี่ยนทิศหรือกระโดด
    local dtSample = now - NewShootEngine.LastSampleTime
    if dtSample > 0.005 and dtSample < 0.5 then
        local instantAccel = (rawVel - NewShootEngine.LastTargetVel) / dtSample
        NewShootEngine.TargetAccel = NewShootEngine.TargetAccel:Lerp(instantAccel, 0.35)
    else
        NewShootEngine.TargetAccel = Vector3.zero
    end
    NewShootEngine.LastTargetVel = rawVel
    NewShootEngine.LastSampleTime = now

    -- ดึงค่าความหน่วงจริงของเครือข่าย (Ping) และเฟรมเรต (FPS Frame Delay)
    local rawPing = 0.05
    pcall(function() rawPing = LocalPlayer:GetNetworkPing() end)
    local pingSec = MeridianValidator:ClampNumber(rawPing, 0.005, 1.5, 0.05)

    local safeFps = MeridianValidator:ClampNumber(currentFpsDisplay, 10, 240, 60)
    local frameDelaySec = 1 / safeFps -- ชดเชยความหน่วงต่อเฟรมของเครื่อง

    local distance = (targetHead.Position - myRoot.Position).Magnitude
    local effectiveBulletSpeed = CombatEngine.BulletSpeed

    -- เวลารวมที่กระสุนจะไปถึงหัวเป้าหมาย = เวลาเดินทางกระสุน + ชดเชยปิง + ชดเชยหน่วง FPS (1.5 เฟรม)
    local totalLeadTime = (distance / effectiveBulletSpeed) + (pingSec * 1.05) + (frameDelaySec * 1.5)

    -- แยกองค์ประกอบความเร็วแนวราบและแนวดิ่ง (ลดการดีดเกินจริงตอนกระโดด)
    local horizVel = Vector3.new(rawVel.X, 0, rawVel.Z)
    local vertVel = Vector3.new(0, rawVel.Y * 0.65, 0)
    local horizAccel = Vector3.new(NewShootEngine.TargetAccel.X, 0, NewShootEngine.TargetAccel.Z)

    -- สูตรจลนศาสตร์ V4.9: d = v*t + 0.5*a*t^2 + ชดเชยแรงโน้มถ่วงระยะไกล
    local gravityOffset = Vector3.new(0, (distance / 250) * CombatEngine.GravityComp, 0)
    local predictedHeadPos = targetHead.Position
        + ((horizVel + vertVel) * totalLeadTime)
        + (0.5 * horizAccel * (totalLeadTime * totalLeadTime) * 0.45)
        + gravityOffset

    return predictedHeadPos, pingSec, safeFps, rawVel.Magnitude
end

-- สั่งยิงเข้าหัวฆาตรกรทันทีเมื่อกดปุ่มลอย "ยิงแบบใหม่" หรือเมื่อโหมด Auto FOV ทำงาน
local function executeNewFovHeadshot(isAutoFire)
    local didShoot = false
    tryCatch("ExecuteNewFovHeadshot", function()
        if not NewShootEngine.Enabled and not isAutoFire then
            triggerChristmasToast("WARNING", "⚠️ กรุณาเปิดฟังก์ชัน ยิงแบบใหม่ ก่อน!", "WARNING")
            return
        end

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not char:FindFirstChild("HumanoidRootPart") or not hum or hum.Health <= 0 then
            if not isAutoFire then
                triggerChristmasToast("ERROR", "❌ ไม่พบตัวละครของคุณ", "ERROR")
            end
            return
        end

        local tool = char:FindFirstChild("Gun")
            or char:FindFirstChild("Revolver")
            or char:FindFirstChild("SheriffGun")
            or LocalPlayer.Backpack:FindFirstChild("Gun")
            or LocalPlayer.Backpack:FindFirstChild("Revolver")
            or LocalPlayer.Backpack:FindFirstChild("SheriffGun")

        if not tool then
            if not isAutoFire then
                triggerChristmasToast("WARNING", "⚠️ ไม่พบปืนในตัว!", "WARNING")
            end
            return
        end

        -- ค้นหาฆาตรกรที่อยู่ในวง FOV เท่านั้น (ไม่ตรวจผู้เล่นอื่น)
        local murderer, headPart = findMurdererInsideFOV()
        if not murderer or not murderer.Character or not headPart then
            if not isAutoFire then
                triggerChristmasToast("WARNING", "🎯 ไม่พบฆาตรกรในวง FOV!", "WARNING")
            end
            return
        end

        local root = char.HumanoidRootPart
        local tChar = murderer.Character
        local predictedHeadPos, pingSec, safeFps, targetSpeed = computePrecisionHeadPrediction(root, tChar, headPart)

        -- เช็กสิ่งกีดขวางทั้งจุดหัวจริงและจุดดักหน้า (ถ้าติดกำแพงจะไม่ยิงเปลืองคูลดาวน์)
        local finalAimPos = predictedHeadPos
        if not performAdvancedRaycast(root.Position, predictedHeadPos, {char, tChar}) then
            if performAdvancedRaycast(root.Position, headPart.Position, {char, tChar}) then
                finalAimPos = headPart.Position
            else
                if not isAutoFire then
                    triggerChristmasToast("ERROR", "❌ ฆาตรกรอยู่หลังกำแพง ยิงไม่ผ่าน!", "ERROR")
                end
                return
            end
        end

        if tool.Parent ~= char then
            tool.Parent = char
            RunService.Heartbeat:Wait()
        end

        local remote = tool:FindFirstChild("Shoot")
        local att = root:FindFirstChild("GunRaycastAttachment")
        if not remote then
            if not isAutoFire then
                triggerChristmasToast("ERROR", "❌ ไม่พบ Remote ยิงปืน", "ERROR")
            end
            return
        end

        local originCFrame = att and att.WorldCFrame or CFrame.new(root.Position + Vector3.new(0, 1.5, 0))
        remote:FireServer(originCFrame, CFrame.new(finalAimPos))
        didShoot = true

        triggerChristmasToast(
            "SUCCESS",
            string.format("%s ยิงหัว %s! (Vel:%.0f | Ping:%dms | FPS:%d)", isAutoFire and "⚡ [Auto FOV]" or "🎯", murderer.Name, targetSpeed, math.floor(pingSec * 1000), safeFps),
            "SUCCESS"
        )
    end)
    return didShoot
end

-- อัปเดตวง FOV, เส้นโยงหัวฆาตรกร และระบบออโต้ยิงดักหน้าเมื่อเป้าหมายอยู่ในวง FOV
RunService.RenderStepped:Connect(function()
    local shouldShowFov = NewShootEngine.Enabled or NewShootEngine.AutoFireInFOV
    if not shouldShowFov then
        if FovCircleFrame.Visible or HeadLockLineFrame.Visible then
            hideNewShootVisuals()
        end
        return
    end

    safeExec("NewShootFovRenderStep", function()
        local viewportSize = Camera.ViewportSize
        local centerX = viewportSize.X * 0.5
        local centerY = viewportSize.Y * 0.5
        local diameter = NewShootEngine.FOVRadius * 2

        FovCircleFrame.Position = UDim2.new(0, centerX, 0, centerY)
        FovCircleFrame.Size = UDim2.new(0, diameter, 0, diameter)
        FovCircleFrame.Visible = true

        local murderer, headPart, headScreenPos = findMurdererInsideFOV()
        NewShootEngine.LockedMurderer = murderer

        if murderer and headPart and headScreenPos then
            -- เปลี่ยนสีขอบ FOV เป็นสีแดงเข้มเมื่อมีฆาตรกรเข้ามาในวง
            FovCircleStroke.Color = Color3.fromRGB(239, 68, 68)

            -- โยงเส้นจากจุดกึ่งกลาง FOV ไปที่หัวของฆาตรกรอัตโนมัติ
            local dx = headScreenPos.X - centerX
            local dy = headScreenPos.Y - centerY
            local lineLen = math.sqrt(dx * dx + dy * dy)
            local midX = (centerX + headScreenPos.X) * 0.5
            local midY = (centerY + headScreenPos.Y) * 0.5
            local angleDeg = math.deg(math.atan2(dy, dx))

            HeadLockLineFrame.Position = UDim2.new(0, midX, 0, midY)
            HeadLockLineFrame.Size = UDim2.new(0, lineLen, 0, 2)
            HeadLockLineFrame.Rotation = angleDeg
            HeadLockLineFrame.Visible = true

            HeadLockDot.Position = UDim2.new(0, headScreenPos.X, 0, headScreenPos.Y)
            HeadLockDot.Visible = true

            if drawingHeadLine then
                pcall(function()
                    drawingHeadLine.From = Vector2.new(centerX, centerY)
                    drawingHeadLine.To = headScreenPos
                    drawingHeadLine.Visible = true
                end)
            end

            -- โหมด 2: ออโต้ยิงดักหน้าอัตโนมัติเฉพาะตอนฆาตรกรอยู่ในวง FOV และไม่ติดกำแพง
            if NewShootEngine.AutoFireInFOV and hasGunInInventory() then
                local now = os.clock()
                if (now - NewShootEngine.LastAutoFireTime) >= NewShootEngine.AutoFireCooldown then
                    NewShootEngine.LastAutoFireTime = now
                    task.spawn(function()
                        executeNewFovHeadshot(true)
                    end)
                end
            end
        else
            FovCircleStroke.Color = Color3.fromRGB(255, 140, 0)
            HeadLockLineFrame.Visible = false
            HeadLockDot.Visible = false
            if drawingHeadLine then
                pcall(function() drawingHeadLine.Visible = false end)
            end
        end
    end)
end)

-- ปุ่มเปิด/ปิด "ยิงแบบใหม่" พร้อมสร้างปุ่มลอย "ยิงแบบใหม่" และวง FOV
addFloatingToggle(
    tabGun,
    T.gunNewShootToggle,
    UDim2.new(0.05, 0, 0.50, 0),
    Color3.fromRGB(168, 85, 247),
    Color3.fromRGB(239, 68, 68),
    function()
        executeNewFovHeadshot(false)
    end,
    function(isEnabled)
        NewShootEngine.Enabled = isEnabled
        if not isEnabled and not NewShootEngine.AutoFireInFOV then
            NewShootEngine.LockedMurderer = nil
            hideNewShootVisuals()
        end
    end
)

-- ปุ่มเปิด/ปิดโหมด 2: ออโต้ยิงดักหน้าอัตโนมัติเฉพาะตอนฆาตรกรอยู่ในวง FOV
addToggleButton(tabGun, T.gunAutoFovShootToggle, false, function(state)
    NewShootEngine.AutoFireInFOV = state
    if state then
        triggerChristmasToast("SUCCESS", "⚡ เปิดออโต้ยิงดักหน้าในวง FOV!", "SUCCESS")
    else
        if not NewShootEngine.Enabled then
            NewShootEngine.LockedMurderer = nil
            hideNewShootVisuals()
        end
        triggerChristmasToast("WARNING", "🛑 ปิดออโต้ยิงในวง FOV แล้ว", "WARNING")
    end
end)

-- ตัวปรับขนาด FOV ในตัว UI ตั้งแต่ 10 ถึง 1000
addSlider(tabGun, T.gunNewShootFov, 10, 1000, NewShootEngine.FOVRadius, function(val)
    local clampedFov = MeridianValidator:ClampNumber(val, 10, 1000, 150)
    NewShootEngine.FOVRadius = clampedFov
    HubConfig.FOVRadius = clampedFov
    FovCircleFrame.Size = UDim2.new(0, clampedFov * 2, 0, clampedFov * 2)
    triggerChristmasToast("SUCCESS", "🎯 ปรับขนาด FOV เป็น " .. tostring(clampedFov), "SUCCESS")
end)

----------------------------------------------------------------------------------------------------
-- 4. ฆาตกร (Hitbox & Mass Kill Overdrive)
local tabMurder = createTabContent(T.tabMurder)
addHeader(tabMurder, T.murdHead)

local hitboxEnabled = false
local hitboxSize = 12

local function resetAllHitboxes()
    safeExec("ResetAllHitboxes", function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local enemyRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                if enemyRoot then
                    enemyRoot.Size = Vector3.new(2, 2, 1)
                    enemyRoot.Transparency = 1
                    enemyRoot.CanCollide = false
                end
            end
        end
    end)
end

addToggleWithInput(tabMurder, T.murdHitbox, 12, function(state, value)
    hitboxEnabled = state
    hitboxSize = value
    HubConfig.HitboxSize = value
    if not state then
        resetAllHitboxes()
    end
end)

RunService.RenderStepped:Connect(function()
    if not hitboxEnabled then return end
    safeExec("HitboxExtenderRenderStep", function()
        local clampedSize = MeridianValidator:ClampNumber(hitboxSize, 1, 200, 12)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local enemyRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                if enemyRoot and hum and hum.Health > 0 then
                    enemyRoot.Size = Vector3.new(clampedSize, clampedSize, clampedSize)
                    enemyRoot.Transparency = 0.78
                    enemyRoot.BrickColor = BrickColor.new("Really red")
                    enemyRoot.Material = Enum.Material.Neon
                    enemyRoot.CanCollide = false
                end
            end
        end
    end)
end)

addHeader(tabMurder, T.murdMassHead)

local lastKnifeSlashTick = 0
local function pullPlayers()
    safeExec("PullPlayersAction", function()
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local knife = char:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife")
        if not knife then return end
        if knife.Parent ~= char then knife.Parent = char end

        local now = os.clock()
        if (now - lastKnifeSlashTick) >= 0.25 then
            lastKnifeSlashTick = now
            pcall(function() knife:Activate() end)
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                if hum and targetRoot and hum.Health > 0 then
                    targetRoot.AssemblyLinearVelocity = Vector3.zero
                    targetRoot.CFrame = root.CFrame * CFrame.new(0, 0, -2.8)
                    if firetouchinterest then
                        local handle = knife:FindFirstChild("Handle")
                        if handle and handle:IsA("BasePart") then
                            pcall(function()
                                firetouchinterest(handle, targetRoot, 0)
                                firetouchinterest(handle, targetRoot, 1)
                            end)
                        end
                    end
                end
            end
        end
    end)
end

local autoKillState = false
addToggleButton(tabMurder, T.murdKillAll, false, function(state)
    if state then pullPlayers() end
end)
addToggleButton(tabMurder, T.murdAutoKill, false, function(state)
    autoKillState = state
end)

RunService.RenderStepped:Connect(function()
    if not autoKillState then return end
    safeExec("AutoKillRenderStep", function()
        local char = LocalPlayer.Character
        if not char then return end
        local knife = char:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife")
        if knife then pullPlayers() end
    end)
end)


-- 5. วาร์ป
local tabTeleport = createTabContent(T.tabTeleport)
addHeader(tabTeleport, T.tpHead)

local function getSheriff()
    for _, plr in ipairs(Players:GetPlayers()) do
        if getRole(plr) == "Gun" then return plr end
    end
end

local function getMurderer()
    for _, plr in ipairs(Players:GetPlayers()) do
        if getRole(plr) == "Knife" then return plr end
    end
end

local function teleportTo(plr)
    safeExec("TeleportToPlayer", function()
        if plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local myChar = LocalPlayer.Character
            if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                myChar.HumanoidRootPart.CFrame = plr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            end
        end
    end)
end

addButton(tabTeleport, T.tpSheriff, function()
    local sheriff = getSheriff()
    if sheriff then teleportTo(sheriff) else triggerChristmasToast("WARNING", "⚠️ ไม่พบนายอำเภอ", "WARNING") end
end)

addButton(tabTeleport, T.tpMurder, function()
    local murderer = getMurderer()
    if murderer then teleportTo(murderer) else triggerChristmasToast("WARNING", "⚠️ ไม่พบฆาตกร", "WARNING") end
end)

addHeader(tabTeleport, T.tpFriendHead)

local selectedPlayer = nil
local function getPlayerList()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then table.insert(list, plr.Name) end
    end
    return list
end

local playerDropdown = addDropdown(tabTeleport, T.tpDropdown, getPlayerList(), "None", function(value)
    selectedPlayer = value
end)

addButton(tabTeleport, T.tpButton, function()
    if not selectedPlayer then return end
    safeExec("TeleportToDropdownPlayer", function()
        local target = Players:FindFirstChild(selectedPlayer)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local myChar = LocalPlayer.Character
            if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                myChar.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(2, 0, 0)
            end
        end
    end)
end)

Players.PlayerAdded:Connect(function() playerDropdown:Refresh(getPlayerList()) end)
Players.PlayerRemoving:Connect(function() playerDropdown:Refresh(getPlayerList()) end)


-- 6. ฟาร์มของขวัญ (เสถียรสุดขีด)
local tabFarm = createTabContent(T.tabFarm)
addHeader(tabFarm, T.farmHead)
addParagraph(tabFarm, T.farmWarnTitle, T.farmWarnDesc)

local flying = false
local autoReset = false
local flyMode = "ปกติ"
local flySpeed = 16
local collectedCoins = {}
local startedCollecting = false

addSlider(tabFarm, T.farmSpeed, 1, 26, 16, function(v)
    flySpeed = v
    HubConfig.FlySpeed = v
end)
addDropdown(tabFarm, T.farmMode, {"ปกติ", "นอนคว่ำ"}, "ปกติ", function(v)
    flyMode = v
    HubConfig.FlyMode = v
end)
addToggleButton(tabFarm, T.farmReset, false, function(v) autoReset = v end)

local function getChar()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function noclipLoop(char)
    task.spawn(function()
        tryCatch("FarmNoclipLoop", function()
            while flying and MeridianValidator:IsLiveInstance(char) do
                for _, v in ipairs(char:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
                RunService.Stepped:Wait()
            end
        end)
    end)
end

local function restore()
    safeExec("FarmRestoreCharacter", function()
        local char = getChar()
        local hum = char:WaitForChild("Humanoid")
        local hrp = char:WaitForChild("HumanoidRootPart")
        hum.PlatformStand = false
        hrp.AssemblyLinearVelocity = Vector3.zero
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = true end
        end
    end)
end

local function getNearestCoin(root)
    if not MeridianValidator:IsLiveInstance(root) then return nil end
    local nearest = nil
    local dist = math.huge
    local scanned = 0

    for _, v in ipairs(Workspace:GetDescendants()) do
        scanned = scanned + 1
        if v.Name == "Coin_Server" and v:IsA("BasePart") and v:FindFirstChild("TouchInterest") and not collectedCoins[v] and not v:GetAttribute("Collected") then
            local d = (root.Position - v.Position).Magnitude
            if d < dist then
                dist = d
                nearest = v
            end
        end
        if scanned >= MeridianPerformanceGuard.MaxWorkspaceScanPerTick then
            break
        end
    end
    return nearest
end

local function flyTo(targetPart)
    tryCatch("FarmFlyToTarget", function()
        local char = getChar()
        local hrp = char:WaitForChild("HumanoidRootPart")
        local hum = char:WaitForChild("Humanoid")
        hum.PlatformStand = true
        local timeout = tick() + 8
        local safeSpeed = MeridianValidator:ClampNumber(flySpeed, 1, 26, 16)

        while flying and MeridianValidator:IsLiveInstance(char) and MeridianValidator:IsLiveInstance(targetPart) do
            if tick() > timeout then break end
            if targetPart:GetAttribute("Collected") or not targetPart:FindFirstChild("TouchInterest") then break end

            local targetPos = targetPart.Position
            if flyMode == "นอนคว่ำ" then targetPos = targetPos - Vector3.new(0, 2.5, 0) end

            local delta = targetPos - hrp.Position
            local mag = delta.Magnitude
            if mag < 2.2 then
                if firetouchinterest then
                    pcall(function()
                        firetouchinterest(hrp, targetPart, 0)
                        firetouchinterest(hrp, targetPart, 1)
                    end)
                end
                break
            end

            local dir = delta.Unit
            hrp.AssemblyLinearVelocity = dir * safeSpeed
            local lookAt = CFrame.new(hrp.Position, targetPos)
            if flyMode == "นอนคว่ำ" then
                hrp.CFrame = lookAt * CFrame.Angles(math.rad(-90), 0, 0)
            else
                hrp.CFrame = lookAt
            end

            RunService.RenderStepped:Wait()
        end
        if MeridianValidator:IsLiveInstance(hrp) then
            hrp.AssemblyLinearVelocity = Vector3.zero
        end
        collectedCoins[targetPart] = true
        startedCollecting = true
    end)
end

addToggleButton(tabFarm, T.farmToggle, false, function(state)
    flying = state
    collectedCoins = {}
    startedCollecting = false

    if not state then
        restore()
        return
    end
    local char = getChar()

    noclipLoop(char)
    task.spawn(function()
        while flying do
            local ok = tryCatch("ChristmasFarmCycle", function()
                local currentChar = getChar()
                local root = currentChar:WaitForChild("HumanoidRootPart", 5)
                if not root then return end
                local coin = getNearestCoin(root)
                if coin then
                    flyTo(coin)
                else
                    if autoReset and startedCollecting then
                        if currentChar then currentChar:BreakJoints() end
                        task.wait(2)
                        startedCollecting = false
                    end
                    task.wait(0.1)
                end
            end)
            if not ok then task.wait(0.5) end
        end
    end)
end)

addHeader(tabFarm, T.farmSecHead)
local antiAfkEnabled = true
addToggleButton(tabFarm, T.farmAntiAfk, true, function(state)
    antiAfkEnabled = state
end)

-- ลูปป้องกัน AFK แบบ Async พร้อมสวิตช์ควบคุมสถานะ
MeridianAsyncScheduler:SpawnOnce("AntiAfkLoop", 60, function()
    if not antiAfkEnabled then return end
    safeExec("AntiAfkPulse", function()
        local VirtualUser = game:GetService("VirtualUser")
        VirtualUser:Button2Down(Vector2.new(0, 0), Camera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0, 0), Camera.CFrame)
    end)
end)


-- 7. บันทึกอัพเดท (Update Log Tab)
local tabUpdate = createTabContent(T.tabUpdate)
addHeader(tabUpdate, T.upHead)
addParagraph(tabUpdate, T.up1Title, T.up1Desc)
addParagraph(tabUpdate, T.up2Title, T.up2Desc)
addParagraph(tabUpdate, T.up3Title, T.up3Desc)


-- 8. ตั้งค่า (Config Manager Tab)
local tabConfig = createTabContent(T.tabConfig)
addHeader(tabConfig, T.cfgHead)

addButton(tabConfig, T.cfgSave, function()
    saveConfig()
    triggerChristmasToast("SUCCESS", "💾 บันทึกการตั้งค่าสำเร็จ!", "SUCCESS")
end)

addButton(tabConfig, T.cfgReset, function()
    safeExec("ResetConfigFile", function()
        if delfile and isfile(CONFIG_FILE) then delfile(CONFIG_FILE) end
        MeridianCacheStore:Invalidate(nil)
        MeridianLogger:Info("Config", "Reset configuration file")
    end)
    triggerChristmasToast("WARNING", "♻️ รีเซ็ตค่าเริ่มต้นสำเร็จ!", "WARNING")
end)


-- 9. วิธีใช้งาน (User Guide Tab)
local tabGuide = createTabContent(T.tabGuide)
addHeader(tabGuide, T.guHead)
addParagraph(tabGuide, T.gu1Title, T.gu1Desc)
addParagraph(tabGuide, T.gu2Title, T.gu2Desc)
addParagraph(tabGuide, T.gu3Title, T.gu3Desc)

Pages[T.tabMain].Visible = true
TabButtons[T.tabMain].BackgroundColor3 = Color3.fromRGB(255, 140, 0)
TabButtons[T.tabMain].TextColor3 = Color3.fromRGB(15, 10, 20)
PrimaryWindowFrame.Visible = true

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- [11] Widget แสดง ปิง และ FPS (สไตล์ SAKURA 10-LAYER)
----------------------------------------------------------------------------------------------------
local StatsWidget = sakuraMake("TextButton", {
	Name = "MeridianStatsWidget",
	BackgroundColor3 = SakuraTheme.panel,
	BackgroundTransparency = 0.14,
	Position = UDim2.new(0.76, 0, 0.08, 0),
	Size = UDim2.fromOffset(182, 34),
	Font = Enum.Font.GothamBold,
	Text = "✿ ปิง: 0 ms | FPS: 0",
	TextColor3 = SakuraTheme.cyan,
	TextSize = 11,
	Active = true,
	Draggable = true,
	ZIndex = 25,
}, RootContainerNode)
sakuraCorner(StatsWidget, 12)
sakuraStroke(StatsWidget, SakuraTheme.pink, 1.5, 0.2)

MeridianAsyncScheduler:SpawnOnce("StatsWidgetUpdater", 0.25, function()
	safeExec("StatsWidgetTick", function()
		local pingVal = 0
		pcall(function() pingVal = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)
		StatsWidget.Text = string.format("✿ ปิง: %d ms | FPS: %d", pingVal, currentFpsDisplay)
	end)
end)

----------------------------------------------------------------------------------------------------
-- [12] ปุ่มลอยเปิด/ปิด UI หลัก (Toggle Hub Button + ย่อหน้าต่าง)
----------------------------------------------------------------------------------------------------
local ToggleHubGui = sakuraMake("ScreenGui", {
	Name = "MeridianToggleHubGui",
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 130,
}, nil)
attachGuiParentSafe(ToggleHubGui)

local HubFloatBtn = sakuraMake("TextButton", {
	Name = "HubFloatBtn",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 22, 1, -22),
	Size = UDim2.fromOffset(176, 48),
	BackgroundColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold,
	Text = "🎄 + Meridian Hub",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 12,
	AutoButtonColor = false,
	Active = true,
	Draggable = true,
	ZIndex = 200,
	Visible = false,
}, ToggleHubGui)
sakuraCorner(HubFloatBtn, 16)
sakuraGradient(HubFloatBtn, SakuraTheme.pink, SakuraTheme.purple, 45)
sakuraStroke(HubFloatBtn, SakuraTheme.cyan, 2, 0.1)

local function setMenuVisible(show)
	isMenuOpenState = show and true or false
	if isMenuOpenState then
		isMinimizedState = false
		MinimizeWindowButton.Text = "—"
		LeftProfileSidebar.Visible = true
		PagesContainer.Visible = true
		PrimaryWindowFrame.Visible = true
		PrimaryWindowFrame.Size = UDim2.fromOffset(FULL_SIZE.X, FULL_SIZE.Y)
		mainScale.Scale = 0.85
		sakuraTw(mainScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		sakuraTw(PrimaryWindowFrame, 0.25, { BackgroundTransparency = 0.05 })
		HubFloatBtn.Visible = false
	else
		sakuraTw(mainScale, 0.2, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		sakuraTw(PrimaryWindowFrame, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.2, function()
			if not isMenuOpenState then
				PrimaryWindowFrame.Visible = false
				HubFloatBtn.Visible = true
			end
		end)
	end
end

MinimizeWindowButton.MouseButton1Click:Connect(function()
	isMinimizedState = not isMinimizedState
	MinimizeWindowButton.Text = isMinimizedState and "▢" or "—"
	LeftProfileSidebar.Visible = not isMinimizedState
	PagesContainer.Visible = not isMinimizedState
	sakuraTw(PrimaryWindowFrame, 0.3, {
		Size = UDim2.fromOffset(FULL_SIZE.X, isMinimizedState and HEADER_H or FULL_SIZE.Y)
	})
end)

HubFloatBtn.MouseButton1Click:Connect(function()
	setMenuVisible(true)
	triggerChristmasToast("SUCCESS", T.showUIToast, "SUCCESS")
end)

HideWindowButton.MouseButton1Click:Connect(function()
	setMenuVisible(false)
	triggerChristmasToast("WARNING", T.hideUIToast, "WARNING")
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setMenuVisible(not isMenuOpenState)
	end
end)

MeridianLogger:Info("Bootstrap", "MERIDIAN HUB: Sakura 10-Layer UI + V4.9 Apex Loaded Successfully!")
print("MERIDIAN HUB: Sakura 10-Layer UI + V4.9 Apex Loaded Successfully!")

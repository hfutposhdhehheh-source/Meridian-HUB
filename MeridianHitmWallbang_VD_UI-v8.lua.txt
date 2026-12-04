-- Meridian Hub - HITM NPC Wallbang & High-Accuracy Silent Aim (VD_UI Integrated v3)
-- ปุ่มเปิด UI แต่ละหน้าต่างอยู่ด้านบนตรงกลาง (Top Center Dock)
-- เมนูและปุ่มควบคุมภาษาไทยทั้งหมด พร้อมฟังก์ชันที่ใช้งานได้จริงครบทุกหมวดและไม่ค้างรอ Remote

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- 0. ค้นหา HITM Remotes แบบไม่ค้าง (Non-blocking)
-- ==========================================
local hitmFolder = ReplicatedStorage:FindFirstChild("HITM")
local remotes = hitmFolder and hitmFolder:FindFirstChild("Remotes")
local actionRemote = remotes and remotes:FindFirstChild("Action")
local fireRemote = remotes and remotes:FindFirstChild("Fire")
local remotesReady = (actionRemote ~= nil and fireRemote ~= nil)

if not remotesReady then
	task.spawn(function()
		local folder = hitmFolder or ReplicatedStorage:FindFirstChild("HITM", true)
		if not folder then
			folder = ReplicatedStorage:WaitForChild("HITM", 15)
		end
		if folder then
			local rem = folder:FindFirstChild("Remotes") or folder:WaitForChild("Remotes", 10)
			if rem then
				actionRemote = actionRemote or rem:FindFirstChild("Action")
				fireRemote = fireRemote or rem:FindFirstChild("Fire")
				remotesReady = (actionRemote ~= nil and fireRemote ~= nil)
			end
		end
	end)
end

-- ==========================================
-- 1. การตั้งค่าหลัก (Configuration)
-- ==========================================
local Config = {
	-- เล็งและยิง
	SilentAim = true,
	Wallbang = true, -- ไม่กรองสิ่งกีดขวาง ทำให้จับหัว NPC หลังกำแพงได้
	AutoFire = false, -- ยิงเข้าหัว NPC ในวงอัตโนมัติ
	FireDelay = 0.14, -- เว้นระยะยิงต่อรอบ (วินาที)
	BurstCount = 2, -- จำนวนยิงซ้ำต่อรอบ (1-5)
	AimPartMode = "Head", -- "Head", "HumanoidRootPart", "SmartHead"
	MaxDistance = 750,
	Arg2Value = false,
	SkyDropMode = true, -- ยิงขึ้นฟ้าและกระสุนตกใส่หัว NPC
	SkyHeight = 145, -- ความสูงจุดโค้งบนฟ้า (Studs)
	DropStages = 3, -- จำนวนจุดโค้งบนฟ้าก่อนตกใส่หัว (2-5)
	DropSpread = 1.2, -- ระยะกระจายรอบหัวเป้าหมาย (Studs)
	SkyArc3D = true, -- แสดงเส้นวิถีโค้ง 3 มิติพุ่งขึ้นฟ้าและตกใส่หัว
	ArcDuration = 1.25, -- ระยะเวลาคงอยู่ของเส้นวิถีโค้ง 3 มิติ (วินาที)
	KillAura = false, -- โจมตี/ยิง NPC ที่เข้ามาในระยะออร่ารอบตัวอัตโนมัติ
	KillAuraRadius = 45, -- รัศมีวง Kill Aura รอบตัวผู้เล่น (Studs)
	KillAuraVisual = true, -- แสดงวงออร่า 3 มิติรอบตัวผู้เล่น

	-- การมองเห็นและ FOV
	ShowFOV = true,
	FOVRadius = 170,
	Tracer = true,
	HighlightNPC = true,
	NameESP = true,
	FullBright = false,
	NoFog = false,

	-- การเคลื่อนที่
	SpeedEnabled = false,
	WalkSpeed = 32,
	JumpPowerEnabled = false,
	JumpPower = 70,
	InfiniteJump = false,
	NoClip = false,
}

local State = {
	IsMinimized = false,
	CachedNPCs = {},
	CurrentTargetHead = nil,
	HighlightFolder = nil,
	ActiveHighlights = {},
	NameTagFolder = nil,
	ActiveNameTags = {},
	LastFireTime = 0,
	LastKillAuraTime = 0,
	AuraPart = nil,
	SavedLighting = {
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		GlobalShadows = Lighting.GlobalShadows,
		FogEnd = Lighting.FogEnd,
	},
}

-- ล้างของเก่าเมื่อรันซ้ำ
for _, name in ipairs({ "MeridianHitmSilentGui", "VD_UI_Host" }) do
	if playerGui:FindFirstChild(name) then
		playerGui[name]:Destroy()
	end
end
for _, name in ipairs({ "MeridianNpcHighlights", "MeridianNpcNameTags", "MeridianSkyArc3DFolder" }) do
	if workspace:FindFirstChild(name) then
		workspace[name]:Destroy()
	end
end

-- ==========================================
-- 2. ระบบสแกน NPC และเลือกเป้า (รองรับ Wallbang)
-- ==========================================
local function isPlayerCharacter(model)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character == model then
			return true
		end
	end
	return false
end

local function getAimPartFromModel(model)
	if not model then return nil end
	if Config.AimPartMode == "HumanoidRootPart" then
		return model:FindFirstChild("HumanoidRootPart")
			or model:FindFirstChild("Head")
			or model:FindFirstChild("HeadHitbox")
	end
	return model:FindFirstChild("Head")
		or model:FindFirstChild("HeadHitbox")
		or model:FindFirstChild("HumanoidRootPart")
end

local function scanAllNPCs()
	local list = {}
	local myChar = player.Character
	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("Humanoid") and desc.Health > 0 then
			local model = desc.Parent
			if model and model:IsA("Model") and model ~= myChar and not isPlayerCharacter(model) then
				local head = getAimPartFromModel(model)
				if head and head:IsA("BasePart") then
					table.insert(list, {
						Model = model,
						Humanoid = desc,
						Head = head,
					})
				end
			end
		end
	end
	State.CachedNPCs = list
end

task.spawn(function()
	while true do
		pcall(scanAllNPCs)
		task.wait(0.75)
	end
end)

local function getClosestNpcInFOV()
	local cam = workspace.CurrentCamera
	if not cam then return nil end

	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local originPos = myRoot and myRoot.Position or cam.CFrame.Position
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

	local bestHead = nil
	local bestScreenPos = nil
	local bestScore = math.huge

	for _, npc in ipairs(State.CachedNPCs) do
		local model = npc.Model
		local hum = npc.Humanoid
		local head = getAimPartFromModel(model) or npc.Head
		if model and model.Parent and head and head.Parent and hum and hum.Health > 0 then
			local dist3D = (head.Position - originPos).Magnitude
			if dist3D <= Config.MaxDistance then
				local screenPos, visible = cam:WorldToViewportPoint(head.Position)
				if visible and screenPos.Z > 0 then
					local pos2D = Vector2.new(screenPos.X, screenPos.Y)
					local dist2D = (pos2D - center).Magnitude
					if dist2D <= Config.FOVRadius then
						local score = dist2D + (dist3D * 0.12)
						if score < bestScore then
							bestScore = score
							bestHead = head
							bestScreenPos = pos2D
						end
					end
				end
			end
		end
	end

	return bestHead, bestScreenPos
end

local function getOriginPosition()
	local char = player.Character
	local headPart = char and char:FindFirstChild("Head")
	local rootPart = char and char:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	if headPart then
		return headPart.Position
	elseif rootPart then
		return rootPart.Position + Vector3.new(0, 2, 0)
	elseif cam then
		return cam.CFrame.Position
	end
	return Vector3.zero
end

local function buildSkyDropTrajectory(targetHead)
	local originPos = getOriginPosition()
	local targetPos = targetHead.Position
	local stages = math.clamp(Config.DropStages or 3, 2, 5)
	local skyY = math.max(targetPos.Y, originPos.Y) + (Config.SkyHeight or 145)
	local points = {}

	for i = 1, stages do
		local alpha = i / stages
		-- ช่วงแรกพุ่งขึ้นท้องฟ้าเหนือตำแหน่งระหว่างผู้เล่นกับเป้า แล้วโค้งลงดิ่งใส่หัว
		local arcFactor = math.sin(alpha * math.pi)
		local horizPos = originPos:Lerp(targetPos, math.clamp(alpha * 0.85 + 0.15, 0, 1))
		local yPos = originPos.Y + ((skyY - originPos.Y) * arcFactor) + ((targetPos.Y - originPos.Y) * (alpha ^ 2))
		table.insert(points, Vector3.new(horizPos.X, yPos, horizPos.Z))
	end

	-- จุดสุดท้ายตกตรงตำแหน่งหัว NPC (หรือกระจายเล็กน้อยตาม DropSpread)
	local spread = Config.DropSpread or 0
	if spread > 0 then
		local angle = math.random() * math.pi * 2
		local radius = math.random() * spread
		targetPos = targetPos + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
	end
	table.insert(points, targetPos)

	return points
end

local function getSkyDropImpactPoint(head)
	if not head or not head.Parent then return nil end
	local basePos = head.Position
	local spread = math.clamp(Config.DropSpread or 0, 0, 4)
	if Config.SkyDropMode and spread > 0 then
		local angle = math.random() * math.pi * 2
		local radius = math.random() * spread
		-- คงตำแหน่งระดับความสูงใกล้หัว NPC เพื่อไม่ให้กระสุนตกพลาดเป้า
		return Vector3.new(
			basePos.X + math.cos(angle) * radius,
			basePos.Y,
			basePos.Z + math.sin(angle) * radius
		)
	end
	return basePos
end

local function sendHeadShot(head, count)
	if not head or not head.Parent then return false end
	local hum = head.Parent:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then return false end
	if not actionRemote or not fireRemote then return false end

	local shots = math.clamp(count or Config.BurstCount, 1, 5)
	local ok = pcall(function()
		actionRemote:FireServer({ on = true, type = "aim" })
		if Config.SkyDropMode then
			pcall(spawn3DSkyArc, head)
		end
		for _ = 1, shots do
			local hitPos = Config.SkyDropMode and (getSkyDropImpactPoint(head) or head.Position) or head.Position
			fireRemote:FireServer(hitPos, Config.Arg2Value, head)
		end
	end)
	return ok
end

-- ==========================================
-- 3. Silent Aim Hook (ดัก FireServer เปลี่ยนเป้าเข้าหัวทะลุกำแพง)
-- ==========================================
local hookInstalled = false
if fireRemote and typeof(hookmetamethod) == "function" and typeof(getnamecallmethod) == "function" then
	pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if Config.SilentAim and fireRemote and self == fireRemote and method == "FireServer" and not checkcaller() then
				local targetHead = State.CurrentTargetHead or getClosestNpcInFOV()
				if targetHead and targetHead.Parent then
					local aimPos = Config.SkyDropMode and (getSkyDropImpactPoint(targetHead) or targetHead.Position) or targetHead.Position
					local args = { ... }
					args[1] = aimPos
					if args[2] == nil then
						args[2] = Config.Arg2Value
					end
					args[3] = targetHead
					return oldNamecall(self, unpack(args))
				end
			end
			return oldNamecall(self, ...)
		end)
		hookInstalled = true
	end)
end

-- ==========================================
-- 4. วง FOV และเส้นโยงเป้า (Tracer) บนหน้าจอ
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MeridianHitmSilentGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = Config.ShowFOV
fovCircle.Parent = screenGui

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(0, 220, 170)
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.2
fovStroke.Parent = fovCircle

local tracerLine = Instance.new("Frame")
tracerLine.Name = "TargetTracer"
tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
tracerLine.BackgroundColor3 = Color3.fromRGB(255, 75, 95)
tracerLine.BorderSizePixel = 0
tracerLine.Size = UDim2.new(0, 0, 0, 2)
tracerLine.Visible = false
tracerLine.Parent = screenGui

-- ==========================================
-- 5. โฟลเดอร์ไฮไลต์ NPC และป้ายชื่อ/ระยะ (Name ESP)
-- ==========================================
local hlFolder = Instance.new("Folder")
hlFolder.Name = "MeridianNpcHighlights"
hlFolder.Parent = workspace
State.HighlightFolder = hlFolder

local tagFolder = Instance.new("Folder")
tagFolder.Name = "MeridianNpcNameTags"
tagFolder.Parent = workspace
State.NameTagFolder = tagFolder

local function updateHighlightsAndTags()
	local validModels = {}
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local originPos = myRoot and myRoot.Position
		or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position)
		or Vector3.zero

	for _, npc in ipairs(State.CachedNPCs) do
		local model = npc.Model
		local hum = npc.Humanoid
		local head = getAimPartFromModel(model) or npc.Head
		if model and model.Parent and hum and hum.Health > 0 then
			validModels[model] = true
			local isLocked = (State.CurrentTargetHead and State.CurrentTargetHead.Parent == model)

			-- Highlight ESP
			if Config.HighlightNPC then
				local hl = State.ActiveHighlights[model]
				if not hl or not hl.Parent then
					hl = Instance.new("Highlight")
					hl.Adornee = model
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillTransparency = 0.55
					hl.OutlineTransparency = 0
					hl.Parent = hlFolder
					State.ActiveHighlights[model] = hl
				end
				if isLocked then
					hl.FillColor = Color3.fromRGB(255, 65, 85)
					hl.OutlineColor = Color3.fromRGB(255, 230, 100)
				else
					hl.FillColor = Color3.fromRGB(0, 210, 160)
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				end
			elseif State.ActiveHighlights[model] then
				State.ActiveHighlights[model]:Destroy()
				State.ActiveHighlights[model] = nil
			end

			-- Name & Distance ESP
			if Config.NameESP and head and head.Parent then
				local bbg = State.ActiveNameTags[model]
				local lbl = bbg and bbg:FindFirstChild("TagLabel")
				if not bbg or not bbg.Parent then
					bbg = Instance.new("BillboardGui")
					bbg.Name = "NPC_ESP_Tag"
					bbg.Adornee = head
					bbg.Size = UDim2.fromOffset(140, 22)
					bbg.StudsOffset = Vector3.new(0, 2.2, 0)
					bbg.AlwaysOnTop = true
					bbg.Parent = tagFolder

					lbl = Instance.new("TextLabel")
					lbl.Name = "TagLabel"
					lbl.Size = UDim2.fromScale(1, 1)
					lbl.BackgroundTransparency = 0.35
					lbl.BackgroundColor3 = Color3.fromRGB(16, 14, 22)
					lbl.TextColor3 = Color3.fromRGB(245, 248, 255)
					lbl.TextSize = 10
					lbl.Font = Enum.Font.GothamBold
					lbl.Parent = bbg
					Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 5)
					State.ActiveNameTags[model] = bbg
				end
				if lbl then
					local dist = math.floor((head.Position - originPos).Magnitude)
					lbl.Text = string.format("%s [%dm]", model.Name, dist)
					lbl.TextColor3 = isLocked and Color3.fromRGB(255, 230, 100) or Color3.fromRGB(120, 245, 195)
				end
			elseif State.ActiveNameTags[model] then
				State.ActiveNameTags[model]:Destroy()
				State.ActiveNameTags[model] = nil
			end
		end
	end

	for model, hl in pairs(State.ActiveHighlights) do
		if not validModels[model] then
			if hl then hl:Destroy() end
			State.ActiveHighlights[model] = nil
		end
	end

	for model, bbg in pairs(State.ActiveNameTags) do
		if not validModels[model] then
			if bbg then bbg:Destroy() end
			State.ActiveNameTags[model] = nil
		end
	end
end


-- ==========================================
-- 5B. ระบบเส้นวิถีโค้ง 3 มิติ (3D Sky Arc Visualizer)
-- ==========================================
local arcFolder = Instance.new("Folder")
arcFolder.Name = "MeridianSkyArc3DFolder"
arcFolder.Parent = workspace

local function sampleSmoothArc(originPos, targetHead, samples)
	local targetPos = targetHead.Position
	local skyY = math.max(targetPos.Y, originPos.Y) + (Config.SkyHeight or 145)
	local count = math.max(8, samples or 24)
	local pts = {}

	for i = 0, count do
		local t = i / count
		local horiz = originPos:Lerp(targetPos, math.clamp(t * 0.9 + 0.1 * (t ^ 2), 0, 1))
		local arcFactor = math.sin(t * math.pi)
		local yPos = originPos.Y + ((skyY - originPos.Y) * arcFactor) + ((targetPos.Y - originPos.Y) * (t ^ 2))
		table.insert(pts, Vector3.new(horiz.X, yPos, horiz.Z))
	end

	pts[#pts] = targetPos
	return pts
end

local function spawn3DSkyArc(targetHead)
	if not Config.SkyArc3D or not targetHead or not targetHead.Parent then return end
	local originPos = getOriginPosition()
	local pts = sampleSmoothArc(originPos, targetHead, 24)
	if #pts < 2 then return end

	local trailModel = Instance.new("Model")
	trailModel.Name = "SkyDropArc3D"
	trailModel.Parent = arcFolder

	local attachments = {}
	for i, pos in ipairs(pts) do
		local anchor = Instance.new("Part")
		anchor.Name = "ArcNode_" .. i
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.CFrame = CFrame.new(pos)
		anchor.Parent = trailModel

		local att = Instance.new("Attachment")
		att.Parent = anchor
		table.insert(attachments, { part = anchor, att = att })
	end

	-- สร้าง Beam ต่อระหว่างจุดโค้งให้เห็นเส้นโค้ง 3 มิติชัดเจนบนหน้าจอ
	for i = 1, (#attachments - 1) do
		local a0 = attachments[i].att
		local a1 = attachments[i + 1].att
		local ratio = i / (#attachments - 1)

		local beam = Instance.new("Beam")
		beam.Attachment0 = a0
		beam.Attachment1 = a1
		beam.FaceCamera = true
		beam.Width0 = (i == 1) and 0.35 or 0.55
		beam.Width1 = (i == #attachments - 1) and 0.75 or 0.55
		beam.LightEmission = 0.85
		beam.Transparency = NumberSequence.new(0.1)
		-- ไล่สีจากฟ้า/ม่วงตอนพุ่งขึ้นฟ้า -> ส้ม/แดงตอนกระสุนตกใส่หัว
		beam.Color = ColorSequence.new(
			Color3.fromRGB(90, 210, 255):Lerp(Color3.fromRGB(255, 85, 110), ratio)
		)
		beam.Parent = attachments[i].part
	end

	-- เพิ่มจุดมาร์คบนยอดโค้งฟ้าและจุดกระสุนตกใส่หัว
	local peakPos = pts[math.ceil(#pts * 0.5)]
	local peakMarker = Instance.new("Part")
	peakMarker.Name = "SkyPeakMarker"
	peakMarker.Shape = Enum.PartType.Ball
	peakMarker.Material = Enum.Material.Neon
	peakMarker.Color = Color3.fromRGB(145, 195, 255)
	peakMarker.Size = Vector3.new(1.4, 1.4, 1.4)
	peakMarker.Anchored = true
	peakMarker.CanCollide = false
	peakMarker.CanQuery = false
	peakMarker.CanTouch = false
	peakMarker.CFrame = CFrame.new(peakPos)
	peakMarker.Parent = trailModel

	local impactPos = pts[#pts]
	local impactMarker = Instance.new("Part")
	impactMarker.Name = "HeadImpactMarker"
	impactMarker.Shape = Enum.PartType.Ball
	impactMarker.Material = Enum.Material.Neon
	impactMarker.Color = Color3.fromRGB(255, 75, 95)
	impactMarker.Size = Vector3.new(1.6, 1.6, 1.6)
	impactMarker.Anchored = true
	impactMarker.CanCollide = false
	impactMarker.CanQuery = false
	impactMarker.CanTouch = false
	impactMarker.CFrame = CFrame.new(impactPos)
	impactMarker.Parent = trailModel

	local life = math.clamp(Config.ArcDuration or 1.25, 0.25, 4)
	task.delay(life, function()
		if trailModel and trailModel.Parent then
			trailModel:Destroy()
		end
	end)
end




-- ==========================================
-- 5D. ระบบ Kill Aura รอบตัวผู้เล่น (Proximity NPC Attack)
-- ==========================================
local auraFolder = Instance.new("Folder")
auraFolder.Name = "MeridianKillAuraFolder"
auraFolder.Parent = workspace

local function getAuraOrigin()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		return root.Position
	end
	local cam = workspace.CurrentCamera
	return cam and cam.CFrame.Position or Vector3.zero
end

local function getClosestNpcInAura()
	local originPos = getAuraOrigin()
	local radius = math.max(5, Config.KillAuraRadius or 45)
	local bestHead = nil
	local bestDist = math.huge

	for _, npc in ipairs(State.CachedNPCs) do
		local model = npc.Model
		local hum = npc.Humanoid
		local head = getAimPartFromModel(model) or npc.Head
		if model and model.Parent and head and head.Parent and hum and hum.Health > 0 then
			local dist = (head.Position - originPos).Magnitude
			if dist <= radius and dist < bestDist then
				bestDist = dist
				bestHead = head
			end
		end
	end

	return bestHead, bestDist
end

local function updateKillAuraVisual(hasTarget)
	if not Config.KillAura or not Config.KillAuraVisual then
		if State.AuraPart and State.AuraPart.Parent then
			State.AuraPart:Destroy()
			State.AuraPart = nil
		end
		return
	end

	local originPos = getAuraOrigin()
	local diameter = (Config.KillAuraRadius or 45) * 2
	local ring = State.AuraPart
	if not ring or not ring.Parent then
		ring = Instance.new("Part")
		ring.Name = "KillAuraRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.Transparency = 0.78
		ring.Parent = auraFolder
		State.AuraPart = ring
	end

	ring.Size = Vector3.new(0.25, diameter, diameter)
	ring.Color = hasTarget and Color3.fromRGB(255, 75, 95) or Color3.fromRGB(145, 70, 255)
	ring.CFrame = CFrame.new(originPos - Vector3.new(0, 2.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
end

-- ==========================================
-- 6. ระบบโลก/การเคลื่อนที่เพิ่มเติม (FullBright, NoFog, Jump, NoClip)
-- ==========================================
local function applyLightingSettings()
	if Config.FullBright then
		Lighting.Brightness = 2.5
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
	else
		Lighting.Brightness = State.SavedLighting.Brightness
		Lighting.ClockTime = State.SavedLighting.ClockTime
		Lighting.GlobalShadows = State.SavedLighting.GlobalShadows
	end

	if Config.NoFog then
		Lighting.FogEnd = 100000
	else
		Lighting.FogEnd = State.SavedLighting.FogEnd
	end
end

local function applyCharacterMovement()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		if Config.SpeedEnabled and hum.WalkSpeed ~= Config.WalkSpeed then
			hum.WalkSpeed = Config.WalkSpeed
		elseif not Config.SpeedEnabled and hum.WalkSpeed ~= 16 then
			hum.WalkSpeed = 16
		end

		if Config.JumpPowerEnabled then
			hum.UseJumpPower = true
			if hum.JumpPower ~= Config.JumpPower then
				hum.JumpPower = Config.JumpPower
			end
		elseif hum.UseJumpPower and hum.JumpPower ~= 50 then
			hum.JumpPower = 50
		end
	end

	if Config.NoClip and char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
end

local jumpConn = UserInputService.JumpRequest:Connect(function()
	if Config.InfiniteJump then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

local function teleportToNearestNPC()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end

	local closestHead = nil
	local bestDist = math.huge
	for _, npc in ipairs(State.CachedNPCs) do
		local head = getAimPartFromModel(npc.Model) or npc.Head
		local hum = npc.Humanoid
		if head and head.Parent and hum and hum.Health > 0 then
			local d = (head.Position - root.Position).Magnitude
			if d < bestDist then
				bestDist = d
				closestHead = head
			end
		end
	end

	if closestHead then
		root.CFrame = closestHead.CFrame * CFrame.new(0, 0, 4)
		return closestHead.Parent.Name
	end
	return nil
end

-- ==========================================
-- 7. Custom UI Library (VD_UI) - ปุ่มเปิด UI ด้านบนตรงกลาง
-- ==========================================
local VD_UI = {
	Theme = {
		Background = Color3.fromRGB(16, 13, 22),
		Header = Color3.fromRGB(20, 16, 28),
		Card = Color3.fromRGB(28, 22, 40),
		Accent = Color3.fromRGB(145, 70, 255),
		Text = Color3.fromRGB(242, 238, 250),
		Muted = Color3.fromRGB(155, 145, 175),
		Border = Color3.fromRGB(45, 36, 62),
	},
	Themes = {
		Dark = {
			Background = Color3.fromRGB(16, 13, 22),
			Header = Color3.fromRGB(20, 16, 28),
			Card = Color3.fromRGB(28, 22, 40),
			Accent = Color3.fromRGB(145, 70, 255),
			Text = Color3.fromRGB(242, 238, 250),
			Muted = Color3.fromRGB(155, 145, 175),
			Border = Color3.fromRGB(45, 36, 62),
		},
		Light = {
			Background = Color3.fromRGB(240, 242, 248),
			Header = Color3.fromRGB(228, 232, 242),
			Card = Color3.fromRGB(255, 255, 255),
			Accent = Color3.fromRGB(95, 65, 235),
			Text = Color3.fromRGB(24, 26, 36),
			Muted = Color3.fromRGB(95, 100, 120),
			Border = Color3.fromRGB(195, 200, 215),
		},
		Halloween = {
			Background = Color3.fromRGB(22, 14, 12),
			Header = Color3.fromRGB(32, 18, 14),
			Card = Color3.fromRGB(42, 24, 18),
			Accent = Color3.fromRGB(255, 115, 25),
			Text = Color3.fromRGB(255, 242, 232),
			Muted = Color3.fromRGB(185, 145, 125),
			Border = Color3.fromRGB(78, 42, 26),
		},
		Monochrome = {
			Background = Color3.fromRGB(18, 18, 18),
			Header = Color3.fromRGB(26, 26, 26),
			Card = Color3.fromRGB(36, 36, 36),
			Accent = Color3.fromRGB(210, 210, 210),
			Text = Color3.fromRGB(240, 240, 240),
			Muted = Color3.fromRGB(145, 145, 145),
			Border = Color3.fromRGB(64, 64, 64),
		},
	},
	LiquidGlassLevel = 0.14,
	Windows = {},
	ThemedElements = {},
	KeybindEntries = {},
	RootGui = nil,
	DockFrame = nil,
	KeybindsHUD = nil,
	OnDestroy = nil,
}

local function registerTheme(inst, prop, role)
	table.insert(VD_UI.ThemedElements, {
		Instance = inst,
		Property = prop,
		Role = role,
	})
end

function VD_UI:ApplyTheme(themeName)
	local palette = self.Themes[themeName] or self.Themes.Dark
	self.Theme = palette
	for _, entry in ipairs(self.ThemedElements) do
		local inst = entry.Instance
		if inst and inst.Parent then
			local col = palette[entry.Role]
			if col then
				inst[entry.Property] = col
			end
		end
	end
end

local function makeDraggable(dragHandle, targetFrame)
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = UDim2.new()

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
			dragInput = input
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

function VD_UI:Init()
	local hostGui = Instance.new("ScreenGui")
	hostGui.Name = "VD_UI_Host"
	hostGui.ResetOnSpawn = false
	hostGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	hostGui.Parent = playerGui
	self.RootGui = hostGui

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == Enum.KeyCode.RightControl then
			UserInputService.MouseIconEnabled = not UserInputService.MouseIconEnabled
		end
	end)

	return hostGui
end

function VD_UI:CreateWindow(opts)
	opts = opts or {}
	local titleText = opts.Title or "หน้าต่าง"
	local size = opts.Size or UDim2.fromOffset(250, 310)
	local pos = opts.Position or UDim2.fromOffset(40, 60)
	local isOpen = (opts.DefaultOpen ~= false)
	local t = self.Theme

	local winFrame = Instance.new("Frame")
	winFrame.Name = "VD_Win_" .. titleText
	winFrame.Size = size
	winFrame.Position = pos
	winFrame.BackgroundColor3 = t.Background
	winFrame.BackgroundTransparency = self.LiquidGlassLevel
	winFrame.BorderSizePixel = 0
	winFrame.Visible = isOpen
	winFrame.Active = true
	winFrame.Parent = self.RootGui
	registerTheme(winFrame, "BackgroundColor3", "Background")

	Instance.new("UICorner", winFrame).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke")
	stroke.Color = t.Border
	stroke.Thickness = 1
	stroke.Parent = winFrame
	registerTheme(stroke, "Color", "Border")

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 30)
	header.BackgroundColor3 = t.Header
	header.BackgroundTransparency = self.LiquidGlassLevel
	header.BorderSizePixel = 0
	header.Parent = winFrame
	registerTheme(header, "BackgroundColor3", "Header")
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -56, 1, 0)
	titleLbl.Position = UDim2.new(0, 10, 0, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = titleText
	titleLbl.TextColor3 = t.Text
	titleLbl.TextSize = 12
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = header
	registerTheme(titleLbl, "TextColor3", "Text")

	local minimized = false
	local fullSize = size

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(20, 20)
	minBtn.Position = UDim2.new(1, -46, 0.5, -10)
	minBtn.BackgroundColor3 = t.Card
	minBtn.Text = "-"
	minBtn.TextColor3 = t.Text
	minBtn.TextSize = 13
	minBtn.Font = Enum.Font.GothamBold
	minBtn.Parent = header
	registerTheme(minBtn, "BackgroundColor3", "Card")
	registerTheme(minBtn, "TextColor3", "Text")
	Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(20, 20)
	closeBtn.Position = UDim2.new(1, -24, 0.5, -10)
	closeBtn.BackgroundColor3 = Color3.fromRGB(165, 48, 58)
	closeBtn.Text = "x"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextSize = 12
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.Parent = header
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Content"
	scroll.Size = UDim2.new(1, -12, 1, -38)
	scroll.Position = UDim2.new(0, 6, 0, 34)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Parent = winFrame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 2)
	pad.PaddingRight = UDim.new(0, 4)
	pad.Parent = scroll

	makeDraggable(header, winFrame)

	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		scroll.Visible = not minimized
		winFrame.Size = minimized and UDim2.fromOffset(fullSize.X.Offset, 30) or fullSize
		minBtn.Text = minimized and "+" or "-"
	end)

	local winObj = {
		Title = titleText,
		Frame = winFrame,
		Content = scroll,
		DockButton = nil,
	}

	function winObj:SetVisible(v)
		winFrame.Visible = v
		if winObj.DockButton then
			winObj.DockButton.BackgroundColor3 = v and VD_UI.Theme.Accent or VD_UI.Theme.Card
		end
	end

	closeBtn.MouseButton1Click:Connect(function()
		winObj:SetVisible(false)
	end)

	local orderCounter = 0
	local function nextOrder()
		orderCounter += 1
		return orderCounter
	end

	function winObj:AddSection(secText)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 18)
		lbl.BackgroundTransparency = 1
		lbl.Text = secText
		lbl.TextColor3 = VD_UI.Theme.Muted
		lbl.TextSize = 10
		lbl.Font = Enum.Font.GothamBold
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.LayoutOrder = nextOrder()
		lbl.Parent = scroll
		registerTheme(lbl, "TextColor3", "Muted")
		return lbl
	end

	function winObj:AddLabel(initialText)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 36)
		lbl.BackgroundColor3 = VD_UI.Theme.Card
		lbl.BackgroundTransparency = VD_UI.LiquidGlassLevel
		lbl.Text = initialText or ""
		lbl.TextColor3 = VD_UI.Theme.Text
		lbl.TextSize = 11
		lbl.Font = Enum.Font.Gotham
		lbl.TextWrapped = true
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.LayoutOrder = nextOrder()
		lbl.Parent = scroll
		registerTheme(lbl, "BackgroundColor3", "Card")
		registerTheme(lbl, "TextColor3", "Text")
		Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)

		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 8)
		p.PaddingRight = UDim.new(0, 8)
		p.Parent = lbl

		return {
			SetText = function(_, newStr)
				lbl.Text = tostring(newStr)
			end,
			SetColor = function(_, col)
				lbl.TextColor3 = col
			end,
		}
	end

	function winObj:AddToggle(labelText, defaultVal, callback)
		local state = (defaultVal == true)
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, 28)
		row.BackgroundColor3 = VD_UI.Theme.Card
		row.BackgroundTransparency = VD_UI.LiquidGlassLevel
		row.Text = ""
		row.AutoButtonColor = false
		row.LayoutOrder = nextOrder()
		row.Parent = scroll
		registerTheme(row, "BackgroundColor3", "Card")
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.new(1, -50, 1, 0)
		txt.Position = UDim2.new(0, 8, 0, 0)
		txt.BackgroundTransparency = 1
		txt.Text = labelText
		txt.TextColor3 = VD_UI.Theme.Text
		txt.TextSize = 11
		txt.Font = Enum.Font.Gotham
		txt.TextXAlignment = Enum.TextXAlignment.Left
		txt.Parent = row
		registerTheme(txt, "TextColor3", "Text")

		local pill = Instance.new("Frame")
		pill.Size = UDim2.fromOffset(34, 16)
		pill.Position = UDim2.new(1, -42, 0.5, -8)
		pill.BackgroundColor3 = state and VD_UI.Theme.Accent or Color3.fromRGB(65, 60, 80)
		pill.Parent = row
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(12, 12)
		knob.Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local function refreshVisual(val)
			state = (val == true)
			pill.BackgroundColor3 = state and VD_UI.Theme.Accent or Color3.fromRGB(65, 60, 80)
			TweenService:Create(knob, TweenInfo.new(0.12), {
				Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
			}):Play()
		end

		row.MouseButton1Click:Connect(function()
			state = not state
			refreshVisual(state)
			if callback then
				callback(state)
			end
		end)

		return {
			Set = function(_, val, fireCb)
				refreshVisual(val)
				if fireCb and callback then
					callback(state)
				end
			end,
			Get = function()
				return state
			end,
		}
	end

	function winObj:AddSlider(labelText, minVal, maxVal, defaultVal, stepVal, callback)
		local step = stepVal or 1
		local value = math.clamp(defaultVal or minVal, minVal, maxVal)

		local box = Instance.new("Frame")
		box.Size = UDim2.new(1, 0, 0, 38)
		box.BackgroundColor3 = VD_UI.Theme.Card
		box.BackgroundTransparency = VD_UI.LiquidGlassLevel
		box.LayoutOrder = nextOrder()
		box.Parent = scroll
		registerTheme(box, "BackgroundColor3", "Card")
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

		local topLbl = Instance.new("TextLabel")
		topLbl.Size = UDim2.new(1, -16, 0, 16)
		topLbl.Position = UDim2.new(0, 8, 0, 3)
		topLbl.BackgroundTransparency = 1
		topLbl.Text = string.format("%s: %s", labelText, tostring(value))
		topLbl.TextColor3 = VD_UI.Theme.Text
		topLbl.TextSize = 11
		topLbl.Font = Enum.Font.Gotham
		topLbl.TextXAlignment = Enum.TextXAlignment.Left
		topLbl.Parent = box
		registerTheme(topLbl, "TextColor3", "Text")

		local track = Instance.new("TextButton")
		track.Size = UDim2.new(1, -16, 0, 8)
		track.Position = UDim2.new(0, 8, 0, 24)
		track.BackgroundColor3 = Color3.fromRGB(50, 44, 66)
		track.Text = ""
		track.AutoButtonColor = false
		track.Parent = box
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = VD_UI.Theme.Accent
		fill.BorderSizePixel = 0
		fill.Parent = track
		registerTheme(fill, "BackgroundColor3", "Accent")
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		local function applyValue(newVal, fireCb)
			local snapped = math.floor((newVal / step) + 0.5) * step
			if step < 1 then
				snapped = tonumber(string.format("%.2f", snapped)) or snapped
			end
			value = math.clamp(snapped, minVal, maxVal)
			local alpha = (maxVal > minVal) and ((value - minVal) / (maxVal - minVal)) or 0
			fill.Size = UDim2.new(math.clamp(alpha, 0, 1), 0, 1, 0)
			topLbl.Text = string.format("%s: %s", labelText, tostring(value))
			if fireCb and callback then
				callback(value)
			end
		end

		applyValue(value, false)

		local sliding = false
		local function updateFromInput(input)
			local absX = track.AbsolutePosition.X
			local absW = math.max(1, track.AbsoluteSize.X)
			local ratio = math.clamp((input.Position.X - absX) / absW, 0, 1)
			applyValue(minVal + (maxVal - minVal) * ratio, true)
		end

		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				updateFromInput(input)
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromInput(input)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = false
			end
		end)

		return {
			Set = function(_, v, fireCb)
				applyValue(v, fireCb)
			end,
			Get = function()
				return value
			end,
		}
	end

	function winObj:AddDropdown(labelText, options, defaultIdx, callback)
		options = options or {}
		local idx = math.clamp(defaultIdx or 1, 1, math.max(1, #options))
		local expanded = false

		local container = Instance.new("Frame")
		container.Size = UDim2.new(1, 0, 0, 28)
		container.BackgroundTransparency = 1
		container.ClipsDescendants = true
		container.LayoutOrder = nextOrder()
		container.Parent = scroll

		local mainBtn = Instance.new("TextButton")
		mainBtn.Size = UDim2.new(1, 0, 0, 28)
		mainBtn.BackgroundColor3 = VD_UI.Theme.Card
		mainBtn.BackgroundTransparency = VD_UI.LiquidGlassLevel
		mainBtn.Text = string.format("%s: %s", labelText, tostring(options[idx] or "-"))
		mainBtn.TextColor3 = VD_UI.Theme.Text
		mainBtn.TextSize = 11
		mainBtn.Font = Enum.Font.GothamBold
		mainBtn.Parent = container
		registerTheme(mainBtn, "BackgroundColor3", "Card")
		registerTheme(mainBtn, "TextColor3", "Text")
		Instance.new("UICorner", mainBtn).CornerRadius = UDim.new(0, 7)

		local listFrame = Instance.new("Frame")
		listFrame.Size = UDim2.new(1, 0, 0, #options * 24)
		listFrame.Position = UDim2.new(0, 0, 0, 30)
		listFrame.BackgroundTransparency = 1
		listFrame.Parent = container

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 2)
		listLayout.Parent = listFrame

		for i, opt in ipairs(options) do
			local itemBtn = Instance.new("TextButton")
			itemBtn.Size = UDim2.new(1, 0, 0, 22)
			itemBtn.BackgroundColor3 = VD_UI.Theme.Header
			itemBtn.Text = tostring(opt)
			itemBtn.TextColor3 = VD_UI.Theme.Text
			itemBtn.TextSize = 10
			itemBtn.Font = Enum.Font.Gotham
			itemBtn.Parent = listFrame
			registerTheme(itemBtn, "BackgroundColor3", "Header")
			registerTheme(itemBtn, "TextColor3", "Text")
			Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 5)

			itemBtn.MouseButton1Click:Connect(function()
				idx = i
				mainBtn.Text = string.format("%s: %s", labelText, tostring(opt))
				expanded = false
				container.Size = UDim2.new(1, 0, 0, 28)
				if callback then
					callback(opt, i)
				end
			end)
		end

		mainBtn.MouseButton1Click:Connect(function()
			expanded = not expanded
			local totalH = expanded and (32 + #options * 24) or 28
			container.Size = UDim2.new(1, 0, 0, totalH)
		end)

		return {
			Get = function()
				return options[idx], idx
			end,
		}
	end

	function winObj:AddButton(btnText, callback)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 28)
		btn.BackgroundColor3 = VD_UI.Theme.Accent
		btn.Text = btnText
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.TextSize = 11
		btn.Font = Enum.Font.GothamBold
		btn.LayoutOrder = nextOrder()
		btn.Parent = scroll
		registerTheme(btn, "BackgroundColor3", "Accent")
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

		btn.MouseButton1Click:Connect(function()
			if callback then
				callback()
			end
		end)
		return btn
	end

	function winObj:AddKeybind(labelText, defaultKey, callback)
		local boundKey = defaultKey
		local listening = false

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 28)
		btn.BackgroundColor3 = VD_UI.Theme.Card
		btn.BackgroundTransparency = VD_UI.LiquidGlassLevel
		btn.Text = string.format("%s [%s]", labelText, boundKey and boundKey.Name or "ไม่มี")
		btn.TextColor3 = VD_UI.Theme.Text
		btn.TextSize = 11
		btn.Font = Enum.Font.GothamBold
		btn.LayoutOrder = nextOrder()
		btn.Parent = scroll
		registerTheme(btn, "BackgroundColor3", "Card")
		registerTheme(btn, "TextColor3", "Text")
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

		btn.MouseButton1Click:Connect(function()
			listening = true
			btn.Text = labelText .. " [กดปุ่ม...]"
		end)

		local hudEntry = {
			Label = labelText,
			Key = boundKey,
			Button = btn,
		}
		table.insert(VD_UI.KeybindEntries, hudEntry)

		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then return end
			if listening and input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				boundKey = input.KeyCode
				hudEntry.Key = boundKey
				btn.Text = string.format("%s [%s]", labelText, boundKey.Name)
				VD_UI:RefreshKeybindsHUD()
				return
			end
			if boundKey and input.KeyCode == boundKey and input.UserInputType == Enum.UserInputType.Keyboard then
				if callback then
					callback(boundKey)
				end
			end
		end)

		return hudEntry
	end

	table.insert(self.Windows, winObj)
	return winObj
end

-- แถบปุ่มเปิด UI ด้านบนตรงกลางหน้าจอ (Top Center Dock)
function VD_UI:CreateDock(opts)
	opts = opts or {}
	local winCount = math.max(1, #self.Windows)
	local btnW = opts.ButtonWidth or 98
	local gap = 6
	local totalW = (winCount * btnW) + ((winCount + 1) * gap)

	local dock = Instance.new("Frame")
	dock.Name = "VD_TopCenterDock"
	dock.AnchorPoint = Vector2.new(0.5, 0)
	dock.Size = UDim2.fromOffset(totalW, 36)
	dock.Position = opts.Position or UDim2.new(0.5, 0, 0, 10)
	dock.BackgroundColor3 = self.Theme.Background
	dock.BackgroundTransparency = self.LiquidGlassLevel
	dock.BorderSizePixel = 0
	dock.Active = true
	dock.Parent = self.RootGui
	registerTheme(dock, "BackgroundColor3", "Background")
	Instance.new("UICorner", dock).CornerRadius = UDim.new(0, 10)

	local stroke = Instance.new("UIStroke")
	stroke.Color = self.Theme.Border
	stroke.Thickness = 1
	stroke.Parent = dock
	registerTheme(stroke, "Color", "Border")

	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, gap)
	list.Parent = dock

	makeDraggable(dock, dock)

	for _, win in ipairs(self.Windows) do
		local dBtn = Instance.new("TextButton")
		dBtn.Size = UDim2.fromOffset(btnW, 24)
		dBtn.BackgroundColor3 = win.Frame.Visible and self.Theme.Accent or self.Theme.Card
		dBtn.Text = win.Title
		dBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		dBtn.TextSize = 10
		dBtn.Font = Enum.Font.GothamBold
		dBtn.TextTruncate = Enum.TextTruncate.AtEnd
		dBtn.Parent = dock
		Instance.new("UICorner", dBtn).CornerRadius = UDim.new(0, 6)

		win.DockButton = dBtn
		dBtn.MouseButton1Click:Connect(function()
			win:SetVisible(not win.Frame.Visible)
		end)
	end

	self.DockFrame = dock
	return dock
end

function VD_UI:RefreshKeybindsHUD()
	if not self.KeybindsHUD then return end
	local holder = self.KeybindsHUD:FindFirstChild("ListHolder")
	if not holder then return end

	for _, child in ipairs(holder:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	for _, entry in ipairs(self.KeybindEntries) do
		local row = Instance.new("TextLabel")
		row.Size = UDim2.new(1, 0, 0, 16)
		row.BackgroundTransparency = 1
		row.Text = string.format("[%s] %s", entry.Key and entry.Key.Name or "-", entry.Label)
		row.TextColor3 = self.Theme.Text
		row.TextSize = 10
		row.Font = Enum.Font.Gotham
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.Parent = holder
	end
end

function VD_UI:CreateKeybindsHUD(opts)
	opts = opts or {}
	local hud = Instance.new("Frame")
	hud.Name = "VD_KeybindsHUD"
	hud.Size = UDim2.fromOffset(180, 110)
	hud.Position = opts.Position or UDim2.new(1, -192, 0.25, 0)
	hud.BackgroundColor3 = self.Theme.Background
	hud.BackgroundTransparency = self.LiquidGlassLevel
	hud.BorderSizePixel = 0
	hud.Active = true
	hud.Parent = self.RootGui
	registerTheme(hud, "BackgroundColor3", "Background")
	Instance.new("UICorner", hud).CornerRadius = UDim.new(0, 9)

	local stroke = Instance.new("UIStroke")
	stroke.Color = self.Theme.Border
	stroke.Thickness = 1
	stroke.Parent = hud
	registerTheme(stroke, "Color", "Border")

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -12, 0, 22)
	title.Position = UDim2.new(0, 6, 0, 2)
	title.BackgroundTransparency = 1
	title.Text = opts.Title or "ปุ่มลัด (RightShift = ซ่อน UI)"
	title.TextColor3 = self.Theme.Muted
	title.TextSize = 10
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = hud
	registerTheme(title, "TextColor3", "Muted")

	local holder = Instance.new("Frame")
	holder.Name = "ListHolder"
	holder.Size = UDim2.new(1, -12, 1, -28)
	holder.Position = UDim2.new(0, 6, 0, 24)
	holder.BackgroundTransparency = 1
	holder.Parent = hud

	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 2)
	l.Parent = holder

	makeDraggable(hud, hud)
	self.KeybindsHUD = hud
	self:RefreshKeybindsHUD()
	return hud
end

function VD_UI:SetAllVisible(visible)
	if self.RootGui then
		self.RootGui.Enabled = visible
	end
end

function VD_UI:DestroyAll()
	if self.OnDestroy then
		pcall(self.OnDestroy)
	end
	if self.RootGui then
		self.RootGui:Destroy()
	end
end

-- ==========================================
-- 8. ผูกฟีเจอร์ภาษาไทยครบทุกหมวดเข้ากับ VD_UI
-- ==========================================
VD_UI:Init()

local winAim = VD_UI:CreateWindow({
	Title = "เล็งและยิง",
	Size = UDim2.fromOffset(252, 330),
	Position = UDim2.fromOffset(24, 58),
	DefaultOpen = true,
})

local winVisual = VD_UI:CreateWindow({
	Title = "มองเห็นและ ESP",
	Size = UDim2.fromOffset(252, 320),
	Position = UDim2.fromOffset(286, 58),
	DefaultOpen = true,
})

local winMove = VD_UI:CreateWindow({
	Title = "การเคลื่อนที่",
	Size = UDim2.fromOffset(252, 310),
	Position = UDim2.fromOffset(548, 58),
	DefaultOpen = false,
})

local winSystem = VD_UI:CreateWindow({
	Title = "สถานะและตั้งค่า",
	Size = UDim2.fromOffset(252, 320),
	Position = UDim2.fromOffset(810, 58),
	DefaultOpen = false,
})

local statusWidget

local function updateFOVUI()
	fovCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
	fovCircle.Visible = Config.ShowFOV
end

local function setStatus(msg, col)
	if statusWidget then
		statusWidget:SetText(msg)
		if col then
			statusWidget:SetColor(col)
		end
	end
end

-- หมวด 1: เล็งและยิง
winAim:AddSection("ระบบ Silent Aim & ทะลุกำแพง")

local silentToggle = winAim:AddToggle("เปิด Silent Aim (เปลี่ยนเป้าเข้าหัว)", Config.SilentAim, function(val)
	Config.SilentAim = val
end)

local wallbangToggle = winAim:AddToggle("ยิงทะลุกำแพง (ไม่ตัดเป้าบัง)", Config.Wallbang, function(val)
	Config.Wallbang = val
end)

local autoFireToggle = winAim:AddToggle("ยิงออโต้เมื่อเป้าอยู่ในวง FOV", Config.AutoFire, function(val)
	Config.AutoFire = val
end)

winAim:AddDropdown("จุดเล็งเป้าหมาย", { "หัว (Head)", "ลำตัว (RootPart)" }, 1, function(selected)
	if string.find(selected, "RootPart") then
		Config.AimPartMode = "HumanoidRootPart"
	else
		Config.AimPartMode = "Head"
	end
end)

winAim:AddSection("ระยะและจังหวะการยิง")

winAim:AddSlider("รัศมีวง FOV", 50, 450, Config.FOVRadius, 10, function(val)
	Config.FOVRadius = val
	updateFOVUI()
end)

winAim:AddSlider("ระยะตรวจจับสูงสุด (เมตร)", 50, 1500, Config.MaxDistance, 25, function(val)
	Config.MaxDistance = val
end)

winAim:AddSlider("จำนวนยิงซ้ำต่อรอบ", 1, 5, Config.BurstCount, 1, function(val)
	Config.BurstCount = val
end)

winAim:AddSlider("หน่วงเวลาระหว่างรอบ (วินาที)", 0.05, 0.60, Config.FireDelay, 0.01, function(val)
	Config.FireDelay = val
end)


winAim:AddSection("โหมดยิงขึ้นฟ้าและกระสุนตกใส่หัว")

winAim:AddToggle("ยิงขึ้นฟ้า & กระสุนตกใส่หัว", Config.SkyDropMode, function(val)
	Config.SkyDropMode = val
end)

winAim:AddSlider("ความสูงจุดโค้งบนฟ้า (Studs)", 40, 400, Config.SkyHeight, 10, function(val)
	Config.SkyHeight = val
end)

winAim:AddSlider("จำนวนจุดโค้งวิถีตก (ขั้น)", 2, 5, Config.DropStages, 1, function(val)
	Config.DropStages = val
end)

winAim:AddSlider("ระยะกระจายรอบหัวเป้า (Studs)", 0, 5, Config.DropSpread, 0.25, function(val)
	Config.DropSpread = val
end)

winAim:AddSection("ระบบ Kill Aura รอบตัว")

winAim:AddToggle("เปิด Kill Aura (โจมตี NPC ในระยะ)", Config.KillAura, function(val)
	Config.KillAura = val
	if not val then
		pcall(updateKillAuraVisual, false)
	end
end)

winAim:AddSlider("รัศมีวง Kill Aura (Studs)", 10, 180, Config.KillAuraRadius, 5, function(val)
	Config.KillAuraRadius = val
end)

winAim:AddToggle("แสดงวงออร่า 3 มิติรอบตัว", Config.KillAuraVisual, function(val)
	Config.KillAuraVisual = val
	if not val and State.AuraPart and State.AuraPart.Parent then
		State.AuraPart:Destroy()
		State.AuraPart = nil
	end
end)

winAim:AddButton("ยิงขึ้นฟ้าตกใส่หัว NPC ทันที", function()
	if not remotesReady then
		setStatus("สถานะ: ยังไม่พบ HITM Remotes ในแมพนี้", Color3.fromRGB(255, 185, 95))
		return
	end
	local head = State.CurrentTargetHead or getClosestNpcInFOV()
	if not head or not head.Parent then
		setStatus("สถานะ: ไม่พบเป้าหมาย NPC ในวง FOV", Color3.fromRGB(255, 120, 120))
		return
	end
	sendHeadShot(head, Config.BurstCount)
	setStatus("ยิงเข้าเป้า (x" .. Config.BurstCount .. "): " .. head.Parent.Name, Color3.fromRGB(95, 230, 145))
end)

-- หมวด 2: มองเห็นและ ESP
winVisual:AddSection("วง FOV และเส้นเล็ง")

winVisual:AddToggle("แสดงวงกลม FOV", Config.ShowFOV, function(val)
	Config.ShowFOV = val
	updateFOVUI()
end)

winVisual:AddToggle("แสดงเส้นโยงเป้า (Tracer)", Config.Tracer, function(val)
	Config.Tracer = val
	if not Config.Tracer then
		tracerLine.Visible = false
	end
end)

winVisual:AddSection("มองทะลุ NPC และสภาพแวดล้อม")

winVisual:AddToggle("ไฮไลต์กรอบ NPC ทะลุกำแพง", Config.HighlightNPC, function(val)
	Config.HighlightNPC = val
	updateHighlightsAndTags()
end)

winVisual:AddToggle("แสดงชื่อและระยะห่าง NPC", Config.NameESP, function(val)
	Config.NameESP = val
	updateHighlightsAndTags()
end)

winVisual:AddToggle("เปิดแสงสว่างเต็มที่ (FullBright)", Config.FullBright, function(val)
	Config.FullBright = val
	applyLightingSettings()
end)

winVisual:AddToggle("ลบหมอกบังสายตา (No Fog)", Config.NoFog, function(val)
	Config.NoFog = val
	applyLightingSettings()
end)

winVisual:AddSection("เส้นวิถีโค้ง 3 มิติ (Sky Arc 3D)")

winVisual:AddToggle("แสดงเส้นวิถีโค้ง 3 มิติพุ่งขึ้นฟ้าตกหัว", Config.SkyArc3D, function(val)
	Config.SkyArc3D = val
	if not val and arcFolder then
		arcFolder:ClearAllChildren()
	end
end)

winVisual:AddSlider("เวลาแสดงเส้นโค้ง 3 มิติ (วินาที)", 0.3, 3.5, Config.ArcDuration, 0.1, function(val)
	Config.ArcDuration = val
end)

winVisual:AddButton("แสดงเส้นวิถีโค้ง 3 มิติไปที่เป้าทันที", function()
	local head = State.CurrentTargetHead or getClosestNpcInFOV()
	if head and head.Parent then
		pcall(spawn3DSkyArc, head)
		setStatus("แสดงเส้นวิถีโค้ง 3 มิติ -> " .. head.Parent.Name, Color3.fromRGB(115, 220, 255))
	else
		setStatus("ไม่พบ NPC ในวง FOV สำหรับแสดงเส้นโค้ง", Color3.fromRGB(255, 130, 130))
	end
end)

winVisual:AddButton("สแกนรายชื่อ NPC ในแมพใหม่ทันที", function()
	pcall(scanAllNPCs)
	updateHighlightsAndTags()
	setStatus("สแกน NPC ใหม่แล้ว: พบ " .. #State.CachedNPCs .. " ตัว", Color3.fromRGB(120, 225, 255))
end)

-- หมวด 3: การเคลื่อนที่
winMove:AddSection("ความเร็วและการกระโดด")

local speedToggle = winMove:AddToggle("เปิดวิ่งไว (Speed Hack)", Config.SpeedEnabled, function(val)
	Config.SpeedEnabled = val
	applyCharacterMovement()
end)

winMove:AddSlider("ความเร็ววิ่ง (WalkSpeed)", 16, 120, Config.WalkSpeed, 2, function(val)
	Config.WalkSpeed = val
	applyCharacterMovement()
end)

winMove:AddToggle("เปิดกระโดดสูง (Jump Power)", Config.JumpPowerEnabled, function(val)
	Config.JumpPowerEnabled = val
	applyCharacterMovement()
end)

winMove:AddSlider("แรงกระโดด (JumpPower)", 50, 220, Config.JumpPower, 5, function(val)
	Config.JumpPower = val
	applyCharacterMovement()
end)

winMove:AddToggle("กระโดดกลางอากาศได้ไม่จำกัด", Config.InfiniteJump, function(val)
	Config.InfiniteJump = val
end)

winMove:AddSection("ทะลุสิ่งกีดขวางและวาร์ป")

local noclipToggle = winMove:AddToggle("เดินทะลุกำแพง (NoClip)", Config.NoClip, function(val)
	Config.NoClip = val
	applyCharacterMovement()
end)

winMove:AddButton("วาร์ปไปใกล้ NPC ที่ใกล้ที่สุด", function()
	local targetName = teleportToNearestNPC()
	if targetName then
		setStatus("วาร์ปไปใกล้: " .. targetName, Color3.fromRGB(120, 245, 195))
	else
		setStatus("ไม่พบ NPC ที่สามารถวาร์ปไปหาได้", Color3.fromRGB(255, 140, 140))
	end
end)

-- หมวด 4: สถานะและตั้งค่า
winSystem:AddSection("สถานะการทำงานสด")

statusWidget = winSystem:AddLabel(
	remotesReady
		and (hookInstalled and "สถานะ: Wallbang Hook พร้อมใช้งาน" or "สถานะ: Remotes พร้อมใช้งาน")
		or "สถานะ: เปิด UI แล้ว (ไม่พบ HITM Remotes ในแมพนี้)"
)

winSystem:AddSection("ธีม UI และความใสกระจก")

winSystem:AddDropdown("เลือกธีมสี UI", { "Dark", "Light", "Halloween", "Monochrome" }, 1, function(selected)
	VD_UI:ApplyTheme(selected)
end)

winSystem:AddSlider("ความโปร่งใสกระจก (Glass)", 0, 0.7, VD_UI.LiquidGlassLevel, 0.02, function(val)
	VD_UI.LiquidGlassLevel = val
	for _, entry in ipairs(VD_UI.ThemedElements) do
		local inst = entry.Instance
		if inst and inst.Parent and inst:IsA("GuiObject") and entry.Role ~= "Accent" then
			if inst.BackgroundTransparency > 0 then
				inst.BackgroundTransparency = val
			end
		end
	end
end)

winSystem:AddSection("ปุ่มลัดและจัดการ UI")

winSystem:AddKeybind("สลับยิงออโต้", Enum.KeyCode.F, function()
	Config.AutoFire = not Config.AutoFire
	autoFireToggle:Set(Config.AutoFire, false)
end)

winSystem:AddKeybind("สลับ Silent Aim", Enum.KeyCode.G, function()
	Config.SilentAim = not Config.SilentAim
	silentToggle:Set(Config.SilentAim, false)
end)

winSystem:AddKeybind("สลับวิ่งไว", Enum.KeyCode.H, function()
	Config.SpeedEnabled = not Config.SpeedEnabled
	speedToggle:Set(Config.SpeedEnabled, false)
	applyCharacterMovement()
end)

winSystem:AddButton("รีเซ็ตค่าตัวละครเป็นปกติ", function()
	Config.SpeedEnabled = false
	Config.JumpPowerEnabled = false
	Config.InfiniteJump = false
	Config.NoClip = false
	speedToggle:Set(false, false)
	noclipToggle:Set(false, false)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
	end
	setStatus("รีเซ็ตค่าตัวละครเรียบร้อยแล้ว", Color3.fromRGB(160, 220, 255))
end)

winSystem:AddButton("ปิดและลบ UI ทั้งหมด", function()
	VD_UI:DestroyAll()
end)

-- สร้าง Dock ด้านบนตรงกลาง และ HUD ปุ่มลัด
VD_UI:CreateDock({
	Position = UDim2.new(0.5, 0, 0, 10),
	ButtonWidth = 96,
})

VD_UI:CreateKeybindsHUD({
	Title = "ปุ่มลัด (RightShift = ซ่อน UI)",
	Position = UDim2.new(1, -192, 0.25, 0),
})

-- ปุ่ม RightShift เปิด/ปิด UI ทั้งหมด
local uiVisible = true
local rightShiftConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		uiVisible = not uiVisible
		VD_UI:SetAllVisible(uiVisible)
		screenGui.Enabled = uiVisible
	end
end)

-- ==========================================
-- 9. ลูปอัปเดตหลัก (RenderStepped)
-- ==========================================
local renderConn
renderConn = RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam then return end

	applyCharacterMovement()

	local targetHead, targetScreenPos = getClosestNpcInFOV()
	State.CurrentTargetHead = targetHead

	if Config.SkyDropMode and Config.SkyArc3D and targetHead and targetHead.Parent then
		-- แสดงเส้นวิถีโค้งสดแบบบางๆ ให้เห็นแนวโค้งขึ้นฟ้าแล้วตกหัวขณะล็อคเป้า
		if not arcFolder:FindFirstChild("LiveSkyArcPreview") then
			local originPos = getOriginPosition()
			local pts = sampleSmoothArc(originPos, targetHead, 18)
			if #pts >= 2 then
				local previewModel = Instance.new("Model")
				previewModel.Name = "LiveSkyArcPreview"
				previewModel.Parent = arcFolder

				local atts = {}
				for i, pos in ipairs(pts) do
					local p = Instance.new("Part")
					p.Anchored = true
					p.CanCollide = false
					p.CanQuery = false
					p.CanTouch = false
					p.Transparency = 1
					p.Size = Vector3.new(0.15, 0.15, 0.15)
					p.CFrame = CFrame.new(pos)
					p.Parent = previewModel
					local a = Instance.new("Attachment")
					a.Parent = p
					table.insert(atts, a)
				end

				for i = 1, (#atts - 1) do
					local b = Instance.new("Beam")
					b.Attachment0 = atts[i]
					b.Attachment1 = atts[i + 1]
					b.FaceCamera = true
					b.Width0 = 0.22
					b.Width1 = 0.22
					b.LightEmission = 0.6
					b.Transparency = NumberSequence.new(0.55)
					b.Color = ColorSequence.new(Color3.fromRGB(120, 210, 255), Color3.fromRGB(255, 110, 130))
					b.Parent = atts[i].Parent
				end

				task.delay(0.08, function()
					if previewModel and previewModel.Parent then
						previewModel:Destroy()
					end
				end)
			end
		end
	end

	if Config.Tracer and targetHead and targetScreenPos then
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local diff = targetScreenPos - center
		local length = diff.Magnitude
		local mid = (center + targetScreenPos) * 0.5
		local angle = math.deg(math.atan2(diff.Y, diff.X))

		tracerLine.Position = UDim2.fromOffset(mid.X, mid.Y)
		tracerLine.Size = UDim2.fromOffset(length, 2)
		tracerLine.Rotation = angle
		tracerLine.Visible = true
		fovStroke.Color = Color3.fromRGB(255, 75, 95)
	else
		tracerLine.Visible = false
		fovStroke.Color = Color3.fromRGB(0, 220, 170)
	end

	updateHighlightsAndTags()

	if Config.AutoFire and remotesReady and targetHead and targetHead.Parent then
		local now = os.clock()
		if (now - State.LastFireTime) >= Config.FireDelay then
			State.LastFireTime = now
			sendHeadShot(targetHead, Config.BurstCount)
		end
	end

	if Config.KillAura then
		local auraTarget = getClosestNpcInAura()
		pcall(updateKillAuraVisual, auraTarget ~= nil)
		if remotesReady and auraTarget and auraTarget.Parent then
			local nowAura = os.clock()
			if (nowAura - State.LastKillAuraTime) >= math.max(0.06, Config.FireDelay) then
				State.LastKillAuraTime = nowAura
				sendHeadShot(auraTarget, Config.BurstCount)
			end
		end
	else
		pcall(updateKillAuraVisual, false)
	end

	if statusWidget then
		if not remotesReady then
			setStatus("UI พร้อมใช้งาน (ไม่พบ HITM Remotes | NPC: " .. #State.CachedNPCs .. ")", Color3.fromRGB(255, 185, 95))
		elseif targetHead and targetHead.Parent then
			local modeTag = Config.SkyDropMode and " [ตกหัว]" or ""
			setStatus(
				"ล็อคเป้า" .. modeTag .. " (x" .. Config.BurstCount .. "): " .. targetHead.Parent.Name .. " (" .. #State.CachedNPCs .. " NPC)",
				Color3.fromRGB(95, 230, 145)
			)
		else
			setStatus("ไม่พบ NPC ในวง FOV (พบในแมพ " .. #State.CachedNPCs .. " ตัว)", Color3.fromRGB(165, 175, 195))
		end
	end
end)

-- ผูก Cleanup เมื่อทำลาย UI
VD_UI.OnDestroy = function()
	Config.SilentAim = false
	Config.AutoFire = false
	Config.SpeedEnabled = false
	Config.JumpPowerEnabled = false
	Config.InfiniteJump = false
	Config.NoClip = false
	Config.FullBright = false
	Config.NoFog = false
	applyLightingSettings()

	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	if rightShiftConn then
		rightShiftConn:Disconnect()
		rightShiftConn = nil
	end
	if jumpConn then
		jumpConn:Disconnect()
		jumpConn = nil
	end

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
	end
	if hlFolder and hlFolder.Parent then
		hlFolder:Destroy()
	end
	if tagFolder and tagFolder.Parent then
		tagFolder:Destroy()
	end
	if arcFolder and arcFolder.Parent then
		arcFolder:Destroy()
	end
	if auraFolder and auraFolder.Parent then
		auraFolder:Destroy()
	end
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end
end

return VD_UI

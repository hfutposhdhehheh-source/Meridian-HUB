local _0x38AA = game:GetService(string.char(80,108,97,121,101,114,115))
local _0xEE39 = game:GetService(string.char(87,111,114,107,115,112,97,99,101))
local _0xEA39 = game:GetService(string.char(67,111,114,101,71,117,105))
local _0x4FAB = game:GetService(string.char(82,117,110,83,101,114,118,105,99,101))
local _0x6548 = game:GetService(string.char(84,119,101,101,110,83,101,114,118,105,99,101))
local _0xADE1 = game:GetService(string.char(85,115,101,114,73,110,112,117,116,83,101,114,118,105,99,101))
local _0x0383 = game:GetService(string.char(76,105,103,104,116,105,110,103))
local _0xF7D5 = game:GetService(string.char(72,116,116,112,83,101,114,118,105,99,101))
local _0xCFD2 = _0xEE39.CurrentCamera
local _0x1DD4 = _0x38AA.LocalPlayerlocal _0x13F2 = {}
local function _0xE586(name, moduleTable)
_0x13F2[name] = moduleTable
return moduleTable
endlocal _0xD8E9 = _0xE586(string.char(76,111,103,103,101,114), {
MaxEntries = 250,
Logs = {},
LevelRank = { DEBUG = 1, INFO = 2, WARN = 3, ERROR = 4 },
MinLevel =string.char(73,78,70,79)})
function _0xD8E9:Record(level, _0xF15C, message)
local _0xAECD = tostring(level orstring.char(73,78,70,79))
local _0x75E0 = self.LevelRank[_0xAECD] or 2
local _0x449A = self.LevelRank[self.MinLevel] or 2
if _0x75E0 < _0x449A then return end
local _0x872E = {
Timestamp = os.clock(),
Level = _0xAECD,
Tag = tostring(_0xF15C orstring.char(67,111,114,101)),
Message = tostring(message or"")
}
table.insert(self.Logs, _0x872E)
if #self.Logs > self.MaxEntries then
table.remove(self.Logs, 1)
end
end
function _0xD8E9:Debug(_0xF15C, msg) self:Record(string.char(68,69,66,85,71), _0xF15C, msg) end
function _0xD8E9:Info(_0xF15C, msg) self:Record(string.char(73,78,70,79), _0xF15C, msg) end
function _0xD8E9:Warn(_0xF15C, msg) self:Record(string.char(87,65,82,78), _0xF15C, msg) end
function _0xD8E9:Error(_0xF15C, msg) self:Record(string.char(69,82,82,79,82), _0xF15C, msg) end
function _0xD8E9:GetRecentSummary(limit)
local _0xD467 = math.clamp(tonumber(limit) or 10, 1, #self.Logs > 0 and #self.Logs or 1)
local _0xAFE6 = {}
local _0x0CE4 = math.max(1, #self.Logs - _0xD467 + 1)
for i = _0x0CE4, #self.Logs do
local _0xA70A = self.Logs[i]
table.insert(_0xAFE6, string.format(string.char(91,37,46,50,102,93,91,37,115,93,91,37,115,93,32,37,115), _0xA70A.Timestamp, _0xA70A.Level, _0xA70A.Tag, _0xA70A.Message))
end
return table.concat(_0xAFE6,string.char(10))
endlocal _0x25C7 = _0xE586(string.char(69,114,114,111,114,66,111,117,110,100,97,114,121), {
ErrorCount = 0,
LastError = nil
})
local function _0xDEC3(contextLabel, tryFn, catchFn)
if type(tryFn) ~=string.char(102,117,110,99,116,105,111,110)then
_0xD8E9:Warn(string.char(84,114,121,67,97,116,99,104),string.char(73,110,118,97,108,105,100,32,116,114,121,70,110,32,102,111,114,32,99,111,110,116,101,120,116,58,32).. tostring(contextLabel))
return false, nil
end
local _0xEE8E, _0xCE0B = xpcall(tryFn, function(_0x9C15)
local _0xC4D3 = debug.traceback(tostring(_0x9C15), 2)
_0x25C7.ErrorCount = _0x25C7.ErrorCount + 1
_0x25C7.LastError = {
Context = tostring(contextLabel orstring.char(85,110,107,110,111,119,110)),
Error = tostring(_0x9C15),
Trace = _0xC4D3,
Time = os.clock()
}
_0xD8E9:Error(tostring(contextLabel orstring.char(84,114,121,67,97,116,99,104)), tostring(_0x9C15))
return _0xC4D3
end)
if not _0xEE8E then
if type(catchFn) ==string.char(102,117,110,99,116,105,111,110)then
pcall(catchFn, _0xCE0B)
end
return false, _0xCE0B
end
return true, _0xCE0B
end
local function _0x765B(contextLabel, fn)
local _0xEE8E, _0x5C9A = _0xDEC3(contextLabel, fn, nil)
return _0xEE8E and _0x5C9A or nil
endlocal _0x6C4B = _0xE586(string.char(86,97,108,105,100,97,116,111,114), {})
function _0x6C4B:IsValidNumber(_0xDA86, minBound, maxBound)
local _0x0614 = tonumber(_0xDA86)
if not _0x0614 or _0x0614 ~= _0x0614 or _0x0614 == math.huge or _0x0614 == -math.huge then
return false, nil
end
if minBound ~= nil and _0x0614 < minBound then
return false, nil
end
if maxBound ~= nil and _0x0614 > maxBound then
return false, nil
end
return true, _0x0614
end
function _0x6C4B:ClampNumber(_0xDA86, minBound, maxBound, fallback)
local _0xEE8E, _0x0614 = self:IsValidNumber(_0xDA86, nil, nil)
if not _0xEE8E then
return fallback
end
if minBound ~= nil and maxBound ~= nil then
return math.clamp(_0x0614, minBound, maxBound)
elseif minBound ~= nil and _0x0614 < minBound then
return minBound
elseif maxBound ~= nil and _0x0614 > maxBound then
return maxBound
end
return _0x0614
end
function _0x6C4B:IsAliveCharacter(plr)
if not plr or not plr:IsA(string.char(80,108,97,121,101,114)) then return false end
local _0x7669 = plr.Character
if not _0x7669 or not _0x7669.Parent then return false end
local _0xE72E = _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
local _0xAD7A = _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
return _0xE72E ~= nil and _0xAD7A ~= nil and _0xE72E.Health > 0
end
function _0x6C4B:IsLiveInstance(_0xC49C)
return typeof(_0xC49C) ==string.char(73,110,115,116,97,110,99,101)and _0xC49C.Parent ~= nil
endlocal _0x6746 = _0xE586(string.char(67,97,99,104,101,83,116,111,114,101), {
Entries = {}
})
function _0x6746:Get(key)
local _0x872E = self.Entries[key]
if not _0x872E then return nil, false end
if os.clock() > _0x872E.ExpiresAt then
self.Entries[key] = nil
return nil, false
end
return _0x872E.Value, true
end
function _0x6746:Set(key, value, ttlSeconds)
local _0xC833 = _0x6C4B:ClampNumber(ttlSeconds, 0.01, 60, 0.25)
self.Entries[key] = {
Value = value,
ExpiresAt = os.clock() + _0xC833
}
return value
end
function _0x6746:Invalidate(key)
if key then
self.Entries[key] = nil
else
table.clear(self.Entries)
end
endlocal _0x2679 = _0xE586(string.char(65,115,121,110,99,83,99,104,101,100,117,108,101,114), {
ActiveLoops = {}
})
function _0x2679:SpawnOnce(loopKey, intervalSec, fn)
if self.ActiveLoops[loopKey] then
return false
end
self.ActiveLoops[loopKey] = true
local _0xAD7D = _0x6C4B:ClampNumber(intervalSec, 0.01, 3600, 0.2)
task.spawn(function()
_0xDEC3(string.char(65,115,121,110,99,76,111,111,112,58).. tostring(loopKey), function()
while self.ActiveLoops[loopKey] do
fn()
task.wait(_0xAD7D)
end
end, function()
self.ActiveLoops[loopKey] = false
end)
end)
return true
end
function _0x2679:Stop(loopKey)
self.ActiveLoops[loopKey] = false
endlocal _0x3E82 = _0xE586(string.char(80,101,114,102,111,114,109,97,110,99,101,71,117,97,114,100), {
MaxWorkspaceScanPerTick = 1200,
LastCoinScanCache = nil,
LastCoinScanAt = 0
})
local function _0x2A84(gunInstance)
local _0x3CF4 = {}
if not gunInstance or not gunInstance.Parent then
return _0x3CF4
end
if gunInstance:IsA(string.char(66,97,115,101,80,97,114,116)) then
table.insert(_0x3CF4, gunInstance)
return _0x3CF4
end
local _0x7D4B = gunInstance:FindFirstChild(string.char(72,97,110,100,108,101), true)
if _0x7D4B and _0x7D4B:IsA(string.char(66,97,115,101,80,97,114,116)) then
table.insert(_0x3CF4, _0x7D4B)
end
for _, desc in ipairs(gunInstance:GetDescendants()) do
if desc:IsA(string.char(66,97,115,101,80,97,114,116)) and desc ~= _0x7D4B then
table.insert(_0x3CF4, desc)
end
end
return _0x3CF4
end
local function _0x9C26(_0xE9C7, _0x3CF4)
if not _0xE9C7 or not _0xE9C7.Parent then
return
end
for _, _0x1D0E in ipairs(_0x3CF4) do
if _0x1D0E and _0x1D0E.Parent and _0x1D0E:IsA(string.char(66,97,115,101,80,97,114,116)) then
if firetouchinterest then
pcall(function()
firetouchinterest(_0xE9C7, _0x1D0E, 0)
task.wait(0.02)
firetouchinterest(_0xE9C7, _0x1D0E, 1)
end)
end
for _, child in ipairs(_0x1D0E:GetDescendants()) do
if child:IsA(string.char(80,114,111,120,105,109,105,116,121,80,114,111,109,112,116)) and fireproximityprompt then
pcall(function()
fireproximityprompt(child)
end)
end
end
end
end
end
function _0x3E82:FindFirstGunDrop()
local _0xD739, _0x856A = _0x6746:Get(string.char(71,117,110,68,114,111,112,80,97,114,116))
if _0x856A and _0x6C4B:IsLiveInstance(_0xD739) and _0xD739.Parent then
return _0xD739
end
local _0x21B1 = nil
for _, v in ipairs(_0xEE39:GetDescendants()) do
if v.Name ==string.char(71,117,110,68,114,111,112)then
local _0x3CF4 = _0x2A84(v)
if #_0x3CF4 > 0 then
_0x21B1 = _0x3CF4[1]
break
end
end
end
if _0x21B1 then
_0x6746:Set(string.char(71,117,110,68,114,111,112,80,97,114,116), _0x21B1, 0.15)
end
return _0x21B1
endlocal _0x0C6B =string.char(77,101,114,105,100,105,97,110,72,117,98,95,77,77,50,95,67,111,110,102,105,103,95,86,52,46,57,46,106,115,111,110)local _0x2BC3 = {
WalkSpeed = 16,
JumpPower = 50,
FOVRadius = 150,
FlySpeed = 16,
FlyMode =string.char(224,184,155,224,184,129,224,184,149,224,184,180),
GunGrabMode =string.char(224,184,167,224,184,178,224,184,155,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167),
HitboxSize = 12
}_0xDEC3(string.char(67,111,110,102,105,103,76,111,97,100), function()
if readfile and isfile and isfile(_0x0C6B) then
local _0xCE07 = readfile(_0x0C6B)
if type(_0xCE07) ==string.char(115,116,114,105,110,103)and #_0xCE07 > 0 then
local _0x5B9C = _0xF7D5:JSONDecode(_0xCE07)
if type(_0x5B9C) ==string.char(116,97,98,108,101)then
for k, v in pairs(_0x5B9C) do
if _0x2BC3[k] ~= nil then
if type(_0x2BC3[k]) ==string.char(110,117,109,98,101,114)then
local _0xF7E8, _0xB871 = _0x6C4B:IsValidNumber(v, -10000, 10000)
if _0xF7E8 then
_0x2BC3[k] = _0xB871
end
elseif type(_0x2BC3[k]) ==string.char(115,116,114,105,110,103)and type(v) ==string.char(115,116,114,105,110,103)then
_0x2BC3[k] = v
else
_0x2BC3[k] = v
end
end
end
_0xD8E9:Info(string.char(67,111,110,102,105,103),string.char(76,111,97,100,101,100,32,115,97,118,101,100,32,99,111,110,102,105,103,117,114,97,116,105,111,110,32,102,114,111,109,32).. _0x0C6B)
end
end
end
end, function(_0x9C15)
_0xD8E9:Warn(string.char(67,111,110,102,105,103,76,111,97,100),string.char(70,97,108,108,98,97,99,107,32,116,111,32,100,101,102,97,117,108,116,32,99,111,110,102,105,103,58,32).. tostring(_0x9C15))
end)local function _0xFB5D()
_0xDEC3(string.char(67,111,110,102,105,103,83,97,118,101), function()
if writefile then
local _0x8C5A = _0xF7D5:JSONEncode(_0x2BC3)
writefile(_0x0C6B, _0x8C5A)
_0xD8E9:Info(string.char(67,111,110,102,105,103),string.char(83,97,118,101,100,32,99,111,110,102,105,103,117,114,97,116,105,111,110,32,115,117,99,99,101,115,115,102,117,108,108,121))
else
_0xD8E9:Warn(string.char(67,111,110,102,105,103),string.char(119,114,105,116,101,102,105,108,101,32,65,80,73,32,110,111,116,32,97,118,97,105,108,97,98,108,101,32,105,110,32,99,117,114,114,101,110,116,32,101,120,101,99,117,116,111,114))
end
end, function(_0x9C15)
_0xD8E9:Error(string.char(67,111,110,102,105,103,83,97,118,101), tostring(_0x9C15))
end)
end_0x765B(string.char(67,108,101,97,110,117,112,69,120,105,115,116,105,110,103,71,117,105,115), function()
local _0x73DB = {string.char(77,101,114,105,100,105,97,110,65,112,101,120,83,116,114,117,99,116,117,114,97,108,67,111,110,116,97,105,110,101,114),string.char(77,77,50,70,108,111,97,116,66,117,116,116,111,110,115,71,117,105),string.char(77,101,114,105,100,105,97,110,76,111,97,100,105,110,103,71,117,105),string.char(77,101,114,105,100,105,97,110,76,97,110,103,71,117,105),string.char(77,101,114,105,100,105,97,110,84,114,97,99,101,114,115,71,117,105),string.char(77,101,114,105,100,105,97,110,84,111,103,103,108,101,72,117,98,71,117,105),string.char(77,101,114,105,100,105,97,110,78,101,119,83,104,111,111,116,70,111,118,71,117,105),string.char(77,101,114,105,100,105,97,110,84,111,97,115,116,71,117,105)}
for _, guiName in ipairs(_0x73DB) do
local _0xB610 = _0xEA39:FindFirstChild(guiName)
if _0xB610 then
_0xB610:Destroy()
_0xD8E9:Debug(string.char(67,108,101,97,110,117,112),string.char(68,101,115,116,114,111,121,101,100,32,101,120,105,115,116,105,110,103,32,71,85,73,58,32).. guiName)
end
end
end)local function _0x31B2(guiInstance)
pcall(function() guiInstance.Parent = _0xEA39 end)
if not guiInstance.Parent then
local _0xECAC = _0x1DD4:FindFirstChildOfClass(string.char(80,108,97,121,101,114,71,117,105)) or _0x1DD4:WaitForChild(string.char(80,108,97,121,101,114,71,117,105))
guiInstance.Parent = _0xECAC
end
end
local _0x6070 = (_0xEE39.CurrentCamera and _0xEE39.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
local _0x2619 = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0x2619.Name =string.char(77,101,114,105,100,105,97,110,65,112,101,120,83,116,114,117,99,116,117,114,97,108,67,111,110,116,97,105,110,101,114)_0x2619.IgnoreGuiInset = true
_0x2619.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
_0x2619.Enabled = true
_0x31B2(_0x2619)
local _0x9E3F = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0x9E3F.Name =string.char(77,101,114,105,100,105,97,110,84,111,97,115,116,71,117,105)_0x9E3F.IgnoreGuiInset = true
_0x9E3F.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
_0x9E3F.DisplayOrder = 200
_0x9E3F.Enabled = true
_0x31B2(_0x9E3F)
local _0x0C4C = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0x0C4C.Name =string.char(77,77,50,70,108,111,97,116,66,117,116,116,111,110,115,71,117,105)_0x0C4C.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
_0x0C4C.Enabled = true
_0x31B2(_0x0C4C)
local _0xC034 = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0xC034.Name =string.char(77,101,114,105,100,105,97,110,84,114,97,99,101,114,115,71,117,105)_0xC034.IgnoreGuiInset = true
_0xC034.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
_0xC034.Enabled = true
_0x31B2(_0xC034)
local _0x41DB = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0x41DB.Name =string.char(77,101,114,105,100,105,97,110,78,101,119,83,104,111,111,116,70,111,118,71,117,105)_0x41DB.IgnoreGuiInset = true
_0x41DB.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
_0x41DB.Enabled = true
_0x31B2(_0x41DB)local _0x87F5 = Instance.new(string.char(70,114,97,109,101))
_0x87F5.Name =string.char(84,111,97,115,116,72,117,98)_0x87F5.Parent = _0x9E3F
_0x87F5.BackgroundTransparency = 1
_0x87F5.Position = UDim2.new(1, -310, 0, 20)
_0x87F5.Size = UDim2.new(0, 290, 0, 300)
_0x87F5.ZIndex = 50
local _0x6A1E = Instance.new(string.char(85,73,76,105,115,116,76,97,121,111,117,116))
_0x6A1E.Parent = _0x87F5
_0x6A1E.SortOrder = Enum.SortOrder.LayoutOrder
_0x6A1E.Padding = UDim.new(0, 6)
_0x6A1E.VerticalAlignment = Enum.VerticalAlignment.Top
local function _0x5F08(notificationType)
local _0x3BB6 = Color3.fromRGB(255, 140, 0)
if notificationType ==string.char(83,85,67,67,69,83,83)then
_0x3BB6 = Color3.fromRGB(255, 140, 0)
elseif notificationType ==string.char(87,65,82,78,73,78,71)then
_0x3BB6 = Color3.fromRGB(168, 85, 247)
elseif notificationType ==string.char(69,82,82,79,82)then
_0x3BB6 = Color3.fromRGB(239, 68, 68)
end
return _0x3BB6
end
local function _0xB85A(messageTitle, messageBody, notificationType)
_0xD8E9:Debug(string.char(84,111,97,115,116), tostring(messageTitle) ..string.char(32,45,32).. tostring(messageBody))
task.spawn(function()
_0xDEC3(string.char(67,104,114,105,115,116,109,97,115,84,111,97,115,116), function()
local _0x3BB6 = _0x5F08(notificationType)
local _0x643B = Instance.new(string.char(70,114,97,109,101))
_0x643B.Parent = _0x87F5
_0x643B.BackgroundColor3 = Color3.fromRGB(12, 8, 18)
_0x643B.Size = UDim2.new(1, 0, 0, 48)
_0x643B.Position = UDim2.new(1, 50, 0, 0)
_0x643B.ZIndex = 51
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x643B).CornerRadius = UDim.new(0, 8)
local _0xD4AC = Instance.new(string.char(85,73,83,116,114,111,107,101))
_0xD4AC.Color = _0x3BB6
_0xD4AC.Thickness = 1.5
_0xD4AC.Transparency = 0.2
_0xD4AC.Parent = _0x643B
local _0x6916 = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x6916.Parent = _0x643B
_0x6916.BackgroundTransparency = 1
_0x6916.Position = UDim2.new(0, 10, 0, 6)
_0x6916.Size = UDim2.new(1, -15, 0, 16)
_0x6916.Font = Enum.Font.Code
_0x6916.Text =string.char(239,191,189,239,191,189,32).. tostring(messageTitle orstring.char(78,111,116,105,102,105,99,97,116,105,111,110))
_0x6916.TextColor3 = _0x3BB6
_0x6916.TextSize = 10
_0x6916.TextXAlignment = Enum.TextXAlignment.Left
_0x6916.ZIndex = 52
local _0x551E = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x551E.Parent = _0x643B
_0x551E.BackgroundTransparency = 1
_0x551E.Position = UDim2.new(0, 10, 0, 22)
_0x551E.Size = UDim2.new(1, -15, 0, 18)
_0x551E.Font = Enum.Font.Code
_0x551E.Text = tostring(messageBody or"")
_0x551E.TextColor3 = Color3.fromRGB(216, 180, 254)
_0x551E.TextSize = 9
_0x551E.TextXAlignment = Enum.TextXAlignment.Left
_0x551E.ZIndex = 52
_0x6548:Create(_0x643B, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, 0)}):Play()
task.wait(1.0)_0x6548:Create(_0x643B, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, 50, 0, 0), BackgroundTransparency = 1}):Play()
task.wait(0.2)
if _0x6C4B:IsLiveInstance(_0x643B) then
_0x643B:Destroy()
end
end)
end)
endlocal _0x8262 = {
bg = Color3.fromRGB(22, 16, 38),
panel = Color3.fromRGB(34, 25, 58),
panel2 = Color3.fromRGB(48, 35, 82),
pink = Color3.fromRGB(220, 38, 38),
purple = Color3.fromRGB(22, 163, 74),
cyan = Color3.fromRGB(186, 230, 253),
_0xE86E = Color3.fromRGB(245, 238, 255),
sub = Color3.fromRGB(176, 163, 210),
green = Color3.fromRGB(110, 255, 170),
red = Color3.fromRGB(255, 90, 120),
off = Color3.fromRGB(70, 60, 100),
orange = Color3.fromRGB(255, 140, 0),
}
local function _0x294A(_0x4AEF, dur, props, style, _0xA2C4)
if not _0x4AEF or not _0x4AEF.Parent then return end
local _0x11BB = _0x6548:Create(
_0x4AEF,
TweenInfo.new(dur or 0.25, style or Enum.EasingStyle.Quint, _0xA2C4 or Enum.EasingDirection.Out),
props
)
_0x11BB:Play()
return _0x11BB
end
local function _0xF5B5(className, props, parent)
local _0xC49C = Instance.new(className)
for k, v in pairs(props or {}) do
_0xC49C[k] = v
end
if parent then _0xC49C.Parent = parent end
return _0xC49C
end
local function _0x9F36(parent, radius)
return _0xF5B5(string.char(85,73,67,111,114,110,101,114), { CornerRadius = UDim.new(0, radius or 10) }, parent)
end
local function _0x6F59(parent, _0x2193, thickness, transparency)
return _0xF5B5(string.char(85,73,83,116,114,111,107,101), {
Color = _0x2193 or _0x8262.purple,
Thickness = thickness or 1,
Transparency = transparency or 0.4,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, parent)
end
local function _0xF199(parent, c0, c1, rot)
return _0xF5B5(string.char(85,73,71,114,97,100,105,101,110,116), {
Color = ColorSequence.new(c0 or _0x8262.pink, c1 or _0x8262.cyan),
Rotation = rot or 0,
}, parent)
end
local function _0xEDFF(_0xD19A, x, y)
if not _0xD19A or not _0xD19A.AbsolutePosition then return end
local _0xA8B7 = _0xD19A.AbsolutePosition
local _0x005A = (typeof(x) ==string.char(110,117,109,98,101,114)) and (x - _0xA8B7.X) or (_0xD19A.AbsoluteSize.X * 0.5)
local _0xF343 = (typeof(y) ==string.char(110,117,109,98,101,114)) and (y - _0xA8B7.Y) or (_0xD19A.AbsoluteSize.Y * 0.5)
local _0x206E = _0xF5B5(string.char(70,114,97,109,101), {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromOffset(_0x005A, _0xF343),
Size = UDim2.fromOffset(0, 0),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.7,
ZIndex = (_0xD19A.ZIndex or 6) + 1,
}, _0xD19A)
_0x9F36(_0x206E, 999)
local _0x6629 = math.max(_0xD19A.AbsoluteSize.X, _0xD19A.AbsoluteSize.Y) * 2.3
_0x294A(_0x206E, 0.45, { Size = UDim2.fromOffset(_0x6629, _0x6629), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
task.delay(0.5, function()
if _0x206E and _0x206E.Parent then _0x206E:Destroy() end
end)
endlocal _0x1DAA = _0xF5B5(string.char(83,99,114,101,101,110,71,117,105), {
Name =string.char(77,101,114,105,100,105,97,110,76,111,97,100,105,110,103,71,117,105),
IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
DisplayOrder = 150,
}, nil)
_0x31B2(_0x1DAA)
local _0xD56A = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(83,97,107,117,114,97,78,105,103,104,116,66,97,99,107,100,114,111,112),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(16, 9, 28),
BorderSizePixel = 0,
ZIndex = 100,
}, _0x1DAA)
_0xF5B5(string.char(85,73,71,114,97,100,105,101,110,116), {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 16, 56)),
ColorSequenceKeypoint.new(0.55, Color3.fromRGB(20, 11, 35)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 7, 22)),
}),
Rotation = 135,
}, _0xD56A)local function _0x3639(parentContainer, baseZIndex, isCompact)
local _0x94DD = baseZIndex or 10
local _0x56A3 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(83,97,107,117,114,97,84,101,110,76,97,121,101,114,83,116,97,103,101),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = _0x94DD,
}, parentContainer)local _0x14BA = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,49,95,65,117,114,111,114,97,83,107,121),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.45),
Size = UDim2.fromScale(1.35, 1.35),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.72,
BorderSizePixel = 0,
ZIndex = _0x94DD + 1,
}, _0x56A3)
local _0x4F5A = _0xF5B5(string.char(85,73,71,114,97,100,105,101,110,116), {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 115, 198)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(145, 86, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(82, 226, 255)),
}),
Rotation = 25,
}, _0x14BA)local _0xAB8A = isCompact and 82 or 136
local _0xBBB6 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,50,95,77,111,111,110,72,97,108,111),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.76, 0, 0.24, 0),
Size = UDim2.fromOffset(_0xAB8A * 1.55, _0xAB8A * 1.55),
BackgroundColor3 = Color3.fromRGB(255, 165, 222),
BackgroundTransparency = 0.84,
BorderSizePixel = 0,
ZIndex = _0x94DD + 2,
}, _0x56A3)
_0x9F36(_0xBBB6, 999)
local _0x3A42 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,50,95,83,97,107,117,114,97,77,111,111,110),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(_0xAB8A, _0xAB8A),
BackgroundColor3 = Color3.fromRGB(255, 232, 246),
BackgroundTransparency = 0.12,
BorderSizePixel = 0,
ZIndex = _0x94DD + 3,
}, _0xBBB6)
_0x9F36(_0x3A42, 999)
local _0x8DB3 = _0x6F59(_0x3A42, Color3.fromRGB(255, 120, 205), 2.5, 0.25)local _0x2B24 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,51,95,83,116,97,114,108,105,103,104,116),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = _0x94DD + 3,
}, _0x56A3)
local _0xAC4E = {}
local _0x29E0 = isCompact and 14 or 26
for i = 1, _0x29E0 do
local _0x57B1 = math.random(2, 5)
local _0xA7A4 = _0xF5B5(string.char(70,114,97,109,101), {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(math.random(), 0, math.random() * 0.72, 0),
Size = UDim2.fromOffset(_0x57B1, _0x57B1),
BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(140, 242, 255) or Color3.fromRGB(255, 215, 240),
BackgroundTransparency = math.random(2, 7) / 10,
Rotation = 45,
BorderSizePixel = 0,
ZIndex = _0x94DD + 3,
}, _0x2B24)
_0x9F36(_0xA7A4, 999)
table.insert(_0xAC4E, {
_0x4AEF = _0xA7A4,
phase = math.random() * math.pi * 2,
speed = 1.4 + math.random() * 2.2,
baseTr = _0xA7A4.BackgroundTransparency,
})
endlocal _0x9C97 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,52,95,68,105,115,116,97,110,116,77,111,117,110,116,97,105,110),
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(-0.05, 0, 1.04, 0),
Size = UDim2.new(1.1, 0, isCompact and 0.34 or 0.30, 0),
BackgroundColor3 = Color3.fromRGB(26, 14, 42),
BackgroundTransparency = 0.15,
BorderSizePixel = 0,
ZIndex = _0x94DD + 4,
}, _0x56A3)
_0x9F36(_0x9C97, isCompact and 48 or 90)
_0x6F59(_0x9C97, Color3.fromRGB(168, 92, 255), 1, 0.65)local _0x71F3 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,53,95,83,97,107,117,114,97,77,105,115,116),
Position = UDim2.new(-0.2, 0, 0.52, 0),
Size = UDim2.new(1.4, 0, 0.34, 0),
BackgroundColor3 = Color3.fromRGB(255, 130, 208),
BackgroundTransparency = 0.9,
BorderSizePixel = 0,
ZIndex = _0x94DD + 5,
}, _0x56A3)
_0x9F36(_0x71F3, 999)local _0x739F = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,54,95,83,97,107,117,114,97,84,114,101,101),
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ZIndex = _0x94DD + 6,
}, _0x56A3)
local _0x4696 = isCompact and 18 or 28
local _0x73B3 = isCompact and 155 or 245
local _0x5A5A = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(77,97,105,110,84,114,117,110,107),
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0.05, 0, 1.02, 0),
Size = UDim2.fromOffset(_0x4696, _0x73B3),
BackgroundColor3 = Color3.fromRGB(43, 21, 39),
Rotation = -11,
BorderSizePixel = 0,
ZIndex = _0x94DD + 6,
}, _0x739F)
_0x9F36(_0x5A5A, 10)
_0x6F59(_0x5A5A, Color3.fromRGB(115, 52, 98), 1, 0.5)
local _0xE417 = {
{ _0x4820 = UDim2.new(0.08, 0, isCompact and 0.66 or 0.62, 0), sz = UDim2.fromOffset(isCompact and 76 or 128, isCompact and 9 or 13), rot = -24 },
{ _0x4820 = UDim2.new(0.11, 0, isCompact and 0.54 or 0.48, 0), sz = UDim2.fromOffset(isCompact and 62 or 104, isCompact and 7 or 10), rot = -36 },
{ _0x4820 = UDim2.new(0.14, 0, isCompact and 0.74 or 0.72, 0), sz = UDim2.fromOffset(isCompact and 54 or 88, isCompact and 6 or 9), rot = -12 },
}
local _0x00AD = {}
for _, b in ipairs(_0xE417) do
local _0x4E13 = _0xF5B5(string.char(70,114,97,109,101), {
Position = b.pos,
Size = b.sz,
BackgroundColor3 = Color3.fromRGB(52, 25, 47),
Rotation = b.rot,
BorderSizePixel = 0,
ZIndex = _0x94DD + 6,
}, _0x739F)
_0x9F36(_0x4E13, 6)
table.insert(_0x00AD, { _0x4AEF = _0x4E13, baseRot = b.rot })
endlocal _0x767F = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,55,95,83,97,107,117,114,97,67,97,110,111,112,121),
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ZIndex = _0x94DD + 7,
}, _0x56A3)
local _0x022A = {}
local _0x185F = {
Color3.fromRGB(255, 128, 206),
Color3.fromRGB(255, 168, 222),
Color3.fromRGB(244, 104, 188),
Color3.fromRGB(255, 202, 234),
}
local _0x4DBE = {
{ 0.04, 0.56, isCompact and 44 or 74 },
{ 0.11, 0.46, isCompact and 52 or 88 },
{ 0.18, 0.52, isCompact and 40 or 68 },
{ 0.22, 0.39, isCompact and 46 or 78 },
{ 0.08, 0.38, isCompact and 38 or 64 },
{ 0.17, 0.65, isCompact and 34 or 56 },
}
for idx, c in ipairs(_0x4DBE) do
local _0x0D5A = _0xF5B5(string.char(70,114,97,109,101), {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(c[1], 0, c[2], 0),
Size = UDim2.fromOffset(c[3], c[3] * 0.72),
BackgroundColor3 = _0x185F[((idx - 1) % #_0x185F) + 1],
BackgroundTransparency = 0.18,
Rotation = math.random(-18, 18),
BorderSizePixel = 0,
ZIndex = _0x94DD + 7,
}, _0x767F)
_0x9F36(_0x0D5A, 999)
_0x6F59(_0x0D5A, Color3.fromRGB(255, 220, 242), 1, 0.55)
table.insert(_0x022A, {
_0x4AEF = _0x0D5A,
basePos = _0x0D5A.Position,
phase = idx * 0.85,
})
endlocal _0x3A23 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,56,95,70,97,108,108,105,110,103,80,101,116,97,108,115),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = _0x94DD + 8,
}, _0x56A3)
local _0xDCB1 = {}
local _0x05F7 = isCompact and 14 or 28
for i = 1, _0x05F7 do
local _0xD6F8 = math.random(isCompact and 6 or 8, isCompact and 10 or 14)
local _0x77C3 = math.max(4, math.floor(_0xD6F8 * 0.65))
local _0x6B9F = _0xF5B5(string.char(70,114,97,109,101), {
Position = UDim2.new(math.random(), 0, math.random(), 0),
Size = UDim2.fromOffset(_0xD6F8, _0x77C3),
BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 214, 238) or Color3.fromRGB(255, 134, 208),
BackgroundTransparency = math.random(10, 40) / 100,
Rotation = math.random(0, 360),
BorderSizePixel = 0,
ZIndex = _0x94DD + 8,
}, _0x3A23)
_0x9F36(_0x6B9F, 6)
table.insert(_0xDCB1, {
_0x4AEF = _0x6B9F,
x = math.random(),
y = math.random(),
fallSpeed = 0.08 + math.random() * 0.11,
driftAmp = 0.03 + math.random() * 0.05,
spinSpeed = (math.random() < 0.5 and -1 or 1) * (55 + math.random() * 95),
phase = math.random() * math.pi * 2,
})
endlocal _0xA951 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,57,95,76,97,110,116,101,114,110,83,112,97,114,107,115),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = _0x94DD + 9,
}, _0x56A3)
local _0x3F05 = {}
local _0x905C = isCompact and 8 or 16
for i = 1, _0x905C do
local _0x80CB = math.random(isCompact and 5 or 7, isCompact and 9 or 13)
local _0xB071 = _0xF5B5(string.char(70,114,97,109,101), {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(math.random(), 0, math.random(), 0),
Size = UDim2.fromOffset(_0x80CB, _0x80CB),
BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(255, 196, 120) or Color3.fromRGB(255, 120, 206),
BackgroundTransparency = 0.35,
BorderSizePixel = 0,
ZIndex = _0x94DD + 9,
}, _0xA951)
_0x9F36(_0xB071, 999)
table.insert(_0x3F05, {
_0x4AEF = _0xB071,
x = math.random(),
y = math.random(),
riseSpeed = 0.05 + math.random() * 0.08,
phase = math.random() * math.pi * 2,
})
endlocal _0xAF2A = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,97,121,101,114,49,48,95,84,111,112,86,105,103,110,101,116,116,101),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.86,
BorderSizePixel = 0,
ZIndex = _0x94DD + 10,
}, _0x56A3)
_0xF5B5(string.char(85,73,71,114,97,100,105,101,110,116), {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.25),
NumberSequenceKeypoint.new(0.5, 0.92),
NumberSequenceKeypoint.new(1, 0.2),
}),
Rotation = 90,
}, _0xAF2A)
local _0x13E4 = true
local _0x3966 = _0x4FAB.RenderStepped:Connect(function(dt)
if not _0x13E4 or not _0x56A3 or not _0x56A3.Parent then return end
local _0x6D6A = os.clock()_0x4F5A.Rotation = (_0x6D6A * 14) % 360
_0x4F5A.Offset = Vector2.new(math.sin(_0x6D6A * 0.7) * 0.25, math.cos(_0x6D6A * 0.5) * 0.15)local _0x610B = 1 + math.sin(_0x6D6A * 1.8) * 0.04
_0xBBB6.Size = UDim2.fromOffset(_0xAB8A * 1.55 * _0x610B, _0xAB8A * 1.55 * _0x610B)
_0x8DB3.Transparency = 0.2 + (math.sin(_0x6D6A * 2.2) + 1) * 0.15for _, _0xCADB in ipairs(_0xAC4E) do
local _0x96A6 = (math.sin(_0x6D6A * _0xCADB.speed + _0xCADB.phase) + 1) * 0.5
_0xCADB.obj.BackgroundTransparency = math.clamp(_0xCADB.baseTr - _0x96A6 * 0.35 + (1 - _0x96A6) * 0.2, 0.05, 0.95)
end_0x71F3.Position = UDim2.new(-0.18 + math.sin(_0x6D6A * 0.45) * 0.06, 0, 0.52 + math.cos(_0x6D6A * 0.7) * 0.02, 0)for idx, _0x4E13 in ipairs(_0x00AD) do
_0x4E13.obj.Rotation = _0x4E13.baseRot + math.sin(_0x6D6A * 1.5 + idx) * 2.4
endfor _, _0x0D5A in ipairs(_0x022A) do
local _0x9D6B = math.sin(_0x6D6A * 1.3 + _0x0D5A.phase) * 0.008
local _0x5D01 = math.cos(_0x6D6A * 1.7 + _0x0D5A.phase) * 0.006
_0x0D5A.obj.Position = UDim2.new(_0x0D5A.basePos.X.Scale + _0x9D6B, 0, _0x0D5A.basePos.Y.Scale + _0x5D01, 0)
endfor _, pt in ipairs(_0xDCB1) do
pt.y = pt.y + pt.fallSpeed * dt
if pt.y > 1.08 then
pt.y = -0.08
pt.x = math.random()
end
local _0x9903 = math.sin(_0x6D6A * 2.1 + pt.phase) * pt.driftAmp
pt.obj.Position = UDim2.new(math.clamp(pt.x + _0x9903, -0.05, 1.05), 0, pt.y, 0)
pt.obj.Rotation = (pt.obj.Rotation + pt.spinSpeed * dt) % 360
endfor _, _0xB071 in ipairs(_0x3F05) do
_0xB071.y = _0xB071.y - _0xB071.riseSpeed * dt
if _0xB071.y < -0.08 then
_0xB071.y = 1.08
_0xB071.x = math.random()
end
local _0xA8D4 = math.cos(_0x6D6A * 1.6 + _0xB071.phase) * 0.025
_0xB071.obj.Position = UDim2.new(math.clamp(_0xB071.x + _0xA8D4, 0.02, 0.98), 0, _0xB071.y, 0)
end
end)
return {
Stage = _0x56A3,
Destroy = function()
_0x13E4 = false
if _0x3966 then _0x3966:Disconnect() end
if _0x56A3 and _0x56A3.Parent then _0x56A3:Destroy() end
end
}
end
local _0x0A92 = _0x3639(_0xD56A, 101, false)
local _0x0D50 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(83,97,107,117,114,97,76,111,97,100,105,110,103,67,97,114,100),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.min(430, (_0x6070 and _0x6070.X or 1280) - 32), 232),
BackgroundColor3 = Color3.fromRGB(26, 15, 44),
BackgroundTransparency = 0.14,
ZIndex = 115,
}, _0xD56A)
_0x9F36(_0x0D50, 18)
local _0x7500 = _0x6F59(_0x0D50, Color3.new(1, 1, 1), 2, 0.1)
_0xF199(_0x7500, _0x8262.pink, _0x8262.cyan, 45)
local _0xF942 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(22, 20),
Size = UDim2.new(1, -44, 0, 28),
Font = Enum.Font.GothamBlack,
Text =string.char(239,191,189,239,191,189,32,77,69,82,73,68,73,65,78,32,72,85,66,32,47,47,32,67,72,82,73,83,84,77,65,83,32,87,73,78,84,69,82,32,226,156,191),
TextColor3 = Color3.new(1, 1, 1),
TextSize = 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 116,
}, _0x0D50)
_0xF199(_0xF942, _0x8262.pink, _0x8262.cyan, 0)
local _0x4BB8 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(22, 50),
Size = UDim2.new(1, -44, 0, 34),
Font = Enum.Font.Gotham,
Text =string.char(224,184,129,224,184,179,224,184,165,224,184,177,224,184,135,224,184,155,224,184,165,224,184,184,224,184,129,224,184,137,224,184,178,224,184,129,224,184,132,224,184,163,224,184,180,224,184,170,224,184,149,224,185,140,224,184,161,224,184,178,224,184,170,32,49,48,32,224,185,128,224,184,165,224,185,128,224,184,162,224,184,173,224,184,163,224,185,140,224,185,129,224,184,165,224,184,176,224,184,163,224,184,176,224,184,154,224,184,154,224,184,151,224,184,177,224,185,137,224,184,135,224,184,171,224,184,161,224,184,148,224,184,130,224,184,173,224,184,135,32,86,52,46,57,46,46,46),
TextColor3 = _0x8262.sub,
TextSize = 11,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 116,
}, _0x0D50)
local _0x0DA4 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(22, 90),
Size = UDim2.new(1, -44, 0, 18),
Font = Enum.Font.GothamBold,
Text =string.char(226,156,166,32,76,97,121,101,114,115,32,49,45,49,48,58,32,65,117,114,111,114,97,32,226,128,162,32,77,111,111,110,32,226,128,162,32,83,116,97,114,115,32,226,128,162,32,77,111,117,110,116,97,105,110,32,226,128,162,32,77,105,115,116,32,226,128,162,32,84,114,101,101,32,226,128,162,32,66,108,111,111,109,32,226,128,162,32,80,101,116,97,108,115,32,226,128,162,32,83,112,97,114,107,115,32,226,128,162,32,82,105,109),
TextColor3 = _0x8262.cyan,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 116,
}, _0x0D50)
local _0x857A = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = Color3.fromRGB(14, 8, 25),
Position = UDim2.new(0, 22, 0, 122),
Size = UDim2.new(1, -44, 0, 26),
ZIndex = 116,
}, _0x0D50)
_0x9F36(_0x857A, 10)
_0x6F59(_0x857A, _0x8262.purple, 1.2, 0.35)
local _0x4A71 = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = Color3.new(1, 1, 1),
Size = UDim2.new(0, 0, 1, 0),
ZIndex = 117,
}, _0x857A)
_0x9F36(_0x4A71, 10)
_0xF199(_0x4A71, _0x8262.pink, _0x8262.cyan, 0)
local _0xB158 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
Font = Enum.Font.GothamBold,
Text =string.char(48,37),
TextColor3 = Color3.new(1, 1, 1),
TextSize = 12,
ZIndex = 118,
}, _0x857A)
local _0x1162 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(22, 162),
Size = UDim2.new(1, -44, 0, 44),
Font = Enum.Font.Gotham,
Text =string.char(226,156,191,32,49,48,45,76,97,121,101,114,32,80,114,111,99,101,100,117,114,97,108,32,83,97,107,117,114,97,32,69,110,103,105,110,101,32,226,128,162,32,90,101,114,111,32,86,105,100,101,111,32,68,101,112,101,110,100,101,110,99,121,10,224,185,128,224,184,149,224,184,163,224,184,181,224,184,162,224,184,161,224,184,158,224,184,163,224,185,137,224,184,173,224,184,161,224,185,128,224,184,130,224,185,137,224,184,178,224,184,170,224,184,185,224,185,136,224,184,163,224,184,176,224,184,154,224,184,154,224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,184,160,224,184,178,224,184,169,224,184,178,224,185,129,224,184,165,224,184,176,224,185,129,224,184,148,224,184,138,224,184,154,224,184,173,224,184,163,224,185,140,224,184,148,224,184,171,224,184,165,224,184,177,224,184,129),
TextColor3 = _0x8262.sub,
TextSize = 10,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 116,
}, _0x0D50)
task.spawn(function()
_0xDEC3(string.char(76,111,97,100,105,110,103,80,114,111,103,114,101,115,115,66,97,114,49,48,76,97,121,101,114), function()
local _0x73AB = 5.0
local _0x3326 = tick()
while true do
local _0xB344 = tick() - _0x3326
local _0xDC7D = math.clamp(_0xB344 / _0x73AB, 0, 1)
local _0x673F = math.floor(_0xDC7D * 100)
_0x4A71.Size = UDim2.new(_0xDC7D, 0, 1, 0)
_0xB158.Text = _0x673F ..string.char(37)if _0x673F < 25 then
_0x4BB8.Text =string.char(226,156,191,32,76,97,121,101,114,32,49,226,128,147,51,58,32,224,184,129,224,184,179,224,184,165,224,184,177,224,184,135,224,184,136,224,184,177,224,184,148,224,184,137,224,184,178,224,184,129,224,184,151,224,185,137,224,184,173,224,184,135,224,184,159,224,185,137,224,184,178,224,184,139,224,184,178,224,184,129,224,184,184,224,184,163,224,184,176,32,224,184,148,224,184,167,224,184,135,224,184,136,224,184,177,224,184,153,224,184,151,224,184,163,224,185,140,32,224,185,129,224,184,165,224,184,176,224,184,171,224,184,161,224,184,185,224,185,136,224,184,148,224,184,178,224,184,167,46,46,46)elseif _0x673F < 55 then
_0x4BB8.Text =string.char(226,156,191,32,76,97,121,101,114,32,52,226,128,147,55,58,32,224,184,129,224,184,179,224,184,165,224,184,177,224,184,135,224,184,167,224,184,178,224,184,148,224,184,151,224,184,180,224,184,167,224,185,128,224,184,130,224,184,178,32,224,184,171,224,184,161,224,184,173,224,184,129,32,224,184,165,224,184,179,224,184,149,224,185,137,224,184,153,224,184,139,224,184,178,224,184,129,224,184,184,224,184,163,224,184,176,32,224,185,129,224,184,165,224,184,176,224,184,158,224,184,184,224,185,136,224,184,161,224,184,148,224,184,173,224,184,129,224,184,154,224,184,178,224,184,153,46,46,46)elseif _0x673F < 85 then
_0x4BB8.Text =string.char(226,156,191,32,76,97,121,101,114,32,56,226,128,147,49,48,58,32,224,184,129,224,184,179,224,184,165,224,184,177,224,184,135,224,184,155,224,184,165,224,185,136,224,184,173,224,184,162,224,184,129,224,184,165,224,184,181,224,184,154,224,184,139,224,184,178,224,184,129,224,184,184,224,184,163,224,184,176,224,184,163,224,185,136,224,184,167,224,184,135,32,224,185,129,224,184,170,224,184,135,224,185,130,224,184,132,224,184,161,32,224,185,129,224,184,165,224,184,176,224,184,161,224,185,136,224,184,178,224,184,153,224,185,129,224,184,170,224,184,135,224,184,130,224,184,173,224,184,154,224,184,136,224,184,173,46,46,46)else
_0x4BB8.Text =string.char(226,156,191,32,224,184,170,224,184,161,224,184,154,224,184,185,224,184,163,224,184,147,224,185,140,32,49,48,48,37,32,226,128,148,32,224,184,129,224,184,179,224,184,165,224,184,177,224,184,135,224,185,128,224,184,155,224,184,180,224,184,148,224,184,171,224,184,153,224,185,137,224,184,178,224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,184,160,224,184,178,224,184,169,224,184,178,46,46,46)end
if _0xDC7D >= 1 then break end
task.wait(0.03)
end
if _0x0A92 and _0x0A92.Destroy then
_0x0A92.Destroy()
end
if _0x6C4B:IsLiveInstance(_0x1DAA) then
_0x1DAA:Destroy()
end
end)
end)
task.wait(5.1)local _0xC673 =string.char(84,72)local _0x333D = _0xF5B5(string.char(83,99,114,101,101,110,71,117,105), {
Name =string.char(77,101,114,105,100,105,97,110,76,97,110,103,71,117,105),
IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
DisplayOrder = 140,
}, nil)
_0x31B2(_0x333D)
local _0x9721 = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = Color3.fromRGB(16, 9, 28),
Size = UDim2.fromScale(1, 1),
BorderSizePixel = 0,
ZIndex = 100,
}, _0x333D)
_0xF5B5(string.char(85,73,71,114,97,100,105,101,110,116), {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 16, 56)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 8, 24)),
}),
Rotation = 120,
}, _0x9721)
local _0x4FA3 = _0x3639(_0x9721, 101, false)
local _0x598B = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = Color3.fromRGB(26, 15, 44),
BackgroundTransparency = 0.14,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.min(410, (_0x6070 and _0x6070.X or 1280) - 32), 246),
ZIndex = 115,
}, _0x9721)
_0x9F36(_0x598B, 18)
local _0x6430 = _0x6F59(_0x598B, Color3.new(1, 1, 1), 2, 0.1)
_0xF199(_0x6430, _0x8262.pink, _0x8262.cyan, 45)
local _0x2178 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(22, 20),
Size = UDim2.new(1, -44, 0, 26),
Font = Enum.Font.GothamBlack,
Text =string.char(226,156,191,32,83,69,76,69,67,84,32,76,65,78,71,85,65,71,69,32,47,47,32,224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,184,160,224,184,178,224,184,169,224,184,178,32,226,156,191),
TextColor3 = Color3.new(1, 1, 1),
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 116,
}, _0x598B)
_0xF199(_0x2178, _0x8262.pink, _0x8262.cyan, 0)
_0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(22, 48),
Size = UDim2.new(1, -44, 0, 20),
Font = Enum.Font.Gotham,
Text =string.char(224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,184,160,224,184,178,224,184,169,224,184,178,224,184,170,224,184,179,224,184,171,224,184,163,224,184,177,224,184,154,32,77,101,114,105,100,105,97,110,32,72,117,98,32,224,184,152,224,184,181,224,184,161,224,184,132,224,184,163,224,184,180,224,184,170,224,184,149,224,185,140,224,184,161,224,184,178,224,184,170,32,49,48,32,224,185,128,224,184,165,224,185,128,224,184,162,224,184,173,224,184,163,224,185,140,58),
TextColor3 = _0x8262.sub,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 116,
}, _0x598B)
local _0xBBFA = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.15,
Position = UDim2.new(0, 22, 0, 86),
Size = UDim2.new(1, -44, 0, 50),
Font = Enum.Font.GothamBold,
Text =string.char(226,156,191,32,224,184,160,224,184,178,224,184,169,224,184,178,224,185,132,224,184,151,224,184,162,32,40,84,104,97,105,41),
TextColor3 = Color3.new(1, 1, 1),
TextSize = 13,
AutoButtonColor = false,
ClipsDescendants = true,
ZIndex = 116,
}, _0x598B)
_0x9F36(_0xBBFA, 12)
_0x6F59(_0xBBFA, _0x8262.pink, 1.5, 0.25)
local _0x039A = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.15,
Position = UDim2.new(0, 22, 0, 152),
Size = UDim2.new(1, -44, 0, 50),
Font = Enum.Font.GothamBold,
Text =string.char(226,156,191,32,69,110,103,108,105,115,104,32,40,69,110,103,108,105,115,104,41),
TextColor3 = Color3.new(1, 1, 1),
TextSize = 13,
AutoButtonColor = false,
ClipsDescendants = true,
ZIndex = 116,
}, _0x598B)
_0x9F36(_0x039A, 12)
_0x6F59(_0x039A, _0x8262.cyan, 1.5, 0.25)
local _0xD0EA = false
local function _0xC80C(langCode, x, y)
if _0xD0EA then return end
_0xC673 = langCode
_0xEDFF(langCode ==string.char(84,72)and _0xBBFA or _0x039A, x, y)
_0xD0EA = true
task.delay(0.12, function()
if _0x4FA3 and _0x4FA3.Destroy then
_0x4FA3.Destroy()
end
if _0x333D and _0x333D.Parent then
_0x333D:Destroy()
end
end)
_0xD8E9:Info(string.char(76,97,110,103,117,97,103,101),string.char(83,101,108,101,99,116,101,100,32).. tostring(langCode))
end
_0xBBFA.MouseButton1Click:Connect(function(x, y) _0xC80C(string.char(84,72), x, y) end)
_0x039A.MouseButton1Click:Connect(function(x, y) _0xC80C(string.char(69,78), x, y) end)
repeat task.wait() until _0xD0EA
_0x2619.Enabled = true
_0x0C4C.Enabled = true
_0xC034.Enabled = true
_0x41DB.Enabled = truelocal _0x8211 = {
TH = {
hubTitle =string.char(239,191,189,239,191,189,32,77,69,82,73,68,73,65,78,32,72,85,66,32,47,47,32,86,52,46,57,32,88,77,65,83,32,226,157,132,239,184,143),
hideUI =string.char(226,156,149,32,224,184,139,224,185,136,224,184,173,224,184,153,32,85,73),
showUI =string.char(224,184,132,224,184,183,224,184,153,224,184,138,224,184,181,224,184,158,32,85,73),
showUIToast =string.char(224,185,128,224,184,155,224,184,180,224,184,148,224,184,171,224,184,153,224,185,137,224,184,178,224,184,149,224,185,136,224,184,178,224,184,135,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136),
hideUIToast =string.char(224,184,162,224,185,136,224,184,173,224,184,171,224,184,153,224,185,137,224,184,178,224,184,149,224,185,136,224,184,178,224,184,135,224,185,128,224,184,163,224,184,181,224,184,162,224,184,154,224,184,163,224,185,137,224,184,173,224,184,162),
_0x0A9B =string.char(224,185,128,224,184,161,224,184,153,224,184,185,224,184,171,224,184,165,224,184,177,224,184,129),
_0x0A80 =string.char(224,184,161,224,184,173,224,184,135,224,184,156,224,184,185,224,185,137,224,185,128,224,184,165,224,185,136,224,184,153),
_0x8F40 =string.char(224,184,153,224,184,178,224,184,162,224,184,173,224,184,179,224,185,128,224,184,160,224,184,173),
_0x9EF0 =string.char(224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163),
_0x5E67 =string.char(224,184,167,224,184,178,224,184,163,224,185,140,224,184,155),
_0x8855 =string.char(224,184,159,224,184,178,224,184,163,224,185,140,224,184,161,224,184,130,224,184,173,224,184,135,224,184,130,224,184,167,224,184,177,224,184,141),
_0xF390 =string.char(224,184,154,224,184,177,224,184,153,224,184,151,224,184,182,224,184,129,224,184,173,224,184,177,224,184,158,224,185,128,224,184,148,224,184,151),
_0xA89D =string.char(224,184,149,224,184,177,224,185,137,224,184,135,224,184,132,224,185,136,224,184,178),
_0xDD10 =string.char(224,184,167,224,184,180,224,184,152,224,184,181,224,185,131,224,184,138,224,185,137,224,184,135,224,184,178,224,184,153),mMoveHead =string.char(62,62,32,226,154,161,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,155,224,184,163,224,184,177,224,184,154,224,185,129,224,184,149,224,185,136,224,184,135,224,184,129,224,184,178,224,184,163,224,185,128,224,184,132,224,184,165,224,184,183,224,185,136,224,184,173,224,184,153,224,185,132,224,184,171,224,184,167),
mWalk =string.char(224,184,167,224,184,180,224,185,136,224,184,135,224,185,128,224,184,163,224,185,135,224,184,167,224,184,158,224,184,180,224,185,128,224,184,168,224,184,169),
mJump =string.char(224,184,129,224,184,163,224,184,176,224,185,130,224,184,148,224,184,148,224,184,170,224,184,185,224,184,135,224,184,158,224,184,180,224,185,128,224,184,168,224,184,169),
mInfJump =string.char(224,184,129,224,184,163,224,184,176,224,185,130,224,184,148,224,184,148,224,185,132,224,184,161,224,185,136,224,184,136,224,184,179,224,184,129,224,184,177,224,184,148,32,40,73,110,102,32,74,117,109,112,41),
mDashHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,158,224,184,184,224,185,136,224,184,135,224,184,149,224,184,177,224,184,167,224,185,130,224,184,161,224,185,128,224,184,161,224,184,153,224,184,149,224,184,177,224,184,161),
mDashToggle =string.char(224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,173,224,184,162,224,184,158,224,184,184,224,185,136,224,184,135,224,184,149,224,184,177,224,184,167,224,184,148,224,185,136,224,184,167,224,184,153),
mDashPower =string.char(224,184,132,224,184,167,224,184,178,224,184,161,224,185,129,224,184,163,224,184,135,224,184,129,224,184,178,224,184,163,224,184,158,224,184,184,224,185,136,224,184,135),
mUtilHead =string.char(62,62,32,239,191,189,239,191,189,239,184,143,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,155,224,185,137,224,184,173,224,184,135,224,184,129,224,184,177,224,184,153,32,38,32,224,184,139,224,184,177,224,184,158,224,184,158,224,184,173,224,184,163,224,185,140,224,184,149),
mWalkThrough =string.char(224,185,128,224,184,148,224,184,180,224,184,153,224,184,151,224,184,176,224,184,165,224,184,184,224,184,156,224,184,185,224,185,137,224,185,128,224,184,165,224,185,136,224,184,153,224,184,173,224,184,183,224,185,136,224,184,153),
mAntiFling =string.char(224,184,129,224,184,177,224,184,153,224,185,130,224,184,155,224,184,163,224,184,148,224,184,181,224,184,148,32,40,65,110,116,105,45,70,108,105,110,103,41),
mFullbright =string.char(224,185,128,224,184,155,224,184,180,224,184,148,224,185,129,224,184,170,224,184,135,224,184,170,224,184,167,224,185,136,224,184,178,224,184,135,224,184,170,224,184,185,224,184,135,224,184,170,224,184,184,224,184,148),
mNoclip =string.char(224,184,151,224,184,176,224,184,165,224,184,184,224,184,129,224,184,179,224,185,129,224,184,158,224,184,135,224,184,151,224,184,177,224,185,136,224,184,167,224,185,129,224,184,161,224,184,158,32,40,78,111,99,108,105,112,41),
mFpsBoost =string.char(224,185,128,224,184,158,224,184,180,224,185,136,224,184,161,224,184,132,224,184,167,224,184,178,224,184,161,224,184,165,224,184,183,224,185,136,224,184,153,32,40,70,80,83,32,66,111,111,115,116,41),espHead =string.char(62,62,32,239,191,189,239,191,189,239,184,143,32,224,184,163,224,184,176,224,184,154,224,184,154,32,69,83,80,32,224,184,149,224,184,178,224,184,151,224,184,180,224,184,158,224,184,162,224,185,140,224,184,130,224,184,177,224,185,137,224,184,153,224,184,170,224,184,185,224,184,135),
_0x7E27 =string.char(224,184,161,224,184,173,224,184,135,224,184,156,224,184,185,224,185,137,224,185,128,224,184,165,224,185,136,224,184,153,224,184,151,224,184,177,224,185,136,224,184,167,224,185,132,224,184,155,32,40,73,110,110,111,99,101,110,116,41),
espMurder =string.char(224,184,161,224,184,173,224,184,135,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163,32,40,77,117,114,100,101,114,101,114,41),
_0x5C40 =string.char(224,184,161,224,184,173,224,184,135,224,184,153,224,184,178,224,184,162,224,184,173,224,184,179,224,185,128,224,184,160,224,184,173,32,40,83,104,101,114,105,102,102,47,71,117,110,41),
_0x93D9 =string.char(224,184,161,224,184,173,224,184,135,224,184,155,224,184,183,224,184,153,224,184,149,224,184,129,224,184,154,224,184,153,224,184,158,224,184,183,224,185,137,224,184,153,32,40,71,117,110,68,114,111,112,32,69,83,80,41),
_0x5C03 =string.char(224,185,128,224,184,170,224,185,137,224,184,153,224,184,165,224,184,178,224,184,129,224,185,128,224,184,155,224,185,137,224,184,178,32,69,83,80,32,40,84,114,97,99,101,114,41),
_0xE07D =string.char(224,184,129,224,184,165,224,185,136,224,184,173,224,184,135,224,184,132,224,184,163,224,184,173,224,184,154,224,184,149,224,184,177,224,184,167,32,69,83,80,32,40,66,111,120,41),gunHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,153,224,184,178,224,184,162,224,184,173,224,184,179,224,185,128,224,184,160,224,184,173,32,38,32,224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,185,130,224,184,171,224,184,161,224,184,148,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153),
gunGrabMode =string.char(224,185,130,224,184,171,224,184,161,224,184,148,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,173,224,184,177,224,184,149,224,185,130,224,184,153,224,184,161,224,184,177,224,184,149,224,184,180),
gunGrabBtn =string.char(224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,173,224,184,162,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,148,224,185,136,224,184,167,224,184,153),
gunShootBtn =string.char(224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,173,224,184,162,224,184,162,224,184,180,224,184,135,224,184,148,224,184,177,224,184,129,224,184,171,224,184,153,224,185,137,224,184,178,32,40,65,105,109,98,111,116,41),
gunNewShootHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,32,40,70,79,86,32,72,101,97,100,45,76,111,99,107,41),
gunNewShootToggle =string.char(224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136),
gunNewShootFov =string.char(224,184,130,224,184,153,224,184,178,224,184,148,224,184,167,224,184,135,32,70,79,86,32,40,49,48,32,45,32,49,48,48,48,41),
gunAutoGrabToggle =string.char(224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,173,224,184,177,224,184,149,224,185,130,224,184,153,224,184,161,224,184,177,224,184,149,224,184,180,32,40,65,117,116,111,32,71,114,97,98,32,71,117,110,41),
gunAutoFovShootToggle =string.char(224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,184,162,224,184,180,224,184,135,224,184,148,224,184,177,224,184,129,224,184,171,224,184,153,224,185,137,224,184,178,224,185,128,224,184,161,224,184,183,224,185,136,224,184,173,224,184,173,224,184,162,224,184,185,224,185,136,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86,32,40,65,117,116,111,32,70,105,114,101,41),murdHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,130,224,184,162,224,184,178,224,184,162,224,184,174,224,184,180,224,184,149,224,184,154,224,184,165,224,185,135,224,184,173,224,184,129,32,40,72,105,116,98,111,120,32,69,120,116,101,110,100,101,114,41),
murdHitbox =string.char(224,184,130,224,184,162,224,184,178,224,184,162,224,184,130,224,184,153,224,184,178,224,184,148,224,184,149,224,184,177,224,184,167,224,184,168,224,184,177,224,184,149,224,184,163,224,184,185),
murdMassHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,134,224,185,136,224,184,178,224,184,171,224,184,161,224,184,185,224,185,136,32,40,77,97,115,115,32,75,105,108,108,41),
murdKillAll =string.char(224,184,134,224,185,136,224,184,178,224,184,151,224,184,184,224,184,129,224,184,132,224,184,153,224,184,151,224,184,177,224,184,153,224,184,151,224,184,181,32,40,75,105,108,108,32,65,108,108,41),
murdAutoKill =string.char(224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,184,134,224,185,136,224,184,178,224,184,151,224,184,184,224,184,129,224,184,132,224,184,153,32,40,65,117,116,111,32,75,105,108,108,41),tpHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,184,148,224,185,136,224,184,167,224,184,153),
tpSheriff =string.char(224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,185,132,224,184,155,224,184,171,224,184,178,224,184,153,224,184,178,224,184,162,224,184,173,224,184,179,224,185,128,224,184,160,224,184,173),
tpMurder =string.char(224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,185,132,224,184,155,224,184,171,224,184,178,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163),
tpFriendHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,184,171,224,184,178,224,185,128,224,184,158,224,184,183,224,185,136,224,184,173,224,184,153,224,184,163,224,184,176,224,184,154,224,184,184,224,184,138,224,184,183,224,185,136,224,184,173),
tpDropdown =string.char(224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,185,128,224,184,158,224,184,183,224,185,136,224,184,173,224,184,153),
tpButton =string.char(224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,185,132,224,184,155,224,184,171,224,184,178,224,185,128,224,184,158,224,184,183,224,185,136,224,184,173,224,184,153),farmHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,159,224,184,178,224,184,163,224,185,140,224,184,161,224,184,130,224,184,173,224,184,135,224,184,130,224,184,167,224,184,177,224,184,141,224,184,173,224,184,181,224,185,128,224,184,167,224,185,137,224,184,153,224,184,151,224,185,140,224,185,128,224,184,170,224,184,150,224,184,181,224,184,162,224,184,163,224,184,170,224,184,185,224,184,135,224,184,170,224,184,184,224,184,148),
farmWarnTitle =string.char(226,154,160,239,184,143,32,224,184,132,224,184,179,224,185,128,224,184,149,224,184,183,224,184,173,224,184,153,224,184,132,224,184,167,224,184,178,224,184,161,224,184,155,224,184,165,224,184,173,224,184,148,224,184,160,224,184,177,224,184,162),
farmWarnDesc =string.char(224,184,132,224,184,167,224,184,178,224,184,161,224,185,128,224,184,163,224,185,135,224,184,167,224,185,129,224,184,153,224,184,176,224,184,153,224,184,179,224,185,132,224,184,161,224,185,136,224,185,128,224,184,129,224,184,180,224,184,153,32,49,57,32,224,184,155,224,185,137,224,184,173,224,184,135,224,184,129,224,184,177,224,184,153,224,184,163,224,184,176,224,184,154,224,184,154,224,184,149,224,184,163,224,184,167,224,184,136,224,184,136,224,184,177,224,184,154,224,185,129,224,184,154,224,184,153),
farmSpeed =string.char(224,184,132,224,184,167,224,184,178,224,184,161,224,185,128,224,184,163,224,185,135,224,184,167,224,184,159,224,184,178,224,184,163,224,185,140,224,184,161,224,184,165,224,184,173,224,184,162),
farmMode =string.char(224,184,151,224,185,136,224,184,178,224,184,151,224,184,178,224,184,135,224,184,149,224,184,177,224,184,167,224,184,165,224,184,176,224,184,132,224,184,163,224,184,149,224,184,173,224,184,153,224,184,159,224,184,178,224,184,163,224,185,140,224,184,161),
farmReset =string.char(224,184,163,224,184,181,224,184,149,224,184,177,224,184,167,224,184,173,224,184,177,224,184,149,224,185,130,224,184,153,224,184,161,224,184,177,224,184,149,224,184,180,224,185,128,224,184,161,224,184,183,224,185,136,224,184,173,224,185,128,224,184,171,224,184,163,224,184,181,224,184,162,224,184,141,224,184,171,224,184,161,224,184,148),
farmToggle =string.char(224,185,128,224,184,163,224,184,180,224,185,136,224,184,161,224,184,159,224,184,178,224,184,163,224,185,140,224,184,161,224,184,130,224,184,173,224,184,135,224,184,130,224,184,167,224,184,177,224,184,141,224,184,173,224,184,177,224,184,149,224,185,130,224,184,153,224,184,161,224,184,177,224,184,149,224,184,180),
farmSecHead =string.char(62,62,32,239,191,189,239,191,189,239,184,143,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,155,224,185,137,224,184,173,224,184,135,224,184,129,224,184,177,224,184,153,224,184,132,224,184,167,224,184,178,224,184,161,224,184,155,224,184,165,224,184,173,224,184,148,224,184,160,224,184,177,224,184,162),
farmAntiAfk =string.char(224,184,163,224,184,176,224,184,154,224,184,154,224,184,155,224,185,137,224,184,173,224,184,135,224,184,129,224,184,177,224,184,153,224,185,130,224,184,148,224,184,153,224,185,128,224,184,149,224,184,176,32,65,70,75),upHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,154,224,184,177,224,184,153,224,184,151,224,184,182,224,184,129,224,184,129,224,184,178,224,184,163,224,184,173,224,184,177,224,184,158,224,185,128,224,184,148,224,184,151,224,185,128,224,184,167,224,184,173,224,184,163,224,185,140,224,184,138,224,184,177,224,184,153,224,184,165,224,185,136,224,184,178,224,184,170,224,184,184,224,184,148,32,40,86,52,46,57,32,65,112,101,120,41),
up1Title =string.char(239,191,189,239,191,189,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,32,40,70,79,86,32,49,48,45,49,48,48,48,32,43,32,224,185,128,224,184,170,224,185,137,224,184,153,224,184,165,224,185,135,224,184,173,224,184,129,224,184,171,224,184,177,224,184,167,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163,41),
up1Desc =string.char(224,185,128,224,184,158,224,184,180,224,185,136,224,184,161,224,185,130,224,184,171,224,184,161,224,184,148,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,224,184,158,224,184,163,224,185,137,224,184,173,224,184,161,224,184,167,224,184,135,32,70,79,86,32,224,184,155,224,184,163,224,184,177,224,184,154,224,184,130,224,184,153,224,184,178,224,184,148,224,185,132,224,184,148,224,185,137,32,224,185,130,224,184,162,224,184,135,224,185,128,224,184,170,224,185,137,224,184,153,224,185,132,224,184,155,224,184,151,224,184,181,224,185,136,224,184,171,224,184,177,224,184,167,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163,224,184,173,224,184,177,224,184,149,224,185,130,224,184,153,224,184,161,224,184,177,224,184,149,224,184,180,32,224,185,129,224,184,165,224,184,176,224,184,132,224,184,179,224,184,153,224,184,167,224,184,147,224,184,148,224,184,177,224,184,129,224,184,171,224,184,153,224,185,137,224,184,178,224,184,136,224,184,178,224,184,129,224,184,132,224,184,167,224,184,178,224,184,161,224,185,128,224,184,163,224,185,135,224,184,167,32,224,184,155,224,184,180,224,184,135,32,224,185,129,224,184,165,224,184,176,32,70,80,83),
up2Title =string.char(239,191,189,239,191,189,32,224,184,132,224,184,135,224,184,163,224,184,176,224,184,154,224,184,154,224,184,162,224,184,180,224,184,135,224,184,148,224,184,177,224,184,129,224,184,171,224,184,153,224,185,137,224,184,178,224,185,128,224,184,148,224,184,180,224,184,161,224,185,132,224,184,167,224,185,137,224,184,132,224,184,163,224,184,154,32,49,48,48,37),
up2Desc =string.char(224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,185,131,224,184,138,224,185,137,224,184,135,224,184,178,224,184,153,224,185,132,224,184,148,224,185,137,224,184,173,224,184,180,224,184,170,224,184,163,224,184,176,224,184,151,224,184,177,224,185,137,224,184,135,32,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,32,40,70,79,86,32,72,101,97,100,45,76,111,99,107,41,32,224,185,129,224,184,165,224,184,176,32,224,184,162,224,184,180,224,184,135,224,184,148,224,184,177,224,184,129,224,184,171,224,184,153,224,185,137,224,184,178,32,40,224,185,128,224,184,129,224,185,136,224,184,178,41,32,224,185,131,224,184,153,224,184,171,224,184,161,224,184,167,224,184,148,224,184,153,224,184,178,224,184,162,224,184,173,224,184,179,224,185,128,224,184,160,224,184,173),
up3Title =string.char(239,191,189,239,191,189,239,184,143,32,224,185,130,224,184,132,224,184,163,224,184,135,224,184,170,224,184,163,224,185,137,224,184,178,224,184,135,32,86,52,46,57,32,224,185,128,224,184,170,224,184,150,224,184,181,224,184,162,224,184,163,224,184,170,224,184,185,224,184,135,32,224,185,132,224,184,163,224,185,137,224,184,154,224,184,177,224,184,132),
up3Desc =string.char(224,184,155,224,184,163,224,184,177,224,184,154,224,184,155,224,184,163,224,184,184,224,184,135,224,184,129,224,184,178,224,184,163,224,185,128,224,184,138,224,185,135,224,184,129,224,184,170,224,184,180,224,185,136,224,184,135,224,184,129,224,184,181,224,184,148,224,184,130,224,184,167,224,184,178,224,184,135,32,82,97,121,99,97,115,116,44,32,224,185,129,224,184,132,224,184,138,224,184,154,224,184,151,224,184,154,224,184,178,224,184,151,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163,32,224,185,129,224,184,165,224,184,176,224,184,129,224,184,178,224,184,163,224,184,136,224,184,177,224,184,148,224,184,129,224,184,178,224,184,163,32,69,114,114,111,114,32,224,185,129,224,184,154,224,184,154,32,84,114,121,47,67,97,116,99,104,32,224,185,128,224,184,149,224,185,135,224,184,161,224,184,163,224,184,185,224,184,155,224,185,129,224,184,154,224,184,154),cfgHead =string.char(62,62,32,226,154,153,239,184,143,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,154,224,184,177,224,184,153,224,184,151,224,184,182,224,184,129,224,185,129,224,184,165,224,184,176,224,184,136,224,184,177,224,184,148,224,184,129,224,184,178,224,184,163,224,184,129,224,184,178,224,184,163,224,184,149,224,184,177,224,185,137,224,184,135,224,184,132,224,185,136,224,184,178),
cfgSave =string.char(224,184,154,224,184,177,224,184,153,224,184,151,224,184,182,224,184,129,224,184,129,224,184,178,224,184,163,224,184,149,224,184,177,224,185,137,224,184,135,224,184,132,224,185,136,224,184,178,224,184,155,224,184,177,224,184,136,224,184,136,224,184,184,224,184,154,224,184,177,224,184,153),
cfgReset =string.char(224,184,163,224,184,181,224,185,128,224,184,139,224,185,135,224,184,149,224,184,132,224,185,136,224,184,178,224,185,128,224,184,163,224,184,180,224,185,136,224,184,161,224,184,149,224,185,137,224,184,153,224,184,151,224,184,177,224,185,137,224,184,135,224,184,171,224,184,161,224,184,148),guHead =string.char(62,62,32,239,191,189,239,191,189,32,224,184,132,224,184,185,224,185,136,224,184,161,224,184,183,224,184,173,224,184,129,224,184,178,224,184,163,224,185,131,224,184,138,224,185,137,224,184,135,224,184,178,224,184,153,32,86,52,46,57),
gu1Title =string.char(49,46,32,224,184,129,224,184,178,224,184,163,224,185,128,224,184,155,224,184,180,224,184,148,47,224,184,155,224,184,180,224,184,148,224,184,171,224,184,153,224,185,137,224,184,178,224,184,149,224,185,136,224,184,178,224,184,135,224,184,171,224,184,165,224,184,177,224,184,129),
gu1Desc =string.char(224,184,129,224,184,148,224,184,155,224,184,184,224,185,136,224,184,161,32,39,43,39,32,224,184,154,224,184,153,224,184,171,224,184,153,224,185,137,224,184,178,224,184,136,224,184,173,224,185,128,224,184,158,224,184,183,224,185,136,224,184,173,224,185,128,224,184,155,224,184,180,224,184,148,47,224,184,155,224,184,180,224,184,148,224,185,128,224,184,161,224,184,153,224,184,185,32,224,185,129,224,184,165,224,184,176,224,184,165,224,184,178,224,184,129,224,184,162,224,185,137,224,184,178,224,184,162,224,184,149,224,184,179,224,185,129,224,184,171,224,184,153,224,185,136,224,184,135,224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,173,224,184,162,224,185,132,224,184,148,224,185,137,224,184,173,224,184,180,224,184,170,224,184,163,224,184,176),
gu2Title =string.char(50,46,32,224,184,163,224,184,176,224,184,154,224,184,154,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,32,118,115,32,224,184,162,224,184,180,224,184,135,224,184,148,224,184,177,224,184,129,224,184,171,224,184,153,224,185,137,224,184,178),
gu2Desc =string.char(224,185,128,224,184,155,224,184,180,224,184,148,32,39,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,39,32,224,185,128,224,184,158,224,184,183,224,185,136,224,184,173,224,185,129,224,184,170,224,184,148,224,184,135,224,184,167,224,184,135,32,70,79,86,32,40,49,48,45,49,48,48,48,41,32,224,185,129,224,184,165,224,184,176,224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,173,224,184,162,32,224,185,128,224,184,170,224,185,137,224,184,153,224,184,136,224,184,176,224,185,130,224,184,162,224,184,135,224,185,132,224,184,155,224,184,151,224,184,181,224,185,136,224,184,171,224,184,177,224,184,167,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163,224,184,173,224,184,177,224,184,149,224,185,130,224,184,153,224,184,161,224,184,177,224,184,149,224,184,180,224,185,128,224,184,161,224,184,183,224,185,136,224,184,173,224,184,173,224,184,162,224,184,185,224,185,136,224,185,131,224,184,153,224,184,167,224,184,135),
gu3Title =string.char(51,46,32,224,184,129,224,184,178,224,184,163,224,185,129,224,184,136,224,185,137,224,184,135,224,185,128,224,184,149,224,184,183,224,184,173,224,184,153,224,185,129,224,184,165,224,184,176,224,184,163,224,184,176,224,184,154,224,184,154,224,185,128,224,184,139,224,184,159,224,184,132,224,185,136,224,184,178),
gu3Desc =string.char(224,185,129,224,184,136,224,185,137,224,184,135,224,185,128,224,184,149,224,184,183,224,184,173,224,184,153,224,184,163,224,184,167,224,184,148,224,185,128,224,184,163,224,185,135,224,184,167,224,184,160,224,184,178,224,184,162,224,185,131,224,184,153,32,49,32,224,184,167,224,184,180,224,184,153,224,184,178,224,184,151,224,184,181,32,224,185,129,224,184,165,224,184,176,224,184,154,224,184,177,224,184,153,224,184,151,224,184,182,224,184,129,224,184,132,224,185,136,224,184,178,224,184,149,224,184,177,224,185,137,224,184,135,224,184,132,224,185,136,224,184,178,224,184,173,224,184,177,224,184,149,224,185,130,224,184,153,224,184,161,224,184,177,224,184,149,224,184,180,224,184,151,224,184,184,224,184,129,224,184,132,224,184,163,224,184,177,224,185,137,224,184,135,224,184,151,224,184,181,224,185,136,224,185,131,224,184,138,224,185,137,224,184,135,224,184,178,224,184,153)},
EN = {
hubTitle =string.char(239,191,189,239,191,189,32,77,69,82,73,68,73,65,78,32,72,85,66,32,47,47,32,86,52,46,57,32,88,77,65,83,32,226,157,132,239,184,143),
hideUI =string.char(226,156,149,32,72,105,100,101,32,85,73),
showUI =string.char(82,101,115,116,111,114,101,32,85,73),
showUIToast =string.char(87,105,110,100,111,119,32,114,101,115,116,111,114,101,100,32,115,117,99,99,101,115,115,102,117,108,108,121),
hideUIToast =string.char(87,105,110,100,111,119,32,109,105,110,105,109,105,122,101,100,32,115,117,99,99,101,115,115,102,117,108,108,121),
_0x0A9B =string.char(77,97,105,110,32,77,101,110,117),
_0x0A80 =string.char(82,111,108,101,32,69,83,80),
_0x8F40 =string.char(83,104,101,114,105,102,102),
_0x9EF0 =string.char(77,117,114,100,101,114,101,114),
_0x5E67 =string.char(84,101,108,101,112,111,114,116),
_0x8855 =string.char(71,105,102,116,32,70,97,114,109),
_0xF390 =string.char(85,112,100,97,116,101,32,76,111,103),
_0xA89D =string.char(67,111,110,102,105,103),
_0xDD10 =string.char(85,115,101,114,32,71,117,105,100,101),mMoveHead =string.char(62,62,32,226,154,161,32,77,111,118,101,109,101,110,116,32,67,117,115,116,111,109,105,122,97,116,105,111,110),
mWalk =string.char(87,97,108,107,83,112,101,101,100,32,66,111,111,115,116,101,114),
mJump =string.char(74,117,109,112,80,111,119,101,114,32,66,111,111,115,116,101,114),
mInfJump =string.char(73,110,102,105,110,105,116,101,32,74,117,109,112),
mDashHead =string.char(62,62,32,239,191,189,239,191,189,32,77,111,109,101,110,116,117,109,32,68,97,115,104,32,83,121,115,116,101,109),
mDashToggle =string.char(68,97,115,104,32,70,108,111,97,116,105,110,103,32,66,117,116,116,111,110),
mDashPower =string.char(68,97,115,104,32,80,111,119,101,114),
mUtilHead =string.char(62,62,32,239,191,189,239,191,189,239,184,143,32,80,114,111,116,101,99,116,105,111,110,32,38,32,85,116,105,108,105,116,121),
mWalkThrough =string.char(87,97,108,107,32,84,104,114,111,117,103,104,32,80,108,97,121,101,114,115),
mAntiFling =string.char(65,110,116,105,45,70,108,105,110,103,32,80,114,111,116,101,99,116,105,111,110),
mFullbright =string.char(70,117,108,108,98,114,105,103,104,116,32,40,82,101,109,111,118,101,32,68,97,114,107,110,101,115,115,41),
mNoclip =string.char(71,108,111,98,97,108,32,78,111,99,108,105,112),
mFpsBoost =string.char(70,80,83,32,66,111,111,115,116,32,38,32,67,108,101,97,114,32,70,111,103),espHead =string.char(62,62,32,239,191,189,239,191,189,239,184,143,32,65,100,118,97,110,99,101,100,32,82,111,108,101,32,69,83,80),
_0x7E27 =string.char(83,104,111,119,32,73,110,110,111,99,101,110,116,115),
espMurder =string.char(83,104,111,119,32,77,117,114,100,101,114,101,114),
_0x5C40 =string.char(83,104,111,119,32,83,104,101,114,105,102,102,47,71,117,110),
_0x93D9 =string.char(83,104,111,119,32,68,114,111,112,112,101,100,32,71,117,110,32,40,71,117,110,68,114,111,112,32,69,83,80,41),
_0x5C03 =string.char(69,83,80,32,84,114,97,99,101,114,32,76,105,110,101,115),
_0xE07D =string.char(69,83,80,32,66,111,117,110,100,105,110,103,32,66,111,120),gunHead =string.char(62,62,32,239,191,189,239,191,189,32,83,104,101,114,105,102,102,32,38,32,71,117,110,32,71,114,97,98,32,77,111,100,101,115),
gunGrabMode =string.char(71,117,110,32,71,114,97,98,32,77,111,100,101,32,83,101,108,101,99,116,111,114),
gunGrabBtn =string.char(71,117,110,32,71,114,97,98,32,70,108,111,97,116,105,110,103,32,66,117,116,116,111,110),
gunShootBtn =string.char(80,114,111,32,80,114,101,100,105,99,116,105,111,110,32,65,105,109,98,111,116,32,66,117,116,116,111,110),
gunNewShootHead =string.char(62,62,32,239,191,189,239,191,189,32,78,101,119,32,83,104,111,111,116,105,110,103,32,83,121,115,116,101,109,32,40,70,79,86,32,72,101,97,100,45,76,111,99,107,41),
gunNewShootToggle =string.char(224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136),
gunNewShootFov =string.char(70,79,86,32,67,105,114,99,108,101,32,82,97,100,105,117,115,32,40,49,48,32,45,32,49,48,48,48,41),
gunAutoGrabToggle =string.char(65,117,116,111,32,71,114,97,98,32,68,114,111,112,112,101,100,32,71,117,110),
gunAutoFovShootToggle =string.char(65,117,116,111,32,70,79,86,32,80,114,101,100,105,99,116,105,111,110,32,70,105,114,101),murdHead =string.char(62,62,32,239,191,189,239,191,189,32,72,105,116,98,111,120,32,69,120,116,101,110,100,101,114),
murdHitbox =string.char(69,120,112,97,110,100,32,69,110,101,109,121,32,72,105,116,98,111,120,32,83,105,122,101),
murdMassHead =string.char(62,62,32,239,191,189,239,191,189,32,77,97,115,115,32,75,105,108,108,32,83,121,115,116,101,109,115),
murdKillAll =string.char(77,97,115,115,32,75,105,108,108,32,65,108,108),
murdAutoKill =string.char(65,117,116,111,32,75,105,108,108,32,65,108,108),tpHead =string.char(62,62,32,239,191,189,239,191,189,32,81,117,105,99,107,32,84,101,108,101,112,111,114,116),
tpSheriff =string.char(84,101,108,101,112,111,114,116,32,116,111,32,83,104,101,114,105,102,102),
tpMurder =string.char(84,101,108,101,112,111,114,116,32,116,111,32,77,117,114,100,101,114,101,114),
tpFriendHead =string.char(62,62,32,239,191,189,239,191,189,32,84,101,108,101,112,111,114,116,32,116,111,32,83,112,101,99,105,102,105,99,32,70,114,105,101,110,100),
tpDropdown =string.char(83,101,108,101,99,116,32,70,114,105,101,110,100),
tpButton =string.char(84,101,108,101,112,111,114,116,32,116,111,32,70,114,105,101,110,100),farmHead =string.char(62,62,32,239,191,189,239,191,189,32,83,116,97,98,108,101,32,69,118,101,110,116,32,71,105,102,116,32,70,97,114,109),
farmWarnTitle =string.char(226,154,160,239,184,143,32,83,97,102,101,116,121,32,87,97,114,110,105,110,103),
farmWarnDesc =string.char(82,101,99,111,109,109,101,110,100,101,100,32,115,112,101,101,100,32,98,101,108,111,119,32,49,57,32,116,111,32,115,116,97,121,32,99,111,109,112,108,101,116,101,108,121,32,115,97,102,101),
farmSpeed =string.char(70,108,121,32,83,112,101,101,100),
farmMode =string.char(70,108,121,32,80,111,115,116,117,114,101,32,77,111,100,101),
farmReset =string.char(65,117,116,111,32,82,101,115,101,116,32,119,104,101,110,32,99,111,105,110,115,32,100,101,112,108,101,116,101),
farmToggle =string.char(83,116,97,114,116,32,65,117,116,111,32,71,105,102,116,32,70,97,114,109),
farmSecHead =string.char(62,62,32,239,191,189,239,191,189,239,184,143,32,83,101,99,117,114,105,116,121,32,83,121,115,116,101,109,115),
farmAntiAfk =string.char(65,110,116,105,45,65,70,75,32,80,114,111,116,101,99,116,105,111,110),upHead =string.char(62,62,32,239,191,189,239,191,189,32,76,97,116,101,115,116,32,85,112,100,97,116,101,32,76,111,103,115,32,40,86,52,46,57,32,65,112,101,120,41),
up1Title =string.char(239,191,189,239,191,189,32,78,101,119,32,70,79,86,32,72,101,97,100,45,76,111,99,107,32,83,104,111,111,116,105,110,103,32,83,121,115,116,101,109,32,40,70,79,86,32,49,48,45,49,48,48,48,41),
up1Desc =string.char(65,100,100,101,100,32,78,101,119,32,83,104,111,111,116,32,109,111,100,101,32,119,105,116,104,32,97,100,106,117,115,116,97,98,108,101,32,70,79,86,32,114,105,110,103,44,32,97,117,116,111,32,104,101,97,100,32,116,114,97,99,101,114,32,116,111,32,77,117,114,100,101,114,101,114,32,111,110,108,121,44,32,97,110,100,32,118,101,108,111,99,105,116,121,47,112,105,110,103,47,70,80,83,32,98,97,108,108,105,115,116,105,99,32,112,114,101,100,105,99,116,105,111,110,46),
up2Title =string.char(239,191,189,239,191,189,32,76,101,103,97,99,121,32,80,114,101,100,105,99,116,105,111,110,32,65,105,109,98,111,116,32,80,114,101,115,101,114,118,101,100),
up2Desc =string.char(66,111,116,104,32,78,101,119,32,83,104,111,111,116,32,40,70,79,86,32,72,101,97,100,45,76,111,99,107,41,32,97,110,100,32,76,101,103,97,99,121,32,80,114,101,100,105,99,116,105,111,110,32,65,105,109,98,111,116,32,114,101,109,97,105,110,32,97,118,97,105,108,97,98,108,101,32,105,110,32,83,104,101,114,105,102,102,32,116,97,98,46),
up3Title =string.char(239,191,189,239,191,189,239,184,143,32,86,52,46,57,32,65,112,101,120,32,83,116,97,98,105,108,105,116,121,32,38,32,80,101,114,102,111,114,109,97,110,99,101),
up3Desc =string.char(69,110,104,97,110,99,101,100,32,114,97,121,99,97,115,116,32,99,104,101,99,107,115,44,32,114,111,108,101,32,99,97,99,104,105,110,103,44,32,97,110,100,32,102,117,108,108,32,116,114,121,47,99,97,116,99,104,32,101,114,114,111,114,32,98,111,117,110,100,97,114,121,32,112,114,111,116,101,99,116,105,111,110,46),cfgHead =string.char(62,62,32,226,154,153,239,184,143,32,67,111,110,102,105,103,117,114,97,116,105,111,110,32,77,97,110,97,103,101,114),
cfgSave =string.char(83,97,118,101,32,67,117,114,114,101,110,116,32,67,111,110,102,105,103,117,114,97,116,105,111,110),
cfgReset =string.char(82,101,115,101,116,32,116,111,32,68,101,102,97,117,108,116,32,83,101,116,116,105,110,103,115),guHead =string.char(62,62,32,239,191,189,239,191,189,32,85,115,101,114,32,71,117,105,100,101,32,86,52,46,57),
gu1Title =string.char(49,46,32,77,97,105,110,32,77,101,110,117,32,84,111,103,103,108,101),
gu1Desc =string.char(67,108,105,99,107,32,39,43,39,32,102,108,111,97,116,105,110,103,32,98,117,116,116,111,110,32,116,111,32,111,112,101,110,47,99,108,111,115,101,32,109,97,105,110,32,85,73,46,32,68,114,97,103,32,97,110,121,119,104,101,114,101,32,111,110,32,115,99,114,101,101,110,46),
gu2Title =string.char(50,46,32,78,101,119,32,83,104,111,111,116,32,118,115,32,76,101,103,97,99,121,32,65,105,109,98,111,116),
gu2Desc =string.char(84,111,103,103,108,101,32,39,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,39,32,116,111,32,115,104,111,119,32,116,104,101,32,70,79,86,32,99,105,114,99,108,101,32,40,49,48,45,49,48,48,48,41,32,97,110,100,32,102,108,111,97,116,105,110,103,32,98,117,116,116,111,110,46,32,65,117,116,111,45,100,114,97,119,115,32,108,105,110,101,32,116,111,32,77,117,114,100,101,114,101,114,39,115,32,104,101,97,100,32,105,110,115,105,100,101,32,70,79,86,46),
gu3Title =string.char(51,46,32,65,117,116,111,32,67,111,110,102,105,103,32,83,97,118,101,114,32,38,32,84,111,97,115,116),
gu3Desc =string.char(83,101,116,116,105,110,103,115,32,115,97,118,101,32,97,117,116,111,109,97,116,105,99,97,108,108,121,44,32,97,110,100,32,110,111,116,105,102,105,99,97,116,105,111,110,115,32,100,105,115,97,112,112,101,97,114,32,115,109,111,111,116,104,108,121,32,105,110,32,49,32,115,101,99,111,110,100,46)}
}
local _0x5636 = _0x8211[_0xC673]local _0xE4D4 = Vector2.new(math.min(590, math.max(340, _0x6070.X - 34)), math.min(420, math.max(295, _0x6070.Y - 34)))
local _0x1B52 = 48
local _0x7C16 = false
local _0xD030 = true
local _0x02B9 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(77,101,114,105,100,105,97,110,80,114,105,109,97,114,121,73,110,116,101,114,102,97,99,101),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(_0xE4D4.X, _0xE4D4.Y),
BackgroundColor3 = _0x8262.bg,
BackgroundTransparency = 0.05,
Visible = true,
Active = true,
ZIndex = 5,
}, _0x2619)
_0x9F36(_0x02B9, 18)
local _0x0378 = _0xF5B5(string.char(85,73,83,99,97,108,101), { Scale = 1 }, _0x02B9)
local _0x1F66 = _0xF5B5(string.char(85,73,83,116,114,111,107,101), {
Color = Color3.new(1, 1, 1),
Thickness = 2.2,
Transparency = 0.08,
}, _0x02B9)
local _0x01B2 = _0xF5B5(string.char(85,73,71,114,97,100,105,101,110,116), {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, _0x8262.pink),
ColorSequenceKeypoint.new(0.5, _0x8262.purple),
ColorSequenceKeypoint.new(1, _0x8262.cyan),
}),
Rotation = 0,
}, _0x1F66)
_0x4FAB.Heartbeat:Connect(function(dt)
if _0x01B2 and _0x01B2.Parent then
_0x01B2.Rotation = (_0x01B2.Rotation + dt * 48) % 360
end
end)local _0xDAC0 = _0x3639(_0x02B9, 5, true)
_0x9F36(_0xDAC0.Stage, 18)
local _0xF811 = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(72,101,97,100,101,114,80,97,110,101,108),
Size = UDim2.new(1, 0, 0, _0x1B52),
BackgroundColor3 = _0x8262.panel,
BackgroundTransparency = 0.28,
ZIndex = 20,
}, _0x02B9)
_0x9F36(_0xF811, 18)
local _0x2D6A = _0xF5B5(string.char(70,114,97,109,101), {
Position = UDim2.new(0, 0, 0.65, 0),
Size = UDim2.new(1, 0, 0.35, 0),
BackgroundColor3 = _0x8262.panel,
BackgroundTransparency = 0.28,
BorderSizePixel = 0,
ZIndex = 20,
}, _0xF811)
_0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(14, 0),
Size = UDim2.fromOffset(24, _0x1B52),
Text =string.char(226,156,191),
Font = Enum.Font.GothamBlack,
TextSize = 20,
TextColor3 = _0x8262.pink,
ZIndex = 21,
}, _0xF811)
local _0xB42B = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(40, 0),
Size = UDim2.new(1, -156, 1, 0),
Font = Enum.Font.GothamBold,
Text = _0x5636.hubTitle,
TextColor3 = Color3.new(1, 1, 1),
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 21,
}, _0xF811)
_0xF199(_0xB42B, _0x8262.pink, _0x8262.cyan, 0)
local _0x3F14 = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
Name =string.char(77,105,110,105,109,105,122,101,66,116,110),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -90, 0.5, 0),
Size = UDim2.fromOffset(28, 28),
BackgroundColor3 = _0x8262.panel2,
AutoButtonColor = false,
Font = Enum.Font.GothamBold,
Text =string.char(226,128,148),
TextColor3 = _0x8262.text,
TextSize = 14,
ZIndex = 21,
}, _0xF811)
_0x9F36(_0x3F14, 8)
_0x6F59(_0x3F14, _0x8262.purple, 1, 0.35)
local _0xF734 = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
Name =string.char(72,105,100,101,66,116,110),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.fromOffset(70, 28),
BackgroundColor3 = _0x8262.red,
BackgroundTransparency = 0.15,
AutoButtonColor = false,
Font = Enum.Font.GothamBold,
Text = _0x5636.hideUI,
TextColor3 = Color3.new(1, 1, 1),
TextSize = 10,
ZIndex = 21,
}, _0xF811)
_0x9F36(_0xF734, 8)do
local _0xE888, _0x82B3, _0xD751
_0xF811.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
_0xE888 = true
_0x82B3 = input.Position
_0xD751 = _0x02B9.Position
end
end)
_0xADE1.InputChanged:Connect(function(input)
if _0xE888 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
local _0x3690 = input.Position - _0x82B3
_0x02B9.Position = UDim2.new(
_0xD751.X.Scale, _0xD751.X.Offset + _0x3690.X,
_0xD751.Y.Scale, _0xD751.Y.Offset + _0x3690.Y
)
end
end)
_0xADE1.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
_0xE888 = false
end
end)
endlocal _0xAFCD = _0xF5B5(string.char(70,114,97,109,101), {
Name =string.char(76,101,102,116,83,105,100,101,98,97,114),
Position = UDim2.fromOffset(10, _0x1B52 + 8),
Size = UDim2.new(0, 170, 1, -(_0x1B52 + 18)),
BackgroundColor3 = _0x8262.panel,
BackgroundTransparency = 0.30,
ZIndex = 20,
}, _0x02B9)
_0x9F36(_0xAFCD, 14)
_0x6F59(_0xAFCD, _0x8262.purple, 1, 0.45)
local _0xFC85 = _0xF5B5(string.char(73,109,97,103,101,76,97,98,101,108), {
Position = UDim2.fromOffset(10, 10),
Size = UDim2.fromOffset(44, 44),
BackgroundColor3 = _0x8262.panel2,
Image =string.char(114,98,120,97,115,115,101,116,105,100,58,47,47,48),
ZIndex = 21,
}, _0xAFCD)
_0x9F36(_0xFC85, 22)
local _0x0D3F = _0x6F59(_0xFC85, Color3.new(1, 1, 1), 2, 0.1)
_0xF199(_0x0D3F, _0x8262.pink, _0x8262.cyan, 45)
task.spawn(function()
_0xDEC3(string.char(76,111,97,100,85,115,101,114,84,104,117,109,98,110,97,105,108), function()
local _0xC692, _0x856A = _0x6746:Get(string.char(80,108,97,121,101,114,72,101,97,100,115,104,111,116,95).. tostring(_0x1DD4.UserId))
if _0x856A and _0xC692 then
_0xFC85.Image = _0xC692
return
end
local _0x7BEF, _0x780B = _0x38AA:GetUserThumbnailAsync(_0x1DD4.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
if _0x780B and _0x7BEF then
_0xFC85.Image = _0x7BEF
_0x6746:Set(string.char(80,108,97,121,101,114,72,101,97,100,115,104,111,116,95).. tostring(_0x1DD4.UserId), _0x7BEF, 300)
end
end)
end)
local _0xEFC8 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(60, 10),
Size = UDim2.new(1, -66, 0, 18),
Font = Enum.Font.GothamBold,
Text =string.char(226,156,191,32,64).. _0x1DD4.Name,
TextColor3 = _0x8262.text,
TextSize = 10,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 21,
}, _0xAFCD)
local _0x3F83 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(60, 28),
Size = UDim2.new(1, -66, 0, 18),
Font = Enum.Font.Gotham,
Text =string.char(226,156,166,32).. _0x1DD4.DisplayName,
TextColor3 = _0x8262.pink,
TextSize = 10,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 21,
}, _0xAFCD)
local _0x770A = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = _0x8262.bg,
Position = UDim2.fromOffset(10, 62),
Size = UDim2.new(1, -20, 0, 18),
ZIndex = 21,
}, _0xAFCD)
_0x9F36(_0x770A, 6)
_0x6F59(_0x770A, _0x8262.purple, 1, 0.45)
local _0x6B1F = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = Color3.new(1, 1, 1),
Size = UDim2.new(1, 0, 1, 0),
ZIndex = 22,
}, _0x770A)
_0x9F36(_0x6B1F, 6)
_0xF199(_0x6B1F, _0x8262.pink, _0x8262.cyan, 0)
local _0xF848 = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 1, 0),
Font = Enum.Font.GothamBold,
Text =string.char(72,80,58,32,49,48,48,32,47,32,49,48,48),
TextColor3 = Color3.new(1, 1, 1),
TextSize = 10,
ZIndex = 23,
}, _0x770A)
_0x2679:SpawnOnce(string.char(72,101,97,108,116,104,77,111,110,105,116,111,114,76,111,111,112), 0.2, function()
_0x765B(string.char(72,101,97,108,116,104,77,111,110,105,116,111,114,84,105,99,107), function()
local _0x7669 = _0x1DD4.Character
if _0x7669 then
local _0x6926 = _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if _0x6926 then
local _0xF625 = math.floor(_0x6926.Health)
local _0x1C8E = math.max(1, math.floor(_0x6926.MaxHealth))
_0xF848.Text = string.format(string.char(72,80,58,32,37,100,32,47,32,37,100), _0xF625, _0x1C8E)
_0x6B1F.Size = UDim2.new(math.clamp(_0xF625 / _0x1C8E, 0, 1), 0, 1, 0)
end
end
end)
end)
local _0x6A17 = _0xF5B5(string.char(83,99,114,111,108,108,105,110,103,70,114,97,109,101), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(10, 88),
Size = UDim2.new(1, -20, 1, -98),
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = _0x8262.pink,
BorderSizePixel = 0,
ZIndex = 21,
}, _0xAFCD)
local _0xB4ED = _0xF5B5(string.char(85,73,76,105,115,116,76,97,121,111,117,116), {
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 6),
}, _0x6A17)local _0xD244 = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(190, _0x1B52 + 8),
Size = UDim2.new(1, -200, 1, -(_0x1B52 + 18)),
ZIndex = 20,
}, _0x02B9)
local _0x1071 = {}
local _0xC6B6 = {}
local _0xFBF4 = nil
local function _0xED45(tabName)
local _0xA899 = _0xF5B5(string.char(83,99,114,111,108,108,105,110,103,70,114,97,109,101), {
Name = tostring(tabName) ..string.char(95,80,97,103,101),
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = _0x8262.pink,
BorderSizePixel = 0,
Visible = false,
ZIndex = 20,
}, _0xD244)
_0xF5B5(string.char(85,73,76,105,115,116,76,97,121,111,117,116), {
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 8),
}, _0xA899)
_0xF5B5(string.char(85,73,80,97,100,100,105,110,103), {
PaddingTop = UDim.new(0, 2),
PaddingBottom = UDim.new(0, 10),
PaddingRight = UDim.new(0, 6),
}, _0xA899)
_0x1071[tabName] = _0xA899
local _0x09B0 = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.25,
Size = UDim2.new(1, 0, 0, 34),
Font = Enum.Font.GothamBold,
Text =string.char(32,32,226,157,132,239,184,143,32).. tostring(tabName),
TextColor3 = _0x8262.sub,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
ClipsDescendants = true,
ZIndex = 21,
}, _0x6A17)
_0x9F36(_0x09B0, 8)
_0x6F59(_0x09B0, _0x8262.purple, 1, 0.5)
_0xC6B6[tabName] = _0x09B0
_0x09B0.MouseButton1Click:Connect(function(x, y)
_0xDEC3(string.char(83,119,105,116,99,104,84,97,98,58).. tostring(tabName), function()
_0xEDFF(_0x09B0, x, y)
_0xFBF4 = tabName
for name, page in pairs(_0x1071) do
page.Visible = (name == tabName)
end
for name, _0xD19A in pairs(_0xC6B6) do
if name == tabName then
_0x294A(_0xD19A, 0.2, { BackgroundColor3 = _0x8262.pink, BackgroundTransparency = 0.05, TextColor3 = Color3.new(1, 1, 1) })
else
_0x294A(_0xD19A, 0.2, { BackgroundColor3 = _0x8262.panel2, BackgroundTransparency = 0.25, TextColor3 = _0x8262.sub })
end
end
end)
end)
if not _0xFBF4 then
_0xFBF4 = tabName
_0xA899.Visible = true
_0x09B0.BackgroundColor3 = _0x8262.pink
_0x09B0.BackgroundTransparency = 0.05
_0x09B0.TextColor3 = Color3.new(1, 1, 1)
end
return _0xA899
end
local function _0xB8FD(parent, _0xE86E)
local _0xCCBE = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 20),
Font = Enum.Font.GothamBold,
Text =string.char(239,191,189,239,191,189,32,32).. tostring(_0xE86E or""),
TextColor3 = _0x8262.pink,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 20,
}, parent)
return _0xCCBE
end
local function _0x0D22(parent, title, desc)
local _0xD4EB = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = _0x8262.panel,
BackgroundTransparency = 0.26,
Size = UDim2.new(1, 0, 0, 50),
ZIndex = 20,
}, parent)
_0x9F36(_0xD4EB, 10)
_0x6F59(_0xD4EB, _0x8262.purple, 1, 0.45)
_0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(12, 5),
Size = UDim2.new(1, -24, 0, 16),
Font = Enum.Font.GothamBold,
Text = tostring(title or""),
TextColor3 = _0x8262.cyan,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 21,
}, _0xD4EB)
_0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(12, 22),
Size = UDim2.new(1, -24, 0, 24),
Font = Enum.Font.Gotham,
Text = tostring(desc or""),
TextColor3 = _0x8262.sub,
TextSize = 10,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ZIndex = 21,
}, _0xD4EB)
return _0xD4EB
end
local function _0xE539(parent, _0xE86E, callback)
local _0xD19A = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.22,
Size = UDim2.new(1, 0, 0, 38),
Font = Enum.Font.GothamBold,
Text =string.char(32,32,226,156,166,32).. tostring(_0xE86E or""),
TextColor3 = _0x8262.text,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
ClipsDescendants = true,
ZIndex = 20,
}, parent)
_0x9F36(_0xD19A, 10)
local _0xCADB = _0x6F59(_0xD19A, _0x8262.purple, 1, 0.45)
_0xD19A.MouseEnter:Connect(function()
_0x294A(_0xD19A, 0.18, { BackgroundTransparency = 0.05 })
_0x294A(_0xCADB, 0.18, { Color = _0x8262.pink, Transparency = 0.1 })
end)
_0xD19A.MouseLeave:Connect(function()
_0x294A(_0xD19A, 0.18, { BackgroundTransparency = 0.22 })
_0x294A(_0xCADB, 0.18, { Color = _0x8262.purple, Transparency = 0.45 })
end)
_0xD19A.MouseButton1Click:Connect(function(x, y)
_0xEDFF(_0xD19A, x, y)
if callback then
_0xDEC3(string.char(66,117,116,116,111,110,67,97,108,108,98,97,99,107,58).. tostring(_0xE86E), function()
callback(_0xD19A)
end)
end
end)
return _0xD19A
end
local function _0x9FB1(parent, _0xE86E, defaultState, callback)
local _0xA563 = defaultState and true or false
local _0xD19A = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundColor3 = _0xA563 and _0x8262.pink or _0x8262.panel2,
BackgroundTransparency = _0xA563 and 0.05 or 0.25,
Size = UDim2.new(1, 0, 0, 38),
Font = Enum.Font.GothamBold,
Text = _0xA563 and (string.char(32,32,91,32,224,185,128,224,184,155,224,184,180,224,184,148,32,93,32).. tostring(_0xE86E or"")) or (string.char(32,32,91,32,224,184,155,224,184,180,224,184,148,32,93,32).. tostring(_0xE86E or"")),
TextColor3 = _0xA563 and Color3.new(1, 1, 1) or _0x8262.text,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
ClipsDescendants = true,
ZIndex = 20,
}, parent)
_0x9F36(_0xD19A, 10)
_0x6F59(_0xD19A, _0xA563 and _0x8262.cyan or _0x8262.purple, 1, 0.4)
_0xD19A.MouseButton1Click:Connect(function(x, y)
_0xDEC3(string.char(84,111,103,103,108,101,66,117,116,116,111,110,58).. tostring(_0xE86E), function()
_0xEDFF(_0xD19A, x, y)
_0xA563 = not _0xA563
if _0xA563 then
_0x294A(_0xD19A, 0.2, { BackgroundColor3 = _0x8262.pink, BackgroundTransparency = 0.05, TextColor3 = Color3.new(1, 1, 1) })
_0xD19A.Text =string.char(32,32,91,32,224,185,128,224,184,155,224,184,180,224,184,148,32,93,32).. tostring(_0xE86E or"")
else
_0x294A(_0xD19A, 0.2, { BackgroundColor3 = _0x8262.panel2, BackgroundTransparency = 0.25, TextColor3 = _0x8262.text })
_0xD19A.Text =string.char(32,32,91,32,224,184,155,224,184,180,224,184,148,32,93,32).. tostring(_0xE86E or"")
end
if callback then callback(_0xA563) end
end)
end)
return _0xD19A
end
local function _0x26D1(parent, _0xE86E, defaultVal, callback)
local _0xBCDC = false
local _0x22C2 = defaultVal or 0
local _0xD4EB = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.25,
Size = UDim2.new(1, 0, 0, 40),
ZIndex = 20,
}, parent)
_0x9F36(_0xD4EB, 10)
_0x6F59(_0xD4EB, _0x8262.purple, 1, 0.45)
local _0xB24E = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundTransparency = 1,
Size = UDim2.new(1, -74, 1, 0),
Font = Enum.Font.GothamBold,
Text =string.char(32,32,91,32,224,184,155,224,184,180,224,184,148,32,93,32).. tostring(_0xE86E or""),
TextColor3 = _0x8262.text,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
ZIndex = 21,
}, _0xD4EB)
local _0x5D07 = _0xF5B5(string.char(84,101,120,116,66,111,120), {
BackgroundColor3 = _0x8262.bg,
Size = UDim2.new(0, 58, 0, 26),
Position = UDim2.new(1, -66, 0.5, -13),
Font = Enum.Font.GothamBold,
Text = tostring(defaultVal or""),
TextColor3 = _0x8262.cyan,
TextSize = 11,
ZIndex = 21,
}, _0xD4EB)
_0x9F36(_0x5D07, 7)
_0x6F59(_0x5D07, _0x8262.pink, 1, 0.4)
_0xB24E.MouseButton1Click:Connect(function()
_0xDEC3(string.char(84,111,103,103,108,101,87,105,116,104,73,110,112,117,116,67,108,105,99,107,58).. tostring(_0xE86E), function()
_0xBCDC = not _0xBCDC
if _0xBCDC then
_0x294A(_0xD4EB, 0.2, { BackgroundColor3 = _0x8262.pink, BackgroundTransparency = 0.05 })
_0xB24E.Text =string.char(32,32,91,32,224,185,128,224,184,155,224,184,180,224,184,148,32,93,32).. tostring(_0xE86E or"")
_0xB24E.TextColor3 = Color3.new(1, 1, 1)
_0x5D07.TextColor3 = Color3.new(1, 1, 1)
else
_0x294A(_0xD4EB, 0.2, { BackgroundColor3 = _0x8262.panel2, BackgroundTransparency = 0.25 })
_0xB24E.Text =string.char(32,32,91,32,224,184,155,224,184,180,224,184,148,32,93,32).. tostring(_0xE86E or"")
_0xB24E.TextColor3 = _0x8262.text
_0x5D07.TextColor3 = _0x8262.cyan
end
if callback then callback(_0xBCDC, _0x22C2) end
end)
end)
_0x5D07.FocusLost:Connect(function()
_0xDEC3(string.char(84,111,103,103,108,101,87,105,116,104,73,110,112,117,116,70,111,99,117,115,76,111,115,116,58).. tostring(_0xE86E), function()
local _0x8B25, _0xDA86 = _0x6C4B:IsValidNumber(_0x5D07.Text, -100000, 100000)
if _0x8B25 and _0xDA86 then
_0x22C2 = _0xDA86
if _0xBCDC and callback then callback(_0xBCDC, _0x22C2) end
_0xB85A(string.char(83,85,67,67,69,83,83),string.char(85,112,100,97,116,101,100,32,118,97,108,117,101,32,116,111,32).. tostring(_0x22C2),string.char(83,85,67,67,69,83,83))
else
_0x5D07.Text = tostring(_0x22C2)
end
end)
end)
end
local function _0x103F(parent, title, minVal, maxVal, defaultVal, callback)
local _0x3FE8 = defaultVal or minVal
local _0xD4EB = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.25,
Size = UDim2.new(1, 0, 0, 50),
ZIndex = 20,
}, parent)
_0x9F36(_0xD4EB, 10)
_0x6F59(_0xD4EB, _0x8262.purple, 1, 0.45)
local _0xCCBE = _0xF5B5(string.char(84,101,120,116,76,97,98,101,108), {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(12, 6),
Size = UDim2.new(1, -92, 0, 18),
Font = Enum.Font.GothamBold,
Text = string.format(string.char(37,115,58,32,91,37,100,93), tostring(title or""), _0x3FE8),
TextColor3 = _0x8262.text,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 21,
}, _0xD4EB)
local _0x5D07 = _0xF5B5(string.char(84,101,120,116,66,111,120), {
BackgroundColor3 = _0x8262.bg,
Size = UDim2.new(0, 66, 0, 24),
Position = UDim2.new(1, -76, 0.5, -12),
Font = Enum.Font.GothamBold,
Text = tostring(_0x3FE8),
TextColor3 = _0x8262.cyan,
TextSize = 11,
ZIndex = 21,
}, _0xD4EB)
_0x9F36(_0x5D07, 7)
_0x6F59(_0x5D07, _0x8262.pink, 1, 0.4)
_0x5D07.FocusLost:Connect(function()
_0xDEC3(string.char(83,108,105,100,101,114,70,111,99,117,115,76,111,115,116,58).. tostring(title), function()
local _0x8B25, _0xCE6E = _0x6C4B:IsValidNumber(_0x5D07.Text, nil, nil)
if _0x8B25 and _0xCE6E then
local _0xDA86 = math.clamp(math.floor(_0xCE6E), minVal, maxVal)
_0x3FE8 = _0xDA86
_0x5D07.Text = tostring(_0xDA86)
_0xCCBE.Text = string.format(string.char(37,115,58,32,91,37,100,93), tostring(title or""), _0xDA86)
if callback then callback(_0xDA86) end
else
_0x5D07.Text = tostring(_0x3FE8)
end
end)
end)
end
local function _0x1153(parent, title, options, defaultVal, callback)
local _0xD4EB = _0xF5B5(string.char(70,114,97,109,101), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.25,
Size = UDim2.new(1, 0, 0, 38),
ZIndex = 20,
}, parent)
_0x9F36(_0xD4EB, 10)
_0x6F59(_0xD4EB, _0x8262.purple, 1, 0.45)
local _0xD19A = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 1, 0),
Font = Enum.Font.GothamBold,
Text = string.format(string.char(32,32,37,115,58,32,60,32,37,115,32,62), tostring(title or""), tostring(defaultVal orstring.char(78,111,110,101))),
TextColor3 = _0x8262.cyan,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
ClipsDescendants = true,
ZIndex = 21,
}, _0xD4EB)
local _0x15F4 = 1
options = options or {}
for i, opt in ipairs(options) do
if opt == defaultVal then _0x15F4 = i break end
end
local _0x88F2 = {}
function _0x88F2:Refresh(newOptions)
options = newOptions or {}
if #options > 0 then
_0x15F4 = math.clamp(_0x15F4, 1, #options)
local _0x0B8D = options[_0x15F4]
_0xD19A.Text = string.format(string.char(32,32,37,115,58,32,60,32,37,115,32,62), tostring(title or""), tostring(_0x0B8D))
if callback then callback(_0x0B8D) end
else
_0x15F4 = 1
_0xD19A.Text = string.format(string.char(32,32,37,115,58,32,60,32,78,111,110,101,32,62), tostring(title or""))
if callback then callback(nil) end
end
end
_0xD19A.MouseButton1Click:Connect(function(x, y)
_0xDEC3(string.char(68,114,111,112,100,111,119,110,67,108,105,99,107,58).. tostring(title), function()
_0xEDFF(_0xD19A, x, y)
if #options == 0 then return end
_0x15F4 = _0x15F4 + 1
if _0x15F4 > #options then _0x15F4 = 1 end
local _0x0B8D = options[_0x15F4]
_0xD19A.Text = string.format(string.char(32,32,37,115,58,32,60,32,37,115,32,62), tostring(title or""), tostring(_0x0B8D))
if callback then callback(_0x0B8D) end
end)
end)
return _0x88F2
end
local function _0x3CC7(parent, _0xE86E, defaultPos, themeColor, borderColor, callback, onToggleStateChanged)
local _0x0350 = tostring(_0xE86E orstring.char(66,117,116,116,111,110))
local _0xD19A = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
BackgroundColor3 = _0x8262.panel2,
BackgroundTransparency = 0.25,
Size = UDim2.new(1, 0, 0, 38),
Font = Enum.Font.GothamBold,
Text =string.char(32,32,91,32,224,184,155,224,184,180,224,184,148,32,93,32).. _0x0350,
TextColor3 = _0x8262.text,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false,
ClipsDescendants = true,
ZIndex = 20,
}, parent)
_0x9F36(_0xD19A, 10)
_0x6F59(_0xD19A, borderColor or _0x8262.pink, 1, 0.45)
local _0xBCDC = false
local _0xA37E = nil
local function _0x1318()
if _0xA37E then
_0x765B(string.char(82,101,109,111,118,101,70,108,111,97,116,66,116,110), function()
_0xA37E:Destroy()
end)
_0xA37E = nil
end
end
local function _0xFF31()
_0x1318()
local _0x8B6A = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
Name =string.char(70,108,111,97,116,95).. _0x0350,
BackgroundColor3 = _0x8262.bg,
BackgroundTransparency = 0.05,
Size = UDim2.fromOffset(148, 46),
Position = defaultPos or UDim2.new(0.05, 0, 0.2, 0),
Font = Enum.Font.GothamBold,
Text =string.char(226,157,132,239,184,143,32).. _0x0350,
TextColor3 = Color3.new(1, 1, 1),
TextSize = 11,
Active = true,
Draggable = true,
ZIndex = 100,
}, _0x0C4C)
_0x9F36(_0x8B6A, 14)
_0x6F59(_0x8B6A, borderColor or _0x8262.pink, 2, 0.1)
_0x8B6A.MouseButton1Click:Connect(function()
if callback then
_0xDEC3(string.char(70,108,111,97,116,66,116,110,67,108,105,99,107,58).. _0x0350, function()
callback(_0x8B6A)
end)
end
end)
_0xA37E = _0x8B6A
end
_0xD19A.MouseButton1Click:Connect(function(x, y)
_0xDEC3(string.char(70,108,111,97,116,105,110,103,84,111,103,103,108,101,67,108,105,99,107,58).. _0x0350, function()
_0xEDFF(_0xD19A, x, y)
_0xBCDC = not _0xBCDC
if _0xBCDC then
_0x294A(_0xD19A, 0.2, { BackgroundColor3 = themeColor or _0x8262.pink, BackgroundTransparency = 0.05, TextColor3 = Color3.new(1, 1, 1) })
_0xD19A.Text =string.char(32,32,91,32,224,185,128,224,184,155,224,184,180,224,184,148,32,93,32).. _0x0350
_0xFF31()
if onToggleStateChanged then onToggleStateChanged(true) end
_0xB85A(string.char(83,85,67,67,69,83,83),string.char(83,112,97,119,110,101,100,32,91).. _0x0350 ..string.char(93),string.char(83,85,67,67,69,83,83))
else
_0x294A(_0xD19A, 0.2, { BackgroundColor3 = _0x8262.panel2, BackgroundTransparency = 0.25, TextColor3 = _0x8262.text })
_0xD19A.Text =string.char(32,32,91,32,224,184,155,224,184,180,224,184,148,32,93,32).. _0x0350
_0x1318()
if onToggleStateChanged then onToggleStateChanged(false) end
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(82,101,109,111,118,101,100,32,91).. _0x0350 ..string.char(93),string.char(87,65,82,78,73,78,71))
end
end)
end)
return _0xD19A
endlocal _0x8598 = 0
local _0xA493 = 0
local _0xDBCF = 60
_0x4FAB.RenderStepped:Connect(function(dt)
_0x8598 = _0x8598 + dt
_0xA493 = _0xA493 + 1
if _0x8598 >= 0.25 then
_0xDBCF = math.max(1, math.floor(_0xA493 / _0x8598))
_0x8598 = 0
_0xA493 = 0
end
end)local _0x0A9B = _0xED45(_0x5636.tabMain)
_0xB8FD(_0x0A9B, _0x5636.mMoveHead)
local _0x9F1A = false
local _0xD027 = 16
local _0xF6D8 = false
local _0x48A3 = 50
local _0x1ADC = false
_0x26D1(_0x0A9B, _0x5636.mWalk, 16, function(_0xA563, value)
_0x9F1A = _0xA563
_0xD027 = value
_0x2BC3.WalkSpeed = value
end)
_0x26D1(_0x0A9B, _0x5636.mJump, 50, function(_0xA563, value)
_0xF6D8 = _0xA563
_0x48A3 = value
_0x2BC3.JumpPower = value
end)
_0x9FB1(_0x0A9B, _0x5636.mInfJump, false, function(_0xA563)
_0x1ADC = _0xA563
end)
_0xB8FD(_0x0A9B, _0x5636.mDashHead)
local _0x509A = 100
_0x103F(_0x0A9B, _0x5636.mDashPower, 1, 1000, 100, function(v)
_0x509A = v
end)
_0x3CC7(_0x0A9B, _0x5636.mDashToggle, UDim2.new(0.05, 0, 0.35, 0), Color3.fromRGB(168, 85, 247), Color3.fromRGB(216, 180, 254), function(_0xD19A)
_0xDEC3(string.char(80,114,111,68,97,115,104,65,99,116,105,111,110), function()
local _0x7669 = _0x1DD4.Character
if _0x7669 and _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) then
local _0xAD7A = _0x7669.HumanoidRootPart
local _0x021F = _0xCFD2.CFrame.LookVector
local _0x045C = Vector3.new(_0x021F.X, 0, _0x021F.Z)
if _0x045C.Magnitude > 0.01 then
_0x045C = _0x045C.Unit
else
_0x045C = _0xAD7A.CFrame.LookVector
end
local _0xEC16 = _0x509A / 4
local _0x123E = RaycastParams.new()
_0x123E.FilterType = Enum.RaycastFilterType.Blacklist
_0x123E.FilterDescendantsInstances = { _0x7669 }
_0x123E.IgnoreWater = true
local _0x8080 = _0xEE39:Raycast(_0xAD7A.Position, _0x045C * _0xEC16, _0x123E)
local _0x7A4A = _0x8080 and math.max(0, (_0x8080.Position - _0xAD7A.Position).Magnitude - 2.5) or _0xEC16
_0xAD7A.CFrame = _0xAD7A.CFrame + (_0x045C * _0x7A4A)
_0xAD7A.AssemblyLinearVelocity = _0x045C * math.clamp(_0x509A * 0.45, 20, 140)
_0xB85A(string.char(83,85,67,67,69,83,83), string.format(string.char(239,191,189,239,191,189,32,80,114,111,32,68,97,115,104,33,32,40,37,46,49,102,32,115,116,117,100,115,41), _0x7A4A),string.char(83,85,67,67,69,83,83))
end
end)
end)
_0x4FAB.RenderStepped:Connect(function()
_0x765B(string.char(77,111,118,101,109,101,110,116,82,101,110,100,101,114,83,116,101,112), function()
local _0x7669 = _0x1DD4.Character
if _0x7669 then
local _0xE72E = _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if _0xE72E then
if _0x9F1A then _0xE72E.WalkSpeed = _0xD027 end
if _0xF6D8 then
_0xE72E.UseJumpPower = true
_0xE72E.JumpPower = _0x48A3
end
end
end
end)
end)
_0xADE1.JumpRequest:Connect(function()
if _0x1ADC then
_0x765B(string.char(73,110,102,105,110,105,116,101,74,117,109,112,82,101,113,117,101,115,116), function()
local _0x7669 = _0x1DD4.Character
if _0x7669 and _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100)) then
_0x7669.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
end
end)
end
end)
_0xB8FD(_0x0A9B, _0x5636.mUtilHead)
local _0xA91B = false
_0x9FB1(_0x0A9B, _0x5636.mWalkThrough, false, function(_0xA563)
_0xA91B = _0xA563
end)
_0x4FAB.Stepped:Connect(function()
if not _0xA91B then return end
_0x765B(string.char(87,97,108,107,84,104,114,111,117,103,104,83,116,101,112,112,101,100), function()
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 and plr.Character then
for _, _0x1D0E in ipairs(plr.Character:GetDescendants()) do
if _0x1D0E:IsA(string.char(66,97,115,101,80,97,114,116)) then _0x1D0E.CanCollide = false end
end
end
end
end)
end)
local _0x05C0 = false
_0x9FB1(_0x0A9B, _0x5636.mAntiFling, false, function(_0xA563)
_0x05C0 = _0xA563
end)
_0x4FAB.Heartbeat:Connect(function()
if not _0x05C0 then return end
_0x765B(string.char(65,110,116,105,70,108,105,110,103,72,101,97,114,116,98,101,97,116), function()
local _0x7669 = _0x1DD4.Character
if _0x7669 and _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) then
local _0xAD7A = _0x7669.HumanoidRootPart
if _0xAD7A.AssemblyLinearVelocity.Magnitude > 180 or _0xAD7A.AssemblyAngularVelocity.Magnitude > 180 then
_0xAD7A.AssemblyLinearVelocity = Vector3.zero
_0xAD7A.AssemblyAngularVelocity = Vector3.zero
endif _0xAD7A.Position.Y < -120 then
_0xAD7A.AssemblyLinearVelocity = Vector3.zero
_0xAD7A.CFrame = CFrame.new(_0xAD7A.Position.X, 40, _0xAD7A.Position.Z)
end
end
end)
end)
_0x9FB1(_0x0A9B, _0x5636.mFullbright, false, function(_0xA563)
_0x765B(string.char(70,117,108,108,98,114,105,103,104,116,84,111,103,103,108,101), function()
if _0xA563 then
_0x0383.Brightness = 2
_0x0383.ClockTime = 14
_0x0383.FogEnd = 100000
_0x0383.GlobalShadows = false
else
_0x0383.Brightness = 1
_0x0383.GlobalShadows = true
end
end)
end)
local _0xEE1C = false
_0x9FB1(_0x0A9B, _0x5636.mNoclip, false, function(_0xA563)
_0xEE1C = _0xA563
end)
_0x4FAB.Stepped:Connect(function()
if not _0xEE1C then return end
_0x765B(string.char(71,108,111,98,97,108,78,111,99,108,105,112,83,116,101,112,112,101,100), function()
local _0x7669 = _0x1DD4.Character
if _0x7669 then
for _, v in ipairs(_0x7669:GetDescendants()) do
if v:IsA(string.char(66,97,115,101,80,97,114,116)) then v.CanCollide = false end
end
end
end)
end)
_0x9FB1(_0x0A9B, _0x5636.mFpsBoost, false, function(_0xA563)
_0x765B(string.char(70,112,115,66,111,111,115,116,84,111,103,103,108,101), function()
if _0xA563 then
_0x0383.FogEnd = 999999
for _, v in ipairs(_0x0383:GetChildren()) do
if v:IsA(string.char(80,111,115,116,69,102,102,101,99,116)) or v:IsA(string.char(65,116,109,111,115,112,104,101,114,101)) or v:IsA(string.char(83,107,121)) then v.Enabled = false end
end
else
for _, v in ipairs(_0x0383:GetChildren()) do
if v:IsA(string.char(80,111,115,116,69,102,102,101,99,116)) or v:IsA(string.char(65,116,109,111,115,112,104,101,114,101)) or v:IsA(string.char(83,107,121)) then v.Enabled = true end
end
end
end)
end)local _0x0A80 = _0xED45(_0x5636.tabESP)
_0xB8FD(_0x0A80, _0x5636.espHead)
local _0x7E27 = false
local _0xF44A = false
local _0x5C40 = false
local _0x93D9 = false
local _0x5C03 = false
local _0xE07D = false
_0x9FB1(_0x0A80, _0x5636.espInnocent, false, function(_0xA563) _0x7E27 = _0xA563 end)
_0x9FB1(_0x0A80, _0x5636.espMurderer, false, function(_0xA563) _0xF44A = _0xA563 end)
_0x9FB1(_0x0A80, _0x5636.espSheriff, false, function(_0xA563) _0x5C40 = _0xA563 end)
_0x9FB1(_0x0A80, _0x5636.espGunDrop, false, function(_0xA563) _0x93D9 = _0xA563 end)
_0x9FB1(_0x0A80, _0x5636.espTracer, false, function(_0xA563) _0x5C03 = _0xA563 end)
_0x9FB1(_0x0A80, _0x5636.espBox, false, function(_0xA563) _0xE07D = _0xA563 end)
local function _0x3BAB(plr)
if not plr or not plr.Character then returnstring.char(71,111,111,100)end
local _0xCC6B =string.char(82,111,108,101,95).. tostring(plr.UserId)
local _0x8316, _0x856A = _0x6746:Get(_0xCC6B)
if _0x856A and _0x8316 then
return _0x8316
end
local _0xE798 = plr:FindFirstChild(string.char(66,97,99,107,112,97,99,107))
local _0x7669 = plr.Character
local _0x448D = (_0x7669 and _0x7669:FindFirstChild(string.char(75,110,105,102,101))) or (_0xE798 and _0xE798:FindFirstChild(string.char(75,110,105,102,101)))
local _0xD5BD = (_0x7669 and (_0x7669:FindFirstChild(string.char(71,117,110)) or _0x7669:FindFirstChild(string.char(82,101,118,111,108,118,101,114)) or _0x7669:FindFirstChild(string.char(83,104,101,114,105,102,102,71,117,110)))) or
(_0xE798 and (_0xE798:FindFirstChild(string.char(71,117,110)) or _0xE798:FindFirstChild(string.char(82,101,118,111,108,118,101,114)) or _0xE798:FindFirstChild(string.char(83,104,101,114,105,102,102,71,117,110))))
local _0xF435 =string.char(71,111,111,100)if _0x448D then
_0xF435 =string.char(75,110,105,102,101)elseif _0xD5BD then
_0xF435 =string.char(71,117,110)end
_0x6746:Set(_0xCC6B, _0xF435, 0.12)
return _0xF435
end
local _0x3479 = {}
_0x38AA.PlayerRemoving:Connect(function(plr)
_0x6746:Invalidate(string.char(82,111,108,101,95).. tostring(plr.UserId))
if _0x3479[plr] then
_0x765B(string.char(82,101,109,111,118,101,84,114,97,99,101,114,76,105,110,101), function()
_0x3479[plr]:Remove()
end)
_0x3479[plr] = nil
end
end)
local function _0xF50D(_0x7669)
if not _0x7669 then return end
local _0x2B66 = _0x7669:FindFirstChild(string.char(82,111,108,101,69,83,80))
if _0x2B66 then _0x2B66:Destroy() end
local _0xF15C = _0x7669:FindFirstChild(string.char(82,111,108,101,84,97,103))
if _0xF15C then _0xF15C:Destroy() end
end
local _0xC2B1 = 0
local _0xCE74 = {}
_0x4FAB.RenderStepped:Connect(function()
_0x765B(string.char(82,111,108,101,69,115,112,82,101,110,100,101,114,83,116,101,112), function()
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 then
local _0x7669 = plr.Character
local _0xFECD = _0x3479[plr]
if _0x7669 and _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) and _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100)) and _0x7669.Humanoid.Health > 0 then
local _0xF43B = _0x3BAB(plr)
local _0x1C79 = false
if _0xF43B ==string.char(71,111,111,100)and _0x7E27 then _0x1C79 = true end
if _0xF43B ==string.char(75,110,105,102,101)and _0xF44A then _0x1C79 = true end
if _0xF43B ==string.char(71,117,110)and _0x5C40 then _0x1C79 = true end
local _0x2193 = _0xF43B ==string.char(75,110,105,102,101)and Color3.fromRGB(239, 68, 68) or (_0xF43B ==string.char(71,117,110)and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(34, 197, 94))
local _0xE86E = _0xF43B ==string.char(75,110,105,102,101)andstring.char(239,191,189,239,191,189,32,77,117,114,100,101,114,101,114)or (_0xF43B ==string.char(71,117,110)andstring.char(239,191,189,239,191,189,32,83,104,101,114,105,102,102)orstring.char(239,191,189,239,191,189,32,73,110,110,111,99,101,110,116))
if _0x1C79 or _0xE07D then
if not _0x7669:FindFirstChild(string.char(82,111,108,101,69,83,80)) and _0xE07D then
local _0x2B66 = Instance.new(string.char(72,105,103,104,108,105,103,104,116))
_0x2B66.Name =string.char(82,111,108,101,69,83,80)_0x2B66.FillTransparency = 0.6
_0x2B66.OutlineColor = _0x2193
_0x2B66.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
_0x2B66.Parent = _0x7669
elseif _0x7669:FindFirstChild(string.char(82,111,108,101,69,83,80)) and not _0xE07D then
_0x7669.RoleESP:Destroy()
elseif _0x7669:FindFirstChild(string.char(82,111,108,101,69,83,80)) then
_0x7669.RoleESP.OutlineColor = _0x2193
end
if _0x1C79 then
local _0x3E16 = _0x7669:FindFirstChild(string.char(72,101,97,100))
if _0x3E16 then
local _0x78AC = _0x7669:FindFirstChild(string.char(82,111,108,101,84,97,103))
if not _0x78AC then
_0x78AC = Instance.new(string.char(66,105,108,108,98,111,97,114,100,71,117,105))
_0x78AC.Name =string.char(82,111,108,101,84,97,103)_0x78AC.Size = UDim2.new(0, 160, 0, 30)
_0x78AC.StudsOffset = Vector3.new(0, 2, 0)
_0x78AC.AlwaysOnTop = true
_0x78AC.Adornee = _0x3E16
_0x78AC.Parent = _0x7669
local _0xCCBE = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0xCCBE.Name =string.char(82,111,108,101,76,97,98,101,108)_0xCCBE.Size = UDim2.new(1, 0, 1, 0)
_0xCCBE.BackgroundTransparency = 1
_0xCCBE.TextScaled = true
_0xCCBE.Font = Enum.Font.Code
_0xCCBE.Parent = _0x78AC
end
local _0xCCBE = _0x78AC:FindFirstChild(string.char(82,111,108,101,76,97,98,101,108))
if _0xCCBE then
local _0x6E94 = _0x1DD4.Character and _0x1DD4.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
local _0x320A = _0x6E94 and math.floor((_0x7669.HumanoidRootPart.Position - _0x6E94.Position).Magnitude) or 0
_0xCCBE.Text = string.format(string.char(37,115,32,91,37,100,109,93), _0xE86E, _0x320A)
_0xCCBE.TextColor3 = _0x2193
end
end
else
if _0x7669:FindFirstChild(string.char(82,111,108,101,84,97,103)) then _0x7669.RoleTag:Destroy() end
end
else
_0xF50D(_0x7669)
end
if _0x5C03 and _0x1C79 then
local _0x74A7 = _0x7669.HumanoidRootPart
local _0x9FC7, _0x0C77 = _0xCFD2:WorldToViewportPoint(_0x74A7.Position)
if _0x0C77 then
if not _0xFECD then
_0xFECD = Drawing.new(string.char(76,105,110,101))
_0xFECD.Thickness = 1.5
_0xFECD.Transparency = 0.8
_0x3479[plr] = _0xFECD
end
_0xFECD.From = Vector2.new(_0xCFD2.ViewportSize.X / 2, 0)
_0xFECD.To = Vector2.new(_0x9FC7.X, _0x9FC7.Y)
_0xFECD.Color = _0x2193
_0xFECD.Visible = true
else
if _0xFECD then _0xFECD.Visible = false end
end
else
if _0xFECD then _0xFECD.Visible = false end
end
else
_0xF50D(_0x7669)
if _0xFECD then _0xFECD.Visible = false end
end
end
endlocal _0x8C6E = os.clock()
if _0x8C6E - _0xC2B1 >= 0.15 then
_0xC2B1 = _0x8C6E
table.clear(_0xCE74)
local _0x3BCE = 0
for _, _0x4AEF in ipairs(_0xEE39:GetDescendants()) do
_0x3BCE = _0x3BCE + 1
if _0x4AEF.Name ==string.char(71,117,110,68,114,111,112)then
local _0x1D0E = _0x4AEF:IsA(string.char(77,111,100,101,108)) and (_0x4AEF:FindFirstChild(string.char(72,97,110,100,108,101)) or _0x4AEF:FindFirstChildWhichIsA(string.char(66,97,115,101,80,97,114,116))) or (_0x4AEF:IsA(string.char(66,97,115,101,80,97,114,116)) and _0x4AEF)
if _0x1D0E then
table.insert(_0xCE74, { Container = _0x4AEF, Part = _0x1D0E })
end
end
if _0x3BCE >= _0x3E82.MaxWorkspaceScanPerTick then
break
end
end
end
for _, _0xA70A in ipairs(_0xCE74) do
local _0x4AEF = _0xA70A.Container
local _0x1D0E = _0xA70A.Part
if _0x6C4B:IsLiveInstance(_0x4AEF) and _0x6C4B:IsLiveInstance(_0x1D0E) then
if _0x93D9 then
if not _0x4AEF:FindFirstChild(string.char(71,117,110,68,114,111,112,84,97,103)) then
local _0x78AC = Instance.new(string.char(66,105,108,108,98,111,97,114,100,71,117,105))
_0x78AC.Name =string.char(71,117,110,68,114,111,112,84,97,103)_0x78AC.Size = UDim2.new(0, 160, 0, 30)
_0x78AC.StudsOffset = Vector3.new(0, 2, 0)
_0x78AC.AlwaysOnTop = true
_0x78AC.Adornee = _0x1D0E
_0x78AC.Parent = _0x4AEF
local _0xCCBE = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0xCCBE.Size = UDim2.new(1, 0, 1, 0)
_0xCCBE.BackgroundTransparency = 1
_0xCCBE.TextScaled = true
_0xCCBE.Text =string.char(239,191,189,239,191,189,32,91,32,224,184,155,224,184,183,224,184,153,224,184,149,224,184,129,224,184,154,224,184,153,224,184,158,224,184,183,224,185,137,224,184,153,32,93)_0xCCBE.TextColor3 = Color3.fromRGB(255, 165, 0)
_0xCCBE.Font = Enum.Font.Code
_0xCCBE.Parent = _0x78AC
end
else
if _0x4AEF:FindFirstChild(string.char(71,117,110,68,114,111,112,84,97,103)) then _0x4AEF.GunDropTag:Destroy() end
end
end
end
end)
end)local _0x8F40 = _0xED45(_0x5636.tabGun)
_0xB8FD(_0x8F40, _0x5636.gunHead)
local _0xC03F =string.char(224,184,167,224,184,178,224,184,155,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167)_0x1153(_0x8F40, _0x5636.gunGrabMode, {string.char(49,46,32,224,184,167,224,184,178,224,184,155,224,185,132,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,32,48,46,49,32,224,184,167,224,184,180),string.char(50,46,32,224,184,167,224,184,178,224,184,155,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167),string.char(51,46,32,224,185,131,224,184,171,224,185,137,224,184,155,224,184,183,224,184,153,224,185,128,224,184,132,224,184,165,224,184,183,224,185,136,224,184,173,224,184,153,224,184,151,224,184,181,224,185,136,224,184,161,224,184,178,224,184,171,224,184,178),string.char(52,46,32,224,184,161,224,184,184,224,184,148,224,184,148,224,184,180,224,184,153,224,185,132,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,185,129,224,184,165,224,185,137,224,184,167,224,184,129,224,184,165,224,184,177,224,184,154,224,184,136,224,184,184,224,184,148,224,185,128,224,184,148,224,184,180,224,184,161)},string.char(50,46,32,224,184,167,224,184,178,224,184,155,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167), function(_0xDA86)
if not _0xDA86 then return end
if string.find(_0xDA86,string.char(48,46,49)) then _0xC03F =string.char(224,184,167,224,184,178,224,184,155,224,185,132,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,32,48,46,49,32,224,184,167,224,184,180)elseif string.find(_0xDA86,string.char(224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167)) then _0xC03F =string.char(224,184,167,224,184,178,224,184,155,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167)elseif string.find(_0xDA86,string.char(224,185,128,224,184,132,224,184,165,224,184,183,224,185,136,224,184,173,224,184,153,224,184,151,224,184,181,224,185,136,224,184,161,224,184,178,224,184,171,224,184,178)) then _0xC03F =string.char(224,185,131,224,184,171,224,185,137,224,184,155,224,184,183,224,184,153,224,185,128,224,184,132,224,184,165,224,184,183,224,185,136,224,184,173,224,184,153,224,184,151,224,184,181,224,185,136,224,184,161,224,184,178,224,184,171,224,184,178)elseif string.find(_0xDA86,string.char(224,184,161,224,184,184,224,184,148,224,184,148,224,184,180,224,184,153)) then _0xC03F =string.char(224,184,161,224,184,184,224,184,148,224,184,148,224,184,180,224,184,153,224,185,132,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,185,129,224,184,165,224,185,137,224,184,167,224,184,129,224,184,165,224,184,177,224,184,154,224,184,136,224,184,184,224,184,148,224,185,128,224,184,148,224,184,180,224,184,161)end
_0x2BC3.GunGrabMode = _0xC03F
end)
local function _0xD4E2()
local _0x7669 = _0x1DD4.Character
local _0x0A1C = _0x1DD4:FindFirstChild(string.char(66,97,99,107,112,97,99,107))
local _0x9343 = { Gun = true, Revolver = true, SheriffGun = true }
if _0x7669 then
for _, _0xA70A in ipairs(_0x7669:GetChildren()) do
if _0xA70A:IsA(string.char(84,111,111,108)) and _0x9343[_0xA70A.Name] then
return true
end
end
end
if _0x0A1C then
for _, _0xA70A in ipairs(_0x0A1C:GetChildren()) do
if _0xA70A:IsA(string.char(84,111,111,108)) and _0x9343[_0xA70A.Name] then
return true
end
end
end
return false
end
local _0x6285 = false
local _0x7ED0 = false
local function _0x58CD(isAutoTrigger)
if _0x7ED0 then return false end
_0x7ED0 = true
local _0x0FD1 = false
local _0xEE8E, _0x9C15 = _0xDEC3(string.char(69,120,101,99,117,116,101,71,117,110,71,114,97,98), function()
local _0x7669 = _0x1DD4.Character
local _0xE72E = _0x7669 and _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
local _0xE9C7 = _0x7669 and _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if not _0x7669 or not _0xE9C7 or not _0xE72E or _0xE72E.Health <= 0 then
if not isAutoTrigger then
_0xB85A(string.char(69,82,82,79,82),string.char(226,157,140,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,149,224,184,177,224,184,167,224,184,165,224,184,176,224,184,132,224,184,163),string.char(69,82,82,79,82))
end
return
end
if isAutoTrigger and _0xD4E2() then
return
end
local _0x9116 = _0x3E82:FindFirstGunDrop()
if not _0x9116 or not _0x9116.Parent then
if not isAutoTrigger then
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(226,154,160,239,184,143,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,155,224,184,183,224,184,153,224,184,149,224,184,129,224,184,173,224,184,162,224,184,185,224,185,136,224,184,154,224,184,153,224,184,158,224,184,183,224,185,137,224,184,153,33),string.char(87,65,82,78,73,78,71))
end
return
end
local _0x7F4E = _0x9116
local _0xD1A3 = _0x9116.Parent
while _0xD1A3 and _0xD1A3 ~= _0xEE39 do
if _0xD1A3.Name ==string.char(71,117,110,68,114,111,112)then
_0x7F4E = _0xD1A3
break
end
_0xD1A3 = _0xD1A3.Parent
end
local _0x806A = _0x2A84(_0x7F4E)
if #_0x806A == 0 then
_0x806A = { _0x9116 }
end
local _0x0F39 = _0xE9C7.CFrame
if _0xC03F ==string.char(224,184,167,224,184,178,224,184,155,224,185,132,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,32,48,46,49,32,224,184,167,224,184,180)then
_0xE9C7.CFrame = _0x9116.CFrame * CFrame.new(0, 1.5, 0)
task.wait(0.03)
_0x9C26(_0xE9C7, _0x806A)
task.wait(0.03)
if _0xE9C7 and _0xE9C7.Parent then
_0xE9C7.CFrame = _0x0F39
end
_0x6746:Invalidate(string.char(71,117,110,68,114,111,112,80,97,114,116))
_0x0FD1 = true
_0xB85A(string.char(83,85,67,67,69,83,83), isAutoTrigger andstring.char(226,154,161,32,91,65,117,116,111,93,32,224,184,167,224,184,178,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33)orstring.char(239,191,189,239,191,189,32,91,224,185,130,224,184,171,224,184,161,224,184,148,32,49,93,32,224,184,167,224,184,178,224,184,155,224,185,132,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33),string.char(83,85,67,67,69,83,83))
elseif _0xC03F ==string.char(224,184,167,224,184,178,224,184,155,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167)then
for _, p in ipairs(_0x806A) do
if p and p.Parent then
pcall(function() p.CFrame = _0xE9C7.CFrame * CFrame.new(0, 0, -2) end)
end
end
task.wait(0.02)
_0x9C26(_0xE9C7, _0x806A)
_0x6746:Invalidate(string.char(71,117,110,68,114,111,112,80,97,114,116))
_0x0FD1 = true
_0xB85A(string.char(83,85,67,67,69,83,83), isAutoTrigger andstring.char(226,154,161,32,91,65,117,116,111,93,32,224,184,148,224,184,182,224,184,135,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33)orstring.char(239,191,189,239,191,189,32,91,224,185,130,224,184,171,224,184,161,224,184,148,32,50,93,32,224,184,167,224,184,178,224,184,155,224,184,155,224,184,183,224,184,153,224,185,128,224,184,130,224,185,137,224,184,178,224,184,149,224,184,177,224,184,167,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33),string.char(83,85,67,67,69,83,83))
elseif _0xC03F ==string.char(224,185,131,224,184,171,224,185,137,224,184,155,224,184,183,224,184,153,224,185,128,224,184,132,224,184,165,224,184,183,224,185,136,224,184,173,224,184,153,224,184,151,224,184,181,224,185,136,224,184,161,224,184,178,224,184,171,224,184,178)then
task.spawn(function()
_0xDEC3(string.char(80,117,108,108,71,117,110,65,115,121,110,99), function()
local _0x3326 = tick()
while _0x6C4B:IsLiveInstance(_0x9116) and _0x6C4B:IsLiveInstance(_0xE9C7) and (tick() - _0x3326) < 3 do
for _, p in ipairs(_0x806A) do
if p and p.Parent then
pcall(function()
p.CFrame = p.CFrame:Lerp(_0xE9C7.CFrame * CFrame.new(0, 0, -1.5), 0.25)
end)
end
end
_0x9C26(_0xE9C7, _0x806A)
if (_0x9116.Position - _0xE9C7.Position).Magnitude < 3.5 or _0xD4E2() then
break
end
_0x4FAB.RenderStepped:Wait()
end
_0x9C26(_0xE9C7, _0x806A)
_0x6746:Invalidate(string.char(71,117,110,68,114,111,112,80,97,114,116))
end)
end)
_0x0FD1 = true
_0xB85A(string.char(83,85,67,67,69,83,83), isAutoTrigger andstring.char(226,154,161,32,91,65,117,116,111,93,32,224,184,148,224,184,182,224,184,135,224,184,155,224,184,183,224,184,153,224,184,167,224,184,180,224,185,136,224,184,135,224,184,161,224,184,178,224,184,171,224,184,178,33)orstring.char(239,191,189,239,191,189,32,91,224,185,130,224,184,171,224,184,161,224,184,148,32,51,93,32,224,184,148,224,184,182,224,184,135,224,184,155,224,184,183,224,184,153,224,184,167,224,184,180,224,185,136,224,184,135,224,184,161,224,184,178,224,184,171,224,184,178,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33),string.char(83,85,67,67,69,83,83))
elseif _0xC03F ==string.char(224,184,161,224,184,184,224,184,148,224,184,148,224,184,180,224,184,153,224,185,132,224,184,155,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,185,129,224,184,165,224,185,137,224,184,167,224,184,129,224,184,165,224,184,177,224,184,154,224,184,136,224,184,184,224,184,148,224,185,128,224,184,148,224,184,180,224,184,161)then
_0xE9C7.CFrame = _0x9116.CFrame + Vector3.new(0, -10, 0)
task.wait(0.2)
_0x9C26(_0xE9C7, _0x806A)
task.wait(0.1)
if _0xE9C7 and _0xE9C7.Parent then
_0xE9C7.CFrame = _0x0F39
end
_0x6746:Invalidate(string.char(71,117,110,68,114,111,112,80,97,114,116))
_0x0FD1 = true
_0xB85A(string.char(83,85,67,67,69,83,83), isAutoTrigger andstring.char(226,154,161,32,91,65,117,116,111,93,32,224,184,161,224,184,184,224,184,148,224,184,148,224,184,180,224,184,153,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33)orstring.char(239,191,189,239,191,189,32,91,224,185,130,224,184,171,224,184,161,224,184,148,32,52,93,32,224,184,161,224,184,184,224,184,148,224,184,148,224,184,180,224,184,153,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33),string.char(83,85,67,67,69,83,83))
end
end)
_0x7ED0 = false
if not _0xEE8E then
_0xD8E9:Warn(string.char(69,120,101,99,117,116,101,71,117,110,71,114,97,98), tostring(_0x9C15))
end
return _0x0FD1
end_0xEE39.DescendantAdded:Connect(function(desc)
if _0x6285 and desc and desc.Name ==string.char(71,117,110,68,114,111,112)then
task.spawn(function()
if _0x6285 and not _0xD4E2() then
_0x6746:Invalidate(string.char(71,117,110,68,114,111,112,80,97,114,116))
_0x58CD(true)
end
end)
end
end)
_0x2679:SpawnOnce(string.char(65,117,116,111,71,114,97,98,71,117,110,87,97,116,99,104,100,111,103), 0.08, function()
if not _0x6285 or _0x7ED0 then return end
if _0xD4E2() then return end
local _0x9599 = _0x3E82:FindFirstGunDrop()
if _0x9599 and _0x9599.Parent then
_0x58CD(true)
end
end)
_0x3CC7(_0x8F40, _0x5636.gunGrabBtn, UDim2.new(0.05, 0, 0.2, 0), Color3.fromRGB(255, 140, 0), Color3.fromRGB(255, 165, 0), function()
_0x58CD(false)
end)
_0x9FB1(_0x8F40, _0x5636.gunAutoGrabToggle, false, function(_0xA563)
_0x6285 = _0xA563
if _0xA563 then
_0xB85A(string.char(83,85,67,67,69,83,83),string.char(226,154,161,32,224,185,128,224,184,155,224,184,180,224,184,148,224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,184,151,224,184,177,224,184,153,224,184,151,224,184,181,224,184,151,224,184,181,224,185,136,224,184,155,224,184,183,224,184,153,224,184,149,224,184,129,33),string.char(83,85,67,67,69,83,83))
if not _0xD4E2() then
task.spawn(function() _0x58CD(true) end)
end
else
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(239,191,189,239,191,189,32,224,184,155,224,184,180,224,184,148,224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,185,128,224,184,129,224,185,135,224,184,154,224,184,155,224,184,183,224,184,153,224,185,129,224,184,165,224,185,137,224,184,167),string.char(87,65,82,78,73,78,71))
end
end)
local function _0xAB52()
local _0x0D64 = nil
local _0xE9EE = math.huge
local _0x4654 = Vector2.new(_0xCFD2.ViewportSize.X / 2, _0xCFD2.ViewportSize.Y / 2)
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 and plr.Character and plr.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) and plr.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100)) then
if plr.Character.Humanoid.Health > 0 and _0x3BAB(plr) ==string.char(75,110,105,102,101)then
local _0xAD7A = plr.Character.HumanoidRootPart
local _0x4820, _0xDF38 = _0xCFD2:WorldToViewportPoint(_0xAD7A.Position)
if _0xDF38 then
local _0xCF12 = (Vector2.new(_0x4820.X, _0x4820.Y) - _0x4654).Magnitude
if _0xCF12 < _0xE9EE then
_0xE9EE = _0xCF12
_0x0D64 = plr
end
end
end
end
end
return _0x0D64
end
local _0x91D1 = {
BulletSpeed = 355,MaxRange = 1200,PredictionFactor = 1.20,GravityComp = 0.08}
local function _0xB71F()
local _0x0D64 = nil
local _0x8D97 = -math.huge
local _0x4654 = Vector2.new(_0xCFD2.ViewportSize.X / 2, _0xCFD2.ViewportSize.Y / 2)
local _0x6E94 = _0x1DD4.Character and _0x1DD4.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if not _0x6E94 then return nil end
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 and plr.Character then
local _0x7669 = plr.Character
local _0xE72E = _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
local _0xAD7A = _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if _0xE72E and _0xAD7A and _0xE72E.Health > 0 and _0x3BAB(plr) ==string.char(75,110,105,102,101)then
local _0xCF12 = (_0xAD7A.Position - _0x6E94.Position).Magnitude
if _0xCF12 <= _0x91D1.MaxRange then
local _0x4820, _0xDF38 = _0xCFD2:WorldToViewportPoint(_0xAD7A.Position)
if _0xDF38 thenlocal _0x1DA9 = (Vector2.new(_0x4820.X, _0x4820.Y) - _0x4654).Magnitude
local _0x8B9E = 1000 - (_0x1DA9 * 0.7) - (_0xCF12 * 0.1)
if _0x8B9E > _0x8D97 then
_0x8D97 = _0x8B9E
_0x0D64 = plr
end
end
end
end
end
end
return _0x0D64
end
local function _0xF4D8(origin, _0xBFD2, ignoreList)
local _0x123E = RaycastParams.new()
_0x123E.FilterType = Enum.RaycastFilterType.Blacklist
_0x123E.FilterDescendantsInstances = ignoreList
_0x123E.IgnoreWater = true
local _0xE11B = _0xBFD2 - origin
local _0x17EB = _0xEE39:Raycast(origin, _0xE11B, _0x123E)if not _0x17EB then return true end
for _, instance in ipairs(ignoreList) do
if _0x17EB.Instance:IsDescendantOf(instance) then
return true
end
end
return false
end_0x3CC7(_0x8F40, _0x5636.gunShootBtn, UDim2.new(0.05, 0, 0.35, 0), Color3.fromRGB(239, 68, 68), Color3.fromRGB(255, 140, 0), function()
_0xDEC3(string.char(71,117,110,65,105,109,98,111,116,83,104,111,111,116), function()
local _0x7669 = _0x1DD4.Character
if not _0x7669 or not _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) then return end
local _0xD44F = _0x7669:FindFirstChild(string.char(71,117,110)) or _0x7669:FindFirstChild(string.char(82,101,118,111,108,118,101,114)) or _0x7669:FindFirstChild(string.char(83,104,101,114,105,102,102,71,117,110)) or _0x1DD4.Backpack:FindFirstChild(string.char(71,117,110)) or _0x1DD4.Backpack:FindFirstChild(string.char(82,101,118,111,108,118,101,114)) or _0x1DD4.Backpack:FindFirstChild(string.char(83,104,101,114,105,102,102,71,117,110))
if not _0xD44F then
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(226,154,160,239,184,143,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,155,224,184,183,224,184,153,224,185,131,224,184,153,224,184,149,224,184,177,224,184,167,33),string.char(87,65,82,78,73,78,71))
return
end
if _0xD44F.Parent ~= _0x7669 then
_0xD44F.Parent = _0x7669
_0x4FAB.Heartbeat:Wait()
end
local _0x9AA4 = _0xD44F:FindFirstChild(string.char(83,104,111,111,116))
local _0xE9C7 = _0x7669.HumanoidRootPart
local _0xB2FB = _0xE9C7:FindFirstChild(string.char(71,117,110,82,97,121,99,97,115,116,65,116,116,97,99,104,109,101,110,116))
if not _0x9AA4 or not _0xB2FB then return end
local _0x13B9 = _0xB71F()
if not _0x13B9 or not _0x13B9.Character then
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(239,191,189,239,191,189,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,185,128,224,184,155,224,185,137,224,184,178,224,184,171,224,184,161,224,184,178,224,184,162,224,184,134,224,184,178,224,184,149,224,184,129,224,184,163,224,185,131,224,184,153,224,184,163,224,184,176,224,184,162,224,184,176,224,184,165,224,185,135,224,184,173,224,184,129),string.char(87,65,82,78,73,78,71))
return
end
local _0xBAEC = _0x13B9.Character
local _0xEB62 = _0xBAEC:FindFirstChild(string.char(72,101,97,100))
local _0xE8F9 = _0xBAEC:FindFirstChild(string.char(85,112,112,101,114,84,111,114,115,111)) or _0xBAEC:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if not _0xEB62 or not _0xE8F9 then return endlocal _0x9116 = _0xE8F9
if _0xF4D8(_0xE9C7.Position, _0xEB62.Position, {_0x7669, _0xBAEC}) then
_0x9116 = _0xEB62endlocal _0xC891 = _0x6C4B:ClampNumber(_0x1DD4:GetNetworkPing(), 0, 2, 0.05)
local _0x67D2 = (_0x9116.Position - _0xE9C7.Position).Magnitudelocal _0xD706 = (_0x67D2 / _0x91D1.BulletSpeed) + (_0xC891 * 0.85)local _0xA0F9 = _0xBAEC.HumanoidRootPart.AssemblyLinearVelocitylocal _0x936F = _0x9116.Position + (Vector3.new(_0xA0F9.X, 0, _0xA0F9.Z) * _0xD706 * _0x91D1.PredictionFactor)if not _0xF4D8(_0xE9C7.Position, _0x936F, {_0x7669, _0xBAEC}) then
_0xB85A(string.char(69,82,82,79,82),string.char(226,157,140,32,224,184,149,224,184,180,224,184,148,224,184,129,224,184,179,224,185,129,224,184,158,224,184,135,47,224,184,170,224,184,180,224,185,136,224,184,135,224,184,129,224,184,181,224,184,148,224,184,130,224,184,167,224,184,178,224,184,135,32,224,184,162,224,184,180,224,184,135,224,185,132,224,184,161,224,185,136,224,184,156,224,185,136,224,184,178,224,184,153),string.char(69,82,82,79,82))
return
end_0x9AA4:FireServer(_0xB2FB.WorldCFrame, CFrame.new(_0x936F))
_0xB85A(string.char(83,85,67,67,69,83,83),string.char(239,191,189,239,191,189,32,91,65,100,118,97,110,99,101,100,32,65,105,109,98,111,116,93,32,224,184,162,224,184,180,224,184,135,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136),string.char(83,85,67,67,69,83,83))
end)
end)_0xB8FD(_0x8F40, _0x5636.gunNewShootHead)
local _0x1027 = _0xE586(string.char(78,101,119,83,104,111,111,116,69,110,103,105,110,101), {
Enabled = false,
AutoFireInFOV = false,
LastAutoFireTime = 0,
AutoFireCooldown = 0.16,
FOVRadius = _0x6C4B:ClampNumber(_0x2BC3.FOVRadius, 10, 1000, 150),
LockedMurderer = nil,
LastTargetVel = Vector3.zero,
TargetAccel = Vector3.zero,
LastSampleTime = 0
})local _0xE728 = Instance.new(string.char(70,114,97,109,101))
_0xE728.Name =string.char(78,101,119,83,104,111,111,116,70,111,118,67,105,114,99,108,101)_0xE728.Parent = _0x41DB
_0xE728.AnchorPoint = Vector2.new(0.5, 0.5)
_0xE728.Position = UDim2.new(0.5, 0, 0.5, 0)
_0xE728.Size = UDim2.new(0, _0x1027.FOVRadius * 2, 0, _0x1027.FOVRadius * 2)
_0xE728.BackgroundTransparency = 1
_0xE728.Visible = false
_0xE728.ZIndex = 30
local _0x9964 = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x9964.CornerRadius = UDim.new(1, 0)
_0x9964.Parent = _0xE728
local _0x42A6 = Instance.new(string.char(85,73,83,116,114,111,107,101))
_0x42A6.Color = Color3.fromRGB(255, 140, 0)
_0x42A6.Thickness = 2
_0x42A6.Transparency = 0.15
_0x42A6.Parent = _0xE728local _0xB4FD = Instance.new(string.char(70,114,97,109,101))
_0xB4FD.Name =string.char(77,117,114,100,101,114,101,114,72,101,97,100,76,111,99,107,76,105,110,101)_0xB4FD.Parent = _0x41DB
_0xB4FD.AnchorPoint = Vector2.new(0.5, 0.5)
_0xB4FD.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
_0xB4FD.BorderSizePixel = 0
_0xB4FD.Size = UDim2.new(0, 0, 0, 2)
_0xB4FD.Visible = false
_0xB4FD.ZIndex = 31
local _0x7259 = Instance.new(string.char(70,114,97,109,101))
_0x7259.Name =string.char(77,117,114,100,101,114,101,114,72,101,97,100,76,111,99,107,68,111,116)_0x7259.Parent = _0x41DB
_0x7259.AnchorPoint = Vector2.new(0.5, 0.5)
_0x7259.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
_0x7259.Size = UDim2.new(0, 8, 0, 8)
_0x7259.Visible = false
_0x7259.ZIndex = 32
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x7259).CornerRadius = UDim.new(1, 0)
local _0xFEA5 = nil
pcall(function()
if Drawing and Drawing.new then
_0xFEA5 = Drawing.new(string.char(76,105,110,101))
_0xFEA5.Thickness = 2
_0xFEA5.Color = Color3.fromRGB(239, 68, 68)
_0xFEA5.Transparency = 0.9
_0xFEA5.Visible = false
end
end)
local function _0x7564()
_0xE728.Visible = false
_0xB4FD.Visible = false
_0x7259.Visible = false
if _0xFEA5 then
pcall(function() _0xFEA5.Visible = false end)
end
endlocal function _0x6293()
local _0xDBD6 = _0xCFD2.ViewportSize
local _0x4654 = Vector2.new(_0xDBD6.X * 0.5, _0xDBD6.Y * 0.5)
local _0xB342 = nil
local _0x6031 = nil
local _0x00C5 = nil
local _0xBDB1 = _0x1027.FOVRadius
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 thenif _0x3BAB(plr) ==string.char(75,110,105,102,101)then
local _0x7669 = plr.Character
if _0x7669 and _0x7669.Parent then
local _0xE72E = _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
local _0x3E16 = _0x7669:FindFirstChild(string.char(72,101,97,100))
if _0xE72E and _0x3E16 and _0xE72E.Health > 0 then
local _0xC1A0, _0x51F0 = _0xCFD2:WorldToViewportPoint(_0x3E16.Position)
if _0x51F0 and _0xC1A0.Z > 0 then
local _0x3002 = Vector2.new(_0xC1A0.X, _0xC1A0.Y)
local _0x8F98 = (_0x3002 - _0x4654).Magnitude
if _0x8F98 <= _0xBDB1 then
_0xBDB1 = _0x8F98
_0xB342 = plr
_0x6031 = _0x3E16
_0x00C5 = _0x3002
end
end
end
end
end
end
end
return _0xB342, _0x6031, _0x00C5
endlocal function _0x7282(_0x6E94, targetChar, targetHead)
local _0x8C6E = os.clock()
local _0xAD7A = targetChar:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) or targetHead
local _0xC9DA = _0xAD7A.AssemblyLinearVelocitylocal _0x19B6 = _0x8C6E - _0x1027.LastSampleTime
if _0x19B6 > 0.005 and _0x19B6 < 0.5 then
local _0x9D5E = (_0xC9DA - _0x1027.LastTargetVel) / _0x19B6
_0x1027.TargetAccel = _0x1027.TargetAccel:Lerp(_0x9D5E, 0.35)
else
_0x1027.TargetAccel = Vector3.zero
end
_0x1027.LastTargetVel = _0xC9DA
_0x1027.LastSampleTime = _0x8C6Elocal _0x5BA4 = 0.05
pcall(function() _0x5BA4 = _0x1DD4:GetNetworkPing() end)
local _0x028D = _0x6C4B:ClampNumber(_0x5BA4, 0.005, 1.5, 0.05)
local _0x9528 = _0x6C4B:ClampNumber(_0xDBCF, 10, 240, 60)
local _0xA9D1 = 1 / _0x9528local _0x67D2 = (targetHead.Position - _0x6E94.Position).Magnitude
local _0x1B33 = _0x91D1.BulletSpeedlocal _0xDA5D = (_0x67D2 / _0x1B33) + (_0x028D * 1.05) + (_0xA9D1 * 1.5)local _0xF797 = Vector3.new(_0xC9DA.X, 0, _0xC9DA.Z)
local _0x7BE4 = Vector3.new(0, _0xC9DA.Y * 0.65, 0)
local _0x03FC = Vector3.new(_0x1027.TargetAccel.X, 0, _0x1027.TargetAccel.Z)local _0x8161 = Vector3.new(0, (_0x67D2 / 250) * _0x91D1.GravityComp, 0)
local _0x8520 = targetHead.Position
+ ((_0xF797 + _0x7BE4) * _0xDA5D)
+ (0.5 * _0x03FC * (_0xDA5D * _0xDA5D) * 0.45)
+ _0x8161
return _0x8520, _0x028D, _0x9528, _0xC9DA.Magnitude
endlocal function _0x1313(isAutoFire)
local _0xBFE0 = false
_0xDEC3(string.char(69,120,101,99,117,116,101,78,101,119,70,111,118,72,101,97,100,115,104,111,116), function()
if not _0x1027.Enabled and not isAutoFire then
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(226,154,160,239,184,143,32,224,184,129,224,184,163,224,184,184,224,184,147,224,184,178,224,185,128,224,184,155,224,184,180,224,184,148,224,184,159,224,184,177,224,184,135,224,184,129,224,185,140,224,184,138,224,184,177,224,184,153,32,224,184,162,224,184,180,224,184,135,224,185,129,224,184,154,224,184,154,224,185,131,224,184,171,224,184,161,224,185,136,32,224,184,129,224,185,136,224,184,173,224,184,153,33),string.char(87,65,82,78,73,78,71))
return
end
local _0x7669 = _0x1DD4.Character
local _0xE72E = _0x7669 and _0x7669:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if not _0x7669 or not _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) or not _0xE72E or _0xE72E.Health <= 0 then
if not isAutoFire then
_0xB85A(string.char(69,82,82,79,82),string.char(226,157,140,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,149,224,184,177,224,184,167,224,184,165,224,184,176,224,184,132,224,184,163,224,184,130,224,184,173,224,184,135,224,184,132,224,184,184,224,184,147),string.char(69,82,82,79,82))
end
return
end
local _0xD44F = _0x7669:FindFirstChild(string.char(71,117,110))
or _0x7669:FindFirstChild(string.char(82,101,118,111,108,118,101,114))
or _0x7669:FindFirstChild(string.char(83,104,101,114,105,102,102,71,117,110))
or _0x1DD4.Backpack:FindFirstChild(string.char(71,117,110))
or _0x1DD4.Backpack:FindFirstChild(string.char(82,101,118,111,108,118,101,114))
or _0x1DD4.Backpack:FindFirstChild(string.char(83,104,101,114,105,102,102,71,117,110))
if not _0xD44F then
if not isAutoFire then
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(226,154,160,239,184,143,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,155,224,184,183,224,184,153,224,185,131,224,184,153,224,184,149,224,184,177,224,184,167,33),string.char(87,65,82,78,73,78,71))
end
return
endlocal _0x4867, _0x458D = _0x6293()
if not _0x4867 or not _0x4867.Character or not _0x458D then
if not isAutoFire then
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(239,191,189,239,191,189,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86,33),string.char(87,65,82,78,73,78,71))
end
return
end
local _0xE9C7 = _0x7669.HumanoidRootPart
local _0xBAEC = _0x4867.Character
local _0x8520, _0x028D, _0x9528, _0x9000 = _0x7282(_0xE9C7, _0xBAEC, _0x458D)local _0x1087 = _0x8520
if not _0xF4D8(_0xE9C7.Position, _0x8520, {_0x7669, _0xBAEC}) then
if _0xF4D8(_0xE9C7.Position, _0x458D.Position, {_0x7669, _0xBAEC}) then
_0x1087 = _0x458D.Position
else
if not isAutoFire then
_0xB85A(string.char(69,82,82,79,82),string.char(226,157,140,32,224,184,134,224,184,178,224,184,149,224,184,163,224,184,129,224,184,163,224,184,173,224,184,162,224,184,185,224,185,136,224,184,171,224,184,165,224,184,177,224,184,135,224,184,129,224,184,179,224,185,129,224,184,158,224,184,135,32,224,184,162,224,184,180,224,184,135,224,185,132,224,184,161,224,185,136,224,184,156,224,185,136,224,184,178,224,184,153,33),string.char(69,82,82,79,82))
end
return
end
end
if _0xD44F.Parent ~= _0x7669 then
_0xD44F.Parent = _0x7669
_0x4FAB.Heartbeat:Wait()
end
local _0x9AA4 = _0xD44F:FindFirstChild(string.char(83,104,111,111,116))
local _0xB2FB = _0xE9C7:FindFirstChild(string.char(71,117,110,82,97,121,99,97,115,116,65,116,116,97,99,104,109,101,110,116))
if not _0x9AA4 then
if not isAutoFire then
_0xB85A(string.char(69,82,82,79,82),string.char(226,157,140,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,32,82,101,109,111,116,101,32,224,184,162,224,184,180,224,184,135,224,184,155,224,184,183,224,184,153),string.char(69,82,82,79,82))
end
return
end
local _0x4D26 = _0xB2FB and _0xB2FB.WorldCFrame or CFrame.new(_0xE9C7.Position + Vector3.new(0, 1.5, 0))
_0x9AA4:FireServer(_0x4D26, CFrame.new(_0x1087))
_0xBFE0 = true
_0xB85A(string.char(83,85,67,67,69,83,83),
string.format(string.char(37,115,32,224,184,162,224,184,180,224,184,135,224,184,171,224,184,177,224,184,167,32,37,115,33,32,40,86,101,108,58,37,46,48,102,32,124,32,80,105,110,103,58,37,100,109,115,32,124,32,70,80,83,58,37,100,41), isAutoFire andstring.char(226,154,161,32,91,65,117,116,111,32,70,79,86,93)orstring.char(239,191,189,239,191,189), _0x4867.Name, _0x9000, math.floor(_0x028D * 1000), _0x9528),string.char(83,85,67,67,69,83,83))
end)
return _0xBFE0
end_0x4FAB.RenderStepped:Connect(function()
local _0x4823 = _0x1027.Enabled or _0x1027.AutoFireInFOV
if not _0x4823 then
if _0xE728.Visible or _0xB4FD.Visible then
_0x7564()
end
return
end
_0x765B(string.char(78,101,119,83,104,111,111,116,70,111,118,82,101,110,100,101,114,83,116,101,112), function()
local _0xDBD6 = _0xCFD2.ViewportSize
local _0xA784 = _0xDBD6.X * 0.5
local _0xD228 = _0xDBD6.Y * 0.5
local _0xA3D3 = _0x1027.FOVRadius * 2
_0xE728.Position = UDim2.new(0, _0xA784, 0, _0xD228)
_0xE728.Size = UDim2.new(0, _0xA3D3, 0, _0xA3D3)
_0xE728.Visible = true
local _0x4867, _0x458D, _0x986B = _0x6293()
_0x1027.LockedMurderer = _0x4867
if _0x4867 and _0x458D and _0x986B then_0x42A6.Color = Color3.fromRGB(239, 68, 68)local _0x9D6B = _0x986B.X - _0xA784
local _0x5D01 = _0x986B.Y - _0xD228
local _0x40F3 = math.sqrt(_0x9D6B * _0x9D6B + _0x5D01 * _0x5D01)
local _0xDD8C = (_0xA784 + _0x986B.X) * 0.5
local _0xBD8D = (_0xD228 + _0x986B.Y) * 0.5
local _0x5088 = math.deg(math.atan2(_0x5D01, _0x9D6B))
_0xB4FD.Position = UDim2.new(0, _0xDD8C, 0, _0xBD8D)
_0xB4FD.Size = UDim2.new(0, _0x40F3, 0, 2)
_0xB4FD.Rotation = _0x5088
_0xB4FD.Visible = true
_0x7259.Position = UDim2.new(0, _0x986B.X, 0, _0x986B.Y)
_0x7259.Visible = true
if _0xFEA5 then
pcall(function()
_0xFEA5.From = Vector2.new(_0xA784, _0xD228)
_0xFEA5.To = _0x986B
_0xFEA5.Visible = true
end)
endif _0x1027.AutoFireInFOV and _0xD4E2() then
local _0x8C6E = os.clock()
if (_0x8C6E - _0x1027.LastAutoFireTime) >= _0x1027.AutoFireCooldown then
_0x1027.LastAutoFireTime = _0x8C6E
task.spawn(function()
_0x1313(true)
end)
end
end
else
_0x42A6.Color = Color3.fromRGB(255, 140, 0)
_0xB4FD.Visible = false
_0x7259.Visible = false
if _0xFEA5 then
pcall(function() _0xFEA5.Visible = false end)
end
end
end)
end)_0x3CC7(
_0x8F40,
_0x5636.gunNewShootToggle,
UDim2.new(0.05, 0, 0.50, 0),
Color3.fromRGB(168, 85, 247),
Color3.fromRGB(239, 68, 68),
function()
_0x1313(false)
end,
function(isEnabled)
_0x1027.Enabled = isEnabled
if not isEnabled and not _0x1027.AutoFireInFOV then
_0x1027.LockedMurderer = nil
_0x7564()
end
end
)_0x9FB1(_0x8F40, _0x5636.gunAutoFovShootToggle, false, function(_0xA563)
_0x1027.AutoFireInFOV = _0xA563
if _0xA563 then
_0xB85A(string.char(83,85,67,67,69,83,83),string.char(226,154,161,32,224,185,128,224,184,155,224,184,180,224,184,148,224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,184,162,224,184,180,224,184,135,224,184,148,224,184,177,224,184,129,224,184,171,224,184,153,224,185,137,224,184,178,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86,33),string.char(83,85,67,67,69,83,83))
else
if not _0x1027.Enabled then
_0x1027.LockedMurderer = nil
_0x7564()
end
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(239,191,189,239,191,189,32,224,184,155,224,184,180,224,184,148,224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,184,162,224,184,180,224,184,135,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86,32,224,185,129,224,184,165,224,185,137,224,184,167),string.char(87,65,82,78,73,78,71))
end
end)_0x103F(_0x8F40, _0x5636.gunNewShootFov, 10, 1000, _0x1027.FOVRadius, function(_0xDA86)
local _0x03E8 = _0x6C4B:ClampNumber(_0xDA86, 10, 1000, 150)
_0x1027.FOVRadius = _0x03E8
_0x2BC3.FOVRadius = _0x03E8
_0xE728.Size = UDim2.new(0, _0x03E8 * 2, 0, _0x03E8 * 2)
_0xB85A(string.char(83,85,67,67,69,83,83),string.char(239,191,189,239,191,189,32,224,184,155,224,184,163,224,184,177,224,184,154,224,184,130,224,184,153,224,184,178,224,184,148,32,70,79,86,32,224,185,128,224,184,155,224,185,135,224,184,153,32).. tostring(_0x03E8),string.char(83,85,67,67,69,83,83))
end)local _0x9EF0 = _0xED45(_0x5636.tabMurder)
_0xB8FD(_0x9EF0, _0x5636.murdHead)
local _0xD478 = false
local _0x3278 = 12
local function _0x0C5E()
_0x765B(string.char(82,101,115,101,116,65,108,108,72,105,116,98,111,120,101,115), function()
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 and plr.Character then
local _0xAAF8 = plr.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if _0xAAF8 then
_0xAAF8.Size = Vector3.new(2, 2, 1)
_0xAAF8.Transparency = 1
_0xAAF8.CanCollide = false
end
end
end
end)
end
_0x26D1(_0x9EF0, _0x5636.murdHitbox, 12, function(_0xA563, value)
_0xD478 = _0xA563
_0x3278 = value
_0x2BC3.HitboxSize = value
if not _0xA563 then
_0x0C5E()
end
end)
_0x4FAB.RenderStepped:Connect(function()
if not _0xD478 then return end
_0x765B(string.char(72,105,116,98,111,120,69,120,116,101,110,100,101,114,82,101,110,100,101,114,83,116,101,112), function()
local _0x123F = _0x6C4B:ClampNumber(_0x3278, 1, 200, 12)
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 and plr.Character then
local _0xE72E = plr.Character:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
local _0xAAF8 = plr.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if _0xAAF8 and _0xE72E and _0xE72E.Health > 0 then
_0xAAF8.Size = Vector3.new(_0x123F, _0x123F, _0x123F)
_0xAAF8.Transparency = 0.78
_0xAAF8.BrickColor = BrickColor.new(string.char(82,101,97,108,108,121,32,114,101,100))
_0xAAF8.Material = Enum.Material.Neon
_0xAAF8.CanCollide = false
end
end
end
end)
end)
_0xB8FD(_0x9EF0, _0x5636.murdMassHead)
local _0x5D24 = 0
local function _0x4EB4()
_0x765B(string.char(80,117,108,108,80,108,97,121,101,114,115,65,99,116,105,111,110), function()
local _0x7669 = _0x1DD4.Character
if not _0x7669 then return end
local _0xE9C7 = _0x7669:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if not _0xE9C7 then return end
local _0x9F77 = _0x7669:FindFirstChild(string.char(75,110,105,102,101)) or _0x1DD4.Backpack:FindFirstChild(string.char(75,110,105,102,101))
if not _0x9F77 then return end
if _0x9F77.Parent ~= _0x7669 then _0x9F77.Parent = _0x7669 end
local _0x8C6E = os.clock()
if (_0x8C6E - _0x5D24) >= 0.25 then
_0x5D24 = _0x8C6E
pcall(function() _0x9F77:Activate() end)
end
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 and plr.Character then
local _0xE72E = plr.Character:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
local _0xC434 = plr.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if _0xE72E and _0xC434 and _0xE72E.Health > 0 then
_0xC434.AssemblyLinearVelocity = Vector3.zero
_0xC434.CFrame = _0xE9C7.CFrame * CFrame.new(0, 0, -2.8)
if firetouchinterest then
local _0x7D4B = _0x9F77:FindFirstChild(string.char(72,97,110,100,108,101))
if _0x7D4B and _0x7D4B:IsA(string.char(66,97,115,101,80,97,114,116)) then
pcall(function()
firetouchinterest(_0x7D4B, _0xC434, 0)
firetouchinterest(_0x7D4B, _0xC434, 1)
end)
end
end
end
end
end
end)
end
local _0xD145 = false
_0x9FB1(_0x9EF0, _0x5636.murdKillAll, false, function(_0xA563)
if _0xA563 then _0x4EB4() end
end)
_0x9FB1(_0x9EF0, _0x5636.murdAutoKill, false, function(_0xA563)
_0xD145 = _0xA563
end)
_0x4FAB.RenderStepped:Connect(function()
if not _0xD145 then return end
_0x765B(string.char(65,117,116,111,75,105,108,108,82,101,110,100,101,114,83,116,101,112), function()
local _0x7669 = _0x1DD4.Character
if not _0x7669 then return end
local _0x9F77 = _0x7669:FindFirstChild(string.char(75,110,105,102,101)) or _0x1DD4.Backpack:FindFirstChild(string.char(75,110,105,102,101))
if _0x9F77 then _0x4EB4() end
end)
end)local _0x5E67 = _0xED45(_0x5636.tabTeleport)
_0xB8FD(_0x5E67, _0x5636.tpHead)
local function _0x32D4()
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if _0x3BAB(plr) ==string.char(71,117,110)then return plr end
end
end
local function _0x4DB9()
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if _0x3BAB(plr) ==string.char(75,110,105,102,101)then return plr end
end
end
local function _0x283E(plr)
_0x765B(string.char(84,101,108,101,112,111,114,116,84,111,80,108,97,121,101,114), function()
if plr and plr.Character and plr.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) then
local _0xED99 = _0x1DD4.Character
if _0xED99 and _0xED99:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) then
_0xED99.HumanoidRootPart.CFrame = plr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
end
end
end)
end
_0xE539(_0x5E67, _0x5636.tpSheriff, function()
local _0x540F = _0x32D4()
if _0x540F then _0x283E(_0x540F) else _0xB85A(string.char(87,65,82,78,73,78,71),string.char(226,154,160,239,184,143,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,153,224,184,178,224,184,162,224,184,173,224,184,179,224,185,128,224,184,160,224,184,173),string.char(87,65,82,78,73,78,71)) end
end)
_0xE539(_0x5E67, _0x5636.tpMurder, function()
local _0x4867 = _0x4DB9()
if _0x4867 then _0x283E(_0x4867) else _0xB85A(string.char(87,65,82,78,73,78,71),string.char(226,154,160,239,184,143,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,184,134,224,184,178,224,184,149,224,184,129,224,184,163),string.char(87,65,82,78,73,78,71)) end
end)
_0xB8FD(_0x5E67, _0x5636.tpFriendHead)
local _0x797F = nil
local function _0x8B84()
local _0x1BCC = {}
for _, plr in ipairs(_0x38AA:GetPlayers()) do
if plr ~= _0x1DD4 then table.insert(_0x1BCC, plr.Name) end
end
return _0x1BCC
end
local _0xF8FB = _0x1153(_0x5E67, _0x5636.tpDropdown, _0x8B84(),string.char(78,111,110,101), function(value)
_0x797F = value
end)
_0xE539(_0x5E67, _0x5636.tpButton, function()
if not _0x797F then return end
_0x765B(string.char(84,101,108,101,112,111,114,116,84,111,68,114,111,112,100,111,119,110,80,108,97,121,101,114), function()
local _0x13B9 = _0x38AA:FindFirstChild(_0x797F)
if _0x13B9 and _0x13B9.Character and _0x13B9.Character:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) then
local _0xED99 = _0x1DD4.Character
if _0xED99 and _0xED99:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)) then
_0xED99.HumanoidRootPart.CFrame = _0x13B9.Character.HumanoidRootPart.CFrame + Vector3.new(2, 0, 0)
end
end
end)
end)
_0x38AA.PlayerAdded:Connect(function() _0xF8FB:Refresh(_0x8B84()) end)
_0x38AA.PlayerRemoving:Connect(function() _0xF8FB:Refresh(_0x8B84()) end)local _0x8855 = _0xED45(_0x5636.tabFarm)
_0xB8FD(_0x8855, _0x5636.farmHead)
_0x0D22(_0x8855, _0x5636.farmWarnTitle, _0x5636.farmWarnDesc)
local _0xFA59 = false
local _0xFB05 = false
local _0x0AE5 =string.char(224,184,155,224,184,129,224,184,149,224,184,180)local _0x4EA6 = 16
local _0xFB41 = {}
local _0x3F3A = false
_0x103F(_0x8855, _0x5636.farmSpeed, 1, 26, 16, function(v)
_0x4EA6 = v
_0x2BC3.FlySpeed = v
end)
_0x1153(_0x8855, _0x5636.farmMode, {string.char(224,184,155,224,184,129,224,184,149,224,184,180),string.char(224,184,153,224,184,173,224,184,153,224,184,132,224,184,167,224,185,136,224,184,179)},string.char(224,184,155,224,184,129,224,184,149,224,184,180), function(v)
_0x0AE5 = v
_0x2BC3.FlyMode = v
end)
_0x9FB1(_0x8855, _0x5636.farmReset, false, function(v) _0xFB05 = v end)
local function _0xCAF4()
return _0x1DD4.Character or _0x1DD4.CharacterAdded:Wait()
end
local function _0x0902(_0x7669)
task.spawn(function()
_0xDEC3(string.char(70,97,114,109,78,111,99,108,105,112,76,111,111,112), function()
while _0xFA59 and _0x6C4B:IsLiveInstance(_0x7669) do
for _, v in ipairs(_0x7669:GetDescendants()) do
if v:IsA(string.char(66,97,115,101,80,97,114,116)) then v.CanCollide = false end
end
_0x4FAB.Stepped:Wait()
end
end)
end)
end
local function _0x1448()
_0x765B(string.char(70,97,114,109,82,101,115,116,111,114,101,67,104,97,114,97,99,116,101,114), function()
local _0x7669 = _0xCAF4()
local _0xE72E = _0x7669:WaitForChild(string.char(72,117,109,97,110,111,105,100))
local _0xAD7A = _0x7669:WaitForChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
_0xE72E.PlatformStand = false
_0xAD7A.AssemblyLinearVelocity = Vector3.zero
for _, v in ipairs(_0x7669:GetDescendants()) do
if v:IsA(string.char(66,97,115,101,80,97,114,116)) then v.CanCollide = true end
end
end)
end
local function _0x4BA4(_0xE9C7)
if not _0x6C4B:IsLiveInstance(_0xE9C7) then return nil end
local _0xC47B = nil
local _0xCF12 = math.huge
local _0x3BCE = 0
for _, v in ipairs(_0xEE39:GetDescendants()) do
_0x3BCE = _0x3BCE + 1
if v.Name ==string.char(67,111,105,110,95,83,101,114,118,101,114)and v:IsA(string.char(66,97,115,101,80,97,114,116)) and v:FindFirstChild(string.char(84,111,117,99,104,73,110,116,101,114,101,115,116)) and not _0xFB41[v] and not v:GetAttribute(string.char(67,111,108,108,101,99,116,101,100)) then
local _0xA93F = (_0xE9C7.Position - v.Position).Magnitude
if _0xA93F < _0xCF12 then
_0xCF12 = _0xA93F
_0xC47B = v
end
end
if _0x3BCE >= _0x3E82.MaxWorkspaceScanPerTick then
break
end
end
return _0xC47B
end
local function _0xE288(_0x9116)
_0xDEC3(string.char(70,97,114,109,70,108,121,84,111,84,97,114,103,101,116), function()
local _0x7669 = _0xCAF4()
local _0xAD7A = _0x7669:WaitForChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
local _0xE72E = _0x7669:WaitForChild(string.char(72,117,109,97,110,111,105,100))
_0xE72E.PlatformStand = true
local _0xE978 = tick() + 8
local _0xE6BC = _0x6C4B:ClampNumber(_0x4EA6, 1, 26, 16)
while _0xFA59 and _0x6C4B:IsLiveInstance(_0x7669) and _0x6C4B:IsLiveInstance(_0x9116) do
if tick() > _0xE978 then break end
if _0x9116:GetAttribute(string.char(67,111,108,108,101,99,116,101,100)) or not _0x9116:FindFirstChild(string.char(84,111,117,99,104,73,110,116,101,114,101,115,116)) then break end
local _0xBFD2 = _0x9116.Position
if _0x0AE5 ==string.char(224,184,153,224,184,173,224,184,153,224,184,132,224,184,167,224,185,136,224,184,179)then _0xBFD2 = _0xBFD2 - Vector3.new(0, 2.5, 0) end
local _0x3690 = _0xBFD2 - _0xAD7A.Position
local _0x3325 = _0x3690.Magnitude
if _0x3325 < 2.2 then
if firetouchinterest then
pcall(function()
firetouchinterest(_0xAD7A, _0x9116, 0)
firetouchinterest(_0xAD7A, _0x9116, 1)
end)
end
break
end
local _0xA2C4 = _0x3690.Unit
_0xAD7A.AssemblyLinearVelocity = _0xA2C4 * _0xE6BC
local _0xD534 = CFrame.new(_0xAD7A.Position, _0xBFD2)
if _0x0AE5 ==string.char(224,184,153,224,184,173,224,184,153,224,184,132,224,184,167,224,185,136,224,184,179)then
_0xAD7A.CFrame = _0xD534 * CFrame.Angles(math.rad(-90), 0, 0)
else
_0xAD7A.CFrame = _0xD534
end
_0x4FAB.RenderStepped:Wait()
end
if _0x6C4B:IsLiveInstance(_0xAD7A) then
_0xAD7A.AssemblyLinearVelocity = Vector3.zero
end
_0xFB41[_0x9116] = true
_0x3F3A = true
end)
end
_0x9FB1(_0x8855, _0x5636.farmToggle, false, function(_0xA563)
_0xFA59 = _0xA563
_0xFB41 = {}
_0x3F3A = false
if not _0xA563 then
_0x1448()
return
end
local _0x7669 = _0xCAF4()
_0x0902(_0x7669)
task.spawn(function()
while _0xFA59 do
local _0xEE8E = _0xDEC3(string.char(67,104,114,105,115,116,109,97,115,70,97,114,109,67,121,99,108,101), function()
local _0x869B = _0xCAF4()
local _0xE9C7 = _0x869B:WaitForChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116), 5)
if not _0xE9C7 then return end
local _0xE45B = _0x4BA4(_0xE9C7)
if _0xE45B then
_0xE288(_0xE45B)
else
if _0xFB05 and _0x3F3A then
if _0x869B then _0x869B:BreakJoints() end
task.wait(2)
_0x3F3A = false
end
task.wait(0.1)
end
end)
if not _0xEE8E then task.wait(0.5) end
end
end)
end)
_0xB8FD(_0x8855, _0x5636.farmSecHead)
local _0x986A = true
_0x9FB1(_0x8855, _0x5636.farmAntiAfk, true, function(_0xA563)
_0x986A = _0xA563
end)_0x2679:SpawnOnce(string.char(65,110,116,105,65,102,107,76,111,111,112), 60, function()
if not _0x986A then return end
_0x765B(string.char(65,110,116,105,65,102,107,80,117,108,115,101), function()
local _0x3A9A = game:GetService(string.char(86,105,114,116,117,97,108,85,115,101,114))
_0x3A9A:Button2Down(Vector2.new(0, 0), _0xCFD2.CFrame)
task.wait(1)
_0x3A9A:Button2Up(Vector2.new(0, 0), _0xCFD2.CFrame)
end)
end)local _0xF390 = _0xED45(_0x5636.tabUpdate)
_0xB8FD(_0xF390, _0x5636.upHead)
_0x0D22(_0xF390, _0x5636.up1Title, _0x5636.up1Desc)
_0x0D22(_0xF390, _0x5636.up2Title, _0x5636.up2Desc)
_0x0D22(_0xF390, _0x5636.up3Title, _0x5636.up3Desc)local _0xA89D = _0xED45(_0x5636.tabConfig)
_0xB8FD(_0xA89D, _0x5636.cfgHead)
_0xE539(_0xA89D, _0x5636.cfgSave, function()
_0xFB5D()
_0xB85A(string.char(83,85,67,67,69,83,83),string.char(239,191,189,239,191,189,32,224,184,154,224,184,177,224,184,153,224,184,151,224,184,182,224,184,129,224,184,129,224,184,178,224,184,163,224,184,149,224,184,177,224,185,137,224,184,135,224,184,132,224,185,136,224,184,178,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33),string.char(83,85,67,67,69,83,83))
end)
_0xE539(_0xA89D, _0x5636.cfgReset, function()
_0x765B(string.char(82,101,115,101,116,67,111,110,102,105,103,70,105,108,101), function()
if delfile and isfile(_0x0C6B) then delfile(_0x0C6B) end
_0x6746:Invalidate(nil)
_0xD8E9:Info(string.char(67,111,110,102,105,103),string.char(82,101,115,101,116,32,99,111,110,102,105,103,117,114,97,116,105,111,110,32,102,105,108,101))
end)
_0xB85A(string.char(87,65,82,78,73,78,71),string.char(226,153,187,239,184,143,32,224,184,163,224,184,181,224,185,128,224,184,139,224,185,135,224,184,149,224,184,132,224,185,136,224,184,178,224,185,128,224,184,163,224,184,180,224,185,136,224,184,161,224,184,149,224,185,137,224,184,153,224,184,170,224,184,179,224,185,128,224,184,163,224,185,135,224,184,136,33),string.char(87,65,82,78,73,78,71))
end)local _0xDD10 = _0xED45(_0x5636.tabGuide)
_0xB8FD(_0xDD10, _0x5636.guHead)
_0x0D22(_0xDD10, _0x5636.gu1Title, _0x5636.gu1Desc)
_0x0D22(_0xDD10, _0x5636.gu2Title, _0x5636.gu2Desc)
_0x0D22(_0xDD10, _0x5636.gu3Title, _0x5636.gu3Desc)
_0x1071[_0x5636.tabMain].Visible = true
_0xC6B6[_0x5636.tabMain].BackgroundColor3 = Color3.fromRGB(255, 140, 0)
_0xC6B6[_0x5636.tabMain].TextColor3 = Color3.fromRGB(15, 10, 20)
_0x02B9.Visible = truelocal _0xD001 = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
Name =string.char(77,101,114,105,100,105,97,110,83,116,97,116,115,87,105,100,103,101,116),
BackgroundColor3 = _0x8262.panel,
BackgroundTransparency = 0.14,
Position = UDim2.new(0.76, 0, 0.08, 0),
Size = UDim2.fromOffset(182, 34),
Font = Enum.Font.GothamBold,
Text =string.char(226,156,191,32,224,184,155,224,184,180,224,184,135,58,32,48,32,109,115,32,124,32,70,80,83,58,32,48),
TextColor3 = _0x8262.cyan,
TextSize = 11,
Active = true,
Draggable = true,
ZIndex = 25,
}, _0x2619)
_0x9F36(_0xD001, 12)
_0x6F59(_0xD001, _0x8262.pink, 1.5, 0.2)
_0x2679:SpawnOnce(string.char(83,116,97,116,115,87,105,100,103,101,116,85,112,100,97,116,101,114), 0.25, function()
_0x765B(string.char(83,116,97,116,115,87,105,100,103,101,116,84,105,99,107), function()
local _0xBCCC = 0
pcall(function() _0xBCCC = math.floor(_0x1DD4:GetNetworkPing() * 1000) end)
_0xD001.Text = string.format(string.char(226,156,191,32,224,184,155,224,184,180,224,184,135,58,32,37,100,32,109,115,32,124,32,70,80,83,58,32,37,100), _0xBCCC, _0xDBCF)
end)
end)local _0xF6BF = _0xF5B5(string.char(83,99,114,101,101,110,71,117,105), {
Name =string.char(77,101,114,105,100,105,97,110,84,111,103,103,108,101,72,117,98,71,117,105),
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
DisplayOrder = 130,
}, nil)
_0x31B2(_0xF6BF)
local _0xA5C2 = _0xF5B5(string.char(84,101,120,116,66,117,116,116,111,110), {
Name =string.char(72,117,98,70,108,111,97,116,66,116,110),
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 22, 1, -22),
Size = UDim2.fromOffset(176, 48),
BackgroundColor3 = Color3.new(1, 1, 1),
Font = Enum.Font.GothamBold,
Text =string.char(239,191,189,239,191,189,32,43,32,77,101,114,105,100,105,97,110,32,72,117,98),
TextColor3 = Color3.new(1, 1, 1),
TextSize = 12,
AutoButtonColor = false,
Active = true,
Draggable = true,
ZIndex = 200,
Visible = false,
}, _0xF6BF)
_0x9F36(_0xA5C2, 16)
_0xF199(_0xA5C2, _0x8262.pink, _0x8262.purple, 45)
_0x6F59(_0xA5C2, _0x8262.cyan, 2, 0.1)
local function _0xBD58(show)
_0xD030 = show and true or false
if _0xD030 then
_0x7C16 = false
_0x3F14.Text =string.char(226,128,148)_0xAFCD.Visible = true
_0xD244.Visible = true
_0x02B9.Visible = true
_0x02B9.Size = UDim2.fromOffset(_0xE4D4.X, _0xE4D4.Y)
_0x0378.Scale = 0.85
_0x294A(_0x0378, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
_0x294A(_0x02B9, 0.25, { BackgroundTransparency = 0.05 })
_0xA5C2.Visible = false
else
_0x294A(_0x0378, 0.2, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
_0x294A(_0x02B9, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
task.delay(0.2, function()
if not _0xD030 then
_0x02B9.Visible = false
_0xA5C2.Visible = true
end
end)
end
end
_0x3F14.MouseButton1Click:Connect(function()
_0x7C16 = not _0x7C16
_0x3F14.Text = _0x7C16 andstring.char(226,150,162)orstring.char(226,128,148)_0xAFCD.Visible = not _0x7C16
_0xD244.Visible = not _0x7C16
_0x294A(_0x02B9, 0.3, {
Size = UDim2.fromOffset(_0xE4D4.X, _0x7C16 and _0x1B52 or _0xE4D4.Y)
})
end)
_0xA5C2.MouseButton1Click:Connect(function()
_0xBD58(true)
_0xB85A(string.char(83,85,67,67,69,83,83), _0x5636.showUIToast,string.char(83,85,67,67,69,83,83))
end)
_0xF734.MouseButton1Click:Connect(function()
_0xBD58(false)
_0xB85A(string.char(87,65,82,78,73,78,71), _0x5636.hideUIToast,string.char(87,65,82,78,73,78,71))
end)
_0xADE1.InputBegan:Connect(function(input, processed)
if processed then return end
if input.KeyCode == Enum.KeyCode.RightShift then
_0xBD58(not _0xD030)
end
end)
_0xD8E9:Info(string.char(66,111,111,116,115,116,114,97,112),string.char(77,69,82,73,68,73,65,78,32,72,85,66,58,32,83,97,107,117,114,97,32,49,48,45,76,97,121,101,114,32,85,73,32,43,32,86,52,46,57,32,65,112,101,120,32,76,111,97,100,101,100,32,83,117,99,99,101,115,115,102,117,108,108,121,33))
print(string.char(77,69,82,73,68,73,65,78,32,72,85,66,58,32,83,97,107,117,114,97,32,49,48,45,76,97,121,101,114,32,85,73,32,43,32,86,52,46,57,32,65,112,101,120,32,76,111,97,100,101,100,32,83,117,99,99,101,115,115,102,117,108,108,121,33))
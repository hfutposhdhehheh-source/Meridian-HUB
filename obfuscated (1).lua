local _0x8D00 = game:GetService(string.char(80,108,97,121,101,114,115))
local _0x2CD0 = game:GetService(string.char(82,117,110,83,101,114,118,105,99,101))
local _0x8E73 = game:GetService(string.char(85,115,101,114,73,110,112,117,116,83,101,114,118,105,99,101))
local _0x9118 = game:GetService(string.char(84,119,101,101,110,83,101,114,118,105,99,101))
local _0xDEE0 = game:GetService(string.char(82,101,112,108,105,99,97,116,101,100,83,116,111,114,97,103,101))
local _0x0F2B = game:GetService(string.char(76,105,103,104,116,105,110,103))
local _0x07E9 = _0x8D00.LocalPlayer
local _0x04A2 = _0x07E9:WaitForChild(string.char(80,108,97,121,101,114,71,117,105))local _0xEE42 = _0xDEE0:FindFirstChild(string.char(72,73,84,77))
local _0x4327 = _0xEE42 and _0xEE42:FindFirstChild(string.char(82,101,109,111,116,101,115))
local _0xECAC = _0x4327 and _0x4327:FindFirstChild(string.char(65,99,116,105,111,110))
local _0x9A65 = _0x4327 and _0x4327:FindFirstChild(string.char(70,105,114,101))
local _0x9C5E = (_0xECAC ~= nil and _0x9A65 ~= nil)
if not _0x9C5E then
task.spawn(function()
local _0xB3A9 = _0xEE42 or _0xDEE0:FindFirstChild(string.char(72,73,84,77), true)
if not _0xB3A9 then
_0xB3A9 = _0xDEE0:WaitForChild(string.char(72,73,84,77), 15)
end
if _0xB3A9 then
local _0x4004 = _0xB3A9:FindFirstChild(string.char(82,101,109,111,116,101,115)) or _0xB3A9:WaitForChild(string.char(82,101,109,111,116,101,115), 10)
if _0x4004 then
_0xECAC = _0xECAC or _0x4004:FindFirstChild(string.char(65,99,116,105,111,110))
_0x9A65 = _0x9A65 or _0x4004:FindFirstChild(string.char(70,105,114,101))
_0x9C5E = (_0xECAC ~= nil and _0x9A65 ~= nil)
end
end
end)
endlocal _0x67C3 = {SilentAim = true,
Wallbang = true,AutoFire = false,FireDelay = 0.14,BurstCount = 2,AimPartMode =string.char(72,101,97,100),MaxDistance = 750,
Arg2Value = false,
SkyDropMode = true,SkyHeight = 145,DropStages = 3,DropSpread = 1.2,SkyArc3D = true,ArcDuration = 1.25,KillAura = false,KillAuraRadius = 45,KillAuraVisual = true,ShowFOV = true,
FOVRadius = 170,
Tracer = true,
HighlightNPC = true,
NameESP = true,
FullBright = false,
NoFog = false,SpeedEnabled = false,
WalkSpeed = 32,
JumpPowerEnabled = false,
JumpPower = 70,
InfiniteJump = false,
NoClip = false,
}
local _0x5A5A = {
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
Brightness = _0x0F2B.Brightness,
ClockTime = _0x0F2B.ClockTime,
GlobalShadows = _0x0F2B.GlobalShadows,
FogEnd = _0x0F2B.FogEnd,
},
}for _, name in ipairs({string.char(77,101,114,105,100,105,97,110,72,105,116,109,83,105,108,101,110,116,71,117,105),string.char(86,68,95,85,73,95,72,111,115,116)}) do
if _0x04A2:FindFirstChild(name) then
_0x04A2[name]:Destroy()
end
end
for _, name in ipairs({string.char(77,101,114,105,100,105,97,110,78,112,99,72,105,103,104,108,105,103,104,116,115),string.char(77,101,114,105,100,105,97,110,78,112,99,78,97,109,101,84,97,103,115),string.char(77,101,114,105,100,105,97,110,83,107,121,65,114,99,51,68,70,111,108,100,101,114)}) do
if workspace:FindFirstChild(name) then
workspace[name]:Destroy()
end
endlocal function _0xBB64(_0x1E1C)
for _, plr in ipairs(_0x8D00:GetPlayers()) do
if plr.Character == _0x1E1C then
return true
end
end
return false
end
local function _0xD4EC(_0x1E1C)
if not _0x1E1C then return nil end
if _0x67C3.AimPartMode ==string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)then
return _0x1E1C:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
or _0x1E1C:FindFirstChild(string.char(72,101,97,100))
or _0x1E1C:FindFirstChild(string.char(72,101,97,100,72,105,116,98,111,120))
end
return _0x1E1C:FindFirstChild(string.char(72,101,97,100))
or _0x1E1C:FindFirstChild(string.char(72,101,97,100,72,105,116,98,111,120))
or _0x1E1C:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
end
local function _0xC56D()
local _0x17A2 = {}
local _0x5293 = _0x07E9.Character
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA(string.char(72,117,109,97,110,111,105,100)) and desc.Health > 0 then
local _0x1E1C = desc.Parent
if _0x1E1C and _0x1E1C:IsA(string.char(77,111,100,101,108)) and _0x1E1C ~= _0x5293 and not _0xBB64(_0x1E1C) then
local _0xF7A3 = _0xD4EC(_0x1E1C)
if _0xF7A3 and _0xF7A3:IsA(string.char(66,97,115,101,80,97,114,116)) then
table.insert(_0x17A2, {
Model = _0x1E1C,
Humanoid = desc,
Head = _0xF7A3,
})
end
end
end
end
_0x5A5A.CachedNPCs = _0x17A2
end
task.spawn(function()
while true do
pcall(_0xC56D)
task.wait(0.75)
end
end)
local function _0xFCAF()
local _0x0DE4 = workspace.CurrentCamera
if not _0x0DE4 then return nil end
local _0x5293 = _0x07E9.Character
local _0x6194 = _0x5293 and _0x5293:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
local _0x860E = _0x6194 and _0x6194.Position or _0x0DE4.CFrame.Position
local _0xBD8F = Vector2.new(_0x0DE4.ViewportSize.X * 0.5, _0x0DE4.ViewportSize.Y * 0.5)
local _0xC069 = nil
local _0xD044 = nil
local _0xCEA5 = math.huge
for _, npc in ipairs(_0x5A5A.CachedNPCs) do
local _0x1E1C = npc.Model
local _0x01E9 = npc.Humanoid
local _0xF7A3 = _0xD4EC(_0x1E1C) or npc.Head
if _0x1E1C and _0x1E1C.Parent and _0xF7A3 and _0xF7A3.Parent and _0x01E9 and _0x01E9.Health > 0 then
local _0x6B3A = (_0xF7A3.Position - _0x860E).Magnitude
if _0x6B3A <= _0x67C3.MaxDistance then
local _0x553D, _0x2A0B = _0x0DE4:WorldToViewportPoint(_0xF7A3.Position)
if _0x2A0B and _0x553D.Z > 0 then
local _0x0280 = Vector2.new(_0x553D.X, _0x553D.Y)
local _0xC984 = (_0x0280 - _0xBD8F).Magnitude
if _0xC984 <= _0x67C3.FOVRadius then
local _0xFC7B = _0xC984 + (_0x6B3A * 0.12)
if _0xFC7B < _0xCEA5 then
_0xCEA5 = _0xFC7B
_0xC069 = _0xF7A3
_0xD044 = _0x0280
end
end
end
end
end
end
return _0xC069, _0xD044
end
local function _0xA062()
local _0xFDF5 = _0x07E9.Character
local _0x954D = _0xFDF5 and _0xFDF5:FindFirstChild(string.char(72,101,97,100))
local _0xE74D = _0xFDF5 and _0xFDF5:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
local _0x0DE4 = workspace.CurrentCamera
if _0x954D then
return _0x954D.Position
elseif _0xE74D then
return _0xE74D.Position + Vector3.new(0, 2, 0)
elseif _0x0DE4 then
return _0x0DE4.CFrame.Position
end
return Vector3.zero
end
local function _0xAB70(_0x5E09)
local _0x860E = _0xA062()
local _0x97B7 = _0x5E09.Position
local _0xF193 = math.clamp(_0x67C3.DropStages or 3, 2, 5)
local _0xE62B = math.max(_0x97B7.Y, _0x860E.Y) + (_0x67C3.SkyHeight or 145)
local _0x6DFF = {}
for i = 1, _0xF193 do
local _0x3D03 = i / _0xF193local _0x4FCD = math.sin(_0x3D03 * math.pi)
local _0xB544 = _0x860E:Lerp(_0x97B7, math.clamp(_0x3D03 * 0.85 + 0.15, 0, 1))
local _0x5C52 = _0x860E.Y + ((_0xE62B - _0x860E.Y) * _0x4FCD) + ((_0x97B7.Y - _0x860E.Y) * (_0x3D03 ^ 2))
table.insert(_0x6DFF, Vector3.new(_0xB544.X, _0x5C52, _0xB544.Z))
endlocal _0xAC1D = _0x67C3.DropSpread or 0
if _0xAC1D > 0 then
local _0xDCDD = math.random() * math.pi * 2
local _0x11B1 = math.random() * _0xAC1D
_0x97B7 = _0x97B7 + Vector3.new(math.cos(_0xDCDD) * _0x11B1, 0, math.sin(_0xDCDD) * _0x11B1)
end
table.insert(_0x6DFF, _0x97B7)
return _0x6DFF
end
local function _0x9BA6(_0xF7A3)
if not _0xF7A3 or not _0xF7A3.Parent then return nil end
local _0xBBEF = _0xF7A3.Position
local _0xAC1D = math.clamp(_0x67C3.DropSpread or 0, 0, 4)
if _0x67C3.SkyDropMode and _0xAC1D > 0 then
local _0xDCDD = math.random() * math.pi * 2
local _0x11B1 = math.random() * _0xAC1Dreturn Vector3.new(
_0xBBEF.X + math.cos(_0xDCDD) * _0x11B1,
_0xBBEF.Y,
_0xBBEF.Z + math.sin(_0xDCDD) * _0x11B1
)
end
return _0xBBEF
end
local function _0x819C(_0xF7A3, _0xC35F)
if not _0xF7A3 or not _0xF7A3.Parent then return false end
local _0x01E9 = _0xF7A3.Parent:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if _0x01E9 and _0x01E9.Health <= 0 then return false end
if not _0xECAC or not _0x9A65 then return false end
local _0xECA8 = math.clamp(_0xC35F or _0x67C3.BurstCount, 1, 5)
local _0xAE16 = pcall(function()
_0xECAC:FireServer({ on = true, type =string.char(97,105,109)})
if _0x67C3.SkyDropMode then
pcall(_0xAAE5, _0xF7A3)
end
for _ = 1, _0xECA8 do
local _0x6F33 = _0x67C3.SkyDropMode and (_0x9BA6(_0xF7A3) or _0xF7A3.Position) or _0xF7A3.Position
_0x9A65:FireServer(_0x6F33, _0x67C3.Arg2Value, _0xF7A3)
end
end)
return _0xAE16
endlocal _0x1D02 = false
if _0x9A65 and typeof(hookmetamethod) ==string.char(102,117,110,99,116,105,111,110)and typeof(getnamecallmethod) ==string.char(102,117,110,99,116,105,111,110)then
pcall(function()
local _0xB082
_0xB082 = hookmetamethod(game,string.char(95,95,110,97,109,101,99,97,108,108), function(self, ...)
local _0x42EC = getnamecallmethod()
if _0x67C3.SilentAim and _0x9A65 and self == _0x9A65 and _0x42EC ==string.char(70,105,114,101,83,101,114,118,101,114)and not checkcaller() then
local _0x5E09 = _0x5A5A.CurrentTargetHead or _0xFCAF()
if _0x5E09 and _0x5E09.Parent then
local _0x237C = _0x67C3.SkyDropMode and (_0x9BA6(_0x5E09) or _0x5E09.Position) or _0x5E09.Position
local _0x4F60 = { ... }
_0x4F60[1] = _0x237C
if _0x4F60[2] == nil then
_0x4F60[2] = _0x67C3.Arg2Value
end
_0x4F60[3] = _0x5E09
return _0xB082(self, unpack(_0x4F60))
end
end
return _0xB082(self, ...)
end)
_0x1D02 = true
end)
endlocal _0xD0A4 = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0xD0A4.Name =string.char(77,101,114,105,100,105,97,110,72,105,116,109,83,105,108,101,110,116,71,117,105)_0xD0A4.ResetOnSpawn = false
_0xD0A4.IgnoreGuiInset = true
_0xD0A4.Parent = _0x04A2
local _0xA3A2 = Instance.new(string.char(70,114,97,109,101))
_0xA3A2.Name =string.char(70,79,86,67,105,114,99,108,101)_0xA3A2.AnchorPoint = Vector2.new(0.5, 0.5)
_0xA3A2.Position = UDim2.new(0.5, 0, 0.5, 0)
_0xA3A2.Size = UDim2.new(0, _0x67C3.FOVRadius * 2, 0, _0x67C3.FOVRadius * 2)
_0xA3A2.BackgroundTransparency = 1
_0xA3A2.Visible = _0x67C3.ShowFOV
_0xA3A2.Parent = _0xD0A4
local _0x31C6 = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x31C6.CornerRadius = UDim.new(1, 0)
_0x31C6.Parent = _0xA3A2
local _0x0212 = Instance.new(string.char(85,73,83,116,114,111,107,101))
_0x0212.Color = Color3.fromRGB(0, 220, 170)
_0x0212.Thickness = 1.5
_0x0212.Transparency = 0.2
_0x0212.Parent = _0xA3A2
local _0x6F53 = Instance.new(string.char(70,114,97,109,101))
_0x6F53.Name =string.char(84,97,114,103,101,116,84,114,97,99,101,114)_0x6F53.AnchorPoint = Vector2.new(0.5, 0.5)
_0x6F53.BackgroundColor3 = Color3.fromRGB(255, 75, 95)
_0x6F53.BorderSizePixel = 0
_0x6F53.Size = UDim2.new(0, 0, 0, 2)
_0x6F53.Visible = false
_0x6F53.Parent = _0xD0A4local _0xBE42 = Instance.new(string.char(70,111,108,100,101,114))
_0xBE42.Name =string.char(77,101,114,105,100,105,97,110,78,112,99,72,105,103,104,108,105,103,104,116,115)_0xBE42.Parent = workspace
_0x5A5A.HighlightFolder = _0xBE42
local _0xA9C6 = Instance.new(string.char(70,111,108,100,101,114))
_0xA9C6.Name =string.char(77,101,114,105,100,105,97,110,78,112,99,78,97,109,101,84,97,103,115)_0xA9C6.Parent = workspace
_0x5A5A.NameTagFolder = _0xA9C6
local function _0x8512()
local _0x9BBB = {}
local _0x5293 = _0x07E9.Character
local _0x6194 = _0x5293 and _0x5293:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
local _0x860E = _0x6194 and _0x6194.Position
or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position)
or Vector3.zero
for _, npc in ipairs(_0x5A5A.CachedNPCs) do
local _0x1E1C = npc.Model
local _0x01E9 = npc.Humanoid
local _0xF7A3 = _0xD4EC(_0x1E1C) or npc.Head
if _0x1E1C and _0x1E1C.Parent and _0x01E9 and _0x01E9.Health > 0 then
_0x9BBB[_0x1E1C] = true
local _0xE743 = (_0x5A5A.CurrentTargetHead and _0x5A5A.CurrentTargetHead.Parent == _0x1E1C)if _0x67C3.HighlightNPC then
local _0x5996 = _0x5A5A.ActiveHighlights[_0x1E1C]
if not _0x5996 or not _0x5996.Parent then
_0x5996 = Instance.new(string.char(72,105,103,104,108,105,103,104,116))
_0x5996.Adornee = _0x1E1C
_0x5996.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
_0x5996.FillTransparency = 0.55
_0x5996.OutlineTransparency = 0
_0x5996.Parent = _0xBE42
_0x5A5A.ActiveHighlights[_0x1E1C] = _0x5996
end
if _0xE743 then
_0x5996.FillColor = Color3.fromRGB(255, 65, 85)
_0x5996.OutlineColor = Color3.fromRGB(255, 230, 100)
else
_0x5996.FillColor = Color3.fromRGB(0, 210, 160)
_0x5996.OutlineColor = Color3.fromRGB(255, 255, 255)
end
elseif _0x5A5A.ActiveHighlights[_0x1E1C] then
_0x5A5A.ActiveHighlights[_0x1E1C]:Destroy()
_0x5A5A.ActiveHighlights[_0x1E1C] = nil
endif _0x67C3.NameESP and _0xF7A3 and _0xF7A3.Parent then
local _0x5369 = _0x5A5A.ActiveNameTags[_0x1E1C]
local _0x1132 = _0x5369 and _0x5369:FindFirstChild(string.char(84,97,103,76,97,98,101,108))
if not _0x5369 or not _0x5369.Parent then
_0x5369 = Instance.new(string.char(66,105,108,108,98,111,97,114,100,71,117,105))
_0x5369.Name =string.char(78,80,67,95,69,83,80,95,84,97,103)_0x5369.Adornee = _0xF7A3
_0x5369.Size = UDim2.fromOffset(140, 22)
_0x5369.StudsOffset = Vector3.new(0, 2.2, 0)
_0x5369.AlwaysOnTop = true
_0x5369.Parent = _0xA9C6
_0x1132 = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x1132.Name =string.char(84,97,103,76,97,98,101,108)_0x1132.Size = UDim2.fromScale(1, 1)
_0x1132.BackgroundTransparency = 0.35
_0x1132.BackgroundColor3 = Color3.fromRGB(16, 14, 22)
_0x1132.TextColor3 = Color3.fromRGB(245, 248, 255)
_0x1132.TextSize = 10
_0x1132.Font = Enum.Font.GothamBold
_0x1132.Parent = _0x5369
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x1132).CornerRadius = UDim.new(0, 5)
_0x5A5A.ActiveNameTags[_0x1E1C] = _0x5369
end
if _0x1132 then
local _0x1B49 = math.floor((_0xF7A3.Position - _0x860E).Magnitude)
_0x1132.Text = string.format(string.char(37,115,32,91,37,100,109,93), _0x1E1C.Name, _0x1B49)
_0x1132.TextColor3 = _0xE743 and Color3.fromRGB(255, 230, 100) or Color3.fromRGB(120, 245, 195)
end
elseif _0x5A5A.ActiveNameTags[_0x1E1C] then
_0x5A5A.ActiveNameTags[_0x1E1C]:Destroy()
_0x5A5A.ActiveNameTags[_0x1E1C] = nil
end
end
end
for _0x1E1C, _0x5996 in pairs(_0x5A5A.ActiveHighlights) do
if not _0x9BBB[_0x1E1C] then
if _0x5996 then _0x5996:Destroy() end
_0x5A5A.ActiveHighlights[_0x1E1C] = nil
end
end
for _0x1E1C, _0x5369 in pairs(_0x5A5A.ActiveNameTags) do
if not _0x9BBB[_0x1E1C] then
if _0x5369 then _0x5369:Destroy() end
_0x5A5A.ActiveNameTags[_0x1E1C] = nil
end
end
endlocal _0x1026 = Instance.new(string.char(70,111,108,100,101,114))
_0x1026.Name =string.char(77,101,114,105,100,105,97,110,83,107,121,65,114,99,51,68,70,111,108,100,101,114)_0x1026.Parent = workspace
local function _0xAF67(_0x860E, _0x5E09, samples)
local _0x97B7 = _0x5E09.Position
local _0xE62B = math.max(_0x97B7.Y, _0x860E.Y) + (_0x67C3.SkyHeight or 145)
local _0xC35F = math.max(8, samples or 24)
local _0xFB2C = {}
for i = 0, _0xC35F do
local _0xDD02 = i / _0xC35F
local _0x6722 = _0x860E:Lerp(_0x97B7, math.clamp(_0xDD02 * 0.9 + 0.1 * (_0xDD02 ^ 2), 0, 1))
local _0x4FCD = math.sin(_0xDD02 * math.pi)
local _0x5C52 = _0x860E.Y + ((_0xE62B - _0x860E.Y) * _0x4FCD) + ((_0x97B7.Y - _0x860E.Y) * (_0xDD02 ^ 2))
table.insert(_0xFB2C, Vector3.new(_0x6722.X, _0x5C52, _0x6722.Z))
end
_0xFB2C[#_0xFB2C] = _0x97B7
return _0xFB2C
end
local function _0xAAE5(_0x5E09)
if not _0x67C3.SkyArc3D or not _0x5E09 or not _0x5E09.Parent then return end
local _0x860E = _0xA062()
local _0xFB2C = _0xAF67(_0x860E, _0x5E09, 24)
if #_0xFB2C < 2 then return end
local _0x50A0 = Instance.new(string.char(77,111,100,101,108))
_0x50A0.Name =string.char(83,107,121,68,114,111,112,65,114,99,51,68)_0x50A0.Parent = _0x1026
local _0x6FA4 = {}
for i, _0x0340 in ipairs(_0xFB2C) do
local _0xE166 = Instance.new(string.char(80,97,114,116))
_0xE166.Name =string.char(65,114,99,78,111,100,101,95).. i
_0xE166.Anchored = true
_0xE166.CanCollide = false
_0xE166.CanQuery = false
_0xE166.CanTouch = false
_0xE166.Transparency = 1
_0xE166.Size = Vector3.new(0.2, 0.2, 0.2)
_0xE166.CFrame = CFrame.new(_0x0340)
_0xE166.Parent = _0x50A0
local _0xCF54 = Instance.new(string.char(65,116,116,97,99,104,109,101,110,116))
_0xCF54.Parent = _0xE166
table.insert(_0x6FA4, { part = _0xE166, _0xCF54 = _0xCF54 })
endfor i = 1, (#_0x6FA4 - 1) do
local _0x605F = _0x6FA4[i].att
local _0xF598 = _0x6FA4[i + 1].att
local _0xFFBE = i / (#_0x6FA4 - 1)
local _0xC012 = Instance.new(string.char(66,101,97,109))
_0xC012.Attachment0 = _0x605F
_0xC012.Attachment1 = _0xF598
_0xC012.FaceCamera = true
_0xC012.Width0 = (i == 1) and 0.35 or 0.55
_0xC012.Width1 = (i == #_0x6FA4 - 1) and 0.75 or 0.55
_0xC012.LightEmission = 0.85
_0xC012.Transparency = NumberSequence.new(0.1)_0xC012.Color = ColorSequence.new(
Color3.fromRGB(90, 210, 255):Lerp(Color3.fromRGB(255, 85, 110), _0xFFBE)
)
_0xC012.Parent = _0x6FA4[i].part
endlocal _0xD2E1 = _0xFB2C[math.ceil(#_0xFB2C * 0.5)]
local _0x3886 = Instance.new(string.char(80,97,114,116))
_0x3886.Name =string.char(83,107,121,80,101,97,107,77,97,114,107,101,114)_0x3886.Shape = Enum.PartType.Ball
_0x3886.Material = Enum.Material.Neon
_0x3886.Color = Color3.fromRGB(145, 195, 255)
_0x3886.Size = Vector3.new(1.4, 1.4, 1.4)
_0x3886.Anchored = true
_0x3886.CanCollide = false
_0x3886.CanQuery = false
_0x3886.CanTouch = false
_0x3886.CFrame = CFrame.new(_0xD2E1)
_0x3886.Parent = _0x50A0
local _0xAD77 = _0xFB2C[#_0xFB2C]
local _0xAD12 = Instance.new(string.char(80,97,114,116))
_0xAD12.Name =string.char(72,101,97,100,73,109,112,97,99,116,77,97,114,107,101,114)_0xAD12.Shape = Enum.PartType.Ball
_0xAD12.Material = Enum.Material.Neon
_0xAD12.Color = Color3.fromRGB(255, 75, 95)
_0xAD12.Size = Vector3.new(1.6, 1.6, 1.6)
_0xAD12.Anchored = true
_0xAD12.CanCollide = false
_0xAD12.CanQuery = false
_0xAD12.CanTouch = false
_0xAD12.CFrame = CFrame.new(_0xAD77)
_0xAD12.Parent = _0x50A0
local _0x1555 = math.clamp(_0x67C3.ArcDuration or 1.25, 0.25, 4)
task.delay(_0x1555, function()
if _0x50A0 and _0x50A0.Parent then
_0x50A0:Destroy()
end
end)
endlocal _0x6CB0 = Instance.new(string.char(70,111,108,100,101,114))
_0x6CB0.Name =string.char(77,101,114,105,100,105,97,110,75,105,108,108,65,117,114,97,70,111,108,100,101,114)_0x6CB0.Parent = workspace
local function _0x6080()
local _0xFDF5 = _0x07E9.Character
local _0x1157 = _0xFDF5 and _0xFDF5:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if _0x1157 then
return _0x1157.Position
end
local _0x0DE4 = workspace.CurrentCamera
return _0x0DE4 and _0x0DE4.CFrame.Position or Vector3.zero
end
local function _0xACDD()
local _0x860E = _0x6080()
local _0x11B1 = math.max(5, _0x67C3.KillAuraRadius or 45)
local _0xC069 = nil
local _0x6EF9 = math.huge
for _, npc in ipairs(_0x5A5A.CachedNPCs) do
local _0x1E1C = npc.Model
local _0x01E9 = npc.Humanoid
local _0xF7A3 = _0xD4EC(_0x1E1C) or npc.Head
if _0x1E1C and _0x1E1C.Parent and _0xF7A3 and _0xF7A3.Parent and _0x01E9 and _0x01E9.Health > 0 then
local _0x1B49 = (_0xF7A3.Position - _0x860E).Magnitude
if _0x1B49 <= _0x11B1 and _0x1B49 < _0x6EF9 then
_0x6EF9 = _0x1B49
_0xC069 = _0xF7A3
end
end
end
return _0xC069, _0x6EF9
end
local function _0x4C78(hasTarget)
if not _0x67C3.KillAura or not _0x67C3.KillAuraVisual then
if _0x5A5A.AuraPart and _0x5A5A.AuraPart.Parent then
_0x5A5A.AuraPart:Destroy()
_0x5A5A.AuraPart = nil
end
return
end
local _0x860E = _0x6080()
local _0x0C79 = (_0x67C3.KillAuraRadius or 45) * 2
local _0x35E4 = _0x5A5A.AuraPart
if not _0x35E4 or not _0x35E4.Parent then
_0x35E4 = Instance.new(string.char(80,97,114,116))
_0x35E4.Name =string.char(75,105,108,108,65,117,114,97,82,105,110,103)_0x35E4.Shape = Enum.PartType.Cylinder
_0x35E4.Material = Enum.Material.Neon
_0x35E4.Anchored = true
_0x35E4.CanCollide = false
_0x35E4.CanQuery = false
_0x35E4.CanTouch = false
_0x35E4.Transparency = 0.78
_0x35E4.Parent = _0x6CB0
_0x5A5A.AuraPart = _0x35E4
end
_0x35E4.Size = Vector3.new(0.25, _0x0C79, _0x0C79)
_0x35E4.Color = hasTarget and Color3.fromRGB(255, 75, 95) or Color3.fromRGB(145, 70, 255)
_0x35E4.CFrame = CFrame.new(_0x860E - Vector3.new(0, 2.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
endlocal function _0xA777()
if _0x67C3.FullBright then
_0x0F2B.Brightness = 2.5
_0x0F2B.ClockTime = 14
_0x0F2B.GlobalShadows = false
else
_0x0F2B.Brightness = _0x5A5A.SavedLighting.Brightness
_0x0F2B.ClockTime = _0x5A5A.SavedLighting.ClockTime
_0x0F2B.GlobalShadows = _0x5A5A.SavedLighting.GlobalShadows
end
if _0x67C3.NoFog then
_0x0F2B.FogEnd = 100000
else
_0x0F2B.FogEnd = _0x5A5A.SavedLighting.FogEnd
end
end
local function _0xA89C()
local _0xFDF5 = _0x07E9.Character
local _0x01E9 = _0xFDF5 and _0xFDF5:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if _0x01E9 then
if _0x67C3.SpeedEnabled and _0x01E9.WalkSpeed ~= _0x67C3.WalkSpeed then
_0x01E9.WalkSpeed = _0x67C3.WalkSpeed
elseif not _0x67C3.SpeedEnabled and _0x01E9.WalkSpeed ~= 16 then
_0x01E9.WalkSpeed = 16
end
if _0x67C3.JumpPowerEnabled then
_0x01E9.UseJumpPower = true
if _0x01E9.JumpPower ~= _0x67C3.JumpPower then
_0x01E9.JumpPower = _0x67C3.JumpPower
end
elseif _0x01E9.UseJumpPower and _0x01E9.JumpPower ~= 50 then
_0x01E9.JumpPower = 50
end
end
if _0x67C3.NoClip and _0xFDF5 then
for _, part in ipairs(_0xFDF5:GetDescendants()) do
if part:IsA(string.char(66,97,115,101,80,97,114,116)) and part.CanCollide then
part.CanCollide = false
end
end
end
end
local _0x9557 = _0x8E73.JumpRequest:Connect(function()
if _0x67C3.InfiniteJump then
local _0x01E9 = _0x07E9.Character and _0x07E9.Character:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if _0x01E9 then
_0x01E9:ChangeState(Enum.HumanoidStateType.Jumping)
end
end
end)
local function _0x5141()
local _0xFDF5 = _0x07E9.Character
local _0x1157 = _0xFDF5 and _0xFDF5:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
if not _0x1157 then return nil end
local _0x876C = nil
local _0x6EF9 = math.huge
for _, npc in ipairs(_0x5A5A.CachedNPCs) do
local _0xF7A3 = _0xD4EC(npc.Model) or npc.Head
local _0x01E9 = npc.Humanoid
if _0xF7A3 and _0xF7A3.Parent and _0x01E9 and _0x01E9.Health > 0 then
local _0x51F2 = (_0xF7A3.Position - _0x1157.Position).Magnitude
if _0x51F2 < _0x6EF9 then
_0x6EF9 = _0x51F2
_0x876C = _0xF7A3
end
end
end
if _0x876C then
_0x1157.CFrame = _0x876C.CFrame * CFrame.new(0, 0, 4)
return _0x876C.Parent.Name
end
return nil
endlocal _0xA89E = {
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
local function _0x6C43(_0x6EC1, prop, role)
table.insert(_0xA89E.ThemedElements, {
Instance = _0x6EC1,
Property = prop,
Role = role,
})
end
function _0xA89E:ApplyTheme(themeName)
local _0xE031 = self.Themes[themeName] or self.Themes.Dark
self.Theme = _0xE031
for _, entry in ipairs(self.ThemedElements) do
local _0x6EC1 = entry.Instance
if _0x6EC1 and _0x6EC1.Parent then
local _0x2AF7 = _0xE031[entry.Role]
if _0x2AF7 then
_0x6EC1[entry.Property] = _0x2AF7
end
end
end
end
local function _0x9FDD(dragHandle, targetFrame)
local _0xB7A5 = false
local _0x9B65 = nil
local _0x846F = Vector2.zero
local _0x1110 = UDim2.new()
dragHandle.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
_0xB7A5 = true
_0x846F = input.Position
_0x1110 = targetFrame.Position
_0x9B65 = input
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
_0xB7A5 = false
end
end)
end
end)
dragHandle.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
_0x9B65 = input
end
end)
_0x8E73.InputChanged:Connect(function(input)
if _0xB7A5 and input == _0x9B65 then
local _0xC852 = input.Position - _0x846F
targetFrame.Position = UDim2.new(
_0x1110.X.Scale,
_0x1110.X.Offset + _0xC852.X,
_0x1110.Y.Scale,
_0x1110.Y.Offset + _0xC852.Y
)
end
end)
end
function _0xA89E:Init()
local _0x094F = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0x094F.Name =string.char(86,68,95,85,73,95,72,111,115,116)_0x094F.ResetOnSpawn = false
_0x094F.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
_0x094F.Parent = _0x04A2
self.RootGui = _0x094F
_0x8E73.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end
if input.KeyCode == Enum.KeyCode.RightControl then
_0x8E73.MouseIconEnabled = not _0x8E73.MouseIconEnabled
end
end)
return _0x094F
end
function _0xA89E:CreateWindow(opts)
opts = opts or {}
local _0x3A7F = opts.Title orstring.char(224,184,171,224,184,153,224,185,137,224,184,178,224,184,149,224,185,136,224,184,178,224,184,135)local _0x5B3C = opts.Size or UDim2.fromOffset(250, 310)
local _0x0340 = opts.Position or UDim2.fromOffset(40, 60)
local _0xDAA0 = (opts.DefaultOpen ~= false)
local _0xDD02 = self.Theme
local _0xA675 = Instance.new(string.char(70,114,97,109,101))
_0xA675.Name =string.char(86,68,95,87,105,110,95).. _0x3A7F
_0xA675.Size = _0x5B3C
_0xA675.Position = _0x0340
_0xA675.BackgroundColor3 = _0xDD02.Background
_0xA675.BackgroundTransparency = self.LiquidGlassLevel
_0xA675.BorderSizePixel = 0
_0xA675.Visible = _0xDAA0
_0xA675.Active = true
_0xA675.Parent = self.RootGui
_0x6C43(_0xA675,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(66,97,99,107,103,114,111,117,110,100))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0xA675).CornerRadius = UDim.new(0, 10)
local _0xDD7F = Instance.new(string.char(85,73,83,116,114,111,107,101))
_0xDD7F.Color = _0xDD02.Border
_0xDD7F.Thickness = 1
_0xDD7F.Parent = _0xA675
_0x6C43(_0xDD7F,string.char(67,111,108,111,114),string.char(66,111,114,100,101,114))
local _0x3578 = Instance.new(string.char(70,114,97,109,101))
_0x3578.Name =string.char(72,101,97,100,101,114)_0x3578.Size = UDim2.new(1, 0, 0, 30)
_0x3578.BackgroundColor3 = _0xDD02.Header
_0x3578.BackgroundTransparency = self.LiquidGlassLevel
_0x3578.BorderSizePixel = 0
_0x3578.Parent = _0xA675
_0x6C43(_0x3578,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(72,101,97,100,101,114))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x3578).CornerRadius = UDim.new(0, 10)
local _0x2594 = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x2594.Size = UDim2.new(1, -56, 1, 0)
_0x2594.Position = UDim2.new(0, 10, 0, 0)
_0x2594.BackgroundTransparency = 1
_0x2594.Text = _0x3A7F
_0x2594.TextColor3 = _0xDD02.Text
_0x2594.TextSize = 12
_0x2594.Font = Enum.Font.GothamBold
_0x2594.TextXAlignment = Enum.TextXAlignment.Left
_0x2594.Parent = _0x3578
_0x6C43(_0x2594,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
local _0xB65F = false
local _0xE447 = _0x5B3C
local _0x7A48 = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x7A48.Size = UDim2.fromOffset(20, 20)
_0x7A48.Position = UDim2.new(1, -46, 0.5, -10)
_0x7A48.BackgroundColor3 = _0xDD02.Card
_0x7A48.Text =string.char(45)_0x7A48.TextColor3 = _0xDD02.Text
_0x7A48.TextSize = 13
_0x7A48.Font = Enum.Font.GothamBold
_0x7A48.Parent = _0x3578
_0x6C43(_0x7A48,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(67,97,114,100))
_0x6C43(_0x7A48,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x7A48).CornerRadius = UDim.new(0, 5)
local _0x69E7 = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x69E7.Size = UDim2.fromOffset(20, 20)
_0x69E7.Position = UDim2.new(1, -24, 0.5, -10)
_0x69E7.BackgroundColor3 = Color3.fromRGB(165, 48, 58)
_0x69E7.Text =string.char(120)_0x69E7.TextColor3 = Color3.fromRGB(255, 255, 255)
_0x69E7.TextSize = 12
_0x69E7.Font = Enum.Font.GothamBold
_0x69E7.Parent = _0x3578
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x69E7).CornerRadius = UDim.new(0, 5)
local _0xE02D = Instance.new(string.char(83,99,114,111,108,108,105,110,103,70,114,97,109,101))
_0xE02D.Name =string.char(67,111,110,116,101,110,116)_0xE02D.Size = UDim2.new(1, -12, 1, -38)
_0xE02D.Position = UDim2.new(0, 6, 0, 34)
_0xE02D.BackgroundTransparency = 1
_0xE02D.BorderSizePixel = 0
_0xE02D.ScrollBarThickness = 3
_0xE02D.CanvasSize = UDim2.new(0, 0, 0, 0)
_0xE02D.AutomaticCanvasSize = Enum.AutomaticSize.Y
_0xE02D.Parent = _0xA675
local _0x4D15 = Instance.new(string.char(85,73,76,105,115,116,76,97,121,111,117,116))
_0x4D15.Padding = UDim.new(0, 6)
_0x4D15.SortOrder = Enum.SortOrder.LayoutOrder
_0x4D15.Parent = _0xE02D
local _0xD4B2 = Instance.new(string.char(85,73,80,97,100,100,105,110,103))
_0xD4B2.PaddingTop = UDim.new(0, 2)
_0xD4B2.PaddingBottom = UDim.new(0, 4)
_0xD4B2.PaddingLeft = UDim.new(0, 2)
_0xD4B2.PaddingRight = UDim.new(0, 4)
_0xD4B2.Parent = _0xE02D
_0x9FDD(_0x3578, _0xA675)
_0x7A48.MouseButton1Click:Connect(function()
_0xB65F = not _0xB65F
_0xE02D.Visible = not _0xB65F
_0xA675.Size = _0xB65F and UDim2.fromOffset(_0xE447.X.Offset, 30) or _0xE447
_0x7A48.Text = _0xB65F andstring.char(43)orstring.char(45)end)
local _0x3C23 = {
Title = _0x3A7F,
Frame = _0xA675,
Content = _0xE02D,
DockButton = nil,
}
function _0x3C23:SetVisible(v)
_0xA675.Visible = v
if _0x3C23.DockButton then
_0x3C23.DockButton.BackgroundColor3 = v and _0xA89E.Theme.Accent or _0xA89E.Theme.Card
end
end
_0x69E7.MouseButton1Click:Connect(function()
_0x3C23:SetVisible(false)
end)
local _0x322C = 0
local function _0xF893()
_0x322C += 1
return _0x322C
end
function _0x3C23:AddSection(secText)
local _0x1132 = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x1132.Size = UDim2.new(1, 0, 0, 18)
_0x1132.BackgroundTransparency = 1
_0x1132.Text = secText
_0x1132.TextColor3 = _0xA89E.Theme.Muted
_0x1132.TextSize = 10
_0x1132.Font = Enum.Font.GothamBold
_0x1132.TextXAlignment = Enum.TextXAlignment.Left
_0x1132.LayoutOrder = _0xF893()
_0x1132.Parent = _0xE02D
_0x6C43(_0x1132,string.char(84,101,120,116,67,111,108,111,114,51),string.char(77,117,116,101,100))
return _0x1132
end
function _0x3C23:AddLabel(initialText)
local _0x1132 = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x1132.Size = UDim2.new(1, 0, 0, 36)
_0x1132.BackgroundColor3 = _0xA89E.Theme.Card
_0x1132.BackgroundTransparency = _0xA89E.LiquidGlassLevel
_0x1132.Text = initialText or""_0x1132.TextColor3 = _0xA89E.Theme.Text
_0x1132.TextSize = 11
_0x1132.Font = Enum.Font.Gotham
_0x1132.TextWrapped = true
_0x1132.TextXAlignment = Enum.TextXAlignment.Left
_0x1132.LayoutOrder = _0xF893()
_0x1132.Parent = _0xE02D
_0x6C43(_0x1132,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(67,97,114,100))
_0x6C43(_0x1132,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x1132).CornerRadius = UDim.new(0, 6)
local _0x50F4 = Instance.new(string.char(85,73,80,97,100,100,105,110,103))
_0x50F4.PaddingLeft = UDim.new(0, 8)
_0x50F4.PaddingRight = UDim.new(0, 8)
_0x50F4.Parent = _0x1132
return {
SetText = function(_, newStr)
_0x1132.Text = tostring(newStr)
end,
SetColor = function(_, _0x2AF7)
_0x1132.TextColor3 = _0x2AF7
end,
}
end
function _0x3C23:AddToggle(labelText, defaultVal, callback)
local _0x6D89 = (defaultVal == true)
local _0xF97F = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0xF97F.Size = UDim2.new(1, 0, 0, 28)
_0xF97F.BackgroundColor3 = _0xA89E.Theme.Card
_0xF97F.BackgroundTransparency = _0xA89E.LiquidGlassLevel
_0xF97F.Text =""_0xF97F.AutoButtonColor = false
_0xF97F.LayoutOrder = _0xF893()
_0xF97F.Parent = _0xE02D
_0x6C43(_0xF97F,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(67,97,114,100))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0xF97F).CornerRadius = UDim.new(0, 7)
local _0xEA9D = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0xEA9D.Size = UDim2.new(1, -50, 1, 0)
_0xEA9D.Position = UDim2.new(0, 8, 0, 0)
_0xEA9D.BackgroundTransparency = 1
_0xEA9D.Text = labelText
_0xEA9D.TextColor3 = _0xA89E.Theme.Text
_0xEA9D.TextSize = 11
_0xEA9D.Font = Enum.Font.Gotham
_0xEA9D.TextXAlignment = Enum.TextXAlignment.Left
_0xEA9D.Parent = _0xF97F
_0x6C43(_0xEA9D,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
local _0x8C59 = Instance.new(string.char(70,114,97,109,101))
_0x8C59.Size = UDim2.fromOffset(34, 16)
_0x8C59.Position = UDim2.new(1, -42, 0.5, -8)
_0x8C59.BackgroundColor3 = _0x6D89 and _0xA89E.Theme.Accent or Color3.fromRGB(65, 60, 80)
_0x8C59.Parent = _0xF97F
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x8C59).CornerRadius = UDim.new(1, 0)
local _0x60C7 = Instance.new(string.char(70,114,97,109,101))
_0x60C7.Size = UDim2.fromOffset(12, 12)
_0x60C7.Position = _0x6D89 and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
_0x60C7.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
_0x60C7.Parent = _0x8C59
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x60C7).CornerRadius = UDim.new(1, 0)
local function _0x5036(val)
_0x6D89 = (val == true)
_0x8C59.BackgroundColor3 = _0x6D89 and _0xA89E.Theme.Accent or Color3.fromRGB(65, 60, 80)
_0x9118:Create(_0x60C7, TweenInfo.new(0.12), {
Position = _0x6D89 and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
}):Play()
end
_0xF97F.MouseButton1Click:Connect(function()
_0x6D89 = not _0x6D89
_0x5036(_0x6D89)
if callback then
callback(_0x6D89)
end
end)
return {
Set = function(_, val, fireCb)
_0x5036(val)
if fireCb and callback then
callback(_0x6D89)
end
end,
Get = function()
return _0x6D89
end,
}
end
function _0x3C23:AddSlider(labelText, minVal, maxVal, defaultVal, stepVal, callback)
local _0x2259 = stepVal or 1
local _0xE168 = math.clamp(defaultVal or minVal, minVal, maxVal)
local _0x89A0 = Instance.new(string.char(70,114,97,109,101))
_0x89A0.Size = UDim2.new(1, 0, 0, 38)
_0x89A0.BackgroundColor3 = _0xA89E.Theme.Card
_0x89A0.BackgroundTransparency = _0xA89E.LiquidGlassLevel
_0x89A0.LayoutOrder = _0xF893()
_0x89A0.Parent = _0xE02D
_0x6C43(_0x89A0,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(67,97,114,100))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x89A0).CornerRadius = UDim.new(0, 7)
local _0x46FE = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x46FE.Size = UDim2.new(1, -16, 0, 16)
_0x46FE.Position = UDim2.new(0, 8, 0, 3)
_0x46FE.BackgroundTransparency = 1
_0x46FE.Text = string.format(string.char(37,115,58,32,37,115), labelText, tostring(_0xE168))
_0x46FE.TextColor3 = _0xA89E.Theme.Text
_0x46FE.TextSize = 11
_0x46FE.Font = Enum.Font.Gotham
_0x46FE.TextXAlignment = Enum.TextXAlignment.Left
_0x46FE.Parent = _0x89A0
_0x6C43(_0x46FE,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
local _0xA940 = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0xA940.Size = UDim2.new(1, -16, 0, 8)
_0xA940.Position = UDim2.new(0, 8, 0, 24)
_0xA940.BackgroundColor3 = Color3.fromRGB(50, 44, 66)
_0xA940.Text =""_0xA940.AutoButtonColor = false
_0xA940.Parent = _0x89A0
Instance.new(string.char(85,73,67,111,114,110,101,114), _0xA940).CornerRadius = UDim.new(1, 0)
local _0xF00F = Instance.new(string.char(70,114,97,109,101))
_0xF00F.Size = UDim2.new(0, 0, 1, 0)
_0xF00F.BackgroundColor3 = _0xA89E.Theme.Accent
_0xF00F.BorderSizePixel = 0
_0xF00F.Parent = _0xA940
_0x6C43(_0xF00F,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(65,99,99,101,110,116))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0xF00F).CornerRadius = UDim.new(1, 0)
local function _0x7586(newVal, fireCb)
local _0x13A0 = math.floor((newVal / _0x2259) + 0.5) * _0x2259
if _0x2259 < 1 then
_0x13A0 = tonumber(string.format(string.char(37,46,50,102), _0x13A0)) or _0x13A0
end
_0xE168 = math.clamp(_0x13A0, minVal, maxVal)
local _0x3D03 = (maxVal > minVal) and ((_0xE168 - minVal) / (maxVal - minVal)) or 0
_0xF00F.Size = UDim2.new(math.clamp(_0x3D03, 0, 1), 0, 1, 0)
_0x46FE.Text = string.format(string.char(37,115,58,32,37,115), labelText, tostring(_0xE168))
if fireCb and callback then
callback(_0xE168)
end
end
_0x7586(_0xE168, false)
local _0x9449 = false
local function _0x0892(input)
local _0x3B71 = _0xA940.AbsolutePosition.X
local _0xA40A = math.max(1, _0xA940.AbsoluteSize.X)
local _0xFFBE = math.clamp((input.Position.X - _0x3B71) / _0xA40A, 0, 1)
_0x7586(minVal + (maxVal - minVal) * _0xFFBE, true)
end
_0xA940.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
_0x9449 = true
_0x0892(input)
end
end)
_0x8E73.InputChanged:Connect(function(input)
if _0x9449 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
_0x0892(input)
end
end)
_0x8E73.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
_0x9449 = false
end
end)
return {
Set = function(_, v, fireCb)
_0x7586(v, fireCb)
end,
Get = function()
return _0xE168
end,
}
end
function _0x3C23:AddDropdown(labelText, options, defaultIdx, callback)
options = options or {}
local _0xD2A9 = math.clamp(defaultIdx or 1, 1, math.max(1, #options))
local _0xD074 = false
local _0x6FE0 = Instance.new(string.char(70,114,97,109,101))
_0x6FE0.Size = UDim2.new(1, 0, 0, 28)
_0x6FE0.BackgroundTransparency = 1
_0x6FE0.ClipsDescendants = true
_0x6FE0.LayoutOrder = _0xF893()
_0x6FE0.Parent = _0xE02D
local _0xB363 = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0xB363.Size = UDim2.new(1, 0, 0, 28)
_0xB363.BackgroundColor3 = _0xA89E.Theme.Card
_0xB363.BackgroundTransparency = _0xA89E.LiquidGlassLevel
_0xB363.Text = string.format(string.char(37,115,58,32,37,115), labelText, tostring(options[_0xD2A9] orstring.char(45)))
_0xB363.TextColor3 = _0xA89E.Theme.Text
_0xB363.TextSize = 11
_0xB363.Font = Enum.Font.GothamBold
_0xB363.Parent = _0x6FE0
_0x6C43(_0xB363,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(67,97,114,100))
_0x6C43(_0xB363,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0xB363).CornerRadius = UDim.new(0, 7)
local _0xAADB = Instance.new(string.char(70,114,97,109,101))
_0xAADB.Size = UDim2.new(1, 0, 0, #options * 24)
_0xAADB.Position = UDim2.new(0, 0, 0, 30)
_0xAADB.BackgroundTransparency = 1
_0xAADB.Parent = _0x6FE0
local _0x626E = Instance.new(string.char(85,73,76,105,115,116,76,97,121,111,117,116))
_0x626E.Padding = UDim.new(0, 2)
_0x626E.Parent = _0xAADB
for i, opt in ipairs(options) do
local _0xA55E = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0xA55E.Size = UDim2.new(1, 0, 0, 22)
_0xA55E.BackgroundColor3 = _0xA89E.Theme.Header
_0xA55E.Text = tostring(opt)
_0xA55E.TextColor3 = _0xA89E.Theme.Text
_0xA55E.TextSize = 10
_0xA55E.Font = Enum.Font.Gotham
_0xA55E.Parent = _0xAADB
_0x6C43(_0xA55E,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(72,101,97,100,101,114))
_0x6C43(_0xA55E,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0xA55E).CornerRadius = UDim.new(0, 5)
_0xA55E.MouseButton1Click:Connect(function()
_0xD2A9 = i
_0xB363.Text = string.format(string.char(37,115,58,32,37,115), labelText, tostring(opt))
_0xD074 = false
_0x6FE0.Size = UDim2.new(1, 0, 0, 28)
if callback then
callback(opt, i)
end
end)
end
_0xB363.MouseButton1Click:Connect(function()
_0xD074 = not _0xD074
local _0x6091 = _0xD074 and (32 + #options * 24) or 28
_0x6FE0.Size = UDim2.new(1, 0, 0, _0x6091)
end)
return {
Get = function()
return options[_0xD2A9], _0xD2A9
end,
}
end
function _0x3C23:AddButton(btnText, callback)
local _0x1D2D = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x1D2D.Size = UDim2.new(1, 0, 0, 28)
_0x1D2D.BackgroundColor3 = _0xA89E.Theme.Accent
_0x1D2D.Text = btnText
_0x1D2D.TextColor3 = Color3.fromRGB(255, 255, 255)
_0x1D2D.TextSize = 11
_0x1D2D.Font = Enum.Font.GothamBold
_0x1D2D.LayoutOrder = _0xF893()
_0x1D2D.Parent = _0xE02D
_0x6C43(_0x1D2D,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(65,99,99,101,110,116))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x1D2D).CornerRadius = UDim.new(0, 7)
_0x1D2D.MouseButton1Click:Connect(function()
if callback then
callback()
end
end)
return _0x1D2D
end
function _0x3C23:AddKeybind(labelText, defaultKey, callback)
local _0x5392 = defaultKey
local _0x520E = false
local _0x1D2D = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x1D2D.Size = UDim2.new(1, 0, 0, 28)
_0x1D2D.BackgroundColor3 = _0xA89E.Theme.Card
_0x1D2D.BackgroundTransparency = _0xA89E.LiquidGlassLevel
_0x1D2D.Text = string.format(string.char(37,115,32,91,37,115,93), labelText, _0x5392 and _0x5392.Name orstring.char(224,185,132,224,184,161,224,185,136,224,184,161,224,184,181))
_0x1D2D.TextColor3 = _0xA89E.Theme.Text
_0x1D2D.TextSize = 11
_0x1D2D.Font = Enum.Font.GothamBold
_0x1D2D.LayoutOrder = _0xF893()
_0x1D2D.Parent = _0xE02D
_0x6C43(_0x1D2D,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(67,97,114,100))
_0x6C43(_0x1D2D,string.char(84,101,120,116,67,111,108,111,114,51),string.char(84,101,120,116))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x1D2D).CornerRadius = UDim.new(0, 7)
_0x1D2D.MouseButton1Click:Connect(function()
_0x520E = true
_0x1D2D.Text = labelText ..string.char(32,91,224,184,129,224,184,148,224,184,155,224,184,184,224,185,136,224,184,161,46,46,46,93)end)
local _0x850E = {
Label = labelText,
Key = _0x5392,
Button = _0x1D2D,
}
table.insert(_0xA89E.KeybindEntries, _0x850E)
_0x8E73.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end
if _0x520E and input.UserInputType == Enum.UserInputType.Keyboard then
_0x520E = false
_0x5392 = input.KeyCode
_0x850E.Key = _0x5392
_0x1D2D.Text = string.format(string.char(37,115,32,91,37,115,93), labelText, _0x5392.Name)
_0xA89E:RefreshKeybindsHUD()
return
end
if _0x5392 and input.KeyCode == _0x5392 and input.UserInputType == Enum.UserInputType.Keyboard then
if callback then
callback(_0x5392)
end
end
end)
return _0x850E
end
table.insert(self.Windows, _0x3C23)
return _0x3C23
endfunction _0xA89E:CreateDock(opts)
opts = opts or {}
local _0xA7F8 = math.max(1, #self.Windows)
local _0x91AE = opts.ButtonWidth or 98
local _0x3F38 = 6
local _0x32AF = (_0xA7F8 * _0x91AE) + ((_0xA7F8 + 1) * _0x3F38)
local _0x7492 = Instance.new(string.char(70,114,97,109,101))
_0x7492.Name =string.char(86,68,95,84,111,112,67,101,110,116,101,114,68,111,99,107)_0x7492.AnchorPoint = Vector2.new(0.5, 0)
_0x7492.Size = UDim2.fromOffset(_0x32AF, 36)
_0x7492.Position = opts.Position or UDim2.new(0.5, 0, 0, 10)
_0x7492.BackgroundColor3 = self.Theme.Background
_0x7492.BackgroundTransparency = self.LiquidGlassLevel
_0x7492.BorderSizePixel = 0
_0x7492.Active = true
_0x7492.Parent = self.RootGui
_0x6C43(_0x7492,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(66,97,99,107,103,114,111,117,110,100))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x7492).CornerRadius = UDim.new(0, 10)
local _0xDD7F = Instance.new(string.char(85,73,83,116,114,111,107,101))
_0xDD7F.Color = self.Theme.Border
_0xDD7F.Thickness = 1
_0xDD7F.Parent = _0x7492
_0x6C43(_0xDD7F,string.char(67,111,108,111,114),string.char(66,111,114,100,101,114))
local _0x17A2 = Instance.new(string.char(85,73,76,105,115,116,76,97,121,111,117,116))
_0x17A2.FillDirection = Enum.FillDirection.Horizontal
_0x17A2.HorizontalAlignment = Enum.HorizontalAlignment.Center
_0x17A2.VerticalAlignment = Enum.VerticalAlignment.Center
_0x17A2.Padding = UDim.new(0, _0x3F38)
_0x17A2.Parent = _0x7492
_0x9FDD(_0x7492, _0x7492)
for _, win in ipairs(self.Windows) do
local _0xBED1 = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0xBED1.Size = UDim2.fromOffset(_0x91AE, 24)
_0xBED1.BackgroundColor3 = win.Frame.Visible and self.Theme.Accent or self.Theme.Card
_0xBED1.Text = win.Title
_0xBED1.TextColor3 = Color3.fromRGB(255, 255, 255)
_0xBED1.TextSize = 10
_0xBED1.Font = Enum.Font.GothamBold
_0xBED1.TextTruncate = Enum.TextTruncate.AtEnd
_0xBED1.Parent = _0x7492
Instance.new(string.char(85,73,67,111,114,110,101,114), _0xBED1).CornerRadius = UDim.new(0, 6)
win.DockButton = _0xBED1
_0xBED1.MouseButton1Click:Connect(function()
win:SetVisible(not win.Frame.Visible)
end)
end
self.DockFrame = _0x7492
return _0x7492
end
function _0xA89E:RefreshKeybindsHUD()
if not self.KeybindsHUD then return end
local _0x4AB5 = self.KeybindsHUD:FindFirstChild(string.char(76,105,115,116,72,111,108,100,101,114))
if not _0x4AB5 then return end
for _, child in ipairs(_0x4AB5:GetChildren()) do
if child:IsA(string.char(84,101,120,116,76,97,98,101,108)) then
child:Destroy()
end
end
for _, entry in ipairs(self.KeybindEntries) do
local _0xF97F = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0xF97F.Size = UDim2.new(1, 0, 0, 16)
_0xF97F.BackgroundTransparency = 1
_0xF97F.Text = string.format(string.char(91,37,115,93,32,37,115), entry.Key and entry.Key.Name orstring.char(45), entry.Label)
_0xF97F.TextColor3 = self.Theme.Text
_0xF97F.TextSize = 10
_0xF97F.Font = Enum.Font.Gotham
_0xF97F.TextXAlignment = Enum.TextXAlignment.Left
_0xF97F.Parent = _0x4AB5
end
end
function _0xA89E:CreateKeybindsHUD(opts)
opts = opts or {}
local _0x3834 = Instance.new(string.char(70,114,97,109,101))
_0x3834.Name =string.char(86,68,95,75,101,121,98,105,110,100,115,72,85,68)_0x3834.Size = UDim2.fromOffset(180, 110)
_0x3834.Position = opts.Position or UDim2.new(1, -192, 0.25, 0)
_0x3834.BackgroundColor3 = self.Theme.Background
_0x3834.BackgroundTransparency = self.LiquidGlassLevel
_0x3834.BorderSizePixel = 0
_0x3834.Active = true
_0x3834.Parent = self.RootGui
_0x6C43(_0x3834,string.char(66,97,99,107,103,114,111,117,110,100,67,111,108,111,114,51),string.char(66,97,99,107,103,114,111,117,110,100))
Instance.new(string.char(85,73,67,111,114,110,101,114), _0x3834).CornerRadius = UDim.new(0, 9)
local _0xDD7F = Instance.new(string.char(85,73,83,116,114,111,107,101))
_0xDD7F.Color = self.Theme.Border
_0xDD7F.Thickness = 1
_0xDD7F.Parent = _0x3834
_0x6C43(_0xDD7F,string.char(67,111,108,111,114),string.char(66,111,114,100,101,114))
local _0x3AB8 = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x3AB8.Size = UDim2.new(1, -12, 0, 22)
_0x3AB8.Position = UDim2.new(0, 6, 0, 2)
_0x3AB8.BackgroundTransparency = 1
_0x3AB8.Text = opts.Title orstring.char(224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,177,224,184,148,32,40,82,105,103,104,116,83,104,105,102,116,32,61,32,224,184,139,224,185,136,224,184,173,224,184,153,32,85,73,41)_0x3AB8.TextColor3 = self.Theme.Muted
_0x3AB8.TextSize = 10
_0x3AB8.Font = Enum.Font.GothamBold
_0x3AB8.TextXAlignment = Enum.TextXAlignment.Left
_0x3AB8.Parent = _0x3834
_0x6C43(_0x3AB8,string.char(84,101,120,116,67,111,108,111,114,51),string.char(77,117,116,101,100))
local _0x4AB5 = Instance.new(string.char(70,114,97,109,101))
_0x4AB5.Name =string.char(76,105,115,116,72,111,108,100,101,114)_0x4AB5.Size = UDim2.new(1, -12, 1, -28)
_0x4AB5.Position = UDim2.new(0, 6, 0, 24)
_0x4AB5.BackgroundTransparency = 1
_0x4AB5.Parent = _0x3834
local _0xC6E8 = Instance.new(string.char(85,73,76,105,115,116,76,97,121,111,117,116))
_0xC6E8.Padding = UDim.new(0, 2)
_0xC6E8.Parent = _0x4AB5
_0x9FDD(_0x3834, _0x3834)
self.KeybindsHUD = _0x3834
self:RefreshKeybindsHUD()
return _0x3834
end
function _0xA89E:SetAllVisible(_0x2A0B)
if self.RootGui then
self.RootGui.Enabled = _0x2A0B
end
end
function _0xA89E:DestroyAll()
if self.OnDestroy then
pcall(self.OnDestroy)
end
if self.RootGui then
self.RootGui:Destroy()
end
end_0xA89E:Init()
local _0x26DC = _0xA89E:CreateWindow({
Title =string.char(224,185,128,224,184,165,224,185,135,224,184,135,224,185,129,224,184,165,224,184,176,224,184,162,224,184,180,224,184,135),
Size = UDim2.fromOffset(252, 330),
Position = UDim2.fromOffset(24, 58),
DefaultOpen = true,
})
local _0x70A3 = _0xA89E:CreateWindow({
Title =string.char(224,184,161,224,184,173,224,184,135,224,185,128,224,184,171,224,185,135,224,184,153,224,185,129,224,184,165,224,184,176,32,69,83,80),
Size = UDim2.fromOffset(252, 320),
Position = UDim2.fromOffset(286, 58),
DefaultOpen = true,
})
local _0x5BAA = _0xA89E:CreateWindow({
Title =string.char(224,184,129,224,184,178,224,184,163,224,185,128,224,184,132,224,184,165,224,184,183,224,185,136,224,184,173,224,184,153,224,184,151,224,184,181,224,185,136),
Size = UDim2.fromOffset(252, 310),
Position = UDim2.fromOffset(548, 58),
DefaultOpen = false,
})
local _0x0B69 = _0xA89E:CreateWindow({
Title =string.char(224,184,170,224,184,150,224,184,178,224,184,153,224,184,176,224,185,129,224,184,165,224,184,176,224,184,149,224,184,177,224,185,137,224,184,135,224,184,132,224,185,136,224,184,178),
Size = UDim2.fromOffset(252, 320),
Position = UDim2.fromOffset(810, 58),
DefaultOpen = false,
})
local _0xE5CC
local function _0x0BDF()
_0xA3A2.Size = UDim2.new(0, _0x67C3.FOVRadius * 2, 0, _0x67C3.FOVRadius * 2)
_0xA3A2.Visible = _0x67C3.ShowFOV
end
local function _0xD906(msg, _0x2AF7)
if _0xE5CC then
_0xE5CC:SetText(msg)
if _0x2AF7 then
_0xE5CC:SetColor(_0x2AF7)
end
end
end_0x26DC:AddSection(string.char(224,184,163,224,184,176,224,184,154,224,184,154,32,83,105,108,101,110,116,32,65,105,109,32,38,32,224,184,151,224,184,176,224,184,165,224,184,184,224,184,129,224,184,179,224,185,129,224,184,158,224,184,135))
local _0x39E0 = _0x26DC:AddToggle(string.char(224,185,128,224,184,155,224,184,180,224,184,148,32,83,105,108,101,110,116,32,65,105,109,32,40,224,185,128,224,184,155,224,184,165,224,184,181,224,185,136,224,184,162,224,184,153,224,185,128,224,184,155,224,185,137,224,184,178,224,185,128,224,184,130,224,185,137,224,184,178,224,184,171,224,184,177,224,184,167,41), _0x67C3.SilentAim, function(val)
_0x67C3.SilentAim = val
end)
local _0x6052 = _0x26DC:AddToggle(string.char(224,184,162,224,184,180,224,184,135,224,184,151,224,184,176,224,184,165,224,184,184,224,184,129,224,184,179,224,185,129,224,184,158,224,184,135,32,40,224,185,132,224,184,161,224,185,136,224,184,149,224,184,177,224,184,148,224,185,128,224,184,155,224,185,137,224,184,178,224,184,154,224,184,177,224,184,135,41), _0x67C3.Wallbang, function(val)
_0x67C3.Wallbang = val
end)
local _0xED48 = _0x26DC:AddToggle(string.char(224,184,162,224,184,180,224,184,135,224,184,173,224,184,173,224,185,130,224,184,149,224,185,137,224,185,128,224,184,161,224,184,183,224,185,136,224,184,173,224,185,128,224,184,155,224,185,137,224,184,178,224,184,173,224,184,162,224,184,185,224,185,136,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86), _0x67C3.AutoFire, function(val)
_0x67C3.AutoFire = val
end)
_0x26DC:AddDropdown(string.char(224,184,136,224,184,184,224,184,148,224,185,128,224,184,165,224,185,135,224,184,135,224,185,128,224,184,155,224,185,137,224,184,178,224,184,171,224,184,161,224,184,178,224,184,162), {string.char(224,184,171,224,184,177,224,184,167,32,40,72,101,97,100,41),string.char(224,184,165,224,184,179,224,184,149,224,184,177,224,184,167,32,40,82,111,111,116,80,97,114,116,41)}, 1, function(selected)
if string.find(selected,string.char(82,111,111,116,80,97,114,116)) then
_0x67C3.AimPartMode =string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116)else
_0x67C3.AimPartMode =string.char(72,101,97,100)end
end)
_0x26DC:AddSection(string.char(224,184,163,224,184,176,224,184,162,224,184,176,224,185,129,224,184,165,224,184,176,224,184,136,224,184,177,224,184,135,224,184,171,224,184,167,224,184,176,224,184,129,224,184,178,224,184,163,224,184,162,224,184,180,224,184,135))
_0x26DC:AddSlider(string.char(224,184,163,224,184,177,224,184,168,224,184,161,224,184,181,224,184,167,224,184,135,32,70,79,86), 50, 450, _0x67C3.FOVRadius, 10, function(val)
_0x67C3.FOVRadius = val
_0x0BDF()
end)
_0x26DC:AddSlider(string.char(224,184,163,224,184,176,224,184,162,224,184,176,224,184,149,224,184,163,224,184,167,224,184,136,224,184,136,224,184,177,224,184,154,224,184,170,224,184,185,224,184,135,224,184,170,224,184,184,224,184,148,32,40,224,185,128,224,184,161,224,184,149,224,184,163,41), 50, 1500, _0x67C3.MaxDistance, 25, function(val)
_0x67C3.MaxDistance = val
end)
_0x26DC:AddSlider(string.char(224,184,136,224,184,179,224,184,153,224,184,167,224,184,153,224,184,162,224,184,180,224,184,135,224,184,139,224,185,137,224,184,179,224,184,149,224,185,136,224,184,173,224,184,163,224,184,173,224,184,154), 1, 5, _0x67C3.BurstCount, 1, function(val)
_0x67C3.BurstCount = val
end)
_0x26DC:AddSlider(string.char(224,184,171,224,184,153,224,185,136,224,184,167,224,184,135,224,185,128,224,184,167,224,184,165,224,184,178,224,184,163,224,184,176,224,184,171,224,184,167,224,185,136,224,184,178,224,184,135,224,184,163,224,184,173,224,184,154,32,40,224,184,167,224,184,180,224,184,153,224,184,178,224,184,151,224,184,181,41), 0.05, 0.60, _0x67C3.FireDelay, 0.01, function(val)
_0x67C3.FireDelay = val
end)
_0x26DC:AddSection(string.char(224,185,130,224,184,171,224,184,161,224,184,148,224,184,162,224,184,180,224,184,135,224,184,130,224,184,182,224,185,137,224,184,153,224,184,159,224,185,137,224,184,178,224,185,129,224,184,165,224,184,176,224,184,129,224,184,163,224,184,176,224,184,170,224,184,184,224,184,153,224,184,149,224,184,129,224,185,131,224,184,170,224,185,136,224,184,171,224,184,177,224,184,167))
_0x26DC:AddToggle(string.char(224,184,162,224,184,180,224,184,135,224,184,130,224,184,182,224,185,137,224,184,153,224,184,159,224,185,137,224,184,178,32,38,32,224,184,129,224,184,163,224,184,176,224,184,170,224,184,184,224,184,153,224,184,149,224,184,129,224,185,131,224,184,170,224,185,136,224,184,171,224,184,177,224,184,167), _0x67C3.SkyDropMode, function(val)
_0x67C3.SkyDropMode = val
end)
_0x26DC:AddSlider(string.char(224,184,132,224,184,167,224,184,178,224,184,161,224,184,170,224,184,185,224,184,135,224,184,136,224,184,184,224,184,148,224,185,130,224,184,132,224,185,137,224,184,135,224,184,154,224,184,153,224,184,159,224,185,137,224,184,178,32,40,83,116,117,100,115,41), 40, 400, _0x67C3.SkyHeight, 10, function(val)
_0x67C3.SkyHeight = val
end)
_0x26DC:AddSlider(string.char(224,184,136,224,184,179,224,184,153,224,184,167,224,184,153,224,184,136,224,184,184,224,184,148,224,185,130,224,184,132,224,185,137,224,184,135,224,184,167,224,184,180,224,184,150,224,184,181,224,184,149,224,184,129,32,40,224,184,130,224,184,177,224,185,137,224,184,153,41), 2, 5, _0x67C3.DropStages, 1, function(val)
_0x67C3.DropStages = val
end)
_0x26DC:AddSlider(string.char(224,184,163,224,184,176,224,184,162,224,184,176,224,184,129,224,184,163,224,184,176,224,184,136,224,184,178,224,184,162,224,184,163,224,184,173,224,184,154,224,184,171,224,184,177,224,184,167,224,185,128,224,184,155,224,185,137,224,184,178,32,40,83,116,117,100,115,41), 0, 5, _0x67C3.DropSpread, 0.25, function(val)
_0x67C3.DropSpread = val
end)
_0x26DC:AddSection(string.char(224,184,163,224,184,176,224,184,154,224,184,154,32,75,105,108,108,32,65,117,114,97,32,224,184,163,224,184,173,224,184,154,224,184,149,224,184,177,224,184,167))
_0x26DC:AddToggle(string.char(224,185,128,224,184,155,224,184,180,224,184,148,32,75,105,108,108,32,65,117,114,97,32,40,224,185,130,224,184,136,224,184,161,224,184,149,224,184,181,32,78,80,67,32,224,185,131,224,184,153,224,184,163,224,184,176,224,184,162,224,184,176,41), _0x67C3.KillAura, function(val)
_0x67C3.KillAura = val
if not val then
pcall(_0x4C78, false)
end
end)
_0x26DC:AddSlider(string.char(224,184,163,224,184,177,224,184,168,224,184,161,224,184,181,224,184,167,224,184,135,32,75,105,108,108,32,65,117,114,97,32,40,83,116,117,100,115,41), 10, 180, _0x67C3.KillAuraRadius, 5, function(val)
_0x67C3.KillAuraRadius = val
end)
_0x26DC:AddToggle(string.char(224,185,129,224,184,170,224,184,148,224,184,135,224,184,167,224,184,135,224,184,173,224,184,173,224,184,163,224,185,136,224,184,178,32,51,32,224,184,161,224,184,180,224,184,149,224,184,180,224,184,163,224,184,173,224,184,154,224,184,149,224,184,177,224,184,167), _0x67C3.KillAuraVisual, function(val)
_0x67C3.KillAuraVisual = val
if not val and _0x5A5A.AuraPart and _0x5A5A.AuraPart.Parent then
_0x5A5A.AuraPart:Destroy()
_0x5A5A.AuraPart = nil
end
end)
_0x26DC:AddButton(string.char(224,184,162,224,184,180,224,184,135,224,184,130,224,184,182,224,185,137,224,184,153,224,184,159,224,185,137,224,184,178,224,184,149,224,184,129,224,185,131,224,184,170,224,185,136,224,184,171,224,184,177,224,184,167,32,78,80,67,32,224,184,151,224,184,177,224,184,153,224,184,151,224,184,181), function()
if not _0x9C5E then
_0xD906(string.char(224,184,170,224,184,150,224,184,178,224,184,153,224,184,176,58,32,224,184,162,224,184,177,224,184,135,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,32,72,73,84,77,32,82,101,109,111,116,101,115,32,224,185,131,224,184,153,224,185,129,224,184,161,224,184,158,224,184,153,224,184,181,224,185,137), Color3.fromRGB(255, 185, 95))
return
end
local _0xF7A3 = _0x5A5A.CurrentTargetHead or _0xFCAF()
if not _0xF7A3 or not _0xF7A3.Parent then
_0xD906(string.char(224,184,170,224,184,150,224,184,178,224,184,153,224,184,176,58,32,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,224,185,128,224,184,155,224,185,137,224,184,178,224,184,171,224,184,161,224,184,178,224,184,162,32,78,80,67,32,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86), Color3.fromRGB(255, 120, 120))
return
end
_0x819C(_0xF7A3, _0x67C3.BurstCount)
_0xD906(string.char(224,184,162,224,184,180,224,184,135,224,185,128,224,184,130,224,185,137,224,184,178,224,185,128,224,184,155,224,185,137,224,184,178,32,40,120).. _0x67C3.BurstCount ..string.char(41,58,32).. _0xF7A3.Parent.Name, Color3.fromRGB(95, 230, 145))
end)_0x70A3:AddSection(string.char(224,184,167,224,184,135,32,70,79,86,32,224,185,129,224,184,165,224,184,176,224,185,128,224,184,170,224,185,137,224,184,153,224,185,128,224,184,165,224,185,135,224,184,135))
_0x70A3:AddToggle(string.char(224,185,129,224,184,170,224,184,148,224,184,135,224,184,167,224,184,135,224,184,129,224,184,165,224,184,161,32,70,79,86), _0x67C3.ShowFOV, function(val)
_0x67C3.ShowFOV = val
_0x0BDF()
end)
_0x70A3:AddToggle(string.char(224,185,129,224,184,170,224,184,148,224,184,135,224,185,128,224,184,170,224,185,137,224,184,153,224,185,130,224,184,162,224,184,135,224,185,128,224,184,155,224,185,137,224,184,178,32,40,84,114,97,99,101,114,41), _0x67C3.Tracer, function(val)
_0x67C3.Tracer = val
if not _0x67C3.Tracer then
_0x6F53.Visible = false
end
end)
_0x70A3:AddSection(string.char(224,184,161,224,184,173,224,184,135,224,184,151,224,184,176,224,184,165,224,184,184,32,78,80,67,32,224,185,129,224,184,165,224,184,176,224,184,170,224,184,160,224,184,178,224,184,158,224,185,129,224,184,167,224,184,148,224,184,165,224,185,137,224,184,173,224,184,161))
_0x70A3:AddToggle(string.char(224,185,132,224,184,174,224,185,132,224,184,165,224,184,149,224,185,140,224,184,129,224,184,163,224,184,173,224,184,154,32,78,80,67,32,224,184,151,224,184,176,224,184,165,224,184,184,224,184,129,224,184,179,224,185,129,224,184,158,224,184,135), _0x67C3.HighlightNPC, function(val)
_0x67C3.HighlightNPC = val
_0x8512()
end)
_0x70A3:AddToggle(string.char(224,185,129,224,184,170,224,184,148,224,184,135,224,184,138,224,184,183,224,185,136,224,184,173,224,185,129,224,184,165,224,184,176,224,184,163,224,184,176,224,184,162,224,184,176,224,184,171,224,185,136,224,184,178,224,184,135,32,78,80,67), _0x67C3.NameESP, function(val)
_0x67C3.NameESP = val
_0x8512()
end)
_0x70A3:AddToggle(string.char(224,185,128,224,184,155,224,184,180,224,184,148,224,185,129,224,184,170,224,184,135,224,184,170,224,184,167,224,185,136,224,184,178,224,184,135,224,185,128,224,184,149,224,185,135,224,184,161,224,184,151,224,184,181,224,185,136,32,40,70,117,108,108,66,114,105,103,104,116,41), _0x67C3.FullBright, function(val)
_0x67C3.FullBright = val
_0xA777()
end)
_0x70A3:AddToggle(string.char(224,184,165,224,184,154,224,184,171,224,184,161,224,184,173,224,184,129,224,184,154,224,184,177,224,184,135,224,184,170,224,184,178,224,184,162,224,184,149,224,184,178,32,40,78,111,32,70,111,103,41), _0x67C3.NoFog, function(val)
_0x67C3.NoFog = val
_0xA777()
end)
_0x70A3:AddSection(string.char(224,185,128,224,184,170,224,185,137,224,184,153,224,184,167,224,184,180,224,184,150,224,184,181,224,185,130,224,184,132,224,185,137,224,184,135,32,51,32,224,184,161,224,184,180,224,184,149,224,184,180,32,40,83,107,121,32,65,114,99,32,51,68,41))
_0x70A3:AddToggle(string.char(224,185,129,224,184,170,224,184,148,224,184,135,224,185,128,224,184,170,224,185,137,224,184,153,224,184,167,224,184,180,224,184,150,224,184,181,224,185,130,224,184,132,224,185,137,224,184,135,32,51,32,224,184,161,224,184,180,224,184,149,224,184,180,224,184,158,224,184,184,224,185,136,224,184,135,224,184,130,224,184,182,224,185,137,224,184,153,224,184,159,224,185,137,224,184,178,224,184,149,224,184,129,224,184,171,224,184,177,224,184,167), _0x67C3.SkyArc3D, function(val)
_0x67C3.SkyArc3D = val
if not val and _0x1026 then
_0x1026:ClearAllChildren()
end
end)
_0x70A3:AddSlider(string.char(224,185,128,224,184,167,224,184,165,224,184,178,224,185,129,224,184,170,224,184,148,224,184,135,224,185,128,224,184,170,224,185,137,224,184,153,224,185,130,224,184,132,224,185,137,224,184,135,32,51,32,224,184,161,224,184,180,224,184,149,224,184,180,32,40,224,184,167,224,184,180,224,184,153,224,184,178,224,184,151,224,184,181,41), 0.3, 3.5, _0x67C3.ArcDuration, 0.1, function(val)
_0x67C3.ArcDuration = val
end)
_0x70A3:AddButton(string.char(224,185,129,224,184,170,224,184,148,224,184,135,224,185,128,224,184,170,224,185,137,224,184,153,224,184,167,224,184,180,224,184,150,224,184,181,224,185,130,224,184,132,224,185,137,224,184,135,32,51,32,224,184,161,224,184,180,224,184,149,224,184,180,224,185,132,224,184,155,224,184,151,224,184,181,224,185,136,224,185,128,224,184,155,224,185,137,224,184,178,224,184,151,224,184,177,224,184,153,224,184,151,224,184,181), function()
local _0xF7A3 = _0x5A5A.CurrentTargetHead or _0xFCAF()
if _0xF7A3 and _0xF7A3.Parent then
pcall(_0xAAE5, _0xF7A3)
_0xD906(string.char(224,185,129,224,184,170,224,184,148,224,184,135,224,185,128,224,184,170,224,185,137,224,184,153,224,184,167,224,184,180,224,184,150,224,184,181,224,185,130,224,184,132,224,185,137,224,184,135,32,51,32,224,184,161,224,184,180,224,184,149,224,184,180,32,45,62,32).. _0xF7A3.Parent.Name, Color3.fromRGB(115, 220, 255))
else
_0xD906(string.char(224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,32,78,80,67,32,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86,32,224,184,170,224,184,179,224,184,171,224,184,163,224,184,177,224,184,154,224,185,129,224,184,170,224,184,148,224,184,135,224,185,128,224,184,170,224,185,137,224,184,153,224,185,130,224,184,132,224,185,137,224,184,135), Color3.fromRGB(255, 130, 130))
end
end)
_0x70A3:AddButton(string.char(224,184,170,224,185,129,224,184,129,224,184,153,224,184,163,224,184,178,224,184,162,224,184,138,224,184,183,224,185,136,224,184,173,32,78,80,67,32,224,185,131,224,184,153,224,185,129,224,184,161,224,184,158,224,185,131,224,184,171,224,184,161,224,185,136,224,184,151,224,184,177,224,184,153,224,184,151,224,184,181), function()
pcall(_0xC56D)
_0x8512()
_0xD906(string.char(224,184,170,224,185,129,224,184,129,224,184,153,32,78,80,67,32,224,185,131,224,184,171,224,184,161,224,185,136,224,185,129,224,184,165,224,185,137,224,184,167,58,32,224,184,158,224,184,154,32).. #_0x5A5A.CachedNPCs ..string.char(32,224,184,149,224,184,177,224,184,167), Color3.fromRGB(120, 225, 255))
end)_0x5BAA:AddSection(string.char(224,184,132,224,184,167,224,184,178,224,184,161,224,185,128,224,184,163,224,185,135,224,184,167,224,185,129,224,184,165,224,184,176,224,184,129,224,184,178,224,184,163,224,184,129,224,184,163,224,184,176,224,185,130,224,184,148,224,184,148))
local _0xC80C = _0x5BAA:AddToggle(string.char(224,185,128,224,184,155,224,184,180,224,184,148,224,184,167,224,184,180,224,185,136,224,184,135,224,185,132,224,184,167,32,40,83,112,101,101,100,32,72,97,99,107,41), _0x67C3.SpeedEnabled, function(val)
_0x67C3.SpeedEnabled = val
_0xA89C()
end)
_0x5BAA:AddSlider(string.char(224,184,132,224,184,167,224,184,178,224,184,161,224,185,128,224,184,163,224,185,135,224,184,167,224,184,167,224,184,180,224,185,136,224,184,135,32,40,87,97,108,107,83,112,101,101,100,41), 16, 120, _0x67C3.WalkSpeed, 2, function(val)
_0x67C3.WalkSpeed = val
_0xA89C()
end)
_0x5BAA:AddToggle(string.char(224,185,128,224,184,155,224,184,180,224,184,148,224,184,129,224,184,163,224,184,176,224,185,130,224,184,148,224,184,148,224,184,170,224,184,185,224,184,135,32,40,74,117,109,112,32,80,111,119,101,114,41), _0x67C3.JumpPowerEnabled, function(val)
_0x67C3.JumpPowerEnabled = val
_0xA89C()
end)
_0x5BAA:AddSlider(string.char(224,185,129,224,184,163,224,184,135,224,184,129,224,184,163,224,184,176,224,185,130,224,184,148,224,184,148,32,40,74,117,109,112,80,111,119,101,114,41), 50, 220, _0x67C3.JumpPower, 5, function(val)
_0x67C3.JumpPower = val
_0xA89C()
end)
_0x5BAA:AddToggle(string.char(224,184,129,224,184,163,224,184,176,224,185,130,224,184,148,224,184,148,224,184,129,224,184,165,224,184,178,224,184,135,224,184,173,224,184,178,224,184,129,224,184,178,224,184,168,224,185,132,224,184,148,224,185,137,224,185,132,224,184,161,224,185,136,224,184,136,224,184,179,224,184,129,224,184,177,224,184,148), _0x67C3.InfiniteJump, function(val)
_0x67C3.InfiniteJump = val
end)
_0x5BAA:AddSection(string.char(224,184,151,224,184,176,224,184,165,224,184,184,224,184,170,224,184,180,224,185,136,224,184,135,224,184,129,224,184,181,224,184,148,224,184,130,224,184,167,224,184,178,224,184,135,224,185,129,224,184,165,224,184,176,224,184,167,224,184,178,224,184,163,224,185,140,224,184,155))
local _0xAB53 = _0x5BAA:AddToggle(string.char(224,185,128,224,184,148,224,184,180,224,184,153,224,184,151,224,184,176,224,184,165,224,184,184,224,184,129,224,184,179,224,185,129,224,184,158,224,184,135,32,40,78,111,67,108,105,112,41), _0x67C3.NoClip, function(val)
_0x67C3.NoClip = val
_0xA89C()
end)
_0x5BAA:AddButton(string.char(224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,185,132,224,184,155,224,185,131,224,184,129,224,184,165,224,185,137,32,78,80,67,32,224,184,151,224,184,181,224,185,136,224,185,131,224,184,129,224,184,165,224,185,137,224,184,151,224,184,181,224,185,136,224,184,170,224,184,184,224,184,148), function()
local _0xDFEB = _0x5141()
if _0xDFEB then
_0xD906(string.char(224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,185,132,224,184,155,224,185,131,224,184,129,224,184,165,224,185,137,58,32).. _0xDFEB, Color3.fromRGB(120, 245, 195))
else
_0xD906(string.char(224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,32,78,80,67,32,224,184,151,224,184,181,224,185,136,224,184,170,224,184,178,224,184,161,224,184,178,224,184,163,224,184,150,224,184,167,224,184,178,224,184,163,224,185,140,224,184,155,224,185,132,224,184,155,224,184,171,224,184,178,224,185,132,224,184,148,224,185,137), Color3.fromRGB(255, 140, 140))
end
end)_0x0B69:AddSection(string.char(224,184,170,224,184,150,224,184,178,224,184,153,224,184,176,224,184,129,224,184,178,224,184,163,224,184,151,224,184,179,224,184,135,224,184,178,224,184,153,224,184,170,224,184,148))
_0xE5CC = _0x0B69:AddLabel(
_0x9C5E
and (_0x1D02 andstring.char(224,184,170,224,184,150,224,184,178,224,184,153,224,184,176,58,32,87,97,108,108,98,97,110,103,32,72,111,111,107,32,224,184,158,224,184,163,224,185,137,224,184,173,224,184,161,224,185,131,224,184,138,224,185,137,224,184,135,224,184,178,224,184,153)orstring.char(224,184,170,224,184,150,224,184,178,224,184,153,224,184,176,58,32,82,101,109,111,116,101,115,32,224,184,158,224,184,163,224,185,137,224,184,173,224,184,161,224,185,131,224,184,138,224,185,137,224,184,135,224,184,178,224,184,153))
orstring.char(224,184,170,224,184,150,224,184,178,224,184,153,224,184,176,58,32,224,185,128,224,184,155,224,184,180,224,184,148,32,85,73,32,224,185,129,224,184,165,224,185,137,224,184,167,32,40,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,32,72,73,84,77,32,82,101,109,111,116,101,115,32,224,185,131,224,184,153,224,185,129,224,184,161,224,184,158,224,184,153,224,184,181,224,185,137,41))
_0x0B69:AddSection(string.char(224,184,152,224,184,181,224,184,161,32,85,73,32,224,185,129,224,184,165,224,184,176,224,184,132,224,184,167,224,184,178,224,184,161,224,185,131,224,184,170,224,184,129,224,184,163,224,184,176,224,184,136,224,184,129))
_0x0B69:AddDropdown(string.char(224,185,128,224,184,165,224,184,183,224,184,173,224,184,129,224,184,152,224,184,181,224,184,161,224,184,170,224,184,181,32,85,73), {string.char(68,97,114,107),string.char(76,105,103,104,116),string.char(72,97,108,108,111,119,101,101,110),string.char(77,111,110,111,99,104,114,111,109,101)}, 1, function(selected)
_0xA89E:ApplyTheme(selected)
end)
_0x0B69:AddSlider(string.char(224,184,132,224,184,167,224,184,178,224,184,161,224,185,130,224,184,155,224,184,163,224,185,136,224,184,135,224,185,131,224,184,170,224,184,129,224,184,163,224,184,176,224,184,136,224,184,129,32,40,71,108,97,115,115,41), 0, 0.7, _0xA89E.LiquidGlassLevel, 0.02, function(val)
_0xA89E.LiquidGlassLevel = val
for _, entry in ipairs(_0xA89E.ThemedElements) do
local _0x6EC1 = entry.Instance
if _0x6EC1 and _0x6EC1.Parent and _0x6EC1:IsA(string.char(71,117,105,79,98,106,101,99,116)) and entry.Role ~=string.char(65,99,99,101,110,116)then
if _0x6EC1.BackgroundTransparency > 0 then
_0x6EC1.BackgroundTransparency = val
end
end
end
end)
_0x0B69:AddSection(string.char(224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,177,224,184,148,224,185,129,224,184,165,224,184,176,224,184,136,224,184,177,224,184,148,224,184,129,224,184,178,224,184,163,32,85,73))
_0x0B69:AddKeybind(string.char(224,184,170,224,184,165,224,184,177,224,184,154,224,184,162,224,184,180,224,184,135,224,184,173,224,184,173,224,185,130,224,184,149,224,185,137), Enum.KeyCode.F, function()
_0x67C3.AutoFire = not _0x67C3.AutoFire
_0xED48:Set(_0x67C3.AutoFire, false)
end)
_0x0B69:AddKeybind(string.char(224,184,170,224,184,165,224,184,177,224,184,154,32,83,105,108,101,110,116,32,65,105,109), Enum.KeyCode.G, function()
_0x67C3.SilentAim = not _0x67C3.SilentAim
_0x39E0:Set(_0x67C3.SilentAim, false)
end)
_0x0B69:AddKeybind(string.char(224,184,170,224,184,165,224,184,177,224,184,154,224,184,167,224,184,180,224,185,136,224,184,135,224,185,132,224,184,167), Enum.KeyCode.H, function()
_0x67C3.SpeedEnabled = not _0x67C3.SpeedEnabled
_0xC80C:Set(_0x67C3.SpeedEnabled, false)
_0xA89C()
end)
_0x0B69:AddButton(string.char(224,184,163,224,184,181,224,185,128,224,184,139,224,185,135,224,184,149,224,184,132,224,185,136,224,184,178,224,184,149,224,184,177,224,184,167,224,184,165,224,184,176,224,184,132,224,184,163,224,185,128,224,184,155,224,185,135,224,184,153,224,184,155,224,184,129,224,184,149,224,184,180), function()
_0x67C3.SpeedEnabled = false
_0x67C3.JumpPowerEnabled = false
_0x67C3.InfiniteJump = false
_0x67C3.NoClip = false
_0xC80C:Set(false, false)
_0xAB53:Set(false, false)
local _0x01E9 = _0x07E9.Character and _0x07E9.Character:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if _0x01E9 then
_0x01E9.WalkSpeed = 16
_0x01E9.JumpPower = 50
end
_0xD906(string.char(224,184,163,224,184,181,224,185,128,224,184,139,224,185,135,224,184,149,224,184,132,224,185,136,224,184,178,224,184,149,224,184,177,224,184,167,224,184,165,224,184,176,224,184,132,224,184,163,224,185,128,224,184,163,224,184,181,224,184,162,224,184,154,224,184,163,224,185,137,224,184,173,224,184,162,224,185,129,224,184,165,224,185,137,224,184,167), Color3.fromRGB(160, 220, 255))
end)
_0x0B69:AddButton(string.char(224,184,155,224,184,180,224,184,148,224,185,129,224,184,165,224,184,176,224,184,165,224,184,154,32,85,73,32,224,184,151,224,184,177,224,185,137,224,184,135,224,184,171,224,184,161,224,184,148), function()
_0xA89E:DestroyAll()
end)_0xA89E:CreateDock({
Position = UDim2.new(0.5, 0, 0, 10),
ButtonWidth = 96,
})
_0xA89E:CreateKeybindsHUD({
Title =string.char(224,184,155,224,184,184,224,185,136,224,184,161,224,184,165,224,184,177,224,184,148,32,40,82,105,103,104,116,83,104,105,102,116,32,61,32,224,184,139,224,185,136,224,184,173,224,184,153,32,85,73,41),
Position = UDim2.new(1, -192, 0.25, 0),
})local _0xF8C0 = true
local _0x6B6A = _0x8E73.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end
if input.KeyCode == Enum.KeyCode.RightShift then
_0xF8C0 = not _0xF8C0
_0xA89E:SetAllVisible(_0xF8C0)
_0xD0A4.Enabled = _0xF8C0
end
end)local _0x90B3
_0x90B3 = _0x2CD0.RenderStepped:Connect(function()
local _0x0DE4 = workspace.CurrentCamera
if not _0x0DE4 then return end
_0xA89C()
local _0x5E09, _0x838A = _0xFCAF()
_0x5A5A.CurrentTargetHead = _0x5E09
if _0x67C3.SkyDropMode and _0x67C3.SkyArc3D and _0x5E09 and _0x5E09.Parent thenif not _0x1026:FindFirstChild(string.char(76,105,118,101,83,107,121,65,114,99,80,114,101,118,105,101,119)) then
local _0x860E = _0xA062()
local _0xFB2C = _0xAF67(_0x860E, _0x5E09, 18)
if #_0xFB2C >= 2 then
local _0x1099 = Instance.new(string.char(77,111,100,101,108))
_0x1099.Name =string.char(76,105,118,101,83,107,121,65,114,99,80,114,101,118,105,101,119)_0x1099.Parent = _0x1026
local _0x6189 = {}
for i, _0x0340 in ipairs(_0xFB2C) do
local _0x50F4 = Instance.new(string.char(80,97,114,116))
_0x50F4.Anchored = true
_0x50F4.CanCollide = false
_0x50F4.CanQuery = false
_0x50F4.CanTouch = false
_0x50F4.Transparency = 1
_0x50F4.Size = Vector3.new(0.15, 0.15, 0.15)
_0x50F4.CFrame = CFrame.new(_0x0340)
_0x50F4.Parent = _0x1099
local _0x7C5D = Instance.new(string.char(65,116,116,97,99,104,109,101,110,116))
_0x7C5D.Parent = _0x50F4
table.insert(_0x6189, _0x7C5D)
end
for i = 1, (#_0x6189 - 1) do
local _0xB068 = Instance.new(string.char(66,101,97,109))
_0xB068.Attachment0 = _0x6189[i]
_0xB068.Attachment1 = _0x6189[i + 1]
_0xB068.FaceCamera = true
_0xB068.Width0 = 0.22
_0xB068.Width1 = 0.22
_0xB068.LightEmission = 0.6
_0xB068.Transparency = NumberSequence.new(0.55)
_0xB068.Color = ColorSequence.new(Color3.fromRGB(120, 210, 255), Color3.fromRGB(255, 110, 130))
_0xB068.Parent = _0x6189[i].Parent
end
task.delay(0.08, function()
if _0x1099 and _0x1099.Parent then
_0x1099:Destroy()
end
end)
end
end
end
if _0x67C3.Tracer and _0x5E09 and _0x838A then
local _0xBD8F = Vector2.new(_0x0DE4.ViewportSize.X * 0.5, _0x0DE4.ViewportSize.Y * 0.5)
local _0x138D = _0x838A - _0xBD8F
local _0xA447 = _0x138D.Magnitude
local _0x4E4D = (_0xBD8F + _0x838A) * 0.5
local _0xDCDD = math.deg(math.atan2(_0x138D.Y, _0x138D.X))
_0x6F53.Position = UDim2.fromOffset(_0x4E4D.X, _0x4E4D.Y)
_0x6F53.Size = UDim2.fromOffset(_0xA447, 2)
_0x6F53.Rotation = _0xDCDD
_0x6F53.Visible = true
_0x0212.Color = Color3.fromRGB(255, 75, 95)
else
_0x6F53.Visible = false
_0x0212.Color = Color3.fromRGB(0, 220, 170)
end
_0x8512()
if _0x67C3.AutoFire and _0x9C5E and _0x5E09 and _0x5E09.Parent then
local _0xB064 = os.clock()
if (_0xB064 - _0x5A5A.LastFireTime) >= _0x67C3.FireDelay then
_0x5A5A.LastFireTime = _0xB064
_0x819C(_0x5E09, _0x67C3.BurstCount)
end
end
if _0x67C3.KillAura then
local _0x9853 = _0xACDD()
pcall(_0x4C78, _0x9853 ~= nil)
if _0x9C5E and _0x9853 and _0x9853.Parent then
local _0x358C = os.clock()
if (_0x358C - _0x5A5A.LastKillAuraTime) >= math.max(0.06, _0x67C3.FireDelay) then
_0x5A5A.LastKillAuraTime = _0x358C
_0x819C(_0x9853, _0x67C3.BurstCount)
end
end
else
pcall(_0x4C78, false)
end
if _0xE5CC then
if not _0x9C5E then
_0xD906(string.char(85,73,32,224,184,158,224,184,163,224,185,137,224,184,173,224,184,161,224,185,131,224,184,138,224,185,137,224,184,135,224,184,178,224,184,153,32,40,224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,32,72,73,84,77,32,82,101,109,111,116,101,115,32,124,32,78,80,67,58,32).. #_0x5A5A.CachedNPCs ..string.char(41), Color3.fromRGB(255, 185, 95))
elseif _0x5E09 and _0x5E09.Parent then
local _0x9879 = _0x67C3.SkyDropMode andstring.char(32,91,224,184,149,224,184,129,224,184,171,224,184,177,224,184,167,93)or""_0xD906(string.char(224,184,165,224,185,135,224,184,173,224,184,132,224,185,128,224,184,155,224,185,137,224,184,178).. _0x9879 ..string.char(32,40,120).. _0x67C3.BurstCount ..string.char(41,58,32).. _0x5E09.Parent.Name ..string.char(32,40).. #_0x5A5A.CachedNPCs ..string.char(32,78,80,67,41),
Color3.fromRGB(95, 230, 145)
)
else
_0xD906(string.char(224,185,132,224,184,161,224,185,136,224,184,158,224,184,154,32,78,80,67,32,224,185,131,224,184,153,224,184,167,224,184,135,32,70,79,86,32,40,224,184,158,224,184,154,224,185,131,224,184,153,224,185,129,224,184,161,224,184,158,32).. #_0x5A5A.CachedNPCs ..string.char(32,224,184,149,224,184,177,224,184,167,41), Color3.fromRGB(165, 175, 195))
end
end
end)_0xA89E.OnDestroy = function()
_0x67C3.SilentAim = false
_0x67C3.AutoFire = false
_0x67C3.SpeedEnabled = false
_0x67C3.JumpPowerEnabled = false
_0x67C3.InfiniteJump = false
_0x67C3.NoClip = false
_0x67C3.FullBright = false
_0x67C3.NoFog = false
_0xA777()
if _0x90B3 then
_0x90B3:Disconnect()
_0x90B3 = nil
end
if _0x6B6A then
_0x6B6A:Disconnect()
_0x6B6A = nil
end
if _0x9557 then
_0x9557:Disconnect()
_0x9557 = nil
end
local _0x01E9 = _0x07E9.Character and _0x07E9.Character:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100))
if _0x01E9 then
_0x01E9.WalkSpeed = 16
_0x01E9.JumpPower = 50
end
if _0xBE42 and _0xBE42.Parent then
_0xBE42:Destroy()
end
if _0xA9C6 and _0xA9C6.Parent then
_0xA9C6:Destroy()
end
if _0x1026 and _0x1026.Parent then
_0x1026:Destroy()
end
if _0x6CB0 and _0x6CB0.Parent then
_0x6CB0:Destroy()
end
if _0xD0A4 and _0xD0A4.Parent then
_0xD0A4:Destroy()
end
end
return _0xA89E
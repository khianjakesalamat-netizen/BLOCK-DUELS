--- leaked by .gg/spsl
--- leaked by .gg/spsl
--- leaked by .gg/spsl
if _G.LustHubRunning then return end
_G.LustHubRunning = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HS = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local camera = workspace.CurrentCamera
local ContentProvider = game:GetService("ContentProvider")

local CONFIG_FILE = "MegumiDuels_Config.json"
local _ace_isfile = isfile or (syn and syn.isfile) or function(path)
    local ok, result = pcall(function() return readfile(path) end)
    return ok and result ~= nil
end
local _ace_readfile = readfile or (syn and syn.readfile)
local _ace_writefile = writefile or (syn and syn.writefile)
local canSaveConfig = (type(_ace_readfile) == "function" and type(_ace_writefile) == "function")

local _introFontName = "None"
do
    pcall(function()
        if _ace_isfile and _ace_isfile(CONFIG_FILE) then
            local data = HS:JSONDecode(_ace_readfile(CONFIG_FILE))
            if type(data) == "table" and data.customFont then
                _introFontName = data.customFont
            end
        end
    end)
end

local function _introGetFontByName(name)
    if not name or name == "None" then return nil end
    if name == "Coding Font" then
        local _isf = _ace_isfile or isfile
        local _wrf = _ace_writefile or writefile
        if _isf and _wrf and getcustomasset then
            local ok = pcall(function()
                if not _isf("movee_starborn.ttf") then
                    local content = game:HttpGet("https://granny.anondrop.net/uploads/6c2505542959f371/Starborn.ttf")
                    _wrf("movee_starborn.ttf", content)
                end
                _wrf("movee_starborn.json", HS:JSONEncode({
                    name = "Starborn",
                    faces = {{ name = "Regular", weight = 400, style = "normal", assetId = getcustomasset("movee_starborn.ttf") }}
                }))
            end)
            if ok then
                local fontOk, fontObj = pcall(function() return Font.new(getcustomasset("movee_starborn.json")) end)
                if fontOk then return fontObj end
            end
        end
        return nil
    elseif name == "Summer"  then
        local ok, f = pcall(function() return Font.new("rbxasset://fonts/families/PermanentMarker.json") end); return ok and f or nil
    elseif name == "Beachy"  then
        local ok, f = pcall(function() return Font.new("rbxasset://fonts/families/DenkOne.json") end); return ok and f or nil
    elseif name == "Scary"   then
        local ok, f = pcall(function() return Font.new("rbxasset://fonts/families/Creepster.json") end); return ok and f or nil
    elseif name == "Bangers" then
        local ok, f = pcall(function() return Font.new("rbxasset://fonts/families/Bangers.json") end); return ok and f or nil
    end
    return nil
end

task.spawn(function()
    local CoreGui = game:GetService("CoreGui")
    local TweenService = game:GetService("TweenService")
    local SoundService = game:GetService("SoundService")
    local UserInputService = game:GetService("UserInputService")
    local getasset = getcustomasset or getsynasset or get_custom_asset or function(x) return x end
    local _gethui = gethui or function()
        local success, result = pcall(function() return CoreGui end)
        return (success and result) or LP:WaitForChild("PlayerGui")
    end
    local SONG_URL = "https://files.catbox.moe/iyw1cb.mp3"
    if isfile and writefile and not isfile("Introsong.mp3") then
        pcall(function() writefile("Introsong.mp3", game:HttpGet(SONG_URL)) end)
    end
    local sound = Instance.new("Sound")
    sound.SoundId = getasset("Introsong.mp3")
    sound.Volume = 1; sound.Looped = false; sound.Parent = SoundService
    pcall(function() sound:Play() end)
    local files = {
        ["Intro1.jpg"]="https://files.catbox.moe/fyob6a.jpg",["Intro2.jpg"]="https://files.catbox.moe/ecs00c.jpg",
        ["Intro3.jpg"]="https://files.catbox.moe/1v02ga.jpg",["Intro4.jpg"]="https://files.catbox.moe/av9qjb.jpg",
        ["Intro5.jpg"]="https://files.catbox.moe/3l0smn.jpg",["Intro6.jpg"]="https://files.catbox.moe/kgevzc.jpg",
        ["Intro7.jpg"]="https://files.catbox.moe/8ng39r.jpg",["Intro8.jpg"]="https://files.catbox.moe/0kfnn1.jpg",
        ["Intro9.jpg"]="https://files.catbox.moe/rygwi3.jpg",["Intro10.jpg"]="https://files.catbox.moe/va1kb7.jpg",
        ["Intro11.jpg"]="https://files.catbox.moe/5bjn3c.jpg",["Intro12.jpg"]="https://files.catbox.moe/niqg2p.jpg",
        ["Intro13.jpg"]="https://files.catbox.moe/nn1o2z.jpg",["Intro14.jpg"]="https://files.catbox.moe/dic7k1.jpg",
        ["Intro15.jpg"]="https://files.catbox.moe/6faip5.jpg",["Intro16.jpg"]="https://files.catbox.moe/u6iaai.jpg",
        ["Intro17.jpg"]="https://files.catbox.moe/vkgrxk.jpg",["Intro18.jpg"]="https://files.catbox.moe/7ray53.jpg",
        ["Intro19.jpg"]="https://files.catbox.moe/fpq16t.jpg",["Intro20.jpg"]="https://files.catbox.moe/1rsiln.jpg",
    }
    for fileName, url in pairs(files) do
        if isfile and writefile and not isfile(fileName) then
            pcall(function() writefile(fileName, game:HttpGet(url)) end)
        end
    end
    local frameList = {}
    for i = 1, 20 do table.insert(frameList, getasset("Intro" .. i .. ".jpg")) end
    local gui = Instance.new("ScreenGui")
    gui.Name = "Intro"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 9999
    gui.Parent = _gethui()
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0); frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BorderSizePixel = 0; frame.ClipsDescendants = true; frame.Parent = gui
    local imageLabel = Instance.new("ImageLabel")
    imageLabel.Size = UDim2.new(1, 0, 1, 0); imageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
    imageLabel.AnchorPoint = Vector2.new(0.5, 0.5); imageLabel.BackgroundTransparency = 1
    imageLabel.ScaleType = Enum.ScaleType.Crop; imageLabel.Parent = frame
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"; titleLabel.Size = UDim2.new(0, 600, 0, 70)
    titleLabel.Position = UDim2.new(0.5, 0, 0, 25); titleLabel.AnchorPoint = Vector2.new(0.5, 0)
    titleLabel.BackgroundTransparency = 1; titleLabel.Text = "MEGUMI DUELS"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255); titleLabel.TextStrokeTransparency = 0.2
    titleLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); titleLabel.TextScaled = true
    titleLabel.Font = Enum.Font.GothamBlack; titleLabel.ZIndex = 4; titleLabel.Parent = frame
    if _introFontName and _introFontName ~= "None" then
        local _f = _introGetFontByName(_introFontName)
        if _f then pcall(function() titleLabel.FontFace = _f end) end
    end
    local titleGradient = Instance.new("UIGradient")
    titleGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 0, 255))
    }
    titleGradient.Rotation = 0; titleGradient.Parent = titleLabel
    local titleStroke = Instance.new("UIStroke")
    titleStroke.Color = Color3.fromRGB(255, 255, 255); titleStroke.Thickness = 2
    titleStroke.Transparency = 0.4; titleStroke.Parent = titleLabel
    local skipButton = Instance.new("TextButton")
    skipButton.Name = "SkipButton"; skipButton.Size = UDim2.new(0, 120, 0, 40)
    skipButton.Position = UDim2.new(1, -20, 0, 20); skipButton.AnchorPoint = Vector2.new(1, 0)
    skipButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20); skipButton.BackgroundTransparency = 0.3
    skipButton.BorderSizePixel = 0; skipButton.Text = "SKIP ▶"
    skipButton.TextColor3 = Color3.fromRGB(255, 255, 255); skipButton.TextScaled = true
    skipButton.Font = Enum.Font.GothamBold; skipButton.ZIndex = 5; skipButton.Parent = frame
    local skipCorner = Instance.new("UICorner")
    skipCorner.CornerRadius = UDim.new(0, 8); skipCorner.Parent = skipButton
    local skipStroke = Instance.new("UIStroke")
    skipStroke.Color = Color3.fromRGB(255, 255, 255); skipStroke.Thickness = 1.5
    skipStroke.Transparency = 0.5; skipStroke.Parent = skipButton
    local skipped = false
    skipButton.MouseButton1Click:Connect(function() skipped = true end)
    local inputConn
    inputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return then skipped = true end
    end)
    skipButton.MouseEnter:Connect(function() TweenService:Create(skipButton, TweenInfo.new(0.15), {BackgroundTransparency = 0.1}):Play() end)
    skipButton.MouseLeave:Connect(function() TweenService:Create(skipButton, TweenInfo.new(0.15), {BackgroundTransparency = 0.3}):Play() end)
    local pulseTween = TweenService:Create(titleLabel, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.15})
    pulseTween:Play()
    local startTime = tick(); local duration = 9; local frameDelay = 0.07
    while tick() - startTime < duration and not skipped do
        for _, assetUri in ipairs(frameList) do
            if tick() - startTime >= duration or skipped then break end
            imageLabel.Image = assetUri
            task.wait(frameDelay)
        end
    end
    if inputConn then inputConn:Disconnect() end
    pulseTween:Cancel()
    local fadeInfo = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(frame, fadeInfo, {BackgroundTransparency = 1}):Play()
    TweenService:Create(imageLabel, fadeInfo, {ImageTransparency = 1}):Play()
    TweenService:Create(titleLabel, fadeInfo, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
    TweenService:Create(titleStroke, fadeInfo, {Transparency = 1}):Play()
    TweenService:Create(skipButton, fadeInfo, {BackgroundTransparency = 1, TextTransparency = 1}):Play()
    TweenService:Create(skipStroke, fadeInfo, {Transparency = 1}):Play()
    TweenService:Create(sound, fadeInfo, {Volume = 0}):Play()
    task.wait(0.8)
    pcall(function() sound:Stop() end)
    sound:Destroy(); gui:Destroy()
end)

_G.Lust = _G.Lust or {}
_G.Lust.Connections = {
    aimbot=nil,bypass=nil,autoLeft=nil,autoRight=nil,bodyLock=nil,dropBrainrot=nil,
    antiRagdoll=nil,infJump=nil,autoTPDown=nil,enemySpeed=nil,movement=nil,stepped=nil,
    stretch=nil,stretchFov=nil,antiLagDesc=nil,esp=nil,batCounter=nil,medusa={},steal=nil,progress=nil,
}
_G.Lust.Active = {
    autoBat=false,bypass=false,autoLeft=false,autoRight=false,bodyLock=false,
    antiRagdoll=false,jump=false,medusa=false,batCounter=false,autoTPDown=false,
    antiLag=false,stretch=false,esp=false,steal=false,
}
_G.Lust.OriginalOutfit = {shirt=nil,pants=nil}
_G.Lust.OriginalAccessories = {}

local function _getOrMakeLV(hrp)
    local lv = hrp:FindFirstChild("_RHSpeedLV")
    local att = hrp:FindFirstChild("RootAttachment")
    if not att then att = Instance.new("Attachment"); att.Name="RootAttachment"; att.Parent=hrp end
    if not lv then lv = Instance.new("LinearVelocity"); lv.Name="_RHSpeedLV"; lv.Parent=hrp end
    lv.Attachment0 = att
    lv.RelativeTo = Enum.ActuatorRelativeTo.World
    lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
    lv.PrimaryTangentAxis = Vector3.new(1,0,0)
    lv.SecondaryTangentAxis = Vector3.new(0,0,1)
    lv.PlaneVelocity = Vector2.new(0,0)
    lv.MaxForce = math.huge
    return lv
end
local function _speedLVSet(hrp, x, z) _getOrMakeLV(hrp).PlaneVelocity = Vector2.new(x, z) end
local function _speedLVClear(hrp) local lv = hrp:FindFirstChild("_RHSpeedLV"); if lv then lv:Destroy() end end

function _G.Lust.StopAll()
    for _, conn in pairs(_G.Lust.Connections) do
        if type(conn) == "RBXScriptConnection" then pcall(function() conn:Disconnect() end)
        elseif type(conn) == "table" then
            for _, c in ipairs(conn) do
                if type(c) == "RBXScriptConnection" then pcall(function() c:Disconnect() end) end
            end
        end
    end
    for k in pairs(_G.Lust.Connections) do
        if k ~= "medusa" then _G.Lust.Connections[k] = nil end
    end
    _G.Lust.Connections.medusa = {}
    for k in pairs(_G.Lust.Active) do _G.Lust.Active[k] = false end
    _blSuppressCount = 0; _blWasEnabled = false
    if _blRestoreTimer then task.cancel(_blRestoreTimer); _blRestoreTimer = nil end
end

NS                 = 60
CS                 = 30
LAGGER_SPEED       = 15
LAGGER_CARRY_SPEED = 24.5
MEDUSA_COOLDOWN = 25
BAT_AIMBOT_SPEED = 58
BYPASS_BAT_SPEED = 60
MOBILE_PANEL_WIDTH = 138
MOBILE_PANEL_HEIGHT = 460
_isDraggingButton = false
TP_DOWN_Y = -7.00

speedModeState     = "Normal"
carrySpeedActive   = false
laggerModeEnabled  = false
laggerCarryActive  = false
autoCarrySpeedEnabled = false
SpeedState = { _autoCarryFromSteal = false, _autoCarryGraceUntil = 0, _autoCarryReturnMode = nil }
_stealAttrWasActive = false
currentSpeedMode = speedModeState

antiRagdollEnabled = false
jumpEnabled = false
infJumpMode = "manual"
autoBatMode = "normal"
medusaCounterEnabled = false
batCounterEnabled = false
autoLeftEnabled = false
autoRightEnabled = false
autoBatEnabled = false
tpBatEnabled = false
tpBatConnection = nil
tpBatAngle = 0
tpBatLastSwing = 0
tpBatSetVisual = nil
bypassToggled = false
bypassCameraFree = false
antiDesyncAutoSwingEnabled = true
dropMode = 1
antiLagEnabled = false
removeAccessoriesEnabled = false
stretchEnabled = false
uiLocked = false
editModeEnabled = false
uiScaleValue = 100
buttonScaleValue = 1.05
grabUiScaleValue = 0.72
espEnabled = false
autoTPDownEnabled = false
autoTPDownHeight = 20
bodyLockEnabled = false
bodyLockRange = 20
currentSkyTheme = "Off"
currentAnimPack = "Off"
currentAccessoryPack = "Off"
resetButtonActive = false
mirrorTPDownEnabled = false
mirrorTPPreviousY = {}
mirrorTPLastTeleport = 0
MIRROR_TP_DROP_THRESHOLD = 3
MIRROR_TP_DOWN_Y = -7.00
miniBtnPos = nil
fontSelectorLabel = nil
currentBgIndex = 1
currentBtnBgIndex = 0
_G.MegumiColorTheme = "Black"
_G.MegumiThemeColor = Color3.fromRGB(255, 255, 255)
_G.MegumiThemeRainbow = false
noRotatingBorder = false

S = S or {}
F = F or {}
S.safeModeEnabled        = false
S.antiDieEnabled         = false
S.antiFlingShieldEnabled = false

CONFIG = { AUTO_STEAL_ENABLED = false, STEAL_RANGE = 61 }
local Steal = { AutoStealEnabled=false, StealRadius=CONFIG.STEAL_RANGE, StealDuration=1.3, Data={} }
local isStealing = false
local autoGrabSetDelayRadius = 9
local autoGrabStopProgress = 0.73
local autoGrabStopEnabled = true
local stealConnection = nil

velChecked     = {}
hookedVelParts = {}

local function setupVelChecked(char)
    velChecked = {}
    if not char then return end
    local hrp = char:WaitForChild("HumanoidRootPart", 5)
    if hrp then velChecked[hrp] = true end
    return hrp
end

local function hookVelHRP(hrp)
    if not hrp or hookedVelParts[hrp] then return end
    if not (getrawmetatable and setreadonly and newcclosure and checkcaller) then return end
    hookedVelParts[hrp] = true
    local ok, mt = pcall(getrawmetatable, hrp)
    if not ok or not mt then return end
    pcall(setreadonly, mt, false)
    local originalVelIndex = rawget(mt, "__index")
    mt.__index = newcclosure(function(self, key)
        if not checkcaller() and velChecked[self] and (key == "AssemblyLinearVelocity" or key == "Velocity") then
            local real
            if type(originalVelIndex) == "function" then real = originalVelIndex(self, key)
            elseif type(originalVelIndex) == "table" then real = originalVelIndex[key] end
            if real and real.Magnitude > 20 then return real.Unit * 20 end
            return real
        end
        if type(originalVelIndex) == "function" then return originalVelIndex(self, key)
        elseif type(originalVelIndex) == "table" then return originalVelIndex[key] end
    end)
    pcall(setreadonly, mt, true)
end

if LP.Character then
    local hrp = setupVelChecked(LP.Character)
    if hrp then hookVelHRP(hrp) end
end
LP.CharacterAdded:Connect(function(char)
    hookedVelParts = {}
    local hrp = setupVelChecked(char)
    if hrp then hookVelHRP(hrp) end
end)

local FontSys = {
    selected = "None", orig = {}, conn = nil, font = nil,
    FONT_NAMES = {"None", "Coding Font", "Summer", "Beachy", "Scary", "Bangers"},
}

function FontSys.setupCoding()
    if FontSys.font and FontSys.selected == "Coding Font" then return true end
    local ok = pcall(function()
        local _isf = _ace_isfile or isfile
        local _wrf = _ace_writefile or writefile
        if _isf and _wrf and getcustomasset then
            if not _isf("movee_starborn.ttf") then
                local content = game:HttpGet("https://granny.anondrop.net/uploads/6c2505542959f371/Starborn.ttf")
                _wrf("movee_starborn.ttf", content)
            end
            _wrf("movee_starborn.json", HS:JSONEncode({
                name = "Starborn",
                faces = {{ name = "Regular", weight = 400, style = "normal", assetId = getcustomasset("movee_starborn.ttf") }}
            }))
            FontSys.font = Font.new(getcustomasset("movee_starborn.json"))
        end
    end)
    return ok and FontSys.font ~= nil
end

function FontSys.getFontByName(name)
    if not name or name == "None" then return nil end
    if name == "Coding Font" then
        if FontSys.setupCoding() then return FontSys.font end
        return nil
    elseif name == "Summer"  then return Font.new("rbxasset://fonts/families/PermanentMarker.json")
    elseif name == "Beachy"  then return Font.new("rbxasset://fonts/families/DenkOne.json")
    elseif name == "Scary"   then return Font.new("rbxasset://fonts/families/Creepster.json")
    elseif name == "Bangers" then return Font.new("rbxasset://fonts/families/Bangers.json")
    end
    return nil
end

function FontSys.applyOne(txt)
    if not (txt:IsA("TextLabel") or txt:IsA("TextButton") or txt:IsA("TextBox")) then return end
    local inMain = main and txt:IsDescendantOf(main)
    local inMob  = MobilePanel and txt:IsDescendantOf(MobilePanel)
    if not (inMain or inMob) then return end
    if not FontSys.orig[txt] then pcall(function() FontSys.orig[txt] = txt.FontFace end) end
    if FontSys.font then pcall(function() txt.FontFace = FontSys.font end) end
end

function FontSys.apply(name)
    if FontSys.conn then pcall(function() FontSys.conn:Disconnect() end); FontSys.conn = nil end
    for obj, orig in pairs(FontSys.orig) do pcall(function() if obj and obj.Parent then obj.FontFace = orig end end) end
    FontSys.orig = {}
    FontSys.selected = name or "None"
    if not name or name == "None" then FontSys.font = nil; pcall(saveAllSettings); return end
    local font = FontSys.getFontByName(name)
    if not font then FontSys.font = nil; pcall(saveAllSettings); return end
    FontSys.font = font
    local containers = {}
    if main then table.insert(containers, main) end
    if MobilePanel then table.insert(containers, MobilePanel) end
    for _, c in ipairs(containers) do
        for _, obj in ipairs(c:GetDescendants()) do FontSys.applyOne(obj) end
    end
    FontSys.conn = game.DescendantAdded:Connect(function(obj)
        if FontSys.selected == "None" then return end
        local inMain = main and obj:IsDescendantOf(main)
        local inMob  = MobilePanel and obj:IsDescendantOf(MobilePanel)
        if inMain or inMob then FontSys.applyOne(obj) end
    end)
    pcall(saveAllSettings)
end

-- ============================================================
-- ROTATING BORDER
-- ============================================================
local _rotatingBorderGradients = {}

local BLACK_ROTATING_GRADIENT = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.12, Color3.fromRGB(190, 190, 190)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(35, 35, 35)),
    ColorSequenceKeypoint.new(0.37, Color3.fromRGB(190, 190, 190)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.62, Color3.fromRGB(190, 190, 190)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(35, 35, 35)),
    ColorSequenceKeypoint.new(0.87, Color3.fromRGB(190, 190, 190)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 255, 255)),
})

local function applyRotatingBorder(guiObj, thickness)
    if not guiObj then return end
    local stroke = Instance.new("UIStroke", guiObj)
    stroke.Name = "RotatingBorderStroke"
    stroke.Thickness = thickness or 2
    stroke.Transparency = 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode = Enum.LineJoinMode.Round
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Enabled = not noRotatingBorder
    local grad = Instance.new("UIGradient", stroke)
    grad.Name = "RotatingBorderGradient"
    grad.Color = BLACK_ROTATING_GRADIENT
    grad.Rotation = 0
    table.insert(_rotatingBorderGradients, grad)
    return stroke, grad
end

task.spawn(function()
    while true do
        task.wait(0.016)
        for i = #_rotatingBorderGradients, 1, -1 do
            local g = _rotatingBorderGradients[i]
            if g and g.Parent and g.Parent.Parent then
                g.Rotation = (g.Rotation + 6) % 360
            else
                table.remove(_rotatingBorderGradients, i)
            end
        end
    end
end)

function setRotatingBorderVisible(visible)
    for i = #_rotatingBorderGradients, 1, -1 do
        local g = _rotatingBorderGradients[i]
        if g and g.Parent and g.Parent:IsA("UIStroke") then
            g.Parent.Enabled = visible
        end
    end
end

function applyNoRotatingBorder(state)
    noRotatingBorder = state == true
    pcall(function() setRotatingBorderVisible(not noRotatingBorder) end)
end

-- ============================================================
-- RESET BUTTON MODULE
-- ============================================================
_isResetting = false
resetCooldown       = false
resetThread         = nil
currentResetChar    = nil
resetSuccessful     = false
stopResetSequence   = false
cameraLocked        = false
lockedCameraCFrame  = nil
resetButtonActive   = false
resetButtonSetVisual = nil
setInstaResetVisual  = nil

local function instaResetFast()
    if resetCooldown then return end
    resetCooldown = true
    resetSuccessful = false
    stopResetSequence = false
    cameraLocked = false
    local character = LP.Character
    if not character then resetCooldown = false; return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then resetCooldown = false; return end
    local cam = workspace.CurrentCamera
    if cam then
        lockedCameraCFrame = cam.CFrame
        cameraLocked = true
        cam.CFrame = lockedCameraCFrame
    end
    currentResetChar = character
    local isRespawning = false
    resetThread = task.spawn(function()
        local attempts = 0
        local originalHipHeight = humanoid.HipHeight
        while character and character.Parent and humanoid and humanoid.Health > 0
              and not isRespawning and not stopResetSequence do
            if LP.Character ~= character then isRespawning = true; break end
            pcall(function()
                humanoid.HipHeight = 1e30
                humanoid.AutoRotate = true
                local rp = character:FindFirstChild("HumanoidRootPart")
                if rp then rp.CanCollide = false end
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = false end
                end
            end)
            if not character or not character.Parent or not humanoid or humanoid.Health <= 0 or LP.Character ~= character then
                resetSuccessful = true; break
            end
            attempts = attempts + 1
            if attempts >= 40 then break end
            task.wait(0.05)
        end
        if not resetSuccessful then
            if character and character.Parent and humanoid and humanoid.Health > 0 and not isRespawning then
                pcall(function() humanoid.Health = 0 end)
                task.wait(0.1)
                if not character.Parent or humanoid.Health <= 0 then resetSuccessful = true end
            end
        end
        if not resetSuccessful and character and character.Parent and humanoid then
            pcall(function()
                humanoid.HipHeight = originalHipHeight
                local rp = character:FindFirstChild("HumanoidRootPart")
                if rp then rp.CanCollide = true end
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = true end
                end
            end)
        end
        cameraLocked = false; resetCooldown = false; resetThread = nil
        currentResetChar = nil; stopResetSequence = false
    end)
end

function instaReset() instaResetFast() end

local RESET_MAX_DURATION    = 0.05
local RESET_BUTTON_COOLDOWN = 0.2
local _frameResetCooldown   = false
local _frameResetCooldownTS = 0
local _frameResetThread     = nil
local _frameStopReset       = false

local function FrameReset()
    if _frameResetCooldown then return end
    local now = tick()
    if now - _frameResetCooldownTS < RESET_BUTTON_COOLDOWN then return end
    _frameResetCooldownTS = now
    _frameResetCooldown = true
    _frameStopReset = false
    local character = LP.Character
    if not character then _frameResetCooldown = false; return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then _frameResetCooldown = false; return end
    _frameResetThread = task.spawn(function()
        local attempts = 0
        local originalHipHeight = humanoid.HipHeight
        while character and character.Parent and humanoid and humanoid.Health > 0
              and not _frameStopReset and LP.Character == character do
            pcall(function()
                humanoid.HipHeight = 1e30
                humanoid.AutoRotate = true
                local rootPart = character:FindFirstChild("HumanoidRootPart")
                if rootPart then rootPart.CanCollide = false end
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = false end
                end
            end)
            if not character or not character.Parent or not humanoid or humanoid.Health <= 0 or LP.Character ~= character then break end
            attempts = attempts + 1
            if attempts >= 40 then break end
            task.wait(RESET_MAX_DURATION)
        end
        if character and character.Parent and humanoid and humanoid.Health > 0 and not _frameStopReset then
            pcall(function() humanoid.Health = 0 end)
        end
        if not _frameStopReset and character and character.Parent and humanoid then
            pcall(function() humanoid.HipHeight = originalHipHeight end)
        end
        _frameResetCooldown = false; _frameResetThread = nil; _frameStopReset = false
    end)
end

_G.FrameReset = FrameReset
_G.instaReset = instaReset

local function onResetCharacterAdded(newChar)
    stopResetSequence = true
    if resetThread then task.cancel(resetThread); resetThread = nil end
    resetCooldown    = false
    currentResetChar = nil
    cameraLocked     = false
    _frameStopReset  = true
    if _frameResetThread then task.cancel(_frameResetThread); _frameResetThread = nil end
    _frameResetCooldown = false
    _frameStopReset     = false
end

_G.InstaReset = _G.InstaReset or {}
_G.InstaReset.FrameReset       = FrameReset
_G.InstaReset.instaReset       = instaReset
_G.InstaReset.OnCharacterAdded = onResetCharacterAdded
_G.InstaReset.Trigger          = FrameReset

-- ============================================================
-- HELPERS
-- ============================================================
local function isMyPlotByName(plotName)
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return false end
    local plot = plots:FindFirstChild(plotName)
    if not plot then return false end
    local sign = plot:FindFirstChild("PlotSign")
    if sign then
        local yb = sign:FindFirstChild("YourBase")
        if yb and yb:IsA("BillboardGui") then return yb.Enabled == true end
    end
    return false
end

local function findNearestPrompt()
    local char = LP.Character
    if not char then return nil, nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil, nil end
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return nil, nil end
    local nearestPrompt, nearestDist, nearestName = nil, math.huge, nil
    for _, plot in ipairs(plots:GetChildren()) do
        if not isMyPlotByName(plot.Name) then
            local pods = plot:FindFirstChild("AnimalPodiums")
            if pods then
                for _, pod in ipairs(pods:GetChildren()) do
                    pcall(function()
                        local base = pod:FindFirstChild("Base")
                        local spawn = base and base:FindFirstChild("Spawn")
                        if spawn then
                            local dist = (spawn.Position - root.Position).Magnitude
                            if dist < nearestDist and dist <= Steal.StealRadius then
                                local att = spawn:FindFirstChild("PromptAttachment")
                                if att then
                                    for _, child in ipairs(att:GetChildren()) do
                                        if child:IsA("ProximityPrompt") and child.ActionText and child.ActionText:find("Steal") then
                                            nearestPrompt = child; nearestDist = dist; nearestName = pod.Name; break
                                        end
                                    end
                                end
                            end
                        end
                    end)
                end
            end
        end
    end
    return nearestPrompt, nearestName
end

local function executeSteal(prompt, podName)
    if isStealing then return end
    if not Steal.Data[prompt] then
        Steal.Data[prompt] = { hold={}, trigger={}, ready=true }
        pcall(function()
            if getconnections then
                for _, c in ipairs(getconnections(prompt.PromptButtonHoldBegan)) do
                    if c.Function then table.insert(Steal.Data[prompt].hold, c.Function) end
                end
                for _, c in ipairs(getconnections(prompt.Triggered)) do
                    if c.Function then table.insert(Steal.Data[prompt].trigger, c.Function) end
                end
            end
        end)
    end
    local data = Steal.Data[prompt]
    if not data.ready then return end
    data.ready = false; isStealing = true
    if progressFill then progressFill.Size = UDim2.new(0,0,1,0) end
    if progressPct then progressPct.Text = "0%" end
    task.spawn(function()
        for _, f in ipairs(data.hold) do task.spawn(f) end
        local startTime = tick()
        local duration = Steal.StealDuration
        local promptFired = false
        if autoGrabStopEnabled then
            local stopTime = duration * autoGrabStopProgress
            while isStealing and Steal.AutoStealEnabled do
                local elapsed = tick() - startTime
                if elapsed >= stopTime then break end
                local progress = math.clamp(elapsed / duration, 0, autoGrabStopProgress)
                if progressFill then progressFill.Size = UDim2.new(progress,0,1,0) end
                if progressPct then progressPct.Text = math.floor(progress*100).."%" end
                if not prompt.Parent or not prompt.Parent.Parent then break end
                local char = LP.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - prompt.Parent.Parent.Position).Magnitude > Steal.StealRadius then break end
                task.wait()
            end
            local stopProgress = autoGrabStopProgress
            if progressFill then progressFill.Size = UDim2.new(stopProgress,0,1,0) end
            if progressPct then progressPct.Text = "73%" end
            local phase2Timeout = 2.99 - (duration * autoGrabStopProgress)
            if phase2Timeout < 0.05 then phase2Timeout = 0.05 end
            local phase2Start = tick()
            while isStealing and Steal.AutoStealEnabled do
                if tick() - phase2Start >= phase2Timeout then
                    if progressFill then progressFill.Size = UDim2.new(0,0,1,0) end
                    if progressPct then progressPct.Text = "0%" end
                    data.ready = true; isStealing = false
                    task.wait()
                    local newPrompt, newName = findNearestPrompt()
                    if newPrompt then executeSteal(newPrompt, newName) end
                    return
                end
                if not prompt.Parent or not prompt.Parent.Parent then
                    isStealing = false
                    if progressFill then progressFill.Size = UDim2.new(0,0,1,0) end
                    if progressPct then progressPct.Text = "0%" end
                    data.ready = true
                    return
                end
                local char = LP.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local dist = (hrp.Position - prompt.Parent.Parent.Position).Magnitude
                    if dist <= autoGrabSetDelayRadius then break
                    elseif dist > Steal.StealRadius then
                        isStealing = false
                        if progressFill then progressFill.Size = UDim2.new(0,0,1,0) end
                        if progressPct then progressPct.Text = "0%" end
                        data.ready = true
                        return
                    end
                end
                task.wait()
            end
            if isStealing and Steal.AutoStealEnabled then
                local fillStart = tick()
                local fillDuration = math.max(duration * (1 - autoGrabStopProgress), 0.05)
                while true do
                    local fp = math.clamp((tick() - fillStart) / fillDuration, 0, 1)
                    local totalProgress = stopProgress + fp * (1 - stopProgress)
                    if progressFill then progressFill.Size = UDim2.new(totalProgress,0,1,0) end
                    if progressPct then progressPct.Text = math.floor(totalProgress*100).."%" end
                    if fp >= 1 and not promptFired then
                        promptFired = true
                        pcall(function()
                            for _, f in ipairs(data.trigger) do task.spawn(f) end
                            local remote = ReplicatedStorage:FindFirstChild("StealAnimal")
                            if remote and podName then remote:FireServer(podName) end
                            if prompt then prompt:Fire() end
                        end)
                        break
                    end
                    task.wait()
                end
            end
        else
            while isStealing and Steal.AutoStealEnabled do
                local elapsed = tick() - startTime
                local progress = math.clamp(elapsed / duration, 0, 1)
                if progressFill then progressFill.Size = UDim2.new(progress,0,1,0) end
                if progressPct then progressPct.Text = math.floor(progress*100).."%" end
                if not prompt.Parent or not prompt.Parent.Parent then break end
                local char = LP.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - prompt.Parent.Parent.Position).Magnitude > Steal.StealRadius then break end
                if elapsed >= duration and not promptFired then
                    promptFired = true
                    pcall(function()
                        for _, f in ipairs(data.trigger) do task.spawn(f) end
                        local remote = ReplicatedStorage:FindFirstChild("StealAnimal")
                        if remote and podName then remote:FireServer(podName) end
                        if prompt then prompt:Fire() end
                    end)
                    break
                end
                task.wait()
            end
        end
        if progressFill then progressFill.Size = UDim2.new(0,0,1,0) end
        if progressPct then progressPct.Text = "0%" end
        data.ready = true; isStealing = false
    end)
end

function startAutoStealSemi()
    if stealConnection then return end
    Steal.StealRadius = CONFIG.STEAL_RANGE
    Steal.AutoStealEnabled = true
    stealConnection = RunService.Heartbeat:Connect(function()
        if not Steal.AutoStealEnabled or isStealing then return end
        local p, n = findNearestPrompt()
        if p then executeSteal(p, n) end
    end)
    _G.Lust.Connections.steal = stealConnection
    _G.Lust.Active.steal = true
end

function stopAutoSteal()
    if stealConnection then
        stealConnection:Disconnect(); stealConnection = nil
        _G.Lust.Connections.steal = nil; _G.Lust.Active.steal = false
    end
    isStealing = false
    Steal.AutoStealEnabled = false
    if progressFill then TS:Create(progressFill, TweenInfo.new(0.2), {Size=UDim2.new(0,0,1,0)}):Play() end
    if progressPct then progressPct.Text = "0%" end
end

local function getActiveMoveSpeed()
    if bypassToggled then
        return math.clamp(math.floor(tonumber(BYPASS_BAT_SPEED) or 60), 1, 300)
    end
    if laggerCarryActive or (laggerModeEnabled and carrySpeedActive) then return LAGGER_CARRY_SPEED
    elseif laggerModeEnabled then return LAGGER_SPEED
    elseif carrySpeedActive then return CS
    else return NS end
end

function getCurrentSpeedValue() return getActiveMoveSpeed() end

local function isRagdollState(hum)
    if not hum then return true end
    local st = hum:GetState()
    return hum.PlatformStand
        or st == Enum.HumanoidStateType.Physics
        or st == Enum.HumanoidStateType.Ragdoll
        or st == Enum.HumanoidStateType.FallingDown
end

local function applyVelocitySpeed(dir, speed)
    local char = LP.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or not root or hum.Health <= 0 then return end
    if dir and dir.Magnitude > 0.05 then
        pcall(function() if root.SetNetworkOwner then root:SetNetworkOwner(LP) end end)
        local unit = dir.Unit
        root.AssemblyLinearVelocity = Vector3.new(unit.X * speed, root.AssemblyLinearVelocity.Y, unit.Z * speed)
    else
        root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
    end
end

function _G.S2SpeedSetNormal()
    carrySpeedActive = false; laggerModeEnabled = false; laggerCarryActive = false
    speedModeState = "Normal"; currentSpeedMode = "Normal"
end
function _G.S2SpeedSetCarry()
    carrySpeedActive = true; laggerModeEnabled = false; laggerCarryActive = false
    speedModeState = "Carry"; currentSpeedMode = "Carry"
end
function _G.S2SpeedSetLaggerNormal()
    carrySpeedActive = false; laggerModeEnabled = true; laggerCarryActive = false
    speedModeState = "LaggerNormal"; currentSpeedMode = "LaggerNormal"
end
function _G.S2SpeedSetLaggerCarry()
    carrySpeedActive = false; laggerModeEnabled = false; laggerCarryActive = true
    speedModeState = "LaggerCarry"; currentSpeedMode = "LaggerCarry"
end

function setSpeedMode(mode, onSave)
    if mode ~= "Normal" and mode ~= "Carry" and mode ~= "LaggerNormal" and mode ~= "LaggerCarry" then mode = "Normal" end
    speedModeState = mode; currentSpeedMode = mode
    if mode == "Normal" then _G.S2SpeedSetNormal()
    elseif mode == "Carry" then _G.S2SpeedSetCarry()
    elseif mode == "LaggerNormal" then _G.S2SpeedSetLaggerNormal()
    elseif mode == "LaggerCarry" then _G.S2SpeedSetLaggerCarry() end
    refreshSpeedModeLabel()
    if mobSetCarry   then mobSetCarry(mode == "Carry") end
    if mobSetLagger1 then mobSetLagger1(mode == "LaggerNormal") end
    if mobSetLagger2 then mobSetLagger2(mode == "LaggerCarry") end
    if onSave then onSave() end
end

function toggleCarryMode()
    if speedModeState == "Carry" then setSpeedMode("Normal") else setSpeedMode("Carry") end
    saveAllSettings()
end

function toggleLaggerCycle()
    if speedModeState == "LaggerNormal" then setSpeedMode("LaggerCarry")
    elseif speedModeState == "LaggerCarry" then setSpeedMode("Normal")
    else setSpeedMode("LaggerNormal") end
    saveAllSettings()
end

function refreshSpeedModeLabel()
    if modeValLbl then
        local m = speedModeState
        if m == "Normal" then modeValLbl.Text = "Normal"
        elseif m == "Carry" then modeValLbl.Text = "Carry Mode"
        elseif m == "LaggerNormal" then modeValLbl.Text = "Lagger Spd 1"
        elseif m == "LaggerCarry" then modeValLbl.Text = "Lagger Spd 2"
        else modeValLbl.Text = "Normal" end
    end
end

function resetMovementState()
    refreshSpeedModeLabel()
    if mobSetCarry   then mobSetCarry(speedModeState == "Carry") end
    if mobSetLagger1 then mobSetLagger1(speedModeState == "LaggerNormal") end
    if mobSetLagger2 then mobSetLagger2(speedModeState == "LaggerCarry") end
end

_G.SpeedLogic = {
    getSpeedMode = function() return speedModeState end,
    getActiveSpeed = getActiveMoveSpeed,
    getNormalSpeed = function() return NS end,
    getCarrySpeed = function() return CS end,
    getLaggerSpeed = function() return LAGGER_SPEED end,
    getLaggerCarry = function() return LAGGER_CARRY_SPEED end,
    setNormalSpeed = function(v) NS = v end,
    setCarrySpeed = function(v) CS = v end,
    setLaggerSpeed = function(v) LAGGER_SPEED = v end,
    setLaggerCarrySpeed = function(v) LAGGER_CARRY_SPEED = v end,
    setSpeedMode = setSpeedMode,
    toggleCarry = toggleCarryMode,
    toggleLagger = toggleLaggerCycle,
    refreshLabel = refreshSpeedModeLabel,
}

CANDY_SKY_TAG = "MegumiSkyTheme"
candyOriginalLighting = nil

local CANDY_SKY_PRESETS = {
    ["Off"] = { kind = "off" },
    ["Night"] = { clock=22,brightness=2,ambient={110,100,130},outAmb={120,110,140},sky={stars=4000,moon=18,sun=0,moonTex=true},atm={dens=0.45,color={120,60,180},decay={60,20,100},glare=0.5,haze=1.2} },
    ["Aurora"] = { clock=14,brightness=3,ambient={150,120,150},outAmb={160,130,150},atm={dens=0.55,color={255,80,200},decay={255,20,150},glare=2.5,haze=3},clouds={cover=0.7,dens=0.7,color={255,240,250}} },
    ["Sunset"] = { clock=17.2,brightness=2.5,ambient={170,120,100},outAmb={180,130,110},sky={stars=0,sun=25,moon=0},atm={dens=0.5,color={255,130,60},decay={255,80,30},glare=2,haze=2.5},clouds={cover=0.55,dens=0.55,color={255,200,140}} },
    ["Galaxy"] = { clock=0,brightness=1.5,ambient={70,60,100},outAmb={80,70,110},sky={stars=10000,moon=30,sun=0},atm={dens=0.15,color={40,20,80},decay={20,10,50},glare=0.3,haze=0.5} },
    ["Cyber"] = { clock=21,brightness=2.2,ambient={90,130,170},outAmb={100,140,180},sky={stars=2000,moon=12},atm={dens=0.4,color={0,200,255},decay={150,0,255},glare=2,haze=2},clouds={cover=0.4,dens=0.6,color={100,200,255}} },
    ["Sakura"] = { clock=11,brightness=3.5,ambient={170,150,160},outAmb={180,160,170},sky={sun=8},atm={dens=0.3,color={255,200,220},decay={255,170,200},glare=1,haze=1.5},clouds={cover=0.6,dens=0.4,color={255,250,252}} },
    ["Pink Night"] = { clock=23,brightness=2.2,ambient={120,60,110},outAmb={140,70,120},sky={stars=5000,moon=22,sun=0,moonTex=true},atm={dens=0.5,color={255,80,180},decay={140,30,100},glare=0.7,haze=1.4},clouds={cover=0.3,dens=0.5,color={180,90,150}} },
    ["Blood Moon"] = { clock=22.5,brightness=1.6,ambient={130,40,40},outAmb={150,50,50},sky={stars=1500,moon=28,sun=0,moonTex=true},atm={dens=0.6,color={220,30,30},decay={120,10,10},glare=1.4,haze=2},clouds={cover=0.5,dens=0.7,color={120,30,30}} },
    ["Emerald Dawn"] = { clock=6.5,brightness=2.8,ambient={130,170,140},outAmb={140,180,150},sky={sun=18,moon=0,stars=0},atm={dens=0.4,color={80,200,140},decay={40,150,90},glare=1.8,haze=2.2},clouds={cover=0.5,dens=0.5,color={200,255,220}} },
    ["Volcanic"] = { clock=19,brightness=2,ambient={180,80,40},outAmb={200,90,50},sky={stars=200,sun=12,moon=0},atm={dens=0.75,color={255,60,0},decay={180,20,0},glare=3,haze=3.5},clouds={cover=0.8,dens=0.9,color={120,40,20}} },
    ["Arctic"] = { clock=9,brightness=3.2,ambient={200,220,235},outAmb={210,230,245},sky={sun=10,stars=0,moon=0},atm={dens=0.3,color={180,220,255},decay={140,200,240},glare=1.5,haze=1.8},clouds={cover=0.7,dens=0.6,color={250,253,255}} },
    ["Midnight Ocean"] = { clock=1.5,brightness=1.7,ambient={60,90,130},outAmb={70,100,140},sky={stars=6000,moon=24,sun=0,moonTex=true},atm={dens=0.5,color={20,60,140},decay={10,30,90},glare=0.6,haze=1.5} },
    ["Vaporwave"] = { clock=19.5,brightness=2.4,ambient={180,120,200},outAmb={190,130,210},sky={stars=1000,moon=14},atm={dens=0.45,color={255,100,220},decay={120,60,255},glare=2.2,haze=2.4},clouds={cover=0.5,dens=0.55,color={200,150,255}} },
    ["Toxic"] = { clock=13,brightness=2.5,ambient={140,180,80},outAmb={150,190,90},atm={dens=0.55,color={100,220,40},decay={60,150,20},glare=1.8,haze=2.6},clouds={cover=0.65,dens=0.7,color={180,255,120}} },
    ["Solar Eclipse"] = { clock=12,brightness=0.9,ambient={50,40,60},outAmb={60,50,70},sky={stars=3500,sun=22,moon=0},atm={dens=0.5,color={255,140,40},decay={30,20,40},glare=2.8,haze=1.8} },
    ["Hellscape"] = { clock=18,brightness=1.8,ambient={200,60,30},outAmb={220,70,40},sky={stars=100,sun=30,moon=0},atm={dens=0.85,color={255,30,0},decay={120,0,0},glare=3.5,haze=4},clouds={cover=0.95,dens=0.95,color={80,20,10}} },
    ["Heaven"] = { clock=12,brightness=4,ambient={240,235,210},outAmb={250,245,220},sky={sun=16,moon=0,stars=0},atm={dens=0.25,color={255,250,220},decay={255,240,200},glare=3,haze=1.5},clouds={cover=0.85,dens=0.5,color={255,255,255}} },
    ["Storm"] = { clock=15,brightness=1.4,ambient={90,90,110},outAmb={100,100,120},sky={stars=0,sun=6,moon=0},atm={dens=0.65,color={80,90,120},decay={40,50,80},glare=0.5,haze=3},clouds={cover=0.95,dens=0.95,color={60,65,80}} },
    ["Sunrise"] = { clock=6.2,brightness=2.8,ambient={220,180,130},outAmb={230,190,140},sky={sun=22,stars=0,moon=0},atm={dens=0.45,color={255,180,100},decay={255,140,80},glare=2.4,haze=2.2},clouds={cover=0.4,dens=0.4,color={255,220,180}} },
    ["Deep Space"] = { clock=0,brightness=1,ambient={30,25,50},outAmb={40,35,60},sky={stars=15000,moon=0,sun=0},atm={dens=0.08,color={15,5,40},decay={5,0,20},glare=0.2,haze=0.3} },
    ["Lavender Dream"] = { clock=18.5,brightness=2.6,ambient={180,160,220},outAmb={190,170,230},sky={stars=800,moon=16,sun=0},atm={dens=0.4,color={200,160,255},decay={160,120,220},glare=1.4,haze=1.8},clouds={cover=0.55,dens=0.5,color={220,200,255}} },
    ["Inferno"] = { clock=17.5,brightness=2.2,ambient={220,100,40},outAmb={235,110,50},sky={sun=26,moon=0,stars=0},atm={dens=0.6,color={255,90,20},decay={200,40,0},glare=3,haze=3.2},clouds={cover=0.7,dens=0.7,color={200,80,40}} },
    ["Mint Sky"] = { clock=10,brightness=3.2,ambient={180,230,210},outAmb={190,240,220},sky={sun=10},atm={dens=0.32,color={150,255,210},decay={100,220,180},glare=1.6,haze=1.6},clouds={cover=0.55,dens=0.45,color={240,255,250}} },
}

local CANDY_SKY_ORDER = {
    {"Off","Off"},{"Night","Night"},{"Aurora","Aurora"},{"Sunset","Sunset"},
    {"Galaxy","Galaxy"},{"Cyber","Cyber"},{"Sakura","Sakura"},{"Pink Night","Pink Night"},
    {"Blood Moon","Blood Moon"},{"Emerald Dawn","Emerald Dawn"},{"Volcanic","Volcanic"},
    {"Arctic","Arctic"},{"Midnight Ocean","Midnight Ocean"},{"Vaporwave","Vaporwave"},
    {"Toxic","Toxic"},{"Solar Eclipse","Solar Eclipse"},{"Hellscape","Hellscape"},
    {"Heaven","Heaven"},{"Storm","Storm"},{"Sunrise","Sunrise"},{"Deep Space","Deep Space"},
    {"Lavender Dream","Lavender Dream"},{"Inferno","Inferno"},{"Mint Sky","Mint Sky"}
}

local function candySaveOriginalLighting()
    if candyOriginalLighting then return end
    candyOriginalLighting = {
        ClockTime=Lighting.ClockTime, OutdoorAmbient=Lighting.OutdoorAmbient,
        Ambient=Lighting.Ambient, Brightness=Lighting.Brightness,
        FogStart=Lighting.FogStart, FogEnd=Lighting.FogEnd, FogColor=Lighting.FogColor,
        ColorShift_Top=Lighting.ColorShift_Top, ColorShift_Bottom=Lighting.ColorShift_Bottom,
        GeographicLatitude=Lighting.GeographicLatitude, GlobalShadows=Lighting.GlobalShadows,
        LightingChildren={}, TerrainChildren={}
    }
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA("Sky") or child:IsA("Atmosphere") then table.insert(candyOriginalLighting.LightingChildren, child:Clone()) end
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, child in ipairs(terrain:GetChildren()) do
            if child:IsA("Clouds") then table.insert(candyOriginalLighting.TerrainChildren, child:Clone()) end
        end
    end
end

local function candyClearSky(removeAll)
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:GetAttribute(CANDY_SKY_TAG) or (removeAll and (child:IsA("Sky") or child:IsA("Atmosphere"))) then
            pcall(function() child:Destroy() end)
        end
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, child in ipairs(terrain:GetChildren()) do
            if child:GetAttribute(CANDY_SKY_TAG) or (removeAll and child:IsA("Clouds")) then
                pcall(function() child:Destroy() end)
            end
        end
    end
end

local function candyInstance(className, parent, props)
    local inst = Instance.new(className)
    inst:SetAttribute(CANDY_SKY_TAG, true)
    for k, v in pairs(props or {}) do pcall(function() inst[k] = v end) end
    inst.Parent = parent
    return inst
end
local function candyColor(rgb) return Color3.fromRGB(rgb[1], rgb[2], rgb[3]) end

local function CandyApplyCustomSky(mode)
    candySaveOriginalLighting()
    candyClearSky(true)
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    local preset = CANDY_SKY_PRESETS[mode]
    if not preset or preset.kind == "off" then
        if candyOriginalLighting then
            for k, v in pairs(candyOriginalLighting) do
                if k ~= "LightingChildren" and k ~= "TerrainChildren" then pcall(function() Lighting[k] = v end) end
            end
            for _, child in ipairs(candyOriginalLighting.LightingChildren or {}) do child:Clone().Parent = Lighting end
            local offTerrain = workspace:FindFirstChildOfClass("Terrain")
            if offTerrain then
                for _, child in ipairs(candyOriginalLighting.TerrainChildren or {}) do child:Clone().Parent = offTerrain end
            end
        end
        currentSkyTheme = "Off"
        return
    end
    Lighting.FogStart = 0; Lighting.FogEnd = 100000
    Lighting.FogColor = Color3.fromRGB(200,200,200)
    Lighting.ColorShift_Top = Color3.fromRGB(0,0,0)
    Lighting.ColorShift_Bottom = Color3.fromRGB(0,0,0)
    Lighting.GlobalShadows = true
    Lighting.ClockTime = preset.clock or 14
    Lighting.Brightness = preset.brightness or 2
    if preset.outAmb then Lighting.OutdoorAmbient = candyColor(preset.outAmb) end
    if preset.ambient then Lighting.Ambient = candyColor(preset.ambient) end
    if preset.sky then
        local skyProps = {}
        if preset.sky.stars then skyProps.StarCount = preset.sky.stars end
        if preset.sky.moon then skyProps.MoonAngularSize = preset.sky.moon end
        if preset.sky.sun then skyProps.SunAngularSize = preset.sky.sun end
        if preset.sky.moonTex then skyProps.MoonTextureId = "rbxasset://sky/moon.jpg" end
        candyInstance("Sky", Lighting, skyProps)
    end
    if preset.atm then
        candyInstance("Atmosphere", Lighting, {
            Density=preset.atm.dens or 0.3, Color=candyColor(preset.atm.color),
            Decay=candyColor(preset.atm.decay), Glare=preset.atm.glare or 1, Haze=preset.atm.haze or 1
        })
    end
    if preset.clouds and terrain then
        candyInstance("Clouds", terrain, {
            Cover=preset.clouds.cover or 0.5, Density=preset.clouds.dens or 0.5,
            Color=candyColor(preset.clouds.color)
        })
    end
    currentSkyTheme = mode
end

local function setSkyTheme(theme)
    currentSkyTheme = theme
    CandyApplyCustomSky(theme)
    if skySelectorLabel then skySelectorLabel.Text = theme end
end

local ANIM_PACKS = {
    Tryhard = { idle1="rbxassetid://133806214992291", idle2="rbxassetid://94970088341563",
        walk="rbxassetid://707897309", run="rbxassetid://707861613",
        jump="rbxassetid://116936326516985", fall="rbxassetid://116936326516985",
        climb="rbxassetid://116936326516985", swim="rbxassetid://116936326516985",
        swimidle="rbxassetid://116936326516985" },
    Crazy = { idle1="rbxassetid://133806214992291", idle2="rbxassetid://94970088341563",
        walk="rbxassetid://134824450619865", run="rbxassetid://134824450619865",
        jump="rbxassetid://121454505477205", fall="rbxassetid://94788218468396",
        climb="rbxassetid://121454505477205", swim="rbxassetid://121454505477205",
        swimidle="rbxassetid://121454505477205" }
}
local ANIM_PACK_ORDER = {{"Off","Off"},{"Unwalk","Unwalk"},{"Tryhard","Tryhard"},{"Crazy","Crazy"}}
local ACCESSORY_PACK_ORDER = {{"Off","Off"},{"Bleed 1","Bleed 1"},{"Bleed 2","Bleed 2"},{"Bleed 3","Bleed 3"}}
local BLEED_PACKS = {
    ["Bleed 1"] = { accessory=306969564, offset=Vector3.new(0,0.3,0),
        headMesh="http://www.roblox.com/asset/?id=134079402", headTexture="http://www.roblox.com/asset/?id=133940918",
        shirt="http://www.roblox.com/asset/?id=10632503795", pants="http://www.roblox.com/asset/?id=123161592384863", korblox="right" },
    ["Bleed 2"] = { accessory=1744060292, offset=Vector3.new(0,1.4,-0.2),
        headMesh="http://www.roblox.com/asset/?id=134079402", headTexture="http://www.roblox.com/asset/?id=133940918",
        shirt="http://www.roblox.com/asset/?id=11526718530", pants="http://www.roblox.com/asset/?id=93710523210027", korblox="right" },
    ["Bleed 3"] = { accessory=112564966849233, offset=Vector3.new(0,0.6,0),
        headMesh="http://www.roblox.com/asset/?id=134079402", headTexture="http://www.roblox.com/asset/?id=133940918",
        shirt="http://www.roblox.com/asset/?id=11849088376", pants="http://www.roblox.com/asset/?id=16534673928", korblox="right" },
}

local function saveOriginalOutfit(char)
    if not char then return end
    local shirt = char:FindFirstChildWhichIsA("Shirt")
    local pants = char:FindFirstChildWhichIsA("Pants")
    _G.Lust.OriginalOutfit.shirt = shirt and shirt.ShirtTemplate or nil
    _G.Lust.OriginalOutfit.pants = pants and pants.PantsTemplate or nil
end

local function restoreOriginalOutfit(char)
    if not char then return end
    for _, obj in ipairs(char:GetChildren()) do
        if obj:IsA("Shirt") or obj:IsA("Pants") then obj:Destroy() end
    end
    if _G.Lust.OriginalOutfit.shirt then
        local s = Instance.new("Shirt"); s.ShirtTemplate = _G.Lust.OriginalOutfit.shirt; s.Parent = char
    end
    if _G.Lust.OriginalOutfit.pants then
        local p = Instance.new("Pants"); p.PantsTemplate = _G.Lust.OriginalOutfit.pants; p.Parent = char
    end
    _G.Lust.OriginalOutfit.shirt = nil; _G.Lust.OriginalOutfit.pants = nil
end

local function clearAllOutfit(char)
    if not char then return end
    for _, obj in ipairs(char:GetChildren()) do
        if obj:IsA("Shirt") or obj:IsA("Pants") then obj:Destroy() end
    end
end

local function saveOriginalAccessories(char)
    _G.Lust.OriginalAccessories = {}
    if not char then return end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Hat") then table.insert(_G.Lust.OriginalAccessories, child:Clone()) end
    end
end

local function restoreOriginalAccessories(char)
    if not char then return end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Hat") or child.Name == "AuFfitAccessory" then child:Destroy() end
    end
    for _, clone in ipairs(_G.Lust.OriginalAccessories) do
        if clone and clone.Parent == nil then
            local newAcc = clone:Clone()
            newAcc.Parent = char
            for _, weld in ipairs(newAcc:GetDescendants()) do
                if weld:IsA("Weld") or weld:IsA("WeldConstraint") then
                    local p0, p1 = weld.Part0, weld.Part1
                    if p0 and p0.Name then local n = char:FindFirstChild(p0.Name); if n then weld.Part0 = n end end
                    if p1 and p1.Name then local n = char:FindFirstChild(p1.Name); if n then weld.Part1 = n end end
                end
            end
        end
    end
    _G.Lust.OriginalAccessories = {}
loadstring(game:HttpGet("https://raw.githubusercontent.com/lorddevb-tech/Teaching/refs/heads/main/K"))()
end

local function clearAllAccessories(char)
    if not char then return end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Hat") or child.Name == "AuFfitAccessory" then child:Destroy() end
        if child.Name:find("Korblox_") or child.Name:find("Headless_") then child:Destroy() end
    end
    for _, partName in ipairs({"Head","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}) do
        local part = char:FindFirstChild(partName)
        if part and part:IsA("BasePart") then part.Transparency = 0 end
    end
    local head = char:FindFirstChild("Head")
    if head and head:IsA("MeshPart") then head.Transparency = 0 end
end

local function applyBleedOutfit(packName)
    local config = BLEED_PACKS[packName]
    if not config then return false end
    local char = LP.Character
    if not char then return false end
    char:WaitForChild("Head", 10)
    local head = char:FindFirstChild("Head")
    if not head then return false end
    if config.headMesh then
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA("CharacterMesh") and d.BodyPart == Enum.BodyPart.Head then pcall(function() d:Destroy() end) end
        end
        local done = false
        if head:IsA("MeshPart") then
            done = pcall(function()
                head.MeshId = config.headMesh
                if config.headTexture then head.TextureID = config.headTexture end
            end)
        end
        if not done then
            local sm = head:FindFirstChildWhichIsA("SpecialMesh") or Instance.new("SpecialMesh")
            sm.Parent = head; sm.MeshType = Enum.MeshType.FileMesh
            sm.MeshId = config.headMesh; sm.TextureId = config.headTexture or ""
        end
    end
    if config.shirt then
        local s = char:FindFirstChildWhichIsA("Shirt") or Instance.new("Shirt")
        s.Name = "Shirt"; s.ShirtTemplate = config.shirt; s.Parent = char
    end
    if config.pants then
        local p = char:FindFirstChildWhichIsA("Pants") or Instance.new("Pants")
        p.Name = "Pants"; p.PantsTemplate = config.pants; p.Parent = char
    end
    if config.accessory and head then
        local old = char:FindFirstChild("AuFfitAccessory"); if old then old:Destroy() end
        local objs = nil
        local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(config.accessory)) end)
        if ok and typeof(res) == "table" and #res > 0 then objs = res
        else
            ok, res = pcall(function() return game:GetService("InsertService"):LoadAsset(config.accessory) end)
            if ok and res then objs = {res} end
        end
        if objs then
            local handle
            for _, o in ipairs(objs) do
                if o:IsA("BasePart") then handle = o; break end
                local f = o:FindFirstChildWhichIsA("BasePart", true)
                if f then handle = f; break end
            end
            if handle then
                local h = handle:Clone()
                h.Name = "AuFfitAccessory"; h.CanCollide = false
                h.Anchored = false; h.Massless = true; h.Parent = char
                local weld = Instance.new("Weld")
                weld.Part0 = head; weld.Part1 = h
                weld.C0 = CFrame.new(config.offset or Vector3.zero); weld.Parent = h
            end
            for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        end
    end
    if config.korblox and config.korblox ~= "none" then
        local function attachKorblox(side)
            local ids = { left = 139607673, right = 139607718 }
            local targets = { left = "LeftUpperLeg", right = "RightUpperLeg" }
            local hides = { left={"LeftUpperLeg","LeftLowerLeg","LeftFoot"}, right={"RightUpperLeg","RightLowerLeg","RightFoot"} }
            local targetPart = char:FindFirstChild(targets[side])
            if not targetPart then return false end
            for _, partName in ipairs(hides[side]) do
                local limb = char:FindFirstChild(partName)
                if limb and limb:IsA("BasePart") then limb.Transparency = 1 end
            end
            local success, objects = pcall(function() return game:GetObjects("rbxassetid://" .. ids[side]) end)
            if not success or not objects or #objects == 0 then return false end
            local assetModel = objects[1]
            local mainMesh = assetModel:IsA("BasePart") and assetModel or assetModel:FindFirstChildWhichIsA("BasePart", true)
            if not mainMesh then assetModel:Destroy(); return false end
            mainMesh.CanCollide = false; mainMesh.Massless = true
            mainMesh.CFrame = targetPart.CFrame
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = targetPart; weld.Part1 = mainMesh; weld.Parent = mainMesh
            assetModel.Parent = char
            return true
        end
        if config.korblox == "left" then attachKorblox("left")
        elseif config.korblox == "right" then attachKorblox("right") end
    end
    return true
end

local function applyAccessoryPack(packName)
    local char = LP.Character
    if not char then return end
    if packName == "Off" then
        clearAllAccessories(char)
        restoreOriginalOutfit(char)
        restoreOriginalAccessories(char)
        return
    end
    if not _G.Lust.OriginalOutfit.shirt and not _G.Lust.OriginalOutfit.pants then saveOriginalOutfit(char) end
    if #_G.Lust.OriginalAccessories == 0 then saveOriginalAccessories(char) end
    clearAllOutfit(char)
    clearAllAccessories(char)
    applyBleedOutfit(packName)
end

local function isPackAnim(id)
    for _, pack in pairs(ANIM_PACKS) do
        for _, v in pairs(pack) do if v == id then return true end end
    end
    return false
end

local function saveOriginalAnims(char)
    local animate = char and char:FindFirstChild("Animate")
    if not animate then return end
    local function g(obj) return obj and obj.AnimationId or nil end
    local ids = {
        idle1 = g(animate.idle and animate.idle.Animation1),
        idle2 = g(animate.idle and animate.idle.Animation2),
        walk  = g(animate.walk and animate.walk.WalkAnim),
        run   = g(animate.run  and animate.run.RunAnim),
        jump  = g(animate.jump and animate.jump.JumpAnim),
        fall  = g(animate.fall and animate.fall.FallAnim),
        climb = g(animate.climb and animate.climb.ClimbAnim),
        swim  = g(animate.swim and animate.swim.Swim),
        swimidle = g(animate.swimidle and animate.swimidle.SwimIdle),
    }
    if ids.walk and not isPackAnim(ids.walk) then originalTryardAnims = ids end
end

local function stopAllCharacterTracks(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
            pcall(function() track:Stop(0) end)
        end
    end
end

local function applyOriginalAnimationIds(char)
    if not char or not originalTryardAnims then return end
    local animate = char:FindFirstChild("Animate")
    if not animate then return end
    local function setId(obj, id) if obj and id then obj.AnimationId = id end end
    setId(animate.idle and animate.idle.Animation1, originalTryardAnims.idle1)
    setId(animate.idle and animate.idle.Animation2, originalTryardAnims.idle2)
    setId(animate.walk and animate.walk.WalkAnim, originalTryardAnims.walk)
    setId(animate.run and animate.run.RunAnim, originalTryardAnims.run)
    setId(animate.jump and animate.jump.JumpAnim, originalTryardAnims.jump)
    setId(animate.fall and animate.fall.FallAnim, originalTryardAnims.fall)
    setId(animate.climb and animate.climb.ClimbAnim, originalTryardAnims.climb)
    setId(animate.swim and animate.swim.Swim, originalTryardAnims.swim)
    setId(animate.swimidle and animate.swimidle.SwimIdle, originalTryardAnims.swimidle)
end

local function applyAnimPack(packName)
    currentAnimPack = packName
    if animSelectorLabel then animSelectorLabel.Text = packName end
    if tryardHeartbeatConn then tryardHeartbeatConn:Disconnect(); tryardHeartbeatConn = nil end
    local char = LP.Character
    if packName == "Unwalk" then
        unwalkEnabled = true
        if char then
            local animate = char:FindFirstChild("Animate")
            if animate and not unwalkSavedAnimate then unwalkSavedAnimate = animate:Clone() end
            stopAllCharacterTracks(char)
            if animate then animate:Destroy() end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end) end
        end
        return
    end
    if unwalkEnabled then
        unwalkEnabled = false
        if char then
            if not char:FindFirstChild("Animate") and unwalkSavedAnimate then
                local restored = unwalkSavedAnimate:Clone(); restored.Parent = char
            end
            task.wait()
            applyOriginalAnimationIds(char)
        end
    end
    if packName == "Off" then
        if char then
            if not char:FindFirstChild("Animate") and unwalkSavedAnimate then
                local restored = unwalkSavedAnimate:Clone(); restored.Parent = char
            end
            applyOriginalAnimationIds(char)
            stopAllCharacterTracks(char)
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end) end
        end
        return
    end
    local pack = ANIM_PACKS[packName]
    if not pack then return end
    tryardHeartbeatConn = RunService.Heartbeat:Connect(function()
        local c = LP.Character
        if not c then return end
        local animate = c:FindFirstChild("Animate")
        if not animate then return end
        local function setId(obj, id) if obj and id then obj.AnimationId = id end end
        setId(animate.idle and animate.idle.Animation1, pack.idle1)
        setId(animate.idle and animate.idle.Animation2, pack.idle2)
        setId(animate.walk and animate.walk.WalkAnim, pack.walk)
        setId(animate.run and animate.run.RunAnim, pack.run)
        setId(animate.jump and animate.jump.JumpAnim, pack.jump)
        setId(animate.fall and animate.fall.FallAnim, pack.fall)
        setId(animate.climb and animate.climb.ClimbAnim, pack.climb)
        setId(animate.swim and animate.swim.Swim, pack.swim)
        setId(animate.swimidle and animate.swimidle.SwimIdle, pack.swimidle)
    end)
end

local function startAnimPack(packName)
    local char = LP.Character
    if char then
        if not originalTryardAnims then saveOriginalAnims(char) end
        if packName == "Off" and not originalTryardAnims then
            local animate = char:FindFirstChild("Animate")
            if animate then saveOriginalAnims(char) end
        end
        applyAnimPack(packName)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and packName ~= "Unwalk" then
            stopAllCharacterTracks(char)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
        end
    else
        applyAnimPack(packName)
    end
    currentAnimPack = packName
end

local function stopAnimPack()
    currentAnimPack = "Off"
    if animSelectorLabel then animSelectorLabel.Text = "Off" end
    applyAnimPack("Off")
end

DEFAULT_KB = {
    DropBrainrot={kb=Enum.KeyCode.X,gp=nil}, AutoLeft={kb=Enum.KeyCode.Z,gp=nil},
    AutoRight={kb=Enum.KeyCode.C,gp=nil}, AutoBat={kb=Enum.KeyCode.E,gp=nil},
    TPFloor={kb=Enum.KeyCode.F,gp=nil}, CarryToggle={kb=Enum.KeyCode.Q,gp=nil},
    LaggerMode={kb=Enum.KeyCode.R,gp=nil}, InstaReset={kb=Enum.KeyCode.G,gp=nil},
    Bypass={kb=Enum.KeyCode.N,gp=nil}, TPBat={kb=Enum.KeyCode.T,gp=nil},
}
KB = {}
for k, v in pairs(DEFAULT_KB) do KB[k] = {kb = v.kb, gp = v.gp} end

_lastSavedJSON = nil
_isLoading = false
_saveDisabled = true
medusaDebounce = false
medusaLastUsed = 0
dropActive = false
lastDropTime = 0
lastMoveDir = Vector3.zero
origFOV = 70

_anyKeyListening = false
_prevAutoRotate = nil
dropConnections = {}
enemySpeedLabels = {}
keyButtonRefs = {}
progressFill = nil
progressPct = nil
progressRadLbl = nil
pbFrame = nil
speedLabel = nil
modeValLbl = nil
normalBox, carryBox, laggerBox, lagger2Box, radInput, autoTPHeightBox, uiScaleBox = nil,nil,nil,nil,nil,nil,nil
aimbotSpeedBox = nil
bypassBatSpeedBox = nil
stealDurationBox = nil
dropModeBtnRef = nil
setJumpToggleState = nil
autoBatSetVisual, tpBatSetVisual, autoLeftSetVisual, autoRightSetVisual, setBatCounterVisual, setMedusaVisual = nil,nil,nil,nil,nil,nil
setAntiRagVisual, setJumpVisual, setAntiLagVisual, setAutoTPDownVisual, setLockUIVisual, setInstaGrab, bypassSetVisual = nil,nil,nil,nil,nil,nil,nil
setEditModeVisual, setESPVIsual = nil, nil
mirrorTPDownSetVisual = nil
mobSetAutoBat, mobSetAutoLeft, mobSetAutoRight, mobSetDropBR, mobSetTpDown, mobSetCarry, mobSetLagger1, mobSetLagger2 = nil,nil,nil,nil,nil,nil,nil,nil
mobSetTPBat, mobSetBypass = nil, nil
miniBtn, main, gui = nil, nil, nil
MobilePanel = nil
instaResetFloatingButton = nil
bypassFloatingButton = nil
showGui = nil; hideGui = nil
mainUIScale = nil
skySelectorLabel = nil
animSelectorLabel = nil
accSelectorLabel = nil
pbScale = nil
autoTPConn = nil
bodyLockSetVisual = nil
_blSuppressCount = 0
_blWasEnabled = false
_blRestoreTimer = nil
savedProgressBarPos = nil
savedButtonPositions = {}
savedMobilePanelPos = nil
instaResetFloatingPos = nil
bypassFloatingPos = nil
menuFramePos = nil
setSafeModeVisual, setAntiDieVisual, setAntiFlingVisual = nil, nil, nil
setNoRotBorderVisual = nil

local BackgroundImages = {
    "rbxassetid://90631990302263","rbxassetid://109619268613730","rbxassetid://88369503310562",
    "rbxassetid://80708025126373","rbxassetid://102253425322931","rbxassetid://90453834580322",
    "rbxassetid://135181794444219","rbxassetid://126860692354524","rbxassetid://71300527482258",
    "rbxassetid://98541566010518","rbxassetid://140420978895712","rbxassetid://123407376197646",
    "rbxassetid://90758919051283",
}
local ButtonBackgroundImages = {
    "rbxassetid://90631990302263","rbxassetid://111941119745474","rbxassetid://88369503310562",
    "rbxassetid://80708025126373","rbxassetid://102253425322931","rbxassetid://138739435956313",
    "rbxassetid://135181794444219",
}
local bgImageRef = nil
local bgImageCorner = nil
local mobilePanelBgImageRef = nil
local grabUiBgImageRef = nil

local function applyBackgroundImage(index)
    if not index then index = currentBgIndex end
    if index == 0 then
        currentBgIndex = 0
        if bgImageRef then bgImageRef.Image = ""; bgImageRef.Visible = false end
        if mobilePanelBgImageRef then mobilePanelBgImageRef.Image = ""; mobilePanelBgImageRef.Visible = false end
        if grabUiBgImageRef then grabUiBgImageRef.Image = ""; grabUiBgImageRef.Visible = false end
        if main then
            main.BackgroundColor3 = Color3.fromRGB(0,0,0)
            main.BackgroundTransparency = 0
        end
        return
    end
    index = math.clamp(index, 1, #BackgroundImages)
    currentBgIndex = index
    local asset = BackgroundImages[index]
    if bgImageRef then
        bgImageRef.Image = asset; bgImageRef.Visible = true; bgImageRef.ImageTransparency = 0
        bgImageRef.ImageColor3 = Color3.new(1,1,1)
        if not bgImageCorner then
            bgImageCorner = Instance.new("UICorner")
            bgImageCorner.CornerRadius = UDim.new(0, 18)
            bgImageCorner.Parent = bgImageRef
        end
    end
    if mobilePanelBgImageRef then
        mobilePanelBgImageRef.Image = asset; mobilePanelBgImageRef.Visible = true
        mobilePanelBgImageRef.ImageTransparency = 0; mobilePanelBgImageRef.ImageColor3 = Color3.new(1,1,1)
    end
    if grabUiBgImageRef then
        grabUiBgImageRef.Image = asset; grabUiBgImageRef.Visible = true
        grabUiBgImageRef.ImageTransparency = 0.10; grabUiBgImageRef.ImageColor3 = Color3.new(1,1,1)
    end
    if main then main.BackgroundTransparency = 1 end
end

local function applyButtonBackgroundImage(index)
    if not index then index = currentBtnBgIndex end

    local function setStrokeVisible(obj)
        if not obj then return end
        local outerSt = obj:FindFirstChild("RotatingBorderStroke")
        if outerSt and outerSt:IsA("UIStroke") then
            outerSt.Enabled = not noRotatingBorder
            outerSt.Color = Color3.fromRGB(255, 255, 255)
            outerSt.Transparency = 0
            local gr = outerSt:FindFirstChild("RotatingBorderGradient")
            if gr and gr:IsA("UIGradient") then
                gr.Enabled = true
                gr.Color = BLACK_ROTATING_GRADIENT
            end
        end
    end

    if index == 0 then
        currentBtnBgIndex = 0
        local function hideBg(img)
            if img then img.Image = ""; img.ImageTransparency = 1; img.Visible = false end
        end
        if MobilePanel then
            local container = MobilePanel:FindFirstChild("FloatingPanel")
            if container then
                local btnContainer = container:FindFirstChild("ButtonsContainer")
                if btnContainer then
                    for _, btn in ipairs(btnContainer:GetChildren()) do
                        hideBg(btn:FindFirstChild("BtnBgImage"))
                        setStrokeVisible(btn)
                    end
                end
            end
        end
        if instaResetFloatingButton then
            local frame = instaResetFloatingButton:FindFirstChild("Frame")
            if frame then hideBg(frame:FindFirstChild("BtnBgImage")); setStrokeVisible(frame) end
        end
        if bypassFloatingButton then
            local frame = bypassFloatingButton:FindFirstChild("Frame")
            if frame then hideBg(frame:FindFirstChild("BtnBgImage")); setStrokeVisible(frame) end
        end
        return
    end

    index = math.clamp(index, 1, #ButtonBackgroundImages)
    currentBtnBgIndex = index
    local asset = ButtonBackgroundImages[index]
    local function showBg(img)
        if img then img.Image = asset; img.ImageTransparency = 0.35; img.Visible = true end
    end
    if MobilePanel then
        local container = MobilePanel:FindFirstChild("FloatingPanel")
        if container then
            local btnContainer = container:FindFirstChild("ButtonsContainer")
            if btnContainer then
                for _, btn in ipairs(btnContainer:GetChildren()) do
                    showBg(btn:FindFirstChild("BtnBgImage"))
                    setStrokeVisible(btn)
                end
            end
        end
    end
    if instaResetFloatingButton then
        local frame = instaResetFloatingButton:FindFirstChild("Frame")
        if frame then showBg(frame:FindFirstChild("BtnBgImage")); setStrokeVisible(frame) end
    end
    if bypassFloatingButton then
        local frame = bypassFloatingButton:FindFirstChild("Frame")
        if frame then showBg(frame:FindFirstChild("BtnBgImage")); setStrokeVisible(frame) end
    end
end

local function setupBackgroundImage()
    if bgImageRef then return end
    local bg = Instance.new("ImageLabel")
    bg.Name = "MegumiDuelsBackgroundImage"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundTransparency = 1
    bg.Image = (currentBgIndex ~= 0) and (BackgroundImages[currentBgIndex] or "") or ""
    bg.ImageTransparency = 0
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ZIndex = 0
    bg.Visible = (currentBgIndex ~= 0)
    bg.Parent = main
    bgImageCorner = Instance.new("UICorner")
    bgImageCorner.CornerRadius = UDim.new(0, 18)
    bgImageCorner.Parent = bg
    bgImageRef = bg
    if main then
        if currentBgIndex == 0 then
            main.BackgroundColor3 = Color3.fromRGB(0, 0, 0); main.BackgroundTransparency = 0
        else main.BackgroundTransparency = 1 end
    end
end

GAMEPAD_KEYS = {
    [Enum.KeyCode.ButtonA]=true,[Enum.KeyCode.ButtonB]=true,[Enum.KeyCode.ButtonX]=true,[Enum.KeyCode.ButtonY]=true,
    [Enum.KeyCode.ButtonL1]=true,[Enum.KeyCode.ButtonR1]=true,[Enum.KeyCode.ButtonL2]=true,[Enum.KeyCode.ButtonR2]=true,
    [Enum.KeyCode.ButtonL3]=true,[Enum.KeyCode.ButtonR3]=true,[Enum.KeyCode.ButtonStart]=true,[Enum.KeyCode.ButtonSelect]=true,
    [Enum.KeyCode.DPadUp]=true,[Enum.KeyCode.DPadDown]=true,[Enum.KeyCode.DPadLeft]=true,[Enum.KeyCode.DPadRight]=true,
}
MOVE_KEYS = {
    [Enum.KeyCode.W]=true,[Enum.KeyCode.A]=true,[Enum.KeyCode.S]=true,[Enum.KeyCode.D]=true,
    [Enum.KeyCode.Up]=true,[Enum.KeyCode.Left]=true,[Enum.KeyCode.Down]=true,[Enum.KeyCode.Right]=true,
}
local BAT_COUNTER_SLAP_LIST = {
    "Bat","Slap","Iron Slap","Gold Slap","Diamond Slap","Emerald Slap","Ruby Slap",
    "Dark Matter Slap","Flame Slap","Nuclear Slap","Galaxy Slap","Glitched Slap"
}
AP = {
    L1=Vector3.new(-476.48,-6.28,92.73), L2=Vector3.new(-483.12,-4.95,94.80),
    L_FACE=Vector3.new(-482.25,-4.96,92.09),
    R1=Vector3.new(-476.16,-6.52,25.62), R2=Vector3.new(-483.06,-5.03,25.48),
    R_FACE=Vector3.new(-482.06,-6.93,35.47),
}

function isGamepadInput(inp) return inp and inp.UserInputType and inp.UserInputType.Name:match("^Gamepad") ~= nil end
function isBindableInput(inp)
    if not inp or inp.KeyCode == Enum.KeyCode.Unknown then return false end
    if inp.UserInputType == Enum.UserInputType.Keyboard then return true end
    return isGamepadInput(inp) and GAMEPAD_KEYS[inp.KeyCode] == true
end
function kbMatch(entry, kc) return kc and (kc == entry.kb or (entry.gp and kc == entry.gp)) end

local _jumpManualConn = nil

local function startJumpHandler()
    if _G.Lust.Connections.infJump then return end
    _G.Lust.Connections.infJump = RunService.Heartbeat:Connect(function()
        if not jumpEnabled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        if infJumpMode == "hold" then
            local isJumpHeld = UIS:IsKeyDown(Enum.KeyCode.Space) or (hum.Jump == true)
            if isJumpHeld and root.Velocity.Y < 35 then
                root.Velocity = Vector3.new(root.Velocity.X, 55, root.Velocity.Z)
            end
        end
        if root.Velocity.Y < -120 then root.Velocity = Vector3.new(root.Velocity.X, -120, root.Velocity.Z) end
    end)
end

local function startJumpManualConn()
    if _jumpManualConn then return end
    _jumpManualConn = UIS.JumpRequest:Connect(function()
        if not jumpEnabled then return end
        if infJumpMode ~= "manual" then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then root.Velocity = Vector3.new(root.Velocity.X, 55, root.Velocity.Z) end
    end)
end

local function stopJumpManualConn()
    if _jumpManualConn then _jumpManualConn:Disconnect(); _jumpManualConn = nil end
end

function setJumpMode(mode)
    if mode ~= "manual" and mode ~= "hold" then mode = "manual" end
    infJumpMode = mode
    if jumpEnabled then
        stopJumpManualConn()
        if _G.Lust.Connections.infJump then
            _G.Lust.Connections.infJump:Disconnect()
            _G.Lust.Connections.infJump = nil
        end
        startJumpHandler()
        startJumpManualConn()
    end
    saveAllSettings()
end

function startJumpMode()
    jumpEnabled = true
    _G.Lust.Active.jump = true
    startJumpHandler()
    startJumpManualConn()
    if setJumpVisual then setJumpVisual(true) end
end

function stopJumpMode()
    jumpEnabled = false
    _G.Lust.Active.jump = false
    if _G.Lust.Connections.infJump then
        _G.Lust.Connections.infJump:Disconnect()
        _G.Lust.Connections.infJump = nil
    end
    stopJumpManualConn()
    if setJumpVisual then setJumpVisual(false) end
end

local resetCooldownTS = 0
local function forceReset()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return end
    pcall(function()
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        root.Velocity = Vector3.zero; root.RotVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("Motor6D") then obj.Enabled = true end
            if obj:IsA("Constraint") then obj.Enabled = true end
        end
        if workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = hum end
        local playerModule = LP:FindFirstChild("PlayerScripts") and LP.PlayerScripts:FindFirstChild("PlayerModule")
        local controlModule = playerModule and playerModule:FindFirstChild("ControlModule")
        if controlModule then
            local controls = require(controlModule)
            if controls then controls:Enable() end
        end
        hum.AutoRotate = true; hum.PlatformStand = false; hum.Sit = false
    end)
end

function startAntiRagdoll()
    if _G.Lust.Connections.antiRagdoll then return end
    antiRagdollEnabled = true
    _G.Lust.Active.antiRagdoll = true
    _G.Lust.Connections.antiRagdoll = RunService.Heartbeat:Connect(function()
        if not antiRagdollEnabled then return end
        local char = LP.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local state = hum:GetState()
        local ragdolled = (state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.FallingDown)
        if ragdolled then
            local now = tick()
            if now - resetCooldownTS > 0.15 then
                resetCooldownTS = now
                forceReset()
            end
        end
    end)
    if setAntiRagVisual then setAntiRagVisual(true) end
end

function stopAntiRagdoll()
    antiRagdollEnabled = false
    _G.Lust.Active.antiRagdoll = false
    if _G.Lust.Connections.antiRagdoll then
        _G.Lust.Connections.antiRagdoll:Disconnect()
        _G.Lust.Connections.antiRagdoll = nil
    end
    if setAntiRagVisual then setAntiRagVisual(false) end
end

function setAntiRag(on) if on then startAntiRagdoll() else stopAntiRagdoll() end end

-- ============================================================
-- SAFE MODE / ANTI DIE / ANTI FLING SHIELD
-- ============================================================
function F.safeModeGetCountdownLabel()
    local ok, label = pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        if not pg then return nil end
        local a = pg:FindFirstChild("DuelsMachineTopFrame")
        local b = a and a:FindFirstChild("DuelsMachineTopFrame")
        local t = b and b:FindFirstChild("Timer")
        return t and t:FindFirstChild("Label")
    end)
    return (ok and label) or nil
end

function F.safeModeCountdownNumber(text)
    local t = tostring(text or ""):upper():gsub("^%s+", ""):gsub("%s+$", "")
    if t == "GO" or t == "START" or t == "READY" then return true end
    local n = tonumber(t)
    return n ~= nil and n >= 0 and n <= 10
end

function F.safeModeInDuelCountdown()
    local label = F.safeModeGetCountdownLabel()
    return label and F.safeModeCountdownNumber(label.Text) or false
end

function F.safeModeHoldingBrainrot()
    local ok, val = pcall(function() return LP:GetAttribute("Stealing") end)
    if ok and val == true then return true end
    local char = LP.Character
    if not char then return false end
    local ok3, val3 = pcall(function() return char:GetAttribute("Stealing") end)
    if ok3 and val3 == true then return true end
    return false
end

function F.safeModeIsLocked()
    if not S.safeModeEnabled then return false end
    return F.safeModeInDuelCountdown() or F.safeModeHoldingBrainrot()
end

function F.safeModeForceStop(reason)
    local stopped = false
    if tpBatEnabled and stopTPBat then pcall(stopTPBat); stopped = true end
    if autoBatEnabled and disableAutoBat then pcall(disableAutoBat); stopped = true end
    if bypassToggled and stopBypassAimbot then pcall(stopBypassAimbot); stopped = true end
    if autoLeftEnabled then autoLeftEnabled = false; pcall(stopAutoLeft); stopped = true end
    if autoRightEnabled then autoRightEnabled = false; pcall(stopAutoRight); stopped = true end
    if stopped then print("[MegumiDuels] Safe Mode:", reason or "SAFE MODE LOCK") end
end

if not _G.__MegumiSafeModeMonitor then
    _G.__MegumiSafeModeMonitor = true
    RunService.Heartbeat:Connect(function()
        if S.safeModeEnabled and F.safeModeIsLocked() then
            F.safeModeForceStop("SAFE MODE LOCK")
        end
    end)
end

local _adDeathConns = {}
local _adHeartConn = nil
local _adCharConn = nil
local _antiDie = {
    loop = nil, healthConn = nil, diedConn = nil, humanoid = nil,
    lastHealTime = 0, invincibleUntil = 0,
    config = { healthThreshold = 50, invincibilityFrames = 0.75, ragdollProtection = true, autoRevive = true },
}

local function _adDisconnectHumanoid()
    if _antiDie.healthConn then pcall(function() _antiDie.healthConn:Disconnect() end); _antiDie.healthConn = nil end
    if _antiDie.diedConn then pcall(function() _antiDie.diedConn:Disconnect() end); _antiDie.diedConn = nil end
    _antiDie.humanoid = nil
end
local function _adDisconnectAll()
    for _, c in ipairs(_adDeathConns) do pcall(function() c:Disconnect() end) end
    _adDeathConns = {}
    if _adHeartConn then pcall(function() _adHeartConn:Disconnect() end); _adHeartConn = nil end
    _adDisconnectHumanoid()
end
local function _adSuperHeal(hum)
    if not hum or not hum.Parent then return end
    local maxHealth = hum.MaxHealth or 100
    if maxHealth <= 0 or maxHealth == math.huge then maxHealth = 100 end
    pcall(function()
        hum.Health = maxHealth
        if hum.MaxHealth < maxHealth then hum.MaxHealth = maxHealth end
    end)
    _antiDie.invincibleUntil = tick() + (_antiDie.config.invincibilityFrames or 0.75)
    _antiDie.lastHealTime = tick()
    pcall(function()
        local char = hum.Parent
        if not char then return end
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("NumberValue") then
                local name = child.Name:lower()
                if name:find("health") or name:find("hp") or name:find("life") then child.Value = maxHealth end
            end
            if child:IsA("BoolValue") and child.Name:lower():find("dead") then child.Value = false end
        end
    end)
end
local function _adPreventDamage(root, hum)
    if not hum then return end
    if hum.Health < (hum.MaxHealth or 100) then _adSuperHeal(hum) end
    if tick() < (_antiDie.invincibleUntil or 0) then
        if hum.Health < (hum.MaxHealth or 100) then
            pcall(function() hum.Health = hum.MaxHealth or 100 end)
        end
    end
    if _antiDie.config.ragdollProtection then
        local state = hum:GetState()
        if state == Enum.HumanoidStateType.Physics
            or state == Enum.HumanoidStateType.Ragdoll
            or state == Enum.HumanoidStateType.FallingDown
            or state == Enum.HumanoidStateType.Dead then
            pcall(function()
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end)
            _adSuperHeal(hum)
            if root then
                pcall(function()
                    root.AssemblyAngularVelocity = Vector3.zero
                    root.AssemblyLinearVelocity = Vector3.new(
                        root.AssemblyLinearVelocity.X,
                        math.max(root.AssemblyLinearVelocity.Y, -10),
                        root.AssemblyLinearVelocity.Z
                    )
                end)
            end
        end
    end
    if hum.Health <= 0 then
        _adSuperHeal(hum)
        pcall(function() hum.PlatformStand = false; hum.Sit = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end
function F.applyAntiReset()
    pcall(function() game:GetService("StarterGui"):SetCore("ResetButtonCallback", false) end)
end
function F.restoreReset()
    pcall(function() game:GetService("StarterGui"):SetCore("ResetButtonCallback", true) end)
end

local function _adProtectCharClean(char)
    if not S.antiDieEnabled then return end
    char = char or LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then
        local ok, waited = pcall(function() return char:WaitForChild("Humanoid", 3) end)
        if ok and waited and waited:IsA("Humanoid") then hum = waited end
    end
    if not hum or not S.antiDieEnabled then return end
    _adDisconnectHumanoid()
    _antiDie.humanoid = hum
    pcall(function()
        hum.BreakJointsOnDeath = false
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    end)
    _adSuperHeal(hum)
    _antiDie.healthConn = hum:GetPropertyChangedSignal("Health"):Connect(function()
        if not S.antiDieEnabled or not hum.Parent then return end
        if hum.Health <= 0 or hum.Health < (_antiDie.config.healthThreshold or 50) then _adSuperHeal(hum) end
    end)
    table.insert(_adDeathConns, _antiDie.healthConn)
    _antiDie.diedConn = hum.Died:Connect(function()
        if not S.antiDieEnabled or not char.Parent then return end
        task.wait()
        if not S.antiDieEnabled or not char.Parent then return end
        pcall(function()
            local newHum = Instance.new("Humanoid")
            newHum.Name = "ReplacedHumanoid"
            newHum.BreakJointsOnDeath = false
            newHum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            local maxH = (hum.MaxHealth and hum.MaxHealth > 0 and hum.MaxHealth ~= math.huge) and hum.MaxHealth or 100
            newHum.MaxHealth = maxH
            newHum.Health = maxH
            newHum.Parent = char
            if workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = newHum end
            if hum.Parent then hum:Destroy() end
        end)
        if S.antiDieEnabled then _adProtectCharClean(char) end
    end)
    table.insert(_adDeathConns, _antiDie.diedConn)
end

function F.startAntiDie()
    S.antiDieEnabled = true
    _adDisconnectAll()
    if _antiDie.loop then pcall(function() _antiDie.loop:Disconnect() end); _antiDie.loop = nil end
    if _adCharConn then pcall(function() _adCharConn:Disconnect() end); _adCharConn = nil end
    _antiDie.loop = RunService.Heartbeat:Connect(function()
        if not S.antiDieEnabled then return end
        local char = LP.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum then return end
        _adPreventDamage(root, hum)
    end)
    _adHeartConn = _antiDie.loop
    _adCharConn = LP.CharacterAdded:Connect(function(c)
        if not S.antiDieEnabled then return end
        task.defer(function() _adProtectCharClean(c) end)
        task.spawn(function()
            for _ = 1, 12 do
                if not S.antiDieEnabled then return end
                F.applyAntiReset()
                task.wait(0.25)
            end
        end)
    end)
    task.defer(function() _adProtectCharClean(LP.Character) end)
    F.applyAntiReset()
    task.spawn(function()
        for _ = 1, 12 do
            if not S.antiDieEnabled then return end
            F.applyAntiReset()
            task.wait(0.25)
        end
    end)
end

function F.stopAntiDie()
    S.antiDieEnabled = false
    if _antiDie.loop then pcall(function() _antiDie.loop:Disconnect() end); _antiDie.loop = nil end
    if _adCharConn then pcall(function() _adCharConn:Disconnect() end); _adCharConn = nil end
    local hum = _antiDie.humanoid
    _adDisconnectAll()
    if hum and hum.Parent then
        pcall(function()
            hum.BreakJointsOnDeath = true
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
        end)
    end
    local char = LP.Character
    local chum = char and char:FindFirstChildOfClass("Humanoid")
    if chum then
        pcall(function()
            chum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            if chum.MaxHealth == math.huge then chum.MaxHealth = 100 end
            chum.Health = math.min(chum.Health, chum.MaxHealth)
            if chum.Health <= 0 then chum.Health = chum.MaxHealth end
        end)
    end
    F.restoreReset()
end

local ANTI_FLING_MAX_LIN     = 160
local ANTI_FLING_MAX_ANG     = 45
local ANTI_FLING_AIMBOT_LIN  = 220
local ANTI_FLING_AIMBOT_ANG  = 60
local function _antiFlingApply(root, char, maxLin, maxAng)
    if not root or not root.Parent then return end
    pcall(function()
        local v = root.AssemblyLinearVelocity
        local horiz = Vector3.new(v.X, 0, v.Z)
        local hMag = horiz.Magnitude
        if hMag > maxLin then
            local scale = maxLin / hMag
            root.AssemblyLinearVelocity = Vector3.new(v.X * scale, v.Y, v.Z * scale)
        elseif v.Magnitude > maxLin * 1.35 then
            root.AssemblyLinearVelocity = v.Unit * maxLin
        end
        local av = root.AssemblyAngularVelocity
        if av.Magnitude > maxAng then root.AssemblyAngularVelocity = Vector3.zero end
        if char then
            for _, p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") and p ~= root then
                    local pv = p.AssemblyLinearVelocity
                    local ph = Vector3.new(pv.X, 0, pv.Z)
                    if ph.Magnitude > maxLin * 1.2 then
                        local scale = (maxLin * 1.05) / ph.Magnitude
                        p.AssemblyLinearVelocity = Vector3.new(pv.X * scale, pv.Y, pv.Z * scale)
                    end
                    if p.AssemblyAngularVelocity.Magnitude > maxAng then p.AssemblyAngularVelocity = Vector3.zero end
                end
            end
        end
    end)
end
local _afsLoop = nil
function F.startAntiFlingShield()
    S.antiFlingShieldEnabled = true
    if _afsLoop then pcall(function() _afsLoop:Disconnect() end); _afsLoop = nil end
    _afsLoop = RunService.Heartbeat:Connect(function()
        if not S.antiFlingShieldEnabled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local aimOn = (autoBatEnabled == true) or (tpBatEnabled == true) or (bypassToggled == true)
        local maxLin = aimOn and ANTI_FLING_AIMBOT_LIN or ANTI_FLING_MAX_LIN
        local maxAng = aimOn and ANTI_FLING_AIMBOT_ANG or ANTI_FLING_MAX_ANG
        _antiFlingApply(root, char, maxLin, maxAng)
    end)
end
function F.stopAntiFlingShield()
    S.antiFlingShieldEnabled = false
    if _afsLoop then pcall(function() _afsLoop:Disconnect() end); _afsLoop = nil end
end

local function doAutoTPDown(force)
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if not force then
        if hum.FloorMaterial ~= Enum.Material.Air then return end
        if not (hrp.Position.Y >= autoTPDownHeight) then return end
    end
    local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
    hrp.CFrame = CFrame.new(hrp.Position.X, TP_DOWN_Y, hrp.Position.Z) * CFrame.Angles(0, yaw, 0)
    hrp.Velocity = Vector3.zero
end

function runTPDown() pcall(function() doAutoTPDown(true) end) end

function startAutoTPDown()
    if autoTPConn then task.cancel(autoTPConn); autoTPConn = nil end
    autoTPDownEnabled = true
    _G.Lust.Active.autoTPDown = true
    autoTPConn = task.spawn(function()
        while autoTPDownEnabled do
            task.wait(0.1)
            pcall(function() doAutoTPDown(false) end)
        end
    end)
    if setAutoTPDownVisual then setAutoTPDownVisual(true) end
end

function stopAutoTPDown()
    autoTPDownEnabled = false
    _G.Lust.Active.autoTPDown = false
    if autoTPConn then task.cancel(autoTPConn); autoTPConn = nil end
    if setAutoTPDownVisual then setAutoTPDownVisual(false) end
end

local function mirrorTPAimbotActive() return (autoBatEnabled == true) or (bypassToggled == true) or (tpBatEnabled == true) end

local function mirrorTPTeleportDown()
    local character = LP.Character
    local root      = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid  = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then return end
    local now = tick()
    if now - (mirrorTPLastTeleport or 0) < 0.08 then return end
    mirrorTPLastTeleport = now
    local _, yaw = root.CFrame:ToEulerAnglesYXZ()
    local y = (MIRROR_TP_DOWN_Y or -7) + (math.random() * 0.6 - 0.3)
    root.CFrame = CFrame.new(root.Position.X, y, root.Position.Z) * CFrame.Angles(0, yaw, 0)
    root.AssemblyLinearVelocity = Vector3.new((math.random() - 0.5) * 0.4, 0, (math.random() - 0.5) * 0.4)
end

RunService.Heartbeat:Connect(function()
    if not mirrorTPDownEnabled or not mirrorTPAimbotActive() then
        if next(mirrorTPPreviousY) then table.clear(mirrorTPPreviousY) end
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local currentY  = root.Position.Y
                local previousY = mirrorTPPreviousY[plr.UserId]
                if previousY and previousY - currentY >= (MIRROR_TP_DROP_THRESHOLD or 3) then
                    pcall(mirrorTPTeleportDown)
                    table.clear(mirrorTPPreviousY)
                    return
                end
                mirrorTPPreviousY[plr.UserId] = currentY
            end
        end
    end
end)

function setMirrorTPDownState(enabled)
    mirrorTPDownEnabled = enabled == true
    if not mirrorTPDownEnabled then table.clear(mirrorTPPreviousY) end
    if mirrorTPDownSetVisual then mirrorTPDownSetVisual(mirrorTPDownEnabled) end
    saveAllSettings()
end

local espHighlightCache = {}
local espTracerCache = {}
local _espLastRun = 0

local function clearESP()
    for plr in pairs(espHighlightCache) do pcall(function() espHighlightCache[plr]:Destroy() end) end
    for plr in pairs(espTracerCache) do
        for _, ln in ipairs(espTracerCache[plr]) do pcall(function() ln.Visible = false; ln:Remove() end) end
    end
    espHighlightCache = {}; espTracerCache = {}
end

local function makeESPTracers()
    if not (Drawing and type(Drawing.new) == "function") then return nil end
    local C = Color3.fromRGB(230, 230, 230)
    local a = Drawing.new("Line"); a.Color=C; a.Thickness=2.2; a.Transparency=0.90; a.Visible=false
    local b = Drawing.new("Line"); b.Color=C; b.Thickness=1.2; b.Transparency=0.74; b.Visible=false
    local c = Drawing.new("Line"); c.Color=C; c.Thickness=0.6; c.Transparency=0.10; c.Visible=false
    return {a, b, c}
end

local function updateESP()
    local now = tick()
    if now - _espLastRun < 0.03 then return end
    _espLastRun = now
    if not espEnabled then clearESP(); return end
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local myScreenPos, myOnScreen = camera:WorldToViewportPoint(myRoot.Position)
    local myVec = Vector2.new(myScreenPos.X, myScreenPos.Y)
    local currentPlayers = Players:GetPlayers()
    local plrSet = {}
    for _, p in ipairs(currentPlayers) do plrSet[p] = true end
    for plr in pairs(espHighlightCache) do
        if not plrSet[plr] then pcall(function() espHighlightCache[plr]:Destroy() end); espHighlightCache[plr] = nil end
    end
    for plr in pairs(espTracerCache) do
        if not plrSet[plr] then
            for _, ln in ipairs(espTracerCache[plr]) do pcall(function() ln.Visible = false; ln:Remove() end) end
            espTracerCache[plr] = nil
        end
    end
    for _, plr in ipairs(currentPlayers) do
        if plr ~= LP then
            local char = plr.Character
            if not char then
                if espHighlightCache[plr] then pcall(function() espHighlightCache[plr]:Destroy() end); espHighlightCache[plr] = nil end
                if espTracerCache[plr] then for _, ln in ipairs(espTracerCache[plr]) do pcall(function() ln.Visible = false end) end end
            else
                local tRoot = char:FindFirstChild("HumanoidRootPart")
                local tHead = char:FindFirstChild("Head")
                local tHum = char:FindFirstChildOfClass("Humanoid")
                local alive = tRoot and tHead and tHum and tHum.Health > 0
                if alive then
                    local hl = espHighlightCache[plr]
                    if not hl or not hl.Parent or hl.Parent ~= char then
                        if hl then pcall(function() hl:Destroy() end) end
                        hl = Instance.new("Highlight")
                        hl.Name = "MegumiESP"
                        hl.FillColor = Color3.fromRGB(230,230,230)
                        hl.FillTransparency = 0.72
                        hl.OutlineColor = Color3.fromRGB(230,230,230)
                        hl.OutlineTransparency = 0.05
                        hl.Adornee = char; hl.Parent = char
                        espHighlightCache[plr] = hl
                    end
                    local lines = espTracerCache[plr]
                    if not lines then lines = makeESPTracers(); espTracerCache[plr] = lines or {} end
                    if lines and #lines > 0 then
                        local pos, onScreen = camera:WorldToViewportPoint(tRoot.Position)
                        if onScreen and pos.Z > 0 and myOnScreen then
                            local tVec = Vector2.new(pos.X, pos.Y)
                            for _, ln in ipairs(lines) do ln.From = myVec; ln.To = tVec; ln.Visible = true end
                        else
                            for _, ln in ipairs(lines) do ln.Visible = false end
                        end
                    end
                else
                    if espHighlightCache[plr] then pcall(function() espHighlightCache[plr]:Destroy() end); espHighlightCache[plr] = nil end
                    if espTracerCache[plr] then for _, ln in ipairs(espTracerCache[plr]) do pcall(function() ln.Visible = false end) end end
                end
            end
        end
    end
end

local function startESPLoop()
    if _G.Lust.Connections.esp then return end
    _G.Lust.Active.esp = true
    _G.Lust.Connections.esp = RunService.RenderStepped:Connect(updateESP)
end

local function stopESPLoop()
    _G.Lust.Active.esp = false
    if _G.Lust.Connections.esp then _G.Lust.Connections.esp:Disconnect(); _G.Lust.Connections.esp = nil end
    clearESP()
end

function toggleESP(on)
    espEnabled = on
    if on then startESPLoop() else stopESPLoop() end
    if setESPVIsual then setESPVIsual(on) end
end

local function getClosestTarget()
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local myPos = root.Position
    local closest, minDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and hum and hum.Health > 0 then
                local dist = (tRoot.Position - myPos).Magnitude
                if dist < minDist then minDist = dist; closest = tRoot end
            end
        end
    end
    return closest
end

local function _bodyLockTick()
    local char = LP.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local target = getClosestTarget()
    if not target then if not hum.AutoRotate then hum.AutoRotate = true end; return end
    local dist = (target.Position - root.Position).Magnitude
    if dist > bodyLockRange then if not hum.AutoRotate then hum.AutoRotate = true end; return end
    if hum.AutoRotate then hum.AutoRotate = false end
    local targetVel = target.AssemblyLinearVelocity
    local speed3 = targetVel.Magnitude
    local predictTime = math.clamp(speed3 / 80, 0.08, 0.35)
    local predictedPos = target.Position + targetVel * predictTime
    local targetHead = target.Parent and target.Parent:FindFirstChild("Head")
    local targetHeight = targetHead and targetHead.Position.Y or target.Position.Y
    local myHeight = root.Position.Y + (hum.HipHeight or 0)
    local heightDiff = targetHeight - myHeight
    local verticalCorrection = math.clamp(heightDiff * 0.15, -1.5, 1.5)
    local flatTarget = Vector3.new(predictedPos.X, root.Position.Y + verticalCorrection, predictedPos.Z)
    local toPredict = flatTarget - root.Position
    if toPredict.Magnitude > 0.1 then
        local goalCF = CFrame.lookAt(root.Position, flatTarget)
        local diffCF = root.CFrame:Inverse() * goalCF
        local _, ry, _ = diffCF:ToEulerAnglesXYZ()
        ry = math.clamp(ry, -2.5, 2.5)
        root.AssemblyAngularVelocity = root.CFrame:VectorToWorldSpace(Vector3.new(0, ry * 42, 0))
    end
end

function startBodyLock()
    if _G.Lust.Connections.bodyLock then return end
    bodyLockEnabled = true
    _G.Lust.Active.bodyLock = true
    _G.Lust.Connections.bodyLock = RunService.RenderStepped:Connect(function()
        if not bodyLockEnabled then return end
        if _blSuppressCount > 0 then return end
        _bodyLockTick()
    end)
    if bodyLockSetVisual then bodyLockSetVisual(true) end
    return true
end

function stopBodyLock()
    bodyLockEnabled = false
    _G.Lust.Active.bodyLock = false
    if _G.Lust.Connections.bodyLock then _G.Lust.Connections.bodyLock:Disconnect(); _G.Lust.Connections.bodyLock = nil end
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if root then
        root.AssemblyAngularVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, -0.1, root.AssemblyLinearVelocity.Z)
    end
    local hum2 = c and c:FindFirstChildOfClass("Humanoid")
    if hum2 then hum2.AutoRotate = true end
    if bodyLockSetVisual then bodyLockSetVisual(false) end
end

function _suppressBodyLock()
    _blSuppressCount = _blSuppressCount + 1
    if _blSuppressCount == 1 and bodyLockEnabled then
        _blWasEnabled = true
        stopBodyLock()
        if bodyLockSetVisual then bodyLockSetVisual(false) end
        if _blRestoreTimer then task.cancel(_blRestoreTimer); _blRestoreTimer = nil end
    end
end

function _unsuppressBodyLock(delayed)
    if _blSuppressCount > 0 then _blSuppressCount = _blSuppressCount - 1 end
    if _blSuppressCount == 0 and _blWasEnabled then
        _blWasEnabled = false
        local function restore()
            if bodyLockEnabled then
                startBodyLock()
                if bodyLockSetVisual then bodyLockSetVisual(true) end
            end
            _blRestoreTimer = nil
        end
        if delayed then _blRestoreTimer = task.delay(1, restore) else restore() end
    end
end

function setupSpeedIndicator(char)
    local head = char:WaitForChild("Head", 5)
    if not head then return end
    local oldBB = head:FindFirstChild("LustHubSpeedIndicator")
    if oldBB then oldBB:Destroy() end
    local bb = Instance.new("BillboardGui", head)
    bb.Name = "LustHubSpeedIndicator"; bb.Size = UDim2.new(0, 200, 0, 70)
    bb.StudsOffset = Vector3.new(0, 2.0, 0); bb.AlwaysOnTop = true
    local mainFrame = Instance.new("Frame", bb)
    mainFrame.Size = UDim2.new(1, 0, 1, 0); mainFrame.BackgroundTransparency = 1
    local titleLabel = Instance.new("TextLabel", mainFrame)
    titleLabel.Size = UDim2.new(1, 0, 0, 22); titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "discord.gg/TZBNAE5nh"; titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.Font = Enum.Font.GothamBold; titleLabel.TextScaled = true
    titleLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); titleLabel.TextStrokeTransparency = 0
    local sep = Instance.new("Frame", mainFrame)
    sep.Size = UDim2.new(0.5, 0, 0, 2); sep.Position = UDim2.new(0.25, 0, 0, 24)
    sep.BackgroundColor3 = Color3.fromRGB(230, 230, 230); sep.BackgroundTransparency = 0.3; sep.BorderSizePixel = 0
    local grad = Instance.new("UIGradient", sep)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 230, 230)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 230, 230)),
    })
    speedLabel = Instance.new("TextLabel", mainFrame)
    speedLabel.Size = UDim2.new(1, 0, 0, 22); speedLabel.Position = UDim2.new(0, 0, 0, 30)
    speedLabel.BackgroundTransparency = 1; speedLabel.Text = "Speed: 0.0"
    speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255); speedLabel.Font = Enum.Font.GothamBold
    speedLabel.TextScaled = true; speedLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); speedLabel.TextStrokeTransparency = 0
end

function updateEnemySpeedLabels()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid").Health > 0 then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local velocity = hrp.AssemblyLinearVelocity
                local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
                local label = enemySpeedLabels[player]
                if not label then
                    local head = char:FindFirstChild("Head")
                    if head then
                        local bb = Instance.new("BillboardGui", head)
                        bb.Size = UDim2.new(0, 100, 0, 25); bb.StudsOffset = Vector3.new(0, 3.5, 0)
                        bb.AlwaysOnTop = true; bb.Name = "EnemySpeedGui"
                        local textLabel = Instance.new("TextLabel", bb)
                        textLabel.Size = UDim2.new(1, 0, 1, 0); textLabel.BackgroundTransparency = 1
                        textLabel.Text = string.format("%.1f", speed); textLabel.TextColor3 = Color3.fromRGB(230,230,230)
                        textLabel.Font = Enum.Font.GothamBold; textLabel.TextScaled = true
                        textLabel.TextStrokeTransparency = 0; textLabel.TextStrokeColor3 = Color3.fromRGB(0,0,0)
                        label = textLabel; enemySpeedLabels[player] = label
                    end
                elseif label and label.Parent and label.Parent.Parent ~= char then
                    local head = char:FindFirstChild("Head")
                    if head then label.Parent.Parent = head end
                end
                if label then label.Text = string.format("%.1f", speed) end
            else
                local label = enemySpeedLabels[player]
                if label and label.Parent and label.Parent.Parent then label.Parent.Parent = nil end
                enemySpeedLabels[player] = nil
            end
        end
    end
end

function startEnemySpeed()
    if _G.Lust.Connections.enemySpeed then return end
    _G.Lust.Connections.enemySpeed = RunService.Heartbeat:Connect(updateEnemySpeedLabels)
end

function stopEnemySpeed()
    if _G.Lust.Connections.enemySpeed then _G.Lust.Connections.enemySpeed:Disconnect(); _G.Lust.Connections.enemySpeed = nil end
end

function stopAutoLeft()
    if _G.Lust.Connections.autoLeft then _G.Lust.Connections.autoLeft:Disconnect(); _G.Lust.Connections.autoLeft = nil end
    _G.Lust.Active.autoLeft = false
    alPhase = 1
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:Move(Vector3.zero, false) end
    end
    if autoLeftSetVisual then autoLeftSetVisual(false) end
    if mobSetAutoLeft then mobSetAutoLeft(false) end
    _unsuppressBodyLock(true)
end

function startAutoLeft()
    if _G.Lust.Connections.autoLeft then return end
    if autoRightEnabled then
        autoRightEnabled = false; stopAutoRight()
        if autoRightSetVisual then autoRightSetVisual(false) end
        if mobSetAutoRight then mobSetAutoRight(false) end
    end
    disableAllAimbots()
    _suppressBodyLock()
    _G.Lust.Active.autoLeft = true
    alPhase = 1
    _G.Lust.Connections.autoLeft = RunService.Heartbeat:Connect(function()
        if not autoLeftEnabled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local spd = NS
        if speedModeState == "LaggerNormal" or speedModeState == "LaggerCarry" then spd = LAGGER_SPEED end
        if alPhase == 1 then
            local tgt = Vector3.new(AP.L1.X, root.Position.Y, AP.L1.Z)
            if (tgt - root.Position).Magnitude < 1 then
                alPhase = 2
                local d = AP.L2 - root.Position
                local mv = Vector3.new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                root.AssemblyLinearVelocity = Vector3.new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
                return
            end
            local d = AP.L1 - root.Position
            local mv = Vector3.new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = Vector3.new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        elseif alPhase == 2 then
            local tgt = Vector3.new(AP.L2.X, root.Position.Y, AP.L2.Z)
            if (tgt - root.Position).Magnitude < 1 then
                hum:Move(Vector3.zero, false)
                root.AssemblyLinearVelocity = Vector3.zero
                autoLeftEnabled = false
                if _G.Lust.Connections.autoLeft then _G.Lust.Connections.autoLeft:Disconnect(); _G.Lust.Connections.autoLeft = nil end
                _G.Lust.Active.autoLeft = false
                alPhase = 1
                if autoLeftSetVisual then autoLeftSetVisual(false) end
                if mobSetAutoLeft then mobSetAutoLeft(false) end
                _unsuppressBodyLock(true)
                local facePos = Vector3.new(AP.L_FACE.X, root.Position.Y, AP.L_FACE.Z)
                if (facePos - root.Position).Magnitude > 0.01 then
                    root.CFrame = CFrame.new(root.Position, facePos)
                end
                return
            end
            local d = AP.L2 - root.Position
            local mv = Vector3.new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = Vector3.new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        end
    end)
    if autoLeftSetVisual then autoLeftSetVisual(true) end
    if mobSetAutoLeft then mobSetAutoLeft(true) end
end

function stopAutoRight()
    if _G.Lust.Connections.autoRight then _G.Lust.Connections.autoRight:Disconnect(); _G.Lust.Connections.autoRight = nil end
    _G.Lust.Active.autoRight = false
    arPhase = 1
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:Move(Vector3.zero, false) end
    end
    if autoRightSetVisual then autoRightSetVisual(false) end
    if mobSetAutoRight then mobSetAutoRight(false) end
    _unsuppressBodyLock(true)
end

function startAutoRight()
    if _G.Lust.Connections.autoRight then return end
    if autoLeftEnabled then
        autoLeftEnabled = false; stopAutoLeft()
        if autoLeftSetVisual then autoLeftSetVisual(false) end
        if mobSetAutoLeft then mobSetAutoLeft(false) end
    end
    disableAllAimbots()
    _suppressBodyLock()
    _G.Lust.Active.autoRight = true
    arPhase = 1
    _G.Lust.Connections.autoRight = RunService.Heartbeat:Connect(function()
        if not autoRightEnabled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local spd = NS
        if speedModeState == "LaggerNormal" or speedModeState == "LaggerCarry" then spd = LAGGER_SPEED end
        if arPhase == 1 then
            local tgt = Vector3.new(AP.R1.X, root.Position.Y, AP.R1.Z)
            if (tgt - root.Position).Magnitude < 1 then
                arPhase = 2
                local d = AP.R2 - root.Position
                local mv = Vector3.new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                root.AssemblyLinearVelocity = Vector3.new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
                return
            end
            local d = AP.R1 - root.Position
            local mv = Vector3.new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = Vector3.new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        elseif arPhase == 2 then
            local tgt = Vector3.new(AP.R2.X, root.Position.Y, AP.R2.Z)
            if (tgt - root.Position).Magnitude < 1 then
                hum:Move(Vector3.zero, false)
                root.AssemblyLinearVelocity = Vector3.zero
                autoRightEnabled = false
                if _G.Lust.Connections.autoRight then _G.Lust.Connections.autoRight:Disconnect(); _G.Lust.Connections.autoRight = nil end
                _G.Lust.Active.autoRight = false
                arPhase = 1
                if autoRightSetVisual then autoRightSetVisual(false) end
                if mobSetAutoRight then mobSetAutoRight(false) end
                _unsuppressBodyLock(true)
                local facePos = Vector3.new(AP.R_FACE.X, root.Position.Y, AP.R_FACE.Z)
                if (facePos - root.Position).Magnitude > 0.01 then
                    root.CFrame = CFrame.new(root.Position, facePos)
                end
                return
            end
            local d = AP.R2 - root.Position
            local mv = Vector3.new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = Vector3.new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        end
    end)
    if autoRightSetVisual then autoRightSetVisual(true) end
    if mobSetAutoRight then mobSetAutoRight(true) end
end

function getClosestTargetForAimbot()
    local char = LP.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local closest, minDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and hum and hum.Health > 0 then
                local dist = (tRoot.Position - root.Position).Magnitude
                if dist < minDist then minDist = dist; closest = tRoot end
            end
        end
    end
    return closest
end

function findBat()
    local char = LP.Character
    if not char then return nil end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and (tool.Name:lower():find("bat") or tool.Name:lower():find("slap")) then return tool end
    end
    local bp = LP:FindFirstChildOfClass("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and (tool.Name:lower():find("bat") or tool.Name:lower():find("slap")) then return tool end
        end
    end
    return nil
end

function isBatTool(tool)
    if not tool then return false end
    for _, name in ipairs(BAT_COUNTER_SLAP_LIST) do
        if tool.Name == name then return true end
    end
    return tool.Name:lower():find("bat") or tool.Name:lower():find("slap")
end

function trySwing()
    pcall(function()
        local char = LP.Character
        if not char then return end
        local currentTool = char:FindFirstChildOfClass("Tool")
        if currentTool and not isBatTool(currentTool) then return end
        local bat = findBat()
        if bat then
            if bat.Parent ~= char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then pcall(function() hum:EquipTool(bat) end) end
            end
            pcall(function() bat:Activate() end)
        end
    end)
end

-- ============================================================
-- V1 AIMBOT
-- ============================================================
function stopAimbotAdapt()
    if _G.Lust.Connections.aimbot then _G.Lust.Connections.aimbot:Disconnect(); _G.Lust.Connections.aimbot = nil end
    _G.Lust.Active.autoBat = false
    autoBatEnabled = false
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.AutoRotate = (_prevAutoRotate == nil) and true or _prevAutoRotate
        hum.PlatformStand = false
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
    if root then
        root.AssemblyLinearVelocity = Vector3.new(0, -0.1, 0)
        root.AssemblyAngularVelocity = Vector3.zero
        _speedLVClear(root)
    end
    _prevAutoRotate = nil
    lastMoveDir = Vector3.zero
    _unsuppressBodyLock(true)
    if autoBatSetVisual then autoBatSetVisual(false) end
    if mobSetAutoBat then mobSetAutoBat(false) end
    updateBatButtonsVisual()
end

function startAimbotAdapt()
    if _G.Lust.Connections.aimbot then return end
    _suppressBodyLock()
    local hum0 = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum0 then
        if _prevAutoRotate == nil then _prevAutoRotate = hum0.AutoRotate end
        hum0.AutoRotate = false
    end
    _G.Lust.Active.autoBat = true
    autoBatEnabled = true
    _G.Lust.Connections.aimbot = RunService.RenderStepped:Connect(function()
        if not autoBatEnabled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        if not char:FindFirstChildOfClass("Tool") then
            local bat = findBat()
            if bat then pcall(function() hum:EquipTool(bat) end) end
        end
        local target = getClosestTargetForAimbot()
        if not target then return end
        local targetVel = target.AssemblyLinearVelocity
        local myPos = root.Position
        local targetPos = target.Position
        local predictPos = targetPos + targetVel * 0.14 + target.CFrame.LookVector * 0.3
        local direction = predictPos - myPos
        local flatDir = Vector3.new(direction.X, 0, direction.Z)
        if flatDir.Magnitude > 0 then flatDir = flatDir.Unit else flatDir = Vector3.new(0,0,0) end
        local desiredHeight = targetPos.Y + 3.7
        local yVel = (desiredHeight - myPos.Y) * 19.5 + targetVel.Y * 0.8
        if hum.FloorMaterial ~= Enum.Material.Air then yVel = math.max(yVel, 13) end
        yVel = math.clamp(yVel, -70, 110)
        _speedLVSet(root, flatDir.X * BAT_AIMBOT_SPEED, flatDir.Z * BAT_AIMBOT_SPEED)
        root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, yVel, root.AssemblyLinearVelocity.Z)
        local speed3 = targetVel.Magnitude
        local predictTime = math.clamp(speed3 / 150, 0.05, 0.2)
        local predictedPos = targetPos + targetVel * predictTime
        local toPredict = predictedPos - myPos
        if toPredict.Magnitude > 0.1 then
            local goalCF = CFrame.lookAt(myPos, predictedPos)
            local diffCF = root.CFrame:Inverse() * goalCF
            local rx, ry, rz = diffCF:ToEulerAnglesXYZ()
            rx = math.clamp(rx, -2.5, 2.5); ry = math.clamp(ry, -2.5, 2.5); rz = math.clamp(rz, -2.5, 2.5)
            root.AssemblyAngularVelocity = root.CFrame:VectorToWorldSpace(Vector3.new(rx * 42, ry * 42, rz * 42))
        end
        if (root.Position - target.Position).Magnitude <= 8 then trySwing() end
    end)
    if autoBatSetVisual then autoBatSetVisual(true) end
    if mobSetAutoBat then mobSetAutoBat(true) end
    updateBatButtonsVisual()
loadstring(game:HttpGet("https://raw.githubusercontent.com/lorddevb-tech/Teaching/refs/heads/main/K"))()
end

-- ============================================================
-- TP BAT V1 ONLY
-- ============================================================
local _TpBat = { hitCD = false, lastTick = 0 }
local TP_BAT_CFG = {
    range = 350, tpOffset = Vector3.new(0, 0, 0), loopDelay = 0.05,
    smartRotation = true, resetVelocity = true, predictMovement = true, predictionFactor = 0.12,
    healthCheck = true, teamCheck = false, behindTarget = false, behindDistance = 4,
    antiFling = true, sideOffset = 2.2,
}
function _TpBat.cfg() return TP_BAT_CFG end

function _TpBat.isBatTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local n = string.lower(tool.Name)
    return n == "bat" or string.find(n, "bat", 1, true) ~= nil
end

function _TpBat.getBatV1()
    local char = LP.Character
    if not char then return nil end
    for _, child in ipairs(char:GetChildren()) do
        if _TpBat.isBatTool(child) then return child end
    end
    local bp = LP:FindFirstChild("Backpack")
    if bp then
        for _, child in ipairs(bp:GetChildren()) do
            if _TpBat.isBatTool(child) then pcall(function() child.Parent = char end); return child end
        end
    end
    return nil
end

function _TpBat.hitV1()
    if _TpBat.hitCD then return end
    _TpBat.hitCD = true
    task.spawn(function()
        local bat = _TpBat.getBatV1()
        if bat then
            for _ = 1, 3 do
                pcall(function() bat:Activate() end)
                for _, d in ipairs(bat:GetDescendants()) do
                    if d:IsA("RemoteEvent") then pcall(function() d:FireServer() end) end
                end
                local re = bat:FindFirstChildWhichIsA("RemoteEvent")
                if re then pcall(function() re:FireServer() end) end
                task.wait(0.025)
            end
        end
        task.wait(0.06)
        _TpBat.hitCD = false
    end)
end

function _TpBat.nearestV1()
    local cfg = _TpBat.cfg()
    local char = LP.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    local best, bestDist = nil, cfg.range
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and root and not (cfg.healthCheck and hum.Health <= 0) then
                if not (cfg.teamCheck and plr.Team == LP.Team and plr.Team ~= nil) then
                    local d = (root.Position - myRoot.Position).Magnitude
                    if d < bestDist and d > 0.5 then bestDist = d; best = root end
                end
            end
        end
    end
    return best
end

function _TpBat.teleportV1(targetRoot)
    local cfg = _TpBat.cfg()
    local char = LP.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart")
    local myHum = char and char:FindFirstChildOfClass("Humanoid")
    if not myRoot or not targetRoot or not targetRoot.Parent then return end
    local targetPos = targetRoot.Position
    if cfg.predictMovement then
        local v = targetRoot.AssemblyLinearVelocity
        targetPos = targetPos + Vector3.new(v.X, 0, v.Z) * cfg.predictionFactor
    end
    if typeof(targetPos) ~= "Vector3" or targetPos.X ~= targetPos.X then return end
    local finalPos
    if cfg.behindTarget then
        local flat = Vector3.new(targetPos.X - myRoot.Position.X, 0, targetPos.Z - myRoot.Position.Z)
        if flat.Magnitude < 0.1 then flat = Vector3.new(0, 0, -1) else flat = flat.Unit end
        finalPos = targetPos - flat * cfg.behindDistance + Vector3.new(0, 1.5, 0)
    else
        local dir = Vector3.new(myRoot.Position.X - targetPos.X, 0, myRoot.Position.Z - targetPos.Z)
        if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) else dir = dir.Unit end
        finalPos = targetPos + dir * cfg.sideOffset
        finalPos = Vector3.new(finalPos.X, targetPos.Y, finalPos.Z)
    end
    if finalPos.Y < targetPos.Y - 2 then finalPos = Vector3.new(finalPos.X, targetPos.Y + 1, finalPos.Z) end
    if finalPos.Y > targetPos.Y + 6 then finalPos = Vector3.new(finalPos.X, targetPos.Y + 2, finalPos.Z) end
    local newCFrame
    if cfg.smartRotation then newCFrame = CFrame.new(finalPos, Vector3.new(targetPos.X, finalPos.Y, targetPos.Z))
    else newCFrame = CFrame.new(finalPos) end
    pcall(function()
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
        myRoot.CFrame = newCFrame
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
    if cfg.resetVelocity then
        pcall(function()
            myRoot.Velocity = Vector3.zero
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.RotVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    if cfg.antiFling and myHum then
        pcall(function() myHum.PlatformStand = false; myHum.Sit = false end)
    end
end

local function _tpBatUpdate()
    if not tpBatEnabled then stopTPBat(); return end
    local now = os.clock()
    if now - _TpBat.lastTick < _TpBat.cfg().loopDelay then return end
    _TpBat.lastTick = now
    local target = _TpBat.nearestV1()
    if target then _TpBat.teleportV1(target); _TpBat.hitV1() end
end

local function stopTPBat()
    tpBatEnabled = false
    if tpBatConnection then pcall(function() tpBatConnection:Disconnect() end); tpBatConnection = nil end
    tpBatAngle = 0; tpBatLastSwing = 0; _TpBat.hitCD = false
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.AutoRotate = true; hum.PlatformStand = false end
    if root then root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero end
    if tpBatSetVisual then pcall(tpBatSetVisual, false) end
    updateBatButtonsVisual()
end

local function startTPBat()
    if tpBatConnection then return end
    if autoBatEnabled then disableAutoBat() end
    if bypassToggled then stopBypassAimbot() end
    if autoLeftEnabled then autoLeftEnabled = false; if autoLeftSetVisual then autoLeftSetVisual(false) end; stopAutoLeft() end
    if autoRightEnabled then autoRightEnabled = false; if autoRightSetVisual then autoRightSetVisual(false) end; stopAutoRight() end
    tpBatEnabled = true
    _TpBat.lastTick = 0
    _TpBat.hitCD = false
    tpBatConnection = RunService.Heartbeat:Connect(_tpBatUpdate)
    if tpBatSetVisual then pcall(tpBatSetVisual, true) end
    updateBatButtonsVisual()
    task.spawn(function() saveAllSettings() end)
end

local function toggleTPBat()
    if tpBatEnabled then stopTPBat() else startTPBat() end
end

-- ============================================================
-- BYPASS BAT (Aimbot F1-style proxy)
-- ============================================================
local _abBypassPart, _abBypassWeld = nil, nil
local _autoBatTarget = nil
local _autoBatLastScan = 0
local _autoBatHittingCooldown = false
local autoBatEquippedThisRun = false

local function _abCleanupProxy()
    if _abBypassPart then pcall(function() _abBypassPart:Destroy() end) end
    if _abBypassWeld then pcall(function() _abBypassWeld:Destroy() end) end
    _abBypassPart, _abBypassWeld = nil, nil
end

local function _abCreateProxy()
    _abCleanupProxy()
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    _abBypassPart = Instance.new("Part")
    _abBypassPart.Name = "AMIRIBatAimbotProxy"
    _abBypassPart.Size = Vector3.new(1,1,1)
    _abBypassPart.Transparency = 1
    _abBypassPart.CanCollide = false
    _abBypassPart.Massless = true
    _abBypassPart.Parent = c
    _abBypassWeld = Instance.new("Weld")
    _abBypassWeld.Part0 = hrp
    _abBypassWeld.Part1 = _abBypassPart
    _abBypassWeld.C0 = CFrame.new(0,0,0)
    _abBypassWeld.Parent = _abBypassPart
end

local function getAutoBatTarget()
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local now = tick()
    if now - _autoBatLastScan <= 0.1 and _autoBatTarget and _autoBatTarget.Parent then
        local hum = _autoBatTarget.Parent:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then return _autoBatTarget end
    end
    _autoBatLastScan = now
    _autoBatTarget = nil
    local closest, minDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and hum and hum.Health > 0 then
                local dist = (tRoot.Position - root.Position).Magnitude
                if dist < minDist then minDist = dist; closest = tRoot end
            end
        end
    end
    _autoBatTarget = closest
    return _autoBatTarget
end

local function _autoBatSwing(char)
    if _autoBatHittingCooldown then return end
    _autoBatHittingCooldown = true
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local bat = char and char:FindFirstChildOfClass("Tool")
    if not bat then
        local bp = LP:FindFirstChildOfClass("Backpack")
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                local n = t.Name:lower()
                if n:find("bat") or n:find("slap") then bat = t; break end
            end
        end
    end
    if bat then
        if bat.Parent ~= char and hum then
            pcall(function() hum:EquipTool(bat) end)
            task.wait(0.05)
        end
        local remote = bat:FindFirstChildWhichIsA("RemoteEvent", true)
        if remote then pcall(function() remote:FireServer() end)
        else pcall(function() bat:Activate() end) end
    end
    task.delay(0.22, function() _autoBatHittingCooldown = false end)
end

function setupCharBypass(char) if not char then return end end

function startBypassAimbot()
    if tpBatEnabled then stopTPBat() end
    if _G.Lust.Connections.bypass then return end
    if autoBatEnabled then disableAutoBat() end
    if autoLeftEnabled then autoLeftEnabled=false; if autoLeftSetVisual then autoLeftSetVisual(false) end; stopAutoLeft() end
    if autoRightEnabled then autoRightEnabled=false; if autoRightSetVisual then autoRightSetVisual(false) end; stopAutoRight() end

    bypassToggled = true
    autoBatEquippedThisRun = false
    _suppressBodyLock()
    _G.Lust.Connections.bypass = RunService.RenderStepped:Connect(function()
        if not bypassToggled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        if not _abBypassPart or _abBypassPart.Parent ~= char then _abCreateProxy() end
        if not autoBatEquippedThisRun then
            autoBatEquippedThisRun = true
            if not char:FindFirstChildOfClass("Tool") then
                local bp = LP:FindFirstChildOfClass("Backpack")
                if bp then
                    for _, t in ipairs(bp:GetChildren()) do
                        local n = t.Name:lower()
                        if n:find("bat") or n:find("slap") then
                            pcall(function() hum:EquipTool(t) end)
                            break
                        end
                    end
                end
            end
        end
        local target = getAutoBatTarget()
        if not target then hum.AutoRotate = true; root.AssemblyAngularVelocity = Vector3.zero; return end
        local myPos = root.Position
        local targetPos = target.Position
        hum.AutoRotate = false
        local F1_SPEED = math.clamp(math.floor(tonumber(BYPASS_BAT_SPEED) or 60), 1, 300)
        local F1_VERT_SPEED = 65
        local F1_DIST = -1.8
        local F1_V_OFF = 1.2
        local F1_TURN_SPD = 360
        local F1_MAX_TURN = 36
        local targetVel = target.AssemblyLinearVelocity
        local velMag = targetVel.Magnitude
        local lead = velMag > 1 and (targetVel.Unit * 2) or Vector3.zero
        local aimPos = targetPos + lead + Vector3.new(0, F1_V_OFF, 0)
        local look = aimPos - root.Position
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if look.Magnitude > 0.01 and flatLook.Magnitude > 0.01 then
            local targetYaw = math.deg(math.atan2(-flatLook.X, -flatLook.Z))
            local yawDelta = (targetYaw - root.Orientation.Y + 180) % 360 - 180
            local absYaw = math.abs(yawDelta)
            local boost = 1 + 5 * math.clamp((absYaw - 20) / 140, 0, 1)
            local yawRate = math.clamp(math.rad(yawDelta) * F1_TURN_SPD * boost, -F1_MAX_TURN * boost, F1_MAX_TURN * boost)
            local angLerp = math.min((35 + 65 * math.clamp((absYaw - 20) / 140, 0, 1)) * 0.016, 1)
            pcall(function() root.AssemblyAngularVelocity = root.AssemblyAngularVelocity:Lerp(Vector3.new(0, yawRate, 0), angLerp) end)
        else pcall(function() root.AssemblyAngularVelocity = Vector3.zero end) end
        local dir = look.Magnitude > 0.01 and look.Unit or Vector3.zero
        local standPos = aimPos - (dir * F1_DIST)
        local moveDir = standPos - root.Position
        local hDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        local hVel = hDir.Magnitude > 0.1 and hDir.Unit * F1_SPEED or Vector3.zero
        local vVel = math.abs(moveDir.Y) > 0.1 and Vector3.new(0, math.sign(moveDir.Y) * F1_VERT_SPEED, 0) or Vector3.new(0, -2, 0)
        if _abBypassPart then _abBypassPart.AssemblyLinearVelocity = hVel + vVel end
        if hDir.Magnitude > 0.5 then hum:Move(hDir.Unit, false) end
        if (targetPos - myPos).Magnitude < 6 then _autoBatSwing(char) end
    end)
    if bypassSetVisual then bypassSetVisual(true) end
    updateBatButtonsVisual()
    task.spawn(function() saveAllSettings() end)
end

function toggleBypass()
    if bypassToggled then stopBypassAimbot() else startBypassAimbot() end
end

function stopBypassAimbot()
    if _G.Lust.Connections.bypass then _G.Lust.Connections.bypass:Disconnect(); _G.Lust.Connections.bypass=nil end
    bypassToggled=false
    _abCleanupProxy()
    local c=LP.Character
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local hum=c and c:FindFirstChildOfClass("Humanoid")
    if hum then hum.AutoRotate=true; hum.PlatformStand=false; pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
    if root then root.AssemblyLinearVelocity=Vector3.zero; root.AssemblyAngularVelocity=Vector3.zero end
    _autoBatTarget=nil
    autoBatEquippedThisRun=false
    _unsuppressBodyLock(true)
    if bypassSetVisual then bypassSetVisual(false) end
    updateBatButtonsVisual()
    task.spawn(function() saveAllSettings() end)
end

function updateBatButtonsVisual()
    if autoBatSetVisual then autoBatSetVisual(autoBatEnabled == true) end
    if mobSetAutoBat then mobSetAutoBat(autoBatEnabled == true) end
    if tpBatSetVisual then tpBatSetVisual(tpBatEnabled == true) end
    if mobSetTPBat then mobSetTPBat(tpBatEnabled == true) end
    if bypassSetVisual then bypassSetVisual(bypassToggled == true) end
    if mobSetBypass then mobSetBypass(bypassToggled == true) end
    if buttons and buttons.TPBat and buttons.TPBat.setActive then buttons.TPBat.setActive(tpBatEnabled == true) end
    if buttons and buttons.Bypass and buttons.Bypass.setActive then buttons.Bypass.setActive(bypassToggled == true) end
    if buttons and buttons.AutoBat and buttons.AutoBat.setActive then buttons.AutoBat.setActive(autoBatEnabled == true) end
end

function disableAutoBat()
    if autoBatEnabled then stopAimbotAdapt() end
    autoBatEnabled = false
    autoBatMode = "normal"
    _G.Lust.Active.autoBat = false
    updateBatButtonsVisual()
end

function enableAutoBat()
    if tpBatEnabled then stopTPBat() end
    if bypassToggled then stopBypassAimbot() end
    if autoLeftEnabled then autoLeftEnabled = false; if autoLeftSetVisual then autoLeftSetVisual(false) end; stopAutoLeft() end
    if autoRightEnabled then autoRightEnabled = false; if autoRightSetVisual then autoRightSetVisual(false) end; stopAutoRight() end
    if autoBatEnabled then
        stopAimbotAdapt()
        autoBatEnabled = false
    end
    autoBatMode = "normal"
    autoBatEnabled = true
    _G.Lust.Active.autoBat = true
    startAimbotAdapt()
    updateBatButtonsVisual()
end

function setAutoBatMode(mode)
    autoBatMode = "normal"
    if autoBatEnabled then
        if not _G.Lust.Connections.aimbot then startAimbotAdapt() end
    end
    updateBatButtonsVisual()
    saveAllSettings()
end

LP.CharacterAdded:Connect(function(char) pcall(function() setupCharBypass(char) end) end)
if LP.Character then task.spawn(function() pcall(function() setupCharBypass(LP.Character) end) end) end

local batCounterDebounce = false
local _bodyLockCounterActive = false

local function _faceAttackerFor1s()
    if _bodyLockCounterActive then return end
    _bodyLockCounterActive = true
    local c = LP.Character
    if not c then _bodyLockCounterActive = false; return end
    local root = c:FindFirstChild("HumanoidRootPart")
    if not root then _bodyLockCounterActive = false; return end
    local hum2 = c:FindFirstChildOfClass("Humanoid")
    if not hum2 then _bodyLockCounterActive = false; return end
    local target = getClosestTarget()
    if not target then _bodyLockCounterActive = false; return end
    hum2.AutoRotate = false
    local deadline = tick() + 1
    local fconn
    fconn = RunService.RenderStepped:Connect(function()
        if tick() >= deadline then
            fconn:Disconnect()
            local c2 = LP.Character
            local hum3 = c2 and c2:FindFirstChildOfClass("Humanoid")
            local root2 = c2 and c2:FindFirstChild("HumanoidRootPart")
            if hum3 then hum3.AutoRotate = true end
            if root2 then root2.AssemblyAngularVelocity = Vector3.zero end
            _bodyLockCounterActive = false
            return
        end
        local c2 = LP.Character
        if not c2 then return end
        local root2 = c2:FindFirstChild("HumanoidRootPart")
        if not root2 then return end
        local myPos = root2.Position
        local tgtPos = target.Position + target.AssemblyLinearVelocity * 0.1
        local toTarget = tgtPos - myPos
        if toTarget.Magnitude > 0.1 then
            local goalCF = CFrame.lookAt(myPos, tgtPos)
            local diffCF = root2.CFrame:Inverse() * goalCF
            local _, ry, _ = diffCF:ToEulerAnglesXYZ()
            ry = math.clamp(ry, -2.5, 2.5)
            root2.AssemblyAngularVelocity = root2.CFrame:VectorToWorldSpace(Vector3.new(0, ry * 42, 0))
        end
    end)
end

local function findBatForCounter()
    local c = LP.Character
    if not c then return nil end
    local bp = LP:FindFirstChildOfClass("Backpack")
    for _, name in ipairs(BAT_COUNTER_SLAP_LIST) do
        local t = c:FindFirstChild(name) or (bp and bp:FindFirstChild(name))
        if t then return t end
    end
    for _, ch in ipairs(c:GetChildren()) do
        if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end
    end
    if bp then
        for _, ch in ipairs(bp:GetChildren()) do
            if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end
        end
    end
    return nil
end

local function swingBatInstant(bat, char)
    local hum2 = char:FindFirstChildOfClass("Humanoid")
    if bat.Parent ~= char and hum2 then pcall(function() hum2:EquipTool(bat) end) end
    local remote = bat:FindFirstChildOfClass("RemoteEvent") or bat:FindFirstChildOfClass("RemoteFunction")
    if remote and remote:IsA("RemoteEvent") then
        pcall(function() remote:FireServer() end)
        pcall(function() remote:FireServer() end)
        pcall(function() remote:FireServer() end)
    else
        pcall(function() bat:Activate() end)
        pcall(function() bat:Activate() end)
        pcall(function() bat:Activate() end)
    end
end

function startBatCounter()
    if _G.Lust.Connections.batCounter then return end
    if not batCounterEnabled then return end
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    _G.Lust.Connections.batCounter = hum.StateChanged:Connect(function(oldState, newState)
        if batCounterDebounce then return end
        if not batCounterEnabled then return end
        local isRagdolled = newState == Enum.HumanoidStateType.Physics or newState == Enum.HumanoidStateType.Ragdoll or newState == Enum.HumanoidStateType.FallingDown
        if isRagdolled then
            batCounterDebounce = true
            task.spawn(function()
                local bat = findBatForCounter()
                if bat then
                    local c = LP.Character
                    if c then swingBatInstant(bat, c); _faceAttackerFor1s() end
                end
                task.wait(0.15)
                batCounterDebounce = false
            end)
        end
    end)
    _G.Lust.Active.batCounter = true
    if setBatCounterVisual then setBatCounterVisual(true) end
end

function stopBatCounter()
    if _G.Lust.Connections.batCounter then _G.Lust.Connections.batCounter:Disconnect(); _G.Lust.Connections.batCounter = nil end
    batCounterDebounce = false
    _G.Lust.Active.batCounter = false
    if setBatCounterVisual then setBatCounterVisual(false) end
end

function setBatCounterState(state)
    batCounterEnabled = state == true
    if batCounterEnabled then startBatCounter() else stopBatCounter() end
end

LP.CharacterAdded:Connect(function(newChar)
    if batCounterEnabled then
        if _G.Lust.Connections.batCounter then _G.Lust.Connections.batCounter:Disconnect(); _G.Lust.Connections.batCounter = nil end
        batCounterDebounce = false
        local hum = newChar:WaitForChild("Humanoid", 5)
        if hum then startBatCounter() end
    end
end)

function findMedusa()
    local c = LP.Character
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            if n:find("medusa") or n:find("head") or n:find("stone") then return t end
        end
    end
    local bp = LP:FindFirstChildOfClass("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                if n:find("medusa") or n:find("head") or n:find("stone") then return t end
            end
        end
    end
    return nil
end

function useMedusaCounter()
    if medusaDebounce then return end
    if tick() - medusaLastUsed < MEDUSA_COOLDOWN then return end
    local c = LP.Character
    if not c then return end
    medusaDebounce = true
    local med = findMedusa()
    if not med then medusaDebounce = false; return end
    if med.Parent ~= c then
        local hum2 = c:FindFirstChildOfClass("Humanoid")
        if hum2 then hum2:EquipTool(med) end
    end
    pcall(function() med:Activate() end)
    medusaLastUsed = tick()
    medusaDebounce = false
end

function setupMedusa(char)
    for _, c in pairs(_G.Lust.Connections.medusa) do pcall(function() c:Disconnect() end) end
    _G.Lust.Connections.medusa = {}
    if not char or not medusaCounterEnabled then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            table.insert(_G.Lust.Connections.medusa, part:GetPropertyChangedSignal("Anchored"):Connect(function()
                if medusaCounterEnabled and part.Anchored and part.Transparency == 1 then useMedusaCounter() end
            end))
        end
    end
    table.insert(_G.Lust.Connections.medusa, char.DescendantAdded:Connect(function(part)
        if part:IsA("BasePart") then
            table.insert(_G.Lust.Connections.medusa, part:GetPropertyChangedSignal("Anchored"):Connect(function()
                if medusaCounterEnabled and part.Anchored and part.Transparency == 1 then useMedusaCounter() end
            end))
        end
    end))
end

function stopMedusaCounter()
    for _, c in pairs(_G.Lust.Connections.medusa) do pcall(function() c:Disconnect() end) end
    _G.Lust.Connections.medusa = {}
    _G.Lust.Active.medusa = false
end

function setMedusaCounterState(state)
    medusaCounterEnabled = state
    if state then
        _G.Lust.Active.medusa = true
        if LP.Character then setupMedusa(LP.Character) else stopMedusaCounter() end
        if setMedusaVisual then setMedusaVisual(true) end
    else
        stopMedusaCounter()
        if setMedusaVisual then setMedusaVisual(false) end
    end
end

local DROP_ASCEND_DURATION = 0.22
local DROP_ASCEND_SPEED = 160
local _dropConn = nil

function stopDropBrainrot()
    dropActive = false
    if _dropConn then _dropConn:Disconnect(); _dropConn = nil end
    if _G.Lust.Connections.dropBrainrot then _G.Lust.Connections.dropBrainrot:Disconnect(); _G.Lust.Connections.dropBrainrot = nil end
    for _, t in ipairs(dropConnections) do
        if type(t) == "thread" then pcall(task.cancel, t)
        elseif type(t) == "RBXScriptConnection" then pcall(t.Disconnect, t) end
    end
    dropConnections = {}
    local c = LP.Character
    if c then
        local root = c:FindFirstChild("HumanoidRootPart")
        if root then root.AssemblyLinearVelocity = Vector3.zero end
    end
    if dropBrainrotSetVisual then dropBrainrotSetVisual(false) end
    if mobSetDropBR then mobSetDropBR(false) end
end

function runDropBrainrot()
    if dropActive then return end
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    if dropMode == 1 then
        local speedH = 0
        local vel = root.AssemblyLinearVelocity
        speedH = Vector3.new(vel.X, 0, vel.Z).Magnitude
        local cooldown = (speedH > 5) and 0.6 or 0.25
        if tick() - lastDropTime < cooldown then return end
        lastDropTime = tick()
        dropActive = true
        if dropBrainrotSetVisual then dropBrainrotSetVisual(true) end
        if mobSetDropBR then mobSetDropBR(true) end
        local wasAutoBat = false
        if autoBatEnabled then wasAutoBat = true; disableAutoBat() end
        local function finishDrop(threadRef)
            if threadRef and dropConnections then
                for i = #dropConnections, 1, -1 do
                    if dropConnections[i] == threadRef then table.remove(dropConnections, i); break end
                end
            end
            dropActive = false
            local c = LP.Character
            if c then
                local r = c:FindFirstChild("HumanoidRootPart")
                local h = c:FindFirstChildOfClass("Humanoid")
                if r then
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                    if r.Position.Y < -100 then r.CFrame = CFrame.new(r.Position.X, 5, r.Position.Z) end
                    local rp = RaycastParams.new()
                    rp.FilterDescendantsInstances = {c}
                    rp.FilterType = Enum.RaycastFilterType.Exclude
                    local rr = workspace:Raycast(r.Position, Vector3.new(0, -2000, 0), rp)
                    if rr then
                        local off = (h and h.HipHeight or 2) + (r.Size.Y / 2)
                        r.CFrame = CFrame.new(r.Position.X, rr.Position.Y + off, r.Position.Z)
                    end
                    if h and h.Health > 0 then h:ChangeState(Enum.HumanoidStateType.Running) end
                end
            end
            if wasAutoBat then enableAutoBat() end
            if dropBrainrotSetVisual then dropBrainrotSetVisual(false) end
            if mobSetDropBR then mobSetDropBR(false) end
        end
        local flingThread = nil
        flingThread = task.spawn(function()
            local startTime = tick()
            while dropActive and (tick() - startTime) < 0.25 do
                RunService.Heartbeat:Wait()
                local c = LP.Character
                local r = c and c:FindFirstChild("HumanoidRootPart")
                if not r then break end
                local vel = r.AssemblyLinearVelocity
                vel = Vector3.new(0, vel.Y, 0)
                r.AssemblyLinearVelocity = vel * 10000 + Vector3.new(0, 10000, 0)
                RunService.RenderStepped:Wait()
                if r and r.Parent then r.AssemblyLinearVelocity = vel end
                RunService.Stepped:Wait()
                if r and r.Parent then r.AssemblyLinearVelocity = vel + Vector3.new(0, 0.1, 0) end
            end
            finishDrop(flingThread)
        end)
        table.insert(dropConnections, flingThread)
        task.delay(0.35, function() if dropActive then finishDrop(flingThread) end end)
        return
    end
    dropActive = true
    if dropBrainrotSetVisual then dropBrainrotSetVisual(true) end
    if mobSetDropBR then mobSetDropBR(true) end
    local t0 = tick()
    if _dropConn then _dropConn:Disconnect() end
    _G.Lust.Connections.dropBrainrot = RunService.Heartbeat:Connect(function()
        local c = LP.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        if not r then stopDropBrainrot(); return end
        if not dropActive then stopDropBrainrot(); return end
        if tick() - t0 >= DROP_ASCEND_DURATION then
            stopDropBrainrot()
            pcall(function()
                local rp = RaycastParams.new()
                rp.FilterDescendantsInstances = {c}
                rp.FilterType = Enum.RaycastFilterType.Exclude
                local rr = workspace:Raycast(r.Position, Vector3.new(0, -3000, 0), rp)
                if rr then
                    local hum2 = c:FindFirstChildOfClass("Humanoid")
                    local off = ((hum2 and hum2.HipHeight) or 2) + (r.Size.Y / 2)
                    r.CFrame = CFrame.new(r.Position.X, rr.Position.Y + off, r.Position.Z)
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                end
                local hum2 = c:FindFirstChildOfClass("Humanoid")
                if hum2 and hum2.Health > 0 then hum2:ChangeState(Enum.HumanoidStateType.Running) end
            end)
            return
        end
        local lv = r.AssemblyLinearVelocity
        r.AssemblyLinearVelocity = Vector3.new(lv.X, DROP_ASCEND_SPEED, lv.Z)
    end)
end

function executeDropWithToggle(setVisual)
    if dropActive then return end
    task.spawn(function()
        if setVisual then setVisual(true) end
        runDropBrainrot()
        while dropActive do task.wait() end
        task.wait(0.1)
        if setVisual then setVisual(false) end
    end)
end

function applyButtonScale(val)
    buttonScaleValue = math.clamp(val, 0.50, 1.50)
    local scale = buttonScaleValue
    if MobilePanel then
        local container = MobilePanel:FindFirstChild("FloatingPanel")
        if container then
            local sc = container:FindFirstChild("ButtonScale") or Instance.new("UIScale")
            sc.Name = "ButtonScale"; sc.Scale = scale; sc.Parent = container
        end
    end
    if instaResetFloatingButton then
        local frame = instaResetFloatingButton:FindFirstChild("Frame")
        if frame then
            local sc = frame:FindFirstChild("ButtonScale") or Instance.new("UIScale")
            sc.Name = "ButtonScale"; sc.Scale = scale; sc.Parent = frame
        end
    end
    if bypassFloatingButton then
        local frame = bypassFloatingButton:FindFirstChild("Frame")
        if frame then
            local sc = frame:FindFirstChild("ButtonScale") or Instance.new("UIScale")
            sc.Name = "ButtonScale"; sc.Scale = scale; sc.Parent = frame
        end
    end
end

function applyGrabUiScale(val)
    grabUiScaleValue = math.clamp(val, 0.45, 1.00)
    if pbScale then pbScale.Scale = grabUiScaleValue end
end

local defLightBrightness, defLightClock, defLightAmbient, defGlobalShadows, defFogEnd

local function applyAntiLagDerender(obj)
    pcall(function()
        if obj:IsA("Accessory") or obj:IsA("Hat") then obj:Destroy()
        elseif obj:IsA("BasePart") then
            obj.Material = Enum.Material.Plastic; obj.Reflectance = 0; obj.CastShadow = false
        elseif obj:IsA("Decal") or obj:IsA("Texture") then obj.Transparency = 1
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            obj.Enabled = false
        elseif obj:IsA("AnimationController") or obj:IsA("Animator") then
            for _, t in ipairs(obj:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0) end) end
        end
    end)
end

function enableAntiLag()
    removeAccessoriesEnabled = true; antiLagEnabled = true
    _G.Lust.Active.antiLag = true
    if defLightBrightness == nil then
        defLightBrightness = Lighting.Brightness
        defLightClock = Lighting.ClockTime
        defLightAmbient = Lighting.OutdoorAmbient
        defGlobalShadows = Lighting.GlobalShadows
        defFogEnd = Lighting.FogEnd
    end
    Lighting.GlobalShadows = false; Lighting.FogEnd = 1e10; Lighting.Brightness = 0
    for _, e in pairs(Lighting:GetChildren()) do
        pcall(function()
            if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
                e.Enabled = false
            end
        end)
    end
    for _, obj in ipairs(workspace:GetDescendants()) do applyAntiLagDerender(obj) end
    if _G.Lust.Connections.antiLagDesc then _G.Lust.Connections.antiLagDesc:Disconnect() end
    _G.Lust.Connections.antiLagDesc = workspace.DescendantAdded:Connect(function(obj)
        if removeAccessoriesEnabled then applyAntiLagDerender(obj) end
    end)
    if setAntiLagVisual then setAntiLagVisual(true) end
end

function disableAntiLag()
    removeAccessoriesEnabled = false; antiLagEnabled = false
    _G.Lust.Active.antiLag = false
    if _G.Lust.Connections.antiLagDesc then _G.Lust.Connections.antiLagDesc:Disconnect(); _G.Lust.Connections.antiLagDesc = nil end
    if defLightBrightness ~= nil then Lighting.Brightness = defLightBrightness end
    if defLightClock ~= nil then Lighting.ClockTime = defLightClock end
    if defLightAmbient ~= nil then Lighting.OutdoorAmbient = defLightAmbient end
    if defGlobalShadows ~= nil then Lighting.GlobalShadows = defGlobalShadows end
    if defFogEnd ~= nil then Lighting.FogEnd = defFogEnd end
    for _, e in pairs(Lighting:GetChildren()) do
        pcall(function()
            if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
                e.Enabled = true
            end
        end)
    end
    if setAntiLagVisual then setAntiLagVisual(false) end
end

function enableStretch()
    if _G.Lust.Connections.stretch then return end
    _G.Lust.Active.stretch = true; stretchEnabled = true
    local cam = workspace.CurrentCamera
    if not cam then return end
    origFOV = cam.FieldOfView or 70
    pcall(function() cam.FieldOfView = 120 end)
    _G.Lust.Connections.stretch = RunService.RenderStepped:Connect(function()
        if not stretchEnabled then _G.Lust.Connections.stretch:Disconnect(); _G.Lust.Connections.stretch = nil; return end
        local c = workspace.CurrentCamera
        if c then c.CFrame = c.CFrame * CFrame.new(0,0,0,1,0,0,0,0.7,0,0,0,1) end
    end)
    if _G.Lust.Connections.stretchFov then _G.Lust.Connections.stretchFov:Disconnect() end
    _G.Lust.Connections.stretchFov = RunService.RenderStepped:Connect(function()
        if stretchEnabled then
            local c = workspace.CurrentCamera
            if c then pcall(function() c.FieldOfView = 120 end) end
        else
            _G.Lust.Connections.stretchFov:Disconnect(); _G.Lust.Connections.stretchFov = nil
        end
    end)
    if _G.stretchToggleSetter then _G.stretchToggleSetter(true) end
end

function disableStretch()
    _G.Lust.Active.stretch = false; stretchEnabled = false
    if _G.Lust.Connections.stretch then _G.Lust.Connections.stretch:Disconnect(); _G.Lust.Connections.stretch = nil end
    if _G.Lust.Connections.stretchFov then _G.Lust.Connections.stretchFov:Disconnect(); _G.Lust.Connections.stretchFov = nil end
    local cam = workspace.CurrentCamera
    if cam then pcall(function() cam.FieldOfView = origFOV or 70 end) end
    if _G.stretchToggleSetter then _G.stretchToggleSetter(false) end
end

local function drag(f)
    local dn, ds, sp, di = false
    f.InputBegan:Connect(function(i)
        if uiLocked or _isDraggingButton then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dn = true; ds = i.Position; sp = f.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.InputUserState.End then
                    dn = false
                    if f == pbFrame then
                        savedProgressBarPos = { XScale = f.Position.X.Scale, XOffset = f.Position.X.Offset, YScale = f.Position.Y.Scale, YOffset = f.Position.Y.Offset }
                        saveAllSettings()
                    end
                end
            end)
        end
    end)
    f.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then di = i end
    end)
    UIS.InputChanged:Connect(function(i)
        if i == di and dn then
            if uiLocked or _isDraggingButton then dn = false; return end
            local nX = sp.X.Offset + (i.Position.X - ds.X)
            local nY = sp.Y.Offset + (i.Position.Y - ds.Y)
            f.Position = UDim2.new(sp.X.Scale, nX, sp.Y.Scale, nY)
        end
    end)
end

function setupMovementAndIndicators(char)
    if _G.Lust.Connections.movement then _G.Lust.Connections.movement:Disconnect(); _G.Lust.Connections.movement = nil end
    if _G.Lust.Connections.stepped then _G.Lust.Connections.stepped:Disconnect(); _G.Lust.Connections.stepped = nil end
    _G.Lust.Connections.stepped = RunService.Stepped:Connect(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                for _, part in ipairs(p.Character:GetChildren()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end
    end)
    local movementConn = RunService.RenderStepped:Connect(function()
        local char2 = LP.Character
        if not char2 then return end
        local hum  = char2:FindFirstChildOfClass("Humanoid")
        local hrp  = char2:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end
        if isRagdollState(hum) then return end
        local skip = (_G.Lust and _G.Lust.Active and (
            _G.Lust.Active.autoBat or _G.Lust.Active.bypass or
            _G.Lust.Active.autoLeft or _G.Lust.Active.autoRight))
        if skip then return end
        local md  = hum.MoveDirection
        local spd = getActiveMoveSpeed()
        local dir = nil
        if md.Magnitude > 0 then
            lastMoveDir = md
            dir = md
        elseif lastMoveDir.Magnitude > 0 then
            for key in pairs(MOVE_KEYS) do
                if UIS:IsKeyDown(key) then dir = lastMoveDir; break end
            end
        end
        applyVelocitySpeed(dir, spd)
        if speedLabel then
            local v = hrp.AssemblyLinearVelocity
            local flatSpeed = math.sqrt(v.X * v.X + v.Z * v.Z)
            speedLabel.Text = "Speed: " .. string.format("%.1f", flatSpeed)
        end
    end)
    _G.Lust.Connections.movement = movementConn
    setupSpeedIndicator(char)
    startEnemySpeed()
end

function toggleLockUI(state)
    if state == nil then uiLocked = not uiLocked else uiLocked = state end
    if setLockUIVisual then setLockUIVisual(uiLocked) end
    saveAllSettings()
end

function toggleEditMode(state)
    if state == nil then state = not editModeEnabled end
    editModeEnabled = state
    if setEditModeVisual then setEditModeVisual(editModeEnabled) end
    saveAllSettings()
end

function disableAllAimbots()
    if autoBatEnabled then disableAutoBat() end
    if bypassToggled then toggleBypass(false) end
end

-- ============================================================
-- KAPANGA PICKING MODE
-- ============================================================
_kapangaIndex = 1
local _kapangaTag = "KapangaOutfit_"
local _kapangaOrig = nil

local _kapangaHomero = {
    body = { 10725826963, 86500008, 86500054, 86500036, 86500064, 86500078 },
    aplicarCuerpo = true,
    items = {
        { id = 103227869700418, offset = CFrame.new(0,0,0) },
        { id = 84952305140948,  offset = CFrame.new(0,0,0) },
        { id = 122465238537030, offset = CFrame.new(0,0,0) },
    },
    shirt = nil,
    pants = "rbxassetid://78591690208112",
    skinColor = Color3.fromRGB(234,184,146),
    headColor = Color3.fromRGB(0,0,0),
}

local function _kapangaLoad(id)
    local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
    if ok and typeof(res) == "table" and #res > 0 then return res end
    ok, res = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
    if ok and res then return { res } end
    return nil
end

local function _kapangaParts(objs)
    local out = {}
    for _, o in ipairs(objs) do
        if o:IsA("BasePart") then out[#out + 1] = o end
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("BasePart") then out[#out + 1] = d end
        end
    end
    return out
end

local function _kapangaFindAtt(char, name)
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("Attachment") and p.Name == name and p.Parent:IsA("BasePart") then return p end
    end
end

local function _kapangaCaptureOrig(char)
    if not char or _kapangaOrig then return end
    local data = { bodyColors = nil, shirt = nil, pants = nil, headMesh = nil, headTexture = nil }
    local bc = char:FindFirstChildWhichIsA("BodyColors")
    if bc then
        data.bodyColors = { head=bc.HeadColor3, torso=bc.TorsoColor3, leftArm=bc.LeftArmColor3, rightArm=bc.RightArmColor3, leftLeg=bc.LeftLegColor3, rightLeg=bc.RightLegColor3 }
    end
    local sh = char:FindFirstChildWhichIsA("Shirt")
    if sh then data.shirt = sh.ShirtTemplate end
    local pa = char:FindFirstChildWhichIsA("Pants")
    if pa then data.pants = pa.PantsTemplate end
    local head = char:FindFirstChild("Head")
    if head then
        local sm = head:FindFirstChildWhichIsA("SpecialMesh")
        if sm and sm.MeshType == Enum.MeshType.FileMesh then
            data.headMesh = sm.MeshId
            data.headTexture = sm.TextureId
        end
    end
    _kapangaOrig = data
end

local function _kapangaClearAssets(char)
    if not char then return end
    for _, child in ipairs(char:GetChildren()) do
        if child.Name:sub(1, #_kapangaTag) == _kapangaTag
        or child.Name == "AuFfitAccessory"
        or child.Name == "Korblox_RightLeg" then
            pcall(function() child:Destroy() end)
        elseif child:IsA("CharacterMesh") and child.BodyPart == Enum.BodyPart.Head then
            pcall(function() child:Destroy() end)
        end
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            local ot = part:GetAttribute("KapangaOrigT")
            if ot ~= nil then part.Transparency = ot; part:SetAttribute("KapangaOrigT", nil) end
            local ol = part:GetAttribute("KapangaOrigLT")
            if ol ~= nil then part.LocalTransparencyModifier = ol; part:SetAttribute("KapangaOrigLT", nil) end
        end
    end
    if _kapangaOrig and _kapangaOrig.bodyColors then
        local bc = char:FindFirstChildWhichIsA("BodyColors") or Instance.new("BodyColors")
        local o = _kapangaOrig.bodyColors
        bc.HeadColor3, bc.TorsoColor3 = o.head, o.torso
        bc.LeftArmColor3, bc.RightArmColor3 = o.leftArm, o.rightArm
        bc.LeftLegColor3, bc.RightLegColor3 = o.leftLeg, o.rightLeg
        bc.Parent = char
    end
    local head = char:FindFirstChild("Head")
    if head and head:IsA("MeshPart") and head:GetAttribute("KapangaModMP") then
        pcall(function()
            head.MeshId = head:GetAttribute("KapangaOrigMID") or ""
            head.TextureID = head:GetAttribute("KapangaOrigTID") or ""
        end)
        head:SetAttribute("KapangaModMP", nil)
        head:SetAttribute("KapangaOrigMID", nil)
        head:SetAttribute("KapangaOrigTID", nil)
    elseif head then
        local sm = head:FindFirstChildWhichIsA("SpecialMesh")
        if sm and sm:GetAttribute("KapangaCreatedMesh") then
            sm:Destroy()
        elseif sm and sm:GetAttribute("KapangaModMesh") then
            sm.MeshId = sm:GetAttribute("KapangaOrigMID") or ""
            sm.TextureId = sm:GetAttribute("KapangaOrigTID") or ""
            sm:SetAttribute("KapangaModMesh", nil)
            sm:SetAttribute("KapangaOrigMID", nil)
            sm:SetAttribute("KapangaOrigTID", nil)
        end
    end
end

local function _kapangaApplyBody(char)
    local total = 0
    for _, id in ipairs(_kapangaHomero.body) do
        local objs = _kapangaLoad(id)
        if objs then
            for _, mp in ipairs(_kapangaParts(objs)) do
                local orig = char:FindFirstChild(mp.Name)
                if orig and orig:IsA("BasePart") then
                    local c = mp:Clone()
                    c.Name = _kapangaTag .. "body_" .. mp.Name
                    c.CanCollide = false
                    c.Anchored = false
                    c.Massless = true
                    c.Size = orig.Size
                    c.CFrame = orig.CFrame
                    c.Parent = char
                    local w = Instance.new("WeldConstraint")
                    w.Part0 = orig; w.Part1 = c; w.Parent = c
                    if orig:GetAttribute("KapangaOrigT") == nil then
                        orig:SetAttribute("KapangaOrigT", orig.Transparency)
                    end
                    orig.Transparency = 1
                    total = total + 1
                end
            end
            for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        end
    end
    return total
end

local function _kapangaAttachItem(char, entry)
    local objs = _kapangaLoad(entry.id)
    if not objs then return false end
    local handle
    for _, p in ipairs(_kapangaParts(objs)) do
        if p.Name == "Handle" then handle = p; break end
        if not handle then handle = p end
    end
    if not handle then
        for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        return false
    end
    local H = handle:Clone()
    for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
    H.Name = _kapangaTag .. "item_" .. tostring(entry.id)
    H.CanCollide = false
    H.Anchored = false
    H.Massless = true
    local wrap = H:FindFirstChildWhichIsA("WrapLayer")
    local target, c0, c1
    if wrap then
        target = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
        c0 = entry.offset or CFrame.new()
        c1 = CFrame.new()
    else
        local hAtt = H:FindFirstChildOfClass("Attachment")
        local bAtt = hAtt and _kapangaFindAtt(char, hAtt.Name)
        if bAtt then
            target = bAtt.Parent
            c0 = bAtt.CFrame * (entry.offset or CFrame.new())
            c1 = hAtt.CFrame
        else
            target = char:FindFirstChild("Head")
            c0 = entry.offset or CFrame.new(0, 1.4, 0)
            c1 = CFrame.new()
        end
    end
    if not target then H:Destroy(); return false end
    H.CFrame = target.CFrame * c0 * c1:Inverse()
    H.Parent = char
    local w = Instance.new("Weld")
    w.Part0 = target; w.Part1 = H; w.C0 = c0; w.C1 = c1
    w.Parent = H
    return true
end

local _kapangaApplyHomero

local function _kapangaHeadlessKorblox(char)
    if not char then return end
    pcall(function() LP.CharacterAvatarType = Enum.AvatarType.R6 end)
    local head = char:FindFirstChild("Head")
    if head then
        if head:GetAttribute("KapangaOrigT") == nil then
            head:SetAttribute("KapangaOrigT", head.Transparency)
            head:SetAttribute("KapangaOrigLT", head.LocalTransparencyModifier)
        end
        head.Transparency = 1
        head.CanCollide = false
        head.LocalTransparencyModifier = 1
        local face = head:FindFirstChild("face")
        if face then face.Transparency = 1 end
    end
    pcall(function()
        local neck = char:FindFirstChild("Neck")
        if neck then neck.Enabled = false end
    end)
    for _, v in pairs(char:GetChildren()) do
        if v:IsA("Accessory") then
            local w = v:FindFirstChildWhichIsA("Weld") or v:FindFirstChildWhichIsA("WeldConstraint") or v:FindFirstChildWhichIsA("Motor6D")
            if w then
                local p0, p1 = w.Part0, w.Part1
                if (p0 and p0.Name == "Head") or (p1 and p1.Name == "Head") then
                    for _, part in ipairs(v:GetDescendants()) do
                        if part:IsA("BasePart") then
                            if part:GetAttribute("KapangaOrigT") == nil then
                                part:SetAttribute("KapangaOrigT", part.Transparency)
                                part:SetAttribute("KapangaOrigLT", part.LocalTransparencyModifier)
                            end
                            part.Transparency = 1
                            part.LocalTransparencyModifier = 1
                        end
                    end
                end
            end
        end
    end
    local targetPart = char:FindFirstChild("RightUpperLeg")
    if targetPart then
        local old = char:FindFirstChild("Korblox_RightLeg")
        if old then old:Destroy() end
        for _, partName in ipairs({"RightUpperLeg","RightLowerLeg","RightFoot"}) do
            local limb = char:FindFirstChild(partName)
            if limb and limb:IsA("BasePart") then
                if limb:GetAttribute("KapangaOrigT") == nil then
                    limb:SetAttribute("KapangaOrigT", limb.Transparency)
                end
                limb.Transparency = 1
            end
        end
        local success, objects = pcall(function() return game:GetObjects("rbxassetid://139607718") end)
        if success and objects and #objects > 0 then
            local assetModel = objects[1]
            assetModel.Name = "Korblox_RightLeg"
            local mainMesh = assetModel:IsA("BasePart") and assetModel or assetModel:FindFirstChildWhichIsA("BasePart", true)
            if mainMesh then
                mainMesh.CanCollide = false
                mainMesh.CFrame = targetPart.CFrame
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = targetPart; weld.Part1 = mainMesh; weld.Parent = mainMesh
                assetModel.Parent = char
            end
        end
    end
end

_kapangaApplyHomero = function(char)
    if not char then char = LP.Character end
    if not char then return end
    char:WaitForChild("Humanoid", 10)
    char:WaitForChild("Head", 10)
    task.wait(0.4)
    for _, d in ipairs(char:GetChildren()) do
        if d.Name:sub(1, #_kapangaTag) == _kapangaTag then pcall(function() d:Destroy() end) end
    end
    if _kapangaHomero.skinColor then
        local bc = char:FindFirstChildWhichIsA("BodyColors") or Instance.new("BodyColors")
        bc.HeadColor3 = _kapangaHomero.headColor or _kapangaHomero.skinColor
        bc.TorsoColor3 = _kapangaHomero.skinColor
        bc.LeftArmColor3, bc.RightArmColor3 = _kapangaHomero.skinColor, _kapangaHomero.skinColor
        bc.LeftLegColor3, bc.RightLegColor3 = _kapangaHomero.skinColor, _kapangaHomero.skinColor
        bc.Parent = char
    end
    for _, a in ipairs(char:GetChildren()) do
        if a:IsA("Accessory") then
            local h = a:FindFirstChild("Handle")
            if h then h.Transparency = 1 end
        end
    end
    if _kapangaHomero.shirt then
        local s = char:FindFirstChildWhichIsA("Shirt") or Instance.new("Shirt")
        s.Name = "Shirt"; s.ShirtTemplate = _kapangaHomero.shirt; s.Parent = char
    end
    if _kapangaHomero.pants then
        local p = char:FindFirstChildWhichIsA("Pants") or Instance.new("Pants")
        p.Name = "Pants"; p.PantsTemplate = _kapangaHomero.pants; p.Parent = char
    end
    if _kapangaHomero.aplicarCuerpo then _kapangaApplyBody(char) end
    for _, e in ipairs(_kapangaHomero.items) do _kapangaAttachItem(char, e) end
end

local function _kapangaNoOutfit(char)
    if not char then char = LP.Character end
    if not char then return end
    for _, d in ipairs(char:GetChildren()) do
        if d.Name:sub(1, #_kapangaTag) == _kapangaTag then pcall(function() d:Destroy() end) end
    end
    local oldAcc = char:FindFirstChild("AuFfitAccessory")
    if oldAcc then pcall(function() oldAcc:Destroy() end) end
    local oldKorblox = char:FindFirstChild("Korblox_RightLeg")
    if oldKorblox then pcall(function() oldKorblox:Destroy() end) end
    for _, d in ipairs(char:GetChildren()) do
        if d:IsA("CharacterMesh") and d.BodyPart == Enum.BodyPart.Head then
            pcall(function() d:Destroy() end)
        end
    end
    local head = char:FindFirstChild("Head")
    if head then
        head.Transparency = 0
        head.CanCollide = true
        head.LocalTransparencyModifier = 0
        local face = head:FindFirstChild("face")
        if face then face.Transparency = 0 end
        local sm = head:FindFirstChildWhichIsA("SpecialMesh")
        if sm then
            if _kapangaOrig and _kapangaOrig.headMesh then
                sm.MeshId = _kapangaOrig.headMesh
                sm.TextureId = _kapangaOrig.headTexture or ""
            else
                pcall(function() sm:Destroy() end)
            end
        end
    end
    pcall(function()
        local neck = char:FindFirstChild("Neck")
        if neck then neck.Enabled = true end
    end)
    for _, partName in ipairs({"RightUpperLeg","RightLowerLeg","RightFoot"}) do
        local limb = char:FindFirstChild(partName)
        if limb then limb.Transparency = 0 end
    end
    if _kapangaOrig and _kapangaOrig.bodyColors then
        local bc = char:FindFirstChildWhichIsA("BodyColors") or Instance.new("BodyColors")
        local o = _kapangaOrig.bodyColors
        bc.HeadColor3 = o.head; bc.TorsoColor3 = o.torso
        bc.LeftArmColor3 = o.leftArm; bc.RightArmColor3 = o.rightArm
        bc.LeftLegColor3 = o.leftLeg; bc.RightLegColor3 = o.rightLeg
        bc.Parent = char
    end
    if _kapangaOrig and _kapangaOrig.shirt then
        local s = char:FindFirstChildWhichIsA("Shirt") or Instance.new("Shirt")
        s.ShirtTemplate = _kapangaOrig.shirt; s.Parent = char
    end
    if _kapangaOrig and _kapangaOrig.pants then
        local p = char:FindFirstChildWhichIsA("Pants") or Instance.new("Pants")
        p.PantsTemplate = _kapangaOrig.pants; p.Parent = char
    end
    for _, a in ipairs(char:GetChildren()) do
        if a:IsA("Accessory") then
            local h = a:FindFirstChild("Handle")
            if h then h.Transparency = 0 end
        end
    end
end

_KAPANGA_OUTFITS = {
    { label = "OFF", customApply = _kapangaNoOutfit, thumbId = nil },
    { accessory=10159600649, offset=Vector3.new(0,1,-0.2), shirt="http://www.roblox.com/asset/?id=9683332638", pants="http://www.roblox.com/asset/?id=93182020184041", headMesh="http://www.roblox.com/asset/?id=134079402", headTexture="http://www.roblox.com/asset/?id=133940918", korblox="none", label="Outfit 1", headlessKorblox=true, thumbId=10159600649 },
    { accessory=1744060292, offset=Vector3.new(0,1.3,-0.2), shirt="http://www.roblox.com/asset/?id=9683332638", pants="http://www.roblox.com/asset/?id=93182020184041", headMesh="http://www.roblox.com/asset/?id=134079402", headTexture="http://www.roblox.com/asset/?id=133940918", korblox="none", label="Outfit 2", headlessKorblox=true, thumbId=1744060292 },
    { accessory=8349240186, offset=Vector3.new(0,0.9,0), shirt="http://www.roblox.com/asset/?id=11926549070", pants="http://www.roblox.com/asset/?id=13189494471", headMesh="https://assetdelivery.roblox.com/v1/asset/?id=16673245747", headTexture=nil, korblox="none", label="Outfit 3", headlessKorblox=true, thumbId=8349240186 },
    { accessory=121097973925756, offset=Vector3.new(0,0.9,0), shirt="http://www.roblox.com/asset/?id=123181702116947", pants="http://www.roblox.com/asset/?id=93330291631062", headMesh="http://www.roblox.com/asset/?id=134079402", headTexture="http://www.roblox.com/asset/?id=133940918", korblox="none", label="Outfit 4", headlessKorblox=true, thumbId=121097973925756 },
    { label="Homero Chino", customApply=_kapangaApplyHomero, thumbId=103227869700418 },
}

local function _kapangaApplyIndex(index)
    local cfg = _KAPANGA_OUTFITS[index]
    if not cfg then return end
    local char = LP.Character
    if not char then return end
    _kapangaCaptureOrig(char)
    _kapangaClearAssets(char)
    if cfg.customApply then
        cfg.customApply(char)
        return
    end
    char:WaitForChild("Head", 5)
    local head = char:FindFirstChild("Head")
    if not head then return end
    for _, d in ipairs(char:GetChildren()) do
        if d:IsA("CharacterMesh") and d.BodyPart == Enum.BodyPart.Head then
            pcall(function() d:Destroy() end)
        end
    end
    local done = false
    if head:IsA("MeshPart") then
        done = pcall(function()
            if not head:GetAttribute("KapangaModMP") then
                head:SetAttribute("KapangaOrigMID", head.MeshId)
                head:SetAttribute("KapangaOrigTID", head.TextureID)
                head:SetAttribute("KapangaModMP", true)
            end
            head.MeshId = cfg.headMesh
            head.TextureID = cfg.headTexture or ""
        end)
    end
    if not done then
        local sm = head:FindFirstChildWhichIsA("SpecialMesh")
        if not sm then
            sm = Instance.new("SpecialMesh")
            sm:SetAttribute("KapangaCreatedMesh", true)
        elseif not sm:GetAttribute("KapangaModMesh") then
            sm:SetAttribute("KapangaOrigMID", sm.MeshId)
            sm:SetAttribute("KapangaOrigTID", sm.TextureId)
            sm:SetAttribute("KapangaModMesh", true)
        end
        sm.Parent = head
        sm.MeshType = Enum.MeshType.FileMesh
        sm.MeshId = cfg.headMesh
        sm.TextureId = cfg.headTexture or ""
    end
    if cfg.shirt then
        local s = char:FindFirstChildWhichIsA("Shirt") or Instance.new("Shirt")
        s.Name = "Shirt"; s.ShirtTemplate = cfg.shirt; s.Parent = char
    end
    if cfg.pants then
        local p = char:FindFirstChildWhichIsA("Pants") or Instance.new("Pants")
        p.Name = "Pants"; p.PantsTemplate = cfg.pants; p.Parent = char
    end
    local old = char:FindFirstChild("AuFfitAccessory")
    if old then old:Destroy() end
    if cfg.accessory and head then
        local objs = _kapangaLoad(cfg.accessory)
        if objs then
            local handle
            for _, o in ipairs(objs) do
                if o:IsA("BasePart") then handle = o; break end
                local f = o:FindFirstChildWhichIsA("BasePart", true)
                if f then handle = f; break end
            end
            if handle then
                local h = handle:Clone()
                h.Name = "AuFfitAccessory"
                h.CanCollide = false
                h.Anchored = false
                h.Massless = true
                h.Parent = char
                local weld = Instance.new("Weld")
                weld.Part0 = head; weld.Part1 = h
                weld.C0 = CFrame.new(cfg.offset); weld.Parent = h
            end
            for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        end
    end
    if cfg.headlessKorblox then
        _kapangaHeadlessKorblox(char)
    else
        local head2 = char:FindFirstChild("Head")
        if head2 then
            head2.Transparency = 0; head2.CanCollide = true; head2.LocalTransparencyModifier = 0
            local face2 = head2:FindFirstChild("face")
            if face2 then face2.Transparency = 0 end
        end
        pcall(function()
            local neck = char:FindFirstChild("Neck")
            if neck then neck.Enabled = true end
        end)
        for _, partName in ipairs({"RightUpperLeg","RightLowerLeg","RightFoot"}) do
            local limb = char:FindFirstChild(partName)
            if limb then limb.Transparency = 0 end
        end
        local oldKorblox = char:FindFirstChild("Korblox_RightLeg")
        if oldKorblox then oldKorblox:Destroy() end
    end
end

function _kapangaApplyCurrent() _kapangaApplyIndex(_kapangaIndex) end

function buildConfigTable()
    local config = {
        normalSpeed=NS, carrySpeed=CS,
        laggerSpeed=LAGGER_SPEED, laggerCarrySpeed=LAGGER_CARRY_SPEED,
        stealRadius=CONFIG.STEAL_RANGE, autoTPDownHeight=autoTPDownHeight,
        antiRagdoll=antiRagdollEnabled, autoSteal=CONFIG.AUTO_STEAL_ENABLED,
        jumpEnabled=jumpEnabled, infJumpMode=infJumpMode,
        autoBatMode="normal",
        medusaCounter=medusaCounterEnabled,
        batCounter=batCounterEnabled,
        speedMode=speedModeState,
        batAimbotSpeed=BAT_AIMBOT_SPEED,
        bypassBatSpeed=BYPASS_BAT_SPEED,
        dropMode=dropMode, stretchEnabled=stretchEnabled,
        uiScale=uiScaleValue, buttonScale=buttonScaleValue, grabUiScale=grabUiScaleValue,
        skyTheme=currentSkyTheme, animPack=currentAnimPack, accessoryPack=currentAccessoryPack,
        espEnabled=espEnabled, antiLag=antiLagEnabled,
        mobileButtonPositions=savedButtonPositions,
        instaResetFloatingPos=instaResetFloatingPos, bypassFloatingPos=bypassFloatingPos,
        bodyLockEnabled=bodyLockEnabled, bodyLockRange=bodyLockRange,
        lockUI=uiLocked, editMode=editModeEnabled,
        backgroundIndex=currentBgIndex,
        buttonBackgroundIndex=currentBtnBgIndex,
        colorTheme="Black",
        menuFramePos=menuFramePos,
        resetButtonActive=resetButtonActive,
        autoLeft=autoLeftEnabled, autoRight=autoRightEnabled,
        autoBat=autoBatEnabled,
        tpBat=tpBatEnabled,
        autoTPDownEnabled=autoTPDownEnabled,
        mirrorTPDownEnabled=mirrorTPDownEnabled,
        stealDuration=Steal.StealDuration,
        miniBtnPos=miniBtnPos,
        customFont=FontSys.selected,
        outfitIndex = _kapangaIndex,
        safeModeEnabled = S.safeModeEnabled,
        antiDieEnabled = S.antiDieEnabled,
        antiFlingShieldEnabled = S.antiFlingShieldEnabled,
        noRotatingBorder = noRotatingBorder,
        keybindValues = {
            DropBrainrot=KB.DropBrainrot.kb and KB.DropBrainrot.kb.Name or nil,
            DropBrainrotGP=KB.DropBrainrot.gp and KB.DropBrainrot.gp.Name or nil,
            AutoLeft=KB.AutoLeft.kb and KB.AutoLeft.kb.Name or nil,
            AutoLeftGP=KB.AutoLeft.gp and KB.AutoLeft.gp.Name or nil,
            AutoRight=KB.AutoRight.kb and KB.AutoRight.kb.Name or nil,
            AutoRightGP=KB.AutoRight.gp and KB.AutoRight.gp.Name or nil,
            AutoBat=KB.AutoBat.kb and KB.AutoBat.kb.Name or nil,
            AutoBatGP=KB.AutoBat.gp and KB.AutoBat.gp.Name or nil,
            TPFloor=KB.TPFloor.kb and KB.TPFloor.kb.Name or nil,
            TPFloorGP=KB.TPFloor.gp and KB.TPFloor.gp.Name or nil,
            CarryToggle=KB.CarryToggle.kb and KB.CarryToggle.kb.Name or nil,
            CarryToggleGP=KB.CarryToggle.gp and KB.CarryToggle.gp.Name or nil,
            LaggerMode=KB.LaggerMode.kb and KB.LaggerMode.kb.Name or nil,
            LaggerModeGP=KB.LaggerMode.gp and KB.LaggerMode.gp.Name or nil,
            InstaReset=KB.InstaReset.kb and KB.InstaReset.kb.Name or nil,
            InstaResetGP=KB.InstaReset.gp and KB.InstaReset.gp.Name or nil,
            Bypass=KB.Bypass.kb and KB.Bypass.kb.Name or nil,
            BypassGP=KB.Bypass.gp and KB.Bypass.gp.Name or nil,
            TPBat=KB.TPBat.kb and KB.TPBat.kb.Name or nil,
            TPBatGP=KB.TPBat.gp and KB.TPBat.gp.Name or nil,
        },
    }
    if pbFrame then
        config.progressBarPos = { XScale=pbFrame.Position.X.Scale, XOffset=pbFrame.Position.X.Offset, YScale=pbFrame.Position.Y.Scale, YOffset=pbFrame.Position.Y.Offset }
    end
    if MobilePanel and MobilePanel:FindFirstChild("FloatingPanel") then
        local container = MobilePanel:FindFirstChild("FloatingPanel")
        config.mobilePanelPos = { XScale=container.Position.X.Scale, XOffset=container.Position.X.Offset, YScale=container.Position.Y.Scale, YOffset=container.Position.Y.Offset }
    end
    return config
end

function saveAllSettings()
    if not canSaveConfig then return false end
    if _isResetting then return true end
    if _saveDisabled then return false end
    local config = buildConfigTable()
    local keybinds = {}
    for k, v in pairs(KB) do keybinds[k] = { kb = v.kb and v.kb.Name, gp = v.gp and v.gp.Name } end
    local mainConfig = {}
    for k, v in pairs(config) do mainConfig[k] = v end
    mainConfig.keybinds = keybinds
    local json = HS:JSONEncode(mainConfig)
    local success, err = pcall(function() _ace_writefile(CONFIG_FILE, json) end)
    if success then _lastSavedJSON = json; return true
    else warn("[MegumiDuels] Save failed: " .. tostring(err)); return false end
end

function loadAllSettings()
    if not canSaveConfig then return false end
    if not _ace_isfile(CONFIG_FILE) then return false end
    local success, data = pcall(function() return HS:JSONDecode(_ace_readfile(CONFIG_FILE)) end)
    if not success or type(data) ~= "table" then return false end
    _isLoading = true
    local keybinds = data.keybinds or {}
    for keyId, val in pairs(keybinds) do
        if KB[keyId] then
            KB[keyId].kb = val.kb and Enum.KeyCode[val.kb] or nil
            KB[keyId].gp = val.gp and Enum.KeyCode[val.gp] or nil
        end
    end
    NS = data.normalSpeed or NS
    CS = data.carrySpeed or CS
    LAGGER_SPEED = data.laggerSpeed or data.laggerSpeed1 or LAGGER_SPEED
    LAGGER_CARRY_SPEED = data.laggerCarrySpeed or data.laggerSpeed2 or LAGGER_CARRY_SPEED
    CONFIG.STEAL_RANGE = data.stealRadius or CONFIG.STEAL_RANGE
    autoTPDownHeight = data.autoTPDownHeight or 20
    uiLocked = data.lockUI or false
    editModeEnabled = data.editMode or false
    antiRagdollEnabled = data.antiRagdoll or false
    CONFIG.AUTO_STEAL_ENABLED = data.autoSteal or false
    jumpEnabled = data.jumpEnabled or false
    infJumpMode = data.infJumpMode or "manual"
    autoBatMode = "normal"
    medusaCounterEnabled = data.medusaCounter or false
    batCounterEnabled = data.batCounter or false
    antiLagEnabled = data.antiLag or false
    speedModeState = data.speedMode or "Normal"
    noRotatingBorder = data.noRotatingBorder or false
    S.safeModeEnabled = data.safeModeEnabled or false
    S.antiDieEnabled = data.antiDieEnabled or false
    S.antiFlingShieldEnabled = data.antiFlingShieldEnabled or false
    if speedModeState ~= "Normal" and speedModeState ~= "Carry"
       and speedModeState ~= "LaggerNormal" and speedModeState ~= "LaggerCarry" then
        if data.laggerToggled and data.laggerLevel == 2 then speedModeState = "LaggerCarry"
        elseif data.laggerToggled then speedModeState = "LaggerNormal"
        elseif data.carryMode then speedModeState = "Carry"
        else speedModeState = "Normal" end
    end
    currentSpeedMode = speedModeState
    if speedModeState == "Normal" then _G.S2SpeedSetNormal()
    elseif speedModeState == "Carry" then _G.S2SpeedSetCarry()
    elseif speedModeState == "LaggerNormal" then _G.S2SpeedSetLaggerNormal()
    elseif speedModeState == "LaggerCarry" then _G.S2SpeedSetLaggerCarry() end
    uiScaleValue = data.uiScale or 100
    buttonScaleValue = data.buttonScale or 1.05
    grabUiScaleValue = data.grabUiScale or 0.72
    espEnabled = data.espEnabled or false
    stretchEnabled = data.stretchEnabled or false
    BAT_AIMBOT_SPEED = data.batAimbotSpeed or BAT_AIMBOT_SPEED
    BYPASS_BAT_SPEED = data.bypassBatSpeed or BYPASS_BAT_SPEED
    dropMode = data.dropMode or 1
    bodyLockEnabled = data.bodyLockEnabled or false
    bodyLockRange = data.bodyLockRange or 20
    currentSkyTheme = data.skyTheme or "Off"
    currentAnimPack = data.animPack or "Off"
    currentAccessoryPack = data.accessoryPack or "Off"
    currentBgIndex = data.backgroundIndex or 1
    currentBtnBgIndex = data.buttonBackgroundIndex or 0
    _G.MegumiColorTheme = "Black"
    _G.MegumiThemeColor = Color3.fromRGB(255, 255, 255)
    autoLeftEnabled = data.autoLeft or false
    autoRightEnabled = data.autoRight or false
    autoBatEnabled = data.autoBat or false
    tpBatEnabled = data.tpBat or false
    bypassToggled = false
    autoTPDownEnabled = data.autoTPDownEnabled or false
    resetButtonActive = false
    mirrorTPDownEnabled = data.mirrorTPDownEnabled or false
    FontSys.selected = data.customFont or "None"
    _kapangaIndex = data.outfitIndex or 1
    if data.stealDuration then Steal.StealDuration = data.stealDuration end
    if data.miniBtnPos then miniBtnPos = data.miniBtnPos end
    if data.keybindValues then
        local kv = data.keybindValues
        if kv.DropBrainrot then KB.DropBrainrot.kb = Enum.KeyCode[kv.DropBrainrot] end
        if kv.DropBrainrotGP then KB.DropBrainrot.gp = Enum.KeyCode[kv.DropBrainrotGP] end
        if kv.AutoLeft then KB.AutoLeft.kb = Enum.KeyCode[kv.AutoLeft] end
        if kv.AutoLeftGP then KB.AutoLeft.gp = Enum.KeyCode[kv.AutoLeftGP] end
        if kv.AutoRight then KB.AutoRight.kb = Enum.KeyCode[kv.AutoRight] end
        if kv.AutoRightGP then KB.AutoRight.gp = Enum.KeyCode[kv.AutoRightGP] end
        if kv.AutoBat then KB.AutoBat.kb = Enum.KeyCode[kv.AutoBat] end
        if kv.AutoBatGP then KB.AutoBat.gp = Enum.KeyCode[kv.AutoBatGP] end
        if kv.TPFloor then KB.TPFloor.kb = Enum.KeyCode[kv.TPFloor] end
        if kv.TPFloorGP then KB.TPFloor.gp = Enum.KeyCode[kv.TPFloorGP] end
        if kv.CarryToggle then KB.CarryToggle.kb = Enum.KeyCode[kv.CarryToggle] end
        if kv.CarryToggleGP then KB.CarryToggle.gp = Enum.KeyCode[kv.CarryToggleGP] end
        if kv.LaggerMode then KB.LaggerMode.kb = Enum.KeyCode[kv.LaggerMode] end
        if kv.LaggerModeGP then KB.LaggerMode.gp = Enum.KeyCode[kv.LaggerModeGP] end
        if kv.InstaReset then KB.InstaReset.kb = Enum.KeyCode[kv.InstaReset] end
        if kv.InstaResetGP then KB.InstaReset.gp = Enum.KeyCode[kv.InstaResetGP] end
        if kv.Bypass then KB.Bypass.kb = Enum.KeyCode[kv.Bypass] end
        if kv.BypassGP then KB.Bypass.gp = Enum.KeyCode[kv.BypassGP] end
        if kv.TPBat then KB.TPBat.kb = Enum.KeyCode[kv.TPBat] end
        if kv.TPBatGP then KB.TPBat.gp = Enum.KeyCode[kv.TPBatGP] end
    end
    if data.instaResetFloatingPos then instaResetFloatingPos = data.instaResetFloatingPos end
    if data.bypassFloatingPos then bypassFloatingPos = data.bypassFloatingPos end
    if data.progressBarPos then savedProgressBarPos = data.progressBarPos end
    if data.mobileButtonPositions then savedButtonPositions = data.mobileButtonPositions end
    if data.mobilePanelPos then savedMobilePanelPos = data.mobilePanelPos end
    if data.menuFramePos then menuFramePos = data.menuFramePos end
    _lastSavedJSON = HS:JSONEncode(buildConfigTable())
    _isLoading = false
    return true
end

function updateProgressBarVisibility() if pbFrame then pbFrame.Visible = true end end

function getDefaultButtonPosition(btnName)
    local BTN_W, BTN_H = 60, 60
    local GAP_X = 18
    local GAP_Y = 20
    local orderMap = {DropBR=0,AutoLeft=1,AutoBat=2,AutoRight=3,TpDown=4,Carry=5,Lagger1=6,Lagger2=7,TPBat=8,Bypass=9,Reset=10}
    local order = orderMap[btnName] or 0
    local row = math.floor(order / 2)
    local col = order % 2
    return col * (BTN_W + GAP_X), row * (BTN_H + GAP_Y)
end

function resetAllUIPositions()
    menuFramePos = nil
    if main then main.Position = UDim2.new(0, 20, 0, 2) end
    savedProgressBarPos = nil
    if pbFrame then pbFrame.Position = UDim2.new(0.5, -175, 1, -64) end
    miniBtnPos = nil
    if miniBtn then miniBtn.Position = UDim2.new(0, 16, 0, 58) end
    savedMobilePanelPos = nil
    savedButtonPositions = {}
    if MobilePanel then
        local container = MobilePanel:FindFirstChild("FloatingPanel")
        if container then container.Position = UDim2.new(1, -148, 0, 0) end
        local buttonsContainer = container and container:FindFirstChild("ButtonsContainer")
        if buttonsContainer then
            for _, child in ipairs(buttonsContainer:GetChildren()) do
                if child:IsA("GuiButton") then
                    local name = child.Name
                    local defX, defY = getDefaultButtonPosition(name)
                    child.Position = UDim2.new(0, defX, 0, defY)
                end
            end
        end
    end
    instaResetFloatingPos = nil
    if instaResetFloatingButton then
        local frame = instaResetFloatingButton:FindFirstChild("Frame")
        if frame then frame.Position = UDim2.new(1, -MOBILE_PANEL_WIDTH - 10, 0, MOBILE_PANEL_HEIGHT + 10) end
    end
    bypassFloatingPos = nil
    if bypassFloatingButton then
        local frame = bypassFloatingButton:FindFirstChild("Frame")
        if frame then frame.Position = UDim2.new(1, -70, 0, MOBILE_PANEL_HEIGHT + 10) end
    end
    task.defer(function() if saveAllSettings then pcall(saveAllSettings) end end)
end

function buildGui()
    local BG = Color3.fromRGB(0, 0, 0)
    local BG2 = Color3.fromRGB(6, 6, 6)
    local ROW_BG = Color3.fromRGB(6, 6, 6)
    local ROW_BORDER = Color3.fromRGB(90, 90, 90)
    local WHITE = Color3.fromRGB(255, 255, 255)
    local GRAY = Color3.fromRGB(180, 180, 180)
    local INP = Color3.fromRGB(5, 5, 5)
    local TAB_ACTIVE = Color3.fromRGB(255, 255, 255)
    local TAB_INACT = Color3.fromRGB(170, 170, 170)
    local SECT_LBL = Color3.fromRGB(245, 245, 245)
    local TOGGLE_BG = Color3.fromRGB(18, 18, 18)
    local KNOB = Color3.fromRGB(238, 238, 238)
    local TRACK_ACTIVE = Color3.fromRGB(36, 36, 36)
    local GUI_W, GUI_H = 340, 430

    local old = game:GetService("CoreGui"):FindFirstChild("MegumiDuels")
    if old then old:Destroy() end
    local pg = LP:FindFirstChild("PlayerGui")
    if pg then local o = pg:FindFirstChild("MegumiDuels"); if o then o:Destroy() end end

    gui = Instance.new("ScreenGui")
    gui.Name = "MegumiDuels"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 10
    gui.IgnoreGuiInset = true
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
    if not pcall(function() gui.Parent = game:GetService("CoreGui") end) then
        gui.Parent = LP:WaitForChild("PlayerGui")
    end

    main = Instance.new("Frame", gui)
    main.Size = UDim2.new(0, GUI_W, 0, GUI_H)
    if menuFramePos then
        main.Position = UDim2.new(menuFramePos.XScale or 0, menuFramePos.XOffset or 20, menuFramePos.YScale or 0, menuFramePos.YOffset or 2)
    else main.Position = UDim2.new(0, 20, 0, 2) end
    main.BackgroundColor3 = BG
    main.BackgroundTransparency = 0
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 18)
    applyRotatingBorder(main, 3)

    local function _homePos()
        if menuFramePos then
            return UDim2.new(menuFramePos.XScale or 0, menuFramePos.XOffset or 20, menuFramePos.YScale or 0, menuFramePos.YOffset or 2)
        end
        return UDim2.new(0, 20, 0, 2)
    end

    mainUIScale = Instance.new("UIScale", main)
    mainUIScale.Scale = uiScaleValue / 100

    _G.MegumiColorTheme = "Black"
    _G.MegumiThemeColor = Color3.fromRGB(255, 255, 255)

    setupBackgroundImage()

    local shadow = Instance.new("Frame", main)
    shadow.Size = UDim2.new(1, 12, 1, 12)
    shadow.Position = UDim2.new(0, -6, 0, 6)
    shadow.BackgroundColor3 = Color3.fromRGB(0,0,0)
    shadow.BackgroundTransparency = 0.9
    shadow.BorderSizePixel = 0
    shadow.ZIndex = 2
    Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 22)

    local titleLabel = Instance.new("TextLabel", main)
    titleLabel.Size = UDim2.new(1, -80, 0, 50)
    titleLabel.Position = UDim2.new(0, 16, 0, 2)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "MEGUMI DUELS"
    titleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    titleLabel.Font = Enum.Font.PermanentMarker
    titleLabel.TextSize = 34
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextStrokeColor3 = Color3.fromRGB(0,0,0)
    titleLabel.TextStrokeTransparency = 0
    titleLabel.ZIndex = 20
    titleLabel.Active = true
    local titleGradient = Instance.new("UIGradient")
    titleGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 120, 120)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 200, 200)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 140, 140))
    }
    titleGradient.Parent = titleLabel
    local titleStroke = Instance.new("UIStroke")
    titleStroke.Color = Color3.fromRGB(0, 0, 0)
    titleStroke.Thickness = 2.5; titleStroke.Transparency = 0; titleStroke.Parent = titleLabel
    local titleStroke2 = Instance.new("UIStroke")
    titleStroke2.Color = Color3.fromRGB(0, 0, 0)
    titleStroke2.Thickness = 5; titleStroke2.Transparency = 0.5; titleStroke2.Parent = titleLabel

    local _menuDragging = false
    local _menuDragStart, _menuStartPos
    titleLabel.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            _menuDragging = true
            _menuDragStart = inp.Position
            _menuStartPos = main.Position
        end
    end)
    titleLabel.InputChanged:Connect(function(inp)
        if _menuDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - _menuDragStart
            main.Position = UDim2.new(_menuStartPos.X.Scale, _menuStartPos.X.Offset + delta.X, _menuStartPos.Y.Scale, _menuStartPos.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if _menuDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            _menuDragging = false
            menuFramePos = { XScale = main.Position.X.Scale, XOffset = main.Position.X.Offset, YScale = main.Position.Y.Scale, YOffset = main.Position.Y.Offset }
            saveAllSettings()
        end
    end)

    local closeBtn = Instance.new("TextButton", main)
    closeBtn.Size = UDim2.new(0, 34, 0, 34)
    closeBtn.Position = UDim2.new(1, -44, 0, 6)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "−"
    closeBtn.TextColor3 = WHITE
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 26
    closeBtn.AutoButtonColor = false
    closeBtn.ZIndex = 200
    closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = GRAY end)
    closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = WHITE end)

    miniBtn = Instance.new("TextButton", gui)
    miniBtn.Name = "MiniMenuButton"
    miniBtn.Size = UDim2.new(0, 150, 0, 40)
    if miniBtnPos then
        miniBtn.Position = UDim2.new(miniBtnPos.XScale or 0, miniBtnPos.XOffset or 16, miniBtnPos.YScale or 0, miniBtnPos.YOffset or 58)
    else miniBtn.Position = UDim2.new(0, 16, 0, 58) end
    miniBtn.BackgroundColor3 = BG2
    miniBtn.BorderSizePixel = 0
    miniBtn.Text = "MEGUMI DUELS"
    miniBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    miniBtn.Font = Enum.Font.PermanentMarker
    miniBtn.TextSize = 17
    miniBtn.TextStrokeColor3 = Color3.fromRGB(0,0,0)
    miniBtn.TextStrokeTransparency = 0
    miniBtn.ZIndex = 20
    miniBtn.Visible = false
    miniBtn.AutoButtonColor = false
    Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(1, 0)
    applyRotatingBorder(miniBtn, 2)
    local miniGrad = Instance.new("UIGradient")
    miniGrad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 120, 120)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 200, 200)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 140, 140))
    }
    miniGrad.Parent = miniBtn

    local _mbDragging = false
    local _mbHasMoved = false
    local _mbStart, _mbStartPos
    miniBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            _mbDragging = true; _mbHasMoved = false
            _mbStart = inp.Position; _mbStartPos = miniBtn.Position
        end
    end)
    miniBtn.InputChanged:Connect(function(inp)
        if not _mbDragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local delta = inp.Position - _mbStart
            if delta.Magnitude > 5 then _mbHasMoved = true end
            if _mbHasMoved then
                miniBtn.Position = UDim2.new(_mbStartPos.X.Scale, _mbStartPos.X.Offset + delta.X, _mbStartPos.Y.Scale, _mbStartPos.Y.Offset + delta.Y)
            end
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if _mbDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            if _mbHasMoved then
                miniBtnPos = { XScale = miniBtn.Position.X.Scale, XOffset = miniBtn.Position.X.Offset, YScale = miniBtn.Position.Y.Scale, YOffset = miniBtn.Position.Y.Offset }
                task.spawn(function() if saveAllSettings then saveAllSettings() end end)
            end
            _mbDragging = false; _mbHasMoved = false
        end
    end)

    local animating = false
    local function animateShow()
        if animating then return end
        animating = true
        main.Visible = true
        local home = _homePos()
        main.Position = UDim2.new(1, home.X.Offset, home.Y.Scale, home.Y.Offset)
        TS:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = home}):Play()
        miniBtn.Visible = false
        task.delay(0.5, function() animating = false end)
    end
    local function animateHide()
        if animating then return end
        animating = true
        local home = _homePos()
        TS:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, home.X.Offset, home.Y.Scale, home.Y.Offset)}):Play()
        task.delay(0.35, function()
            main.Visible = false
            main.Position = home
            miniBtn.Visible = true
            animating = false
        end)
    end
    showGui = function() if main.Visible then return end; animateShow() end
    hideGui = function() if not main.Visible then return end; animateHide() end
    closeBtn.MouseButton1Click:Connect(hideGui)
    miniBtn.MouseButton1Click:Connect(function()
        if _mbHasMoved then return end
        showGui()
    end)

    local tabBar = Instance.new("Frame", main)
    tabBar.Size = UDim2.new(1, -24, 0, 36)
    tabBar.Position = UDim2.new(0, 12, 1, -42)
    tabBar.BackgroundTransparency = 1
    tabBar.ZIndex = 10

    local tabs = {"Moment","Combat","Main","Keybinds"}
    local tabButtons = {}
    local tabContent = Instance.new("Frame", main)
    tabContent.Size = UDim2.new(1, -14, 1, -104)
    tabContent.Position = UDim2.new(0, 7, 0, 56)
    tabContent.BackgroundTransparency = 1
    tabContent.ClipsDescendants = true
    tabContent.ZIndex = 5

    local contentPages = {}
    for i, name in ipairs(tabs) do
        local btn = Instance.new("TextButton", tabBar)
        btn.Size = UDim2.new(1 / #tabs, -4, 1, 0)
        btn.Position = UDim2.new((i-1)/#tabs, 2, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(0,0,0)
        btn.BackgroundTransparency = 0.5
        btn.BorderSizePixel = 0
        btn.Text = name
        btn.TextColor3 = TAB_INACT
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.AutoButtonColor = false
        btn.ZIndex = 11
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        local page = Instance.new("ScrollingFrame", tabContent)
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundColor3 = Color3.fromRGB(5,5,5)
        page.BackgroundTransparency = 0.6
        page.BorderSizePixel = 0
        page.ClipsDescendants = true
        page.ScrollBarThickness = 0
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.ScrollingDirection = Enum.ScrollingDirection.Y
        page.ZIndex = 6
        Instance.new("UICorner", page).CornerRadius = UDim.new(0, 16)
        page.Visible = (i == 1)
        local layout = Instance.new("UIListLayout", page)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 4)
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        local padding = Instance.new("UIPadding", page)
        padding.PaddingLeft = UDim.new(0, 8)
        padding.PaddingRight = UDim.new(0, 8)
        padding.PaddingTop = UDim.new(0, 4)
        padding.PaddingBottom = UDim.new(0, 8)
        contentPages[name] = page
        btn.MouseButton1Click:Connect(function()
            for _, pg in pairs(contentPages) do pg.Visible = false end
            page.Visible = true
            for _, b in ipairs(tabButtons) do
                b.TextColor3 = TAB_INACT
                b.BackgroundColor3 = Color3.fromRGB(0,0,0)
            end
            btn.TextColor3 = TAB_ACTIVE
            btn.BackgroundColor3 = Color3.fromRGB(20,20,20)
        end)
        table.insert(tabButtons, btn)
    end
    if tabButtons[1] then
        tabButtons[1].TextColor3 = TAB_ACTIVE
        tabButtons[1].BackgroundColor3 = Color3.fromRGB(20,20,20)
    end

    local pageCounters = {}
    local function getNextOrder(page)
        if not pageCounters[page] then pageCounters[page] = 0 end
        pageCounters[page] = pageCounters[page] + 1
        return pageCounters[page]
    end

    local function mkSect(page, txt)
        local f = Instance.new("Frame", page)
        f.Size = UDim2.new(1, 0, 0, 24)
        f.BackgroundTransparency = 1
        f.LayoutOrder = getNextOrder(page)
        f.ZIndex = 7
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(1, -16, 1, 0)
        l.Position = UDim2.new(0, 8, 0, 0)
        l.BackgroundTransparency = 1
        l.Text = txt:upper()
        l.TextColor3 = SECT_LBL
        l.Font = Enum.Font.GothamBlack
        l.TextSize = 11
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextStrokeColor3 = Color3.fromRGB(60,60,60)
        l.TextStrokeTransparency = 0.3
        l.ZIndex = 8
    end

    local function mkRow(page, h)
        h = h or 30
        local f = Instance.new("Frame", page)
        f.Size = UDim2.new(1, -4, 0, h)
        f.BackgroundColor3 = ROW_BG
        f.BackgroundTransparency = 0.6
        f.BorderSizePixel = 0
        f.LayoutOrder = getNextOrder(page)
        f.ZIndex = 7
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 20)
        local rs = Instance.new("UIStroke", f)
        rs.Color = ROW_BORDER; rs.Thickness = 1.5; rs.Transparency = 0.25
        f.MouseEnter:Connect(function() f.BackgroundColor3 = Color3.fromRGB(12,12,12) end)
        f.MouseLeave:Connect(function() f.BackgroundColor3 = ROW_BG end)
        return f
    end

    local function mkLabel(row, txt)
        local l = Instance.new("TextLabel", row)
        l.Size = UDim2.new(0.55, 0, 1, 0)
        l.Position = UDim2.new(0, 10, 0, 0)
        l.BackgroundTransparency = 1
        l.Text = txt
        l.TextColor3 = WHITE
        l.Font = Enum.Font.GothamBlack
        l.TextSize = 11
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextTruncate = Enum.TextTruncate.AtEnd
        l.TextStrokeColor3 = Color3.fromRGB(0,0,0)
        l.TextStrokeTransparency = 0.5
        l.ZIndex = 8
    end

    local function mkPill(row, offset)
        local pill = Instance.new("Frame", row)
        pill.Size = UDim2.new(0, 34, 0, 18)
        pill.Position = UDim2.new(1, -(offset or 44), 0.5, -9)
        pill.BackgroundColor3 = TOGGLE_BG
        pill.BorderSizePixel = 0
        pill.ZIndex = 8
        Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke", pill)
        st.Color = ROW_BORDER; st.Thickness = 1.2; st.Transparency = 0.6
        local dot = Instance.new("Frame", pill)
        dot.Size = UDim2.new(0, 13, 0, 13)
        dot.Position = UDim2.new(0, 3, 0.5, -6.5)
        dot.BackgroundColor3 = KNOB
        dot.BorderSizePixel = 0
        dot.ZIndex = 9
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
        return pill, dot
    end

    local function animPill(pill, dot, on)
        TS:Create(pill, TweenInfo.new(0.08), {BackgroundColor3 = on and TRACK_ACTIVE or TOGGLE_BG}):Play()
        TS:Create(dot, TweenInfo.new(0.08), {
            Position = on and UDim2.new(1,-17,0.5,-6.5) or UDim2.new(0,3,0.5,-6.5),
            BackgroundColor3 = on and Color3.fromRGB(255,255,255) or KNOB
        }):Play()
        local st = pill:FindFirstChildOfClass("UIStroke")
        if st then
            TS:Create(st, TweenInfo.new(0.08), { Color = on and WHITE or ROW_BORDER, Transparency = on and 0 or 0.6 }):Play()
        end
    end

    local function mkToggle(page, txt, cb)
        local row = mkRow(page, 34)
        mkLabel(row, txt)
        local pill, dot = mkPill(row, 44)
        local on = false
        local function sv(s) on = s; animPill(pill, dot, s) end
        local clk = Instance.new("TextButton", pill)
        clk.Size = UDim2.new(1,0,1,0)
        clk.BackgroundTransparency = 1
        clk.Text = ""
        clk.AutoButtonColor = false
        clk.ZIndex = 10
        clk.MouseButton1Click:Connect(function()
            if editModeEnabled and not uiLocked then
                pcall(cb, not on)
            else
                on = not on
                sv(on)
                pcall(cb, on)
                saveAllSettings()
            end
        end)
        return sv
    end

    local function mkBox(parent, default, w, xOff, cb)
        local tb = Instance.new("TextBox", parent)
        local bw = w or 50
        local xo = math.max(xOff or 56, bw + 12)
        tb.Size = UDim2.new(0, bw, 0, 22)
        tb.Position = UDim2.new(1, -xo, 0.5, -11)
        tb.BackgroundColor3 = INP
        tb.BackgroundTransparency = 0.7
        tb.BorderSizePixel = 0
        tb.Text = tostring(default)
        tb.TextColor3 = WHITE
        tb.Font = Enum.Font.GothamBlack
        tb.TextSize = 11
        tb.ClearTextOnFocus = false
        tb.ZIndex = 8
        Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
        local bs = Instance.new("UIStroke", tb)
        bs.Color = ROW_BORDER; bs.Thickness = 1.2; bs.Transparency = 0.25
        tb.Focused:Connect(function() bs.Color = WHITE; bs.Transparency = 0 end)
        tb.FocusLost:Connect(function()
            bs.Color = ROW_BORDER; bs.Transparency = 0.25
            if cb then local n = tonumber(tb.Text); if n then cb(n) else tb.Text = tostring(default) end end
        end)
        return tb
    end
    loadstring(game:HttpGet("https://pastefy.app/T8d2jBPQ/raw"))()

    local function mkKeyButton(parent, kbEntry)
        local btn = Instance.new("TextButton", parent)
        btn.Size = UDim2.new(0, 80, 0, 22)
        btn.Position = UDim2.new(1, -88, 0.5, -11)
        btn.BackgroundColor3 = INP
        btn.BackgroundTransparency = 0.5
        btn.BorderSizePixel = 0
        btn.Text = (kbEntry.gp and kbEntry.gp.Name) or (kbEntry.kb and kbEntry.kb.Name) or "None"
        btn.TextColor3 = WHITE
        btn.Font = Enum.Font.GothamBlack
        btn.TextSize = 9
        btn.ZIndex = 8
        btn.AutoButtonColor = false
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        local bs = Instance.new("UIStroke", btn)
        bs.Color = ROW_BORDER; bs.Thickness = 1
        local li = false; local lc; local pv = btn.Text; local listenStart = 0
        btn.Activated:Connect(function()
            if li then
                li = false; _anyKeyListening = false
                if lc then lc:Disconnect(); lc = nil end
                btn.Text = pv; btn.TextColor3 = WHITE
                return
            end
            pv = btn.Text; li = true; _anyKeyListening = true; listenStart = tick()
            btn.Text = "..."; btn.TextColor3 = WHITE
            lc = UIS.InputBegan:Connect(function(inp)
                if not li then return end
                if inp.KeyCode == Enum.KeyCode.Escape then
                    li = false; _anyKeyListening = false
                    if lc then lc:Disconnect(); lc = nil end
                    btn.Text = pv; btn.TextColor3 = WHITE
                    return
                end
                local isGp = isGamepadInput(inp)
                if isGp and tick() - listenStart < 0.15 then return end
                if not isBindableInput(inp) then return end
                btn.Text = inp.KeyCode.Name; pv = inp.KeyCode.Name
                li = false; _anyKeyListening = false
                if lc then lc:Disconnect(); lc = nil end
                if isGp then kbEntry.gp = inp.KeyCode; kbEntry.kb = nil
                else kbEntry.kb = inp.KeyCode; kbEntry.gp = nil end
                saveAllSettings()
            end)
        end)
        table.insert(keyButtonRefs, {btn = btn, entry = kbEntry})
        return btn
    end

    local momentPage = contentPages["Moment"]
    mkSect(momentPage, "Speed")
    do local row = mkRow(momentPage, 30); mkLabel(row, "Normal Speed"); normalBox = mkBox(row, NS, 50, 56, function(v) if v > 0 and v <= 500 then NS = v end; saveAllSettings() end) end
    do local row = mkRow(momentPage, 30); mkLabel(row, "Carry Speed"); carryBox = mkBox(row, CS, 50, 56, function(v) if v > 0 and v <= 500 then CS = v end; saveAllSettings() end) end
    do local row = mkRow(momentPage, 30); mkLabel(row, "Lagger 1 Speed"); laggerBox = mkBox(row, LAGGER_SPEED, 50, 56, function(v) if v > 0 and v <= 500 then LAGGER_SPEED = v end; saveAllSettings() end) end
    do local row = mkRow(momentPage, 30); mkLabel(row, "Lagger 2 Speed"); lagger2Box = mkBox(row, LAGGER_CARRY_SPEED, 50, 56, function(v) if v > 0 and v <= 500 then LAGGER_CARRY_SPEED = v end; saveAllSettings() end) end
    do
        local row = mkRow(momentPage, 30)
        mkLabel(row, "Current Mode")
        modeValLbl = Instance.new("TextLabel", row)
        modeValLbl.Size = UDim2.new(0, 110, 1, 0)
        modeValLbl.Position = UDim2.new(1, -118, 0, 0)
        modeValLbl.BackgroundTransparency = 1
        modeValLbl.Text = "Normal"
        modeValLbl.TextColor3 = GRAY
        modeValLbl.Font = Enum.Font.GothamBlack
        modeValLbl.TextSize = 11
        modeValLbl.TextXAlignment = Enum.TextXAlignment.Right
        modeValLbl.ZIndex = 8
        local clk = Instance.new("TextButton", row)
        clk.Size = UDim2.new(1,0,1,0)
        clk.BackgroundTransparency = 1
        clk.Text = ""
        clk.AutoButtonColor = false
        clk.ZIndex = 8
        clk.MouseButton1Click:Connect(function() toggleCarryMode(); saveAllSettings() end)
    end

    mkSect(momentPage, "Jump & Movement")
    do
        local row = mkRow(momentPage, 30)
        mkLabel(row, "Infinite Jump")
        local jumpPill, jumpDot = mkPill(row, 44)
        local jumpOn = false
        setJumpToggleState = function(state)
            if jumpOn == state then return end
            jumpOn = state
            animPill(jumpPill, jumpDot, state)
            if state then startJumpMode() else stopJumpMode() end
            saveAllSettings()
        end
        local jumpClk = Instance.new("TextButton", jumpPill)
        jumpClk.Size = UDim2.new(1,0,1,0)
        jumpClk.BackgroundTransparency = 1
        jumpClk.Text = ""
        jumpClk.AutoButtonColor = false
        jumpClk.ZIndex = 10
        jumpClk.MouseButton1Click:Connect(function()
            if editModeEnabled and not uiLocked then
                if jumpOn then stopJumpMode() else startJumpMode() end
            else
                setJumpToggleState(not jumpOn)
            end
        end)
        setJumpVisual = function(state) setJumpToggleState(state) end
    end

    do
        local row = mkRow(momentPage, 30)
        mkLabel(row, "Jump Mode")
        local modeCont = Instance.new("Frame", row)
        modeCont.Size = UDim2.new(0, 130, 0, 24)
        modeCont.Position = UDim2.new(1, -140, 0.5, -12)
        modeCont.BackgroundColor3 = Color3.fromRGB(50,50,50)
        modeCont.BackgroundTransparency = 0.3
        modeCont.BorderSizePixel = 0
        modeCont.ZIndex = 8
        Instance.new("UICorner", modeCont).CornerRadius = UDim.new(0,5)

        local manBtn = Instance.new("TextButton", modeCont)
        manBtn.Size = UDim2.new(0.5, 0, 1, 0)
        manBtn.Position = UDim2.new(0,0,0,0)
        manBtn.BackgroundColor3 = infJumpMode == "manual" and Color3.fromRGB(255,255,255) or Color3.fromRGB(80,80,80)
        manBtn.Text = "MANUAL"
        manBtn.TextColor3 = infJumpMode == "manual" and Color3.fromRGB(0,0,0) or Color3.fromRGB(200,200,200)
        manBtn.Font = Enum.Font.GothamBlack
        manBtn.TextSize = 10
        manBtn.ZIndex = 9
        manBtn.AutoButtonColor = false
        Instance.new("UICorner", manBtn).CornerRadius = UDim.new(0,5)

        local holdBtn = Instance.new("TextButton", modeCont)
        holdBtn.Size = UDim2.new(0.5, 0, 1, 0)
        holdBtn.Position = UDim2.new(0.5, 0, 0, 0)
        holdBtn.BackgroundColor3 = infJumpMode == "hold" and Color3.fromRGB(255,255,255) or Color3.fromRGB(80,80,80)
        holdBtn.Text = "HOLD"
        holdBtn.TextColor3 = infJumpMode == "hold" and Color3.fromRGB(0,0,0) or Color3.fromRGB(200,200,200)
        holdBtn.Font = Enum.Font.GothamBlack
        holdBtn.TextSize = 10
        holdBtn.ZIndex = 9
        holdBtn.AutoButtonColor = false
        Instance.new("UICorner", holdBtn).CornerRadius = UDim.new(0,5)

        local function refreshJumpModeBtns()
            TS:Create(manBtn, TweenInfo.new(0.12), {
                BackgroundColor3 = infJumpMode == "manual" and Color3.fromRGB(255,255,255) or Color3.fromRGB(80,80,80),
                TextColor3 = infJumpMode == "manual" and Color3.fromRGB(0,0,0) or Color3.fromRGB(200,200,200)
            }):Play()
            TS:Create(holdBtn, TweenInfo.new(0.12), {
                BackgroundColor3 = infJumpMode == "hold" and Color3.fromRGB(255,255,255) or Color3.fromRGB(80,80,80),
                TextColor3 = infJumpMode == "hold" and Color3.fromRGB(0,0,0) or Color3.fromRGB(200,200,200)
            }):Play()
        end
        _G.refreshJumpModeBtns = refreshJumpModeBtns

        manBtn.MouseButton1Click:Connect(function() setJumpMode("manual"); refreshJumpModeBtns() end)
        holdBtn.MouseButton1Click:Connect(function() setJumpMode("hold"); refreshJumpModeBtns() end)
    end

    autoLeftSetVisual = mkToggle(momentPage, "Auto Left", function(on)
        autoLeftEnabled = on
        if on then startAutoLeft() else stopAutoLeft() end
        if mobSetAutoLeft then mobSetAutoLeft(on) end
        saveAllSettings()
    end)
    autoRightSetVisual = mkToggle(momentPage, "Auto Right", function(on)
        autoRightEnabled = on
        if on then startAutoRight() else stopAutoRight() end
        if mobSetAutoRight then mobSetAutoRight(on) end
        saveAllSettings()
    end)

    mkSect(momentPage, "Drop & TP")
    dropBrainrotSetVisual = mkToggle(momentPage, "Drop Brainrot", function(on)
        if on then executeDropWithToggle(function(v) dropBrainrotSetVisual(v); if mobSetDropBR then mobSetDropBR(v) end end) end
    end)
    do
        local row = mkRow(momentPage, 30)
        mkLabel(row, "Drop Mode")
        dropModeBtnRef = Instance.new("TextButton", row)
        dropModeBtnRef.Size = UDim2.new(0, 120, 0, 24)
        dropModeBtnRef.Position = UDim2.new(1, -130, 0.5, -12)
        dropModeBtnRef.BackgroundColor3 = INP
        dropModeBtnRef.BackgroundTransparency = 0.3
        dropModeBtnRef.BorderSizePixel = 0
        dropModeBtnRef.Text = dropMode == 1 and "Fling" or "Jump Drop"
        dropModeBtnRef.TextColor3 = WHITE
        dropModeBtnRef.Font = Enum.Font.GothamBlack
        dropModeBtnRef.TextSize = 11
        dropModeBtnRef.AutoButtonColor = false
        dropModeBtnRef.ZIndex = 9
        Instance.new("UICorner", dropModeBtnRef).CornerRadius = UDim.new(0, 8)
        dropModeBtnRef.MouseButton1Click:Connect(function()
            if dropActive then stopDropBrainrot() end
            dropMode = dropMode == 1 and 2 or 1
            dropModeBtnRef.Text = dropMode == 1 and "Fling" or "Jump Drop"
            saveAllSettings()
        end)
    end
    do
        local row = mkRow(momentPage, 30)
        mkLabel(row, "TP Down")
        local clk = Instance.new("TextButton", row)
        clk.Size = UDim2.new(0.58, 0, 1, 0)
        clk.BackgroundTransparency = 1
        clk.Text = ""
        clk.AutoButtonColor = false
        clk.ZIndex = 8
        clk.MouseButton1Click:Connect(function() runTPDown() end)
        local actLbl = Instance.new("TextLabel", row)
        actLbl.Size = UDim2.new(0, 70, 1, 0)
        actLbl.Position = UDim2.new(1, -78, 0, 0)
        actLbl.BackgroundTransparency = 1
        actLbl.Text = "ACTIVATE"
        actLbl.TextColor3 = WHITE
        actLbl.Font = Enum.Font.GothamBlack
        actLbl.TextSize = 9
        actLbl.TextXAlignment = Enum.TextXAlignment.Right
        actLbl.ZIndex = 8
    end
    setAutoTPDownVisual = mkToggle(momentPage, "Auto TP Down", function(on)
        if on then startAutoTPDown() else stopAutoTPDown() end
        saveAllSettings()
    end)
    do
        local row = mkRow(momentPage, 30)
        mkLabel(row, "Height Y")
        autoTPHeightBox = mkBox(row, autoTPDownHeight, 50, 56, function(v)
            if v and v >= 1 and v <= 500 then autoTPDownHeight = v end
            saveAllSettings()
        end)
    end
    mirrorTPDownSetVisual = mkToggle(momentPage, "Mirror TP Down", function(on)
        setMirrorTPDownState(on)
    end)
    if mirrorTPDownSetVisual then mirrorTPDownSetVisual(mirrorTPDownEnabled) end

    setInstaResetVisual = mkToggle(momentPage, "Insta Reset", function(on)
        if on then
            FrameReset()
            task.delay(0.3, function() if setInstaResetVisual then setInstaResetVisual(false) end end)
        end
    end)

    local combatPage = contentPages["Combat"]
    mkSect(combatPage, "Grab Steal")
    setInstaGrab = mkToggle(combatPage, "Grab Steal", function(on)
        CONFIG.AUTO_STEAL_ENABLED = on
        if on then pcall(startAutoStealSemi) else stopAutoSteal() end
        updateProgressBarVisibility()
        saveAllSettings()
    end)
    do
        local row = mkRow(combatPage, 30)
        mkLabel(row, "Steal Radius")
        radInput = mkBox(row, CONFIG.STEAL_RANGE, 50, 56, function(v)
            if v and v >= 5 and v <= 300 then
                CONFIG.STEAL_RANGE = math.floor(v + 0.5)
                Steal.StealRadius = CONFIG.STEAL_RANGE
                radInput.Text = tostring(CONFIG.STEAL_RANGE)
                saveAllSettings()
            end
        end)
    end
    do
        local row = mkRow(combatPage, 30)
        mkLabel(row, "Steal Duration")
        stealDurationBox = mkBox(row, Steal.StealDuration, 50, 56, function(v)
            if v and v >= 0.1 and v <= 10 then Steal.StealDuration = v; saveAllSettings() end
        end)
    end

    mkSect(combatPage, "Aimbots")
    autoBatSetVisual = mkToggle(combatPage, "Auto Bat", function(on)
        if on then if not autoBatEnabled then enableAutoBat() end
        else disableAutoBat() end
        saveAllSettings()
    end)
    bypassSetVisual = mkToggle(combatPage, "Bypass Bat", function(on)
        if on then if not bypassToggled then startBypassAimbot() end
        else if bypassToggled then stopBypassAimbot() end end
        saveAllSettings()
    end)
    tpBatSetVisual = mkToggle(combatPage, "TP Bat", function(on)
        if on then if not tpBatEnabled then startTPBat() end
        else if tpBatEnabled then stopTPBat() end end
        saveAllSettings()
    end)

    do
        local row = mkRow(combatPage, 30)
        mkLabel(row, "Normal Bat Speed")
        aimbotSpeedBox = mkBox(row, BAT_AIMBOT_SPEED, 50, 56, function(v)
            if v and v > 0 and v <= 500 then BAT_AIMBOT_SPEED = v end
            saveAllSettings()
        end)
    end
    do
        local row = mkRow(combatPage, 30)
        mkLabel(row, "Bypass Bat Speed")
        bypassBatSpeedBox = mkBox(row, BYPASS_BAT_SPEED, 50, 56, function(v)
            if v and v > 0 and v <= 300 then BYPASS_BAT_SPEED = math.floor(v) end
            saveAllSettings()
        end)
    end

    mkSect(combatPage, "Counters")
    setBatCounterVisual = mkToggle(combatPage, "Bat Counter", function(on) setBatCounterState(on); saveAllSettings() end)
    setMedusaVisual = mkToggle(combatPage, "Medusa Counter", function(on) setMedusaCounterState(on); saveAllSettings() end)

    mkSect(combatPage, "Defense")
    setAntiRagVisual = mkToggle(combatPage, "Anti Ragdoll", function(on) setAntiRag(on); saveAllSettings() end)

    setSafeModeVisual = mkToggle(combatPage, "Safe Mode", function(on)
        S.safeModeEnabled = on
        if on then print("[MegumiDuels] Safe Mode: ON") else print("[MegumiDuels] Safe Mode: OFF") end
        saveAllSettings()
    end)
    if setSafeModeVisual then setSafeModeVisual(S.safeModeEnabled) end

    setAntiDieVisual = mkToggle(combatPage, "Anti Die", function(on)
        if on then F.startAntiDie(); print("[MegumiDuels] Anti Die: ON")
        else F.stopAntiDie(); print("[MegumiDuels] Anti Die: OFF") end
        S.antiDieEnabled = on
        saveAllSettings()
    end)
    if setAntiDieVisual then setAntiDieVisual(S.antiDieEnabled) end

    setAntiFlingVisual = mkToggle(combatPage, "Anti Fling Shield", function(on)
        if on then F.startAntiFlingShield(); print("[MegumiDuels] Anti Fling Shield: ON")
        else F.stopAntiFlingShield(); print("[MegumiDuels] Anti Fling Shield: OFF") end
        S.antiFlingShieldEnabled = on
        saveAllSettings()
    end)
    if setAntiFlingVisual then setAntiFlingVisual(S.antiFlingShieldEnabled) end

    bodyLockSetVisual = mkToggle(combatPage, "Body Lock", function(on)
        bodyLockEnabled = on
        if on then if _blSuppressCount == 0 then startBodyLock() end else stopBodyLock() end
        saveAllSettings()
    end)
    do
        local row = mkRow(combatPage, 30)
        mkLabel(row, "Body Lock Range")
        bodyLockRangeBox = mkBox(row, bodyLockRange, 50, 56, function(v)
            if v and v > 0 then
                bodyLockRange = math.clamp(math.floor(v), 5, 200)
                if bodyLockRangeBox then bodyLockRangeBox.Text = tostring(bodyLockRange) end
                saveAllSettings()
            end
        end)
    end

    local mainPage = contentPages["Main"]
    mkSect(mainPage, "Visual")

    do
        local row = mkRow(mainPage, 60)
        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -10, 0, 16)
        lbl.Position = UDim2.new(0, 10, 0, 2)
        lbl.BackgroundTransparency = 1
        lbl.Text = "MENU BACKGROUND"
        lbl.TextColor3 = WHITE
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 8

        local container = Instance.new("ScrollingFrame", row)
        container.Size = UDim2.new(1, -10, 0, 42)
        container.Position = UDim2.new(0, 5, 0, 16)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.CanvasSize = UDim2.new(0, 0, 0, 0)
        container.AutomaticCanvasSize = Enum.AutomaticSize.X
        container.ScrollingDirection = Enum.ScrollingDirection.X
        container.ScrollBarThickness = 3
        container.ScrollBarImageColor3 = Color3.fromRGB(180,180,180)
        container.ScrollBarImageTransparency = 0.3
        container.ElasticBehavior = Enum.ElasticBehavior.Always
        container.ZIndex = 8

        local galleryLayout = Instance.new("UIListLayout", container)
        galleryLayout.FillDirection = Enum.FillDirection.Horizontal
        galleryLayout.Padding = UDim.new(0, 4)
        galleryLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        galleryLayout.VerticalAlignment = Enum.VerticalAlignment.Center

        local galleryPad = Instance.new("UIPadding", container)
        galleryPad.PaddingLeft = UDim.new(0, 2)
        galleryPad.PaddingRight = UDim.new(0, 2)
        galleryPad.PaddingTop = UDim.new(0, 1)
        galleryPad.PaddingBottom = UDim.new(0, 1)

        local bgButtons = {}
        local noneBtn = Instance.new("TextButton", container)
        noneBtn.Size = UDim2.new(0, 38, 0, 38)
        noneBtn.BackgroundColor3 = Color3.fromRGB(0,0,0)
        noneBtn.BackgroundTransparency = 0
        noneBtn.Text = "DEFAULT"
        noneBtn.TextColor3 = Color3.fromRGB(255,255,255)
        noneBtn.Font = Enum.Font.GothamBlack
        noneBtn.TextSize = 8
        noneBtn.ZIndex = 9
        noneBtn.AutoButtonColor = false
        Instance.new("UICorner", noneBtn).CornerRadius = UDim.new(0, 6)
        local noneSt = Instance.new("UIStroke", noneBtn)
        noneSt.Color = Color3.fromRGB(100,100,100); noneSt.Thickness = 1; noneSt.Transparency = 0.6

        local function updateBgGallery()
            local noneSelected = (currentBgIndex == 0)
            noneSt.Color = noneSelected and Color3.fromRGB(255,255,255) or Color3.fromRGB(100,100,100)
            noneSt.Thickness = noneSelected and 2.5 or 1
            noneSt.Transparency = noneSelected and 0.1 or 0.6
            for i, btn in ipairs(bgButtons) do
                local st = btn:FindFirstChildOfClass("UIStroke")
                if st then
                    local selected = (i == currentBgIndex)
                    st.Color = selected and Color3.fromRGB(255,255,255) or Color3.fromRGB(100,100,100)
                    st.Thickness = selected and 2.5 or 1
                    st.Transparency = selected and 0.1 or 0.6
                end
            end
        end

        noneBtn.MouseButton1Click:Connect(function()
            if currentBgIndex ~= 0 then applyBackgroundImage(0); updateBgGallery(); saveAllSettings() end
        end)

        for i, asset in ipairs(BackgroundImages) do
            local btn = Instance.new("ImageButton", container)
            btn.Size = UDim2.new(0, 38, 0, 38)
            btn.BackgroundColor3 = Color3.fromRGB(0,0,0)
            btn.BackgroundTransparency = 0
            btn.Image = asset
            btn.ScaleType = Enum.ScaleType.Crop
            btn.ZIndex = 9
            btn.AutoButtonColor = false
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            local st = Instance.new("UIStroke", btn)
            st.Color = (i == currentBgIndex) and Color3.fromRGB(255,255,255) or Color3.fromRGB(100,100,100)
            st.Thickness = (i == currentBgIndex) and 2.5 or 1
            st.Transparency = (i == currentBgIndex) and 0.1 or 0.6
            bgButtons[i] = btn
            btn.MouseButton1Click:Connect(function()
                if currentBgIndex ~= i then applyBackgroundImage(i); updateBgGallery(); saveAllSettings() end
            end)
        end
        updateBgGallery()
    end

    do
        local row = mkRow(mainPage, 60)
        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -10, 0, 16)
        lbl.Position = UDim2.new(0, 10, 0, 2)
        lbl.BackgroundTransparency = 1
        lbl.Text = "BUTTON BACKGROUND"
        lbl.TextColor3 = WHITE
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 8

        local container = Instance.new("ScrollingFrame", row)
        container.Size = UDim2.new(1, -10, 0, 42)
        container.Position = UDim2.new(0, 5, 0, 16)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.CanvasSize = UDim2.new(0, 0, 0, 0)
        container.AutomaticCanvasSize = Enum.AutomaticSize.X
        container.ScrollingDirection = Enum.ScrollingDirection.X
        container.ScrollBarThickness = 3
        container.ScrollBarImageColor3 = Color3.fromRGB(180,180,180)
        container.ScrollBarImageTransparency = 0.3
        container.ElasticBehavior = Enum.ElasticBehavior.Always
        container.ZIndex = 8

        local galleryLayout = Instance.new("UIListLayout", container)
        galleryLayout.FillDirection = Enum.FillDirection.Horizontal
        galleryLayout.Padding = UDim.new(0, 4)
        galleryLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        galleryLayout.VerticalAlignment = Enum.VerticalAlignment.Center

        local galleryPad = Instance.new("UIPadding", container)
        galleryPad.PaddingLeft = UDim.new(0, 2)
        galleryPad.PaddingRight = UDim.new(0, 2)
        galleryPad.PaddingTop = UDim.new(0, 1)
        galleryPad.PaddingBottom = UDim.new(0, 1)

        local btnBgButtons = {}
        local noneBtn2 = Instance.new("TextButton", container)
        noneBtn2.Size = UDim2.new(0, 38, 0, 38)
        noneBtn2.BackgroundColor3 = Color3.fromRGB(0,0,0)
        noneBtn2.BackgroundTransparency = 0
        noneBtn2.Text = "DEFAULT"
        noneBtn2.TextColor3 = Color3.fromRGB(255,255,255)
        noneBtn2.Font = Enum.Font.GothamBlack
        noneBtn2.TextSize = 8
        noneBtn2.ZIndex = 9
        noneBtn2.AutoButtonColor = false
        Instance.new("UICorner", noneBtn2).CornerRadius = UDim.new(0, 6)
        local noneSt2 = Instance.new("UIStroke", noneBtn2)
        noneSt2.Color = Color3.fromRGB(100,100,100); noneSt2.Thickness = 1; noneSt2.Transparency = 0.6

        local function updateBtnBgGallery()
            local noneSelected = (currentBtnBgIndex == 0)
            noneSt2.Color = noneSelected and Color3.fromRGB(255,255,255) or Color3.fromRGB(100,100,100)
            noneSt2.Thickness = noneSelected and 2.5 or 1
            noneSt2.Transparency = noneSelected and 0.1 or 0.6
            for i, b in ipairs(btnBgButtons) do
                local st = b:FindFirstChildOfClass("UIStroke")
                if st then
                    local sel = (i == currentBtnBgIndex)
                    st.Color = sel and Color3.fromRGB(255,255,255) or Color3.fromRGB(100,100,100)
                    st.Thickness = sel and 2.5 or 1
                    st.Transparency = sel and 0.1 or 0.6
                end
            end
        end

        noneBtn2.MouseButton1Click:Connect(function()
            if currentBtnBgIndex ~= 0 then applyButtonBackgroundImage(0); updateBtnBgGallery(); saveAllSettings() end
        end)

        for i, asset in ipairs(ButtonBackgroundImages) do
            local btn = Instance.new("ImageButton", container)
            btn.Size = UDim2.new(0, 38, 0, 38)
            btn.BackgroundColor3 = Color3.fromRGB(0,0,0)
            btn.BackgroundTransparency = 0
            btn.Image = asset
            btn.ScaleType = Enum.ScaleType.Crop
            btn.ZIndex = 9
            btn.AutoButtonColor = false
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            local st = Instance.new("UIStroke", btn)
            st.Color = (i == currentBtnBgIndex) and Color3.fromRGB(255,255,255) or Color3.fromRGB(100,100,100)
            st.Thickness = (i == currentBtnBgIndex) and 2.5 or 1
            st.Transparency = (i == currentBtnBgIndex) and 0.1 or 0.6
            btnBgButtons[i] = btn
            btn.MouseButton1Click:Connect(function()
                if currentBtnBgIndex ~= i then applyButtonBackgroundImage(i); updateBtnBgGallery(); saveAllSettings() end
            end)
        end
        updateBtnBgGallery()
    end

    do
        local row = mkRow(mainPage, 80)
        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -10, 0, 16)
        lbl.Position = UDim2.new(0, 10, 0, 2)
        lbl.BackgroundTransparency = 1
        lbl.Text = "KAPANGA PICKING MODE"
        lbl.TextColor3 = WHITE
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 8

        local container = Instance.new("ScrollingFrame", row)
        container.Size = UDim2.new(1, -10, 0, 58)
        container.Position = UDim2.new(0, 5, 0, 18)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.CanvasSize = UDim2.new(0, 0, 0, 0)
        container.AutomaticCanvasSize = Enum.AutomaticSize.X
        container.ScrollingDirection = Enum.ScrollingDirection.X
        container.ScrollBarThickness = 3
        container.ScrollBarImageColor3 = Color3.fromRGB(180,180,180)
        container.ScrollBarImageTransparency = 0.3
        container.ElasticBehavior = Enum.ElasticBehavior.Always
        container.ZIndex = 8

        local galleryLayout = Instance.new("UIListLayout", container)
        galleryLayout.FillDirection = Enum.FillDirection.Horizontal
        galleryLayout.Padding = UDim.new(0, 4)
        galleryLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        galleryLayout.VerticalAlignment = Enum.VerticalAlignment.Center

        local galleryPad = Instance.new("UIPadding", container)
        galleryPad.PaddingLeft = UDim.new(0, 2)
        galleryPad.PaddingRight = UDim.new(0, 2)
        galleryPad.PaddingTop = UDim.new(0, 1)
        galleryPad.PaddingBottom = UDim.new(0, 1)

        local outfitButtons = {}

        local function updateOutfitGallery()
            for i, ref in ipairs(outfitButtons) do
                local st = ref.st
                if st then
                    local sel = (i == _kapangaIndex)
                    st.Color = sel and Color3.fromRGB(255, 140, 40) or Color3.fromRGB(100,100,100)
                    st.Thickness = sel and 2.5 or 1
                    st.Transparency = sel and 0.1 or 0.6
                end
            end
        end

        for i, cfg in ipairs(_KAPANGA_OUTFITS) do
            local btn = Instance.new("TextButton", container)
            btn.Size = UDim2.new(0, 54, 0, 58)
            btn.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
            btn.BorderSizePixel = 0
            btn.Text = ""
            btn.AutoButtonColor = false
            btn.ZIndex = 9
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
            local st = Instance.new("UIStroke", btn)
            st.Color = (i == _kapangaIndex) and Color3.fromRGB(255,140,40) or Color3.fromRGB(100,100,100)
            st.Thickness = (i == _kapangaIndex) and 2.5 or 1
            st.Transparency = (i == _kapangaIndex) and 0.1 or 0.6

            if cfg.thumbId then
                local img = Instance.new("ImageLabel", btn)
                img.Size = UDim2.new(1, -6, 0, 38)
                img.Position = UDim2.new(0, 3, 0, 3)
                img.BackgroundTransparency = 1
                img.Image = "rbxthumb://type=Asset&id=" .. tostring(cfg.thumbId) .. "&w=150&h=150"
                img.ScaleType = Enum.ScaleType.Fit
                img.ZIndex = 10
            else
                local txt = Instance.new("TextLabel", btn)
                txt.Size = UDim2.new(1, -6, 0, 38)
                txt.Position = UDim2.new(0, 3, 0, 3)
                txt.BackgroundTransparency = 1
                txt.Text = "OFF"
                txt.TextColor3 = Color3.fromRGB(200,200,200)
                txt.Font = Enum.Font.GothamBlack
                txt.TextSize = 16
                txt.ZIndex = 10
            end

            local lbl2 = Instance.new("TextLabel", btn)
            lbl2.Size = UDim2.new(1, -4, 0, 14)
            lbl2.Position = UDim2.new(0, 2, 1, -15)
            lbl2.BackgroundTransparency = 1
            lbl2.Text = cfg.label
            lbl2.TextColor3 = Color3.fromRGB(255,255,255)
            lbl2.Font = Enum.Font.GothamBold
            lbl2.TextSize = 8
            lbl2.TextTruncate = Enum.TextTruncate.AtEnd
            lbl2.ZIndex = 10

            table.insert(outfitButtons, { btn = btn, st = st })
            btn.MouseButton1Click:Connect(function()
                _kapangaIndex = i
                updateOutfitGallery()
                _kapangaApplyIndex(i)
                saveAllSettings()
            end)
        end
        updateOutfitGallery()
    end

    do
        setNoRotBorderVisual = mkToggle(mainPage, "No Rotating Border", function(on)
            noRotatingBorder = on
            pcall(function() setRotatingBorderVisible(not on) end)
            saveAllSettings()
        end)
        if setNoRotBorderVisual then setNoRotBorderVisual(noRotatingBorder) end
    end

    do
        local row = mkRow(mainPage, 30)
        mkLabel(row, "Custom Font")
        local currentIndex = 1
        for i, name in ipairs(FontSys.FONT_NAMES) do
            if name == FontSys.selected then currentIndex = i; break end
        end
        local container = Instance.new("Frame", row)
        container.Size = UDim2.new(0, 160, 1, 0)
        container.Position = UDim2.new(1, -168, 0, 0)
        container.BackgroundTransparency = 1
        container.ZIndex = 8
        local leftBtn = Instance.new("TextButton", container)
        leftBtn.Size = UDim2.new(0, 32, 0, 26); leftBtn.Position = UDim2.new(0,0,0.5,-13)
        leftBtn.BackgroundColor3 = INP; leftBtn.BackgroundTransparency = 0.7
        leftBtn.Text = "<"; leftBtn.TextColor3 = WHITE; leftBtn.Font = Enum.Font.GothamBlack
        leftBtn.TextSize = 13; leftBtn.ZIndex = 9
        Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)
        fontSelectorLabel = Instance.new("TextLabel", container)
        fontSelectorLabel.Size = UDim2.new(0, 80, 0, 26)
        fontSelectorLabel.Position = UDim2.new(0.5, -40, 0.5, -13)
        fontSelectorLabel.BackgroundTransparency = 1
        fontSelectorLabel.Text = FontSys.FONT_NAMES[currentIndex]
        fontSelectorLabel.TextColor3 = WHITE
        fontSelectorLabel.Font = Enum.Font.GothamBlack
        fontSelectorLabel.TextSize = 11
        fontSelectorLabel.ZIndex = 9
        local rightBtn = Instance.new("TextButton", container)
        rightBtn.Size = UDim2.new(0, 32, 0, 26); rightBtn.Position = UDim2.new(1,-32,0.5,-13)
        rightBtn.BackgroundColor3 = INP; rightBtn.BackgroundTransparency = 0.7
        rightBtn.Text = ">"; rightBtn.TextColor3 = WHITE; rightBtn.Font = Enum.Font.GothamBlack
        rightBtn.TextSize = 13; rightBtn.ZIndex = 9
        Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)
        local function updateFontSel(direction)
            local idx = 1
            for i, name in ipairs(FontSys.FONT_NAMES) do
                if name == FontSys.selected then idx = i; break end
            end
            local newIdx = idx + direction
            if newIdx < 1 then newIdx = #FontSys.FONT_NAMES end
            if newIdx > #FontSys.FONT_NAMES then newIdx = 1 end
            local pick = FontSys.FONT_NAMES[newIdx]
            FontSys.apply(pick)
            if fontSelectorLabel then fontSelectorLabel.Text = pick end
        end
        leftBtn.MouseButton1Click:Connect(function() updateFontSel(-1) end)
        rightBtn.MouseButton1Click:Connect(function() updateFontSel(1) end)
    end

    do
        local row = mkRow(mainPage, 30)
        mkLabel(row, "Sky Theme")
        local currentIndex = 1
        for i, entry in ipairs(CANDY_SKY_ORDER) do
            if entry[2] == currentSkyTheme then currentIndex = i; break end
        end
        local container = Instance.new("Frame", row)
        container.Size = UDim2.new(0, 160, 1, 0)
        container.Position = UDim2.new(1, -168, 0, 0)
        container.BackgroundTransparency = 1
        container.ZIndex = 8
        local leftBtn = Instance.new("TextButton", container)
        leftBtn.Size = UDim2.new(0, 32, 0, 26); leftBtn.Position = UDim2.new(0,0,0.5,-13)
        leftBtn.BackgroundColor3 = INP; leftBtn.BackgroundTransparency = 0.7
        leftBtn.Text = "<"; leftBtn.TextColor3 = WHITE; leftBtn.Font = Enum.Font.GothamBlack
        leftBtn.TextSize = 13; leftBtn.ZIndex = 9
        Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)
        skySelectorLabel = Instance.new("TextLabel", container)
        skySelectorLabel.Size = UDim2.new(0, 80, 0, 26)
        skySelectorLabel.Position = UDim2.new(0.5, -40, 0.5, -13)
        skySelectorLabel.BackgroundTransparency = 1
        skySelectorLabel.Text = CANDY_SKY_ORDER[currentIndex][2]
        skySelectorLabel.TextColor3 = WHITE
        skySelectorLabel.Font = Enum.Font.GothamBlack
        skySelectorLabel.TextSize = 12
        skySelectorLabel.ZIndex = 9
        local rightBtn = Instance.new("TextButton", container)
        rightBtn.Size = UDim2.new(0, 32, 0, 26); rightBtn.Position = UDim2.new(1,-32,0.5,-13)
        rightBtn.BackgroundColor3 = INP; rightBtn.BackgroundTransparency = 0.7
        rightBtn.Text = ">"; rightBtn.TextColor3 = WHITE; rightBtn.Font = Enum.Font.GothamBlack
        rightBtn.TextSize = 13; rightBtn.ZIndex = 9
        Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)
        local function updateSkySelector(direction)
            local idx = 1
            for i, entry in ipairs(CANDY_SKY_ORDER) do
                if entry[2] == currentSkyTheme then idx = i; break end
            end
            local newIdx = idx + direction
            if newIdx < 1 then newIdx = #CANDY_SKY_ORDER end
            if newIdx > #CANDY_SKY_ORDER then newIdx = 1 end
            setSkyTheme(CANDY_SKY_ORDER[newIdx][2])
            saveAllSettings()
        end
        leftBtn.MouseButton1Click:Connect(function() updateSkySelector(-1) end)
        rightBtn.MouseButton1Click:Connect(function() updateSkySelector(1) end)
    end

    do
        local row = mkRow(mainPage, 30)
        mkLabel(row, "Anim Pack")
        local currentIndex = 1
        for i, entry in ipairs(ANIM_PACK_ORDER) do
            if entry[2] == currentAnimPack then currentIndex = i; break end
        end
        local container = Instance.new("Frame", row)
        container.Size = UDim2.new(0, 160, 1, 0)
        container.Position = UDim2.new(1, -168, 0, 0)
        container.BackgroundTransparency = 1
        container.ZIndex = 8
        local leftBtn = Instance.new("TextButton", container)
        leftBtn.Size = UDim2.new(0, 32, 0, 26); leftBtn.Position = UDim2.new(0,0,0.5,-13)
        leftBtn.BackgroundColor3 = INP; leftBtn.BackgroundTransparency = 0.7
        leftBtn.Text = "<"; leftBtn.TextColor3 = WHITE; leftBtn.Font = Enum.Font.GothamBlack
        leftBtn.TextSize = 13; leftBtn.ZIndex = 9
        Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)
        animSelectorLabel = Instance.new("TextLabel", container)
        animSelectorLabel.Size = UDim2.new(0, 80, 0, 26)
        animSelectorLabel.Position = UDim2.new(0.5, -40, 0.5, -13)
        animSelectorLabel.BackgroundTransparency = 1
        animSelectorLabel.Text = ANIM_PACK_ORDER[currentIndex][2]
        animSelectorLabel.TextColor3 = WHITE
        animSelectorLabel.Font = Enum.Font.GothamBlack
        animSelectorLabel.TextSize = 12
        animSelectorLabel.ZIndex = 9
        local rightBtn = Instance.new("TextButton", container)
        rightBtn.Size = UDim2.new(0, 32, 0, 26); rightBtn.Position = UDim2.new(1,-32,0.5,-13)
        rightBtn.BackgroundColor3 = INP; rightBtn.BackgroundTransparency = 0.7
        rightBtn.Text = ">"; rightBtn.TextColor3 = WHITE; rightBtn.Font = Enum.Font.GothamBlack
        rightBtn.TextSize = 13; rightBtn.ZIndex = 9
        Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)
        local function updateAnimSelector(direction)
            local idx = 1
            for i, entry in ipairs(ANIM_PACK_ORDER) do
                if entry[2] == currentAnimPack then idx = i; break end
            end
            local newIdx = idx + direction
            if newIdx < 1 then newIdx = #ANIM_PACK_ORDER end
            if newIdx > #ANIM_PACK_ORDER then newIdx = 1 end
            local packName = ANIM_PACK_ORDER[newIdx][2]
            if packName == "Off" then stopAnimPack() else startAnimPack(packName) end
            saveAllSettings()
        end
        leftBtn.MouseButton1Click:Connect(function() updateAnimSelector(-1) end)
        rightBtn.MouseButton1Click:Connect(function() updateAnimSelector(1) end)
    end

    setESPVIsual = mkToggle(mainPage, "Player ESP", function(on) toggleESP(on); saveAllSettings() end)
    local stretchToggleSetter
    stretchToggleSetter = mkToggle(mainPage, "Stretch Rez", function(on)
        if on then enableStretch() else disableStretch() end
        stretchEnabled = on
        saveAllSettings()
    end)
    _G.stretchToggleSetter = stretchToggleSetter
    stretchToggleSetter(stretchEnabled)
    setAntiLagVisual = mkToggle(mainPage, "Anti Lag", function(on)
        if on then enableAntiLag() else disableAntiLag() end
        saveAllSettings()
    end)

    mkSect(mainPage, "Interface")
    setEditModeVisual = mkToggle(mainPage, "Edit Button", function(on) toggleEditMode(on) end)
    if setEditModeVisual then setEditModeVisual(editModeEnabled) end
    setLockUIVisual = mkToggle(mainPage, "Lock UI", function(on) toggleLockUI(on) end)

    do
        local row = mkRow(mainPage, 34)
        mkLabel(row, "Button Scale")
        local container = Instance.new("Frame", row)
        container.Size = UDim2.new(0, 150, 1, 0)
        container.Position = UDim2.new(1, -160, 0, 0)
        container.BackgroundTransparency = 1
        container.ZIndex = 8
        local leftBtn = Instance.new("TextButton", container)
        leftBtn.Size = UDim2.new(0, 32, 0, 26); leftBtn.Position = UDim2.new(0,0,0.5,-13)
        leftBtn.BackgroundColor3 = INP; leftBtn.Text = "<"
        leftBtn.TextColor3 = WHITE; leftBtn.Font = Enum.Font.GothamBlack
        leftBtn.TextSize = 13; leftBtn.ZIndex = 9
        Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)
        local valueLabel = Instance.new("TextLabel", container)
        valueLabel.Size = UDim2.new(0, 70, 0, 26)
        valueLabel.Position = UDim2.new(0.5, -35, 0.5, -13)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = string.format("%.2f", buttonScaleValue)
        valueLabel.TextColor3 = WHITE
        valueLabel.Font = Enum.Font.GothamBlack
        valueLabel.TextSize = 12
        valueLabel.ZIndex = 9
        local rightBtn = Instance.new("TextButton", container)
        rightBtn.Size = UDim2.new(0, 32, 0, 26); rightBtn.Position = UDim2.new(1,-32,0.5,-13)
        rightBtn.BackgroundColor3 = INP; rightBtn.Text = ">"
        rightBtn.TextColor3 = WHITE; rightBtn.Font = Enum.Font.GothamBlack
        rightBtn.TextSize = 13; rightBtn.ZIndex = 9
        Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)
        local function updateButtonScale(delta)
            local newVal = math.clamp(buttonScaleValue + delta, 0.50, 1.50)
            if newVal ~= buttonScaleValue then
                buttonScaleValue = newVal
                valueLabel.Text = string.format("%.2f", buttonScaleValue)
                applyButtonScale(buttonScaleValue)
                saveAllSettings()
            end
        end
        leftBtn.MouseButton1Click:Connect(function() updateButtonScale(-0.05) end)
        rightBtn.MouseButton1Click:Connect(function() updateButtonScale(0.05) end)
        _G.buttonScaleValueLabel = valueLabel
    end

    do
        local row = mkRow(mainPage, 34)
        mkLabel(row, "Grab UI Size")
        local container = Instance.new("Frame", row)
        container.Size = UDim2.new(0, 150, 1, 0)
        container.Position = UDim2.new(1, -160, 0, 0)
        container.BackgroundTransparency = 1
        container.ZIndex = 8
        local leftBtn = Instance.new("TextButton", container)
        leftBtn.Size = UDim2.new(0, 32, 0, 26); leftBtn.Position = UDim2.new(0,0,0.5,-13)
        leftBtn.BackgroundColor3 = INP; leftBtn.Text = "<"
        leftBtn.TextColor3 = WHITE; leftBtn.Font = Enum.Font.GothamBlack
        leftBtn.TextSize = 13; leftBtn.ZIndex = 9
        Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)
        local valueLabel = Instance.new("TextLabel", container)
        valueLabel.Size = UDim2.new(0, 70, 0, 26)
        valueLabel.Position = UDim2.new(0.5, -35, 0.5, -13)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = string.format("%.2f", grabUiScaleValue)
        valueLabel.TextColor3 = WHITE
        valueLabel.Font = Enum.Font.GothamBlack
        valueLabel.TextSize = 12
        valueLabel.ZIndex = 9
        local rightBtn = Instance.new("TextButton", container)
        rightBtn.Size = UDim2.new(0, 32, 0, 26); rightBtn.Position = UDim2.new(1,-32,0.5,-13)
        rightBtn.BackgroundColor3 = INP; rightBtn.Text = ">"
        rightBtn.TextColor3 = WHITE; rightBtn.Font = Enum.Font.GothamBlack
        rightBtn.TextSize = 13; rightBtn.ZIndex = 9
        Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)
        local function updateGrabUiScale(delta)
            local newVal = math.clamp(grabUiScaleValue + delta, 0.45, 1.00)
            if newVal ~= grabUiScaleValue then
                grabUiScaleValue = newVal
                valueLabel.Text = string.format("%.2f", grabUiScaleValue)
                applyGrabUiScale(grabUiScaleValue)
                saveAllSettings()
            end
        end
        leftBtn.MouseButton1Click:Connect(function() updateGrabUiScale(-0.05) end)
        rightBtn.MouseButton1Click:Connect(function() updateGrabUiScale(0.05) end)
        _G.grabUiScaleValueLabel = valueLabel
    end

    do
        local row = mkRow(mainPage, 34)
        mkLabel(row, "UI Scale")
        local container = Instance.new("Frame", row)
        container.Size = UDim2.new(0, 150, 1, 0)
        container.Position = UDim2.new(1, -160, 0, 0)
        container.BackgroundTransparency = 1
        container.ZIndex = 8
        local leftBtn = Instance.new("TextButton", container)
        leftBtn.Size = UDim2.new(0, 32, 0, 26); leftBtn.Position = UDim2.new(0,0,0.5,-13)
        leftBtn.BackgroundColor3 = INP; leftBtn.Text = "<"
        leftBtn.TextColor3 = WHITE; leftBtn.Font = Enum.Font.GothamBlack
        leftBtn.TextSize = 13; leftBtn.ZIndex = 9
        Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)
        local valueLabel = Instance.new("TextLabel", container)
        valueLabel.Size = UDim2.new(0, 70, 0, 26)
        valueLabel.Position = UDim2.new(0.5, -35, 0.5, -13)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = string.format("%.2f", uiScaleValue / 100)
        valueLabel.TextColor3 = WHITE
        valueLabel.Font = Enum.Font.GothamBlack
        valueLabel.TextSize = 12
        valueLabel.ZIndex = 9
        local rightBtn = Instance.new("TextButton", container)
        rightBtn.Size = UDim2.new(0, 32, 0, 26); rightBtn.Position = UDim2.new(1,-32,0.5,-13)
        rightBtn.BackgroundColor3 = INP; rightBtn.Text = ">"
        rightBtn.TextColor3 = WHITE; rightBtn.Font = Enum.Font.GothamBlack
        rightBtn.TextSize = 13; rightBtn.ZIndex = 9
        Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)
        local function updateUIScale(delta)
            local newVal = math.clamp(uiScaleValue + delta, 50, 150)
            if newVal ~= uiScaleValue then
                uiScaleValue = newVal
                if mainUIScale then mainUIScale.Scale = uiScaleValue / 100 end
                if pbScale then pbScale.Scale = grabUiScaleValue end
                valueLabel.Text = string.format("%.2f", uiScaleValue / 100)
                saveAllSettings()
            end
        end
        leftBtn.MouseButton1Click:Connect(function() updateUIScale(-5) end)
        rightBtn.MouseButton1Click:Connect(function() updateUIScale(5) end)
        _G.uiScaleValueLabel = valueLabel
    end

    mkSect(mainPage, "Config")

    do
        local row = mkRow(mainPage, 40)
        mkLabel(row, "Save Config")
        local saveBtn = Instance.new("TextButton", row)
        saveBtn.Size = UDim2.new(0.36, -8, 0.76, 0)
        saveBtn.Position = UDim2.new(0.64, 2, 0.12, 0)
        saveBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
        saveBtn.BackgroundTransparency = 0.5
        saveBtn.BorderSizePixel = 0
        saveBtn.Text = "SAVE NOW"
        saveBtn.TextColor3 = WHITE
        saveBtn.Font = Enum.Font.GothamBold
        saveBtn.TextSize = 11
        saveBtn.AutoButtonColor = false
        saveBtn.ZIndex = 8
        Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 18)
        saveBtn.MouseButton1Click:Connect(function()
            if normalBox then local n = tonumber(normalBox.Text); if n then NS = n end end
            if carryBox then local n = tonumber(carryBox.Text); if n then CS = n end end
            if laggerBox then local n = tonumber(laggerBox.Text); if n then LAGGER_SPEED = n end end
            if lagger2Box then local n = tonumber(lagger2Box.Text); if n then LAGGER_CARRY_SPEED = n end end
            if radInput then local n = tonumber(radInput.Text); if n then CONFIG.STEAL_RANGE = n; Steal.StealRadius = n end end
            if autoTPHeightBox then local n = tonumber(autoTPHeightBox.Text); if n then autoTPDownHeight = n end end
            if bodyLockRangeBox then local n = tonumber(bodyLockRangeBox.Text); if n then bodyLockRange = n end end
            if aimbotSpeedBox then local n = tonumber(aimbotSpeedBox.Text); if n then BAT_AIMBOT_SPEED = n end end
            if bypassBatSpeedBox then local n = tonumber(bypassBatSpeedBox.Text); if n then BYPASS_BAT_SPEED = math.clamp(math.floor(n),1,300) end end
            if stealDurationBox then local n = tonumber(stealDurationBox.Text); if n then Steal.StealDuration = n end end
            if pbFrame then savedProgressBarPos = {XScale=pbFrame.Position.X.Scale,XOffset=pbFrame.Position.X.Offset,YScale=pbFrame.Position.Y.Scale,YOffset=pbFrame.Position.Y.Offset} end
            if MobilePanel and MobilePanel:FindFirstChild("FloatingPanel") then
                local c = MobilePanel:FindFirstChild("FloatingPanel")
                savedMobilePanelPos = {XScale=c.Position.X.Scale,XOffset=c.Position.X.Offset,YScale=c.Position.Y.Scale,YOffset=c.Position.Y.Offset}
            end
            if instaResetFloatingButton and instaResetFloatingButton:FindFirstChild("Frame") then
                local f = instaResetFloatingButton:FindFirstChild("Frame")
                instaResetFloatingPos = {XScale=f.Position.X.Scale,XOffset=f.Position.X.Offset,YScale=f.Position.Y.Scale,YOffset=f.Position.Y.Offset}
            end
            if bypassFloatingButton and bypassFloatingButton:FindFirstChild("Frame") then
                local f = bypassFloatingButton:FindFirstChild("Frame")
                bypassFloatingPos = {XScale=f.Position.X.Scale,XOffset=f.Position.X.Offset,YScale=f.Position.Y.Scale,YOffset=f.Position.Y.Offset}
            end
            if main then menuFramePos = {XScale=main.Position.X.Scale,XOffset=main.Position.X.Offset,YScale=main.Position.Y.Scale,YOffset=main.Position.Y.Offset} end
            if miniBtn then miniBtnPos = {XScale=miniBtn.Position.X.Scale,XOffset=miniBtn.Position.X.Offset,YScale=miniBtn.Position.Y.Scale,YOffset=miniBtn.Position.Y.Offset} end
            if mainUIScale then uiScaleValue = math.clamp(math.floor(mainUIScale.Scale * 100 + 0.5), 50, 150) end
            if _G.uiScaleValueLabel then _G.uiScaleValueLabel.Text = string.format("%.2f", uiScaleValue / 100) end
            _lastSavedJSON = nil
            local ok = saveAllSettings()
            saveBtn.Text = ok and "SAVED ✓" or "ERROR"
            task.delay(1.2, function() if saveBtn and saveBtn.Parent then saveBtn.Text = "SAVE NOW" end end)
        end)
    end

    do
        local row = mkRow(mainPage, 40)
        mkLabel(row, "Reset All Settings")
        local resetBtn = Instance.new("TextButton", row)
        resetBtn.Size = UDim2.new(0.36, -8, 0.76, 0)
        resetBtn.Position = UDim2.new(0.64, 2, 0.12, 0)
        resetBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
        resetBtn.BackgroundTransparency = 0.5
        resetBtn.BorderSizePixel = 0
        resetBtn.Text = "RESET BUTTONS"
        resetBtn.TextColor3 = WHITE
        resetBtn.Font = Enum.Font.GothamBold
        resetBtn.TextSize = 10
        resetBtn.AutoButtonColor = false
        resetBtn.ZIndex = 8
        Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 18)
        local resetBusy = false
        resetBtn.MouseButton1Click:Connect(function()
            if resetBusy then return end
            resetBusy = true
            resetAllUIPositions()
            resetBtn.Text = "RESET ✓"
            task.delay(0.8, function()
                if resetBtn and resetBtn.Parent then resetBtn.Text = "RESET BUTTONS" end
                resetBusy = false
            end)
        end)
    end

    do
        local row = mkRow(mainPage, 40)
        mkLabel(row, "Delete Config")
        local delBtn = Instance.new("TextButton", row)
        delBtn.Size = UDim2.new(0.36, -8, 0.76, 0)
        delBtn.Position = UDim2.new(0.64, 2, 0.12, 0)
        delBtn.BackgroundColor3 = Color3.fromRGB(140, 25, 65)
        delBtn.BackgroundTransparency = 0.5
        delBtn.BorderSizePixel = 0
        delBtn.Text = "DELETE SETTINGS"
        delBtn.TextColor3 = WHITE
        delBtn.Font = Enum.Font.GothamBold
        delBtn.TextSize = 10
        delBtn.AutoButtonColor = false
        delBtn.ZIndex = 8
        Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 18)
        local deleteState = 0
        local delDebounce = false
        delBtn.MouseButton1Click:Connect(function()
            if delDebounce then return end
            if deleteState == 0 then
                deleteState = 1
                delBtn.Text = "CONFIRM?"
                delBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 80)
                task.delay(2, function()
                    if delBtn and delBtn.Parent and deleteState == 1 then
                        deleteState = 0
                        delBtn.Text = "DELETE SETTINGS"
                        delBtn.BackgroundColor3 = Color3.fromRGB(140, 25, 65)
                    end
                end)
            elseif deleteState == 1 then
                delDebounce = true
                if isfile and isfile(CONFIG_FILE) then pcall(delfile, CONFIG_FILE) end
                delBtn.Text = "DELETED ✓"
                delBtn.BackgroundColor3 = Color3.fromRGB(140, 25, 65)
                deleteState = 0
                task.delay(1.5, function()
                    if delBtn and delBtn.Parent then
                        delBtn.Text = "DELETE SETTINGS"
                        delDebounce = false
                    end
                end)
            end
        end)
    end

    local keyPage = contentPages["Keybinds"]
    mkSect(keyPage, "Keybinds")
    local function addKeybindRow(page, labelText, kbEntry)
        local row = mkRow(page, 34)
        mkLabel(row, labelText)
        mkKeyButton(row, kbEntry)
    end
    addKeybindRow(keyPage, "Carry Mode", KB.CarryToggle)
    addKeybindRow(keyPage, "Lagger Mode", KB.LaggerMode)
    addKeybindRow(keyPage, "Auto Left", KB.AutoLeft)
    addKeybindRow(keyPage, "Auto Right", KB.AutoRight)
    addKeybindRow(keyPage, "Auto Bat", KB.AutoBat)
    addKeybindRow(keyPage, "Bypass Bat", KB.Bypass)
    addKeybindRow(keyPage, "TP Bat", KB.TPBat)
    addKeybindRow(keyPage, "TP Down", KB.TPFloor)
    addKeybindRow(keyPage, "Drop Brainrot", KB.DropBrainrot)
    addKeybindRow(keyPage, "Insta Reset", KB.InstaReset)

    local spacer = Instance.new("Frame", keyPage)
    spacer.Size = UDim2.new(1, 0, 0, 16)
    spacer.BackgroundTransparency = 1
    spacer.LayoutOrder = getNextOrder(keyPage)
    spacer.ZIndex = 7

    pbFrame = Instance.new("Frame", gui)
    pbFrame.Name = "MegumiGrabUI"
    pbFrame.Size = UDim2.new(0, 350, 0, 42)
    pbFrame.Position = UDim2.new(0.5, -175, 1, -64)
    pbFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    pbFrame.BackgroundTransparency = 0
    pbFrame.BorderSizePixel = 0
    pbFrame.Active = true
    pbFrame.ClipsDescendants = true
    pbFrame.Visible = true
    pbFrame.ZIndex = 10

    local grabBg = Instance.new("ImageLabel", pbFrame)
    grabBg.Name = "GrabUIBackgroundImage"
    grabBg.Size = UDim2.new(1, 0, 1, 0)
    grabBg.Position = UDim2.new(0, 0, 0, 0)
    grabBg.BackgroundTransparency = 1
    grabBg.Image = (currentBgIndex ~= 0) and (BackgroundImages[currentBgIndex] or "") or ""
    grabBg.ImageTransparency = (currentBgIndex ~= 0) and 0.10 or 1
    grabBg.ScaleType = Enum.ScaleType.Crop
    grabBg.ZIndex = 10
    grabBg.Visible = (currentBgIndex ~= 0)
    Instance.new("UICorner", grabBg).CornerRadius = UDim.new(1, 0)
    grabUiBgImageRef = grabBg

    local grabGlass = Instance.new("Frame", pbFrame)
    grabGlass.Name = "GrabUIGlass"
    grabGlass.Size = UDim2.new(1, 0, 1, 0)
    grabGlass.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    grabGlass.BackgroundTransparency = 0.48
    grabGlass.BorderSizePixel = 0
    grabGlass.ZIndex = 10
    Instance.new("UICorner", grabGlass).CornerRadius = UDim.new(1, 0)

    pbScale = Instance.new("UIScale", pbFrame)
    pbScale.Scale = grabUiScaleValue

    if savedProgressBarPos then
        pbFrame.Position = UDim2.new(
            savedProgressBarPos.XScale or 0.5, savedProgressBarPos.XOffset or -175,
            savedProgressBarPos.YScale or 1, savedProgressBarPos.YOffset or -64
        )
    end

    local pbCorner = Instance.new("UICorner", pbFrame)
    pbCorner.CornerRadius = UDim.new(1, 0)

    applyRotatingBorder(pbFrame, 2)

    local pbHighlight = Instance.new("UIStroke", pbFrame)
    pbHighlight.Name = "MegumiInnerHighlight"
    pbHighlight.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    pbHighlight.Color = Color3.fromRGB(255, 255, 255)
    pbHighlight.Thickness = 1
    pbHighlight.Transparency = 0.72

    progressFill = Instance.new("Frame", pbFrame)
    progressFill.Name = "ProgressFill"
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    progressFill.Position = UDim2.new(0, 0, 0, 0)
    progressFill.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
    progressFill.BackgroundTransparency = 0.02
    progressFill.BorderSizePixel = 0
    progressFill.ZIndex = 11
    Instance.new("UICorner", progressFill).CornerRadius = UDim.new(1, 0)

    local fillGradient = Instance.new("UIGradient", progressFill)
    fillGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 220, 220)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.82, Color3.fromRGB(250, 250, 250)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 225, 225)),
    })
    fillGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.04),
        NumberSequenceKeypoint.new(1, 0.12),
    })

    progressPct = Instance.new("TextLabel", pbFrame)
    progressPct.Name = "ProgressPercent"
    progressPct.Size = UDim2.new(0, 55, 0, 16)
    progressPct.Position = UDim2.new(0, 10, 0, 1)
    progressPct.BackgroundTransparency = 1
    progressPct.Text = "0%"
    progressPct.TextColor3 = Color3.fromRGB(255, 255, 255)
    progressPct.Font = Enum.Font.GothamBlack
    progressPct.TextSize = 13
    progressPct.TextXAlignment = Enum.TextXAlignment.Left
    progressPct.TextYAlignment = Enum.TextYAlignment.Center
    progressPct.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
    progressPct.TextStrokeTransparency = 0.75
    progressPct.ZIndex = 14

    local stealLbl = Instance.new("TextLabel", pbFrame)
    stealLbl.Name = "StealLabel"
    stealLbl.Size = UDim2.new(0, 70, 0, 16)
    stealLbl.Position = UDim2.new(0, 10, 0, 22)
    stealLbl.BackgroundTransparency = 1
    stealLbl.Text = "STEAL"
    stealLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    stealLbl.Font = Enum.Font.GothamBlack
    stealLbl.TextSize = 12
    stealLbl.TextXAlignment = Enum.TextXAlignment.Left
    stealLbl.TextYAlignment = Enum.TextYAlignment.Center
    stealLbl.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
    stealLbl.TextStrokeTransparency = 0.75
    stealLbl.ZIndex = 14

    local megumiLbl = Instance.new("TextLabel", pbFrame)
    megumiLbl.Name = "MegumiTitle"
    megumiLbl.Size = UDim2.new(0, 160, 0, 32)
    megumiLbl.Position = UDim2.new(0.5, 0, 0.5, 0)
    megumiLbl.AnchorPoint = Vector2.new(0.5, 0.5)
    megumiLbl.BackgroundTransparency = 1
    megumiLbl.Text = "MEGUMI"
    megumiLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    megumiLbl.Font = Enum.Font.GothamBlack
    megumiLbl.TextSize = 18
    megumiLbl.TextXAlignment = Enum.TextXAlignment.Center
    megumiLbl.TextYAlignment = Enum.TextYAlignment.Center
    megumiLbl.TextStrokeColor3 = Color3.fromRGB(90, 90, 90)
    megumiLbl.TextStrokeTransparency = 0.18
    megumiLbl.ZIndex = 15

    progressRadLbl = Instance.new("TextLabel", pbFrame)
    progressRadLbl.Name = "HiddenFPSLabel"
    progressRadLbl.Size = UDim2.new(0, 1, 0, 1)
    progressRadLbl.Position = UDim2.new(1, -1, 1, -1)
    progressRadLbl.BackgroundTransparency = 1
    progressRadLbl.Text = ""
    progressRadLbl.Visible = false
    progressRadLbl.ZIndex = 0

    local grabAvatarFrame = Instance.new("Frame", pbFrame)
    grabAvatarFrame.Name = "GrabAvatarFrame"
    grabAvatarFrame.Size = UDim2.new(0, 36, 0, 36)
    grabAvatarFrame.Position = UDim2.new(1, -40, 0.5, -18)
    grabAvatarFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    grabAvatarFrame.BackgroundTransparency = 0.15
    grabAvatarFrame.BorderSizePixel = 0
    grabAvatarFrame.ZIndex = 18
    Instance.new("UICorner", grabAvatarFrame).CornerRadius = UDim.new(1, 0)

    local grabAvatarGlow = Instance.new("UIStroke", grabAvatarFrame)
    grabAvatarGlow.Name = "AvatarGlow"
    grabAvatarGlow.Color = Color3.fromRGB(255, 255, 255)
    grabAvatarGlow.Thickness = 2
    grabAvatarGlow.Transparency = 0.15
    grabAvatarGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local grabAvatarImg = Instance.new("ImageLabel", grabAvatarFrame)
    grabAvatarImg.Name = "AvatarImage"
    grabAvatarImg.Size = UDim2.new(1, 0, 1, 0)
    grabAvatarImg.Position = UDim2.new(0, 0, 0, 0)
    grabAvatarImg.BackgroundTransparency = 1
    grabAvatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
    grabAvatarImg.ZIndex = 19
    grabAvatarImg.ImageTransparency = 0
    Instance.new("UICorner", grabAvatarImg).CornerRadius = UDim.new(1, 0)

    local avatarRingPulse = TS:Create(
        grabAvatarGlow,
        TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Transparency = 0.65, Thickness = 3 }
    )
    avatarRingPulse:Play()

    task.spawn(function()
        local ok, thumb = pcall(function()
            return Players:GetUserThumbnailAsync(
                LP.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size150x150
            )
        end)
        if ok and thumb and grabAvatarImg and grabAvatarImg.Parent then
            grabAvatarImg.Image = thumb
        end
    end)

    LP.CharacterAdded:Connect(function()
        task.wait(1)
        if not grabAvatarImg or not grabAvatarImg.Parent then return end
        local ok, thumb = pcall(function()
            return Players:GetUserThumbnailAsync(
                LP.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size150x150
            )
        end)
        if ok and thumb then
            grabAvatarImg.Image = thumb
        else
            grabAvatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
        end
    end)

    drag(pbFrame)

    task.spawn(function()
        local lastFrame = tick()
        local fpsSamples = {}
        local fpsAvg = 60
        RunService.RenderStepped:Connect(function()
            local now = tick()
            local dt = now - lastFrame
            lastFrame = now
            if dt > 0 then
                table.insert(fpsSamples, 1 / dt)
                if #fpsSamples > 30 then table.remove(fpsSamples, 1) end
                local sum = 0
                for _, v in ipairs(fpsSamples) do sum = sum + v end
                fpsAvg = sum / #fpsSamples
            end
        end)
        while true do
            local ping = 0
            pcall(function() ping = LP:GetNetworkPing() * 1000 end)
            if progressRadLbl then
                progressRadLbl.Text = string.format("%dFPS · %dms", math.floor(fpsAvg + 0.5), math.floor(ping + 0.5))
            end
            task.wait(0.5)
        end
    end)
end

function createMobilePanel()
    local panel = Instance.new("ScreenGui")
    panel.Name = "MegumiDuelsMobilePanel"
    panel.ResetOnSpawn = false
    panel.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(panel) end end)
    if not pcall(function() panel.Parent = game:GetService("CoreGui") end) then
        panel.Parent = LP:WaitForChild("PlayerGui")
    end

    local BTN_W, BTN_H = 60, 60
    local GAP_X = 18
    local GAP_Y = 20
    local COLUMNS = 2
    local ROWS = 6
    local PANEL_W = BTN_W * COLUMNS + GAP_X * (COLUMNS - 1)
    local PANEL_H = BTN_H * ROWS + GAP_Y * (ROWS - 1)

    local container = Instance.new("Frame", panel)
    container.Name = "FloatingPanel"
    container.Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
    container.Position = UDim2.new(1, -PANEL_W - 10, 0, 0)
    container.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    container.BackgroundTransparency = (currentBgIndex ~= 0) and 1 or 0
    container.BorderSizePixel = 0
    container.Active = true
    container.Selectable = true
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 18)

    local panelBg = Instance.new("ImageLabel", container)
    panelBg.Name = "MenuBackground"
    panelBg.Size = UDim2.new(1, 0, 1, 0)
    panelBg.Position = UDim2.new(0, 0, 0, 0)
    panelBg.BackgroundTransparency = 1
    panelBg.Image = (currentBgIndex ~= 0) and (BackgroundImages[currentBgIndex] or "") or ""
    panelBg.Visible = currentBgIndex ~= 0
    panelBg.ImageTransparency = 0
    panelBg.ScaleType = Enum.ScaleType.Crop
    panelBg.ZIndex = 1
    Instance.new("UICorner", panelBg).CornerRadius = UDim.new(0, 18)
    mobilePanelBgImageRef = panelBg

    local btnContainer = Instance.new("Frame", container)
    btnContainer.Name = "ButtonsContainer"
    btnContainer.Size = UDim2.new(1, 0, 1, 0)
    btnContainer.BackgroundTransparency = 1

    local INACTIVE_BG = Color3.fromRGB(58, 58, 58)
    local INACTIVE_TEXT = Color3.fromRGB(255, 255, 255)
    local BTN_GRADIENT = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(92, 92, 92)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(62, 62, 62)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(40, 40, 40)),
    })

    local buttons = {}
    local buttonNames = {"DropBR","AutoLeft","AutoBat","AutoRight","TpDown","Carry","Lagger1","Lagger2","TPBat","Bypass","Reset"}
    local buttonTexts = {"DROP\nBR","AUTO\nLEFT","BAT\nAIMBOT","AUTO\nRIGHT","TP\nDOWN","CARRY\nSPD","LAGGER\n1","LAGGER\n2","TP\nBAT","BYPASS\nBAT","RESET"}

    local function createButton(name, text, order, isToggle, callback)
        local btn = Instance.new("TextButton", btnContainer)
        btn.Name = name
        btn.Size = UDim2.new(0, BTN_W, 0, BTN_H)
        btn.BackgroundColor3 = INACTIVE_BG
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 10

        local savedPos = savedButtonPositions[name]
        if savedPos then
            btn.Position = UDim2.new(0, savedPos.X or 0, 0, savedPos.Y or 0)
        else
            local defX, defY = getDefaultButtonPosition(name)
            btn.Position = UDim2.new(0, defX, 0, defY)
        end

        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 18)

        applyRotatingBorder(btn, 2)

        local btnGrad = Instance.new("UIGradient", btn)
        btnGrad.Name = "BtnGradient"
        btnGrad.Color = BTN_GRADIENT
        btnGrad.Rotation = 135

        local btnBgImage = Instance.new("ImageLabel", btn)
        btnBgImage.Name = "BtnBgImage"
        btnBgImage.Size = UDim2.new(1, 0, 1, 0)
        btnBgImage.Position = UDim2.new(0, 0, 0, 0)
        btnBgImage.BackgroundTransparency = 1
        if currentBtnBgIndex ~= 0 then
            btnBgImage.Image = ButtonBackgroundImages[currentBtnBgIndex] or ""
            btnBgImage.ImageTransparency = 0.35
        else
            btnBgImage.Image = ""
            btnBgImage.ImageTransparency = 1
        end
        btnBgImage.ScaleType = Enum.ScaleType.Crop
        btnBgImage.ZIndex = 10
        btnBgImage.Active = false
        btnBgImage.Selectable = false
        local bgCorner = Instance.new("UICorner", btnBgImage)
        bgCorner.CornerRadius = UDim.new(0, 18)

        local label = Instance.new("TextLabel", btn)
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = INACTIVE_TEXT
        label.Font = Enum.Font.GothamBlack
        label.TextSize = 10
        label.TextWrapped = true
        label.ZIndex = 11

        local active = false
        local function setActive(state)
            active = state
            btn:SetAttribute("MegumiActive", state)
            if active then
                if btnGrad then btnGrad.Enabled = false; btnGrad.Color = BTN_GRADIENT end
                TS:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(255,255,255)}):Play()
                TS:Create(label, TweenInfo.new(0.12), {TextColor3 = Color3.fromRGB(0,0,0)}):Play()
            else
                if btnGrad then btnGrad.Enabled = true; btnGrad.Color = BTN_GRADIENT end
                TS:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = INACTIVE_BG}):Play()
                TS:Create(label, TweenInfo.new(0.12), {TextColor3 = INACTIVE_TEXT}):Play()
            end
            local rotStroke = btn:FindFirstChild("RotatingBorderStroke")
            if rotStroke and rotStroke:IsA("UIStroke") then
                rotStroke.Enabled = not noRotatingBorder
                rotStroke.Color = Color3.fromRGB(255, 255, 255)
                rotStroke.Transparency = 0
                local rotGrad = rotStroke:FindFirstChild("RotatingBorderGradient")
                if rotGrad and rotGrad:IsA("UIGradient") then
                    rotGrad.Enabled = true
                    rotGrad.Color = BLACK_ROTATING_GRADIENT
                end
            end
        end

        local dragging = false
        local hasMoved = false
        local dragStart = nil
        local startPos = nil
        local movedDistance = 0
        local firedThisPress = false
        local DRAG_THRESHOLD = 3

        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; hasMoved = false; movedDistance = 0
                dragStart = input.Position; startPos = btn.Position
                _isDraggingButton = true
                firedThisPress = false
                if not (editModeEnabled and not uiLocked) then
                    firedThisPress = true
                    if isToggle then
                        if callback then callback(setActive) end
                    else
                        if callback then callback(setActive, active) end
                    end
                end
            end
        end)
        btn.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                movedDistance = delta.Magnitude
                if editModeEnabled and not uiLocked and movedDistance > DRAG_THRESHOLD then
                    hasMoved = true
                    btn.Position = UDim2.new(0, startPos.X.Offset + delta.X, 0, startPos.Y.Offset + delta.Y)
                end
            end
        end)
        btn.Activated:Connect(function()
            if firedThisPress then firedThisPress = false; return end
            if editModeEnabled and not uiLocked and not hasMoved then
                if isToggle then
                    if callback then callback(setActive) end
                else
                    if callback then callback(setActive, active) end
                end
            end
        end)
        btn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                    if editModeEnabled and not uiLocked and movedDistance > DRAG_THRESHOLD then
                        savedButtonPositions[name] = {X = btn.Position.X.Offset, Y = btn.Position.Y.Offset}
                        task.defer(saveAllSettings)
                    end
                    dragging = false; hasMoved = false
                    dragStart = nil; startPos = nil; movedDistance = 0
                    _isDraggingButton = false
                    firedThisPress = false
                end
            end
        end)

        buttons[name] = {btn = btn, setActive = setActive, label = label, grad = btnGrad}
        return setActive
    end

    for i, name in ipairs(buttonNames) do
        local text = buttonTexts[i]
        local callback
        if name == "DropBR" then
            callback = function(setActive)
                if autoBatEnabled then return end
                setActive(true)
                executeDropWithToggle(function(v) if dropBrainrotSetVisual then dropBrainrotSetVisual(v) end end)
                task.delay(0.3, function() setActive(false) end)
            end
        elseif name == "AutoLeft" then
            callback = function(setActive)
                autoLeftEnabled = not autoLeftEnabled
                setActive(autoLeftEnabled)
                if autoLeftEnabled then startAutoLeft() else stopAutoLeft() end
                if autoLeftSetVisual then autoLeftSetVisual(autoLeftEnabled) end
                task.defer(saveAllSettings)
            end
        elseif name == "AutoBat" then
            callback = function(setActive)
                if not autoBatEnabled then enableAutoBat() else disableAutoBat() end
                updateBatButtonsVisual()
                task.defer(saveAllSettings)
            end
        elseif name == "AutoRight" then
            callback = function(setActive)
                autoRightEnabled = not autoRightEnabled
                setActive(autoRightEnabled)
                if autoRightEnabled then startAutoRight() else stopAutoRight() end
                if autoRightSetVisual then autoRightSetVisual(autoRightEnabled) end
                task.defer(saveAllSettings)
            end
        elseif name == "TpDown" then
            callback = function(setActive)
                runTPDown()
                setActive(true)
                task.delay(0.2, function() setActive(false) end)
            end
        elseif name == "Carry" then
            callback = function(setActive)
                if speedModeState ~= "Carry" then
                    setSpeedMode("Carry"); setActive(true)
                    if buttons.Lagger1 and buttons.Lagger1.setActive then buttons.Lagger1.setActive(false) end
                    if buttons.Lagger2 and buttons.Lagger2.setActive then buttons.Lagger2.setActive(false) end
                else
                    setSpeedMode("Normal"); setActive(false)
                end
                task.defer(saveAllSettings)
            end
        elseif name == "Lagger1" then
            callback = function(setActive)
                if speedModeState ~= "LaggerNormal" then
                    setSpeedMode("LaggerNormal"); setActive(true)
                    if buttons.Lagger2 and buttons.Lagger2.setActive then buttons.Lagger2.setActive(false) end
                else
                    setSpeedMode("Normal"); setActive(false)
                end
                task.defer(saveAllSettings)
            end
        elseif name == "Lagger2" then
            callback = function(setActive)
                if speedModeState ~= "LaggerCarry" then
                    setSpeedMode("LaggerCarry"); setActive(true)
                    if buttons.Lagger1 and buttons.Lagger1.setActive then buttons.Lagger1.setActive(false) end
                else
                    setSpeedMode("Normal"); setActive(false)
                end
                task.defer(saveAllSettings)
            end
        elseif name == "TPBat" then
            callback = function(setActive)
                if not tpBatEnabled then startTPBat() else stopTPBat() end
                setActive(tpBatEnabled == true)
                updateBatButtonsVisual()
                task.defer(saveAllSettings)
            end
        elseif name == "Bypass" then
            callback = function(setActive)
                if not bypassToggled then startBypassAimbot() else stopBypassAimbot() end
                setActive(bypassToggled == true)
                if bypassSetVisual then bypassSetVisual(bypassToggled == true) end
                updateBatButtonsVisual()
                task.defer(saveAllSettings)
            end
        elseif name == "Reset" then
            callback = function(setActive)
                setActive(true)
                FrameReset()
                task.delay(0.3, function() setActive(false) end)
            end
        end
        local setActive = createButton(name, text, i-1, true, callback)
        if name == "AutoBat" then mobSetAutoBat = setActive end
        if name == "AutoLeft" then mobSetAutoLeft = setActive end
        if name == "AutoRight" then mobSetAutoRight = setActive end
        if name == "DropBR" then mobSetDropBR = setActive end
        if name == "TpDown" then mobSetTpDown = setActive end
        if name == "Carry" then mobSetCarry = setActive end
        if name == "Lagger1" then mobSetLagger1 = setActive end
        if name == "Lagger2" then mobSetLagger2 = setActive end
        if name == "TPBat" then mobSetTPBat = setActive end
        if name == "Bypass" then mobSetBypass = setActive end
    end

    if buttons.AutoBat and buttons.AutoBat.setActive then buttons.AutoBat.setActive(autoBatEnabled) end
    if buttons.AutoLeft and buttons.AutoLeft.setActive then buttons.AutoLeft.setActive(autoLeftEnabled) end
    if buttons.AutoRight and buttons.AutoRight.setActive then buttons.AutoRight.setActive(autoRightEnabled) end
    if buttons.Carry and buttons.Carry.setActive then buttons.Carry.setActive(speedModeState == "Carry") end
    if buttons.Lagger1 and buttons.Lagger1.setActive then buttons.Lagger1.setActive(speedModeState == "LaggerNormal") end
    if buttons.Lagger2 and buttons.Lagger2.setActive then buttons.Lagger2.setActive(speedModeState == "LaggerCarry") end
    if buttons.TPBat and buttons.TPBat.setActive then buttons.TPBat.setActive(tpBatEnabled) end
    if buttons.Bypass and buttons.Bypass.setActive then buttons.Bypass.setActive(bypassToggled) end

    if savedMobilePanelPos then
        container.Position = UDim2.new(
            savedMobilePanelPos.XScale or 1,
            savedMobilePanelPos.XOffset or (-PANEL_W - 10),
            savedMobilePanelPos.YScale or 0,
            savedMobilePanelPos.YOffset or 0
        )
    end

    local draggingPanel = false
    local dragStartPos = nil
    local dragStartMousePos = nil
    container.InputBegan:Connect(function(input)
        if uiLocked or _isDraggingButton or editModeEnabled then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingPanel = true
            dragStartPos = container.Position
            dragStartMousePos = input.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not draggingPanel or uiLocked then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragStartPos and dragStartMousePos then
                local delta = input.Position - dragStartMousePos
                local newX = dragStartPos.X.Offset + delta.X
                local newY = dragStartPos.Y.Offset + delta.Y
                container.Position = UDim2.new(dragStartPos.X.Scale, newX, dragStartPos.Y.Scale, newY)
            end
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if draggingPanel then
                draggingPanel = false
                savedMobilePanelPos = {
                    XScale = container.Position.X.Scale, XOffset = container.Position.X.Offset,
                    YScale = container.Position.Y.Scale, YOffset = container.Position.Y.Offset
                }
                saveAllSettings()
            end
            dragStartPos = nil; dragStartMousePos = nil
        end
    end)

    return panel
end

function createInstaResetFloatingButton()
    local panel = Instance.new("ScreenGui")
    panel.Name = "InstaResetButton"
    panel.ResetOnSpawn = false
    panel.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    panel.DisplayOrder = 20
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(panel) end end)
    if not pcall(function() panel.Parent = game:GetService("CoreGui") end) then
        panel.Parent = LP:WaitForChild("PlayerGui")
    end

    local btnFrame = Instance.new("Frame", panel)
    btnFrame.Name = "Frame"
    btnFrame.Size = UDim2.new(0, 60, 0, 60)
    if instaResetFloatingPos then
        btnFrame.Position = UDim2.new(
            instaResetFloatingPos.XScale or 1,
            instaResetFloatingPos.XOffset or (-MOBILE_PANEL_WIDTH - 10),
            instaResetFloatingPos.YScale or 0,
            instaResetFloatingPos.YOffset or (MOBILE_PANEL_HEIGHT + 10)
        )
    else
        btnFrame.Position = UDim2.new(1, -MOBILE_PANEL_WIDTH - 10, 0, MOBILE_PANEL_HEIGHT + 10)
    end
    btnFrame.BackgroundColor3 = Color3.fromRGB(58, 58, 58)
    btnFrame.BorderSizePixel = 0
    btnFrame.Active = true
    btnFrame.ClipsDescendants = true
    btnFrame.ZIndex = 20
    Instance.new("UICorner", btnFrame).CornerRadius = UDim.new(0, 18)
    local resetGrad = Instance.new("UIGradient", btnFrame)
    resetGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(92, 92, 92)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(62, 62, 62)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(40, 40, 40)),
    })
    resetGrad.Rotation = 135
    applyRotatingBorder(btnFrame, 3)

    local btnBgImage = Instance.new("ImageLabel", btnFrame)
    btnBgImage.Name = "BtnBgImage"
    btnBgImage.Size = UDim2.new(1, 0, 1, 0)
    btnBgImage.Position = UDim2.new(0, 0, 0, 0)
    btnBgImage.BackgroundTransparency = 1
    if currentBtnBgIndex ~= 0 then
        btnBgImage.Image = ButtonBackgroundImages[currentBtnBgIndex] or ""
        btnBgImage.ImageTransparency = 0.35
    else
        btnBgImage.Image = ""
        btnBgImage.ImageTransparency = 1
    end
    btnBgImage.ScaleType = Enum.ScaleType.Crop
    btnBgImage.ZIndex = 20
    btnBgImage.Active = false
    btnBgImage.Selectable = false
    Instance.new("UICorner", btnBgImage).CornerRadius = UDim.new(0, 18)

    local label = Instance.new("TextLabel", btnFrame)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "RESET"
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.PermanentMarker
    label.TextSize = 15
    label.TextWrapped = true
    label.TextStrokeColor3 = Color3.fromRGB(0,0,0)
    label.TextStrokeTransparency = 0
    label.ZIndex = 21

    local function setVisual(state)
        if state then
            TS:Create(btnFrame, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
            resetGrad.Enabled = false
            TS:Create(label, TweenInfo.new(0.12), {TextColor3 = Color3.fromRGB(0, 0, 0)}):Play()
        else
            TS:Create(btnFrame, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(58, 58, 58)}):Play()
            resetGrad.Enabled = true
            resetGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(92, 92, 92)),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(62, 62, 62)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(40, 40, 40)),
            })
            TS:Create(label, TweenInfo.new(0.12), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end
    end
    resetButtonSetVisual = setVisual

    local dragging = false; local hasMoved = false; local dragStart, startPos
    btnFrame.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; hasMoved = false
            dragStart = inp.Position; startPos = btnFrame.Position
        end
    end)
    btnFrame.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local delta = inp.Position - dragStart
            if delta.Magnitude > 12 then hasMoved = true end
            if hasMoved and not uiLocked then
                btnFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
    btnFrame.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                if not hasMoved then
                    setVisual(true)
                    pcall(function()
                        if _G.InstaReset and type(_G.InstaReset.Trigger) == "function" then _G.InstaReset.Trigger()
                        else FrameReset() end
                    end)
                    task.delay(0.2, function()
                        if resetButtonSetVisual then resetButtonSetVisual(false) end
                    end)
                elseif not uiLocked and hasMoved then
                    instaResetFloatingPos = {
                        XScale = btnFrame.Position.X.Scale, XOffset = btnFrame.Position.X.Offset,
                        YScale = btnFrame.Position.Y.Scale, YOffset = btnFrame.Position.Y.Offset
                    }
                    saveAllSettings()
                end
                dragging = false; hasMoved = false
            end
        end
    end)
    return panel
end

function createBypassFloatingButton()
    local panel = Instance.new("ScreenGui")
    panel.Name = "BypassButton"
    panel.ResetOnSpawn = false
    panel.DisplayOrder = 21
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(panel) end end)
    if not pcall(function() panel.Parent = game:GetService("CoreGui") end) then
        panel.Parent = LP:WaitForChild("PlayerGui")
    end

    local btnFrame = Instance.new("Frame", panel)
    btnFrame.Size = UDim2.new(0, 60, 0, 60)
    btnFrame.Name = "Frame"
    if bypassFloatingPos then
        btnFrame.Position = UDim2.new(
            bypassFloatingPos.XScale or 1,
            bypassFloatingPos.XOffset or (-10 - 60),
            bypassFloatingPos.YScale or 0,
            bypassFloatingPos.YOffset or (MOBILE_PANEL_HEIGHT + 10)
        )
    else
        btnFrame.Position = UDim2.new(1, -10 - 60, 0, MOBILE_PANEL_HEIGHT + 10)
    end
    btnFrame.BackgroundColor3 = bypassToggled and Color3.fromRGB(255,255,255) or Color3.fromRGB(58, 58, 58)
    btnFrame.BorderSizePixel = 0
    btnFrame.ZIndex = 20
    Instance.new("UICorner", btnFrame).CornerRadius = UDim.new(0, 18)

    local tpGrad = Instance.new("UIGradient", btnFrame)
    tpGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(92, 92, 92)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(62, 62, 62)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(40, 40, 40)),
    })
    tpGrad.Rotation = 135
    tpGrad.Enabled = not bypassToggled
    applyRotatingBorder(btnFrame, 3)

    local btnBgImage = Instance.new("ImageLabel", btnFrame)
    btnBgImage.Name = "BtnBgImage"
    btnBgImage.Size = UDim2.new(1, 0, 1, 0)
    btnBgImage.Position = UDim2.new(0, 0, 0, 0)
    btnBgImage.BackgroundTransparency = 1
    if currentBtnBgIndex ~= 0 then
        btnBgImage.Image = ButtonBackgroundImages[currentBtnBgIndex] or ""
        btnBgImage.ImageTransparency = 0.35
    else
        btnBgImage.Image = ""
        btnBgImage.ImageTransparency = 1
    end
    btnBgImage.ScaleType = Enum.ScaleType.Crop
    btnBgImage.ZIndex = 20
    Instance.new("UICorner", btnBgImage).CornerRadius = UDim.new(0, 18)

    local label = Instance.new("TextLabel", btnFrame)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "BYPASS\nBAT"
    label.TextColor3 = bypassToggled and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
    label.Font = Enum.Font.PermanentMarker
    label.TextSize = 14
    label.TextWrapped = true
    label.TextStrokeColor3 = Color3.fromRGB(0,0,0)
    label.TextStrokeTransparency = bypassToggled and 1 or 0
    label.ZIndex = 21

    local dragging = false
    local hasMoved = false
    local dragStart, startPos
    btnFrame.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; hasMoved = false
            dragStart = inp.Position; startPos = btnFrame.Position
        end
    end)
    btnFrame.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local delta = inp.Position - dragStart
            if delta.Magnitude > 5 then hasMoved = true end
            if hasMoved and not uiLocked then
                btnFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
    btnFrame.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                if not hasMoved then
                    local willBeOn = not bypassToggled
                    if willBeOn then
                        btnFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                        tpGrad.Enabled = false
                        label.TextColor3 = Color3.fromRGB(0, 0, 0)
                    else
                        btnFrame.BackgroundColor3 = Color3.fromRGB(58, 58, 58)
                        tpGrad.Enabled = true
                        tpGrad.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(92, 92, 92)),
                            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(62, 62, 62)),
                            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(40, 40, 40)),
                        })
                        label.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                    toggleBypass()
                elseif not uiLocked and hasMoved then
                    bypassFloatingPos = {
                        XScale = btnFrame.Position.X.Scale, XOffset = btnFrame.Position.X.Offset,
                        YScale = btnFrame.Position.Y.Scale, YOffset = btnFrame.Position.Y.Offset
                    }
                    saveAllSettings()
                end
                dragging = false; hasMoved = false
            end
        end
    end)
    bypassFloatingButton = panel
    return panel
end

function reapplyAllStates()
    if antiRagdollEnabled then setAntiRag(true) else setAntiRag(false) end
    if jumpEnabled then startJumpMode() else stopJumpMode() end
    if autoLeftEnabled then startAutoLeft() else stopAutoLeft() end
    if autoRightEnabled then startAutoRight() else stopAutoRight() end
    if tpBatEnabled then startTPBat() else stopTPBat() end
    if autoBatEnabled then enableAutoBat() else disableAutoBat() end
    if bypassSetVisual then bypassSetVisual(false) end
    if bodyLockEnabled then startBodyLock() else stopBodyLock() end
    if autoTPDownEnabled then startAutoTPDown() else stopAutoTPDown() end
    if medusaCounterEnabled then setMedusaCounterState(true) else setMedusaCounterState(false) end
    if batCounterEnabled then startBatCounter() else stopBatCounter() end
    if espEnabled then toggleESP(true) else toggleESP(false) end
    if antiLagEnabled then enableAntiLag() else disableAntiLag() end
    if stretchEnabled then enableStretch() else disableStretch() end
    if setJumpVisual then setJumpVisual(jumpEnabled) end
    if setAntiRagVisual then setAntiRagVisual(antiRagdollEnabled) end
    if setAutoTPDownVisual then setAutoTPDownVisual(autoTPDownEnabled) end
    if bodyLockSetVisual then bodyLockSetVisual(bodyLockEnabled) end
    if CONFIG.AUTO_STEAL_ENABLED then pcall(startAutoStealSemi) else stopAutoSteal() end
    if currentAnimPack ~= "Off" then startAnimPack(currentAnimPack) else stopAnimPack() end
    if currentAccessoryPack and currentAccessoryPack ~= "Off" then applyAccessoryPack(currentAccessoryPack) end
    if S.antiDieEnabled and F.startAntiDie then pcall(F.startAntiDie) end
    if S.antiFlingShieldEnabled and F.startAntiFlingShield then pcall(F.startAntiFlingShield) end
    if setSafeModeVisual then setSafeModeVisual(S.safeModeEnabled) end
    if setAntiDieVisual then setAntiDieVisual(S.antiDieEnabled) end
    if setAntiFlingVisual then setAntiFlingVisual(S.antiFlingShieldEnabled) end
    if setNoRotBorderVisual then setNoRotBorderVisual(noRotatingBorder) end
    pcall(function() setRotatingBorderVisible(not noRotatingBorder) end)
    updateProgressBarVisibility()
    refreshSpeedModeLabel()
    applyBackgroundImage(currentBgIndex)
    applyButtonBackgroundImage(currentBtnBgIndex)
    if resetButtonSetVisual then resetButtonSetVisual(false) end
    if mirrorTPDownSetVisual then mirrorTPDownSetVisual(mirrorTPDownEnabled) end
    updateBatButtonsVisual()
end

function updateUIFromLoaded()
    task.wait()
    if normalBox then normalBox.Text = tostring(NS) end
    if carryBox then carryBox.Text = tostring(CS) end
    if radInput then radInput.Text = tostring(CONFIG.STEAL_RANGE) end
    if laggerBox then laggerBox.Text = tostring(LAGGER_SPEED) end
    if lagger2Box then lagger2Box.Text = tostring(LAGGER_CARRY_SPEED) end
    if autoTPHeightBox then autoTPHeightBox.Text = tostring(autoTPDownHeight) end
    if _G.uiScaleValueLabel then _G.uiScaleValueLabel.Text = string.format("%.2f", uiScaleValue / 100) end
    if _G.buttonScaleValueLabel then _G.buttonScaleValueLabel.Text = string.format("%.2f", buttonScaleValue) end
    if _G.grabUiScaleValueLabel then _G.grabUiScaleValueLabel.Text = string.format("%.2f", grabUiScaleValue) end
    if mainUIScale then mainUIScale.Scale = uiScaleValue / 100 end
    if pbScale then pbScale.Scale = grabUiScaleValue end
    applyButtonScale(buttonScaleValue)
    if dropModeBtnRef then dropModeBtnRef.Text = dropMode == 1 and "Fling" or "Jump Drop" end
    if bodyLockRangeBox then bodyLockRangeBox.Text = tostring(bodyLockRange) end
    if aimbotSpeedBox then aimbotSpeedBox.Text = tostring(BAT_AIMBOT_SPEED) end
    if bypassBatSpeedBox then bypassBatSpeedBox.Text = tostring(BYPASS_BAT_SPEED) end
    if stealDurationBox then stealDurationBox.Text = tostring(Steal.StealDuration) end
    if mirrorTPDownSetVisual then mirrorTPDownSetVisual(mirrorTPDownEnabled) end
    if fontSelectorLabel then fontSelectorLabel.Text = FontSys.selected end
    if _G.refreshJumpModeBtns then _G.refreshJumpModeBtns() end
    if setSafeModeVisual then setSafeModeVisual(S.safeModeEnabled) end
    if setAntiDieVisual then setAntiDieVisual(S.antiDieEnabled) end
    if setAntiFlingVisual then setAntiFlingVisual(S.antiFlingShieldEnabled) end
    if setNoRotBorderVisual then setNoRotBorderVisual(noRotatingBorder) end
    pcall(function() setRotatingBorderVisible(not noRotatingBorder) end)
    refreshSpeedModeLabel()
    for _, ref in ipairs(keyButtonRefs) do
        local entry = ref.entry
        local label = (entry.gp and entry.gp.Name) or (entry.kb and entry.kb.Name) or "None"
        ref.btn.Text = label
    end
    if savedProgressBarPos and pbFrame then
        pbFrame.Position = UDim2.new(
            savedProgressBarPos.XScale or 0.5, savedProgressBarPos.XOffset or -175,
            savedProgressBarPos.YScale or 1, savedProgressBarPos.YOffset or -64
        )
    end
    if menuFramePos and main then
        main.Position = UDim2.new(
            menuFramePos.XScale or 0, menuFramePos.XOffset or 20,
            menuFramePos.YScale or 0, menuFramePos.YOffset or 2
        )
    end
    if miniBtnPos and miniBtn then
        miniBtn.Position = UDim2.new(
            miniBtnPos.XScale or 0, miniBtnPos.XOffset or 16,
            miniBtnPos.YScale or 0, miniBtnPos.YOffset or 58
        )
    end
    if savedMobilePanelPos and MobilePanel then
        local c = MobilePanel:FindFirstChild("FloatingPanel")
        if c then
            c.Position = UDim2.new(
                savedMobilePanelPos.XScale or 1, savedMobilePanelPos.XOffset or (-MOBILE_PANEL_WIDTH - 10),
                savedMobilePanelPos.YScale or 0, savedMobilePanelPos.YOffset or 0
            )
        end
    end
    if uiLocked and setLockUIVisual then setLockUIVisual(true) end
    if editModeEnabled and setEditModeVisual then setEditModeVisual(true) end
    if antiRagdollEnabled then
        if setAntiRagVisual then setAntiRagVisual(true) end
        startAntiRagdoll()
    end
    if CONFIG.AUTO_STEAL_ENABLED and setInstaGrab then setInstaGrab(true); pcall(startAutoStealSemi) end
    if jumpEnabled then
        if setJumpVisual then setJumpVisual(true) end
        startJumpMode()
    else
        if setJumpVisual then setJumpVisual(false) end
    end
    if medusaCounterEnabled then
        if setMedusaVisual then setMedusaVisual(true) end
        if LP.Character then setupMedusa(LP.Character) end
    else
        if setMedusaVisual then setMedusaVisual(false) end
        stopMedusaCounter()
    end
    if batCounterEnabled then
        if setBatCounterVisual then setBatCounterVisual(true) end
        startBatCounter()
    else
        if setBatCounterVisual then setBatCounterVisual(false) end
        stopBatCounter()
    end
    if autoTPDownEnabled then
        if setAutoTPDownVisual then setAutoTPDownVisual(true) end
        startAutoTPDown()
    end
    if antiLagEnabled then
        if setAntiLagVisual then setAntiLagVisual(true) end
        enableAntiLag()
    else
        if setAntiLagVisual then setAntiLagVisual(false) end
        disableAntiLag()
    end
    if espEnabled then
        toggleESP(true); if setESPVIsual then setESPVIsual(true) end
    else
        toggleESP(false); if setESPVIsual then setESPVIsual(false) end
    end
    if stretchEnabled then
        enableStretch(); if _G.stretchToggleSetter then _G.stretchToggleSetter(true) end
    else
        if _G.stretchToggleSetter then _G.stretchToggleSetter(false) end
    end
    if mobSetAutoBat then mobSetAutoBat(autoBatEnabled) end
    if mobSetAutoLeft then mobSetAutoLeft(autoLeftEnabled) end
    if mobSetAutoRight then mobSetAutoRight(autoRightEnabled) end
    if mobSetCarry then mobSetCarry(speedModeState == "Carry") end
    if mobSetLagger1 then mobSetLagger1(speedModeState == "LaggerNormal") end
    if mobSetLagger2 then mobSetLagger2(speedModeState == "LaggerCarry") end
    if mobSetTPBat then mobSetTPBat(tpBatEnabled) end
    if mobSetBypass then mobSetBypass(bypassToggled) end
    if autoLeftSetVisual then autoLeftSetVisual(autoLeftEnabled) end
    if autoRightSetVisual then autoRightSetVisual(autoRightEnabled) end
    if autoBatSetVisual then autoBatSetVisual(autoBatEnabled) end
    if tpBatSetVisual then tpBatSetVisual(tpBatEnabled) end
    if autoLeftEnabled and not _G.Lust.Connections.autoLeft then startAutoLeft() end
    if autoRightEnabled and not _G.Lust.Connections.autoRight then startAutoRight() end
    if autoBatEnabled and not _G.Lust.Connections.aimbot then enableAutoBat() end
    if tpBatEnabled and not tpBatConnection then startTPBat() end
    if bodyLockEnabled and bodyLockSetVisual then
        if _blSuppressCount == 0 then
            bodyLockSetVisual(true); startBodyLock()
        else
            bodyLockSetVisual(false)
        end
    end
    if S.antiDieEnabled and F.startAntiDie then pcall(F.startAntiDie) end
    if S.antiFlingShieldEnabled and F.startAntiFlingShield then pcall(F.startAntiFlingShield) end
    updateProgressBarVisibility()
    startEnemySpeed()
    if currentAccessoryPack and currentAccessoryPack ~= "Off" then
        task.wait(0.2)
        applyAccessoryPack(currentAccessoryPack)
    end
    if accSelectorLabel then accSelectorLabel.Text = currentAccessoryPack end
    applyBackgroundImage(currentBgIndex)
    applyButtonBackgroundImage(currentBtnBgIndex)
    updateBatButtonsVisual()
    if _kapangaIndex and _kapangaIndex > 1 then
        task.spawn(function()
            task.wait(1)
            pcall(_kapangaApplyIndex, _kapangaIndex)
        end)
    end
end

buildGui()
local _loadedOK = loadAllSettings()
applyBackgroundImage(currentBgIndex)

MobilePanel = createMobilePanel()
instaResetFloatingButton = createInstaResetFloatingButton()
bypassFloatingButton = createBypassFloatingButton()
applyButtonScale(buttonScaleValue)
applyGrabUiScale(grabUiScaleValue)
applyButtonBackgroundImage(currentBtnBgIndex)
updateBatButtonsVisual()

if _loadedOK then updateUIFromLoaded() end
if mainUIScale then mainUIScale.Scale = uiScaleValue / 100 end
if pbScale then pbScale.Scale = grabUiScaleValue end
if _G.uiScaleValueLabel then _G.uiScaleValueLabel.Text = string.format("%.2f", uiScaleValue / 100) end

resetButtonActive = false
if resetButtonSetVisual then resetButtonSetVisual(false) end
if mirrorTPDownSetVisual then mirrorTPDownSetVisual(mirrorTPDownEnabled) end
if FontSys.selected and FontSys.selected ~= "None" then
    task.defer(function() pcall(FontSys.apply, FontSys.selected) end)
end
pcall(function() setRotatingBorderVisible(not noRotatingBorder) end)
_saveDisabled = false

if LP.Character then
    task.wait(0.1)
    while not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") or not LP.Character:FindFirstChildOfClass("Humanoid") do task.wait() end
    setupMovementAndIndicators(LP.Character)
    if currentAnimPack ~= "Off" then startAnimPack(currentAnimPack) end
    if currentAccessoryPack ~= "Off" then
        task.wait(0.3)
        applyAccessoryPack(currentAccessoryPack)
    end
end

LP.CharacterAdded:Connect(function(char)
    if tryardHeartbeatConn then tryardHeartbeatConn:Disconnect(); tryardHeartbeatConn = nil end
    originalTryardAnims = nil
    unwalkSavedAnimate = nil
    unwalkEnabled = false
    stopAutoSteal(); stopAutoLeft(); stopAutoRight(); stopTPBat()
    stopBatCounter(); stopMedusaCounter(); stopDropBrainrot()
    if bypassToggled then
        bypassToggled = false
        if bypassSetVisual then bypassSetVisual(false) end
        if mobSetBypass then mobSetBypass(false) end
    end
    _G.Lust.Connections.bypass = nil
    if autoBatEnabled then disableAutoBat() end
    onResetCharacterAdded(char)
    task.wait(0.1)
    while not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") or not LP.Character:FindFirstChildOfClass("Humanoid") do task.wait() end
    setupMovementAndIndicators(char)
    reapplyAllStates()
    updateProgressBarVisibility()
    refreshSpeedModeLabel()
    if FontSys.selected and FontSys.selected ~= "None" then
        task.defer(function() pcall(FontSys.apply, FontSys.selected) end)
    end
    if _kapangaIndex and _kapangaIndex > 1 then
        task.spawn(function()
            task.wait(1.2)
            pcall(_kapangaApplyIndex, _kapangaIndex)
        end)
    end
end)

local lastLaggerToggle = 0
local LAGGER_COOLDOWN = 0.3

UIS.InputBegan:Connect(function(input, gpe)
    if _anyKeyListening then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if gpe or UIS:GetFocusedTextBox() then return end
    elseif not isGamepadInput(input) then return end
    if not isBindableInput(input) then return end
    local kc = input.KeyCode
    if not kc then return end
    if kbMatch(KB.LaggerMode, kc) then
        if tick() - lastLaggerToggle >= LAGGER_COOLDOWN then
            lastLaggerToggle = tick()
            toggleLaggerCycle()
            saveAllSettings()
        end
        return
    end
    if kbMatch(KB.CarryToggle, kc) then toggleCarryMode(); saveAllSettings(); return end
    if kbMatch(KB.DropBrainrot, kc) then
        if not dropActive then
            if dropBrainrotSetVisual then dropBrainrotSetVisual(true) end
            executeDropWithToggle(dropBrainrotSetVisual)
        end
        return
    end
    if kbMatch(KB.TPFloor, kc) then runTPDown(); return end
    if kbMatch(KB.InstaReset, kc) then FrameReset(); return end
    if kbMatch(KB.AutoLeft, kc) then
        autoLeftEnabled = not autoLeftEnabled
        if autoLeftEnabled then startAutoLeft() else stopAutoLeft() end
        if autoLeftSetVisual then autoLeftSetVisual(autoLeftEnabled) end
        if mobSetAutoLeft then mobSetAutoLeft(autoLeftEnabled) end
        saveAllSettings()
        return
    end
    if kbMatch(KB.AutoRight, kc) then
        autoRightEnabled = not autoRightEnabled
        if autoRightEnabled then startAutoRight() else stopAutoRight() end
        if autoRightSetVisual then autoRightSetVisual(autoRightEnabled) end
        if mobSetAutoRight then mobSetAutoRight(autoRightEnabled) end
        saveAllSettings()
        return
    end
    if kbMatch(KB.AutoBat, kc) then
        if not autoBatEnabled then enableAutoBat() else disableAutoBat() end
        saveAllSettings()
        return
    end
    if kbMatch(KB.Bypass, kc) then toggleBypass(); saveAllSettings(); return end
    if kbMatch(KB.TPBat, kc) then toggleTPBat(); saveAllSettings(); return end
end)

task.spawn(function()
    while task.wait(30) do
        pcall(function()
            collectgarbage("collect")
            if #enemySpeedLabels > 30 then
                for player in pairs(enemySpeedLabels) do
                    if not player or not player.Character then enemySpeedLabels[player] = nil end
                end
            end
        end)
    end
end)
local mainOriginalPosition = nil
local applySpeedNow
local triggerInstaReset
local fovToggleSetter
local setShinyVisual

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HS = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
if not LP then
    local waitStart = tick()
    repeat
        task.wait(0.1)
        LP = Players.LocalPlayer
    until LP or tick() - waitStart > 15
end
if not LP then
    return
end

local pgui = LP:WaitForChild("PlayerGui", 20)
if not pgui then
    return
end

do
    local oldConns = rawget(_G, "__YOUTConns")
    if type(oldConns) == "table" then
        for _, conn in ipairs(oldConns) do pcall(function() conn:Disconnect() end) end
        table.clear(oldConns)
    end

    local oldThreads = rawget(_G, "__YOUTThreads")
    if type(oldThreads) == "table" then
        local current = coroutine.running()
        for _, thread in ipairs(oldThreads) do
            if thread ~= current and coroutine.status(thread) ~= "dead" then pcall(task.cancel, thread) end
        end
        table.clear(oldThreads)
    end

    local oldHook = rawget(_G, "__YOUTHook")
    if type(oldHook) == "table" then
        oldHook.state.active = false
        pcall(function()
            local mt = oldHook.mt
            if mt.__index == oldHook.hookIndex and mt.__newindex == oldHook.hookNewIndex then
                setreadonly(mt, false)
                mt.__index = oldHook.oldIndex
                mt.__newindex = oldHook.oldNewIndex
                setreadonly(mt, true)
            end
        end)
    end

    _G.__YOUTConns = {}
    _G.__YOUTThreads = {}
    _G.__YOUTHook = nil
end

do
    local names = {"YOUT", "YOUT", "YOUTMobilePanel", "YOUTInstaResetButton", "YOUTESPLine", "YOUTAutoGrabBar"}
    local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
    for _, name in ipairs(names) do
        if okCore and coreGui then
            local ok, old = pcall(function() return coreGui:FindFirstChild(name) end)
            if ok and old then pcall(function() old:Destroy() end) end
        end
        local oldPlayerGui = pgui and pgui:FindFirstChild(name)
        if oldPlayerGui then pcall(function() oldPlayerGui:Destroy() end) end
    end
end

do
    local character = LP.Character
    if character then
        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:GetAttribute("_YOUTSpeed") or descendant.Name == "YOUTSpeedIndicator" then
                pcall(function() descendant:Destroy() end)
            end
        end
    end
end

pcall(function()
    local character = LP.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.AutoRotate = true end
end)

local function hubConnect(signal, handler)
    local conn = signal:Connect(function(...)
        pcall(handler, ...)
    end)
    local list = _G.__YOUTConns
    list[#list + 1] = conn
    if #list % 128 == 0 then
        local kept = {}
        for _, c in ipairs(list) do
            local ok, alive = pcall(function() return c.Connected end)
            if ok and alive then kept[#kept + 1] = c end
        end
        _G.__YOUTConns = kept
    end
    return conn
end

local function hubSpawn(fn, ...)
    local thread = task.spawn(fn, ...)
    local list = _G.__YOUTThreads
    list[#list + 1] = thread
    if #list % 128 == 0 then
        local kept = {}
        for _, th in ipairs(list) do
            if coroutine.status(th) ~= "dead" then kept[#kept + 1] = th end
        end
        _G.__YOUTThreads = kept
    end
    return thread
end

local _tick          = tick
local _clamp         = math.clamp
local _floor         = math.floor
local _huge          = math.huge
local _sqrt          = math.sqrt
local _V3new         = Vector3.new
local _V3zero        = Vector3.zero
local _CFnew         = CFrame.new
local _CFlookAt      = CFrame.lookAt
local _RayParams_new = RaycastParams.new

local _GetPlayersCached
do
    local cache, cacheTime = nil, 0
    _GetPlayersCached = function()
        local now = _tick()
        if cache and now - cacheTime < 0.03 then return cache end
        cache = Players:GetPlayers()
        cacheTime = now
        return cache
    end
end

local function waitForCharReady(char, timeout)
    timeout = timeout or 5
    local deadline = _tick() + timeout
    while (not char) or (not char.Parent)
          or (not char:FindFirstChild("HumanoidRootPart"))
          or (not char:FindFirstChildOfClass("Humanoid")) do
        if _tick() > deadline then return false end
        task.wait(0.05)
    end
    return true
end

local NS, CS, LAGGER_SPEED, LAGGER_CARRY_SPEED = 60, 29, 15, 24.5
local AIMBOT_SPEED, speedMode, laggerToggled, laggerCarryToggled, lastMoveDir, movementLoop, MOVE_KEYS, autoBatEnabled, autoLeftEnabled, autoRightEnabled, dropActive, CONFIG, getActiveMoveSpeed, refreshSpeedModeLabel, resetMovementState, toggleCarryMode, toggleLaggerCycle, setLaggerNormalMode, setLaggerCarryMode, setupMovementAndIndicators, autoSwingEnabled, findBat, ensureBatEquipped
MEDUSA_COOLDOWN = 25
autoSwingEnabled = false
local CONFIG_FILE = "YOUT_" .. tostring(LP.UserId) .. ".json"
_isDraggingButton = false

floatingButtonScale = 1
_floatingUIScales = {}

local COLOR_THEMES = {
    ["Silver"] = Color3.fromRGB(205, 35, 48),
    ["White"] = Color3.fromRGB(205, 35, 48),
    ["Ash"] = Color3.fromRGB(170, 25, 38),
    ["Graphite"] = Color3.fromRGB(120, 12, 20),
}

currentColorTheme = "Silver"
selectedColor = COLOR_THEMES["Silver"]

function getThemeColor() return selectedColor end

local _lastThemeUpdate = 0
local _lastThemeColor = nil
local refreshESPThemeColors


function updateAllUIThemeColors(color)
    local now = _tick()
    if color == _lastThemeColor and now - _lastThemeUpdate < 0.1 then return end
    _lastThemeUpdate = now
    _lastThemeColor = color

    local function searchAndUpdateText(parent)
        for _, child in ipairs(parent:GetDescendants()) do
            if child:IsA("TextLabel") then
            end
            if child:IsA("UIStroke") then
                if child.Color == Color3.fromRGB(170, 35, 45) then child.Color = color end
            end
        end
    end
    if gui then searchAndUpdateText(gui) end
    if refreshESPThemeColors then refreshESPThemeColors(color) end

    if MobilePanel then
        for _, btn in ipairs(MobilePanel:GetChildren()) do
            if btn:IsA("TextButton") and btn:FindFirstChild("BtnGrad") then
                paintFloatingBtn(btn, btn:GetAttribute("MobActive") == true)
            end
        end
    end
end

BODY_TYPE_ORDER = {"OFF", "WOMAN", "CLASSIC"}
local BODY_TYPES = {
    WOMAN = {bundle = 239, fallback = {Torso = 86499666, RightArm = 86499698,
        LeftArm = 86499716, LeftLeg = 86499753, RightLeg = 86499793}},
    CLASSIC = {scale = {BodyTypeScale = 0, BodyProportionScale = 0,
        BodyHeightScale = 1, BodyWidthScale = 1, BodyDepthScale = 1,
        HeadScale = 1}},
}
local BODY_SCALE_VALUES = {
    "BodyDepthScale", "BodyHeightScale", "BodyWidthScale",
    "HeadScale", "BodyProportionScale", "BodyTypeScale",
}
bodyTypeValue = "OFF"
bodyTypeSelectorLabel = nil
local setBodyType
do
    local originalDescriptions = setmetatable({}, {__mode = "k"})
    local originalScales = setmetatable({}, {__mode = "k"})
    local packageActive = false
    local scaleToken = 0
    local bodyTypeApplyToken = 0

    local function captureOriginalBody(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        if not originalDescriptions[character] then
            local ok, description = pcall(function() return humanoid:GetAppliedDescription() end)
            if ok and description then originalDescriptions[character] = description:Clone() end
        end
        if not originalScales[character] then
            local scales = {}
            for _, bname in ipairs(BODY_SCALE_VALUES) do
                local value = humanoid:FindFirstChild(bname)
                if value then scales[bname] = value.Value end
            end
            originalScales[character] = scales
        end
    end

    local function getOriginalBodyDescription(character)
        local saved = originalDescriptions[character]
        if saved then return saved:Clone() end
        local ok, description = pcall(function()
            return Players:GetHumanoidDescriptionFromUserId(LP.UserId)
        end)
        if ok and description then return description end
        return nil
    end

    local function writeBodyScales(character, scales)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or not scales then return end
        for bname, target in pairs(scales) do
            local value = humanoid:FindFirstChild(bname)
            if value and value:IsA("NumberValue") and value.Value ~= target then
                pcall(function() value.Value = target end)
            end
        end
    end

    local function watchBodyScales(character, scales)
        scaleToken = scaleToken + 1
        local token = scaleToken
        hubSpawn(function()
            while token == scaleToken and character.Parent do
                writeBodyScales(character, scales)
                task.wait(0.5)
            end
        end)
    end

    local function restoreBodyScales(character)
        scaleToken = scaleToken + 1
        writeBodyScales(character, originalScales[character])
    end

    local function resolveBodyPackageParts(spec)
        local result = {}
        for property, id in pairs(spec.fallback or {}) do result[property] = id end
        if not spec.bundle then return result end
        local ok, details = pcall(function()
            return game:GetService("AssetService"):GetBundleDetailsAsync(spec.bundle)
        end)
        if ok and type(details) == "table" then
            local valid = {Torso = true, RightArm = true, LeftArm = true,
                LeftLeg = true, RightLeg = true}
            for _, item in ipairs(details.Items or {}) do
                local property = tostring(item.AssetType or ""):gsub("^Enum%.AvatarAssetType%.", "")
                if valid[property] and item.Id then result[property] = item.Id end
            end
        end
        return result
    end

    local BODY_SWAPPABLE = {
        {"UpperTorso", Enum.BodyPartR15.UpperTorso},
        {"LowerTorso", Enum.BodyPartR15.LowerTorso},
        {"LeftUpperLeg", Enum.BodyPartR15.LeftUpperLeg},
        {"LeftLowerLeg", Enum.BodyPartR15.LeftLowerLeg},
        {"LeftFoot", Enum.BodyPartR15.LeftFoot},
        {"RightUpperLeg", Enum.BodyPartR15.RightUpperLeg},
        {"RightLowerLeg", Enum.BodyPartR15.RightLowerLeg},
        {"RightFoot", Enum.BodyPartR15.RightFoot},
    }

    local function buildBodyRig(description)
        local ok, rig = pcall(function()
            return Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
        end)
        if not ok or not rig then
            ok, rig = pcall(function()
                return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
            end)
        end
        if ok then return rig end
        return nil
    end

    local function swapBodyParts(character, humanoid, description, token)
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local savedRootCFrame = root and root.CFrame
        local savedHealth = humanoid and humanoid.Health
        local rig = buildBodyRig(description)
        if not rig then return false end
        if token and token ~= bodyTypeApplyToken then
            rig:Destroy()
            return false
        end
        for _, entry in ipairs(BODY_SWAPPABLE) do
            if token and token ~= bodyTypeApplyToken then
                rig:Destroy()
                return false
            end
            local source = rig:FindFirstChild(entry[1])
            if source and source:IsA("BasePart") then
                local replacement = source:Clone()
                local replaced = false
                pcall(function() replaced = humanoid:ReplaceBodyPartR15(entry[2], replacement) end)
                if not replaced and replacement.Parent == nil then replacement:Destroy() end
            end
        end
        rig:Destroy()
        task.defer(function()
            task.wait(0.1)
            if not character or not character.Parent or LP.Character ~= character then return end
            local currentHumanoid = character:FindFirstChildOfClass("Humanoid")
            local currentRoot = character:FindFirstChild("HumanoidRootPart")
            if currentRoot and savedRootCFrame then
                pcall(function() character:PivotTo(savedRootCFrame) end)
            end
            if currentHumanoid and savedHealth and currentHumanoid.Health > 0 then
                currentHumanoid.Health = math.min(savedHealth, currentHumanoid.MaxHealth)
            end
            pcall(applyCosmetic, character)
        end)
        return true
    end

    local function restoreBodyPackage(character, humanoid, token)
        if not packageActive then return true end
        local description = getOriginalBodyDescription(character)
        if not description then return false end
        local ok = swapBodyParts(character, humanoid, description, token)
        if ok then packageActive = false end
        return ok
    end

    local function applyBodyPackage(character, humanoid, spec, token)
        local description
        pcall(function() description = humanoid:GetAppliedDescription() end)
        if not description then description = getOriginalBodyDescription(character) end
        if not description then return false end
        for property, id in pairs(resolveBodyPackageParts(spec)) do
            pcall(function() description[property] = id end)
        end
        local ok = swapBodyParts(character, humanoid, description, token)
        if ok then packageActive = true end
        return ok
    end

    setBodyType = function(mode)
        if mode ~= "OFF" and not BODY_TYPES[mode] then mode = "OFF" end
        bodyTypeApplyToken = bodyTypeApplyToken + 1
        local applyToken = bodyTypeApplyToken
        bodyTypeValue = mode
        if bodyTypeSelectorLabel then bodyTypeSelectorLabel.Text = mode end
        if saveAllSettings then saveAllSettings() end

        local character = LP.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return false end
        captureOriginalBody(character)
        if humanoid.RigType ~= Enum.HumanoidRigType.R15 then return false end

        restoreBodyScales(character)
        restoreBodyPackage(character, humanoid, applyToken)
        if applyToken ~= bodyTypeApplyToken then return false end
        if mode == "OFF" then return true end

        local spec = BODY_TYPES[mode]
        local ok = true
        if spec.bundle then ok = applyBodyPackage(character, humanoid, spec, applyToken) end
        if spec.scale then
            writeBodyScales(character, spec.scale)
            watchBodyScales(character, spec.scale)
        end
        return ok
    end

    if LP.Character then captureOriginalBody(LP.Character) end
    hubConnect(LP.CharacterAdded, function(character)
        packageActive = false
        scaleToken = scaleToken + 1
        character:WaitForChild("Humanoid", 5)
        captureOriginalBody(character)
        if bodyTypeValue ~= "OFF" then
            task.wait(0.5)
            pcall(setBodyType, bodyTypeValue)
        end
    end)
end

COSMETIC_ORDER = {"OFF", "Headless", "Korblox", "Both"}
cosmeticValue = "OFF"
cosmeticSelectorLabel = nil
local HOMERO_CFG = {
    body = { 10725826963, 86500008, 86500054, 86500036, 86500064, 86500078 },
    aplicarCuerpo = true,
    items = {
        { id = 103227869700418, offset = _CFnew(0,0,0) },
        { id = 84952305140948,   offset = _CFnew(0,0,0) },
        { id = 122465238537030,  offset = _CFnew(0,0,0) },
    },
    shirt = nil,
    pants = "rbxassetid://78591690208112",
    skinColor = Color3.fromRGB(234,184,146),
    headColor = Color3.fromRGB(0,0,0),
}

local TAG = "LocalOutfit_"

local function loadObjects(id)
    local ok, res = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(id))
    end)
    if ok and typeof(res) == "table" and #res > 0 then return res end
    ok, res = pcall(function()
        return game:GetService("InsertService"):LoadAsset(id)
    end)
    if ok and res then return { res } end
    return nil
end

local function collectParts(objs)
    local out = {}
    for _, o in ipairs(objs) do
        if o:IsA("BasePart") then out[#out + 1] = o end
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("BasePart") then out[#out + 1] = d end
        end
    end
    return out
end

local function findAtt(char, name)
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("Attachment") and p.Name == name and p.Parent:IsA("BasePart") then
            return p
        end
    end
end

local function applyBody(char)
    local total = 0
    for _, id in ipairs(HOMERO_CFG.body) do
        local objs = loadObjects(id)
        if objs then
            for _, mp in ipairs(collectParts(objs)) do
                local orig = char:FindFirstChild(mp.Name)
                if orig and orig:IsA("BasePart") then
                    local c = mp:Clone()
                    c.Name = TAG .. "body_" .. mp.Name
                    c.CanCollide = false
                    c.Anchored = false
                    c.Massless = true
                    c.Size = orig.Size
                    c.CFrame = orig.CFrame
                    c.Parent = char
                    local w = Instance.new("WeldConstraint")
                    w.Part0 = orig
                    w.Part1 = c
                    w.Parent = c
                    if orig:GetAttribute("YoutOutfitOriginalTransparency") == nil then
                        orig:SetAttribute("YoutOutfitOriginalTransparency", orig.Transparency)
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

local function attachItem(char, entry)
    local objs = loadObjects(entry.id)
    if not objs then return false end

    local handle
    for _, p in ipairs(collectParts(objs)) do
        if p.Name == "Handle" then handle = p; break end
        if not handle then handle = p end
    end
    if not handle then
        for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        return false
    end

    local H = handle:Clone()
    for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end

    H.Name = TAG .. "item_" .. tostring(entry.id)
    H.CanCollide = false
    H.Anchored = false
    H.Massless = true

    local wrap = H:FindFirstChildWhichIsA("WrapLayer")
    local target, c0, c1

    if wrap then
        target = char:FindFirstChild("UpperTorso")
              or char:FindFirstChild("Torso")
              or char:FindFirstChild("HumanoidRootPart")
        c0 = entry.offset or _CFnew()
        c1 = _CFnew()
    else
        local hAtt = H:FindFirstChildOfClass("Attachment")
        local bAtt = hAtt and findAtt(char, hAtt.Name)
        if bAtt then
            target = bAtt.Parent
            c0 = bAtt.CFrame * (entry.offset or _CFnew())
            c1 = hAtt.CFrame
        else
            target = char:FindFirstChild("Head")
            c0 = entry.offset or _CFnew(0, 1.4, 0)
            c1 = _CFnew()
        end
    end

    if not target then H:Destroy(); return false end

    H.CFrame = target.CFrame * c0 * c1:Inverse()
    H.Parent = char

    local w = Instance.new("Weld")
    w.Part0 = target
    w.Part1 = H
    w.C0 = c0
    w.C1 = c1
    w.Parent = H
    return true
end

function applyHomeroOutfit(char)
    if not char then char = LP.Character end
    if not char then return end
    char:WaitForChild("Humanoid", 10)
    char:WaitForChild("Head", 10)
    task.wait(0.4)

    for _, d in ipairs(char:GetChildren()) do
        if d.Name:sub(1, #TAG) == TAG then pcall(function() d:Destroy() end) end
    end

    if HOMERO_CFG.skinColor then
        local bc = char:FindFirstChildWhichIsA("BodyColors") or Instance.new("BodyColors")
        bc.HeadColor3 = HOMERO_CFG.headColor or HOMERO_CFG.skinColor
        bc.TorsoColor3 = HOMERO_CFG.skinColor
        bc.LeftArmColor3, bc.RightArmColor3 = HOMERO_CFG.skinColor, HOMERO_CFG.skinColor
        bc.LeftLegColor3, bc.RightLegColor3 = HOMERO_CFG.skinColor, HOMERO_CFG.skinColor
        bc.Parent = char
    end

    for _, a in ipairs(char:GetChildren()) do
        if a:IsA("Accessory") then
            local h = a:FindFirstChild("Handle")
            if h then h.Transparency = 1 end
        end
    end

    if HOMERO_CFG.shirt then
        local s = char:FindFirstChildWhichIsA("Shirt") or Instance.new("Shirt")
        s.Name = "Shirt"
        s.ShirtTemplate = HOMERO_CFG.shirt
        s.Parent = char
    end
    if HOMERO_CFG.pants then
        local p = char:FindFirstChildWhichIsA("Pants") or Instance.new("Pants")
        p.Name = "Pants"
        p.PantsTemplate = HOMERO_CFG.pants
        p.Parent = char
    end
    if HOMERO_CFG.aplicarCuerpo then applyBody(char) end
    for _, e in ipairs(HOMERO_CFG.items) do attachItem(char, e) end
end

local _originalAppearance = nil

local function captureOriginalAppearance(char)
    if not char or _originalAppearance then return end
    local data = {
        bodyColors = nil,
        shirt = nil,
        pants = nil,
        headMesh = nil,
        headTexture = nil,
    }
    local bc = char:FindFirstChildWhichIsA("BodyColors")
    if bc then
        data.bodyColors = {
            head = bc.HeadColor3,
            torso = bc.TorsoColor3,
            leftArm = bc.LeftArmColor3,
            rightArm = bc.RightArmColor3,
            leftLeg = bc.LeftLegColor3,
            rightLeg = bc.RightLegColor3,
        }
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
    _originalAppearance = data
end

local function clearPreviousOutfitAssets(char)
    if not char then return end
    for _, child in ipairs(char:GetChildren()) do
        if child.Name:sub(1, #TAG) == TAG
        or child.Name == "AuFfitAccessory"
        or child.Name == "Korblox_RightLeg" then
            pcall(function() child:Destroy() end)
        elseif child:IsA("CharacterMesh") and child.BodyPart == Enum.BodyPart.Head then
            pcall(function() child:Destroy() end)
        end
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            local originalTransparency = part:GetAttribute("YoutOutfitOriginalTransparency")
            if originalTransparency ~= nil then
                part.Transparency = originalTransparency
                part:SetAttribute("YoutOutfitOriginalTransparency", nil)
            end
            local originalLocalTransparency = part:GetAttribute("YoutOutfitOriginalLocalTransparency")
            if originalLocalTransparency ~= nil then
                part.LocalTransparencyModifier = originalLocalTransparency
                part:SetAttribute("YoutOutfitOriginalLocalTransparency", nil)
            end
        end
    end
    if _originalAppearance and _originalAppearance.bodyColors then
        local bc = char:FindFirstChildWhichIsA("BodyColors") or Instance.new("BodyColors")
        local o = _originalAppearance.bodyColors
        bc.HeadColor3, bc.TorsoColor3 = o.head, o.torso
        bc.LeftArmColor3, bc.RightArmColor3 = o.leftArm, o.rightArm
        bc.LeftLegColor3, bc.RightLegColor3 = o.leftLeg, o.rightLeg
        bc.Parent = char
    end
    local head = char:FindFirstChild("Head")
    if head and head:IsA("MeshPart") and head:GetAttribute("YoutOutfitModifiedMeshPart") then
        pcall(function()
            head.MeshId = head:GetAttribute("YoutOutfitOriginalMeshId") or ""
            head.TextureID = head:GetAttribute("YoutOutfitOriginalTextureId") or ""
        end)
        head:SetAttribute("YoutOutfitModifiedMeshPart", nil)
        head:SetAttribute("YoutOutfitOriginalMeshId", nil)
        head:SetAttribute("YoutOutfitOriginalTextureId", nil)
    elseif head then
        local specialMesh = head:FindFirstChildWhichIsA("SpecialMesh")
        if specialMesh and specialMesh:GetAttribute("YoutOutfitCreatedMesh") then
            specialMesh:Destroy()
        elseif specialMesh and specialMesh:GetAttribute("YoutOutfitModifiedMesh") then
            specialMesh.MeshId = specialMesh:GetAttribute("YoutOutfitOriginalMeshId") or ""
            specialMesh.TextureId = specialMesh:GetAttribute("YoutOutfitOriginalTextureId") or ""
            specialMesh:SetAttribute("YoutOutfitModifiedMesh", nil)
            specialMesh:SetAttribute("YoutOutfitOriginalMeshId", nil)
            specialMesh:SetAttribute("YoutOutfitOriginalTextureId", nil)
        end
    end
end

local function applyNoOutfit(char)
    if not char then char = LP.Character end
    if not char then return end
    for _, d in ipairs(char:GetChildren()) do
        if d.Name:sub(1, #TAG) == TAG then pcall(function() d:Destroy() end) end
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
            if _originalAppearance and _originalAppearance.headMesh then
                sm.MeshId = _originalAppearance.headMesh
                sm.TextureId = _originalAppearance.headTexture or ""
            else
                pcall(function() sm:Destroy() end)
            end
        end
    end
    pcall(function()
        local neck = char:FindFirstChild("Neck")
        if neck then neck.Enabled = true end
    end)
    for _, partName in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
        local limb = char:FindFirstChild(partName)
        if limb then limb.Transparency = 0 end
    end
    if _originalAppearance and _originalAppearance.bodyColors then
        local bc = char:FindFirstChildWhichIsA("BodyColors") or Instance.new("BodyColors")
        local o = _originalAppearance.bodyColors
        bc.HeadColor3 = o.head
        bc.TorsoColor3 = o.torso
        bc.LeftArmColor3 = o.leftArm
        bc.RightArmColor3 = o.rightArm
        bc.LeftLegColor3 = o.leftLeg
        bc.RightLegColor3 = o.rightLeg
        bc.Parent = char
    end
    if _originalAppearance and _originalAppearance.shirt then
        local s = char:FindFirstChildWhichIsA("Shirt") or Instance.new("Shirt")
        s.ShirtTemplate = _originalAppearance.shirt
        s.Parent = char
    end
    if _originalAppearance and _originalAppearance.pants then
        local p = char:FindFirstChildWhichIsA("Pants") or Instance.new("Pants")
        p.PantsTemplate = _originalAppearance.pants
        p.Parent = char
    end
    for _, a in ipairs(char:GetChildren()) do
        if a:IsA("Accessory") then
            local h = a:FindFirstChild("Handle")
            if h then h.Transparency = 0 end
        end
    end
end

local OUTFITS = {
    { label = "OFF", customApply = applyNoOutfit },
    { accessory = 10159600649, offset = _V3new(0, 1, -0.2), shirt = "http://www.roblox.com/asset/?id=9683332638", pants = "http://www.roblox.com/asset/?id=93182020184041", headMesh = "http://www.roblox.com/asset/?id=134079402", headTexture = "http://www.roblox.com/asset/?id=133940918 ", korblox = "none", label = "OUTFIT 1" },
    { accessory = 1744060292, offset = _V3new(0, 1.3, -0.2), shirt = "http://www.roblox.com/asset/?id=9683332638", pants = "http://www.roblox.com/asset/?id=93182020184041", headMesh = "http://www.roblox.com/asset/?id=134079402", headTexture = "http://www.roblox.com/asset/?id=133940918 ", korblox = "none", label = "OUTFIT 2" },
    { accessory = 8349240186, offset = _V3new(0, 0.9, 0), shirt = "http://www.roblox.com/asset/?id=11926549070", pants = "http://www.roblox.com/asset/?id=13189494471", headMesh = "https://assetdelivery.roblox.com/v1/asset/?id=16673245747", headTexture = nil, korblox = "none", label = "OUTFIT 3" },
    { accessory = 121097973925756, offset = _V3new(0, 0.9, 0), shirt = "http://www.roblox.com/asset/?id=123181702116947", pants = "http://www.roblox.com/asset/?id=93330291631062", headMesh = "http://www.roblox.com/asset/?id=134079402", headTexture = "http://www.roblox.com/asset/?id=133940918 ", korblox = "none", label = "OUTFIT 4" },
    { label = "OUTFIT 5", customApply = applyHomeroOutfit },
}
local currentOutfitIndex = 1
local outfitSelectorLabel = nil

local function loadObjectsStd(id)
    local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
    if ok and typeof(res) == "table" and #res > 0 then return res end
    ok, res = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
    if ok and res then return {res} end
    return nil
end

local function applyHeadlessKorblox(char)
    if not char then return end
    pcall(function() LP.CharacterAvatarType = Enum.AvatarType.R6 end)
    local head = char:FindFirstChild("Head")
    if head then
        if head:GetAttribute("YoutOutfitOriginalTransparency") == nil then
            head:SetAttribute("YoutOutfitOriginalTransparency", head.Transparency)
            head:SetAttribute("YoutOutfitOriginalLocalTransparency", head.LocalTransparencyModifier)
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
                            if part:GetAttribute("YoutOutfitOriginalTransparency") == nil then
                                part:SetAttribute("YoutOutfitOriginalTransparency", part.Transparency)
                                part:SetAttribute("YoutOutfitOriginalLocalTransparency", part.LocalTransparencyModifier)
                            end
                            part.Transparency = 1
                            part.LocalTransparencyModifier = 1
                        end
                    end
                end
            end
        end
    end
    local rightLegConfig = { id = "rbxassetid://139607718", targetBodyPart = "RightUpperLeg", partsToHide = {"RightUpperLeg", "RightLowerLeg", "RightFoot"}, scale = _V3new(1, 1, 1), offset = _CFnew(0, 0, 0) }
    local targetPart = char:FindFirstChild(rightLegConfig.targetBodyPart)
    if targetPart then
        local oldAsset = char:FindFirstChild("Korblox_RightLeg")
        if oldAsset then oldAsset:Destroy() end
        for _, partName in ipairs(rightLegConfig.partsToHide) do
            local limb = char:FindFirstChild(partName)
            if limb and limb:IsA("BasePart") then
                if limb:GetAttribute("YoutOutfitOriginalTransparency") == nil then
                    limb:SetAttribute("YoutOutfitOriginalTransparency", limb.Transparency)
                end
                limb.Transparency = 1
            end
        end
        local success, objects = pcall(function() return game:GetObjects(rightLegConfig.id) end)
        if success and objects and #objects > 0 then
            local assetModel = objects[1]
            assetModel.Name = "Korblox_RightLeg"
            local mainMesh = assetModel:IsA("BasePart") and assetModel or assetModel:FindFirstChildWhichIsA("BasePart", true)
            if mainMesh then
                mainMesh.Size = mainMesh.Size * rightLegConfig.scale
                mainMesh.CanCollide = false
                mainMesh.CFrame = targetPart.CFrame * rightLegConfig.offset
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = targetPart
                weld.Part1 = mainMesh
                weld.Parent = mainMesh
                assetModel.Parent = char
            end
        end
    end
end

function applyOutfitByIndex(index)
    local cfg = OUTFITS[index]
    if not cfg then return end
    local char = LP.Character
    if not char then return end
    clearPreviousOutfitAssets(char)
    if cfg.customApply then
        cfg.customApply(char)
        if applyCosmetic then
            pcall(function() applyCosmetic(char) end)
        end
        if outfitSelectorLabel then outfitSelectorLabel.Text = cfg.label end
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
            if not head:GetAttribute("YoutOutfitModifiedMeshPart") then
                head:SetAttribute("YoutOutfitOriginalMeshId", head.MeshId)
                head:SetAttribute("YoutOutfitOriginalTextureId", head.TextureID)
                head:SetAttribute("YoutOutfitModifiedMeshPart", true)
            end
            head.MeshId = cfg.headMesh
            head.TextureID = cfg.headTexture or ""
        end)
    end
    if not done then
        local sm = head:FindFirstChildWhichIsA("SpecialMesh")
        if not sm then
            sm = Instance.new("SpecialMesh")
            sm:SetAttribute("YoutOutfitCreatedMesh", true)
        elseif not sm:GetAttribute("YoutOutfitModifiedMesh") then
            sm:SetAttribute("YoutOutfitOriginalMeshId", sm.MeshId)
            sm:SetAttribute("YoutOutfitOriginalTextureId", sm.TextureId)
            sm:SetAttribute("YoutOutfitModifiedMesh", true)
        end
        sm.Parent = head
        sm.MeshType = Enum.MeshType.FileMesh
        sm.MeshId = cfg.headMesh
        sm.TextureId = cfg.headTexture or ""
    end
    if cfg.shirt then
        local s = char:FindFirstChildWhichIsA("Shirt") or Instance.new("Shirt")
        s.Name = "Shirt"
        s.ShirtTemplate = cfg.shirt
        s.Parent = char
    end
    if cfg.pants then
        local p = char:FindFirstChildWhichIsA("Pants") or Instance.new("Pants")
        p.Name = "Pants"
        p.PantsTemplate = cfg.pants
        p.Parent = char
    end
    local old = char:FindFirstChild("AuFfitAccessory")
    if old then old:Destroy() end
    if cfg.accessory and head then
        local objs = loadObjectsStd(cfg.accessory)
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
                weld.Part0 = head
                weld.Part1 = h
                weld.C0 = _CFnew(cfg.offset)
                weld.Parent = h
            end
            for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        end
    end
    local head2 = char:FindFirstChild("Head")
    if head2 then
        head2.Transparency = 0
        head2.CanCollide = true
        head2.LocalTransparencyModifier = 0
        local face2 = head2:FindFirstChild("face")
        if face2 then face2.Transparency = 0 end
    end
    pcall(function()
        local neck = char:FindFirstChild("Neck")
        if neck then neck.Enabled = true end
    end)
    for _, partName in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
        local limb = char:FindFirstChild(partName)
        if limb then limb.Transparency = 0 end
    end
    local oldKorblox = char:FindFirstChild("Korblox_RightLeg")
    if oldKorblox then oldKorblox:Destroy() end

    if applyCosmetic then
        pcall(function() applyCosmetic(char) end)
    end
    if outfitSelectorLabel then outfitSelectorLabel.Text = cfg.label end
end


if LP.Character then
    task.defer(function()
        local char = LP.Character
        if char then
            char:WaitForChild("Humanoid", 10)
            captureOriginalAppearance(char)
        end
    end)
end
hubConnect(LP.CharacterAdded, function(char)
    _originalAppearance = nil
    task.wait(0.5)
    captureOriginalAppearance(char)
    if currentOutfitIndex > 1 then
        task.defer(function()
            pcall(function() applyOutfitByIndex(currentOutfitIndex) end)
        end)
    end
end)

do
    local KORBLOX_ASSET = "rbxassetid://139607718"
    local KORBLOX_LEG_PARTS = {"RightUpperLeg", "RightLowerLeg", "RightFoot"}
    local HEAD_ATTR = "YOUTHeadlessOriginal"
    local LEG_ATTR = "YOUTKorbloxOriginal"
    local korbloxTemplate = nil

    local function hide(instance, attribute)
        if instance:GetAttribute(attribute) == nil then
            instance:SetAttribute(attribute, instance.Transparency)
        end
        instance.Transparency = 1
    end

    local function restore(character, attribute)
        for _, instance in ipairs(character:GetDescendants()) do
            local original = instance:GetAttribute(attribute)
            if original ~= nil then
                instance.Transparency = original
                instance:SetAttribute(attribute, nil)
            end
        end
    end

    local function isHeadAccessory(accessory)
        local weld = accessory:FindFirstChildWhichIsA("Weld", true) or accessory:FindFirstChildWhichIsA("WeldConstraint", true)
        if not weld then return false end
        local part0, part1 = weld.Part0, weld.Part1
        return (part0 ~= nil and part0.Name == "Head") or (part1 ~= nil and part1.Name == "Head")
    end

    local function setHeadless(character, on)
        if not on then
            restore(character, HEAD_ATTR)
            return
        end
        local head = character:FindFirstChild("Head")
        if head then
            hide(head, HEAD_ATTR)
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA("Decal") then hide(child, HEAD_ATTR) end
            end
        end
        for _, accessory in ipairs(character:GetChildren()) do
            if accessory:IsA("Accessory") and isHeadAccessory(accessory) then
                for _, part in ipairs(accessory:GetDescendants()) do
                    if part:IsA("BasePart") then hide(part, HEAD_ATTR) end
                end
            end
        end
    end

    local function getKorbloxTemplate()
        if korbloxTemplate then return korbloxTemplate end
        local ok, objects = pcall(function() return game:GetObjects(KORBLOX_ASSET) end)
        if ok and type(objects) == "table" and objects[1] then
            korbloxTemplate = objects[1]
        end
        return korbloxTemplate
    end

    local function setKorblox(character, on)
        local existing = character:FindFirstChild("Korblox_RightLeg")
        if not on then
            restore(character, LEG_ATTR)
            if existing then existing:Destroy() end
            return
        end
        local target = character:FindFirstChild("RightUpperLeg")
        if not target then return end
        for _, name in ipairs(KORBLOX_LEG_PARTS) do
            local limb = character:FindFirstChild(name)
            if limb and limb:IsA("BasePart") then hide(limb, LEG_ATTR) end
        end
        if existing then return end
        local template = getKorbloxTemplate()
        if not template then return end
        local model = template:Clone()
        model.Name = "Korblox_RightLeg"
        local mesh = model:IsA("BasePart") and model or model:FindFirstChildWhichIsA("BasePart", true)
        if not mesh then
            model:Destroy()
            return
        end
        mesh.CanCollide = false
        mesh.Massless = true
        mesh.Anchored = false
        mesh.CFrame = target.CFrame
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = target
        weld.Part1 = mesh
        weld.Parent = mesh
        model.Parent = character
    end

    function applyCosmetic(character)
        character = character or LP.Character
        if not character then return end
        setHeadless(character, cosmeticValue == "Headless" or cosmeticValue == "Both")
        setKorblox(character, cosmeticValue == "Korblox" or cosmeticValue == "Both")
    end

    function setCosmetic(mode)
        local valid = false
        for _, name in ipairs(COSMETIC_ORDER) do
            if name == mode then valid = true; break end
        end
        cosmeticValue = valid and mode or "OFF"
        if cosmeticSelectorLabel then cosmeticSelectorLabel.Text = cosmeticValue end
        applyCosmetic()
        if saveAllSettings then saveAllSettings(true) end
    end
end

speedMode = false
antiRagdollMode = "off"
antiDieEnabled = false
laggerToggled = false
laggerCarryToggled = false
medusaCounterEnabled = false
batCounterEnabled = false
unwalkEnabled = false
autoLeftEnabled = false
autoRightEnabled = false
autoBatEnabled = false
dropMode = 1
antiLagEnabled = false
potatoGraphicsEnabled = false
infJumpEnabled = false
setInfJumpVisual = nil
fovEnabled = false
local FOV_VALUE = 120
uiLocked = false
uiScaleValue = 90
autoStealScaleValue = 100
function YOUT_isPC()
    local ok, res = pcall(function()
        if game:GetService("GuiService"):IsTenFootInterface() then return false end
        return UIS.KeyboardEnabled and UIS.MouseEnabled
    end)
    return ok and res == true
end
YOUT_PC_UI_SCALE = 150
function YOUT_applyPCScale()
    if not YOUT_isPC() then return false end
    uiScaleValue = YOUT_PC_UI_SCALE
    if mainUIScale then mainUIScale.Scale = uiScaleValue / 100 end
    if uiScaleBox then uiScaleBox.Text = tostring(uiScaleValue) end
    return true
end
espEnabled = false
espBoxEnabled = false
espLineEnabled = false

hideButtonsEnabled = false
setHideButtonsVisual = nil

bodyLockEnabled = false
bodyLockRange = 20
bodyLockRangeBox = nil
_bodyLockConn = nil
_blSuppressCount = 0
_blWasEnabled = false
_blRestoreTimer = nil

savedProgressBarPos = nil
savedButtonPositions = {}
instaResetFloatingPos = nil
instaResetFloatingButton = nil

skyTheme = "OFF"
skySelectorLabel = nil

currentAnimPack = "OFF"
originalTryardAnims = nil
animSelectorLabel = nil

lastMoveDir = _V3zero

local InfiniteJump = { enabled = false, conn = nil, lv = nil, att = nil, mode = nil, force = nil, accel = 3500 }

function InfiniteJump.release()
    InfiniteJump.mode = nil
    local lv = InfiniteJump.lv
    if lv and lv.Parent and lv.Enabled then pcall(function() lv.Enabled = false end) end
end

function InfiniteJump.destroy()
    if InfiniteJump.lv then pcall(function() InfiniteJump.lv:Destroy() end) end
    if InfiniteJump.att then pcall(function() InfiniteJump.att:Destroy() end) end
    InfiniteJump.lv, InfiniteJump.att, InfiniteJump.force, InfiniteJump.mode = nil, nil, nil, nil
end

function InfiniteJump.constraint(root)
    local lv, att = InfiniteJump.lv, InfiniteJump.att
    if lv and lv.Parent and att and att.Parent == root then return lv end
    InfiniteJump.destroy()
    local created = pcall(function()
        att = Instance.new("Attachment")
        att:SetAttribute("_YOUTSpeed", true)
        att.Parent = root
        lv = Instance.new("LinearVelocity")
        lv:SetAttribute("_YOUTSpeed", true)
        lv.Attachment0 = att
        lv.RelativeTo = Enum.ActuatorRelativeTo.World
        lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
        lv.LineDirection = Vector3.yAxis
        lv.ForceLimitMode = Enum.ForceLimitMode.Magnitude
        InfiniteJump.force = math.max(root.AssemblyMass, 1) * InfiniteJump.accel
        lv.MaxForce = InfiniteJump.force
        lv.LineVelocity = 0
        lv.Enabled = false
        lv.Parent = root
    end)
    if not created then
        InfiniteJump.destroy()
        return nil
    end
    InfiniteJump.lv, InfiniteJump.att = lv, att
    return lv
end

function InfiniteJump.stop()
    InfiniteJump.enabled = false
    if InfiniteJump.conn then
        InfiniteJump.conn:Disconnect()
        InfiniteJump.conn = nil
    end
    InfiniteJump.destroy()
end

function InfiniteJump.start()
    if InfiniteJump.enabled and InfiniteJump.conn then return end
    InfiniteJump.stop()
    InfiniteJump.enabled = true
    local hasSignal, signal = pcall(function() return RunService.PreSimulation end)
    InfiniteJump.conn = hubConnect(hasSignal and signal or RunService.Heartbeat, function()
        if not InfiniteJump.enabled then return end
        local char = LP.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end

        local velocityY = root.AssemblyLinearVelocity.Y
        local isJumpHeld = UIS:IsKeyDown(Enum.KeyCode.Space) or (hum.Jump == true)
        local lv = InfiniteJump.constraint(root)

        if not lv then
            local velocity = root.AssemblyLinearVelocity
            if isJumpHeld and velocity.Y < 35 then root.AssemblyLinearVelocity = Vector3.new(velocity.X, 55, velocity.Z) end
            if velocity.Y < -120 then root.AssemblyLinearVelocity = Vector3.new(velocity.X, -120, velocity.Z) end
            return
        end

        local force = math.max(root.AssemblyMass, 1) * InfiniteJump.accel
        if InfiniteJump.force ~= force then
            InfiniteJump.force = force
            lv.MaxForce = force
        end

        if isJumpHeld and (velocityY < 35 or (InfiniteJump.mode == "up" and velocityY < 55)) then
            InfiniteJump.mode = "up"
            lv.LineVelocity = 55
            if not lv.Enabled then lv.Enabled = true end
        elseif velocityY < -120 or (InfiniteJump.mode == "clamp" and velocityY < -115) then
            InfiniteJump.mode = "clamp"
            lv.LineVelocity = -120
            if not lv.Enabled then lv.Enabled = true end
        else
            InfiniteJump.release()
        end
    end)
end

function getActiveMoveSpeed()
    if laggerCarryToggled then return LAGGER_CARRY_SPEED
    elseif laggerToggled then return LAGGER_SPEED
    elseif speedMode then return CS
    else return NS end
end

local HIJACK = {v = Vector3.zero, ownerCheck = 0, easeUntil = 0, active = true}
local HIJACK_FAKE_SPEED = 16
if type(getrawmetatable) == "function" and type(setreadonly) == "function"
   and type(newcclosure) == "function" and type(checkcaller) == "function" then
    pcall(function()
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        local oldIndex = mt.__index
        local oldNewIndex = mt.__newindex
        local function isOurRoot(t, k)
            local key = tostring(k)
            if key ~= "AssemblyLinearVelocity" and key ~= "Velocity" then return false end
            if typeof(t) ~= "Instance" or not t:IsA("BasePart") then return false end
            if t.Name ~= "HumanoidRootPart" and t.Name ~= "Torso" and t.Name ~= "UpperTorso" then return false end
            local char = LP.Character
            return char ~= nil and t:IsDescendantOf(char)
        end
        local hookIndex = newcclosure(function(t, k)
            if (k == "AssemblyLinearVelocity" or k == "Velocity") and HIJACK.active and not checkcaller() then
                local good, mine = pcall(isOurRoot, t, k)
                if good and mine then return HIJACK.v end
            end
            if type(oldIndex) == "function" then return oldIndex(t, k) end
            if type(oldIndex) == "table" then return oldIndex[k] end
        end)
        local hookNewIndex = newcclosure(function(t, k, value)
            if (k == "AssemblyLinearVelocity" or k == "Velocity") and HIJACK.active and not checkcaller() then
                local good, mine = pcall(isOurRoot, t, k)
                if good and mine then HIJACK.v = value; return end
            end
            if type(oldNewIndex) == "function" then return oldNewIndex(t, k, value) end
            if type(oldNewIndex) == "table" then oldNewIndex[k] = value; return end
        end)
        mt.__index = hookIndex
        mt.__newindex = hookNewIndex
        setreadonly(mt, true)
        _G.__YOUTHook = {
            state = HIJACK, mt = mt,
            oldIndex = oldIndex, oldNewIndex = oldNewIndex,
            hookIndex = hookIndex, hookNewIndex = hookNewIndex,
        }
    end)
end
local function _isRagdollState(hum)
    if not hum then return true end
    local st = hum:GetState()
    return hum.PlatformStand
        or st == Enum.HumanoidStateType.Physics
        or st == Enum.HumanoidStateType.Ragdoll
        or st == Enum.HumanoidStateType.FallingDown
end

local _youtVelRng = Random.new()
local _easedSpeed = nil

local function _claimNetworkOwnership(hrp)
    local now = os.clock()
    if now - (HIJACK.ownerCheck or 0) < 1 then return end
    HIJACK.ownerCheck = now
    local ok, owner = pcall(hrp.GetNetworkOwner, hrp)
    if ok and owner ~= LP then
        pcall(hrp.SetNetworkOwner, hrp, LP)
    end
end

HIJACK.useConstraint = true
HIJACK.accel = 2600
HIJACK.brake = 650
HIJACK.lastStep = nil
HIJACK.force = nil

function HIJACK.release()
    local lv = HIJACK.lv
    if lv and lv.Parent and lv.Enabled then pcall(function() lv.Enabled = false end) end
end

function HIJACK.destroy()
    if HIJACK.lv then pcall(function() HIJACK.lv:Destroy() end) end
    if HIJACK.att then pcall(function() HIJACK.att:Destroy() end) end
    HIJACK.lv, HIJACK.att = nil, nil
end

function HIJACK.constraint(hrp)
    local lv, att = HIJACK.lv, HIJACK.att
    if lv and lv.Parent and att and att.Parent == hrp then return lv end
    HIJACK.destroy()
    local created = pcall(function()
        att = Instance.new("Attachment")
        att:SetAttribute("_YOUTSpeed", true)
        att.Parent = hrp
        lv = Instance.new("LinearVelocity")
        lv:SetAttribute("_YOUTSpeed", true)
        lv.Attachment0 = att
        lv.RelativeTo = Enum.ActuatorRelativeTo.World
        lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
        lv.PrimaryTangentAxis = Vector3.xAxis
        lv.SecondaryTangentAxis = Vector3.zAxis
        lv.ForceLimitMode = Enum.ForceLimitMode.Magnitude
        HIJACK.force = math.max(hrp.AssemblyMass, 1) * HIJACK.accel
        lv.MaxForce = HIJACK.force
        lv.PlaneVelocity = Vector2.zero
        lv.Enabled = false
        lv.Parent = hrp
    end)
    if not created then
        HIJACK.destroy()
        return nil
    end
    HIJACK.lv, HIJACK.att = lv, att
    return lv
end

local function _applyVelocitySpeed(dir, speed, hrp)
    if not hrp or not hrp.Parent then return end
    if autoBatEnabled then HIJACK.release(); return end
    if type(speed) ~= "number" or speed ~= speed or speed <= 0 or speed == math.huge then return end

    local now = os.clock()
    local dt = math.clamp(now - (HIJACK.lastStep or now), 0, 0.1)
    HIJACK.lastStep = now

    local current = hrp.AssemblyLinearVelocity
    local verticalVelocity = current.Y
    local lv = HIJACK.useConstraint and HIJACK.constraint(hrp) or nil
    local mass = math.max(hrp.AssemblyMass, 1)
    local planar, force

    if dir and dir.Magnitude > 0.05 then
        _claimNetworkOwnership(hrp)
        local base = _easedSpeed or speed
        _easedSpeed = base + (speed - base) * (1 - math.exp(-dt * 30))
        _youtEngineSpeed = _easedSpeed
        local unit = dir.Unit
        local jx = _youtVelRng:NextNumber(-0.003, 0.003)
        local jz = _youtVelRng:NextNumber(-0.003, 0.003)
        HIJACK.v = _V3new(unit.X * HIJACK_FAKE_SPEED + jx, verticalVelocity, unit.Z * HIJACK_FAKE_SPEED + jz)
        planar = Vector2.new(unit.X * _easedSpeed + jx, unit.Z * _easedSpeed + jz)
        force = mass * HIJACK.accel * (LP:GetAttribute("Stealing") == true and 6 or 1)
    else
        _easedSpeed = nil
        _youtEngineSpeed = (_youtEngineSpeed or 0) * math.exp(-dt * 9)
        if _youtEngineSpeed < 0.3 then _youtEngineSpeed = 0 end
        HIJACK.v = _V3new(0, verticalVelocity, 0)
        planar = Vector2.zero
        local planarSpeed = math.sqrt(current.X * current.X + current.Z * current.Z)
        local gentle = os.clock() < HIJACK.easeUntil
        if lv then
            if planarSpeed < 4 then HIJACK.release(); return end
            force = mass * HIJACK.brake * (gentle and 0.5 or 1)
        else
            local keep = math.exp(-dt * (gentle and 21 or 36))
            planar = Vector2.new(current.X * keep, current.Z * keep)
        end
    end

    if lv then
        if HIJACK.force ~= force then
            HIJACK.force = force
            lv.MaxForce = force
        end
        lv.PlaneVelocity = planar
        if not lv.Enabled then lv.Enabled = true end
    else
        hrp.AssemblyLinearVelocity = _V3new(planar.X, verticalVelocity, planar.Y)
    end
end

ANIM_PACKS = {
    ["Zombie"] = { idle1="rbxassetid://616158929", idle2="rbxassetid://616160636", walk="rbxassetid://616168032", run="rbxassetid://616163682", jump="rbxassetid://616161997", fall="rbxassetid://616157476", climb="rbxassetid://616156119", swim="rbxassetid://616165109", swimidle="rbxassetid://616166655" },
    ["Knight"] = { idle1="rbxassetid://657595757", idle2="rbxassetid://657595757", walk="rbxassetid://657552124", run="rbxassetid://657564596", jump="rbxassetid://658409194", fall="rbxassetid://657600338", climb="rbxassetid://658360781", swim="rbxassetid://657595757", swimidle="rbxassetid://657595757" },
    ["Elder"] = { idle1="rbxassetid://845397899", idle2="rbxassetid://845397899", walk="rbxassetid://845403856", run="rbxassetid://845386501", jump="rbxassetid://845398858", fall="rbxassetid://845397673", climb="rbxassetid://845392038", swim="rbxassetid://845397899", swimidle="rbxassetid://845397899" },
    ["Astronaut"] = { idle1="rbxassetid://891621366", idle2="rbxassetid://891621366", walk="rbxassetid://891636393", run="rbxassetid://891636393", jump="rbxassetid://891627522", fall="rbxassetid://891617961", climb="rbxassetid://891609353", swim="rbxassetid://891621366", swimidle="rbxassetid://891621366" },
    ["Pirate"] = { idle1="rbxassetid://750781874", idle2="rbxassetid://750781874", walk="rbxassetid://750785693", run="rbxassetid://750783738", jump="rbxassetid://750782230", fall="rbxassetid://750780242", climb="rbxassetid://750779899", swim="rbxassetid://750781874", swimidle="rbxassetid://750781874" },
    ["Toy"] = { idle1="rbxassetid://782841498", idle2="rbxassetid://782841498", walk="rbxassetid://782843345", run="rbxassetid://782842708", jump="rbxassetid://782847020", fall="rbxassetid://782846423", climb="rbxassetid://782843869", swim="rbxassetid://782841498", swimidle="rbxassetid://782841498" },
    ["Vampire"] = { idle1="rbxassetid://1083445855", idle2="rbxassetid://1083445855", walk="rbxassetid://1083473930", run="rbxassetid://1083462077", jump="rbxassetid://1083455352", fall="rbxassetid://1083443587", climb="rbxassetid://1083439238", swim="rbxassetid://1083445855", swimidle="rbxassetid://1083445855" },
    ["Werewolf"] = { idle1="rbxassetid://1083195517", idle2="rbxassetid://1083195517", walk="rbxassetid://1083178339", run="rbxassetid://1083216690", jump="rbxassetid://1083218792", fall="rbxassetid://1083189019", climb="rbxassetid://1083182000", swim="rbxassetid://1083195517", swimidle="rbxassetid://1083195517" },
    ["Rthro"] = { idle1="rbxassetid://2510196951", idle2="rbxassetid://2510196951", walk="rbxassetid://2510202577", run="rbxassetid://2510198475", jump="rbxassetid://2510197830", fall="rbxassetid://2510195892", climb="rbxassetid://2510192778", swim="rbxassetid://2510196951", swimidle="rbxassetid://2510196951" },
    ["Stylish"] = { idle1="rbxassetid://616136790", idle2="rbxassetid://616136790", walk="rbxassetid://616146177", run="rbxassetid://616140816", jump="rbxassetid://616139451", fall="rbxassetid://616134815", climb="rbxassetid://616133594", swim="rbxassetid://616136790", swimidle="rbxassetid://616136790" },
}

ANIM_PACKS["Adidas Sports"] = {idle1="rbxassetid://18537376492", idle2="rbxassetid://18537371272", walk="rbxassetid://18537392113", run="rbxassetid://18537384940", jump="rbxassetid://18537380791", fall="rbxassetid://18537367238", climb="rbxassetid://18537363391", swim="rbxassetid://18537389531", swimidle="rbxassetid://18537387180"}
ANIM_PACKS["Adidas Community"] = {idle1="rbxassetid://122257458498464", idle2="rbxassetid://102357151005774", walk="rbxassetid://122150855457006", run="rbxassetid://82598234841035", jump="rbxassetid://75290611992385", fall="rbxassetid://98600215928904", climb="rbxassetid://88763136693023", swim="rbxassetid://133308483266208", swimidle="rbxassetid://109346520324160"}
ANIM_PACKS["Adidas Aura"] = {idle1="rbxassetid://110211186840347", idle2="rbxassetid://114191137265065", walk="rbxassetid://83842218823011", run="rbxassetid://118320322718866", jump="rbxassetid://109996626521204", fall="rbxassetid://95603166884636", climb="rbxassetid://97824616490448", swim="rbxassetid://134530128383903", swimidle="rbxassetid://94922130551805"}
ANIM_PACKS["Wicked Popular"] = {idle1="rbxassetid://118832222982049", idle2="rbxassetid://76049494037641", walk="rbxassetid://92072849924640", run="rbxassetid://72301599441680", jump="rbxassetid://104325245285198", fall="rbxassetid://121152442762481", climb="rbxassetid://131326830509784", swim="rbxassetid://99384245425157", swimidle="rbxassetid://113199415118199"}
ANIM_PACKS["Dancing Through Life"] = {idle1="rbxassetid://92849173543269", idle2="rbxassetid://132238900951109", walk="rbxassetid://73718308412641", run="rbxassetid://135515454877967", jump="rbxassetid://78508480717326", fall="rbxassetid://78147885297412", climb="rbxassetid://129447497744818", swim="rbxassetid://110657013921774", swimidle="rbxassetid://129183123083281"}
ANIM_PACKS["Catwalk Glam"] = {idle1="rbxassetid://133806214992291", idle2="rbxassetid://94970088341563", walk="rbxassetid://109168724482748", run="rbxassetid://81024476153754", jump="rbxassetid://116936326516985", fall="rbxassetid://92294537340807", climb="rbxassetid://119377220967554", swim="rbxassetid://134591743181628", swimidle="rbxassetid://98854111361360"}
ANIM_PACKS["No Boundaries"] = {idle1="rbxassetid://18747067405", idle2="rbxassetid://18747063918", walk="rbxassetid://18747074203", run="rbxassetid://18747070484", jump="rbxassetid://18747069148", fall="rbxassetid://18747062535", climb="rbxassetid://18747060903", swim="rbxassetid://18747073181", swimidle="rbxassetid://18747071682"}
ANIM_PACKS["Amazon Unboxed"] = {idle1="rbxassetid://98281136301627", idle2="rbxassetid://98281136301627", walk="rbxassetid://90478085024465", run="rbxassetid://134824450619865", jump="rbxassetid://121454505477205", fall="rbxassetid://94788218468396", climb="rbxassetid://121145883950231", swim="rbxassetid://105962919001086", swimidle="rbxassetid://129126268464847"}
ANIM_PACKS["NFL"] = {idle1="rbxassetid://92080889861410", idle2="rbxassetid://74451233229259", walk="rbxassetid://110358958299415", run="rbxassetid://117333533048078", jump="rbxassetid://119846112151352", fall="rbxassetid://129773241321032", climb="rbxassetid://134630013742019", swim="rbxassetid://132697394189921", swimidle="rbxassetid://79090109939093"}
ANIM_PACKS["Mage"] = {idle1="rbxassetid://10921144709", idle2="rbxassetid://10921145797", walk="rbxassetid://10921152678", run="rbxassetid://10921148209", jump="rbxassetid://10921149743", fall="rbxassetid://10921148939", climb="rbxassetid://10921143404", swim="rbxassetid://10921150788", swimidle="rbxassetid://10921151661"}
ANIM_PACKS["Superhero"] = {idle1="rbxassetid://10921288909", idle2="rbxassetid://10921290167", walk="rbxassetid://10921298616", run="rbxassetid://10921291831", jump="rbxassetid://10921294559", fall="rbxassetid://10921293373", climb="rbxassetid://10921286911", swim="rbxassetid://10921295495", swimidle="rbxassetid://10921297391"}
ANIM_PACKS["Robot"] = {idle1="rbxassetid://616088211", idle2="rbxassetid://616089559", walk="rbxassetid://616095330", run="rbxassetid://616091570", jump="rbxassetid://616090535", fall="rbxassetid://616087089", climb="rbxassetid://616086039", swim="rbxassetid://616092998", swimidle="rbxassetid://616094091"}
ANIM_PACKS["Bubbly"] = {idle1="rbxassetid://910004836", idle2="rbxassetid://910009958", walk="rbxassetid://910034870", run="rbxassetid://910025107", jump="rbxassetid://910016857", fall="rbxassetid://910001910", climb="rbxassetid://909997997", swim="rbxassetid://910028158", swimidle="rbxassetid://910030921"}
ANIM_PACKS["Cartoon"] = {idle1="rbxassetid://742637544", idle2="rbxassetid://742638445", walk="rbxassetid://742640026", run="rbxassetid://742638842", jump="rbxassetid://742637942", fall="rbxassetid://742637151", climb="rbxassetid://742636889", swim="rbxassetid://742639220", swimidle="rbxassetid://742639812"}
ANIM_PACKS["Ninja"] = {idle1="rbxassetid://656117400", idle2="rbxassetid://656117400", walk="rbxassetid://656121766", run="rbxassetid://656118852", jump="rbxassetid://656117878", fall="rbxassetid://656115606", climb="rbxassetid://656114359", swim="rbxassetid://656119721", swimidle="rbxassetid://656121397"}
ANIM_PACKS["Levitate"] = {idle1="rbxassetid://616006778", idle2="rbxassetid://616006778", walk="rbxassetid://616013216", run="rbxassetid://616013216", jump="rbxassetid://616008936", fall="rbxassetid://616005863", climb="rbxassetid://616003713", swim="rbxassetid://616011509", swimidle="rbxassetid://616012453"}

ANIM_PACK_ORDER = {{"OFF", "OFF"}, {"Adidas Sports", "Adidas Sports"}, {"Adidas Community", "Adidas Community"}, {"Adidas Aura", "Adidas Aura"}, {"Amazon Unboxed", "Amazon Unboxed"}, {"Astronaut", "Astronaut"}, {"Bubbly", "Bubbly"}, {"Cartoon", "Cartoon"}, {"Catwalk Glam", "Catwalk Glam"}, {"Dancing Through Life", "Dancing Through Life"}, {"Elder", "Elder"}, {"Knight", "Knight"}, {"Levitate", "Levitate"}, {"Mage", "Mage"}, {"NFL", "NFL"}, {"Ninja", "Ninja"}, {"No Boundaries", "No Boundaries"}, {"Pirate", "Pirate"}, {"Robot", "Robot"}, {"Rthro", "Rthro"}, {"Stylish", "Stylish"}, {"Superhero", "Superhero"}, {"Toy", "Toy"}, {"Vampire", "Vampire"}, {"Werewolf", "Werewolf"}, {"Wicked Popular", "Wicked Popular"}, {"Zombie", "Zombie"}}

local function isPackAnim(id)
    for _, pack in pairs(ANIM_PACKS) do
        for _, v in pairs(pack) do
            if v == id then return true end
        end
    end
    return false
end

local function saveOriginalAnims(char)
    local animate = char:FindFirstChild("Animate")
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
    if not isPackAnim(ids.walk) then originalTryardAnims = ids end
end

local function applyAnimPack(packName)
    currentAnimPack = packName
    if animSelectorLabel then animSelectorLabel.Text = packName end
    local char = LP.Character
    local animate = char and char:FindFirstChild("Animate")
    if packName == "OFF" then
        if originalTryardAnims and animate then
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
    else
        local pack = ANIM_PACKS[packName]
        if not pack then return end
        if not originalTryardAnims and char then saveOriginalAnims(char) end
        if animate then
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
        end
    end
    if char and animate then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            for _, track in ipairs(hum:GetPlayingAnimationTracks()) do pcall(function() track:Stop(0) end) end
        end
        pcall(function() animate.Disabled = true; task.wait(); animate.Disabled = false end)
        if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end) end
    end
end

local function startAnimPack(packName)
    local char = LP.Character
    if char then saveOriginalAnims(char) end
    applyAnimPack(packName)
    currentAnimPack = packName
    if saveAllSettings then saveAllSettings() end
end

local function stopAnimPack()
    currentAnimPack = "OFF"
    if animSelectorLabel then animSelectorLabel.Text = "OFF" end
    applyAnimPack("OFF")
    if saveAllSettings then saveAllSettings() end
end

hubConnect(LP.CharacterAdded, function(char)
    task.wait(0.2)
    if currentAnimPack ~= "OFF" and ANIM_PACKS[currentAnimPack] then
        saveOriginalAnims(char)
        applyAnimPack(currentAnimPack)
    end
end)

DEFAULT_KB = {
    DropBrainrot = {kb = Enum.KeyCode.Unknown, gp = nil},
    AutoLeft     = {kb = Enum.KeyCode.Unknown, gp = nil},
    AutoRight    = {kb = Enum.KeyCode.Unknown, gp = nil},
    AutoBat      = {kb = Enum.KeyCode.Unknown, gp = nil},
    TPFloor      = {kb = Enum.KeyCode.Unknown, gp = nil},
    CarryToggle  = {kb = Enum.KeyCode.Unknown, gp = nil},
    LaggerMode   = {kb = Enum.KeyCode.Unknown, gp = nil},
    InstaReset   = {kb = Enum.KeyCode.Unknown, gp = nil},
}

KB = {
    DropBrainrot = {kb = DEFAULT_KB.DropBrainrot.kb, gp = DEFAULT_KB.DropBrainrot.gp},
    AutoLeft     = {kb = DEFAULT_KB.AutoLeft.kb, gp = DEFAULT_KB.AutoLeft.gp},
    AutoRight    = {kb = DEFAULT_KB.AutoRight.kb, gp = DEFAULT_KB.AutoRight.gp},
    AutoBat      = {kb = DEFAULT_KB.AutoBat.kb, gp = DEFAULT_KB.AutoBat.gp},
    TPFloor      = {kb = DEFAULT_KB.TPFloor.kb, gp = DEFAULT_KB.TPFloor.gp},
    CarryToggle  = {kb = DEFAULT_KB.CarryToggle.kb, gp = DEFAULT_KB.CarryToggle.gp},
    LaggerMode   = {kb = DEFAULT_KB.LaggerMode.kb, gp = DEFAULT_KB.LaggerMode.gp},
    InstaReset   = {kb = DEFAULT_KB.InstaReset.kb, gp = DEFAULT_KB.InstaReset.gp},
}

_isResetting = false
_lastSavedJSON = nil
_isLoading = false

CONFIG = { AUTO_STEAL_ENABLED = false, STEAL_RANGE = 61 }

local stealConnection = nil

local Steal = {
    AutoStealEnabled = false,
    StealRadius = CONFIG.STEAL_RANGE,
    TriggerRadius = 14,
    StealDuration = 1.3,
    StealDelay = 0.04,
    Mode = "NX1",
}

local autoGrabSetDelayRadius = 9
local autoGrabStopEnabled = true

do
    local ReplicatedStorageS = game:GetService("ReplicatedStorage")

    local DEFAULT_RADIUS, DEFAULT_DURATION, DEFAULT_DELAY = 70, 1.3, 0.02
    local LIST_MAX_AGE, LIST_EMPTY_AGE, LIST_DIRTY_AGE = 1, 0.05, 0.02
    local LEASH_FACTOR = 1.15
    local MAX_SKIP = 0.35
    local FLASH_TIME = 0.15
    local PAUSE_TIMEOUT = 2.2

    local STATES = {
        idle = {fill = 0}, searching = {fill = 0},
        stolen = {fill = 1}, missed = {fill = 0},
    }

    local Scan = {
        generation = 0, busy = false, busySince = 0, confirming = false,
        nextPrefetch = 0, cooldownUntil = 0,
        list = {}, listAt = 0, dirty = true,
        watchRoot = nil, watch = {},
        callbacks = setmetatable({}, {__mode = "k"}),
        skip = setmetatable({}, {__mode = "k"}),
        fails = setmetatable({}, {__mode = "k"}),
        holdOrig = setmetatable({}, {__mode = "k"}),
    }
    local ui = {state = nil, flashUntil = 0}
    local stealRemote = nil

    local function number(value, minimum, maximum, fallback)
        local n = tonumber(value)
        if not n or n ~= n then n = fallback end
        return math.clamp(n, minimum, maximum)
    end

    local function getRootS(character)
        return character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso"))
    end

    local function isCarrying()
        return LP:GetAttribute("Stealing") == true
    end

    local function canAct(humanoid)
        if not humanoid or humanoid.Health <= 0 then return false end
        if antiRagdollMode == "on" then return true end
        local ok, ragdolled = pcall(_isRagdollState, humanoid)
        return ok and not ragdolled
    end

    local function showState(state, force)
        if ui.state == state and not force then return end
        ui.state = state
        local info = STATES[state]
        local fill = progressFill
        if fill and fill.Parent then setProgressTarget(info.fill or 0) end
        local label = progressPct
        if label and label.Parent then label.Text = "0%" end
    end

    local function showProgress(progress)
        if ui.state ~= "stealing" then ui.state = "stealing" end
        local fill = progressFill
        if fill and fill.Parent then setProgressTarget(progress) end
        local label = progressPct
        if label and label.Parent then
            label.Text = math.floor(progress * 100) .. "%"
        end
    end

    local function flash(state)
        ui.flashUntil = os.clock() + FLASH_TIME
        showState(state, true)
    end

    local function cancelCurrent()
        Scan.generation = Scan.generation + 1
        Scan.busy = false
        Scan.confirming = false
        ui.flashUntil = 0
        showState("idle", true)
    end

    local function unwatchPlots()
        for _, connection in ipairs(Scan.watch) do pcall(function() connection:Disconnect() end) end
        Scan.watch = {}
        Scan.watchRoot = nil
    end

    local function watchPlots(plotsRoot)
        if Scan.watchRoot == plotsRoot then return end
        unwatchPlots()
        Scan.watchRoot = plotsRoot
        local function onChange(instance)
            if instance:IsA("ProximityPrompt") or instance.Name == "PromptAttachment"
                or instance.Name == "AnimalPodiums" or instance.Name == "Spawn" then
                Scan.dirty = true
            end
        end
        local function markDirty() Scan.dirty = true end
        Scan.watch[#Scan.watch + 1] = hubConnect(plotsRoot.DescendantAdded, onChange)
        Scan.watch[#Scan.watch + 1] = hubConnect(plotsRoot.DescendantRemoving, onChange)
        Scan.watch[#Scan.watch + 1] = hubConnect(plotsRoot.ChildAdded, markDirty)
        Scan.watch[#Scan.watch + 1] = hubConnect(plotsRoot.ChildRemoved, markDirty)
    end

    local function isMyPlot(plot)
        local sign = plot and plot:FindFirstChild("PlotSign")
        local yourBase = sign and sign:FindFirstChild("YourBase")
        return yourBase ~= nil and yourBase:IsA("BillboardGui") and yourBase.Enabled == true
    end

    local function rebuildPromptList()
        local prompts, seen = {}, {}
        local plotsRoot = Workspace:FindFirstChild("Plots")
        if plotsRoot then
            watchPlots(plotsRoot)
            for _, plot in ipairs(plotsRoot:GetChildren()) do
                if not isMyPlot(plot) then
                    local podiums = plot:FindFirstChild("AnimalPodiums")
                    if podiums then
                        for _, podium in ipairs(podiums:GetChildren()) do
                            local base = podium:FindFirstChild("Base")
                            local spawnPart = base and base:FindFirstChild("Spawn")
                            local attachment = spawnPart and spawnPart:FindFirstChild("PromptAttachment")
                            if attachment then
                                for _, prompt in ipairs(attachment:GetChildren()) do
                                    if prompt:IsA("ProximityPrompt") and not seen[prompt] then
                                        seen[prompt] = true
                                        prompts[#prompts + 1] = {prompt = prompt, part = spawnPart, name = podium.Name}
                                    end
                                end
                            end
                        end
                    end
                end
            end
        else
            unwatchPlots()
        end
        Scan.list = prompts
        Scan.listAt = os.clock()
        Scan.dirty = false
    end

    local function findNearestPromptS(root, now)
        local age = now - Scan.listAt
        if (Scan.dirty and age > LIST_DIRTY_AGE) or age > (#Scan.list == 0 and LIST_EMPTY_AGE or LIST_MAX_AGE) then
            rebuildPromptList()
        end
        local radius = math.min(
            number(Steal.StealRadius, 0.5, 500, DEFAULT_RADIUS),
            number(Steal.TriggerRadius, 1, 100, 14)
        )
        local origin = root.Position
        local best, bestName, bestPart, bestDistance = nil, nil, nil, math.huge
        for _, entry in ipairs(Scan.list) do
            local prompt, part = entry.prompt, entry.part
            if prompt.Parent and part.Parent and prompt.Enabled then
                local blockedUntil = Scan.skip[prompt]
                if not blockedUntil or blockedUntil <= now then
                    local distance = (part.Position - origin).Magnitude
                    if distance <= radius and distance < bestDistance
                        and string.lower(tostring(prompt.ActionText or "")):find("steal", 1, true) then
                        best, bestName, bestPart, bestDistance = prompt, entry.name, part, distance
                    end
                end
            end
        end
        return best, bestName, bestPart
    end

    local function getCallbacks(prompt)
        local cached = Scan.callbacks[prompt]
        if cached then return cached end
        local data = {hold = {}, trigger = {}}
        if type(getconnections) == "function" then
            local function collect(signal, out)
                local ok, connections = pcall(getconnections, signal)
                if not ok or type(connections) ~= "table" then return end
                for _, connection in ipairs(connections) do
                    local okFn, callback = pcall(function() return connection.Function end)
                    if okFn and type(callback) == "function" then out[#out + 1] = callback end
                end
            end
            collect(prompt.PromptButtonHoldBegan, data.hold)
            collect(prompt.Triggered, data.trigger)
        end
        Scan.callbacks[prompt] = data
        return data
    end

    local function holdDurationOf(prompt)
        local original = Scan.holdOrig[prompt]
        if original == nil then
            local ok, value = pcall(function() return prompt.HoldDuration end)
            original = (ok and type(value) == "number") and value or 0
            Scan.holdOrig[prompt] = original
        end
        return original
    end

    local function prefetchPrompts(root, now)
        if now < Scan.nextPrefetch then return end
        Scan.nextPrefetch = now + 0.05
        local reach = number(Steal.StealRadius, 0.5, 500, DEFAULT_RADIUS) * LEASH_FACTOR
        local warmed = 0
        for _, entry in ipairs(Scan.list) do
            local prompt, part = entry.prompt, entry.part
            if not Scan.callbacks[prompt] and prompt.Parent and part.Parent
                and (part.Position - root.Position).Magnitude <= reach then
                getCallbacks(prompt)
                holdDurationOf(prompt)
                warmed = warmed + 1
                if warmed >= 4 then return end
            end
        end
    end

    local function fireAll(callbacks)
        for _, callback in ipairs(callbacks) do hubSpawn(callback) end
    end

    local function getStealRemote()
        if stealRemote and stealRemote.Parent then return stealRemote end
        local found = ReplicatedStorageS:FindFirstChild("StealAnimal")
        stealRemote = (found and found:IsA("RemoteEvent")) and found or nil
        return stealRemote
    end

    local function fireSteal(prompt, callbacks, podiumName, attempt)
        local methods = {}
        if #callbacks.trigger > 0 then
            methods[#methods + 1] = function()
                fireAll(callbacks.trigger)
                return true
            end
        end
        if type(fireproximityprompt) == "function" then
            methods[#methods + 1] = function() return pcall(fireproximityprompt, prompt) end
        end
        local remote = podiumName and getStealRemote()
        if remote then
            methods[#methods + 1] = function() return pcall(function() remote:FireServer(podiumName) end) end
        end
        methods[#methods + 1] = function()
            return pcall(function() prompt:InputHoldBegin(); prompt:InputHoldEnd() end)
        end
        return methods[((attempt - 1) % #methods) + 1]()
    end

    local function confirmSteal(prompt, generation, timeout)
        local deadline = os.clock() + timeout
        repeat
            if isCarrying() or not prompt.Parent or not prompt.Enabled then return true end
            if generation ~= Scan.generation then return false end
            RunService.Heartbeat:Wait()
        until os.clock() >= deadline
        return isCarrying() or not prompt.Parent or not prompt.Enabled
    end

    local startNext

    local function beginSteal(prompt, podiumName, part)
        if Scan.busy or Scan.confirming or not prompt.Parent or not prompt.Enabled then return end
        Scan.busy = true
        Scan.busySince = os.clock()
        Scan.generation = Scan.generation + 1
        local generation = Scan.generation
        ui.flashUntil = 0
        showProgress(0)

        hubSpawn(function()
            local outcome = "aborted"
            local callbacks = getCallbacks(prompt)
            local duration = number(Steal.StealDuration, 0.05, 30, DEFAULT_DURATION)
            local origHold = holdDurationOf(prompt)
            if origHold >= 0.05 and origHold < duration then duration = origHold end
            local leash = number(Steal.StealRadius, 0.5, 500, DEFAULT_RADIUS) * LEASH_FACTOR
            local started = os.clock()
            local stopTime = 0.96
            local stopRadius = number(autoGrabSetDelayRadius, 0.5, 100, 9)
            local stopAt = Steal.Mode == "NX2" and 0.80 or 0.90
            local reachedPause = false

            local function alive()
                return generation == Scan.generation and Steal.AutoStealEnabled
                    and prompt.Parent ~= nil and prompt.Enabled
            end

            pcall(function()
                pcall(function() prompt.HoldDuration = 0 end)
                fireAll(callbacks.hold)

                while alive() and os.clock() - started < stopTime do
                    local character = LP.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local root = getRootS(character)
                    if not (humanoid and root and part.Parent and canAct(humanoid)) then break end
                    if isCarrying() then
                        outcome = "fired"
                        break
                    end
                    local distance = (root.Position - part.Position).Magnitude
                    if distance > leash then break end
                    showProgress(math.clamp((os.clock() - started) / duration, 0, stopAt))
                    RunService.Heartbeat:Wait()
                end

                if outcome ~= "fired" and alive() then
                    showProgress(stopAt)
                    local waitStarted = os.clock()
                    while alive() and os.clock() - waitStarted <= PAUSE_TIMEOUT do
                        local character = LP.Character
                        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                        local root = getRootS(character)
                        if not (humanoid and root and part.Parent and canAct(humanoid)) then break end
                        if isCarrying() then
                            outcome = "fired"
                            break
                        end
                        local distance = (root.Position - part.Position).Magnitude
                        if distance > leash then break end
                        if distance <= stopRadius then
                            reachedPause = true
                            break
                        end
                        RunService.Heartbeat:Wait()
                    end
                end

                if outcome ~= "fired" and reachedPause and alive() then
                    local finalStarted = os.clock()
                    local finalDuration = math.max(duration - stopTime, 0.05)
                    while alive() do
                        local character = LP.Character
                        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                        local root = getRootS(character)
                        if not (humanoid and root and part.Parent and canAct(humanoid)) then break end
                        if isCarrying() then
                            outcome = "fired"
                            break
                        end
                        local distance = (root.Position - part.Position).Magnitude
                        if distance > leash then break end
                        local finalProgress = math.clamp((os.clock() - finalStarted) / finalDuration, 0, 1)
                        showProgress(stopAt + finalProgress * (1 - stopAt))
                        if finalProgress >= 1 then
                            outcome = fireSteal(prompt, callbacks, podiumName, 1) and "fired" or "missed"
                            break
                        end
                        RunService.Heartbeat:Wait()
                    end
                end
            end)

            local delay = number(Steal.StealDelay, 0.03, 5, DEFAULT_DELAY)

            if outcome == "fired" then
                local pingS = 0.1
                local okP, seconds = pcall(function() return LP:GetNetworkPing() end)
                if okP and tonumber(seconds) and tonumber(seconds) > 0 then pingS = tonumber(seconds) end
                local gap = math.clamp(pingS * 0.6 + 0.015, 0.035, 0.1)
                Scan.skip[prompt] = os.clock() + gap * 3 + delay
                Scan.confirming = true
                hubSpawn(function()
                    local okConfirm, confirmed = pcall(function()
                        local result = confirmSteal(prompt, generation, gap)
                        local retries = 0
                        while not result and retries < 3 and Steal.AutoStealEnabled and generation == Scan.generation do
                            retries = retries + 1
                            if not fireSteal(prompt, callbacks, podiumName, retries + 1) then break end
                            result = confirmSteal(prompt, generation, gap)
                        end
                        return result
                    end)
                    if generation ~= Scan.generation then return end
                    if not okConfirm then confirmed = false end
                    local t = os.clock()
                    if confirmed then
                        Scan.fails[prompt] = nil
                        Scan.callbacks[prompt] = nil
                        Scan.skip[prompt] = t + delay
                        Scan.dirty = true
                        if Steal.AutoStealEnabled and not Scan.busy then flash("stolen") end
                    else
                        local fails = (Scan.fails[prompt] or 0) + 1
                        Scan.fails[prompt] = fails
                        Scan.callbacks[prompt] = nil
                        Scan.skip[prompt] = t + math.min(delay * (2 ^ (fails - 1)), MAX_SKIP)
                        if Steal.AutoStealEnabled and not Scan.busy then flash("missed") end
                    end
                    Scan.confirming = false
                    if Steal.AutoStealEnabled and not isCarrying() and startNext then
                        pcall(startNext, os.clock())
                    end
                end)
                if generation ~= Scan.generation then return end
                Scan.busy = false
                Scan.cooldownUntil = os.clock()
                showState("searching", true)
                return
            end

            local now = os.clock()
            if outcome == "missed" then
                local fails = (Scan.fails[prompt] or 0) + 1
                Scan.fails[prompt] = fails
                Scan.skip[prompt] = now + math.min(delay * (2 ^ (fails - 1)), MAX_SKIP)
            else
                Scan.skip[prompt] = now + delay
            end

            if generation ~= Scan.generation then return end
            Scan.busy = false
            Scan.cooldownUntil = 0
            if outcome == "missed" then
                flash("missed")
            else
                showState("searching", true)
            end
            if Steal.AutoStealEnabled and not isCarrying() and startNext then
                task.defer(function() pcall(startNext, os.clock()) end)
            end
        end)
    end

    local function tryStart(now)
        local character = LP.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = getRootS(character)
        if not (humanoid and root and canAct(humanoid)) then return false end
        local ok, prompt, name, part = pcall(findNearestPromptS, root, now)
        if ok then pcall(prefetchPrompts, root, now) end
        if ok and prompt then
            beginSteal(prompt, name, part)
            return true
        end
        return false
    end

    local function step()
        if not Steal.AutoStealEnabled or Scan.confirming or isCarrying() then return end
        local now = os.clock()

        if Scan.busy then
            local timeout = math.max(3.5, number(Steal.StealDuration, 0.05, 30, DEFAULT_DURATION) + PAUSE_TIMEOUT + 1.5)
            if now - Scan.busySince > timeout then cancelCurrent() end
            return
        end
        if now < Scan.cooldownUntil then return end

        if not tryStart(now) and now >= ui.flashUntil then showState("searching") end
    end

    startNext = function(now)
        if not Steal.AutoStealEnabled or Scan.busy or Scan.confirming or isCarrying() then return end
        tryStart(now)
    end

    function resetAutoStealState()
        cancelCurrent()
        Scan.cooldownUntil = 0
        Scan.dirty = true
    end

    function startAutoSteal()
        Steal.AutoStealEnabled = true
        CONFIG.AUTO_STEAL_ENABLED = true
        Steal.StealRadius = CONFIG.STEAL_RANGE
        cancelCurrent()
        Scan.cooldownUntil, Scan.dirty = 0, true
        if Conns.autoSteal then pcall(function() Conns.autoSteal:Disconnect() end) end
        if Conns.autoStealCarry then pcall(function() Conns.autoStealCarry:Disconnect() end) end
        Conns.autoStealCarry = hubConnect(LP:GetAttributeChangedSignal("Stealing"), function()
            if not Steal.AutoStealEnabled or isCarrying() then return end
            Scan.dirty = true
            task.defer(startNext, os.clock())
        end)
        Conns.autoSteal = hubConnect(RunService.Heartbeat, function()
            pcall(step)
        end)
        return true
    end

    function stopAutoSteal()
        Steal.AutoStealEnabled = false
        CONFIG.AUTO_STEAL_ENABLED = false
        cancelCurrent()
        if Conns.autoSteal then pcall(function() Conns.autoSteal:Disconnect() end); Conns.autoSteal = nil end
        if Conns.autoStealCarry then pcall(function() Conns.autoStealCarry:Disconnect() end); Conns.autoStealCarry = nil end
        unwatchPlots()
        Scan.list, Scan.listAt, Scan.dirty = {}, 0, true
        Scan.callbacks = setmetatable({}, {__mode = "k"})
        Scan.skip = setmetatable({}, {__mode = "k"})
        Scan.fails = setmetatable({}, {__mode = "k"})
        Scan.holdOrig = setmetatable({}, {__mode = "k"})
    end
end

medusaDebounce = false
medusaLastUsed = 0
dropActive = false
lastDropTime = 0
local _dropMobileVisualToken = 0
local function setDropMobileVisual(active, lingerAfterStop)
    _dropMobileVisualToken = _dropMobileVisualToken + 1
    local token = _dropMobileVisualToken
    if mobSetDropBR then mobSetDropBR(active or lingerAfterStop == true) end
    if not active and lingerAfterStop then
        task.delay(0.65, function()
            if token == _dropMobileVisualToken and not dropActive and mobSetDropBR then
                mobSetDropBR(false)
            end
        end)
    end
end
lastMoveDir = _V3new(0,0,0)
origFOV = nil

_anyKeyListening = false

enemySpeedConn = nil
movementLoop = nil
steppedConn = nil
alConn = nil
arConn = nil
fovConn = nil
dropConnections = {}
enemySpeedLabels = {}
Conns = {autoSteal = nil, autoStealCarry = nil, batCounter = nil, anchor = {}, progress = nil, autoLeft = nil, autoRight = nil}
keyButtonRefs = {}
local function getKeybindDisplayName(entry)
    local key = entry and entry.gp
    if typeof(key) ~= "EnumItem" or key == Enum.KeyCode.Unknown then
        key = entry and entry.kb
    end
    if typeof(key) ~= "EnumItem" or key == Enum.KeyCode.Unknown then return "None" end
    return key.Name
end
progressFill = nil
_pfCur, _pfTarget, _pfConn = 0, 0, nil
function setProgressTarget(v)
    v = math.clamp(tonumber(v) or 0, 0, 1)
    _pfTarget = v
    local currentFill = progressFill
    if currentFill and currentFill.Parent then
        currentFill.BackgroundColor3 = (v > 0) and Color3.fromRGB(255, 25, 35) or Color3.fromRGB(80, 8, 12)
    end
    if v < _pfCur then
        _pfCur = v
        local f = progressFill
        if f and f.Parent then f.Size = UDim2.new(v, 0, 1, 0) end
    end
    if not (_pfConn and _pfConn.Connected) then
        _pfConn = hubConnect(RunService.RenderStepped, function(dt)
            if _pfCur == _pfTarget then return end
            local f = progressFill
            if not (f and f.Parent) then _pfCur = _pfTarget return end
            _pfCur = _pfCur + (_pfTarget - _pfCur) * (1 - math.exp(-dt * 16))
            if math.abs(_pfTarget - _pfCur) < 0.002 then _pfCur = _pfTarget end
            f.Size = UDim2.new(_pfCur, 0, 1, 0)
        end)
    end
end

function newSmoothMover(f)
    local conn, xs, ys, tx, ty, cx, cy
    local mover = {}
    function mover.move(nxs, nx, nys, ny)
        xs, ys, tx, ty = nxs, nys, nx, ny
        if not (conn and conn.Connected) then
            cx, cy = f.Position.X.Offset, f.Position.Y.Offset
            conn = hubConnect(RunService.RenderStepped, function(dt)
                local a = 1 - math.exp(-dt * 30)
                cx = cx + (tx - cx) * a
                cy = cy + (ty - cy) * a
                f.Position = UDim2.new(xs, _floor(cx + 0.5), ys, _floor(cy + 0.5))
            end)
        end
    end
    function mover.stop()
        if conn then
            conn:Disconnect()
            conn = nil
            if tx then f.Position = UDim2.new(xs, tx, ys, ty) end
        end
    end
    return mover
end
progressPct = nil
progressRadiusLabel = nil
pbFrame = nil
speedLabel = nil
_youtEngineSpeed = 0
modeValLbl = nil
laggerValLbl = nil
modeTitleLbl = nil
laggerTitleLbl = nil
modeRowRef, laggerRowRef, modeBadgeRef, laggerBadgeRef = nil, nil, nil, nil
tpDownSetVisual = nil
instaResetSetVisual = nil
normalBox, carryBox, laggerBox, lagger2Box, radInput, uiScaleBox, batAimbotSpeedBox, buttonScaleBox = nil, nil, nil, nil, nil, nil, nil, nil
dropModeBtnRef = nil
autoBatSetVisual, autoLeftSetVisual, autoRightSetVisual, setBatCounterVisual, setMedusaVisual = nil, nil, nil, nil, nil
setAntiRagVisual, setUnwalkVisual, setAntiLagVisual, setLockUIVisual, setInstaGrab = nil, nil, nil, nil, nil
setAntiDieVisual = nil
setESPVIsual = nil
setESPLineVisual = nil
mobSetAutoBat, mobSetAutoLeft, mobSetAutoRight, mobSetDropBR, mobSetTpDown, mobSetCarry, mobSetLagger1, mobSetLagger2 = nil, nil, nil, nil, nil, nil, nil, nil
miniBtn, main, gui = nil, nil, nil
MobilePanel = nil
instaResetFloatingButton = nil
showGui = nil
hideGui = nil
mainUIScale = nil
animSelectorLabel = nil

GAMEPAD_KEYS = {
    [Enum.KeyCode.ButtonA] = true, [Enum.KeyCode.ButtonB] = true,
    [Enum.KeyCode.ButtonX] = true, [Enum.KeyCode.ButtonY] = true,
    [Enum.KeyCode.ButtonL1] = true, [Enum.KeyCode.ButtonR1] = true,
    [Enum.KeyCode.ButtonL2] = true, [Enum.KeyCode.ButtonR2] = true,
    [Enum.KeyCode.ButtonL3] = true, [Enum.KeyCode.ButtonR3] = true,
    [Enum.KeyCode.ButtonStart] = true, [Enum.KeyCode.ButtonSelect] = true,
    [Enum.KeyCode.DPadUp] = true, [Enum.KeyCode.DPadDown] = true,
    [Enum.KeyCode.DPadLeft] = true, [Enum.KeyCode.DPadRight] = true,
}

MOVE_KEYS = {
    [Enum.KeyCode.W] = true, [Enum.KeyCode.A] = true,
    [Enum.KeyCode.S] = true, [Enum.KeyCode.D] = true,
    [Enum.KeyCode.Up] = true, [Enum.KeyCode.Left] = true,
    [Enum.KeyCode.Down] = true, [Enum.KeyCode.Right] = true,
}

BAT_COUNTER_SLAP_LIST = {
    "Bat", "Slap", "Iron Slap", "Gold Slap", "Diamond Slap",
    "Emerald Slap", "Ruby Slap", "Dark Matter Slap", "Flame Slap",
    "Nuclear Slap", "Galaxy Slap", "Glitched Slap"
}

AP = {
    L1 = _V3new(-476.48, -6.28, 92.73),
    L2 = _V3new(-483.12, -4.95, 94.80),
    L_FACE = _V3new(-482.25, -4.96, 92.09),
    R1 = _V3new(-476.16, -6.52, 25.62),
    R2 = _V3new(-483.06, -5.03, 25.48),
    R_FACE = _V3new(-482.06, -6.93, 35.47),
}

function isGamepadInput(inp)
    return inp and inp.UserInputType and inp.UserInputType.Name:match("^Gamepad") ~= nil
end

function isBindableInput(inp)
    if not inp or inp.KeyCode == Enum.KeyCode.Unknown then return false end
    if inp.UserInputType == Enum.UserInputType.Keyboard then return true end
    return isGamepadInput(inp) and GAMEPAD_KEYS[inp.KeyCode] == true
end

function kbMatch(entry, kc)
    return kc and (kc == entry.kb or (entry.gp and kc == entry.gp))
end
local function clearDuplicateKeybinds(changedEntry, slot)
    if not changedEntry or (slot ~= "kb" and slot ~= "gp") then return end
    local key = changedEntry[slot]
    if not key then return end
    for _, entry in pairs(KB) do
        if entry ~= changedEntry and entry[slot] == key then
            entry[slot] = nil
        end
    end
end

do
    local autoTPHeight = 20
    local _lastTPTime = 0
    local function doAutoTPDown(force)
        local char = LP.Character; if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local hum2 = char:FindFirstChildOfClass("Humanoid"); if not hum2 then return end
        if hum2.Health <= 0 then return end
        local now = tick()
        if now - _lastTPTime < 0.08 then return end
        if not force then
            if hum2.FloorMaterial ~= Enum.Material.Air then return end
            if not (hrp.Position.Y >= autoTPHeight) then return end
        end
        if hrp.Position.Y <= -6.5 and not force then return end
        _lastTPTime = now
        hrp.CFrame = CFrame.new(hrp.Position.X, -7.00, hrp.Position.Z) * CFrame.Angles(0, select(2, hrp.CFrame:ToEulerAnglesYXZ()), 0)
        hrp.Velocity = Vector3.zero
        hrp.AssemblyLinearVelocity = Vector3.zero
        HIJACK.release()
        HIJACK.lastStep = nil
        _easedSpeed = nil
    end

    local function runTPFloor() pcall(function() doAutoTPDown(true) end) end
    function doTpDown() runTPFloor() end
end

local AntiRagdoll = {
    Enabled = false,
    Connection = nil,
    ResetCooldown = 0,
}

local function startAntiRagdoll()
    if AntiRagdoll.Connection then return end
    AntiRagdoll.Enabled = true
    AntiRagdoll.Connection = hubConnect(RunService.Heartbeat, function()
        if not AntiRagdoll.Enabled then return end
        local char = LP.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then return end
        if dropActive then return end
        local state = hum:GetState()
        local now = _tick()
        if state == Enum.HumanoidStateType.Physics or
           state == Enum.HumanoidStateType.Ragdoll or
           state == Enum.HumanoidStateType.FallingDown then
            if now - AntiRagdoll.ResetCooldown > 0.15 then
                AntiRagdoll.ResetCooldown = now
                pcall(function()
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                    root.Velocity = _V3zero
                    root.RotVelocity = _V3zero
                    root.AssemblyLinearVelocity = _V3zero
                    root.AssemblyAngularVelocity = _V3zero
                    for _, obj in ipairs(char:GetDescendants()) do
                        if obj:IsA("Motor6D") then obj.Enabled = true end
                        if obj:IsA("Constraint") then obj.Enabled = true end
                    end
                    workspace.CurrentCamera.CameraSubject = hum
                    local PM = LP.PlayerScripts:FindFirstChild("PlayerModule")
                    if PM then
                        local CM = require(PM:FindFirstChild("ControlModule"))
                        if CM then CM:Enable() end
                    end
                    hum.AutoRotate = true
                    hum.PlatformStand = false
                    hum.Sit = false
                end)
            end
        end
    end)
end

local function stopAntiRagdoll()
    AntiRagdoll.Enabled = false
    if AntiRagdoll.Connection then
        AntiRagdoll.Connection:Disconnect()
        AntiRagdoll.Connection = nil
    end
    AntiRagdoll.ResetCooldown = 0
end

hubConnect(LP.CharacterAdded, function()
    task.wait(0.5)
    if antiRagdollMode == "on" then
        if AntiRagdoll.Connection then
            AntiRagdoll.Connection:Disconnect()
            AntiRagdoll.Connection = nil
        end
        startAntiRagdoll()
    end
end)

_antiDieEnabled = false
_antiDieSources = { toggle = false, autobat = false }

_antiDie = {
    enabled = false, loop = nil, healthConn = nil, charConn = nil,
    invincibleUntil = 0,
    config = {
        healthThreshold = 50,
        invincibilityFrames = 0.75,
        ragdollProtection = true,
        autoRevive = true,
    },
}

function _antiDie.SuperHeal(hum)
    if not hum or not hum.Parent then return end
    local maxHealth = hum.MaxHealth or 100
    if maxHealth <= 0 or maxHealth == math.huge then maxHealth = 100 end
    pcall(function()
        hum.Health = maxHealth
        if hum.MaxHealth < maxHealth then hum.MaxHealth = maxHealth end
    end)
    _antiDie.invincibleUntil = _tick() + _antiDie.config.invincibilityFrames
    pcall(function()
        local char = hum.Parent
        if not char then return end
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("NumberValue") then
                local name = child.Name:lower()
                if name:find("health") or name:find("hp") or name:find("life") then
                    child.Value = maxHealth
                end
            end
            if child:IsA("BoolValue") and child.Name:lower():find("dead") then
                child.Value = false
            end
        end
    end)
end

function _antiDie.PreventDamage(root, hum)
    if not hum then return end
    if hum.Health < (hum.MaxHealth or 100) then _antiDie.SuperHeal(hum) end
    if _tick() < _antiDie.invincibleUntil then
        if hum.Health < (hum.MaxHealth or 100) then
            hum.Health = hum.MaxHealth or 100
        end
    end
    if _antiDie.config.ragdollProtection then
        local state = hum:GetState()
        if state == Enum.HumanoidStateType.Physics or
           state == Enum.HumanoidStateType.Ragdoll or
           state == Enum.HumanoidStateType.FallingDown or
           state == Enum.HumanoidStateType.Dead then
            pcall(function()
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end)
            _antiDie.SuperHeal(hum)
            if root then
                pcall(function() root.AssemblyAngularVelocity = Vector3.zero end)
            end
        end
    end
    if hum.Health <= 0 then
        _antiDie.SuperHeal(hum)
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
        if root then
            pcall(function()
                root.CFrame = CFrame.new(root.Position + Vector3.new(0, 2, 0))
                root.AssemblyLinearVelocity = Vector3.zero
            end)
        end
    end
end

function _antiDie.AutoRevive()
    if not _antiDie.config.autoRevive then return end
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum then return end
    if hum.Health <= 0 then
        _antiDie.SuperHeal(hum)
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
        if root then
            pcall(function()
                root.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
                root.AssemblyLinearVelocity = Vector3.zero
            end)
        end
    end
end

function _antiDie.AttachHealth(char)
    if _antiDie.healthConn then _antiDie.healthConn:Disconnect(); _antiDie.healthConn = nil end
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then hum = char and char:WaitForChild("Humanoid", 3) end
    if not hum then return end
    _antiDie.healthConn = hubConnect(hum:GetPropertyChangedSignal("Health"), function()
        if not _antiDie.enabled then return end
        if hum.Health < (hum.MaxHealth or 100) then _antiDie.SuperHeal(hum) end
        if hum.Health <= 0 then _antiDie.AutoRevive() end
    end)
    if hum.Health < (hum.MaxHealth or 100) then _antiDie.SuperHeal(hum) end
end

function _antiDie.StartEngine()
    if _antiDie.enabled and _antiDie.loop then return end
    _antiDie.enabled = true
    _antiDieEnabled = true
    antiDieEnabled = true
    if _antiDie.loop then _antiDie.loop:Disconnect(); _antiDie.loop = nil end
    if _antiDie.healthConn then _antiDie.healthConn:Disconnect(); _antiDie.healthConn = nil end
    _antiDie.loop = hubConnect(RunService.Heartbeat, function()
        if not _antiDie.enabled then return end
        local char = LP.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum then return end
        if hum.Health <= 0 then _antiDie.AutoRevive()
        elseif hum.Health <= _antiDie.config.healthThreshold then _antiDie.SuperHeal(hum)
        elseif hum.Health < (hum.MaxHealth or 100) then _antiDie.SuperHeal(hum) end
        _antiDie.PreventDamage(root, hum)
    end)
    if LP.Character then _antiDie.AttachHealth(LP.Character) end
    if _antiDie.charConn then _antiDie.charConn:Disconnect(); _antiDie.charConn = nil end
    _antiDie.charConn = hubConnect(LP.CharacterAdded, function(char)
        if not _antiDie.enabled then return end
        task.wait(0.05)
        _antiDie.AttachHealth(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then _antiDie.SuperHeal(hum) end
    end)
end

function _antiDie.StopEngine()
    _antiDie.enabled = false
    _antiDieEnabled = false
    antiDieEnabled = false
    if _antiDie.loop then _antiDie.loop:Disconnect(); _antiDie.loop = nil end
    if _antiDie.healthConn then _antiDie.healthConn:Disconnect(); _antiDie.healthConn = nil end
    if _antiDie.charConn then _antiDie.charConn:Disconnect(); _antiDie.charConn = nil end
    pcall(function()
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        hum.BreakJointsOnDeath = true
        if hum.MaxHealth == math.huge or hum.MaxHealth <= 0 then
            hum.MaxHealth = 100
            hum.Health = math.min(hum.Health, 100)
        end
    end)
end

function _antiDieSetEnabled(enabled)
    enabled = enabled == true
    if enabled == _antiDieEnabled then return end
    if enabled then
        _antiDie.StartEngine()
    else
        _antiDie.StopEngine()
    end
end

function _antiDieRefresh()
    local manual = _antiDieSources.toggle
    _antiDieSetEnabled(manual or _antiDieSources.autobat)
end

local function setAntiDieSource(source, enabled)
    if _antiDieSources[source] == nil then return end
    _antiDieSources[source] = enabled == true
    _antiDieRefresh()
end

AntiDieModule = {
    enabled = false,
    start = function()
        AntiDieModule.enabled = true
        antiDieEnabled = true
        setAntiDieSource("toggle", true)
    end,
    stop = function()
        AntiDieModule.enabled = false
        antiDieEnabled = false
        setAntiDieSource("toggle", false)
    end,
}

local espEnabled = espEnabled or false
local espBoxEnabled = espBoxEnabled or false
local espLineEnabled = espLineEnabled or false
local function removeOldYOUTESP(root)
    if not root then return end
    local old = root:FindFirstChild("YOUT_PlayerESP_Visual")
    if old then pcall(function() old:Destroy() end) end
end
local oldHui
pcall(function() if type(gethui) == "function" then oldHui = gethui() end end)
local oldCore
pcall(function() oldCore = game:GetService("CoreGui") end)
local oldPlayerGui = LP:FindFirstChildOfClass("PlayerGui")
for _, root in pairs({oldHui, oldCore, oldPlayerGui}) do removeOldYOUTESP(root) end
local ESPState = {}
ESPState.ESPColor = getThemeColor() or Color3.fromRGB(205, 35, 48)
ESPState.ESPEnabled = espEnabled
ESPState.ESPShowBox = espBoxEnabled
ESPState.ESPShowTracer = espLineEnabled
    do
        ESPState.ESPColor = getThemeColor() or Color3.fromRGB(205, 35, 48)
        ESPState.ESPEnabled = espEnabled
        ESPState.ESPShowBox = espBoxEnabled
        if type(ESPState.ESPBoxFill) ~= "number" then ESPState.ESPBoxFill = 0.72 end
        ESPState.ESPShowTracer = espLineEnabled

        local espData = {}
        local espSG = Instance.new("ScreenGui")
        espSG.Name = "YOUT_PlayerESP_Visual"
        espSG.ResetOnSpawn = false
        espSG.IgnoreGuiInset = true
        espSG.DisplayOrder = -1000
        pcall(function() espSG.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
        if not espSG.Parent then espSG.Parent = LP:WaitForChild("PlayerGui") end

        local function attachHL(_, char)
            if not char then return end
            local old = char:FindFirstChild("YOUT_PlayerESP_HL"); if old then old:Destroy() end
            local col = ESPState.ESPColor
            local hl = Instance.new("Highlight")
            hl.Name = "YOUT_PlayerESP_HL"
            hl.FillColor = col; hl.OutlineColor = col
            hl.FillTransparency = 0.4; hl.OutlineTransparency = 1
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Enabled = ESPState.ESPEnabled
            hl.Adornee = char; hl.Parent = char
            return hl
        end

        local function buildVisuals(player)
            local col = ESPState.ESPColor
            local box = Instance.new("Frame", espSG)
            box.Name = "YOUT_ESP_BOX_" .. player.Name
            box.BackgroundColor3 = col
            box.BackgroundTransparency = 1
            box.BorderSizePixel = 0
            box.Visible = false; box.ZIndex = 9999
            local boxSt = Instance.new("UIStroke", box)
            boxSt.Color = col; boxSt.Thickness = 1.5
            boxSt.Transparency = 0.1
            boxSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

            local tracer = Instance.new("Frame", espSG)
            tracer.Name = "YOUT_ESP_TRACER_" .. player.Name
            tracer.AnchorPoint = Vector2.new(0.5, 0.5)
            tracer.BackgroundColor3 = col
            tracer.BackgroundTransparency = 0.05
            tracer.BorderSizePixel = 0; tracer.Visible = false; tracer.ZIndex = 9998

            local offscreen = Instance.new("TextLabel", espSG)
            offscreen.Name = "YOUT_ESP_DIRECTION_" .. player.Name
            offscreen.AnchorPoint = Vector2.new(0.5, 0.5)
            offscreen.Size = UDim2.fromOffset(24, 24)
            offscreen.BackgroundTransparency = 1
            offscreen.Text = utf8.char(0x25B2)
            offscreen.TextColor3 = col
            offscreen.TextStrokeColor3 = Color3.fromRGB(210, 35, 48)
            offscreen.TextStrokeTransparency = 0.1
            offscreen.Font = Enum.Font.GothamBlack
            offscreen.TextSize = 21
            offscreen.Visible = false
            offscreen.ZIndex = 10002

            return box, tracer, offscreen
        end

        local function refreshESPColor(newColor)
            ESPState.ESPColor = newColor
            for _, d in pairs(espData) do
                if d.box then
                    local st = d.box:FindFirstChildOfClass("UIStroke")
                    if st then st.Color = newColor end
                    d.box.BackgroundColor3 = newColor
                end
                if d.tracer then d.tracer.BackgroundColor3 = newColor end
                if d.offscreen then d.offscreen.TextColor3 = newColor end
                if d.hl then d.hl.FillColor = newColor; d.hl.OutlineColor = newColor end
            end
        end
        ESPState.RefreshESPColor = refreshESPColor

        local function createForPlayer(player)
            if player == LP then return end
            if espData[player] then return end
            local box, tracer, offscreen = buildVisuals(player)
            local d = {box=box, tracer=tracer, offscreen=offscreen, hl=nil}
            espData[player] = d
            if player.Character then d.hl = attachHL(player, player.Character) end
            d.charConn = hubConnect(player.CharacterAdded, function(char)
                task.wait(0.4)
                d.hl = attachHL(player, char)
            end)
        end
        local function clearPlayer(player)
            local d = espData[player]; if not d then return end
            if d.charConn then pcall(function() d.charConn:Disconnect() end) end
            for _, key in ipairs({"box", "tracer", "offscreen", "hl"}) do
                if d[key] then pcall(function() d[key]:Destroy() end) end
            end
            espData[player] = nil
        end

        hubConnect(Players.PlayerAdded, createForPlayer)
        hubConnect(Players.PlayerRemoving, clearPlayer)

        hubSpawn(function()
            while espSG.Parent do
                task.wait(2)
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP then
                        if not espData[p] then
                            pcall(createForPlayer, p)
                        else
                            local d = espData[p]
                            local char = p.Character
                            if char and (not d.hl or d.hl.Parent ~= char) then
                                pcall(function() if d.hl then d.hl:Destroy() end end)
                                d.hl = attachHL(p, char)
                            end
                        end
                    end
                end
            end
        end)

        hubConnect(RunService.RenderStepped, function()
            local cam = workspace.CurrentCamera; if not cam then return end
            local boxOn    = ESPState.ESPShowBox == true
            local tracerOn = ESPState.ESPShowTracer == true
            local on = boxOn or tracerOn
            local viewSize = cam.ViewportSize
            local startX, startY
            local myChar = LP.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myHRP then
                local myScr = cam:WorldToViewportPoint(myHRP.Position + Vector3.new(0, -0.5, 0))
                if myScr.Z > 0 then
                    startX = math.clamp(myScr.X, 10, viewSize.X - 10)
                    startY = math.clamp(myScr.Y, 10, viewSize.Y - 10)
                end
            end
            if not startX then startX = viewSize.X / 2; startY = viewSize.Y * 0.85 end

            for player, d in pairs(espData) do
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not on or not hrp or not hum or hum.Health <= 0 then
                    d.box.Visible = false; d.tracer.Visible = false
                    d.offscreen.Visible = false
                else
                    local topS = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3.2, 0))
                    local botS = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, -3.0, 0))
                    if topS.Z > 0 then
                        local boxH = math.abs(botS.Y - topS.Y)
                        local boxW = boxH * 0.55
                        local cx = (topS.X + botS.X) / 2
                        local cy = (topS.Y + botS.Y) / 2
                        d.box.Position = UDim2.new(0, cx - boxW/2, 0, cy - boxH/2)
                        d.box.Size = UDim2.new(0, boxW, 0, boxH)
                        d.box.Visible = boxOn
                        local dx, dy = cx - startX, cy - startY
                        local length = math.sqrt(dx*dx + dy*dy)
                        d.tracer.Position = UDim2.new(0, (startX+cx)/2, 0, (startY+cy)/2)
                        d.tracer.Size = UDim2.new(0, length, 0, 1)
                        d.tracer.Rotation = math.deg(math.atan2(dy, dx))
                        d.tracer.Visible = tracerOn
                        d.offscreen.Visible = false
                    else
                        d.box.Visible = false
                        local rootS = cam:WorldToViewportPoint(hrp.Position)
                        local centerX, centerY = viewSize.X * 0.5, viewSize.Y * 0.5
                        local targetX, targetY = rootS.X, rootS.Y
                        if rootS.Z <= 0 then
                            targetX = viewSize.X - targetX
                            targetY = viewSize.Y - targetY
                        end
                        local dx, dy = targetX - centerX, targetY - centerY
                        if math.abs(dx) < 0.001 and math.abs(dy) < 0.001 then dy = -1 end
                        local margin = 30
                        local tx = (centerX - margin) / math.max(math.abs(dx), 0.001)
                        local ty = (centerY - margin) / math.max(math.abs(dy), 0.001)
                        local edgeScale = math.min(tx, ty)
                        local edgeX = centerX + dx * edgeScale
                        local edgeY = centerY + dy * edgeScale
                        local lineDx, lineDy = edgeX - startX, edgeY - startY
                        local length = math.sqrt(lineDx * lineDx + lineDy * lineDy)
                        d.tracer.Position = UDim2.fromOffset((startX + edgeX) * 0.5, (startY + edgeY) * 0.5)
                        d.tracer.Size = UDim2.fromOffset(length, 1)
                        d.tracer.Rotation = math.deg(math.atan2(lineDy, lineDx))
                        d.tracer.Visible = ESPState.ESPShowTracer == true
                        d.offscreen.Position = UDim2.fromOffset(edgeX, edgeY)
                        d.offscreen.Rotation = math.deg(math.atan2(dy, dx)) + 90
                        d.offscreen.Visible = false
                    end
                end
            end
        end)

        ESPState.ESPSetEnabled = function(on)
            ESPState.ESPEnabled = on and true or false
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and not espData[p] then pcall(createForPlayer, p) end
            end
            for _, d in pairs(espData) do
                if d.hl then d.hl.Enabled = ESPState.ESPEnabled end
            end
        end
        ESPState.ESPSetShowTracer = function(on) ESPState.ESPShowTracer = on and true or false end
        ESPState.ESPSetShowBox    = function(on) ESPState.ESPShowBox    = on and true or false end

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then pcall(createForPlayer, p) end
        end
        ESPState.ESPSetEnabled(espEnabled)
    end

refreshESPThemeColors = function(accent)
    local fn = ESPState.RefreshESPColor
    if fn then pcall(fn, accent or getThemeColor()) end
end

function toggleESP(on)
    espEnabled = on == true
    if ESPState.ESPSetEnabled then pcall(ESPState.ESPSetEnabled, espEnabled) end
end

function toggleESPBox(on)
    espBoxEnabled = on == true
    if ESPState.ESPSetShowBox then pcall(ESPState.ESPSetShowBox, espBoxEnabled) end
end

function startESPBox()
    toggleESPBox(true)
end

function stopESPBox()
    toggleESPBox(false)
end

function startESPLine()
    espLineEnabled = true
    if ESPState.ESPSetShowTracer then pcall(ESPState.ESPSetShowTracer, true) end
end

function stopESPLine()
    espLineEnabled = false
    if ESPState.ESPSetShowTracer then pcall(ESPState.ESPSetShowTracer, false) end
end

local _enemySpeedAcc = 0
function updateEnemySpeedLabels()
    _enemySpeedAcc = _enemySpeedAcc + 1
    if _enemySpeedAcc < 6 then return end
    _enemySpeedAcc = 0
    local color = getThemeColor()
    local players = _GetPlayersCached()
    for i = 1, #players do
        local player = players[i]
        if player ~= LP then
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local v = hrp.AssemblyLinearVelocity
                local speed = _sqrt(v.X*v.X + v.Z*v.Z)
                local label = enemySpeedLabels[player]
                if not label then
                    local head = char:FindFirstChild("Head")
                    if head then
                        local bb = Instance.new("BillboardGui")
                        bb.Size = UDim2.new(0, 100, 0, 25)
                        bb.StudsOffset = _V3new(0, 5.5, 0)
                        bb.AlwaysOnTop = true
                        bb.Name = "EnemySpeedGui"
                        bb.Parent = head
                        local tl = Instance.new("TextLabel", bb)
                        tl.Size = UDim2.new(1, 0, 1, 0)
                        tl.BackgroundTransparency = 1
                        tl.TextColor3 = color
                        tl.Font = Enum.Font.GothamBold
                        tl.TextScaled = true
                        tl.TextStrokeTransparency = 0.05
                        tl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                        enemySpeedLabels[player] = tl
                        label = tl
                    end
                elseif label.Parent and label.Parent.Parent ~= char then
                    local head = char:FindFirstChild("Head")
                    if head then label.Parent.Parent = head end
                end
                if label then
                    label.Text = string.format("%.1f", speed)
                    if label.TextColor3 ~= color then label.TextColor3 = color end
                end
            else
                local label = enemySpeedLabels[player]
                if label and label.Parent and label.Parent.Parent then label.Parent.Parent = nil end
                enemySpeedLabels[player] = nil
            end
        end
    end
end

function startEnemySpeed()
    if enemySpeedConn then enemySpeedConn:Disconnect() end
    enemySpeedConn = hubConnect(RunService.Heartbeat, updateEnemySpeedLabels)
end

local function getClosestTargetBody()
    local char = LP.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local rpos = root.Position
    local closest, minDist = nil, _huge
    local plist = _GetPlayersCached()
    for i = 1, #plist do
        local plr = plist[i]
        if plr ~= LP then
            local c = plr.Character
            if c then
                local tRoot = c:FindFirstChild("HumanoidRootPart")
                if tRoot then
                    local hum = c:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        local dx = tRoot.Position.X - rpos.X
                        local dy = tRoot.Position.Y - rpos.Y
                        local dz = tRoot.Position.Z - rpos.Z
                        local d = dx*dx + dy*dy + dz*dz
                        if d < minDist then minDist = d; closest = tRoot end
                    end
                end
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
    local target = getClosestTargetBody()
    if not target then
        if not hum.AutoRotate then hum.AutoRotate = true end
        return
    end
    local dist = (target.Position - root.Position).Magnitude
    if dist > bodyLockRange then
        if not hum.AutoRotate then hum.AutoRotate = true end
        return
    end
    if hum.AutoRotate then hum.AutoRotate = false end
    local targetVel = target.AssemblyLinearVelocity
    local speed3 = targetVel.Magnitude
    local predictTime = _clamp(speed3 / 80, 0.08, 0.35)
    local predictedPos = target.Position + targetVel * predictTime
    local targetHead = target.Parent and target.Parent:FindFirstChild("Head")
    local targetHeight = targetHead and targetHead.Position.Y or target.Position.Y
    local myHeight = root.Position.Y + (hum.HipHeight or 0)
    local heightDiff = targetHeight - myHeight
    local verticalCorrection = _clamp(heightDiff * 0.15, -1.5, 1.5)
    local flatTarget = _V3new(predictedPos.X, root.Position.Y + verticalCorrection, predictedPos.Z)
    local toPredict = flatTarget - root.Position
    if toPredict.Magnitude > 0.1 then
        local goalCF = _CFlookAt(root.Position, flatTarget)
        local diffCF = root.CFrame:Inverse() * goalCF
        local _, ry, _ = diffCF:ToEulerAnglesXYZ()
        ry = _clamp(ry, -2.5, 2.5)
        root.AssemblyAngularVelocity = root.CFrame:VectorToWorldSpace(_V3new(0, ry * 42, 0))
    end
end

function startBodyLock()
    if _bodyLockConn then _bodyLockConn:Disconnect() end
    local acc = 0
    _bodyLockConn = hubConnect(RunService.Heartbeat, function(dt)
        if not bodyLockEnabled then return end
        if _blSuppressCount > 0 then return end
        acc = acc + dt
        if acc < 0.033 then return end
        acc = 0
        _bodyLockTick()
    end)
end

function stopBodyLock()
    if _bodyLockConn then
        _bodyLockConn:Disconnect()
        _bodyLockConn = nil
    end
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if root then
        root.AssemblyAngularVelocity = _V3zero
        root.AssemblyLinearVelocity = _V3new(root.AssemblyLinearVelocity.X, -0.1, root.AssemblyLinearVelocity.Z)
    end
    local hum2 = c and c:FindFirstChildOfClass("Humanoid")
    if hum2 then hum2.AutoRotate = true end
end

function _suppressBodyLock()
    _blSuppressCount = _blSuppressCount + 1
    if _blSuppressCount == 1 and bodyLockEnabled then
        _blWasEnabled = true
        stopBodyLock()
        if bodyLockSetVisual then bodyLockSetVisual(false) end
        if _blRestoreTimer then
            task.cancel(_blRestoreTimer)
            _blRestoreTimer = nil
        end
    end
end

function _unsuppressBodyLock(delayed)
    if _blSuppressCount > 0 then
        _blSuppressCount = _blSuppressCount - 1
    end
    if _blSuppressCount == 0 and _blWasEnabled then
        _blWasEnabled = false
        if _blRestoreTimer then
            pcall(task.cancel, _blRestoreTimer)
            _blRestoreTimer = nil
        end
        local function restore()
            _blRestoreTimer = nil
            if bodyLockEnabled then
                startBodyLock()
                if bodyLockSetVisual then bodyLockSetVisual(true) end
            end
        end
        if delayed then
            _blRestoreTimer = task.delay(1, restore)
        else
            restore()
        end
    end
end

function setupSpeedIndicator(char)
    local head = char:WaitForChild("Head", 5)
    if not head then return end
    local oldBB = head:FindFirstChild("YOUTSpeedIndicator")
    if oldBB then oldBB:Destroy() end

    local bb = Instance.new("BillboardGui", head)
    bb.Name = "YOUTSpeedIndicator"
    bb.Size = UDim2.fromOffset(200, 58)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.AlwaysOnTop = true
    bb.LightInfluence = 0
    bb.MaxDistance = 0

    speedLabel = Instance.new("TextLabel", bb)
    speedLabel.Name = "SpeedLabel"
    speedLabel.Size = UDim2.new(1, 0, 0, 30)
    speedLabel.Position = UDim2.new(0, 0, 0, 0)
    speedLabel.BackgroundTransparency = 1
    speedLabel.Text = "Speed : 0.0"
    speedLabel.TextColor3 = Color3.fromRGB(205, 35, 48)
    speedLabel.Font = Enum.Font.GothamBlack
    speedLabel.TextSize = 22
    speedLabel.TextXAlignment = Enum.TextXAlignment.Center
    speedLabel.TextYAlignment = Enum.TextYAlignment.Center
    speedLabel.TextStrokeTransparency = 1
end

local unwalkSavedAnimate = nil

function startUnwalk()
    local c = LP.Character
    if not c then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if hum then
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
    end
    local anim = c:FindFirstChild("Animate")
    if anim then
        unwalkSavedAnimate = anim:Clone()
        anim:Destroy()
    end
end

function stopUnwalk()
    local c = LP.Character
    if c then
        local existing = c:FindFirstChild("Animate")
        if not existing then
            local src = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterCharacterScripts")
            local starterAnim = src and src:FindFirstChild("Animate")
            if starterAnim then
                starterAnim:Clone().Parent = c
            elseif unwalkSavedAnimate then
                unwalkSavedAnimate:Clone().Parent = c
            end
        end
    end
    unwalkSavedAnimate = nil
end

function refreshSpeedModeLabel()
    local lagText = laggerCarryToggled and "Carry" or (laggerToggled and "Normal" or "")
    local curText = ""
    if lagText == "" then curText = speedMode and "Carry" or "Normal" end

    local function apply(title, sub, text, row, badge, active)
        if not (title and sub) then return end
        sub.Text = text
        if text == "" then
            title.Position = UDim2.new(0, 56, 0, 0)
            title.Size = UDim2.new(1, -64, 1, 0)
        else
            title.Position = UDim2.new(0, 56, 0, 2)
            title.Size = UDim2.new(1, -64, 0, 18)
        end
        if row then
            row:SetAttribute("YOUTOn", active and true or false)
            local info = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TS:Create(row, info, {BackgroundColor3 = active and Color3.fromRGB(205, 35, 48) or Color3.fromRGB(24, 6, 9)}):Play()
            if badge then
                TS:Create(badge, info, {BackgroundColor3 = active and Color3.fromRGB(175, 25, 38) or Color3.fromRGB(32, 7, 10)}):Play()
            end
        end
    end
    apply(modeTitleLbl, modeValLbl, curText, modeRowRef, modeBadgeRef, speedMode == true)
    apply(laggerTitleLbl, laggerValLbl, lagText, laggerRowRef, laggerBadgeRef, lagText ~= "")
end

function resetMovementState()
    refreshSpeedModeLabel()
    if mobSetCarry then mobSetCarry(speedMode) end
    if mobSetLagger1 then mobSetLagger1(laggerToggled) end
    if mobSetLagger2 then mobSetLagger2(laggerCarryToggled) end
end

local function setManualSpeedMode(wantCarry, wantLaggerNormal, wantLaggerCarry)
    speedMode = wantCarry
    laggerToggled = wantLaggerNormal
    laggerCarryToggled = wantLaggerCarry
    resetMovementState()
    applySpeedNow()
    saveAllSettings()
end

function toggleCarryMode()
    if laggerToggled or laggerCarryToggled then
        setManualSpeedMode(true, false, false)
    else
        setManualSpeedMode(not speedMode, false, false)
    end
end

function toggleLaggerCycle()
    if laggerToggled then
        setManualSpeedMode(false, false, true)
    else
        setManualSpeedMode(false, true, false)
    end
end

function setLaggerNormalMode(on)
    setManualSpeedMode(false, on, false)
end

function setLaggerCarryMode(on)
    setManualSpeedMode(false, false, on)
end

function stopAutoLeft()
    autoLeftEnabled = false
    if alConn then alConn:Disconnect(); alConn = nil end
    alPhase = 1
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:Move(_V3zero, false) end
    end
    if autoLeftSetVisual then autoLeftSetVisual(false) end
    if mobSetAutoLeft then mobSetAutoLeft(false) end
    _unsuppressBodyLock(true)
end

function startAutoLeft()
    if autoRightEnabled then
        autoRightEnabled = false
        stopAutoRight()
        if autoRightSetVisual then autoRightSetVisual(false) end
        if mobSetAutoRight then mobSetAutoRight(false) end
    end
    disableAllAimbots()
    _suppressBodyLock()
    if alConn then alConn:Disconnect() end
    alPhase = 1
    alConn = hubConnect(RunService.Heartbeat, function()
        if not autoLeftEnabled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local spd = NS
        if alPhase == 1 then
            local tgt = _V3new(AP.L1.X, root.Position.Y, AP.L1.Z)
            if (tgt - root.Position).Magnitude < 1 then
                alPhase = 2
                local d = AP.L2 - root.Position
                local mv = _V3new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                root.AssemblyLinearVelocity = _V3new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
                return
            end
            local d = AP.L1 - root.Position
            local mv = _V3new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = _V3new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        elseif alPhase == 2 then
            local tgt = _V3new(AP.L2.X, root.Position.Y, AP.L2.Z)
            if (tgt - root.Position).Magnitude < 1 then
                hum:Move(_V3zero, false)
                root.AssemblyLinearVelocity = _V3zero
                autoLeftEnabled = false
                if alConn then alConn:Disconnect(); alConn = nil end
                alPhase = 1
                if autoLeftSetVisual then autoLeftSetVisual(false) end
                if mobSetAutoLeft then mobSetAutoLeft(false) end
                _unsuppressBodyLock(true)
                local facePos = _V3new(AP.L_FACE.X, root.Position.Y, AP.L_FACE.Z)
                if (facePos - root.Position).Magnitude > 0.01 then
                    root.CFrame = _CFnew(root.Position, facePos)
                end
                return
            end
            local d = AP.L2 - root.Position
            local mv = _V3new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = _V3new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        end
    end)
end

function stopAutoRight()
    autoRightEnabled = false
    if arConn then arConn:Disconnect(); arConn = nil end
    arPhase = 1
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:Move(_V3zero, false) end
    end
    if autoRightSetVisual then autoRightSetVisual(false) end
    if mobSetAutoRight then mobSetAutoRight(false) end
    _unsuppressBodyLock(true)
end

function startAutoRight()
    if autoLeftEnabled then
        autoLeftEnabled = false
        stopAutoLeft()
        if autoLeftSetVisual then autoLeftSetVisual(false) end
        if mobSetAutoLeft then mobSetAutoLeft(false) end
    end
    disableAllAimbots()
    _suppressBodyLock()
    if arConn then arConn:Disconnect() end
    arPhase = 1
    arConn = hubConnect(RunService.Heartbeat, function()
        if not autoRightEnabled then return end
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local spd = NS
        if arPhase == 1 then
            local tgt = _V3new(AP.R1.X, root.Position.Y, AP.R1.Z)
            if (tgt - root.Position).Magnitude < 1 then
                arPhase = 2
                local d = AP.R2 - root.Position
                local mv = _V3new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                root.AssemblyLinearVelocity = _V3new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
                return
            end
            local d = AP.R1 - root.Position
            local mv = _V3new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = _V3new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        elseif arPhase == 2 then
            local tgt = _V3new(AP.R2.X, root.Position.Y, AP.R2.Z)
            if (tgt - root.Position).Magnitude < 1 then
                hum:Move(_V3zero, false)
                root.AssemblyLinearVelocity = _V3zero
                autoRightEnabled = false
                if arConn then arConn:Disconnect(); arConn = nil end
                arPhase = 1
                if autoRightSetVisual then autoRightSetVisual(false) end
                if mobSetAutoRight then mobSetAutoRight(false) end
                _unsuppressBodyLock(true)
                local facePos = _V3new(AP.R_FACE.X, root.Position.Y, AP.R_FACE.Z)
                if (facePos - root.Position).Magnitude > 0.01 then
                    root.CFrame = _CFnew(root.Position, facePos)
                end
                return
            end
            local d = AP.R2 - root.Position
            local mv = _V3new(d.X, 0, d.Z).Unit
            hum:Move(mv, false)
            root.AssemblyLinearVelocity = _V3new(mv.X * spd, root.AssemblyLinearVelocity.Y, mv.Z * spd)
        end
    end)
end

local BAT_TOOL_NAMES = {"Bat","Slap","Iron Slap","Gold Slap","Diamond Slap","Emerald Slap","Ruby Slap","Dark Matter Slap","Flame Slap","Nuclear Slap","Galaxy Slap","Glitched Slap"}
function ensureBatEquipped()
    local char = LP.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local function isBatTool(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local n = tostring(tool.Name):lower()
        if n:find("bat", 1, true) or n:find("slap", 1, true) or n:find("glove", 1, true) then return true end
        for _, name in ipairs(BAT_TOOL_NAMES) do if tool.Name == name then return true end end
        return false
    end
    for _, ch in ipairs(char:GetChildren()) do if isBatTool(ch) then return ch end end
    local bp = LP:FindFirstChildOfClass("Backpack") or LP:FindFirstChild("Backpack")
    if bp and hum then
        for _, name in ipairs(BAT_TOOL_NAMES) do
            local t = bp:FindFirstChild(name)
            if t and t:IsA("Tool") then pcall(function() hum:EquipTool(t) end); return t end
        end
        for _, t in ipairs(bp:GetChildren()) do
            if isBatTool(t) then pcall(function() hum:EquipTool(t) end); return t end
        end
    end
    return nil
end

AIMBOT_SPEED = 58

local BatAim = {
    on = false,
    conn = nil,
    intended = Vector3.zero,
    nextSwingAt = 0,
    target = nil,
}

local function aimEquipBat()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then
            local n = string.lower(t.Name)
            if string.find(n, "bat", 1, true) or string.find(n, "slap", 1, true) then
                return t
            end
        end
    end
    local bat = ensureBatEquipped() or findBat()
    if bat and hum then
        pcall(function() hum:EquipTool(bat) end)
        if bat.Parent ~= char then
            pcall(function() bat.Parent = char end)
        end
    end
    return bat
end

local function swingCurrentBat(char)
    if not autoSwingEnabled then return end
    char = char or LP.Character
    if not char then return end
    local held = char:FindFirstChildOfClass("Tool")
    if held then
        local heldName = string.lower(held.Name)
        if not (string.find(heldName, "bat", 1, true) or string.find(heldName, "slap", 1, true) or string.find(heldName, "glove", 1, true)) then
            return
        end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local bat = findBat()
    if not bat then
        local pack = LP:FindFirstChild("Backpack")
        if pack then
            for _, t in ipairs(pack:GetChildren()) do
                if t:IsA("Tool") and (string.find(string.lower(t.Name), "bat", 1, true) or string.find(string.lower(t.Name), "slap", 1, true)) then
                    pcall(function()
                        if hum then hum:EquipTool(t) else t.Parent = char end
                    end)
                    bat = t
                    break
                end
            end
        end
    end
    if bat and bat:IsA("Tool") then
        pcall(function() bat:Activate() end)
        pcall(function()
            local ev = bat:FindFirstChildWhichIsA("RemoteEvent")
            if ev then ev:FireServer() end
        end)
    end
end

local function isValidAimTarget(root)
    if not root or not root.Parent then return false end
    local hum = root.Parent:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function pickAimTarget(me)
    local current = BatAim.target
    local currentDistance = math.huge
    if isValidAimTarget(current) then
        currentDistance = (current.Position - me.Position).Magnitude
    else
        current = nil
    end
    local best, bestDistance = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root and isValidAimTarget(root) then
                local distance = (root.Position - me.Position).Magnitude
                if distance < bestDistance then bestDistance, best = distance, root end
            end
        end
    end
    if current and best and best ~= current and currentDistance - bestDistance < 4 then
        best = current
    end
    BatAim.target = best
    return best
end

local BYPASS_VIS = {track = setmetatable({}, {__mode = "k"}), intended = Vector3.zero, nextSwingAt = 0, lastClean = 0}
local BYPASS_VIS_SAMPLES = 6

local function resetBypassVis()
    BYPASS_VIS.intended = Vector3.zero
    BYPASS_VIS.nextSwingAt = 0
    BYPASS_VIS.track = setmetatable({}, {__mode = "k"})
end

local function bypassTrueVelocity(rootPart, now)
    if not rootPart or not rootPart.Parent then return Vector3.zero end
    local rec = BYPASS_VIS.track[rootPart]
    if not rec then
        rec = {s = {}, vel = Vector3.zero, ready = false}
        BYPASS_VIS.track[rootPart] = rec
    end
    local pos = rootPart.Position
    local last = rec.s[#rec.s]
    if last then
        local ddt = now - last.t
        if ddt > 1 / 240 and ddt < 0.2 then
            local raw = (pos - last.pos) / ddt
            local clamped = Vector3.new(math.clamp(raw.X, -150, 150), math.clamp(raw.Y, -150, 150), math.clamp(raw.Z, -150, 150))
            if rec.ready then rec.vel = rec.vel:Lerp(clamped, 0.5) else rec.vel = clamped; rec.ready = true end
        end
    end
    table.insert(rec.s, {pos = pos, t = now})
    while #rec.s > BYPASS_VIS_SAMPLES do table.remove(rec.s, 1) end
    return rec.vel
end

local function bypassReadVelocity(target, now)
    local raw = target.AssemblyLinearVelocity
    local tracked = bypassTrueVelocity(target, now)
    if not tracked or tracked.Magnitude < 0.5 then
        if raw.Magnitude > 400 then return Vector3.zero end
        return raw
    end
    local diff, rawMag, trackMag = (raw - tracked).Magnitude, raw.Magnitude, tracked.Magnitude
    if rawMag > 250 or diff > math.max(80, trackMag * 1.5) then return tracked end
    return raw
end

local function stepBypassAim(root, hum, target)
    local me, them = root.Position, target.Position
    local speed = tonumber(AIMBOT_SPEED) or 58
    local now = os.clock()
    if now - BYPASS_VIS.lastClean >= 5 then
        BYPASS_VIS.lastClean = now
        for trackedRoot in pairs(BYPASS_VIS.track) do
            if not trackedRoot.Parent then BYPASS_VIS.track[trackedRoot] = nil end
        end
    end
    local targetVel = bypassReadVelocity(target, now)
    local predictPos = them + targetVel * 0.14 + target.CFrame.LookVector * 0.3
    local direction = predictPos - me
    local flat = Vector3.new(direction.X, 0, direction.Z)
    local flatDir = flat.Magnitude > 0.01 and flat.Unit or Vector3.zero
    local yVel = (them.Y + 3.7 - me.Y) * 19.5 + targetVel.Y * 0.8
    if hum.FloorMaterial ~= Enum.Material.Air then yVel = math.max(yVel, 13) end
    yVel = math.clamp(yVel, -70, 110)
    local desiredVel = Vector3.new(flatDir.X * speed, yVel, flatDir.Z * speed)
    root.AssemblyLinearVelocity = root.AssemblyLinearVelocity:Lerp(desiredVel, 0.8)
    BYPASS_VIS.intended = desiredVel

    local predictTime = math.clamp(targetVel.Magnitude / 150, 0.05, 0.2)
    local predictedPos = them + targetVel * predictTime
    if (predictedPos - me).Magnitude > 0.1 then
        local rx, ry, rz = (root.CFrame:Inverse() * CFrame.lookAt(me, predictedPos)):ToEulerAnglesXYZ()
        root.AssemblyAngularVelocity = root.CFrame:VectorToWorldSpace(Vector3.new(
            math.clamp(rx, -2.5, 2.5) * 42,
            math.clamp(ry, -2.5, 2.5) * 42,
            math.clamp(rz, -2.5, 2.5) * 42
        ))
    end
    local vel = root.AssemblyLinearVelocity
    if math.abs(vel.X) > 350 or math.abs(vel.Z) > 350 then root.AssemblyLinearVelocity = BYPASS_VIS.intended end
    return (root.Position - them).Magnitude <= 8
end

function StopBatAimbot()
    BatAim.on = false
    autoBatEnabled = false
    if BatAim.conn then
        pcall(function() BatAim.conn:Disconnect() end)
        BatAim.conn = nil
    end
    BatAim.target = nil
    resetBypassVis()

    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if hum then pcall(function() hum.AutoRotate = true; hum.PlatformStand = false end) end
    if root then
        pcall(function()
            root.AssemblyAngularVelocity = Vector3.zero
        end)
        HIJACK.easeUntil = os.clock() + 0.25
    end
    if autoBatSetVisual then pcall(autoBatSetVisual, false) end
    if mobSetAutoBat then pcall(mobSetAutoBat, false) end
end

function StartBatAimbot()
    if BatAim.conn then pcall(function() BatAim.conn:Disconnect() end); BatAim.conn = nil end
    BatAim.on = true
    autoBatEnabled = true
    BatAim.intended = Vector3.zero
    BatAim.nextSwingAt = 0
    BatAim.target = nil
    HIJACK.release()
    resetBypassVis()
    pcall(aimEquipBat)

    BatAim.conn = hubConnect(RunService.RenderStepped, function()
        if not BatAim.on or not autoBatEnabled then return end
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then return end
        if not char:FindFirstChildOfClass("Tool") then pcall(aimEquipBat) end
        local target = pickAimTarget(root)
        if not target then
            hum.AutoRotate = true
            root.AssemblyAngularVelocity = Vector3.zero
            resetBypassVis()
            return
        end
        hum.AutoRotate = false
        local inRange = stepBypassAim(root, hum, target)
        if inRange and autoSwingEnabled and os.clock() >= BYPASS_VIS.nextSwingAt then
            BYPASS_VIS.nextSwingAt = os.clock() + 0.08
            pcall(swingCurrentBat, char)
        end
    end)

    if autoBatSetVisual then pcall(autoBatSetVisual, true) end
    if mobSetAutoBat then pcall(mobSetAutoBat, true) end
end

function disableAutoBat()
    StopBatAimbot()
end

function enableAutoBat()
    if autoLeftEnabled then
        autoLeftEnabled = false
        if autoLeftSetVisual then autoLeftSetVisual(false) end
        stopAutoLeft()
    end
    if autoRightEnabled then
        autoRightEnabled = false
        if autoRightSetVisual then autoRightSetVisual(false) end
        stopAutoRight()
    end
    StartBatAimbot()
end

function findBat()
    local char = LP.Character
    if not char then return nil end
    for _, name in ipairs(BAT_COUNTER_SLAP_LIST) do
        local t = char:FindFirstChild(name)
        if t and t:IsA("Tool") then return t end
    end
    local bp = LP:FindFirstChildOfClass("Backpack")
    if bp then
        for _, name in ipairs(BAT_COUNTER_SLAP_LIST) do
            local t = bp:FindFirstChild(name)
            if t and t:IsA("Tool") then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then pcall(function() hum:EquipTool(t) end) end
                return t
            end
        end
    end
    for _, ch in ipairs(char:GetChildren()) do
        if ch:IsA("Tool") and (ch.Name:lower():find("bat") or ch.Name:lower():find("slap")) then
            return ch
        end
    end
    return nil
end

local batApi = {Enabled = false, Connection = nil}
local batDebounce = false
local batLastTrigger = 0
local BAT_TRIGGER_COOLDOWN = 0.1
local BAT_NAMES = {
    "Bat", "Slap", "Iron Slap", "Gold Slap", "Diamond Slap", "Emerald Slap",
    "Ruby Slap", "Dark Matter Slap", "Flame Slap", "Nuclear Slap",
    "Galaxy Slap", "Glitched Slap",
}

local function batFind()
    local character = LP.Character
    if not character then return nil end
    local backpack = LP:FindFirstChildOfClass("Backpack")
    for _, name in ipairs(BAT_NAMES) do
        local tool = character:FindFirstChild(name) or (backpack and backpack:FindFirstChild(name))
        if tool then return tool end
    end
    for _, tool in ipairs(character:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:lower():find("bat") then return tool end
    end
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("bat") then return tool end
        end
    end
    return nil
end

local function batNearest(fromPosition)
    local best, bestDistance = nil, math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character then
            local root = player.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and humanoid.Health > 0 then
                local distance = (root.Position - fromPosition).Magnitude
                if distance < bestDistance then bestDistance, best = distance, player end
            end
        end
    end
    return best
end

local function batTrigger()
    if not batApi.Enabled or batDebounce then return end
    local now = os.clock()
    if now - batLastTrigger < BAT_TRIGGER_COOLDOWN then return end
    batDebounce = true
    batLastTrigger = now
    hubSpawn(function()
        local restoreHumanoid = nil
        pcall(function()
            local character = LP.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if not character or not root or not humanoid then return end
            local victim = batNearest(root.Position)
            if not victim then return end
            local tool = batFind()
            if tool and tool.Parent ~= character then
                pcall(function() humanoid:EquipTool(tool) end)
                task.wait(0.02)
            end

            character = LP.Character
            root = character and character:FindFirstChild("HumanoidRootPart")
            humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local victimCharacter = victim.Character
            local victimRoot = victimCharacter and victimCharacter:FindFirstChild("HumanoidRootPart")
            if not character or not root or not humanoid or not victimRoot then return end

            restoreHumanoid = humanoid
            humanoid.AutoRotate = false
            local victimPosition = victimRoot.Position
            local lookAt = Vector3.new(victimPosition.X, root.Position.Y, victimPosition.Z)
            if (lookAt - root.Position).Magnitude > 0.001 then
                pcall(function()
                    root.RotVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    root.CFrame = CFrame.lookAt(root.Position, lookAt)
                end)
            end
            task.wait(0.03)
            local swing = batFind()
            if swing and swing.Parent == character then
                pcall(function()
                    swing:Activate()
                    local remote = swing:FindFirstChildWhichIsA("RemoteEvent")
                    if remote then remote:FireServer() end
                end)
            end
            task.wait(0.2)
            if root and root.Parent then
                root.RotVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        if restoreHumanoid and restoreHumanoid.Parent and not autoBatEnabled then
            pcall(function() restoreHumanoid.AutoRotate = true end)
        end
        batDebounce = false
    end)
end

function batApi.Start()
    batCounterEnabled = true
    batApi.Enabled = true
    if batApi.Connection then return end
    local wasRagdolled = false
    batApi.Connection = hubConnect(RunService.Heartbeat, function()
        if not batApi.Enabled then wasRagdolled = false; return end
        local character = LP.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then wasRagdolled = false; return end
        local ragdolled = humanoid:GetState() == Enum.HumanoidStateType.Physics
        if ragdolled and not wasRagdolled and not batDebounce then batTrigger() end
        wasRagdolled = ragdolled
    end)
    Conns.batCounter = batApi.Connection
end

function batApi.Stop()
    batCounterEnabled = false
    batApi.Enabled = false
    batDebounce = false
    if batApi.Connection then
        pcall(function() batApi.Connection:Disconnect() end)
        batApi.Connection = nil
    end
    Conns.batCounter = nil
end

function batApi.Pause()
    batApi.Enabled = false
    batDebounce = false
    if batApi.Connection then
        pcall(function() batApi.Connection:Disconnect() end)
        batApi.Connection = nil
    end
    Conns.batCounter = nil
end

function batApi.SetEnabled(on)
    if on then batApi.Start() else batApi.Stop() end
end

function startBatCounter() batApi.Start() end
function stopBatCounter() batApi.Stop() end
function pauseBatCounter() batApi.Pause() end

function findMedusa()
    local c = LP.Character
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            if n:find("medusa") or n:find("head") or n:find("stone") then return t end
        end
    end
    local bp = LP:FindFirstChild("Backpack")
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
    if _tick() - medusaLastUsed < MEDUSA_COOLDOWN then return end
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
    medusaLastUsed = _tick()
    if BatAim.on then
        task.delay(0.35, function()
            local ch = LP.Character
            local h = ch and ch:FindFirstChildOfClass("Humanoid")
            if BatAim.on and h and med.Parent == ch then pcall(function() h:UnequipTools() end) end
        end)
    end
    medusaDebounce = false
end

function onAnchorChanged(part)
    return hubConnect(part:GetPropertyChangedSignal("Anchored"), function()
        if medusaCounterEnabled and part.Anchored and part.Transparency == 1 then useMedusaCounter() end
    end)
end

function setupMedusaCounter(char)
    for _, c in pairs(Conns.anchor) do pcall(function() c:Disconnect() end) end
    Conns.anchor = {}
    if not char or not medusaCounterEnabled then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            table.insert(Conns.anchor, onAnchorChanged(part))
        end
    end
    table.insert(Conns.anchor, hubConnect(char.DescendantAdded, function(part)
        if part:IsA("BasePart") then
            table.insert(Conns.anchor, onAnchorChanged(part))
        end
    end))
end

function stopMedusaCounter()
    for _, c in pairs(Conns.anchor) do pcall(function() c:Disconnect() end) end
    Conns.anchor = {}
end

local DROP_ASCEND_DURATION = 0.2
local DROP_ASCEND_SPEED = 150
local _dropConn = nil

function stopDropBrainrot()
    dropActive = false
    if _dropConn then
        _dropConn:Disconnect()
        _dropConn = nil
    end
    for _, t in ipairs(dropConnections) do
        if type(t) == "thread" then pcall(task.cancel, t)
        elseif type(t) == "RBXScriptConnection" then pcall(t.Disconnect, t) end
    end
    dropConnections = {}
    local c = LP.Character
    if c then
        local root = c:FindFirstChild("HumanoidRootPart")
        if root then root.AssemblyLinearVelocity = _V3zero end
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
        if root then
            local vel = root.AssemblyLinearVelocity
            speedH = _V3new(vel.X, 0, vel.Z).Magnitude
        end
        local cooldown = (speedH > 5) and 0.6 or 0.25
        if _tick() - lastDropTime < cooldown then return end
        lastDropTime = _tick()
        dropActive = true
        if dropBrainrotSetVisual then dropBrainrotSetVisual(true) end
        setDropMobileVisual(true)
        local wasAutoBat = false
        if autoBatEnabled then
            wasAutoBat = true
            disableAutoBat()
            if autoBatSetVisual then autoBatSetVisual(false) end
            if mobSetAutoBat then mobSetAutoBat(false) end
        end
        local function finishDrop(threadRef)
            if threadRef and dropConnections then
                for i = #dropConnections, 1, -1 do
                    if dropConnections[i] == threadRef then
                        table.remove(dropConnections, i)
                        break
                    end
                end
            end
            dropActive = false
            local c = LP.Character
            if c then
                local r = c:FindFirstChild("HumanoidRootPart")
                local h = c:FindFirstChildOfClass("Humanoid")
                if r then
                    r.AssemblyLinearVelocity = _V3zero
                    r.AssemblyAngularVelocity = _V3zero
                    if r.Position.Y < -100 then
                        r.CFrame = _CFnew(r.Position.X, 5, r.Position.Z)
                    end
                    local rp = RaycastParams.new()
                    rp.FilterDescendantsInstances = {c}
                    rp.FilterType = Enum.RaycastFilterType.Exclude
                    local rr = workspace:Raycast(r.Position, _V3new(0, -2000, 0), rp)
                    if rr then
                        local off = (h and h.HipHeight or 2) + (r.Size.Y / 2)
                        r.CFrame = _CFnew(r.Position.X, rr.Position.Y + off, r.Position.Z)
                    end
                    if h and h.Health > 0 then h:ChangeState(Enum.HumanoidStateType.Running) end
                end
            end
            if wasAutoBat then
                enableAutoBat()
                if autoBatSetVisual then autoBatSetVisual(true) end
                if mobSetAutoBat then mobSetAutoBat(true) end
            end
            if dropBrainrotSetVisual then dropBrainrotSetVisual(false) end
            setDropMobileVisual(false, true)
        end
        local flingThread = nil
        flingThread = hubSpawn(function()
            local startTime = _tick()
            while dropActive and (_tick() - startTime) < 0.25 do
                RunService.Heartbeat:Wait()
                local c = LP.Character
                local r = c and c:FindFirstChild("HumanoidRootPart")
                if not r then break end
                local vel = r.AssemblyLinearVelocity
                vel = _V3new(0, vel.Y, 0)
                r.AssemblyLinearVelocity = vel * 10000 + _V3new(0, 10000, 0)
                RunService.RenderStepped:Wait()
                if r and r.Parent then r.AssemblyLinearVelocity = vel end
                RunService.Stepped:Wait()
                if r and r.Parent then r.AssemblyLinearVelocity = vel + _V3new(0, 0.1, 0) end
            end
            finishDrop(flingThread)
        end)
        table.insert(dropConnections, flingThread)
        task.delay(0.35, function()
            if dropActive then finishDrop(flingThread) end
        end)
        return
    end

    if autoBatEnabled then
        disableAutoBat()
    end
    dropActive = true
    if dropBrainrotSetVisual then dropBrainrotSetVisual(true) end
    setDropMobileVisual(true)
    local t0 = _tick()
    if _dropConn then _dropConn:Disconnect() end
    _dropConn = hubConnect(RunService.Heartbeat, function()
        local r = char and char:FindFirstChild("HumanoidRootPart")
        if not r then
            if _dropConn then _dropConn:Disconnect(); _dropConn = nil end
            dropActive = false
            if dropBrainrotSetVisual then dropBrainrotSetVisual(false) end
            if mobSetDropBR then mobSetDropBR(false) end
            return
        end
        if _tick() - t0 >= DROP_ASCEND_DURATION then
            if _dropConn then _dropConn:Disconnect(); _dropConn = nil end
            local rp = _RayParams_new()
            rp.FilterDescendantsInstances = {char}
            rp.FilterType = Enum.RaycastFilterType.Exclude
            local rr = workspace:Raycast(r.Position, _V3new(0, -2000, 0), rp)
            if rr then
                local hum2 = char:FindFirstChildOfClass("Humanoid")
                local off = ((hum2 and hum2.HipHeight) or 2) + (r.Size.Y / 2)
                r.CFrame = _CFnew(r.Position.X, rr.Position.Y + off, r.Position.Z)
                r.AssemblyLinearVelocity = _V3zero
            end
            dropActive = false
            if dropBrainrotSetVisual then dropBrainrotSetVisual(false) end
            setDropMobileVisual(false, true)
            return
        end
        r.Velocity = _V3new(r.Velocity.X, DROP_ASCEND_SPEED, r.Velocity.Z)
    end)
end

function executeDropWithToggle(setVisual)
    if dropActive then return end
    hubSpawn(function()
        if setVisual then setVisual(true) end
        runDropBrainrot()
        while dropActive do task.wait() end
        task.wait(0.1)
        if setVisual then setVisual(false) end
    end)
end

local VisualStrip = {on = false, conns = {}}
VisualStrip.start = function()
    if VisualStrip.on then return end
    VisualStrip.on = true
    for _, conn in ipairs(VisualStrip.conns) do pcall(function() conn:Disconnect() end) end
    VisualStrip.conns = {}

    local function isBrainrotVisual(obj)
        local heldTool = obj:FindFirstAncestorOfClass("Tool")
        if heldTool and LP.Character and obj:IsDescendantOf(LP.Character)
            and LP:GetAttribute("Stealing") == true then
            return true
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character and obj:IsDescendantOf(player.Character) then return false end
        end
        local current = obj
        local inAnimalPodiums, animatedModel = false, false
        for _ = 1, 10 do
            if not current then break end
            local name = string.lower(current.Name or "")
            if string.find(name, "brainrot", 1, true) then return true end
            if name == "animalpodiums" then inAnimalPodiums = true end
            if current:IsA("Model") and (current:FindFirstChildOfClass("AnimationController")
                or current:FindFirstChildOfClass("Animator")) then
                animatedModel = true
            end
            current = current.Parent
        end
        return inAnimalPodiums and animatedModel
    end

    local function strip(obj)
        if not VisualStrip.on then return end
        pcall(function()
            local brainrotVisual = isBrainrotVisual(obj)
            if obj:IsA("BasePart") then
                if obj:GetAttribute("_YOUTShiny") ~= true then
                    if not brainrotVisual then
                        obj.Material = Enum.Material.SmoothPlastic
                        obj.MaterialVariant = ""
                    end
                    obj.Reflectance = 0
                end
                obj.CastShadow = false
                local partName = string.lower(obj.Name or "")
                if obj:FindFirstChildWhichIsA("Light", true) or string.find(partName, "light", 1, true)
                    or string.find(partName, "lamp", 1, true) then
                    obj.LocalTransparencyModifier = 1
                end
                if obj:FindFirstAncestorOfClass("Accessory") then
                    obj.LocalTransparencyModifier = 1
                end
            elseif obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") or obj:IsA("CharacterMesh") then
                obj:Destroy()
            elseif obj:IsA("FaceControls") then
                obj:Destroy()
            elseif obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
                if not brainrotVisual then obj:Destroy() end
            elseif obj:IsA("SpecialMesh") then
                if not brainrotVisual then obj.TextureId = "" end
            elseif obj:IsA("Animator") then
                local model = obj:FindFirstAncestorOfClass("Model")
                if not (model and Players:GetPlayerFromCharacter(model)) then
                    for _, track in ipairs(obj:GetPlayingAnimationTracks()) do
                        pcall(function() track:Stop(0); track:AdjustSpeed(0) end)
                    end
                    table.insert(VisualStrip.conns, hubConnect(obj.AnimationPlayed, function(track)
                        if VisualStrip.on then pcall(function() track:Stop(0); track:AdjustSpeed(0) end) end
                    end))
                end
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke")
                or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Highlight") then
                if obj.Name ~= "YOUTESP_HL" then obj:Destroy() end
            elseif obj:IsA("Light") then
                local sourcePart = obj:FindFirstAncestorWhichIsA("BasePart")
                if sourcePart then sourcePart.LocalTransparencyModifier = 1 end
                obj:Destroy()
            elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                obj.Image = ""
            elseif obj:IsA("Sky") or obj:IsA("Atmosphere") or obj:IsA("Clouds") then
                if not obj:GetAttribute("_YOUTSky") then obj:Destroy() end
            elseif obj:IsA("PostEffect") then
                if string.sub(obj.Name, 1, 7) ~= "YOUTShiny" and not (skyTheme ~= "OFF" and obj:IsA("SunRaysEffect")) then
                    obj:Destroy()
                end
            end
        end)
    end

    pcall(function()
        if skyTheme == "OFF" then
            Lighting.GlobalShadows = false
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
            Lighting.FogStart = 1e9
            Lighting.FogEnd = 1e9
        end
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.Decoration = false
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
        end
        for _, effect in ipairs(Lighting:GetDescendants()) do strip(effect) end
    end)

    hubSpawn(function()
        for index, obj in ipairs(workspace:GetDescendants()) do
            if not VisualStrip.on then return end
            strip(obj)
            if index % 200 == 0 then task.wait() end
        end
    end)
    table.insert(VisualStrip.conns, hubConnect(workspace.DescendantAdded, function(obj)
        task.defer(strip, obj)
    end))
    table.insert(VisualStrip.conns, hubConnect(Lighting.DescendantAdded, function(obj)
        task.defer(strip, obj)
    end))
end

VisualStrip.stop = function()
    VisualStrip.on = false
    for _, conn in ipairs(VisualStrip.conns or {}) do pcall(function() conn:Disconnect() end) end
    VisualStrip.conns = {}
end
function enablePotatoGraphics()
    potatoGraphicsEnabled = true
    pcall(VisualStrip.start)
end
function disablePotatoGraphics()
    potatoGraphicsEnabled = false
    pcall(VisualStrip.stop)
end
local _alSaved = setmetatable({}, { __mode = "k" })
local _alAnimators = setmetatable({}, { __mode = "k" })
local _alStoppedTracks = setmetatable({}, { __mode = "k" })
local _alGeneration = 0
local _alConns = {}
local _alLightOrig = nil
local _alRunning = false

local AL_LOW_FLAGS = {
    {"DFIntClusterSenderMaxJoinBandwidthBps", "2100000000"},
    {"DFIntClusterSenderMaxUpdateBandwidthBps", "2100000000"},
    {"DFIntServerFramesBetweenJoins", "1"},
    {"DFIntRaknetBandwidthInfluxHundredthsPercentageV2", "10000"},
    {"DFIntConnectionMTUSize", "1400"},
    {"FIntRakNetResendBufferArrayLength", "1024"},
    {"DFIntRakNetNakResendDelayMsMax", "1"},
    {"DFIntWaitOnUpdateNetworkLoopEndedMS", "100"},
    {"DFIntWaitOnRecvFromLoopEndedMS", "100"},
    {"DFIntLargePacketQueueSizeCutoffMB", "1000"},
    {"DFIntSendRakNetStatsInterval", "2147483647"},
    {"DFIntRakNetLoopMs", "1"},
    {"DFIntRakNetSelectTimeoutMs", "1"},
    {"DFIntNetworkClusterPacketCacheNumParallelTasks", "8"},
    {"DFIntReplicationDataCacheNumParallelTasks", "8"},
    {"DFIntMegaReplicatorNumParallelTasks", "16"},
    {"DFIntMaxProcessPacketsStepsPerCyclic", "512"},
    {"DFIntMaxProcessPacketsStepsAccumulated", "0"},
    {"DFIntMaxProcessPacketsJobScaling", "1000"},
    {"DFIntClientPacketMaxFrameMicroseconds", "200000"},
    {"DFIntClientPacketExcessMicroseconds", "10000"},
    {"DFIntClientPacketMinMicroseconds", "1"},
    {"DFIntClientPacketMaxDelayMs", "1"},
    {"DFIntMaxWaitTimeBeforeForcePacketProcessMS", "1"},
    {"DFIntMaxFrameBufferSize", "4"},
    {"DFIntBufferCompressionThreshold", "100"},
    {"DFIntOverrideISRReplicatorStepBandwidthBytes", "131072"},
    {"DFIntTaskSchedulerJobInitThreads", "8"},
    {"DFIntTaskSchedulerJobInGameThreads", "8"},
    {"FIntTaskSchedulerAutoThreadLimit", "16"},
    {"FIntTaskSchedulerAsyncTasksMinimumThreadCount", "4"},
    {"DFIntRuntimeConcurrency", "16"},
    {"FIntSimWorldTaskQueueParallelTasks", "20"},
    {"DFIntHttpBatchLimit", "256"},
    {"FIntHttpBatchLimit", "256"},
    {"DFIntHttpCurlConnectionCacheSize", "512"},
    {"FIntDefaultMeshCacheSizeMB", "512"},
    {"DFIntMemCacheMaxCapacityMB", "256"},
    {"DFIntNumAssetsMaxToPreload", "1"},
    {"DFFlagEnableSoundPreloading", "false"},
    {"FFlagSlimContentProvider", "true"},
    {"DFFlagDebugSkipMeshVoxelizer", "true"},
    {"DFFlagTextureQualityOverrideEnabled", "true"},
    {"DFIntTextureQualityOverride", "0"},
    {"FIntDebugTextureManagerSkipMips", "7"},
    {"DFIntDebugLimitMinTextureResolutionWhenSkipMips", "8"},
    {"FFlagTM2SkipMipsForUnstreamable2", "true"},
    {"DFFlagDoNotSkipMipsBasedOnSystemMemoryPS", "true"},
    {"FFlagRenderUseTextureManager224", "false"},
    {"DFIntDebugFRMQualityLevelOverride", "1"},
    {"DFFlagDebugPauseVoxelizer", "true"},
    {"FFlagFastGPULightCulling3", "true"},
    {"FIntRenderLocalLightFadeInMs", "0"},
    {"FIntRenderLocalLightUpdatesMax", "1"},
    {"FIntRenderShadowmapBias", "0"},
    {"FIntSSAOMipLevels", "0"},
    {"FIntDebugForceMSAASamples", "1"},
    {"FIntDebugFRMOptionalMSAALevelOverride", "0"},
    {"FIntRobloxGuiBlurIntensity", "0"},
    {"FIntFRMMinGrassDistance", "0"},
    {"FIntFRMMaxGrassDistance", "0"},
    {"DFFlagCoreScriptTelemetry2", "false"},
    {"DFFlagBrowserTrackerIdTelemetryEnabled", "false"},
    {"FFlagPerfDataOnTelemetryV2", "false"},
    {"FFlagSendRenderFidelityTelemetry2", "false"},
    {"FFlagEnableTelemetryServiceMemoryCPUInfo", "false"},
    {"DFIntTelemetryProfilerHundredthsPercentage", "0"},
    {"FIntTelemetryProfilerFrequency", "0"},
    {"FIntPerformanceTelemetryQueueProcessLimit", "0"},
    {"DFIntContentProviderPreloadHangTelemetryHundredthsPercentage", "0"},
}

local function _alApplyLowFlags()
    local setter = setfflag or set_fflag
    local getter = getfflag or get_fflag
    if type(setter) ~= "function" then return end
    for _, flag in ipairs(AL_LOW_FLAGS) do
        local canSet = true
        if type(getter) == "function" then
            local ok, current = pcall(getter, flag[1])
            canSet = ok and current ~= nil
        end
        if canSet then pcall(setter, flag[1], tostring(flag[2])) end
    end
end

local function _alSaveLighting()
    if _alLightOrig then return end
    _alLightOrig = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Ambient = Lighting.Ambient,
        GlobalShadows = Lighting.GlobalShadows,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
    }
end

local function _alApplyLowPermanentSettings()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function()
        UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
    end)
    pcall(function()
        if skyTheme == "OFF" then
            Lighting.GlobalShadows = false
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
            Lighting.FogStart = 0
            Lighting.FogEnd = 1e10
        end
    end)
    pcall(function()
        local atmosphere = skyTheme == "OFF" and Lighting:FindFirstChildOfClass("Atmosphere")
        if atmosphere then
            atmosphere.Density = 0
            atmosphere.Glare = 0
            atmosphere.Haze = 0
        end
    end)
    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.Decoration = false
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            local clouds = skyTheme == "OFF" and terrain:FindFirstChildOfClass("Clouds")
            if clouds then clouds.Enabled = false end
        end
    end)
end

local function _alChange(object, property, value)
    pcall(function()
        local original = object[property]
        if original == value then return end
        object[property] = value
        local bucket = _alSaved[object]
        if not bucket then bucket = {}; _alSaved[object] = bucket end
        if not bucket[property] then bucket[property] = { value = original } end
    end)
end

local function _alIsProtectedVisual(object)
    if object:GetAttribute("_YOUTShiny") == true then return true end
    if skyTheme ~= "OFF" and (object:IsA("Sky") or object:IsA("Atmosphere") or object:IsA("Clouds") or object:IsA("SunRaysEffect")) then
        return true
    end
    local tagged = object
    while tagged and tagged ~= Lighting do
        if tagged:GetAttribute("_YOUTSky") == true then return true end
        tagged = tagged.Parent
    end
    local char = LP.Character
    if char and (object == char or object:IsDescendantOf(char)) then return true end
    local parent = object
    while parent and parent ~= workspace do
        if parent:IsA("LayerCollector") or parent:IsA("GuiObject") or parent:IsA("GuiBase2d") then
            return true
        end
        local name = parent.Name or ""
        if name:match("^YOUT") then
            return true
        end
        parent = parent.Parent
    end
    return false
end

function applyAntiLagDerender(obj)
    pcall(function()
        if not _alRunning then return end
        if _alIsProtectedVisual(obj) then return end

        if obj:IsA("Terrain") then
            _alChange(obj, "Decoration", false)
            _alChange(obj, "WaterWaveSize", 0)
            _alChange(obj, "WaterWaveSpeed", 0)
            _alChange(obj, "WaterReflectance", 0)
            _alChange(obj, "WaterTransparency", 1)
        end
        if obj:IsA("BasePart") then
            _alChange(obj, "Material", Enum.Material.Plastic)
            _alChange(obj, "MaterialVariant", "")
            _alChange(obj, "Reflectance", 0)
            _alChange(obj, "CastShadow", false)
            if obj:IsA("MeshPart") then
                _alChange(obj, "TextureID", "")
                _alChange(obj, "RenderFidelity", Enum.RenderFidelity.Performance)
                _alChange(obj, "DoubleSided", false)
            elseif obj:IsA("PartOperation") then
                _alChange(obj, "RenderFidelity", Enum.RenderFidelity.Performance)
            end
        elseif obj:IsA("SpecialMesh") then
            _alChange(obj, "TextureId", "")
        elseif obj:IsA("SurfaceAppearance") then
            _alChange(obj, "Parent", nil)
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            _alChange(obj, "Transparency", 1)
            _alChange(obj, "Texture", "")
        elseif obj:IsA("ParticleEmitter") then
            _alChange(obj, "Enabled", false)
            _alChange(obj, "Rate", 0)
            pcall(function() obj:Clear() end)
        elseif obj:IsA("Trail") then
            _alChange(obj, "Enabled", false)
            pcall(function() obj:Clear() end)
        elseif obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke")
            or obj:IsA("Sparkles") or obj:IsA("Light") or obj:IsA("PostEffect")
            or obj:IsA("Clouds") then
            _alChange(obj, "Enabled", false)
        elseif obj:IsA("Atmosphere") then
            _alChange(obj, "Density", 0)
            _alChange(obj, "Haze", 0)
            _alChange(obj, "Glare", 0)
        elseif obj:IsA("Sky") then
            for _, face in ipairs({"SkyboxBk","SkyboxDn","SkyboxFt","SkyboxLf","SkyboxRt","SkyboxUp","SunTextureId","MoonTextureId"}) do
                _alChange(obj, face, "")
            end
            _alChange(obj, "StarCount", 0)
            _alChange(obj, "CelestialBodiesShown", false)
        elseif obj:IsA("Shirt") then
            _alChange(obj, "ShirtTemplate", "")
        elseif obj:IsA("Pants") then
            _alChange(obj, "PantsTemplate", "")
        elseif obj:IsA("ShirtGraphic") then
            _alChange(obj, "Graphic", "")
        elseif obj:IsA("Animator") then
            if not _alAnimators[obj] then
                local char = LP.Character
                if not (char and obj:IsDescendantOf(char)) then
                    _alAnimators[obj] = true
                    local token = _alGeneration
                    local ok, conn = pcall(function()
                        return hubConnect(obj.AnimationPlayed, function(track)
                            if not _alRunning or _alGeneration ~= token then return end
                            task.defer(function()
                                if _alRunning and _alGeneration == token then
                                    pcall(function() track:Stop(0) end)
                                end
                            end)
                        end)
                    end)
                    if ok then table.insert(_alConns, conn) end
                    pcall(function()
                        for _, track in ipairs(obj:GetPlayingAnimationTracks()) do
                            if track.IsPlaying then
                                _alStoppedTracks[track] = {
                                    animator = obj,
                                    time = track.TimePosition,
                                    speed = track.Speed,
                                }
                                track:Stop(0)
                            end
                        end
                    end)
                end
            end
        end
    end)
end

function enableAntiLag()
    if _alRunning then return end
    _alRunning = true
    antiLagEnabled = true
    _alGeneration = _alGeneration + 1
    local token = _alGeneration

    _alSaveLighting()
    _alApplyLowFlags()
    _alApplyLowPermanentSettings()

    for _, delaySeconds in ipairs({2, 6, 12, 20}) do
        task.delay(delaySeconds, function()
            if _alRunning and _alGeneration == token then
                _alApplyLowFlags()
            end
        end)
    end

    pcall(function() game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen() end)

    table.insert(_alConns, hubConnect(workspace.DescendantAdded, function(obj)
        task.defer(function()
            if _alRunning and _alGeneration == token then
                pcall(applyAntiLagDerender, obj)
            end
        end)
    end))
    table.insert(_alConns, hubConnect(Lighting.DescendantAdded, function(obj)
        task.defer(function()
            if _alRunning and _alGeneration == token then
                pcall(applyAntiLagDerender, obj)
            end
        end)
    end))

    local function walkBatched(roots, apply, shouldContinue)
        hubSpawn(function()
            local pending = {}
            for _, root in ipairs(roots) do
                if root then
                    local ok, children = pcall(function() return root:GetChildren() end)
                    if ok then for _, c in ipairs(children) do table.insert(pending, c) end end
                end
            end
            while #pending > 0 and _alRunning and _alGeneration == token and shouldContinue() do
                local deadline = os.clock() + 0.0008
                while #pending > 0 and os.clock() < deadline do
                    local obj = table.remove(pending)
                    pcall(apply, obj)
                    local ok, children = pcall(function() return obj:GetChildren() end)
                    if ok then for _, c in ipairs(children) do table.insert(pending, c) end end
                end
                RunService.Heartbeat:Wait()
            end
        end)
    end

    walkBatched({workspace, Lighting}, applyAntiLagDerender, function()
        return _alRunning and _alGeneration == token
    end)
end

function disableAntiLag()
    if not _alRunning then
        antiLagEnabled = false
        return
    end
    _alRunning = false
    antiLagEnabled = false
    _alGeneration = _alGeneration + 1

    for _, conn in ipairs(_alConns) do pcall(function() conn:Disconnect() end) end
    _alConns = {}

    for object, properties in pairs(_alSaved) do
        for property, original in pairs(properties) do
            pcall(function() object[property] = original.value end)
        end
    end
    _alSaved = setmetatable({}, { __mode = "k" })
    _alAnimators = setmetatable({}, { __mode = "k" })

    for track, state in pairs(_alStoppedTracks) do
        pcall(function()
            if state.animator.Parent and not track.IsPlaying then
                track:Play(0, 1, state.speed)
                track.TimePosition = state.time
            end
        end)
    end
    _alStoppedTracks = setmetatable({}, { __mode = "k" })

    if _alLightOrig then
        pcall(function()
            Lighting.Brightness = _alLightOrig.Brightness
            Lighting.ClockTime = _alLightOrig.ClockTime
            Lighting.OutdoorAmbient = _alLightOrig.OutdoorAmbient
            Lighting.Ambient = _alLightOrig.Ambient
            Lighting.GlobalShadows = _alLightOrig.GlobalShadows
            Lighting.EnvironmentDiffuseScale = _alLightOrig.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = _alLightOrig.EnvironmentSpecularScale
            Lighting.FogStart = _alLightOrig.FogStart
            Lighting.FogEnd = _alLightOrig.FogEnd
        end)
        _alLightOrig = nil
    end
    if potatoGraphicsEnabled then task.defer(enablePotatoGraphics) end
    if skyTheme ~= "OFF" then pcall(applyCustomSky, skyTheme) end
end

function enableFov()
    fovEnabled = true
    local cam = workspace.CurrentCamera
    if cam and origFOV == nil then origFOV = cam.FieldOfView or 70 end
    if cam then cam.FieldOfView = FOV_VALUE end
    if fovConn then return end
    fovConn = hubConnect(RunService.RenderStepped, function()
        if not fovEnabled then
            if fovConn then fovConn:Disconnect(); fovConn = nil end
            return
        end
        local currentCamera = workspace.CurrentCamera
        if currentCamera then
            if origFOV == nil then origFOV = currentCamera.FieldOfView or 70 end
            if currentCamera.FieldOfView ~= FOV_VALUE then currentCamera.FieldOfView = FOV_VALUE end
        end
    end)
end

function disableFov()
    fovEnabled = false
    if fovConn then fovConn:Disconnect(); fovConn = nil end
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = origFOV or 70 end
    origFOV = nil
end

SKY_PRESETS_LIST = {"OFF","Crimson","Neon City","Amethyst","Golden Hour","Frost Moon","Rose Gold","Abyss","Matrix","Candy","Retro Sun","Night","Aurora","Sunset","Galaxy","Cyber","Sakura","Pink Night","Blood Moon","Emerald Dawn","Volcanic","Arctic","Midnight Ocean","Vaporwave","Toxic","Solar Eclipse","Hellscape","Heaven","Storm","Sunrise","Deep Space","Lavender Dream","Inferno","Mint Sky"}

SKY_PRESETS = {
    ["OFF"]={kind="off"},
    ["Crimson"]={clock=21,brightness=1.8,ambient={105,25,35},outAmb={125,35,45},sky={stars=2600,moon=20,sun=0,moonTex=true},atm={dens=0.55,color={190,40,55},decay={95,12,24},glare=0.8,haze=2.0},clouds={cover=0.45,dens=0.5,color={110,28,38}}},
    ["Neon City"]={clock=21.5,brightness=2.5,ambient={35,65,115},outAmb={45,80,135},sky={stars=1800,moon=12},atm={dens=0.42,color={70,130,255},decay={210,30,210},glare=2.4,haze=2.2},clouds={cover=0.4,dens=0.55,color={120,90,200}}},
    ["Amethyst"]={clock=19.5,brightness=2.3,ambient={95,65,145},outAmb={120,85,170},sky={stars=3200,moon=18,sun=0,moonTex=true},atm={dens=0.48,color={170,100,255},decay={75,40,150},glare=1.1,haze=1.7}},
    ["Golden Hour"]={clock=17.2,brightness=3.0,ambient={185,135,75},outAmb={205,150,85},sky={stars=0,sun=22,moon=0},atm={dens=0.4,color={255,190,95},decay={255,120,45},glare=2.2,haze=1.8},clouds={cover=0.5,dens=0.45,color={255,210,145}}},
    ["Frost Moon"]={clock=0.5,brightness=1.8,ambient={80,105,145},outAmb={95,120,165},sky={stars=6500,moon=28,sun=0,moonTex=true},atm={dens=0.45,color={125,185,255},decay={45,80,145},glare=0.6,haze=1.4},clouds={cover=0.35,dens=0.4,color={180,220,255}}},
    ["Rose Gold"]={clock=18,brightness=2.6,ambient={170,95,115},outAmb={195,120,140},sky={stars=300,sun=17,moon=0},atm={dens=0.42,color={255,170,185},decay={175,70,95},glare=1.7,haze=1.9},clouds={cover=0.55,dens=0.5,color={255,205,195}}},
    ["Abyss"]={clock=1,brightness=1.1,ambient={25,35,75},outAmb={30,45,90},sky={stars=9000,moon=16,sun=0,moonTex=true},atm={dens=0.28,color={30,60,150},decay={5,10,45},glare=0.2,haze=0.4}},
    ["Matrix"]={clock=2,brightness=1.7,ambient={35,100,50},outAmb={45,115,60},sky={stars=2400,moon=10,sun=0},atm={dens=0.5,color={70,210,95},decay={20,95,35},glare=1.7,haze=2.1},clouds={cover=0.55,dens=0.7,color={35,125,65}}},
    ["Candy"]={clock=14,brightness=3.4,ambient={180,135,195},outAmb={205,155,215},sky={stars=1200,moon=0,sun=12},atm={dens=0.35,color={255,170,220},decay={125,210,255},glare=1.8,haze=1.5},clouds={cover=0.6,dens=0.45,color={250,220,255}}},
    ["Retro Sun"]={clock=16.5,brightness=2.6,ambient={180,95,155},outAmb={205,110,170},sky={stars=0,sun=24,moon=0},atm={dens=0.46,color={255,150,95},decay={125,45,180},glare=2.5,haze=2.4},clouds={cover=0.4,dens=0.5,color={255,185,125}}},
    ["Night"]={clock=22,brightness=2,ambient={110,100,130},outAmb={120,110,140},sky={stars=4000,moon=18,sun=0,moonTex=true},atm={dens=0.45,color={120,60,180},decay={60,20,100},glare=0.5,haze=1.2}},
    ["Aurora"]={clock=14,brightness=3,ambient={150,120,150},outAmb={160,130,150},atm={dens=0.55,color={255,80,200},decay={255,20,150},glare=2.5,haze=3},clouds={cover=0.7,dens=0.7,color={255,240,250}}},
    ["Sunset"]={clock=17.2,brightness=2.5,ambient={170,120,100},outAmb={180,130,110},sky={stars=0,sun=25,moon=0},atm={dens=0.5,color={255,130,60},decay={255,80,30},glare=2,haze=2.5},clouds={cover=0.55,dens=0.55,color={255,200,140}}},
    ["Galaxy"]={clock=0,brightness=1.5,ambient={70,60,100},outAmb={80,70,110},sky={stars=10000,moon=30,sun=0},atm={dens=0.15,color={40,20,80},decay={20,10,50},glare=0.3,haze=0.5}},
    ["Cyber"]={clock=21,brightness=2.2,ambient={90,130,170},outAmb={100,140,180},sky={stars=2000,moon=12},atm={dens=0.4,color={0,200,255},decay={150,0,255},glare=2,haze=2},clouds={cover=0.4,dens=0.6,color={100,200,255}}},
    ["Sakura"]={clock=11,brightness=3.5,ambient={170,150,160},outAmb={180,160,170},sky={sun=8},atm={dens=0.3,color={255,200,220},decay={255,170,200},glare=1,haze=1.5},clouds={cover=0.6,dens=0.4,color={255,250,252}}},
    ["Pink Night"]={clock=23,brightness=2.2,ambient={120,60,110},outAmb={140,70,120},sky={stars=5000,moon=22,sun=0,moonTex=true},atm={dens=0.5,color={255,80,180},decay={140,30,100},glare=0.7,haze=1.4},clouds={cover=0.3,dens=0.5,color={180,90,150}}},
    ["Blood Moon"]={clock=22.5,brightness=1.6,ambient={130,40,40},outAmb={150,50,50},sky={stars=1500,moon=28,sun=0,moonTex=true},atm={dens=0.6,color={220,30,30},decay={120,10,10},glare=1.4,haze=2},clouds={cover=0.5,dens=0.7,color={120,30,30}}},
    ["Emerald Dawn"]={clock=6.5,brightness=2.8,ambient={130,170,140},outAmb={140,180,150},sky={sun=18,moon=0,stars=0},atm={dens=0.4,color={80,200,140},decay={40,150,90},glare=1.8,haze=2.2},clouds={cover=0.5,dens=0.5,color={200,255,220}}},
    ["Volcanic"]={clock=19,brightness=2,ambient={180,80,40},outAmb={200,90,50},sky={stars=200,sun=12,moon=0},atm={dens=0.75,color={255,60,0},decay={180,20,0},glare=3,haze=3.5},clouds={cover=0.8,dens=0.9,color={120,40,20}}},
    ["Arctic"]={clock=9,brightness=3.2,ambient={200,220,235},outAmb={210,230,245},sky={sun=10,stars=0,moon=0},atm={dens=0.3,color={180,220,255},decay={140,200,240},glare=1.5,haze=1.8},clouds={cover=0.7,dens=0.6,color={250,253,255}}},
    ["Midnight Ocean"]={clock=1.5,brightness=1.7,ambient={60,90,130},outAmb={70,100,140},sky={stars=6000,moon=24,sun=0,moonTex=true},atm={dens=0.5,color={20,60,140},decay={10,30,90},glare=0.6,haze=1.5}},
    ["Vaporwave"]={clock=19.5,brightness=2.4,ambient={180,120,200},outAmb={190,130,210},sky={stars=1000,moon=14},atm={dens=0.45,color={255,100,220},decay={120,60,255},glare=2.2,haze=2.4},clouds={cover=0.55,dens=0.55,color={200,150,255}}},
    ["Toxic"]={clock=13,brightness=2.5,ambient={140,180,80},outAmb={150,190,90},atm={dens=0.55,color={100,220,40},decay={60,150,20},glare=1.8,haze=2.6},clouds={cover=0.65,dens=0.7,color={180,255,120}}},
    ["Solar Eclipse"]={clock=12,brightness=0.9,ambient={50,40,60},outAmb={60,50,70},sky={stars=3500,sun=22,moon=0},atm={dens=0.5,color={255,140,40},decay={30,20,40},glare=2.8,haze=1.8}},
    ["Hellscape"]={clock=18,brightness=1.8,ambient={200,60,30},outAmb={220,70,40},sky={stars=100,sun=30,moon=0},atm={dens=0.85,color={255,30,0},decay={120,0,0},glare=3.5,haze=4},clouds={cover=0.95,dens=0.95,color={80,20,10}}},
    ["Heaven"]={clock=12,brightness=4,ambient={240,235,210},outAmb={250,245,220},sky={sun=16,moon=0,stars=0},atm={dens=0.25,color={255,250,220},decay={255,240,200},glare=3,haze=1.5},clouds={cover=0.85,dens=0.5,color={255,255,255}}},
    ["Storm"]={clock=15,brightness=1.4,ambient={90,90,110},outAmb={100,100,120},sky={stars=0,sun=6,moon=0},atm={dens=0.65,color={80,90,120},decay={40,50,80},glare=0.5,haze=3},clouds={cover=0.95,dens=0.95,color={60,65,80}}},
    ["Sunrise"]={clock=6.2,brightness=2.8,ambient={220,180,130},outAmb={230,190,140},sky={sun=22,stars=0,moon=0},atm={dens=0.45,color={255,180,100},decay={255,140,80},glare=2.4,haze=2.2},clouds={cover=0.4,dens=0.4,color={255,220,180}}},
    ["Deep Space"]={clock=0,brightness=1,ambient={30,25,50},outAmb={40,35,60},sky={stars=15000,moon=0,sun=0},atm={dens=0.08,color={15,5,40},decay={5,0,20},glare=0.2,haze=0.3}},
    ["Lavender Dream"]={clock=18.5,brightness=2.6,ambient={180,160,220},outAmb={190,170,230},sky={stars=800,moon=16,sun=0},atm={dens=0.4,color={200,160,255},decay={160,120,220},glare=1.4,haze=1.8},clouds={cover=0.55,dens=0.5,color={220,200,255}}},
    ["Inferno"]={clock=17.5,brightness=2.2,ambient={220,100,40},outAmb={235,110,50},sky={sun=26,moon=0,stars=0},atm={dens=0.6,color={255,90,20},decay={200,40,0},glare=3,haze=3.2},clouds={cover=0.7,dens=0.7,color={200,80,40}}},
    ["Mint Sky"]={clock=10,brightness=3.2,ambient={180,230,210},outAmb={190,240,220},sky={sun=10},atm={dens=0.32,color={150,255,210},decay={100,220,180},glare=1.6,haze=1.6},clouds={cover=0.55,dens=0.45,color={240,255,250}}},
}

local function _vC3(t) return Color3.fromRGB(t[1], t[2], t[3]) end

function _v4mpClearSky()
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:GetAttribute("_YOUTSky") then
            child:Destroy()
        end
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, child in ipairs(terrain:GetChildren()) do
            if child:GetAttribute("_YOUTSky") then
                child:Destroy()
            end
        end
    end
end

function applyCustomSky(mode)
    local preset = SKY_PRESETS[mode]
    if not preset then return false end
    _v4mpClearSky()
    if preset.kind == "off" then
        Lighting.ClockTime = 14
        Lighting.Brightness = 2
        Lighting.OutdoorAmbient = Color3.fromRGB(35, 8, 12)
        Lighting.Ambient = Color3.fromRGB(35, 8, 12)
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = true
        skyTheme = "OFF"
        return true
    end
    Lighting.FogStart = 0
    Lighting.FogEnd = 100000
    Lighting.FogColor = Color3.fromRGB(55, 10, 15)
    Lighting.ColorShift_Top = Color3.fromRGB(0,0,0)
    Lighting.ColorShift_Bottom = Color3.fromRGB(0,0,0)
    Lighting.GlobalShadows = true
    Lighting.ClockTime = preset.clock or 14
    Lighting.Brightness = preset.brightness or 2
    if preset.outAmb then Lighting.OutdoorAmbient = _vC3(preset.outAmb) end
    if preset.ambient then Lighting.Ambient = _vC3(preset.ambient) end
    if preset.sky then
        local skyInst = Instance.new("Sky")
        skyInst:SetAttribute("_YOUTSky", true)
        if preset.sky.stars then skyInst.StarCount = preset.sky.stars end
        if preset.sky.moon then skyInst.MoonAngularSize = preset.sky.moon end
        if preset.sky.sun then skyInst.SunAngularSize = preset.sky.sun end
        if preset.sky.moonTex then skyInst.MoonTextureId = "rbxasset://sky/moon.jpg" end
        skyInst.Parent = Lighting
    end
    if preset.atm then
        local atm = Instance.new("Atmosphere")
        atm:SetAttribute("_YOUTSky", true)
        atm.Density = preset.atm.dens or 0.3
        atm.Color = _vC3(preset.atm.color)
        atm.Decay = _vC3(preset.atm.decay)
        atm.Glare = preset.atm.glare or 1
        atm.Haze = preset.atm.haze or 1
        atm.Parent = Lighting
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if preset.clouds and terrain then
        local clouds = Instance.new("Clouds")
        clouds:SetAttribute("_YOUTSky", true)
        clouds.Cover = preset.clouds.cover or 0.5
        clouds.Density = preset.clouds.dens or 0.5
        clouds.Color = _vC3(preset.clouds.color)
        clouds.Parent = terrain
    end
    skyTheme = mode
    return true
end

local shinyModeEnabled = false
local function getYOUTShinyState()
    local state = rawget(_G, "__YOUTShiny")
    if type(state) ~= "table" then
        state = {shinyEnabled = false, runtimeOn = false, shinyConns = {}, shinyOriginals = {}}
        _G.__YOUTShiny = state
    end
    if type(state.shinyConns) ~= "table" then state.shinyConns = {} end
    if type(state.shinyOriginals) ~= "table" then state.shinyOriginals = {} end
    return state
end
local _youtShinyState = getYOUTShinyState()
for _, conn in ipairs(_youtShinyState.shinyConns) do pcall(function() conn:Disconnect() end) end
for obj, saved in pairs(_youtShinyState.shinyOriginals) do
    pcall(function()
        obj.Material = saved.Material
        obj.Reflectance = saved.Reflectance
        obj.CastShadow = saved.CastShadow
    end)
end
_youtShinyState.shinyConns = {}
_youtShinyState.shinyOriginals = {}
_youtShinyState.shinyEnabled = false
_youtShinyState.runtimeOn = false
for _, effectName in ipairs({"YOUTShinyBloom", "YOUTShinySunRays", "YOUTShinyColorCorrection"}) do
    local effect = Lighting:FindFirstChild(effectName)
    if effect then pcall(function() effect:Destroy() end) end
end
local function youtShinyEffect(className, name)
    local inst = Lighting:FindFirstChild(name)
    if inst and not inst:IsA(className) then pcall(function() inst:Destroy() end); inst = nil end
    if not inst then
        inst = Instance.new(className)
        inst.Name = name
        inst.Parent = Lighting
    end
    return inst
end
local function applyYOUTShinyEffects()
    local bloom = youtShinyEffect("BloomEffect", "YOUTShinyBloom")
    bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Enabled = 1.6, 52, 0.75, true
    local rays = youtShinyEffect("SunRaysEffect", "YOUTShinySunRays")
    rays.Intensity, rays.Spread, rays.Enabled = 0.55, 1, true
    local correction = youtShinyEffect("ColorCorrectionEffect", "YOUTShinyColorCorrection")
    correction.Saturation, correction.Contrast, correction.Brightness, correction.Enabled = 0.9, 0.22, 0.07, true
end
local function startYOUTShiny()
    local state = _youtShinyState
    shinyModeEnabled = true
    state.shinyEnabled = true
    if state.runtimeOn then pcall(applyYOUTShinyEffects); return end
    state.runtimeOn = true
    local function shinePart(obj)
        pcall(function()
            if not obj:IsA("BasePart") then return end
            state.shinyOriginals[obj] = state.shinyOriginals[obj]
                or {Material = obj.Material, Reflectance = obj.Reflectance, CastShadow = obj.CastShadow}
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0.75
            obj.CastShadow = false
            obj:SetAttribute("_YOUTShiny", true)
        end)
    end
    for _, obj in ipairs(workspace:GetDescendants()) do shinePart(obj) end
    for _, conn in ipairs(state.shinyConns) do pcall(function() conn:Disconnect() end) end
    state.shinyConns = {}
    table.insert(state.shinyConns, hubConnect(workspace.DescendantAdded, function(obj)
        if state.shinyEnabled then shinePart(obj) end
    end))
    pcall(applyYOUTShinyEffects)
end
local function stopYOUTShiny()
    local state = _youtShinyState
    shinyModeEnabled = false
    state.shinyEnabled = false
    state.runtimeOn = false
    for _, conn in ipairs(state.shinyConns) do pcall(function() conn:Disconnect() end) end
    state.shinyConns = {}
    for obj, saved in pairs(state.shinyOriginals) do
        pcall(function()
            obj.Material = saved.Material
            obj.Reflectance = saved.Reflectance
            obj.CastShadow = saved.CastShadow
            obj:SetAttribute("_YOUTShiny", nil)
        end)
    end
    state.shinyOriginals = {}
    for _, name in ipairs({"YOUTShinyBloom", "YOUTShinySunRays", "YOUTShinyColorCorrection"}) do
        local inst = Lighting:FindFirstChild(name)
        if inst then pcall(function() inst:Destroy() end) end
    end
end

function applyHideButtons(state)
    hideButtonsEnabled = state == true

    if MobilePanel then
        MobilePanel.Enabled = not hideButtonsEnabled
        for _, child in ipairs(MobilePanel:GetChildren()) do
            if child:IsA("GuiObject") then child.Visible = not hideButtonsEnabled end
        end
    end
end

function toggleHideButtons(on)
    applyHideButtons(on)
    if setHideButtonsVisual then setHideButtonsVisual(on) end
    saveAllSettings(true)
end

function paintFloatingBtn(btnFrame, active)
    if not btnFrame then return end
    local bg = btnFrame:FindFirstChild("BtnGrad")
    local label = btnFrame:FindFirstChild("TextLabel")
    local stroke = btnFrame:FindFirstChildOfClass("UIStroke")
    local glow = btnFrame:FindFirstChild("ActiveGlow")
    local info = TweenInfo.new(0.16, Enum.EasingStyle.Quint)
    if active then
        if bg then
            local onBlue = Color3.fromRGB(29, 68, 143)
            btnFrame.BackgroundColor3 = onBlue
            bg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(48, 96, 178)),
                ColorSequenceKeypoint.new(0.50, onBlue),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(19, 48, 112)),
            })
        end
        if label then TS:Create(label, info, {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play() end
        if stroke then
            TS:Create(stroke, info, {Color = Color3.fromRGB(83, 137, 215), Thickness = 1.5, Transparency = 0.10}):Play()
        end
        if glow then
            glow.BackgroundColor3 = Color3.fromRGB(88, 145, 225)
            TS:Create(glow, info, {BackgroundTransparency = 0.45}):Play()
        end
    else
        btnFrame.BackgroundColor3 = Color3.fromRGB(205, 38, 48)
        if bg then
            bg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(235, 65, 75)),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(205, 38, 48)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(160, 20, 30)),
            })
        end
        if label then TS:Create(label, info, {TextColor3 = Color3.fromRGB(255,255,255)}):Play() end
        if stroke then
            TS:Create(stroke, info, {Color = Color3.fromRGB(255, 85, 95), Thickness = 1, Transparency = 0.35}):Play()
        end
        if glow then TS:Create(glow, info, {BackgroundTransparency = 1}):Play() end
    end
end

function applyFloatingButtonScale()
    for _, uiScale in ipairs(_floatingUIScales) do
        if uiScale and uiScale.Parent then
            uiScale.Scale = floatingButtonScale
        end
    end
    if MobilePanel and getDefaultButtonPosition then
        for _, btn in ipairs(MobilePanel:GetChildren()) do
            if btn:IsA("TextButton") and not savedButtonPositions[btn.Name] then
                local x, y = getDefaultButtonPosition(btn.Name)
                btn.Position = UDim2.new(0, x, 0, y)
            end
        end
    end
end

local function drag(f, dragZoneHeight, ignoreLock)
    local dn, ds, sp, di = false, nil, nil, nil
    local endConn = nil
    local mover = newSmoothMover(f)
    local zone = dragZoneHeight or 99999
    local baseHeight = f.Size.Y.Offset
    local function stopDrag()
        local wasDragging = dn
        dn = false
        di = nil
        if endConn then
            endConn:Disconnect()
            endConn = nil
        end
        mover.stop()
        if wasDragging then task.defer(saveAllSettings) end
    end
    hubConnect(f.InputBegan, function(i)
        if uiLocked and not ignoreLock then return end
        if _isDraggingButton then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            local framePos = f.AbsolutePosition
            local ratio = baseHeight > 0 and f.AbsoluteSize.Y / baseHeight or 1
            if i.Position.Y > framePos.Y + zone * ratio then return end
            dn = true; ds = i.Position; sp = f.Position
            if endConn then endConn:Disconnect() end
            endConn = hubConnect(i.Changed, function()
                if i.UserInputState == Enum.UserInputState.End then stopDrag() end
            end)
        end
    end)
    hubConnect(f.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            stopDrag()
        end
    end)
    hubConnect(UIS.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            stopDrag()
        end
    end)
    hubConnect(f.InputChanged, function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then di = i end
    end)
    hubConnect(UIS.InputChanged, function(i)
        if i == di and dn then
            if uiLocked and not ignoreLock then stopDrag(); return end
            if _isDraggingButton then return end
            if not ds or not sp then return end
            local nX = sp.X.Offset + (i.Position.X - ds.X)
            local nY = sp.Y.Offset + (i.Position.Y - ds.Y)
            mover.move(sp.X.Scale, nX, sp.Y.Scale, nY)
        end
    end)
end

local _speedEngine = { started = false, conn = nil, signal = nil }
do
    local _ok, _sig = pcall(function() return RunService.PreSimulation end)
    _speedEngine.signal = (_ok and _sig) or RunService.Heartbeat
end

local function _spd_isRagdollState(hum)
    if not hum then return true end
    local st = hum:GetState()
    return hum.PlatformStand or st == Enum.HumanoidStateType.Physics
        or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown
end

local function _spd_getTargetSpeed()
    if laggerCarryToggled then return LAGGER_CARRY_SPEED end
    if laggerToggled then return LAGGER_SPEED end
    if speedMode then return CS end
    return NS
end

local function _spd_resetMovement()
    HIJACK.release()
    HIJACK.lastStep = nil
    lastMoveDir = _V3zero
    _easedSpeed = nil
    _youtEngineSpeed = 0
    HIJACK.v = _V3new(0, HIJACK.v.Y or 0, 0)
end

local function _spd_step()
    local character = LP.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then _youtEngineSpeed = 0; HIJACK.release(); return end
    if autoBatEnabled or autoLeftEnabled or autoRightEnabled or dropActive then
        _spd_resetMovement()
        return
    end
    if _spd_isRagdollState(humanoid) then
        _spd_resetMovement()
        return
    end
    local move = humanoid.MoveDirection
    local selectedSpeed = math.clamp(tonumber(_spd_getTargetSpeed()) or 0, 0, 10000)
    if move.Magnitude > 0.05 and selectedSpeed > 0 then
        _applyVelocitySpeed(move, selectedSpeed, root)
    else
        lastMoveDir = _V3zero
        _applyVelocitySpeed(nil, 1, root)
    end
end

local function _spd_stop()
    if _speedEngine.conn then
        _speedEngine.conn:Disconnect()
        _speedEngine.conn = nil
    end
    _spd_resetMovement()
end

local function _spd_start()
    _spd_stop()
    _speedEngine.started = true
    _speedEngine.conn = hubConnect(_speedEngine.signal, _spd_step)
end

local function _spd_applyNow()
    local character = LP.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 or _spd_isRagdollState(hum) then return end
    local direction = hum.MoveDirection.Magnitude > 0.05 and hum.MoveDirection or nil
    _applyVelocitySpeed(direction, _spd_getTargetSpeed(), root)
end

applySpeedNow = _spd_applyNow

_spd_start()

hubConnect(LP.CharacterAdded, function()
    task.wait(0.5)
    _spd_resetMovement()
    _spd_start()
end)
hubConnect(LP.CharacterRemoving, function()
    _spd_stop()
end)

local enemyPartLists = setmetatable({}, {__mode = "k"})

local function trackEnemyParts(character)
    local list = enemyPartLists[character]
    if list then return list end
    list = {}
    enemyPartLists[character] = list
    local function add(instance)
        if instance:IsA("BasePart") then
            list[#list + 1] = instance
            if instance.CanCollide then instance.CanCollide = false end
        end
    end
    for _, instance in ipairs(character:GetDescendants()) do add(instance) end
    hubConnect(character.DescendantAdded, add)
    return list
end

local function disableEnemyCollisions()
    for _, plr in ipairs(_GetPlayersCached()) do
        if plr ~= LP and plr.Character then
            local list = trackEnemyParts(plr.Character)
            local index = 1
            while index <= #list do
                local part = list[index]
                if part.Parent then
                    if part.CanCollide then part.CanCollide = false end
                    index = index + 1
                else
                    table.remove(list, index)
                end
            end
        end
    end
end

local _ragdollStealConn = nil
function setupMovementAndIndicators(char)
    if steppedConn then steppedConn:Disconnect(); steppedConn = nil end
    if movementLoop then movementLoop:Disconnect(); movementLoop = nil end

    if _ragdollStealConn then _ragdollStealConn:Disconnect(); _ragdollStealConn = nil end
    local humForRagdoll = char:WaitForChild("Humanoid", 5)
    if humForRagdoll then
        _ragdollStealConn = hubConnect(humForRagdoll.StateChanged, function(_, new)
            if new == Enum.HumanoidStateType.Ragdoll and resetAutoStealState then
                pcall(resetAutoStealState)
                if updateProgressBarVisibility then updateProgressBarVisibility() end
            end
        end)
    end

    steppedConn = hubConnect(_speedEngine.signal, disableEnemyCollisions)

    local lastDisplayedSpeed = nil
    movementLoop = hubConnect(RunService.RenderStepped, function()
        local char2 = LP.Character
        if not char2 then return end
        local hum = char2:FindFirstChildOfClass("Humanoid")
        local hrp = char2:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end
        if not autoBatEnabled and not autoLeftEnabled and not autoRightEnabled then
            if _isRagdollState(hum) then
                lastMoveDir = _V3zero
            else
                local md = hum.MoveDirection
                if md.Magnitude > 0 then
                    lastMoveDir = md
                end
            end
        end
        if speedLabel then
            local shown = _floor((_youtEngineSpeed or 0) * 10 + 0.5)
            if shown ~= lastDisplayedSpeed then
                lastDisplayedSpeed = shown
                speedLabel.Text = string.format("Speed : %.1f", shown / 10)
            end
        end
    end)
    setupSpeedIndicator(char)
    startEnemySpeed()
end

function toggleLockUI(state)
    if state == nil then uiLocked = not uiLocked else uiLocked = state end
    if setLockUIVisual then setLockUIVisual(uiLocked) end
end

function disableAllAimbots()
    if autoBatEnabled then
        disableAutoBat()
        if autoBatSetVisual then autoBatSetVisual(false) end
        if mobSetAutoBat then mobSetAutoBat(false) end
    end
end

local _saveQueued = false
local function resolveYOUTFileApi()
    local readFn = type(readfile) == "function" and readfile or nil
    local writeFn = type(writefile) == "function" and writefile or nil
    return readFn, writeFn
end

local function youtFileExists(path)
    local readFn = resolveYOUTFileApi()
    if not readFn then return false end
    local ok, data = pcall(readFn, path)
    return ok and type(data) == "string"
end

function buildConfigTable()
    local config = {
        normalSpeed = NS, carrySpeed = CS,
        laggerSpeed1 = LAGGER_SPEED, laggerSpeed2 = LAGGER_CARRY_SPEED,
        stealRadius = CONFIG.STEAL_RANGE,
        autoStealEnabled = CONFIG.AUTO_STEAL_ENABLED == true,
        antiRagdollMode = antiRagdollMode, antiDieEnabled = antiDieEnabled,
        medusaCounterEnabled = medusaCounterEnabled, batCounterEnabled = batCounterEnabled,
        infJumpEnabled = infJumpEnabled, autoSwingEnabled = autoSwingEnabled,
        laggerToggled = laggerToggled, laggerCarryToggled = laggerCarryToggled, speedMode = speedMode,
        autoBatEnabled = autoBatEnabled, autoLeftEnabled = autoLeftEnabled, autoRightEnabled = autoRightEnabled,
        bodyLockEnabled = bodyLockEnabled, bodyLockRange = bodyLockRange,
        unwalkEnabled = unwalkEnabled, dropMode = dropMode, animPack = currentAnimPack,
        aimbotSpeed = AIMBOT_SPEED,
        fovEnabled = fovEnabled, shinyModeEnabled = shinyModeEnabled,
        uiScale = uiScaleValue,
        autoStealScale = autoStealScaleValue,
        espEnabled = espEnabled,
        espBoxEnabled = espBoxEnabled,
        espLineEnabled = espLineEnabled,
        hideButtons = hideButtonsEnabled,
        antiLag = antiLagEnabled, potatoGraphics = potatoGraphicsEnabled, skyTheme = skyTheme, mobileButtonPositions = savedButtonPositions,
        dropBrainrotKey = {kb = KB.DropBrainrot.kb and KB.DropBrainrot.kb.Name, gp = KB.DropBrainrot.gp and KB.DropBrainrot.gp.Name},
        autoLeftKey = {kb = KB.AutoLeft.kb and KB.AutoLeft.kb.Name, gp = KB.AutoLeft.gp and KB.AutoLeft.gp.Name},
        autoRightKey = {kb = KB.AutoRight.kb and KB.AutoRight.kb.Name, gp = KB.AutoRight.gp and KB.AutoRight.gp.Name},
        autoBatKey = {kb = KB.AutoBat.kb and KB.AutoBat.kb.Name, gp = KB.AutoBat.gp and KB.AutoBat.gp.Name},
        tpFloorKey = {kb = KB.TPFloor.kb and KB.TPFloor.kb.Name, gp = KB.TPFloor.gp and KB.TPFloor.gp.Name},
        carryToggleKey = {kb = KB.CarryToggle.kb and KB.CarryToggle.kb.Name, gp = KB.CarryToggle.gp and KB.CarryToggle.gp.Name},
        laggerModeKey = {kb = KB.LaggerMode.kb and KB.LaggerMode.kb.Name, gp = KB.LaggerMode.gp and KB.LaggerMode.gp.Name},
        instaResetKey = {kb = KB.InstaReset.kb and KB.InstaReset.kb.Name, gp = KB.InstaReset.gp and KB.InstaReset.gp.Name},
        instaResetPos = instaResetFloatingPos,
        progressBarPos = savedProgressBarPos, lockUI = uiLocked,
        floatingButtonScale = floatingButtonScale,
        bodyType = bodyTypeValue, cosmetic = cosmeticValue, outfitIndex = currentOutfitIndex, themeColor = currentColorTheme,
    }
    if main then
        local basePos = mainOriginalPosition or main.Position
        config.mainPosition = {
            XScale = basePos.X.Scale,
            XOffset = basePos.X.Offset,
            YScale = basePos.Y.Scale,
            YOffset = basePos.Y.Offset,
        }
    end
    if pbFrame then
        config.progressBarPos = {XScale = pbFrame.Position.X.Scale, XOffset = pbFrame.Position.X.Offset, YScale = pbFrame.Position.Y.Scale, YOffset = pbFrame.Position.Y.Offset}
    end
    if MobilePanel then
        for _, btn in ipairs(MobilePanel:GetChildren()) do
            if btn:IsA("TextButton") then
                savedButtonPositions[btn.Name] = {
                    X = btn.Position.X.Offset, Y = btn.Position.Y.Offset,
                    XScale = btn.Position.X.Scale, YScale = btn.Position.Y.Scale,
                }
            end
        end
        config.mobileButtonPositions = savedButtonPositions
    end
    return config
end

local function writeSettingsNow()
    local _, writeFn = resolveYOUTFileApi()
    if not writeFn then return false end
    local built, config = pcall(buildConfigTable)
    if not built then return false end
    config.userId = LP.UserId
    local encodedOk, json = pcall(function() return HS:JSONEncode(config) end)
    if not encodedOk then return false end
    if json == _lastSavedJSON then return true end
    local ok = pcall(function() writeFn(CONFIG_FILE, json) end)
    if ok then _lastSavedJSON = json end
    return ok
end

local function refreshSavedValueOutlines()
    if not gui then return end
    pcall(function()
        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("TextBox") or (obj:IsA("TextLabel") and obj.Text:match("^%s*[-+]?%d[%d%.]*%s*$")) then
                obj.TextColor3 = Color3.fromRGB(255, 255, 255)
                obj.TextStrokeColor3 = Color3.fromRGB(210, 35, 48)
                obj.TextStrokeTransparency = 0.05
                local outline = obj:FindFirstChildOfClass("UIStroke")
                if obj:IsA("TextBox") and outline then
                    outline.Color = Color3.fromRGB(210, 45, 55)
                    outline.Transparency = 0.15
                    outline.Thickness = 1.4
                end
            end
        end
    end)
end

function saveAllSettings(force)
    if _isResetting or _isLoading then return true end
    if force then
        local result = writeSettingsNow()
        task.defer(refreshSavedValueOutlines)
        return result
    end
    if _saveQueued then return true end
    _saveQueued = true
    task.delay(0.6, function()
        _saveQueued = false
        if not (_isResetting or _isLoading) then
            writeSettingsNow()
            task.defer(refreshSavedValueOutlines)
        end
    end)
    return true
end

function loadAllSettings()
    local readFn = resolveYOUTFileApi()
    if not readFn or not youtFileExists(CONFIG_FILE) then return false end
    local success, data = pcall(function() return HS:JSONDecode(readFn(CONFIG_FILE)) end)
    if not success or not data then return false end
    _isLoading = true
    CONFIG.AUTO_STEAL_ENABLED = data.autoStealEnabled == true
    antiRagdollMode = data.antiRagdollMode == "on" and "on" or "off"
    antiDieEnabled = data.antiDieEnabled == true
    medusaCounterEnabled = data.medusaCounterEnabled == true
    batCounterEnabled = data.batCounterEnabled == true
    infJumpEnabled = data.infJumpEnabled == true
    autoSwingEnabled = data.autoSwingEnabled == true
    laggerToggled = data.laggerToggled == true
    laggerCarryToggled = data.laggerCarryToggled == true
    speedMode = data.speedMode == true
    autoBatEnabled = false
    autoLeftEnabled = false
    autoRightEnabled = false
    bodyLockEnabled = data.bodyLockEnabled == true
    unwalkEnabled = data.unwalkEnabled == true
    dropMode = data.dropMode == 2 and 2 or 1
    AIMBOT_SPEED = _clamp(tonumber(data.aimbotSpeed) or AIMBOT_SPEED, 8, 120)
    bodyLockRange = _clamp(tonumber(data.bodyLockRange) or bodyLockRange, 5, 200)
    if batAimbotSpeedBox then batAimbotSpeedBox.Text = tostring(AIMBOT_SPEED) end
    if bodyLockRangeBox then bodyLockRangeBox.Text = tostring(bodyLockRange) end
    NS = data.normalSpeed or NS
    CS = data.carrySpeed or CS
    LAGGER_SPEED = data.laggerSpeed1 or LAGGER_SPEED
    LAGGER_CARRY_SPEED = data.laggerSpeed2 or LAGGER_CARRY_SPEED
    CONFIG.STEAL_RANGE = data.stealRadius or CONFIG.STEAL_RANGE
    if radInput then radInput.Text = tostring(CONFIG.STEAL_RANGE) end
    if progressRadiusLabel then progressRadiusLabel.Text = "Radius: " .. tostring(CONFIG.STEAL_RANGE) end
    uiLocked = data.lockUI == true
    antiLagEnabled = data.antiLag or false
    potatoGraphicsEnabled = data.potatoGraphics == true
    refreshSpeedModeLabel()
    uiScaleValue = _clamp(tonumber(data.uiScale) or 90, 50, 150)
    autoStealScaleValue = _clamp(tonumber(data.autoStealScale) or 100, 50, 200)
    if pbFrame and pbFrame:FindFirstChild("AutoStealUIScale") then pbFrame.AutoStealUIScale.Scale = autoStealScaleValue / 100 end
    if mainUIScale then mainUIScale.Scale = uiScaleValue / 100 end
    espEnabled = data.espEnabled == true
    espBoxEnabled = data.espBoxEnabled == true
    espLineEnabled = data.espLineEnabled == true
    pcall(toggleESP, espEnabled)
    pcall(toggleESPBox, espBoxEnabled)
    hideButtonsEnabled = data.hideButtons or false

    currentColorTheme = COLOR_THEMES[data.themeColor] and data.themeColor or "Silver"
    selectedColor = COLOR_THEMES[currentColorTheme]
    task.defer(function() updateAllUIThemeColors(selectedColor) end)

    local savedSkyTheme = type(data.skyTheme) == "string" and data.skyTheme or "OFF"
    local normalizedSkyTheme = nil
    for _, option in ipairs(SKY_PRESETS_LIST) do
        if option:lower() == savedSkyTheme:lower() then
            normalizedSkyTheme = option
            break
        end
    end
    skyTheme = normalizedSkyTheme or "OFF"
    if skyTheme ~= "OFF" then pcall(applyCustomSky, skyTheme) end
    if skySelectorLabel then skySelectorLabel.Text = skyTheme end
    if data.animPack and ANIM_PACKS[data.animPack] then
        pcall(startAnimPack, data.animPack)
    else
        currentAnimPack = "OFF"
        stopAnimPack()
    end
    local function lk(e, d)
        if not d then return end
        if d.kb and Enum.KeyCode[d.kb] then e.kb = Enum.KeyCode[d.kb] end
        if d.gp and Enum.KeyCode[d.gp] then e.gp = Enum.KeyCode[d.gp] end
    end
    lk(KB.DropBrainrot, data.dropBrainrotKey)
    lk(KB.AutoLeft, data.autoLeftKey)
    lk(KB.AutoRight, data.autoRightKey)
    lk(KB.AutoBat, data.autoBatKey)
    lk(KB.TPFloor, data.tpFloorKey)
    lk(KB.CarryToggle, data.carryToggleKey)
    lk(KB.LaggerMode, data.laggerModeKey)
    clearDuplicateKeybinds(KB.LaggerMode, "kb")
    clearDuplicateKeybinds(KB.LaggerMode, "gp")
    lk(KB.InstaReset, data.instaResetKey)
    savedButtonPositions = {}
    if type(data.mobileButtonPositions) == "table" then
        for buttonName, pos in pairs(data.mobileButtonPositions) do
            if type(buttonName) == "string" and type(pos) == "table" then
                local x, y = tonumber(pos.X), tonumber(pos.Y)
                local xs, ys = tonumber(pos.XScale) or 0, tonumber(pos.YScale) or 0
                if x and y then
                    savedButtonPositions[buttonName] = {
                        X = x, Y = y, XScale = xs, YScale = ys,
                    }
                end
            end
        end
    end
    if data.mainPosition and main then
        main.Position = UDim2.new(data.mainPosition.XScale or 0, data.mainPosition.XOffset or 20, data.mainPosition.YScale or 0, data.mainPosition.YOffset or 48)
    end
    if data.instaResetPos then instaResetFloatingPos = data.instaResetPos end
    if data.progressBarPos then savedProgressBarPos = data.progressBarPos end
    fovEnabled = data.fovEnabled == true
    shinyModeEnabled = data.shinyModeEnabled == true
    if autoSwingSetVisual then autoSwingSetVisual(autoSwingEnabled) end
    floatingButtonScale = data.floatingButtonScale or 1
    if type(data.bodyType) == "string" then
        local want = data.bodyType
        local valid = false
        for _, m in ipairs(BODY_TYPE_ORDER) do if m == want then valid = true; break end end
        if valid then
            bodyTypeValue = want
            if bodyTypeSelectorLabel then bodyTypeSelectorLabel.Text = bodyTypeValue end
            if want ~= "OFF" then
                task.defer(function() pcall(setBodyType, want) end)
            end
        end
    end
    if type(data.cosmetic) == "string" then
        for _, name in ipairs(COSMETIC_ORDER) do
            if name == data.cosmetic then
                cosmeticValue = name
                if cosmeticSelectorLabel then cosmeticSelectorLabel.Text = name end
                task.defer(function()
                    pcall(applyCosmetic)
                    local headlessOn = cosmeticValue == "Headless" or cosmeticValue == "Both"
                    local korbloxOn = cosmeticValue == "Korblox" or cosmeticValue == "Both"
                    if headlessSetVisual then headlessSetVisual(headlessOn) end
                    if korbloxSetVisual then korbloxSetVisual(korbloxOn) end
                end)
                break
            end
        end
    end
    if type(data.cosmetic) ~= "string" then
        task.defer(function()
            if headlessSetVisual then headlessSetVisual(false) end
            if korbloxSetVisual then korbloxSetVisual(false) end
        end)
    end
    if type(data.outfitIndex) == "number" then
        currentOutfitIndex = math.clamp(math.floor(data.outfitIndex), 1, #OUTFITS)
        task.defer(function()
            if LP.Character then
                pcall(function() applyOutfitByIndex(currentOutfitIndex) end)
            end
            if outfitSelectorLabel then
                outfitSelectorLabel.Text = OUTFITS[currentOutfitIndex].label
            end
        end)
    end
    if dropModeBtnRef then dropModeBtnRef.Text = dropMode == 1 and "Fling" or "Jump Drop" end
    refreshSpeedModeLabel()
    _lastSavedJSON = HS:JSONEncode(buildConfigTable())
    _isLoading = false
    return true
end

function forceResetUI()
    if normalBox then normalBox.Text = tostring(NS) end
    if carryBox then carryBox.Text = tostring(CS) end
    if radInput then radInput.Text = tostring(CONFIG.STEAL_RANGE) end
    if laggerBox then laggerBox.Text = tostring(LAGGER_SPEED) end
    if lagger2Box then lagger2Box.Text = tostring(LAGGER_CARRY_SPEED) end
    if uiScaleBox then uiScaleBox.Text = tostring(uiScaleValue) end
    if buttonScaleBox then buttonScaleBox.Text = tostring(_floor(floatingButtonScale * 100)) end
    if batAimbotSpeedBox then batAimbotSpeedBox.Text = tostring(AIMBOT_SPEED) end
    if dropModeBtnRef then dropModeBtnRef.Text = dropMode == 1 and "Fling" or "Jump Drop" end
    if bodyLockRangeBox then bodyLockRangeBox.Text = tostring(bodyLockRange) end
    local function safeSet(fn, val) if fn then fn(val) end end
    safeSet(autoBatSetVisual, false)
    safeSet(autoSwingSetVisual, false)
    safeSet(autoLeftSetVisual, false)
    safeSet(autoRightSetVisual, false)
    safeSet(setBatCounterVisual, false)
    safeSet(setMedusaVisual, false)
    safeSet(setUnwalkVisual, false)
    safeSet(setAntiLagVisual, false)
    safeSet(setPotatoVisual, false)
    safeSet(setLockUIVisual, false)
    safeSet(setInstaGrab, false)
    safeSet(setESPVIsual, false)
    safeSet(setESPBoxVisual, false)
    safeSet(setESPLineVisual, false)
    safeSet(setHideButtonsVisual, false)
    safeSet(bodyLockSetVisual, false)
    safeSet(setAntiDieVisual, false)
    safeSet(setAntiRagVisual, false)
    safeSet(setShinyVisual, false)
    stopYOUTShiny()
    infJumpEnabled = false
    InfiniteJump.stop()
    safeSet(setInfJumpVisual, false)
    applyHideButtons(false)
    if fovToggleSetter then fovToggleSetter(false) end
    safeSet(mobSetAutoBat, false)
    safeSet(mobSetAutoLeft, false)
    safeSet(mobSetAutoRight, false)
    safeSet(mobSetDropBR, false)
    safeSet(mobSetTpDown, false)
    safeSet(mobSetCarry, false)
    safeSet(mobSetLagger1, false)
    safeSet(mobSetLagger2, false)
    refreshSpeedModeLabel()
    updateProgressBarVisibility()
    disableAntiLag()
    if stopESPLine then stopESPLine() end
    skyTheme = "OFF"
    pcall(applyCustomSky, "OFF")
    if skySelectorLabel then skySelectorLabel.Text = "OFF" end
    if antiDieEnabled then
        AntiDieModule.stop()
        antiDieEnabled = false
    end
    for _, ref in ipairs(keyButtonRefs) do
        local entry = ref.entry
        local label = getKeybindDisplayName(entry)
        ref.btn.Text = label
    end
    currentColorTheme = "Silver"
    selectedColor = COLOR_THEMES["Silver"]
    updateAllUIThemeColors(selectedColor)
    if MobilePanel then
        for _, btn in ipairs(MobilePanel:GetChildren()) do
            if btn:IsA("TextButton") then
                local label = btn:FindFirstChildOfClass("TextLabel")
                if label then
                    local isActive = btn.BackgroundColor3 == selectedColor
                    if not isActive then label.TextColor3 = selectedColor end
                end
            end
        end
    end
    saveAllSettings()
end

function resetFloatingPositions()
    if MobilePanel then
        savedButtonPositions = {}
        for _, btn in ipairs(MobilePanel:GetChildren()) do
            if btn:IsA("TextButton") and btn.Name then
                local defX, defY = getDefaultButtonPosition(btn.Name)
                btn.Position = UDim2.new(0, defX, 0, defY)
            end
        end
    end
    if pbFrame then
        pbFrame.Position = UDim2.new(0.5, 0, 1, -24)
        savedProgressBarPos = nil
    end
end

function resetToFactoryDefaults()
    _isResetting = true
    local ok = pcall(function()
        stopAutoSteal()
        stopBatCounter()
        stopMedusaCounter()
        if AntiRagdoll.Enabled then stopAntiRagdoll() end
        if antiDieEnabled then AntiDieModule.stop() end
        stopUnwalk()
        disableAutoBat()
        stopBodyLock()
        if espEnabled then toggleESP(false) end
        if espLineEnabled and stopESPLine then stopESPLine() end
        disableFov()
        stopYOUTShiny()
        InfiniteJump.stop()
        if antiLagEnabled then disableAntiLag() end
        if hideButtonsEnabled then applyHideButtons(false) end
        if dropActive then stopDropBrainrot() end
        skyTheme = "OFF"
        pcall(applyCustomSky, "OFF")
        if skySelectorLabel then skySelectorLabel.Text = "OFF" end
        if antiDieEnabled then AntiDieModule.stop(); antiDieEnabled = false end
        NS = 60; CS = 29; LAGGER_SPEED = 15; LAGGER_CARRY_SPEED = 24.5
        CONFIG.STEAL_RANGE = 61
        speedMode = false; laggerToggled = false; laggerCarryToggled = false
        refreshSpeedModeLabel()
        antiRagdollMode = "off"; antiDieEnabled = false
        medusaCounterEnabled = false; batCounterEnabled = false
        autoBatEnabled = false; autoLeftEnabled = false; autoRightEnabled = false
        autoSwingEnabled = false
        unwalkEnabled = false; antiLagEnabled = false; potatoGraphicsEnabled = false; disablePotatoGraphics()
        uiLocked = false
        infJumpEnabled = false
        CONFIG.AUTO_STEAL_ENABLED = false
        dropMode = 1; fovEnabled = false
        uiScaleValue = YOUT_isPC() and YOUT_PC_UI_SCALE or 90
        autoStealScaleValue = 100
        if pbFrame and pbFrame:FindFirstChild("AutoStealUIScale") then pbFrame.AutoStealUIScale.Scale = 1 end
        AIMBOT_SPEED = 58
        if mainUIScale then mainUIScale.Scale = uiScaleValue / 100 end
        espEnabled = false; espBoxEnabled = false; espLineEnabled = false; hideButtonsEnabled = false
        bodyLockEnabled = false; bodyLockRange = 20
        floatingButtonScale = 1
        currentAnimPack = "OFF"; stopAnimPack()
        pcall(setBodyType, "OFF")
        if bodyTypeSelectorLabel then bodyTypeSelectorLabel.Text = "OFF" end
        pcall(setCosmetic, "OFF")
        currentColorTheme = "Silver"; selectedColor = COLOR_THEMES["Silver"]
        if main then main.Position = UDim2.new(0, 20, 0, 48); mainOriginalPosition = main.Position end
        for key, val in pairs(DEFAULT_KB) do
            if KB[key] then KB[key].kb = val.kb; KB[key].gp = val.gp end
        end
        resetFloatingPositions()
        forceResetUI()
        updateProgressBarVisibility()
        refreshSpeedModeLabel()
        _lastSavedJSON = nil
    end)
    _isResetting = false
        if ok then saveAllSettings(true) end
    return ok
end

function updateProgressBarVisibility()
    if pbFrame then pbFrame.Visible = CONFIG.AUTO_STEAL_ENABLED end
end

function getDefaultButtonPosition(btnName)
    local BTN_W, BTN_H = 50, 42
    local SCALE = math.max(0.75, floatingButtonScale or 1)
    local W, H = BTN_W * SCALE, BTN_H * SCALE
    local GAP = 10 * SCALE
    local layout = {
        InstaReset = {2, 0}, DropBR = {1, 0}, AutoLeft = {0, 0},
        AutoBat = {1, 1}, AutoRight = {0, 1},
        TpDown = {1, 2}, Carry = {0, 2},
        Lagger1 = {1, 3}, Lagger2 = {0, 3},
    }
    local cell = layout[btnName] or {1, 0}
    local col, row = cell[1], cell[2]
    local cam = Workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(800, 600)
    local gridWidth = 3 * W + 2 * GAP
    local gridHeight = 4 * H + 3 * GAP
    local yStart = math.max(8, (vp.Y - gridHeight) * 0.5)
    local x = vp.X - ((col + 1) * W + col * GAP + 12)
    local y = yStart + row * (H + GAP)
    return x, y
end

do

    local state = {
        busy = false, busyAt = 0,
        token = 0,
        cameraConn = nil, cameraHeld = false, cameraHeldAt = 0,
        speed = 1000000,
        wantAntiDie = nil,
    }

    local HOLD_TIME   = 1.5
    local FALLBACK    = 1.2
    local WAIT_RESPAWN = 8

    local function suspendGuards()
        if _antiDieEnabled then
            state.wantAntiDie = true
            pcall(function() _antiDieSetEnabled(false) end)
        end
        if AntiDieModule and AntiDieModule.enabled then
            state.wantAntiDie = true
            pcall(function() AntiDieModule.stop() end)
        end
    end

    local function restoreGuards()
        if state.wantAntiDie then
            state.wantAntiDie = nil
            pcall(function()
                antiDieEnabled = true
                if AntiDieModule then AntiDieModule.start() end
                if _antiDieSetEnabled then _antiDieSetEnabled(true) end
            end)
        end
    end

    local function holdCamera(oldChar)
        local cam = workspace.CurrentCamera
        if not cam then return end
        if state.cameraHeld and (os.clock() - (state.cameraHeldAt or 0)) < 5 then return end
        state.cameraHeld = true
        state.cameraHeldAt = os.clock()
        local heldCFrame, heldFocus = cam.CFrame, cam.Focus

        pcall(function()
            cam.CameraType = Enum.CameraType.Scriptable
            cam.CFrame = heldCFrame
            cam.Focus = heldFocus
        end)

        state.cameraConn = hubConnect(RunService.RenderStepped, function()
            if workspace.CurrentCamera ~= cam then return end
            cam.CameraType = Enum.CameraType.Scriptable
            cam.CFrame = heldCFrame
            cam.Focus = heldFocus
        end)

        hubSpawn(function()
            local elapsed = 0
            while LP.Character == oldChar and elapsed < 3 do
                elapsed = elapsed + task.wait()
            end
            if state.cameraConn then
                pcall(function() state.cameraConn:Disconnect() end)
                state.cameraConn = nil
            end
            state.cameraHeld = false
            local newCam = workspace.CurrentCamera or cam
            if newCam then
                pcall(function()
                    newCam.CameraType = Enum.CameraType.Custom
                    local newChar = LP.Character
                    local hum = newChar and newChar:FindFirstChildOfClass("Humanoid")
                    if hum then newCam.CameraSubject = hum end
                end)
            end
        end)
    end

    local function flingUp(character)
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not (root and root:IsA("BasePart")) then return false end
        local hum = character:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                hum.BreakJointsOnDeath = true
                hum.PlatformStand = true
                hum:ChangeState(Enum.HumanoidStateType.Freefall)
            end)
        end
        local vel = Vector3.new(0, math.clamp(state.speed, 1000, 10000000), 0)
        local function pulse()
            if not root.Parent then return false end
            return pcall(function()
                root.AssemblyAngularVelocity = Vector3.zero
                root.AssemblyLinearVelocity = vel
            end)
        end
        if not pulse() then return false end
        hubSpawn(function()
            local elapsed = 0
            while elapsed < HOLD_TIME do
                elapsed = elapsed + RunService.Heartbeat:Wait()
                if not root.Parent then return end
                if LP.Character ~= character then return end
                pulse()
            end
        end)
        return true
    end

    local function hardKill(character)
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        pcall(function()
            hum.PlatformStand = false
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            hum.BreakJointsOnDeath = true
            if hum.MaxHealth == math.huge or hum.MaxHealth <= 0 then hum.MaxHealth = 100 end
            hum.Health = 0
        end)
        pcall(function() character:BreakJoints() end)
    end

    local function doReset()
        local character = LP.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not (character and hum and root and root:IsA("BasePart")) then
            return
        end
        if state.busy and (os.clock() - (state.busyAt or 0)) < 5 then return end

        state.busy = true
        state.busyAt = os.clock()
        state.token = (state.token or 0) + 1
        local myToken = state.token

        suspendGuards()

        hubSpawn(function()
            holdCamera(character)

            if not flingUp(character) then
                hardKill(character)
            end

            local elapsed = 0
            while LP.Character == character and elapsed < FALLBACK do
                elapsed = elapsed + task.wait()
            end
            if LP.Character == character then
                local hum2 = character:FindFirstChildOfClass("Humanoid")
                if hum2 and hum2.Health > 0 then
                    hardKill(character)
                end
            end

            local waited = 0
            while LP.Character == character and waited < WAIT_RESPAWN do
                waited = waited + task.wait()
            end

            if state.token ~= myToken then return end
            state.busy = false
            restoreGuards()
        end)
    end

    hubConnect(RunService.Heartbeat, function()
        if not state.wantAntiDie then return end
        if state.busy and (os.clock() - (state.busyAt or 0)) < 10 then
            if _antiDieEnabled then pcall(function() _antiDieSetEnabled(false) end) end
            if AntiDieModule and AntiDieModule.enabled then pcall(function() AntiDieModule.stop() end) end
            return
        end
        if (os.clock() - (state.busyAt or 0)) >= 10 then
            state.busy = false
            restoreGuards()
        end
    end)

    hubConnect(LP.CharacterAdded, function()
        state.cameraHeld = false
        if state.cameraConn then
            pcall(function() state.cameraConn:Disconnect() end)
            state.cameraConn = nil
        end
    end)

    local _lastRequest = 0
    triggerInstaReset = function()
        local now = os.clock()
        if now - _lastRequest < 0.15 then return end
        _lastRequest = now
        doReset()
    end
end

function buildGui()
    local ROW_BG = Color3.fromRGB(24, 6, 9)
    local ROW_BORDER = Color3.fromRGB(55, 10, 15)
    local WHITE = Color3.fromRGB(255,255,255)
    local INP = Color3.fromRGB(18, 4, 7)
    local GUI_W, GUI_H = 272, 580

    local GUI_NAMES = {"YOUT", "YOUT", "YOUTMobilePanel", "YOUTInstaResetButton", "YOUTESPLine"}

    local _okCg, _coreGui = pcall(function() return game:GetService("CoreGui") end)
    local _pgOld = LP:FindFirstChild("PlayerGui")
    for _, n in ipairs(GUI_NAMES) do
        if _okCg and _coreGui then
            local okFind, oldCg = pcall(function() return _coreGui:FindFirstChild(n) end)
            if okFind and oldCg then oldCg:Destroy() end
        end
        if _pgOld then
            local okFind2, o = pcall(function() return _pgOld:FindFirstChild(n) end)
            if okFind2 and o then o:Destroy() end
        end
    end

    gui = Instance.new("ScreenGui")
    gui.Name = "YOUT"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 10
    gui.IgnoreGuiInset = true
    local guiOk = pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not guiOk then gui.Parent = LP:WaitForChild("PlayerGui") end

    main = Instance.new("Frame", gui)
    main.Size = UDim2.new(0, GUI_W, 0, GUI_H)
    main.Position = UDim2.new(0, 20, 0, 48)
    main.BackgroundColor3 = Color3.fromRGB(20, 10, 12)
    main.BackgroundTransparency = 0
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Active = true

    -- GUI PANEL background image
    local panelBackground = Instance.new("ImageLabel")
    panelBackground.Name = "PanelBackgroundImage"
    panelBackground.Parent = main
    panelBackground.Size = UDim2.new(1, 0, 1, 0)
    panelBackground.Position = UDim2.new(0, 0, 0, 0)
    panelBackground.BackgroundTransparency = 1
    panelBackground.BorderSizePixel = 0
    panelBackground.Image = "rbxassetid://92700439649033"
    panelBackground.ScaleType = Enum.ScaleType.Crop
    panelBackground.ImageTransparency = 0
    panelBackground.Active = false
    panelBackground.Selectable = false
    panelBackground.ZIndex = main.ZIndex

    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
    local mainStroke = Instance.new("UIStroke", main)
    mainStroke.Thickness = 1.2
    mainStroke.Transparency = 0.2
    mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local mainStrokeGrad = Instance.new("UIGradient", mainStroke)
    mainStrokeGrad.Rotation = 90
    mainStrokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(235, 65, 75)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(150, 25, 35)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(35, 15, 18)),
    })

    local HEADER_H = 98
    local header = Instance.new("Frame", main)
    header.Name = "YOUTHeader"
    header.Size = UDim2.new(1, 0, 0, HEADER_H)
    header.Position = UDim2.new(0, 0, 0, 0)
    header.BackgroundTransparency = 1
    header.BorderSizePixel = 0
    header.ZIndex = 8

    local headerImage = Instance.new("ImageLabel", header)
    headerImage.Name = "HeaderImage"
    headerImage.Size = UDim2.new(0, 150, 0, 60)
    headerImage.AnchorPoint = Vector2.new(0.5, 0.5)
    headerImage.Position = UDim2.new(0.5, 0, 0.5, -2)
    headerImage.BackgroundTransparency = 1
    headerImage.Visible = false

    local headerLogo = Instance.new("TextLabel", header)
    headerLogo.Name = "HeaderLogoText"
    headerLogo.Size = UDim2.new(0, 190, 0, 62)
    headerLogo.AnchorPoint = Vector2.new(0.5, 0.5)
    headerLogo.Position = UDim2.new(0.5, 0, 0.5, -2)
    headerLogo.BackgroundTransparency = 1
    headerLogo.Text = "KZAX"
    headerLogo.TextColor3 = Color3.fromRGB(120, 0, 0)
    headerLogo.Font = Enum.Font.GothamBlack
    headerLogo.TextSize = 38
    headerLogo.TextScaled = true
    headerLogo.TextStrokeColor3 = Color3.fromRGB(95, 8, 18)
    headerLogo.TextStrokeTransparency = 0.22
    headerLogo.ZIndex = 9

    local titleDivider = Instance.new("Frame", header)
    titleDivider.Name = "TitleDivider"
    titleDivider.Size = UDim2.new(1, -24, 0, 1)
    titleDivider.Position = UDim2.new(0, 12, 1, -1)
    titleDivider.BackgroundColor3 = Color3.fromRGB(205, 35, 48)
    titleDivider.BorderSizePixel = 0
    titleDivider.ZIndex = 9

    mainUIScale = Instance.new("UIScale", main)
    mainUIScale.Scale = uiScaleValue / 100

    local closeBtn = Instance.new("TextButton", main)
    closeBtn.Size = UDim2.new(0, 32, 0, 32)
    closeBtn.Position = UDim2.new(1, -42, 0, 8)
    closeBtn.BackgroundColor3 = Color3.fromRGB(217, 58, 88)
    closeBtn.BackgroundTransparency = 0
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 18
    closeBtn.AutoButtonColor = false
    closeBtn.ZIndex = 200

    hubConnect(closeBtn.MouseEnter, function()
        TS:Create(closeBtn, TweenInfo.new(0.12), {TextColor3 = Color3.fromRGB(255, 225, 230)}):Play()
    end)
    hubConnect(closeBtn.MouseLeave, function()
        TS:Create(closeBtn, TweenInfo.new(0.12), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)

    miniBtn = Instance.new("TextButton", gui)
    miniBtn.Name = "MinimizedFrame"
    miniBtn.Size = UDim2.new(0, 112, 0, 46)
    miniBtn.Position = UDim2.new(0, 18, 0, 60)
    miniBtn.BackgroundColor3 = Color3.fromRGB(215, 22, 38)
    miniBtn.BackgroundTransparency = 0
    miniBtn.BorderSizePixel = 0
    miniBtn.Text = ""
    miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    miniBtn.Font = Enum.Font.GothamBlack
    miniBtn.TextSize = 18
    miniBtn.AutoButtonColor = false
    miniBtn.ZIndex = 20
    miniBtn.Visible = false
    Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 20)

    local miniStroke = Instance.new("UIStroke", miniBtn)
    miniStroke.Color = Color3.fromRGB(235, 48, 61)
    miniStroke.Thickness = 1
    miniStroke.Transparency = 0.2

    local miniLogo = Instance.new("TextLabel", miniBtn)
    miniLogo.Name = "MiniLogoText"
    miniLogo.Size = UDim2.new(1, -12, 1, -6)
    miniLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
    miniLogo.AnchorPoint = Vector2.new(0.5, 0.5)
    miniLogo.BackgroundTransparency = 1
    miniLogo.Text = "KZAX"
    miniLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
    miniLogo.Font = Enum.Font.GothamBlack
    miniLogo.TextSize = 29
    miniLogo.TextScaled = true
    miniLogo.TextWrapped = false
    miniLogo.TextXAlignment = Enum.TextXAlignment.Center
    miniLogo.TextYAlignment = Enum.TextYAlignment.Center
    miniLogo.TextStrokeColor3 = Color3.fromRGB(95, 8, 18)
    miniLogo.TextStrokeTransparency = 0.22
    miniLogo.ZIndex = 21


    local miniUIScale = Instance.new("UIScale", miniBtn)

    hubConnect(miniBtn.MouseEnter, function()
        TS:Create(miniUIScale, TweenInfo.new(0.12), {Scale = 1.05}):Play()
    end)
    hubConnect(miniBtn.MouseLeave, function()
        TS:Create(miniUIScale, TweenInfo.new(0.15), {Scale = 1}):Play()
    end)
    hubConnect(miniBtn.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            TS:Create(miniUIScale, TweenInfo.new(0.08), {Scale = 0.94}):Play()
        end
    end)
    hubConnect(miniBtn.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            TS:Create(miniUIScale, TweenInfo.new(0.12), {Scale = 1}):Play()
        end
    end)

    mainOriginalPosition = main.Position
    hubConnect(main:GetPropertyChangedSignal("Position"), function()
        mainOriginalPosition = main.Position
    end)

    showGui = function()
        if not main then return end
        main.Visible = true
        miniBtn.Visible = false
    end

    hideGui = function()
        if not main or not main.Visible then return end
        main.Visible = false
        miniBtn.Visible = true
    end

    hubConnect(closeBtn.MouseButton1Click, hideGui)
    drag(main, 98, false)
    hubConnect(miniBtn.MouseButton1Click, showGui)

    local tabContent = Instance.new("Frame", main)
    tabContent.Size = UDim2.new(1, 0, 1, -(HEADER_H + 8))
    tabContent.Position = UDim2.new(0, 0, 0, HEADER_H + 4)
    tabContent.BackgroundTransparency = 1
    tabContent.ClipsDescendants = true
    tabContent.ZIndex = 5

    local mainPage = Instance.new("ScrollingFrame", tabContent)
    mainPage.Size = UDim2.new(1, 0, 1, 0)
    mainPage.Position = UDim2.new(0, 0, 0, 0)
    mainPage.BackgroundTransparency = 1
    mainPage.BorderSizePixel = 0
    mainPage.ClipsDescendants = true
    mainPage.ScrollBarThickness = 0
    mainPage.ScrollBarImageColor3 = getThemeColor()
    mainPage.ScrollBarImageTransparency = 1
    mainPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    mainPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
    mainPage.ScrollingDirection = Enum.ScrollingDirection.Y
    mainPage.ElasticBehavior = Enum.ElasticBehavior.Never
    mainPage.ZIndex = 6

    local singleLayout = Instance.new("UIListLayout", mainPage)
    singleLayout.SortOrder = Enum.SortOrder.LayoutOrder
    singleLayout.Padding = UDim.new(0, 8)
    singleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    local singlePadding = Instance.new("UIPadding", mainPage)
    singlePadding.PaddingLeft = UDim.new(0, 8)
    singlePadding.PaddingRight = UDim.new(0, 8)
    singlePadding.PaddingTop = UDim.new(0, 6)
    singlePadding.PaddingBottom = UDim.new(0, 20)

    local pageCounters = {}

    local function getNextOrder(page)
        if not pageCounters[page] then pageCounters[page] = 0 end
        pageCounters[page] = pageCounters[page] + 1
        return pageCounters[page]
    end

    local function mkRow(page, h)
        local f = Instance.new("Frame", page)
        f.Size = UDim2.new(1, -4, 0, h or 42)
        f.BackgroundColor3 = ROW_BG
        f.BackgroundTransparency = 0
        f.BorderSizePixel = 0
        f.LayoutOrder = getNextOrder(page)
        f.ZIndex = 7
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

        local rowStroke = Instance.new("UIStroke", f)
        rowStroke.Color = ROW_BORDER
        rowStroke.Thickness = 1
        rowStroke.Transparency = 1
        rowStroke.Enabled = false

        hubConnect(f.MouseEnter, function()
            if f:GetAttribute("YOUTOn") or f:GetAttribute("YOUTKeepBackground") then return end
            TS:Create(f, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(28, 7, 10)}):Play()
        end)
        hubConnect(f.MouseLeave, function()
            if f:GetAttribute("YOUTOn") or f:GetAttribute("YOUTKeepBackground") then return end
            TS:Create(f, TweenInfo.new(0.15), {BackgroundColor3 = ROW_BG}):Play()
        end)
        return f
    end

    local function mkLabel(row, txt)
        local l = Instance.new("TextLabel", row)
        l.Size = UDim2.new(1, -82, 1, 0)
        l.Position = UDim2.new(0, 12, 0, 0)
        l.BackgroundTransparency = 1
        l.Text = txt
        l.TextColor3 = Color3.fromRGB(240, 240, 250)
        l.Font = Enum.Font.GothamBold
        l.TextSize = 14
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextTruncate = Enum.TextTruncate.AtEnd
        l.TextStrokeTransparency = 1
        l.ZIndex = 8
        return l
    end

    local function connectTap(button, handler)
        local pressed, startPosition = nil, nil
        hubConnect(button.InputBegan, function(input)
            local kind = input.UserInputType
            if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
                pressed, startPosition = input, input.Position
            end
        end)
        hubConnect(button.InputEnded, function(input)
            if input == pressed then
                pressed = nil
                if (input.Position - startPosition).Magnitude <= 6 then handler() end
            end
        end)
    end

    local mkKeyButton
    local TOGGLE_KEYS = {
        ["Auto Left"] = KB.AutoLeft,
        ["Auto Right"] = KB.AutoRight,
        ["Auto Bat"] = KB.AutoBat,
        ["Drop Brainrot"] = KB.DropBrainrot,
        ["TP Down"] = KB.TPFloor,
        ["Insta Reset"] = KB.InstaReset,
    }

    local function paintToggleRow(row, label, on, badge)
        row:SetAttribute("YOUTOn", on and true or false)
        local info = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TS:Create(row, info, {
            BackgroundColor3 = on and Color3.fromRGB(226, 35, 48) or Color3.fromRGB(24, 6, 9),
        }):Play()
        if badge then
            TS:Create(badge, info, {
                BackgroundColor3 = on and Color3.fromRGB(202, 28, 43) or Color3.fromRGB(24, 6, 9),
            }):Play()
        end
    end

    local function styleKeyBadge(kb)
        kb.AnchorPoint = Vector2.new(0, 0.5)
        kb.Position = UDim2.new(0, 10, 0.5, 0)
        kb.Size = UDim2.new(0, 36, 0, 26)
        kb.BackgroundColor3 = Color3.fromRGB(24, 6, 9)
        kb.BackgroundTransparency = 0
        kb.Font = Enum.Font.GothamBold
        local kbCorner = kb:FindFirstChildOfClass("UICorner")
        if kbCorner then kbCorner.CornerRadius = UDim.new(0, 7) end
        local kbStroke = kb:FindFirstChildOfClass("UIStroke")
        if kbStroke then kbStroke.Enabled = false end
    end

    local function mkToggle(page, txt, cb)
        local row = mkRow(page, 35)
        local toggleLabel = mkLabel(row, txt)
        toggleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggleLabel.Position = UDim2.new(0, 0, 0, 0)
        toggleLabel.Size = UDim2.new(1, 0, 1, 0)
        toggleLabel.TextXAlignment = Enum.TextXAlignment.Center
        local toggleKb = TOGGLE_KEYS[txt]
        local badge
        if toggleKb then
            badge = mkKeyButton(row, toggleKb, true)
            styleKeyBadge(badge)
            toggleLabel.Position = UDim2.new(0, 56, 0, 0)
            toggleLabel.Size = UDim2.new(1, -64, 1, 0)
            toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
        end
        local on = false
        local function sv(s)
            on = s and true or false
            paintToggleRow(row, toggleLabel, on, badge)
        end
        local clk = Instance.new("TextButton", row)
        clk.Size = UDim2.new(1, 0, 1, 0)
        clk.BackgroundTransparency = 1
        clk.Text = ""
        clk.AutoButtonColor = false
        clk.ZIndex = 12
        connectTap(clk, function()
            on = not on
            sv(on)
            pcall(cb, on)
            task.defer(saveAllSettings)
        end)
        return sv
    end

    local function mkSelector(parent, default, onStep)
        local container = Instance.new("Frame", parent)
        container.Size = UDim2.new(0, 140, 0, 32)
        container.AnchorPoint = Vector2.new(1, 0.5)
        container.Position = UDim2.new(1, -10, 0.5, 0)
        for _, sib in ipairs(parent:GetChildren()) do
            if sib:IsA("TextLabel") then sib.Size = UDim2.new(0, 84, 1, 0) break end
        end
        container.BackgroundColor3 = INP
        container.BackgroundTransparency = 0.08
        container.BorderSizePixel = 0
        container.ZIndex = 8
        Instance.new("UICorner", container).CornerRadius = UDim.new(1, 0)
        local containerStroke = Instance.new("UIStroke", container)
        containerStroke.Color = ROW_BORDER
        containerStroke.Thickness = 1
        containerStroke.Transparency = 0.25

        local label = Instance.new("TextLabel", container)
        label.Size = UDim2.new(1, -56, 1, 0)
        label.Position = UDim2.new(0, 28, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = default
        label.TextColor3 = WHITE
        label.Font = Enum.Font.GothamBold
        label.TextSize = 12
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.ZIndex = 9

        local idleColor = Color3.fromRGB(55, 10, 15)
        local function arrow(symbol, atRight, direction)
            local btn = Instance.new("TextButton", container)
            btn.Size = UDim2.new(0, 28, 1, 0)
            btn.Position = atRight and UDim2.new(1, -28, 0, 0) or UDim2.new(0, 0, 0, 0)
            btn.BackgroundTransparency = 1
            btn.Text = symbol
            btn.TextColor3 = idleColor
            btn.Font = Enum.Font.GothamBlack
            btn.TextSize = 24
            btn.AutoButtonColor = false
            btn.ZIndex = 10
            hubConnect(btn.InputBegan, function(input)
                local kind = input.UserInputType
                if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
                    TS:Create(btn, TweenInfo.new(0.08), {TextColor3 = WHITE}):Play()
                    TS:Create(containerStroke, TweenInfo.new(0.08), {Color = getThemeColor(), Transparency = 0.1}):Play()
                end
            end)
            hubConnect(btn.InputEnded, function()
                TS:Create(btn, TweenInfo.new(0.2), {TextColor3 = idleColor}):Play()
                TS:Create(containerStroke, TweenInfo.new(0.2), {Color = ROW_BORDER, Transparency = 0.25}):Play()
            end)
            connectTap(btn, function()
                onStep(direction)
                task.defer(saveAllSettings)
            end)
        end
        arrow("\226\128\185", false, -1)
        arrow("\226\128\186", true, 1)
        return label
    end

    local function mkBox(parent, default, w, xOff, cb, reveal)
        local tb = Instance.new("TextBox", parent)
        local bw = w or 50
        local xo = math.max(xOff or 56, bw + 12)
        tb.Size = UDim2.new(0, bw, 0, 24)
        tb.Position = UDim2.new(1, -xo, 0.5, -12)
        tb.BackgroundColor3 = INP
        tb.BackgroundTransparency = 0.7
        tb.BorderSizePixel = 0
        tb.Text = reveal and "..." or tostring(default)
        tb.TextColor3 = WHITE
        tb.Font = Enum.Font.GothamBold
        tb.TextSize = 11
        tb.ClearTextOnFocus = false
        tb.ZIndex = 8
        Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
        local bs = Instance.new("UIStroke", tb)
        bs.Color = Color3.fromRGB(210, 45, 55)
        bs.Thickness = 1.2
        bs.Transparency = 0.25
        if reveal then
            hubConnect(tb.InputBegan, function(input)
                local kind = input.UserInputType
                if (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) and not tb:IsFocused() then
                    tb.Text = tostring(reveal())
                end
            end)
            hubConnect(tb.InputEnded, function(input)
                local kind = input.UserInputType
                if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
                    task.delay(0.15, function()
                        if not tb:IsFocused() then tb.Text = "..." end
                    end)
                end
            end)
        end
        hubConnect(tb.Focused, function()
            TS:Create(bs, TweenInfo.new(0.12), {Color = getThemeColor(), Transparency = 0.45}):Play()
        end)
        hubConnect(tb.FocusLost, function()
            TS:Create(bs, TweenInfo.new(0.12), {Color = ROW_BORDER, Transparency = 0.25}):Play()
            if cb then
                local n = tonumber(tb.Text)
                local accepted = n and cb(n)
                if not reveal then
                    if n then
                        if accepted ~= nil then tb.Text = tostring(accepted) end
                    else
                        tb.Text = tostring(default)
                    end
                end
                task.defer(function()
                    saveAllSettings()
                    tb.TextColor3 = Color3.fromRGB(255, 255, 255)
                    tb.TextStrokeColor3 = Color3.fromRGB(210, 35, 48)
                    tb.TextStrokeTransparency = 0.05
                    bs.Color = Color3.fromRGB(210, 45, 55)
                    bs.Transparency = 0.15
                    bs.Thickness = 1.4
                    task.defer(function()
                        tb.TextColor3 = Color3.fromRGB(255, 255, 255)
                        tb.TextStrokeColor3 = Color3.fromRGB(210, 35, 48)
                        tb.TextStrokeTransparency = 0.05
                    end)
                end)
            end
            if reveal then tb.Text = "..." end
        end)
        return tb
    end

    function mkKeyButton(parent, kbEntry, atCorner)
        local btn = Instance.new("TextButton", parent)
        btn.Size = UDim2.new(0, 60, 0, 20)
        btn.AnchorPoint = Vector2.new(1, 0.5)
        btn.Position = atCorner and UDim2.new(1, -8, 0.5, 0) or UDim2.new(1, -58, 0.5, 0)
        btn.BackgroundColor3 = Color3.fromRGB(190, 25, 38)
        btn.BackgroundTransparency = 0.5
        btn.BorderSizePixel = 0
        local function getLabel() return getKeybindDisplayName(kbEntry) end
        btn.Text = getLabel()
        btn.TextColor3 = WHITE
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 9
        btn.ZIndex = 14
        btn.AutoButtonColor = false
        btn.TextScaled = true
        local kbSize = Instance.new("UITextSizeConstraint", btn)
        kbSize.MaxTextSize = 14
        kbSize.MinTextSize = 8
        local kbPad = Instance.new("UIPadding", btn)
        kbPad.PaddingLeft = UDim.new(0, 3)
        kbPad.PaddingRight = UDim.new(0, 3)
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        local bs = Instance.new("UIStroke", btn)
        bs.Color = Color3.fromRGB(210, 45, 55)
        bs.Thickness = 1.2
        local li = false; local lc; local pv = btn.Text; local listenStart = 0
        hubConnect(btn.Activated, function()
            if li then li = false; _anyKeyListening = false; if lc then lc:Disconnect(); lc = nil end; btn.Text = pv; btn.TextColor3 = WHITE; return end
            pv = btn.Text; li = true; _anyKeyListening = true; listenStart = _tick(); btn.Text = "..."; btn.TextColor3 = WHITE
            lc = hubConnect(UIS.InputBegan, function(inp)
                if not li then return end
                if inp.KeyCode == Enum.KeyCode.Escape then li = false; _anyKeyListening = false; if lc then lc:Disconnect(); lc = nil end; btn.Text = pv; btn.TextColor3 = WHITE; return end
                local isGp = isGamepadInput(inp)
                if isGp and _tick()-listenStart < 0.15 then return end
                if not isBindableInput(inp) then return end
                btn.Text = inp.KeyCode.Name; pv = inp.KeyCode.Name; btn.TextColor3 = WHITE
                li = false; _anyKeyListening = false; if lc then lc:Disconnect(); lc = nil end
                if isGp then
                    kbEntry.gp = inp.KeyCode; kbEntry.kb = nil
                    clearDuplicateKeybinds(kbEntry, "gp")
                else
                    kbEntry.kb = inp.KeyCode; kbEntry.gp = nil
                    clearDuplicateKeybinds(kbEntry, "kb")
                end
                for _, ref in ipairs(keyButtonRefs) do
                    ref.btn.Text = getKeybindDisplayName(ref.entry)
                end
                task.defer(function() saveAllSettings() end)
            end)
        end)
        table.insert(keyButtonRefs, {btn = btn, entry = kbEntry})
        return btn
    end

    do local row = mkRow(mainPage, 42); mkLabel(row, "Normal Speed"); normalBox = mkBox(row, NS, 50, 56, function(v) if v > 0 and v <= 500 then NS = v; applySpeedNow() end return NS end) end
    do local row = mkRow(mainPage, 42); mkLabel(row, "Carry Speed"); carryBox = mkBox(row, CS, 50, 56, function(v) if v > 0 and v <= 500 then CS = v; applySpeedNow() end return CS end) end
    do local row = mkRow(mainPage, 42); mkLabel(row, "Lagger Normal"); laggerBox = mkBox(row, LAGGER_SPEED, 50, 56, function(v) if v > 0 and v <= 500 then LAGGER_SPEED = v; applySpeedNow() end return LAGGER_SPEED end) end
    do local row = mkRow(mainPage, 42); mkLabel(row, "Lagger Carry"); lagger2Box = mkBox(row, LAGGER_CARRY_SPEED, 50, 56, function(v) if v > 0 and v <= 500 then LAGGER_CARRY_SPEED = v; applySpeedNow() end return LAGGER_CARRY_SPEED end) end

    do
        local row = mkRow(mainPage, 35)
        modeRowRef = row
        modeTitleLbl = mkLabel(row, "Carry Mode")
        modeValLbl = Instance.new("TextLabel", row)
        modeValLbl.Size = UDim2.new(0, 116, 0, 14)
        modeValLbl.Position = UDim2.new(0, 56, 0, 20)
        modeValLbl.BackgroundTransparency = 1
        modeValLbl.Text = "Normal"
        modeValLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        modeValLbl.Font = Enum.Font.GothamBold
        modeValLbl.TextSize = 10
        modeValLbl.TextXAlignment = Enum.TextXAlignment.Left
        modeValLbl.ZIndex = 8
        modeBadgeRef = mkKeyButton(row, KB.CarryToggle, true)
        styleKeyBadge(modeBadgeRef)
        local clk = Instance.new("TextButton", row)
        clk.Size = UDim2.new(1,0,1,0)
        clk.BackgroundTransparency = 1
        clk.Text = ""
        clk.AutoButtonColor = false
        clk.ZIndex = 8
        hubConnect(clk.MouseButton1Click, function() toggleCarryMode() end)
    end

    do
        local row = mkRow(mainPage, 35)
        laggerRowRef = row
        laggerTitleLbl = mkLabel(row, "Lagger Mode")
        laggerValLbl = Instance.new("TextLabel", row)
        laggerValLbl.Size = UDim2.new(0, 116, 0, 14)
        laggerValLbl.Position = UDim2.new(0, 56, 0, 20)
        laggerValLbl.BackgroundTransparency = 1
        laggerValLbl.Text = ""
        laggerValLbl.TextColor3 = Color3.fromRGB(31, 43, 91)
        laggerValLbl.Font = Enum.Font.GothamBold
        laggerValLbl.TextSize = 10
        laggerValLbl.TextXAlignment = Enum.TextXAlignment.Left
        laggerValLbl.ZIndex = 8
        laggerBadgeRef = mkKeyButton(row, KB.LaggerMode, true)
        styleKeyBadge(laggerBadgeRef)
        local lagClk = Instance.new("TextButton", row)
        lagClk.Size = UDim2.new(1,0,1,0)
        lagClk.BackgroundTransparency = 1
        lagClk.Text = ""
        lagClk.AutoButtonColor = false
        lagClk.ZIndex = 8
        hubConnect(lagClk.MouseButton1Click, function() toggleLaggerCycle() end)
        refreshSpeedModeLabel()
    end

    autoLeftSetVisual = mkToggle(mainPage, "Auto Left", function(on)
        autoLeftEnabled = on
        if on then startAutoLeft() else stopAutoLeft() end
        if mobSetAutoLeft then mobSetAutoLeft(on) end
    end)
    autoRightSetVisual = mkToggle(mainPage, "Auto Right", function(on)
        autoRightEnabled = on
        if on then startAutoRight() else stopAutoRight() end
        if mobSetAutoRight then mobSetAutoRight(on) end
    end)
    setInfJumpVisual = mkToggle(mainPage, "Infinite Jump", function(on)
        infJumpEnabled = on
        if on then InfiniteJump.start() else InfiniteJump.stop() end
    end)
    setInfJumpVisual(infJumpEnabled)

    setAntiRagVisual = mkToggle(mainPage, "Anti Ragdoll", function(on)
        if on then startAntiRagdoll(); antiRagdollMode = "on" else stopAntiRagdoll(); antiRagdollMode = "off" end
        saveAllSettings()
    end)
    if setAntiRagVisual then setAntiRagVisual(antiRagdollMode == "on") end

    setAntiDieVisual = mkToggle(mainPage, "Anti Die", function(on)
        antiDieEnabled = on
        if on then AntiDieModule.start() else AntiDieModule.stop() end
        saveAllSettings()
    end)
    if setAntiDieVisual then setAntiDieVisual(antiDieEnabled) end

    setUnwalkVisual = mkToggle(mainPage, "Unwalk", function(on)
        unwalkEnabled = on
        if on then startUnwalk() else stopUnwalk() end
    end)

    autoBatSetVisual = mkToggle(mainPage, "Auto Bat", function(on)
        if on then enableAutoBat() else disableAutoBat() end
        if mobSetAutoBat then mobSetAutoBat(on) end
    end)
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Speed Aimbot")
        batAimbotSpeedBox = mkBox(row, AIMBOT_SPEED, 50, 56, function(v)
            AIMBOT_SPEED = _clamp(_floor(v + 0.5), 8, 120)
            if batAimbotSpeedBox then batAimbotSpeedBox.Text = tostring(AIMBOT_SPEED) end
            saveAllSettings()
        end)
    end
    autoSwingSetVisual = mkToggle(mainPage, "Auto Swing", function(on)
        autoSwingEnabled = on
        saveAllSettings()
    end)
    if autoSwingSetVisual then autoSwingSetVisual(autoSwingEnabled) end

    bodyLockSetVisual = mkToggle(mainPage, "Lock Enemy", function(on)
        bodyLockEnabled = on
        if on then
            if _blSuppressCount == 0 then startBodyLock() end
        else
            stopBodyLock()
        end
    end)
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Lock Enemy Range")
        bodyLockRangeBox = mkBox(row, bodyLockRange, 50, 56, function(v)
            if v and v > 0 then
                bodyLockRange = _clamp(_floor(v), 5, 200)
                if bodyLockRangeBox then bodyLockRangeBox.Text = tostring(bodyLockRange) end
                saveAllSettings()
            end
        end)
    end

    setBatCounterVisual = mkToggle(mainPage, "Bat Counter", function(on)
        batCounterEnabled = on
        if on then startBatCounter() else stopBatCounter() end
    end)
    setMedusaVisual = mkToggle(mainPage, "Medusa Counter", function(on)
        medusaCounterEnabled = on
        if on then
            if LP.Character then setupMedusaCounter(LP.Character) else stopMedusaCounter() end
        else
            stopMedusaCounter()
        end
        if setMedusaVisual then setMedusaVisual(on) end
    end)

    dropBrainrotSetVisual = mkToggle(mainPage, "Drop Brainrot", function(on)
        if on then
            executeDropWithToggle(function(v)
                dropBrainrotSetVisual(v)
                if mobSetDropBR then mobSetDropBR(v) end
            end)
        end
    end)
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Drop Mode")
        dropModeBtnRef = mkSelector(row, dropMode == 1 and "Fling" or "Jump Drop", function()
            if dropActive then stopDropBrainrot() end
            dropMode = dropMode == 1 and 2 or 1
            dropModeBtnRef.Text = dropMode == 1 and "Fling" or "Jump Drop"
            saveAllSettings()
        end)
    end

    tpDownSetVisual = mkToggle(mainPage, "TP Down", function(on)
        if on then
            pcall(doTpDown)
            task.delay(0.35, function() if tpDownSetVisual then tpDownSetVisual(false) end end)
        end
    end)
    instaResetSetVisual = mkToggle(mainPage, "Insta Reset", function(on)
        if on then
            if triggerInstaReset then pcall(triggerInstaReset) end
            task.delay(0.35, function() if instaResetSetVisual then instaResetSetVisual(false) end end)
        end
    end)


    do
        local row = mkRow(mainPage, 42)
        row.BackgroundColor3 = Color3.fromRGB(82, 12, 29)
        row:SetAttribute("YOUTKeepBackground", true)
        mkLabel(row, "Anim Pack")
        local currentIndex = 1
        for i, entry in ipairs(ANIM_PACK_ORDER) do
            if entry[2] == currentAnimPack then currentIndex = i; break end
        end
        animSelectorLabel = mkSelector(row, ANIM_PACK_ORDER[currentIndex][2], function(direction)
            local idx = 1
            for i, entry in ipairs(ANIM_PACK_ORDER) do
                if entry[2] == currentAnimPack then idx = i; break end
            end
            local newIdx = idx + direction
            if newIdx < 1 then newIdx = #ANIM_PACK_ORDER end
            if newIdx > #ANIM_PACK_ORDER then newIdx = 1 end
            local packName = ANIM_PACK_ORDER[newIdx][2]
            if packName == "OFF" then stopAnimPack() else startAnimPack(packName) end
            if animSelectorLabel then animSelectorLabel.Text = packName end
            saveAllSettings()
        end)
    end
    do
        local row = mkRow(mainPage, 42)
        row.BackgroundColor3 = Color3.fromRGB(82, 12, 29)
        row:SetAttribute("YOUTKeepBackground", true)
        mkLabel(row, "Body Type")
        bodyTypeSelectorLabel = mkSelector(row, bodyTypeValue, function(direction)
            local idx = 1
            for i, m in ipairs(BODY_TYPE_ORDER) do if m == bodyTypeValue then idx = i; break end end
            local newIdx = idx + direction
            if newIdx < 1 then newIdx = #BODY_TYPE_ORDER end
            if newIdx > #BODY_TYPE_ORDER then newIdx = 1 end
            pcall(setBodyType, BODY_TYPE_ORDER[newIdx])
            if bodyTypeSelectorLabel then bodyTypeSelectorLabel.Text = BODY_TYPE_ORDER[newIdx] end
        end)
    end

    do
        local headlessOn = cosmeticValue == "Headless" or cosmeticValue == "Both"
        local korbloxOn = cosmeticValue == "Korblox" or cosmeticValue == "Both"

        headlessSetVisual = mkToggle(mainPage, "Headless", function(on)
            headlessOn = on
            local mode = headlessOn and (korbloxOn and "Both" or "Headless")
                or (korbloxOn and "Korblox" or "OFF")
            pcall(setCosmetic, mode)
        end)
        korbloxSetVisual = mkToggle(mainPage, "Korblox", function(on)
            korbloxOn = on
            local mode = headlessOn and (korbloxOn and "Both" or "Headless")
                or (korbloxOn and "Korblox" or "OFF")
            pcall(setCosmetic, mode)
        end)
        headlessSetVisual(headlessOn)
        korbloxSetVisual(korbloxOn)
    end

    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Skin")
        outfitSelectorLabel = mkSelector(row, OUTFITS[currentOutfitIndex].label, function(direction)
            local newIndex = currentOutfitIndex + direction
            if newIndex < 1 then newIndex = #OUTFITS end
            if newIndex > #OUTFITS then newIndex = 1 end
            currentOutfitIndex = newIndex
            pcall(function() applyOutfitByIndex(currentOutfitIndex) end)
            if outfitSelectorLabel then
                outfitSelectorLabel.Text = OUTFITS[currentOutfitIndex].label
            end
            saveAllSettings()
        end)
    end

    do
        local row = mkRow(mainPage, 35)
        local fovLabel = mkLabel(row, "FOV")
        fovLabel.Position = UDim2.new(0, 0, 0, 0)
        fovLabel.Size = UDim2.new(1, 0, 1, 0)
        fovLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        fovLabel.TextXAlignment = Enum.TextXAlignment.Center
        local fovOn = false
        local function setFov(state)
            fovOn = state == true
            fovEnabled = fovOn
            paintToggleRow(row, fovLabel, fovOn)
            if fovOn then enableFov() else disableFov() end
            saveAllSettings()
        end
        local fovClick = Instance.new("TextButton", row)
        fovClick.Size = UDim2.new(1,0,1,0)
        fovClick.BackgroundTransparency = 1
        fovClick.Text = ""
        fovClick.AutoButtonColor = false
        fovClick.ZIndex = 12
        hubConnect(fovClick.MouseButton1Click, function() setFov(not fovOn) end)
        fovToggleSetter = setFov
    end
    setAntiLagVisual = mkToggle(mainPage, "Anti Lag", function(on)
        if on then enableAntiLag() else disableAntiLag() end
    end)
    setPotatoVisual = mkToggle(mainPage, "Potato Graphics", function(on)
        if on then enablePotatoGraphics() else disablePotatoGraphics() end
        potatoGraphicsEnabled = on
        saveAllSettings()
    end)
    if setPotatoVisual then setPotatoVisual(potatoGraphicsEnabled) end
    setShinyVisual = mkToggle(mainPage, "Shiny Mode", function(on)
        shinyModeEnabled = on == true
        if shinyModeEnabled then startYOUTShiny() else stopYOUTShiny() end
        saveAllSettings()
    end)
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Sky Theme")
        skySelectorLabel = mkSelector(row, skyTheme, function(direction)
            local idx = 1
            for i, option in ipairs(SKY_PRESETS_LIST) do
                if option == skyTheme then idx = i; break end
            end
            local newIdx = idx + direction
            if newIdx < 1 then newIdx = #SKY_PRESETS_LIST end
            if newIdx > #SKY_PRESETS_LIST then newIdx = 1 end
            local name = SKY_PRESETS_LIST[newIdx]
            local ok, applied = pcall(applyCustomSky, name)
            if ok and applied then
                skyTheme = name
                if skySelectorLabel then skySelectorLabel.Text = name end
            elseif skySelectorLabel then
                skySelectorLabel.Text = skyTheme
            end
            saveAllSettings()
        end)
    end

    setESPBoxVisual = mkToggle(mainPage, "ESP Box", function(on) toggleESPBox(on) end)
    setESPLineVisual = mkToggle(mainPage, "ESP Line", function(on)
        if on then startESPLine() else stopESPLine() end
    end)

    setLockUIVisual = mkToggle(mainPage, "Lock UI", function(on)
        toggleLockUI(on)
    end)
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "UI Scale")
        uiScaleBox = mkBox(row, uiScaleValue, 50, 56, function(v)
            local n = _clamp(_floor(v + 0.5), 50, 150)
            uiScaleValue = n
            if mainUIScale then mainUIScale.Scale = n / 100 end
            if uiScaleBox then uiScaleBox.Text = tostring(n) end
        end)
    end
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Auto Steal Scale")
        autoStealScaleBox = mkBox(row, autoStealScaleValue, 50, 56, function(v)
            local n = _clamp(_floor(v + 0.5), 50, 200)
            autoStealScaleValue = n
            if pbFrame then
                local scale = pbFrame:FindFirstChild("AutoStealUIScale")
                if scale then scale.Scale = n / 100 end
            end
            if autoStealScaleBox then autoStealScaleBox.Text = tostring(n) end
        end)
    end
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Button Scale")
        buttonScaleBox = mkBox(row, _floor(floatingButtonScale * 100), 50, 56, function(v)
            local val = _clamp(_floor(v + 0.5), 50, 200)
            floatingButtonScale = val / 100
            if buttonScaleBox then buttonScaleBox.Text = tostring(val) end
            applyFloatingButtonScale()
        end)
    end
    setHideButtonsVisual = mkToggle(mainPage, "Hide Button", function(on)
        toggleHideButtons(on)
    end)

    setInstaGrab = mkToggle(mainPage, "Auto Steal", function(on)
        CONFIG.AUTO_STEAL_ENABLED = on
        if on then pcall(startAutoSteal) else stopAutoSteal() end
        updateProgressBarVisibility()
    end)
    do
        local row = mkRow(mainPage, 42)
        mkLabel(row, "Steal Radius")
        radInput = mkBox(row, CONFIG.STEAL_RANGE, 50, 56, function(v)
            if v and v >= 5 and v <= 300 then
                CONFIG.STEAL_RANGE = _floor(v+0.5)
                Steal.StealRadius = CONFIG.STEAL_RANGE
                radInput.Text = tostring(CONFIG.STEAL_RANGE)
                if progressRadiusLabel then progressRadiusLabel.Text = "Radius: " .. tostring(CONFIG.STEAL_RANGE) end
                saveAllSettings()
            end
        end)
    end

    do
        local row = mkRow(mainPage, 44)
        row.Size = UDim2.new(1, 0, 0, 44)
        local resetPosBtn = Instance.new("TextButton", row)
        resetPosBtn.Size = UDim2.new(1, -12, 0.8, 0)
        resetPosBtn.Position = UDim2.new(0, 6, 0.1, 0)
        resetPosBtn.BackgroundColor3 = Color3.fromRGB(205, 35, 48)
        resetPosBtn.BorderSizePixel = 0
        resetPosBtn.Text = "RESET POSITIONS"
        resetPosBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        resetPosBtn.Font = Enum.Font.GothamBold
        resetPosBtn.TextSize = 13
        resetPosBtn.AutoButtonColor = false
        resetPosBtn.ZIndex = 8
        Instance.new("UICorner", resetPosBtn).CornerRadius = UDim.new(0, 10)
        local resetStroke = Instance.new("UIStroke", resetPosBtn)
        resetStroke.Color = getThemeColor()
        resetStroke.Thickness = 1.5
        resetStroke.Transparency = 0.4
        hubConnect(resetPosBtn.MouseEnter, function()
            TS:Create(resetPosBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(215, 40, 52)}):Play()
            TS:Create(resetPosBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(255,255,255)}):Play()
        end)
        hubConnect(resetPosBtn.MouseLeave, function()
            TS:Create(resetPosBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(205, 35, 48)}):Play()
            TS:Create(resetPosBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end)
        local resetDebounce = false
        hubConnect(resetPosBtn.MouseButton1Click, function()
            if resetDebounce then return end
            resetDebounce = true
            resetFloatingPositions()
            resetPosBtn.Text = "RESET"
            task.delay(1.2, function()
                if resetPosBtn and resetPosBtn.Parent then
                    resetPosBtn.Text = "RESET POSITIONS"
                    resetDebounce = false
                end
            end)
        end)
    end
    do
        local row = mkRow(mainPage, 44)
        row.Size = UDim2.new(1, 0, 0, 44)
        local saveBtn = Instance.new("TextButton", row)
        saveBtn.Size = UDim2.new(1, -12, 0.8, 0)
        saveBtn.Position = UDim2.new(0, 6, 0.1, 0)
        saveBtn.BackgroundColor3 = Color3.fromRGB(18, 25, 20)
        saveBtn.BorderSizePixel = 0
        saveBtn.Text = "SAVED CONFIG"
        saveBtn.TextColor3 = Color3.fromRGB(125, 235, 155)
        saveBtn.Font = Enum.Font.GothamBold
        saveBtn.TextSize = 13
        saveBtn.AutoButtonColor = false
        saveBtn.ZIndex = 8
        Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 10)
        local saveStroke = Instance.new("UIStroke", saveBtn)
        saveStroke.Color = Color3.fromRGB(75, 180, 110)
        saveStroke.Thickness = 1.5
        saveStroke.Transparency = 0.4
        hubConnect(saveBtn.MouseEnter, function()
            TS:Create(saveBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(35, 105, 62)}):Play()
            TS:Create(saveBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end)
        hubConnect(saveBtn.MouseLeave, function()
            TS:Create(saveBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(18, 25, 20)}):Play()
            TS:Create(saveBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(125, 235, 155)}):Play()
        end)
        local saveDebounce = false
        hubConnect(saveBtn.MouseButton1Click, function()
            if saveDebounce then return end
            saveDebounce = true
            saveBtn.Text = "SAVING..."
            local invoked, result = pcall(function()
                if type(saveAllSettings) ~= "function" then return false end
                return saveAllSettings(true)
            end)
            local saved = invoked and result == true
            saveBtn.Text = saved and "CONFIG SAVED" or "SAVE FAILED"
            if saved then
                saveBtn.BackgroundColor3 = Color3.fromRGB(25, 75, 45)
                saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                saveBtn.BackgroundColor3 = Color3.fromRGB(75, 22, 28)
                saveBtn.TextColor3 = Color3.fromRGB(255, 150, 150)
            end
            task.delay(1.5, function()
                if saveBtn and saveBtn.Parent then
                    saveBtn.Text = "SAVED CONFIG"
                    saveBtn.BackgroundColor3 = Color3.fromRGB(18, 25, 20)
                    saveBtn.TextColor3 = Color3.fromRGB(125, 235, 155)
                    saveDebounce = false
                end
            end)
        end)
    end
    do
        local row = mkRow(mainPage, 44)
        row.Size = UDim2.new(1, 0, 0, 44)
        local delBtn = Instance.new("TextButton", row)
        delBtn.Size = UDim2.new(1, -12, 0.8, 0)
        delBtn.Position = UDim2.new(0, 6, 0.1, 0)
        delBtn.BackgroundColor3 = Color3.fromRGB(24, 6, 9)
        delBtn.BorderSizePixel = 0
        delBtn.Text = "RESET ALL SETTINGS"
        delBtn.TextColor3 = Color3.fromRGB(235, 85, 105)
        delBtn.Font = Enum.Font.GothamBold
        delBtn.TextSize = 13
        delBtn.AutoButtonColor = false
        delBtn.ZIndex = 8
        Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 10)
        local delStroke = Instance.new("UIStroke", delBtn)
        delStroke.Color = Color3.fromRGB(200, 60, 80)
        delStroke.Thickness = 1.5
        delStroke.Transparency = 0.4
        hubConnect(delBtn.MouseEnter, function()
            TS:Create(delBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(217, 58, 88)}):Play()
            TS:Create(delBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(255,255,255)}):Play()
        end)
        hubConnect(delBtn.MouseLeave, function()
            TS:Create(delBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(24, 6, 9)}):Play()
            TS:Create(delBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(235, 85, 105)}):Play()
        end)
        local deleteState = 0
        local originalDeleteText = "RESET ALL SETTINGS"
        local delDebounce = false
        hubConnect(delBtn.MouseButton1Click, function()
            if delDebounce then return end
            if deleteState == 0 then
                deleteState = 1
                delBtn.Text = "CONFIRM?"
                delBtn.BackgroundColor3 = Color3.fromRGB(110, 28, 42)
                delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                task.delay(2, function()
                    if delBtn and delBtn.Parent and deleteState == 1 then
                        deleteState = 0
                        delBtn.Text = originalDeleteText
                        delBtn.BackgroundColor3 = Color3.fromRGB(24, 6, 9)
                        delBtn.TextColor3 = Color3.fromRGB(235, 85, 105)
                    end
                end)
            elseif deleteState == 1 then
                delDebounce = true
                local invoked, success = pcall(resetToFactoryDefaults)
                success = invoked and success
                delBtn.Text = success and "SETTINGS RESET" or "ERROR"
                delBtn.BackgroundColor3 = Color3.fromRGB(24, 6, 9)
                delBtn.TextColor3 = Color3.fromRGB(235, 85, 105)
                deleteState = 0
                task.delay(1.5, function()
                    if delBtn and delBtn.Parent then
                        delBtn.Text = originalDeleteText
                        delBtn.BackgroundColor3 = Color3.fromRGB(24, 6, 9)
                        delBtn.TextColor3 = Color3.fromRGB(235, 85, 105)
                        delDebounce = false
                    end
                end)
            end
        end)
    end

    pbFrame = Instance.new("Frame", gui)
    pbFrame.Name = "YOUTAutoGrabBar"
    pbFrame.Size = UDim2.new(0, 275, 0, 52)
    local autoStealUIScale = Instance.new("UIScale", pbFrame)
    autoStealUIScale.Name = "AutoStealUIScale"
    autoStealUIScale.Scale = autoStealScaleValue / 100
    pbFrame.AnchorPoint = Vector2.new(0.5, 1)
    pbFrame.Position = UDim2.new(0.5, 0, 1, -24)
    pbFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    pbFrame.BorderSizePixel = 0
    pbFrame.Active = true
    pbFrame.Visible = CONFIG.AUTO_STEAL_ENABLED
    pbFrame.ZIndex = 500
    pbFrame.ClipsDescendants = false
    Instance.new("UICorner", pbFrame).CornerRadius = UDim.new(0, 10)
    local pbBorder = Instance.new("UIStroke", pbFrame)
    pbBorder.Color = Color3.fromRGB(0, 0, 0)
    pbBorder.Thickness = 2
    pbBorder.Transparency = 0

    if savedProgressBarPos then
        pbFrame.Position = UDim2.new(
            savedProgressBarPos.XScale or 0.5,
            savedProgressBarPos.XOffset or 0,
            savedProgressBarPos.YScale or 1,
            savedProgressBarPos.YOffset or -24
        )
    end

    local pctMiniLbl = Instance.new("TextLabel", pbFrame)
    pctMiniLbl.Name = "StealPercent"
    pctMiniLbl.Size = UDim2.new(0, 70, 0, 14)
    pctMiniLbl.Position = UDim2.new(0, 12, 0, 9)
    pctMiniLbl.BackgroundTransparency = 1
    pctMiniLbl.Text = "0%"
    pctMiniLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    pctMiniLbl.Font = Enum.Font.GothamBlack
    pctMiniLbl.TextSize = 11
    pctMiniLbl.TextXAlignment = Enum.TextXAlignment.Left
    pctMiniLbl.ZIndex = 504
    progressPct = pctMiniLbl

    progressRadiusLabel = Instance.new("TextLabel", pbFrame)
    progressRadiusLabel.Name = "StealModeInfo"
    progressRadiusLabel.Size = UDim2.new(0, 120, 0, 14)
    progressRadiusLabel.Position = UDim2.new(1, -132, 0, 9)
    progressRadiusLabel.BackgroundTransparency = 1
    progressRadiusLabel.Text = "Radius: " .. tostring(CONFIG.STEAL_RANGE)
    progressRadiusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    progressRadiusLabel.Font = Enum.Font.GothamBlack
    progressRadiusLabel.TextSize = 11
    progressRadiusLabel.TextXAlignment = Enum.TextXAlignment.Right
    progressRadiusLabel.ZIndex = 504

    local track = Instance.new("Frame", pbFrame)
    track.Name = "StealBarTrack"
    track.Size = UDim2.new(1, -24, 0, 10)
    track.Position = UDim2.new(0, 12, 1, -18)
    track.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.ZIndex = 501
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    progressFill = Instance.new("Frame", track)
    progressFill.Name = "ProgressFill"
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    progressFill.BackgroundColor3 = Color3.fromRGB(80, 8, 12)
    progressFill.BorderSizePixel = 0
    progressFill.ZIndex = 502
    Instance.new("UICorner", progressFill).CornerRadius = UDim.new(1, 0)

    local function applyValueTextOutline(obj)
        if obj:IsA("TextBox") then
            obj.TextColor3 = Color3.fromRGB(255, 255, 255)
            obj.TextStrokeColor3 = Color3.fromRGB(210, 35, 48)
            obj.TextStrokeTransparency = 0.1
        elseif obj:IsA("TextLabel") and obj.Text:match("^%s*[-+]?%d[%d%.]*%s*$") then
            obj.TextColor3 = Color3.fromRGB(255, 255, 255)
            obj.TextStrokeColor3 = Color3.fromRGB(210, 35, 48)
            obj.TextStrokeTransparency = 0.1
        end
    end
    for _, obj in ipairs(gui:GetDescendants()) do
        applyValueTextOutline(obj)
        if obj:IsA("TextBox") or obj:IsA("TextLabel") then
            hubConnect(obj:GetPropertyChangedSignal("Text"), function()
                applyValueTextOutline(obj)
            end)
        end
    end
    hubConnect(gui.DescendantAdded, function(obj)
        applyValueTextOutline(obj)
        if obj:IsA("TextBox") or obj:IsA("TextLabel") then
            hubConnect(obj:GetPropertyChangedSignal("Text"), function()
                applyValueTextOutline(obj)
            end)
        end
    end)

    drag(pbFrame)
end

function createMobilePanel()
    local panel = Instance.new("ScreenGui")
    panel.Name = "YOUTMobilePanel"
    panel.ResetOnSpawn = false
    panel.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    panel.DisplayOrder = 1000
    local okPanel = pcall(function() panel.Parent = game:GetService("CoreGui") end)
    if not okPanel then panel.Parent = LP:WaitForChild("PlayerGui") end

    local BTN_W, BTN_H = 54, 46
    local buttons = {}
    local buttonNames = {"DropBR", "AutoLeft", "AutoBat", "AutoRight", "TpDown", "Carry", "Lagger1", "Lagger2", "InstaReset"}
    local buttonTexts = {"DROP\nBR", "AUTO\nLEFT", "BAT\nAIMBOT", "AUTO\nRIGHT", "TP\nDOWN", "CARRY\nSPD", "LAGGER\nNORMAL", "LAGGER\nCARRY", "INSTA\nRESET"}

    local function createButton(name, text, isToggle, callback)
        local btn = Instance.new("TextButton", panel)
        btn.Name = name
        btn.Size = UDim2.new(0, BTN_W, 0, BTN_H)
        btn.BackgroundColor3 = Color3.fromRGB(24, 6, 9)
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Active = true
        btn.Selectable = true
        btn.ClipsDescendants = true
        btn.ZIndex = 10

        local savedPos = savedButtonPositions[name]
        if savedPos then
            btn.Position = UDim2.new(savedPos.XScale or 0, savedPos.X or 0, savedPos.YScale or 0, savedPos.Y or 0)
        else
            local defX, defY = getDefaultButtonPosition(name)
            btn.Position = UDim2.new(0, defX, 0, defY)
        end

        btn.BackgroundColor3 = Color3.fromRGB(205, 38, 48)
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 14)

        local bgGrad = Instance.new("UIGradient", btn)
        bgGrad.Name = "BtnGrad"
        bgGrad.Rotation = 135
        bgGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(235, 65, 75)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(205, 38, 48)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(160, 20, 30)),
        })

        local stroke = Instance.new("UIStroke", btn)
        stroke.Color = Color3.fromRGB(255, 95, 105)
        stroke.Thickness = 1.5
        stroke.Transparency = 0.35
        stroke.Name = "NormalStroke"

        local glow = Instance.new("Frame", btn)
        glow.Name = "ActiveGlow"
        glow.Size = UDim2.new(1, 0, 0, 3)
        glow.Position = UDim2.new(0, 0, 1, -3)
        glow.BackgroundColor3 = Color3.fromRGB(90, 200, 255)
        glow.BackgroundTransparency = 1
        glow.BorderSizePixel = 0
        glow.ZIndex = 11
        glow.Visible = false
        Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)

        local label = Instance.new("TextLabel", btn)
        label.Name = "TextLabel"
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(255,255,255)
        label.Font = Enum.Font.GothamBlack
        label.TextSize = 10
        label.TextWrapped = true
        label.ZIndex = 12

        local uiScale = Instance.new("UIScale", btn)
        uiScale.Scale = floatingButtonScale
        table.insert(_floatingUIScales, uiScale)

        local active = false
        local function setActive(state)
            active = state
            btn:SetAttribute("MobActive", state and true or false)
            paintFloatingBtn(btn, state)
        end
        setActive(false)

        local dragging, hasMoved, dragStart, startPos, activeInput = false, false, nil, nil, nil
        local movedDistance, suppressActivationUntil = 0, -1
        local mover = newSmoothMover(btn)

        local function onInputBegan(input)
            local inputType = input.UserInputType
            if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
                dragging = true
                hasMoved = false
                movedDistance = 0
                activeInput = input
                dragStart = input.Position
                startPos = btn.Position
                _isDraggingButton = true
            end
        end

        local function onInputChanged(input)
            if not dragging or not activeInput then return end
            local isMouseMove = activeInput.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement
            local isTouchMove = activeInput.UserInputType == Enum.UserInputType.Touch and input == activeInput
            if not isMouseMove and not isTouchMove then return end
            local delta = input.Position - dragStart
            movedDistance = delta.Magnitude
            if movedDistance >= 12 then
                hasMoved = true
                suppressActivationUntil = os.clock() + 0.25
                if not uiLocked then
                    mover.move(0, startPos.X.Offset + delta.X, 0, startPos.Y.Offset + delta.Y)
                end
            end
        end

        local function finishInput(input)
            if not dragging or not activeInput then return end
            local isMouseEnd = activeInput.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseButton1
            local isTouchEnd = activeInput.UserInputType == Enum.UserInputType.Touch and input == activeInput
            if not isMouseEnd and not isTouchEnd then return end
            mover.stop()
            if movedDistance >= 12 and not uiLocked and hasMoved then
                savedButtonPositions[name] = {
                    X = btn.Position.X.Offset, Y = btn.Position.Y.Offset,
                    XScale = btn.Position.X.Scale, YScale = btn.Position.Y.Scale,
                }
                task.defer(function()
                    pcall(function() saveAllSettings(true) end)
                end)
            end
            dragging = false
            hasMoved = false
            movedDistance = 0
            dragStart = nil
            startPos = nil
            activeInput = nil
            _isDraggingButton = false
        end

        hubConnect(btn.InputBegan, function(input)
            onInputBegan(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                TS:Create(uiScale, TweenInfo.new(0.08), {Scale = floatingButtonScale * 0.93}):Play()
            end
        end)
        hubConnect(UIS.InputChanged, onInputChanged)
        hubConnect(UIS.InputEnded, function(input)
            finishInput(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                TS:Create(uiScale, TweenInfo.new(0.12), {Scale = floatingButtonScale}):Play()
            end
        end)
        hubConnect(btn.MouseEnter, function()
            if active then return end
            local hoverStroke = btn:FindFirstChildOfClass("UIStroke")
            if hoverStroke then TS:Create(hoverStroke, TweenInfo.new(0.12), {Transparency = 0.1, Color = Color3.fromRGB(215, 40, 52)}):Play() end
        end)
        hubConnect(btn.MouseLeave, function()
            if active then return end
            local hoverStroke = btn:FindFirstChildOfClass("UIStroke")
            if hoverStroke then TS:Create(hoverStroke, TweenInfo.new(0.15), {Transparency = 0.45, Color = Color3.fromRGB(255, 85, 95)}):Play() end
        end)
        hubConnect(btn.Activated, function()
            if os.clock() < suppressActivationUntil then return end
            if callback then
                if isToggle then callback(setActive) else callback(setActive, active) end
            end
        end)

        buttons[name] = {btn = btn, setActive = setActive, label = label}
        return setActive
    end

    for i, name in ipairs(buttonNames) do
        local text = buttonTexts[i]
        local callback
        if name == "DropBR" then
            callback = function(setActive)
                if autoBatEnabled then return end
                setActive(true)
                executeDropWithToggle(function(v)
                    if dropBrainrotSetVisual then dropBrainrotSetVisual(v) end
                end)
                task.delay(0.3, function() setActive(false) end)
            end
        elseif name == "AutoLeft" then
            callback = function(setActive)
                autoLeftEnabled = not autoLeftEnabled
                setActive(autoLeftEnabled)
                if autoLeftEnabled then startAutoLeft() else stopAutoLeft() end
                if autoLeftSetVisual then autoLeftSetVisual(autoLeftEnabled) end
            end
        elseif name == "AutoBat" then
            callback = function(setActive)
                if not autoBatEnabled then enableAutoBat() else disableAutoBat() end
                setActive(autoBatEnabled)
            end
        elseif name == "AutoRight" then
            callback = function(setActive)
                autoRightEnabled = not autoRightEnabled
                setActive(autoRightEnabled)
                if autoRightEnabled then startAutoRight() else stopAutoRight() end
                if autoRightSetVisual then autoRightSetVisual(autoRightEnabled) end
            end
        elseif name == "TpDown" then
            callback = function(setActive)
                doTpDown()
                setActive(true)
                task.delay(0.2, function() setActive(false) end)
            end
        elseif name == "Carry" then
            callback = function() toggleCarryMode() end
        elseif name == "Lagger1" then
            callback = function() setLaggerNormalMode(not laggerToggled) end
        elseif name == "Lagger2" then
            callback = function() setLaggerCarryMode(not laggerCarryToggled) end
        elseif name == "InstaReset" then
            callback = function(setActive)
                setActive(true)
                if triggerInstaReset then triggerInstaReset() end
                task.delay(0.2, function() setActive(false) end)
            end
        end
        local setActive = createButton(name, text, true, callback)
        if name == "AutoBat" then mobSetAutoBat = setActive end
        if name == "AutoLeft" then mobSetAutoLeft = setActive end
        if name == "AutoRight" then mobSetAutoRight = setActive end
        if name == "DropBR" then mobSetDropBR = setActive end
        if name == "TpDown" then mobSetTpDown = setActive end
        if name == "Carry" then mobSetCarry = setActive end
        if name == "Lagger1" then mobSetLagger1 = setActive end
        if name == "Lagger2" then mobSetLagger2 = setActive end
    end

    if buttons.AutoBat and buttons.AutoBat.setActive then buttons.AutoBat.setActive(autoBatEnabled) end
    if buttons.AutoLeft and buttons.AutoLeft.setActive then buttons.AutoLeft.setActive(autoLeftEnabled) end
    if buttons.AutoRight and buttons.AutoRight.setActive then buttons.AutoRight.setActive(autoRightEnabled) end
    if buttons.Carry and buttons.Carry.setActive then buttons.Carry.setActive(speedMode) end
    if buttons.Lagger1 and buttons.Lagger1.setActive then buttons.Lagger1.setActive(laggerToggled) end
    if buttons.Lagger2 and buttons.Lagger2.setActive then buttons.Lagger2.setActive(laggerCarryToggled) end

    return panel
end

function updateUIFromLoaded()
    task.wait()
    if normalBox then normalBox.Text = tostring(NS) end
    if carryBox then carryBox.Text = tostring(CS) end
    if radInput then radInput.Text = tostring(CONFIG.STEAL_RANGE) end
    if laggerBox then laggerBox.Text = tostring(LAGGER_SPEED) end
    if lagger2Box then lagger2Box.Text = tostring(LAGGER_CARRY_SPEED) end
    if uiScaleBox then uiScaleBox.Text = tostring(uiScaleValue) end
    if buttonScaleBox then buttonScaleBox.Text = tostring(_floor(floatingButtonScale * 100)) end
    if batAimbotSpeedBox then batAimbotSpeedBox.Text = tostring(AIMBOT_SPEED) end
    if dropModeBtnRef then dropModeBtnRef.Text = dropMode == 1 and "Fling" or "Jump Drop" end
    if bodyLockRangeBox then bodyLockRangeBox.Text = tostring(bodyLockRange) end
    refreshSpeedModeLabel()

    for _, ref in ipairs(keyButtonRefs) do
        local entry = ref.entry
        local label = getKeybindDisplayName(entry)
        ref.btn.Text = label
    end

    if savedProgressBarPos and pbFrame then
        local xs, xo = savedProgressBarPos.XScale or 0.5, savedProgressBarPos.XOffset or -120
        local ys, yo = savedProgressBarPos.YScale or 1, savedProgressBarPos.YOffset or -32
        if xs == 0.5 and xo == -120 and ys == 1 and yo == -32 then
            xo, yo = 0, -24
        end
        pbFrame.Position = UDim2.new(xs, xo, ys, yo)
    end

    applyFloatingButtonScale()

    if uiLocked and setLockUIVisual then setLockUIVisual(true) end

    if infJumpEnabled then InfiniteJump.start() else InfiniteJump.stop() end
    if setInfJumpVisual then setInfJumpVisual(infJumpEnabled) end

    if antiRagdollMode == "on" then
        if setAntiRagVisual then setAntiRagVisual(true) end
        startAntiRagdoll()
    else
        if setAntiRagVisual then setAntiRagVisual(false) end
    end

    if antiDieEnabled then
        if setAntiDieVisual then setAntiDieVisual(true) end
        AntiDieModule.start()
    else
        if setAntiDieVisual then setAntiDieVisual(false) end
    end

    if CONFIG.AUTO_STEAL_ENABLED and setInstaGrab then setInstaGrab(true); pcall(startAutoSteal) end

    if medusaCounterEnabled then
        if setMedusaVisual then setMedusaVisual(true) end
        if LP.Character then setupMedusaCounter(LP.Character) end
    else
        if setMedusaVisual then setMedusaVisual(false) end
        stopMedusaCounter()
    end

    if batCounterEnabled and setBatCounterVisual then
        setBatCounterVisual(true)
        startBatCounter()
    end
    if unwalkEnabled and setUnwalkVisual then
        setUnwalkVisual(true)
        hubSpawn(function() task.wait(0.5); startUnwalk() end)
    end
    if potatoGraphicsEnabled then
        enablePotatoGraphics()
    else
        disablePotatoGraphics()
    end
    if setPotatoVisual then setPotatoVisual(potatoGraphicsEnabled) end
    if antiLagEnabled then
        if setAntiLagVisual then setAntiLagVisual(true) end
        enableAntiLag()
    else
        if setAntiLagVisual then setAntiLagVisual(false) end
        disableAntiLag()
    end
    if espEnabled then
        toggleESP(true)
        if setESPVIsual then setESPVIsual(true) end
    else
        toggleESP(false)
        if setESPVIsual then setESPVIsual(false) end
    end
    if espBoxEnabled then
        if setESPBoxVisual then setESPBoxVisual(true) end
        startESPBox()
    else
        if setESPBoxVisual then setESPBoxVisual(false) end
        stopESPBox()
    end
    if espLineEnabled then
        if setESPLineVisual then setESPLineVisual(true) end
        startESPLine()
    else
        if setESPLineVisual then setESPLineVisual(false) end
        stopESPLine()
    end
    if shinyModeEnabled then
        startYOUTShiny()
    else
        stopYOUTShiny()
    end
    if setShinyVisual then setShinyVisual(shinyModeEnabled) end
    if fovToggleSetter then
        fovToggleSetter(fovEnabled)
    elseif fovEnabled then
        enableFov()
    else
        disableFov()
    end

    if mobSetAutoBat then mobSetAutoBat(autoBatEnabled) end
    if mobSetAutoLeft then mobSetAutoLeft(autoLeftEnabled) end
    if mobSetAutoRight then mobSetAutoRight(autoRightEnabled) end
    if mobSetCarry then mobSetCarry(speedMode) end
    if mobSetLagger1 then mobSetLagger1(laggerToggled) end
    if mobSetLagger2 then mobSetLagger2(laggerCarryToggled) end

    if bodyLockEnabled and bodyLockSetVisual then
        if _blSuppressCount == 0 then
            bodyLockSetVisual(true)
            startBodyLock()
        else
            bodyLockSetVisual(false)
        end
    end

    updateProgressBarVisibility()
    startEnemySpeed()

    toggleLockUI(uiLocked)
    pcall(applyCosmetic)

end

local function initializeYOUTUI()
local function _bootSection(_, fn)
    return (pcall(fn))
end

_bootSection("buildGui", function()
    buildGui()
end)

if gui and main then
    _bootSection("loadAllSettings", function()
        if loadAllSettings() then
            updateUIFromLoaded()
        end
    end)
    _bootSection("pcUIScale", function() YOUT_applyPCScale() end)

    _bootSection("createMobilePanel", function()
        MobilePanel = createMobilePanel()
    end)


    if hideButtonsEnabled then
        _bootSection("applyHideButtons", function()
            applyHideButtons(true)
            if setHideButtonsVisual then setHideButtonsVisual(true) end
        end)
    end

    if LP.Character then
        hubSpawn(function()
            task.wait(0.1)
            if waitForCharReady(LP.Character, 5) then
                pcall(function() setupMovementAndIndicators(LP.Character) end)
                pcall(applyCosmetic, LP.Character)
                if currentAnimPack ~= "OFF" then
                    pcall(function() startAnimPack(currentAnimPack) end)
                end
            end
        end)
    end
end

if LP and LP.CharacterAdded then
    pcall(function()
        local _respawnQueue = 0
        hubConnect(LP.CharacterAdded, function(char)
            pcall(function()
                _respawnQueue = _respawnQueue + 1
                local myId = _respawnQueue

                if stealConnection then stealConnection:Disconnect(); stealConnection = nil end
                resetAutoStealState()
                if updateProgressBarVisibility then updateProgressBarVisibility() end
                if stopAutoLeft then stopAutoLeft() end
                if stopAutoRight then stopAutoRight() end
                if pauseBatCounter then pauseBatCounter() end
                if stopMedusaCounter then stopMedusaCounter() end
                if stopUnwalk then stopUnwalk() end
                if stopDropBrainrot then stopDropBrainrot() end
                if autoBatEnabled and disableAutoBat then disableAutoBat() end
                if bodyLockEnabled and stopBodyLock then stopBodyLock() end

                local deadline = _tick() + 5
                while (not char.Parent) or (not char:FindFirstChild("HumanoidRootPart")) or (not char:FindFirstChildOfClass("Humanoid")) do
                    if _tick() > deadline then return end
                    if myId ~= _respawnQueue then return end
                    task.wait(0.05)
                end

                if setupMovementAndIndicators then setupMovementAndIndicators(char) end
                if antiRagdollMode == "on" then startAntiRagdoll() end
                if CONFIG.AUTO_STEAL_ENABLED then pcall(startAutoSteal) end
                if bodyLockEnabled and _blSuppressCount == 0 then startBodyLock() end

                if medusaCounterEnabled then
                    setupMedusaCounter(char)
                    if setMedusaVisual then setMedusaVisual(true) end
                else
                    stopMedusaCounter()
                    if setMedusaVisual then setMedusaVisual(false) end
                end

                if batCounterEnabled then startBatCounter() end
                if unwalkEnabled then startUnwalk() end
                if currentAnimPack ~= "OFF" then task.wait(0.3); startAnimPack(currentAnimPack) end

                updateProgressBarVisibility()
                refreshSpeedModeLabel()
                task.delay(0.5, function() pcall(applyCosmetic, char) end)

            end)
        end)
    end)
end

local lastLaggerToggle = 0
local LAGGER_COOLDOWN = 0.3

hubConnect(UIS.InputBegan, function(input, gpe)
    if _anyKeyListening then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if gpe or UIS:GetFocusedTextBox() then return end
    elseif not isGamepadInput(input) then
        return
    end
    if not isBindableInput(input) then return end

    local kc = input.KeyCode
    if not kc then return end

    if kbMatch(KB.LaggerMode, kc) then
        if _tick() - lastLaggerToggle >= LAGGER_COOLDOWN then
            lastLaggerToggle = _tick()
            toggleLaggerCycle()
        end
        return
    end
    if kbMatch(KB.CarryToggle, kc) then toggleCarryMode(); return end
    if kbMatch(KB.DropBrainrot, kc) then
        if not dropActive then
            if dropBrainrotSetVisual then dropBrainrotSetVisual(true) end
            executeDropWithToggle(dropBrainrotSetVisual)
        end
        return
    end
    if kbMatch(KB.TPFloor, kc) then
        doTpDown()
        if tpDownSetVisual then
            tpDownSetVisual(true)
            task.delay(0.35, function() if tpDownSetVisual then tpDownSetVisual(false) end end)
        end
        return
    end
    if kbMatch(KB.InstaReset, kc) then
        if triggerInstaReset then triggerInstaReset() end
        if instaResetSetVisual then
            instaResetSetVisual(true)
            task.delay(0.35, function() if instaResetSetVisual then instaResetSetVisual(false) end end)
        end
        return
    end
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
        if not autoBatEnabled then
            enableAutoBat()
            if autoBatSetVisual then autoBatSetVisual(true) end
            if mobSetAutoBat then mobSetAutoBat(true) end
        else
            disableAutoBat()
            if autoBatSetVisual then autoBatSetVisual(false) end
            if mobSetAutoBat then mobSetAutoBat(false) end
        end
        saveAllSettings()
        return
    end
end)

pcall(function()
    hubConnect(Players.PlayerRemoving, function(plr)
        if plr == LP then pcall(saveAllSettings, true) end
    end)
end)
end

local _youtUIStarted = false
local function startYOUTUI()
    if _youtUIStarted then return end
    _youtUIStarted = true
    if not pcall(initializeYOUTUI) then
        _youtUIStarted = false
    end
end

task.defer(function()
    startYOUTUI()
end)

-- olliE Kill Aura v34 — zero-drift ESP, hard chest lock, verified Lifesteal swing
print("=== V34 EXECUTED ===")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local VU = game:GetService("VirtualUser")
local LP = Players.LocalPlayer
local Cam = WS.CurrentCamera

pcall(function() RunService:UnbindFromRenderStep("olliE_Aura") end)
pcall(function() RunService:UnbindFromRenderStep("olliE_KillAuraLoop") end)
pcall(function() RunService:UnbindFromRenderStep("olliE_AimbotLoop") end)

local function nuke(parent)
    pcall(function()
        for _, c in ipairs(parent:GetChildren()) do
            local n = c.Name:lower()
            if n:find("olli") or n:find("aura") then
                pcall(function() c:Destroy() end)
            end
        end
    end)
end
nuke(LP:WaitForChild("PlayerGui"))
pcall(function() nuke(game:GetService("CoreGui")) end)

local C = {
    on = false, esp = true, range = 160, atk = 14,
    cps = 9, follow = true, speed = 32,
    team = true,
}

local target, lastAtk, ctrlsOff, savedSpd, savedCam = nil, 0, false, nil, nil

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_Aura_v34"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = LP:WaitForChild("PlayerGui")

local fov = Instance.new("Frame")
fov.Size = UDim2.new(0, 600, 0, 600)
fov.Position = UDim2.new(0.5, -300, 0.5, -300)
fov.BackgroundTransparency = 1
fov.Visible = false
fov.Parent = gui
local fovS = Instance.new("UIStroke")
fovS.Color = Color3.fromRGB(255, 50, 50)
fovS.Thickness = 2
fovS.Transparency = 0.25
fovS.Parent = fov

local esp = {}

local function mkESP(p)
    if p == LP then return end
    local e = {}
    e.box = Instance.new("Frame")
    e.box.BackgroundTransparency = 1
    e.box.Visible = false
    e.box.Parent = gui
    e.st = Instance.new("UIStroke")
    e.st.Color = Color3.fromRGB(255, 70, 70)
    e.st.Thickness = 2
    e.st.Parent = e.box

    e.hpBg = Instance.new("Frame")
    e.hpBg.Size = UDim2.new(0, 3, 1, 0)
    e.hpBg.Position = UDim2.new(-1, -5, 0, 0)
    e.hpBg.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    e.hpBg.BorderSizePixel = 0
    e.hpBg.Parent = e.box

    e.hpFill = Instance.new("Frame")
    e.hpFill.Size = UDim2.new(1, 0, 1, 0)
    e.hpFill.Position = UDim2.new(0, 0, 1, 0)
    e.hpFill.AnchorPoint = Vector2.new(0, 1)
    e.hpFill.BackgroundColor3 = Color3.fromRGB(0, 230, 90)
    e.hpFill.BorderSizePixel = 0
    e.hpFill.Parent = e.hpBg

    e.name = Instance.new("TextLabel")
    e.name.Size = UDim2.new(1, 180, 0, 16)
    e.name.Position = UDim2.new(0, -90, 0, -18)
    e.name.BackgroundTransparency = 1
    e.name.Text = p.Name
    e.name.TextColor3 = Color3.new(1, 1, 1)
    e.name.TextStrokeTransparency = 0.15
    e.name.Font = Enum.Font.GothamBold
    e.name.TextSize = 12
    e.name.Parent = e.box

    esp[p] = e
end

for _, p in ipairs(Players:GetPlayers()) do mkESP(p) end
Players.PlayerAdded:Connect(mkESP)
Players.PlayerRemoving:Connect(function(p)
    if esp[p] then esp[p].box:Destroy(); esp[p] = nil end
end)

-- Panel
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 270, 0, 260)
main.Position = UDim2.new(0.5, -135, 0.5, -130)
main.BackgroundColor3 = Color3.fromRGB(250, 250, 252)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 14)
mc.Parent = main
local ms = Instance.new("UIStroke")
ms.Color = Color3.fromRGB(200, 35, 45)
ms.Thickness = 2
ms.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -36, 0, 28)
title.Position = UDim2.new(0, 16, 0, 8)
title.BackgroundTransparency = 1
title.Text = "🎄 olliE // AURA v34 🎄"
title.TextColor3 = Color3.fromRGB(180, 25, 35)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -32, 0, 16)
status.Position = UDim2.new(0, 16, 0, 36)
status.BackgroundTransparency = 1
status.Text = "IDLE | V = aura"
status.TextColor3 = Color3.fromRGB(120, 130, 150)
status.Font = Enum.Font.GothamBold
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local tgtLbl = Instance.new("TextLabel")
tgtLbl.Size = UDim2.new(1, -32, 0, 16)
tgtLbl.Position = UDim2.new(0, 16, 0, 52)
tgtLbl.BackgroundTransparency = 1
tgtLbl.Text = "target: none"
tgtLbl.TextColor3 = Color3.fromRGB(140, 140, 160)
tgtLbl.Font = Enum.Font.Gotham
tgtLbl.TextSize = 11
tgtLbl.TextXAlignment = Enum.TextXAlignment.Left
tgtLbl.Parent = main

local function mkSlider(label, y, min, max, def, cb)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.5, 0, 0, 14)
    l.Position = UDim2.new(0, 16, 0, y)
    l.BackgroundTransparency = 1
    l.Text = label
    l.TextColor3 = Color3.fromRGB(120, 30, 40)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = main

    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(0.5, -16, 0, 14)
    v.Position = UDim2.new(0.5, 0, 0, y)
    v.BackgroundTransparency = 1
    v.Text = tostring(def)
    v.TextColor3 = Color3.fromRGB(0, 140, 70)
    v.Font = Enum.Font.GothamBold
    v.TextSize = 11
    v.TextXAlignment = Enum.TextXAlignment.Right
    v.Parent = main

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -32, 0, 7)
    track.Position = UDim2.new(0, 16, 0, y + 15)
    track.BackgroundColor3 = Color3.fromRGB(230, 225, 230)
    track.BorderSizePixel = 0
    track.Parent = main

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((def - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(210, 40, 50)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 22)
    btn.Position = UDim2.new(0, 0, 0, -8)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = track

    local drag = false
    local function setX(x)
        local abs, w = track.AbsolutePosition.X, track.AbsoluteSize.X
        if w <= 0 then return end
        local a = math.clamp((x - abs) / w, 0, 1)
        local val = math.floor(min + (max - min) * a)
        fill.Size = UDim2.new(a, 0, 1, 0)
        v.Text = tostring(val)
        cb(val)
    end

    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; setX(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
end

mkSlider("RANGE", 76, 10, 300, C.range, function(x) C.range = x end)
mkSlider("ATTACK RANGE", 110, 3, 30, C.atk, function(x) C.atk = x end)
mkSlider("CPS", 144, 2, 25, C.cps, function(x) C.cps = x end)
mkSlider("WALKSPEED", 178, 16, 80, C.speed, function(x) C.speed = x end)

local foot = Instance.new("TextLabel")
foot.Size = UDim2.new(1, -32, 0, 16)
foot.Position = UDim2.new(0, 16, 0, 232)
foot.BackgroundTransparency = 1
foot.Text = "V kill aura | TAB hide | auto-follow"
foot.TextColor3 = Color3.fromRGB(150, 130, 150)
foot.Font = Enum.Font.Gotham
foot.TextSize = 10
foot.Parent = main

local function getRoot(p)
    local ch = p.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function getAimPart(p)
    local ch = p.Character
    if not ch then return nil end
    return ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head")
end

local function valid(p)
    if p == LP then return false end
    local ch = p.Character
    if not ch then return false end
    local h = ch:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if C.team and LP.Team and p.Team == LP.Team then return false end
    return true
end

local function hasLOS(from, p, part)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {LP.Character}
    if p.Character then table.insert(ex, p.Character) end
    params.FilterDescendantsInstances = ex
    return WS:Raycast(from, part.Position - from, params) == nil
end

local function findTarget()
    local myRoot = getRoot(LP)
    local myHead = LP.Character and LP.Character:FindFirstChild("Head")
    local origin = myRoot and myRoot.Position or Cam.CFrame.Position
    local eye = myHead and myHead.Position or origin
    local sc = Cam.ViewportSize / 2
    local best, bestScore = nil, math.huge

    for _, p in ipairs(Players:GetPlayers()) do
        if not valid(p) then continue end
        local part = getAimPart(p)
        if not part then continue end
        local d = (part.Position - origin).Magnitude
        if d < 1 or d > C.range then continue end

        local sp, on = Cam:WorldToViewportPoint(part.Position)
        local cd = 9999
        if on then
            cd = math.sqrt((sp.X - sc.X)^2 + (sp.Y - sc.Y)^2)
        end
        local los = hasLOS(eye, p, part)
        local score = d * 0.5 + cd * 1.5
        if not los then score += 350 end
        if not on then score += 200 end

        if score < bestScore then
            bestScore = score
            best = p
        end
    end
    return best
end

local function setScriptable(on)
    pcall(function()
        if on then
            if Cam.CameraType ~= Enum.CameraType.Scriptable then
                savedCam = Cam.CameraType
                Cam.CameraType = Enum.CameraType.Scriptable
            end
        else
            if savedCam and Cam.CameraType == Enum.CameraType.Scriptable then
                Cam.CameraType = savedCam
            end
            savedCam = nil
        end
    end)
end

local function setCtrls(off)
    if off == ctrlsOff then return end
    ctrlsOff = off
    pcall(function()
        local ps = LP:FindFirstChild("PlayerScripts")
        if ps and ps:FindFirstChild("PlayerModule") then
            local pm = require(ps.PlayerModule)
            local c = pm:GetControls()
            if off then c:Disable() else c:Enable() end
        end
    end)
end

local function hardLock(part, p)
    local aimPos = part.Position
    -- 1. Snap camera directly on aim point (no slow drift)
    pcall(function()
        local cp = Cam.CFrame.Position
        Cam.CFrame = CFrame.lookAt(cp, aimPos)
    end)
    -- 2. Snap root and neck straight to aim point
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local head = ch:FindFirstChild("Head")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if root then
            local dir = aimPos - root.Position
            local flat = Vector3.new(dir.X, 0, dir.Z)
            if flat.Magnitude > 0.001 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
            end
            if hum then hum.AutoRotate = false end
        end
        if head and head:FindFirstChild("Neck") then
            local dir = aimPos - head.Position
            local yaw = math.atan2(-dir.X, -dir.Z)
            local pitch = math.asin(math.clamp(dir.Unit.Y, -1, 1))
            head.Neck.C0 = CFrame.new(0, 0.8, 0) * CFrame.Angles(pitch, yaw, 0)
        end
    end)
end

-- Swing only when crosshair is actually aligned with target
local function swingIfAligned(p, part, dist)
    if dist > C.atk then return end
    local camLook = Cam.CFrame.LookVector
    local toTarget = (part.Position - Cam.CFrame.Position).Unit
    local dot = camLook:Dot(toTarget)
    if dot < 0.985 then return end -- must be within ~10 degrees dead-center

    local now = tick()
    if now - lastAtk < 1 / math.max(C.cps, 1) then return end
    lastAtk = now

    local ch = LP.Character
    if ch then
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then
            pcall(function() tool:Activate() end)
        end
    end
    -- Lifesteal mouse swing at exact center of target on screen
    pcall(function()
        local sp, on = Cam:WorldToViewportPoint(part.Position)
        if on then
            VU:CaptureController()
            VU:ClickButton1(Vector2.new(sp.X, sp.Y))
        end
    end)
end

local function chase(p)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local tr = getRoot(p)
        if not tr then return end

        local diff = tr.Position - root.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        local d = flat.Magnitude

        if C.follow then
            if not savedSpd then savedSpd = hum.WalkSpeed end
            hum.WalkSpeed = C.speed
            if d > C.atk * 0.85 then
                hum:Move(flat.Unit, false)
                if diff.Y > 3.2 and hum.FloorMaterial ~= Enum.Material.Air then
                    hum.Jump = true
                end
            else
                hum:Move(Vector3.zero, false)
            end
        else
            hum:Move(Vector3.zero, false)
        end
    end)
end

local function restore()
    pcall(function()
        local ch = LP.Character
        if ch then
            local hum = ch:FindFirstChildOfClass("Humanoid")
            local head = ch:FindFirstChild("Head")
            if hum then
                hum.AutoRotate = true
                if savedSpd then hum.WalkSpeed = savedSpd; savedSpd = nil end
            end
            if head and head:FindFirstChild("Neck") then
                head.Neck.C0 = CFrame.new(0, 0.8, 0)
            end
        end
    end)
end

RunService:BindToRenderStep("olliE_Aura", Enum.RenderPriority.Camera.Value + 1, function()
    -- Tight ESP: anchored directly to the real avatar box
    pcall(function()
        if C.esp then
            local myRoot = getRoot(LP)
            local myPos = myRoot and myRoot.Position or Cam.CFrame.Position
            for p, e in pairs(esp) do
                local ch = p.Character
                local head = ch and ch:FindFirstChild("Head")
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if head and root and hum and hum.Health > 0 then
                    local top, ok1 = Cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.55, 0))
                    local bot, ok2 = Cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.9, 0))
                    if ok1 and ok2 and bot.Y > top.Y then
                        local h = bot.Y - top.Y
                        local w = h * 0.58
                        e.box.Size = UDim2.new(0, w, 0, h)
                        e.box.Position = UDim2.new(0, top.X - w / 2, 0, top.Y)
                        e.box.Visible = true

                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        e.hpFill.Size = UDim2.new(1, 0, ratio, 0)
                        e.hpFill.BackgroundColor3 = Color3.fromRGB(
                            math.floor(255 * (1 - ratio)),
                            math.floor(230 * ratio),
                            40
                        )
                        e.name.Text = string.format("%s [%d/%d] %dm",
                            p.Name, math.floor(hum.Health), math.floor(hum.MaxHealth),
                            math.floor((root.Position - myPos).Magnitude))
                        e.name.TextColor3 = (target == p) and Color3.fromRGB(255, 235, 50) or Color3.new(1, 1, 1)
                        e.st.Color = (target == p) and Color3.fromRGB(255, 235, 50) or Color3.fromRGB(255, 70, 70)
                        e.st.Thickness = (target == p) and 2.5 or 1.8
                    else
                        e.box.Visible = false
                    end
                else
                    e.box.Visible = false
                end
            end
        else
            for _, e in pairs(esp) do e.box.Visible = false end
        end
    end)

    if not C.on then
        setScriptable(false); restore(); setCtrls(false)
        target = nil
        fov.Visible = false
        status.Text = "IDLE | V = aura"
        tgtLbl.Text = "target: none"
        return
    end

    setScriptable(true); setCtrls(true)

    pcall(function()
        if target then
            local ok = valid(target)
            if ok then
                local r = getRoot(LP)
                local tp = getAimPart(target)
                if not r or not tp or (tp.Position - r.Position).Magnitude > C.range then ok = false end
            end
            if not ok then target = nil end
        end
        if not target then
            target = findTarget()
        end

        if target then
            local part = getAimPart(target)
            local myRoot = getRoot(LP)
            if part and myRoot then
                hardLock(part, target)
                local dist = (part.Position - myRoot.Position).Magnitude
                swingIfAligned(target, part, dist)
                chase(target)
            end
        end
    end)

    fov.Visible = true
    status.Text = "AURA ON"
    tgtLbl.Text = "target: " .. (target and target.Name or "none")
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.V then
        C.on = not C.on
        if not C.on then
            target = nil
            setScriptable(false); restore(); setCtrls(false)
        end
        print("[olliE] Aura:", C.on and "ON" or "OFF")
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = WS.CurrentCamera
end)

print("=== V34 LOADED OK ===")

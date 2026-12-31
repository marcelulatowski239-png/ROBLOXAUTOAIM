-- olliE Kill Aura v31 — compact HP ESP, LOS targeting, clean swing
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer
local Cam = WS.CurrentCamera

pcall(function() RunService:UnbindFromRenderStep("olliE_Aura") end)

pcall(function()
    for _, c in ipairs(LP.PlayerGui:GetChildren()) do
        if c.Name:match("^olliE_") then c:Destroy() end
    end
end)

local C = {
    on = false, esp = true, range = 160, atk = 15, cps = 9,
    follow = true, speed = 30, part = "HumanoidRootPart", team = true,
}

local parts = {"HumanoidRootPart", "UpperTorso", "Head"}
local pi = 1
local target, lastAtk, ctrlsOff, savedSpd, savedCam = nil, 0, false, nil, nil

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_Aura_v31"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = LP.PlayerGui

local fov = Instance.new("Frame")
fov.Size = UDim2.new(0, 600, 0, 600)
fov.Position = UDim2.new(0.5, -300, 0.5, -300)
fov.BackgroundTransparency = 1
fov.Visible = false
fov.Parent = gui
local fovC = Instance.new("UICorner")
fovC.CornerRadius = UDim.new(1, 0)
fovC.Parent = fov
local fovS = Instance.new("UIStroke")
fovS.Color = Color3.fromRGB(200, 35, 45)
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
    e.st.Color = Color3.fromRGB(255, 80, 80)
    e.st.Thickness = 1.8
    e.st.Transparency = 0.2
    e.st.Parent = e.box

    e.hpBg = Instance.new("Frame")
    e.hpBg.Size = UDim2.new(0, 3, 1, 0)
    e.hpBg.Position = UDim2.new(-1, -5, 0, 0)
    e.hpBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    e.hpBg.BorderSizePixel = 0
    e.hpBg.Parent = e.box

    e.hpFill = Instance.new("Frame")
    e.hpFill.Size = UDim2.new(1, 0, 1, 0)
    e.hpFill.Position = UDim2.new(0, 0, 1, 0)
    e.hpFill.AnchorPoint = Vector2.new(0, 1)
    e.hpFill.BackgroundColor3 = Color3.fromRGB(0, 220, 90)
    e.hpFill.BorderSizePixel = 0
    e.hpFill.Parent = e.hpBg

    e.top = Instance.new("TextLabel")
    e.top.Size = UDim2.new(1, 140, 0, 16)
    e.top.Position = UDim2.new(0, -70, 0, -20)
    e.top.BackgroundTransparency = 1
    e.top.Text = p.Name
    e.top.TextColor3 = Color3.new(1, 1, 1)
    e.top.TextStrokeTransparency = 0.2
    e.top.Font = Enum.Font.GothamBold
    e.top.TextSize = 12
    e.top.Parent = e.box

    e.dist = Instance.new("TextLabel")
    e.dist.Size = UDim2.new(1, 140, 0, 14)
    e.dist.Position = UDim2.new(0, -70, 0, 0)
    e.dist.BackgroundTransparency = 1
    e.dist.Text = ""
    e.dist.TextColor3 = Color3.fromRGB(255, 230, 120)
    e.dist.TextStrokeTransparency = 0.25
    e.dist.Font = Enum.Font.GothamBold
    e.dist.TextSize = 11
    e.dist.Parent = e.box

    esp[p] = e
end

for _, p in ipairs(Players:GetPlayers()) do mkESP(p) end
Players.PlayerAdded:Connect(mkESP)
Players.PlayerRemoving:Connect(function(p)
    if esp[p] then esp[p].box:Destroy(); esp[p] = nil end
end)

-- Panel
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 290, 0, 440)
main.Position = UDim2.new(0.5, -145, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(250, 250, 252)
main.BackgroundTransparency = 0.04
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 16)
mc.Parent = main
local ms = Instance.new("UIStroke")
ms.Color = Color3.fromRGB(200, 35, 45)
ms.Thickness = 2
ms.Parent = main

local bg = Instance.new("UIGradient")
bg.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 248, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 240, 255)),
}
bg.Rotation = 90
bg.Parent = main

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 8)
bar.BackgroundColor3 = Color3.fromRGB(200, 35, 45)
bar.BorderSizePixel = 0
bar.Parent = main
local barC = Instance.new("UICorner")
barC.CornerRadius = UDim.new(0, 8)
barC.Parent = bar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 32)
title.Position = UDim2.new(0, 18, 0, 12)
title.BackgroundTransparency = 1
title.Text = "🎄 olliE // AURA v31 🎄"
title.TextColor3 = Color3.fromRGB(180, 25, 35)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 12, 0, 12)
dot.Position = UDim2.new(1, -28, 0, 22)
dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
dot.BorderSizePixel = 0
dot.Parent = main
local dotC = Instance.new("UICorner")
dotC.CornerRadius = UDim.new(1, 0)
dotC.Parent = dot

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -36, 0, 18)
status.Position = UDim2.new(0, 18, 0, 46)
status.BackgroundTransparency = 1
status.Text = "IDLE"
status.TextColor3 = Color3.fromRGB(120, 130, 150)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local tgtLbl = Instance.new("TextLabel")
tgtLbl.Size = UDim2.new(1, -36, 0, 16)
tgtLbl.Position = UDim2.new(0, 18, 0, 64)
tgtLbl.BackgroundTransparency = 1
tgtLbl.Text = "target: none"
tgtLbl.TextColor3 = Color3.fromRGB(140, 140, 160)
tgtLbl.Font = Enum.Font.Gotham
tgtLbl.TextSize = 11
tgtLbl.TextXAlignment = Enum.TextXAlignment.Left
tgtLbl.Parent = main

local function mkSlider(label, y, min, max, def, cb)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.5, 0, 0, 15)
    l.Position = UDim2.new(0, 18, 0, y)
    l.BackgroundTransparency = 1
    l.Text = label
    l.TextColor3 = Color3.fromRGB(120, 30, 40)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = main

    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(0.5, -18, 0, 15)
    v.Position = UDim2.new(0.5, 0, 0, y)
    v.BackgroundTransparency = 1
    v.Text = tostring(def)
    v.TextColor3 = Color3.fromRGB(0, 140, 70)
    v.Font = Enum.Font.GothamBold
    v.TextSize = 11
    v.TextXAlignment = Enum.TextXAlignment.Right
    v.Parent = main

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -36, 0, 8)
    track.Position = UDim2.new(0, 18, 0, y + 18)
    track.BackgroundColor3 = Color3.fromRGB(230, 225, 230)
    track.BorderSizePixel = 0
    track.Parent = main
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(1, 0)
    tc.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((def - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(210, 40, 50)
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 24)
    btn.Position = UDim2.new(0, 0, 0, -10)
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
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true; setX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
end

mkSlider("RANGE", 92, 10, 300, C.range, function(x) C.range = x end)
mkSlider("ATTACK RANGE", 132, 4, 30, C.atk, function(x) C.atk = x end)
mkSlider("CPS", 172, 2, 25, C.cps, function(x) C.cps = x end)
mkSlider("WALKSPEED", 212, 16, 80, C.speed, function(x) C.speed = x end)

local function mkToggle(label, y, def, cb)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -70, 0, 24)
    l.Position = UDim2.new(0, 18, 0, y)
    l.BackgroundTransparency = 1
    l.Text = label
    l.TextColor3 = Color3.fromRGB(120, 30, 40)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = main

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 40, 0, 20)
    sw.Position = UDim2.new(1, -58, 0, y + 2)
    sw.BackgroundColor3 = def and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(210, 200, 200)
    sw.BorderSizePixel = 0
    sw.Parent = main
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(1, 0)
    sc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = def and UDim2.new(1, -16, 0, 3) or UDim2.new(0, 2, 0, 3)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 24)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = sw

    local state = def
    btn.MouseButton1Click:Connect(function()
        state = not state
        sw.BackgroundColor3 = state and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(210, 200, 200)
        knob.Position = state and UDim2.new(1, -16, 0, 3) or UDim2.new(0, 2, 0, 3)
        cb(state)
    end)
end

mkToggle("FOLLOW TARGET", 252, C.follow, function(v) C.follow = v end)
mkToggle("ESP", 278, C.esp, function(v) C.esp = v end)
mkToggle("TEAM CHECK", 304, C.team, function(v) C.team = v end)

local partBtn = Instance.new("TextButton")
partBtn.Size = UDim2.new(1, -36, 0, 24)
partBtn.Position = UDim2.new(0, 18, 0, 334)
partBtn.BackgroundColor3 = Color3.fromRGB(210, 40, 50)
partBtn.Text = "TARGET: " .. C.part
partBtn.TextColor3 = Color3.new(1, 1, 1)
partBtn.Font = Enum.Font.GothamBold
partBtn.TextSize = 11
partBtn.BorderSizePixel = 0
partBtn.Parent = main
local pbc = Instance.new("UICorner")
pbc.CornerRadius = UDim.new(0, 6)
pbc.Parent = partBtn

partBtn.MouseButton1Click:Connect(function()
    pi = pi % #parts + 1
    C.part = parts[pi]
    partBtn.Text = "TARGET: " .. C.part
end)

local foot = Instance.new("TextLabel")
foot.Size = UDim2.new(1, -36, 0, 18)
foot.Position = UDim2.new(0, 18, 0, 398)
foot.BackgroundTransparency = 1
foot.Text = "V  kill aura  |  TAB  gui"
foot.TextColor3 = Color3.fromRGB(160, 140, 160)
foot.Font = Enum.Font.Gotham
foot.TextSize = 10
foot.Parent = main

local function partOf(ch, name)
    if not ch then return nil end
    return ch:FindFirstChild(name) or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head")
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
    local ch = LP.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    local head = ch and ch:FindFirstChild("Head")
    local origin = root and root.Position or Cam.CFrame.Position
    local eye = head and head.Position or origin
    local sc = Cam.ViewportSize / 2
    local best, bestPart, bestScore = nil, nil, math.huge

    for _, p in ipairs(Players:GetPlayers()) do
        if not valid(p) then continue end
        local part = partOf(p.Character, C.part)
        if not part then continue end
        local d = (part.Position - origin).Magnitude
        if d < 1 or d > C.range then continue end

        local sp, on = Cam:WorldToViewportPoint(part.Position)
        local cd = math.huge
        if on then
            cd = math.sqrt((sp.X - sc.X)^2 + (sp.Y - sc.Y)^2)
        end
        local los = hasLOS(eye, p, part)
        local score = d * 0.4 + cd * 1.2
        if not los then score += 400 end
        if not on then score += 250 end

        if score < bestScore then
            bestScore = score; best = p; bestPart = part
        end
    end
    return best, bestPart
end

local function scriptable(on)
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

local function ctrls(disable)
    if disable == ctrlsOff then return end
    ctrlsOff = disable
    pcall(function()
        local ps = LP:FindFirstChild("PlayerScripts")
        if ps and ps:FindFirstChild("PlayerModule") then
            local pm = require(ps.PlayerModule)
            local c = pm:GetControls()
            if disable then c:Disable() else c:Enable() end
        end
    end)
end

local function aimBody(pos)
    pcall(function()
        local cp = Cam.CFrame.Position
        Cam.CFrame = Cam.CFrame:Lerp(CFrame.lookAt(cp, pos), 0.65)
    end)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local head = ch:FindFirstChild("Head")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if root then
            local dir = pos - root.Position
            local flat = Vector3.new(dir.X, 0, dir.Z)
            if flat.Magnitude > 0.01 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
            end
            if hum then hum.AutoRotate = false end
        end
        if head and head:FindFirstChild("Neck") then
            local dir = pos - head.Position
            local pitch = math.asin(math.clamp(dir.Unit.Y, -1, 1)) * 0.55
            head.Neck.C0 = CFrame.new(0, 0.8, 0) * CFrame.Angles(pitch, 0, 0)
        end
    end)
end

local function swing()
    local now = tick()
    if now - lastAtk < 1 / math.max(C.cps, 1) then return end
    lastAtk = now
    local ch = LP.Character
    if not ch then return end
    local tool = ch:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
end

local function chase(p)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not tr then return end
        local diff = tr.Position - root.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        local d = flat.Magnitude

        if C.follow then
            if not savedSpd then savedSpd = hum.WalkSpeed end
            hum.WalkSpeed = C.speed
            if d > C.atk * 0.8 then
                hum:Move(flat.Unit, false)
                if diff.Y > 3.5 and hum.FloorMaterial ~= Enum.Material.Air then hum.Jump = true end
            else
                hum:Move(Vector3.zero, false)
            end
        else
            hum:Move(Vector3.zero, false)
        end

        if d <= C.atk then swing() end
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
    -- ESP
    pcall(function()
        if C.esp then
            local lpRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local myPos = lpRoot and lpRoot.Position or Cam.CFrame.Position
            for p, e in pairs(esp) do
                local ch = p.Character
                local head = ch and ch:FindFirstChild("Head")
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if head and root and hum and hum.Health > 0 then
                    local top, ok1 = Cam:WorldToViewportPoint(head.Position + Vector3.new(0, 1.4, 0))
                    local bot, ok2 = Cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                    if ok1 and ok2 then
                        local h = math.abs(bot.Y - top.Y)
                        local w = h * 0.55
                        e.box.Size = UDim2.new(0, w, 0, h)
                        e.box.Position = UDim2.new(0, top.X - w / 2, 0, top.Y)
                        e.box.Visible = true

                        local r = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        e.hpFill.Size = UDim2.new(1, 0, r, 0)
                        e.hpFill.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - r)), math.floor(220 * r), 50)

                        e.top.Text = string.format("%s [%d/%d]", p.Name, math.floor(hum.Health), math.floor(hum.MaxHealth))
                        e.top.TextColor3 = (target == p) and Color3.fromRGB(255, 230, 60) or Color3.new(1, 1, 1)
                        e.st.Color = (target == p) and Color3.fromRGB(255, 230, 50) or Color3.fromRGB(255, 80, 80)
                        e.dist.Text = string.format("%dm", math.floor((root.Position - myPos).Magnitude))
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
        scriptable(false); restore(); ctrls(false)
        target = nil
        fov.Visible = false
        dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
        status.Text = "IDLE"
        tgtLbl.Text = "target: none"
        return
    end

    scriptable(true); ctrls(true)

    pcall(function()
        if target then
            local ok = valid(target)
            if ok then
                local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                local tp = partOf(target.Character, C.part)
                if not r or not tp or (tp.Position - r.Position).Magnitude > C.range then ok = false end
            end
            if not ok then target = nil end
        end
        if not target then
            local p = findTarget()
            if p then target = p end
        end
        if target then
            local part = partOf(target.Character, C.part)
            if part then
                aimBody(part.Position)
                chase(target)
            end
        end
    end)

    fov.Visible = true
    dot.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
    status.Text = "AURA ON"
    tgtLbl.Text = "target: " .. (target and target.Name or "none")
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.V then
        C.on = not C.on
        if not C.on then
            target = nil
            scriptable(false); restore(); ctrls(false)
        end
        print("[olliE] Aura:", C.on and "ON" or "OFF")
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = WS.CurrentCamera
end)

print("[olliE] Aura v31 loaded. V = aura, Tab = GUI")

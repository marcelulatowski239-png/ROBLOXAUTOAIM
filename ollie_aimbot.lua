print("V35 START")
local P = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local VU = game:GetService("VirtualUser")
local LP = P.LocalPlayer
local Cam = WS.CurrentCamera

pcall(function() RS:UnbindFromRenderStep("olliE_Aura") end)
pcall(function() RS:UnbindFromRenderStep("olliE_KillAuraLoop") end)
pcall(function() RS:UnbindFromRenderStep("olliE_AimbotLoop") end)

local pg = LP:WaitForChild("PlayerGui")
for _, c in ipairs(pg:GetChildren()) do
    if c.Name:lower():find("olli") or c.Name:lower():find("aura") then
        pcall(function() c:Destroy() end)
    end
end

local C = { on = false, range = 160, atk = 14, cps = 9, follow = true, speed = 32 }
local tgt, lastAtk, ctrlOff, spd, oldCam = nil, 0, false, nil, nil

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_v35"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = pg

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 200, 0, 120)
panel.Position = UDim2.new(0, 20, 0, 80)
panel.BackgroundColor3 = Color3.fromRGB(250, 250, 252)
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.Parent = gui
local pc = Instance.new("UICorner")
pc.CornerRadius = UDim.new(0, 10)
pc.Parent = panel
local ps = Instance.new("UIStroke")
ps.Color = Color3.fromRGB(200, 35, 45)
ps.Thickness = 2
ps.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 24)
title.Position = UDim2.new(0, 8, 0, 6)
title.BackgroundTransparency = 1
title.Text = "🎄 olliE KILL AURA v35"
title.TextColor3 = Color3.fromRGB(180, 25, 35)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local stLbl = Instance.new("TextLabel")
stLbl.Size = UDim2.new(1, -16, 0, 18)
stLbl.Position = UDim2.new(0, 8, 0, 32)
stLbl.BackgroundTransparency = 1
stLbl.Text = "IDLE | V = aura | Tab = gui"
stLbl.TextColor3 = Color3.fromRGB(100, 110, 130)
stLbl.Font = Enum.Font.Gotham
stLbl.TextSize = 11
stLbl.TextXAlignment = Enum.TextXAlignment.Left
stLbl.Parent = panel

local tgtLbl = Instance.new("TextLabel")
tgtLbl.Size = UDim2.new(1, -16, 0, 18)
tgtLbl.Position = UDim2.new(0, 8, 0, 50)
tgtLbl.BackgroundTransparency = 1
tgtLbl.Text = "target: none"
tgtLbl.TextColor3 = Color3.fromRGB(140, 140, 160)
tgtLbl.Font = Enum.Font.GothamBold
tgtLbl.TextSize = 11
tgtLbl.TextXAlignment = Enum.TextXAlignment.Left
tgtLbl.Parent = panel

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -16, 0, 18)
info.Position = UDim2.new(0, 8, 0, 68)
info.BackgroundTransparency = 1
info.Text = "Range 160 | Atk 14 | CPS 9"
info.TextColor3 = Color3.fromRGB(140, 140, 160)
info.Font = Enum.Font.Gotham
info.TextSize = 10
info.TextXAlignment = Enum.TextXAlignment.Left
info.Parent = panel

-- ESP
local esp = {}
local function mk(p)
    if p == LP then return end
    local b = Instance.new("Frame")
    b.BackgroundTransparency = 1
    b.Visible = false
    b.Parent = gui
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255, 70, 70)
    s.Thickness = 2
    s.Parent = b
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 170, 0, 15)
    lbl.Position = UDim2.new(0, -85, 0, -17)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0.15
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.Parent = b
    local hb = Instance.new("Frame")
    hb.Size = UDim2.new(0, 3, 1, 0)
    hb.Position = UDim2.new(-1, -5, 0, 0)
    hb.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    hb.BorderSizePixel = 0
    hb.Parent = b
    local hf = Instance.new("Frame")
    hf.Size = UDim2.new(1, 0, 1, 0)
    hf.Position = UDim2.new(0, 0, 1, 0)
    hf.AnchorPoint = Vector2.new(0, 1)
    hf.BackgroundColor3 = Color3.fromRGB(0, 230, 90)
    hf.BorderSizePixel = 0
    hf.Parent = hb
    esp[p] = { box = b, st = s, lbl = lbl, hf = hf }
end

for _, p in ipairs(P:GetPlayers()) do mk(p) end
P.PlayerAdded:Connect(mk)
P.PlayerRemoving:Connect(function(p)
    if esp[p] then esp[p].box:Destroy(); esp[p] = nil end
end)

local function rootOf(p)
    return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end

local function aimPart(p)
    local c = p.Character
    if not c then return nil end
    return c:FindFirstChild("UpperTorso") or c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Head")
end

local function valid(p)
    if p == LP then return false end
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function los(from, p, part)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character, p.Character }
    return WS:Raycast(from, part.Position - from, rp) == nil
end

local function pick()
    local mr = rootOf(LP)
    local mh = LP.Character and LP.Character:FindFirstChild("Head")
    local orig = mr and mr.Position or Cam.CFrame.Position
    local eye = mh and mh.Position or orig
    local sc = Cam.ViewportSize / 2
    local best, bs = nil, math.huge
    for _, p in ipairs(P:GetPlayers()) do
        if valid(p) then
            local part = aimPart(p)
            if part then
                local d = (part.Position - orig).Magnitude
                if d >= 1 and d <= C.range then
                    local sp, on = Cam:WorldToViewportPoint(part.Position)
                    local cd = on and math.sqrt((sp.X - sc.X)^2 + (sp.Y - sc.Y)^2) or 9999
                    local score = d * 0.5 + cd * 1.5 + (los(eye, p, part) and 0 or 350) + (on and 0 or 200)
                    if score < bs then bs = score; best = p end
                end
            end
        end
    end
    return best
end

local function setCam(on)
    pcall(function()
        if on then
            if Cam.CameraType ~= Enum.CameraType.Scriptable then
                oldCam = Cam.CameraType
                Cam.CameraType = Enum.CameraType.Scriptable
            end
        elseif oldCam and Cam.CameraType == Enum.CameraType.Scriptable then
            Cam.CameraType = oldCam
            oldCam = nil
        end
    end)
end

local function setCtrl(off)
    if off == ctrlOff then return end
    ctrlOff = off
    pcall(function()
        local pm = require(LP.PlayerScripts:FindFirstChild("PlayerModule"))
        local c = pm:GetControls()
        if off then c:Disable() else c:Enable() end
    end)
end

local function lockOn(part)
    pcall(function() Cam.CFrame = CFrame.lookAt(Cam.CFrame.Position, part.Position) end)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local head = ch:FindFirstChild("Head")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if root then
            local dir = part.Position - root.Position
            local flat = Vector3.new(dir.X, 0, dir.Z)
            if flat.Magnitude > 0.001 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
            end
            if hum then hum.AutoRotate = false end
        end
        if head and head:FindFirstChild("Neck") then
            local dir = part.Position - head.Position
            local yaw = math.atan2(-dir.X, -dir.Z)
            local pitch = math.asin(math.clamp(dir.Unit.Y, -1, 1))
            head.Neck.C0 = CFrame.new(0, 0.8, 0) * CFrame.Angles(pitch, yaw, 0)
        end
    end)
end

local function swing(part, dist)
    if dist > C.atk then return end
    local to = (part.Position - Cam.CFrame.Position).Unit
    if Cam.CFrame.LookVector:Dot(to) < 0.985 then return end
    local now = tick()
    if now - lastAtk < 1 / math.max(C.cps, 1) then return end
    lastAtk = now
    local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
    pcall(function()
        local sp, on = Cam:WorldToViewportPoint(part.Position)
        if on then VU:CaptureController(); VU:ClickButton1(Vector2.new(sp.X, sp.Y)) end
    end)
end

local function chase(p)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local tr = rootOf(p)
        if not root or not hum or not tr then return end
        local diff = tr.Position - root.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        local d = flat.Magnitude
        if C.follow then
            if not spd then spd = hum.WalkSpeed end
            hum.WalkSpeed = C.speed
            if d > C.atk * 0.85 then
                hum:Move(flat.Unit, false)
                if diff.Y > 3.2 and hum.FloorMaterial ~= Enum.Material.Air then hum.Jump = true end
            else
                hum:Move(Vector3.zero, false)
            end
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
                if spd then hum.WalkSpeed = spd; spd = nil end
            end
            if head and head:FindFirstChild("Neck") then head.Neck.C0 = CFrame.new(0, 0.8, 0) end
        end
    end)
end

RS:BindToRenderStep("olliE_Aura", Enum.RenderPriority.Camera.Value + 1, function()
    pcall(function()
        local mr = rootOf(LP)
        local myPos = mr and mr.Position or Cam.CFrame.Position
        for p, e in pairs(esp) do
            local ch = p.Character
            local hd = ch and ch:FindFirstChild("Head")
            local rt = ch and ch:FindFirstChild("HumanoidRootPart")
            local hm = ch and ch:FindFirstChildOfClass("Humanoid")
            if hd and rt and hm and hm.Health > 0 then
                local t, ok1 = Cam:WorldToViewportPoint(hd.Position + Vector3.new(0, 0.55, 0))
                local b, ok2 = Cam:WorldToViewportPoint(rt.Position - Vector3.new(0, 2.9, 0))
                if ok1 and ok2 and b.Y > t.Y then
                    local h = b.Y - t.Y
                    local w = h * 0.58
                    e.box.Size = UDim2.new(0, w, 0, h)
                    e.box.Position = UDim2.new(0, t.X - w / 2, 0, t.Y)
                    e.box.Visible = true
                    local r = math.clamp(hm.Health / math.max(hm.MaxHealth, 1), 0, 1)
                    e.hf.Size = UDim2.new(1, 0, r, 0)
                    e.hf.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - r)), math.floor(230 * r), 40)
                    e.lbl.Text = string.format("%s [%d/%d] %dm", p.Name, math.floor(hm.Health), math.floor(hm.MaxHealth), math.floor((rt.Position - myPos).Magnitude))
                    e.lbl.TextColor3 = (tgt == p) and Color3.fromRGB(255, 235, 50) or Color3.new(1, 1, 1)
                    e.st.Color = (tgt == p) and Color3.fromRGB(255, 235, 50) or Color3.fromRGB(255, 70, 70)
                else
                    e.box.Visible = false
                end
            else
                e.box.Visible = false
            end
        end
    end)

    if not C.on then
        setCam(false); restore(); setCtrl(false)
        tgt = nil
        stLbl.Text = "IDLE | V = aura | Tab = gui"
        tgtLbl.Text = "target: none"
        return
    end

    setCam(true); setCtrl(true)
    pcall(function()
        if tgt and (not valid(tgt) or not aimPart(tgt)) then tgt = nil end
        if not tgt then tgt = pick() end
        if tgt then
            local part = aimPart(tgt)
            local mr = rootOf(LP)
            if part and mr then
                lockOn(part)
                local d = (part.Position - mr.Position).Magnitude
                swing(part, d)
                chase(tgt)
            end
        end
    end)
    stLbl.Text = "AURA ON | V = off"
    tgtLbl.Text = "target: " .. (tgt and tgt.Name or "none")
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.V then
        C.on = not C.on
        if not C.on then
            tgt = nil
            setCam(false); restore(); setCtrl(false)
        end
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Cam = WS.CurrentCamera end)
print("V35 LOADED OK")

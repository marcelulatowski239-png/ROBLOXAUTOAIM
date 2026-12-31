print("V37 START")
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
    local n = c.Name:lower()
    if n:find("olli") or n:find("aura") then
        pcall(function() c:Destroy() end)
    end
end

local C = { on = false, range = 160, atk = 16, cps = 10, follow = true, speed = 34 }
local tgt, lastAtk, ctrlOff, spd, oldCam = nil, 0, false, nil, nil

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_v37"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = pg

-- New Year 2026 panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 230, 0, 150)
panel.Position = UDim2.new(0.5, -115, 0.5, -75)
panel.BackgroundColor3 = Color3.fromRGB(14, 14, 22)
panel.BackgroundTransparency = 0.04
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.Parent = gui
local pc = Instance.new("UICorner")
pc.CornerRadius = UDim.new(0, 14)
pc.Parent = panel
local ps = Instance.new("UIStroke")
ps.Color = Color3.fromRGB(255, 200, 60)
ps.Thickness = 2
ps.Transparency = 0.1
ps.Parent = panel

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 16, 30)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(35, 25, 60)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(55, 35, 75)),
}
grad.Rotation = 90
grad.Parent = panel

-- Gold top firework strip
local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 6)
bar.BackgroundColor3 = Color3.fromRGB(255, 200, 60)
bar.BorderSizePixel = 0
bar.Parent = panel
local bc = Instance.new("UICorner")
bc.CornerRadius = UDim.new(0, 8)
bc.Parent = bar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.new(0, 10, 0, 10)
title.BackgroundTransparency = 1
title.Text = "🎆  olliE KILL AURA  |  2026  🎆"
title.TextColor3 = Color3.fromRGB(255, 215, 80)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = panel

local stLbl = Instance.new("TextLabel")
stLbl.Size = UDim2.new(1, -20, 0, 18)
stLbl.Position = UDim2.new(0, 10, 0, 42)
stLbl.BackgroundTransparency = 1
stLbl.Text = "IDLE | V = aura | Tab = gui"
stLbl.TextColor3 = Color3.fromRGB(180, 180, 210)
stLbl.Font = Enum.Font.GothamBold
stLbl.TextSize = 11
stLbl.Parent = panel

local tgtLbl = Instance.new("TextLabel")
tgtLbl.Size = UDim2.new(1, -20, 0, 18)
tgtLbl.Position = UDim2.new(0, 10, 0, 62)
tgtLbl.BackgroundTransparency = 1
tgtLbl.Text = "target: none"
tgtLbl.TextColor3 = Color3.fromRGB(255, 230, 120)
tgtLbl.Font = Enum.Font.GothamBold
tgtLbl.TextSize = 12
tgtLbl.Parent = panel

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -20, 0, 18)
info.Position = UDim2.new(0, 10, 0, 84)
info.BackgroundTransparency = 1
info.Text = "R 160  |  Atk 16  |  CPS 10  |  Follow ON"
info.TextColor3 = Color3.fromRGB(150, 150, 180)
info.Font = Enum.Font.Gotham
info.TextSize = 10
info.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 30)
hint.Position = UDim2.new(0, 10, 0, 108)
hint.BackgroundTransparency = 1
hint.Text = "🎊 HAPPY NEW YEAR 2026 🎊"
hint.TextColor3 = Color3.fromRGB(255, 190, 60)
hint.Font = Enum.Font.GothamBold
hint.TextSize = 12
hint.TextXAlignment = Enum.TextXAlignment.Center
hint.Parent = panel

-- Small firework dots on the panel
for i = 1, 6 do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 4, 0, 4)
    dot.Position = UDim2.new(0, 14 + i * 34, 0, 140)
    dot.BackgroundColor3 = Color3.fromHSV((i * 0.15) % 1, 0.7, 1)
    dot.BorderSizePixel = 0
    dot.Parent = panel
    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(1, 0)
    dc.Parent = dot
end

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
    return c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Head")
end

local function valid(p)
    if p == LP then return false end
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function pick()
    local mr = rootOf(LP)
    local orig = mr and mr.Position or Cam.CFrame.Position
    local sc = Cam.ViewportSize / 2
    local best, bs = nil, math.huge
    for _, p in ipairs(P:GetPlayers()) do
        if valid(p) then
            local part = aimPart(p)
            if part then
                local d = (part.Position - orig).Magnitude
                if d >= 1 and d <= C.range then
                    local sp, on = Cam:WorldToViewportPoint(part.Position)
                    local cd = on and math.sqrt((sp.X - sc.X)^2 + (sp.Y - sc.Y)^2) or 3000
                    local score = d * 0.4 + cd * 1.4 + (on and 0 or 500)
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

-- Aim: camera points at chest, body faces target via AutoRotate + Move
local function lockOn(part)
    pcall(function()
        Cam.CFrame = CFrame.lookAt(Cam.CFrame.Position, part.Position)
    end)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = true end
    end)
end

local function swing(part, dist)
    if dist > C.atk then return end
    local now = tick()
    if now - lastAtk < 1 / math.max(C.cps, 1) then return end
    lastAtk = now

    local ch = LP.Character
    if ch then
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then pcall(function() tool:Activate() end) end
    end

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
        local tr = rootOf(p)
        if not root or not hum or not tr then return end

        local diff = tr.Position - root.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        local d = flat.Magnitude

        if C.follow then
            if not spd then spd = hum.WalkSpeed end
            hum.WalkSpeed = C.speed

            if d > C.atk * 0.75 then
                -- Walk directly toward target; AutoRotate keeps body facing the move vector
                hum:Move(flat.Unit, false)
                if diff.Y > 3.2 and hum.FloorMaterial ~= Enum.Material.Air then
                    hum.Jump = true
                end
            else
                hum:Move(Vector3.zero, false)
                -- when close, face them directly
                if flat.Magnitude > 0.01 then
                    root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
                end
            end
        end
    end)
end

local function restore()
    pcall(function()
        local ch = LP.Character
        if ch then
            local hum = ch:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.AutoRotate = true
                if spd then hum.WalkSpeed = spd; spd = nil end
            end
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
    stLbl.Text = "AURA ON | FOLLOWING"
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
print("V37 LOADED OK")

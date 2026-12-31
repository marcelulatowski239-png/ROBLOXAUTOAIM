print("✅ V43 2027 START")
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
    if c:IsA("ScreenGui") then pcall(function() c:Destroy() end) end
end

local C = {
    on = false,
    range = 260,
    atk = 18,
    cps = 14,
    follow = true,
    speed = 38,
    jump = true,
    esp = true,
}
local tgt = nil
local lastAtk = 0
local oldSpeed = nil
local oldJump = nil
local oldCamType = nil

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_2027_v43"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = pg

-- Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 270, 0, 200)
panel.Position = UDim2.new(0.5, -135, 0, 60)
panel.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
panel.BackgroundTransparency = 0.05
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
ps.Parent = panel

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 16, 30)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(35, 25, 60)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(55, 35, 75)),
}
grad.Rotation = 90
grad.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 26)
title.Position = UDim2.new(0, 10, 0, 8)
title.BackgroundTransparency = 1
title.Text = "🎆 olliE KILL AURA 2027 🎆"
title.TextColor3 = Color3.fromRGB(255, 215, 80)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = panel

local st = Instance.new("TextLabel")
st.Size = UDim2.new(1, -20, 0, 16)
st.Position = UDim2.new(0, 10, 0, 34)
st.BackgroundTransparency = 1
st.Text = "IDLE"
st.TextColor3 = Color3.fromRGB(200, 200, 230)
st.Font = Enum.Font.GothamBold
st.TextSize = 11
st.Parent = panel

local tl = Instance.new("TextLabel")
tl.Size = UDim2.new(1, -20, 0, 16)
tl.Position = UDim2.new(0, 10, 0, 52)
tl.BackgroundTransparency = 1
tl.Text = "target: none"
tl.TextColor3 = Color3.fromRGB(255, 230, 120)
tl.Font = Enum.Font.GothamBold
tl.TextSize = 11
tl.Parent = panel

-- Button builder
local function mkBtn(text, x, y, w, h, color, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, h)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = panel
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    b.MouseButton1Click:Connect(cb)
    return b
end

local auraBtn
auraBtn = mkBtn("AURA: OFF", 12, 78, 118, 26, Color3.fromRGB(180, 40, 50), function()
    C.on = not C.on
    auraBtn.Text = C.on and "AURA: ON" or "AURA: OFF"
    auraBtn.BackgroundColor3 = C.on and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(180, 40, 50)
    if not C.on then
        tgt = nil
        pcall(function()
            local ch = LP.Character
            if ch then
                local hum = ch:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.AutoRotate = true
                    if oldSpeed then hum.WalkSpeed = oldSpeed; oldSpeed = nil end
                    if oldJump then hum.JumpPower = oldJump; oldJump = nil end
                end
            end
        end)
        if oldCamType and Cam.CameraType == Enum.CameraType.Scriptable then
            Cam.CameraType = oldCamType
            oldCamType = nil
        end
    end
end)

local followBtn
followBtn = mkBtn("FOLLOW: ON", 138, 78, 118, 26, Color3.fromRGB(0, 140, 75), function()
    C.follow = not C.follow
    followBtn.Text = "FOLLOW: " .. (C.follow and "ON" or "OFF")
    followBtn.BackgroundColor3 = C.follow and Color3.fromRGB(0, 140, 75) or Color3.fromRGB(70, 70, 90)
end)

local espBtn
espBtn = mkBtn("ESP: ON", 12, 110, 118, 26, Color3.fromRGB(0, 140, 75), function()
    C.esp = not C.esp
    espBtn.Text = "ESP: " .. (C.esp and "ON" or "OFF")
    espBtn.BackgroundColor3 = C.esp and Color3.fromRGB(0, 140, 75) or Color3.fromRGB(70, 70, 90)
end)

local cpsBtn
cpsBtn = mkBtn("CPS: 14", 138, 110, 118, 26, Color3.fromRGB(70, 70, 120), function()
    C.cps = (C.cps == 14) and 20 or 14
    cpsBtn.Text = "CPS: " .. C.cps
end)

local ny = Instance.new("TextLabel")
ny.Size = UDim2.new(1, -20, 0, 20)
ny.Position = UDim2.new(0, 10, 0, 148)
ny.BackgroundTransparency = 1
ny.Text = "🎊 HAPPY NEW YEAR 2027 🎊"
ny.TextColor3 = Color3.fromRGB(255, 190, 60)
ny.Font = Enum.Font.GothamBold
ny.TextSize = 12
ny.TextXAlignment = Enum.TextXAlignment.Center
ny.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 16)
hint.Position = UDim2.new(0, 10, 0, 172)
hint.BackgroundTransparency = 1
hint.Text = "V toggle aura  |  Tab hide panel"
hint.TextColor3 = Color3.fromRGB(150, 150, 180)
hint.Font = Enum.Font.Gotham
hint.TextSize = 10
hint.Parent = panel

-- ESP
local esp = {}

local function mkESP(p)
    if p == LP then return end
    local b = Instance.new("Frame")
    b.BackgroundTransparency = 1
    b.Visible = false
    b.Parent = gui
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255, 70, 70)
    s.Thickness = 1.8
    s.Parent = b
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 190, 0, 15)
    lbl.Position = UDim2.new(0, -95, 0, -17)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0.2
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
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

for _, p in ipairs(P:GetPlayers()) do mkESP(p) end
P.PlayerAdded:Connect(mkESP)
P.PlayerRemoving:Connect(function(p)
    if esp[p] then esp[p].box:Destroy(); esp[p] = nil end
end)

local function getRoot(p)
    return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end

local function getPart(p)
    local c = p.Character
    if not c then return nil end
    return c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Head")
end

local function isValid(p)
    if p == LP then return false end
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function pickTarget()
    local mr = getRoot(LP)
    local orig = mr and mr.Position or Cam.CFrame.Position
    local sc = Cam.ViewportSize / 2
    local best, bs = nil, math.huge
    for _, p in ipairs(P:GetPlayers()) do
        if isValid(p) then
            local part = getPart(p)
            if part then
                local d = (part.Position - orig).Magnitude
                if d >= 2 and d <= C.range then
                    local sp, ok = Cam:WorldToViewportPoint(part.Position)
                    local cd = ok and math.sqrt((sp.X - sc.X)^2 + (sp.Y - sc.Y)^2) or 3000
                    local score = d * 0.4 + cd * 1.5 + (ok and 0 or 500)
                    if score < bs then bs = score; best = p end
                end
            end
        end
    end
    return best
end

local function equipWeapon()
    local ch = LP.Character
    if not ch then return end
    if ch:FindFirstChildOfClass("Tool") then return end
    local bp = LP:FindFirstChildOfClass("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item:IsA("Tool") then
                pcall(function() ch.Humanoid:EquipTool(item) end)
                break
            end
        end
    end
end

local function swing(part, dist)
    if dist > C.atk then return end
    local now = tick()
    if now - lastAtk < 1 / C.cps then return end
    lastAtk = now

    equipWeapon()
    local ch = LP.Character
    if ch then
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then
            tool.Enabled = true
            pcall(function() tool:Activate() end)
        end
    end
    pcall(function() mouse1click() end)
    pcall(function()
        local sp, ok = Cam:WorldToViewportPoint(part.Position)
        local pos = ok and Vector2.new(sp.X, sp.Y) or Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y / 2)
        VU:CaptureController()
        VU:ClickButton1(pos)
    end)
end

local function chase(p)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local tr = getRoot(p)
        if not root or not hum or not tr then return end

        local diff = tr.Position - root.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        local d = flat.Magnitude

        if C.follow then
            if not oldSpeed then oldSpeed = hum.WalkSpeed end
            if not oldJump then oldJump = hum.JumpPower end
            hum.WalkSpeed = C.speed
            if C.jump then hum.JumpPower = 50 end

            if d > C.atk * 0.75 then
                hum:Move(flat.Unit, true)
                if C.jump and diff.Y > 2.5 and hum.FloorMaterial ~= Enum.Material.Air then
                    hum.Jump = true
                end
            else
                hum:Move(Vector3.zero, true)
            end
        end
    end)
end

RS:BindToRenderStep("olliE_Aura", Enum.RenderPriority.Camera.Value + 1, function()
    pcall(function()
        local myPos = (getRoot(LP) and getRoot(LP).Position) or Cam.CFrame.Position
        for p, e in pairs(esp) do
            local ch = p.Character
            local hd = ch and ch:FindFirstChild("Head")
            local rt = ch and ch:FindFirstChild("HumanoidRootPart")
            local hm = ch and ch:FindFirstChildOfClass("Humanoid")
            if C.esp and hd and rt and hm and hm.Health > 0 then
                local top, ok1 = Cam:WorldToViewportPoint(hd.Position + Vector3.new(0, 0.55, 0))
                local bot, ok2 = Cam:WorldToViewportPoint(rt.Position - Vector3.new(0, 2.9, 0))
                if ok1 and ok2 and bot.Y > top.Y then
                    local h = bot.Y - top.Y
                    local w = h * 0.58
                    e.box.Size = UDim2.new(0, w, 0, h)
                    e.box.Position = UDim2.new(0, top.X - w / 2, 0, top.Y)
                    e.box.Visible = true
                    local r = math.clamp(hm.Health / math.max(hm.MaxHealth, 1), 0, 1)
                    e.hf.Size = UDim2.new(1, 0, r, 0)
                    e.hf.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - r)), math.floor(230 * r), 40)
                    e.lbl.Text = string.format("%s [%d/%d] %dm", p.Name, math.floor(hm.Health), math.floor(hm.MaxHealth), math.floor((rt.Position - myPos).Magnitude))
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
        st.Text = "IDLE"
        tl.Text = "target: none"
        return
    end

    if Cam.CameraType ~= Enum.CameraType.Scriptable then
        oldCamType = Cam.CameraType
        Cam.CameraType = Enum.CameraType.Scriptable
    end

    pcall(function()
        if tgt and (not isValid(tgt) or not getPart(tgt)) then tgt = nil end
        if not tgt then tgt = pickTarget() end
        if tgt then
            local part = getPart(tgt)
            local root = getRoot(LP)
            if part and root then
                Cam.CFrame = CFrame.lookAt(Cam.CFrame.Position, part.Position)
                local d = (part.Position - root.Position).Magnitude
                swing(part, d)
                chase(tgt)
            end
        end
    end)

    st.Text = "AURA ON | FOLLOW " .. (C.follow and "ON" or "OFF")
    tl.Text = "target: " .. (tgt and tgt.Name or "none")
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.V then
        C.on = not C.on
        auraBtn.Text = C.on and "AURA: ON" or "AURA: OFF"
        auraBtn.BackgroundColor3 = C.on and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(180, 40, 50)
        if not C.on then
            tgt = nil
            pcall(function()
                local ch = LP.Character
                if ch then
                    local hum = ch:FindFirstChildOfClass("Humanoid")
                    if hum then
                        hum.AutoRotate = true
                        if oldSpeed then hum.WalkSpeed = oldSpeed; oldSpeed = nil end
                        if oldJump then hum.JumpPower = oldJump; oldJump = nil end
                    end
                end
            end)
            if oldCamType and Cam.CameraType == Enum.CameraType.Scriptable then
                Cam.CameraType = oldCamType
                oldCamType = nil
            end
        end
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = WS.CurrentCamera
end)

print("✅ V43 2027 LOADED OK")

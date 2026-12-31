print("✅ V49 2027 START")
local P = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local VU = game:GetService("VirtualUser")
local LP = P.LocalPlayer
local Cam = WS.CurrentCamera

for _, name in ipairs({"olliE_Aura","olliE_AuraLoop","olliE_KillAuraLoop","olliE_AimbotLoop"}) do
    pcall(function() RS:UnbindFromRenderStep(name) end)
end

-- release W / blur off / wipe only own guis
pcall(function()
    VU:CaptureController()
    VU:SendKeyEvent(Enum.KeyCode.W, false)
    VU:SendKeyEvent(Enum.KeyCode.Space, false)
end)
pcall(function()
    for _, c in ipairs(game:GetService("Lighting"):GetChildren()) do
        if c:IsA("BlurEffect") then c:Destroy() end
    end
end)

local pg = LP:WaitForChild("PlayerGui")
for _, c in ipairs(pg:GetChildren()) do
    if c:IsA("ScreenGui") then
        local n = c.Name:lower()
        if n:find("olli") or n:find("aura") or n:find("2027") then
            pcall(function() c:Destroy() end)
        end
    end
end

local C = { on = true, range = 250, atk = 12, cps = 4, follow = true, speed = 28, jump = true, esp = true }
local tgt = nil
local lastAtk = 0
local lastJump = 0
local wHeld = false
local oldSpd = nil
local oldJmp = nil
local ctrlDisabled = false
local useFallback = false
local stuckPos = nil
local stuckTime = 0

-- GUI 2027
local gui = Instance.new("ScreenGui")
gui.Name = "olliE_2027_v49"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = pg

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 260, 0, 168)
panel.Position = UDim2.new(0.5, -130, 0, 50)
panel.BackgroundColor3 = Color3.fromRGB(14, 14, 24)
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

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 24)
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
st.Text = "AURA ON | FOLLOW ON"
st.TextColor3 = Color3.fromRGB(0, 255, 160)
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

local function mkBtn(text, x, y, w, color, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, 26)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = panel
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    b.MouseButton1Click:Connect(cb)
    return b
end

local function extKey(code, down)
    pcall(function()
        if down then
            if keydown then keydown(code) end
        else
            if keyup then keyup(code) end
        end
    end)
end

local function pressW(down)
    if down == wHeld then return end
    wHeld = down
    pcall(function()
        VU:CaptureController()
        VU:SendKeyEvent(Enum.KeyCode.W, down)
    end)
    extKey(0x57, down)
end

local function doJump()
    local now = tick()
    if now - lastJump < 0.7 then return end
    lastJump = now
    pcall(function()
        VU:CaptureController()
        VU:SendKeyEvent(Enum.KeyCode.Space, true)
    end)
    extKey(0x20, true)
    task.delay(0.08, function()
        pcall(function() VU:SendKeyEvent(Enum.KeyCode.Space, false) end)
        extKey(0x20, false)
    end)
end

local function disableControls(dis)
    if dis == ctrlDisabled then return end
    ctrlDisabled = dis
    pcall(function()
        local psm = LP:FindFirstChild("PlayerScripts")
        if psm and psm:FindFirstChild("PlayerModule") then
            local pm = require(psm.PlayerModule)
            local ctr = pm:GetControls()
            if dis then ctr:Disable() else ctr:Enable() end
        end
    end)
end

local function restoreChar()
    pcall(function()
        local ch = LP.Character
        if ch then
            local hum = ch:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.AutoRotate = true
                if oldSpd then hum.WalkSpeed = oldSpd; oldSpd = nil end
                if oldJmp then hum.JumpPower = oldJmp; oldJmp = nil end
            end
        end
    end)
end

local function stopAll()
    pressW(false)
    disableControls(false)
    useFallback = false
    restoreChar()
end

local auraBtn
auraBtn = mkBtn("AURA: ON", 12, 76, 118, Color3.fromRGB(0, 160, 80), function()
    C.on = not C.on
    auraBtn.Text = C.on and "AURA: ON" or "AURA: OFF"
    auraBtn.BackgroundColor3 = C.on and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(180, 40, 50)
    if not C.on then tgt = nil; stopAll() end
end)

local followBtn
followBtn = mkBtn("FOLLOW: ON", 138, 76, 118, Color3.fromRGB(0, 140, 75), function()
    C.follow = not C.follow
    followBtn.Text = "FOLLOW: " .. (C.follow and "ON" or "OFF")
    followBtn.BackgroundColor3 = C.follow and Color3.fromRGB(0, 140, 75) or Color3.fromRGB(70, 70, 90)
end)

local espBtn
espBtn = mkBtn("ESP: ON", 12, 108, 118, Color3.fromRGB(0, 140, 75), function()
    C.esp = not C.esp
    espBtn.Text = "ESP: " .. (C.esp and "ON" or "OFF")
    espBtn.BackgroundColor3 = C.esp and Color3.fromRGB(0, 140, 75) or Color3.fromRGB(70, 70, 90)
end)

local cpsBtn
cpsBtn = mkBtn("CPS: 4", 138, 108, 118, Color3.fromRGB(70, 70, 120), function()
    C.cps = (C.cps == 4) and 6 or 4
    cpsBtn.Text = "CPS: " .. C.cps
end)

local ny = Instance.new("TextLabel")
ny.Size = UDim2.new(1, -20, 0, 20)
ny.Position = UDim2.new(0, 10, 0, 142)
ny.BackgroundTransparency = 1
ny.Text = "🎊 HAPPY NEW YEAR 2027 🎊"
ny.TextColor3 = Color3.fromRGB(255, 190, 60)
ny.Font = Enum.Font.GothamBold
ny.TextSize = 12
ny.TextXAlignment = Enum.TextXAlignment.Center
ny.Parent = panel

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
    return c:FindFirstChild("Head") or c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart")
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
                if d >= 1 and d <= C.range then
                    local sp, ok = Cam:WorldToViewportPoint(part.Position)
                    local cd = ok and math.sqrt((sp.X - sc.X)^2 + (sp.Y - sc.Y)^2) or 3000
                    local score = d * 0.4 + cd * 1.4 + (ok and 0 or 500)
                    if score < bs then bs = score; best = p end
                end
            end
        end
    end
    return best
end

local function attack(part, dist)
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
        local vp = Cam.ViewportSize
        local sp, ok = Cam:WorldToViewportPoint(part.Position)
        local pos = ok and Vector2.new(sp.X, sp.Y) or Vector2.new(vp.X / 2, vp.Y / 2)
        VU:CaptureController()
        VU:ClickButton1(pos)
    end)
    pcall(function() if mouse1click then mouse1click() end end)
end

local function updateChase(tgtPlayer, part, root, hum)
    local diff = part.Position - root.Position
    local flat = Vector3.new(diff.X, 0, diff.Z)
    local d = diff.Magnitude
    local flatD = flat.Magnitude
    local inRange = d <= C.atk

    if C.follow then
        if not oldSpd then oldSpd = hum.WalkSpeed end
        if not oldJmp then oldJmp = hum.JumpPower end
        hum.WalkSpeed = C.speed
        hum.AutoRotate = true

        if not inRange then
            pressW(true)
            if C.jump and diff.Y > 2.5 and hum.FloorMaterial ~= Enum.Material.Air then
                doJump()
            end
        else
            pressW(false)
        end

        -- if W simulation is blocked and we're stuck, fallback to controls disabled + Move
        local now = tick()
        if not stuckPos then stuckPos = root.Position; stuckTime = now end
        if now - stuckTime >= 0.5 then
            if wHeld and flatD > C.atk * 0.8 and (root.Position - stuckPos).Magnitude < 1 then
                useFallback = true
            end
            stuckPos = root.Position
            stuckTime = now
        end

        if useFallback and not inRange then
            disableControls(true)
            hum:Move(flat.Unit, false)
            if C.jump and diff.Y > 2.5 and hum.FloorMaterial ~= Enum.Material.Air then
                hum.Jump = true
            end
        elseif ctrlDisabled and not useFallback then
            disableControls(false)
            hum:Move(Vector3.zero, false)
        end
    else
        pressW(false)
        if ctrlDisabled then disableControls(false) end
    end

    if inRange then
        attack(part, d)
    end
end

LP.CharacterAdded:Connect(function()
    pressW(false)
    disableControls(false)
    useFallback = false
    oldSpd = nil
    oldJmp = nil
end)

RS:BindToRenderStep("olliE_Aura", Enum.RenderPriority.Camera.Value + 1, function()
    pcall(function()
        local myPos = (getRoot(LP) and getRoot(LP).Position) or Cam.CFrame.Position
        for p, e in pairs(esp) do
            local ch = p.Character
            local hd = ch and ch:FindFirstChild("Head")
            local rt = ch and ch:FindFirstChild("HumanoidRootPart")
            local hm = ch and ch:FindFirstChildOfClass("Humanoid")
            if C.esp and hd and rt and hm and hm.Health > 0 then
                local top, ok1 = Cam:WorldToViewportPoint(hd.Position + Vector3.new(0, 0.6, 0))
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
        stopAll()
        st.Text = "IDLE"
        st.TextColor3 = Color3.fromRGB(180, 180, 210)
        tl.Text = "target: none"
        return
    end

    pcall(function()
        if tgt and (not isValid(tgt) or not getPart(tgt)) then tgt = nil end
        if not tgt then tgt = pickTarget() end
        if tgt then
            local part = getPart(tgt)
            local root = getRoot(LP)
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if part and root and hum then
                Cam.CFrame = CFrame.lookAt(Cam.CFrame.Position, part.Position)
                updateChase(tgt, part, root, hum)
            end
        else
            pressW(false)
        end
    end)

    st.Text = "AURA ON | FOLLOW " .. (C.follow and "ON" or "OFF")
    st.TextColor3 = Color3.fromRGB(0, 255, 160)
    tl.Text = "target: " .. (tgt and tgt.Name or "none")
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.V then
        C.on = not C.on
        auraBtn.Text = C.on and "AURA: ON" or "AURA: OFF"
        auraBtn.BackgroundColor3 = C.on and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(180, 40, 50)
        if not C.on then tgt = nil; stopAll() end
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = WS.CurrentCamera
end)

print("✅ V49 2027 LOADED OK")

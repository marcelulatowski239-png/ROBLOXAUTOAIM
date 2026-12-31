print("✅ V53 2027 START")

local P = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local VU = game:GetService("VirtualUser")
local SG = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local LP = P.LocalPlayer
local Cam = WS.CurrentCamera

for _, n in ipairs({"olliE_Aura","olliE_AuraLoop","olliE_KillAuraLoop","olliE_AimbotLoop","olliE_Chase"}) do
    pcall(function() RS:UnbindFromRenderStep(n) end)
end

-- usuń blur i blokuj nowym
pcall(function()
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("BlurEffect") then c:Destroy() end
    end
    Lighting.ChildAdded:Connect(function(c)
        if c:IsA("BlurEffect") then
            task.defer(function()
                if c and c.Parent then pcall(function() c:Destroy() end) end
            end)
        end
    end)
end)

-- eq / pasek życia / lista graczy włączone
pcall(function()
    SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
    SG:SetCoreGuiEnabled(Enum.CoreGuiType.Health, true)
    SG:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
end)

-- usuń TYLKO nasze stare GUI
local pg = LP:WaitForChild("PlayerGui")
for _, c in ipairs(pg:GetChildren()) do
    if c:IsA("ScreenGui") then
        local n = c.Name:lower()
        if n:find("olli") or n:find("aura") or n:find("2027") then
            pcall(function() c:Destroy() end)
        end
    end
end

local C = { on = true, range = 160, atk = 10, cps = 4, follow = true, speed = 28, esp = true }
local tgt = nil
local lastAtk = 0
local lastEquip = 0
local oldSpd = nil
local ctrlOff = false

-- GUI 2027
local gui = Instance.new("ScreenGui")
gui.Name = "olliE_2027_v53"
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

local function setCtrl(off)
    if off == ctrlOff then return end
    ctrlOff = off
    pcall(function()
        local psm = LP:FindFirstChild("PlayerScripts")
        if psm then
            local pm = psm:FindFirstChild("PlayerModule")
            if pm then
                local mod = require(pm)
                local ctr = mod:GetControls()
                if off then ctr:Disable() else ctr:Enable() end
            end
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
            end
        end
    end)
end

local auraBtn
auraBtn = mkBtn("AURA: ON", 12, 76, 118, Color3.fromRGB(0, 160, 80), function()
    C.on = not C.on
    auraBtn.Text = C.on and "AURA: ON" or "AURA: OFF"
    auraBtn.BackgroundColor3 = C.on and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(180, 40, 50)
    if not C.on then
        tgt = nil
        setCtrl(false)
        restoreChar()
    end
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
    local best, bd = nil, C.range
    for _, p in ipairs(P:GetPlayers()) do
        if isValid(p) then
            local part = getPart(p)
            if part then
                local d = (part.Position - orig).Magnitude
                if d >= 1 and d <= bd then
                    bd = d
                    best = p
                end
            end
        end
    end
    return best
end

local function equipOnce()
    local ch = LP.Character
    if not ch then return end
    if ch:FindFirstChildOfClass("Tool") then return end
    local now = tick()
    if now - lastEquip < 1.5 then return end
    lastEquip = now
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

-- Prawdziwy swing w stylu Minecraft: crosshair center click + tool Activate
local function swing(part)
    equipOnce()
    local ch = LP.Character
    if ch then
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then
            pcall(function()
                tool.Enabled = true
                tool:Activate()
            end)
        end
    end
    pcall(function()
        local vp = Cam.ViewportSize
        VU:CaptureController()
        VU:ClickButton1(Vector2.new(vp.X / 2, vp.Y / 2))
    end)
    pcall(function()
        if mouse1click then mouse1click() end
    end)
end

-- Kamera przez mousemoverel (aktualizuje CameraModule -> brak snapnięcia po wyłączeniu)
local function aimCameraMousemove(part, smooth)
    local camCF = Cam.CFrame
    local toT = part.Position - camCF.Position
    if toT.Magnitude < 0.2 then return end
    local dir = toT.Unit
    local rx = dir:Dot(camCF.RightVector)
    local uy = dir:Dot(camCF.UpVector)
    local fw = dir:Dot(camCF.LookVector)

    if fw > 0.995 then return end

    local k = 900 * smooth
    pcall(function()
        mousemoverel(rx * k, -uy * k)
    end)
end

-- Chodzenie i obrót całego ciała przez Humanoid (z wyłączonym PlayerModule)
local function bodyChase(part, dt)
    pcall(function()
        local ch = LP.Character
        if not ch then return end
        local root = ch:FindFirstChild("HumanoidRootPart")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end

        local diff = part.Position - root.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        local d = flat.Magnitude
        if d < 0.05 then return end
        local dir = flat.Unit

        if not oldSpd then oldSpd = hum.WalkSpeed end
        hum.WalkSpeed = C.speed
        hum.AutoRotate = true

        if C.follow and d > C.atk * 0.65 then
            hum:Move(dir, false)
            if diff.Y > 2.5 and hum.FloorMaterial ~= Enum.Material.Air then
                hum.Jump = true
            end
        else
            hum:Move(Vector3.zero, false)
            -- gdy blisko, obróć korpus w stronę celu (AutoRotate nie kręci przy Move=0)
            pcall(function()
                root.CFrame = CFrame.lookAt(root.Position, Vector3.new(part.Position.X, root.Position.Y, part.Position.Z))
            end)
        end
    end)
end

-- RenderStep: ESP + wybór celu + celowanie kamerą
RS:BindToRenderStep("olliE_Aura", Enum.RenderPriority.Camera.Value + 1, function(dt)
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
            if part then
                aimCameraMousemove(part, 0.45)
            end
        end
    end)

    st.Text = "AURA ON | FOLLOW " .. (C.follow and "ON" or "OFF")
    st.TextColor3 = Color3.fromRGB(0, 255, 160)
    tl.Text = "target: " .. (tgt and tgt.Name or "none")
end)

-- Stepped: chodzenie całego ciała i bicie (po PlayerModule)
RS.Stepped:Connect(function(dt)
    if not C.on then
        setCtrl(false)
        return
    end
    if not tgt then
        setCtrl(false)
        return
    end
    setCtrl(true)
    local part = getPart(tgt)
    local root = getRoot(LP)
    if part and root then
        local d = (part.Position - root.Position).Magnitude
        bodyChase(part, dt)
        if d <= C.atk then
            local now = tick()
            if now - lastAtk >= 1 / math.max(C.cps, 1) then
                lastAtk = now
                swing(part)
            end
        end
    end
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.V then
        C.on = not C.on
        auraBtn.Text = C.on and "AURA: ON" or "AURA: OFF"
        auraBtn.BackgroundColor3 = C.on and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(180, 40, 50)
        if not C.on then
            tgt = nil
            setCtrl(false)
            restoreChar()
        end
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = WS.CurrentCamera
end)

print("✅ V53 2027 LOADED OK")

print("✅ V41 2027 START")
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
    if c:IsA("ScreenGui") then
        pcall(function() c:Destroy() end)
    end
end

local on = false
local tgt = nil
local lastAtk = 0
local oldCam = nil
local spd = nil
local ctrlOff = false
local RANGE = 500
local ATK = 16
local CPS = 12

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_NewYear_2027_v41"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = pg

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 260, 0, 130)
panel.Position = UDim2.new(0.5, -130, 0.5, -65)
panel.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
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
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.new(0, 10, 0, 8)
title.BackgroundTransparency = 1
title.Text = "🎆 olliE KILL AURA 2027 v41 🎆"
title.TextColor3 = Color3.fromRGB(255, 215, 80)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = panel

local st = Instance.new("TextLabel")
st.Size = UDim2.new(1, -20, 0, 20)
st.Position = UDim2.new(0, 10, 0, 38)
st.BackgroundTransparency = 1
st.Text = "IDLE | V = aura | Tab = gui"
st.TextColor3 = Color3.fromRGB(200, 200, 230)
st.Font = Enum.Font.GothamBold
st.TextSize = 12
st.Parent = panel

local tl = Instance.new("TextLabel")
tl.Size = UDim2.new(1, -20, 0, 20)
tl.Position = UDim2.new(0, 10, 0, 60)
tl.BackgroundTransparency = 1
tl.Text = "target: none"
tl.TextColor3 = Color3.fromRGB(255, 230, 120)
tl.Font = Enum.Font.GothamBold
tl.TextSize = 12
tl.Parent = panel

local ny = Instance.new("TextLabel")
ny.Size = UDim2.new(1, -20, 0, 22)
ny.Position = UDim2.new(0, 10, 0, 94)
ny.BackgroundTransparency = 1
ny.Text = "🎊 HAPPY NEW YEAR 2027 🎊"
ny.TextColor3 = Color3.fromRGB(255, 190, 60)
ny.Font = Enum.Font.GothamBold
ny.TextSize = 12
ny.TextXAlignment = Enum.TextXAlignment.Center
ny.Parent = panel

local esp = {}

local function mkESP(p)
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
    lbl.Size = UDim2.new(1, 190, 0, 15)
    lbl.Position = UDim2.new(0, -95, 0, -17)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency = 0.2
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.Parent = b
    esp[p] = { box = b, st = s, lbl = lbl }
end

for _, p in ipairs(P:GetPlayers()) do mkESP(p) end
P.PlayerAdded:Connect(mkESP)
P.PlayerRemoving:Connect(function(p)
    if esp[p] then esp[p].box:Destroy(); esp[p] = nil end
end)

local function getAim(p)
    local c = p.Character
    if not c then return nil end
    return c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Head")
end

local function getRoot(p)
    return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end

local function valid(p)
    if p == LP then return false end
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function pick()
    local mr = getRoot(LP)
    local orig = mr and mr.Position or Cam.CFrame.Position
    local sc = Cam.ViewportSize / 2
    local best, bs = nil, math.huge
    for _, p in ipairs(P:GetPlayers()) do
        if valid(p) then
            local part = getAim(p)
            if part then
                local d = (part.Position - orig).Magnitude
                if d >= 1 and d <= RANGE then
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

local function setCam(flag)
    pcall(function()
        if flag then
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

local function equipSword()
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

local function lock(part)
    pcall(function()
        Cam.CFrame = CFrame.lookAt(Cam.CFrame.Position, part.Position)
    end)
end

local function hit(part, d)
    if d > ATK then return end
    local now = tick()
    if now - lastAtk < 1 / CPS then return end
    lastAtk = now

    equipSword()
    local ch = LP.Character
    if ch then
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then
            tool.Enabled = true
            pcall(function() tool:Activate() end)
        end
    end

    pcall(function()
        local sp, ok = Cam:WorldToViewportPoint(part.Position)
        local pos = ok and Vector2.new(sp.X, sp.Y) or Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y / 2)
        VU:CaptureController()
        VU:ClickButton1(pos)
    end)
end

local function follow(p)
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

        if not spd then spd = hum.WalkSpeed end
        hum.WalkSpeed = 45

        if d > ATK * 0.8 then
            hum:Move(flat.Unit, false)
            if diff.Y > 3 and hum.FloorMaterial ~= Enum.Material.Air then
                hum.Jump = true
            end
            -- face target while chasing too
            root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
        else
            hum:Move(Vector3.zero, false)
            if flat.Magnitude > 0.01 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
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
        local myPos = (getRoot(LP) and getRoot(LP).Position) or Cam.CFrame.Position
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

    if not on then
        setCam(false); restore(); setCtrl(false)
        tgt = nil
        st.Text = "IDLE | V = aura | Tab = gui"
        tl.Text = "target: none"
        return
    end

    setCam(true)
    setCtrl(true)
    pcall(function()
        if tgt and (not valid(tgt) or not getAim(tgt)) then tgt = nil end
        if not tgt then tgt = pick() end
        if tgt then
            local part = getAim(tgt)
            local root = getRoot(LP)
            if part and root then
                lock(part)
                local d = (part.Position - root.Position).Magnitude
                hit(part, d)
                follow(tgt)
            end
        end
    end)
    st.Text = "AURA ON | FOLLOWING"
    tl.Text = "target: " .. (tgt and tgt.Name or "none")
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.V then
        on = not on
        if not on then
            tgt = nil
            setCam(false); restore(); setCtrl(false)
        end
        print("[olliE] Aura:", on and "ON" or "OFF")
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = WS.CurrentCamera
end)

print("✅ V41 2027 LOADED OK")

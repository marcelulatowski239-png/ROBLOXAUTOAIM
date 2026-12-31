-- olliE Aura 2027 v42 — natywny movement, zero psucia plecaka, auto-hit i chase
print("V42 LOADED")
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

local pg = LP:WaitForChild("PlayerGui")
for _, c in ipairs(pg:GetChildren()) do
    if c:IsA("ScreenGui") then pcall(function() c:Destroy() end) end
end

local C = {
    on = true,
    range = 260,
    atk = 16,
    cps = 12,
    follow = true,
    speed = 34,
    jump = true,
    teamCheck = false,
    esp = true,
    part = "Head",
}
local tgt = nil
local lastAtk = 0
local oldSpeed = nil
local oldJump = nil
local oldCamType = nil

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_2027_v42"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = pg

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 250, 0, 120)
panel.Position = UDim2.new(0.5, -125, 0, 65)
panel.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.Parent = gui

local pc = Instance.new("UICorner")
pc.CornerRadius = UDim.new(0, 12)
pc.Parent = panel

local ps = Instance.new("UIStroke")
ps.Color = Color3.fromRGB(255, 200, 60)
ps.Thickness = 2
ps.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 24)
title.Position = UDim2.new(0, 8, 0, 8)
title.BackgroundTransparency = 1
title.Text = "🎆 olliE AURA 2027 v42 🎆"
title.TextColor3 = Color3.fromRGB(255, 215, 80)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = panel

local st = Instance.new("TextLabel")
st.Size = UDim2.new(1, -16, 0, 18)
st.Position = UDim2.new(0, 8, 0, 34)
st.BackgroundTransparency = 1
st.Text = "AURA ON | Z off | X follow | C esp | V hit"
st.TextColor3 = Color3.fromRGB(190, 190, 220)
st.Font = Enum.Font.GothamBold
st.TextSize = 10
st.Parent = panel

local tl = Instance.new("TextLabel")
tl.Size = UDim2.new(1, -16, 0, 18)
tl.Position = UDim2.new(0, 8, 0, 54)
tl.BackgroundTransparency = 1
tl.Text = "target: none"
tl.TextColor3 = Color3.fromRGB(255, 230, 120)
tl.Font = Enum.Font.GothamBold
tl.TextSize = 11
tl.Parent = panel

local ny = Instance.new("TextLabel")
ny.Size = UDim2.new(1, -16, 0, 20)
ny.Position = UDim2.new(0, 8, 0, 86)
ny.BackgroundTransparency = 1
ny.Text = "🎊 HAPPY NEW YEAR 2027 🎊"
ny.TextColor3 = Color3.fromRGB(255, 190, 60)
ny.Font = Enum.Font.GothamBold
ny.TextSize = 11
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
    s.Thickness = 1.8
    s.Parent = b
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 180, 0, 15)
    lbl.Position = UDim2.new(0, -90, 0, -17)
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

for _, p in ipairs(Players:GetPlayers()) do mkESP(p) end
Players.PlayerAdded:Connect(mkESP)
Players.PlayerRemoving:Connect(function(p)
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
    if not h or h.Health <= 0 then return false end
    if C.teamCheck and LP.Team and p.Team == LP.Team then return false end
    return true
end

local function pickTarget()
    local mr = getRoot(LP)
    local orig = mr and mr.Position or Cam.CFrame.Position
    local sc = Cam.ViewportSize / 2
    local best, bs = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if isValid(p) then
            local part = getPart(p)
            if part then
                local d = (part.Position - orig).Magnitude
                if d >= 2 and d <= C.range then
                    local sp, ok = Cam:WorldToViewportPoint(part.Position)
                    local cd = ok and math.sqrt((sp.X - sc.X)^2 + (sp.Y - sc.Y)^2) or 3000
                    local score = d * 0.4 + cd * 1.5 + (ok and 0 or 500)
                    if score < bs then
                        bs = score
                        best = p
                    end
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

            if d > C.atk * 0.7 then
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

local function aimCam(part)
    pcall(function()
        Cam.CFrame = CFrame.lookAt(Cam.CFrame.Position, part.Position)
    end)
end

local function restoreAll()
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
end

RunService:BindToRenderStep("olliE_Aura", Enum.RenderPriority.Camera.Value + 1, function()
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
        if oldCamType and Cam.CameraType == Enum.CameraType.Scriptable then
            Cam.CameraType = oldCamType
            oldCamType = nil
        end
        restoreAll()
        tgt = nil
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
                aimCam(part)
                local d = (part.Position - root.Position).Magnitude
                swing(part, d)
                chase(tgt)
            end
        end
    end)

    st.Text = string.format("AURA %s | Z:%s X:%s C:%s V:%s",
        C.on and "ON" or "OFF",
        C.on and "ON" or "OFF",
        C.follow and "ON" or "OFF",
        C.esp and "ON" or "OFF",
        C.cps >= 10 and "FAST" or "SLOW")
    tl.Text = "target: " .. (tgt and tgt.Name or "none")
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.Z then
        C.on = not C.on
        if not C.on then
            tgt = nil
            restoreAll()
            if oldCamType and Cam.CameraType == Enum.CameraType.Scriptable then
                Cam.CameraType = oldCamType
                oldCamType = nil
            end
        end
    elseif inp.KeyCode == Enum.KeyCode.X then
        C.follow = not C.follow
    elseif inp.KeyCode == Enum.KeyCode.C then
        C.esp = not C.esp
    elseif inp.KeyCode == Enum.KeyCode.V then
        C.cps = (C.cps == 12) and 20 or 12
    elseif inp.KeyCode == Enum.KeyCode.Tab then
        gui.Enabled = not gui.Enabled
    end
end)

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = WS.CurrentCamera
end)

print("V42 READY")

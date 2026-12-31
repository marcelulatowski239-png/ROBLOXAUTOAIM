-- olliE Roblox Kill Aura v30 — HP-over-head ESP, smart targeting, clean swing
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

pcall(function() RunService:UnbindFromRenderStep("olliE_KillAuraLoop") end)
pcall(function() RunService:UnbindFromRenderStep("olliE_AimbotLoop") end)

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

pcall(function()
    local gp = LocalPlayer:WaitForChild("PlayerGui")
    for _, c in ipairs(gp:GetChildren()) do
        if c.Name:match("^olliE_") then c:Destroy() end
    end
end)
pcall(function()
    local cg = game:GetService("CoreGui")
    for _, c in ipairs(cg:GetChildren()) do
        if c.Name:match("^olliE_") then c:Destroy() end
    end
end)

local CONFIG = {
    aura_active = false,
    esp_enabled = true,
    max_dist = 160,
    attack_range = 15,
    cps = 9,
    follow = true,
    walk_speed = 30,
    part = "HumanoidRootPart",
    team_check = true,
    aura_key = Enum.KeyCode.V,
    gui_key = Enum.KeyCode.Tab,
}

local PARTS = { "HumanoidRootPart", "UpperTorso", "Head" }
local part_idx = 1
local current_target = nil
local last_attack = 0
local controls_disabled = false
local saved_walkspeed = nil
local saved_cam_type = nil

local gui_parent = LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "olliE_KillAura_v30"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = gui_parent

local fovCircle = Instance.new("Frame")
fovCircle.Size = UDim2.new(0, 600, 0, 600)
fovCircle.Position = UDim2.new(0.5, -300, 0.5, -300)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Visible = false
fovCircle.Parent = gui
local fc = Instance.new("UICorner")
fc.CornerRadius = UDim.new(1, 0)
fc.Parent = fovCircle
local fs = Instance.new("UIStroke")
fs.Color = Color3.fromRGB(200, 35, 45)
fs.Thickness = 2
fs.Transparency = 0.25
fs.Parent = fovCircle

local esp = {}

local function create_esp(player)
    if player == LocalPlayer then return end
    local entry = {}
    entry.box = Instance.new("Frame")
    entry.box.BackgroundTransparency = 1
    entry.box.BorderSizePixel = 0
    entry.box.Visible = false
    entry.box.Parent = gui
    entry.stroke = Instance.new("UIStroke")
    entry.stroke.Color = Color3.fromRGB(255, 80, 80)
    entry.stroke.Thickness = 1.8
    entry.stroke.Transparency = 0.2
    entry.stroke.Parent = entry.box

    entry.hpBg = Instance.new("Frame")
    entry.hpBg.Size = UDim2.new(0, 3, 1, 0)
    entry.hpBg.Position = UDim2.new(-1, -5, 0, 0)
    entry.hpBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    entry.hpBg.BorderSizePixel = 0
    entry.hpBg.Parent = entry.box
    entry.hpFill = Instance.new("Frame")
    entry.hpFill.Size = UDim2.new(1, 0, 1, 0)
    entry.hpFill.Position = UDim2.new(0, 0, 1, 0)
    entry.hpFill.AnchorPoint = Vector2.new(0, 1)
    entry.hpFill.BackgroundColor3 = Color3.fromRGB(0, 220, 90)
    entry.hpFill.BorderSizePixel = 0
    entry.hpFill.Parent = entry.hpBg

    entry.nameHp = Instance.new("TextLabel")
    entry.nameHp.Size = UDim2.new(1, 120, 0, 16)
    entry.nameHp.Position = UDim2.new(0, -60, 0, -20)
    entry.nameHp.BackgroundTransparency = 1
    entry.nameHp.Text = player.Name
    entry.nameHp.TextColor3 = Color3.new(1, 1, 1)
    entry.nameHp.TextStrokeTransparency = 0.25
    entry.nameHp.TextStrokeColor3 = Color3.new(0, 0, 0)
    entry.nameHp.Font = Enum.Font.GothamBold
    entry.nameHp.TextSize = 12
    entry.nameHp.Parent = entry.box

    entry.distLbl = Instance.new("TextLabel")
    entry.distLbl.Size = UDim2.new(1, 120, 0, 14)
    entry.distLbl.Position = UDim2.new(0, -60, 0, 0)
    entry.distLbl.BackgroundTransparency = 1
    entry.distLbl.Text = ""
    entry.distLbl.TextColor3 = Color3.fromRGB(255, 230, 120)
    entry.distLbl.TextStrokeTransparency = 0.3
    entry.distLbl.Font = Enum.Font.GothamBold
    entry.distLbl.TextSize = 11
    entry.distLbl.Parent = entry.box

    esp[player] = entry
end

for _, p in ipairs(Players:GetPlayers()) do create_esp(p) end
Players.PlayerAdded:Connect(create_esp)
Players.PlayerRemoving:Connect(function(p)
    if esp[p] then
        esp[p].box:Destroy()
        esp[p] = nil
    end
end)

-- Panel
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 480)
main.Position = UDim2.new(0.5, -150, 0.5, -240)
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
ms.Transparency = 0.1
ms.Parent = main

local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 248, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 240, 255)),
}
bgGrad.Rotation = 90
bgGrad.Parent = main

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 8)
topBar.BackgroundColor3 = Color3.fromRGB(200, 35, 45)
topBar.BorderSizePixel = 0
topBar.Parent = main
local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(0, 8)
tc.Parent = topBar

for i = 1, 5 do
    local st = Instance.new("Frame")
    st.Size = UDim2.new(0, 16, 1, 0)
    st.Position = UDim2.new(0, i * 50 - 20, 0, 0)
    st.BackgroundColor3 = Color3.new(1, 1, 1)
    st.BorderSizePixel = 0
    st.Parent = topBar
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 0, 38)
title.Position = UDim2.new(0, 18, 0, 14)
title.BackgroundTransparency = 1
title.Text = "🎄  olliE // KILL AURA v30  🎄"
title.TextColor3 = Color3.fromRGB(180, 25, 35)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 12, 0, 12)
dot.Position = UDim2.new(1, -28, 0, 26)
dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
dot.BorderSizePixel = 0
dot.Parent = main
local dc = Instance.new("UICorner")
dc.CornerRadius = UDim.new(1, 0)
dc.Parent = dot

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -36, 0, 20)
status.Position = UDim2.new(0, 18, 0, 56)
status.BackgroundTransparency = 1
status.Text = "IDLE"
status.TextColor3 = Color3.fromRGB(120, 130, 150)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local targetLine = Instance.new("TextLabel")
targetLine.Size = UDim2.new(1, -36, 0, 18)
targetLine.Position = UDim2.new(0, 18, 0, 74)
targetLine.BackgroundTransparency = 1
targetLine.Text = "target: none"
targetLine.TextColor3 = Color3.fromRGB(140, 140, 160)
targetLine.Font = Enum.Font.Gotham
targetLine.TextSize = 12
targetLine.TextXAlignment = Enum.TextXAlignment.Left
targetLine.Parent = main

local dv = Instance.new("Frame")
dv.Size = UDim2.new(1, -36, 0, 1)
dv.Position = UDim2.new(0, 18, 0, 100)
dv.BackgroundColor3 = Color3.fromRGB(220, 190, 190)
dv.BorderSizePixel = 0
dv.Parent = main

local function make_slider(label, y, min, max, default, is_float, cb)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, 0, 0, 16)
    lbl.Position = UDim2.new(0, 18, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(120, 30, 40)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = main

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0.5, -18, 0, 16)
    val.Position = UDim2.new(0.5, 0, 0, y)
    val.BackgroundTransparency = 1
    val.Text = tostring(default)
    val.TextColor3 = Color3.fromRGB(0, 140, 70)
    val.Font = Enum.Font.GothamBold
    val.TextSize = 12
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = main

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -36, 0, 8)
    bar.Position = UDim2.new(0, 18, 0, y + 20)
    bar.BackgroundColor3 = Color3.fromRGB(230, 225, 230)
    bar.BorderSizePixel = 0
    bar.Parent = main
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(1, 0)
    bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(210, 40, 50)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local fcc = Instance.new("UICorner")
    fcc.CornerRadius = UDim.new(1, 0)
    fcc.Parent = fill

    local fg = Instance.new("UIGradient")
    fg.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 40, 50)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 180, 40)),
    }
    fg.Parent = fill

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.Position = UDim2.new(0, 0, 0, -10)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bar

    local dragging = false
    local function set_x(x)
        local abs = bar.AbsolutePosition.X
        local w = bar.AbsoluteSize.X
        if w <= 0 then return end
        local a = math.clamp((x - abs) / w, 0, 1)
        local v = min + (max - min) * a
        if is_float then v = math.floor(v * 100) / 100 else v = math.floor(v) end
        fill.Size = UDim2.new(a, 0, 1, 0)
        val.Text = tostring(v)
        cb(v)
    end

    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            set_x(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            set_x(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

make_slider("RANGE", 112, 10, 300, CONFIG.max_dist, false, function(v) CONFIG.max_dist = v end)
make_slider("ATTACK RANGE", 158, 4, 30, CONFIG.attack_range, false, function(v) CONFIG.attack_range = v end)
make_slider("CPS", 204, 2, 25, CONFIG.cps, false, function(v) CONFIG.cps = v end)
make_slider("WALKSPEED", 250, 16, 80, CONFIG.walk_speed, false, function(v) CONFIG.walk_speed = v end)

local function make_toggle(label, y, default_on, cb)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 0, 26)
    lbl.Position = UDim2.new(0, 18, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(120, 30, 40)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = main

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 44, 0, 22)
    sw.Position = UDim2.new(1, -62, 0, y + 3)
    sw.BackgroundColor3 = default_on and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(210, 200, 200)
    sw.BorderSizePixel = 0
    sw.Parent = main
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(1, 0)
    sc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default_on and UDim2.new(1, -18, 0, 3) or UDim2.new(0, 2, 0, 3)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = sw

    local state = default_on
    btn.MouseButton1Click:Connect(function()
        state = not state
        sw.BackgroundColor3 = state and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(210, 200, 200)
        knob.Position = state and UDim2.new(1, -18, 0, 3) or UDim2.new(0, 2, 0, 3)
        cb(state)
    end)
end

make_toggle("FOLLOW TARGET", 296, CONFIG.follow, function(v) CONFIG.follow = v end)
make_toggle("ESP", 326, CONFIG.esp_enabled, function(v) CONFIG.esp_enabled = v end)
make_toggle("TEAM CHECK", 356, CONFIG.team_check, function(v) CONFIG.team_check = v end)

local partBtn = Instance.new("TextButton")
partBtn.Size = UDim2.new(1, -36, 0, 26)
partBtn.Position = UDim2.new(0, 18, 0, 388)
partBtn.BackgroundColor3 = Color3.fromRGB(210, 40, 50)
partBtn.Text = "TARGET: " .. CONFIG.part
partBtn.TextColor3 = Color3.new(1, 1, 1)
partBtn.Font = Enum.Font.GothamBold
partBtn.TextSize = 12
partBtn.BorderSizePixel = 0
partBtn.Parent = main
local pbc = Instance.new("UICorner")
pbc.CornerRadius = UDim.new(0, 6)
pbc.Parent = partBtn

partBtn.MouseButton1Click:Connect(function()
    part_idx = part_idx % #PARTS + 1
    CONFIG.part = PARTS[part_idx]
    partBtn.Text = "TARGET: " .. CONFIG.part
end)

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -36, 0, 20)
footer.Position = UDim2.new(0, 18, 0, 428)
footer.BackgroundTransparency = 1
footer.Text = "❄  V  kill aura  |  TAB  gui  ❄"
footer.TextColor3 = Color3.fromRGB(160, 140, 160)
footer.Font = Enum.Font.Gotham
footer.TextSize = 11
footer.TextXAlignment = Enum.TextXAlignment.Center
footer.Parent = main

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 150, 0, 34)
openBtn.Position = UDim2.new(0, 20, 0, 20)
openBtn.BackgroundColor3 = Color3.fromRGB(250, 250, 252)
openBtn.Text = "🎄 OPEN AURA [TAB]"
openBtn.TextColor3 = Color3.fromRGB(180, 25, 35)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 12
openBtn.BorderSizePixel = 0
openBtn.Visible = false
openBtn.Parent = gui
local oc = Instance.new("UICorner")
oc.CornerRadius = UDim.new(0, 10)
oc.Parent = openBtn
local os = Instance.new("UIStroke")
os.Color = Color3.fromRGB(200, 35, 45)
os.Thickness = 1.5
os.Parent = openBtn

local function set_gui_visible(v)
    main.Visible = v
    openBtn.Visible = not v
end

openBtn.MouseButton1Click:Connect(function() set_gui_visible(true) end)

local function get_part(character, part_name)
    if not character then return nil end
    return character:FindFirstChild(part_name)
        or character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Head")
end

local function is_valid_target(player)
    if player == LocalPlayer then return false end
    local char = player.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if CONFIG.team_check and LocalPlayer.Team and player.Team == LocalPlayer.Team then
        return false
    end
    return true
end

local function has_los(from_pos, target_player, target_part)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = { LocalPlayer.Character }
    if target_player.Character then table.insert(exclude, target_player.Character) end
    params.FilterDescendantsInstances = exclude
    local dir = target_part.Position - from_pos
    local result = Workspace:Raycast(from_pos, dir, params)
    return result == nil
end

local function find_target()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local head = char and char:FindFirstChild("Head")
    local origin = root and root.Position or Camera.CFrame.Position
    local eye = head and head.Position or origin
    local screen_center = Camera.ViewportSize / 2

    local best_player, best_part, best_score = nil, nil, math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if not is_valid_target(player) then continue end
        local part = get_part(player.Character, CONFIG.part)
        if not part then continue end
        local d = (part.Position - origin).Magnitude
        if d < 1 or d > CONFIG.max_dist then continue end

        local screen_pos, on_screen = Camera:WorldToViewportPoint(part.Position)
        local center_dist = math.huge
        if on_screen then
            local dx = screen_pos.X - screen_center.X
            local dy = screen_pos.Y - screen_center.Y
            center_dist = math.sqrt(dx * dx + dy * dy)
        end

        local los = has_los(eye, player, part)

        -- Score: prefer line of sight, then close to crosshair, then close in studs
        local score = d * 0.4 + center_dist * 1.2
        if not los then score += 400 end
        if not on_screen then score += 250 end

        if score < best_score then
            best_score = score
            best_player = player
            best_part = part
        end
    end
    return best_player, best_part
end

local function set_scriptable(on)
    pcall(function()
        if on then
            if Camera.CameraType ~= Enum.CameraType.Scriptable then
                saved_cam_type = Camera.CameraType
                Camera.CameraType = Enum.CameraType.Scriptable
            end
        else
            if saved_cam_type and Camera.CameraType == Enum.CameraType.Scriptable then
                Camera.CameraType = saved_cam_type
            end
            saved_cam_type = nil
        end
    end)
end

local function set_controls_disabled(disable)
    if disable == controls_disabled then return end
    controls_disabled = disable
    pcall(function()
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        if ps and ps:FindFirstChild("PlayerModule") then
            local pm = require(ps:FindFirstChild("PlayerModule"))
            local controls = pm:GetControls()
            if disable then controls:Disable() else controls:Enable() end
        end
    end)
end

local function lock_camera_and_body(target_pos)
    pcall(function()
        local cam_pos = Camera.CFrame.Position
        local target_cf = CFrame.lookAt(cam_pos, target_pos)
        Camera.CFrame = Camera.CFrame:Lerp(target_cf, 0.65)
    end)

    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if root then
            local dir = target_pos - root.Position
            local flat = Vector3.new(dir.X, 0, dir.Z)
            if flat.Magnitude > 0.01 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
            end
            if hum then hum.AutoRotate = false end
        end
        if head and head:FindFirstChild("Neck") then
            local dir = target_pos - head.Position
            local pitch = math.asin(math.clamp(dir.Unit.Y, -1, 1)) * 0.55
            head.Neck.C0 = CFrame.new(0, 0.8, 0) * CFrame.Angles(pitch, 0, 0)
        end
    end)
end

-- Clean swing: tool:Activate only, no random mouse clicks
local function swing_once()
    local now = tick()
    if now - last_attack < (1 / math.max(CONFIG.cps, 1)) then return end
    last_attack = now

    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
end

local function chase_and_swing(target_player)
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local tr = target_player.Character and target_player.Character:FindFirstChild("HumanoidRootPart")
        if not tr then return end

        local diff = tr.Position - root.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        local dist = flat.Magnitude

        if CONFIG.follow then
            if not saved_walkspeed then saved_walkspeed = hum.WalkSpeed end
            hum.WalkSpeed = CONFIG.walk_speed
            if dist > CONFIG.attack_range * 0.8 then
                hum:Move(flat.Unit, false)
                if diff.Y > 3.5 and hum.FloorMaterial ~= Enum.Material.Air then
                    hum.Jump = true
                end
            else
                hum:Move(Vector3.zero, false)
            end
        else
            hum:Move(Vector3.zero, false)
        end

        if dist <= CONFIG.attack_range then
            swing_once()
        end
    end)
end

local function restore_character()
    pcall(function()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local head = char:FindFirstChild("Head")
            if hum then
                hum.AutoRotate = true
                if saved_walkspeed then
                    hum.WalkSpeed = saved_walkspeed
                    saved_walkspeed = nil
                end
            end
            if head and head:FindFirstChild("Neck") then
                head.Neck.C0 = CFrame.new(0, 0.8, 0)
            end
        end
    end)
end

RunService:BindToRenderStep("olliE_KillAuraLoop", Enum.RenderPriority.Camera.Value + 1, function(dt)
    -- ESP with HP + name + distance
    pcall(function()
        if CONFIG.esp_enabled then
            for player, entry in pairs(esp) do
                local char = player.Character
                local head = char and char:FindFirstChild("Head")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if head and root and hum and hum.Health > 0 then
                    local top, ok1 = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1.4, 0))
                    local bot, ok2 = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                    if ok1 and ok2 then
                        local h = math.abs(bot.Y - top.Y)
                        local w = h * 0.55
                        entry.box.Size = UDim2.new(0, w, 0, h)
                        entry.box.Position = UDim2.new(0, top.X - w / 2, 0, top.Y)
                        entry.box.Visible = true

                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        entry.hpFill.Size = UDim2.new(1, 0, ratio, 0)
                        entry.hpFill.BackgroundColor3 = Color3.fromRGB(
                            math.floor(255 * (1 - ratio)),
                            math.floor(220 * ratio),
                            50
                        )

                        entry.nameHp.Text = string.format("%s  [%d/%d]", player.Name, math.floor(hum.Health), math.floor(hum.MaxHealth))
                        if current_target == player then
                            entry.stroke.Color = Color3.fromRGB(255, 230, 50)
                            entry.stroke.Thickness = 2.5
                        else
                            entry.stroke.Color = Color3.fromRGB(255, 80, 80)
                            entry.stroke.Thickness = 1.8
                        end

                        local dist = (root.Position - (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position or Camera.CFrame.Position)).Magnitude
                        entry.distLbl.Text = string.format("%dm", math.floor(dist))
                    else
                        entry.box.Visible = false
                    end
                else
                    entry.box.Visible = false
                end
            end
        else
            for _, entry in pairs(esp) do entry.box.Visible = false end
        end
    end)

    if not CONFIG.aura_active then
        set_scriptable(false)
        restore_character()
        set_controls_disabled(false)
        current_target = nil
        fovCircle.Visible = false
        dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
        status.Text = "IDLE"
        status.TextColor3 = Color3.fromRGB(120, 130, 150)
        targetLine.Text = "target: none"
        return
    end

    set_scriptable(true)
    set_controls_disabled(true)

    pcall(function()
        if current_target then
            local ok = is_valid_target(current_target)
            if ok then
                local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local tp = get_part(current_target.Character, CONFIG.part)
                if not r or not tp or (tp.Position - r.Position).Magnitude > CONFIG.max_dist then
                    ok = false
                end
            end
            if not ok then current_target = nil end
        end

        if not current_target then
            local p = find_target()
            if p then current_target = p end
        end

        if current_target then
            local part = get_part(current_target.Character, CONFIG.part)
            if part then
                lock_camera_and_body(part.Position)
                chase_and_swing(current_target)
            end
        end
    end)

    fovCircle.Visible = true
    dot.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
    status.Text = "AURA ON"
    status.TextColor3 = Color3.fromRGB(0, 140, 70)
    targetLine.Text = "target: " .. (current_target and current_target.Name or "none")
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == CONFIG.aura_key then
        CONFIG.aura_active = not CONFIG.aura_active
        if not CONFIG.aura_active then
            current_target = nil
            set_scriptable(false)
            restore_character()
            set_controls_disabled(false)
        end
        print("[olliE] Kill Aura:", CONFIG.aura_active and "ON" or "OFF")
    elseif input.KeyCode == CONFIG.gui_key then
        local nv = not main.Visible
        set_gui_visible(nv)
        print("[olliE] GUI:", nv and "ON" or "OFF")
    end
end)

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end)

print("[olliE] Kill Aura v30 loaded. V = aura, TAB = GUI.")

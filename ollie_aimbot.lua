-- olliE Roblox Kill Aura v24 — single clean swing per cycle, reliable follow, head/body lock
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local CONFIG = {
    enabled = true,
    aura_active = false,
    esp_enabled = true,
    fov = 300,
    smooth = 0.6,
    min_dist = 1,
    max_dist = 150,
    attack_range = 14,
    cps = 10,
    follow = true,
    walk_speed = 32,
    part = "HumanoidRootPart",
    team_check = true,
    aura_key = Enum.KeyCode.V,
    gui_key = Enum.KeyCode.Tab,
}

local PARTS = { "HumanoidRootPart", "UpperTorso", "Head" }
local part_idx = 1

local current_target = nil
local current_part = nil
local saved_camera_type = nil
local last_attack = 0
local controls_disabled = false
local saved_walkspeed = nil

local gui_parent = LocalPlayer:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_KillAura_v24"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = gui_parent

local fovCircle = Instance.new("Frame")
fovCircle.Size = UDim2.new(0, CONFIG.fov * 2, 0, CONFIG.fov * 2)
fovCircle.Position = UDim2.new(0.5, -CONFIG.fov, 0.5, -CONFIG.fov)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Visible = false
fovCircle.Parent = gui
local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle
local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(200, 35, 45)
fovStroke.Thickness = 2
fovStroke.Transparency = 0.25
fovStroke.Parent = fovCircle

local esp_boxes = {}
local esp_labels = {}
local esp_healths = {}

local function create_esp(player)
    local box = Instance.new("Frame")
    box.Name = "olliE_ESP_" .. player.Name
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.Parent = gui
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255, 80, 80)
    s.Thickness = 1.5
    s.Transparency = 0.3
    s.Parent = box
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, 60, 0, 14)
    nameLbl.Position = UDim2.new(0, -30, 0, -16)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = player.Name
    nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLbl.TextStrokeTransparency = 0.4
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 11
    nameLbl.Parent = box
    local healthBg = Instance.new("Frame")
    healthBg.Size = UDim2.new(0, 3, 1, 0)
    healthBg.Position = UDim2.new(-1, -4, 0, 0)
    healthBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    healthBg.BorderSizePixel = 0
    healthBg.Parent = box
    local healthFill = Instance.new("Frame")
    healthFill.Size = UDim2.new(1, 0, 1, 0)
    healthFill.Position = UDim2.new(0, 0, 1, 0)
    healthFill.AnchorPoint = Vector2.new(0, 1)
    healthFill.BackgroundColor3 = Color3.fromRGB(0, 220, 90)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBg
    esp_boxes[player] = box
    esp_labels[player] = nameLbl
    esp_healths[player] = healthFill
end

local function remove_esp(player)
    if esp_boxes[player] then
        esp_boxes[player]:Destroy()
        esp_boxes[player] = nil
        esp_labels[player] = nil
        esp_healths[player] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then create_esp(p) end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then create_esp(p) end
end)
Players.PlayerRemoving:Connect(function(p)
    remove_esp(p)
end)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 310, 0, 560)
main.Position = UDim2.new(0.5, -155, 0.5, -280)
main.BackgroundColor3 = Color3.fromRGB(250, 250, 252)
main.BackgroundTransparency = 0.04
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 16)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(200, 35, 45)
mainStroke.Thickness = 2
mainStroke.Transparency = 0.1
mainStroke.Parent = main

local bgGradient = Instance.new("UIGradient")
bgGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 248, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 240, 255)),
}
bgGradient.Rotation = 90
bgGradient.Parent = main

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 8)
topBar.BackgroundColor3 = Color3.fromRGB(200, 35, 45)
topBar.BorderSizePixel = 0
topBar.Parent = main
local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 8)
topCorner.Parent = topBar

for i = 1, 5 do
    local stripe = Instance.new("Frame")
    stripe.Size = UDim2.new(0, 16, 1, 0)
    stripe.Position = UDim2.new(0, i * 52 - 20, 0, 0)
    stripe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    stripe.BorderSizePixel = 0
    stripe.Parent = topBar
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 0, 38)
title.Position = UDim2.new(0, 18, 0, 14)
title.BackgroundTransparency = 1
title.Text = "🎄  olliE // KILL AURA v24  🎄"
title.TextColor3 = Color3.fromRGB(180, 25, 35)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 12, 0, 12)
dot.Position = UDim2.new(1, -28, 0, 26)
dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
dot.BorderSizePixel = 0
dot.Parent = main
local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = dot

local fpsLbl = Instance.new("TextLabel")
fpsLbl.Size = UDim2.new(0, 50, 0, 14)
fpsLbl.Position = UDim2.new(1, -80, 0, 12)
fpsLbl.BackgroundTransparency = 1
fpsLbl.Text = "60 FPS"
fpsLbl.TextColor3 = Color3.fromRGB(140, 150, 170)
fpsLbl.Font = Enum.Font.Gotham
fpsLbl.TextSize = 10
fpsLbl.TextXAlignment = Enum.TextXAlignment.Right
fpsLbl.Parent = main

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

local function divider(y)
    local d = Instance.new("Frame")
    d.Size = UDim2.new(1, -36, 0, 1)
    d.Position = UDim2.new(0, 18, 0, y)
    d.BackgroundColor3 = Color3.fromRGB(220, 190, 190)
    d.BorderSizePixel = 0
    d.Parent = main
end
divider(100)

local function make_slider(label, y, min, max, default, is_float, callback)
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
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 40, 50)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 180, 40)),
    }
    fillGrad.Parent = fill

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.Position = UDim2.new(0, 0, 0, -10)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bar

    local dragging = false

    local function set_from_x(x)
        local abs = bar.AbsolutePosition.X
        local width = bar.AbsoluteSize.X
        if width <= 0 then return end
        local alpha = math.clamp((x - abs) / width, 0, 1)
        local v = min + (max - min) * alpha
        if is_float then v = math.floor(v * 100) / 100 else v = math.floor(v) end
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        val.Text = tostring(v)
        callback(v)
    end

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            set_from_x(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            set_from_x(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

make_slider("FOV", 112, 40, 700, CONFIG.fov, false, function(v)
    CONFIG.fov = v
    fovCircle.Size = UDim2.new(0, v * 2, 0, v * 2)
    fovCircle.Position = UDim2.new(0.5, -v, 0.5, -v)
end)
make_slider("SMOOTH", 158, 0.05, 1.0, CONFIG.smooth, true, function(v)
    CONFIG.smooth = v
end)
make_slider("RANGE", 204, 10, 300, CONFIG.max_dist, false, function(v)
    CONFIG.max_dist = v
end)
make_slider("ATTACK RANGE", 250, 4, 30, CONFIG.attack_range, false, function(v)
    CONFIG.attack_range = v
end)
make_slider("CPS", 296, 2, 30, CONFIG.cps, false, function(v)
    CONFIG.cps = v
end)

local function make_toggle(label, y, default_on, callback)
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
    local swc = Instance.new("UICorner")
    swc.CornerRadius = UDim.new(1, 0)
    swc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default_on and UDim2.new(1, -18, 0, 3) or UDim2.new(0, 2, 0, 3)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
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
        callback(state)
    end)
end

make_toggle("FOLLOW TARGET", 342, CONFIG.follow, function(v) CONFIG.follow = v end)
make_toggle("ESP", 372, CONFIG.esp_enabled, function(v) CONFIG.esp_enabled = v end)
make_toggle("TEAM CHECK", 402, CONFIG.team_check, function(v) CONFIG.team_check = v end)

local partBtn = Instance.new("TextButton")
partBtn.Size = UDim2.new(1, -36, 0, 26)
partBtn.Position = UDim2.new(0, 18, 0, 434)
partBtn.BackgroundColor3 = Color3.fromRGB(210, 40, 50)
partBtn.Text = "TARGET: " .. CONFIG.part
partBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
partBtn.Font = Enum.Font.GothamBold
partBtn.TextSize = 12
partBtn.BorderSizePixel = 0
partBtn.Parent = main
local pbCorner = Instance.new("UICorner")
pbCorner.CornerRadius = UDim.new(0, 6)
pbCorner.Parent = partBtn

partBtn.MouseButton1Click:Connect(function()
    part_idx = part_idx % #PARTS + 1
    CONFIG.part = PARTS[part_idx]
    partBtn.Text = "TARGET: " .. CONFIG.part
end)

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -36, 0, 20)
footer.Position = UDim2.new(0, 18, 0, 476)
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
local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 10)
openCorner.Parent = openBtn
local openStroke = Instance.new("UIStroke")
openStroke.Color = Color3.fromRGB(200, 35, 45)
openStroke.Thickness = 1.5
openStroke.Parent = openBtn

local function set_gui_visible(v)
    main.Visible = v
    openBtn.Visible = not v
end

openBtn.MouseButton1Click:Connect(function()
    set_gui_visible(true)
end)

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

local function find_target()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local origin = root and root.Position or Camera.CFrame.Position
    local best_player, best_part, best_dist = nil, nil, CONFIG.max_dist

    for _, player in ipairs(Players:GetPlayers()) do
        if not is_valid_target(player) then continue end
        local part = get_part(player.Character, CONFIG.part)
        if not part then continue end
        local d = (part.Position - origin).Magnitude
        if d < CONFIG.min_dist or d > best_dist then continue end
        best_dist = d
        best_player = player
        best_part = part
    end
    return best_player, best_part
end

local function set_scriptable(on)
    if on then
        if Camera.CameraType ~= Enum.CameraType.Scriptable then
            saved_camera_type = Camera.CameraType
            Camera.CameraType = Enum.CameraType.Scriptable
        end
    else
        if saved_camera_type and Camera.CameraType == Enum.CameraType.Scriptable then
            Camera.CameraType = saved_camera_type
        end
        saved_camera_type = nil
    end
end

local function set_controls_disabled(disable)
    if disable == controls_disabled then return end
    controls_disabled = disable
    pcall(function()
        local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
        if playerScripts then
            local playerModule = require(playerScripts:FindFirstChild("PlayerModule"))
            local controls = playerModule:GetControls()
            if disable then
                controls:Disable()
            else
                controls:Enable()
            end
        end
    end)
end

local function lock_camera_and_body(target_pos, target_player)
    local cam_pos = Camera.CFrame.Position
    local part = get_part(target_player.Character, CONFIG.part)
    local predicted = target_pos

    if part and part.AssemblyLinearVelocity.Magnitude > 2 then
        local dist = (target_pos - cam_pos).Magnitude
        local flight = math.clamp(dist / 220, 0, 0.08)
        predicted = target_pos + part.AssemblyLinearVelocity * flight
    end

    local target_cf = CFrame.lookAt(cam_pos, predicted)
    if CONFIG.smooth >= 1 then
        Camera.CFrame = target_cf
    else
        Camera.CFrame = Camera.CFrame:Lerp(target_cf, CONFIG.smooth)
    end

    local char = LocalPlayer.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if root then
            local dir = predicted - root.Position
            local flat_dir = Vector3.new(dir.X, 0, dir.Z)
            if flat_dir.Magnitude > 0.01 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + flat_dir.Unit)
            end
            if hum then
                hum.AutoRotate = false
            end
        end
        if head and head:FindFirstChild("Neck") then
            local neck = head.Neck
            local base = CFrame.new(0, 0.8, 0)
            local pitch = math.asin(math.clamp(dir.Unit.Y, -1, 1)) * 0.6
            neck.C0 = base * CFrame.Angles(pitch, 0, 0)
        end
    end
end

-- Single clean swing per cycle — no spam, no overlapping cancels
local function swing_clean()
    local now = tick()
    local interval = 1 / math.max(CONFIG.cps, 1)
    if now - last_attack < interval then return false end
    last_attack = now

    local char = LocalPlayer.Character
    if not char then return false end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        -- Primary: activate held sword once this cycle
        pcall(function() tool:Activate() end)
    end

    -- Fallback: single virtual click at screen center for games that use ClickDetector/mouse
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2))
    end)

    -- Fallback for executors with raw mouse1click
    pcall(function()
        if mouse1click then mouse1click() end
    end)

    return true
end

local function chase_and_swing(target_player, target_part)
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    local target_root = target_player.Character and target_player.Character:FindFirstChild("HumanoidRootPart")
    if not target_root then return end

    local diff = target_root.Position - root.Position
    local flat = Vector3.new(diff.X, 0, diff.Z)
    local dist = flat.Magnitude

    -- Boost walkspeed while chasing so follow actually keeps up
    if CONFIG.follow and CONFIG.walk_speed and hum.WalkSpeed < CONFIG.walk_speed then
        if not saved_walkspeed then saved_walkspeed = hum.WalkSpeed end
        hum.WalkSpeed = CONFIG.walk_speed
    end

    local in_range = dist <= CONFIG.attack_range

    if in_range then
        swing_clean()
    end

    if CONFIG.follow then
        if dist > CONFIG.attack_range * 0.75 then
            -- Drive both Move and MoveTo so the humanoid actually steps
            hum:Move(flat.Unit, false)
            if diff.Y > 3.5 and hum.FloorMaterial ~= Enum.Material.Air then
                hum.Jump = true
            end
        else
            hum:Move(Vector3.zero, false)
        end
    end
end

local function restore_character()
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
end

local fps_accum = 0
local fps_frames = 0
local last_fps_time = tick()

RunService:BindToRenderStep("olliE_KillAuraLoop", Enum.RenderPriority.Camera.Value + 1, function(dt)
    fps_accum += dt
    fps_frames += 1
    if tick() - last_fps_time >= 0.5 then
        fpsLbl.Text = string.format("%d FPS", math.floor(fps_frames / fps_accum))
        fps_accum = 0
        fps_frames = 0
        last_fps_time = tick()
    end

    if CONFIG.esp_enabled then
        for player, box in pairs(esp_boxes) do
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local r = char and char:FindFirstChild("HumanoidRootPart")
            local h = char and char:FindFirstChildOfClass("Humanoid")
            if head and r and h and h.Health > 0 then
                local top, top_on = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1, 0))
                local bottom, bot_on = Camera:WorldToViewportPoint(r.Position - Vector3.new(0, 3, 0))
                if top_on and bot_on then
                    local height = math.abs(bottom.Y - top.Y)
                    local width = height * 0.55
                    box.Size = UDim2.new(0, width, 0, height)
                    box.Position = UDim2.new(0, top.X - width / 2, 0, top.Y)
                    box.Visible = true
                    if esp_healths[player] then
                        esp_healths[player].Size = UDim2.new(1, 0, h.Health / h.MaxHealth, 0)
                    end
                else
                    box.Visible = false
                end
            else
                box.Visible = false
            end
        end
    else
        for _, box in pairs(esp_boxes) do
            box.Visible = false
        end
    end

    if not CONFIG.enabled or not CONFIG.aura_active then
        set_scriptable(false)
        restore_character()
        set_controls_disabled(false)
        current_target = nil
        current_part = nil
        fovCircle.Visible = false
        dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
        status.Text = "IDLE"
        status.TextColor3 = Color3.fromRGB(120, 130, 150)
        targetLine.Text = "target: none"
        return
    end

    set_scriptable(true)
    set_controls_disabled(true)

    if current_target then
        local still_ok = is_valid_target(current_target)
        if still_ok then
            local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local tp = get_part(current_target.Character, CONFIG.part)
            if not r or not tp or (tp.Position - r.Position).Magnitude > CONFIG.max_dist then
                still_ok = false
            end
        end
        if not still_ok then
            current_target = nil
            current_part = nil
        end
    end

    if not current_target then
        local p, part = find_target()
        if p then
            current_target = p
            current_part = part
            print("[olliE] Aura locked:", p.Name)
        end
    end

    if current_target then
        local part = get_part(current_target.Character, CONFIG.part)
        if part then
            current_part = part
            lock_camera_and_body(part.Position, current_target)
            chase_and_swing(current_target, part)
        end
    end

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
            current_part = nil
            set_scriptable(false)
            restore_character()
            set_controls_disabled(false)
        end
        print("[olliE] Kill Aura:", CONFIG.aura_active and "ON" or "OFF")
    elseif input.KeyCode == CONFIG.gui_key then
        local new_state = not main.Visible
        set_gui_visible(new_state)
        print("[olliE] GUI:", new_state and "ON" or "OFF")
    end
end)

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end)

print("[olliE] Kill Aura v24 loaded. V = aura, TAB = GUI.")

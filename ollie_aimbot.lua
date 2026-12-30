-- olliE Roblox Aimbot v9 — CameraType.Scriptable lock, centered GUI, RightShift toggle
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local CONFIG = {
    enabled = true,
    aim_active = false,
    fov = 220,
    smooth = 0.35,
    min_dist = 3,
    max_dist = 600,
    part = "Head",
    team_check = true,
    lock_mode = "hard",
    turn_character = false,
    aim_key = Enum.KeyCode.V,
    gui_key = Enum.KeyCode.RightShift,
}

local current_target = nil
local current_part = nil
local saved_camera_type = nil

local gui_parent = LocalPlayer:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "olliE_Aimbot_v9"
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
fovStroke.Color = Color3.fromRGB(0, 255, 160)
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.35
fovStroke.Parent = fovCircle

local targetBox = Instance.new("Frame")
targetBox.Size = UDim2.new(0, 40, 0, 40)
targetBox.BackgroundTransparency = 1
targetBox.BorderSizePixel = 0
targetBox.Visible = false
targetBox.Parent = gui
local tboxStroke = Instance.new("UIStroke")
tboxStroke.Color = Color3.fromRGB(255, 70, 70)
tboxStroke.Thickness = 2
tboxStroke.Parent = targetBox

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 280, 0, 380)
main.Position = UDim2.new(0.5, -140, 0.5, -190)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
main.BackgroundTransparency = 0.05
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(0, 255, 160)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.2
mainStroke.Parent = main

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 4)
topBar.BackgroundColor3 = Color3.fromRGB(0, 255, 160)
topBar.BorderSizePixel = 0
topBar.Parent = main
local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(1, 0)
topCorner.Parent = topBar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 38)
title.Position = UDim2.new(0, 18, 0, 10)
title.BackgroundTransparency = 1
title.Text = "olliE  //  aimbot v9"
title.TextColor3 = Color3.fromRGB(240, 240, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 10, 0, 10)
dot.Position = UDim2.new(1, -26, 0, 24)
dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
dot.BorderSizePixel = 0
dot.Parent = main
local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = dot

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -36, 0, 20)
status.Position = UDim2.new(0, 18, 0, 50)
status.BackgroundTransparency = 1
status.Text = "IDLE"
status.TextColor3 = Color3.fromRGB(180, 180, 195)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local targetLine = Instance.new("TextLabel")
targetLine.Size = UDim2.new(1, -36, 0, 18)
targetLine.Position = UDim2.new(0, 18, 0, 68)
targetLine.BackgroundTransparency = 1
targetLine.Text = "target: none"
targetLine.TextColor3 = Color3.fromRGB(120, 120, 140)
targetLine.Font = Enum.Font.Gotham
targetLine.TextSize = 12
targetLine.TextXAlignment = Enum.TextXAlignment.Left
targetLine.Parent = main

local function divider(y)
    local d = Instance.new("Frame")
    d.Size = UDim2.new(1, -36, 0, 1)
    d.Position = UDim2.new(0, 18, 0, y)
    d.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
    d.BorderSizePixel = 0
    d.Parent = main
end
divider(94)

local function make_slider(label, y, min, max, default, is_float, callback)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, 0, 0, 16)
    lbl.Position = UDim2.new(0, 18, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(190, 190, 205)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = main

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0.5, -18, 0, 16)
    val.Position = UDim2.new(0.5, 0, 0, y)
    val.BackgroundTransparency = 1
    val.Text = tostring(default)
    val.TextColor3 = Color3.fromRGB(0, 255, 160)
    val.Font = Enum.Font.GothamBold
    val.TextSize = 12
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = main

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -36, 0, 6)
    bar.Position = UDim2.new(0, 18, 0, y + 20)
    bar.BackgroundColor3 = Color3.fromRGB(42, 42, 56)
    bar.BorderSizePixel = 0
    bar.Parent = main
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(1, 0)
    bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 255, 160)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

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

make_slider("FOV", 104, 40, 600, CONFIG.fov, false, function(v)
    CONFIG.fov = v
    fovCircle.Size = UDim2.new(0, v * 2, 0, v * 2)
    fovCircle.Position = UDim2.new(0.5, -v, 0.5, -v)
end)
make_slider("SMOOTH", 150, 0.05, 1.0, CONFIG.smooth, true, function(v)
    CONFIG.smooth = v
end)
make_slider("RANGE", 196, 20, 1000, CONFIG.max_dist, false, function(v)
    CONFIG.max_dist = v
end)

local function make_toggle(label, y, default_on, callback)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 0, 26)
    lbl.Position = UDim2.new(0, 18, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(200, 200, 215)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = main

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 40, 0, 20)
    sw.Position = UDim2.new(1, -58, 0, y + 3)
    sw.BackgroundColor3 = default_on and Color3.fromRGB(0, 200, 130) or Color3.fromRGB(55, 55, 70)
    sw.BorderSizePixel = 0
    sw.Parent = main
    local swc = Instance.new("UICorner")
    swc.CornerRadius = UDim.new(1, 0)
    swc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = default_on and UDim2.new(1, -16, 0, 3) or UDim2.new(0, 3, 0, 3)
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
        sw.BackgroundColor3 = state and Color3.fromRGB(0, 200, 130) or Color3.fromRGB(55, 55, 70)
        knob.Position = state and UDim2.new(1, -16, 0, 3) or UDim2.new(0, 3, 0, 3)
        callback(state)
    end)
end

make_toggle("TEAM CHECK", 240, CONFIG.team_check, function(v) CONFIG.team_check = v end)
make_toggle("TURN BODY + HEAD", 268, CONFIG.turn_character, function(v) CONFIG.turn_character = v end)
make_toggle("HARD LOCK", 296, true, function(v) CONFIG.lock_mode = v and "hard" or "smooth" end)

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -36, 0, 20)
footer.Position = UDim2.new(0, 18, 0, 348)
footer.BackgroundTransparency = 1
footer.Text = "V  toggle aim  |  R-SHIFT  gui"
footer.TextColor3 = Color3.fromRGB(110, 110, 130)
footer.Font = Enum.Font.Gotham
footer.TextSize = 11
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Parent = main

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 90, 0, 30)
openBtn.Position = UDim2.new(0, 20, 0, 20)
openBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
openBtn.Text = "OPEN GUI"
openBtn.TextColor3 = Color3.fromRGB(0, 255, 160)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 12
openBtn.BorderSizePixel = 0
openBtn.Visible = false
openBtn.Parent = gui
local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 8)
openCorner.Parent = openBtn
local openStroke = Instance.new("UIStroke")
openStroke.Color = Color3.fromRGB(0, 255, 160)
openStroke.Thickness = 1.2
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
    return character:FindFirstChild(part_name) or character:FindFirstChild("HumanoidRootPart")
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
    local cam_pos = Camera.CFrame.Position
    local screen_center = Camera.ViewportSize / 2
    local best_player, best_part, best_screen = nil, nil, nil
    local best_dist = CONFIG.fov

    for _, player in ipairs(Players:GetPlayers()) do
        if not is_valid_target(player) then continue end
        local part = get_part(player.Character, CONFIG.part)
        if not part then continue end
        local world_pos = part.Position
        local stud_dist = (world_pos - cam_pos).Magnitude
        if stud_dist < CONFIG.min_dist or stud_dist > CONFIG.max_dist then continue end
        local screen_pos, on_screen = Camera:WorldToViewportPoint(world_pos)
        if not on_screen then continue end
        local dx = screen_pos.X - screen_center.X
        local dy = screen_pos.Y - screen_center.Y
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist < best_dist then
            best_dist = dist
            best_player = player
            best_part = part
            best_screen = screen_pos
        end
    end
    return best_player, best_part, best_screen
end

local function set_camera_type_for_aim(on)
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

local function aim_at(target_pos)
    local cam_pos = Camera.CFrame.Position
    local dir = target_pos - cam_pos

    local target_cf = CFrame.lookAt(cam_pos, target_pos)
    if CONFIG.lock_mode == "hard" then
        Camera.CFrame = target_cf
    else
        Camera.CFrame = Camera.CFrame:Lerp(target_cf, math.clamp(CONFIG.smooth, 0.05, 1))
    end

    if CONFIG.turn_character then
        local char = LocalPlayer.Character
        if char then
            local root = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            local yaw = math.atan2(-dir.X, -dir.Z)
            local pitch = math.asin(math.clamp(dir.Unit.Y, -1, 1))
            if root then
                local cur = root.CFrame
                root.CFrame = CFrame.new(cur.Position) * CFrame.Angles(0, yaw, 0)
            end
            if head and head:FindFirstChild("Neck") then
                local neck = head.Neck
                local base = CFrame.new(0, 0.8, 0)
                neck.C0 = base * CFrame.Angles(pitch, 0, 0)
            end
        end
    end
end

RunService:BindToRenderStep("olliE_AimbotLoop", Enum.RenderPriority.Camera.Value + 1, function()
    if not CONFIG.enabled or not CONFIG.aim_active then
        if saved_camera_type then
            set_camera_type_for_aim(false)
        end
        current_target = nil
        current_part = nil
        targetBox.Visible = false
        fovCircle.Visible = false
        dot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
        status.Text = "IDLE"
        status.TextColor3 = Color3.fromRGB(180, 180, 195)
        targetLine.Text = "target: none"
        return
    end

    set_camera_type_for_aim(true)

    if current_target then
        if not is_valid_target(current_target) then
            current_target = nil
            current_part = nil
        else
            local part = get_part(current_target.Character, CONFIG.part)
            if not part then
                current_target = nil
                current_part = nil
            end
        end
    end

    if not current_target then
        local p, part = find_target()
        if p then
            current_target = p
            current_part = part
            print("[olliE] Locked onto:", p.Name)
        end
    end

    if current_target then
        local part = get_part(current_target.Character, CONFIG.part)
        if part then
            current_part = part
            local screen_pos, on_screen = Camera:WorldToViewportPoint(part.Position)
            if on_screen then
                local dist = (part.Position - Camera.CFrame.Position).Magnitude
                local box_size = math.clamp(2400 / math.max(dist, 4), 14, 120)
                targetBox.Size = UDim2.new(0, box_size, 0, box_size)
                targetBox.Position = UDim2.new(0, screen_pos.X - box_size / 2, 0, screen_pos.Y - box_size / 2)
                targetBox.Visible = true
            else
                targetBox.Visible = false
            end
            aim_at(part.Position)
        end
    else
        targetBox.Visible = false
    end

    fovCircle.Visible = true
    dot.BackgroundColor3 = Color3.fromRGB(0, 255, 160)
    status.Text = "LOCKED"
    status.TextColor3 = Color3.fromRGB(0, 255, 160)
    targetLine.Text = "target: " .. (current_target and current_target.Name or "none")
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == CONFIG.aim_key then
        CONFIG.aim_active = not CONFIG.aim_active
        if not CONFIG.aim_active then
            current_target = nil
            current_part = nil
            set_camera_type_for_aim(false)
        end
        print("[olliE] Aim:", CONFIG.aim_active and "ON" or "OFF")
    elseif input.KeyCode == CONFIG.gui_key then
        local new_state = not main.Visible
        set_gui_visible(new_state)
        print("[olliE] GUI:", new_state and "ON" or "OFF")
    end
end)

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end)

print("[olliE] Aimbot v9 loaded. V = toggle aim, RightShift = GUI.")

-- olliE Roblox Aimbot v2 — GUI + visible lock + camera aim
-- Keys: V = toggle aim | F8 = hide/show GUI

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local CONFIG = {
    aim_active = false,
    fov = 180,
    smooth = 0.25,
    part = "Head",
    team_check = true,
    use_camera = true,   -- true = moves Roblox camera directly; false = mouse move
    show_fov = true,
}

-- Parent fallback: CoreGui if executor allows it, otherwise PlayerGui
local parent_gui = (pcall(function() return CoreGui:GetFullName() end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")

-- --- GUI ---
local gui = Instance.new("ScreenGui")
gui.Name = "olliE_Aimbot_GUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Main panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 260, 0, 310)
panel.Position = UDim2.new(0, 20, 0, 80)
panel.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 255, 156)
stroke.Thickness = 1.2
stroke.Transparency = 0.35
stroke.Parent = panel

-- Title bar
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 34)
title.BackgroundTransparency = 1
title.Text = "olliE aimbot  |  V = toggle"
title.TextColor3 = Color3.fromRGB(0, 255, 156)
title.Font = Enum.Font.Code
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Position = UDim2.new(0, 12, 0, 0)
title.Parent = panel

-- Status
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 24)
status.Position = UDim2.new(0, 12, 0, 34)
status.BackgroundTransparency = 1
status.Text = "Status: OFF"
status.TextColor3 = Color3.fromRGB(255, 200, 60)
status.Font = Enum.Font.Code
status.TextSize = 14
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

-- Slider builder
local function make_slider(label_text, y, min, max, default, is_float, callback)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 18)
    lbl.Position = UDim2.new(0, 12, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = label_text .. ": " .. tostring(default)
    lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = panel

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 8)
    bar.Position = UDim2.new(0, 12, 0, y + 22)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    bar.BorderSizePixel = 0
    bar.Parent = panel

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 255, 156)
    fill.BorderSizePixel = 0
    fill.Parent = bar

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 28)
    btn.Position = UDim2.new(0, 0, 0, -12)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bar

    local dragging = false

    local function set_from_x(x)
        local abs = bar.AbsolutePosition.X
        local width = bar.AbsoluteSize.X
        local alpha = math.clamp((x - abs) / width, 0, 1)
        local val = min + (max - min) * alpha
        if is_float then val = math.floor(val * 100) / 100 else val = math.floor(val) end
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        lbl.Text = label_text .. ": " .. tostring(val)
        callback(val)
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

make_slider("FOV", 68, 40, 500, CONFIG.fov, false, function(v)
    CONFIG.fov = v
    fov_circle.Size = UDim2.new(0, v * 2, 0, v * 2)
    fov_circle.Position = UDim2.new(0.5, -v, 0.5, -v)
end)

make_slider("Smooth", 118, 0.05, 1.0, CONFIG.smooth, true, function(v)
    CONFIG.smooth = v
end)

-- Toggle button
local toggle_btn = Instance.new("TextButton")
toggle_btn.Size = UDim2.new(1, -24, 0, 34)
toggle_btn.Position = UDim2.new(0, 12, 0, 180)
toggle_btn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
toggle_btn.Text = "AIM: OFF (V)"
toggle_btn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggle_btn.Font = Enum.Font.Code
toggle_btn.TextSize = 15
toggle_btn.BorderSizePixel = 0
toggle_btn.Parent = panel

local tb_corner = Instance.new("UICorner")
tb_corner.CornerRadius = UDim.new(0, 8)
tb_corner.Parent = toggle_btn

-- Part selector
local part_btn = Instance.new("TextButton")
part_btn.Size = UDim2.new(1, -24, 0, 30)
part_btn.Position = UDim2.new(0, 12, 0, 224)
part_btn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
part_btn.Text = "Target: Head"
part_btn.TextColor3 = Color3.fromRGB(220, 220, 220)
part_btn.Font = Enum.Font.Code
part_btn.TextSize = 14
part_btn.BorderSizePixel = 0
part_btn.Parent = panel

local pb_corner = Instance.new("UICorner")
pb_corner.CornerRadius = UDim.new(0, 8)
pb_corner.Parent = part_btn

local part_cycle = {"Head", "HumanoidRootPart", "UpperTorso"}
local part_index = 1

part_btn.MouseButton1Click:Connect(function()
    part_index = part_index % #part_cycle + 1
    CONFIG.part = part_cycle[part_index]
    part_btn.Text = "Target: " .. CONFIG.part
end)

-- Team check toggle
local team_btn = Instance.new("TextButton")
team_btn.Size = UDim2.new(1, -24, 0, 30)
team_btn.Position = UDim2.new(0, 12, 0, 262)
team_btn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
team_btn.Text = "Team check: ON"
team_btn.TextColor3 = Color3.fromRGB(220, 220, 220)
team_btn.Font = Enum.Font.Code
team_btn.TextSize = 14
team_btn.BorderSizePixel = 0
team_btn.Parent = panel

local tm_corner = Instance.new("UICorner")
tm_corner.CornerRadius = UDim.new(0, 8)
tm_corner.Parent = team_btn

team_btn.MouseButton1Click:Connect(function()
    CONFIG.team_check = not CONFIG.team_check
    team_btn.Text = "Team check: " .. (CONFIG.team_check and "ON" or "OFF")
end)

-- FOV circle
local fov_circle = Instance.new("Frame")
fov_circle.Size = UDim2.new(0, CONFIG.fov * 2, 0, CONFIG.fov * 2)
fov_circle.Position = UDim2.new(0.5, -CONFIG.fov, 0.5, -CONFIG.fov)
fov_circle.BackgroundTransparency = 1
fov_circle.BorderSizePixel = 0
fov_circle.Parent = gui

local fc_corner = Instance.new("UICorner")
fc_corner.CornerRadius = UDim.new(1, 0)
fc_corner.Parent = fov_circle

local fc_stroke = Instance.new("UIStroke")
fc_stroke.Color = Color3.fromRGB(120, 120, 120)
fc_stroke.Thickness = 1.5
fc_stroke.Transparency = 0.3
fc_stroke.Parent = fov_circle

-- Target highlight box
local target_box = Instance.new("Frame")
target_box.Size = UDim2.new(0, 40, 0, 40)
target_box.BackgroundTransparency = 1
target_box.BorderSizePixel = 0
target_box.Visible = false
target_box.Parent = gui

local tbx_stroke = Instance.new("UIStroke")
tbx_stroke.Color = Color3.fromRGB(255, 40, 40)
tbx_stroke.Thickness = 2
tbx_stroke.Parent = target_box

-- State update
local function refresh_ui()
    status.Text = CONFIG.aim_active and "Status: LOCKED ON" or "Status: OFF"
    status.TextColor3 = CONFIG.aim_active and Color3.fromRGB(0, 255, 156) or Color3.fromRGB(255, 200, 60)
    toggle_btn.Text = "AIM: " .. (CONFIG.aim_active and "ON" or "OFF") .. " (V)"
    toggle_btn.BackgroundColor3 = CONFIG.aim_active and Color3.fromRGB(0, 140, 90) or Color3.fromRGB(40, 40, 48)
    fc_stroke.Color = CONFIG.aim_active and Color3.fromRGB(0, 255, 156) or Color3.fromRGB(120, 120, 120)
    fov_circle.Visible = CONFIG.show_fov
end

local function toggle_aim()
    CONFIG.aim_active = not CONFIG.aim_active
    refresh_ui()
end

toggle_btn.MouseButton1Click:Connect(toggle_aim)
refresh_ui()

-- --- Targeting ---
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
        local screen_pos, on_screen = Camera:WorldToViewportPoint(part.Position)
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

-- --- Aim execution ---
local function aim_at(part)
    if CONFIG.use_camera then
        local target_cf = CFrame.new(Camera.CFrame.Position, part.Position)
        local alpha = CONFIG.smooth
        local lerped = Camera.CFrame:Lerp(target_cf, alpha)
        Camera.CFrame = lerped
        if LocalPlayer.Character then
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                -- keep horizontal root synced with new camera yaw so movement doesn't fight
                local _, yaw, _ = lerped:ToOrientation()
                local cur = root.CFrame
                root.CFrame = CFrame.new(cur.Position) * CFrame.Angles(0, yaw, 0)
            end
        end
    else
        local center = Camera.ViewportSize / 2
        local sp = Camera:WorldToViewportPoint(part.Position)
        local dx = (sp.X - center.X) * CONFIG.smooth
        local dy = (sp.Y - center.Y) * CONFIG.smooth
        if math.abs(dx) > 1 or math.abs(dy) > 1 then
            pcall(function() mousemoverel(dx, dy) end)
        end
    end
end

-- --- Loop ---
RunService.RenderStepped:Connect(function()
    if not CONFIG.aim_active then
        target_box.Visible = false
        return
    end

    local player, part, screen = find_target()
    if player and part and screen then
        -- highlight target
        local vp = Camera.ViewportSize
        local dist = (part.Position - Camera.CFrame.Position).Magnitude
        local box_size = math.clamp(2000 / math.max(dist, 5), 12, 90)
        target_box.Size = UDim2.new(0, box_size, 0, box_size)
        target_box.Position = UDim2.new(0, screen.X - box_size / 2, 0, screen.Y - box_size / 2)
        target_box.Visible = true

        -- crosshair on exact point
        aim_at(part)
    else
        target_box.Visible = false
    end
end)

-- --- Keyboard hotkeys ---
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.V then
        toggle_aim()
    elseif input.KeyCode == Enum.KeyCode.F8 then
        gui.Enabled = not gui.Enabled
    end
end)

-- --- Keep camera reference fresh ---
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end)

print("[olliE] Aimbot v2 loaded. V = toggle, F8 = GUI, drag panel by title.")

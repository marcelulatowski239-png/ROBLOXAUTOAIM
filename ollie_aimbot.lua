-- olliE Roblox Aimbot — native Workspace targeting
-- Toggle: V | Master: F8 | FOV ring drawn on screen

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer

-- Config
local CONFIG = {
    enabled = true,        -- master (F8)
    aim_active = false,    -- V toggle
    fov = 180,             -- pixels from screen center
    smooth = 0.25,         -- 0.05 slow .. 1.0 instant
    min_dist = 5,          -- studs — ignore closer than this (self/teammate)
    max_dist = 500,        -- studs
    part = "Head",         -- target part: "Head", "HumanoidRootPart", "UpperTorso"
    team_check = true,     -- skip teammates
    deadzone = 2,          -- pixels around target to stop micro-jitter
}

-- Aim target state
local current_target = nil

-- --- Utility: get character head ---
local function get_part(character, part_name)
    if not character then return nil end
    return character:FindFirstChild(part_name) or character:FindFirstChild("HumanoidRootPart")
end

-- --- Check if player is valid ---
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

-- --- Find nearest player within FOV ---
local function find_target()
    local my_pos = Camera.CFrame.Position
    local screen_center = Camera.ViewportSize / 2
    local best_player = nil
    local best_screen_pos = nil
    local best_dist = CONFIG.fov

    for _, player in ipairs(Players:GetPlayers()) do
        if not is_valid_target(player) then continue end

        local part = get_part(player.Character, CONFIG.part)
        if not part then continue end

        local world_pos = part.Position
        local stud_dist = (world_pos - my_pos).Magnitude
        if stud_dist < CONFIG.min_dist or stud_dist > CONFIG.max_dist then continue end

        local screen_pos, on_screen = Camera:WorldToViewportPoint(world_pos)
        if not on_screen then continue end

        local dx = screen_pos.X - screen_center.X
        local dy = screen_pos.Y - screen_center.Y
        local screen_dist = math.sqrt(dx * dx + dy * dy)

        if screen_dist < best_dist then
            best_dist = screen_dist
            best_player = player
            best_screen_pos = screen_pos
        end
    end

    return best_player, best_screen_pos
end

-- --- Move mouse smoothly toward screen target ---
local function move_mouse_to(screen_pos)
    local center = Camera.ViewportSize / 2
    local dx = (screen_pos.X - center.X) * CONFIG.smooth
    local dy = (screen_pos.Y - center.Y) * CONFIG.smooth

    if math.abs(dx) < CONFIG.deadzone and math.abs(dy) < CONFIG.deadzone then
        return
    end

    mousemoverel(dx, dy)
end

-- --- Main loop ---
RunService.RenderStepped:Connect(function()
    if not CONFIG.enabled or not CONFIG.aim_active then
        current_target = nil
        return
    end

    local target, screen_pos = find_target()
    current_target = target

    if target and screen_pos then
        move_mouse_to(screen_pos)
    end
end)

-- --- FOV circle overlay ---
local fov_gui = Instance.new("ScreenGui")
fov_gui.Name = "olliE_FOV"
fov_gui.IgnoreGuiInset = true
fov_gui.ResetOnSpawn = false
fov_gui.Parent = game:GetService("CoreGui")

local circle = Instance.new("Frame")
circle.Size = UDim2.new(0, CONFIG.fov * 2, 0, CONFIG.fov * 2)
circle.Position = UDim2.new(0.5, -CONFIG.fov, 0.5, -CONFIG.fov)
circle.BackgroundTransparency = 1
circle.BorderSizePixel = 0
circle.Parent = fov_gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = circle

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 255, 156)
stroke.Thickness = 1.5
stroke.Transparency = 0.4
stroke.Parent = circle

-- --- Toggle keys ---
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.V then
        CONFIG.aim_active = not CONFIG.aim_active
        stroke.Color = CONFIG.aim_active and Color3.fromRGB(0, 255, 156) or Color3.fromRGB(120, 120, 120)
        print("[olliE] Aim:", CONFIG.aim_active and "ON" or "OFF")
    elseif input.KeyCode == Enum.KeyCode.F8 then
        CONFIG.enabled = not CONFIG.enabled
        fov_gui.Enabled = CONFIG.enabled
        print("[olliE] Master:", CONFIG.enabled and "ON" or "OFF")
    end
end)

print("[olliE] Roblox aimbot loaded. V = toggle aim, F8 = master.")

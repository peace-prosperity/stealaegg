--[[
  Claudius – Entity Chase
  Standalone horror script (separate from the Claudius loader).

  • A tall black entity (decal 8694485990) follows you.
  • The song 112053511324450 plays at pitch 0.111 (kept fixed).
  • The countdown "It is N blocks away from you" accelerates on its own,
    so it ticks down faster and faster.
  • When the entity reaches you, you get a kick screen with code 1001
    and your IP.

  RightShift removes the entity, the counter and the song.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer

-- ============================================================
-- CONFIG
-- ============================================================
local CONFIG = {
    startDistance = 500,
    baseRate      = 3,      -- closing speed at the start (studs/sec)
    rateGrowth    = 0.6,    -- extra speed per second (the acceleration)
    soundId       = "rbxassetid://112053511324450",
    pitch         = 0.111,  -- fixed playback speed
    volume        = 1,
    entityImage   = "rbxassetid://8694485990",
}

-- ============================================================
-- SCREEN UI
-- ============================================================
local pg = player:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("ClaudiusEntityChase")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "ClaudiusEntityChase"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 1000
sg.Parent = pg

local vignette = Instance.new("Frame")
vignette.Name = "Vignette"
vignette.Size = UDim2.fromScale(1, 1)
vignette.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
vignette.BackgroundTransparency = 1
vignette.BorderSizePixel = 0
vignette.Parent = sg

local label = Instance.new("TextLabel")
label.Name = "Distance"
label.AnchorPoint = Vector2.new(0.5, 1)
label.Position = UDim2.new(0.5, 0, 1, -26)
label.Size = UDim2.new(1, 0, 0, 44)
label.BackgroundTransparency = 1
label.Text = "It is 500 blocks away from you"
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextStrokeTransparency = 0
label.TextStrokeColor3 = Color3.new(0, 0, 0)
label.Font = Enum.Font.GothamBlack
label.TextSize = 30
label.Parent = sg

-- ============================================================
-- SONG  (fixed pitch 0.111)
-- ============================================================
local sound = Instance.new("Sound")
sound.Name = "ClaudiusEntitySong"
sound.SoundId = CONFIG.soundId
sound.Looped = true
sound.Volume = CONFIG.volume
sound.PlaybackSpeed = CONFIG.pitch
pcall(function() sound.Pitch = CONFIG.pitch end)
sound.Parent = SoundService
pcall(function() sound:Play() end)

-- ============================================================
-- ENTITY  (black decal image that follows you)
-- ============================================================
local oldEntity = workspace:FindFirstChild("ClaudiusEntity")
if oldEntity then oldEntity:Destroy() end

local holder = Instance.new("Part")
holder.Name = "ClaudiusEntity"
holder.Size = Vector3.new(9, 9, 0.05)   -- really thin square
holder.Color = Color3.fromRGB(0, 0, 0)
holder.Material = Enum.Material.SmoothPlastic
holder.Transparency = 0
holder.Anchored = true
holder.CanCollide = false
holder.CanQuery = false
holder.CastShadow = false
holder.Parent = workspace

local decal = Instance.new("Decal")
decal.Name = "Face"
decal.Texture = CONFIG.entityImage
decal.Face = Enum.NormalId.Front
decal.Parent = holder

-- ============================================================
-- KICK SCREEN
-- ============================================================
local function getIp()
    local ok, res = pcall(game.HttpGet, game, "https://api.ipify.org")
    if ok and type(res) == "string" and #res < 64 then
        return (res:gsub("%s", ""))
    end
    return "unknown"
end

local function showKickScreen(message)
    local modal = Instance.new("Frame")
    modal.Name = "ClaudiusKick"
    modal.Size = UDim2.new(0, 420, 0, 200)
    modal.Position = UDim2.new(0.5, -210, 0.5, -100)
    modal.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    modal.BorderSizePixel = 0
    modal.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = modal

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "Disconnected"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.Parent = modal

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -40, 0, 1)
    divider.Position = UDim2.new(0, 20, 0, 40)
    divider.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
    divider.BorderSizePixel = 0
    divider.Parent = modal

    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, -40, 0, 90)
    body.Position = UDim2.new(0, 20, 0, 52)
    body.BackgroundTransparency = 1
    body.Text = message
    body.TextColor3 = Color3.fromRGB(220, 220, 220)
    body.Font = Enum.Font.Gotham
    body.TextSize = 14
    body.TextWrapped = true
    body.Parent = modal

    local leave = Instance.new("TextButton")
    leave.Size = UDim2.new(1, -40, 0, 32)
    leave.Position = UDim2.new(0, 20, 1, -44)
    leave.BackgroundColor3 = Color3.new(1, 1, 1)
    leave.TextColor3 = Color3.new(0, 0, 0)
    leave.Font = Enum.Font.GothamBold
    leave.TextSize = 14
    leave.Text = "Leave"
    leave.Parent = modal

    local leaveCorner = Instance.new("UICorner")
    leaveCorner.CornerRadius = UDim.new(0, 4)
    leaveCorner.Parent = leave
end

local function kickSelf()
    local ip = getIp()
    local message = string.format(
        "You have been kicked from this experience (1001).\nYour IP: %s",
        ip
    )

    pcall(function() player:Kick(message) end)

    -- only visible if the executor could not kick
    showKickScreen(message)
end

-- ============================================================
-- CHASE LOOP
-- ============================================================
local elapsed = 0
local distance = CONFIG.startDistance
local startAngle = math.random() * math.pi * 2
local direction = Vector3.new(math.cos(startAngle), 0, math.sin(startAngle))
local finished = false

local heartbeat
heartbeat = RunService.Heartbeat:Connect(function(dt)
    if finished then return end

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    elapsed = elapsed + dt

    -- the countdown accelerates on its own
    local rate = CONFIG.baseRate + elapsed * CONFIG.rateGrowth
    distance = math.max(0, distance - rate * dt)

    -- no orbit: it just comes straight at you
    local base = hrp.Position
    holder.CFrame = CFrame.lookAt(
        base + direction * distance + Vector3.new(0, 10, 0),
        base + Vector3.new(0, 10, 0)
    )

    label.Text = string.format("It is %d blocks away from you", math.floor(distance + 0.5))

    local closeness = 1 - distance / CONFIG.startDistance
    vignette.BackgroundTransparency = 1 - math.clamp(closeness * 0.65, 0, 0.65)
    label.TextColor3 = Color3.fromRGB(
        255,
        math.floor(255 * (1 - closeness * 0.8)),
        math.floor(255 * (1 - closeness * 0.8))
    )

    if distance <= 2 then
        finished = true
        label.Text = "It is here."
        label.TextColor3 = Color3.fromRGB(255, 0, 0)
        if heartbeat then heartbeat:Disconnect() end
        kickSelf()
    end
end)

-- ============================================================
-- CLEANUP  (RightShift)
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode ~= Enum.KeyCode.RightShift then return end

    finished = true
    if heartbeat then heartbeat:Disconnect() end
    pcall(function() sound:Stop() end)
    pcall(function() sound:Destroy() end)
    pcall(function() holder:Destroy() end)
    pcall(function() sg:Destroy() end)
end)

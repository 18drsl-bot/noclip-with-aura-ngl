-- PHASE SHIFT
-- N = Toggle Noclip
-- LocalScript / StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")

local old = parent:FindFirstChild("PhaseShift")
if old then old:Destroy() end

local enabled = false
local hue = 0.75
local glow = 0.75
local transparency = 0.45

local original = {}
local connections = {}
local highlight

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function create(class, properties, target)
    local object = Instance.new(class)

    for key, value in pairs(properties) do
        object[key] = value
    end

    object.Parent = target
    return object
end

local function corner(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local function animate(object, properties, time)
    TweenService:Create(
        object,
        TweenInfo.new(
            time or 0.25,
            Enum.EasingStyle.Quint
        ),
        properties
    ):Play()
end

local gui = create("ScreenGui", {
    Name = "PhaseShift",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, parent)

local frame = create("Frame", {
    Size = UDim2.fromOffset(290, 260),
    Position = UDim2.new(0.5, -145, 0.5, -130),
    BackgroundColor3 = Color3.fromRGB(14, 14, 18),
    BorderSizePixel = 0,
    Active = true
}, gui)

corner(frame, 14)

local border = create("UIStroke", {
    Color = Color3.fromHSV(hue, 0.8, 1),
    Thickness = 1.5,
    Transparency = 0.4
}, frame)

local function label(text, position, size, fontSize)
    return create("TextLabel", {
        Text = text,
        Position = position,
        Size = size,
        BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(220, 220, 230),
        TextSize = fontSize,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)
end

local title = label(
    "P H A S E  S H I F T",
    UDim2.fromOffset(15, 10),
    UDim2.fromOffset(230, 25),
    16
)

title.Font = Enum.Font.GothamBold

local status = label(
    "●  PHYSICAL MODE",
    UDim2.fromOffset(15, 38),
    UDim2.fromOffset(260, 18),
    11
)

status.TextColor3 = Color3.fromRGB(130, 130, 145)

local line = create("Frame", {
    Position = UDim2.fromOffset(15, 65),
    Size = UDim2.fromOffset(260, 1),
    BackgroundColor3 = Color3.fromRGB(40, 40, 48),
    BorderSizePixel = 0
}, frame)

local function updateColor()
    local color = Color3.fromHSV(hue, 0.85, 1)

    border.Color = color

    if highlight then
        highlight.OutlineColor = color
        highlight.FillColor = color
    end

    if enabled then
        status.TextColor3 = color
    end
end

-- Slider generator

local function slider(name, y, default, rainbow, callback)
    local caption = label(
        name,
        UDim2.fromOffset(15, y),
        UDim2.fromOffset(210, 16),
        10
    )

    local value = label(
        math.floor(default * 100) .. "%",
        UDim2.fromOffset(230, y),
        UDim2.fromOffset(45, 16),
        10
    )

    value.TextXAlignment = Enum.TextXAlignment.Right

    local track = create("Frame", {
        Position = UDim2.fromOffset(15, y + 23),
        Size = UDim2.fromOffset(260, 7),
        BackgroundColor3 = Color3.fromRGB(43, 43, 52),
        BorderSizePixel = 0
    }, frame)

    corner(track, 8)

    local fill

    if rainbow then
        create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
                ColorSequenceKeypoint.new(1/6, Color3.fromHSV(1/6, 1, 1)),
                ColorSequenceKeypoint.new(2/6, Color3.fromHSV(2/6, 1, 1)),
                ColorSequenceKeypoint.new(3/6, Color3.fromHSV(3/6, 1, 1)),
                ColorSequenceKeypoint.new(4/6, Color3.fromHSV(4/6, 1, 1)),
                ColorSequenceKeypoint.new(5/6, Color3.fromHSV(5/6, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1))
            })
        }, track)

        track.BackgroundColor3 = Color3.new(1, 1, 1)
    else
        fill = create("Frame", {
            Size = UDim2.fromScale(default, 1),
            BackgroundColor3 = Color3.fromRGB(185, 185, 210),
            BorderSizePixel = 0
        }, track)

        corner(fill, 8)
    end

    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(default, 0.5),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 3
    }, track)

    corner(knob, 20)

    local hitbox = create("TextButton", {
        Size = UDim2.new(1, 10, 0, 26),
        Position = UDim2.fromOffset(-5, -9),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 4
    }, track)

    local dragging = false

    local function update(x)
        local amount = math.clamp(
            (x - track.AbsolutePosition.X)
            / track.AbsoluteSize.X,
            0, 1
        )

        knob.Position = UDim2.fromScale(amount, 0.5)

        if fill then
            fill.Size = UDim2.fromScale(amount, 1)
        end

        if rainbow then
            knob.BackgroundColor3 = Color3.fromHSV(amount, 1, 1)
            value.Text = math.floor(amount * 360) .. "°"
        else
            value.Text = math.floor(amount * 100) .. "%"
        end

        callback(amount)
    end

    connect(hitbox.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)

    connect(UIS.InputChanged, function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input.Position.X)
        end
    end)

    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    if rainbow then
        knob.BackgroundColor3 = Color3.fromHSV(default, 1, 1)
        value.Text = math.floor(default * 360) .. "°"
    end
end

slider("OUTLINE COLOR", 77, hue, true, function(v)
    hue = v
    updateColor()
end)

slider("GLOW INTENSITY", 120, glow, false, function(v)
    glow = v
end)

slider("GHOST TRANSPARENCY", 163, transparency, false, function(v)
    transparency = v
end)

local button = create("TextButton", {
    Position = UDim2.fromOffset(15, 210),
    Size = UDim2.fromOffset(260, 35),
    BackgroundColor3 = Color3.fromRGB(30, 30, 38),
    TextColor3 = Color3.fromRGB(235, 235, 240),
    Text = "[ N ]   ENABLE PHASE",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false
}, frame)

corner(button, 8)

-- Character effects

local function restore()
    for part, data in pairs(original) do
        if part.Parent then
            part.CanCollide = data.collision
            part.LocalTransparencyModifier = data.transparency
        end
    end

    table.clear(original)

    if highlight then
        highlight:Destroy()
        highlight = nil
    end
end

local function createHighlight()
    local character = player.Character
    if not character then return end

    if highlight then highlight:Destroy() end

    highlight = create("Highlight", {
        Name = "PhaseHighlight",
        Adornee = character,
        DepthMode = Enum.HighlightDepthMode.Occluded,
        FillTransparency = 0.9,
        OutlineTransparency = 1 - glow,
        FillColor = Color3.fromHSV(hue, 0.85, 1),
        OutlineColor = Color3.fromHSV(hue, 0.85, 1)
    }, character)
end

local function toggle()
    enabled = not enabled

    if enabled then
        createHighlight()

        status.Text = "●  PHASE MODE ACTIVE"
        button.Text = "[ N ]   DISABLE PHASE"

        animate(button, {
            BackgroundColor3 = Color3.fromHSV(hue, 0.6, 0.3)
        })

        updateColor()
    else
        restore()

        status.Text = "●  PHYSICAL MODE"
        status.TextColor3 = Color3.fromRGB(130, 130, 145)

        button.Text = "[ N ]   ENABLE PHASE"

        animate(button, {
            BackgroundColor3 = Color3.fromRGB(30, 30, 38)
        })
    end
end

-- Collision controller

connect(RunService.PreSimulation, function()
    if not enabled then return end

    local character = player.Character
    if not character then return end

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if not original[part] then
                original[part] = {
                    collision = part.CanCollide,
                    transparency = part.LocalTransparencyModifier
                }
            end

            part.CanCollide = false

            part.LocalTransparencyModifier = math.max(
                original[part].transparency,
                transparency
            )
        end
    end
end)

-- Animated glow

connect(RunService.RenderStepped, function()
    if enabled and highlight then
        local pulse = 0.9 + math.sin(os.clock() * 3) * 0.1

        highlight.OutlineTransparency =
            1 - glow * pulse

        highlight.FillTransparency =
            1 - glow * 0.15

        border.Transparency =
            0.45 - math.sin(os.clock() * 2) * 0.15
    else
        border.Transparency = 0.6
    end
end)

-- Keybind

connect(UIS.InputBegan, function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.N then
        toggle()
    end
end)

connect(button.Activated, toggle)

-- Respawn

connect(player.CharacterAdded, function(character)
    restore()

    if enabled then
        createHighlight()
    end
end)

-- GUI dragging

local dragging = false
local dragStart
local startPosition

connect(title.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
    end
end)

connect(UIS.InputChanged, function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Cleanup

gui.Destroying:Connect(function()
    enabled = false
    restore()

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
end)

-- Opening animation

local scale = create("UIScale", {
    Scale = 0.85
}, frame)

animate(scale, {Scale = 1}, 0.5)

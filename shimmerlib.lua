local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")

local Library = {}

local THEME = {
    Bg         = Color3.fromRGB(0, 0, 0),
    BgInner    = Color3.fromRGB(12, 10, 8),
    BgText     = Color3.fromRGB(8, 8, 8),
    Stroke     = Color3.fromRGB(70, 55, 30),
    Gold       = Color3.fromRGB(212, 175, 55),
    GoldDark   = Color3.fromRGB(160, 120, 25),
    GoldBright = Color3.fromRGB(255, 250, 220),
    Text       = Color3.fromRGB(230, 220, 200),
    TextGold   = Color3.fromRGB(240, 210, 130),
    TextBlack  = Color3.fromRGB(25, 18, 5),
}

local function make(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r)
    make("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function stroke(o, c, t)
    make("UIStroke", { Color = c, Thickness = t }, o)
end

function Library:CreateWindow(opts)
    opts = opts or {}
    local title  = opts.Title  or "Panel"
    local width  = opts.Width  or 200
    local height = opts.Height or 420

    if CoreGui:FindFirstChild("ShimmerLib") then
        CoreGui.ShimmerLib:Destroy()
    end

    local gui = make("ScreenGui", {
        Name = "ShimmerLib",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 100,
    }, CoreGui)

    local win = make("Frame", {
        Size = UDim2.fromOffset(width, height),
        Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2),
        BackgroundColor3 = THEME.Bg,
        BorderSizePixel = 0,
        Active = true,
    }, gui)
    corner(win, 12)
    stroke(win, THEME.Stroke, 1.5)

    local bar = make("Frame", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = THEME.BgInner,
        BorderSizePixel = 0,
        Active = true,
    }, win)
    corner(bar, 12)

    make("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = THEME.TextGold,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, bar)

    local closeBtn = make("TextButton", {
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(1, -26, 0, 4),
        BackgroundColor3 = Color3.fromRGB(20, 15, 10),
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
    }, bar)
    corner(closeBtn, 4)
    closeBtn.Activated:Connect(function() gui:Destroy() end)

    local dragging, dragStart, startPos
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = i.Position
            startPos  = win.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - dragStart
            win.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local textArea = make("ScrollingFrame", {
        Size = UDim2.new(1, -16, 1, -152),
        Position = UDim2.fromOffset(8, 36),
        BackgroundColor3 = THEME.BgText,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.GoldDark,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true,
    }, win)
    corner(textArea, 6)
    stroke(textArea, THEME.Stroke, 1)

    local textLabel = make("TextLabel", {
        Size = UDim2.new(1, -8, 0, 0),
        Position = UDim2.fromOffset(4, 4),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = THEME.Text,
        Font = Enum.Font.Code,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
    }, textArea)

    local lines = {}
    local Window = {
        Gui = gui,
        Frame = win,
        TextLabel = textLabel,
        Scroll = textArea,
        Lines = lines,
        Buttons = {},
    }

    local function refreshCanvas()
        textArea.CanvasSize = UDim2.new(0, 0, 0, textLabel.AbsoluteSize.Y + 8)
    end

    function Window:AppendLine(text)
        lines[#lines + 1] = tostring(text)
        textLabel.Text = table.concat(lines, "\n")
        task.defer(function()
            refreshCanvas()
            local bottom = math.max(0, textArea.CanvasSize.Y.Offset - textArea.AbsoluteWindowSize.Y)
            textArea.CanvasPosition = Vector2.new(0, bottom)
        end)
    end

    function Window:SetText(text)
        lines = { tostring(text) }
        Window.Lines = lines
        textLabel.Text = tostring(text)
        task.defer(refreshCanvas)
    end

    function Window:ClearText()
        lines = {}
        Window.Lines = lines
        textLabel.Text = ""
        textArea.CanvasSize = UDim2.new(0, 0, 0, 0)
    end

    function Window:GetText()
        return table.concat(lines, "\n")
    end

    local btnContainer = make("Frame", {
        Size = UDim2.new(1, -16, 0, 108),
        Position = UDim2.new(0, 8, 1, -108),
        BackgroundTransparency = 1,
    }, win)
    make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, btnContainer)

    function Window:AddButton(o)
        o = o or {}
        local name     = o.Name or "Button"
        local callback = o.Callback or function() end
        local order    = #Window.Buttons + 1

        local btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = THEME.Gold,
            BorderSizePixel = 0,
            Text = name,
            TextColor3 = THEME.TextBlack,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            AutoButtonColor = false,
            LayoutOrder = order,
        }, btnContainer)
        corner(btn, 8)
        stroke(btn, THEME.GoldDark, 1)

        local grad = make("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0,    THEME.GoldDark),
                ColorSequenceKeypoint.new(0.4,  THEME.Gold),
                ColorSequenceKeypoint.new(0.5,  THEME.GoldBright),
                ColorSequenceKeypoint.new(0.6,  THEME.Gold),
                ColorSequenceKeypoint.new(1,    THEME.GoldDark),
            }),
            Offset = Vector2.new(-1, 0),
            Rotation = 15,
        }, btn)

        task.spawn(function()
            task.wait((order - 1) * 0.25)
            while grad.Parent do
                grad.Offset = Vector2.new(-1, 0)
                TweenService:Create(
                    grad,
                    TweenInfo.new(1.6, Enum.EasingStyle.Linear),
                    { Offset = Vector2.new(1, 0) }
                ):Play()
                task.wait(1.9)
            end
        end)

        btn.MouseEnter:Connect(function()
            btn.TextColor3 = Color3.fromRGB(60, 45, 20)
        end)
        btn.MouseLeave:Connect(function()
            btn.TextColor3 = THEME.TextBlack
        end)

        btn.Activated:Connect(function()
            local ok, err = pcall(callback)
            if not ok then
                Window:AppendLine("[ERROR] " .. tostring(err))
            end
        end)

        Window.Buttons[#Window.Buttons + 1] = btn
        return btn
    end

    return Window
end

return Library

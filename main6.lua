-- Wind Hub UI v14: чёрный премиум, вкладки слева, карточки в одну колонку
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = { Version = 14 }

local THEME = {
    bg        = Color3.fromRGB(0, 0, 0),
    card      = Color3.fromRGB(28, 28, 30),
    cardA     = Color3.fromRGB(30, 30, 36),
    cardB     = Color3.fromRGB(48, 38, 80),
    inner     = Color3.fromRGB(16, 16, 18),
    stroke    = Color3.fromRGB(46, 46, 49),
    tabActive = Color3.fromRGB(30, 30, 32),
    accent    = Color3.fromRGB(236, 236, 240),
    off       = Color3.fromRGB(50, 50, 53),
    knobOff   = Color3.fromRGB(98, 98, 102),
    text      = Color3.fromRGB(244, 244, 246),
    dim       = Color3.fromRGB(112, 112, 118),
    value     = Color3.fromRGB(116, 222, 140),
    gradA     = Color3.fromRGB(92, 112, 255),
    gradB     = Color3.fromRGB(172, 92, 246),
}

local WIDTH, HEIGHT = 686, 450
local HEADER = 68
local SIDEBAR = 222
local FOOTER = 58
local CARD_H, GAP_Y, SECTION_H = 44, 5, 30

local ICONS = {
    ["search"] = { 16898613699, Vector2.new(918, 857) },
    ["x"] = { 16898613869, Vector2.new(869, 906) },
    ["chevron-down"] = { 16898612819, Vector2.new(196, 918) },
}

local TWEEN = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function move(obj, props, animate)
    if animate then
        TweenService:Create(obj, TWEEN, props):Play()
    else
        for k, v in pairs(props) do obj[k] = v end
    end
end

local function font(weight)
    return Font.new("rbxasset://fonts/families/Montserrat.json", weight or Enum.FontWeight.SemiBold)
end

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, r)
    new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, obj)
end

local function stroke(obj, color, transparency)
    return new("UIStroke", {
        Color = color or THEME.stroke, Thickness = 1, Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, obj)
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function gradient(obj, a, b, rotation)
    return new("UIGradient", {
        Color = ColorSequence.new(a or THEME.gradA, b or THEME.gradB), Rotation = rotation or 0,
    }, obj)
end

-- кнопка слегка "вжимается" при нажатии
local function pressable(button, target)
    local obj = target or button
    local s = obj:FindFirstChildOfClass("UIScale") or new("UIScale", {}, obj)
    local function to(v) move(s, { Scale = v }, true) end
    button.InputBegan:Connect(function(input) if isPress(input) then to(0.97) end end)
    button.InputEnded:Connect(function(input) if isPress(input) then to(1) end end)
    button.MouseLeave:Connect(function() to(1) end)
end

local function icon(parent, name, size, position, color)
    local data = ICONS[name]
    return new("ImageLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = position,
        AnchorPoint = Vector2.new(0.5, 0.5), Image = "rbxassetid://" .. data[1],
        ImageRectSize = Vector2.new(48, 48), ImageRectOffset = data[2], ImageColor3 = color,
    }, parent)
end

local function label(parent, extra)
    local props = {
        BackgroundTransparency = 1, FontFace = font(), TextSize = 13,
        TextColor3 = THEME.text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for k, v in pairs(extra) do props[k] = v end
    return new("TextLabel", props, parent)
end

local function guiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    local ok, core = pcall(function()
        local c = game:GetService("CoreGui")
        local _ = c:GetChildren()
        return c
    end)
    if ok then return core end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local function makeSlider(holder, o, page, connect)
    local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
    local format = o.Format or tostring
    local log = o.Log == true and min > 0
    local value = math.clamp(o.Value or min, min, max)

    label(holder, {
        Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -130, 0, 22), Text = o.Title,
    })
    local box = new("TextBox", {
        Size = UDim2.fromOffset(92, 22), Position = UDim2.new(1, -106, 0, 8),
        BackgroundColor3 = THEME.inner, BorderSizePixel = 0, FontFace = font(), TextSize = 12,
        TextColor3 = THEME.text, ClearTextOnFocus = true,
        PlaceholderText = format(min) .. " - " .. format(max), PlaceholderColor3 = THEME.dim,
    }, holder)
    corner(box, 7)
    local border = stroke(box)

    local hit = new("TextButton", {
        Size = UDim2.new(1, -36, 0, 20), Position = UDim2.fromOffset(18, 35),
        BackgroundTransparency = 1, Text = "",
    }, holder)
    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0.5, -2),
        BackgroundColor3 = THEME.off, BorderSizePixel = 0,
    }, hit)
    corner(bar, 2)
    local fill = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, bar)
    gradient(fill)
    corner(fill, 2)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 12), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = THEME.text, BorderSizePixel = 0, ZIndex = 2,
    }, bar)
    corner(knob, 6)

    local function draw()
        box.Text = format(value)
        local rel = log and math.log(value / min) / math.log(max / min) or (value - min) / (max - min)
        rel = math.clamp(rel, 0, 1)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
    end
    local function set(v)
        value = math.clamp(v, min, max)
        draw()
        if o.Callback then task.spawn(o.Callback, value) end
    end
    local function fromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        if log then
            local v = min * (max / min) ^ rel
            local unit = 10 ^ (math.floor(math.log10(v)) - 2)
            set(math.floor(v / unit + 0.5) * unit)
        else
            set(min + math.floor(rel * (max - min) / step + 0.5) * step)
        end
    end

    local dragging = false
    hit.InputBegan:Connect(function(input)
        if isPress(input) then
            dragging = true
            page.ScrollingEnabled = false
            fromX(input.Position.X)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and isMove(input) then fromX(input.Position.X) end
    end)
    connect(UIS.InputEnded, function(input)
        if dragging and isPress(input) then
            dragging = false
            page.ScrollingEnabled = true
        end
    end)
    box.Focused:Connect(function() border.Color = THEME.accent end)
    box.FocusLost:Connect(function()
        border.Color = THEME.stroke
        local num, suffix = box.Text:gsub(",", "."):match("^%s*([%d%.]+)%s*([kKmMbBtT]?)%s*$")
        num = tonumber(num)
        if num then
            local mult = { k = 1e3, m = 1e6, b = 1e9, t = 1e12 }
            set(num * (mult[suffix:lower()] or 1))
        else
            draw()
        end
    end)
    draw()
end

-- градиент на карточке и цветная рамка при наведении
local function decorate(frame)
    local shade, bright = Color3.fromRGB(215, 215, 220), Color3.new(1, 1, 1)
    frame.BackgroundColor3 = shade
    gradient(frame, THEME.cardA, THEME.cardB, 8)
    local line = stroke(frame, bright, 0.88)
    gradient(line)
    frame.MouseEnter:Connect(function()
        move(frame, { BackgroundColor3 = bright }, true)
        move(line, { Transparency = 0.25 }, true)
    end)
    frame.MouseLeave:Connect(function()
        move(frame, { BackgroundColor3 = shade }, true)
        move(line, { Transparency = 0.88 }, true)
    end)
end

-- вытянутый переключатель, как на образце
local function makeSwitch(parent)
    local box = new("Frame", {
        Size = UDim2.fromOffset(52, 22), Position = UDim2.new(1, -66, 0.5, -11), BorderSizePixel = 0,
    }, parent)
    corner(box, 11)
    local border = stroke(box, THEME.knobOff, 0.5)
    local grad = gradient(box)
    local knob = new("Frame", { Size = UDim2.fromOffset(28, 16), BorderSizePixel = 0 }, box)
    corner(knob, 8)
    return function(state, animate)
        grad.Enabled = state
        move(box, { BackgroundColor3 = state and Color3.new(1, 1, 1) or THEME.off }, animate)
        move(border, { Transparency = state and 1 or 0.5 }, animate)
        move(knob, {
            BackgroundColor3 = state and Color3.new(1, 1, 1) or THEME.knobOff,
            Position = UDim2.fromOffset(state and 21 or 3, 3),
        }, animate)
    end
end

-- общая логика выпадающего списка (внутри своей карточки)
local function makeDropdown(frame, o, onResize)
    local multi = o.Multi == true
    local selected = {}
    if multi then
        for _, v in ipairs(o.Value or {}) do selected[v] = true end
    elseif o.Value then
        selected[o.Value] = true
    end
    local function chosen()
        local out = {}
        for _, v in ipairs(o.Values) do
            if selected[v] then table.insert(out, v) end
        end
        return out
    end

    local open = false
    local head = new("TextButton", {
        Size = UDim2.new(1, 0, 0, CARD_H), BackgroundTransparency = 1, Text = "",
    }, frame)
    label(head, {
        Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0, 110, 1, 0), Text = o.Title,
    })
    local value = label(head, {
        Position = UDim2.fromOffset(128, 0), Size = UDim2.new(1, -168, 1, 0),
        TextSize = 12, TextColor3 = Color3.fromRGB(165, 165, 170),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    local arrow = icon(head, "chevron-down", 15, UDim2.new(1, -24, 0.5, 0), THEME.dim)

    local options = {}
    local function redraw()
        local c = chosen()
        value.Text = #c > 0 and table.concat(c, ", ") or "-"
        for v, opt in pairs(options) do
            opt.button.BackgroundTransparency = selected[v] and 0 or 1
            opt.text.TextColor3 = selected[v] and THEME.text or THEME.dim
        end
    end
    for i, v in ipairs(o.Values) do
        local b = new("TextButton", {
            Position = UDim2.fromOffset(8, CARD_H + (i - 1) * 30), Size = UDim2.new(1, -16, 0, 28),
            BackgroundColor3 = THEME.stroke, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
        }, frame)
        corner(b, 7)
        local t = label(b, {
            Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = v, TextSize = 12,
        })
        options[v] = { button = b, text = t }
        b.Activated:Connect(function()
            if multi then
                selected[v] = not selected[v] or nil
            else
                selected = { [v] = true }
            end
            redraw()
            if o.Callback then
                if multi then task.spawn(o.Callback, chosen()) else task.spawn(o.Callback, v) end
            end
        end)
    end
    head.Activated:Connect(function()
        open = not open
        move(arrow, { Rotation = open and 180 or 0 }, true)
        onResize(open and CARD_H + #o.Values * 30 + 6 or CARD_H)
    end)
    redraw()
end

function Library:CreateWindow(opts)
    opts = opts or {}
    local title = opts.Title or "Wind Hub"
    local subtitle = opts.Subtitle or "discord.gg/bPQP4yDcXc"
    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
    local parent = guiParent()
    local guiName = "WindUILite_" .. title

    local old = parent:FindFirstChild(guiName)
    if old then old:Destroy() end

    local gui = new("ScreenGui", {
        Name = guiName, ResetOnSpawn = false, DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parent)

    local conns = {}
    local function connect(signal, fn)
        table.insert(conns, signal:Connect(fn))
    end
    gui.Destroying:Connect(function()
        for _, c in ipairs(conns) do c:Disconnect() end
    end)

    local main = new("Frame", {
        Size = UDim2.fromOffset(WIDTH, HEIGHT), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = THEME.bg,
        BorderSizePixel = 0, Visible = opts.Visible == true, Active = true,
    }, gui)
    corner(main, 20)
    stroke(main, THEME.stroke, 0.35)

    local scale = new("UIScale", {}, main)
    local fitScale = 1
    local camera = workspace.CurrentCamera
    local function fit()
        local view = camera and camera.ViewportSize
        if view and view.X > 0 then
            fitScale = math.min(1, (view.X - 20) / WIDTH, (view.Y - 20) / HEIGHT)
            scale.Scale = fitScale
        end
    end
    fit()
    if camera then connect(camera:GetPropertyChangedSignal("ViewportSize"), fit) end

    -- ===== Шапка =====
    local header = new("Frame", {
        Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, Active = true,
    }, main)
    label(header, {
        Position = UDim2.fromOffset(26, 14), Size = UDim2.fromOffset(260, 22),
        Text = title, TextSize = 19,
    })
    label(header, {
        Position = UDim2.fromOffset(26, 37), Size = UDim2.fromOffset(260, 16),
        Text = subtitle, TextSize = 11, TextColor3 = THEME.dim,
    })

    local function headerButton(offset)
        local b = new("TextButton", {
            Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, offset, 0, 18),
            BackgroundColor3 = THEME.card, BackgroundTransparency = 1, BorderSizePixel = 0,
            Text = "", AutoButtonColor = false,
        }, header)
        corner(b, 8)
        b.MouseEnter:Connect(function() b.BackgroundTransparency = 0 end)
        b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
        return b
    end
    local close = headerButton(-48)
    icon(close, "x", 19, UDim2.fromScale(0.5, 0.5), THEME.dim)
    local minimize = headerButton(-80)
    new("Frame", {
        Size = UDim2.fromOffset(12, 2), Position = UDim2.new(0.5, -6, 0.5, -1),
        BackgroundColor3 = THEME.dim, BorderSizePixel = 0,
    }, minimize)
    local searchButton = headerButton(-112)
    icon(searchButton, "search", 16, UDim2.fromScale(0.5, 0.5), THEME.dim)

    local search = new("TextBox", {
        Position = UDim2.new(1, -302, 0, 19), Size = UDim2.fromOffset(182, 28),
        BackgroundColor3 = THEME.card, BorderSizePixel = 0, Text = "", PlaceholderText = "Search",
        PlaceholderColor3 = THEME.dim, TextColor3 = THEME.text, FontFace = font(),
        TextSize = 12, ClearTextOnFocus = false, Visible = false,
    }, header)
    corner(search, 9)
    searchButton.Activated:Connect(function()
        search.Visible = not search.Visible
        if search.Visible then search:CaptureFocus() else search.Text = "" end
    end)

    -- ===== Боковая панель =====
    local pill = new("Frame", {
        Position = UDim2.fromOffset(14, HEADER + 8), Size = UDim2.fromOffset(192, 40),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Visible = false,
    }, main)
    corner(pill, 13)
    gradient(pill, Color3.fromRGB(42, 48, 98), Color3.fromRGB(52, 32, 76))
    local pillStroke = stroke(pill, Color3.new(1, 1, 1), 0.45)
    gradient(pillStroke)

    local sidebar = new("ScrollingFrame", {
        Position = UDim2.fromOffset(14, HEADER + 8), Size = UDim2.fromOffset(192, HEIGHT - HEADER - FOOTER - 12),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2,
    }, main)
    new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)

    local lp = Players.LocalPlayer
    local profile = new("TextButton", {
        Size = UDim2.fromOffset(192, 46), Position = UDim2.new(0, 14, 1, -54),
        BackgroundColor3 = THEME.card, BackgroundTransparency = 1, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false,
    }, main)
    corner(profile, 13)
    local avatar = new("ImageLabel", {
        Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(6, 6),
        BackgroundColor3 = THEME.card, BorderSizePixel = 0,
    }, profile)
    corner(avatar, 17)
    gradient(stroke(avatar, Color3.new(1, 1, 1)), nil, nil, 45)
    local mask = label(avatar, {
        Size = UDim2.fromScale(1, 1), Text = "?", TextSize = 16, Visible = false,
        FontFace = font(Enum.FontWeight.Bold), TextXAlignment = Enum.TextXAlignment.Center,
    })
    local nick = label(profile, {
        Position = UDim2.fromOffset(50, 7), Size = UDim2.new(1, -56, 0, 17), Text = lp.DisplayName,
    })
    local userName = label(profile, {
        Position = UDim2.fromOffset(50, 24), Size = UDim2.new(1, -56, 0, 15), Text = "@" .. lp.Name,
        TextSize = 10, TextColor3 = THEME.dim,
    })
    local hidden, avatarImage = false, ""
    local function drawProfile()
        avatar.Image = hidden and "" or avatarImage
        mask.Visible = hidden
        nick.Text = hidden and "Скрыто" or lp.DisplayName
        userName.Text = hidden and "@скрыт" or ("@" .. lp.Name)
        nick.TextColor3 = hidden and THEME.dim or THEME.text
        for _, item in ipairs({ { nick, 7 }, { userName, 24 } }) do
            item[1].TextTransparency = 1
            item[1].Position = UDim2.fromOffset(62, item[2])
            move(item[1], { TextTransparency = 0, Position = UDim2.fromOffset(50, item[2]) }, true)
        end
        avatar.Rotation = -180
        move(avatar, { Rotation = 0 }, true)
    end
    pressable(profile)
    profile.MouseEnter:Connect(function() move(profile, { BackgroundTransparency = 0 }, true) end)
    profile.MouseLeave:Connect(function() move(profile, { BackgroundTransparency = 1 }, true) end)
    profile.Activated:Connect(function()
        hidden = not hidden
        drawProfile()
    end)
    task.spawn(function()
        local ok, image = pcall(function()
            return Players:GetUserThumbnailAsync(lp.UserId,
                Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and avatar.Parent then
            avatarImage = image
            if not hidden then avatar.Image = image end
        end
    end)

    local pageH = HEIGHT - HEADER - 8
    local pages = new("Frame", {
        Position = UDim2.fromOffset(SIDEBAR, HEADER), Size = UDim2.fromOffset(WIDTH - SIDEBAR - 14, pageH),
        BackgroundTransparency = 1, ClipsDescendants = true,
    }, main)

    local veil = new("Frame", {
        Position = pages.Position, Size = pages.Size, BackgroundColor3 = THEME.bg,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4,
    }, main)

    -- мягкое затухание снизу
    local fade = new("Frame", {
        Position = UDim2.fromOffset(SIDEBAR, HEIGHT - 40), Size = UDim2.fromOffset(WIDTH - SIDEBAR - 22, 32),
        BackgroundColor3 = THEME.bg, BorderSizePixel = 0, ZIndex = 5,
    }, main)
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new(1, 0),
    }, fade)

    local tabs, current = {}, nil
    local capturing = false

    local function relayout(animate)
        if not current then return end
        local query = search.Text:lower()
        local function matches(text) return text:lower():find(query, 1, true) ~= nil end
        local y, pinned = 0, {}
        for _, item in ipairs(current.items) do
            local visible = query == "" or matches(item.name())
                or (item.group ~= nil and matches(item.group()))
            item.frame.Visible = visible
            if item.headerLabel then item.headerLabel.Visible = visible end
            if visible and item.pinned then
                table.insert(pinned, item)
            elseif visible then
                if item.header then
                    if not item.headerLabel then
                        item.headerLabel = label(current.page, {
                            Size = UDim2.new(1, -16, 0, SECTION_H - 6), Text = item.header,
                            TextColor3 = THEME.dim, TextSize = 12,
                        })
                    end
                    item.headerLabel.Position = UDim2.fromOffset(12, y + 4)
                    y = y + SECTION_H
                end
                move(item.frame, {
                    Position = UDim2.fromOffset(1, y), Size = UDim2.new(1, -10, 0, item.height),
                }, animate)
                y = y + item.height + GAP_Y
            end
        end
        if #pinned > 0 then
            y = y + 4
            for _, item in ipairs(pinned) do
                local right = item.pinned == "Right"
                move(item.frame, {
                    Position = right and UDim2.new(0.5, -1, 0, y) or UDim2.fromOffset(1, y),
                    Size = UDim2.new(0.5, -8, 0, item.height),
                }, animate)
            end
            y = y + CARD_H + GAP_Y
        end
        current.page.CanvasSize = UDim2.fromOffset(0, y + 30)
    end

    local switchId = 0
    local popInfo = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    -- карточки появляются по очереди сверху вниз
    local function popIn(tab)
        switchId = switchId + 1
        local id = switchId
        for i, item in ipairs(tab.items) do
            local s = item.frame:FindFirstChildOfClass("UIScale") or new("UIScale", {}, item.frame)
            s.Scale = 0.82
            task.delay(math.min(i - 1, 9) * 0.04, function()
                if id == switchId then
                    TweenService:Create(s, popInfo, { Scale = 1 }):Play()
                else
                    s.Scale = 1
                end
            end)
        end
    end

    local function select(tab)
        if current == tab then return end
        local first = current == nil
        current = tab
        for _, t in ipairs(tabs) do
            local active = t == tab
            t.page.Visible = active
            move(t.text, {
                TextColor3 = active and THEME.text or THEME.dim,
                Position = UDim2.fromOffset(active and 18 or 12, 0),
            }, not first)
        end
        pill.Visible = true
        move(pill, { Position = UDim2.fromOffset(14, HEADER + 8 + (tab.index - 1) * 42) }, not first)
        search.Text = ""
        relayout()
        -- новая страница выезжает сбоку и проявляется
        tab.page.Position = UDim2.fromOffset(40, 0)
        veil.BackgroundTransparency = 0
        move(tab.page, { Position = UDim2.fromOffset(0, 0) }, true)
        move(veil, { BackgroundTransparency = 1 }, true)
        popIn(tab)
    end

    connect(search:GetPropertyChangedSignal("Text"), function() relayout() end)

    local function addTab(name)
        local button = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = #tabs + 1,
        }, sidebar)
        local text = label(button, {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -20, 1, 0),
            Text = name, TextColor3 = THEME.dim, TextSize = 14,
        })
        local page = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.knobOff,
            CanvasSize = UDim2.new(), Visible = false,
        }, pages)

        local tab = { page = page, items = {}, text = text, index = #tabs + 1 }
        table.insert(tabs, tab)
        button.Activated:Connect(function() select(tab) end)
        button.MouseEnter:Connect(function()
            if current ~= tab then move(text, { TextColor3 = THEME.text }, true) end
        end)
        button.MouseLeave:Connect(function()
            if current ~= tab then move(text, { TextColor3 = THEME.dim }, true) end
        end)
        if not current then select(tab) end
        return tab
    end

    local pending = {}

    -- after: вставить сразу после этого элемента (настройки под своим переключателем)
    local function addItem(tab, item, after)
        local index = after and table.find(tab.items, after)
        if index then
            table.insert(tab.items, index + 1, item)
        else
            table.insert(tab.items, item)
        end
        return item
    end

    local function card(tab, class, name, extra, after)
        local props = { BackgroundColor3 = THEME.card, BorderSizePixel = 0, ClipsDescendants = true }
        if class == "TextButton" then
            props.Text = ""
            props.AutoButtonColor = false
        end
        local frame = new(class, props, tab.page)
        corner(frame, 13)
        decorate(frame)
        local item = { frame = frame, height = CARD_H, name = name }
        if extra then
            for k, v in pairs(extra) do item[k] = v end
        end
        addItem(tab, item, after)
        return frame, item
    end

    local function dropdownCard(tab, o, extra, after)
        local frame, item = card(tab, "Frame", function() return o.Title end, extra, after)
        makeDropdown(frame, o, function(height)
            item.height = height
            relayout(true)
        end)
        return item
    end

    local function sliderCard(tab, o, extra, after)
        extra = extra or {}
        extra.height = 62
        local frame, item = card(tab, "Frame", function() return o.Title end, extra, after)
        makeSlider(frame, o, tab.page, connect)
        return item
    end

    local function switchCard(tab, o, api, extra, after)
        local state = o.Value == true
        local frame, item = card(tab, "Frame", function() return o.Title end, extra, after)
        local head = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
        }, frame)
        label(head, {
            Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -90, 1, 0), Text = o.Title,
        })
        local draw = makeSwitch(head)
        draw(state, false)
        function api:Set(v)
            state = v == true
            draw(state, true)
            if o.Callback then task.spawn(o.Callback, state) end
        end
        pressable(head, frame)
        head.Activated:Connect(function() api:Set(not state) end)
        return item
    end

    local function buttonCard(tab, o, extra, after)
        local btn = new("TextButton", {
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Text = "",
            AutoButtonColor = false, ClipsDescendants = true,
        }, tab.page)
        corner(btn, 13)
        local grad = gradient(btn)
        local text = label(btn, {
            Size = UDim2.fromScale(1, 1), Text = o.Title, FontFace = font(Enum.FontWeight.Bold),
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        pressable(btn, text)
        -- при наведении градиент плавно смещается
        btn.MouseEnter:Connect(function() move(grad, { Offset = Vector2.new(0.25, 0) }, true) end)
        btn.MouseLeave:Connect(function() move(grad, { Offset = Vector2.zero }, true) end)
        local item = { frame = btn, height = CARD_H, name = function() return o.Title end }
        if extra then
            for k, v in pairs(extra) do item[k] = v end
        end
        addItem(tab, item, after)
        btn.Activated:Connect(function()
            if o.Callback then task.spawn(o.Callback) end
        end)
        return item
    end

    local builders = {}

    function builders.Toggle(tab, o, api)
        local parentItem = switchCard(tab, o, api, { header = o.Title })
        local last = parentItem
        local function child()
            return { group = parentItem.name }, last
        end
        function api:Toggle(t)
            last = switchCard(tab, t, {}, child())
            relayout()
            return api
        end
        function api:Slider(d)
            last = sliderCard(tab, d, child())
            relayout()
            return api
        end
        function api:Dropdown(d)
            last = dropdownCard(tab, d, child())
            relayout()
            return api
        end
        function api:Button(b)
            last = buttonCard(tab, b, child())
            relayout()
            return api
        end
    end

    function builders.Dropdown(tab, o)
        dropdownCard(tab, o)
    end

    function builders.Slider(tab, o)
        sliderCard(tab, o)
    end

    function builders.Button(tab, o)
        buttonCard(tab, o, { pinned = o.Pinned })
    end

    function builders.Input(tab, o)
        local frame = card(tab, "Frame", function() return o.Title end)
        local box = new("TextBox", {
            Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0),
            BackgroundTransparency = 1, Text = o.Value or "", PlaceholderText = o.Title,
            PlaceholderColor3 = THEME.dim, ClearTextOnFocus = false, ClipsDescendants = true,
            FontFace = font(), TextSize = 12, TextColor3 = THEME.text,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, frame)
        box.FocusLost:Connect(function() o.Callback(box.Text) end)
    end

    function builders.Stats(tab, o, api)
        local frame = new("Frame", { BorderSizePixel = 0 }, tab.page)
        corner(frame, 13)
        decorate(frame)
        local item = addItem(tab, {
            frame = frame, header = "Statistics", height = 44,
            name = function() return "Statistics" end,
        })
        local lines = {}
        function api:Set(rows)
            local y = 10
            for i, row in ipairs(rows) do
                local height = row.sub and 36 or 21
                local l = lines[i]
                if not l then
                    local holder = new("Frame", { BackgroundTransparency = 1 }, frame)
                    l = {
                        holder = holder,
                        name = label(holder, {
                            Size = UDim2.fromOffset(112, 18), TextColor3 = THEME.dim, TextSize = 12,
                        }),
                        value = label(holder, {
                            Position = UDim2.fromOffset(118, 0), Size = UDim2.new(1, -118, 0, 18),
                            TextColor3 = THEME.value, TextSize = 12,
                        }),
                        sub = label(holder, {
                            Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 14),
                            TextSize = 10, TextColor3 = THEME.dim,
                        }),
                    }
                    lines[i] = l
                end
                l.holder.Position = UDim2.fromOffset(16, y)
                l.holder.Size = UDim2.new(1, -32, 0, height)
                l.name.Text = row.name
                l.value.Text = row.value
                l.sub.Text = row.sub or ""
                y = y + height
            end
            if y + 10 ~= item.height then
                item.height = y + 10
                relayout()
            end
        end
    end

    function builders.Label(tab, text)
        local frame = card(tab, "Frame", function() return text end)
        label(frame, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), Text = text })
    end

    function builders.Divider(tab)
        local frame = new("Frame", { BackgroundColor3 = THEME.stroke, BorderSizePixel = 0 }, tab.page)
        addItem(tab, { frame = frame, height = 1, name = function() return "" end })
    end

    function builders.Keybind(tab, o)
        local btn = card(tab, "TextButton", function() return o.Title end)
        label(btn, {
            Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -120, 1, 0), Text = o.Title,
        })
        local value = label(btn, {
            Position = UDim2.new(1, -106, 0.5, -12), Size = UDim2.fromOffset(92, 24),
            Text = toggleKey.Name, TextSize = 11,
            BackgroundTransparency = 0, BackgroundColor3 = THEME.inner,
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        corner(value, 7)
        btn.Activated:Connect(function()
            capturing = true
            value.Text = "..."
        end)
        connect(UIS.InputBegan, function(input)
            if not capturing or value.Text ~= "..." then return end
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if input.KeyCode ~= Enum.KeyCode.Escape then
                toggleKey = input.KeyCode
                if o.Callback then task.spawn(o.Callback, toggleKey) end
            end
            value.Text = toggleKey.Name
            task.defer(function() capturing = false end)
        end)
    end

    local function makeApi(getTab)
        local Api = {}
        for kind, build in pairs(builders) do
            Api[kind] = function(_, o)
                local result = {}
                local queued = {}
                if kind == "Toggle" then
                    for _, name in ipairs({ "Toggle", "Slider", "Dropdown", "Button" }) do
                        result[name] = function(_, d)
                            table.insert(queued, { name, d })
                            return result
                        end
                    end
                end
                local function run(tab)
                    build(tab, o, result)
                    for _, q in ipairs(queued) do result[q[1]](result, q[2]) end
                    relayout()
                end
                local tab = getTab()
                if tab then run(tab) else table.insert(pending, run) end
                return result
            end
        end
        return Api
    end

    local lastTab = nil
    local Window = makeApi(function() return lastTab end)

    function Window:Section(o)
        local tab = addTab(o.Title)
        lastTab = tab
        for _, run in ipairs(pending) do run(tab) end
        table.clear(pending)
        return makeApi(function() return tab end)
    end

    local notes = new("Frame", {
        Size = UDim2.new(0, 270, 1, -20), Position = UDim2.new(1, -280, 0, 10),
        BackgroundTransparency = 1,
    }, gui)
    new("UIListLayout", {
        Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
    }, notes)

    function Window:Notify(o)
        local holder = new("Frame", {
            Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1,
        }, notes)
        local n = new("TextLabel", {
            Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(300, 0),
            BackgroundColor3 = THEME.bg, BorderSizePixel = 0, FontFace = font(), TextSize = 12,
            TextColor3 = THEME.text, TextWrapped = true,
            Text = (o.Title or "") .. "\n" .. (o.Content or ""),
        }, holder)
        corner(n, 13)
        gradient(stroke(n, Color3.new(1, 1, 1)))
        move(n, { Position = UDim2.fromOffset(0, 0) }, true)
        task.delay(o.Duration or 4, function()
            move(n, { Position = UDim2.fromOffset(300, 0) }, true)
            task.wait(0.25)
            holder:Destroy()
        end)
    end

    -- кнопка возврата: на телефоне всегда, на ПК после сворачивания
    local touchOnly = UIS.TouchEnabled and not UIS.KeyboardEnabled
    local minimized = false
    local opener = new("TextButton", {
        Size = UDim2.fromOffset(104, 34), Position = UDim2.new(0, 10, 0.5, -17),
        BackgroundColor3 = THEME.bg, BorderSizePixel = 0, Text = title,
        FontFace = font(), TextSize = 13, TextColor3 = THEME.text,
        Visible = touchOnly and not main.Visible,
    }, gui)
    corner(opener, 13)
    stroke(opener)

    local shown, visToken = main.Visible, 0
    function Window:SetVisible(v)
        shown = v == true
        visToken += 1
        local token = visToken
        if shown then
            minimized = false
            if not main.Visible then scale.Scale = fitScale * 0.9 end
            main.Visible = true
            move(scale, { Scale = fitScale }, true)
        else
            move(scale, { Scale = fitScale * 0.9 }, true)
            task.delay(0.15, function()
                if token == visToken then main.Visible = false end
            end)
        end
        opener.Visible = not shown and (touchOnly or minimized)
    end
    function Window:Destroy() gui:Destroy() end

    opener.Activated:Connect(function() Window:SetVisible(true) end)
    minimize.Activated:Connect(function()
        minimized = true
        Window:SetVisible(false)
    end)
    close.Activated:Connect(function()
        if opts.OnClose then pcall(opts.OnClose) end
        Window:Destroy()
    end)

    local dragStart, startPos
    header.InputBegan:Connect(function(input)
        if isPress(input) then
            dragStart, startPos = input.Position, main.Position
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragStart and isMove(input) then
            local d = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if isPress(input) then dragStart = nil end
    end)
    connect(UIS.InputBegan, function(input)
        if input.KeyCode == toggleKey and not capturing and not UIS:GetFocusedTextBox() then
            Window:SetVisible(not shown)
        end
    end)

    return Window
end

return Library

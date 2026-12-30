-- Wind Hub UI v18: category-matched controls, centered player profile, refined dropdowns
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = {}

local THEME = {
    bg        = Color3.fromRGB(0, 0, 0),
    card      = Color3.fromRGB(28, 28, 30),
    cardA     = Color3.fromRGB(27, 27, 29),
    cardB     = Color3.fromRGB(34, 34, 36),
    inner     = Color3.fromRGB(16, 16, 18),
    stroke    = Color3.fromRGB(46, 46, 49),
    tabActive = Color3.fromRGB(30, 30, 32),
    accent    = Color3.fromRGB(236, 236, 240),
    off       = Color3.fromRGB(50, 50, 53),
    knobOff   = Color3.fromRGB(98, 98, 102),
    text      = Color3.fromRGB(244, 244, 246),
    dim       = Color3.fromRGB(112, 112, 118),
    value     = Color3.fromRGB(116, 222, 140),
    gradA     = Color3.fromRGB(31, 31, 33),
    gradB     = Color3.fromRGB(27, 27, 29),
    -- Серый фон функций совпадает с фоном выбранной категории.
    categoryA = Color3.fromRGB(38, 38, 41),
    categoryB = Color3.fromRGB(38, 38, 41),
}

local WIDTH, HEIGHT = 686, 450
local HEADER = 68
local SIDEBAR = 222
local FOOTER = 58
local CARD_H, GAP_Y, SECTION_H = 44, 9, 30

local ICONS = {
    ["x"] = { 16898613869, Vector2.new(869, 906) },
    ["chevron-down"] = { 16898612819, Vector2.new(196, 918) },
}

-- Единая плавная анимация. Предыдущий tween отменяется, чтобы
-- повторные нажатия не создавали конфликтующих анимаций.
local activeTweens = setmetatable({}, { __mode = "k" })
local function move(obj, props, animate, duration)
    if not obj or not obj.Parent then return end

    local previous = activeTweens[obj]
    if previous then
        pcall(function() previous:Cancel() end)
        activeTweens[obj] = nil
    end

    if animate then
        local ok, tween = pcall(function()
            return TweenService:Create(
                obj,
                TweenInfo.new(duration or 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                props
            )
        end)
        if ok and tween then
            activeTweens[obj] = tween
            tween.Completed:Connect(function()
                if activeTweens[obj] == tween then activeTweens[obj] = nil end
            end)
            tween:Play()
            return
        end
    end

    for k, v in pairs(props) do obj[k] = v end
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
        Color = ColorSequence.new(a or Color3.fromRGB(39, 39, 42), b or Color3.fromRGB(24, 24, 26)), Rotation = rotation == nil and 0 or rotation,
    }, obj)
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
        BackgroundColor3 = Color3.fromRGB(65, 65, 69), BorderSizePixel = 0,
    }, hit)
    corner(bar, 2)
    local fill = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, bar)
    gradient(fill)
    corner(fill, 2)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(20, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = THEME.text, BorderSizePixel = 0, ZIndex = 2,
    }, bar)
    corner(knob, 6)

    local function draw()
        box.Text = format(value)
        local rel = log and math.log(value / min) / math.log(max / min) or (value - min) / (max - min)
        rel = math.clamp(rel, 0, 1)
        move(fill, { Size = UDim2.new(rel, 0, 1, 0) }, true)
        move(knob, { Position = UDim2.new(rel, 0, 0.5, 0) }, true)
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
    -- Без обводки при наведении: только ровный серый фон.
    local shade = THEME.categoryA
    frame.BackgroundColor3 = shade
    gradient(frame, shade, shade, 0)
end

-- вытянутый переключатель, как на образце
local function makeSwitch(parent)
    local box = new("Frame", {
        Size = UDim2.fromOffset(48, 22), Position = UDim2.new(1, -62, 0.5, -11),
        BackgroundColor3 = THEME.off, BorderSizePixel = 0,
    }, parent)
    corner(box, 11)
    local border = stroke(box, THEME.knobOff, 0.45)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = THEME.knobOff, BorderSizePixel = 0,
    }, box)
    corner(knob, 8)
    return function(state, animate)
        move(box, { BackgroundColor3 = state and Color3.fromRGB(245, 245, 247) or Color3.fromRGB(65, 65, 69) }, animate)
        move(border, { Transparency = state and 0.8 or 0.35 }, animate)
        move(knob, {
            BackgroundColor3 = state and Color3.fromRGB(45, 45, 48) or Color3.fromRGB(155, 155, 160),
            Position = UDim2.fromOffset(state and 29 or 3, 3),
        }, animate)
    end
end

-- Выпадающий список с плавным раскрытием и закрытием.
-- Высота карточки уменьшается только после завершения анимации закрытия.
local function makeDropdown(frame, o, onResize)
    local multi = o.Multi == true
    local values = o.Values or {}
    local selected = {}

    if multi then
        for _, v in ipairs(o.Value or {}) do selected[v] = true end
    elseif o.Value ~= nil then
        selected[o.Value] = true
    end

    local function chosen()
        local out = {}
        for _, v in ipairs(values) do
            if selected[v] then table.insert(out, v) end
        end
        return out
    end

    local open = false
    local animationToken = 0
    local rowHeight, rowGap = 30, 5
    local listHeight = #values > 0 and (#values * rowHeight + (#values - 1) * rowGap) or 0

    local head = new("TextButton", {
        Size = UDim2.new(1, 0, 0, CARD_H),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = frame.ZIndex + 1,
    }, frame)

    label(head, {
        Position = UDim2.fromOffset(16, 0),
        Size = UDim2.new(0, 110, 1, 0),
        Text = o.Title,
        ZIndex = head.ZIndex + 1,
    })

    local value = label(head, {
        Position = UDim2.fromOffset(128, 0),
        Size = UDim2.new(1, -168, 1, 0),
        TextSize = 12,
        TextColor3 = Color3.fromRGB(165, 165, 170),
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = head.ZIndex + 1,
    })

    local arrow = icon(head, "chevron-down", 15, UDim2.new(1, -24, 0.5, 0), THEME.dim)
    arrow.ZIndex = head.ZIndex + 1

    local list = new("Frame", {
        Position = UDim2.fromOffset(8, CARD_H),
        Size = UDim2.new(1, -16, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = frame.ZIndex + 2,
    }, frame)

    local options = {}
    local function redraw()
        local c = chosen()
        value.Text = #c > 0 and table.concat(c, ", ") or "-"

        for v, opt in pairs(options) do
            local active = selected[v] == true
            opt.button.BackgroundColor3 = active and Color3.fromRGB(43, 43, 46) or THEME.categoryA
            opt.text.TextColor3 = active and THEME.text or Color3.fromRGB(175, 175, 180)
            opt.mark.Visible = active
        end
    end

    for i, v in ipairs(values) do
        local y = (i - 1) * (rowHeight + rowGap)
        local b = new("TextButton", {
            Position = UDim2.fromOffset(0, y),
            Size = UDim2.new(1, 0, 0, rowHeight),
            BackgroundColor3 = THEME.categoryA,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = list.ZIndex + 1,
        }, list)
        corner(b, 8)
        stroke(b, THEME.stroke, 0.55)

        local t = label(b, {
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -40, 1, 0),
            Text = tostring(v),
            TextSize = 12,
            ZIndex = b.ZIndex + 1,
        })

        local mark = label(b, {
            Position = UDim2.new(1, -27, 0, 0),
            Size = UDim2.fromOffset(18, rowHeight),
            Text = "✓",
            TextSize = 13,
            TextColor3 = THEME.text,
            TextXAlignment = Enum.TextXAlignment.Center,
            Visible = false,
            ZIndex = b.ZIndex + 1,
        })

        options[v] = { button = b, text = t, mark = mark }

        b.Activated:Connect(function()
            if multi then
                selected[v] = not selected[v] or nil
            else
                selected = { [v] = true }
            end

            redraw()
            if o.Callback then
                if multi then task.spawn(o.Callback, chosen())
                else task.spawn(o.Callback, v) end
            end

            if not multi then
                open = false
                animationToken += 1
                local token = animationToken
                move(list, { Size = UDim2.new(1, -16, 0, 0) }, true, 0.18)
                move(arrow, { Rotation = 0 }, true, 0.18)
                task.delay(0.19, function()
                    if animationToken == token and not open and frame.Parent then
                        list.Visible = false
                        onResize(CARD_H)
                    end
                end)
            end
        end)
    end

    head.Activated:Connect(function()
        if #values == 0 then return end

        open = not open
        animationToken += 1
        local token = animationToken

        if open then
            onResize(CARD_H + listHeight + 8)
            list.Visible = true
            list.Size = UDim2.new(1, -16, 0, 0)
            move(list, { Size = UDim2.new(1, -16, 0, listHeight) }, true, 0.22)
            move(arrow, { Rotation = 180 }, true, 0.22)
        else
            move(list, { Size = UDim2.new(1, -16, 0, 0) }, true, 0.18)
            move(arrow, { Rotation = 0 }, true, 0.18)
            task.delay(0.19, function()
                if animationToken == token and not open and frame.Parent then
                    list.Visible = false
                    onResize(CARD_H)
                end
            end)
        end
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
    -- У главного окна намеренно нет внешней обводки.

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
        Position = UDim2.fromOffset(18, 14), Size = UDim2.fromOffset(260, 22),
        Text = title, TextSize = 19,
    })
    label(header, {
        Position = UDim2.fromOffset(14, 37), Size = UDim2.fromOffset(260, 16),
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
    -- ===== Боковая панель =====
    local pill = new("Frame", {
        Position = UDim2.fromOffset(14, HEADER + 8), Size = UDim2.fromOffset(192, 40),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Visible = false,
    }, main)
    corner(pill, 13)
    gradient(pill, THEME.categoryA, THEME.categoryB)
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
        Position = UDim2.fromOffset(44, 0),
        Size = UDim2.new(1, -52, 1, 0),
        Text = lp.Name,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local hidden, avatarImage = false, ""
    local function drawProfile()
        avatar.Image = hidden and "" or avatarImage
        mask.Visible = hidden
        nick.Text = hidden and "Hidden" or lp.Name
        nick.TextColor3 = THEME.text
    end
    profile.MouseEnter:Connect(function() move(profile, { BackgroundTransparency = 0 }, true) end)
    profile.MouseLeave:Connect(function() move(profile, { BackgroundTransparency = 1 }, true) end)
    profile.Activated:Connect(function()
        hidden = not hidden
        drawProfile()
    end)
    lp:GetPropertyChangedSignal("DisplayName"):Connect(function()
        if not hidden and nick.Parent then nick.Text = lp.Name end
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

    local tabs, current = {}, nil
    local capturing = false

    local function relayout(animate)
        if not current then return end
        local y, pinned = 0, {}
        for _, item in ipairs(current.items) do
            if item.pinned then
                table.insert(pinned, item)
            else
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
                local nextItem = current.items[_ + 1]
                local continuesGroup = item.group ~= nil and nextItem ~= nil and nextItem.group == item.group
                local previousItem = current.items[_ - 1]
                local continuesFromAbove = item.group ~= nil and previousItem ~= nil and previousItem.group == item.group

                if item.cornerObject then
                    local radius
                    if continuesGroup and continuesFromAbove then
                        -- Средняя карточка внутри связанной группы: прямые края.
                        radius = 0
                    elseif continuesGroup or continuesFromAbove then
                        -- Верхняя и нижняя карточки группы сохраняют мягкие углы.
                        radius = 7
                    else
                        radius = 13
                    end
                    item.cornerObject.CornerRadius = UDim.new(0, radius)
                end

                y = y + item.height + (continuesGroup and 1 or GAP_Y)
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

    local function select(tab)
        if current == tab then return end
        local first = current == nil
        current = tab
        for _, t in ipairs(tabs) do
            local active = t == tab
            if active then
                t.page.Visible = true
                t.page.Position = UDim2.fromOffset(12, 0)
                move(t.page, { Position = UDim2.fromOffset(0, 0) }, not first)
            else
                t.page.Visible = false
            end
            move(t.text, {
                TextColor3 = active and THEME.text or THEME.dim,
                Position = UDim2.fromOffset(active and 18 or 12, 0),
            }, not first)
        end
        pill.Visible = true
        move(pill, { Position = UDim2.fromOffset(14, HEADER + 8 + (tab.index - 1) * 42) }, not first)
        relayout()
        tab.page.Position = UDim2.fromOffset(0, 0)
    end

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
        local cardCorner = new("UICorner", { CornerRadius = UDim.new(0, 13) }, frame)
        decorate(frame)
        local item = { frame = frame, cornerObject = cardCorner, height = CARD_H, name = name }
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
        extra.height = 68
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
        head.Activated:Connect(function() api:Set(not state) end)
        return item
    end

    local function buttonCard(tab, o, extra, after)
        local btn = new("TextButton", {
            BackgroundColor3 = THEME.categoryA, BackgroundTransparency = 0, BorderSizePixel = 0, Text = "",
            AutoButtonColor = false, ClipsDescendants = true,
        }, tab.page)
        local btnCorner = new("UICorner", { CornerRadius = UDim.new(0, 13) }, btn)
        gradient(btn, THEME.categoryA, THEME.categoryB, 0)
        local text = label(btn, {
            Size = UDim2.fromScale(1, 1), Text = o.Title, FontFace = font(Enum.FontWeight.Bold),
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        local item = { frame = btn, cornerObject = btnCorner, height = CARD_H, name = function() return o.Title end }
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
        parentItem.group = parentItem.name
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

    -- сообщения отключены
    function Window:Notify() end

    -- кнопка возврата: на телефоне всегда, на ПК после сворачивания
    local touchOnly = UIS.TouchEnabled and not UIS.KeyboardEnabled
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
        main.Visible = shown
        scale.Scale = fitScale
        opener.Visible = not shown and touchOnly
    end
    function Window:Destroy() gui:Destroy() end

    opener.Activated:Connect(function() Window:SetVisible(true) end)
    minimize.Activated:Connect(function()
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

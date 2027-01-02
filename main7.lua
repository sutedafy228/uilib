-- Wind Hub UI v29: тёмные раздельные блоки, крупный шрифт, подсветка при наведении
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = {}

local THEME = {
    bg        = Color3.fromRGB(0, 0, 0),
    card      = Color3.fromRGB(28, 28, 30),
    inner     = Color3.fromRGB(44, 44, 48),
    stroke    = Color3.fromRGB(44, 44, 47),
    strokeH   = Color3.fromRGB(78, 78, 84),
    tabActive = Color3.fromRGB(30, 30, 32),
    accent    = Color3.fromRGB(236, 236, 240),
    off       = Color3.fromRGB(50, 50, 53),
    knobOff   = Color3.fromRGB(98, 98, 102),
    text      = Color3.fromRGB(244, 244, 246),
    dim       = Color3.fromRGB(112, 112, 118),
    value     = Color3.fromRGB(116, 222, 140),
    categoryA = Color3.fromRGB(26, 26, 28),
}

local WIDTH, HEIGHT = 686, 450
local HEADER = 68
local SIDEBAR = 222
local FOOTER = 58
local CARD_H, GAP_Y, GROUP_GAP = 46, 7, 6
local SLIDE = 0.3  -- время выезда настроек
local UNDER = 20   -- насколько "ящик" настроек заходит под функцию (больше скругления)

local ICONS = {
    ["x"] = { 16898613869, Vector2.new(869, 906) },
    ["settings"] = { 16898613777, Vector2.new(771, 257) }, -- Lucide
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
    return Font.new("rbxasset://fonts/families/GothamSSm.json", weight or Enum.FontWeight.Medium)
end

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    -- весь мелкий текст крупнее на 4
    if props.TextSize and props.TextSize < 19 then obj.TextSize = props.TextSize + 4 end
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

    -- название сверху, значение под ним, ползунок справа
    label(holder, {
        Position = UDim2.fromOffset(16, 10), Size = UDim2.fromOffset(190, 22), Text = o.Title,
    })
    -- значение без рамки: нажми и впиши своё число
    local box = new("TextBox", {
        Size = UDim2.fromOffset(120, 20), Position = UDim2.fromOffset(16, 34),
        BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = font(), TextSize = 11,
        TextColor3 = Color3.fromRGB(170, 170, 176), ClearTextOnFocus = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        PlaceholderText = format(min) .. " - " .. format(max), PlaceholderColor3 = THEME.dim,
    }, holder)

    -- прозрачная зона нажатия, выше самой дорожки, чтобы легко попасть пальцем
    local hit = new("TextButton", {
        Size = UDim2.new(1, -232, 0, 36), Position = UDim2.new(0, 216, 0.5, -18),
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    }, holder)
    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(46, 46, 50), BorderSizePixel = 0,
    }, hit)
    corner(bar, 8)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, bar)
    corner(fill, 8)
    gradient(fill, Color3.fromRGB(18, 52, 42), Color3.fromRGB(52, 160, 122))
    local glow = stroke(fill, Color3.fromRGB(52, 160, 122), 0.75)

    local KNOB_W = 36
    local knob = new("Frame", {
        Size = UDim2.fromOffset(KNOB_W, 22), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, KNOB_W / 2, 0.5, 0),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2,
    }, bar)
    corner(knob, 11)
    hit.MouseEnter:Connect(function() move(glow, { Transparency = 0.45 }, true) end)
    hit.MouseLeave:Connect(function() move(glow, { Transparency = 0.75 }, true) end)

    local dragging = false
    local function draw()
        box.Text = format(value)
        local rel = log and math.log(value / min) / math.log(max / min) or (value - min) / (max - min)
        rel = math.clamp(rel, 0, 1)
        -- при перетаскивании без анимации, чтобы ползунок не отставал
        -- кружок не выходит за края дорожки
        local offset = KNOB_W / 2 - KNOB_W * rel
        move(fill, { Size = UDim2.new(rel, offset, 1, 0) }, not dragging)
        move(knob, { Position = UDim2.new(rel, offset, 0.5, 0) }, not dragging)
    end
    local function set(v)
        local old = value
        value = math.clamp(v, min, max)
        draw()
        if value ~= old and o.Callback then task.spawn(o.Callback, value) end
    end
    local function fromX(x)
        local pill = knob.AbsoluteSize.X
        local rel = math.clamp((x - bar.AbsolutePosition.X - pill / 2) / math.max(bar.AbsoluteSize.X - pill, 1), 0, 1)
        if log then
            local v = min * (max / min) ^ rel
            local unit = 10 ^ (math.floor(math.log10(v)) - 2)
            set(math.floor(v / unit + 0.5) * unit)
        else
            set(min + math.floor(rel * (max - min) / step + 0.5) * step)
        end
    end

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
    box.FocusLost:Connect(function()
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

-- тёмный фон карточки + рамка, которая подсвечивается при наведении
local function decorate(frame)
    frame.BackgroundColor3 = THEME.categoryA
    local s = stroke(frame, THEME.stroke)
    frame.MouseEnter:Connect(function() move(s, { Color = THEME.strokeH }, true) end)
    frame.MouseLeave:Connect(function() move(s, { Color = THEME.stroke }, true) end)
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
        move(box, { BackgroundColor3 = state and Color3.fromRGB(245, 245, 247) or Color3.fromRGB(50, 50, 53) }, animate)
        move(border, { Transparency = state and 0.8 or 0.35 }, animate)
        move(knob, {
            BackgroundColor3 = state and Color3.fromRGB(45, 45, 48) or Color3.fromRGB(120, 120, 125),
            Position = UDim2.fromOffset(state and 29 or 3, 3),
        }, animate)
    end
end

local function makeGear(parent)
    local btn = new("TextButton", {
        Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -86, 0.5, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, Visible = false,
    }, parent)
    -- значок Lucide settings ровно по центру кнопки, крутится вокруг своей оси
    local img = icon(btn, "settings", 20, UDim2.fromScale(0.5, 0.5), THEME.dim)
    local opened, token = false, 0

    btn.MouseEnter:Connect(function() move(img, { ImageColor3 = THEME.text }, true) end)
    btn.MouseLeave:Connect(function()
        -- во время поворота не перебиваем анимацию
        if math.abs(img.Rotation) < 1 then
            move(img, { ImageColor3 = opened and THEME.text or THEME.dim }, true)
        end
    end)

    return btn, function(active)
        opened = active
        token += 1
        local my = token
        -- открытие: по часовой, закрытие: против часовой
        move(img, {
            Rotation = active and 180 or -180,
            ImageColor3 = active and THEME.text or THEME.dim,
        }, true, 0.45)
        -- значок симметричный: после поворота незаметно возвращаем 0
        task.delay(0.47, function()
            if my == token and img.Parent then img.Rotation = 0 end
        end)
    end
end

-- Выпадающий список с плавным раскрытием и закрытием.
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
        Size = UDim2.new(1, 0, 0, CARD_H), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = frame.ZIndex + 1,
    }, frame)

    label(head, {
        Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0, 200, 1, 0),
        Text = o.Title, ZIndex = head.ZIndex + 1,
    })

    local value = label(head, {
        Position = UDim2.fromOffset(220, 0), Size = UDim2.new(1, -260, 1, 0),
        TextSize = 12, TextColor3 = Color3.fromRGB(150, 150, 156),
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = head.ZIndex + 1,
    })

    local arrow = icon(head, "chevron-down", 16, UDim2.new(1, -24, 0.5, 0), THEME.dim)
    arrow.ZIndex = head.ZIndex + 1

    local list = new("Frame", {
        Position = UDim2.fromOffset(8, CARD_H), Size = UDim2.new(1, -16, 0, listHeight),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        Visible = false, ZIndex = frame.ZIndex + 2,
    }, frame)

    local function setOpen(state)
        open = state
        animationToken += 1
        local token = animationToken
        move(arrow, { Rotation = open and 180 or 0 }, true, 0.22)
        if open then
            list.Visible = true
            onResize(CARD_H + listHeight + 8)
        else
            onResize(CARD_H)
            task.delay(0.23, function()
                if animationToken == token and not open and frame.Parent then
                    list.Visible = false
                end
            end)
        end
    end

    local options = {}
    local function redraw()
        local c = chosen()
        value.Text = #c > 0 and table.concat(c, ", ") or "-"

        for v, opt in pairs(options) do
            local active = selected[v] == true
            opt.button.BackgroundColor3 = active and Color3.fromRGB(56, 56, 60) or THEME.inner
            opt.text.TextColor3 = active and THEME.text or Color3.fromRGB(175, 175, 180)
            opt.mark.Visible = active
        end
    end

    for i, v in ipairs(values) do
        local b = new("TextButton", {
            Position = UDim2.fromOffset(0, (i - 1) * (rowHeight + rowGap)),
            Size = UDim2.new(1, 0, 0, rowHeight), BackgroundColor3 = THEME.inner,
            BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = list.ZIndex + 1,
        }, list)
        corner(b, 8)

        local t = label(b, {
            Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -40, 1, 0),
            Text = tostring(v), TextSize = 12, ZIndex = b.ZIndex + 1,
        })

        local mark = label(b, {
            Position = UDim2.new(1, -27, 0, 0), Size = UDim2.fromOffset(18, rowHeight),
            Text = "✓", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
            Visible = false, ZIndex = b.ZIndex + 1,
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

            if not multi then setOpen(false) end
        end)
    end

    head.Activated:Connect(function()
        if #values > 0 then setOpen(not open) end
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
        Position = UDim2.fromOffset(24, 14), Size = UDim2.fromOffset(260, 22),
        Text = title, TextSize = 19,
    })
    label(header, {
        Position = UDim2.fromOffset(24, 38), Size = UDim2.fromOffset(260, 16),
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
        BackgroundColor3 = THEME.tabActive, BorderSizePixel = 0, Visible = false,
    }, main)
    corner(pill, 13)
    stroke(pill, THEME.stroke)

    local sidebar = new("ScrollingFrame", {
        Position = UDim2.fromOffset(14, HEADER + 8), Size = UDim2.fromOffset(192, HEIGHT - HEADER - FOOTER - 12),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2,
    }, main)
    new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)

    local lp = Players.LocalPlayer
    local profile = new("TextButton", {
        Size = UDim2.fromOffset(192, 46), Position = UDim2.new(0, 6, 1, -54),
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
        Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -58, 1, 0), Text = lp.Name,
    })
    local hidden, avatarImage = false, ""
    local function drawProfile()
        avatar.Image = hidden and "" or avatarImage
        mask.Visible = hidden
        nick.Text = hidden and "Hidden" or lp.Name
    end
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

    local pages = new("Frame", {
        Position = UDim2.fromOffset(SIDEBAR, HEADER), Size = UDim2.fromOffset(WIDTH - SIDEBAR - 14, HEIGHT - HEADER - 8),
        BackgroundTransparency = 1, ClipsDescendants = true,
    }, main)

    local tabs, current = {}, nil
    local capturing = false

    local function relayout(animate)
        if not current then return end
        local y, pinned = 1, {}
        local items = current.items
        for index, item in ipairs(items) do
            if item.pinned then
                table.insert(pinned, item)
            elseif not item.owner then
                -- вместо надписи пустой промежуток, у самого верхнего его нет
                if item.header and y > 1 then
                    y = y + GROUP_GAP
                end
                move(item.frame, {
                    Position = UDim2.fromOffset(1, y),
                    Size = UDim2.new(1, -10, 0, item.height),
                }, animate, SLIDE)
                local parentTop = y
                y = y + item.height + GAP_Y

                -- настройки лежат в "ящике" под функцией и выезжают из-под неё
                local children = {}
                for i = index + 1, #items do
                    if items[i].owner ~= item then break end
                    table.insert(children, items[i])
                end
                if #children > 0 then
                    local fresh = item.drawer == nil
                    if fresh then
                        -- функция рисуется поверх ящика: настройки уходят под неё
                        item.frame.ZIndex = 3
                        item.drawer = new("Frame", {
                            BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
                        }, current.page)
                        item.content = new("Frame", {
                            BackgroundTransparency = 1, BorderSizePixel = 0,
                        }, item.drawer)
                    end
                    local smooth = animate and not fresh
                    local top = parentTop + UNDER
                    local inner = item.height + GAP_Y - UNDER
                    for _, child in ipairs(children) do
                        local added = child.frame.Parent ~= item.content
                        if added then child.frame.Parent = item.content end
                        move(child.frame, {
                            Position = UDim2.fromOffset(1, inner),
                            Size = UDim2.new(1, -10, 0, child.height),
                        }, smooth and not added, SLIDE)
                        inner = inner + child.height + GAP_Y
                    end

                    local open = item.open == true
                    item.token = (item.token or 0) + 1
                    local token, drawer = item.token, item.drawer
                    if open then drawer.Visible = true end
                    item.content.Size = UDim2.new(1, 0, 0, inner)
                    move(drawer, {
                        Position = UDim2.fromOffset(0, top),
                        Size = UDim2.new(1, 0, 0, open and inner or 0),
                    }, smooth, SLIDE)
                    move(item.content, { Position = UDim2.fromOffset(0, open and 0 or -inner) }, smooth, SLIDE)
                    if open then
                        y = top + inner
                    elseif smooth then
                        task.delay(SLIDE + 0.02, function()
                            if item.token == token then drawer.Visible = false end
                        end)
                    else
                        drawer.Visible = false
                    end
                end
            end
        end
        if #pinned > 0 then
            y = y + 4
            for _, item in ipairs(pinned) do
                local right = item.pinned == "Right"
                move(item.frame, {
                    Position = right and UDim2.new(0.5, -1, 0, y) or UDim2.fromOffset(1, y),
                    Size = UDim2.new(0.5, -8, 0, item.height),
                }, animate, SLIDE)
            end
            y = y + CARD_H + GAP_Y
        end
        -- плавно, иначе прокрутка прыгает при сворачивании
        move(current.page, { CanvasSize = UDim2.fromOffset(0, y + 30) }, animate, SLIDE)
    end

    local function select(tab)
        if current == tab then return end
        local first = current == nil
        current = tab
        for _, t in ipairs(tabs) do
            local active = t == tab
            move(t.hover, { Transparency = 1 }, true)
            move(t.glow, { BackgroundTransparency = 1 }, true)
            t.page.Visible = active
            move(t.text, { TextColor3 = active and THEME.text or THEME.dim }, not first)
        end
        pill.Visible = true
        move(pill, { Position = UDim2.fromOffset(14, HEADER + 8 + (tab.index - 1) * 42) }, not first)
        relayout()
    end

    local function addTab(name)
        local button = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = #tabs + 1,
        }, sidebar)
        local glow = new("Frame", {
            Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2),
            BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 0,
        }, button)
        corner(glow, 13)
        local hover = stroke(glow, Color3.new(1, 1, 1), 1)
        local text = label(button, {
            Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -22, 1, 0),
            Text = name, TextColor3 = THEME.dim, TextSize = 14,
        })
        local page = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.knobOff,
            CanvasSize = UDim2.new(), Visible = false,
        }, pages)

        local tab = { page = page, items = {}, text = text, glow = glow, hover = hover, index = #tabs + 1 }
        table.insert(tabs, tab)
        button.Activated:Connect(function() select(tab) end)
        button.MouseEnter:Connect(function()
            if current == tab then return end
            move(text, { TextColor3 = THEME.text }, true)
            move(hover, { Transparency = 0.86 }, true)
            move(glow, { BackgroundTransparency = 0.97 }, true)
        end)
        button.MouseLeave:Connect(function()
            move(hover, { Transparency = 1 }, true)
            move(glow, { BackgroundTransparency = 1 }, true)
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

    local function card(tab, class, extra, after)
        local props = { BackgroundColor3 = THEME.card, BorderSizePixel = 0, ClipsDescendants = true }
        if class == "TextButton" then
            props.Text = ""
            props.AutoButtonColor = false
        end
        local frame = new(class, props, tab.page)
        corner(frame, 13)
        decorate(frame)
        local item = { frame = frame, height = CARD_H }
        if extra then
            for k, v in pairs(extra) do item[k] = v end
        end
        addItem(tab, item, after)
        return frame, item
    end

    local function dropdownCard(tab, o, extra, after)
        local frame, item = card(tab, "Frame", extra, after)
        makeDropdown(frame, o, function(height)
            item.height = height
            relayout(true)
        end)
        return item
    end

    local function sliderCard(tab, o, extra, after)
        local frame, item = card(tab, "Frame", extra, after)
        item.height = 64
        makeSlider(frame, o, tab.page, connect)
        return item
    end

    local function switchCard(tab, o, api, extra, after)
        local state = o.Value == true
        local frame, item = card(tab, "Frame", extra, after)
        local head = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
        }, frame)
        label(head, {
            Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -122, 1, 0), Text = o.Title,
        })
        local draw = makeSwitch(head)
        draw(state, false)
        function api:Set(v)
            state = v == true
            draw(state, true)
            if o.Callback then task.spawn(o.Callback, state) end
        end
        head.Activated:Connect(function() api:Set(not state) end)

        local gear, paint = makeGear(head)
        local function toggleSettings()
            if not gear.Visible then return end
            item.open = not item.open
            paint(item.open)
            relayout(true)
        end
        gear.Activated:Connect(toggleSettings)
        head.MouseButton2Click:Connect(toggleSettings)
        item.gear = gear
        return item
    end

    local function buttonCard(tab, o, extra, after)
        local btn, item = card(tab, "TextButton", extra, after)
        local text = label(btn, {
            Size = UDim2.fromScale(1, 1), Text = o.Title, FontFace = font(Enum.FontWeight.Bold),
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        -- Bind отдаёт скрипту функцию для смены надписи на кнопке
        if o.Bind then o.Bind(function(t) text.Text = t end) end
        btn.Activated:Connect(function()
            if o.Callback then task.spawn(o.Callback) end
        end)
        return item
    end

    local builders = {}

    function builders.Toggle(tab, o, api)
        local main = switchCard(tab, o, api, { header = o.Title })
        local last = main
        local function child()
            main.gear.Visible = true
            return { owner = main }
        end
        function api:Toggle(t)
            last = switchCard(tab, t, {}, child(), last)
            relayout()
            return api
        end
        function api:Slider(d)
            last = sliderCard(tab, d, child(), last)
            relayout()
            return api
        end
        function api:Dropdown(d)
            last = dropdownCard(tab, d, child(), last)
            relayout()
            return api
        end
        function api:Button(b)
            last = buttonCard(tab, b, child(), last)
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
        local frame = card(tab, "Frame")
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
        local item = addItem(tab, { frame = frame, header = "Statistics", height = 44 })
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
                            Size = UDim2.fromOffset(130, 18), TextColor3 = THEME.dim, TextSize = 12,
                        }),
                        value = label(holder, {
                            Position = UDim2.fromOffset(136, 0), Size = UDim2.new(1, -136, 0, 18),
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
        local frame = card(tab, "Frame")
        label(frame, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), Text = text })
    end

    function builders.Divider(tab)
        local frame = new("Frame", { BackgroundColor3 = THEME.stroke, BorderSizePixel = 0 }, tab.page)
        addItem(tab, { frame = frame, height = 1 })
    end

    function builders.Keybind(tab, o)
        local btn = card(tab, "TextButton")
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

    local shown = main.Visible
    function Window:SetVisible(v)
        shown = v == true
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

    print("[Wind Hub] UI v29 загружен")
    return Window
end

return Library

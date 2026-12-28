-- Wind Hub UI v13: графит + шампань, вкладки слева, модули в две колонки
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = { Version = 13 }

local THEME = {
    bg        = Color3.fromRGB(21, 21, 26),
    bgBottom  = Color3.fromRGB(12, 12, 15),
    card      = Color3.fromRGB(27, 27, 33),
    cardHover = Color3.fromRGB(34, 33, 39),
    stroke    = Color3.fromRGB(51, 49, 56),
    tab       = Color3.fromRGB(19, 19, 23),
    tabActive = Color3.fromRGB(44, 38, 28),
    accent    = Color3.fromRGB(214, 178, 112),
    accentDim = Color3.fromRGB(120, 94, 52),
    off       = Color3.fromRGB(48, 47, 54),
    knobOff   = Color3.fromRGB(128, 124, 132),
    text      = Color3.fromRGB(240, 236, 228),
    dim       = Color3.fromRGB(140, 135, 132),
}

local WIDTH, HEIGHT = 716, 440
local HEADER = 54
local SIDEBAR = 156
local CARD_H, GAP_Y = 38, 6
local PAGE_H = HEIGHT - HEADER - 48

local ICONS = {
    ["house"] = { 16898613509, Vector2.new(820, 147) },
    ["info"] = { 16898613509, Vector2.new(612, 869) },
    ["swords"] = { 16898613777, Vector2.new(967, 759) },
    ["egg"] = { 16898613353, Vector2.new(514, 771) },
    ["user"] = { 16898613869, Vector2.new(661, 869) },
    ["sliders-horizontal"] = { 16898613777, Vector2.new(820, 355) },
    ["rocket"] = { 16898613699, Vector2.new(918, 147) },
    ["pickaxe"] = { 16898613699, Vector2.new(355, 771) },
    ["gem"] = { 16898613353, Vector2.new(918, 857) },
    ["gift"] = { 16898613353, Vector2.new(820, 955) },
    ["repeat"] = { 16898613699, Vector2.new(820, 710) },
    ["trophy"] = { 16898613869, Vector2.new(820, 147) },
    ["magnet"] = { 16898613509, Vector2.new(967, 906) },
    ["gauge"] = { 16898613353, Vector2.new(771, 955) },
    ["flask-conical"] = { 16898613353, Vector2.new(453, 820) },
    ["coins"] = { 16898613044, Vector2.new(869, 612) },
    ["wallet"] = { 16898613869, Vector2.new(147, 967) },
    ["wind"] = { 16898613869, Vector2.new(820, 857) },
    ["save"] = { 16898613699, Vector2.new(918, 453) },
    ["search"] = { 16898613699, Vector2.new(918, 857) },
    ["x"] = { 16898613869, Vector2.new(869, 906) },
    ["settings"] = { 16898613777, Vector2.new(771, 257) },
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
    return Font.new("rbxasset://fonts/families/GothamSSm.json", weight or Enum.FontWeight.SemiBold)
end

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, r)
    new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, obj)
end

local function icon(parent, name, size, position, color)
    local data = ICONS[name]
    return new("ImageLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = position,
        AnchorPoint = Vector2.new(0.5, 0.5), Image = "rbxassetid://" .. data[1],
        ImageRectSize = Vector2.new(48, 48), ImageRectOffset = data[2], ImageColor3 = color,
    }, parent)
end

local function stroke(obj, color, transparency)
    return new("UIStroke", {
        Color = color or THEME.stroke, Thickness = 1, Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, obj)
end

local function label(parent, extra)
    local props = {
        BackgroundTransparency = 1, FontFace = font(), TextSize = 12,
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

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local function over(obj, x, y)
    local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
    return x >= pos.X and x <= pos.X + size.X and y >= pos.Y and y <= pos.Y + size.Y
end

local function makeSlider(holder, o, page, connect)
    local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
    local format = o.Format or tostring
    local log = o.Log == true and min > 0
    local value = math.clamp(o.Value or min, min, max)

    label(holder, {
        Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -118, 0, 22), Text = o.Title,
    })
    local box = new("TextBox", {
        Size = UDim2.fromOffset(92, 22), Position = UDim2.new(1, -102, 0, 6),
        BackgroundColor3 = THEME.tab, BorderSizePixel = 0, FontFace = font(), TextSize = 12,
        TextColor3 = THEME.accent, ClearTextOnFocus = true,
        PlaceholderText = format(min) .. " - " .. format(max), PlaceholderColor3 = THEME.dim,
    }, holder)
    corner(box, 6)
    local border = stroke(box)

    local hit = new("TextButton", {
        Size = UDim2.new(1, -32, 0, 20), Position = UDim2.fromOffset(16, 32),
        BackgroundTransparency = 1, Text = "",
    }, holder)
    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0.5, -2),
        BackgroundColor3 = THEME.off, BorderSizePixel = 0,
    }, hit)
    corner(bar, 2)
    local fill = new("Frame", { BackgroundColor3 = THEME.accent, BorderSizePixel = 0 }, bar)
    corner(fill, 2)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = THEME.text, BorderSizePixel = 0, ZIndex = 2,
    }, bar)
    corner(knob, 6)
    new("UIStroke", { Color = THEME.accent, Thickness = 2 }, knob)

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

local function makeSwitch(parent)
    local box = new("Frame", {
        Size = UDim2.fromOffset(32, 16), Position = UDim2.new(1, -44, 0.5, -8), BorderSizePixel = 0,
    }, parent)
    corner(box, 8)
    local knob = new("Frame", { Size = UDim2.fromOffset(12, 12), BorderSizePixel = 0 }, box)
    corner(knob, 6)
    return function(state, animate)
        move(box, { BackgroundColor3 = state and THEME.accent or THEME.off }, animate)
        move(knob, {
            BackgroundColor3 = state and THEME.bgBottom or THEME.knobOff,
            Position = UDim2.fromOffset(state and 18 or 2, 2),
        }, animate)
    end
end

function Library:CreateWindow(opts)
    opts = opts or {}
    local title = opts.Title or "Wind Hub"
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
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Visible = opts.Visible == true, Active = true,
    }, gui)
    corner(main, 14)
    new("UIGradient", { Color = ColorSequence.new(THEME.bg, THEME.bgBottom), Rotation = 90 }, main)
    local rim = stroke(main, Color3.new(1, 1, 1))
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.accent),
            ColorSequenceKeypoint.new(0.45, THEME.stroke),
            ColorSequenceKeypoint.new(1, THEME.accentDim),
        }),
        Rotation = 35,
    }, rim)

    local scale = new("UIScale", {}, main)
    local camera = workspace.CurrentCamera
    local function fit()
        local view = camera and camera.ViewportSize
        if view and view.X > 0 then
            scale.Scale = math.min(1, (view.X - 20) / WIDTH, (view.Y - 20) / HEIGHT)
        end
    end
    fit()
    if camera then connect(camera:GetPropertyChangedSignal("ViewportSize"), fit) end

    -- ===== Шапка =====
    local header = new("Frame", {
        Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, Active = true,
    }, main)
    local logo = new("Frame", {
        Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(16, 11),
        BackgroundColor3 = THEME.tabActive, BorderSizePixel = 0,
    }, header)
    corner(logo, 16)
    stroke(logo, THEME.accent, 0.35)
    icon(logo, "wind", 18, UDim2.fromScale(0.5, 0.5), THEME.accent)
    label(header, {
        Position = UDim2.fromOffset(60, 10), Size = UDim2.fromOffset(240, 34),
        Text = title, TextSize = 19, FontFace = font(Enum.FontWeight.Bold),
    })
    local close = new("TextButton", {
        Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -44, 0, 13),
        BackgroundColor3 = THEME.card, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    }, header)
    corner(close, 14)
    stroke(close)
    local closeIcon = icon(close, "x", 14, UDim2.fromScale(0.5, 0.5), THEME.dim)
    close.MouseEnter:Connect(function() closeIcon.ImageColor3 = THEME.accent end)
    close.MouseLeave:Connect(function() closeIcon.ImageColor3 = THEME.dim end)

    local function line(pos, size)
        new("Frame", {
            Position = pos, Size = size, BackgroundColor3 = THEME.stroke,
            BackgroundTransparency = 0.45, BorderSizePixel = 0,
        }, main)
    end
    line(UDim2.fromOffset(0, HEADER), UDim2.new(1, 0, 0, 1))
    line(UDim2.fromOffset(SIDEBAR, HEADER), UDim2.new(0, 1, 1, -HEADER))

    local sidebar = new("ScrollingFrame", {
        Position = UDim2.fromOffset(8, HEADER + 10), Size = UDim2.new(0, SIDEBAR - 14, 1, -HEADER - 18),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, main)
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)

    local searchHolder = new("Frame", {
        Position = UDim2.fromOffset(SIDEBAR + 16, HEADER + 9), Size = UDim2.new(1, -SIDEBAR - 36, 0, 24),
        BackgroundColor3 = THEME.bgBottom, BorderSizePixel = 0,
    }, main)
    corner(searchHolder, 12)
    stroke(searchHolder, THEME.stroke, 0.3)
    icon(searchHolder, "search", 13, UDim2.new(0, 16, 0.5, 0), THEME.dim)
    local search = new("TextBox", {
        Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -40, 1, 0),
        BackgroundTransparency = 1, Text = "", PlaceholderText = "Search",
        PlaceholderColor3 = THEME.dim, TextColor3 = THEME.text, FontFace = font(Enum.FontWeight.Bold),
        TextSize = 12, TextYAlignment = Enum.TextYAlignment.Center, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
    }, searchHolder)

    local pages = new("Frame", {
        Position = UDim2.fromOffset(SIDEBAR + 14, HEADER + 40),
        Size = UDim2.new(1, -SIDEBAR - 28, 0, PAGE_H),
        BackgroundTransparency = 1,
    }, main)

    local tabs, current = {}, nil
    local capturing = false

    local function relayout(animate)
        if not current then return end
        local query = search.Text:lower()
        local left, right, index = 2, 2, 0
        local pinned = {}
        for _, item in ipairs(current.items) do
            local visible = query == "" or item.name():lower():find(query, 1, true) ~= nil
            item.frame.Visible = visible
            if visible and item.pinned then
                table.insert(pinned, item)
            elseif visible then
                local position, size
                if item.full then
                    local y = math.max(left, right)
                    position = UDim2.fromOffset(2, y)
                    size = UDim2.new(1, -8, 0, item.height)
                    left, right, index = y + item.height + GAP_Y, y + item.height + GAP_Y, 0
                elseif index % 2 == 0 then
                    position = UDim2.fromOffset(2, left)
                    size = UDim2.new(0.5, -7, 0, item.height)
                    left = left + item.height + GAP_Y
                    index = index + 1
                else
                    position = UDim2.new(0.5, 1, 0, right)
                    size = UDim2.new(0.5, -7, 0, item.height)
                    right = right + item.height + GAP_Y
                    index = index + 1
                end
                move(item.frame, { Position = position, Size = size }, animate)
            end
        end
        local bottom = math.max(left, right)
        local contentBottom = bottom
        for _, item in ipairs(pinned) do
            local y = math.max(contentBottom, PAGE_H - item.height - 2)
            local x = item.pinned == "Left" and UDim2.fromOffset(2, y) or UDim2.new(1, -126, 0, y)
            move(item.frame, { Position = x, Size = UDim2.fromOffset(120, item.height) }, animate)
            bottom = math.max(bottom, y + item.height + 2)
        end
        current.page.CanvasSize = UDim2.fromOffset(0, bottom)
    end

    local function select(tab)
        current = tab
        search.Text = ""
        for _, t in ipairs(tabs) do
            local active = t == tab
            t.page.Visible = active
            t.button.BackgroundTransparency = active and 0 or 1
            t.marker.Visible = active
            t.text.TextColor3 = active and THEME.text or THEME.dim
            if t.icon then t.icon.ImageColor3 = active and THEME.accent or THEME.dim end
        end
        relayout()
    end

    connect(search:GetPropertyChangedSignal("Text"), function() relayout() end)

    local function addTab(name, iconName)
        local button = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.tabActive, BorderSizePixel = 0,
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = #tabs + 1,
        }, sidebar)
        corner(button, 9)
        local marker = new("Frame", {
            Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, 0, 0.5, -9),
            BackgroundColor3 = THEME.accent, BorderSizePixel = 0, Visible = false,
        }, button)
        corner(marker, 2)
        local tabIcon = iconName and ICONS[iconName]
            and icon(button, iconName, 16, UDim2.new(0, 22, 0.5, 0), THEME.dim)
        local text = label(button, {
            Position = UDim2.fromOffset(tabIcon and 40 or 14, 0), Size = UDim2.new(1, -46, 1, 0),
            Text = name, TextColor3 = THEME.dim, TextSize = 13,
        })
        local page = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.accentDim,
            CanvasSize = UDim2.new(), Visible = false,
        }, pages)

        local tab = {
            button = button, marker = marker, page = page, items = {}, text = text, icon = tabIcon,
        }
        table.insert(tabs, tab)
        button.Activated:Connect(function() select(tab) end)
        if not current then select(tab) else select(current) end
        return tab
    end

    local pending = {}

    local function card(tab, class, name, extra)
        local props = { BackgroundColor3 = THEME.card, BorderSizePixel = 0, ClipsDescendants = true }
        if class == "TextButton" then
            props.Text = ""
            props.AutoButtonColor = false
        end
        local frame = new(class, props, tab.page)
        corner(frame, 10)
        local border = stroke(frame)
        frame.MouseEnter:Connect(function()
            frame.BackgroundColor3 = THEME.cardHover
            border.Color = THEME.accentDim
        end)
        frame.MouseLeave:Connect(function()
            frame.BackgroundColor3 = THEME.card
            border.Color = THEME.stroke
        end)
        local item = { frame = frame, height = CARD_H, name = name }
        if extra then
            for k, v in pairs(extra) do item[k] = v end
        end
        table.insert(tab.items, item)
        return frame, item
    end

    local builders = {}

    function builders.Toggle(tab, o, api)
        local state = o.Value == true
        local frame, item = card(tab, "Frame", function() return o.Title end, { full = o.Full == true })
        local head = new("TextButton", {
            Size = UDim2.new(1, 0, 0, CARD_H), BackgroundTransparency = 1, Text = "",
        }, frame)
        local titleText = label(head, {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -60, 1, 0), Text = o.Title,
        })
        local drawSwitch = makeSwitch(head)
        drawSwitch(state, false)
        function api:Set(v)
            state = v == true
            drawSwitch(state, true)
            if o.Callback then task.spawn(o.Callback, state) end
        end
        head.Activated:Connect(function() api:Set(not state) end)

        local rows, expanded = {}, false
        local panel, gearIcon

        local function arrange(animate)
            local y = 2
            for _, r in ipairs(rows) do
                local height = r.height()
                move(r.frame, {
                    Position = UDim2.fromOffset(8, y), Size = UDim2.new(1, -16, 0, height),
                }, animate)
                if r.update then r.update(animate) end
                y = y + height + 6
            end
            y = y + 2
            panel.Size = UDim2.new(1, 0, 0, y)
            item.height = CARD_H + (expanded and y or 0)
            relayout(animate)
        end

        local function toggleSettings()
            if not panel then return end
            expanded = not expanded
            gearIcon.ImageColor3 = expanded and THEME.accent or THEME.dim
            move(gearIcon, { Rotation = expanded and 180 or 0 }, true)
            arrange(true)
        end
        connect(UIS.InputBegan, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
            if not (main.Visible and tab.page.Visible and frame.Visible) then return end
            local x, y = input.Position.X, input.Position.Y
            if over(head, x, y) and over(tab.page, x, y) then toggleSettings() end
        end)

        local function makePanel()
            panel = new("Frame", {
                Position = UDim2.fromOffset(0, CARD_H), BackgroundTransparency = 1,
            }, frame)
            titleText.Size = UDim2.new(1, -92, 1, 0)
            local gear = new("TextButton", {
                Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -76, 0.5, -12),
                BackgroundTransparency = 1, Text = "",
            }, head)
            gearIcon = icon(gear, "settings", 14, UDim2.fromScale(0.5, 0.5), THEME.dim)
            gear.Activated:Connect(toggleSettings)
        end

        local function settingBox()
            if not panel then makePanel() end
            local box = new("Frame", {
                BackgroundColor3 = THEME.bgBottom, BorderSizePixel = 0, ClipsDescendants = true,
            }, panel)
            corner(box, 8)
            stroke(box, THEME.stroke, 0.3)
            return box
        end

        local function addRow(row)
            table.insert(rows, row)
            arrange(false)
        end

        function api:Toggle(t)
            local on = t.Value == true
            local box = settingBox()
            local button = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "",
            }, box)
            label(button, {
                Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -60, 1, 0), Text = t.Title,
            })
            local drawBox = makeSwitch(button)
            drawBox(on, false)
            button.Activated:Connect(function()
                on = not on
                drawBox(on, true)
                if t.Callback then task.spawn(t.Callback, on) end
            end)
            addRow({ frame = box, height = function() return 32 end })
            return api
        end

        function api:Slider(d)
            local box = settingBox()
            makeSlider(box, d, tab.page, connect)
            addRow({ frame = box, height = function() return 58 end })
            return api
        end

        function api:Button(b)
            local box = settingBox()
            local button = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "",
            }, box)
            label(button, {
                Size = UDim2.fromScale(1, 1), Text = b.Title, TextColor3 = THEME.accent,
                TextXAlignment = Enum.TextXAlignment.Center,
            })
            button.Activated:Connect(function()
                if b.Callback then task.spawn(b.Callback) end
            end)
            addRow({ frame = box, height = function() return 32 end })
            return api
        end

        function api:Dropdown(d)
            local multi = d.Multi == true
            local selected = {}
            if multi then
                for _, v in ipairs(d.Value or {}) do selected[v] = true end
            elseif d.Value then
                selected[d.Value] = true
            end
            local function chosen()
                local out = {}
                for _, v in ipairs(d.Values) do
                    if selected[v] then table.insert(out, v) end
                end
                return out
            end

            local box = settingBox()
            local open = false
            local head2 = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "",
            }, box)
            label(head2, {
                Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 70, 1, 0),
                Text = d.Title, TextSize = 11, TextColor3 = THEME.dim,
            })
            local value = label(head2, {
                Position = UDim2.fromOffset(82, 0), Size = UDim2.new(1, -112, 1, 0),
                TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right,
            })
            local arrow = icon(head2, "chevron-down", 14, UDim2.new(1, -16, 0.5, 0), THEME.dim)

            local options = {}
            local function redraw()
                local c = chosen()
                value.Text = #c > 0 and table.concat(c, ", ") or "-"
                for v, option in pairs(options) do
                    option.button.BackgroundTransparency = selected[v] and 0 or 1
                    option.text.TextColor3 = selected[v] and THEME.accent or THEME.dim
                end
            end
            for i, v in ipairs(d.Values) do
                local b = new("TextButton", {
                    Position = UDim2.fromOffset(5, 35 + (i - 1) * 28), Size = UDim2.new(1, -10, 0, 26),
                    BackgroundColor3 = THEME.tabActive, BorderSizePixel = 0, Text = "",
                    AutoButtonColor = false,
                }, box)
                corner(b, 6)
                local text = label(b, {
                    Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -18, 1, 0), Text = v,
                })
                options[v] = { button = b, text = text }
                b.Activated:Connect(function()
                    if multi then
                        selected[v] = not selected[v] or nil
                    else
                        selected = { [v] = true }
                    end
                    redraw()
                    if d.Callback then
                        if multi then task.spawn(d.Callback, chosen()) else task.spawn(d.Callback, v) end
                    end
                end)
            end
            local function toggleList()
                open = not open
                arrange(true)
            end
            head2.Activated:Connect(toggleList)
            connect(UIS.InputBegan, function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
                if not (expanded and main.Visible and tab.page.Visible and frame.Visible) then return end
                local x, y = input.Position.X, input.Position.Y
                if over(head2, x, y) and over(tab.page, x, y) then toggleList() end
            end)
            redraw()
            addRow({
                frame = box,
                height = function() return open and 38 + #d.Values * 28 or 32 end,
                update = function(animate) move(arrow, { Rotation = open and 180 or 0 }, animate) end,
            })
            return api
        end
    end

    -- ===== НОВЫЙ ВЕРХНЕУРОВНЕВЫЙ DROPDOWN =====
    function builders.Dropdown(tab, o)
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

        local frame, item = card(tab, "Frame", function() return o.Title end, { full = o.Full == true })
        local open = false
        local head = new("TextButton", {
            Size = UDim2.new(1, 0, 0, CARD_H), BackgroundTransparency = 1, Text = "",
        }, frame)
        label(head, {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 90, 1, 0),
            Text = o.Title, TextColor3 = THEME.text,
        })
        local value = label(head, {
            Position = UDim2.fromOffset(100, 0), Size = UDim2.new(1, -130, 1, 0),
            TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.accent,
        })
        local arrow = icon(head, "chevron-down", 14, UDim2.new(1, -16, 0.5, 0), THEME.dim)

        local panel = new("Frame", {
            Position = UDim2.fromOffset(0, CARD_H), BackgroundColor3 = THEME.bgBottom,
            BorderSizePixel = 0, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0),
        }, frame)
        local options = {}
        local function redraw()
            local c = chosen()
            value.Text = #c > 0 and table.concat(c, ", ") or "-"
            for v, opt in pairs(options) do
                opt.button.BackgroundTransparency = selected[v] and 0 or 1
                opt.text.TextColor3 = selected[v] and THEME.accent or THEME.dim
            end
        end
        for i, v in ipairs(o.Values) do
            local b = new("TextButton", {
                Position = UDim2.fromOffset(6, 4 + (i - 1) * 28), Size = UDim2.new(1, -12, 0, 26),
                BackgroundColor3 = THEME.tabActive, BorderSizePixel = 0, Text = "",
                AutoButtonColor = false,
            }, panel)
            corner(b, 6)
            local t = label(b, {
                Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = v,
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
        local function toggleList()
            open = not open
            move(arrow, { Rotation = open and 180 or 0 }, true)
            local h = open and (#o.Values * 28 + 10) or 0
            move(panel, { Size = UDim2.new(1, 0, 0, h) }, true)
            item.height = CARD_H + h
            relayout(true)
        end
        head.Activated:Connect(toggleList)
        redraw()
    end

    function builders.Button(tab, o)
        local btn = card(tab, "TextButton", function() return o.Title end,
            { full = not (o.Half or o.Pinned), pinned = o.Pinned, height = o.Pinned and 30 or CARD_H })
        label(btn, {
            Size = UDim2.fromScale(1, 1), Text = o.Title, TextColor3 = THEME.accent,
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        btn.Activated:Connect(function()
            if o.Callback then task.spawn(o.Callback) end
        end)
    end

    function builders.Input(tab, o)
        local frame = card(tab, "Frame", function() return o.Title end)
        local box = new("TextBox", {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
            BackgroundTransparency = 1, Text = o.Value or "", PlaceholderText = o.Title,
            PlaceholderColor3 = THEME.dim, ClearTextOnFocus = false, ClipsDescendants = true,
            FontFace = font(), TextSize = 11, TextColor3 = THEME.text,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, frame)
        box.FocusLost:Connect(function() o.Callback(box.Text) end)
    end

    function builders.Stats(tab, o, api)
        local frame = new("Frame", { BackgroundColor3 = THEME.card, BorderSizePixel = 0 }, tab.page)
        corner(frame, 10)
        stroke(frame)
        local item = { frame = frame, full = true, height = 40, name = function() return "Statistics" end }
        table.insert(tab.items, item)
        local lines = {}
        function api:Set(rows)
            local y = 6
            for i, row in ipairs(rows) do
                local height = row.sub and 32 or 19
                local l = lines[i]
                if not l then
                    local holder = new("Frame", { BackgroundTransparency = 1 }, frame)
                    l = {
                        holder = holder,
                        name = label(holder, {
                            Size = UDim2.fromOffset(104, 18), TextColor3 = THEME.dim,
                        }),
                        value = label(holder, {
                            Position = UDim2.fromOffset(110, 0), Size = UDim2.new(1, -110, 0, 18),
                            TextXAlignment = Enum.TextXAlignment.Left,
                        }),
                        sub = label(holder, {
                            Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 13),
                            TextSize = 10, TextColor3 = THEME.accent,
                        }),
                    }
                    lines[i] = l
                end
                l.holder.Position = UDim2.fromOffset(14, y)
                l.holder.Size = UDim2.new(1, -28, 0, height)
                l.name.Text = row.name
                l.value.Text = row.value
                l.sub.Text = row.sub or ""
                y = y + height
            end
            if y + 6 ~= item.height then
                item.height = y + 6
                relayout()
            end
        end
    end

    function builders.Label(tab, text)
        local frame = card(tab, "Frame", function() return text end, { full = true })
        label(frame, { Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -22, 1, 0), Text = text })
    end

    function builders.Divider(tab)
        local frame = new("Frame", {
            BackgroundColor3 = THEME.accentDim, BorderSizePixel = 0,
        }, tab.page)
        table.insert(tab.items, {
            frame = frame, full = true, height = 1, name = function() return "" end,
        })
    end

    function builders.Slider(tab, o)
        local holder = card(tab, "Frame", function() return o.Title end, { full = true, height = 58 })
        makeSlider(holder, o, tab.page, connect)
    end

    function builders.Keybind(tab, o)
        local btn = card(tab, "TextButton", function() return o.Title end)
        label(btn, {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -110, 1, 0), Text = o.Title,
        })
        local value = label(btn, {
            Position = UDim2.new(1, -94, 0.5, -11), Size = UDim2.fromOffset(84, 22),
            Text = toggleKey.Name, TextSize = 11, TextColor3 = THEME.accent,
            BackgroundTransparency = 0, BackgroundColor3 = THEME.bgBottom,
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        corner(value, 6)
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
        local tab = addTab(o.Title, o.Icon)
        lastTab = tab
        for _, run in ipairs(pending) do run(tab) end
        table.clear(pending)
        return makeApi(function() return tab end)
    end

    local notes = new("Frame", {
        Size = UDim2.new(0, 260, 1, -20), Position = UDim2.new(1, -270, 0, 10),
        BackgroundTransparency = 1,
    }, gui)
    new("UIListLayout", {
        Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
    }, notes)

    function Window:Notify(o)
        local n = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = THEME.card, BorderSizePixel = 0,
            FontFace = font(), TextSize = 12, TextColor3 = THEME.text, TextWrapped = true,
            Text = (o.Title or "") .. "\n" .. (o.Content or ""),
        }, notes)
        corner(n, 10)
        stroke(n, THEME.accent, 0.4)
        task.delay(o.Duration or 4, function() n:Destroy() end)
    end

    local opener
    function Window:SetVisible(v)
        main.Visible = v == true
        if opener then opener.Visible = not main.Visible end
    end
    function Window:Destroy() gui:Destroy() end

    close.Activated:Connect(function()
        if opts.OnClose then pcall(opts.OnClose) end
        Window:Destroy()
    end)

    if UIS.TouchEnabled and not UIS.KeyboardEnabled then
        opener = new("TextButton", {
            Size = UDim2.fromOffset(92, 30), Position = UDim2.new(0, 10, 0.5, -15),
            BackgroundColor3 = THEME.card, BorderSizePixel = 0, Text = title,
            FontFace = font(Enum.FontWeight.Bold), TextSize = 13, TextColor3 = THEME.accent,
            Visible = not main.Visible,
        }, gui)
        corner(opener, 10)
        stroke(opener, THEME.accent, 0.4)
        opener.Activated:Connect(function() Window:SetVisible(true) end)
    end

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
            Window:SetVisible(not main.Visible)
        end
    end)

    return Window
end

return Library

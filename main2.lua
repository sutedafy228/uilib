-- Wind Hub UI: вкладки слева, модули в две колонки
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = {}

local THEME = {
    bg        = Color3.fromRGB(28, 18, 30),
    bgBottom  = Color3.fromRGB(17, 14, 22),
    card      = Color3.fromRGB(40, 29, 44),
    cardHover = Color3.fromRGB(55, 39, 60),
    stroke    = Color3.fromRGB(88, 66, 96),
    tab       = Color3.fromRGB(38, 28, 40),
    tabActive = Color3.fromRGB(100, 46, 82),
    accent    = Color3.fromRGB(255, 61, 139),
    off       = Color3.fromRGB(62, 52, 68),
    knobOff   = Color3.fromRGB(125, 112, 132),
    text      = Color3.fromRGB(238, 232, 242),
    dim       = Color3.fromRGB(145, 130, 150),
}

-- размеры как на референсе
local WIDTH, HEIGHT = 716, 440
local HEADER = 54
local SIDEBAR = 156
local CARD_H, GAP_Y = 40, 8

-- иконки Lucide (спрайт-листы из latte-soft/lucide-roblox, размер 48px)
local ICONS = {
    ["x"]            = { 16898613869, Vector2.new(869, 906) },
    ["settings"]     = { 16898613777, Vector2.new(771, 257) },
    ["chevron-down"] = { 16898612819, Vector2.new(196, 918) },
}

local TWEEN = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function move(obj, props, animate)
    if animate then
        TweenService:Create(obj, TWEEN, props):Play()
    else
        for k, v in pairs(props) do obj[k] = v end
    end
end

local function font(weight)
    return Font.new("rbxasset://fonts/families/GothamSSm.json", weight or Enum.FontWeight.Bold)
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
    if props.Font then props.FontFace = nil end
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

    -- ===== Окно =====
    local main = new("Frame", {
        Size = UDim2.fromOffset(WIDTH, HEIGHT), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Visible = opts.Visible == true, Active = true,
    }, gui)
    corner(main, 8)
    stroke(main, THEME.accent, 0.75)
    new("UIGradient", { Color = ColorSequence.new(THEME.bg, THEME.bgBottom), Rotation = 90 }, main)

    -- на маленьком экране окно уменьшается целиком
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
    label(header, {
        Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -90, 1, 0),
        Text = title, TextSize = 24, Font = Enum.Font.GothamBlack, TextColor3 = THEME.accent,
    })
    local close = new("TextButton", {
        Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -50, 0, 12),
        BackgroundColor3 = THEME.card, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    }, header)
    corner(close, 7)
    stroke(close)
    local closeIcon = icon(close, "x", 16, UDim2.fromScale(0.5, 0.5), THEME.text)
    close.MouseEnter:Connect(function() closeIcon.ImageColor3 = THEME.accent end)
    close.MouseLeave:Connect(function() closeIcon.ImageColor3 = THEME.text end)

    local function line(pos, size)
        new("Frame", {
            Position = pos, Size = size, BackgroundColor3 = THEME.stroke,
            BackgroundTransparency = 0.4, BorderSizePixel = 0,
        }, main)
    end
    line(UDim2.fromOffset(0, HEADER), UDim2.new(1, 0, 0, 1))
    line(UDim2.fromOffset(SIDEBAR, HEADER), UDim2.new(0, 1, 1, -HEADER))

    -- ===== Вкладки слева =====
    local sidebar = new("ScrollingFrame", {
        Position = UDim2.fromOffset(8, HEADER + 10), Size = UDim2.new(0, SIDEBAR - 14, 1, -HEADER - 18),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, main)
    -- отступ, чтобы рамки кнопок не обрезались
    new("UIPadding", {
        PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2),
        PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2),
    }, sidebar)
    new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)

    -- водяной знак под модулями
    label(main, {
        Position = UDim2.new(0, SIDEBAR, 1, -150), Size = UDim2.new(1, -SIDEBAR, 0, 90),
        Text = title, TextSize = 56, Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.93,
    })

    -- ===== Поиск и счётчик =====
    local searchHolder = new("Frame", {
        Position = UDim2.fromOffset(SIDEBAR + 14, HEADER + 6), Size = UDim2.fromOffset(186, 22),
        BackgroundColor3 = THEME.bgBottom, BorderSizePixel = 0,
    }, main)
    corner(searchHolder, 11)
    local search = new("TextBox", {
        Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -20, 1, 0),
        BackgroundTransparency = 1, Text = "", PlaceholderText = "SEARCH MODULES",
        PlaceholderColor3 = THEME.dim, TextColor3 = THEME.text, FontFace = font(),
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
    }, searchHolder)
    local counter = label(main, {
        Position = UDim2.new(1, -180, 0, HEADER + 6), Size = UDim2.fromOffset(152, 22),
        TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.dim, TextSize = 10, Text = "",
    })

    local pages = new("Frame", {
        Position = UDim2.fromOffset(SIDEBAR + 14, HEADER + 36),
        Size = UDim2.new(1, -SIDEBAR - 40, 1, -HEADER - 46),
        BackgroundTransparency = 1,
    }, main)

    -- ===== Раскладка: две независимые колонки =====
    local tabs, current = {}, nil

    local function relayout(animate)
        if not current then
            counter.Text = "0 MODULES"
            return
        end
        local query = search.Text:lower()
        local left, right, count, index = 2, 2, 0, 0
        for _, item in ipairs(current.items) do
            local visible = query == "" or item.name():lower():find(query, 1, true) ~= nil
            item.frame.Visible = visible
            if visible then
                local position, size
                if item.full then
                    local y = math.max(left, right)
                    position = UDim2.fromOffset(2, y)
                    size = UDim2.new(1, -8, 0, item.height)
                    left, right, index = y + item.height + GAP_Y, y + item.height + GAP_Y, 0
                elseif index % 2 == 0 then
                    position = UDim2.fromOffset(2, left)
                    size = UDim2.new(0.5, -7, 0, item.height)
                    left += item.height + GAP_Y
                    index += 1
                else
                    position = UDim2.new(0.5, 1, 0, right)
                    size = UDim2.new(0.5, -7, 0, item.height)
                    right += item.height + GAP_Y
                    index += 1
                end
                move(item.frame, { Position = position, Size = size }, animate)
                if item.module then count += 1 end
            end
        end
        current.page.CanvasSize = UDim2.fromOffset(0, math.max(left, right))
        counter.Text = count .. " MODULES"
    end

    local function select(tab)
        current = tab
        search.Text = ""
        for _, t in ipairs(tabs) do
            local active = t == tab
            t.page.Visible = active
            t.button.BackgroundColor3 = active and THEME.tabActive or THEME.tab
            t.stroke.Color = active and THEME.accent or THEME.stroke
            t.stroke.Transparency = active and 0.4 or 0.5
            t.marker.Visible = active
        end
        relayout()
    end

    connect(search:GetPropertyChangedSignal("Text"), function()
        relayout()
    end)

    local function addTab(name)
        local button = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.tab, BorderSizePixel = 0,
            Text = string.upper(name), FontFace = font(Enum.FontWeight.Heavy), TextSize = 12,
            TextColor3 = THEME.text, AutoButtonColor = false, LayoutOrder = #tabs + 1,
        }, sidebar)
        corner(button)
        local marker = new("Frame", {
            Position = UDim2.fromOffset(3, 8), Size = UDim2.fromOffset(2, 18),
            BackgroundColor3 = THEME.accent, BorderSizePixel = 0, Visible = false,
        }, button)
        local page = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.accent,
            CanvasSize = UDim2.new(), Visible = false,
        }, pages)

        local tab = { button = button, marker = marker, stroke = stroke(button), page = page, items = {} }
        table.insert(tabs, tab)
        button.Activated:Connect(function() select(tab) end)
        if not current then select(tab) else select(current) end
        return tab
    end

    -- элементы, добавленные до первой вкладки, попадают в неё
    local pending = {}

    local function card(tab, class, name, extra)
        local props = { BackgroundColor3 = THEME.card, BorderSizePixel = 0, ClipsDescendants = true }
        if class == "TextButton" then
            props.Text = ""
            props.AutoButtonColor = false
        end
        local frame = new(class, props, tab.page)
        corner(frame, 8)
        local border = stroke(frame)
        frame.MouseEnter:Connect(function()
            frame.BackgroundColor3 = THEME.cardHover
            border.Color = THEME.accent
        end)
        frame.MouseLeave:Connect(function()
            frame.BackgroundColor3 = THEME.card
            border.Color = THEME.stroke
        end)
        local item = { frame = frame, height = CARD_H, module = true, name = name }
        if extra then
            for k, v in pairs(extra) do item[k] = v end
        end
        table.insert(tab.items, item)
        return frame, item
    end

    -- ===== Элементы =====
    local builders = {}

    function builders.Toggle(tab, o, api)
        local state = o.Value == true
        local frame, item = card(tab, "Frame", function() return o.Title end, { full = o.Full == true })
        local head = new("TextButton", {
            Size = UDim2.new(1, 0, 0, CARD_H), BackgroundTransparency = 1, Text = "",
        }, frame)
        local title = label(head, {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -62, 1, 0),
            Text = string.upper(o.Title),
        })
        local box = new("Frame", {
            Size = UDim2.fromOffset(30, 16), Position = UDim2.new(1, -42, 0.5, -8), BorderSizePixel = 0,
        }, head)
        corner(box, 8)
        local knob = new("Frame", { Size = UDim2.fromOffset(12, 12), BorderSizePixel = 0 }, box)
        corner(knob, 6)
        local function draw(animate)
            move(box, { BackgroundColor3 = state and THEME.accent or THEME.off }, animate)
            move(knob, {
                BackgroundColor3 = state and THEME.text or THEME.knobOff,
                Position = UDim2.fromOffset(state and 16 or 2, 2),
            }, animate)
        end
        draw(false)
        function api:Set(v)
            state = v == true
            draw(true)
            if o.Callback then task.spawn(o.Callback, state) end
        end
        head.Activated:Connect(function() api:Set(not state) end)

        -- ===== настройки модуля (шестерёнка) =====
        local rows, expanded = {}, false
        local panel, gearIcon

        local function arrange(animate)
            local y = 4
            for _, r in ipairs(rows) do
                move(r.header, { Position = UDim2.fromOffset(8, y) }, animate)
                move(r.arrow, { Rotation = r.open and 180 or 0 }, animate)
                y += 30
                local listHeight = r.open and r.listHeight or 0
                move(r.list, {
                    Position = UDim2.fromOffset(8, y), Size = UDim2.new(1, -16, 0, listHeight),
                }, animate)
                y += listHeight + 4
            end
            y += 4
            panel.Size = UDim2.new(1, 0, 0, y)
            item.height = CARD_H + (expanded and y or 0)
            relayout(animate)
        end

        local function makePanel()
            panel = new("Frame", {
                Position = UDim2.fromOffset(0, CARD_H), BackgroundTransparency = 1,
            }, frame)
            title.Size = UDim2.new(1, -92, 1, 0)
            local gear = new("TextButton", {
                Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -74, 0.5, -12),
                BackgroundColor3 = THEME.bgBottom, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
            }, head)
            corner(gear, 6)
            stroke(gear)
            gearIcon = icon(gear, "settings", 15, UDim2.fromScale(0.5, 0.5), THEME.text)
            gear.Activated:Connect(function()
                expanded = not expanded
                gearIcon.ImageColor3 = expanded and THEME.accent or THEME.text
                move(gearIcon, { Rotation = expanded and 90 or 0 }, true)
                arrange(true)
            end)
        end

        function api:Dropdown(d)
            if not panel then makePanel() end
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
                    if selected[v] then out[#out + 1] = v end
                end
                return out
            end

            local header = new("TextButton", {
                Size = UDim2.new(1, -16, 0, 30), BackgroundColor3 = THEME.bgBottom,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false,
            }, panel)
            corner(header, 6)
            stroke(header)
            local text = label(header, {
                Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -34, 1, 0), TextSize = 11,
            })
            local arrow = icon(header, "chevron-down", 14, UDim2.new(1, -14, 0.5, 0), THEME.dim)
            local list = new("Frame", {
                BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, -16, 0, 0),
            }, panel)

            local row = {
                header = header, arrow = arrow, list = list, open = false,
                listHeight = #d.Values * 28 - 2,
            }
            table.insert(rows, row)

            local buttons = {}
            local function redraw()
                local c = chosen()
                text.Text = string.upper(d.Title) .. ":  " .. (#c > 0 and table.concat(c, ", ") or "-")
                for v, b in pairs(buttons) do
                    b.TextColor3 = selected[v] and THEME.accent or THEME.text
                    b.BackgroundColor3 = selected[v] and THEME.tabActive or THEME.tab
                end
            end
            for i, v in ipairs(d.Values) do
                local b = new("TextButton", {
                    Position = UDim2.fromOffset(0, (i - 1) * 28), Size = UDim2.new(1, 0, 0, 26),
                    BorderSizePixel = 0, Text = v, FontFace = font(), TextSize = 12, AutoButtonColor = false,
                }, list)
                corner(b, 6)
                buttons[v] = b
                b.Activated:Connect(function()
                    if multi then
                        selected[v] = not selected[v] or nil
                    else
                        selected = { [v] = true }
                        row.open = false
                        arrange(true)
                    end
                    redraw()
                    if d.Callback then task.spawn(d.Callback, multi and chosen() or v) end
                end)
            end
            header.Activated:Connect(function()
                row.open = not row.open
                arrange(true)
            end)
            redraw()
            arrange(false)
        end
    end

    function builders.Button(tab, o)
        local btn = card(tab, "TextButton", function() return o.Title end, { full = true })
        label(btn, {
            Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), TextSize = 12,
            Text = string.upper(o.Title),
        })
        btn.Activated:Connect(function()
            if o.Callback then task.spawn(o.Callback) end
        end)
    end

    function builders.Label(tab, text)
        local frame = card(tab, "Frame", function() return text end, { full = true, module = false })
        label(frame, { Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -22, 1, 0), Text = text })
    end

    function builders.Divider(tab)
        local frame = new("Frame", {
            BackgroundColor3 = THEME.accent, BackgroundTransparency = 0.5, BorderSizePixel = 0,
        }, tab.page)
        table.insert(tab.items, {
            frame = frame, full = true, height = 1, module = false,
            name = function() return "" end,
        })
    end

    function builders.Slider(tab, o)
        local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
        local format = o.Format or tostring
        local log = o.Log == true and min > 0 -- для больших диапазонов
        local value = math.clamp(o.Value or min, min, max)

        local holder = card(tab, "Frame", function() return o.Title end)
        label(holder, {
            Position = UDim2.fromOffset(11, 2), Size = UDim2.new(1, -112, 0, 22),
            Text = string.upper(o.Title),
        })
        -- значение можно вписать руками: 12.5B, 750M
        local box = new("TextBox", {
            Size = UDim2.fromOffset(90, 22), Position = UDim2.new(1, -101, 0, 2),
            BackgroundTransparency = 1, FontFace = font(), TextSize = 12,
            TextColor3 = THEME.accent, TextXAlignment = Enum.TextXAlignment.Right,
            ClearTextOnFocus = true,
        }, holder)
        local hit = new("TextButton", {
            Size = UDim2.new(1, -22, 0, 16), Position = UDim2.fromOffset(11, 22),
            BackgroundTransparency = 1, Text = "",
        }, holder)
        local bar = new("Frame", {
            Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0.5, -2),
            BackgroundColor3 = THEME.off, BorderSizePixel = 0,
        }, hit)
        corner(bar, 2)
        local fill = new("Frame", { BackgroundColor3 = THEME.accent, BorderSizePixel = 0 }, bar)
        corner(fill, 2)

        local function draw()
            box.Text = format(value)
            local rel = log and math.log(value / min) / math.log(max / min) or (value - min) / (max - min)
            fill.Size = UDim2.new(math.clamp(rel, 0, 1), 0, 1, 0)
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
                local unit = 10 ^ (math.floor(math.log10(v)) - 2) -- 3 значащие цифры
                set(math.floor(v / unit + 0.5) * unit)
            else
                set(min + math.floor(rel * (max - min) / step + 0.5) * step)
            end
        end

        local dragging = false
        hit.InputBegan:Connect(function(input)
            if isPress(input) then
                dragging = true
                tab.page.ScrollingEnabled = false
                fromX(input.Position.X)
            end
        end)
        connect(UIS.InputChanged, function(input)
            if dragging and isMove(input) then fromX(input.Position.X) end
        end)
        connect(UIS.InputEnded, function(input)
            if dragging and isPress(input) then
                dragging = false
                tab.page.ScrollingEnabled = true
            end
        end)
        box.FocusLost:Connect(function()
            local num, suffix = box.Text:gsub(",", "."):match("^%s*([%d%.]+)%s*([kKmMbBtT]?)")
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

    -- ===== API (такое же, как в старой библиотеке) =====
    local function makeApi(getTab)
        local Api = {}
        for kind, build in pairs(builders) do
            Api[kind] = function(_, o)
                local result = {}
                -- настройки, заданные до появления первой вкладки
                local queued = {}
                if kind == "Toggle" then
                    function result:Dropdown(d) table.insert(queued, d) end
                end
                local function run(tab)
                    build(tab, o, result)
                    for _, d in ipairs(queued) do result:Dropdown(d) end
                    relayout()
                end
                local tab = getTab()
                if tab then run(tab) else table.insert(pending, run) end
                return result
            end
        end
        return Api
    end

    local Window = makeApi(function() return tabs[1] end)

    -- каждая секция = отдельная вкладка слева
    function Window:Section(o)
        local tab = addTab(o.Title)
        for _, run in ipairs(pending) do run(tab) end
        table.clear(pending)
        return makeApi(function() return tab end)
    end

    -- ===== Уведомления =====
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
            FontFace = font(), TextSize = 13, TextColor3 = THEME.text, TextWrapped = true,
            Text = (o.Title or "") .. "\n" .. (o.Content or ""),
        }, notes)
        corner(n, 8)
        stroke(n, THEME.accent, 0.5)
        task.delay(o.Duration or 4, function() n:Destroy() end)
    end

    -- ===== Открытие / закрытие / перетаскивание =====
    local opener
    function Window:SetVisible(v)
        main.Visible = v == true
        if opener then opener.Visible = not main.Visible end
    end
    function Window:Destroy() gui:Destroy() end

    close.Activated:Connect(function() Window:SetVisible(false) end)

    -- на телефоне нет RightShift, поэтому нужна кнопка открытия
    if UIS.TouchEnabled and not UIS.KeyboardEnabled then
        opener = new("TextButton", {
            Size = UDim2.fromOffset(92, 30), Position = UDim2.new(0, 10, 0.5, -15),
            BackgroundColor3 = THEME.card, BorderSizePixel = 0, Text = title,
            FontFace = font(Enum.FontWeight.Heavy), TextSize = 13, TextColor3 = THEME.accent,
            Visible = not main.Visible,
        }, gui)
        corner(opener, 8)
        stroke(opener, THEME.accent, 0.5)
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
    -- gameProcessed не проверяем: Shift Lock "съедает" правый Shift
    connect(UIS.InputBegan, function(input)
        if input.KeyCode == toggleKey and not UIS:GetFocusedTextBox() then
            Window:SetVisible(not main.Visible)
        end
    end)

    return Window
end

return Library

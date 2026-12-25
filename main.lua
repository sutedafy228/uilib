-- WindUILite: одно окно без вкладок
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Library = {}

local THEME = {
    bg     = Color3.fromRGB(24, 22, 32),
    item   = Color3.fromRGB(38, 34, 50),
    option = Color3.fromRGB(31, 28, 41),
    accent = Color3.fromRGB(255, 130, 190),
    off    = Color3.fromRGB(80, 76, 96),
    text   = Color3.fromRGB(240, 238, 248),
}

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, r)
    new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, obj)
end

local function textProps(extra)
    local props = {
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 13,
        TextColor3 = THEME.text, TextXAlignment = Enum.TextXAlignment.Left,
    }
    for k, v in pairs(extra) do props[k] = v end
    return props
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

function Library:CreateWindow(opts)
    opts = opts or {}
    local title = opts.Title or "Window"
    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
    local parent = guiParent()
    local guiName = "WindUILite_" .. title

    local old = parent:FindFirstChild(guiName)
    if old then old:Destroy() end

    local gui = new("ScreenGui", {
        Name = guiName, ResetOnSpawn = false, DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parent)

    local main = new("Frame", {
        Size = UDim2.fromOffset(320, 420), Position = UDim2.new(0.5, -160, 0.5, -210),
        BackgroundColor3 = THEME.bg, BorderSizePixel = 0,
        Visible = opts.Visible == true,
    }, gui)
    corner(main, 10)
    new("UIStroke", { Color = THEME.accent, Thickness = 1 }, main)

    local top = new("TextLabel", textProps({
        Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 0),
        Text = title, TextSize = 15, Font = Enum.Font.GothamBold, Active = true,
    }), main)

    local body = new("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 38), Size = UDim2.new(1, -20, 1, -48),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, main)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)

    local notes = new("Frame", {
        Size = UDim2.new(0, 260, 1, -20), Position = UDim2.new(1, -270, 0, 10),
        BackgroundTransparency = 1,
    }, gui)
    new("UIListLayout", {
        Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
    }, notes)

    -- перетаскивание за заголовок
    local dragStart, startPos
    local function isPress(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
    end
    top.InputBegan:Connect(function(input)
        if isPress(input) then dragStart, startPos = input.Position, main.Position end
    end)
    local conns = {
        UIS.InputChanged:Connect(function(input)
            if dragStart and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                    startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end),
        UIS.InputEnded:Connect(function(input)
            if isPress(input) then dragStart = nil end
        end),
        -- gameProcessed не проверяем: Shift Lock "съедает" правый Shift
        UIS.InputBegan:Connect(function(input)
            if input.KeyCode == toggleKey and not UIS:GetFocusedTextBox() then
                main.Visible = not main.Visible
            end
        end),
    }
    gui.Destroying:Connect(function()
        for _, c in ipairs(conns) do c:Disconnect() end
    end)

    local order = 0
    local function nextOrder()
        order += 1
        return order
    end

    local function row(class, parentObj, height)
        local r = new(class, {
            Size = UDim2.new(1, -6, 0, height or 32), BackgroundColor3 = THEME.item,
            BorderSizePixel = 0, LayoutOrder = nextOrder(),
        }, parentObj)
        if class == "TextButton" then r.Text = "" end
        corner(r)
        return r
    end

    -- одни и те же элементы для окна и для каждой секции
    local function makeApi(container)
    local Window = {}

    function Window:Toggle(o)
        local state = o.Value == true
        local btn = row("TextButton", container)
        new("TextLabel", textProps({
            Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(10, 0), Text = o.Title,
        }), btn)
        local box = new("Frame", {
            Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -46, 0.5, -9), BorderSizePixel = 0,
        }, btn)
        corner(box, 9)
        local knob = new("Frame", { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = THEME.text, BorderSizePixel = 0 }, box)
        corner(knob, 7)
        local function draw()
            box.BackgroundColor3 = state and THEME.accent or THEME.off
            knob.Position = UDim2.fromOffset(state and 20 or 2, 2)
        end
        draw()
        local api = {}
        function api:Set(v)
            state = v == true
            draw()
            if o.Callback then task.spawn(o.Callback, state) end
        end
        btn.Activated:Connect(function() api:Set(not state) end)
        return api
    end

    function Window:Dropdown(o)
        local multi = o.Multi == true
        local selected = {}
        if multi then
            for _, v in ipairs(o.Value or {}) do selected[v] = true end
        elseif o.Value then
            selected[o.Value] = true
        end

        local holder = new("Frame", {
            Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = nextOrder(),
        }, container)
        new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, holder)

        local head = row("TextButton", holder)
        head.Size = UDim2.new(1, 0, 0, 32)
        local headText = new("TextLabel", textProps({
            Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
        }), head)

        local list = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Visible = false, LayoutOrder = nextOrder(),
        }, holder)
        new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list)

        local buttons = {}
        local function chosen()
            local out = {}
            for _, v in ipairs(o.Values) do
                if selected[v] then out[#out + 1] = v end
            end
            return out
        end
        local function draw()
            local c = chosen()
            headText.Text = o.Title .. ": " .. (#c > 0 and table.concat(c, ", ") or "-")
            for v, b in pairs(buttons) do
                b.TextColor3 = selected[v] and THEME.accent or THEME.text
            end
        end

        for _, v in ipairs(o.Values) do
            local b = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = THEME.option, BorderSizePixel = 0,
                Font = Enum.Font.Gotham, TextSize = 13, Text = v, LayoutOrder = nextOrder(),
            }, list)
            corner(b)
            buttons[v] = b
            b.Activated:Connect(function()
                if multi then
                    selected[v] = not selected[v] or nil
                else
                    selected = { [v] = true }
                    list.Visible = false
                end
                draw()
                if o.Callback then
                    task.spawn(o.Callback, multi and chosen() or v)
                end
            end)
        end
        head.Activated:Connect(function() list.Visible = not list.Visible end)
        draw()
    end

    function Window:Button(o)
        local btn = row("TextButton", container)
        btn.Font, btn.TextSize, btn.TextColor3 = Enum.Font.GothamBold, 13, THEME.accent
        btn.Text = o.Title
        btn.Activated:Connect(function()
            if o.Callback then task.spawn(o.Callback) end
        end)
    end

    function Window:Label(text)
        new("TextLabel", textProps({
            Size = UDim2.new(1, -6, 0, 20), Text = text, LayoutOrder = nextOrder(),
        }), container)
    end

    function Window:Divider()
        new("Frame", {
            Size = UDim2.new(1, -6, 0, 1), BackgroundColor3 = THEME.accent,
            BackgroundTransparency = 0.5, BorderSizePixel = 0, LayoutOrder = nextOrder(),
        }, container)
    end

    function Window:Slider(o)
        local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
        local format = o.Format or tostring
        local log = o.Log == true and min > 0 -- для больших диапазонов
        local value = math.clamp(o.Value or min, min, max)

        local holder = row("Frame", container, 48)
        new("TextLabel", textProps({
            Size = UDim2.new(1, -110, 0, 26), Position = UDim2.fromOffset(10, 0), Text = o.Title,
        }), holder)
        -- значение можно вписать руками: 12.5B, 750M
        local box = new("TextBox", textProps({
            Size = UDim2.fromOffset(90, 26), Position = UDim2.new(1, -100, 0, 0),
            TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.accent,
            ClearTextOnFocus = true,
        }), holder)
        local hit = new("TextButton", {
            Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 26),
            BackgroundTransparency = 1, Text = "",
        }, holder)
        local bar = new("Frame", {
            Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3),
            BackgroundColor3 = THEME.off, BorderSizePixel = 0,
        }, hit)
        corner(bar, 3)
        local fill = new("Frame", { BackgroundColor3 = THEME.accent, BorderSizePixel = 0 }, bar)
        corner(fill, 3)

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
                body.ScrollingEnabled = false
                fromX(input.Position.X)
            end
        end)
        table.insert(conns, UIS.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                fromX(input.Position.X)
            end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(input)
            if dragging and isPress(input) then
                dragging = false
                body.ScrollingEnabled = true
            end
        end))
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

    return Window
    end -- makeApi

    local Window = makeApi(body)

    -- подзаголовок, который открывается и закрывается по клику
    function Window:Section(o)
        local open = o.Open == true
        local head = row("TextButton", body, 30)
        head.BackgroundColor3 = THEME.option
        head.Font = Enum.Font.GothamBold
        local content = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = nextOrder(),
        }, body)
        new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, content)
        local function draw()
            head.Text = o.Title
            -- открытый раздел: розовый и чуть крупнее
            head.TextColor3 = open and THEME.accent or THEME.text
            head.TextSize = open and 16 or 14
            content.Visible = open
        end
        head.Activated:Connect(function()
            open = not open
            draw()
        end)
        draw()
        return makeApi(content)
    end

    function Window:Notify(o)
        local n = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = THEME.bg, BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = THEME.text, TextWrapped = true,
            Text = (o.Title or "") .. "\n" .. (o.Content or ""),
        }, notes)
        corner(n, 8)
        task.delay(o.Duration or 4, function() n:Destroy() end)
    end

    function Window:SetVisible(v) main.Visible = v == true end
    function Window:Destroy() gui:Destroy() end

    return Window
end

return Library

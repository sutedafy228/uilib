--[=[
    Midnight UI Library
    Public entry point:
        local UI = loadstring(game:HttpGet(URL))()
        local Window = UI:CreateWindow({ Title = "My Hub", Icon = "door-open" })
]=]

local LoadingTick = os.clock()
local Library do
    -- Services
    local Workspace = game:GetService("Workspace")
    local UserInputService = game:GetService("UserInputService")
    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")
    local RunService = game:GetService("RunService")
    local CoreGui = cloneref and cloneref(game:GetService("CoreGui")) or game:GetService("CoreGui")
    local TweenService = game:GetService("TweenService")

    gethui = gethui or function() return CoreGui end

    -- Variables
    local LocalPlayer = Players.LocalPlayer
    local Camera = Workspace.CurrentCamera
    local Mouse = cloneref and cloneref(LocalPlayer:GetMouse()) or LocalPlayer:GetMouse()

    -- Globals
    local FromRGB = Color3.fromRGB
    local FromHSV = Color3.fromHSV
    local FromHex = Color3.fromHex

    local RGBSequence = ColorSequence.new
    local RGBSequenceKeypoint = ColorSequenceKeypoint.new
    local NumSequence = NumberSequence.new
    local NumSequenceKeypoint = NumberSequenceKeypoint.new

    local UDim2New = UDim2.new
    local UDimNew = UDim.new
    local Vector2New = Vector2.new

    local MathClamp = math.clamp
    local MathFloor = math.floor
    local MathAbs = math.abs
    local MathSin = math.sin

    local TableInsert = table.insert
    local TableFind = table.find
    local TableRemove = table.remove
    local TableConcat = table.concat
    local TableClone = table.clone
    local TableUnpack = table.unpack

    local StringFormat = string.format
    local StringFind = string.find
    local StringGSub = string.gsub
    local StringLower = string.lower
    local StringSub = string.sub
    local StringLen = string.len

    local InstanceNew = Instance.new
    local RectNew = Rect.new
    local IsMobile = UserInputService.TouchEnabled or false

    Library = {
        Theme = { },
        MenuKeybind = tostring(Enum.KeyCode.RightShift),
        Flags = { },
        FadeSpeed = 0.3,
        Tween = { Time = 0.3, Style = Enum.EasingStyle.Cubic, Direction = Enum.EasingDirection.Out },
        Folders = { Directory = "midnighthub", Configs = "midnighthub/Configs", Assets = "midnighthub/Assets" },
        Images = {
            ["Saturation"] = {"Saturation.png", "https://github.com/sametexe001/images/blob/main/saturation.png?raw=true" },
            ["Value"] = { "Value.png", "https://github.com/sametexe001/images/blob/main/value.png?raw=true" },
            ["Hue"] = { "Hue.png", "https://github.com/sametexe001/images/blob/main/horizontalhue.png?raw=true" },
            ["Checkers"] = { "Checkers.png", "https://github.com/sametexe001/images/blob/main/checkers.png?raw=true" },
        },
        Pages = { },
        Sections = { },
        Connections = { },
        Threads = { },
        ThemeMap = { },
        ThemeItems = { },
        OpenFrames = { },
        SetFlags = { },
        UnnamedConnections = 0,
        UnnamedFlags = 0,
        Colorpickers = { },
        Holder = nil,
        NotifHolder = nil,
        UnusedHolder = nil,
        CopiedColor = false,
        Font = nil
    }

    Library.__index = Library
    Library.Pages.__index = Library.Pages
    Library.Sections.__index = Library.Sections

    local Themes = {
        ["Default"] = {
            ["Background"] = FromRGB(15, 14, 18),
            ["Inline"] = FromRGB(26, 24, 31),
            ["Text"] = FromRGB(255, 255, 255),
            ["Element"] = FromRGB(40, 38, 49),
            ["Accent"] = FromRGB(0, 255, 255),
            ["Image"] = FromRGB(255, 255, 255),
            ["Gradient"] = FromRGB(211, 211, 211)
        }
    }
    Library.Theme = TableClone(Themes["Default"])

    -- Folders / Images
    for Index, Value in Library.Folders do
        if not isfolder(Value) then makefolder(Value) end
    end
    for Index, Value in Library.Images do
        local ImageName, ImageLink = Value[1], Value[2]
        if not isfile(Library.Folders.Assets .. "/" .. ImageName) then
            writefile(Library.Folders.Assets .. "/" .. ImageName, game:HttpGet(ImageLink))
        end
    end

    -- Tween
    local Tween = { } do
        Tween.__index = Tween

        Tween.Create = function(self, Item, Info, Goal, IsRawItem)
            Item = IsRawItem and Item or Item.Instance
            Info = Info or TweenInfo.new(Library.Tween.Time, Library.Tween.Style, Library.Tween.Direction)
            local NewTween = {
                Tween = TweenService:Create(Item, Info, Goal),
                Info = Info, Goal = Goal, Item = Item
            }
            NewTween.Tween:Play()
            setmetatable(NewTween, Tween)
            return NewTween
        end

        Tween.GetProperty = function(self, Item)
            Item = Item or self.Item
            if Item:IsA("Frame") then return { "BackgroundTransparency" }
            elseif Item:IsA("TextLabel") or Item:IsA("TextButton") then return { "TextTransparency", "BackgroundTransparency" }
            elseif Item:IsA("ImageLabel") or Item:IsA("ImageButton") then return { "BackgroundTransparency", "ImageTransparency" }
            elseif Item:IsA("ScrollingFrame") then return { "BackgroundTransparency", "ScrollBarImageTransparency" }
            elseif Item:IsA("TextBox") then return { "TextTransparency", "BackgroundTransparency" }
            elseif Item:IsA("UIStroke") then return { "Transparency" } end
        end

        Tween.FadeItem = function(self, Item, Property, Visibility, Speed)
            local Item = Item or self.Item
            local OldTransparency = Item[Property]
            Item[Property] = Visibility and 1 or OldTransparency
            local NewTween = Tween:Create(Item, TweenInfo.new(Speed or Library.FadeSpeed, Library.Tween.Style, Library.Tween.Direction), {
                [Property] = Visibility and OldTransparency or 1
            }, true)
            Library:Connect(NewTween.Tween.Completed, function()
                if not Visibility then task.wait() Item[Property] = OldTransparency end
            end)
            return NewTween
        end

        Tween.Get = function(self) if not self.Tween then return end return self.Tween, self.Info, self.Goal end
        Tween.Pause = function(self) if not self.Tween then return end self.Tween:Pause() end
        Tween.Play = function(self) if not self.Tween then return end self.Tween:Play() end
        Tween.Clean = function(self) if not self.Tween then return end Tween:Pause() self = nil end
    end

    -- Instances
    local Instances = { } do
        Instances.__index = Instances

        Instances.Create = function(self, Class, Properties)
            local NewItem = { Instance = InstanceNew(Class), Properties = Properties, Class = Class }
            setmetatable(NewItem, Instances)
            for Property, Value in NewItem.Properties do
                NewItem.Instance[Property] = Value
            end
            return NewItem
        end

        Instances.AddToTheme = function(self, Properties)
            if not self.Instance then return end
            Library:AddToTheme(self, Properties)
        end

        Instances.ChangeItemTheme = function(self, Properties)
            if not self.Instance then return end
            Library:ChangeItemTheme(self, Properties)
        end

        Instances.Set = function(self, Property, Value)
            if not self.Instance then return end
            if not self.Instance[Property] then return end
            self.Instance[Property] = Value
        end

        Instances.Connect = function(self, Event, Callback, Name)
            if not self.Instance then return end
            if not self.Instance[Event] then return end
            if IsMobile then
                if Event == "MouseButton1Down" or Event == "MouseButton1Click" then Event = "TouchTap"
                elseif Event == "MouseButton2Down" or Event == "MouseButton2Click" then Event = "TouchLongPress" end
            end
            return Library:Connect(self.Instance[Event], Callback, Name)
        end

        Instances.Tween = function(self, Info, Goal)
            if not self.Instance then return end
            return Tween:Create(self, Info, Goal)
        end

        Instances.Disconnect = function(self, Name)
            if not self.Instance then return end
            return Library:Disconnect(Name)
        end

        Instances.Clean = function(self)
            if not self.Instance then return end
            self.Instance:Destroy()
            self = nil
        end

        Instances.MakeDraggable = function(self)
            if not self.Instance then return end
            local Gui = self.Instance
            local Dragging, DragStart, StartPosition, InputChanged = false, nil, nil, nil
            local Set = function(Input)
                local DragDelta = Input.Position - DragStart
                self:Tween(TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Position = UDim2New(StartPosition.X.Scale, StartPosition.X.Offset + DragDelta.X, StartPosition.Y.Scale, StartPosition.Y.Offset + DragDelta.Y)
                })
            end
            self:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Dragging = true
                    DragStart = Input.Position
                    StartPosition = Gui.Position
                    if InputChanged then return end
                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Dragging = false
                            if InputChanged then InputChanged:Disconnect() InputChanged = nil end
                        end
                    end)
                end
            end)
            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Dragging then Set(Input) end
                end
            end)
            return Dragging
        end

        Instances.OnHover = function(self, Function)
            if not self.Instance then return end
            return Library:Connect(self.Instance.MouseEnter, Function)
        end
        Instances.OnHoverLeave = function(self, Function)
            if not self.Instance then return end
            return Library:Connect(self.Instance.MouseLeave, Function)
        end
    end

    -- Custom font
    local CustomFont = { } do
        function CustomFont:New(Name, Weight, Style, Data)
            if isfile(Library.Folders.Assets .. "/" .. Name .. ".json") then
                return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
            end
            if not isfile(Library.Folders.Assets .. "/" .. Name .. ".ttf") then
                writefile(Library.Folders.Assets .. "/" .. Name .. ".ttf", game:HttpGet(Data.Url))
            end
            local FontData = {
                name = Name,
                faces = { { name = "Regular", weight = Weight, style = Style, assetId = getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".ttf") } }
            }
            writefile(Library.Folders.Assets .. "/" .. Name .. ".json", HttpService:JSONEncode(FontData))
            return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
        end
        function CustomFont:Get(Name)
            if isfile(Library.Folders.Assets .. "/" .. Name .. ".json") then
                return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
            end
        end
        CustomFont:New("PoppinsMedium", 400, "Regular", { Url = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/Poppins-Medium.ttf" })
        Library.Font = CustomFont:Get("PoppinsMedium")
    end

    Library.Holder = Instances:Create("ScreenGui", {
        Parent = gethui(), Name = "\0", ZIndexBehavior = Enum.ZIndexBehavior.Global, DisplayOrder = 2, ResetOnSpawn = false
    })
    Library.UnusedHolder = Instances:Create("ScreenGui", {
        Parent = gethui(), Name = "\0", ZIndexBehavior = Enum.ZIndexBehavior.Global, Enabled = false
    })
    Library.NotifHolder = Instances:Create("Frame", {
        Parent = Library.Holder.Instance, Name = "\0", BackgroundTransparency = 1, Size = UDim2New(0, 0, 1, 0),
        BorderColor3 = FromRGB(0, 0, 0), BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = FromRGB(255, 255, 255)
    })
    Instances:Create("UIListLayout", {
        Parent = Library.NotifHolder.Instance, Name = "\0",
        VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDimNew(0, 14), SortOrder = Enum.SortOrder.LayoutOrder
    })
    Instances:Create("UIPadding", {
        Parent = Library.NotifHolder.Instance, Name = "\0",
        PaddingTop = UDimNew(0, 12), PaddingBottom = UDimNew(0, 12),
        PaddingRight = UDimNew(0, 12), PaddingLeft = UDimNew(0, 12)
    })

    Library.Unload = function(self)
        for Index, Value in self.Connections do Value.Connection:Disconnect() end
        for Index, Value in self.Threads do coroutine.close(Value) end
        if self.Holder then self.Holder:Clean() end
        Library = nil
        getgenv().Library = nil
    end

    Library.GetImage = function(self, Image)
        local ImageData = self.Images[Image]
        if not ImageData then return end
        return getcustomasset(self.Folders.Assets .. "/" .. ImageData[1])
    end

    Library.Round = function(self, Number, Float)
        local Multiplier = 1 / (Float or 1)
        return MathFloor(Number * Multiplier) / Multiplier
    end

    Library.Thread = function(self, Function)
        local NewThread = coroutine.create(Function)
        coroutine.wrap(function() coroutine.resume(NewThread) end)()
        TableInsert(self.Threads, NewThread)
        return NewThread
    end

    Library.SafeCall = function(self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, TableUnpack(Arguements))
        if not Success then warn(Result) return false end
        return Success
    end

    Library.Connect = function(self, Event, Callback, Name)
        Name = Name or StringFormat("Connection%s%s", self.UnnamedConnections + 1, HttpService:GenerateGUID(false))
        local NewConnection = { Event = Event, Callback = Callback, Name = Name, Connection = nil }
        Library:Thread(function() NewConnection.Connection = Event:Connect(Callback) end)
        TableInsert(self.Connections, NewConnection)
        return NewConnection
    end

    Library.Disconnect = function(self, Name)
        for _, Connection in self.Connections do
            if Connection.Name == Name then
                Connection.Connection:Disconnect()
                break
            end
        end
    end

    Library.NextFlag = function(self)
        local FlagNumber = self.UnnamedFlags + 1
        return StringFormat("Flag%s%s", FlagNumber, HttpService:GenerateGUID(false))
    end

    Library.LimitHeight = function(self, Item, MaxHeight)
        Item = Item.Instance
        local AbsoluteSize = Item.AbsoluteSize
        if AbsoluteSize.Y >= MaxHeight then
            Item.Size = UDim2New(0, AbsoluteSize.X, 0, MaxHeight)
        end
    end

    Library.AddToTheme = function(self, Item, Properties)
        Item = Item.Instance or Item
        local ThemeData = { Item = Item, Properties = Properties }
        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then Item[Property] = self.Theme[Value]
            else Item[Property] = Value() end
        end
        TableInsert(self.ThemeItems, ThemeData)
        self.ThemeMap[Item] = ThemeData
    end

    Library.RemoveFromTheme = function(self, Item)
        Item = Item.Instance or Item
        if not self.ThemeMap[Item] then return end
        self.ThemeMap[Item].Properties = nil
        self.ThemeMap[Item] = nil
    end

    Library.ChangeItemTheme = function(self, Item, Properties)
        Item = Item.Instance or Item
        if not self.ThemeMap[Item] then return end
        self.ThemeMap[Item].Properties = Properties
    end

    Library.ChangeTheme = function(self, Theme, Color)
        self.Theme[Theme] = Color
        for _, Item in self.ThemeItems do
            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then Item.Item[Property] = Color
                elseif type(Value) == "function" then Item.Item[Property] = Value() end
            end
        end
    end

    Library.GetConfig = function(self)
        local Config = { }
        Library:SafeCall(function()
            for Index, Value in Library.Flags do
                if type(Value) == "table" and Value.Key then
                    Config[Index] = {Key = tostring(Value.Key), Mode = Value.Mode}
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = {Color = "#" .. Value.Color, Alpha = Value.Alpha}
                else Config[Index] = Value end
            end
        end)
        return HttpService:JSONEncode(Config)
    end

    Library.LoadConfig = function(self, Config)
        local Decoded = HttpService:JSONDecode(Config)
        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do
                local SetFunction = Library.SetFlags[Index]
                if not SetFunction then continue end
                if type(Value) == "table" and Value.Key then SetFunction(Value)
                elseif type(Value) == "table" and Value.Color then SetFunction(Value.Color, Value.Alpha)
                else SetFunction(Value) end
            end
        end)
        return Success, Result
    end

    Library.DeleteConfig = function(self, Config)
        if isfile(Library.Folders.Configs .. "/" .. Config) then
            delfile(Library.Folders.Configs .. "/" .. Config)
        end
    end

    Library.RefreshConfigsList = function(self, Element)
        local CurrentList = { } local List = { }
        local ConfigFolderName = StringGSub(Library.Folders.Configs, Library.Folders.Directory .. "/", "")
        for Index, Value in listfiles(Library.Folders.Configs) do
            local FileName = StringGSub(Value, Library.Folders.Directory .. "\\" .. ConfigFolderName .. "\\", "")
            List[Index] = FileName
        end
        local IsNew = #List ~= CurrentList
        if not IsNew then
            for Index = 1, #List do
                if List[Index] ~= CurrentList[Index] then IsNew = true break end
            end
        else
            CurrentList = List
            Element:Refresh(CurrentList)
        end
    end

    Library.IsMouseOverFrame = function(self, Frame)
        Frame = Frame.Instance
        local MousePosition = Vector2New(Mouse.X, Mouse.Y)
        return MousePosition.X >= Frame.AbsolutePosition.X and MousePosition.X <= Frame.AbsolutePosition.X + Frame.AbsoluteSize.X
        and MousePosition.Y >= Frame.AbsolutePosition.Y and MousePosition.Y <= Frame.AbsolutePosition.Y + Frame.AbsoluteSize.Y
    end

    -- ============================================================
    -- COMPONENTS
    -- ============================================================
    local Components = { } do

        Components.Toggle = function(self, Data)
            local Toggle = { Flag = Data.Flag, Value = false }
            local Items = { } do
                Items["Toggle"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 2,
                    Size = UDim2New(1, 0, 0, 16), BorderSizePixel = 0, TextSize = 14, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Toggle"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = Data.Name,
                    AnchorPoint = Vector2New(0, 0.5), Size = UDim2New(0, 0, 0, 15), BackgroundTransparency = 1,
                    Position = UDim2New(0, 0, 0.5, 0), ZIndex = 2, BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})
                Items["Indicator"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance, Name = "\0", AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, 0, 0, 0), ZIndex = 2, BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 18, 0, 18), BorderSizePixel = 0, BackgroundColor3 = FromRGB(40, 38, 49)
                })  Items["Indicator"]:AddToTheme({BackgroundColor3 = "Element"})
                Instances:Create("UICorner", { Parent = Items["Indicator"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = Items["Indicator"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["Check"] = Instances:Create("ImageLabel", {
                    Parent = Items["Indicator"].Instance, Name = "\0", ImageColor3 = FromRGB(0, 0, 0),
                    ImageTransparency = 1, BorderColor3 = FromRGB(0, 0, 0), AnchorPoint = Vector2New(0.5, 0.5),
                    Image = "rbxassetid://100217033137980", BackgroundTransparency = 1, Position = UDim2New(0.5, 0, 0.5, 0),
                    ZIndex = 2, Size = UDim2New(1, -4, 1, -4), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Items["SubElements"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance, Name = "\0", BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(1, 0), BackgroundTransparency = 1, Position = UDim2New(1, -24, 0, 0),
                    Size = UDim2New(0, 0, 1, 0), ZIndex = 2, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UIListLayout", {
                    Parent = Items["SubElements"].Instance, Name = "\0", FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDimNew(0, 6), SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            function Toggle:Get() return self.Value end
            function Toggle:Set(Bool)
                self.Value = Bool
                Library.Flags[self.Flag] = self.Value
                if self.Value then
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme.Accent})
                    Items["Check"]:Tween(nil, {ImageTransparency = 0})
                else
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Element"})
                    Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
                    Items["Check"]:Tween(nil, {ImageTransparency = 1})
                end
                if Data.Callback then Library:SafeCall(Data.Callback, self.Value) end
            end
            function Toggle:SetVisibility(Bool) Items["Toggle"].Instance.Visible = Bool end

            Items["Toggle"]:Connect("MouseButton1Down", function() Toggle:Set(not Toggle.Value) end)
            Toggle:Set(Data.Default)
            Library.SetFlags[Toggle.Flag] = function(Value) Toggle:Set(Value) end
            return Toggle, Items
        end

        Components.Button = function(self, Data)
            local Button = { }
            local Items = { } do
                Items["Button"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance, Name = "\0", BackgroundTransparency = 1, BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2, Size = UDim2New(1, 0, 0, 25), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UIListLayout", {
                    Parent = Items["Button"].Instance, Name = "\0", FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill, Padding = UDimNew(0, 8), SortOrder = Enum.SortOrder.LayoutOrder
                })
            end
            function Button:Add(Name, Callback)
                local SubButton = { } local SubItems = { }
                SubItems["NewButton"] = Instances:Create("TextButton", {
                    Parent = Items["Button"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    AutoButtonColor = false, Size = UDim2New(1, 0, 1, 0), BorderSizePixel = 0,
                    ZIndex = 2, TextSize = 14, BackgroundColor3 = FromRGB(40, 38, 49)
                })  SubItems["NewButton"]:AddToTheme({BackgroundColor3 = "Element"})
                Instances:Create("UICorner", { Parent = SubItems["NewButton"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = SubItems["NewButton"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                SubItems["Text"] = Instances:Create("TextLabel", {
                    Parent = SubItems["NewButton"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = Name,
                    AnchorPoint = Vector2New(0.5, 0.5), Size = UDim2New(0, 0, 0, 15), BackgroundTransparency = 1,
                    Position = UDim2New(0.5, 0, 0.5, 0), ZIndex = 2, BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  SubItems["Text"]:AddToTheme({TextColor3 = "Text"})
                function SubButton:Press()
                    SubItems["NewButton"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    SubItems["NewButton"]:Tween(nil, {BackgroundColor3 = Library.Theme.Accent})
                    Library:SafeCall(Callback)
                    task.wait(0.1)
                    SubItems["NewButton"]:ChangeItemTheme({BackgroundColor3 = "Element"})
                    SubItems["NewButton"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
                end
                SubItems["NewButton"]:Connect("MouseButton1Down", function() SubButton:Press() end)
                return SubButton, SubItems
            end
            return Button, Items
        end

        Components.Slider = function(self, Data)
            local Slider = { Flag = Data.Flag, Value = 0, Sliding = false }
            local Items = { } do
                Items["Slider"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance, Name = "\0", BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(1, 0, 0, 33), ZIndex = 2, BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Slider"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = Data.Name,
                    ZIndex = 2, BackgroundTransparency = 1, Size = UDim2New(0, 0, 0, 15),
                    BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.X, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})
                Items["RealSlider"] = Instances:Create("TextButton", {
                    Parent = Items["Slider"].Instance, Text = "", AutoButtonColor = false, Name = "\0",
                    AnchorPoint = Vector2New(0, 1), Position = UDim2New(0, 0, 1, 0), BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 12), ZIndex = 2, BorderSizePixel = 0, BackgroundColor3 = FromRGB(40, 38, 49), ClipsDescendants = true
                })  Items["RealSlider"]:AddToTheme({BackgroundColor3 = "Element"})
                Instances:Create("UICorner", { Parent = Items["RealSlider"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = Items["RealSlider"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["Accent"] = Instances:Create("Frame", {
                    Parent = Items["RealSlider"].Instance, Name = "\0", BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0.3, 0, 1, 0), BorderSizePixel = 0, ZIndex = 2, BackgroundColor3 = FromRGB(0, 178, 255)
                })  Items["Accent"]:AddToTheme({BackgroundColor3 = "Accent"})
                Instances:Create("UICorner", { Parent = Items["Accent"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["Circle"] = Instances:Create("Frame", {
                    Parent = Items["Accent"].Instance, Name = "\0", AnchorPoint = Vector2New(1, 0.5),
                    Position = UDim2New(1, -3, 0.5, 0), BorderColor3 = FromRGB(0, 0, 0), ZIndex = 2,
                    Size = UDim2New(0, 8, 0, 8), BorderSizePixel = 0, BackgroundColor3 = FromRGB(40, 38, 49)
                })  Items["Circle"]:AddToTheme({BackgroundColor3 = "Element"})
                Instances:Create("UICorner", { Parent = Items["Circle"].Instance, Name = "\0", CornerRadius = UDimNew(1, 0) })
                Instances:Create("UIGradient", {
                    Parent = Items["Accent"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["Value"] = Instances:Create("TextLabel", {
                    Parent = Items["Slider"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), ZIndex = 2, BorderColor3 = FromRGB(0, 0, 0), Text = "20s",
                    AnchorPoint = Vector2New(1, 0), Size = UDim2New(0, 0, 0, 15), BackgroundTransparency = 1,
                    Position = UDim2New(1, -1, 0, 0), BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Value"]:AddToTheme({TextColor3 = "Text"})
            end

            function Slider:Get() return self.Value end
            function Slider:Set(Value)
                self.Value = MathClamp(Library:Round(Value, Data.Decimals), Data.Min, Data.Max)
                Library.Flags[self.Flag] = self.Value
                Items["Accent"]:Tween(TweenInfo.new(0.21, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Size = UDim2New((self.Value - Data.Min) / (Data.Max - Data.Min), 0, 1, 0)
                })
                Items["Value"].Instance.Text = StringFormat("%s%s", tostring(self.Value), Data.Suffix)
                if Data.Callback then Library:SafeCall(Data.Callback, self.Value) end
            end
            function Slider:SetVisibility(Bool) Items["Slider"].Instance.Visible = Bool end

            local InputChanged
            Items["RealSlider"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Slider.Sliding = true
                    local SizeX = (Input.Position.X - Items["RealSlider"].Instance.AbsolutePosition.X) / Items["RealSlider"].Instance.AbsoluteSize.X
                    local Value = ((Data.Max - Data.Min) * SizeX) + Data.Min
                    Slider:Set(Value)
                    if InputChanged then return end
                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Slider.Sliding = false
                            InputChanged:Disconnect() InputChanged = nil
                        end
                    end)
                end
            end)
            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Slider.Sliding then
                        local SizeX = (Input.Position.X - Items["RealSlider"].Instance.AbsolutePosition.X) / Items["RealSlider"].Instance.AbsoluteSize.X
                        local Value = ((Data.Max - Data.Min) * SizeX) + Data.Min
                        Slider:Set(Value)
                    end
                end
            end)
            if Data.Default then Slider:Set(Data.Default) end
            Library.SetFlags[Slider.Flag] = function(Value) Slider:Set(Value) end
            return Slider, Items
        end

        Components.Dropdown = function(self, Data)
            local Dropdown = { Flag = Data.Flag, IsOpen = false, Value = { }, Options = { } }
            local Items = { } do
                Items["Dropdown"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance, Name = "\0", BackgroundTransparency = 1, BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2, Size = UDim2New(1, 0, 0, 47), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Dropdown"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = Data.Name,
                    BackgroundTransparency = 1, Size = UDim2New(0, 0, 0, 15), BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X, TextSize = 16, ZIndex = 2, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})
                Items["RealDropdown"] = Instances:Create("TextButton", {
                    Parent = Items["Dropdown"].Instance, Text = "", AutoButtonColor = false, Name = "\0",
                    AnchorPoint = Vector2New(0, 1), Position = UDim2New(0, 0, 1, 0), BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 25), ZIndex = 2, BorderSizePixel = 0, BackgroundColor3 = FromRGB(40, 38, 49)
                })  Items["RealDropdown"]:AddToTheme({BackgroundColor3 = "Element"})
                Instances:Create("UICorner", { Parent = Items["RealDropdown"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = Items["RealDropdown"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["Value"] = Instances:Create("TextLabel", {
                    Parent = Items["RealDropdown"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = "--",
                    ZIndex = 2, AnchorPoint = Vector2New(0, 0.5), Size = UDim2New(0, 0, 0, 15),
                    BackgroundTransparency = 1, Position = UDim2New(0, 8, 0.5, 0), BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Value"]:AddToTheme({TextColor3 = "Text"})
                Items["Icon"] = Instances:Create("ImageLabel", {
                    Parent = Items["RealDropdown"].Instance, Name = "\0", ImageColor3 = FromRGB(0, 178, 255),
                    BorderColor3 = FromRGB(0, 0, 0), AnchorPoint = Vector2New(1, 0.5),
                    Image = "rbxassetid://128566166363342", BackgroundTransparency = 1, ZIndex = 2,
                    Position = UDim2New(1, -6, 0.5, 0), Size = UDim2New(0, 16, 0, 16),
                    BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Icon"]:AddToTheme({ImageColor3 = "Accent"})
                Items["OptionHolder"] = Instances:Create("TextButton", {
                    Parent = Items["Dropdown"].Instance, Name = "\0", Visible = false, Active = false,
                    BorderColor3 = FromRGB(0, 0, 0), Text = "", AutoButtonColor = false, Size = UDim2New(1, 0, 0, 15),
                    Position = UDim2New(0, 0, 1, 6), Selectable = false, BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = FromRGB(26, 24, 31)
                })  Items["OptionHolder"]:AddToTheme({BackgroundColor3 = "Inline"})
                Instances:Create("UICorner", { Parent = Items["OptionHolder"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["Search"] = Instances:Create("Frame", {
                    Parent = Items["OptionHolder"].Instance, Name = "\0", Position = UDim2New(0, 8, 0, 8),
                    BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(1, -16, 0, 30), BorderSizePixel = 0, BackgroundColor3 = FromRGB(15, 14, 18)
                })  Items["Search"]:AddToTheme({BackgroundColor3 = "Background"})
                Instances:Create("UICorner", { Parent = Items["Search"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = Items["Search"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["SearchIcon"] = Instances:Create("ImageLabel", {
                    Parent = Items["Search"].Instance, Name = "\0", ImageTransparency = 0.5, BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(0, 0.5), Image = "rbxassetid://114830812626361", BackgroundTransparency = 1,
                    Position = UDim2New(0, 6, 0.5, 0), Size = UDim2New(0, 16, 0, 16), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["SearchIcon"]:AddToTheme({ImageColor3 = "Image"})
                Items["Input"] = Instances:Create("TextBox", {
                    Parent = Items["Search"].Instance, Name = "\0", FontFace = Library.Font,
                    AnchorPoint = Vector2New(0, 0.5), PlaceholderColor3 = FromRGB(185, 185, 185),
                    PlaceholderText = "Search", TextSize = 16, Size = UDim2New(1, -40, 0, 15),
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2New(0, 32, 0.5, 1), ClearTextOnFocus = false, BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Input"]:AddToTheme({TextColor3 = "Text"})
                Instances:Create("UIPadding", { Parent = Items["OptionHolder"].Instance, Name = "\0", PaddingBottom = UDimNew(0, 8) })
                Items["Holder"] = Instances:Create("ScrollingFrame", {
                    Parent = Items["OptionHolder"].Instance, Name = "\0", Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, CanvasSize = UDim2New(0, 0, 0, 0),
                    ScrollBarImageColor3 = FromRGB(0, 178, 255), MidImage = "rbxassetid://123813291349824",
                    BorderColor3 = FromRGB(0, 0, 0), ScrollBarThickness = 2, Size = UDim2New(1, -16, 0, 125),
                    BackgroundTransparency = 1, Position = UDim2New(0, 8, 0, 48),
                    BottomImage = "rbxassetid://123813291349824", TopImage = "rbxassetid://123813291349824",
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Holder"]:AddToTheme({ScrollBarImageColor3 = "Accent"})
                Instances:Create("UIListLayout", {
                    Parent = Items["Holder"].Instance, Name = "\0", Padding = UDimNew(0, 4), SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            function Dropdown:Get() return self.Value end
            local Debounce = false
            local RenderStepped

            function Dropdown:SetOpen(Bool)
                if Debounce then return end
                self.IsOpen = Bool
                Debounce = true
                Items["OptionHolder"].Instance.Visible = self.IsOpen
                Items["OptionHolder"].Instance.Parent = self.IsOpen and Library.Holder.Instance or Library.UnusedHolder.Instance
                if self.IsOpen then
                    Items["Icon"]:Tween(nil, {Rotation = 90})
                    RenderStepped = RunService.RenderStepped:Connect(function()
                        Items["OptionHolder"].Instance.Position = UDim2New(
                            0, Items["RealDropdown"].Instance.AbsolutePosition.X,
                            0, Items["RealDropdown"].Instance.AbsolutePosition.Y + Items["RealDropdown"].Instance.AbsoluteSize.Y + 5
                        )
                        Items["OptionHolder"].Instance.Size = UDim2New(0, Items["RealDropdown"].Instance.AbsoluteSize.X, 0, 0)
                    end)
                    for Index, Value in Library.OpenFrames do
                        if Value ~= self and not Data.Debounce then Value:SetOpen(false) end
                    end
                    if not Data.Debounce then Library.OpenFrames[self] = Dropdown end
                else
                    Items["Icon"]:Tween(nil, {Rotation = 0})
                    if not Data.Debounce then
                        if Library.OpenFrames[self] then Library.OpenFrames[self] = nil end
                    end
                    if RenderStepped then RenderStepped:Disconnect() RenderStepped = nil end
                end
                local Descendants = Items["OptionHolder"].Instance:GetDescendants()
                TableInsert(Descendants, Items["OptionHolder"].Instance)
                local NewTween
                for Index, Value in Descendants do
                    local TransparencyProperty = Tween:GetProperty(Value)
                    if not TransparencyProperty then continue end
                    if not StringFind(Value.ClassName, "UI") then
                        if not Data.Debounce then Value.ZIndex = self.IsOpen and 104 or 1
                        else Value.ZIndex = self.IsOpen and 100004 or 1 end
                    end
                    if type(TransparencyProperty) == "table" then
                        for _, Property in TransparencyProperty do NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed) end
                    else NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed) end
                end
                Library:Connect(NewTween.Tween.Completed, function() Debounce = false end)
            end

            function Dropdown:Set(Option)
                if Data.Multi then
                    if type(Option) ~= "table" then return end
                    self.Value = Option
                    Library.Flags[self.Flag] = Option
                    for Index, Value in Option do
                        local OptionData = self.Options[Value]
                        if not OptionData then continue end
                        OptionData.Selected = true
                        OptionData:Toggle("Active")
                    end
                    local TextFormat = #self.Value == 0 and "--" or TableConcat(self.Value, ", ")
                    Items["Value"].Instance.Text = TextFormat
                else
                    if not self.Options[Option] then return end
                    local OptionData = self.Options[Option]
                    self.Value = OptionData.Name
                    Library.Flags[self.Flag] = OptionData.Name
                    for Index, Value in self.Options do
                        if Value ~= OptionData then
                            Value.Selected = false
                            Value:Toggle("Inactive")
                        else
                            Value.Selected = true
                            Value:Toggle("Active")
                        end
                    end
                    Items["Value"].Instance.Text = OptionData.Name
                end
                if Data.Callback then Library:SafeCall(Data.Callback, self.Value) end
            end

            function Dropdown:Add(Option)
                local OptionButton = Instances:Create("TextButton", {
                    Parent = Items["Holder"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = Option,
                    AutoButtonColor = false, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2New(1, 0, 0, 20), BorderSizePixel = 0, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  OptionButton:AddToTheme({TextColor3 = "Text"})
                local OptionData = { Name = Option, Selected = false, Button = OptionButton }
                function OptionData:Toggle(Status)
                    if Status == "Active" then
                        self.Button:ChangeItemTheme({TextColor3 = "Accent"})
                        self.Button:Tween(nil, {TextColor3 = Library.Theme.Accent})
                    else
                        self.Button:ChangeItemTheme({TextColor3 = "Text"})
                        self.Button:Tween(nil, {TextColor3 = Library.Theme.Text})
                    end
                end
                function OptionData:Set()
                    self.Selected = not self.Selected
                    if Data.Multi then
                        local Index = TableFind(Dropdown.Value, self.Name)
                        if Index then TableRemove(Dropdown.Value, Index)
                        else TableInsert(Dropdown.Value, self.Name) end
                        local TextFormat = #Dropdown.Value == 0 and "--" or TableConcat(Dropdown.Value, ", ")
                        Items["Value"].Instance.Text = TextFormat
                        OptionData:Toggle(self.Selected and "Active" or "Inactive")
                        Library.Flags[Dropdown.Flag] = Dropdown.Value
                    else
                        if self.Selected then
                            Dropdown.Value = self.Name
                            Library.Flags[Dropdown.Flag] = self.Name
                            for Index, Value in Dropdown.Options do
                                if Value ~= OptionData then
                                    Value.Selected = false
                                    Value:Toggle("Inactive")
                                else
                                    Value.Selected = true
                                    Value:Toggle("Active")
                                end
                            end
                            Items["Value"].Instance.Text = self.Name
                        else
                            Dropdown.Value = nil
                            Library.Flags[Dropdown.Flag] = nil
                            self.Selected = false
                            self:Toggle("Inactive")
                            Items["Value"].Instance.Text = "--"
                        end
                    end
                    if Data.Callback then Library:SafeCall(Data.Callback, Dropdown.Value) end
                end
                OptionData.Button:Connect("MouseButton1Down", function() OptionData:Set() end)
                Library:LimitHeight(Items["OptionHolder"], Data.MaxSize)
                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if self.Options[Option] then
                    self.Options[Option].Button:Clean()
                    self.Options[Option] = nil
                end
            end
            function Dropdown:SetVisibility(Bool) Items["Dropdown"].Instance.Visible = Bool end
            function Dropdown:Refresh(List)
                for Index, Value in self.Options do self:Remove(Value.Name) end
                for Index, Value in List do self:Add(Value) end
            end

            local SearchStepped
            Items["Input"]:Connect("Focused", function()
                Items["SearchIcon"]:ChangeItemTheme({ImageColor3 = "Accent"})
                Items["SearchIcon"]:Tween(nil, {ImageColor3 = Library.Theme.Accent, ImageTransparency = 0})
                SearchStepped = RunService.RenderStepped:Connect(function()
                    for Index, Value in Dropdown.Options do
                        if Items["Input"].Instance.Text ~= "" then
                            if StringFind(StringLower(Value.Name), StringLower(Items["Input"].Instance.Text)) then
                                Value.Button.Instance.Visible = true
                            else Value.Button.Instance.Visible = false end
                        else Value.Button.Instance.Visible = true end
                    end
                end)
            end)
            Items["Input"]:Connect("FocusLost", function()
                Items["SearchIcon"]:ChangeItemTheme({ImageColor3 = "Image"})
                Items["SearchIcon"]:Tween(nil, {ImageColor3 = Library.Theme.Text, ImageTransparency = 0.5})
                if SearchStepped then SearchStepped:Disconnect() SearchStepped = nil end
            end)
            Items["RealDropdown"]:Connect("MouseButton1Down", function() Dropdown:SetOpen(not Dropdown.IsOpen) end)
            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if not Dropdown.IsOpen then return end
                    if Library:IsMouseOverFrame(Items["OptionHolder"]) then return end
                    Dropdown:SetOpen(false)
                end
            end)
            for Index, Value in Data.Items do Dropdown:Add(Value) end
            if Data.Default then Dropdown:Set(Data.Default) end
            Library.SetFlags[Dropdown.Flag] = function(Value) Dropdown:Set(Value) end
            return Dropdown, Items
        end

        Components.Colorpicker = function(self, Data)
            local Colorpicker = {
                Flag = Data.Flag, IsOpen = false,
                Hue = 0, Saturation = 0, Value = 0,
                Color = FromRGB(255, 255, 255), HexValue = "#ffffff", LastColor = nil, Alpha = 0
            }
            local AnimationSpeed, AnimationSpeedItems, AnimationDropdown, AnimationDropdonItems, CurrentAnimation, UpdateSync
            local Items = { } do
                Items["ColorpickerButton"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    AutoButtonColor = false, Size = UDim2New(0, 22, 0, 18), BorderSizePixel = 0,
                    TextSize = 14, ZIndex = 2, BackgroundColor3 = FromRGB(255, 124, 155)
                })
                Instances:Create("UICorner", { Parent = Items["ColorpickerButton"].Instance, Name = "\0", CornerRadius = UDimNew(0, 6) })
                Instances:Create("UIGradient", {
                    Parent = Items["ColorpickerButton"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["ColorpickerWindow"] = Instances:Create("TextButton", {
                    Parent = Library.UnusedHolder.Instance, Text = "", AutoButtonColor = false, Name = "\0",
                    Position = UDim2New(0, 11, 0, 11), BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(0, 268, 0, 341),
                    BorderSizePixel = 0, BackgroundColor3 = FromRGB(15, 14, 18)
                })  Items["ColorpickerWindow"]:AddToTheme({BackgroundColor3 = "Background"})
                Items["ColorpickerWindow"]:MakeDraggable()
                Instances:Create("UICorner", { Parent = Items["ColorpickerWindow"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["Alpha"] = Instances:Create("TextButton", {
                    Parent = Items["ColorpickerWindow"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    AutoButtonColor = false, AnchorPoint = Vector2New(0, 1), Position = UDim2New(0, 8, 1, -100),
                    Size = UDim2New(1, -16, 0, 22), BorderSizePixel = 0, TextSize = 14, BackgroundColor3 = FromRGB(255, 124, 155)
                })
                Instances:Create("UICorner", { Parent = Items["Alpha"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["Checkers"] = Instances:Create("ImageLabel", {
                    Parent = Items["Alpha"].Instance, Name = "\0", ScaleType = Enum.ScaleType.Tile,
                    BorderColor3 = FromRGB(0, 0, 0), TileSize = UDim2New(0, 6, 0, 6), Image = Library:GetImage("Checkers"),
                    BackgroundTransparency = 1, Size = UDim2New(1, 0, 1, 0), ZIndex = 2, BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UIGradient", {
                    Parent = Items["Checkers"].Instance, Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 1), NumSequenceKeypoint(0.37, 0.5), NumSequenceKeypoint(1, 0)}
                })
                Instances:Create("UICorner", { Parent = Items["Checkers"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["AlphaDragger"] = Instances:Create("Frame", {
                    Parent = Items["Alpha"].Instance, Name = "\0", Position = UDim2New(0, 8, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(0, 2, 1, 0), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UIStroke", {
                    Parent = Items["AlphaDragger"].Instance, Name = "\0",
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter
                })
                Items["Hue"] = Instances:Create("Frame", {
                    Parent = Items["ColorpickerWindow"].Instance, Name = "\0", AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 8, 1, -135), BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(1, -16, 0, 22),
                    BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UICorner", { Parent = Items["Hue"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["HueInline"] = Instances:Create("TextButton", {
                    Parent = Items["Hue"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    AutoButtonColor = false, Size = UDim2New(1, 0, 1, 0), BorderSizePixel = 0,
                    TextSize = 14, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UICorner", { Parent = Items["HueInline"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = Items["HueInline"].Instance, Name = "\0",
                    Color = RGBSequence{
                        RGBSequenceKeypoint(0, FromRGB(255, 0, 0)), RGBSequenceKeypoint(0.17, FromRGB(255, 255, 0)),
                        RGBSequenceKeypoint(0.33, FromRGB(0, 255, 255)), RGBSequenceKeypoint(0.5, FromRGB(0, 255, 255)),
                        RGBSequenceKeypoint(0.67, FromRGB(0, 0, 255)), RGBSequenceKeypoint(0.83, FromRGB(255, 0, 255)),
                        RGBSequenceKeypoint(1, FromRGB(255, 0, 0))
                    }, Rotation = 180
                })
                Items["HueDragger"] = Instances:Create("Frame", {
                    Parent = Items["HueInline"].Instance, Name = "\0", Position = UDim2New(0, 15, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(0, 2, 1, 0), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UIStroke", {
                    Parent = Items["HueDragger"].Instance, Name = "\0",
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter
                })
                Items["Palette"] = Instances:Create("TextButton", {
                    Parent = Items["ColorpickerWindow"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    AutoButtonColor = false, Position = UDim2New(0, 8, 0, 8), Size = UDim2New(1, -16, 1, -175),
                    BorderSizePixel = 0, TextSize = 14, BackgroundColor3 = FromRGB(255, 124, 155)
                })
                Instances:Create("UICorner", { Parent = Items["Palette"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["Saturation"] = Instances:Create("ImageLabel", {
                    Parent = Items["Palette"].Instance, Name = "\0", BorderColor3 = FromRGB(0, 0, 0),
                    Image = Library:GetImage("Saturation"), BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 1, 0), ZIndex = 4, BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UICorner", { Parent = Items["Saturation"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["Value"] = Instances:Create("ImageLabel", {
                    Parent = Items["Palette"].Instance, Name = "\0", BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 2, 1, 0), Image = Library:GetImage("Value"), BackgroundTransparency = 1,
                    Position = UDim2New(0, -1, 0, 0), ZIndex = 4, BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UICorner", { Parent = Items["Value"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Items["PaletteDragger"] = Instances:Create("Frame", {
                    Parent = Items["Palette"].Instance, Name = "\0", Position = UDim2New(0, 4, 0, 4),
                    BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(0, 4, 0, 4), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Instances:Create("UIStroke", { Parent = Items["PaletteDragger"].Instance, Name = "\0" })
                Instances:Create("UICorner", { Parent = Items["PaletteDragger"].Instance, Name = "\0", CornerRadius = UDimNew(1, 0) })
                Items["ColorpickerRightWindow"] = Instances:Create("Frame", {
                    Parent = Library.UnusedHolder.Instance, Name = "\0", Position = UDim2New(0, 1208, 0, 473),
                    BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(0, 65, 0, 70), BorderSizePixel = 0, BackgroundColor3 = FromRGB(15, 14, 18)
                })  Items["ColorpickerRightWindow"]:AddToTheme({BackgroundColor3 = "Background"})
                Instances:Create("UICorner", { Parent = Items["ColorpickerRightWindow"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                for _, BtnData in { {"Copy", 5}, {"Paste", 25}, {"Sync", 45} } do
                    Items[BtnData[1]] = Instances:Create("TextButton", {
                        Parent = Items["ColorpickerRightWindow"].Instance, Name = "\0", FontFace = Library.Font,
                        TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = BtnData[1],
                        AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2New(0, 0, 0, BtnData[2]),
                        Size = UDim2New(1, 0, 0, 20), BorderSizePixel = 0, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                    })  Items[BtnData[1]]:AddToTheme({TextColor3 = "Text"})
                end
            end

            local OldColor, OldAlpha = Colorpicker.Color, Colorpicker.Alpha
            do
                AnimationSpeed, AnimationSpeedItems = Components:Slider({
                    Name = "Speed", Parent = Items["ColorpickerWindow"], Flag = Colorpicker.Flag .. "_AnimationSpeed",
                    Default = 20, Min = 0, Max = 100, Decimals = 0.1, Suffix = "%", Callback = function(Value) end
                })
                AnimationSpeedItems["Slider"].Instance.AnchorPoint = Vector2New(0, 1)
                AnimationSpeedItems["Slider"].Instance.Position = UDim2New(0, 8, 1, -8)
                AnimationSpeedItems["Slider"].Instance.Size = UDim2New(1, -16, 0, 33)
                AnimationDropdown, AnimationDropdonItems = Components:Dropdown({
                    Name = "Animation", Parent = Items["ColorpickerWindow"], Flag = Colorpicker.Flag .. "_Animation",
                    Debounce = true, Multi = false, MaxSize = 70,
                    Items = {"Rainbow", "Fade", "Fade Alpha"},
                    Callback = function(Value)
                        CurrentAnimation = Value
                        if Value == "Rainbow" then
                            OldColor = Colorpicker.Color
                            Library:Thread(function()
                                while task.wait() do
                                    local RainbowHue = MathAbs(MathSin(tick() * (AnimationSpeed.Value / 25)))
                                    local Color = FromHSV(RainbowHue, 1, 1)
                                    Colorpicker:Set(Color, Colorpicker.Alpha)
                                    UpdateSync(true)
                                    if CurrentAnimation ~= "Rainbow" then Colorpicker:Set(OldColor, Colorpicker.Alpha) break end
                                end
                            end)
                        elseif Value == "Fade" then
                            OldColor = Colorpicker.Color
                            Library:Thread(function()
                                while task.wait() do
                                    local Speed = MathAbs(MathSin(tick() * (AnimationSpeed.Value / 25)))
                                    Colorpicker:Set(Colorpicker.LastColor:Lerp(FromRGB(0, 0, 0), Speed), Colorpicker.Alpha)
                                    UpdateSync(true)
                                    if CurrentAnimation ~= "Fade" then Colorpicker:Set(OldColor, Colorpicker.Alpha) break end
                                end
                            end)
                        elseif Value == "Fade Alpha" then
                            OldAlpha = Colorpicker.Alpha
                            Library:Thread(function()
                                while task.wait() do
                                    local AlphaValue = MathAbs(MathSin(tick() * (AnimationSpeed.Value / 25)))
                                    Colorpicker:Set(Colorpicker.Color, AlphaValue)
                                    UpdateSync(true)
                                    if CurrentAnimation ~= "Fade Alpha" then Colorpicker:Set(Colorpicker.Color, OldAlpha) break end
                                end
                            end)
                        end
                    end
                })
                AnimationDropdonItems["Dropdown"].Instance.AnchorPoint = Vector2New(0, 1)
                AnimationDropdonItems["Dropdown"].Instance.Position = UDim2New(0, 8, 1, -47)
                AnimationDropdonItems["Dropdown"].Instance.Size = UDim2New(1, -16, 0, 47)
            end

            local IsOpen2
            local SetOpen2 = function(Bool)
                IsOpen2 = Bool
                if IsOpen2 then
                    Colorpicker:SetOpen(false)
                    Items["ColorpickerRightWindow"].Instance.Visible = true
                    Items["ColorpickerRightWindow"].Instance.Parent = Library.Holder.Instance
                    Items["ColorpickerRightWindow"].Instance.Position = UDim2New(
                        0, Items["ColorpickerButton"].Instance.AbsolutePosition.X,
                        0, Items["ColorpickerButton"].Instance.AbsolutePosition.Y + 25
                    )
                else
                    Items["ColorpickerRightWindow"].Instance.Visible = false
                    Items["ColorpickerRightWindow"].Instance.Parent = Library.UnusedHolder.Instance
                end
            end
            Items["ColorpickerButton"]:Connect("MouseButton2Down", function() SetOpen2(not IsOpen2) end)
            Items["Copy"]:Connect("MouseButton1Down", function() Library.CopiedColor = Colorpicker.Color SetOpen2(false) end)
            Items["Paste"]:Connect("MouseButton1Down", function()
                if not Library.CopiedColor then return end
                Colorpicker:Set(Library.CopiedColor, Colorpicker.Alpha)
                SetOpen2(false)
            end)

            local Stash, IsSyncToggled = { }, false
            Items["Sync"]:Connect("MouseButton1Down", function()
                IsSyncToggled = not IsSyncToggled
                if IsSyncToggled then
                    for Index, Value in Library.Colorpickers do
                        Stash[Value] = Value.Color
                        Value:Set(Colorpicker.Color)
                    end
                else
                    for Index, Value in Library.Colorpickers do
                        if Stash[Value] then Value:Set(Stash[Value]) end
                    end
                end
                Items["Sync"].Instance.Text = IsSyncToggled and "Unsync" or "Sync"
                SetOpen2(false)
            end)

            local Debounce = false
            local SlidingPalette, PaletteChanged = false, nil
            local SlidingHue, HueChanged = false, nil
            local SlidingAlpha, AlphaChanged = false, nil

            UpdateSync = function(Bool)
                if IsSyncToggled and Bool then
                    for Index, Value in Library.Colorpickers do
                        if Value ~= Colorpicker and not StringFind(Value.Flag, "Theme") then
                            Value:Set(Colorpicker.Color, Colorpicker.Alpha)
                        end
                    end
                end
            end

            function Colorpicker:SetOpen(Bool)
                if Debounce then return end
                self.IsOpen = Bool
                Debounce = true
                Items["ColorpickerWindow"].Instance.Parent = Bool and Library.Holder.Instance or Library.UnusedHolder.Instance
                Items["ColorpickerWindow"].Instance.Visible = Bool
                if self.IsOpen then
                    Items["ColorpickerWindow"].Instance.Position = UDim2New(
                        0, Items["ColorpickerButton"].Instance.AbsolutePosition.X,
                        0, Items["ColorpickerButton"].Instance.AbsolutePosition.Y + 25
                    )
                    for Index, Value in Library.OpenFrames do
                        if Value ~= self then Value:SetOpen(false) end
                    end
                    Library.OpenFrames[self] = self
                else
                    if Library.OpenFrames[self] then Library.OpenFrames[self] = nil end
                end
                local Descendants = Items["ColorpickerWindow"].Instance:GetDescendants()
                TableInsert(Descendants, Items["ColorpickerWindow"].Instance)
                local NewTween
                for Index, Value in Descendants do
                    local TransparencyProperty = Tween:GetProperty(Value)
                    if not TransparencyProperty then continue end
                    if not StringFind(Value.ClassName, "UI") then Value.ZIndex = Bool and 100003 or 0 end
                    if type(TransparencyProperty) == "table" then
                        for _, Property in TransparencyProperty do NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed) end
                    else NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed) end
                end
                Library:Connect(NewTween.Tween.Completed, function() Debounce = false end)
            end

            function Colorpicker:Update(IsFromAlpha, UpdateSyncc)
                local Hue, Saturation, Value = self.Hue, self.Saturation, self.Value
                self.Color = FromHSV(Hue, Saturation, Value)
                self.HexValue = Colorpicker.Color:ToHex()
                Library.Flags[self.Flag] = { Color = self.HexValue, Alpha = self.Alpha }
                Items["ColorpickerButton"]:Tween(nil, {BackgroundColor3 = self.Color})
                Items["Palette"]:Tween(nil, {BackgroundColor3 = FromHSV(Hue, 1, 1)})
                UpdateSync(UpdateSyncc)
                if not IsFromAlpha then Items["Alpha"]:Tween(nil, {BackgroundColor3 = self.Color}) end
                if Data.Callback then Library:SafeCall(Data.Callback, self.Color, self.Alpha) end
            end

            function Colorpicker:SlidePalette(Input)
                if not Input or not SlidingPalette then return end
                local ValueX = MathClamp(1 - (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local ValueY = MathClamp(1 - (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)
                self.Saturation = ValueX
                self.Value = ValueY
                local SlideX = MathClamp((Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 0.99)
                local SlideY = MathClamp((Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 0.99)
                Items["PaletteDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, SlideY, 0)})
                self:Update(false, true)
                Colorpicker.LastColor = self.Color
            end

            function Colorpicker:SlideHue(Input)
                if not Input or not SlidingHue then return end
                local ValueX = MathClamp(1 - (Input.Position.X - Items["Hue"].Instance.AbsolutePosition.X) / Items["Hue"].Instance.AbsoluteSize.X, 0, 1)
                self.Hue = ValueX
                local SlideX = MathClamp((Input.Position.X - Items["Hue"].Instance.AbsolutePosition.X) / Items["Hue"].Instance.AbsoluteSize.X, 0, 0.99)
                Items["HueDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, 0, 0)})
                self:Update(false, true)
            end

            function Colorpicker:SlideAlpha(Input)
                if not Input or not SlidingAlpha then return end
                local ValueX = MathClamp(1 - (Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 1)
                self.Alpha = ValueX
                local SlideX = MathClamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 0.99)
                Items["AlphaDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, 0, 0)})
                self:Update(true, true)
            end

            local IsFirstTime = false
            function Colorpicker:Set(Color, Alpha)
                if type(Color) == "table" then Color = FromRGB(Color[1], Color[2], Color[3])
                elseif type(Color) == "string" then Color = FromHex(Color) end
                self.Hue, self.Saturation, self.Value = Color:ToHSV()
                self.Alpha = Alpha or 1
                local PaletteValueX = MathClamp(1 - self.Saturation, 0, 0.99)
                local PaletteValueY = MathClamp(1 - self.Value, 0, 0.99)
                local HuePositionX = MathClamp(self.Hue, 0, 0.99)
                local AlphaPositionX = MathClamp(self.Alpha, 0, 0.99)
                Items["PaletteDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(PaletteValueX, 0, PaletteValueY, 0)})
                Items["HueDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(HuePositionX, 0, 0, 0)})
                Items["AlphaDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(AlphaPositionX, 0, 0, 0)})
                self:Update(false, true)
                if not IsFirstTime then Colorpicker.LastColor = Colorpicker.Color end
            end

            Items["ColorpickerButton"]:Connect("MouseButton1Down", function() Colorpicker:SetOpen(not Colorpicker.IsOpen) end)
            Items["Palette"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingPalette = true
                    Colorpicker:SlidePalette(Input)
                    if PaletteChanged then return end
                    PaletteChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingPalette = false
                            PaletteChanged:Disconnect() PaletteChanged = nil
                        end
                    end)
                end
            end)
            Items["HueInline"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingHue = true
                    Colorpicker:SlideHue(Input)
                    if HueChanged then return end
                    HueChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingHue = false
                            HueChanged:Disconnect() HueChanged = nil
                        end
                    end)
                end
            end)
            Items["Alpha"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingAlpha = true
                    Colorpicker:SlideAlpha(Input)
                    if AlphaChanged then return end
                    AlphaChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingAlpha = false
                            AlphaChanged:Disconnect() AlphaChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if SlidingPalette then Colorpicker:SlidePalette(Input) end
                    if SlidingHue then Colorpicker:SlideHue(Input) end
                    if SlidingAlpha then Colorpicker:SlideAlpha(Input) end
                end
            end)
            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if not Colorpicker.IsOpen then return end
                    if Library:IsMouseOverFrame(Items["ColorpickerWindow"]) or Library:IsMouseOverFrame(AnimationDropdonItems["OptionHolder"]) then return end
                    Colorpicker:SetOpen(false)
                end
            end)

            if Data.Default then Colorpicker:Set(Data.Default, Data.Alpha) end
            Library.Colorpickers[Colorpicker] = Colorpicker
            Library.SetFlags[Colorpicker.Flag] = function(Value, Alpha) Colorpicker:Set(Value, Alpha) end
            IsFirstTime = true
            return Colorpicker, Items
        end

        Components.Keybind = function(self, Data)
            local Keybind = {
                IsOpen = false, Key = "", Value = "", Flag = Data.Flag, Mode = "",
                IsToggled = false, Picking = false
            }
            local Items = { } do
                Items["KeyButton"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), TextTransparency = 0.5, Text = "RightShift",
                    AutoButtonColor = false, Size = UDim2New(0, 0, 0, 18), BackgroundTransparency = 1,
                    BorderSizePixel = 0, BorderColor3 = FromRGB(0, 0, 0), AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 16, ZIndex = 2, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["KeyButton"]:AddToTheme({TextColor3 = "Text"})
                Items["KeybindWindow"] = Instances:Create("Frame", {
                    Parent = Library.UnusedHolder.Instance, Name = "\0", Position = UDim2New(0, 11, 0, 359),
                    BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(0, 65, 0, 70), BorderSizePixel = 0, BackgroundColor3 = FromRGB(15, 14, 18)
                })  Items["KeybindWindow"]:AddToTheme({BackgroundColor3 = "Inline"})
                Instances:Create("UICorner", { Parent = Items["KeybindWindow"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                for _, BtnData in { {"Toggle", 5, FromRGB(0, 178, 255)}, {"Hold", 25, FromRGB(255, 255, 255)}, {"Always", 45, FromRGB(255, 255, 255)} } do
                    Items[BtnData[1]] = Instances:Create("TextButton", {
                        Parent = Items["KeybindWindow"].Instance, Name = "\0", FontFace = Library.Font,
                        TextColor3 = BtnData[3], BorderColor3 = FromRGB(0, 0, 0), Text = BtnData[1],
                        AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2New(0, 0, 0, BtnData[2]),
                        Size = UDim2New(1, 0, 0, 20), BorderSizePixel = 0, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                    })  Items[BtnData[1]]:AddToTheme({TextColor3 = "Text"})
                end
            end

            local Modes = { ["Toggle"] = Items["Toggle"], ["Hold"] = Items["Hold"], ["Always"] = Items["Always"] }
            local Update = function() end

            function Keybind:Get() return self.Toggled, self.Key, self.Mode end
            function Keybind:SetMode(Mode)
                for Index, Value in Modes do
                    if Index == Mode then
                        Value:ChangeItemTheme({TextColor3 = "Accent"})
                        Value:Tween(nil, {TextColor3 = Library.Theme.Accent})
                    else
                        Value:ChangeItemTheme({TextColor3 = "Text"})
                        Value:Tween(nil, {TextColor3 = Library.Theme.Text})
                    end
                end
                Library.Flags[Keybind.Flag] = { Mode = Keybind.Mode, Key = Keybind.Key, Toggled = Keybind.Toggled }
                if Data.Callback then Library:SafeCall(Data.Callback, Keybind.Toggled) end
                Update()
            end
            function Keybind:Set(Key)
                if StringFind(tostring(Key), "Enum") then
                    Keybind.Key = tostring(Key)
                    Key = Key.Name == "Backspace" and "None" or Key.Name
                    local KeyString = Keys[Keybind.Key] or StringGSub(Key, "Enum.", "") or "None"
                    local TextToDisplay = StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"
                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay
                    Library.Flags[Keybind.Flag] = { Mode = Keybind.Mode, Key = Keybind.Key, Toggled = Keybind.Toggled }
                    if Data.Callback then Library:SafeCall(Data.Callback, Keybind.Toggled) end
                    Update()
                elseif type(Key) == "table" then
                    local RealKey = Key.Key == "Backspace" and "None" or Key.Key
                    Keybind.Key = tostring(Key.Key)
                    if Key.Mode then Keybind.Mode = Key.Mode Keybind:SetMode(Key.Mode)
                    else Keybind.Mode = "Toggle" Keybind:SetMode("Toggle") end
                    local KeyString = Keys[Keybind.Key] or StringGSub(tostring(RealKey), "Enum.", "") or RealKey
                    local TextToDisplay = KeyString and StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"
                    TextToDisplay = StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "")
                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay
                    if Data.Callback then Library:SafeCall(Data.Callback, Keybind.Toggled) end
                    Update()
                elseif TableFind({"Toggle", "Hold", "Always"}, Key) then
                    Keybind.Mode = Key
                    Keybind:SetMode(Keybind.Mode)
                    if Data.Callback then Library:SafeCall(Data.Callback, Keybind.Toggled) end
                    Update()
                end
                Keybind.Picking = false
            end
            function Keybind:SetOpen(Bool)
                self.IsOpen = Bool
                if self.IsOpen then
                    Items["KeybindWindow"].Instance.Visible = true
                    Items["KeybindWindow"].Instance.Parent = Library.Holder.Instance
                    Items["KeybindWindow"].Instance.Position = UDim2New(
                        0, Items["KeyButton"].Instance.AbsolutePosition.X,
                        0, Items["KeyButton"].Instance.AbsolutePosition.Y + Items["KeyButton"].Instance.AbsoluteSize.Y + 5
                    )
                else
                    Items["KeybindWindow"].Instance.Visible = false
                    Items["KeybindWindow"].Instance.Parent = Library.UnusedHolder.Instance
                end
            end
            function Keybind:Press(Bool)
                if Keybind.Mode == "Toggle" then Keybind.Toggled = not Keybind.Toggled
                elseif Keybind.Mode == "Hold" then Keybind.Toggled = Bool
                elseif Keybind.Mode == "Always" then Keybind.Toggled = true end
                Library.Flags[Keybind.Flag] = { Mode = Keybind.Mode, Key = Keybind.Key, Toggled = Keybind.Toggled }
                if Data.Callback then Library:SafeCall(Data.Callback, Keybind.Toggled) end
                Update()
            end
            Items["KeyButton"]:Connect("MouseButton1Click", function()
                Keybind.Picking = true
                Items["KeyButton"].Instance.Text = "."
                Library:Thread(function()
                    local Count = 1
                    while true do
                        if not Keybind.Picking then break end
                        if Count == 4 then Count = 1 end
                        Items["KeyButton"].Instance.Text = Count == 1 and "." or Count == 2 and ".." or Count == 3 and "..."
                        Count += 1
                        task.wait(0.5)
                    end
                end)
                local InputBegan
                InputBegan = UserInputService.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.Keyboard then Keybind:Set(Input.KeyCode)
                    else Keybind:Set(Input.UserInputType) end
                    InputBegan:Disconnect() InputBegan = nil
                end)
            end)
            Items["KeyButton"]:Connect("MouseButton2Down", function() Keybind:SetOpen(not Keybind.IsOpen) end)
            Library:Connect(UserInputService.InputBegan, function(Input)
                if Keybind.Value == "None" then return end
                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Toggle" then Keybind:Press()
                    elseif Keybind.Mode == "Hold" then Keybind:Press(true)
                    elseif Keybind.Mode == "Always" then Keybind:Press(true) end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Toggle" then Keybind:Press()
                    elseif Keybind.Mode == "Hold" then Keybind:Press(true)
                    elseif Keybind.Mode == "Always" then Keybind:Press(true) end
                end
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if not Keybind.IsOpen then return end
                    if Library:IsMouseOverFrame(Items["KeybindWindow"]) then return end
                    Keybind:SetOpen(false)
                end
            end)
            Library:Connect(UserInputService.InputEnded, function(Input)
                if Keybind.Value == "None" then return end
                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Hold" then Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then Keybind:Press(true) end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Hold" then Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then Keybind:Press(true) end
                end
            end)
            Items["Toggle"]:Connect("MouseButton1Down", function() Keybind.Mode = "Toggle" Keybind:SetMode("Toggle") end)
            Items["Hold"]:Connect("MouseButton1Down", function() Keybind.Mode = "Hold" Keybind:SetMode("Hold") end)
            Items["Always"]:Connect("MouseButton1Down", function() Keybind.Mode = "Always" Keybind:SetMode("Always") end)
            if Data.Default then Keybind:Set({Key = Data.Default, Mode = Data.Mode or "Toggle"}) end
            Library.SetFlags[Keybind.Flag] = function(Value) Keybind:Set(Value) end
            return Keybind, Items
        end

        Components.Textbox = function(self, Data)
            local Textbox = { Value = "", Flag = Data.Flag }
            local Items = { } do
                Items["Textbox"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance, Name = "\0", BackgroundTransparency = 1, BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2, Size = UDim2New(1, 0, 0, 47), BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Textbox"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), ZIndex = 2, Text = Data.Name,
                    BackgroundTransparency = 1, Size = UDim2New(0, 0, 0, 15), BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X, TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})
                Items["Background"] = Instances:Create("Frame", {
                    Parent = Items["Textbox"].Instance, Name = "\0", AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0), BorderColor3 = FromRGB(0, 0, 0), Size = UDim2New(1, 0, 0, 25),
                    ZIndex = 2, BorderSizePixel = 0, BackgroundColor3 = FromRGB(40, 38, 49)
                })  Items["Background"]:AddToTheme({BackgroundColor3 = "Element"})
                Instances:Create("UICorner", { Parent = Items["Background"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = Items["Background"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["Input"] = Instances:Create("TextBox", {
                    Parent = Items["Background"].Instance, Name = "\0", FontFace = Library.Font,
                    AnchorPoint = Vector2New(0, 0.5), PlaceholderColor3 = FromRGB(185, 185, 185),
                    PlaceholderText = Data.Placeholder, TextSize = 16, Size = UDim2New(1, -16, 0, 15),
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = "",
                    BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 2, Position = UDim2New(0, 8, 0.5, 0), ClearTextOnFocus = false, BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Input"]:AddToTheme({TextColor3 = "Text"})
            end
            function Textbox:Get() return self.Value end
            function Textbox:SetVisibility(Bool) Items["Textbox"].Instance.Visible = Bool end
            function Textbox:Set(Value)
                if Data.Numeric then
                    if (not tonumber(Value)) and StringLen(tostring(Value)) > 0 then Value = self.Value end
                end
                self.Value = Value
                Items["Input"].Instance.Text = Value
                Library.Flags[self.Flag] = Value
                if Data.Callback then Library:SafeCall(Data.Callback, Value) end
            end
            if Data.Finished then
                Items["Input"]:Connect("FocusLost", function(PressedEnterQuestionMark)
                    if PressedEnterQuestionMark then Textbox:Set(Items["Input"].Instance.Text) end
                end)
            else
                Items["Input"].Instance:GetPropertyChangedSignal("Text"):Connect(function()
                    Textbox:Set(Items["Input"].Instance.Text)
                end)
            end
            if Data.Default then Textbox:Set(Data.Default) end
            Library.SetFlags[Textbox.Flag] = function(Value) Textbox:Set(Value) end
            return Textbox, Items
        end

        Components.Searchbox = function(self, Data)
            local Dropdown = { Flag = Data.Flag, Value = { }, Options = { } }
            local Items = { } do
                Items["Searchbox"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance, Name = "\0", BackgroundTransparency = 1, Size = UDim2New(1, 0, 0, 15),
                    BorderColor3 = FromRGB(0, 0, 0), BorderSizePixel = 0, ZIndex = 2,
                    AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Items["Searchbar"] = Instances:Create("Frame", {
                    Parent = Items["Searchbox"].Instance, Name = "\0", BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 30), BorderSizePixel = 0, ZIndex = 2, BackgroundColor3 = FromRGB(15, 14, 18)
                })  Items["Searchbar"]:AddToTheme({BackgroundColor3 = "Background"})
                Instances:Create("UICorner", { Parent = Items["Searchbar"].Instance, Name = "\0", CornerRadius = UDimNew(0, 5) })
                Instances:Create("UIGradient", {
                    Parent = Items["Searchbar"].Instance, Name = "\0", Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(211, 211, 211))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme["Gradient"])}
                end})
                Items["SearchIcon"] = Instances:Create("ImageLabel", {
                    Parent = Items["Searchbar"].Instance, Name = "\0", ImageTransparency = 0.5, BorderColor3 = FromRGB(0, 0, 0),
                    ZIndex = 2, AnchorPoint = Vector2New(0, 0.5), Image = "rbxassetid://114830812626361",
                    BackgroundTransparency = 1, Position = UDim2New(0, 6, 0.5, 0), Size = UDim2New(0, 16, 0, 16),
                    BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["SearchIcon"]:AddToTheme({ImageColor3 = "Image"})
                Items["Input"] = Instances:Create("TextBox", {
                    Parent = Items["Searchbar"].Instance, Name = "\0", FontFace = Library.Font,
                    AnchorPoint = Vector2New(0, 0.5), PlaceholderColor3 = FromRGB(185, 185, 185), PlaceholderText = "Search",
                    TextSize = 16, Size = UDim2New(1, -40, 0, 15), TextColor3 = FromRGB(255, 255, 255),
                    BorderColor3 = FromRGB(0, 0, 0), Text = "", BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2, Position = UDim2New(0, 32, 0.5, 1),
                    ClearTextOnFocus = false, BorderSizePixel = 0, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Input"]:AddToTheme({TextColor3 = "Text"})
            end
            function Dropdown:Add(Option, Callback)
                local Button = Instances:Create("TextButton", {
                    Parent = Items["Searchbox"].Instance, Name = "\0", FontFace = Library.Font,
                    TextColor3 = FromRGB(255, 255, 255), BorderColor3 = FromRGB(0, 0, 0), Text = Option,
                    AutoButtonColor = false, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2New(1, 0, 0, 24), Position = UDim2New(0, 8, 0, 36), BorderSizePixel = 0,
                    TextSize = 16, BackgroundColor3 = FromRGB(255, 255, 255)
                })  Button:AddToTheme({TextColor3 = "Text"})
                Button:Connect("MouseButton1Down", function()
                    if Callback then Library:SafeCall(Callback, Option) end
                end)
                Dropdown.Options[Option] = { Button = Button, Name = Option }
            end
            function Dropdown:SetVisibility(Bool) Items["Searchbox"].Instance.Visible = Bool end
            Items["Input"].Instance:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = StringLower(Items["Input"].Instance.Text)
                for Name, OptionData in Dropdown.Options do
                    OptionData.Button.Instance.Visible = (Text == "") or (StringFind(StringLower(Name), Text) ~= nil)
                end
            end)
            return Dropdown, Items
        end
    end

    -- NOTIFICATION
    Components.Notification = function(self, Data)
        local Notification, Items = { }, { }
        Items["Notif"] = Instances:Create("Frame", {
            Parent = Library.NotifHolder.Instance, Name = "\0", BackgroundTransparency = 1,
            Size = UDim2New(0, 300, 0, 50), BorderColor3 = FromRGB(0, 0, 0), BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = FromRGB(15, 14, 18)
        })
        local Bg = Instances:Create("Frame", {
            Parent = Items["Notif"].Instance, Name = "\0", Size = UDim2New(1, 0, 1, 0),
            BackgroundColor3 = FromRGB(15, 14, 18), BorderSizePixel = 0
        })  Bg:AddToTheme({BackgroundColor3 = "Background"})
        Instances:Create("UICorner", { Parent = Bg.Instance, Name = "\0", CornerRadius = UDimNew(0, 6) })
        Instances:Create("UIPadding", {
            Parent = Bg.Instance, Name = "\0",
            PaddingTop = UDimNew(0, 8), PaddingBottom = UDimNew(0, 8),
            PaddingLeft = UDimNew(0, 10), PaddingRight = UDimNew(0, 10)
        })
        Instances:Create("UIListLayout", {
            Parent = Bg.Instance, Name = "\0", SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDimNew(0, 4)
        })
        local Title = Instances:Create("TextLabel", {
            Parent = Bg.Instance, Name = "\0", FontFace = Library.Font, TextColor3 = FromRGB(255, 255, 255),
            Text = Data.Title or "Notification", BackgroundTransparency = 1, Size = UDim2New(1, 0, 0, 15),
            TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0
        })  Title:AddToTheme({TextColor3 = "Text"})
        local Content = Instances:Create("TextLabel", {
            Parent = Bg.Instance, Name = "\0", FontFace = Library.Font, TextColor3 = FromRGB(255, 255, 255),
            Text = Data.Content or "", BackgroundTransparency = 1, Size = UDim2New(1, 0, 0, 15),
            TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
            AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0
        })  Content:AddToTheme({TextColor3 = "Text"})
        task.delay(Data.Duration or 5, function()
            if Items["Notif"] and Items["Notif"].Instance then Items["Notif"]:Clean() end
        end)
        return Notification, Items
    end

    Library.Notify = function(self, Data)
        return Components.Notification(self, Data)
    end

    -- PAGE
    Library.Page = function(self, Data)
        local Page = { Name = Data.Name, Sections = { }, Buttons = { } }
        setmetatable(Page, Library.Pages)

        Page.Button = Instances:Create("TextButton", {
            Parent = Data.Parent.Instance, Name = "\0", FontFace = Library.Font,
            TextColor3 = FromRGB(255, 255, 255), TextTransparency = 0.6, Text = Data.Name,
            AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2New(1, 0, 0, 28),
            BorderSizePixel = 0, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2, BackgroundColor3 = FromRGB(255, 255, 255)
        })  Page.Button:AddToTheme({TextColor3 = "Text"})

        Page.Container = Instances:Create("ScrollingFrame", {
            Parent = Data.Parent.Container.Instance, Name = "\0", Active = true,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2New(0, 0, 0, 0),
            Size = UDim2New(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 2, ScrollBarImageColor3 = FromRGB(0, 255, 255),
            Visible = false, ZIndex = 2, BackgroundColor3 = FromRGB(255, 255, 255)
        })  Page.Container:AddToTheme({ScrollBarImageColor3 = "Accent"})
        Instances:Create("UIListLayout", {
            Parent = Page.Container.Instance, Name = "\0", Padding = UDimNew(0, 10), SortOrder = Enum.SortOrder.LayoutOrder
        })
        Instances:Create("UIPadding", {
            Parent = Page.Container.Instance, Name = "\0",
            PaddingTop = UDimNew(0, 10), PaddingBottom = UDimNew(0, 10),
            PaddingLeft = UDimNew(0, 10), PaddingRight = UDimNew(0, 10)
        })

        function Page:Show()
            for _, Other in Data.Parent.Pages do
                Other.Container.Instance.Visible = false
                Other.Button:ChangeItemTheme({TextColor3 = "Text"})
                Other.Button:Set("TextTransparency", 0.6)
            end
            Page.Container.Instance.Visible = true
            Page.Button:ChangeItemTheme({TextColor3 = "Accent"})
            Page.Button:Set("TextTransparency", 0)
        end
        Page.Button:Connect("MouseButton1Down", function() Page:Show() end)
        function Page:Section(SectionData) return Library.Section(self, SectionData) end

        TableInsert(Data.Parent.Pages, Page)
        return Page
    end

    -- SECTION
    Library.Section = function(self, Data)
        local Section = { Name = Data.Name, Controls = { } }
        setmetatable(Section, Library.Sections)

        Section.Container = Instances:Create("Frame", {
            Parent = Data.Container.Instance, Name = "\0", BackgroundTransparency = 1,
            Size = UDim2New(1, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.Y,
            BorderSizePixel = 0, ZIndex = 2, BackgroundColor3 = FromRGB(255, 255, 255)
        })
        Instances:Create("UIListLayout", {
            Parent = Section.Container.Instance, Name = "\0", Padding = UDimNew(0, 8), SortOrder = Enum.SortOrder.LayoutOrder
        })
        Section.Title = Instances:Create("TextLabel", {
            Parent = Section.Container.Instance, Name = "\0", FontFace = Library.Font,
            TextColor3 = FromRGB(255, 255, 255), Text = Data.Name, BackgroundTransparency = 1,
            Size = UDim2New(1, 0, 0, 20), TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0, ZIndex = 2
        })  Section.Title:AddToTheme({TextColor3 = "Text"})
        Section.Inner = Instances:Create("Frame", {
            Parent = Section.Container.Instance, Name = "\0", BackgroundTransparency = 1,
            Size = UDim2New(1, 0, 0, 10), AutomaticSize = Enum.AutomaticSize.Y,
            BorderSizePixel = 0, ZIndex = 2, BackgroundColor3 = FromRGB(255, 255, 255)
        })
        Instances:Create("UIListLayout", {
            Parent = Section.Inner.Instance, Name = "\0", Padding = UDimNew(0, 10), SortOrder = Enum.SortOrder.LayoutOrder
        })

        function Section:Toggle(d) d.Parent = Section.Inner d.Flag = d.Flag or Library:NextFlag() return Components:Toggle(d) end
        function Section:Button(d) d.Parent = Section.Inner local B, BI = Components:Button(d) return B:Add(d.Name, d.Callback) end
        function Section:Slider(d) d.Parent = Section.Inner d.Flag = d.Flag or Library:NextFlag() return Components:Slider(d) end
        function Section:Dropdown(d) d.Parent = Section.Inner d.Flag = d.Flag or Library:NextFlag() return Components:Dropdown(d) end
        function Section:Colorpicker(d) d.Parent = Section.Inner d.Flag = d.Flag or Library:NextFlag() return Components:Colorpicker(d) end
        function Section:Keybind(d) d.Parent = Section.Inner d.Flag = d.Flag or Library:NextFlag() return Components:Keybind(d) end
        function Section:Textbox(d) d.Parent = Section.Inner d.Flag = d.Flag or Library:NextFlag() return Components:Textbox(d) end
        function Section:Searchbox(d) d.Parent = Section.Inner d.Flag = d.Flag or Library:NextFlag() return Components:Searchbox(d) end

        return Section
    end

    -- WINDOW
    Library.Window = function(self, Data)
        local Window = {
            Name = Data.Name or Data.Title or "Window",
            Pages = { },
            Size = Data.Size or UDim2New(0, 560, 0, 360),
        }
        Window.Main = Instances:Create("Frame", {
            Parent = Library.Holder.Instance, Name = "\0", Size = Window.Size,
            Position = UDim2New(0.5, -280, 0.5, -180), AnchorPoint = Vector2New(0.5, 0.5),
            BackgroundColor3 = FromRGB(15, 14, 18), BorderSizePixel = 0
        })  Window.Main:AddToTheme({BackgroundColor3 = "Background"})
        Instances:Create("UICorner", { Parent = Window.Main.Instance, Name = "\0", CornerRadius = UDimNew(0, 8) })
        Window.Main:MakeDraggable()

        Window.TopBar = Instances:Create("Frame", {
            Parent = Window.Main.Instance, Name = "\0", Size = UDim2New(1, 0, 0, 36),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2
        })
        Window.Title = Instances:Create("TextLabel", {
            Parent = Window.TopBar.Instance, Name = "\0", FontFace = Library.Font,
            TextColor3 = FromRGB(255, 255, 255), Text = Window.Name, BackgroundTransparency = 1,
            Size = UDim2New(0, 0, 1, 0), Position = UDim2New(0, 14, 0, 0),
            AutomaticSize = Enum.AutomaticSize.X, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0, ZIndex = 2
        })  Window.Title:AddToTheme({TextColor3 = "Text"})

        Window.Sidebar = Instances:Create("Frame", {
            Parent = Window.Main.Instance, Name = "\0", Size = UDim2New(0, 140, 1, -46),
            Position = UDim2New(0, 10, 0, 40), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2
        })
        Instances:Create("UIListLayout", {
            Parent = Window.Sidebar.Instance, Name = "\0", Padding = UDimNew(0, 4), SortOrder = Enum.SortOrder.LayoutOrder
        })
        Window.Container = Instances:Create("Frame", {
            Parent = Window.Main.Instance, Name = "\0", Size = UDim2New(1, -170, 1, -56),
            Position = UDim2New(0, 160, 0, 46), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2
        })

        function Window:Page(PageData)
            PageData.Parent = Window
            return Library.Page(self, PageData)
        end
        function Window:Section(SectionData)
            if not Window.Pages[1] then return end
            return Library.Section(Window.Pages[1], SectionData)
        end
        function Window:Notify(NotifData) return Library:Notify(NotifData) end
        function Window:Close() Window.Main:Clean() end

        if #Window.Pages > 0 then Window.Pages[1]:Show() end
        return Window
    end

    -- README aliases
    Library.CreateWindow = Library.Window

    getgenv().Library = Library
end

return Library

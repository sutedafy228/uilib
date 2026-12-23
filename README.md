## LOAD

```lua
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/sutedafy228/uilib/main/main.lua"))()
```

---

## CREATE WINDOW

```lua
local Window = UI:CreateWindow({
    Title = "My Super Hub",
    Icon = "door-open", -- lucide icon. optional
    Author = "by .ftgs and .ftgs", -- optional
})
```

---

## CREATE PAGE

```lua
local Page = Window:CreatePage({
    Title = "Main",
    Icon = "home", -- optional
})
```

---

## CREATE SECTION

```lua
local Section = Page:CreateSection({
    Title = "General",
})
```

---

## CREATE TOGGLE

```lua
Section:CreateToggle({
    Title = "Auto Farm",
    Flag = "AutoFarm",
    Default = false,
    Callback = function(Value)
        print("AutoFarm:", Value)
    end,
})
```

---

## CREATE BUTTON

```lua
Section:CreateButton({
    Title = "Click Me",
    Callback = function()
        print("Clicked!")
    end,
})
```

---

## CREATE SLIDER

```lua
Section:CreateSlider({
    Title = "WalkSpeed",
    Flag = "WalkSpeed",
    Min = 16,
    Max = 200,
    Default = 16,
    Decimals = 1,
    Suffix = "ws",
    Callback = function(Value)
        print("Speed:", Value)
    end,
})
```

---

## CREATE DROPDOWN

```lua
Section:CreateDropdown({
    Title = "Aimbot Target",
    Flag = "AimTarget",
    Items = { "Head", "Torso", "Nearest" },
    Default = "Head",
    Multi = false,
    Callback = function(Value)
        print("Selected:", Value)
    end,
})
```

---

## CREATE COLORPICKER

```lua
Section:CreateColorpicker({
    Title = "ESP Color",
    Flag = "ESPColor",
    Default = Color3.fromRGB(255, 0, 128),
    Alpha = 1,
    Callback = function(Color, Alpha)
        print("Color:", Color, "Alpha:", Alpha)
    end,
})
```

---

## CREATE KEYBIND

```lua
Section:CreateKeybind({
    Title = "Toggle Key",
    Flag = "ToggleKey",
    Default = Enum.KeyCode.E,
    Mode = "Toggle", -- "Toggle" | "Hold" | "Always"
    Callback = function(Toggled)
        print("Keybind:", Toggled)
    end,
})
```

---

## CREATE TEXTBOX

```lua
Section:CreateTextbox({
    Title = "Player Name",
    Flag = "PlayerName",
    Placeholder = "Enter username...",
    Default = "",
    Callback = function(Value)
        print("Text:", Value)
    end,
})
```

---

## NOTIFICATION

```lua
Window:Notify({
    Title = "Success",
    Content = "Config saved!",
    Duration = 5,
})
```

---

## FULL EXAMPLE

```lua
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/sutedafy228/uilib/main/main.lua"))()

local Window = UI:CreateWindow({
    Title = "My Super Hub",
    Icon = "door-open",
    Author = "by .ftgs and .ftgs",
})

local Main = Window:CreatePage({ Title = "Main", Icon = "home" })
local General = Main:CreateSection({ Title = "General" })

General:CreateToggle({
    Title = "Auto Farm",
    Flag = "AutoFarm",
    Default = false,
    Callback = function(Value)
        print("AutoFarm:", Value)
    end,
})

General:CreateButton({
    Title = "Click Me",
    Callback = function()
        Window:Notify({
            Title = "Success",
            Content = "Button pressed!",
            Duration = 4,
        })
    end,
})
```

---

## METHODS

### Window
```lua
Window:CreatePage(Data)
Window:Notify(Data)
Window:Close()
```

### Page
```lua
Page:CreateSection(Data)
Page:Show()
```

### Section
```lua
Section:CreateToggle(Data)
Section:CreateButton(Data)
Section:CreateSlider(Data)
Section:CreateDropdown(Data)
Section:CreateColorpicker(Data)
Section:CreateKeybind(Data)
Section:CreateTextbox(Data)
```

### Toggle
```lua
Toggle:Get()
Toggle:Set(bool)
Toggle:SetVisibility(bool)
```

### Slider
```lua
Slider:Get()
Slider:Set(number)
Slider:SetVisibility(bool)
```

### Dropdown
```lua
Dropdown:Get()
Dropdown:Set(option)
Dropdown:Add(option)
Dropdown:Remove(option)
Dropdown:Refresh(list)
Dropdown:SetVisibility(bool)
```

### Colorpicker
```lua
Colorpicker:Get()
Colorpicker:Set(Color3, alpha)
Colorpicker:SetOpen(bool)
```

### Keybind
```lua
Keybind:Get()
Keybind:Set(key)
Keybind:SetMode("Toggle" | "Hold" | "Always")
Keybind:SetOpen(bool)
```

### Textbox
```lua
Textbox:Get()
Textbox:Set(string)
Textbox:SetVisibility(bool)
```

---

## FLAGS

```lua
UI.Flags.AutoFarm            -- read current value
UI.SetFlags.AutoFarm(true)   -- set value (fires callback)
UI.SetFlags.WalkSpeed(50)
UI.SetFlags.ESPColor("#ff0080", 1)
```

---

## THEME

```lua
UI:ChangeTheme("Accent", Color3.fromRGB(255, 0, 128))
UI:ChangeTheme("Background", Color3.fromRGB(10, 10, 12))
UI:ChangeTheme("Element", Color3.fromRGB(35, 35, 45))
UI:ChangeTheme("Text", Color3.fromRGB(240, 240, 240))
```

---

## CONFIGS

```lua
local json = UI:GetConfig()
writefile("midnighthub/Configs/my_config.json", json)

local data = readfile("midnighthub/Configs/my_config.json")
UI:LoadConfig(data)

UI:DeleteConfig("my_config.json")
```

---

## UNLOAD

```lua
UI:Unload()
```

---

## LICENSE

MIT

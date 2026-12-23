## Load

```lua
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/sutedafy228/uilib/main/main.lua"))()
Creating Window
lua
local Window = UI:CreateWindow({
    Title = "My Super Hub",
    Icon = "door-open", -- lucide icon. optional
    Author = "by .ftgs and .ftgs", -- optional
})
Creating Page
lua
local Page = Window:CreatePage({
    Title = "Main",
    Icon = "home", -- optional
})
Creating Section
lua
local Section = Page:CreateSection({
    Title = "General",
})
Controls
Toggle
lua
Section:CreateToggle({
    Title = "Auto Farm",
    Flag = "AutoFarm",
    Default = false,
    Callback = function(Value)
        print("AutoFarm:", Value)
    end,
})
Button
lua
Section:CreateButton({
    Title = "Click Me",
    Callback = function()
        print("Clicked!")
    end,
})
Slider
lua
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
Dropdown
lua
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
Colorpicker
lua
Section:CreateColorpicker({
    Title = "ESP Color",
    Flag = "ESPColor",
    Default = Color3.fromRGB(255, 0, 128),
    Alpha = 1,
    Callback = function(Color, Alpha)
        print("Color:", Color, "Alpha:", Alpha)
    end,
})
Keybind
lua
Section:CreateKeybind({
    Title = "Toggle Key",
    Flag = "ToggleKey",
    Default = Enum.KeyCode.E,
    Mode = "Toggle", -- "Toggle" | "Hold" | "Always"
    Callback = function(Toggled)
        print("Keybind:", Toggled)
    end,
})
Textbox
lua
Section:CreateTextbox({
    Title = "Player Name",
    Flag = "PlayerName",
    Placeholder = "Enter username...",
    Default = "",
    Callback = function(Value)
        print("Text:", Value)
    end,
})
Notification
lua
Window:Notify({
    Title = "Success",
    Content = "Config saved!",
    Duration = 5,
})
Full Example
lua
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
        Window:Notify({ Title = "Success", Content = "Button pressed!", Duration = 4 })
    end,
})

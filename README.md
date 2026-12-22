# Aero UI (v2)

A dark, executor-friendly, Linoria/Obsidian-style UI library for Roblox. Single-file, no dependencies, English-only API.

- **Repo:** https://github.com/meowfemmy/Aero
- **Source:** `Source.lua`
- **Example:** `Example.lua`
- **Demo:** `demo.html` (interactive web preview)

## Features
- **UX/Visual:** global search, collapsible sections, resizable window, snap-to-edges, consistent animations, UI scale, tooltips, status/watermark, tab icons, accent dot.
- **Components:** Label, Paragraph, Divider, Button (primary/secondary/danger/ghost, loading, double-click), Toggle (with side button), Keybind (Toggle/Hold/Always), Slider (manual input, prefix/suffix), Textbox (validation/numeric/max length), Dropdown (searchable, multi-select, Select all/Clear), ColorPicker (HSV + HEX/RGB/alpha + copy), Image, Progress/Status, Badge, Console/Log.
- **Config:** save/load/delete/list, auto-save (debounced), export/import JSON to clipboard, versioned/migrated payloads, safe type/range validation.
- **Themes:** built-in dark themes (`Default Dark`, `Midnight`, `Obsidian`, `Amoled`, `Ocean`) + custom themes, accent picker, live theme editor via `BuildThemeSection`.
- **Fonts:** font selector (Gotham, Code, Sci-Fi, Arial, Highway, etc.) applied across the UI.
- **UX extras:** stacked notifications (info/success/warn/error, top-right/bottom-right, limit), onboarding highlight (toggle key), command-palette style search.
- **Robustness:** safe callbacks (`pcall`), executor-friendly GUI parenting (`gethui` fallback), full cleanup on unload (connections, binds, GUI), flag collision warnings.

## Quick Start
```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/meowfemmy/Aero/main/Source.lua?t=" .. tostring(tick())))()

local Window = Library:CreateWindow({
	Title = "Aero UI",
	Subtitle = "Dark, clean, Linoria-style UI",
	Status = "Stable",
	ConfigFolder = "AeroExample",
	ToggleKey = Enum.KeyCode.RightShift,
	ShowOnboarding = true,
	NotifyPosition = "BottomRight", -- or "TopRight"
	UIScale = 1,
})

local MainTab = Window:AddTab("Main")
local Player = MainTab:AddLeftGroupbox("Player")

Player:AddToggle("GodMode", { Text = "God Mode", Default = false, Callback = function(v) print(v) end })
Player:AddSlider("WalkSpeed", { Text = "WalkSpeed", Min = 16, Max = 200, Default = 16, Suffix = " ws" })
Player:AddButton({ Text = "Run", Func = function() print("clicked") end })

Library:Notify({ Title = "Aero", Description = "Loaded", Time = 3, Type = "success" })
```

## Window
```lua
local Window = Library:CreateWindow({
	Title = "Aero UI",
	Subtitle = "Subtitle",
	Status = "Stable",
	Size = UDim2.fromOffset(760, 480),
	MinSize = Vector2.new(560, 360),
	ConfigFolder = "AeroExample",
	ToggleKey = Enum.KeyCode.RightShift,
	ShowOnboarding = true,
	NotifyPosition = "BottomRight",
	Search = true,
	Resizable = true,
	UIScale = 1,
	Font = "Gotham", -- or Enum.Font.Gotham
})
Window:SetStatus("Online")
Window:SetAccent(Color3.fromRGB(112,140,255))
Window:SetFont("Ubuntu")
Window:SetUIScale(1.05)
Window:SetWatermark("Aero | user")
Window:Toggle()
Window:Minimize(true)
Window:Destroy()
```

## Tabs & Groupboxes
```lua
local Tab = Window:AddTab("Main", "rbxassetid://0") -- optional icon
local Left = Tab:AddLeftGroupbox("Player")
local Right = Tab:AddRightGroupbox("Misc")
Left:SetVisible(true)
Left:SetCollapsed(false)
```

## Components (common options)
Common: `Text/Name`, `Flag/Idx` (config key), `Default/Value`, `Callback/Func`, `Tooltip`, `Disabled`, `Risky`, `Visible`, `Save` (default true).

All components return an option object with:
- `:SetValue(v, fire)`, `:GetValue()`, `:SetVisible(bool)`, `:SetDisabled(bool)`, `:SetText(text)`, `:Set(...)`, `:Destroy()`
- `:OnChanged(fn)` (alias of connect)

### Label / Paragraph / Divider
```lua
local lbl = Group:AddLabel("Hello", { Tooltip = "Tip" })
Group:AddParagraph({ Title = "Title", Desc = "Long description text." })
Group:AddDivider()
lbl:SetText("Updated")
```

### Button
```lua
Group:AddButton({ Text = "Save", Variant = "primary", Func = function() end })
Group:AddButton({ Text = "Delete", Variant = "danger", Risky = true, DoubleClick = true, Func = function() end })
Group:AddButton({ Text = "Ghost", Variant = "ghost", Func = function() end })
Group:AddButton({ Buttons = { {Text="A", Func=function() end}, {Text="B", Func=function() end} } })
```

### Toggle (with side button)
```lua
local t = Group:AddToggle("MyToggle", {
	Text = "God Mode",
	Default = false,
	Tooltip = "Makes you invincible",
	SideButton = { Text = "?", Callback = function() Library:Notify({Title="Info", Description="Details", Time=2}) end },
	Callback = function(value) print("toggle", value) end,
})
t:SetValue(true)
```

### Slider (manual input, prefix/suffix)
```lua
Group:AddSlider("WalkSpeed", { Text = "WalkSpeed", Min = 16, Max = 300, Default = 16, Rounding = 0, Suffix = " ws", Callback = function(v) end })
Group:AddSlider("Volume", { Text = "Volume", Min = 0, Max = 1, Default = 0.5, Rounding = 2, Prefix = "" })
```

### Textbox
```lua
Group:AddTextbox("Name", { Text = "Username", Default = "", Placeholder = "type...", MaxLength = 32, ClearOnFocus = false })
Group:AddTextbox("Count", { Text = "Count", Numeric = true, Default = "10" })
```

### Dropdown (searchable, multi-select)
```lua
Group:AddDropdown("AimPart", { Text = "Aim Part", Values = {"Head","Torso"}, Default = "Head", Searchable = true })
Group:AddDropdown("Targets", { Text = "Targets", Values = {"A","B","C"}, Multi = true, Default = {"A","C"} })
```

### Keybind (Toggle/Hold/Always)
```lua
Group:AddKeybind("AimKey", { Text = "Aim Key", Default = Enum.KeyCode.E, Mode = "Hold" })
-- In a loop: if Library.Options.AimKey:GetState() then ... end
```

### ColorPicker (alpha + HEX/RGB + copy)
```lua
Group:AddColorPicker("ESPColor", { Text = "ESP Color", Default = Color3.fromRGB(255,80,80), Alpha = 0, Callback = function(c,a) end })
```

### Image / Progress / Badge / Console
```lua
Group:AddImage({ Image = "rbxassetid://123", Height = 80 })
local p = Group:AddProgress({ Text = "Loading", Min = 0, Max = 100, Default = 50 }); p:SetValue(80)
Group:AddBadge({ Text = "Status", Value = "OK" })
local log = Group:AddConsole({ Text = "Console", Height = 100 }); log:Log("Hello"); log:Clear()
```

## Dependencies
```lua
local slider = Group:AddSlider("Speed", { Text = "Speed", Min = 16, Max = 200, Default = 16 })
Group:AddDependency(slider, { SomeToggle = true }) -- visible only when SomeToggle is true
```

## Themes & Fonts
```lua
Library:SetTheme("Midnight") -- Default Dark, Midnight, Obsidian, Amoled, Ocean
Library:SetAccent(Color3.fromRGB(112, 140, 255))
Library:SetFont("Gotham") -- Gotham, GothamBold, Code, Ubuntu, Arial, SciFi, Highway
Library:SetUIScale(1.0)
Library:AddTheme("MyTheme", { Background = Color3.fromRGB(10,10,14), ... })
Window:BuildThemeSection(SettingsTab, { Title = "Theme" }) -- adds theme/accent/font/scale UI
```

## Configs
```lua
Library:SetConfigFolder("AeroExample")
Library:SaveConfig("default")
Library:LoadConfig("default")   -- safe: validates types/ranges
Library:DeleteConfig("default")
local list = Library:GetConfigList()
Library:AutoSaveConfig("default", 5) -- debounced seconds
Library:ExportConfig("default") -- copies JSON to clipboard (if available)
Library:ImportConfig("default", jsonString)
Window:BuildConfigSection(SettingsTab, { Title = "Configuration", DefaultName = "default" })
```

## Notifications
```lua
Library:Notify({ Title = "Aero", Description = "Saved", Time = 3, Type = "success" }) -- info/success/warn/error
Library:Notify({ Title = "Heads up", Description = "Check this", Type = "warn", Position = "TopRight" })
Library:SetNotifyPosition("BottomRight")
Library:ClearNotifications()
```

## Flags / Options
```lua
print(Library.Flags.WalkSpeed)        -- current values
Library.Options.WalkSpeed:SetValue(100)
Library.Options.WalkSpeed:OnChanged(function(v) print(v) end)
```

## Cleanup
```lua
Library:OnUnload(function() print("UI unloaded") end)
Library:Unload() -- disconnects connections, restores input state, destroys GUI
```

## Notes
- English-only UI and API.
- Designed for executor environments (uses `gethui()` when available, falls back safely).
- Configs use the executor filesystem (`writefile/readfile/isfile`). Export uses clipboard when available.

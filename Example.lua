-- Aero UI Library (v2) - Example
-- Executor-friendly: load via loadstring(game:HttpGet(url))()
-- All UI text is English.

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/meowfemmy/Aero/main/Source.lua?t=" .. tostring(tick())))()

local Window = Library:CreateWindow({
	Title = "Aero UI",
	Subtitle = "Dark, clean, Linoria-style UI",
	Status = "Stable",
	Theme = "Mono", -- default dark B/W (Aero/Zero-inspired)
	ConfigFolder = "AeroExample",
	ToggleKey = Enum.KeyCode.RightShift,
	ShowOnboarding = true,
	UIScale = 1,
})

local MainTab = Window:AddTab("Main")
local VisualsTab = Window:AddTab("Visuals")
local SettingsTab = Window:AddTab("Settings")

local PlayerGroup = MainTab:AddLeftGroupbox("Player")
local AimbotGroup = MainTab:AddLeftGroupbox("Aimbot")
local MiscGroup = MainTab:AddRightGroupbox("Misc")

local ESPGroup = VisualsTab:AddLeftGroupbox("ESP")
local WorldGroup = VisualsTab:AddRightGroupbox("World")

local ThemeGroup = SettingsTab:AddLeftGroupbox("Interface")
local ConfigGroup = SettingsTab:AddRightGroupbox("Configuration")

PlayerGroup:AddParagraph({
	Title = "Welcome to Aero",
	Desc = "A dark, executor-friendly UI library. Use search, keybinds, configs, and themes. Press RightShift to toggle."
})
PlayerGroup:AddLabel("Player utilities")

local _WalkToggle = PlayerGroup:AddToggle("EnableWalkSpeed", {
	Text = "Enable WalkSpeed",
	Default = false,
	Tooltip = "Overrides your Humanoid WalkSpeed while enabled.",
	Callback = function(enabled)
		local char = game.Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = enabled and (Library.Flags.WalkSpeed or 16) or 16 end
	end
})

local WalkSlider = PlayerGroup:AddSlider("WalkSpeed", {
	Text = "WalkSpeed",
	Min = 16, Max = 200, Default = 16, Rounding = 0, Suffix = " ws",
	Callback = function(v)
		if Library.Flags.EnableWalkSpeed then
			local char = game.Players.LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = v end
		end
	end
})
PlayerGroup:AddDependency(WalkSlider, { EnableWalkSpeed = true })

PlayerGroup:AddSlider("JumpPower", {
	Text = "JumpPower",
	Min = 50, Max = 300, Default = 50, Rounding = 0,
	Callback = function(v)
		local char = game.Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.UseJumpPower = true; hum.JumpPower = v end
	end
})

PlayerGroup:AddDivider()
PlayerGroup:AddButton({
	Text = "Reset character",
	Variant = "secondary",
	Func = function()
		local char = game.Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.Health = 0 end
	end
})

AimbotGroup:AddToggle("AimbotEnabled", { Text = "Enable Aimbot", Default = false, Tooltip = "Demo toggle (no aimbot logic included)." })
AimbotGroup:AddToggle("TeamCheck", { Text = "Team Check", Default = true })
AimbotGroup:AddDropdown("AimPart", { Text = "Aim Part", Values = {"Head", "HumanoidRootPart", "UpperTorso"}, Default = "Head", Searchable = true })
AimbotGroup:AddSlider("FOV", { Text = "FOV", Min = 10, Max = 300, Default = 90, Rounding = 0 })
AimbotGroup:AddKeybind("AimKey", { Text = "Aim Key", Default = Enum.KeyCode.E, Mode = "Hold" })
AimbotGroup:AddBadge({ Text = "Aim mode", Value = "HOLD" })

MiscGroup:AddTextbox("Webhook", { Text = "Webhook URL", Default = "", Placeholder = "https://...", ClearOnFocus = false })
MiscGroup:AddKeybind("UIKeybind", { Text = "UI Toggle Key", Default = Enum.KeyCode.RightShift, Mode = "Toggle", Callback = function() Window:Toggle() end })
MiscGroup:AddButton({ Text = "Notify", Func = function()
	Library:Notify({ Title = "Aero", Description = "This is a stacked notification.", Time = 3, Type = "info" })
end })
MiscGroup:AddButton({ Text = "Warn notify", Variant = "secondary", Func = function()
	Library:Notify({ Title = "Warning", Description = "Something needs attention.", Time = 3, Type = "warn" })
end })

ESPGroup:AddToggle("BoxESP", { Text = "Box ESP", Default = false })
ESPGroup:AddToggle("NameESP", { Text = "Name ESP", Default = false })
ESPGroup:AddColorPicker("ESPColor", { Text = "ESP Color", Default = Color3.fromRGB(255, 80, 80), Callback = function(c) print("ESP color", c) end })
ESPGroup:AddProgress({ Text = "ESP Load", Default = 100 })

WorldGroup:AddToggle("Fullbright", { Text = "Fullbright", Default = false, Callback = function(on)
	game.Lighting.Brightness = on and 2 or 1
	game.Lighting.ClockTime = 14
	game.Lighting.GlobalShadows = not on
end })
WorldGroup:AddSlider("Ambient", { Text = "Brightness", Min = 0, Max = 5, Default = 1, Rounding = 1, Callback = function(v) game.Lighting.Brightness = v end })
WorldGroup:AddConsole({ Text = "Console", Height = 90 })

ThemeGroup:AddParagraph({ Title = "Interface", Desc = "Customize the look. Mono (B/W) default, dark themes, Accent2 gradient, font, UI scale, dim & minimize are built in." })
Window:BuildThemeSection(SettingsTab, { Title = "Theme" })

ConfigGroup:AddParagraph({ Title = "Configs", Desc = "Save, load, export/import your settings. Files are stored in your executor workspace." })
Window:BuildConfigSection(SettingsTab, { Title = "Configuration", DefaultName = "default" })
ConfigGroup:AddButton({ Text = "Unload UI", Risky = true, DoubleClick = true, Func = function() Library:Unload() end })

Window:SetWatermark("Aero UI | " .. game:GetService("Players").LocalPlayer.Name)
Library:Notify({ Title = "Aero", Description = "UI loaded. Press RightShift to toggle.", Time = 4, Type = "success" })

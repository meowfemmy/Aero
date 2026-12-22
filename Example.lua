-- Example.lua - Aero UI
-- Ejemplo completo de la librería Aero
-- Repo: https://github.com/meowfemmy/Aero

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/meowfemmy/Aero/main/Source.lua?t=" .. tostring(tick())))()

Library:SetConfigFolder("AeroConfig")

local Window = Library:CreateWindow({
    Title = "Aero",
    SubTitle = "v2.0.0",
    Size = UDim2.fromOffset(700, 500),
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = "Dark", -- Dark / Ocean / Light
})

Library:SetWatermark("Aero | v2 | " .. os.date("%H:%M"))

-- Tabs
local MainTab = Window:AddTab("Main")
local VisualTab = Window:AddTab("Visuals")
local SettingsTab = Window:AddTab("Settings")

-- Groupboxes
local PlayerBox = MainTab:AddLeftGroupbox("Player")
local CombatBox = MainTab:AddRightGroupbox("Combat")

-- Toggle
local WalkToggle = PlayerBox:AddToggle("WalkSpeedEnabled", {
    Text = "Enable WalkSpeed",
    Default = false,
    Tooltip = "Activa el control de velocidad",
    Callback = function(v)
        print("WalkSpeed enabled:", v)
    end
})

-- Slider
local SpeedSlider = PlayerBox:AddSlider("WalkSpeed", {
    Text = "WalkSpeed",
    Default = 16,
    Min = 16,
    Max = 200,
    Rounding = 0,
    Suffix = " studs",
    Callback = function(v)
        local plr = game.Players.LocalPlayer
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = v
        end
    end
})

-- Dependency: mostrar slider solo si el toggle está activo
PlayerBox:AddDependency({ Target = WalkToggle, Row = nil, Rows = { SpeedSlider._row } })

-- TextBox
PlayerBox:AddTextbox("PlayerName", {
    Text = "Target Player",
    Default = "",
    Placeholder = "Username...",
    Callback = function(text, enter)
        print("Input:", text, "Enter:", enter)
    end
})

-- Button
PlayerBox:AddButton("PrintFlags", {
    Text = "Print Flags",
    Func = function()
        for k, v in pairs(Library.Flags) do
            print(k, "=", tostring(v))
        end
    end
})

-- Buttons en una fila (SubButton)
PlayerBox:AddButton("RowBtn", {
    Text = "Hello",
    Func = function() Library:Notify({Title="Hi", Description="Hello!", Time=2}) end,
    SubButton = {
        Text = "World",
        Func = function() Library:Notify({Title="Hi", Description="World!", Time=2}) end
    }
})

-- Button con confirmación (DoubleClick)
PlayerBox:AddButton("Risky", {
    Text = "Risky Action (double click)",
    DoubleClick = true,
    Func = function()
        Library:Notify({Title="Confirmed", Description="Action executed", Time=2})
    end
})

-- Dropdown simple (searchable)
CombatBox:AddDropdown("TargetMode", {
    Text = "Target Mode",
    Values = { "Nearest", "Lowest HP", "Highest Threat", "FOV", "Random" },
    Default = "Nearest",
    Searchable = true,
    Callback = function(value)
        print("Target mode:", value)
    end
})

-- Dropdown multi
CombatBox:AddDropdown("HitParts", {
    Text = "Hit Parts",
    Values = { "Head", "Torso", "Arms", "Legs" },
    Default = { "Head", "Torso" },
    Multi = true,
    Searchable = true,
    Callback = function(values)
        print("Selected parts:")
        for name, on in pairs(values) do
            if on then print(" -", name) end
        end
    end
})

-- Keybind con modos (Toggle/Hold/Always)
local _AimKey = CombatBox:AddKeybind("AimKey", {
    Text = "Aim Key",
    Default = Enum.KeyCode.E,
    Mode = "Toggle", -- Toggle / Hold / Always
    Callback = function(active)
        print("Aim active:", active)
    end
})

-- ColorPicker con alpha (transparencia)
CombatBox:AddColorPicker("FOVColor", {
    Text = "FOV Color",
    Default = Color3.fromRGB(255, 80, 80),
    HasAlpha = true,
    DefaultTransparency = 0.3,
    Callback = function(color)
        print("Color:", color, "Alpha:", Library.Options.FOVColor.Transparency)
    end
})

-- Tabbox (pestañas dentro de un groupbox)
local MiscBox = MainTab:AddRightGroupbox("Misc (Tabbox)")
local MiscTabbox = MiscBox:AddTabbox()
local TabA = MiscTabbox:AddTab("General")
local TabB = MiscTabbox:AddTab("Extra")

TabA:AddToggle("AutoFarm", { Text = "Auto Farm", Default = false, Callback = function(v) print("AutoFarm", v) end })
TabA:AddSlider("FarmSpeed", { Text = "Farm Speed", Min = 1, Max = 10, Default = 5, Rounding = 0 })

TabB:AddLabel("Opciones extra aquí", false)
TabB:AddTextbox("Note", { Text = "Note", Placeholder = "Escribe algo..." })

-- Label y Divider
CombatBox:AddDivider()
CombatBox:AddLabel("Tip: usa RightShift para ocultar la UI.", true)

-- Visuals tab
local ESPBox = VisualTab:AddLeftGroupbox("ESP")
local espToggle = ESPBox:AddToggle("ESPEnabled", { Text = "Enable ESP", Default = true })
local espColor = ESPBox:AddColorPicker("ESPColor", { Text = "ESP Color", Default = Color3.fromRGB(0, 255, 140) })
ESPBox:AddSlider("ESPSizes", { Text = "ESP Size", Min = 10, Max = 30, Default = 14, Rounding = 0 })
ESPBox:AddDropdown("ESPType", { Text = "ESP Type", Values = {"Box","Name","Health"}, Multi=true, Default={"Box","Name"} })

-- Dependency example: esconder color si ESP está apagado
ESPBox:AddDependency({ Target = espToggle, Rows = { espColor._row } })

-- Settings tab: Theme + Config manager (auto)
Library:BuildThemeSection(SettingsTab)
Library:BuildConfigSection(SettingsTab)

-- Notificación
Library:Notify({
    Title = "Aero",
    Description = "UI cargada. RightShift para ocultar/mostrar.",
    Time = 4
})

-- Lectura de flags
task.spawn(function()
    while task.wait(1) do
        if Library.Unloaded then break end
        if Library.Flags.AutoFarm then
            -- do farm
        end
        -- keybind state example:
        local _aim = Library.Options.AimKey and Library.Options.AimKey:GetState()
        -- if _aim then ... end
    end
end)

-- Cleanup
Library:OnUnload(function()
    print("UI unloaded, cleanup done.")
end)

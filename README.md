# Aero UI (v2 - estilo Linoria/Obsidian)

**Aero** es una librería UI completa para scripts de Roblox, en **un solo archivo** (`Source.lua`), con API simple y fácil de integrar.

Repo: https://github.com/meowfemmy/Aero

## Archivos

- `Source.lua` — librería principal (cargar con `loadstring`)
- `Example.lua` — ejemplo completo de uso
- `README.md` — esta documentación

## Instalación (uso rápido)

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/meowfemmy/Aero/main/Source.lua"))()

local Window = Library:CreateWindow({
    Title = "Aero",
    SubTitle = "v2",
    Size = UDim2.fromOffset(700, 500),
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = "Dark", -- Dark | Ocean | Light
})
```

## Conceptos clave

- **`Library.Flags`**: tabla con los valores actuales (por `Flag`/`Idx`). Ideal para loops.
- **`Library.Options`**: tabla con los objetos de control (tienen `:SetValue()`, `:OnChanged()`, etc.).
- **`opt._row`**: referencia a la fila visual del control (útil para dependencias/mostrar-ocultar).

## API

### Window

```lua
local Window = Library:CreateWindow({
    Title = "Mi Script",
    SubTitle = "opcional",
    Size = UDim2.fromOffset(660, 480),
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = "Dark",
})
```

Controles de ventana:
- **Minimizar** (`-`) y **Cerrar** (`X` / unload)
- `ToggleKey` muestra/oculta la UI
- `Library:Toggle(true/false)` para control por código

### Tabs / Groupboxes

```lua
local Tab = Window:AddTab("Main")
local Left = Tab:AddLeftGroupbox("Player")
local Right = Tab:AddRightGroupbox("Combat")
```

### Tabboxes (pestañas dentro de un groupbox)

```lua
local Box = Tab:AddLeftGroupbox("Misc")
local Tabbox = Box:AddTabbox()
local A = Tabbox:AddTab("General")
local B = Tabbox:AddTab("Extra")

A:AddToggle("AutoFarm", { Text = "Auto Farm", Default = false })
B:AddLabel("Texto extra")
```

### Componentes

#### Toggle
```lua
local tog = Left:AddToggle("GodMode", {
    Text = "God Mode",
    Default = false,
    Tooltip = "Descripción al pasar el mouse",
    Callback = function(value) print(value) end
})

tog:OnChanged(function(v) end)
tog:SetValue(true)
```

#### Button
```lua
Left:AddButton("Run", { Text = "Run", Func = function() end })

-- Dos botones en la misma fila
Left:AddButton("Row", {
    Text = "A", Func = function() end,
    SubButton = { Text = "B", Func = function() end }
})

-- Confirmación por doble click
Left:AddButton("Danger", { Text = "Delete", DoubleClick = true, Func = function() end })
```

#### Slider
```lua
Left:AddSlider("Speed", {
    Text = "WalkSpeed",
    Min = 16, Max = 200,
    Default = 16,
    Rounding = 0,       -- decimales
    Suffix = " studs",
    Callback = function(v) end
})
```

#### Dropdown (single / multi / searchable)
```lua
Left:AddDropdown("Mode", {
    Text = "Mode",
    Values = {"A","B","C"},
    Default = "A",
    Searchable = true,  -- filtro de búsqueda
    Callback = function(v) end
})

Left:AddDropdown("Parts", {
    Text = "Parts",
    Values = {"Head","Torso","Legs"},
    Default = {"Head"},
    Multi = true,
    Searchable = true,
    Callback = function(map) end -- map[valor] = true/false
})

-- API útil
local dd = Library.Options.Mode
dd:SetValue("B")
dd:SetValues({"X","Y","Z"})
dd:Clear() -- (multi)
```

#### Keybind (Toggle / Hold / Always)
```lua
local kb = Left:AddKeybind("AimKey", {
    Text = "Aim Key",
    Default = Enum.KeyCode.E,
    Mode = "Toggle", -- "Toggle" | "Hold" | "Always"
    Callback = function(active) print(active) end
})

-- Consultar estado (útil en loops)
if Library.Options.AimKey:GetState() then ... end
```

#### ColorPicker (con Alpha opcional)
```lua
local cp = Left:AddColorPicker("FOVColor", {
    Text = "FOV Color",
    Default = Color3.fromRGB(255, 80, 80),
    HasAlpha = true,
    DefaultTransparency = 0.25,
    Callback = function(color) end
})

cp:SetValue(Color3.fromRGB(0,255,0))
cp:SetTransparency(0.5)
print(cp.Value, cp.Transparency)
```

#### TextBox
```lua
Left:AddTextbox("Name", {
    Text = "Target",
    Default = "",
    Placeholder = "Username...",
    ClearOnFocus = false,
    Callback = function(text, enterPressed) end
})
```

#### Label / Divider
```lua
Left:AddLabel("Texto informativo", false) -- wrap = true para multilínea
Left:AddDivider()
```

### Dependencias (mostrar/ocultar controles)

```lua
local toggle = Left:AddToggle("ESP", { Text = "ESP", Default = false })
local color  = Left:AddColorPicker("ESPColor", { Text = "ESP Color", Default = Color3.new(1,0,0) })

-- Oculta el color picker cuando ESP está apagado
Left:AddDependency({ Target = toggle, Rows = { color._row } })

-- Condición personalizada
Left:AddDependency({ Target = toggle, Value = function(v) return v == true end, Rows = { color._row } })
```

### Notificaciones

```lua
Library:Notify({
    Title = "Loaded",
    Description = "Script listo",
    Time = 3
})
```

### Configs (save/load)

```lua
Library:SetConfigFolder("AeroConfig")
Library:SaveConfig("default")
Library:LoadConfig("default")
Library:DeleteConfig("default")
local names = Library:GetConfigList()
```

#### Config Manager automático (UI)
```lua
local SettingsTab = Window:AddTab("Settings")
Library:BuildConfigSection(SettingsTab) -- crea nombre/lista/save/load/delete/refresh
Library:BuildThemeSection(SettingsTab)  -- selector de tema + sliders RGB de acento
```

> Nota: configs requieren entorno con filesystem (`writefile/readfile/isfile/listfiles/delfile`). En Studio no existe.

### Tema

```lua
Library:SetTheme("Dark")  -- "Dark" | "Ocean" | "Light"
```

También podés ajustar el acento en vivo con `Library:BuildThemeSection(tab)`.

### Watermark / Unload

```lua
Library:SetWatermark("Aero | v2")
Library:OnUnload(function()
    -- limpiar conexiones, loops, etc.
end)

-- Cerrar/destruir UI
Library:Unload() -- o Library:Destroy()
```

## Notas importantes

- La UI se monta en `gethui()` si existe, si no en `CoreGui`, y como fallback en `PlayerGui`.
- `ToggleKey` por defecto es `RightShift`.
- Para loops, usá `Library.Flags`:
  ```lua
  if Library.Flags.AutoFarm then ... end
  ```
- Para leer estados de keybind: `Library.Options.AimKey:GetState()`.
- `Library.Unloaded` se vuelve `true` al destruir la UI (útil para cortar loops).

## Cargar local (executor con filesystem)
```lua
local Library = loadstring(readfile("Source.lua"))()
``` 

## Versión
- `Library.Version` = `2.0.0`
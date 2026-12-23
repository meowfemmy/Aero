--[[
    Aero UI Library v3 — Ejemplo / Loader (repo)
    - Carga Source.lua desde el repo (raw) y construye una UI de demo.
    - Incluye protección contra BOM (U+FEFF) por si el archivo se sube con BOM.
]]

-- =========================
-- CONFIG: URL raw del repo
-- =========================
local RAW_URL = "https://raw.githubusercontent.com/meowfemmy/Aero/main/Source.lua"

local function fetchSource(url)
    local ok, res = pcall(function()
        return game:HttpGet(url, true)
    end)
    if not ok or type(res) ~= "string" or #res == 0 then
        error("[AeroUI] No se pudo descargar Source.lua desde el repo: " .. tostring(res))
    end
    -- Quitar BOM UTF-8 si existe (evita: Expected identifier... U+feff)
    if res:sub(1, 3) == string.char(0xEF, 0xBB, 0xBF) then
        res = res:sub(4)
    end
    return res
end

local function loadLibrary()
    local src = fetchSource(RAW_URL)
    local fn, err = loadstring(src)
    if not fn then
        error("[AeroUI] Source.lua no compiló: " .. tostring(err))
    end
    local ok, lib = pcall(fn)
    if not ok then
        error("[AeroUI] Error ejecutando Source.lua: " .. tostring(lib))
    end
    if type(lib) ~= "table" then
        error("[AeroUI] Source.lua no devolvió la librería (table)")
    end
    return lib
end

local Library = loadLibrary()

-- =========================
-- UI DEMO
-- =========================
local window = Library:CreateWindow({
    Title = "Aero UI",
    Subtitle = "v3 demo",
    Size = UDim2.fromOffset(980, 620),
    Keybind = Enum.KeyCode.RightShift,
    ShowSearch = true,
    SearchPlaceholder = "Buscar opciones...",
    NotifyOnLoad = true,
    Theme = "Mono",
    AutoLoadConfig = false,
    ConfigFolder = "AeroUI",
})

local tabMain = window:AddTab("Main", "home")
local tabVisuals = window:AddTab("Visuals", "eye")
local tabMisc = window:AddTab("Misc", "bolt")
local tabSettings = window:AddTab("Settings", "settings")

-- MAIN
local left = tabMain:AddLeftGroupbox("Player", "General")
left:AddToggle("GodMode", { Text = "God mode", Default = false, Tooltip = "Ejemplo de toggle" })
left:AddSlider("WalkSpeed", { Text = "WalkSpeed", Min = 16, Max = 200, Default = 16, Rounding = 0, Suffix = "" })
left:AddSlider("JumpPower", { Text = "JumpPower", Min = 50, Max = 300, Default = 50, Rounding = 0 })
left:AddDropdown("Mode", { Text = "Mode", Values = {"Legit", "Rage", "Custom"}, Default = "Legit" })
left:AddButton({ Text = "Aplicar", Func = function()
    Library:Notify({ Title = "Aero UI", Description = "Configuración aplicada (demo)", Time = 2 })
end })

local right = tabMain:AddRightGroupbox("Actions", "Quick")
right:AddButton({ Text = "Notify success", Func = function()
    Library:Notify({ Title = "OK", Description = "Todo funcionando.", Time = 2, Type = "success" })
end })
right:AddButton({ Text = "Notify warn", Func = function()
    Library:Notify({ Title = "Aviso", Description = "Ejemplo warning.", Time = 2, Type = "warn" })
end })
right:AddButton({ Text = "Notify error", Func = function()
    Library:Notify({ Title = "Error", Description = "Ejemplo error.", Time = 2, Type = "error" })
end })
right:AddDivider()
right:AddKeybind("ToggleUIKey", { Text = "Toggle UI key", Default = Enum.KeyCode.RightShift, Mode = "Toggle", Callback = function()
    window:Toggle()
end })

-- VISUALS
local vLeft = tabVisuals:AddLeftGroupbox("ESP", "Visual")
vLeft:AddToggle("ESPEnabled", { Text = "Enable ESP", Default = false })
vLeft:AddColorPicker("ESPColor", { Text = "ESP color", Default = Color3.fromRGB(255, 255, 255), Transparency = 0, Callback = function(c)
    -- demo
end })
vLeft:AddSlider("ESPDistance", { Text = "Max distance", Min = 50, Max = 2000, Default = 500, Rounding = 0 })

-- MISC
local mLeft = tabMisc:AddLeftGroupbox("Utilities", "Tools")
mLeft:AddTextbox("Note", { Text = "Note", Placeholder = "Escribe algo...", Default = "" })
mLeft:AddButton({ Text = "Copy note (demo)", Func = function()
    local note = (Library.Flags.Note) or ""
    Library:Notify({ Title = "Nota", Description = tostring(note) ~= "" and tostring(note) or "(vacía)", Time = 3 })
end })

-- SETTINGS (usa las secciones integradas de la lib)
tabSettings:BuildConfigSection()
tabSettings:BuildThemeSection()
tabSettings:BuildMenuSection()

Library:Notify({ Title = "Aero UI", Description = "Cargado desde repo. Tema: Mono (B/W)", Time = 3, Type = "success" })

-- Spectra UI Library (v2) - single-file, executor-friendly, Linoria/Obsidian-style API
-- Author: Spectra UI | Designed for ease of use + completeness

local Library = {
    Version = "2.0.0",
    Flags = {},
    Options = {},
    Theme = {
        Accent = Color3.fromRGB(138, 100, 255),
        Background = Color3.fromRGB(16, 16, 20),
        Surface = Color3.fromRGB(24, 24, 30),
        Surface2 = Color3.fromRGB(32, 32, 40),
        Outline = Color3.fromRGB(52, 52, 64),
        Text = Color3.fromRGB(235, 235, 240),
        Muted = Color3.fromRGB(150, 150, 160),
        Danger = Color3.fromRGB(255, 90, 90),
        Success = Color3.fromRGB(90, 220, 140),
    },
    Themes = {},
    ConfigFolder = "SpectraUI",
    ConfigExtension = ".json",
    Registry = {}, -- {option}
    _connections = {},
    _unloadCallbacks = {},
    _gui = nil,
    _window = nil,
    _notifHolder = nil,
    _tooltip = nil,
    _openDropdown = nil,
    _openPicker = nil,
    _lastConfigFile = "_last.txt",
    _autoSave = false,
}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local TextService = game:GetService("TextService")
local LP = Players.LocalPlayer

Library.Themes.Dark = {
    Accent = Color3.fromRGB(138, 100, 255), Background = Color3.fromRGB(16, 16, 20), Surface = Color3.fromRGB(24, 24, 30),
    Surface2 = Color3.fromRGB(32, 32, 40), Outline = Color3.fromRGB(52, 52, 64), Text = Color3.fromRGB(235, 235, 240),
    Muted = Color3.fromRGB(150, 150, 160), Danger = Color3.fromRGB(255, 90, 90), Success = Color3.fromRGB(90, 220, 140),
}
Library.Themes.Ocean = {
    Accent = Color3.fromRGB(80, 170, 255), Background = Color3.fromRGB(14, 18, 24), Surface = Color3.fromRGB(20, 28, 36),
    Surface2 = Color3.fromRGB(28, 38, 50), Outline = Color3.fromRGB(50, 70, 90), Text = Color3.fromRGB(230, 240, 250),
    Muted = Color3.fromRGB(140, 160, 180), Danger = Color3.fromRGB(255, 100, 100), Success = Color3.fromRGB(90, 220, 160),
}
Library.Themes.Amethyst = Library.Themes.Dark

-- utils
local function copy(t) local n={} for k,v in pairs(t) do n[k]=v end return n end
local function round(n, d) local m=10^(d or 0) return math.floor(n*m+0.5)/m end
local function clamp(n,a,b) return math.max(a, math.min(b,n)) end
local function safe(cb, ...) if type(cb)=="function" then local ok,err=pcall(cb,...) if not ok then warn("[SpectraUI] callback: ", err) end end end
local function connect(sig, fn) local c=sig:Connect(fn) table.insert(Library._connections,c) return c end

local function new(class, props, children)
    local inst = Instance.new(class)
    for k,v in pairs(props or {}) do
        if k ~= "Parent" then inst[k] = v end
    end
    for _,ch in ipairs(children or {}) do ch.Parent = inst end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end
local function corner(p,r) return new("UICorner",{CornerRadius=UDim.new(0,r or 6), Parent=p}) end
local function stroke(p,c,t) return new("UIStroke",{Color=c or Library.Theme.Outline,Thickness=t or 1, Parent=p}) end
local function pad(p,t,r,b,l) return new("UIPadding",{PaddingTop=UDim.new(0,t or 0),PaddingRight=UDim.new(0,r or 0),PaddingBottom=UDim.new(0,b or 0),PaddingLeft=UDim.new(0,l or 0),Parent=p}) end
local function vlist(p, spacing) return new("UIListLayout",{Parent=p,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,spacing or 6)}) end
local function tween(obj, props, t) local tw=TweenService:Create(obj,TweenInfo.new(t or 0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props) tw:Play() return tw end

local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function getParentGui()
    if gethui then local ok,res=pcall(gethui) if ok and res then return res end end
    local ok = pcall(function() return CoreGui.Name end)
    if ok then return CoreGui end
    return LP:WaitForChild("PlayerGui")
end

local function hasFS() return type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function" end
local function ensureFolder(path)
    if type(isfolder)=="function" and type(makefolder)=="function" and not isfolder(path) then pcall(makefolder, path) end
end
local function cfgPath(name)
    name = tostring(name):gsub("[^%w%-%_ ]","_")
    return Library.ConfigFolder .. "/" .. name .. Library.ConfigExtension
end
local function lastCfgPath() return Library.ConfigFolder .. "/" .. Library._lastConfigFile end

local function serializeValue(v)
    local t = typeof(v)
    if t == "Color3" then return {__type="Color3",R=v.R,G=v.G,B=v.B} end
    if t == "EnumItem" then return {__type="EnumItem",EnumType=tostring(v.EnumType),Name=v.Name} end
    return v
end
local function deserializeValue(v)
    if type(v)=="table" and v.__type=="Color3" then return Color3.new(v.R,v.G,v.B) end
    if type(v)=="table" and v.__type=="EnumItem" then
        local ok,enumObj = pcall(function() return Enum[v.EnumType][v.Name] end)
        if ok then return enumObj end
    end
    return v
end

function Library:_applyTheme(nameOrTable)
    if type(nameOrTable) == "string" then
        self.ThemeName = nameOrTable
    end
    return self:SetTheme(nameOrTable)
end

function Library:SetTheme(nameOrTable)
    if type(nameOrTable) == "string" then self.ThemeName = nameOrTable end
    local t = type(nameOrTable)=="string" and self.Themes[nameOrTable] or nameOrTable
    if type(t) ~= "table" then return end
    for k,v in pairs(t) do self.Theme[k]=v end
    -- live update basics
    if self._gui and self._gui:FindFirstChild("Main") then
        local main = self._gui.Main
        main.BackgroundColor3 = self.Theme.Background
        local strokeObj = main:FindFirstChildOfClass("UIStroke")
        if strokeObj then strokeObj.Color = self.Theme.Outline end
    end
end

function Library:Notify(opts)
    opts = opts or {}
    local title = opts.Title or "Notice"
    local desc = opts.Description or opts.Text or ""
    local timeSec = opts.Time or 3
    if not self._notifHolder then return end
    local card = new("Frame",{BackgroundColor3=self.Theme.Surface,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=self._notifHolder})
    corner(card,8); stroke(card,self.Theme.Outline)
    pad(card,10,10,10,10)
    local vl = vlist(card,4)
    local tLabel = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,18),Font=Enum.Font.GothamBold,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Text,Text=title,LayoutOrder=1,Parent=card})
    local dLabel = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Font=Enum.Font.Gotham,TextSize=13,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Muted,Text=desc,LayoutOrder=2,Parent=card})
    card.BackgroundTransparency=1; tLabel.TextTransparency=1; dLabel.TextTransparency=1
    tween(card,{BackgroundTransparency=0},0.2); tween(tLabel,{TextTransparency=0},0.2); tween(dLabel,{TextTransparency=0},0.2)
    task.delay(timeSec,function()
        if not card.Parent then return end
        tween(card,{BackgroundTransparency=1},0.25); tween(tLabel,{TextTransparency=1},0.25); tween(dLabel,{TextTransparency=1},0.25)
        task.delay(0.3,function() if card then card:Destroy() end end)
    end)
end

function Library:SetConfigFolder(name)
    self.ConfigFolder = tostring(name)
    ensureFolder(self.ConfigFolder)
end

function Library:SaveConfig(name)
    name = name or "default"
    local folder = self.ConfigFolder or "Aero"
    ensureFolder(folder)
    local payload = {Flags={}, Meta={SavedAt=os.time(), Game=game.PlaceId, Version=self.Version}}
    for k,v in pairs(self.Flags) do payload.Flags[k]=serializeValue(v) end
    if writefile then
        writefile(folder.."/"..name..".json", HttpService:JSONEncode(payload))
        self:Notify({Title="Config",Description="Saved '"..name.."'",Time=2})
        return true
    end
    return false, "filesystem unavailable"
end

function Library:LoadConfig(name)
    name = name or "default"
    local folder = self.ConfigFolder or "Aero"
    local path = folder.."/"..name..".json"
    if not (isfile and isfile(path)) then return false, "not found" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok or type(data)~="table" then return false, "decode failed" end
    local flags = data.Flags or {}
    for flag, raw in pairs(flags) do
        local val = deserializeValue(raw)
        local opt = self.Options[flag]
        if opt and opt.SetValue then
            opt:SetValue(val, true)
        else
            self.Flags[flag] = val
        end
    end
    self:Notify({Title="Config",Description="Loaded '"..name.."'",Time=2})
    return true
end

function Library:DeleteConfig(name)
    name = name or "default"
    local folder = self.ConfigFolder or "Aero"
    local path = folder.."/"..name..".json"
    if isfile and isfile(path) and delfile then delfile(path); self:Notify({Title="Config",Description="Deleted '"..name.."'",Time=2}); return true end
    return false
end

function Library:GetConfigList()
    local folder=self.ConfigFolder or "Aero"; local out={}
    if listfiles and isfolder and isfolder(folder) then
        for _,f in ipairs(listfiles(folder)) do local n=f:match("([^/\\]+)%.json$"); if n then table.insert(out,n) end end
    end
    table.sort(out)
    return out
end

function Library:BuildConfigSection(tab)
    local group = tab:AddRightGroupbox("Configuration")
    local nameBox = group:AddTextbox("ConfigName", {Text="Config name", Default="default", Placeholder="default"})
    local list = group:AddDropdown("ConfigList", {Text="Configs", Values=self:GetConfigList()})
    group:AddButton("Refresh", {Func=function() list:SetValues(self:GetConfigList()) end})
    group:AddButton("Save", {Func=function() local n=Library.Flags.ConfigName or "default"; self:SaveConfig(n); list:SetValues(self:GetConfigList()) end})
    group:AddButton("Load", {Func=function() local n=Library.Flags.ConfigList or Library.Flags.ConfigName or "default"; self:LoadConfig(n) end})
    group:AddButton("Delete", {Func=function() local n=Library.Flags.ConfigList or Library.Flags.ConfigName or "default"; self:DeleteConfig(n); list:SetValues(self:GetConfigList()) end})
    group:AddLabel("Folder: "..(self.ConfigFolder or "Aero"), true)
    return group
end

function Library:BuildThemeSection(tab)
    local group = tab:AddLeftGroupbox("Theme")
    local themeNames = {}
    for k,_ in pairs(self.Themes) do table.insert(themeNames,k) end
    table.sort(themeNames)
    group:AddDropdown("ThemeSelect", {Text="Theme", Values=themeNames, Default=self.ThemeName, Callback=function(v)
        if type(v)=="string" then self:SetTheme(v); self:Notify({Title="Theme",Description="Theme set to "..v.." (reopen UI for full effect)", Time=3}) end
    end})
    group:AddLabel("Accent color (live for new elements):", true)
    group:AddSlider("AccentR",{Text="Accent R",Min=0,Max=255,Default=math.floor(self.Theme.Accent.R*255),Rounding=0,Callback=function(v) self.Theme.Accent=Color3.fromRGB(v,math.floor(self.Theme.Accent.G*255),math.floor(self.Theme.Accent.B*255)) end})
    group:AddSlider("AccentG",{Text="Accent G",Min=0,Max=255,Default=math.floor(self.Theme.Accent.G*255),Rounding=0,Callback=function(v) self.Theme.Accent=Color3.fromRGB(math.floor(self.Theme.Accent.R*255),v,math.floor(self.Theme.Accent.B*255)) end})
    group:AddSlider("AccentB",{Text="Accent B",Min=0,Max=255,Default=math.floor(self.Theme.Accent.B*255),Rounding=0,Callback=function(v) self.Theme.Accent=Color3.fromRGB(math.floor(self.Theme.Accent.R*255),math.floor(self.Theme.Accent.G*255),v) end})
    return group
end

function Library:SetWatermark(text)
    local w = self._window
    if w and w.SetWatermark then return w:SetWatermark(text) end
    if not self._gui then return end
    if self._watermark then self._watermark:Destroy() end
    local wm = new("TextLabel",{BackgroundColor3=self.Theme.Section,TextColor3=self.Theme.Text,Font=Enum.Font.GothamSemibold,TextSize=13,Text="  "..tostring(text).."  ",AutomaticSize=Enum.AutomaticSize.XY,Size=UDim2.fromOffset(0,26),Position=UDim2.new(0,12,0,12),Parent=self._gui})
    corner(wm,6); stroke(wm,self.Theme.Outline)
    self._watermark = wm
    return wm
end

function Library:OnUnload(cb)
    local w = self._window
    if w and w.OnUnload then return w:OnUnload(cb) end
    self._unloadCallbacks = self._unloadCallbacks or {}; table.insert(self._unloadCallbacks, cb)
end

function Library:Unload()
    local w = self._window
    if w and w.Unload then return w:Unload() end
    for _,cb in ipairs(self._unloadCallbacks or {}) do safe(cb) end
    for _,c in ipairs(self._connections) do pcall(function() c:Disconnect() end) end
    if self._gui then self._gui:Destroy() end
    self.Unloaded = true
end
Library.Destroy = Library.Unload

function Library:Toggle(v)
    local w = self._window
    if w and w.Toggle then return w:Toggle(v) end
    if not self._gui then return end
    if v == nil then self._gui.Enabled = not self._gui.Enabled else self._gui.Enabled = not not v end
end

-- tooltip
local function ensureTooltip(gui)
    if Library._tooltip and Library._tooltip.Parent then return Library._tooltip end
    local tip = new("Frame",{Name="Tooltip",BackgroundColor3=Library.Theme.Surface2,Size=UDim2.fromOffset(220,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=false,ZIndex=100,Parent=gui})
    corner(tip,6); stroke(tip,Library.Theme.Outline)
    pad(tip,8,8,8,8)
    local lbl = new("TextLabel",{Name="Text",BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Library.Theme.Text,ZIndex=101,Parent=tip})
    Library._tooltip = tip
    return tip
end
local function attachTooltip(gui, target, textProvider)
    local tip = ensureTooltip(gui)
    local function show()
        local txt = type(textProvider)=="function" and textProvider() or textProvider
        if not txt or txt == "" then return end
        tip.Text.Text = txt
        tip.Visible = true
        local m = UIS:GetMouseLocation()
        tip.Position = UDim2.fromOffset(m.X + 14, m.Y - 20)
    end
    local function hide() if tip then tip.Visible = false end end
    connect(target.MouseEnter, show)
    connect(target.MouseLeave, hide)
    connect(target.MouseMoved, function()
        if tip.Visible then local m=UIS:GetMouseLocation(); tip.Position=UDim2.fromOffset(m.X+14,m.Y-20) end
    end)
    return {Show=show,Hide=hide}
end

-- option base
local function registerOption(opt)
    table.insert(Library.Registry, opt)
    local key = opt.Flag or opt.Idx
    if key then Library.Options[key] = opt end
    return opt
end

local function makeOptionBase(kind, opts)
    opts = opts or {}
    local opt = {
        Type = kind,
        Text = opts.Text or opts.Name or kind,
        Flag = opts.Flag or opts.Idx,
        Callback = opts.Callback,
        Changed = {},
        Value = nil,
        Visible = true,
        Disabled = false,
        Save = opts.Save ~= false,
        Default = opts.Default,
        _row = nil,
        _setters = {},
    }
    function opt:OnChanged(fn) table.insert(self.Changed, fn); return fn end
    function opt:Fire(value)
        Library.Flags[self.Flag or self._id or ""] = value
        if self.Flag then Library.Flags[self.Flag] = value end
        safe(self.Callback, value)
        for _,fn in ipairs(self.Changed) do safe(fn, value) end
    end
    function opt:SetVisible(v)
        self.Visible = v and true or false
        if self._row then self._row.Visible = self.Visible end
    end
    function opt:SetDisabled(v)
        self.Disabled = v and true or false
        if self._setters.Disabled then self._setters.Disabled(self.Disabled) end
    end
    function opt:AddDependency(dep)
        -- dep = {Option=Library.Options.X, Value=true} or {Option=..., Values={...}} or function
        local function eval()
            if type(dep) == "function" then return dep() end
            local o = dep.Option or dep.option
            if not o then return true end
            local val = o.Value
            if dep.Value ~= nil then return val == dep.Value end
            if dep.Values then
                if type(dep.Values) == "table" and dep.Values[1] ~= nil then
                    for _,x in ipairs(dep.Values) do if x==val then return true end end
                    return false
                end
                return dep.Values[val] == true
            end
            return val == true
        end
        local function update() self:SetVisible(eval()) end
        if type(dep) ~= "function" and (dep.Option or dep.option) then
            local o = dep.Option or dep.option
            o:OnChanged(update)
        end
        update()
        return self
    end
    return registerOption(opt)
end

local function makeRow(parent, height)
    local row = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,height or 36),AutomaticSize=(height==nil) and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,Parent=parent})
    corner(row,6); stroke(row,Library.Theme.Outline)
    pad(row,8,8,8,8)
    return row
end

local function mkLabel(parent, text, size, bold, color)
    return new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,size or 16),Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextSize=size or 13,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=color or Library.Theme.Text,Text=text or "",TextWrapped=true,Parent=parent})
end

-- components
local function createLabel(parent, text)
    local row = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=parent})
    local lbl = mkLabel(row, text, 13, false, Library.Theme.Muted)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.Size = UDim2.new(1,0,0,0)
    local opt = makeOptionBase("Label", {Text=text, Save=false})
    opt._row = row
    function opt:SetText(t) lbl.Text = t end
    function opt:SetColor(c) lbl.TextColor3 = c end
    return opt, row
end

local function createParagraph(parent, opts)
    opts = opts or {}
    local row = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=parent})
    corner(row,6); stroke(row,Library.Theme.Outline); pad(row,8,8,8,8)
    local vl=vlist(row,4)
    local title = mkLabel(row, opts.Title or "Paragraph", 14, true, Library.Theme.Text); title.LayoutOrder=1
    local desc = mkLabel(row, opts.Desc or opts.Description or "", 12, false, Library.Theme.Muted); desc.LayoutOrder=2; desc.AutomaticSize=Enum.AutomaticSize.Y; desc.Size=UDim2.new(1,0,0,0)
    local opt = makeOptionBase("Paragraph",{Text=opts.Title, Save=false})
    opt._row=row
    function opt:SetTitle(t) title.Text=t end
    function opt:SetDesc(t) desc.Text=t end
    opt._row = row
    return opt, row
end

local function createDivider(parent)
    local f = new("Frame",{BackgroundColor3=Library.Theme.Outline,Size=UDim2.new(1,0,0,1),Parent=parent})
    local opt = makeOptionBase("Divider",{Save=false}); opt._row=f
    return opt,f
end

local function createButton(parent, opts)
    opts = opts or {}
    if opts.Double and opts.Buttons then -- not used, but safe
    end
    local row = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,32),Parent=parent})
    local function makeOne(text, cb, risky, doubleClick, order, widthScale, xScale)
        local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(widthScale or 1, xScale or 0, 1, 0),Position=UDim2.new(0,0,0,0),Font=Enum.Font.GothamBold,TextSize=13,TextColor3=risky and Library.Theme.Danger or Library.Theme.Text,Text=text or "Button",Parent=row})
        if widthScale and widthScale < 1 then btn.Position = UDim2.new(order==2 and 0.5 or 0, order==2 and 4 or 0, 0, 0); btn.Size=UDim2.new(0.5,-4,1,0) end
        corner(btn,6); stroke(btn,Library.Theme.Outline)
        local pending=false
        connect(btn.MouseEnter,function() if not btn:GetAttribute("Disabled") then tween(btn,{BackgroundColor3=Library.Theme.Outline},0.12) end end)
        connect(btn.MouseLeave,function() btn:SetAttribute("Confirm",false); pending=false; tween(btn,{BackgroundColor3=Library.Theme.Surface2},0.12); btn.Text=text end)
        connect(btn.MouseButton1Click,function()
            if btn:GetAttribute("Disabled") then return end
            if doubleClick and not pending then
                pending=true; btn.Text="Confirm?"; task.delay(1.5,function() if pending then pending=false; btn.Text=text end end); return
            end
            pending=false; btn.Text=text
            safe(cb)
        end)
        btn._row = row
        return btn
    end

    local opt = makeOptionBase("Button",{Text=opts.Text or "Button", Save=false})
    opt._row=row
    if type(opts.Func)=="function" or type(opts.Callback)=="function" then
        makeOne(opts.Text or "Button", opts.Func or opts.Callback, opts.Risky, opts.DoubleClick)
    elseif type(opts[1])=="table" then
        makeOne(opts[1].Text or "A", opts[1].Func or opts[1].Callback, opts[1].Risky, opts[1].DoubleClick, 1, 0.5)
        makeOne(opts[2] and opts[2].Text or "B", opts[2] and (opts[2].Func or opts[2].Callback), opts[2] and opts[2].Risky, opts[2] and opts[2].DoubleClick, 2, 0.5)
    end
    opt._row = row
    return opt, row
end

local function createToggle(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("Toggle", opts)
    local row = makeRow(parent, 38)
    opt._row=row
    local label = mkLabel(row, opts.Text or "Toggle", 13, false, opts.Risky and Library.Theme.Danger or Library.Theme.Text)
    label.Size = UDim2.new(1,-70,1,0)
    if opts.Tooltip then attachTooltip(Library._gui, row, opts.Tooltip) end

    local box = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Background,Size=UDim2.fromOffset(42,22),Position=UDim2.new(1,-42,0.5,-11),Text="",Parent=row})
    corner(box,11); local st=stroke(box,Library.Theme.Outline)
    local knob = new("Frame",{BackgroundColor3=Library.Theme.Muted,Size=UDim2.fromOffset(16,16),Position=UDim2.fromOffset(3,3),Parent=box})
    corner(knob,8)

    -- optional integrated keybind display
    local keyLabel
    if opts.Keybind then
        keyLabel = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(60,16),Position=UDim2.new(1,-110,0.5,-8),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Right,TextColor3=Library.Theme.Muted,Text="[ ... ]",Parent=row})
        label.Size = UDim2.new(1,-130,1,0)
    end

    function opt:UpdateVisual()
        local on = self.Value and true or false
        tween(box,{BackgroundColor3= on and Library.Theme.Accent or Library.Theme.Background},0.15)
        tween(knob,{Position= on and UDim2.fromOffset(23,3) or UDim2.fromOffset(3,3), BackgroundColor3 = on and Color3.new(1,1,1) or Library.Theme.Muted},0.15)
        st.Color = on and Library.Theme.Accent or Library.Theme.Outline
    end
    function opt:SetValue(v, fire)
        self.Value = v and true or false
        self:UpdateVisual()
        local key = self.Flag
        if key then Library.Flags[key]=self.Value end
        if fire ~= false then self:Fire(self.Value) end
    end
    opt._setters.Disabled = function(dis)
        row.BackgroundTransparency = dis and 0.35 or 0
        label.TextTransparency = dis and 0.5 or 0
    end

    connect(box.MouseButton1Click, function()
        if opt.Disabled then return end
        opt:SetValue(not opt.Value)
    end)

    -- integrated keybind
    if opts.Keybind then
        local kb = {Value = opts.Keybind, Mode = opts.KeybindMode or "Toggle", Listening=false}
        local function keyName(k)
            if not k then return "None" end
            if typeof(k)=="EnumItem" then
                local n = k.Name
                if n:match("^MouseButton") then return n:gsub("MouseButton","MB") end
                return n
            end
            return tostring(k)
        end
        local function showKey() keyLabel.Text = "[ "..keyName(kb.Value).." ]" end
        showKey()
        connect(keyLabel.InputBegan or box.InputBegan, function() end) -- no-op
        -- make key label clickable
        local keyBtn = new("TextButton",{BackgroundTransparency=1,Size=keyLabel.Size,Position=keyLabel.Position,Text="",Parent=row})
        connect(keyBtn.MouseButton1Click, function()
            if opt.Disabled then return end
            kb.Listening=true; keyLabel.Text="[ ... ]"
        end)
        connect(UIS.InputBegan, function(input,gp)
            if kb.Listening then
                if input.UserInputType==Enum.UserInputType.Keyboard then
                    if input.KeyCode==Enum.KeyCode.Escape then kb.Value=nil else kb.Value=input.KeyCode end
                    kb.Listening=false; showKey()
                elseif input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.MouseButton2 then
                    kb.Value=input.UserInputType; kb.Listening=false; showKey()
                end
                return
            end
            if gp or opt.Disabled then return end
            local match = (input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==kb.Value) or (input.UserInputType==kb.Value)
            if not match then return end
            if kb.Mode=="Toggle" then opt:SetValue(not opt.Value) end
        end)
    end

    opt.Default = (opts.Default == true)
    opt:SetValue(opt.Default, false)
    if opts.Callback and opts.FireOnInit then safe(opts.Callback, opt.Value) end
    opt._row = row
    return opt, row
end

local function createKeybind(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("Keybind", opts)
    local mode = opts.Mode or "Toggle" -- Toggle/Hold/Always
    local row = makeRow(parent, 38); opt._row=row
    local label = mkLabel(row, opts.Text or "Keybind", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.6,-4,1,0)
    local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Background,Size=UDim2.new(0.4,-4,1,-4),Position=UDim2.new(0.6,4,0,2),Font=Enum.Font.Gotham,TextSize=12,TextColor3=Library.Theme.Text,Text="None",Parent=row})
    corner(btn,4); stroke(btn,Library.Theme.Outline)
    local listening=false
    local function keyName(k)
        if not k then return "None" end
        if typeof(k)=="EnumItem" then
            local n=k.Name
            if k.EnumType==Enum.KeyCode then return n end
            if n:match("^MouseButton") then return n:gsub("MouseButton","MB") end
            return n
        end
        return tostring(k)
    end
    local function display() btn.Text = listening and "..." or keyName(opt.Value) end
    function opt:SetValue(v, fire) self.Value=v; Library.Flags[self.Flag]=v; display(); if fire~=false then self:Fire(v) end end
    function opt:GetState()
        if mode=="Always" then return true end
        local v=self.Value; if not v then return false end
        local down=false
        if typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode then down = UIS:IsKeyDown(v)
        elseif v==Enum.UserInputType.MouseButton1 then down = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        elseif v==Enum.UserInputType.MouseButton2 then down = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
        if mode=="Hold" then return down end
        return self._toggled == true
    end
    connect(btn.MouseButton1Click,function() if opt.Disabled then return end listening=true; display() end)
    connect(UIS.InputBegan,function(input,gp)
        if listening then
            if input.UserInputType==Enum.UserInputType.Keyboard then opt:SetValue(input.KeyCode==Enum.KeyCode.Escape and nil or input.KeyCode)
            elseif input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.MouseButton2 or input.UserInputType==Enum.UserInputType.MouseButton3 then opt:SetValue(input.UserInputType) end
            listening=false; display(); return
        end
        if gp or opt.Disabled then return end
        local v=opt.Value; if not v then return end
        local match = (input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==v) or (input.UserInputType==v)
        if not match then return end
        if mode=="Toggle" then opt._toggled = not opt._toggled; opt:Fire(opt._toggled) end
        if mode=="Hold" then opt:Fire(true) end
    end)
    connect(UIS.InputEnded,function(input)
        if mode~="Hold" or opt.Disabled then return end
        local v=opt.Value; if not v then return end
        local match = (input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==v) or (input.UserInputType==v)
        if match then opt:Fire(false) end
    end)
    opt.Mode=mode; opt._toggled=false; opt.Value=opts.Default; Library.Flags[opt.Flag]=opt.Value; display()
    if opts.Callback and opts.FireOnInit then safe(opts.Callback, opt.Value) end
    opt._row = row
    return opt, row
end

local function createColorPicker(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("ColorPicker", opts)
    local hasAlpha = opts.HasAlpha or opts.Transparency ~= nil or opts.DefaultTransparency ~= nil
    local row = makeRow(parent, 38); opt._row=row
    if opts.Tooltip then attachTooltip(Library._gui,row,opts.Tooltip) end
    local label = mkLabel(row, opts.Text or "Color", 13, false, Library.Theme.Text); label.Size=UDim2.new(1,-60,1,0)
    local swatch = new("TextButton",{AutoButtonColor=false,BackgroundColor3=opts.Default or Color3.fromRGB(255,255,255),Size=UDim2.fromOffset(42,22),Position=UDim2.new(1,-42,0.5,-11),Text="",Parent=row})
    corner(swatch,5); stroke(swatch,Library.Theme.Outline)
    local panel = new("Frame",{Visible=false,BackgroundColor3=Library.Theme.Surface,Size=UDim2.new(1,0,0, hasAlpha and 132 or 112),Position=UDim2.new(0,0,1,6),ZIndex=30,Parent=row})
    corner(panel,6); stroke(panel,Library.Theme.Outline); pad(panel,8,8,8,8)
    local sv = new("ImageButton",{AutoButtonColor=false,BackgroundColor3=Color3.fromRGB(255,0,0),Size=UDim2.new(1,0,0,72),Image="rbxassetid://4155801252",ZIndex=31,Parent=panel})
    corner(sv,4)
    local svCursor = new("Frame",{BackgroundColor3=Color3.new(1,1,1),Size=UDim2.fromOffset(6,6),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=32,Parent=sv}); corner(svCursor,3); stroke(svCursor,Color3.new(0,0,0),1)
    local hueBar = new("ImageButton",{AutoButtonColor=false,Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,0,78),ZIndex=31,Parent=panel})
    corner(hueBar,4)
    new("UIGradient",{Color=ColorSequence.new{ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),ColorSequenceKeypoint.new(1/6,Color3.fromRGB(255,255,0)),ColorSequenceKeypoint.new(2/6,Color3.fromRGB(0,255,0)),ColorSequenceKeypoint.new(3/6,Color3.fromRGB(0,255,255)),ColorSequenceKeypoint.new(4/6,Color3.fromRGB(0,0,255)),ColorSequenceKeypoint.new(5/6,Color3.fromRGB(255,0,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0))},Parent=hueBar})
    local hueCursor = new("Frame",{BackgroundColor3=Color3.new(1,1,1),Size=UDim2.fromOffset(4,12),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),ZIndex=32,Parent=hueBar}); corner(hueCursor,2)
    local alphaBar, alphaCursor, alphaGrad
    local alpha = opts.DefaultTransparency or 0
    if hasAlpha then
        alphaBar = new("ImageButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,0,94),ZIndex=31,Parent=panel})
        corner(alphaBar,4)
        alphaGrad = new("UIGradient",{Color=ColorSequence.new(Color3.new(1,1,1), Color3.new(1,1,1)),Parent=alphaBar})
        alphaCursor = new("Frame",{BackgroundColor3=Color3.new(1,1,1),Size=UDim2.fromOffset(4,12),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),ZIndex=32,Parent=alphaBar}); corner(alphaCursor,2)
        new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,0,108),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Library.Theme.Muted,Text="Transparency",ZIndex=31,Parent=panel})
    end
    local h,s,v = 0,0,1
    local function updateVisual(fire)
        local c = Color3.fromHSV(h,s,v); opt.Value=c; opt.Transparency=alpha
        Library.Flags[opt.Flag]=c; if opt.Flag then Library.Flags[opt.Flag.."_Transparency"]=alpha end
        swatch.BackgroundColor3=c; sv.BackgroundColor3=Color3.fromHSV(h,1,1)
        svCursor.Position=UDim2.fromScale(s,1-v); hueCursor.Position=UDim2.fromScale(h,0.5)
        if alphaBar then alphaCursor.Position=UDim2.fromScale(1-alpha,0.5); alphaGrad.Color=ColorSequence.new(c,c) end
        if fire~=false then opt:Fire(c) end
    end
    function opt:SetValue(color, fire) local hh,ss,vv=color:ToHSV(); h,s,v=hh,ss,vv; updateVisual(fire) end
    function opt:SetTransparency(a, fire) alpha=clamp(a,0,1); updateVisual(fire) end
    local draggingSV,dragH,dragA=false,false,false
    local function pickSV(i) s=clamp((i.Position.X-sv.AbsolutePosition.X)/sv.AbsoluteSize.X,0,1); v=1-clamp((i.Position.Y-sv.AbsolutePosition.Y)/sv.AbsoluteSize.Y,0,1); updateVisual(true) end
    local function pickHue(i) h=clamp((i.Position.X-hueBar.AbsolutePosition.X)/hueBar.AbsoluteSize.X,0,1); updateVisual(true) end
    local function pickAlpha(i) alpha=1-clamp((i.Position.X-alphaBar.AbsolutePosition.X)/alphaBar.AbsoluteSize.X,0,1); updateVisual(true) end
    connect(sv.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then draggingSV=true; pickSV(i) end end)
    connect(hueBar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragH=true; pickHue(i) end end)
    if alphaBar then connect(alphaBar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragA=true; pickAlpha(i) end end) end
    connect(UIS.InputChanged,function(i) if i.UserInputType~=Enum.UserInputType.MouseMovement and i.UserInputType~=Enum.UserInputType.Touch then return end if draggingSV then pickSV(i) end if dragH then pickHue(i) end if dragA and alphaBar then pickAlpha(i) end end)
    connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then draggingSV=false; dragH=false; dragA=false end end)
    connect(swatch.MouseButton1Click,function() panel.Visible=not panel.Visible; row.Size = panel.Visible and UDim2.new(1,0,0, hasAlpha and 178 or 158) or UDim2.new(1,0,0,38) end)
    opt:SetValue(opts.Default or Color3.fromRGB(255,255,255), false)
    if hasAlpha then opt.Transparency = alpha; if opt.Flag then Library.Flags[opt.Flag.."_Transparency"]=alpha end end
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._row = row
    return opt, row
end
local function createSlider(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("Slider", opts)
    local minV,maxV = opts.Min or 0, opts.Max or 100
    local rounding = opts.Rounding or opts.Precision or 0
    local suffix = opts.Suffix or ""
    local row = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,54),Parent=parent})
    corner(row,6); stroke(row,Library.Theme.Outline); pad(row,8,8,8,8); opt._row=row
    if opts.Tooltip then attachTooltip(Library._gui,row,opts.Tooltip) end
    local top = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,18),Parent=row})
    local label = mkLabel(top, opts.Text or "Slider", 13, false, Library.Theme.Text); label.Size=UDim2.new(1,-90,1,0)
    local valueBox = new("TextBox",{BackgroundColor3=Library.Theme.Background,Size=UDim2.fromOffset(80,18),Position=UDim2.new(1,-80,0,0),Font=Enum.Font.Gotham,TextSize=12,TextColor3=Library.Theme.Text,Text="",ClearTextOnFocus=false,Parent=top})
    corner(valueBox,4); stroke(valueBox,Library.Theme.Outline)
    local bar = new("Frame",{BackgroundColor3=Library.Theme.Background,Size=UDim2.new(1,0,0,8),Position=UDim2.new(0,0,0,28),Parent=row})
    corner(bar,4)
    local fill = new("Frame",{BackgroundColor3=Library.Theme.Accent,Size=UDim2.fromScale(0,1),Parent=bar}); corner(fill,4)

    local function fmt(v) local s=tostring(v); if rounding>0 then s=string.format("%."..rounding.."f",v) end return s..suffix end
    local function setValue(v, fire)
        v = clamp(tonumber(v) or minV, minV, maxV)
        v = round(v, rounding)
        opt.Value = v
        Library.Flags[opt.Flag] = v
        valueBox.Text = fmt(v)
        local alpha = (maxV==minV) and 0 or ((v-minV)/(maxV-minV))
        fill.Size = UDim2.fromScale(alpha,1)
        if fire ~= false then opt:Fire(v) end
    end
    opt.SetValue = function(self,v,fire) setValue(v,fire) end
    opt._setters.Disabled = function(dis) row.BackgroundTransparency = dis and 0.35 or 0 end

    local dragging=false
    local function setFromInput(input)
        local rel = clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = minV + (maxV-minV)*rel
        setValue(v,true)
    end
    connect(bar.InputBegan,function(input)
        if opt.Disabled then return end
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; setFromInput(input) end
    end)
    connect(UIS.InputChanged,function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then setFromInput(input) end
    end)
    connect(UIS.InputEnded,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)
    connect(valueBox.FocusLost,function(enter)
        local n = tonumber((valueBox.Text:gsub("[^%d%.-]","")))
        if n then setValue(n,true) else valueBox.Text = fmt(opt.Value or minV) end
    end)

    setValue(opts.Default or minV, false)
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._row = row
    return opt, row
end

local function createTextBox(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase(opts.Numeric and "NumberBox" or "TextBox", opts)
    local row = makeRow(parent, 38); opt._row=row
    if opts.Tooltip then attachTooltip(Library._gui,row,opts.Tooltip) end
    local label = mkLabel(row, opts.Text or "Input", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.45,-4,1,0)
    local box = new("TextBox",{BackgroundColor3=Library.Theme.Background,Size=UDim2.new(0.55,-4,1,-4),Position=UDim2.new(0.45,4,0,2),Font=Enum.Font.Gotham,TextSize=13,TextColor3=Library.Theme.Text,PlaceholderText=opts.Placeholder or "",PlaceholderColor3=Library.Theme.Muted,Text=tostring(opts.Default or ""),ClearTextOnFocus=opts.ClearTextOnFocus or false,Parent=row})
    corner(box,4); stroke(box,Library.Theme.Outline); pad(box,0,8,0,8)
    local function setValue(v, fire)
        if opts.Numeric then
            local n = tonumber(v)
            if not n then box.Text=tostring(opt.Value or opts.Default or 0); return end
            if opts.Min then n=math.max(opts.Min,n) end
            if opts.Max then n=math.min(opts.Max,n) end
            v = n
        end
        opt.Value = v
        Library.Flags[opt.Flag] = v
        box.Text = tostring(v)
        if fire ~= false then opt:Fire(v) end
    end
    opt.SetValue=function(self,v,fire) setValue(v,fire) end
    connect(box.FocusLost,function() if opts.Finished ~= false then setValue(box.Text,true) end end)
    if opts.Finished == false then connect(box:GetPropertyChangedSignal("Text"), function() setValue(box.Text,true) end) end
    setValue(opts.Default or (opts.Numeric and 0 or ""), false)
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._row = row
    return opt, row
end

local function createDropdown(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("Dropdown", opts)
    local values = opts.Values or {}
    local multi = opts.Multi or false
    local row = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,38),ClipsDescendants=false,Parent=parent})
    corner(row,6); stroke(row,Library.Theme.Outline); pad(row,8,8,8,8); opt._row=row
    if opts.Tooltip then attachTooltip(Library._gui,row,opts.Tooltip) end
    local label = mkLabel(row, opts.Text or "Dropdown", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.45,-4,1,0)

    local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Background,Size=UDim2.new(0.55,-4,1,-4),Position=UDim2.new(0.45,4,0,2),Font=Enum.Font.Gotham,TextSize=12,TextColor3=Library.Theme.Text,Text="Select...",TextXAlignment=Enum.TextXAlignment.Left,Parent=row})
    corner(btn,4); stroke(btn,Library.Theme.Outline); pad(btn,0,24,0,8)
    local arrow = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(20,20),Position=UDim2.new(1,-22,0.5,-10),Font=Enum.Font.GothamBold,TextSize=12,TextColor3=Library.Theme.Muted,Text="v",Parent=btn})

    local listHolder = new("Frame",{Visible=false,BackgroundColor3=Library.Theme.Surface,Size=UDim2.new(0.55,-4,0,0),Position=UDim2.new(0.45,4,1,6),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=20,ClipsDescendants=true,Parent=row})
    corner(listHolder,6); stroke(listHolder,Library.Theme.Outline)
    local inner = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=listHolder})
    pad(inner,6,6,6,6); vlist(inner,4)

    local searchBox
    if opts.Searchable then
        searchBox = new("TextBox",{BackgroundColor3=Library.Theme.Background,Size=UDim2.new(1,0,0,24),Font=Enum.Font.Gotham,TextSize=12,TextColor3=Library.Theme.Text,PlaceholderText="Search...",PlaceholderColor3=Library.Theme.Muted,ClearTextOnFocus=false,ZIndex=21,Parent=inner})
        corner(searchBox,4); stroke(searchBox,Library.Theme.Outline); pad(searchBox,0,8,0,8)
    end
    local toolsRow
    if multi then
        toolsRow = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,20),ZIndex=21,Parent=inner})
        local allBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0.5,-2,1,0),Font=Enum.Font.Gotham,TextSize=11,TextColor3=Library.Theme.Text,Text="All",ZIndex=22,Parent=toolsRow})
        local clrBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0.5,-2,1,0),Position=UDim2.new(0.5,2,0,0),Font=Enum.Font.Gotham,TextSize=11,TextColor3=Library.Theme.Text,Text="Clear",ZIndex=22,Parent=toolsRow})
        corner(allBtn,4); stroke(allBtn,Library.Theme.Outline); corner(clrBtn,4); stroke(clrBtn,Library.Theme.Outline)
        connect(allBtn.MouseButton1Click,function()
            local t={} for _,v in ipairs(values) do t[v]=true end opt:SetValue(t) end)
        connect(clrBtn.MouseButton1Click,function() opt:SetValue({}) end)
    end
    local itemsHolder = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=21,Parent=inner})
    vlist(itemsHolder,4)

    local function display()
        if multi then
            local picked={}
            for _,v in ipairs(values) do if type(opt.Value)=="table" and opt.Value[v] then table.insert(picked,tostring(v)) end end
            btn.Text = #picked>0 and table.concat(picked,", ") or "None"
        else
            btn.Text = (opt.Value~=nil and tostring(opt.Value)) or "Select..."
        end
    end

    local function close()
        listHolder.Visible=false; arrow.Text="v"
        if Library._openDropdown == opt then Library._openDropdown = nil end
    end
    local function open()
        if Library._openDropdown and Library._openDropdown ~= opt and Library._openDropdown._close then Library._openDropdown._close() end
        listHolder.Visible=true; arrow.Text="^"; Library._openDropdown=opt
    end
    opt._close = close

    local function rebuild()
        for _,c in ipairs(itemsHolder:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
        local q = searchBox and searchBox.Text:lower() or ""
        local shown=0
        for _,val in ipairs(values) do
            local s = tostring(val)
            if q=="" or s:lower():find(q,1,true) then
                shown += 1
                if shown > 80 then break end -- cap render
                local on = multi and type(opt.Value)=="table" and opt.Value[val]==true or (not multi and opt.Value==val)
                local item = new("TextButton",{AutoButtonColor=false,BackgroundColor3= on and Library.Theme.Accent or Library.Theme.Surface2,Size=UDim2.new(1,0,0,24),Font=Enum.Font.Gotham,TextSize=12,TextColor3= on and Color3.new(1,1,1) or Library.Theme.Text,Text=s,ZIndex=22,Parent=itemsHolder})
                corner(item,4)
                connect(item.MouseButton1Click,function()
                    if multi then
                        local t = {}
                        if type(opt.Value)=="table" then for k,vv in pairs(opt.Value) do t[k]=vv end end
                        t[val]=not t[val]
                        opt:SetValue(t)
                    else
                        opt:SetValue(val)
                        close()
                    end
                end)
            end
        end
    end

    function opt:SetValues(newValues)
        values = newValues or {}
        rebuild(); display()
    end
    function opt:SetValue(v, fire)
        if multi then
            local t={}
            if type(v)=="table" then
                for k,val in pairs(v) do
                    if type(k)=="number" then t[val]=true else t[k]=val and true or false end
                end
            end
            self.Value=t
        else
            self.Value=v
        end
        Library.Flags[self.Flag]=self.Value
        display(); rebuild()
        if fire ~= false then self:Fire(self.Value) end
    end
    opt.Refresh = function(self) rebuild(); display() end

    connect(btn.MouseButton1Click,function() if listHolder.Visible then close() else open(); rebuild() end end)
    if searchBox then connect(searchBox:GetPropertyChangedSignal("Text"), rebuild) end

    -- default
    if multi then
        local def={}
        if type(opts.Default)=="table" then
            for k,v in pairs(opts.Default) do if type(k)=="number" then def[v]=true else def[k]=v and true or false end end
        end
        opt.Value=def
    else
        opt.Value = opts.Default
    end
    Library.Flags[opt.Flag]=opt.Value
    display(); rebuild()
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._row = row
    return opt, row
end

local function createKeybind(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("Keybind", opts)
    local mode = opts.Mode or "Toggle" -- Toggle/Hold/Always
    local row = makeRow(parent, 38); opt._row=row
    local label = mkLabel(row, opts.Text or "Keybind", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.6,-4,1,0)
    local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Background,Size=UDim2.new(0.4,-4,1,-4),Position=UDim2.new(0.6,4,0,2),Font=Enum.Font.Gotham,TextSize=12,TextColor3=Library.Theme.Text,Text="None",Parent=row})
    corner(btn,4); stroke(btn,Library.Theme.Outline)
    local listening=false
    local function keyName(k)
        if not k then return "None" end
        if typeof(k)=="EnumItem" then
            local n=k.Name
            if k.EnumType==Enum.KeyCode then return n end
            if n:match("^MouseButton") then return n:gsub("MouseButton","MB") end
            return n
        end
        return tostring(k)
    end
    local function display() btn.Text = listening and "..." or keyName(opt.Value) end
    function opt:SetValue(v, fire) self.Value=v; Library.Flags[self.Flag]=v; display(); if fire~=false then self:Fire(v) end end
    function opt:GetState()
        if mode=="Always" then return true end
        local v=self.Value; if not v then return false end
        local down=false
        if typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode then down = UIS:IsKeyDown(v)
        elseif v==Enum.UserInputType.MouseButton1 then down = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        elseif v==Enum.UserInputType.MouseButton2 then down = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
        if mode=="Hold" then return down end
        return self._toggled == true
    end
    connect(btn.MouseButton1Click,function() if opt.Disabled then return end listening=true; display() end)
    connect(UIS.InputBegan,function(input,gp)
        if listening then
            if input.UserInputType==Enum.UserInputType.Keyboard then opt:SetValue(input.KeyCode==Enum.KeyCode.Escape and nil or input.KeyCode)
            elseif input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.MouseButton2 or input.UserInputType==Enum.UserInputType.MouseButton3 then opt:SetValue(input.UserInputType) end
            listening=false; display(); return
        end
        if gp or opt.Disabled then return end
        local v=opt.Value; if not v then return end
        local match = (input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==v) or (input.UserInputType==v)
        if not match then return end
        if mode=="Toggle" then opt._toggled = not opt._toggled; opt:Fire(opt._toggled) end
        if mode=="Hold" then opt:Fire(true) end
    end)
    connect(UIS.InputEnded,function(input)
        if mode~="Hold" or opt.Disabled then return end
        local v=opt.Value; if not v then return end
        local match = (input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==v) or (input.UserInputType==v)
        if match then opt:Fire(false) end
    end)
    opt.Mode=mode; opt._toggled=false; opt.Value=opts.Default; Library.Flags[opt.Flag]=opt.Value; display()
    opt._row = row
    return opt, row
end

local function createColorPicker(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("ColorPicker", opts)
    local hasAlpha = opts.HasAlpha or opts.Transparency ~= nil or opts.DefaultTransparency ~= nil
    local row = makeRow(parent, 38); opt._row=row
    if opts.Tooltip then attachTooltip(Library._gui,row,opts.Tooltip) end
    local label = mkLabel(row, opts.Text or "Color", 13, false, Library.Theme.Text); label.Size=UDim2.new(1,-60,1,0)
    local swatch = new("TextButton",{AutoButtonColor=false,BackgroundColor3=opts.Default or Color3.fromRGB(255,255,255),Size=UDim2.fromOffset(42,22),Position=UDim2.new(1,-42,0.5,-11),Text="",Parent=row})
    corner(swatch,5); stroke(swatch,Library.Theme.Outline)
    local panel = new("Frame",{Visible=false,BackgroundColor3=Library.Theme.Surface,Size=UDim2.new(1,0,0, hasAlpha and 132 or 112),Position=UDim2.new(0,0,1,6),ZIndex=30,Parent=row})
    corner(panel,6); stroke(panel,Library.Theme.Outline); pad(panel,8,8,8,8)
    local sv = new("ImageButton",{AutoButtonColor=false,BackgroundColor3=Color3.fromRGB(255,0,0),Size=UDim2.new(1,0,0,72),Image="rbxassetid://4155801252",ZIndex=31,Parent=panel})
    corner(sv,4)
    local svCursor = new("Frame",{BackgroundColor3=Color3.new(1,1,1),Size=UDim2.fromOffset(6,6),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=32,Parent=sv}); corner(svCursor,3); stroke(svCursor,Color3.new(0,0,0),1)
    local hueBar = new("ImageButton",{AutoButtonColor=false,Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,0,78),ZIndex=31,Parent=panel})
    corner(hueBar,4)
    new("UIGradient",{Color=ColorSequence.new{ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),ColorSequenceKeypoint.new(1/6,Color3.fromRGB(255,255,0)),ColorSequenceKeypoint.new(2/6,Color3.fromRGB(0,255,0)),ColorSequenceKeypoint.new(3/6,Color3.fromRGB(0,255,255)),ColorSequenceKeypoint.new(4/6,Color3.fromRGB(0,0,255)),ColorSequenceKeypoint.new(5/6,Color3.fromRGB(255,0,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0))},Parent=hueBar})
    local hueCursor = new("Frame",{BackgroundColor3=Color3.new(1,1,1),Size=UDim2.fromOffset(4,12),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),ZIndex=32,Parent=hueBar}); corner(hueCursor,2)
    local alphaBar, alphaCursor, alphaGrad
    local alpha = opts.DefaultTransparency or 0
    if hasAlpha then
        alphaBar = new("ImageButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,0,94),ZIndex=31,Parent=panel})
        corner(alphaBar,4)
        alphaGrad = new("UIGradient",{Color=ColorSequence.new(Color3.new(1,1,1), Color3.new(1,1,1)),Parent=alphaBar})
        alphaCursor = new("Frame",{BackgroundColor3=Color3.new(1,1,1),Size=UDim2.fromOffset(4,12),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),ZIndex=32,Parent=alphaBar}); corner(alphaCursor,2)
    end
    local h,s,v = 0,0,1
    local function updateVisual(fire)
        local c = Color3.fromHSV(h,s,v); opt.Value=c; opt.Transparency=alpha
        Library.Flags[opt.Flag]=c; if opt.Flag then Library.Flags[opt.Flag.."_Transparency"]=alpha end
        swatch.BackgroundColor3=c; sv.BackgroundColor3=Color3.fromHSV(h,1,1)
        svCursor.Position=UDim2.fromScale(s,1-v); hueCursor.Position=UDim2.fromScale(h,0.5)
        if alphaBar then alphaCursor.Position=UDim2.fromScale(1-alpha,0.5); alphaGrad.Color=ColorSequence.new(c,Color3.new(0,0,0)) end
        if fire~=false then opt:Fire(c) end
    end
    function opt:SetValue(color, fire) local hh,ss,vv=color:ToHSV(); h,s,v=hh,ss,vv; updateVisual(fire) end
    function opt:SetTransparency(a, fire) alpha=clamp(a,0,1); updateVisual(fire) end
    local draggingSV,dragH,dragA=false,false,false
    local function pickSV(i) s=clamp((i.Position.X-sv.AbsolutePosition.X)/sv.AbsoluteSize.X,0,1); v=1-clamp((i.Position.Y-sv.AbsolutePosition.Y)/sv.AbsoluteSize.Y,0,1); updateVisual(true) end
    local function pickHue(i) h=clamp((i.Position.X-hueBar.AbsolutePosition.X)/hueBar.AbsoluteSize.X,0,1); updateVisual(true) end
    local function pickAlpha(i) alpha=1-clamp((i.Position.X-alphaBar.AbsolutePosition.X)/alphaBar.AbsoluteSize.X,0,1); updateVisual(true) end
    connect(sv.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then draggingSV=true; pickSV(i) end end)
    connect(hueBar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragH=true; pickHue(i) end end)
    if alphaBar then connect(alphaBar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragA=true; pickAlpha(i) end end) end
    connect(UIS.InputChanged,function(i) if i.UserInputType~=Enum.UserInputType.MouseMovement and i.UserInputType~=Enum.UserInputType.Touch then return end if draggingSV then pickSV(i) end if dragH then pickHue(i) end if dragA and alphaBar then pickAlpha(i) end end)
    connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then draggingSV=false; dragH=false; dragA=false end end)
    connect(swatch.MouseButton1Click,function() panel.Visible=not panel.Visible; row.Size = panel.Visible and UDim2.new(1,0,0, hasAlpha and 178 or 158) or UDim2.new(1,0,0,38) end)
    opt:SetValue(opts.Default or Color3.fromRGB(255,255,255), false)
    if hasAlpha then opt.Transparency = alpha; if opt.Flag then Library.Flags[opt.Flag.."_Transparency"]=alpha end end
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._row = row
    return opt, row
end

-- Window / Tabs / Groupboxes / Tabboxes
function Library:CreateWindow(opts)
    opts = opts or {}
    local self = Library
    self:_applyTheme(opts.Theme or self.ThemeName)

    local gui = new("ScreenGui",{Name="AeroUI",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true})
    self._gui = gui
    local ok = pcall(function()
        if gethui then
            gui.Parent = gethui()
        elseif syn and syn.protect_gui then
            syn.protect_gui(gui)
            gui.Parent = CoreGui
        else
            gui.Parent = CoreGui
        end
    end)
    if not ok or not gui.Parent then
        local lp = LP or Players.LocalPlayer
        if lp then
            gui.Parent = lp:WaitForChild("PlayerGui")
        end
    end

    local window = {Gui=gui, Tabs={}, CurrentTab=nil, Theme=self.Theme, ThemeName=self.ThemeName}
    local main = new("Frame",{Name="Main",BackgroundColor3=self.Theme.Background,Size=opts.Size or UDim2.fromOffset(660,480),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),Parent=gui})
    corner(main,10); stroke(main,self.Theme.Outline); window.Main = main
    makeDraggable(main, main)

    local top = new("Frame",{BackgroundColor3=self.Theme.Surface,Size=UDim2.new(1,0,0,44),Parent=main})
    corner(top,10)
    new("Frame",{BackgroundColor3=self.Theme.Surface,BorderSizePixel=0,Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,1,-10),Parent=top})
    local title = mkLabel(top, opts.Title or "Aero", 15, true, self.Theme.Text)
    title.Position=UDim2.new(0,14,0,4); title.Size=UDim2.new(1,-140,0,20)
    local sub = mkLabel(top, opts.SubTitle or "UI Library", 12, false, self.Theme.Muted)
    sub.Position=UDim2.new(0,14,0,24); sub.Size=UDim2.new(1,-140,0,14); sub.Visible = (sub.Text ~= "")

    local closeBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=self.Theme.Section,Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-38,0.5,-14),Font=Enum.Font.GothamBold,TextSize=14,Text="X",TextColor3=self.Theme.Text,Parent=top})
    corner(closeBtn,6); stroke(closeBtn,self.Theme.Outline)
    local minBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=self.Theme.Section,Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-72,0.5,-14),Font=Enum.Font.GothamBold,TextSize=14,Text="-",TextColor3=self.Theme.Text,Parent=top})
    corner(minBtn,6); stroke(minBtn,self.Theme.Outline)

    local body = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,0,0,50),Size=UDim2.new(1,0,1,-56),Parent=main})
    local tabBar = new("Frame",{BackgroundColor3=self.Theme.Surface,Size=UDim2.new(0,150,1,0),Parent=body})
    corner(tabBar,8); stroke(tabBar,self.Theme.Outline)
    local tabScroll = new("ScrollingFrame",{BackgroundTransparency=1,Size=UDim2.new(1,-12,1,-12),Position=UDim2.new(0,6,0,6),CanvasSize=UDim2.new(0,0,0,0),ScrollBarThickness=2,ScrollBarImageColor3=self.Theme.Accent,BorderSizePixel=0,Parent=tabBar})
    local tabScrollLayout = vlist(tabScroll,6)
    connect(tabScrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function() tabScroll.CanvasSize = UDim2.new(0,0,0,tabScrollLayout.AbsoluteContentSize.Y+4) end)

    local pages = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,158,0,0),Size=UDim2.new(1,-158,1,0),ClipsDescendants=true,Parent=body})
    local notifyHolder = new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-16,1,-16),Size=UDim2.fromOffset(280,320),Parent=gui})
    local notifyLayout = vlist(notifyHolder,8); notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    self._notifyHolder = notifyHolder

    local minimized=false
    connect(minBtn.MouseButton1Click,function() minimized=not minimized; body.Visible = not minimized; main.Size = minimized and UDim2.new(main.Size.X.Scale, main.Size.X.Offset, 0, 44) or (opts.Size or UDim2.fromOffset(660,480)) end)
    connect(closeBtn.MouseButton1Click,function() self:Unload() end)

    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
    connect(UIS.InputBegan,function(input,gp)
        if not gp and input.KeyCode == toggleKey then gui.Enabled = not gui.Enabled end
    end)

    local function selectTab(tab)
        for _,t in ipairs(window.Tabs) do
            t.Page.Visible = (t == tab)
            t.Button.BackgroundColor3 = (t == tab) and self.Theme.Accent or self.Theme.Section
            t.Button.TextColor3 = (t == tab) and Color3.new(1,1,1) or self.Theme.Text
        end
        window.CurrentTab = tab
    end

    function window:AddTab(name)
        local tab = {Name=name, Window=window}
        local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=self.Theme.Section,Size=UDim2.new(1,0,0,34),Font=Enum.Font.GothamSemibold,TextSize=13,Text=name,TextColor3=self.Theme.Text,Parent=tabScroll})
        corner(btn,6); stroke(btn,self.Theme.Outline)
        local page = new("ScrollingFrame",{BackgroundTransparency=1,Visible=false,Size=UDim2.new(1,0,1,0),CanvasSize=UDim2.new(0,0,0,0),ScrollBarThickness=3,ScrollBarImageColor3=self.Theme.Accent,BorderSizePixel=0,Parent=pages})
        local pagePad = pad(page,0,6,0,0)
        local left = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(0.5,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=page})
        local right = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0.5,4,0,0),Size=UDim2.new(0.5,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=page})
        local leftLayout = vlist(left,10)
        local rightLayout = vlist(right,10)
        local function resize()
            local h = math.max(leftLayout.AbsoluteContentSize.Y, rightLayout.AbsoluteContentSize.Y)
            page.CanvasSize = UDim2.new(0,0,0,h+10)
        end
        connect(leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"), resize)
        connect(rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"), resize)

        tab.Button = btn; tab.Page = page; tab.Left = left; tab.Right = right
        table.insert(window.Tabs, tab)
        connect(btn.MouseButton1Click,function() selectTab(tab) end)
        if not window.CurrentTab then selectTab(tab) end

        local function makeGroupbox(column, titleText)
            local box = {}
            local holder = new("Frame",{BackgroundColor3=self.Theme.Section,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=column})
            corner(holder,8); stroke(holder,self.Theme.Outline)
            local titleL = mkLabel(holder, titleText or "Group", 13, true, self.Theme.Text)
            titleL.Position=UDim2.new(0,10,0,8); titleL.Size=UDim2.new(1,-20,0,18)
            local container = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,30),Size=UDim2.new(1,-20,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=holder})
            local containerLayout = vlist(container,6)
            local spacer = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,8),LayoutOrder=999,Parent=container})

            function box:AddToggle(id, o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createToggle(container,o) end
            function box:AddButton(id, o) if type(o)=="function" then o={Func=o} end; o=o or {}; o.Idx=id; return createButton(container,o) end
            function box:AddSlider(id, o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createSlider(container,o) end
            function box:AddDropdown(id, o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createDropdown(container,o) end
            function box:AddKeybind(id, o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createKeybind(container,o) end
            function box:AddColorPicker(id, o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createColorPicker(container,o) end
            function box:AddTextbox(id, o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createTextBox(container,o) end
            function box:AddLabel(text, wrap)
                local row=makeRow(container, wrap and 30 or 20)
                local l=mkLabel(row,text,12,false,Library.Theme.Muted); l.Size=UDim2.new(1,0,1,0); l.TextWrapped=not not wrap; l.TextYAlignment=Enum.TextYAlignment.Top
                local obj={Type="Label", Text=l, Row=row, _row=row}
                function obj:SetText(t) l.Text=tostring(t) end
                function obj:SetVisible(v) row.Visible=not not v end
                return obj, row
            end
            function box:AddParagraph(titleText, descText)
                local row = makeRow(container, 40)
                local t = mkLabel(row, titleText or "", 13, true, Library.Theme.Text); t.Position=UDim2.new(0,0,0,0); t.Size=UDim2.new(1,0,0,18)
                local d = mkLabel(row, descText or "", 12, false, Library.Theme.Muted); d.Position=UDim2.new(0,0,0,18); d.Size=UDim2.new(1,0,0,20); d.TextWrapped=true; d.TextYAlignment=Enum.TextYAlignment.Top
                return {Set=function(_,tt,dd) if tt then t.Text=tostring(tt) end if dd then d.Text=tostring(dd) end end}, row
            end
            function box:AddDivider() return new("Frame",{BackgroundColor3=Library.Theme.Outline,Size=UDim2.new(1,0,0,1),Parent=container}) end
            function box:AddDependency(optsDep)
                local target = optsDep.Target or optsDep.Option
                local function resolveRow(r)
                    if type(r) == "table" and r._row then return r._row end
                    return r
                end
                local function apply()
                    local okv, res = pcall(function()
                        if type(optsDep.Value)=="function" then return optsDep.Value(target.Value) end
                        if optsDep.Value ~= nil then return target.Value == optsDep.Value end
                        return not not target.Value
                    end)
                    local show = okv and res or false
                    if optsDep.Invert then show = not show end
                    local rows = optsDep.Rows
                    if optsDep.Row then rows = {optsDep.Row} end
                    if rows then for _,r in ipairs(rows) do local rr=resolveRow(r); if rr then rr.Visible = show end end end
                    if optsDep.Controls then for _,c in ipairs(optsDep.Controls) do local rr=resolveRow(c); if rr then rr.Visible = show end end end
                    return show
                end
                if target and target.OnChanged then target:OnChanged(function() apply() end) end
                apply()
                return {Update=apply}
            end

            function box:AddTabbox()
                local tb = {Tabs={}, Current=nil}
                local holderTb = new("Frame",{BackgroundColor3=Library.Theme.Element,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=container})
                corner(holderTb,6); stroke(holderTb,Library.Theme.Outline)
                local bar = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,-8,0,26),Position=UDim2.new(0,4,0,4),Parent=holderTb})
                local barLayout = new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=bar})
                local content = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,6,0,34),Size=UDim2.new(1,-12,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=holderTb})
                local contentPad = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,6),LayoutOrder=999,Parent=content})
                function tb:AddTab(name)
                    local t = {}
                    local btnT = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Section,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,1,0),Font=Enum.Font.GothamSemibold,TextSize=12,Text="  "..name.."  ",TextColor3=Library.Theme.Text,Parent=bar})
                    corner(btnT,5)
                    local pageT = new("Frame",{BackgroundTransparency=1,Visible=false,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=content})
                    local layoutT = vlist(pageT,6)
                    t.Button=btnT; t.Page=pageT; t.Layout=layoutT
                    local function selectThis()
                        for _,x in ipairs(tb.Tabs) do x.Page.Visible=(x==t); x.Button.BackgroundColor3=(x==t) and Library.Theme.Accent or Library.Theme.Section; x.Button.TextColor3=(x==t) and Color3.new(1,1,1) or Library.Theme.Text end
                        tb.Current=t
                    end
                    connect(btnT.MouseButton1Click, selectThis)
                    table.insert(tb.Tabs,t)
                    if not tb.Current then selectThis() end
                    function t:AddToggle(id,o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createToggle(pageT,o) end
                    function t:AddButton(id,o) if type(o)=="function" then o={Func=o} end; o=o or {}; o.Idx=id; return createButton(pageT,o) end
                    function t:AddSlider(id,o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createSlider(pageT,o) end
                    function t:AddDropdown(id,o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createDropdown(pageT,o) end
                    function t:AddKeybind(id,o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createKeybind(pageT,o) end
                    function t:AddColorPicker(id,o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createColorPicker(pageT,o) end
                    function t:AddTextbox(id,o) o=o or {}; o.Idx=id; o.Flag=o.Flag or id; return createTextBox(pageT,o) end
                    function t:AddLabel(text,wrap) local row=makeRow(pageT, wrap and 30 or 20); local l=mkLabel(row,text,12,false,Library.Theme.Muted); l.Size=UDim2.new(1,0,1,0); l.TextWrapped=not not wrap; local obj={Type="Label",Text=l,Row=row,_row=row,SetText=function(_,v) l.Text=tostring(v) end,SetVisible=function(_,v) row.Visible=not not v end}; return obj,row end
                    function t:AddDivider() return new("Frame",{BackgroundColor3=Library.Theme.Outline,Size=UDim2.new(1,0,0,1),Parent=pageT}) end
                    function t:AddParagraph(titleText, descText)
                        local row = makeRow(pageT, 40)
                        local tt = mkLabel(row, titleText or "", 13, true, Library.Theme.Text); tt.Position=UDim2.new(0,0,0,0); tt.Size=UDim2.new(1,0,0,18)
                        local d = mkLabel(row, descText or "", 12, false, Library.Theme.Muted); d.Position=UDim2.new(0,0,0,18); d.Size=UDim2.new(1,0,0,20); d.TextWrapped=true; d.TextYAlignment=Enum.TextYAlignment.Top
                        return {Set=function(_,a,b) if a then tt.Text=tostring(a) end if b then d.Text=tostring(b) end end}, row
                    end
                    return t
                end
                return tb
            end
            return box
        end

        function tab:AddLeftGroupbox(titleText) return makeGroupbox(left, titleText) end
        function tab:AddRightGroupbox(titleText) return makeGroupbox(right, titleText) end
        function tab:AddLeftTabbox() local b = makeGroupbox(left, ""); return b:AddTabbox() end
        function tab:AddRightTabbox() local b = makeGroupbox(right, ""); return b:AddTabbox() end
        return tab
    end

    function self:SetWatermark(text)
        if self._watermark then self._watermark:Destroy() end
        local wm = new("TextLabel",{BackgroundColor3=self.Theme.Section,TextColor3=self.Theme.Text,Font=Enum.Font.GothamSemibold,TextSize=13,Text="  "..tostring(text).."  ",AutomaticSize=Enum.AutomaticSize.XY,Size=UDim2.fromOffset(0,26),Position=UDim2.new(0,12,0,12),Parent=gui})
        corner(wm,6); stroke(wm,self.Theme.Outline)
        self._watermark = wm
        return wm
    end

    function self:SetConfigFolder(name) self.ConfigFolder = name; ensureFolder(name) end
    function self:SaveConfig(name)
        name = name or "default"
        local folder = self.ConfigFolder or "Aero"
        ensureFolder(folder)
        local payload = {Flags={}, Meta={SavedAt=os.time(), Game=game.PlaceId, Version=self.Version}}
        for k,v in pairs(self.Flags) do payload.Flags[k]=serializeValue(v) end
        if writefile then writefile(folder.."/"..name..".json", HttpService:JSONEncode(payload)); self:Notify({Title="Config",Description="Saved '"..name.."'",Time=2}); return true end
        return false, "filesystem unavailable"
    end
    function self:LoadConfig(name)
        name = name or "default"
        local folder = self.ConfigFolder or "Aero"
        local path = folder.."/"..name..".json"
        if not (isfile and isfile(path)) then return false, "not found" end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if not ok or type(data)~="table" then return false, "decode failed" end
        local flags = data.Flags or data
        for k, opt in pairs(self.Options) do
            local v = flags[k]
            if v ~= nil then
                local dv = deserializeValue(v)
                if opt.Type=="ColorPicker" and type(dv)=="table" and dv.__type=="Color3" then dv = Color3.fromRGB(dv.R,dv.G,dv.B) end
                pcall(function() opt:SetValue(dv, true) end)
                local t = flags[k.."_Transparency"]
                if t ~= nil and opt.SetTransparency then pcall(function() opt:SetTransparency(tonumber(t) or 0, false) end) end
            end
        end
        self:Notify({Title="Config",Description="Loaded '"..name.."'",Time=2})
        return true
    end
    function self:DeleteConfig(name)
        name = name or "default"; local folder=self.ConfigFolder or "Aero"; local path=folder.."/"..name..".json"
        if delfile and isfile and isfile(path) then delfile(path); self:Notify({Title="Config",Description="Deleted '"..name.."'",Time=2}); return true end
        return false, "not found"
    end
    function self:GetConfigList()
        local folder=self.ConfigFolder or "Aero"; local out={}
        if listfiles and isfolder and isfolder(folder) then
            for _,f in ipairs(listfiles(folder)) do local n=f:match("([^/\\]+)%.json$"); if n then table.insert(out,n) end end
        end
        table.sort(out)
        return out
    end
    function self:BuildConfigSection(tab)
        local group = tab:AddRightGroupbox("Configuration")
        local nameBox = group:AddTextbox("ConfigName", {Text="Config name", Default="default", Placeholder="default"})
        local list = group:AddDropdown("ConfigList", {Text="Configs", Values=self:GetConfigList()})
        group:AddButton("Refresh", {Func=function() list:SetValues(self:GetConfigList()) end})
        group:AddButton("Save", {Func=function() local n=Library.Flags.ConfigName or "default"; self:SaveConfig(n); list:SetValues(self:GetConfigList()) end})
        group:AddButton("Load", {Func=function() local n=Library.Flags.ConfigList or Library.Flags.ConfigName or "default"; self:LoadConfig(n) end})
        group:AddButton("Delete", {Func=function() local n=Library.Flags.ConfigList or Library.Flags.ConfigName or "default"; self:DeleteConfig(n); list:SetValues(self:GetConfigList()) end})
        group:AddLabel("Folder: "..(self.ConfigFolder or "Aero"), true)
        return group
    end

    function self:BuildThemeSection(tab)
        local group = tab:AddLeftGroupbox("Theme")
        local themeNames = {}
        for k,_ in pairs(self.Themes) do table.insert(themeNames,k) end
        table.sort(themeNames)
        group:AddDropdown("ThemeSelect", {Text="Theme", Values=themeNames, Default=self.ThemeName, Callback=function(v)
            if type(v)=="string" then self:SetTheme(v); self:Notify({Title="Theme",Description="Theme set to "..v.." (reopen UI for full effect)", Time=3}) end
        end})
        group:AddLabel("Accent color (live for new elements):", true)
        group:AddSlider("AccentR",{Text="Accent R",Min=0,Max=255,Default=math.floor(self.Theme.Accent.R*255),Rounding=0,Callback=function(v) self.Theme.Accent=Color3.fromRGB(v,math.floor(self.Theme.Accent.G*255),math.floor(self.Theme.Accent.B*255)) end})
        group:AddSlider("AccentG",{Text="Accent G",Min=0,Max=255,Default=math.floor(self.Theme.Accent.G*255),Rounding=0,Callback=function(v) self.Theme.Accent=Color3.fromRGB(math.floor(self.Theme.Accent.R*255),v,math.floor(self.Theme.Accent.B*255)) end})
        group:AddSlider("AccentB",{Text="Accent B",Min=0,Max=255,Default=math.floor(self.Theme.Accent.B*255),Rounding=0,Callback=function(v) self.Theme.Accent=Color3.fromRGB(math.floor(self.Theme.Accent.R*255),math.floor(self.Theme.Accent.G*255),v) end})
        return group
    end

    function self:OnUnload(cb) self._unloadCallbacks = self._unloadCallbacks or {}; table.insert(self._unloadCallbacks, cb) end
    function self:Unload()
        for _,cb in ipairs(self._unloadCallbacks or {}) do safe(cb) end
        for _,c in ipairs(self._connections) do pcall(function() c:Disconnect() end) end
        if self._gui then self._gui:Destroy() end
        self.Unloaded = true
    end
    self.Destroy = self.Unload
    function self:Toggle(v)
        if not self._gui then return end
        if v == nil then self._gui.Enabled = not self._gui.Enabled else self._gui.Enabled = not not v end
    end

    self._window = window

    -- expose common methods on the returned window table too
    window.SetWatermark = function(_, ...) return self:SetWatermark(...) end
    window.SetConfigFolder = function(_, ...) return self:SetConfigFolder(...) end
    window.SaveConfig = function(_, ...) return self:SaveConfig(...) end
    window.LoadConfig = function(_, ...) return self:LoadConfig(...) end
    window.DeleteConfig = function(_, ...) return self:DeleteConfig(...) end
    window.GetConfigList = function(_, ...) return self:GetConfigList(...) end
    window.BuildConfigSection = function(_, ...) return self:BuildConfigSection(...) end
    window.BuildThemeSection = function(_, ...) return self:BuildThemeSection(...) end
    window.Notify = function(_, ...) return self:Notify(...) end
    window.OnUnload = function(_, ...) return self:OnUnload(...) end
    window.Unload = function(_, ...) return self:Unload(...) end
    window.Toggle = function(_, ...) return self:Toggle(...) end
    window.Destroy = window.Unload

    return window
end

return Library
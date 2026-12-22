-- Aero UI Library (v3) - single-file, executor-friendly, Linoria/Obsidian-style API
-- Author: Aero | Dark, polished, feature-rich UI library for Roblox

local Library = {
    Version = "3.0.0",
    Flags = {},
    Options = {},
    Font = Enum.Font.Gotham,
    FontBold = Enum.Font.GothamBold,
    FontMono = Enum.Font.Code,
    ThemeName = "Mono",
    Theme = {},
    Themes = {},
    Fonts = {
        Gotham = {Body=Enum.Font.Gotham, Bold=Enum.Font.GothamBold, Mono=Enum.Font.Code},
        GothamMedium = {Body=Enum.Font.GothamMedium, Bold=Enum.Font.GothamBold, Mono=Enum.Font.Code},
        Arial = {Body=Enum.Font.Arial, Bold=Enum.Font.ArialBold, Mono=Enum.Font.Code},
        Ubuntu = {Body=Enum.Font.Ubuntu, Bold=Enum.Font.Ubuntu, Mono=Enum.Font.Code},
        SourceSans = {Body=Enum.Font.SourceSans, Bold=Enum.Font.SourceSansBold, Mono=Enum.Font.Code},
    },
    ConfigFolder = "Aero",
    ConfigExtension = ".json",
    Registry = {},
    _connections = {},
    _unloadCallbacks = {},
    _gui = nil,
    _window = nil,
    _notifyHolder = nil,
    _tooltip = nil,
    _openDropdown = nil,
    _lastConfigFile = "_last.txt",
    _autoSave = false,
    _autoSaveDelay = 1,
    _autoSavePending = false,
    _safeMode = false,
    _refreshers = {},
    Gradient = { Accent = false, Window = false, Angle = 45 },
}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local function round(n, d) local m=10^(d or 0) return math.floor(n*m+0.5)/m end
local function clamp(n,a,b) return math.max(a, math.min(b,n)) end
local function safe(cb, ...) if type(cb)=="function" then local ok,err=pcall(cb,...) if not ok then warn("[AeroUI] callback:", err) end end end
local function connect(sig, fn) local c=sig:Connect(fn) table.insert(Library._connections,c) return c end

local function makeDraggable(handle, target)
	local dragging, dragInput, dragStart, startPos
	connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			dragInput = input
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	connect(handle.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	connect(UIS.InputChanged, function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local function isBright(c)
    return (c.R*0.299 + c.G*0.587 + c.B*0.114) > 0.6
end

local function fillTheme(t)
    local d = {
        Accent=Color3.fromRGB(235,235,235), Accent2=Color3.fromRGB(235,235,235), AccentDark=Color3.fromRGB(200,200,200),
        Background=Color3.fromRGB(10,10,10), Surface=Color3.fromRGB(16,16,16), Surface2=Color3.fromRGB(24,24,24),
        Section=Color3.fromRGB(16,16,16), SectionHeader=Color3.fromRGB(14,14,14),
        Element=Color3.fromRGB(24,24,24), ElementHover=Color3.fromRGB(32,32,32),
        Outline=Color3.fromRGB(42,42,42), Text=Color3.fromRGB(240,240,240), Muted=Color3.fromRGB(140,140,140),
        Danger=Color3.fromRGB(255,86,86), Success=Color3.fromRGB(92,214,146), Warning=Color3.fromRGB(255,190,90),
    }
    t = t or {}
    for k,v in pairs(d) do if t[k]==nil then t[k]=v end end
    t.Accent2 = t.Accent2 or t.Accent
    t.AccentDark = t.AccentDark or t.Accent
    t.ElementHover = t.ElementHover or t.Surface2
    t.SectionHeader = t.SectionHeader or t.Surface
    t.Field = t.Field or t.Element
    t.Track = t.Track or t.Element
    t.Divider = t.Divider or t.Outline
    t.TextBright = t.TextBright or t.Text
    t.SubText = t.SubText or t.Muted
    t.Knob = t.Knob or t.Text
    t.Check = isBright(t.Accent) and t.Background or Color3.new(1,1,1)
    return t
end

local function makeThemes()
    local T = {}
    -- Aero/Zero-inspired "Mono" (default): pure black & white
    T.Mono = fillTheme({Accent=Color3.fromRGB(235,235,235),Accent2=Color3.fromRGB(235,235,235),AccentDark=Color3.fromRGB(200,200,200),Background=Color3.fromRGB(10,10,10),Surface=Color3.fromRGB(16,16,16),Surface2=Color3.fromRGB(24,24,24),Section=Color3.fromRGB(16,16,16),SectionHeader=Color3.fromRGB(14,14,14),Element=Color3.fromRGB(24,24,24),ElementHover=Color3.fromRGB(32,32,32),Outline=Color3.fromRGB(42,42,42),Text=Color3.fromRGB(240,240,240),Muted=Color3.fromRGB(140,140,140)})
    T.Dark = fillTheme({Accent=Color3.fromRGB(112,140,255),Accent2=Color3.fromRGB(150,170,255),AccentDark=Color3.fromRGB(86,110,220),Background=Color3.fromRGB(10,11,15),Surface=Color3.fromRGB(18,20,26),Surface2=Color3.fromRGB(26,29,38),Section=Color3.fromRGB(22,24,31),SectionHeader=Color3.fromRGB(16,18,24),Element=Color3.fromRGB(16,18,24),ElementHover=Color3.fromRGB(32,36,46),Outline=Color3.fromRGB(42,46,58),Text=Color3.fromRGB(236,238,244),Muted=Color3.fromRGB(136,144,162)})
    T.Midnight = fillTheme({Accent=Color3.fromRGB(130,160,255),Accent2=Color3.fromRGB(170,190,255),AccentDark=Color3.fromRGB(90,120,220),Background=Color3.fromRGB(6,8,14),Surface=Color3.fromRGB(12,14,22),Surface2=Color3.fromRGB(20,24,36),Section=Color3.fromRGB(16,18,28),SectionHeader=Color3.fromRGB(10,12,20),Element=Color3.fromRGB(12,14,22),ElementHover=Color3.fromRGB(28,34,50),Outline=Color3.fromRGB(36,42,60),Text=Color3.fromRGB(232,236,246),Muted=Color3.fromRGB(120,130,155)})
    T.Aero = fillTheme({Accent=Color3.fromRGB(110,255,190),Accent2=Color3.fromRGB(120,210,255),AccentDark=Color3.fromRGB(70,210,150),Background=Color3.fromRGB(8,10,10),Surface=Color3.fromRGB(13,16,16),Surface2=Color3.fromRGB(20,25,24),Section=Color3.fromRGB(16,20,20),SectionHeader=Color3.fromRGB(12,15,15),Element=Color3.fromRGB(13,16,16),ElementHover=Color3.fromRGB(28,36,34),Outline=Color3.fromRGB(36,46,44),Text=Color3.fromRGB(236,244,242),Muted=Color3.fromRGB(128,148,142)})
    T.Ocean = fillTheme({Accent=Color3.fromRGB(80,170,255),Accent2=Color3.fromRGB(120,210,255),AccentDark=Color3.fromRGB(50,130,220),Background=Color3.fromRGB(8,12,18),Surface=Color3.fromRGB(14,20,28),Surface2=Color3.fromRGB(20,30,42),Section=Color3.fromRGB(16,24,34),SectionHeader=Color3.fromRGB(12,18,26),Element=Color3.fromRGB(12,18,26),ElementHover=Color3.fromRGB(26,40,58),Outline=Color3.fromRGB(40,60,82),Text=Color3.fromRGB(228,238,248),Muted=Color3.fromRGB(130,150,175)})
    T.Amethyst = fillTheme({Accent=Color3.fromRGB(165,115,255),Accent2=Color3.fromRGB(210,140,255),AccentDark=Color3.fromRGB(130,85,225),Background=Color3.fromRGB(12,10,18),Surface=Color3.fromRGB(20,18,30),Surface2=Color3.fromRGB(30,26,42),Section=Color3.fromRGB(24,22,36),SectionHeader=Color3.fromRGB(16,14,26),Element=Color3.fromRGB(16,14,24),ElementHover=Color3.fromRGB(38,32,54),Outline=Color3.fromRGB(54,48,74),Text=Color3.fromRGB(238,234,246),Muted=Color3.fromRGB(150,140,170)})
    T.Rose = fillTheme({Accent=Color3.fromRGB(255,120,150),Accent2=Color3.fromRGB(255,160,180),AccentDark=Color3.fromRGB(220,85,120),Background=Color3.fromRGB(14,10,12),Surface=Color3.fromRGB(24,18,22),Surface2=Color3.fromRGB(36,26,32),Section=Color3.fromRGB(28,20,24),SectionHeader=Color3.fromRGB(20,14,18),Element=Color3.fromRGB(20,16,18),ElementHover=Color3.fromRGB(46,32,38),Outline=Color3.fromRGB(70,48,56),Text=Color3.fromRGB(246,234,238),Muted=Color3.fromRGB(170,140,150)})
    T.Emerald = fillTheme({Accent=Color3.fromRGB(80,210,150),Accent2=Color3.fromRGB(120,230,170),AccentDark=Color3.fromRGB(55,170,120),Background=Color3.fromRGB(8,12,11),Surface=Color3.fromRGB(14,20,18),Surface2=Color3.fromRGB(20,30,26),Section=Color3.fromRGB(16,24,21),SectionHeader=Color3.fromRGB(12,18,16),Element=Color3.fromRGB(12,18,16),ElementHover=Color3.fromRGB(26,42,36),Outline=Color3.fromRGB(40,66,56),Text=Color3.fromRGB(228,242,236),Muted=Color3.fromRGB(130,160,148)})
    T.Paper = fillTheme({Accent=Color3.fromRGB(30,30,30),Accent2=Color3.fromRGB(60,60,60),AccentDark=Color3.fromRGB(20,20,20),Background=Color3.fromRGB(244,244,247),Surface=Color3.fromRGB(255,255,255),Surface2=Color3.fromRGB(236,236,241),Section=Color3.fromRGB(250,250,252),SectionHeader=Color3.fromRGB(244,244,247),Element=Color3.fromRGB(238,238,242),ElementHover=Color3.fromRGB(228,228,234),Outline=Color3.fromRGB(216,216,224),Text=Color3.fromRGB(26,26,30),Muted=Color3.fromRGB(118,118,130)})
    return T
end
Library.Themes = makeThemes()
Library.Theme = Library.Themes.Mono

local function new(class, props, children)
    local inst = Instance.new(class)
    for k,v in pairs(props or {}) do if k ~= "Parent" then inst[k] = v end end
    for _,ch in ipairs(children or {}) do ch.Parent = inst end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end
local function corner(p,r) return new("UICorner",{CornerRadius=UDim.new(0,r or 6), Parent=p}) end
local function stroke(p,c,t,trans) return new("UIStroke",{Color=c or Library.Theme.Outline,Thickness=t or 1,Transparency=trans or 0,Parent=p}) end
local function pad(p,t,r,b,l) return new("UIPadding",{PaddingTop=UDim.new(0,t or 0),PaddingRight=UDim.new(0,r or 0),PaddingBottom=UDim.new(0,b or 0),PaddingLeft=UDim.new(0,l or 0),Parent=p}) end
local function vlist(p, spacing) return new("UIListLayout",{Parent=p,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,spacing or 6)}) end
local function tween(obj, props, t) local tw=TweenService:Create(obj,TweenInfo.new(t or 0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props) tw:Play() return tw end
local function fontBody() return Library.Font end
local function fontBold() return Library.FontBold end
local function contrastColor(bg)
    local lum = (bg.R * 0.299 + bg.G * 0.587 + bg.B * 0.114)
    return lum > 0.6 and Color3.fromRGB(20,20,24) or Color3.fromRGB(245,245,248)
end

local function getParentGui()
    if gethui then local ok,res=pcall(gethui) if ok and res then return res end end
    local ok = pcall(function() return CoreGui.Name end)
    if ok then return CoreGui end
    return LP:WaitForChild("PlayerGui")
end
local function hasFS() return type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function" end
local function ensureFolder(path) if type(isfolder)=="function" and type(makefolder)=="function" and not isfolder(path) then pcall(makefolder, path) end end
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
        local enumName = v.EnumType and (v.EnumType:match("Enum%.(.+)") or v.EnumType)
        local ok,enumObj = pcall(function() return Enum[enumName][v.Name] end)
        if ok then return enumObj end
    end
    return v
end

function Library:SetFont(nameOrTable)
    if type(nameOrTable) == "string" then
        local f = self.Fonts[nameOrTable]
        if f then self.FontName=nameOrTable; self.Font=f.Body; self.FontBold=f.Bold; self.FontMono=f.Mono end
    elseif type(nameOrTable)=="table" then
        self.Font = nameOrTable.Body or self.Font; self.FontBold = nameOrTable.Bold or self.FontBold; self.FontMono = nameOrTable.Mono or self.FontMono
    end
    if self._gui then
        for _,d in ipairs(self._gui:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                local f=d.Font
                if f==Enum.Font.GothamBold or f==Enum.Font.GothamSemibold or f==Enum.Font.ArialBold or f==Enum.Font.SourceSansBold or f==Enum.Font.Ubuntu then d.Font=self.FontBold
                elseif f==Enum.Font.Code then d.Font=self.FontMono
                else d.Font=self.Font end
            end
        end
    end
end
function Library:_applyTheme(nameOrTable) if type(nameOrTable)=="string" then self.ThemeName=nameOrTable end return self:SetTheme(nameOrTable) end
function Library:SetTheme(nameOrTable)
    if type(nameOrTable) == "string" then self.ThemeName = nameOrTable end
    local t = type(nameOrTable)=="string" and self.Themes[nameOrTable] or nameOrTable
    if type(t) == "table" then for k,v in pairs(t) do self.Theme[k]=v end end
    fillTheme(self.Theme)
    if self._gui and self._gui:FindFirstChild("Main") then
        local main=self._gui.Main; main.BackgroundColor3=self.Theme.Background
        local st=main:FindFirstChildOfClass("UIStroke"); if st then st.Color=self.Theme.Outline end
    end
    return self.Theme
end
function Library:AddTheme(name, themeTable) self.Themes[name]=fillTheme(themeTable or {}); return self.Themes[name] end

-- notifications
Library.NotifyConfig = {Position="BottomRight", Max=6, DefaultTime=3}
function Library:_ensureNotifyHolder()
    if self._notifyHolder and self._notifyHolder.Parent then return self._notifyHolder end
    if not self._gui then return nil end
    local pos = self.NotifyConfig.Position or "BottomRight"
    local anchor, position
    if pos=="TopRight" then anchor,position = Vector2.new(1,0), UDim2.new(1,-18,0,18)
    elseif pos=="TopLeft" then anchor,position = Vector2.new(0,0), UDim2.new(0,18,0,18)
    elseif pos=="BottomLeft" then anchor,position = Vector2.new(0,1), UDim2.new(0,18,1,-18)
    else anchor,position = Vector2.new(1,1), UDim2.new(1,-18,1,-18) end
    local holder = new("Frame",{Name="Notifications",BackgroundTransparency=1,AnchorPoint=anchor,Position=position,Size=UDim2.fromOffset(320,420),Parent=self._gui})
    local lay = vlist(holder,8); if pos:find("Bottom") then lay.VerticalAlignment = Enum.VerticalAlignment.Bottom end
    self._notifyHolder = holder; return holder
end
function Library:Notify(opts)
    opts = opts or {}
    local title = opts.Title or "Notice"
    local desc = opts.Description or opts.Text or ""
    local timeSec = opts.Time or self.NotifyConfig.DefaultTime or 3
    local kind = opts.Type or "info"
    local holder = self:_ensureNotifyHolder(); if not holder then return end
    local cards = {}
    for _,c in ipairs(holder:GetChildren()) do if c:IsA("Frame") then table.insert(cards,c) end end
    if #cards >= (self.NotifyConfig.Max or 6) then local oldest=cards[1]; if oldest then pcall(function() oldest:Destroy() end) end end
    local accent = self.Theme.Accent
    if kind=="success" then accent=self.Theme.Success elseif kind=="warn" or kind=="warning" then accent=self.Theme.Warning elseif kind=="error" then accent=self.Theme.Danger end
    local card = new("Frame",{BackgroundColor3=self.Theme.Surface,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,ClipsDescendants=true,Parent=holder})
    corner(card,10); stroke(card,self.Theme.Outline)
    local bar = new("Frame",{BackgroundColor3=accent,Size=UDim2.new(0,3,1,0),Parent=card}); corner(bar,10)
    local content = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,-14,0,0),AutomaticSize=Enum.AutomaticSize.Y,Position=UDim2.new(0,12,0,0),Parent=card})
    pad(content,10,10,10,10); vlist(content,4)
    local tLabel = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,18),Font=fontBold(),TextSize=14,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Text,Text=title,LayoutOrder=1,Parent=content})
    local dLabel = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Font=fontBody(),TextSize=12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Muted,Text=desc,LayoutOrder=2,Parent=content})
    card.BackgroundTransparency=1; tLabel.TextTransparency=1; dLabel.TextTransparency=1; bar.BackgroundTransparency=1
    tween(card,{BackgroundTransparency=0},0.2); tween(tLabel,{TextTransparency=0},0.2); tween(dLabel,{TextTransparency=0},0.2); tween(bar,{BackgroundTransparency=0},0.2)
    task.delay(timeSec,function() if not card.Parent then return end tween(card,{BackgroundTransparency=1},0.25); tween(tLabel,{TextTransparency=1},0.25); tween(dLabel,{TextTransparency=1},0.25); tween(bar,{BackgroundTransparency=1},0.25); task.delay(0.3,function() if card and card.Parent then card:Destroy() end end) end)
    return card
end

-- config
function Library:SetConfigFolder(name) self.ConfigFolder=tostring(name); ensureFolder(self.ConfigFolder) end
function Library:SaveConfig(name)
    name = name or "default"; local folder=self.ConfigFolder or "Aero"; ensureFolder(folder)
    local payload = {Flags={}, Meta={SavedAt=os.time(), Game=game.PlaceId, Version=self.Version, Theme=self.ThemeName, Font=self.FontName}}
    for k,v in pairs(self.Flags) do payload.Flags[k]=serializeValue(v) end
    if writefile then
        local ok,err = pcall(function() writefile(folder.."/"..name..self.ConfigExtension, HttpService:JSONEncode(payload)) end)
        if ok then self:Notify({Title="Config",Description="Saved '"..name.."'",Time=2,Type="success"}); pcall(function() writefile(lastCfgPath(), name) end); return true end
        return false, err
    end
    return false, "filesystem unavailable"
end
function Library:LoadConfig(name)
    name = name or "default"; local folder=self.ConfigFolder or "Aero"; local path = folder.."/"..name..self.ConfigExtension
    if not (isfile and isfile(path)) then return false, "not found" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok or type(data)~="table" then return false, "decode failed" end
    local flags = data.Flags or {}
    for flag, raw in pairs(flags) do
        local val = deserializeValue(raw)
        local opt = self.Options[flag]
        if opt and opt.SetValue then local ok2=pcall(function() opt:SetValue(val, true) end) if not ok2 then self.Flags[flag]=val end
        else self.Flags[flag] = val end
    end
    if type(data.Meta)=="table" then self._lastConfigMeta=data.Meta end
    pcall(function() if writefile then writefile(lastCfgPath(), name) end end)
    self:Notify({Title="Config",Description="Loaded '"..name.."'",Time=2,Type="success"}); return true
end
function Library:DeleteConfig(name)
    name=name or "default"; local path=(self.ConfigFolder or "Aero").."/"..name..self.ConfigExtension
    if isfile and isfile(path) and delfile then pcall(delfile,path); self:Notify({Title="Config",Description="Deleted '"..name.."'",Time=2,Type="warn"}); return true end
    return false
end
function Library:GetConfigList()
    local folder=self.ConfigFolder or "Aero"; local out={}
    if listfiles and isfolder and isfolder(folder) then
        for _,f in ipairs(listfiles(folder)) do local n=f:match("([^/\\]+)%.json$"); if n and n~="_last" then table.insert(out,n) end end
    end
    table.sort(out); return out
end
function Library:ExportConfig()
    local payload={Flags={}, Meta={SavedAt=os.time(),Game=game.PlaceId,Version=self.Version,Theme=self.ThemeName,Font=self.FontName}}
    for k,v in pairs(self.Flags) do payload.Flags[k]=serializeValue(v) end
    return HttpService:JSONEncode(payload)
end
function Library:ImportConfig(jsonStr)
    local ok,data = pcall(function() return HttpService:JSONDecode(jsonStr) end)
    if not ok or type(data)~="table" then return false,"invalid json" end
    local flags=data.Flags or {}
    for flag,raw in pairs(flags) do local val=deserializeValue(raw); local opt=self.Options[flag]; if opt and opt.SetValue then pcall(function() opt:SetValue(val,true) end) else self.Flags[flag]=val end end
    self:Notify({Title="Config",Description="Config imported",Time=2,Type="success"}); return true
end
function Library:SetAutoSave(enabled, delay) self._autoSave=not not enabled; self._autoSaveDelay=delay or self._autoSaveDelay end
function Library:_markDirty()
    if not self._autoSave or self._autoSavePending then return end
    self._autoSavePending=true
    task.delay(self._autoSaveDelay or 1, function() self._autoSavePending=false; pcall(function() self:SaveConfig(self._lastAutoSaveName or "autosave") end) end)
end
function Library:SetWatermark(text)
    local w=self._window; if w and w.SetWatermark then return w:SetWatermark(text) end
    if not self._gui then return end
    if self._watermark then self._watermark:Destroy() end
    local wm = new("TextLabel",{Name="Watermark",BackgroundColor3=self.Theme.Section,TextColor3=self.Theme.Text,Font=fontBold(),TextSize=13,Text="  "..tostring(text).."  ",AutomaticSize=Enum.AutomaticSize.XY,Size=UDim2.fromOffset(0,26),Position=UDim2.new(0,12,0,12),Parent=self._gui})
    corner(wm,6); stroke(wm,self.Theme.Outline); self._watermark=wm; return wm
end
function Library:OnUnload(cb) local w=self._window; if w and w.OnUnload then return w:OnUnload(cb) end self._unloadCallbacks=self._unloadCallbacks or {}; table.insert(self._unloadCallbacks,cb) end
function Library:Unload()
    if self.Unloaded then return end
    self.Unloaded = true
    local cbs = self._unloadCallbacks or {}
    for _,cb in ipairs(cbs) do safe(cb) end
    for _,c in ipairs(self._connections or {}) do pcall(function() c:Disconnect() end) end
    if self._gui then pcall(function() self._gui:Destroy() end) end
    self._connections = {}
    self._unloadCallbacks = {}
    self._refreshers = {}
    self._openDropdown = nil
    self._tooltip = nil
    self._notifyHolder = nil
    self._window = nil
    self._gui = nil
    self.Options = {}
    self.Flags = {}
    self.Registry = {}
end
Library.Destroy = Library.Unload
function Library:Toggle(v)
    local w=self._window
    if w and w.Main then
        if v==nil then w.Main.Visible = not w.Main.Visible else w.Main.Visible = not not v end
        return
    end
    if not self._gui then return end
    if v==nil then self._gui.Enabled=not self._gui.Enabled else self._gui.Enabled=not not v end
end

-- tooltip
local function ensureTooltip(gui)
    if Library._tooltip and Library._tooltip.Parent then return Library._tooltip end
    local tip = new("Frame",{Name="Tooltip",BackgroundColor3=Library.Theme.Element,Size=UDim2.fromOffset(260,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=false,ZIndex=100,Parent=gui})
    corner(tip,8); stroke(tip,Library.Theme.Accent); pad(tip,10,10,10,10)
    local lbl = new("TextLabel",{Name="Text",BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,Font=fontBody(),TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Library.Theme.Text,ZIndex=101,Parent=tip})
    Library._tooltip = tip
    return tip
end
local function attachTooltip(gui, target, textProvider, delay)
    if not gui then return {Show=function() end, Hide=function() end} end
    local tip = ensureTooltip(gui)
    local hovering=false
    local function show()
        local txt = type(textProvider)=="function" and textProvider() or textProvider
        if not txt or txt == "" then return end
        tip.Text.Text = txt; tip.Visible = true
        local m = UIS:GetMouseLocation(); tip.Position = UDim2.fromOffset(m.X + 14, m.Y - 20)
    end
    local function hide() hovering=false; if tip then tip.Visible=false end end
    connect(target.MouseEnter, function() hovering=true; local d=delay or 0.25; task.delay(d,function() if hovering then show() end end) end)
    connect(target.MouseLeave, hide)
    connect(target.MouseMoved, function() if tip.Visible then local m=UIS:GetMouseLocation(); tip.Position=UDim2.fromOffset(m.X+14,m.Y-20) end end)
    return {Show=show,Hide=hide}
end

-- option base
local function registerOption(opt)
    table.insert(Library.Registry, opt)
    local key = opt.Flag or opt.Idx
    if key then
        if Library.Options[key] then warn("[AeroUI] duplicate option flag:", key) end
        Library.Options[key] = opt
    end
end
local function makeOptionBase(kind, opts)
    opts = opts or {}
    local opt = {Type=kind, Text=opts.Text or opts.Name or opts.Title or kind, Flag=opts.Flag, Callback=opts.Callback or opts.Func, Callbacks={}, _connections={}, _row=nil, _visible=true, _disabled=false, _search=opts.SearchText}
    if opts.Flag then Library.Flags[opts.Flag] = opts.Default end
    function opt:OnChanged(fn) table.insert(self.Callbacks, fn) return fn end
    function opt:Fire(...) if self.Callback then safe(self.Callback, ...) end for _,cb in ipairs(self.Callbacks) do safe(cb, ...) end if Library._autoSave then Library:_markDirty() end end
    function opt:SetVisible(v) self._visible=not not v; if self._row then self._row.Visible=self._visible end end
    function opt:SetDisabled(v) self._disabled=not not v; if self._setters and self._setters.Disabled then self._setters.Disabled(v) end end
    function opt:Destroy() if self._row then self._row:Destroy() end end
    opt._setters = {}
    registerOption(opt)
    return opt
end

local function makeRow(parent, height)
    local row = new("Frame",{BackgroundColor3=Library.Theme.Element,Size=UDim2.new(1,0,0,height or 36),Parent=parent})
    corner(row,6); stroke(row,Library.Theme.Outline)
    pad(row,6,10,6,10)
    return row
end
local function mkLabel(parent, text, size, bold, color)
    return new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,size+4),Font=bold and fontBold() or fontBody(),TextSize=size or 13,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=color or Library.Theme.Text,Text=text or "",Parent=parent})
end
local function addHover(btn, normal, hover)
    connect(btn.MouseEnter,function() tween(btn,{BackgroundColor3=hover},0.12) end)
    connect(btn.MouseLeave,function() tween(btn,{BackgroundColor3=normal},0.12) end)
end
local function matchesSearch(text, q)
    if not q or q=="" then return true end
    return tostring(text or ""):lower():find(q:lower(),1,true) ~= nil
end

-- components
local function createLabel(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("Label", {Text=opts.Text, Save=false})
    local row = makeRow(parent, 28); opt._row=row
    local lbl = mkLabel(row, opts.Text or "Label", 13, false, Library.Theme.Text); lbl.Size=UDim2.new(1,0,1,0); lbl.TextYAlignment=Enum.TextYAlignment.Center
    function opt:SetText(t) lbl.Text=t end
    opt._searchText = opts.Text
    opt.RefreshTheme = function() lbl.TextColor3 = Library.Theme.Text end
    table.insert(Library._refreshers, opt.RefreshTheme)
    return opt,row
end

local function createParagraph(parent, opts)
    opts = opts or {}
    local row = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=parent})
    corner(row,6); local st = stroke(row,Library.Theme.Outline); pad(row,8,10,8,10)
    local lay=vlist(row,4)
    local title = mkLabel(row, opts.Title or "Paragraph", 14, true, Library.Theme.Text); title.LayoutOrder=1
    local desc = mkLabel(row, opts.Desc or opts.Description or "", 12, false, Library.Theme.Muted); desc.LayoutOrder=2; desc.AutomaticSize=Enum.AutomaticSize.Y; desc.Size=UDim2.new(1,0,0,0); desc.TextWrapped=true
    local opt = makeOptionBase("Paragraph",{Text=opts.Title, Save=false}); opt._row=row
    function opt:SetTitle(t) title.Text=t end
    function opt:SetDesc(t) desc.Text=t end
    opt._searchText = (opts.Title or "").." "..(opts.Desc or opts.Description or "")
    opt.RefreshTheme = function()
        local t = Library.Theme
        row.BackgroundColor3 = t.Surface2
        st.Color = t.Outline
        title.TextColor3 = t.Text
        desc.TextColor3 = t.Muted
    end
    table.insert(Library._refreshers, opt.RefreshTheme)
    return opt, row
end

local function createDivider(parent)
    local f = new("Frame",{BackgroundColor3=Library.Theme.Outline,Size=UDim2.new(1,0,0,1),Parent=parent})
    local opt = makeOptionBase("Divider",{Save=false}); opt._row=f; opt._searchText=""
    opt.RefreshTheme = function() f.BackgroundColor3 = Library.Theme.Outline end
    table.insert(Library._refreshers, opt.RefreshTheme)
    return opt,f
end

local function createButton(parent, opts)
    opts = opts or {}
    local row = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,36),Parent=parent})
    local function makeOne(text, cb, risky, variant, doubleClick, order, widthScale, posScale)
        local bg = Library.Theme.Accent; local fg = contrastColor(bg)
        if risky or variant=="danger" then bg=Library.Theme.Surface2; fg=Library.Theme.Danger
        elseif variant=="secondary" then bg=Library.Theme.Surface2; fg=Library.Theme.Text
        elseif variant=="ghost" then bg=Library.Theme.Element; fg=Library.Theme.Text end
        local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=bg,Size=UDim2.new(widthScale or 1, 0, 1, 0),Position=UDim2.new(posScale or 0,0,0,0),Font=fontBold(),TextSize=13,TextColor3=fg,Text=text or "Button",LayoutOrder=order or 1,Parent=row})
        corner(btn,6); stroke(btn, (risky or variant=="danger") and Library.Theme.Danger or Library.Theme.Outline)
        local base=btn.BackgroundColor3
        local hoverBg = (risky or variant=="danger") and Color3.fromRGB(50,28,30) or Library.Theme.AccentDark
        addHover(btn, base, hoverBg)
        local waiting=false; local busy=false
        local function run() if busy then return end busy=true; local old=btn.Text; if opts.LoadingText then btn.Text=opts.LoadingText end local r=cb and cb() ; if r==false then end; busy=false; btn.Text=old end
        connect(btn.MouseButton1Click, function()
            if busy then return end
            if doubleClick then
                if waiting then waiting=false; btn.Text=text; run()
                else waiting=true; btn.Text="Confirm?"; task.delay(1.6,function() if waiting then waiting=false; btn.Text=text end end) end
            else run() end
        end)
        return btn
    end
    local opt = makeOptionBase("Button",{Text=opts.Text or opts.Name, Save=false}); opt._row=row; opt._searchText=opts.Text or opts.Name
    if opts.DoubleClick and type(opts.Buttons)=="table" then
        local b1=opts.Buttons[1] or {}; local b2=opts.Buttons[2] or {}
        opt.Button1 = makeOne(b1.Text or "A", b1.Func or b1.Callback, b1.Risky, b1.Variant, b1.DoubleClick,1,0.485,0)
        opt.Button2 = makeOne(b2.Text or "B", b2.Func or b2.Callback, b2.Risky, b2.Variant, b2.DoubleClick,2,0.485,0.515)
    else
        opt.Button = makeOne(opts.Text or opts.Name or "Button", opts.Func or opts.Callback, opts.Risky or opts.DoubleClick, opts.Variant, opts.DoubleClick,1,1,0)
    end
    function opt:SetText(t) if opt.Button then opt.Button.Text=t end end
    function opt:SetLoading(v) if opt.Button then opt.Button.Text = v and (opts.LoadingText or "Loading...") or (opts.Text or opts.Name or "Button") end end
    local function styleBtn(btn, variant, risky)
        if not btn then return end
        local bg = Library.Theme.Accent; local fg = contrastColor(bg)
        if risky or variant=="danger" then bg=Library.Theme.Surface2; fg=Library.Theme.Danger
        elseif variant=="secondary" then bg=Library.Theme.Surface2; fg=Library.Theme.Text
        elseif variant=="ghost" then bg=Library.Theme.Element; fg=Library.Theme.Text end
        btn.BackgroundColor3 = bg; btn.TextColor3 = fg
        local st = btn:FindFirstChildOfClass("UIStroke"); if st then st.Color = (risky or variant=="danger") and Library.Theme.Danger or Library.Theme.Outline end
    end
    opt._refreshVisual = function(_theme)
        if opt.Button then styleBtn(opt.Button, opts.Variant, opts.Risky or opts.DoubleClick) end
        if opt.Button1 then local b1=opts.Buttons and opts.Buttons[1] or {}; styleBtn(opt.Button1, b1.Variant, b1.Risky) end
        if opt.Button2 then local b2=opts.Buttons and opts.Buttons[2] or {}; styleBtn(opt.Button2, b2.Variant, b2.Risky) end
    end
    table.insert(Library._refreshers, function(theme) pcall(opt._refreshVisual, theme) end)
    return opt,row
end

local function createToggle(parent, opts, gui)
    opts = opts or {}
    local opt = makeOptionBase("Toggle", opts)
    local row = makeRow(parent, 38); opt._row=row
    if opts.Tooltip then attachTooltip(gui,row,opts.Tooltip) end
    local label = mkLabel(row, opts.Text or "Toggle", 13, false, Library.Theme.Text); label.Size=UDim2.new(1,-70,1,0)
    local desc
    if opts.Desc or opts.Description then
        row.Size = UDim2.new(1,0,0,54); label.Size=UDim2.new(1,-70,0,20)
        desc = mkLabel(row, opts.Desc or opts.Description, 11, false, Library.Theme.Muted); desc.Position=UDim2.new(0,0,0,22); desc.Size=UDim2.new(1,-70,0,24); desc.TextWrapped=true
    end
    local knob = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0,44,0,22),Position=UDim2.new(1,-44,0.5,-11),Text="",Parent=row})
    corner(knob,100); stroke(knob,Library.Theme.Outline)
    local dot = new("Frame",{BackgroundColor3=Library.Theme.Muted,Size=UDim2.new(0,16,0,16),Position=UDim2.new(0,3,0.5,-8),Parent=knob}); corner(dot,100)
    local sideBtn
    if opts.SideButton then
        sideBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0,24,0,24),Position=UDim2.new(1,-74,0.5,-12),Font=fontBold(),TextSize=12,TextColor3=Library.Theme.Muted,Text=opts.SideButton.Text or "⚙",Parent=row})
        corner(sideBtn,6); stroke(sideBtn,Library.Theme.Outline)
        addHover(sideBtn, Library.Theme.Surface2, Library.Theme.ElementHover)
        connect(sideBtn.MouseButton1Click,function() safe(opts.SideButton.Callback or opts.SideButton.Func) end)
    end
    local risky = opts.Risky
    local function render()
        local on = opt.Value
        local onDot = Library.Theme.Check or Color3.new(1,1,1)
        tween(knob,{BackgroundColor3= on and Library.Theme.Accent or Library.Theme.Surface2},0.15)
        tween(dot,{Position = on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8), BackgroundColor3 = on and onDot or Library.Theme.Muted},0.15)
        label.TextColor3 = (risky and on) and Library.Theme.Danger or Library.Theme.Text
    end
    function opt:SetValue(v, fire)
        self.Value = not not v
        Library.Flags[self.Flag]=self.Value
        render()
        if fire ~= false then self:Fire(self.Value) end
    end
    connect(knob.MouseButton1Click, function() if opt._disabled then return end opt:SetValue(not opt.Value) end)
    opt:SetValue(opts.Default and true or false, false)
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._searchText = (opts.Text or "").." "..(opts.Desc or opts.Description or "")
    opt._setters.Disabled = function(dis) row.BackgroundTransparency = dis and 0.35 or 0 end
    table.insert(Library._refreshers, function(theme)
        pcall(function()
            label.TextColor3 = (risky and opt.Value) and theme.Danger or theme.Text
            if desc then desc.TextColor3 = theme.Muted end
            knob.BackgroundColor3 = opt.Value and theme.Accent or theme.Surface2
            dot.BackgroundColor3 = opt.Value and (theme.Check or Color3.new(1,1,1)) or theme.Muted
            if sideBtn then sideBtn.BackgroundColor3 = theme.Surface2; sideBtn.TextColor3 = theme.Muted end
            local st = knob:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
        end)
    end)
    return opt, row
end

local function createSlider(parent, opts, gui)
    opts = opts or {}
    local opt = makeOptionBase("Slider", opts)
    local row = makeRow(parent, 54); row.Size=UDim2.new(1,0,0,54); opt._row=row
    if opts.Tooltip then attachTooltip(gui,row,opts.Tooltip) end
    local label = mkLabel(row, opts.Text or "Slider", 13, false, Library.Theme.Text); label.Size=UDim2.new(1,-90,0,20)
    local valueBox = new("TextBox",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0,72,0,20),Position=UDim2.new(1,-72,0,0),Font=fontBold(),TextSize=12,TextColor3=Library.Theme.Accent,Text="0",ClearTextOnFocus=false,Parent=row})
    corner(valueBox,4); stroke(valueBox,Library.Theme.Outline)
    local bar = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,8),Position=UDim2.new(0,0,1,-12),Parent=row}); corner(bar,100)
    local fill = new("Frame",{BackgroundColor3=Library.Theme.Accent,Size=UDim2.new(0,0,1,0),Parent=bar}); corner(fill,100)
    local minV,maxV = opts.Min or 0, opts.Max or 100
    local rounding = opts.Rounding or 0
    local suffix,prefix = opts.Suffix or "", opts.Prefix or ""
    local function fmt(n) return prefix..tostring(n)..suffix end
    local function setValue(v, fire)
        v = clamp(round(tonumber(v) or minV, rounding), minV, maxV)
        opt.Value = v; Library.Flags[opt.Flag]=v
        local pct = (maxV==minV) and 0 or (v-minV)/(maxV-minV)
        fill.Size = UDim2.new(pct,0,1,0)
        valueBox.Text = fmt(v)
        if fire ~= false then opt:Fire(v) end
    end
    function opt:SetValue(v, fire) setValue(v, fire) end
    opt._searchText = opts.Text
    local dragging=false
    local function setFromInput(input)
        local rel = clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X,1), 0, 1)
        setValue(minV + (maxV-minV)*rel, true)
    end
    connect(bar.InputBegan,function(input) if opt._disabled then return end if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; setFromInput(input) end end)
    connect(UIS.InputChanged,function(input) if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then setFromInput(input) end end)
    connect(UIS.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
    connect(valueBox.FocusLost,function() local n=tonumber((valueBox.Text:gsub("[^%d%.-]",""))); if n then setValue(n,true) else valueBox.Text=fmt(opt.Value or minV) end end)
    setValue(opts.Default or minV, false)
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    table.insert(Library._refreshers, function(theme)
        pcall(function()
            label.TextColor3 = theme.Text
            valueBox.BackgroundColor3 = theme.Surface2; valueBox.TextColor3 = theme.Accent
            bar.BackgroundColor3 = theme.Element
            fill.BackgroundColor3 = theme.Accent
            local st = bar:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
            local st2 = valueBox:FindFirstChildOfClass("UIStroke"); if st2 then st2.Color = theme.Outline end
        end)
    end)
    return opt,row
end

local function createTextBox(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase(opts.Numeric and "NumberBox" or "TextBox", opts)
    local row = makeRow(parent, 38); opt._row=row
    local label = mkLabel(row, opts.Text or "TextBox", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.45,0,1,0)
    local box = new("TextBox",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0.55,-4,1,-6),Position=UDim2.new(0.45,4,0,3),Font=fontBody(),TextSize=12,TextColor3=Library.Theme.Text,Text=tostring(opts.Default or ""),PlaceholderText=opts.Placeholder or "",ClearTextOnFocus=opts.ClearTextOnFocus or false,TextXAlignment=Enum.TextXAlignment.Left,Parent=row})
    corner(box,6); stroke(box,Library.Theme.Outline); pad(box,0,8,0,8)
    local function setValue(v, fire)
        if opts.Numeric then local n=tonumber(v); if not n then box.Text=tostring(opt.Value or ""); return end v=n end
        if opts.MaxLength and type(v)=="string" then v=v:sub(1,opts.MaxLength) end
        opt.Value=v; Library.Flags[opt.Flag]=v; box.Text=tostring(v)
        if fire~=false then opt:Fire(v) end
    end
    function opt:SetValue(v,fire) setValue(v,fire) end
    connect(box.FocusLost,function(enter) if opts.EnterOnly and not enter then box.Text=tostring(opt.Value or ""); return end setValue(box.Text,true) end)
    setValue(opts.Default or (opts.Numeric and 0 or ""), false)
    if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._searchText = opts.Text
    table.insert(Library._refreshers, function(theme)
        pcall(function()
            label.TextColor3 = theme.Text
            box.BackgroundColor3 = theme.Surface2; box.TextColor3 = theme.Text; box.PlaceholderColor3 = theme.Muted
            local st = box:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
        end)
    end)
    return opt,row
end

local function createKeybind(parent, opts)
    opts = opts or {}
    local mode = opts.Mode or "Toggle" -- Toggle/Hold/Always
    local opt = makeOptionBase("Keybind", opts)
    opt.Mode=mode; opt.Active = (mode=="Always")
    local row = makeRow(parent, 38); opt._row=row
    local label = mkLabel(row, opts.Text or "Keybind", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.6,-4,1,0)
    local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0.4,-4,1,-6),Position=UDim2.new(0.6,4,0,3),Font=fontBold(),TextSize=12,TextColor3=Library.Theme.Accent,Text="None",Parent=row})
    corner(btn,6); stroke(btn,Library.Theme.Outline)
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
    local function display() btn.Text = listening and "..." or (keyName(opt.Value) .. (mode~="Toggle" and (" ["..mode.."]") or "")) end
    function opt:SetValue(v, fire) self.Value=v; Library.Flags[self.Flag]=v; display(); if fire~=false then self:Fire(v) end end
    function opt:SetMode(m) mode = m or "Toggle"; self.Mode = mode; self.Active = (mode=="Always"); display() end
    function opt:GetState()
        if mode=="Always" then return true end
        local v=self.Value; if not v then return false end
        local down=false
        if typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode then down = UIS:IsKeyDown(v)
        elseif v==Enum.UserInputType.MouseButton1 then down=UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        elseif v==Enum.UserInputType.MouseButton2 then down=UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
        if mode=="Hold" then return down end
        return self.Active
    end
    connect(btn.MouseButton1Click,function() listening=true; display() end)
    connect(UIS.InputBegan,function(input,gp)
        if listening then
            local key
            if input.UserInputType==Enum.UserInputType.Keyboard then
                if input.KeyCode==Enum.KeyCode.Escape then opt:SetValue(nil); listening=false; return end
                key=input.KeyCode
            elseif input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.MouseButton2 then
                key=input.UserInputType
            end
            if key then opt:SetValue(key); listening=false end
            return
        end
        if gp then return end
        local v=opt.Value; if not v then return end
        local match = (typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode and input.KeyCode==v) or (v==input.UserInputType)
        if match then
            if mode=="Toggle" then
                opt.Active = not opt.Active
                opt:Fire(opt.Active)
            elseif mode=="Hold" then
                opt.Active = true
                opt:Fire(true)
            else
                opt:Fire(opt.Value)
            end
        end
    end)
    connect(UIS.InputEnded,function(input)
        if mode ~= "Hold" then return end
        local v=opt.Value; if not v then return end
        local match = (typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode and input.KeyCode==v) or (v==input.UserInputType)
        if match then
            opt.Active = false
            opt:Fire(false)
        end
    end)
    opt:SetValue(opts.Default, false); if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt:GetState()) end
    opt._searchText=opts.Text
    table.insert(Library._refreshers, function(theme)
        pcall(function()
            label.TextColor3 = theme.Text
            btn.BackgroundColor3 = theme.Surface2; btn.TextColor3 = theme.Accent
            local st = btn:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
        end)
    end)
    return opt,row
end

local function createDropdown(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("Dropdown", opts)
    local values = opts.Values or {}
    local multi = opts.Multi or false
    local row = new("Frame",{BackgroundColor3=Library.Theme.Element,Size=UDim2.new(1,0,0,42),AutomaticSize=Enum.AutomaticSize.Y,Parent=parent})
    corner(row,6); stroke(row,Library.Theme.Outline); pad(row,6,10,6,10); vlist(row,6); opt._row=row
    local top = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,28),LayoutOrder=1,Parent=row})
    local label = mkLabel(top, opts.Text or "Dropdown", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.45,0,1,0)
    local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0.55,-4,1,0),Position=UDim2.new(0.45,4,0,0),Font=fontBody(),TextSize=12,TextColor3=Library.Theme.Text,Text="Select...",Parent=top})
    corner(btn,6); stroke(btn,Library.Theme.Outline); pad(btn,0,10,0,10)
    local listHolder = new("Frame",{BackgroundColor3=Library.Theme.Surface,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=false,LayoutOrder=2,Parent=row})
    corner(listHolder,6); stroke(listHolder,Library.Theme.Outline); pad(listHolder,6,6,6,6); local listLayout = vlist(listHolder,4)
    local searchBox
    if opts.Searchable then
        searchBox = new("TextBox",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,26),Font=fontBody(),TextSize=12,TextColor3=Library.Theme.Text,PlaceholderText="Search...",Text="",ClearTextOnFocus=false,LayoutOrder=0,Parent=listHolder})
        corner(searchBox,4); stroke(searchBox,Library.Theme.Outline); pad(searchBox,0,8,0,8)
    end
    local function display()
        if multi then
            local t={}; for k,v in pairs(opt.Value or {}) do if v then table.insert(t,k) end end
            table.sort(t); btn.Text = #t>0 and table.concat(t,", ") or "Select..."
        else btn.Text = (opt.Value~=nil and tostring(opt.Value)) or "Select..." end
    end
    local function close() listHolder.Visible=false end
    local function open()
        if Library._openDropdown and Library._openDropdown ~= close then pcall(Library._openDropdown) end
        listHolder.Visible=true; Library._openDropdown = close
    end
    local function rebuild()
        for _,c in ipairs(listHolder:GetChildren()) do
            if c ~= searchBox and (c:IsA("TextButton") or c:IsA("Frame")) then c:Destroy() end
        end
        local q = searchBox and searchBox.Text or ""
        if multi then
            local actions = new("Frame",{Name="Actions",BackgroundTransparency=1,Size=UDim2.new(1,0,0,22),LayoutOrder=1,Parent=listHolder})
            local a1=new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0.5,-2,1,0),Font=fontBody(),TextSize=11,TextColor3=Library.Theme.Muted,Text="Select all",Parent=actions}); corner(a1,4)
            local a2=new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0.5,-2,1,0),Position=UDim2.new(0.5,2,0,0),Font=fontBody(),TextSize=11,TextColor3=Library.Theme.Muted,Text="Clear",Parent=actions}); corner(a2,4)
            connect(a1.MouseButton1Click,function() local t={}; for k,vv in pairs(opt.Value or {}) do t[k]=vv end; for _,v in ipairs(values) do t[tostring(v)]=true end opt:SetValue(t) end)
            connect(a2.MouseButton1Click,function() opt:SetValue({}) end)
        end
        for i,val in ipairs(values) do
            local name=tostring(val)
            if matchesSearch(name,q) then
                local b = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,26),Font=fontBody(),TextSize=12,TextColor3=Library.Theme.Text,Text=name,LayoutOrder=10+i,Parent=listHolder})
                corner(b,4)
                local selected = multi and (opt.Value and opt.Value[name]) or (opt.Value==val)
                b.TextColor3 = selected and Library.Theme.Accent or Library.Theme.Text
                connect(b.MouseButton1Click,function()
                    if multi then local t=opt.Value or {}; t[name]=not t[name]; opt:SetValue(t) else opt:SetValue(val); close() end
                end)
            end
        end
    end
    function opt:SetValues(newValues) values=newValues or {}; rebuild(); display() end
    function opt:SetValue(v, fire)
        if multi then
            local t={} ; if type(v)=="table" then for k,val in pairs(v) do if type(k)=="number" then t[tostring(val)]=true else t[tostring(k)]=val and true or false end end end
            self.Value=t
        else self.Value=v end
        Library.Flags[self.Flag]=self.Value; display(); rebuild(); if fire~=false then self:Fire(self.Value) end
    end
    opt.Refresh=function() rebuild(); display() end
    connect(btn.MouseButton1Click,function() if listHolder.Visible then close() else open(); rebuild() end end)
    if searchBox then connect(searchBox:GetPropertyChangedSignal("Text"), rebuild) end
    if multi then local def={}; if type(opts.Default)=="table" then for k,v in pairs(opts.Default) do if type(k)=="number" then def[tostring(v)]=true else def[tostring(k)]=v and true or false end end end opt.Value=def else opt.Value=opts.Default end
    Library.Flags[opt.Flag]=opt.Value; display(); rebuild(); if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._searchText=opts.Text
    table.insert(Library._refreshers, function(theme)
        pcall(function()
            row.BackgroundColor3 = theme.Element
            local st = row:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
            label.TextColor3 = theme.Text
            btn.BackgroundColor3 = theme.Surface2; btn.TextColor3 = theme.Text
            local bst = btn:FindFirstChildOfClass("UIStroke"); if bst then bst.Color = theme.Outline end
            listHolder.BackgroundColor3 = theme.Surface2
            local lst = listHolder:FindFirstChildOfClass("UIStroke"); if lst then lst.Color = theme.Outline end
            if searchBox then searchBox.BackgroundColor3 = theme.Element; searchBox.TextColor3 = theme.Text; searchBox.PlaceholderColor3 = theme.Muted; local sbst = searchBox:FindFirstChildOfClass("UIStroke"); if sbst then sbst.Color = theme.Outline end end
            rebuild()
        end)
    end)
    return opt,row
end

local function createColorPicker(parent, opts)
    opts = opts or {}
    local opt = makeOptionBase("ColorPicker", opts)
    local row = new("Frame",{BackgroundColor3=Library.Theme.Element,Size=UDim2.new(1,0,0,42),AutomaticSize=Enum.AutomaticSize.Y,Parent=parent})
    corner(row,6); stroke(row,Library.Theme.Outline); pad(row,6,10,6,10); vlist(row,6); opt._row=row
    local top = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,28),LayoutOrder=1,Parent=row})
    local label = mkLabel(top, opts.Text or "Color", 13, false, Library.Theme.Text); label.Size=UDim2.new(1,-90,1,0)
    local preview = new("TextButton",{AutoButtonColor=false,BackgroundColor3=opts.Default or Color3.new(1,1,1),Size=UDim2.new(0,54,0,20),Position=UDim2.new(1,-54,0.5,-10),Text="",Parent=top}); corner(preview,4); stroke(preview,Library.Theme.Outline)
    local hexBox = new("TextBox",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(0,72,0,20),Position=UDim2.new(1,-132,0.5,-10),Font=fontBody(),TextSize=11,TextColor3=Library.Theme.Text,Text="#FFFFFF",ClearTextOnFocus=false,Parent=top}); corner(hexBox,4); stroke(hexBox,Library.Theme.Outline)
    local panel = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,140),Visible=false,LayoutOrder=2,Parent=row}); corner(panel,6); stroke(panel,Library.Theme.Outline); pad(panel,8,8,8,8)
    local sv = new("ImageButton",{AutoButtonColor=false,BackgroundColor3=Color3.fromHSV(0,1,1),Size=UDim2.new(1,-20,0,96),Image="",Parent=panel}); corner(sv,4)
    local satGrad = new("UIGradient",{Transparency=NumberSequence.new(0,1),Rotation=0,Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(1,1,1)) ,Parent=sv})
    local satOverlay = new("Frame",{BackgroundColor3=Color3.new(1,1,1),Size=UDim2.fromScale(1,1),Parent=sv}); corner(satOverlay,4)
    local satG = new("UIGradient",{Color=ColorSequence.new(Color3.new(1,1,1), Color3.new(1,1,1)),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)}),Parent=satOverlay})
    local valOverlay = new("Frame",{BackgroundColor3=Color3.new(0,0,0),Size=UDim2.fromScale(1,1),Parent=sv}); corner(valOverlay,4)
    local valG = new("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)}),Parent=valOverlay})
    local svCursor = new("Frame",{Size=UDim2.fromOffset(10,10),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),Parent=sv}); corner(svCursor,100); stroke(svCursor,Color3.new(0,0,0),2)
    local hue = new("ImageButton",{AutoButtonColor=false,Size=UDim2.new(0,12,0,96),Position=UDim2.new(1,-12,0,0),BackgroundColor3=Color3.new(1,1,1),Parent=panel}); corner(hue,4)
    local hueGrad = new("UIGradient",{Rotation=90,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),ColorSequenceKeypoint.new(0.17,Color3.fromRGB(255,255,0)),ColorSequenceKeypoint.new(0.33,Color3.fromRGB(0,255,0)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,255,255)),ColorSequenceKeypoint.new(0.67,Color3.fromRGB(0,0,255)),ColorSequenceKeypoint.new(0.83,Color3.fromRGB(255,0,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0))}),Parent=hue})
    local hueCursor = new("Frame",{Size=UDim2.new(1,4,0,4),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,0),BackgroundColor3=Color3.new(1,1,1),Parent=hue}); corner(hueCursor,2); stroke(hueCursor,Color3.new(0,0,0),1)
    local copyBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface,Size=UDim2.new(0,60,0,20),Position=UDim2.new(0,0,0,104),Font=fontBody(),TextSize=11,TextColor3=Library.Theme.Muted,Text="Copy",Parent=panel}); corner(copyBtn,4); stroke(copyBtn,Library.Theme.Outline)
    local h,s,vv = 0,1,1
    local function toHex(c) return string.format("#%02X%02X%02X", math.floor(c.R*255+0.5), math.floor(c.G*255+0.5), math.floor(c.B*255+0.5)) end
    local function fromHex(str)
        local r,g,b = tostring(str):match("^#?(%x%x)(%x%x)(%x%x)$"); if not r then return nil end
        return Color3.fromRGB(tonumber(r,16), tonumber(g,16), tonumber(b,16))
    end
    local function update(fire)
        local c = Color3.fromHSV(h,s,vv)
        opt.Value=c; Library.Flags[opt.Flag]=c; preview.BackgroundColor3=c; hexBox.Text=toHex(c)
        sv.BackgroundColor3 = Color3.fromHSV(h,1,1); svCursor.Position=UDim2.new(s,0,1-vv,0); hueCursor.Position=UDim2.new(0.5,0,h,0)
        if fire~=false then opt:Fire(c) end
    end
    function opt:SetValue(c, fire)
        if typeof(c)~="Color3" then return end
        local hh,ss,v2 = Color3.toHSV(c); h,s,vv=hh,ss,v2; update(fire)
    end
    local svDrag,hueDrag=false,false
    connect(sv.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then svDrag=true; s=clamp((i.Position.X-sv.AbsolutePosition.X)/math.max(sv.AbsoluteSize.X,1),0,1); vv=1-clamp((i.Position.Y-sv.AbsolutePosition.Y)/math.max(sv.AbsoluteSize.Y,1),0,1); update(true) end end)
    connect(hue.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then hueDrag=true; h=clamp((i.Position.Y-hue.AbsolutePosition.Y)/math.max(hue.AbsoluteSize.Y,1),0,1); update(true) end end)
    connect(UIS.InputChanged,function(i) if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then if svDrag then s=clamp((i.Position.X-sv.AbsolutePosition.X)/math.max(sv.AbsoluteSize.X,1),0,1); vv=1-clamp((i.Position.Y-sv.AbsolutePosition.Y)/math.max(sv.AbsoluteSize.Y,1),0,1); update(true) end if hueDrag then h=clamp((i.Position.Y-hue.AbsolutePosition.Y)/math.max(hue.AbsoluteSize.Y,1),0,1); update(true) end end end)
    connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then svDrag=false; hueDrag=false end end)
    connect(preview.MouseButton1Click,function() panel.Visible = not panel.Visible end)
    connect(hexBox.FocusLost,function() local c=fromHex(hexBox.Text); if c then opt:SetValue(c,true) else hexBox.Text=toHex(opt.Value or Color3.new(1,1,1)) end end)
    connect(copyBtn.MouseButton1Click,function() if setclipboard then pcall(setclipboard, hexBox.Text); Library:Notify({Title="Color",Description="Copied "..hexBox.Text,Time=1.5,Type="success"}) end end)
    opt:SetValue(opts.Default or Color3.new(1,1,1), false); if opts.Callback and opts.FireOnInit then safe(opts.Callback,opt.Value) end
    opt._searchText=opts.Text
    opt._refreshVisual = function(theme)
        row.BackgroundColor3 = theme.Element
        local st=row:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
        label.TextColor3 = theme.Text
        panel.BackgroundColor3 = theme.Surface2
        local pst=panel:FindFirstChildOfClass("UIStroke"); if pst then pst.Color = theme.Outline end
        hexBox.BackgroundColor3 = theme.Surface; hexBox.TextColor3 = theme.Text
        local hst=hexBox:FindFirstChildOfClass("UIStroke"); if hst then hst.Color = theme.Outline end
        copyBtn.BackgroundColor3 = theme.Surface; copyBtn.TextColor3 = theme.Muted
        local cst=copyBtn:FindFirstChildOfClass("UIStroke"); if cst then cst.Color = theme.Outline end
    end
    table.insert(Library._refreshers, function(theme) pcall(opt._refreshVisual, theme) end)
    return opt,row
end

local function createProgress(parent, opts)
    opts=opts or {}
    local opt=makeOptionBase("Progress",{Text=opts.Text, Save=false})
    local row=makeRow(parent,44); row.Size=UDim2.new(1,0,0,44); opt._row=row
    local label=mkLabel(row, opts.Text or "Progress", 13, false, Library.Theme.Text); label.Size=UDim2.new(1,-60,0,18)
    local valLbl=mkLabel(row,"0%",12,true,Library.Theme.Accent); valLbl.Size=UDim2.new(0,60,0,18); valLbl.Position=UDim2.new(1,-60,0,0); valLbl.TextXAlignment=Enum.TextXAlignment.Right
    local bar=new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.new(1,0,0,8),Position=UDim2.new(0,0,1,-12),Parent=row}); corner(bar,100)
    local fill=new("Frame",{BackgroundColor3=Library.Theme.Accent,Size=UDim2.new(0,0,1,0),Parent=bar}); corner(fill,100)
    function opt:SetValue(v) v=clamp(tonumber(v) or 0,0,100); opt.Value=v; fill.Size=UDim2.new(v/100,0,1,0); valLbl.Text=tostring(round(v,0)).."%" end
    function opt:SetText(t) label.Text=t end
    opt:SetValue(opts.Default or 0); opt._searchText=opts.Text
    opt.RefreshTheme = function()
        local t = Library.Theme
        label.TextColor3 = t.Text
        valLbl.TextColor3 = t.Accent
        bar.BackgroundColor3 = t.Surface2
        fill.BackgroundColor3 = t.Accent
    end
    table.insert(Library._refreshers, opt.RefreshTheme)
    return opt,row
end

local function createBadge(parent, opts)
    opts=opts or {}
    local opt=makeOptionBase("Badge",{Text=opts.Text, Save=false})
    local row=makeRow(parent,30); opt._row=row
    local label=mkLabel(row, opts.Text or "Badge", 13, false, Library.Theme.Text); label.Size=UDim2.new(0.6,0,1,0)
    local badge=new("TextLabel",{BackgroundColor3=Library.Theme.Accent,Size=UDim2.new(0,0,0,20),AutomaticSize=Enum.AutomaticSize.X,Position=UDim2.new(1,0,0.5,-10),AnchorPoint=Vector2.new(1,0),Font=fontBold(),TextSize=11,TextColor3=Color3.new(1,1,1),Text=" "..(opts.Value or "NEW").." ",Parent=row}); corner(badge,100)
    local customColor = nil
    function opt:SetValue(t) badge.Text=" "..tostring(t).." " end
    function opt:SetColor(c) customColor=c; badge.BackgroundColor3=c end
    opt._searchText=opts.Text
    opt.RefreshTheme = function()
        local t = Library.Theme
        label.TextColor3 = t.Text
        badge.BackgroundColor3 = customColor or t.Accent
        badge.TextColor3 = contrastColor(badge.BackgroundColor3)
    end
    table.insert(Library._refreshers, opt.RefreshTheme)
    return opt,row
end

local function createImage(parent, opts)
    opts=opts or {}
    local h=opts.Height or 100
    local row=new("Frame",{BackgroundColor3=Library.Theme.Element,Size=UDim2.new(1,0,0,h),Parent=parent}); corner(row,6); stroke(row,Library.Theme.Outline)
    local img=new("ImageLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),Image=opts.Image or "",ScaleType=opts.ScaleType or Enum.ScaleType.Fit,Parent=row}); corner(img,6)
    local opt=makeOptionBase("Image",{Text=opts.Text or "Image", Save=false}); opt._row=row
    function opt:SetImage(id) img.Image=id end
    opt._searchText=opts.Text or "image"
    opt._refreshVisual = function(theme)
        row.BackgroundColor3 = theme.Element
        local st=row:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
    end
    table.insert(Library._refreshers, function(theme) pcall(opt._refreshVisual, theme) end)
    return opt,row
end

local function createConsole(parent, opts)
    opts=opts or {}
    local opt=makeOptionBase("Console",{Text=opts.Text or "Console", Save=false})
    local row=new("Frame",{BackgroundColor3=Library.Theme.Element,Size=UDim2.new(1,0,0,opts.Height or 120),Parent=parent}); corner(row,6); stroke(row,Library.Theme.Outline); pad(row,6,6,6,6); opt._row=row
    local scroll=new("ScrollingFrame",{BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollBarImageColor3=Library.Theme.Accent,BorderSizePixel=0,Parent=row})
    local lay=vlist(scroll,2)
    function opt:Log(msg, color)
        local isDefault = color == nil
        local line=new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,Font=Library.FontMono,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=color or Library.Theme.Muted,TextWrapped=true,Text=tostring(msg),Parent=scroll})
        if isDefault then line.Name = "AeroLogDefault" end
        task.defer(function() scroll.CanvasPosition = Vector2.new(0, math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)) end)
        return line
    end
    function opt:Clear() for _,c in ipairs(scroll:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end end
    opt._searchText=opts.Text or "console"
    opt._refreshVisual = function(theme)
        row.BackgroundColor3 = theme.Element
        local st=row:FindFirstChildOfClass("UIStroke"); if st then st.Color = theme.Outline end
        scroll.ScrollBarImageColor3 = theme.Accent
        for _,c in ipairs(scroll:GetChildren()) do
            if c:IsA("TextLabel") and c.Name == "AeroLogDefault" then c.TextColor3 = theme.Muted end
        end
    end
    table.insert(Library._refreshers, function(theme) pcall(opt._refreshVisual, theme) end)
    return opt,row
end

-- Window
function Library:CreateWindow(opts)
    opts = opts or {}
    -- clean previous window state (if any)
    if self._gui or self._window then
        for _,c in ipairs(self._connections or {}) do pcall(function() c:Disconnect() end) end
        if self._gui then pcall(function() self._gui:Destroy() end) end
    end
    self._connections = {}
    self._unloadCallbacks = {}
    self._refreshers = {}
    self._openDropdown = nil
    self._tooltip = nil
    self._notifyHolder = nil
    self._window = nil
    self._gui = nil
    self.Unloaded = false
    self.Flags = {}
    self.Options = {}
    self.Registry = {}
    self.ConfigFolder = opts.ConfigFolder or opts.Folder or self.ConfigFolder or "Aero"
    self.ConfigExtension = ".json"
    self._autoSave = opts.AutoSave and true or false
    self._dirty = false

    local gui = new("ScreenGui",{Name="AeroUI",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    gui.Parent = getParentGui()
    self._gui = gui

    local scaleVal = opts.UIScale or 1
    local uiScale = new("UIScale",{Scale=scaleVal,Parent=gui})
    self._scale = uiScale

    local winW = opts.Size and opts.Size.X.Offset or 860
    local winH = opts.Size and opts.Size.Y.Offset or 520
    local minW, minH = 640, 420
    local win = new("Frame",{Name="Main",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(winW,winH),BackgroundColor3=self.Theme.Background,BorderSizePixel=0,ClipsDescendants=true,Parent=gui})
    corner(win, 10); stroke(win, self.Theme.Outline)
    self._windowFrame = win

    -- subtle glow/shadow behind window
    local glow = new("ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(1,40,1,40),BackgroundTransparency=1,Image="rbxassetid://6015897843",ImageColor3=self.Theme.Accent,ImageTransparency=0.88,ScaleType=Enum.ScaleType.Slice,SliceCenter=Rect.new(49,49,450,450),ZIndex=0,Parent=win})

    local accentBar = new("Frame",{BackgroundColor3=self.Theme.Accent,Size=UDim2.new(1,0,0,2),ZIndex=5,Parent=win})

    -- dim overlay (for modals/lock)
    local dim = new("Frame",{BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=50,Parent=win})

    -- layout: sidebar (left) + content (right)
    local body = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,0,0,2),Size=UDim2.new(1,0,1,-2),Parent=win})

    local sidebar = new("Frame",{BackgroundColor3=self.Theme.Surface,Size=UDim2.new(0,190,1,0),Parent=body})
    local sideLine = new("Frame",{BackgroundColor3=self.Theme.Outline,Size=UDim2.new(0,1,1,0),Position=UDim2.new(1,-1,0,0),Parent=sidebar})

    -- brand block
    local brand = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,64),Parent=sidebar})
    local brandIcon = new("Frame",{BackgroundColor3=self.Theme.Accent,Size=UDim2.fromOffset(32,32),Position=UDim2.new(0,14,0,16),Parent=brand})
    corner(brandIcon,8)
    local brandIconText = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Font=fontBold(),TextSize=14,TextColor3=self.Theme.Check or self.Theme.Background,Text=(opts.Title or "Aero"):sub(1,1):upper(),Parent=brandIcon})
    local title = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,54,0,16),Size=UDim2.new(1,-60,0,18),Font=fontBold(),TextSize=15,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Text,Text=opts.Title or "Aero UI",TextTruncate=Enum.TextTruncate.AtEnd,Parent=brand})
    local subtitle = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,54,0,34),Size=UDim2.new(1,-60,0,14),Font=fontBody(),TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Muted,Text=opts.Subtitle or "v"..self.Version,TextTruncate=Enum.TextTruncate.AtEnd,Parent=brand})
    local brandLine = new("Frame",{BackgroundColor3=self.Theme.Outline,Size=UDim2.new(1,-20,0,1),Position=UDim2.new(0,10,1,-1),Parent=brand})

    -- search (in sidebar)
    local searchWrap = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,74),Size=UDim2.new(1,-20,0,30),Parent=sidebar})
    local search = new("TextBox",{BackgroundColor3=self.Theme.Surface2,Size=UDim2.fromScale(1,1),Font=fontBody(),TextSize=12,TextColor3=self.Theme.Text,PlaceholderText="Search...",PlaceholderColor3=self.Theme.Muted,Text="",ClearTextOnFocus=false,Parent=searchWrap})
    corner(search,6); stroke(search,self.Theme.Outline); pad(search,0,10,0,10)

    local sideTitle = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,114),Size=UDim2.new(1,-24,0,16),Font=fontBold(),TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Muted,Text="SECTIONS",Parent=sidebar})
    local tabList = new("ScrollingFrame",{BackgroundTransparency=1,Position=UDim2.new(0,8,0,134),Size=UDim2.new(1,-16,1,-184),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=2,ScrollBarImageColor3=self.Theme.Accent,BorderSizePixel=0,Parent=sidebar})
    local tabLayout = vlist(tabList,4)

    -- profile / footer
    local profile = new("Frame",{BackgroundColor3=self.Theme.Background,Size=UDim2.new(1,-16,0,40),Position=UDim2.new(0,8,1,-48),Parent=sidebar})
    corner(profile,8); stroke(profile,self.Theme.Outline)
    local avatar = new("Frame",{BackgroundColor3=self.Theme.Accent,Size=UDim2.fromOffset(24,24),Position=UDim2.new(0,8,0.5,-12),Parent=profile}); corner(avatar,100)
    local avatarText = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Font=fontBold(),TextSize=10,TextColor3=self.Theme.Check or self.Theme.Background,Text="U",Parent=avatar})
    local pname = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,38,0,6),Size=UDim2.new(1,-44,0,14),Font=fontBold(),TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Text,Text=tostring(LP and LP.DisplayName or "User"),TextTruncate=Enum.TextTruncate.AtEnd,Parent=profile})
    local psub = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,38,0,20),Size=UDim2.new(1,-44,0,12),Font=fontBody(),TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Muted,Text="online",Parent=profile})
    pcall(function()
        if LP then
            avatarText.Text = (LP.DisplayName or LP.Name or "U"):sub(1,1):upper()
            local ok,thumb = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
            if ok and thumb and thumb ~= "" then
                avatar.BackgroundTransparency = 1
                local img = new("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=thumb,Parent=avatar}); corner(img,100)
                avatarText.Visible = false
            end
        end
    end)

    -- content area
    local content = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,190,0,0),Size=UDim2.new(1,-190,1,0),Parent=body})
    local topbar = new("Frame",{BackgroundColor3=self.Theme.SectionHeader,Size=UDim2.new(1,0,0,44),Parent=content})
    local topLine = new("Frame",{BackgroundColor3=self.Theme.Outline,Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),Parent=topbar})
    local pageTitle = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,16,0,0),Size=UDim2.new(0.5,-16,1,0),Font=fontBold(),TextSize=16,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Text,Text="Home",TextTruncate=Enum.TextTruncate.AtEnd,Parent=topbar})

    local statusDot = new("Frame",{BackgroundColor3=self.Theme.Success,Size=UDim2.fromOffset(6,6),Position=UDim2.new(1,-170,0.5,-3),Parent=topbar}); corner(statusDot,100)
    local status = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(1,-158,0,0),Size=UDim2.new(0,70,1,0),Font=fontBody(),TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=self.Theme.Muted,Text=opts.Status or "Ready",Parent=topbar})

    local pages = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,54),Size=UDim2.new(1,-20,1,-64),ClipsDescendants=true,Parent=content})

    local minBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=self.Theme.Surface2,Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-70,0.5,-14),Font=fontBold(),TextSize=14,TextColor3=self.Theme.Muted,Text="-",Parent=topbar})
    corner(minBtn,6); stroke(minBtn,self.Theme.Outline)
    local closeBtn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=self.Theme.Surface2,Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-36,0.5,-14),Font=fontBold(),TextSize=12,TextColor3=self.Theme.Danger,Text="X",Parent=topbar})
    corner(closeBtn,6); stroke(closeBtn,self.Theme.Outline)
    addHover(minBtn,self.Theme.Surface2,self.Theme.ElementHover)
    addHover(closeBtn,self.Theme.Surface2,Color3.fromRGB(60,30,34))

    -- resize handle
    local resize = new("TextButton",{AutoButtonColor=false,BackgroundColor3=self.Theme.Surface2,Size=UDim2.fromOffset(16,16),Position=UDim2.new(1,-18,1,-18),Text="",ZIndex=20,Parent=win})
    corner(resize,4)
    local resizing=false; local resizeStart, startSize
    connect(resize.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 and not minimized then
            resizing=true; resizeStart=input.Position; startSize=win.AbsoluteSize
        end
    end)
    connect(UIS.InputChanged,function(input)
        if resizing and input.UserInputType==Enum.UserInputType.MouseMovement then
            local d=input.Position-resizeStart
            local w=math.clamp(startSize.X+d.X, minW, 1400)
            local h=math.clamp(startSize.Y+d.Y, minH, 1000)
            win.Size=UDim2.fromOffset(w,h)
            if not minimized then savedSize = win.Size end
        end
    end)
    connect(UIS.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then resizing=false end end)

    -- watermark
    local watermark
    local function setWatermark(text)
        if watermark then pcall(function() watermark:Destroy() end) watermark=nil end
        if not text or text=="" then return end
        local t = Library.Theme
        watermark = new("TextLabel",{BackgroundColor3=t.Surface,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,26),Position=UDim2.new(0,16,0,16),Font=fontBody(),TextSize=12,TextColor3=t.Text,Text="  "..text.."  ",Parent=gui})
        corner(watermark,6); stroke(watermark,t.Outline)
    end

    local notifyHolder = new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-20,1,-20),Size=UDim2.new(0,320,1,-40),Parent=gui})
    local notifyLayout = new("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,VerticalAlignment=Enum.VerticalAlignment.Bottom,Parent=notifyHolder})

    local window = {Gui=gui, Main=win, Tabs={}, CurrentTab=nil, Theme=self.Theme, _search="", _pageTitle=pageTitle, _accentBar=accentBar, _glow=glow, _brandIcon=brandIcon, _brandIconText=brandIconText, _brandLine=brandLine, _dim=dim, _sidebar=sidebar, _sideLine=sideLine, _sideTitle=sideTitle, _profile=profile, _avatar=avatar, _avatarText=avatarText, _pname=pname, _psub=psub, _topbar=topbar, _topLine=topLine, _searchBox=search, _status=status, _statusDot=statusDot, _title=title, _subtitle=subtitle, _minBtn=minBtn, _closeBtn=closeBtn, _tabList=tabList, _pages=pages, _watermarkRef=function() return watermark end}
    self._window = window
    ensureTooltip(gui)

    function window:Notify(o) o=o or {}; o.Holder=notifyHolder; o.Gui=gui; return Library:Notify(o) end
    function window:SetStatus(text) status.Text=tostring(text) end
    function window:SetTitle(text) title.Text=tostring(text) end
    function window:SetSubtitle(text) subtitle.Text=tostring(text) end
    function window:SetWatermark(text) setWatermark(text) end
    local minimized=false
    local savedSize = win.Size
    function window:SetMinimized(v)
        minimized = not not v
        if minimized then
            if not window._savedRestoreSize then window._savedRestoreSize = savedSize end
            window._savedRestoreSize = savedSize
            body.Visible=false
            resize.Visible=false
            win.Size = UDim2.fromOffset(win.AbsoluteSize.X, 48)
        else
            body.Visible=true
            resize.Visible=true
            win.Size = savedSize or UDim2.fromOffset(winW, winH)
        end
        minBtn.Text = minimized and "+" or "-"
    end
    function window:Minimize() window:SetMinimized(not minimized) end
    function window:Toggle(v) if v==nil then win.Visible = not win.Visible else win.Visible=not not v end end
    function window:Destroy() return Library:Unload() end
    function window:OnUnload(cb) return Library:OnUnload(cb) end
    function window:Unload() return Library:Unload() end
    function window:SetScale(v) uiScale.Scale = clamp(tonumber(v) or 1, 0.6, 1.6); Library._scale = uiScale.Scale end
    function window:SetDimBackground(on)
        dim.Visible = not not on
        tween(dim,{BackgroundTransparency = on and 0.35 or 1}, 0.2)
    end
    function window:SnapTo(position)
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
        local size = win.AbsoluteSize; local m=16
        if position=="top-left" then win.Position=UDim2.fromOffset(size.X/2+m, size.Y/2+m)
        elseif position=="top-right" then win.Position=UDim2.fromOffset(vp.X-size.X/2-m, size.Y/2+m)
        elseif position=="bottom-left" then win.Position=UDim2.fromOffset(size.X/2+m, vp.Y-size.Y/2-m)
        elseif position=="bottom-right" then win.Position=UDim2.fromOffset(vp.X-size.X/2-m, vp.Y-size.Y/2-m)
        else win.Position=UDim2.fromScale(0.5,0.5) end
    end
    function window:ApplyTheme(name) Library:ApplyTheme(name) end
    function window:SaveConfig(name) return Library:SaveConfig(name) end
    function window:LoadConfig(name) return Library:LoadConfig(name) end
    function window:BuildConfigSection(tab, opts) return Library:BuildConfigSection(tab, opts) end
    function window:BuildThemeSection(tab, opts) return Library:BuildThemeSection(tab, opts) end

    makeDraggable(topbar, win)

    function window:AddTab(name, icon)
        local btn = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Surface,Size=UDim2.new(1,0,0,34),Font=fontBold(),TextSize=13,TextColor3=Library.Theme.Muted,Text="      "..tostring(name),TextXAlignment=Enum.TextXAlignment.Left,Parent=tabList})
        corner(btn,7); stroke(btn,Library.Theme.Outline)
        local indicator = new("Frame",{BackgroundColor3=Library.Theme.Accent,Size=UDim2.new(0,3,0,16),Position=UDim2.new(0,4,0.5,-8),Visible=false,Parent=btn}); corner(indicator,2)
        local iconLbl = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,0),Size=UDim2.new(0,18,1,0),Font=fontBody(),TextSize=13,TextXAlignment=Enum.TextXAlignment.Center,TextColor3=Library.Theme.Muted,Text=icon or "",Parent=btn})
        local page = new("ScrollingFrame",{BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,ScrollBarImageColor3=Library.Theme.Accent,BorderSizePixel=0,Visible=false,Parent=pages})
        local pageLayout = vlist(page,10); pad(page,0,2,0,8)

        local tab = {Name=name, Button=btn, Page=page, _groups={}, _indicator=indicator, _iconLbl=iconLbl}
        function tab:Show()
            for _,t in ipairs(window.Tabs) do
                t.Page.Visible=false
                t.Button.BackgroundColor3=Library.Theme.Surface
                t.Button.TextColor3=Library.Theme.Muted
                if t._indicator then t._indicator.Visible=false end
                if t._iconLbl then t._iconLbl.TextColor3=Library.Theme.Muted end
            end
            page.Visible=true
            btn.BackgroundColor3=Library.Theme.Element
            btn.TextColor3=Library.Theme.Text
            indicator.Visible=true
            indicator.BackgroundColor3=Library.Theme.Accent
            iconLbl.TextColor3=Library.Theme.Accent
            window.CurrentTab=tab
            if window._pageTitle then window._pageTitle.Text = tostring(name) end
        end
        connect(btn.MouseButton1Click, function() tab:Show() end)

        function tab:ApplySearch(q)
            local any=false
            for _,g in ipairs(tab._groups) do
                local gAny=false
                for _,item in ipairs(g._items) do
                    local txt = item._searchText or (item.Text) or ""
                    local match = matchesSearch(txt, q)
                    if item._row then item._row.Visible = match and (item._visible ~= false) end
                    if match then gAny=true end
                end
                if g._holder then g._holder.Visible = gAny or q=="" end
                if gAny then any=true end
            end
            -- "No results" label per tab
            if not tab._noResults then
                tab._noResults = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,24),Font=fontBody(),TextSize=13,TextColor3=Library.Theme.Muted,Text="No results",Visible=false,Parent=page})
            end
            tab._noResults.Visible = (q~="" and not any)
        end

        function tab:AddLeftGroupbox(titleText) return self:AddGroupbox(titleText, "Left") end
        function tab:AddRightGroupbox(titleText) return self:AddGroupbox(titleText, "Right") end
        function tab:AddGroupbox(titleText, side)
            local holder = new("Frame",{BackgroundColor3=Library.Theme.Section,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=page})
            corner(holder,8); stroke(holder,Library.Theme.Outline)
            local header = new("TextButton",{AutoButtonColor=false,BackgroundTransparency=1,Size=UDim2.new(1,0,0,36),Text="",Parent=holder})
            local accentDot = new("Frame",{BackgroundColor3=Library.Theme.Accent,Size=UDim2.new(0,3,0,14),Position=UDim2.new(0,10,0.5,-7),Parent=header}); corner(accentDot,2)
            local titleL = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,20,0,0),Size=UDim2.new(1,-50,1,0),Font=fontBold(),TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Library.Theme.Text,Text=titleText or "Group",Parent=header})
            local caret = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(1,-28,0,0),Size=UDim2.new(0,20,1,0),Font=fontBold(),TextSize=12,TextColor3=Library.Theme.Muted,Text="-",Parent=header})
            local container = new("Frame",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,40),Size=UDim2.new(1,-20,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=holder})
            local containerLayout = vlist(container,8)
            local spacer = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,10),LayoutOrder=999,Parent=container})
            local group = {Holder=holder, Container=container, _items={}, _holder=holder, _collapsed=false}
            table.insert(tab._groups, group)
            local function setCollapsed(v)
                group._collapsed = v
                container.Visible = not v
                caret.Text = v and "+" or "-"
                holder.AutomaticSize = Enum.AutomaticSize.Y
            end
            connect(header.MouseButton1Click,function() setCollapsed(not group._collapsed) end)
            function group:SetCollapsed(v) setCollapsed(v) end
            function group:AddLabel(text) local o,r=createLabel(container,{Text=text}); table.insert(group._items,o); return o,r end
            function group:AddParagraph(o) local op,r=createParagraph(container,o or {}); table.insert(group._items,op); return op,r end
            function group:AddDivider() local op,r=createDivider(container); table.insert(group._items,op); return op,r end
            function group:AddButton(o) local op,r=createButton(container,o or {}); table.insert(group._items,op); return op,r end
            function group:AddToggle(flag,o) o=o or {}; o.Flag=o.Flag or flag; o.Text=o.Text or flag; local op,r=createToggle(container,o,gui); table.insert(group._items,op); return op,r end
            function group:AddSlider(flag,o) o=o or {}; o.Flag=o.Flag or flag; o.Text=o.Text or flag; local op,r=createSlider(container,o,gui); table.insert(group._items,op); return op,r end
            function group:AddTextbox(flag,o) o=o or {}; o.Flag=o.Flag or flag; o.Text=o.Text or flag; local op,r=createTextBox(container,o); table.insert(group._items,op); return op,r end
            function group:AddDropdown(flag,o) o=o or {}; o.Flag=o.Flag or flag; o.Text=o.Text or flag; local op,r=createDropdown(container,o); table.insert(group._items,op); return op,r end
            function group:AddColorPicker(flag,o) o=o or {}; o.Flag=o.Flag or flag; o.Text=o.Text or flag; local op,r=createColorPicker(container,o); table.insert(group._items,op); return op,r end
            function group:AddKeybind(flag,o) o=o or {}; o.Flag=o.Flag or flag; o.Text=o.Text or flag; local op,r=createKeybind(container,o); table.insert(group._items,op); return op,r end
            function group:AddProgress(o) local op,r=createProgress(container,o or {}); table.insert(group._items,op); return op,r end
            function group:AddBadge(o) local op,r=createBadge(container,o or {}); table.insert(group._items,op); return op,r end
            function group:AddImage(o) local op,r=createImage(container,o or {}); table.insert(group._items,op); return op,r end
            function group:AddConsole(o) local op,r=createConsole(container,o or {}); table.insert(group._items,op); return op,r end
            function group:AddDependency(option, deps)
                local function eval()
                    local ok=true
                    for k,v in pairs(deps or {}) do local o=Library.Options[k]; if not o or o.Value ~= v then ok=false break end end
                    for _,item in ipairs(group._items) do end
                    if option and option.SetVisible then option:SetVisible(ok) end
                end
                for k,_ in pairs(deps or {}) do local o=Library.Options[k]; if o then o:OnChanged(eval) end end
                eval()
            end
            return group
        end
        table.insert(window.Tabs, tab)
        if #window.Tabs == 1 then tab:Show() end
        return tab
    end

    function window:ApplySearch(q)
        window._search=q or ""
        for _,t in ipairs(self.Tabs) do if t.ApplySearch then t:ApplySearch(window._search) end end
    end
    connect(search:GetPropertyChangedSignal("Text"), function() window:ApplySearch(search.Text) end)

    -- keybind list helper
    function window:GetBindList()
        local out={}
        for _,o in ipairs(Library.Registry) do
            if o.Type=="Keybind" then
                local mode = o.Mode or "Toggle"
                local v = o.Value
                local displayName = o.Text or tostring(v)
                if typeof(v)=="EnumItem" then
                    displayName = (v.EnumType==Enum.KeyCode and "Key: "..v.Name) or v.Name
                end
                table.insert(out,{Text=displayName, Value=v, Mode=mode})
            end
        end
        return out
    end

    connect(minBtn.MouseButton1Click, function() window:Minimize() end)
    connect(closeBtn.MouseButton1Click, function() pcall(function() window:Unload() end) end)
    connect(topbar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and input.ClickCount == 2 then
            window:SnapTo("center")
        end
    end)

    -- onboarding
    if opts.ShowOnboarding ~= false then
        task.delay(0.4, function()
            if not gui.Parent then return end
            local tip = new("Frame",{BackgroundColor3=Library.Theme.Surface2,Size=UDim2.fromOffset(320,72),Position=UDim2.new(0.5,-160,0,20),Parent=gui})
            corner(tip,10); stroke(tip,Library.Theme.Accent); pad(tip,10,12,10,12)
            local tl = new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,-24,0,18),Font=fontBold(),TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Library.Theme.Text,Text="Welcome to "..(opts.Title or "Aero UI"),Parent=tip})
            local bd = new("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,0,0,22),Size=UDim2.new(1,-10,0,30),Font=fontBody(),TextSize=12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Library.Theme.Muted,Text="Press RightShift to toggle the UI. Use the search bar to quickly find options.",Parent=tip})
            local x = new("TextButton",{AutoButtonColor=false,BackgroundColor3=Library.Theme.Element,Size=UDim2.fromOffset(22,22),Position=UDim2.new(1,-22,0,0),Font=fontBold(),TextSize=12,TextColor3=Library.Theme.Muted,Text="X",Parent=tip}); corner(x,6)
            connect(x.MouseButton1Click,function() tip:Destroy() end)
            task.delay(6,function() if tip and tip.Parent then tween(tip,{BackgroundTransparency=1},0.3); task.delay(0.35,function() if tip and tip.Parent then tip:Destroy() end end) end end)
        end)
    end

    -- toggle key
    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
    connect(UIS.InputBegan,function(input,gp)
        if gp then return end
        if input.KeyCode == toggleKey then window:Toggle() end
    end)

    -- drag snap (double click topbar to center)
    -- apply initial theme to chrome
    self:ApplyTheme(self.ThemeName or "Mono")

    window:Notify({Title="Aero UI", Description="Loaded successfully.", Time=2.5, Type="success"})
    return window
end

function Library:ApplyTheme(nameOrTable, notify)
    local name, theme
    if type(nameOrTable) == "string" then
        name = nameOrTable
        theme = self.Themes[name]
    elseif type(nameOrTable) == "table" then
        theme = fillTheme(nameOrTable)
        name = theme.Name or self.ThemeName or "Custom"
        self.Themes[name] = theme
    end
    if not theme then return end
    self.Theme = theme
    self.ThemeName = name
    self.Flags.ThemeSelect = name

    local oldAccent = self.Theme and self.Theme.Accent
    local w = self._window
    local function closeTo(a,b)
        if not a or not b then return false end
        return math.abs(a.R-b.R) < 0.06 and math.abs(a.G-b.G) < 0.06 and math.abs(a.B-b.B) < 0.06
    end
    local function repaintGui(guiRoot)
        if not guiRoot then return end
        for _,d in ipairs(guiRoot:GetDescendants()) do
            if d:IsA("UIStroke") then
                local c = d.Color
                local isRed = (c.R > 0.6 and c.G < 0.4 and c.B < 0.4)
                if not isRed and d.Thickness <= 1.5 then
                    if oldAccent and closeTo(c, oldAccent) then d.Color = theme.Accent else d.Color = theme.Outline end
                end
            elseif d:IsA("TextBox") then
                d.TextColor3 = theme.Text
                d.PlaceholderColor3 = theme.Muted
                if d.BackgroundTransparency < 1 then
                    d.BackgroundColor3 = theme.Surface2
                end
            elseif d:IsA("ScrollingFrame") then
                d.ScrollBarImageColor3 = theme.Accent
            elseif d:IsA("Frame") and d.BackgroundTransparency < 1 and oldAccent and closeTo(d.BackgroundColor3, oldAccent) then
                d.BackgroundColor3 = theme.Accent
            elseif d:IsA("TextButton") then
                if d.BackgroundTransparency < 1 and oldAccent and closeTo(d.BackgroundColor3, oldAccent) then
                    d.BackgroundColor3 = theme.Accent
                end
                if oldAccent and closeTo(d.TextColor3, oldAccent) then
                    d.TextColor3 = theme.Accent
                end
            elseif d:IsA("TextLabel") then
                if oldAccent and closeTo(d.TextColor3, oldAccent) then
                    d.TextColor3 = theme.Accent
                end
            end
        end
    end

    if w then
        safe(function()
            local g = w.Gui
            w.Theme = theme
            if w.Main then w.Main.BackgroundColor3 = theme.Background end
            if w._accentBar then w._accentBar.BackgroundColor3 = theme.Accent end
            if w._glow then w._glow.ImageColor3 = theme.Accent end
            if w._sidebar then w._sidebar.BackgroundColor3 = theme.Surface end
            if w._topbar then w._topbar.BackgroundColor3 = theme.Background end
            if w._searchBox then
                w._searchBox.BackgroundColor3 = theme.Surface2
                w._searchBox.TextColor3 = theme.Text
                w._searchBox.PlaceholderColor3 = theme.Muted
                local sbst = w._searchBox:FindFirstChildOfClass("UIStroke"); if sbst then sbst.Color = theme.Outline end
            end
            if w._status then w._status.TextColor3 = theme.Muted end
            if w._statusDot then w._statusDot.BackgroundColor3 = theme.Success end
            if w._title then w._title.TextColor3 = theme.Text end
            if w._subtitle then w._subtitle.TextColor3 = theme.Muted end
            if w._minBtn then w._minBtn.BackgroundColor3 = theme.Surface2; w._minBtn.TextColor3 = theme.Muted; local mst=w._minBtn:FindFirstChildOfClass("UIStroke"); if mst then mst.Color = theme.Outline end end
            if w._closeBtn then w._closeBtn.BackgroundColor3 = theme.Surface2; w._closeBtn.TextColor3 = theme.Danger; local cst=w._closeBtn:FindFirstChildOfClass("UIStroke"); if cst then cst.Color = theme.Outline end end
            if w._brandIconText then w._brandIconText.TextColor3 = theme.Check or theme.Background end
            if w._brandLine then w._brandLine.BackgroundColor3 = theme.Outline end
            if w._sideTitle then w._sideTitle.TextColor3 = theme.Muted end
            if w._sideLine then w._sideLine.BackgroundColor3 = theme.Outline end
            if w._topLine then w._topLine.BackgroundColor3 = theme.Outline end
            if w._profile then w._profile.BackgroundColor3 = theme.Background; local pst=w._profile:FindFirstChildOfClass("UIStroke"); if pst then pst.Color = theme.Outline end end
            local wm = w._watermarkRef and w._watermarkRef()
            if wm and wm.Parent then wm.BackgroundColor3 = theme.Surface; wm.TextColor3 = theme.Text; local wst=wm:FindFirstChildOfClass("UIStroke"); if wst then wst.Color = theme.Outline end end
            local tip = Library._tooltip
            if tip and tip.Parent then tip.BackgroundColor3 = theme.Element; local tst=tip:FindFirstChildOfClass("UIStroke"); if tst then tst.Color = theme.Accent end; local tl=tip:FindFirstChild("Text"); if tl and tl:IsA("TextLabel") then tl.TextColor3 = theme.Text end end
            if w._avatar then w._avatar.BackgroundColor3 = theme.Accent end
            if w._avatarText then w._avatarText.TextColor3 = theme.Check or theme.Background end
            if w._pname then w._pname.TextColor3 = theme.Text end
            if w._psub then w._psub.TextColor3 = theme.Muted end
            local grad = w._accentBar and w._accentBar:FindFirstChildOfClass("UIGradient")
            if self.Gradient and self.Gradient.Enabled and theme.Accent2 then
                if not grad then grad = Instance.new("UIGradient"); grad.Parent = w._accentBar end
                grad.Enabled = true
                grad.Color = ColorSequence.new(theme.Accent, theme.Accent2)
                grad.Rotation = self.Gradient.Angle or 45
            elseif grad then
                grad.Enabled = false
            end
            if w._content then w._content.BackgroundColor3 = theme.Background end
            if w._tabList then w._tabList.BackgroundColor3 = theme.Surface end
            if w._pages then w._pages.BackgroundColor3 = theme.Background end
            -- tabs / groups
            for _,tab in ipairs(w.Tabs or {}) do
                local active = (w.CurrentTab == tab)
                if tab.Page then tab.Page.ScrollBarImageColor3 = theme.Accent end
                if tab.Button then
                    tab.Button.BackgroundColor3 = active and theme.Element or theme.Surface
                    tab.Button.TextColor3 = active and theme.Text or theme.Muted
                end
                if tab._indicator then tab._indicator.Visible = active; tab._indicator.BackgroundColor3 = theme.Accent end
                if tab._iconLbl then tab._iconLbl.TextColor3 = active and theme.Accent or theme.Muted end
                if tab._noResults then tab._noResults.TextColor3 = theme.Muted end
                for _,grp in ipairs(tab._groups or {}) do
                    if grp.Holder then grp.Holder.BackgroundColor3 = theme.Section end
                    if grp._title then grp._title.TextColor3 = theme.Text end
                end
            end
            repaintGui(g)
        end)
    end

    -- component refreshers (live theme switch)
    for _,fn in ipairs(self._refreshers or {}) do
        pcall(fn, theme)
    end

    self._lastOutline = theme.Outline
    if notify == true then
        pcall(function() self:Notify({Title="Theme", Description="Applied "..tostring(name), Type="info", Time=2}) end)
    end
end

function Library:SetAccent(color)
    if typeof(color) ~= "Color3" then return end
    local t = {}
    for k,v in pairs(self.Theme) do t[k]=v end
    t.Accent = color
    t.AccentDark = Color3.new(color.R*0.75, color.G*0.75, color.B*0.75)
    local name = (self.ThemeName or "Custom") .. " (Custom)"
    self.Themes[name] = fillTheme(t)
    self:ApplyTheme(name)
end

function Library:SetGradient(opts)
    if type(opts) ~= "table" then return end
    if opts.Enabled ~= nil then self.Gradient.Enabled = opts.Enabled and true or false end
    if opts.Angle ~= nil then self.Gradient.Angle = tonumber(opts.Angle) or self.Gradient.Angle end
    -- re-apply current theme to refresh gradient/accents
    local n = self.ThemeName
    if n and self.Themes[n] then
        self:ApplyTheme(n, false)
    else
        local t = self.Theme
        if t then
            local name = t.Name or n or "Custom"
            self.Themes[name] = t
            self.ThemeName = name
            self:ApplyTheme(name, false)
        end
    end
end

-- Config & Theme builder helpers
function Library:BuildConfigSection(tab, opts)
    opts = opts or {}
    local group = tab:AddRightGroupbox(opts.Title or "Configuration")
    local nameBox = group:AddTextbox("ConfigName",{Text="Config name", Default=opts.DefaultName or "default", Placeholder="default"})
    group:AddButton({Text="Save config", Func=function() self:SaveConfig(nameBox.Value or "default") end})
    group:AddButton({Text="Load config", Func=function() local ok,err=self:LoadConfig(nameBox.Value or "default"); if not ok then self:Notify({Title="Config",Description="Load failed: "..tostring(err),Type="error"}) end end})
    group:AddButton({Text="Delete config", Func=function() local ok,err=self:DeleteConfig(nameBox.Value or "default"); if ok then self:Notify({Title="Config",Description="Deleted config",Type="warn"}) else self:Notify({Title="Config",Description=tostring(err),Type="error"}) end end, Risky=true, DoubleClick=true})
    group:AddButton({Text="Refresh list", Variant="secondary", Func=function()
        if group._list then group._list:SetValues(self:GetConfigList()) end
        self:Notify({Title="Config",Description="Config list refreshed.",Type="info"})
    end})
    local list = group:AddDropdown("ConfigList",{Text="Configs", Values=self:GetConfigList(), Default=nil})
    group._list = list
    group:AddButton({Text="Load selected", Func=function() if list.Value then self:LoadConfig(list.Value) end end})
    group:AddButton({Text="Export to clipboard", Variant="secondary", Func=function() local s,err=self:ExportConfig(); if s then if setclipboard then pcall(setclipboard,s) end self:Notify({Title="Config",Description="Exported to clipboard",Type="success"}) else self:Notify({Title="Config",Description=tostring(err),Type="error"}) end end})
    group:AddButton({Text="Import from clipboard", Variant="secondary", Func=function() if getclipboard then local ok,err=self:ImportConfig(getclipboard()); if not ok then self:Notify({Title="Config",Description=tostring(err),Type="error"}) end else self:Notify({Title="Config",Description="Clipboard unavailable",Type="error"}) end end})
    group:AddToggle("AutoSaveConfig",{Text="Auto-save (on change)", Default=false, Callback=function(v) self._autoSave=v end})
    return group
end

function Library:BuildThemeSection(tab, opts)
    opts = opts or {}
    local group = tab:AddLeftGroupbox(opts.Title or "Theme")
    local names = {}
    for k,_ in pairs(self.Themes) do table.insert(names,k) end
    table.sort(names)
    group:AddDropdown("ThemeSelect",{Text="Theme", Values=names, Default=self.ThemeName or "Mono", Callback=function(v) self:ApplyTheme(v) end})
    group:AddDropdown("FontSelect",{Text="Font", Values={"Gotham","GothamMedium","Arial","Ubuntu","SourceSans"}, Default="Gotham", Callback=function(v) self:SetFont(v) end})
    group:AddSlider("UIScale",{Text="UI Scale", Min=70, Max=140, Default=math.floor((self._scale or 1)*100), Rounding=0, Suffix="%", Callback=function(v) local s=v/100; self._scale=s; if self._window then self._window:SetScale(s) end end})
    group:AddToggle("GradientAccent",{Text="Gradient accent", Default=false, Callback=function(v) self:SetGradient({Enabled = v}) end})
    group:AddSlider("GradientAngle",{Text="Gradient angle", Min=0, Max=360, Default=45, Rounding=0, Suffix="°", Callback=function(v) self:SetGradient({Angle = v}) end})
    group:AddButton({Text="Apply gradient", Variant="secondary", Func=function() self:SetGradient({Enabled = self.Gradient.Enabled, Angle = self.Gradient.Angle}) end})
    group:AddColorPicker("AccentColor",{Text="Accent color", Default=self.Theme.Accent, Callback=function(c) self:SetAccent(c) end})
    group:AddButton({Text="Copy theme (clipboard)", Variant="secondary", Func=function()
        local t=self.Theme
        local payload = HttpService:JSONEncode({Name=self.ThemeName,Accent={t.Accent.R,t.Accent.G,t.Accent.B},Accent2={t.Accent2.R,t.Accent2.G,t.Accent2.B},Background={t.Background.R,t.Background.G,t.Background.B},Surface={t.Surface.R,t.Surface.G,t.Surface.B},Text={t.Text.R,t.Text.G,t.Text.B}})
        if setclipboard then pcall(setclipboard,payload) end
        self:Notify({Title="Theme",Description="Theme copied to clipboard.",Type="success"})
    end})
    group:AddButton({Text="Paste theme (clipboard)", Variant="secondary", Func=function()
        if not getclipboard then self:Notify({Title="Theme",Description="Clipboard unavailable",Type="error"}) return end
        local ok,dec = pcall(function() return HttpService:JSONDecode(getclipboard()) end)
        if not ok or type(dec)~="table" then self:Notify({Title="Theme",Description="Invalid theme data",Type="error"}) return end
        local function c(a) if type(a)=="table" then return Color3.new(a[1] or 0,a[2] or 0,a[3] or 0) end end
        local t = {Name=dec.Name or "Imported", Accent=c(dec.Accent), Accent2=c(dec.Accent2), Background=c(dec.Background), Surface=c(dec.Surface), Text=c(dec.Text)}
        local name = t.Name or "Imported"
        self.Themes[name]=fillTheme(t); self:ApplyTheme(name)
        self:Notify({Title="Theme",Description="Theme imported: "..name,Type="success"})
    end})
    group:AddToggle("DimBackground",{Text="Dim background", Default=false, Callback=function(v) if self._window then self._window:SetDimBackground(v) end end})
    group:AddButton({Text="Reset to Mono", Variant="secondary", Func=function() self:ApplyTheme("Mono") end})
    return group
end

return Library


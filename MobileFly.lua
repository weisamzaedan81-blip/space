--[[
╔══════════════════════════════════════════════════════════════════════════════╗
║                                                                              ║
║    ███████╗ ███████╗  ██████╗       MOBILEFLY PRO  ·  v3.0.0  "AURORA"        ║
║    ╚══███╔╝ ██╔════╝ ██╔═══██╗      Flight & Utility Suite for Roblox         ║
║      ███╔╝  █████╗   ██║   ██║                                               ║
║     ███╔╝   ██╔══╝   ██║   ██║      Engineered by Zeo  ·  Telegram: @zeo_3   ║
║    ███████╗ ███████╗  ╚██████╔╝                                              ║
║    ╚══════╝ ╚══════╝   ╚═════╝                                               ║
╚══════════════════════════════════════════════════════════════════════════════╝

    ── ARCHITECTURE ──────────────────────────────────────────────────────────────
    01  Core       Services, configuration, state machine and persistence.
    02  Theme      Twelve tokenised palettes + optional custom accent hue.
    03  UI Kit     Toggle / Slider / Action / Tile / Stat / Chip / Search kit.
    04  Chrome     Top bar, grouped sidebar, glass window, HUD dock, compass.
    05  Modules    Flight · Movement · Guard · World · Radar · Perf · Tasks.
    06  Access     Server-side licence verification with attempt lockout.

    ── HIGHLIGHTS OF 3.0 ─────────────────────────────────────────────────────────
    • Command palette  (Ctrl+K)  – search and run any action instantly.
    • Live FPS sparkline inside the top bar, plus a full performance page.
    • Waypoints  – save named locations, track them with a live compass.
    • Flight engine v3 – acceleration curve, hover assist, adaptive trail.
    • Custom accent hue  – recolour the whole suite from one slider.
    • Session telemetry – uptime, distance flown, teleports, interactions.

    ── SHORTCUTS ─────────────────────────────────────────────────────────────────
    F6 Panel   F7 Flight   F8 NoClip   Insert HUD dock   Ctrl+K Command palette

    ── NOTE ──────────────────────────────────────────────────────────────────────
    CLIENT-SIDE utility only. It cannot move other players, write server values
    or grant items. Always respect the rules of the game you play.
]]

--══════════════════════════════════════════════════════════════════════════════
--  [01]  CORE · SERVICES
--══════════════════════════════════════════════════════════════════════════════

local Players         = game:GetService("Players")
local UIS             = game:GetService("UserInputService")
local RunService      = game:GetService("RunService")
local TweenService    = game:GetService("TweenService")
local Lighting        = game:GetService("Lighting")
local HttpService     = game:GetService("HttpService")
local VirtualUser     = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local Stats           = game:GetService("Stats")

local Player = Players.LocalPlayer

local GUIRoot = Player:WaitForChild("PlayerGui")
if typeof(gethui) == "function" then
    local OkH, Hidden = pcall(gethui)
    if OkH and typeof(Hidden) == "Instance" then GUIRoot = Hidden end
end

--══════════════════════════════════════════════════════════════════════════════
--  [02]  CORE · CONFIGURATION
--══════════════════════════════════════════════════════════════════════════════

local Config = {
    Name             = "Zeo",
    Product          = "MobileFly Pro",
    Version          = "3.0.0",
    Codename         = "AURORA",

    KeySystemEnabled = true,
    MaxKeyAttempts   = 5,
    KeyLockSeconds   = 20,

    TelegramUser     = "zeo_3",
    TelegramURL      = "https://t.me/zeo_3",
    VerifyURL        = "https://api.zaio1.serv00.net/verify",

    SaveFile         = "MobileFly_Z3.json",
    KeyFile          = "MobileFly_Z3.key",
}

--══════════════════════════════════════════════════════════════════════════════
--  [03]  THEME ENGINE · 12 PALETTES
--══════════════════════════════════════════════════════════════════════════════

local function C(R, G, B) return Color3.fromRGB(R, G, B) end

local Palettes     = {}
local PaletteOrder = {}
local PaletteNames = {}

local function AddPalette(Key, Name, D)
    Palettes[Key] = {
        Bg        = C(D[1],  D[2],  D[3] ),
        Sidebar   = C(D[4],  D[5],  D[6] ),
        Panel     = C(D[7],  D[8],  D[9] ),
        Card      = C(D[10], D[11], D[12]),
        Primary   = C(D[13], D[14], D[15]),
        Secondary = C(D[16], D[17], D[18]),
        Glow      = C(D[19], D[20], D[21]),
        Ok        = C(D[22], D[23], D[24]),
        Text      = C(D[25], D[26], D[27]),
        Muted     = C(D[28], D[29], D[30]),
    }
    PaletteOrder[#PaletteOrder + 1] = Key
    PaletteNames[Key] = Name
end

--   KEY         NAME          Bg / Sidebar / Panel / Card / Primary / Secondary / Glow / Ok / Text / Muted
AddPalette("ZeoDark", "أوبسيديان", {  8, 9,15,  12,14,23,  17,20,32,  25,29,46,  138, 92,255,  64,214,255,  255, 90,170,  58,232,160,  240,243,255,  140,150,182 })
AddPalette("Aurora",  "الشفق",     {  7,10,20,  11,17,30,  15,23,40,  22,33,56,  120,255,214, 122,162,255,  216,130,255,  96,240,168,  238,248,255,  134,158,190 })
AddPalette("Ice",     "جليدي",     {  6,13,20,  10,22,34,  14,31,48,  21,44,66,   56,189,248,  125,240,255,  99,102,241,  74,222,190,  236,250,255,  132,168,190 })
AddPalette("Blood",   "قرمزي",     { 16, 7,12,  26,11,19,  37,15,27,  54,22,38,  244, 63, 94,  251,146, 60,  217, 70,239,  74,222,150,  255,242,246,  186,142,158 })
AddPalette("Matrix",  "زمردي",     {  5,12,10,   8,20,16,  11,29,23,  17,43,34,   16,185,129,  110,231,183,  34,211,238,  132,245,140,  232,255,246,  118,170,150 })
AddPalette("Gold",    "ذهبي",      { 14,11, 6,  24,19,10,  35,28,14,  52,41,20,  245,176, 40,  253,224,130,  249,115, 22,  163,230, 53,  255,248,232,  192,170,124 })
AddPalette("Ocean",   "محيطي",     {  5,10,24,   9,18,40,  13,27,58,  21,40,84,   59,130,246,   34,211,238,  139, 92,246,  52,211,153,  236,244,255,  140,165,210 })
AddPalette("Sakura",  "ساكورا",    { 19, 9,16,  31,14,26,  44,20,37,  64,30,54,  244,114,182,  251,207,232,  168, 85,247,  134,239,172,  255,240,248,  206,156,186 })
AddPalette("Sunset",  "غروب",      { 16, 8,14,  28,12,24,  41,17,35,  60,26,48,  251,113, 62,  253,200, 72,  236, 72,153,  110,231,160,  255,244,238,  203,154,146 })
AddPalette("Royal",   "ملكي",      { 10, 8,22,  16,13,36,  22,18,50,  33,27,73,  168, 85,247,  245,158, 11,  124, 58,237,  52,211,153,  244,241,255,  156,146,196 })
AddPalette("Crimson", "ياقوتي",    { 18, 8,10,  30,12,16,  42,17,22,  62,25,32,  225, 29, 72,  251, 75, 86,  190, 18, 60,  74,222,150,  255,240,242,  190,142,148 })
AddPalette("Arctic",  "قطبي",      { 10,13,18,  16,21,28,  23,30,40,  33,43,56,  216,229,255,  122,162,255,  148,197,255,  86,221,176,  242,247,255,  146,160,182 })

local DangerColor = C(228, 60, 92)

--══════════════════════════════════════════════════════════════════════════════
--  [04]  CORE · STATE & PERSISTENCE
--══════════════════════════════════════════════════════════════════════════════

local OrigGravity = workspace.Gravity
local Cam0        = workspace.CurrentCamera
local OrigFOV     = Cam0 and Cam0.FieldOfView or 70
local OrigWalk, OrigJump = 16, 50
local OrigZoomMax, OrigZoomMin = Player.CameraMaxZoomDistance, Player.CameraMinZoomDistance
local SessionStartedAt = os.clock()

local State = {
    Authorized   = not Config.KeySystemEnabled,

    -- Appearance ------------------------------------------------
    Palette      = "ZeoDark",
    CustomHue    = false,
    HueValue     = 265,
    UIScale      = 100,
    Glass        = 8,
    Particles    = true,
    AnimBorder   = true,
    ShowHUD      = true,
    CompactTop   = false,

    -- Flight ----------------------------------------------------
    Flying       = false,
    Speed        = 70,
    Smooth       = true,
    Accel        = true,
    Hover        = false,
    FlyTrail     = true,
    Camera3D     = true,
    AutoReFly    = false,
    Up           = false,
    Down         = false,

    -- Movement --------------------------------------------------
    WalkSpeed    = 16,
    JumpPower    = 50,
    Gravity      = math.floor(OrigGravity + 0.5),
    WalkSet      = false,
    JumpSet      = false,
    GravSet      = false,

    -- Guard / World ---------------------------------------------
    NoClip       = false,
    GodMode      = false,
    SafeSpot     = true,
    AntiAFK      = false,
    Fullbright   = false,
    NoFog        = false,
    TimeSet      = false,
    Time         = 14,
    Aura         = false,
    Rainbow      = false,
    FOV          = math.floor(OrigFOV + 0.5),
    FOVSet       = false,
    InfJump      = false,
    TapTP        = false,
    AutoClick    = false,
    CustomZoom   = false,

    -- Utility / UI ----------------------------------------------
    AutoSave     = false,
    SmoothTP        = true,
    Minimized    = false,
    LowHealthAlert  = false,
    LowHealthLimit  = 30,
    FPSAlert        = false,
    FPSAlertLimit   = 25,
    RadarRange      = 250,
    RadarVisible    = true,

    -- Telemetry -------------------------------------------------
    FPS          = 60,
    Ping         = 0,
    Memory       = 0,
    SessionTele  = { Distance = 0, Teleports = 0, Interactions = 0, Flights = 0 },
}

local SaveKeys = {
    "Palette","CustomHue","HueValue","UIScale","Glass","Particles","AnimBorder","ShowHUD","CompactTop",
    "Speed","Smooth","Accel","Hover","Camera3D","FlyTrail","AutoReFly",
    "SafeSpot","SmoothTP","LowHealthAlert","LowHealthLimit","FPSAlert","FPSAlertLimit",
    "RadarRange","RadarVisible",
}

local function SaveConfig()
    if typeof(writefile) ~= "function" then return false end
    local Data = {}
    for _, K in ipairs(SaveKeys) do Data[K] = State[K] end
    Data._version = Config.Version
    Data._stamp   = os.date("!%Y-%m-%dT%H:%M:%SZ")
    local Ok = pcall(function()
        writefile(Config.SaveFile, HttpService:JSONEncode(Data))
    end)
    return Ok
end

local function LoadConfig()
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return false end
    if not isfile(Config.SaveFile) then return false end
    local Ok, Raw = pcall(readfile, Config.SaveFile)
    if not Ok or typeof(Raw) ~= "string" then return false end
    local DecOK, Data = pcall(function() return HttpService:JSONDecode(Raw) end)
    if not DecOK or typeof(Data) ~= "table" then return false end
    for _, K in ipairs(SaveKeys) do
        if Data[K] ~= nil and typeof(Data[K]) == typeof(State[K]) then
            State[K] = Data[K]
        end
    end
    return true
end

LoadConfig()
if not Palettes[State.Palette] then State.Palette = "ZeoDark" end
State.Speed = math.clamp(State.Speed, 10, 300)
State.UIScale = math.clamp(State.UIScale, 70, 125)
State.Glass = math.clamp(State.Glass, 0, 50)
State.RadarRange = math.clamp(State.RadarRange, 50, 1000)

--══════════════════════════════════════════════════════════════════════════════
--  [05]  CORE · PALETTE RESOLUTION (supports custom accent hue)
--══════════════════════════════════════════════════════════════════════════════

local P = Palettes[State.Palette]

local function ResolvePalette(KeyName)
    local Base = Palettes[KeyName] or Palettes.ZeoDark
    if not State.CustomHue then return Base end

    local H = (State.HueValue % 360) / 360
    local Mix = {
        Bg        = Base.Bg,
        Sidebar   = Base.Sidebar,
        Panel     = Base.Panel,
        Card      = Base.Card,
        Text      = Base.Text,
        Muted     = Base.Muted,
        Ok        = Base.Ok,
        Primary   = Color3.fromHSV(H, 0.68, 1),
        Secondary = Color3.fromHSV((H + 0.09) % 1, 0.42, 1),
        Glow      = Color3.fromHSV((H + 0.82) % 1, 0.62, 1),
    }
    return Mix
end

local ActiveTabName = "الرئيسية"

--══════════════════════════════════════════════════════════════════════════════
--  [06]  CORE · CLEANUP & ROOT INSTANCE
--══════════════════════════════════════════════════════════════════════════════

pcall(function() RunService:UnbindFromRenderStep("ZeoFly") end)
pcall(function() RunService:UnbindFromRenderStep("ZeoHUD") end)

for _, Name in ipairs({ "ZeoScriptGUI", "ZeoScriptGUI_V3" }) do
    local Old = GUIRoot:FindFirstChild(Name)
    if Old then pcall(function() Old:Destroy() end) end
end

local GUI = Instance.new("ScreenGui")
GUI.Name             = "ZeoScriptGUI_V3"
GUI.ResetOnSpawn     = false
GUI.DisplayOrder     = 1000
GUI.IgnoreGuiInset   = true
GUI.ZIndexBehavior   = Enum.ZIndexBehavior.Sibling
GUI.Parent           = GUIRoot

--══════════════════════════════════════════════════════════════════════════════
--  [07]  CORE · SHARED REGISTRIES
--══════════════════════════════════════════════════════════════════════════════

local Global, PageConns, Toggles = {}, {}, {}
local Themed, Grads, GradRefs = {}, {}, {}
local Pages = {}
local Commands = {}          -- command palette registry
local Runtime = {}           -- cross-module handles (radar, compass, etc.)

local Notify, RefreshTabs, UpdateHUD, SyncToggles, LiveUpdate, RefreshCompass, RefreshWaypoints

local function Keep(Conn)
    if Conn then Global[#Global + 1] = Conn end
    return Conn
end

local function HoldConn(Conn)
    if Conn then PageConns[#PageConns + 1] = Conn end
    return Conn
end

--══════════════════════════════════════════════════════════════════════════════
--  [08]  UI KIT · PRIMITIVES
--══════════════════════════════════════════════════════════════════════════════

local function Make(ClassName, Props)
    local Par
    local I = Instance.new(ClassName)
    for K, V in pairs(Props) do
        if K == "Parent" then Par = V else I[K] = V end
    end
    I.Parent = Par
    return I
end

local function Corner(Obj, R)
    local U = Instance.new("UICorner")
    U.CornerRadius = UDim.new(0, R or 8)
    U.Parent = Obj
    return U
end

local function Stroke(Obj, Col, Th, Tr)
    local S = Instance.new("UIStroke")
    S.Color = Col or Color3.new(1, 1, 1)
    S.Thickness = Th or 1
    S.Transparency = Tr or 0
    S.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    S.Parent = Obj
    return S
end

local function TL(ParentObj, Text, Size, Col, Font, Extra)
    local Props = {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = tostring(Text or ""),
        TextSize = Size or 12,
        TextColor3 = Col or Color3.new(1, 1, 1),
        Font = Font or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        RichText = false,
        Parent = ParentObj,
    }
    if Extra then for K, V in pairs(Extra) do Props[K] = V end end
    return Make("TextLabel", Props)
end

local function Bind(Obj, Prop, Key)
    Themed[#Themed + 1] = { Obj, Prop, Key }
    return Obj
end

local function GradSeq()
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0,   P.Primary),
        ColorSequenceKeypoint.new(0.5, P.Secondary),
        ColorSequenceKeypoint.new(1,   P.Glow),
    })
end

local function SpinGrad(Grad, Dur)
    Grad.Color = GradSeq()
    local T = TweenService:Create(Grad, TweenInfo.new(Dur or 4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
    T:Play()
    Grads[#Grads + 1] = T
    GradRefs[#GradRefs + 1] = { Grad, Dur or 4 }
    return T
end

local function Fade(Obj, Time, Style, Dir, Props)
    local T = TweenService:Create(Obj, TweenInfo.new(Time or 0.2, Style or Enum.EasingStyle.Quad, Dir or Enum.EasingDirection.Out), Props)
    T:Play()
    return T
end

local function AddPress(Btn, Target)
    local Sc = Target:FindFirstChildOfClass("UIScale")
    if not Sc then
        Sc = Instance.new("UIScale")
        Sc.Parent = Target
    end
    local function Down()
        TweenService:Create(Sc, TweenInfo.new(0.07, Enum.EasingStyle.Quad), { Scale = 0.95 }):Play()
    end
    local function Up()
        TweenService:Create(Sc, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()
    end
    Btn.MouseButton1Down:Connect(Down)
    Btn.MouseButton1Up:Connect(Up)
    Btn.MouseLeave:Connect(Up)
    Btn.TouchTap:Connect(function() Down(); task.delay(0.09, Up) end)
    return Sc
end

local function CopyText(Txt)
    local Fn = setclipboard or toclipboard or set_clipboard
    if typeof(Fn) == "function" then
        local Ok = pcall(Fn, tostring(Txt))
        return Ok
    end
    return false
end

local function OpenTelegram()
    local Opened = false
    local Opener = open_url or openurl
    if typeof(Opener) == "function" then Opened = pcall(Opener, Config.TelegramURL) end
    local Copied = CopyText("@" .. Config.TelegramUser)
    if Opened then Notify("تلجرام", "تم فتح @" .. Config.TelegramUser, P.Ok)
    elseif Copied then Notify("تلجرام", "تم نسخ @" .. Config.TelegramUser, P.Secondary)
    else Notify("تلجرام", "@" .. Config.TelegramUser, P.Primary) end
end

local function Human(n)
    n = tonumber(n) or 0
    if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fk", n / 1e3) end
    return tostring(math.floor(n + 0.5))
end

local function ClockString(Secs)
    Secs = math.max(0, math.floor(Secs or 0))
    local H = math.floor(Secs / 3600)
    local M = math.floor((Secs % 3600) / 60)
    local S = Secs % 60
    if H > 0 then return string.format("%d:%02d:%02d", H, M, S) end
    return string.format("%02d:%02d", M, S)
end

--══════════════════════════════════════════════════════════════════════════════
--  [09]  THEME ENGINE · APPLY (live re-skin)
--══════════════════════════════════════════════════════════════════════════════

local function ApplyTheme()
    -- 1. repaint every registered property
    for I = #Themed, 1, -1 do
        local Entry = Themed[I]
        local Obj, Prop, Key = Entry[1], Entry[2], Entry[3]
        if not Obj or not Obj.Parent then
            table.remove(Themed, I)
        else
            local Col = P[Key]
            if Col then
                local Ok = pcall(function() Obj[Prop] = Col end)
                if not Ok then table.remove(Themed, I) end
            end
        end
    end

    -- 2. refresh every animated gradient colour sequence
    for I = #GradRefs, 1, -1 do
        local Entry = GradRefs[I]
        local Grad = Entry[1]
        if not Grad or not Grad.Parent then
            table.remove(GradRefs, I)
        else
            pcall(function() Grad.Color = GradSeq() end)
        end
    end

    -- 3. refresh stroke colours that inherit from the palette
    if Runtime.Strokes then
        for I = #Runtime.Strokes, 1, -1 do
            local Entry = Runtime.Strokes[I]
            local St, Key = Entry[1], Entry[2]
            if not St or not St.Parent then
                table.remove(Runtime.Strokes, I)
            elseif P[Key] then
                pcall(function() St.Color = P[Key] end)
            end
        end
    end

    if Runtime.Aura then pcall(function() Runtime.Aura.FillColor = P.Primary; Runtime.Aura.OutlineColor = P.Secondary end) end
    if Runtime.RefreshTrail then pcall(Runtime.RefreshTrail) end

    if RefreshTabs then pcall(RefreshTabs) end
    if UpdateHUD then pcall(UpdateHUD) end
end

local function TrackStroke(St, Key)
    Runtime.Strokes = Runtime.Strokes or {}
    Runtime.Strokes[#Runtime.Strokes + 1] = { St, Key }
    return St
end

--══════════════════════════════════════════════════════════════════════════════
--  [10]  UI KIT · TOAST NOTIFICATION SYSTEM
--══════════════════════════════════════════════════════════════════════════════

local NotifyHolder = Make("Frame", {
    Name = "ZeoTostStack",
    Size = UDim2.fromOffset(286, 340),
    Position = UDim2.new(0, 14, 0, 74),
    BackgroundTransparency = 1,
    ZIndex = 140,
    Parent = GUI,
})

Make("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Left,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    Parent = NotifyHolder,
})

local NotifyOrder = 0

local function GlyphFor(Col)
    if Col == P.Ok then return "✓" end
    if Col == DangerColor then return "!" end
    if Col == P.Glow then return "★" end
    if Col == P.Secondary then return "◆" end
    return "•"
end

local function Dismiss(Card, Instant)
    if not Card or not Card.Parent then return end
    Card:SetAttribute("Dismissed", true)
    if Instant then Card:Destroy(); return end
    pcall(function()
        Fade(Card, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, -12, 0, 0),
        })
    end)
    task.delay(0.22, function()
        if Card and Card.Parent then Card:Destroy() end
    end)
end

Notify = function(TitleText, SubText, Accent, Duration)
    if not GUI or not GUI.Parent then return end
    Duration = Duration or 2.8
    local Col = Accent or P.Secondary
    NotifyOrder += 1

    -- فقل: نحتفظ بأربعة إشعارات فقط
    local Existing = {}
    for _, Ch in ipairs(NotifyHolder:GetChildren()) do
        if Ch:IsA("Frame") then Existing[#Existing + 1] = Ch end
    end
    if #Existing >= 4 then
        table.sort(Existing, function(A, B) return A.LayoutOrder < B.LayoutOrder end)
        for I = 1, #Existing - 3 do Dismiss(Existing[I], true) end
    end

    local Wrap = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        LayoutOrder = NotifyOrder,
        Parent = NotifyHolder,
    })

    local Card = Make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, -320, 0, 0),
        BackgroundColor3 = P.Panel,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        Parent = Wrap,
    })
    Corner(Card, 12)
    local CardStroke = Stroke(Card, Col, 1.2, 0.55)

    -- شريط لوني على الحافة
    local Rail = Make("Frame", {
        Size = UDim2.new(0, 3, 1, -14),
        Position = UDim2.new(0, 0, 0, 7),
        BackgroundColor3 = Col,
        BorderSizePixel = 0,
        Parent = Card,
    })
    Corner(Rail, 2)

    -- أيقونة
    local Plate = Make("Frame", {
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(0, 12, 0.5, -15),
        BackgroundColor3 = Col,
        BackgroundTransparency = 0.86,
        BorderSizePixel = 0,
        Parent = Card,
    })
    Corner(Plate, 9)
    TrackStroke(Stroke(Plate, Col, 1, 0.5), "Panel")
    TL(Plate, GlyphFor(Col), 13, Col, Enum.Font.GothamBold, {
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    -- نصوص
    TL(Card, TitleText, 12, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.new(0, 50, 0, 11),
        Size = UDim2.new(1, -64, 0, 15),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    if SubText and SubText ~= "" then
        TL(Card, SubText, 10, P.Muted, Enum.Font.GothamMedium, {
            Position = UDim2.new(0, 50, 0, 29),
            Size = UDim2.new(1, -64, 0, 22),
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end

    -- شريط تقدّم
    local ProgBG = Make("Frame", {
        Size = UDim2.new(1, -24, 0, 2),
        Position = UDim2.new(0, 12, 1, -8),
        BackgroundColor3 = Col,
        BackgroundTransparency = 0.82,
        BorderSizePixel = 0,
        Parent = Card,
    })
    Corner(ProgBG, 2)
    local Prog = Make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Col,
        BorderSizePixel = 0,
        Parent = ProgBG,
    })
    Corner(Prog, 2)

    -- دخول
    TweenService:Create(Card, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0),
    }):Play()
    TweenService:Create(Prog, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 1, 0),
    }):Play()

    local Btn = Make("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Parent = Card,
    })
    Btn.Activated = nil
    Btn.MouseButton1Click:Connect(function() Dismiss(Card) end)

    task.delay(Duration, function() Dismiss(Card) end)
    return Card
end

--══════════════════════════════════════════════════════════════════════════════
--  [11]  UI KIT · DRAG HELPER
--══════════════════════════════════════════════════════════════════════════════

local function MakeDraggable(Object, Handle, OnTap)
    Handle = Handle or Object
    local Dragging, Moved = false, false
    local StartPos, StartInput

    local function Press()
        Dragging, Moved = true, false
        StartPos = Object.Position
        local Inp = UIS:GetMouseLocation()
        StartInput = Vector2.new(Inp.X, Inp.Y)
    end

    local function Move(Input)
        if not Dragging then return end
        local Now = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = Now - StartInput
        if math.abs(Delta.X) + math.abs(Delta.Y) > 6 then Moved = true end
        if Moved then
            Object.Position = UDim2.new(
                StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function Release()
        if Dragging and not Moved and OnTap then pcall(OnTap) end
        Dragging = false
    end

    Handle.InputBegan:Connect(function(Inp)
        if Inp.UserInputType == Enum.UserInputType.MouseButton1 or Inp.UserInputType == Enum.UserInputType.Touch then
            Press()
            Keep(UIS.InputEnded:Connect(function(E)
                if E.UserInputType == Enum.UserInputType.MouseButton1 or E.UserInputType == Enum.UserInputType.Touch then
                    Release()
                end
            end))
        end
    end)
    Keep(UIS.InputChanged:Connect(function(Inp)
        if Inp.UserInputType == Enum.UserInputType.MouseMovement or Inp.UserInputType == Enum.UserInputType.Touch then
            Move(Inp)
        end
    end))
end

--══════════════════════════════════════════════════════════════════════════════
--  [12]  BRAND MARK · rotating diamond core with orbiting nodes
--══════════════════════════════════════════════════════════════════════════════

local function CreateLogo(ParentObj, SizePx, FontPx)
    SizePx = SizePx or 36
    local Holder = Make("Frame", {
        Size = UDim2.fromOffset(SizePx, SizePx),
        BackgroundTransparency = 1,
        Parent = ParentObj,
    })

    -- الهالة الخارجية
    local Halo = Make("Frame", {
        Size = UDim2.fromScale(1.35, 1.35),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = P.Primary,
        BackgroundTransparency = 0.93,
        BorderSizePixel = 0,
        Parent = Holder,
    })
    Corner(Halo, math.floor(SizePx * 0.5))
    Bind(Halo, "BackgroundColor3", "Primary")

    -- الحلقة الخارجية المتدرّجة
    local Ring = Make("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = Holder,
    })
    Corner(Ring, math.floor(SizePx * 0.30))
    local RingG = Make("UIGradient", { Parent = Ring })
    SpinGrad(RingG, 5.5)
    local RingStroke = Stroke(Ring, P.Primary, math.max(1.2, SizePx * 0.055), 0.05)
    TrackStroke(RingStroke, "Primary")

    -- مربّع داخلي مائل (الجوهرة)
    local Core = Make("Frame", {
        Size = UDim2.fromScale(0.54, 0.54),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Rotation = 45,
        BackgroundColor3 = P.Primary,
        BorderSizePixel = 0,
        Parent = Holder,
    })
    Corner(Core, math.max(2, math.floor(SizePx * 0.11)))
    local CoreG = Make("UIGradient", { Parent = Core, Rotation = 45 })
    SpinGrad(CoreG, 2.6)

    -- نقطة مركزية بيضاء
    local Dot = Make("Frame", {
        Size = UDim2.fromScale(0.15, 0.15),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C(255, 255, 255),
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Parent = Holder,
    })
    Corner(Dot, math.floor(SizePx * 0.1))

    -- 4 أقمار مدارية
    local Orbits = {}
    for I = 1, 4 do
        local Ang = (I - 1) * (math.pi / 2)
        local R = SizePx * 0.42
        local Node = Make("Frame", {
            Size = UDim2.fromOffset(math.max(2, math.floor(SizePx * 0.10)), math.max(2, math.floor(SizePx * 0.10))),
            Position = UDim2.fromScale(0.5 + math.cos(Ang) * 0.5 * (R / (SizePx / 2)), 0.5 + math.sin(Ang) * 0.5 * (R / (SizePx / 2))),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = P.Secondary,
            BorderSizePixel = 0,
            Parent = Holder,
        })
        Corner(Node, math.floor(SizePx * 0.05))
        Bind(Node, "BackgroundColor3", (I % 2 == 0) and "Secondary" or "Glow")
        Orbits[#Orbits + 1] = Node
    end

    -- نبض كل قمر
    task.spawn(function()
        local T = 0
        while Holder.Parent do
            T += 0.06
            for I, Node in ipairs(Orbits) do
                if Node.Parent then
                    local S = 1 + math.sin(T * 2.4 + I * 0.9) * 0.22
                    Node.Size = UDim2.fromOffset(math.max(2, math.floor(SizePx * 0.10 * S)), math.max(2, math.floor(SizePx * 0.10 * S)))
                end
            end
            task.wait(0.06)
        end
    end)

    -- تنفّس
    local Sc = Make("UIScale", { Scale = 1, Parent = Holder })
    task.spawn(function()
        while Holder.Parent do
            TweenService:Create(Sc, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1.05 }):Play()
            task.wait(1.7)
            if not Holder.Parent then break end
            TweenService:Create(Sc, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1 }):Play()
            task.wait(1.7)
        end
    end)

    return Holder
end

--══════════════════════════════════════════════════════════════════════════════
--  [13]  CHROME · FLOATING LAUNCHER
--══════════════════════════════════════════════════════════════════════════════

local Float = Make("TextButton", {
    Name = "ZeoLauncher",
    Size = UDim2.fromOffset(44, 62),
    Position = UDim2.new(0, 10, 0.3, 0),
    BackgroundColor3 = P.Panel,
    BackgroundTransparency = 0.08,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
    ZIndex = 30,
    Parent = GUI,
})
Corner(Float, 14)
Bind(Float, "BackgroundColor3", "Panel")
TrackStroke(Stroke(Float, P.Primary, 1.2, 0.55), "Primary")
CreateLogo(Float, 34, 16).Position = UDim2.fromOffset(5, 8)
AddPress(Float, Float)

local LauncherLabel = TL(Float, "ZEO", 7, P.Muted, Enum.Font.GothamBold, {
    Position = UDim2.new(0, 0, 1, -14),
    Size = UDim2.new(1, 0, 0, 12),
    TextXAlignment = Enum.TextXAlignment.Center,
})
Bind(LauncherLabel, "TextColor3", "Muted")

--══════════════════════════════════════════════════════════════════════════════
--  [14]  CHROME · HUD DOCK  (bottom quick-bar)
--══════════════════════════════════════════════════════════════════════════════

local HUD = Make("Frame", {
    Name = "ZeoDock",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -14),
    Size = UDim2.fromOffset(0, 54),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = P.Panel,
    BackgroundTransparency = 0.06,
    BorderSizePixel = 0,
    ZIndex = 25,
    Parent = GUI,
})
Corner(HUD, 18)
Bind(HUD, "BackgroundColor3", "Panel")
TrackStroke(Stroke(HUD, P.Primary, 1.4, 0.3), "Primary")
Make("UIListLayout", {
    Padding = UDim.new(0, 7),
    FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Parent = HUD,
})
Make("UIPadding", {
    PaddingTop = UDim.new(0, 7),
    PaddingBottom = UDim.new(0, 7),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
    Parent = HUD,
})

local HUDElements = {}

local function MakeHUD(KeyName, Label, Width, Callback)
    local B = Make("TextButton", {
        Size = UDim2.fromOffset(Width, 38),
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.15,
        Text = Label,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextColor3 = P.Text,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        LayoutOrder = #HUDElements + 1,
        Parent = HUD,
    })
    Corner(B, 12)
    Bind(B, "BackgroundColor3", "Card")
    Bind(B, "TextColor3", "Text")
    local St = Stroke(B, P.Panel, 1, 0.65)
    TrackStroke(St, "Panel")
    AddPress(B, B)

    if Callback then
        B.MouseButton1Click:Connect(function()
            local Ok, Err = pcall(Callback)
            if not Ok then warn("[Zeo] HUD error: " .. tostring(Err)) end
        end)
    end

    HUDElements[KeyName] = { Btn = B, Stroke = St }
    return B
end

local function PaintHUD(KeyName, On, Dim)
    local E = HUDElements[KeyName]
    if not E or not E.Btn or not E.Btn.Parent then return end
    local TargetCol = On and P.Ok or P.Card
    local TargetTxt = On and P.Bg or P.Text
    local Tr = Dim and 0.55 or (On and 0.02 or 0.15)
    TweenService:Create(E.Btn, TweenInfo.new(0.16, Enum.EasingStyle.Quint), {
        BackgroundColor3 = TargetCol,
        BackgroundTransparency = Tr,
        TextColor3 = TargetTxt,
    }):Play()
end

--══════════════════════════════════════════════════════════════════════════════
--  [15]  LAYOUT METRICS
--══════════════════════════════════════════════════════════════════════════════

local VX, VY = 812, 375
if Cam0 then
    local VS = Cam0.ViewportSize
    if VS.X > 0 and VS.Y > 0 then VX, VY = VS.X, VS.Y end
end

local W     = math.clamp(math.floor(VX * 0.90), 320, 660)
local H     = math.clamp(math.floor(VY * 0.84), 260, 540)
local TOP_H = 52
local SIDE_W = math.clamp(math.floor(W * 0.27), 96, 148)

--══════════════════════════════════════════════════════════════════════════════
--  [16]  CHROME · MAIN WINDOW SHELL
--══════════════════════════════════════════════════════════════════════════════

local Main = Make("Frame", {
    Name = "ZeoMain",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0.5, -H / 2),
    Size = UDim2.fromOffset(W, H),
    BackgroundColor3 = P.Bg,
    BackgroundTransparency = State.Glass / 100,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 10,
    Parent = GUI,
})
Corner(Main, 16)
Bind(Main, "BackgroundColor3", "Bg")

local MainScale = Make("UIScale", { Scale = State.UIScale / 100, Parent = Main })

local MainBorder = Stroke(Main, P.Primary, 1.6, 0.25)
local MainGrad = Make("UIGradient", { Parent = MainBorder })
SpinGrad(MainGrad, 4.0)

-- توهج خفيف داخل النافذة
local InnerGlow = Make("Frame", {
    Size = UDim2.new(1, -2, 0, 140),
    Position = UDim2.fromOffset(1, 1),
    BackgroundColor3 = P.Primary,
    BackgroundTransparency = 0.965,
    BorderSizePixel = 0,
    ZIndex = 11,
    Parent = Main,
})
Corner(InnerGlow, 15)
Bind(InnerGlow, "BackgroundColor3", "Primary")

-- جزيئات الخلفية
local FX = Make("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Visible = State.Particles,
    ZIndex = 12,
    Parent = Main,
})

local Rand = Random.new(os.time())
for I = 1, 18 do
    local Px = Rand:NextInteger(2, 5)
    local Dot2 = Make("Frame", {
        Size = UDim2.fromOffset(Px, Px),
        Position = UDim2.fromScale(Rand:NextNumber(0.05, 0.95), Rand:NextNumber(0.05, 0.95)),
        BackgroundColor3 = (I % 3 == 0) and P.Secondary or ((I % 3 == 1) and P.Primary or P.Glow),
        BackgroundTransparency = Rand:NextNumber(0.35, 0.85),
        BorderSizePixel = 0,
        Parent = FX,
    })
    Corner(Dot2, math.floor(Px / 2))
    local Dur = Rand:NextNumber(2.6, 5.4)
    local T = TweenService:Create(Dot2, TweenInfo.new(Dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = UDim2.fromScale(Rand:NextNumber(0.05, 0.95), Rand:NextNumber(0.05, 0.95)),
        BackgroundTransparency = Rand:NextNumber(0.2, 0.9),
    })
    task.delay(Rand:NextNumber(0, Dur), function() if Dot2.Parent then T:Play() end end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [17]  CHROME · TOP BAR
--══════════════════════════════════════════════════════════════════════════════

local TopBar = Make("Frame", {
    Size = UDim2.new(1, 0, 0, TOP_H),
    BackgroundColor3 = P.Panel,
    BackgroundTransparency = math.clamp(State.Glass / 100 + 0.05, 0, 1),
    BorderSizePixel = 0,
    ZIndex = 20,
    Parent = Main,
})
Bind(TopBar, "BackgroundColor3", "Panel")

local TopDivide = Make("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = P.Primary,
    BackgroundTransparency = 0.7,
    BorderSizePixel = 0,
    ZIndex = 21,
    Parent = TopBar,
})
Bind(TopDivide, "BackgroundColor3", "Primary")

-- المنطقة القابلة للسحب: الشريط كامل باستثناء الأزرار
local DragZone = Make("TextButton", {
    Size = UDim2.new(1, -170, 1, 0),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 22,
    Parent = TopBar,
})

CreateLogo(TopBar, 32, 15).Position = UDim2.fromOffset(12, 10)

local TitleLbl = TL(TopBar, "ZEO", 17, P.Text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(52, 8),
    Size = UDim2.fromOffset(110, 18),
    ZIndex = 23,
})
local TitleGrad = Make("UIGradient", { Parent = TitleLbl })
SpinGrad(TitleGrad, 5)
Bind(TitleLbl, "TextColor3", "Text")

local VersionPill = Make("Frame", {
    Size = UDim2.fromOffset(46, 15),
    Position = UDim2.fromOffset(52 + 44, 12),
    BackgroundColor3 = P.Secondary,
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
    ZIndex = 23,
    Parent = TopBar,
})
Corner(VersionPill, 4)
Bind(VersionPill, "BackgroundColor3", "Secondary")
local VerTxt = TL(VersionPill, "v" .. Config.Version, 8, P.Secondary, Enum.Font.GothamBold, {
    Size = UDim2.new(1, 0, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Center,
})
Bind(VerTxt, "TextColor3", "Secondary")

local SubLbl = TL(TopBar, Config.Product .. "  ·  " .. Config.Codename, 9, P.Muted, Enum.Font.GothamMedium, {
    Position = UDim2.fromOffset(52, 27),
    Size = UDim2.new(1, -220, 0, 12),
    ZIndex = 23,
})
Bind(SubLbl, "TextColor3", "Muted")

-- مؤشّرات حيّة: FPS + Ping
local StatChip = Make("Frame", {
    Size = UDim2.fromOffset(122, 26),
    Position = UDim2.new(1, -168, 0.5, -13),
    BackgroundColor3 = P.Card,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
    ZIndex = 23,
    Parent = TopBar,
})
Corner(StatChip, 8)
Bind(StatChip, "BackgroundColor3", "Card")
TrackStroke(Stroke(StatChip, P.Ok, 1, 0.62), "Ok")

local StatSig = Make("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.fromOffset(8, 10),
    BackgroundColor3 = P.Ok,
    BorderSizePixel = 0,
    ZIndex = 24,
    Parent = StatChip,
})
Corner(StatSig, 3)
Bind(StatSig, "BackgroundColor3", "Ok")

local StatText = TL(StatChip, "--", 9, P.Text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(18, 0),
    Size = UDim2.new(1, -24, 1, 0),
    ZIndex = 24,
})
Bind(StatText, "TextColor3", "Text")

-- شرارة FPS صغيرة
local Spark = Make("Frame", {
    Size = UDim2.fromOffset(120, 18),
    Position = UDim2.new(1, -168, 0.5, 16),
    BackgroundTransparency = 1,
    ZIndex = 24,
    Parent = TopBar,
})
local SPARK_N = 22
local SparkBars = {}
for I = 1, SPARK_N do
    local Bar = Make("Frame", {
        Size = UDim2.new(0, 4, 0, 2),
        Position = UDim2.new(0, (I - 1) * 5.4, 1, 0),
        AnchorPoint = Vector2.new(0, 1),
        BackgroundColor3 = P.Ok,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 24,
        Parent = Spark,
    })
    Corner(Bar, 1)
    SparkBars[I] = Bar
end
local SparkIndex = 0

local function PushSpark(FPS)
    SparkIndex = (SparkIndex % SPARK_N) + 1
    local Norm = math.clamp(FPS / 90, 0.04, 1)
    local Bar = SparkBars[SparkIndex]
    if Bar and Bar.Parent then
        Bar.Size = UDim2.new(0, 4, 0, math.max(2, math.floor(Norm * 18)))
        Bar.BackgroundColor3 = (FPS >= 50 and P.Ok) or (FPS >= 25 and P.Secondary) or DangerColor
        Bar.BackgroundTransparency = 0.2
    end
end

-- أزرار التحكم
local MinBtn = Make("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -82, 0.5, -14),
    BackgroundColor3 = P.Card,
    BackgroundTransparency = 0.5,
    Text = "−",
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextColor3 = P.Text,
    AutoButtonColor = false,
    ZIndex = 23,
    Parent = TopBar,
})
Corner(MinBtn, 8)
Bind(MinBtn, "BackgroundColor3", "Card")
Bind(MinBtn, "TextColor3", "Text")
AddPress(MinBtn, MinBtn)

local CloseBtn = Make("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -46, 0.5, -14),
    BackgroundColor3 = P.Card,
    BackgroundTransparency = 0.5,
    Text = "✕",
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextColor3 = DangerColor,
    AutoButtonColor = false,
    ZIndex = 23,
    Parent = TopBar,
})
Corner(CloseBtn, 8)
Bind(CloseBtn, "BackgroundColor3", "Card")
AddPress(CloseBtn, CloseBtn)

--══════════════════════════════════════════════════════════════════════════════
--  [18]  CHROME · SIDEBAR WITH GROUPS
--══════════════════════════════════════════════════════════════════════════════

local SideBar = Make("Frame", {
    Size = UDim2.new(0, SIDE_W, 1, -TOP_H),
    Position = UDim2.fromOffset(0, TOP_H),
    BackgroundColor3 = P.Sidebar,
    BackgroundTransparency = math.clamp(State.Glass / 100 + 0.05, 0, 1),
    BorderSizePixel = 0,
    ZIndex = 15,
    Parent = Main,
})
Bind(SideBar, "BackgroundColor3", "Sidebar")

local SideDiv = Make("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = P.Primary,
    BackgroundTransparency = 0.8,
    BorderSizePixel = 0,
    ZIndex = 16,
    Parent = SideBar,
})
Bind(SideDiv, "BackgroundColor3", "Primary")

local TabHolder = Make("ScrollingFrame", {
    Size = UDim2.new(1, -10, 1, -22),
    Position = UDim2.fromOffset(5, 8),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    ScrollBarImageTransparency = 1,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 17,
    Parent = SideBar,
})
Make("UIListLayout", {
    Padding = UDim.new(0, 3),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = TabHolder,
})
Make("UIPadding", {
    PaddingTop = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 8),
    Parent = TabHolder,
})

-- شارة الإصدار أسفل الشريط الجانبي
local SideFoot = Make("Frame", {
    Size = UDim2.new(1, -10, 0, 14),
    Position = UDim2.new(0, 5, 1, -18),
    BackgroundTransparency = 1,
    ZIndex = 17,
    Parent = SideBar,
})
local SideFootLbl = TL(SideFoot, Config.Codename .. " · " .. Config.Version, 8, P.Muted, Enum.Font.GothamMedium, {
    Size = UDim2.new(1, 0, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Center,
})
Bind(SideFootLbl, "TextColor3", "Muted")

--══════════════════════════════════════════════════════════════════════════════
--  [19]  CHROME · PAGE AREA
--══════════════════════════════════════════════════════════════════════════════

local PageBase = UDim2.new(0, SIDE_W + 6, 0, TOP_H + 6)

local PageGroup = Make("CanvasGroup", {
    Size = UDim2.new(1, -(SIDE_W + 12), 1, -(TOP_H + 12)),
    Position = PageBase,
    BackgroundColor3 = P.Panel,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
    GroupTransparency = 0,
    ZIndex = 14,
    Parent = Main,
})
Corner(PageGroup, 12)
Bind(PageGroup, "BackgroundColor3", "Panel")

local Content = Make("ScrollingFrame", {
    Size = UDim2.new(1, -6, 1, -6),
    Position = UDim2.fromOffset(3, 3),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = P.Muted,
    ScrollBarImageTransparency = 0.4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 15,
    Parent = PageGroup,
})
Bind(Content, "ScrollBarImageColor3", "Muted")
Make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = Content,
})
Make("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 14),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9),
    Parent = Content,
})

--══════════════════════════════════════════════════════════════════════════════
--  [20]  CHROME · GLASS ADJUST
--══════════════════════════════════════════════════════════════════════════════

local function ApplyGlass()
    local T = State.Glass / 100
    if Main and Main.Parent then Main.BackgroundTransparency = T end
    if TopBar and TopBar.Parent then TopBar.BackgroundTransparency = math.clamp(T + 0.05, 0, 1) end
    if SideBar and SideBar.Parent then SideBar.BackgroundTransparency = math.clamp(T + 0.05, 0, 1) end
    if PageGroup and PageGroup.Parent then PageGroup.BackgroundTransparency = math.clamp(T + 0.30, 0, 1) end
end
ApplyGlass()

ApplyTheme()

--══════════════════════════════════════════════════════════════════════════════
--  [21]  MODULES · CHARACTER HELPERS
--══════════════════════════════════════════════════════════════════════════════

local function GetChar() return Player.Character end

local function GetHum()
    local Ch = Player.Character
    return Ch and Ch:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
    local Ch = Player.Character
    return Ch and Ch:FindFirstChild("HumanoidRootPart")
end

local function CharacterReady()
    return GetHum() ~= nil and GetRoot() ~= nil
end

--══════════════════════════════════════════════════════════════════════════════
--  [22]  MODULES · GUARD (God mode)
--══════════════════════════════════════════════════════════════════════════════

local GodHealthConn, GodStateConn

local function ApplyGuard(Enabled, Silent)
    if GodHealthConn then GodHealthConn:Disconnect(); GodHealthConn = nil end
    if GodStateConn then GodStateConn:Disconnect(); GodStateConn = nil end

    local Hum = GetHum()
    if not Hum then
        if not Silent then Notify("الحماية", "لا توجد شخصية الآن", P.Glow) end
        return
    end

    if Enabled then
        pcall(function()
            Hum.MaxHealth = 1e9
            Hum.Health = 1e9
            Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        end)
        GodHealthConn = Hum.HealthChanged:Connect(function()
            if State.GodMode and Hum.Parent then
                pcall(function() if Hum.Health < Hum.MaxHealth then Hum.Health = Hum.MaxHealth end end)
            end
        end)
        GodStateConn = Hum.StateChanged:Connect(function(_, NewState)
            if State.GodMode and NewState == Enum.HumanoidStateType.Dead then
                pcall(function() Hum:ChangeState(Enum.HumanoidStateType.Running) end)
            end
        end)
        if not Silent then Notify("الحماية", "مفعّلة — لن تتلقّى ضرراً", P.Ok) end
    else
        pcall(function()
            Hum.MaxHealth = 100
            Hum.Health = 100
            Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
        end)
        if not Silent then Notify("الحماية", "متوقفة", P.Muted) end
    end
end

--══════════════════════════════════════════════════════════════════════════════
--  [23]  MODULES · NOCLIP
--══════════════════════════════════════════════════════════════════════════════

local NoClipOrig = {}
local NoClipConn, NoClipAddConn

local function CachePart(Part)
    if Part and Part:IsA("BasePart") and NoClipOrig[Part] == nil then
        NoClipOrig[Part] = Part.CanCollide
    end
end

local function SetNoClip(Enabled, Silent)
    State.NoClip = Enabled

    local Ch = Player.Character
    if Enabled then
        if Ch then
            for _, D in ipairs(Ch:GetDescendants()) do CachePart(D) end
        end
        if not NoClipConn then
            NoClipConn = RunService.Stepped:Connect(function()
                if not State.NoClip then return end
                local C2 = Player.Character
                if not C2 then return end
                for _, D in ipairs(C2:GetDescendants()) do
                    if D:IsA("BasePart") and D.CanCollide then
                        CachePart(D)
                        D.CanCollide = false
                    end
                end
            end)
        end
        if not NoClipAddConn and Ch then
            NoClipAddConn = Ch.DescendantAdded:Connect(function(D)
                if State.NoClip then
                    task.wait()
                    if D:IsA("BasePart") then CachePart(D); D.CanCollide = false end
                end
            end)
        end
        if not Silent then Notify("المرور عبر الجدران", "مفعّل", P.Secondary) end
    else
        if NoClipConn then NoClipConn:Disconnect(); NoClipConn = nil end
        if NoClipAddConn then NoClipAddConn:Disconnect(); NoClipAddConn = nil end
        for Part, Orig in pairs(NoClipOrig) do
            if Part and Part.Parent then pcall(function() Part.CanCollide = Orig end) end
        end
        table.clear(NoClipOrig)
        if not Silent then Notify("المرور عبر الجدران", "متوقف", P.Muted) end
    end
end

--══════════════════════════════════════════════════════════════════════════════
--  [24]  MODULES · ANTI-AFK
--══════════════════════════════════════════════════════════════════════════════

local AntiAFKConn

local function SetAntiAFK(Enabled, Silent)
    State.AntiAFK = Enabled
    if Enabled then
        if not AntiAFKConn then
            AntiAFKConn = Player.Idled:Connect(function()
                if not State.AntiAFK then return end
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new(0, 0))
                end)
            end)
        end
        if not Silent then Notify("مانع الخمول", "مفعّل", P.Ok) end
    else
        if AntiAFKConn then AntiAFKConn:Disconnect(); AntiAFKConn = nil end
        if not Silent then Notify("مانع الخمول", "متوقف", P.Muted) end
    end
end

--══════════════════════════════════════════════════════════════════════════════
--  [25]  MODULES · FLIGHT ENGINE v3
--══════════════════════════════════════════════════════════════════════════════

local FlyConn        -- BindToRenderStep handle (kept for clarity)
local FlyVel = Vector3.zero
local FlyTrailInst
local FlyAttach
local FlyLinear
local FlyAlign
local FlyStartedAt = 0
local FlyDistance = 0

local function RemoveTrail()
    if FlyTrailInst then
        pcall(function() FlyTrailInst:Destroy() end)
        FlyTrailInst = nil
    end
end

local function RefreshTrail()
    RemoveTrail()
    if not State.FlyTrail then return end
    local Root = GetRoot()
    if not Root then return end

    local A0 = Root:FindFirstChild("ZeoTrailAttach0")
    if not A0 then
        A0 = Make("Attachment", { Name = "ZeoTrailAttach0", Position = Vector3.new(0, 1.1, 0), Parent = Root })
    end
    local A1 = Root:FindFirstChild("ZeoTrailAttach1")
    if not A1 then
        A1 = Make("Attachment", { Name = "ZeoTrailAttach1", Position = Vector3.new(0, -1.1, 0), Parent = Root })
    end

    local Tr = Make("Trail", {
        Name = "ZeoFlyTrail",
        Attachment0 = A0,
        Attachment1 = A1,
        Lifetime = 0.72,
        LightEmission = 1,
        FaceCamera = true,
        Color = ColorSequence.new(P.Primary, P.Secondary),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0,   0.08),
            NumberSequenceKeypoint.new(0.7, 0.55),
            NumberSequenceKeypoint.new(1,   1),
        }),
        WidthScale = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Parent = Root,
    })
    FlyTrailInst = Tr
end
Runtime.RefreshTrail = RefreshTrail

local function StopFly(Silent)
    if not State.Flying then
        -- still clean up any leftovers
        if FlyLinear then pcall(function() FlyLinear:Destroy() end); FlyLinear = nil end
        if FlyAlign then pcall(function() FlyAlign:Destroy() end); FlyAlign = nil end
        if FlyAttach then pcall(function() FlyAttach:Destroy() end); FlyAttach = nil end
        RemoveTrail()
        return
    end

    State.Flying = false
    FlyVel = Vector3.zero
    State.Up, State.Down = false, false

    RunService:UnbindFromRenderStep("ZeoFly")

    if FlyLinear then pcall(function() FlyLinear:Destroy() end); FlyLinear = nil end
    if FlyAlign then pcall(function() FlyAlign:Destroy() end); FlyAlign = nil end
    if FlyAttach then pcall(function() FlyAttach:Destroy() end); FlyAttach = nil end
    RemoveTrail()

    local Hum = GetHum()
    if Hum then
        pcall(function()
            Hum.PlatformStand = false
            Hum.AutoRotate = true
        end)
    end

    if not Silent then Notify("الطيران", "تم إيقاف الطيران", P.Muted) end
    SyncToggles()
    UpdateHUD()
end

local function StartFly(Silent)
    if State.Flying then return end

    local Hum, Root = GetHum(), GetRoot()
    if not Hum or not Root then
        if not Silent then Notify("الطيران", "لا توجد شخصية جاهزة", P.Glow) end
        return
    end

    State.Flying = true
    FlyStartedAt = os.clock()
    FlyVel = Vector3.zero

    FlyAttach = Root:FindFirstChild("ZeoFlyAttach")
    if not FlyAttach then
        FlyAttach = Make("Attachment", { Name = "ZeoFlyAttach", Parent = Root })
    end

    FlyLinear = Root:FindFirstChild("ZeoFlyLinear") or Make("LinearVelocity", {
        Name = "ZeoFlyLinear",
        Attachment0 = FlyAttach,
        MaxForce = 1e9,
        VelocityConstraintMode = Enum.VelocityConstraintMode.Vector,
        RelativeTo = Enum.ActuatorRelativeTo.World,
        Parent = Root,
    })

    FlyAlign = Root:FindFirstChild("ZeoFlyAlign") or Make("AlignOrientation", {
        Name = "ZeoFlyAlign",
        Attachment0 = FlyAttach,
        Mode = Enum.OrientationAlignmentMode.OneAttachment,
        RigidityEnabled = true,
        Parent = Root,
    })

    pcall(function()
        Hum.PlatformStand = true
        Hum.AutoRotate = false
    end)

    Keep(Hum.Died:Connect(function() StopFly(true) end))

    if State.FlyTrail then RefreshTrail() end

    FlyConn = RunService:BindToRenderStep("ZeoFly", Enum.RenderPriority.Character.Value + 1, function(Dt)
        if not State.Flying then return end
        local H2, R2 = GetHum(), GetRoot()
        if not H2 or not R2 or not FlyLinear or not FlyAlign then StopFly(true); return end

        local Cam = workspace.CurrentCamera
        if not Cam then return end

        -- قياس المسافة المقطوعة
        if R2.Position then
            FlyDistance += (FlyVel.Magnitude * Dt)
            State.SessionTele.Distance += (FlyVel.Magnitude * Dt)
        end

        -- إدخال الاتجاه من لوحة المفاتيح
        local Fwd, Back = 0, 0
        if UIS:IsKeyDown(Enum.KeyCode.W) then Fwd += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.S) then Back += 1 end
        local L, R = 0, 0
        if UIS:IsKeyDown(Enum.KeyCode.A) then L += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.D) then R += 1 end

        local Vertical = 0
        if State.Up then Vertical += 1 end
        if State.Down then Vertical -= 1 end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then Vertical += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then Vertical -= 1 end

        -- تحويل الاتجاه إلى فضاء الكاميرا ثم إسقاطه على محاورها
        local Dir = (Cam.CFrame.LookVector * (Fwd - Back)) + (Cam.CFrame.RightVector * (R - L))

        local TargetVel = (Dir * State.Speed) + Vector3.new(0, Vertical * State.Speed, 0)

        if State.Accel then
            local Rate = math.clamp(Dt * 7.5, 0, 1)
            if Move.Magnitude == 0 and Vertical == 0 then
                -- تثبيت لطيف في الهواء
                FlyVel = FlyVel:Lerp(Vector3.zero, math.clamp(Dt * (State.Hover and 14 or 9), 0, 1))
            else
                FlyVel = FlyVel:Lerp(TargetVel, Rate)
            end
        else
            FlyVel = TargetVel
        end

        FlyLinear.Velocity = FlyVel

        -- توجيه الشخصية أفقياً نحو الاتجاه
        local Flat = Vector3.new(Dir.X, 0, Dir.Z)
        if Flat.Magnitude > 0.05 then
            FlyAlign.CFrame = CFrame.lookAt(Vector3.zero, Flat.Unit)
        else
            local CamFlat = Vector3.new(Cam.CFrame.LookVector.X, 0, Cam.CFrame.LookVector.Z)
            if CamFlat.Magnitude > 0.05 then
                FlyAlign.CFrame = CFrame.lookAt(Vector3.zero, CamFlat.Unit)
            end
        end
    end)
    FlyConn = nil

    if not Silent then
        Notify("الطيران", "مفعّل — السرعة " .. tostring(State.Speed), P.Ok)
    end
    State.SessionTele.Flights += 1
    SyncToggles()
    UpdateHUD()
end

--══════════════════════════════════════════════════════════════════════════════
--  [26]  MODULES · MOVEMENT
--══════════════════════════════════════════════════════════════════════════════

local function ApplyWalk()
    local Hum = GetHum()
    if Hum and State.WalkSet then Hum.WalkSpeed = State.WalkSpeed end
end

local function ApplyJump()
    local Hum = GetHum()
    if Hum and State.JumpSet then
        pcall(function()
            Hum.UseJumpPower = true
            Hum.JumpPower = State.JumpPower
        end)
    end
end

local function ApplyGravity()
    if State.GravSet then workspace.Gravity = State.Gravity end
end

local function ApplyFOV()
    local Cam = workspace.CurrentCamera
    if Cam and State.FOVSet then Cam.FieldOfView = State.FOV end
end

-- القفز اللانهائي
local InfJumpConn = UIS.JumpRequest:Connect(function()
    if not State.InfJump then return end
    local Hum = GetHum()
    if Hum then pcall(function() Hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
end)
Keep(InfJumpConn)

-- الانتقال بالنقر
local TPParams = RaycastParams.new()
TPParams.FilterType = Enum.RaycastFilterType.Exclude

local function TapTeleport(Ray)
    local Ch = Player.Character
    local Filter = { }
    if Ch then Filter[#Filter + 1] = Ch end
    TPParams.FilterDescendantsInstances = Filter

    local Res = workspace:Raycast(Ray.Origin, Ray.Direction * 2000, TPParams)
    if not Res then return end
    local Root = GetRoot()
    if not Root then return end
    Root.CFrame = CFrame.new(Res.Position + Vector3.new(0, 3.5, 0))
    State.SessionTele.Teleports += 1
end

Keep(UIS.TouchTapInWorld:Connect(function(Pos, Processed)
    if Processed or not State.TapTP then return end
    local Cam = workspace.CurrentCamera
    if not Cam then return end
    TapTeleport(Ray.new(Cam:ScreenPointToRay(Pos.X, Pos.Y)))
end))

Keep(UIS.InputBegan:Connect(function(Inp, Processed)
    if Processed or not State.TapTP then return end
    if Inp.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local Cam = workspace.CurrentCamera
        if not Cam then return end
        TapTeleport(Ray.new(Cam:ScreenPointToRay(Inp.Position.X, Inp.Position.Y)))
    end
end))

--══════════════════════════════════════════════════════════════════════════════
--  [27]  MODULES · WORLD (lighting control)
--══════════════════════════════════════════════════════════════════════════════

local OrigLight = {
    Brightness       = Lighting.Brightness,
    Ambient          = Lighting.Ambient,
    OutdoorAmbient   = Lighting.OutdoorAmbient,
    GlobalShadows    = Lighting.GlobalShadows,
    FogEnd           = Lighting.FogEnd,
    FogStart         = Lighting.FogStart,
    ClockTime        = Lighting.ClockTime,
}

local function EnforceWorld()
    if State.Fullbright then
        Lighting.Brightness = 2
        Lighting.Ambient = C(190, 190, 190)
        Lighting.OutdoorAmbient = C(190, 190, 190)
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = OrigLight.Brightness
        Lighting.Ambient = OrigLight.Ambient
        Lighting.OutdoorAmbient = OrigLight.OutdoorAmbient
        Lighting.GlobalShadows = OrigLight.GlobalShadows
    end

    if State.NoFog then
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 1e5
    else
        Lighting.FogEnd = OrigLight.FogEnd
        Lighting.FogStart = OrigLight.FogStart
    end

    if State.TimeSet then
        Lighting.ClockTime = State.Time
    end
end

local function SetFullbright(On)
    State.Fullbright = On
    EnforceWorld()
    if On then Notify("العالم", "الوضع المضيء مفعّل", P.Ok)
    else Notify("العالم", "الوضع المضيء متوقف", P.Muted) end
end

local function SetNoFog(On)
    State.NoFog = On
    EnforceWorld()
    if On then Notify("العالم", "تم إلغاء الضباب", P.Secondary)
    else Notify("العالم", "عاد الضباب", P.Muted) end
end

--══════════════════════════════════════════════════════════════════════════════
--  [28]  MODULES · AURA HIGHLIGHT
--══════════════════════════════════════════════════════════════════════════════

local AuraObj = Make("Highlight", {
    Name = "ZeoAura",
    FillColor = P.Primary,
    OutlineColor = P.Secondary,
    FillTransparency = 0.55,
    OutlineTransparency = 0,
    DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
    Enabled = false,
    Parent = GUI,
})
Runtime.Aura = AuraObj

local function RefreshAura()
    local Ch = Player.Character
    if not Ch then return end
    AuraObj.Adornee = Ch
end

local function SetAura(On)
    State.Aura = On
    AuraObj.Enabled = On
    if On then RefreshAura(); Notify("الهالة", "مفعّلة", P.Glow)
    else Notify("الهالة", "متوقفة", P.Muted) end
end

--══════════════════════════════════════════════════════════════════════════════
--  [29]  MODULES · RESET ALL
--══════════════════════════════════════════════════════════════════════════════

local function ResetFeatures(Silent)
    State.WalkSet, State.JumpSet, State.FOVSet, State.TimeSet, State.GravSet = false, false, false, false, false
    State.Fullbright, State.NoFog, State.InfJump, State.TapTP, State.Rainbow = false, false, false, false, false
    State.LowHealthAlert = false
    State.LowHealthLimit = 30
    State.Gravity = math.floor(OrigGravity + 0.5)
    State.FOV = math.floor(OrigFOV + 0.5)
    State.WalkSpeed, State.JumpPower = OrigWalk, OrigJump

    local Hum = GetHum()
    if Hum then
        pcall(function()
            Hum.WalkSpeed = OrigWalk
            Hum.UseJumpPower = true
            Hum.JumpPower = OrigJump
        end)
    end
    workspace.Gravity = OrigGravity
    local Cam = workspace.CurrentCamera
    if Cam then Cam.FieldOfView = OrigFOV end
    Lighting.ClockTime = OrigLight.ClockTime
    SetAura(false)
    SetAntiAFK(false, true)
    EnforceWorld()

    if not Silent then Notify("تصفير", "تمت إعادة كل الميزات إلى وضعها الأصلي", P.Secondary) end
    SyncToggles()
end

--══════════════════════════════════════════════════════════════════════════════
--  [30]  MODULES · SAFE SPOTS (auto save & fall rescue)
--══════════════════════════════════════════════════════════════════════════════

local Spots, SpotCounter = {}, 0
local LastSafeCFrame = CFrame.new()

local function SaveSpot(Prefix, CustomName)
    local Root = GetRoot()
    if not Root then Notify("الأماكن", "لا يمكن حفظ الموقع الآن", P.Glow); return end
    SpotCounter += 1
    local Name = CustomName
    if not Name or Name == "" then
        Name = (Prefix or "مكان") .. " #" .. SpotCounter
    end
    Spots[#Spots + 1] = {
        Name = Name,
        CFrame = Root.CFrame,
        PlaceId = game.PlaceId,
        SavedAt = os.time(),
    }
    if #Spots > 15 then table.remove(Spots, 1) end
    Notify("الأماكن", "تم حفظ: " .. Name, P.Ok)
end

local function GoSpot(Entry)
    local Root = GetRoot()
    if not Root or not Entry then return end
    local Target = Entry.CFrame + Vector3.new(0, 2.5, 0)
    if State.SmoothTP then
        local StartCF = Root.CFrame
        local Alpha = 0
        local Conn
        Conn = RunService.RenderStepped:Connect(function(Dt)
            Alpha = math.clamp(Alpha + Dt * 2.6, 0, 1)
            if not GetRoot() then Conn:Disconnect(); return end
            GetRoot().CFrame = StartCF:Lerp(Target, Alpha)
            if Alpha >= 1 then Conn:Disconnect() end
        end)
    else
        Root.CFrame = Target
    end
    State.SessionTele.Teleports += 1
    Notify("الأماكن", "تم الانتقال إلى " .. Entry.Name, P.Secondary)
end

task.spawn(function()
    while GUI.Parent do
        task.wait(0.2)
        local Root = GetRoot()
        if Root and State.SafeSpot then
            local Destroy = workspace.FallenPartsDestroyHeight
            if Destroy < -1e5 then Destroy = -500 end
            if Root.Position.Y < Destroy + 250 then
                Root.CFrame = LastSafeCFrame + Vector3.new(0, 4, 0)
            else
                LastSafeCFrame = Root.CFrame
            end
        end
    end
end)

task.spawn(function()
    while GUI.Parent do
        task.wait(15)
        if State.AutoSave and CharacterReady() then SaveSpot("تلقائي") end
    end
end)

--══════════════════════════════════════════════════════════════════════════════
--  [31]  MODULES · WAYPOINTS (named markers + live compass)
--══════════════════════════════════════════════════════════════════════════════

local Waypoints = {}
local ActiveWaypoint = nil
local CompassHolder = nil

local function SaveWaypoints()
    if typeof(writefile) ~= "function" then return end
    local Payload = {}
    for _, Wp in ipairs(Waypoints) do
        Payload[#Payload + 1] = {
            Name = Wp.Name,
            Pos  = { Wp.Position.X, Wp.Position.Y, Wp.Position.Z },
        }
    end
    pcall(function()
        writefile("MobileFly_Z3_waypoints.json", HttpService:JSONEncode(Payload))
    end)
end

local function LoadWaypoints()
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return end
    if not isfile("MobileFly_Z3_waypoints.json") then return end
    local Ok, Raw = pcall(readfile, "MobileFly_Z3_waypoints.json")
    if not Ok or typeof(Raw) ~= "string" then return end
    local Dec, Data = pcall(function() return HttpService:JSONDecode(Raw) end)
    if not Dec or typeof(Data) ~= "table" then return end
    for _, Wp in ipairs(Data) do
        if Wp.Name and Wp.Pos and #Wp.Pos == 3 then
            Waypoints[#Waypoints + 1] = {
                Name = tostring(Wp.Name),
                Position = Vector3.new(Wp.Pos[1], Wp.Pos[2], Wp.Pos[3]),
            }
        end
    end
end

LoadWaypoints()

local function AddWaypoint(Name, Pos)
    local Root = GetRoot()
    Pos = Pos or (Root and Root.Position) or Vector3.zero
    Waypoints[#Waypoints + 1] = { Name = Name or ("علامة #" .. (#Waypoints + 1)), Position = Pos }
    SaveWaypoints()
    Notify("العلامات", "تمت إضافة: " .. Waypoints[#Waypoints].Name, P.Ok)
end

local function RemoveWaypoint(Index)
    if not Waypoints[Index] then return end
    local Name = Waypoints[Index].Name
    table.remove(Waypoints, Index)
    if ActiveWaypoint == Index then ActiveWaypoint = nil end
    SaveWaypoints()
    Notify("العلامات", "تم حذف: " .. Name, P.Muted)
end

local function GoWaypoint(Index)
    local Wp = Waypoints[Index]
    if not Wp then return end
    local Root = GetRoot()
    if not Root then return end
    Root.CFrame = CFrame.new(Wp.Position + Vector3.new(0, 3, 0))
    State.SessionTele.Teleports += 1
    Notify("العلامات", "انتقلت إلى " .. Wp.Name, P.Secondary)
end

-- شريط البوصلة العائم
local function BuildCompass()
    if CompassHolder then CompassHolder:Destroy() end
    CompassHolder = Make("Frame", {
        Name = "ZeoCompass",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 8),
        Size = UDim2.fromOffset(228, 38),
        BackgroundColor3 = P.Panel,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 60,
        Parent = GUI,
    })
    Corner(CompassHolder, 12)
    Bind(CompassHolder, "BackgroundColor3", "Panel")
    TrackStroke(Stroke(CompassHolder, P.Primary, 1.2, 0.55), "Primary")

    local Arrow = Make("TextLabel", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.fromOffset(8, 7),
        BackgroundTransparency = 1,
        Text = "➤",
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextColor3 = P.Secondary,
        Rotation = 0,
        ZIndex = 61,
        Parent = CompassHolder,
    })
    Bind(Arrow, "TextColor3", "Secondary")

    local NameLbl = TL(CompassHolder, "—", 11, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(38, 6),
        Size = UDim2.new(1, -46, 0, 14),
        ZIndex = 61,
    })
    Bind(NameLbl, "TextColor3", "Text")

    local DistLbl = TL(CompassHolder, "0 متر", 9, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(38, 20),
        Size = UDim2.new(1, -46, 0, 12),
        ZIndex = 61,
    })
    Bind(DistLbl, "TextColor3", "Muted")

    Runtime.Compass = { Holder = CompassHolder, Arrow = Arrow, Name = NameLbl, Dist = DistLbl }
end

BuildCompass()

RefreshCompass = function()
    local C2 = Runtime.Compass
    if not C2 or not C2.Holder.Parent then return end
    local Wp = ActiveWaypoint and Waypoints[ActiveWaypoint]
    local Root = GetRoot()
    if not Wp or not Root then
        C2.Holder.Visible = false
        return
    end
    C2.Holder.Visible = true
    C2.Name.Text = Wp.Name

    local Delta = Wp.Position - Root.Position
    local Dist = Delta.Magnitude
    C2.Dist.Text = string.format("%d متر", math.floor(Dist))

    -- اتجاه نسبة إلى الكاميرا
    local Cam = workspace.CurrentCamera
    if Cam then
        local Flat = Vector3.new(Delta.X, 0, Delta.Z)
        local Look = Vector3.new(Cam.CFrame.LookVector.X, 0, Cam.CFrame.LookVector.Z)
        if Flat.Magnitude > 0.1 and Look.Magnitude > 0.1 then
            local Ang = math.deg(math.atan2(Flat.X, Flat.Z) - math.atan2(Look.X, Look.Z))
            C2.Arrow.Rotation = -Ang
        end
    end

    if Dist < 6 then
        C2.Dist.Text = "لقد وصلت"
        C2.Dist.TextColor3 = P.Ok
    else
        C2.Dist.TextColor3 = P.Muted
    end
end

--══════════════════════════════════════════════════════════════════════════════
--  [32]  MODULES · SESSION TELEMETRY & LOOPS
--══════════════════════════════════════════════════════════════════════════════

local LastFPSAlertAt = 0
local Frames, LastT = 0, os.clock()

task.spawn(function()
    while GUI.Parent do
        task.wait(0.5)
        local Now = os.clock()
        local Delta = Now - LastT
        if Delta > 0 then
            State.FPS = math.floor(Frames / Delta + 0.5)
        end
        Frames = 0
        LastT = Now

        local OkP, Ping = pcall(function() return Player:GetNetworkPing() end)
        State.Ping = OkP and math.floor((Ping or 0) * 1000 + 0.5) or 0

        StatText.Text = State.FPS .. " FPS · " .. State.Ping .. "ms"
        PushSpark(State.FPS)

        if State.FPSAlert and State.FPS < State.FPSAlertLimit and (Now - LastFPSAlertAt) > 20 then
            LastFPSAlertAt = Now
            Notify("تحذير الأداء", "انخفاض في الـ FPS: " .. State.FPS, P.Glow, 3)
        end
    end
end)

task.spawn(function()
    while GUI.Parent do
        task.wait(0.5)
        EnforceWorld()
        if LiveUpdate then pcall(LiveUpdate) end
    end
end)

Keep(RunService.RenderStepped:Connect(function()
    local Cam = workspace.CurrentCamera
    if Cam and State.FOVSet then Cam.FieldOfView = State.FOV end

    if State.Rainbow then
        local Hue = (os.clock() * 0.25) % 1
        local A = Color3.fromHSV(Hue, 0.85, 1)
        local B = Color3.fromHSV((Hue + 0.5) % 1, 0.85, 1)
        if AuraObj.Enabled then
            AuraObj.FillColor = A
            AuraObj.OutlineColor = B
        end
        if FlyTrailInst then
            pcall(function() FlyTrailInst.Color = ColorSequence.new(A, B) end)
        end
    end

    if Runtime.Compass and Runtime.Compass.Holder.Visible then
        RefreshCompass()
    end
end))

-- مسجّل الإطارات
task.spawn(function()
    while GUI.Parent do
        Frames += 1
        task.wait(1 / 60)
    end
end)

--══════════════════════════════════════════════════════════════════════════════
--  [33]  MODULES · KEYBOARD FLIGHT CONTROLS
--══════════════════════════════════════════════════════════════════════════════

Keep(UIS.InputBegan:Connect(function(Inp, Processed)
    if Processed or not State.Authorized then return end
    if UIS:GetFocusedTextBox() then return end
    local K = Inp.KeyCode
    if K == Enum.KeyCode.Space and State.Flying then State.Up = true end
    if (K == Enum.KeyCode.LeftShift or K == Enum.KeyCode.LeftControl) and State.Flying then State.Down = true end
end))

Keep(UIS.InputEnded:Connect(function(Inp)
    local K = Inp.KeyCode
    if K == Enum.KeyCode.Space then State.Up = false end
    if K == Enum.KeyCode.LeftShift or K == Enum.KeyCode.LeftControl then State.Down = false end
end))

--══════════════════════════════════════════════════════════════════════════════
--  [34]  MODULES · ESP / XRAY / SPIN / FREEZE / ZOOM
--══════════════════════════════════════════════════════════════════════════════

local Ext = { ESP = false, XRay = false, Spin = false, Freeze = false, Zoom = false }
local ESPObjs, XrayParts, SpinConn = {}, {}, nil

local function BuildESP(Pl)
    if Pl == Player or not Pl.Character then return end
    if ESPObjs[Pl] then return end

    local Ch = Pl.Character
    local Head = Ch:FindFirstChild("Head")
    local Hum = Ch:FindFirstChildOfClass("Humanoid")

    local Hi = Make("Highlight", {
        Name = "ZeoESP_" .. Pl.Name,
        Adornee = Ch,
        FillColor = P.Glow,
        OutlineColor = C(255, 255, 255),
        FillTransparency = 0.62,
        OutlineTransparency = 0.05,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Parent = GUI,
    })

    local Tag
    if Head then
        local BB = Make("BillboardGui", {
            Name = "ZeoTag_" .. Pl.Name,
            Adornee = Head,
            Size = UDim2.fromOffset(150, 26),
            StudsOffset = Vector3.new(0, 2.6, 0),
            AlwaysOnTop = true,
            Parent = GUI,
        })
        Tag = TL(BB, "", 11, P.Text, Enum.Font.GothamBold, {
            Size = UDim2.new(1, 0, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextStrokeTransparency = 0.3,
            TextStrokeColor3 = P.Bg,
        })
        Tag.Text = Pl.DisplayName
    end

    ESPObjs[Pl] = { Highlight = Hi, Label = Tag, Humanoid = Hum }
end

local function SetESP(On)
    Ext.ESP = On
    if On then
        for _, Pl in ipairs(Players:GetPlayers()) do BuildESP(Pl) end
        Notify("الرؤية", "تم تمييز اللاعبين", P.Glow)
    else
        for Pl, E in pairs(ESPObjs) do
            if E.Highlight then pcall(function() E.Highlight:Destroy() end) end
            if E.Label and E.Label.Parent then pcall(function() E.Label.Parent:Destroy() end) end
        end
        table.clear(ESPObjs)
        Notify("الرؤية", "تم إيقاف التمييز", P.Muted)
    end
end

task.spawn(function()
    while GUI.Parent do
        task.wait(0.5)
        if Ext.ESP then
            local My = GetRoot()
            for _, Pl in ipairs(Players:GetPlayers()) do
                if Pl ~= Player and Pl.Character then
                    BuildESP(Pl)
                    local E = ESPObjs[Pl]
                    local R = Pl.Character:FindFirstChild("HumanoidRootPart")
                    if E and E.Label and R and My then
                        local Dist = (R.Position - My.Position).Magnitude
                        E.Label.Text = Pl.DisplayName .. " · " .. math.floor(Dist) .. "m"
                    end
                end
            end
        end
    end
end)

local function SetXRay(On)
    Ext.XRay = On
    if On then
        for _, D in ipairs(workspace:GetDescendants()) do
            if D:IsA("BasePart") and not D:FindFirstAncestorOfClass("Humanoid") then
                local Ok = pcall(function()
                    D.LocalTransparencyModifier = 0.72
                end)
                if Ok then XrayParts[#XrayParts + 1] = D end
            end
        end
        Notify("الرؤية", "رؤية عبر الجدران مفعّلة", P.Secondary)
    else
        for _, D in ipairs(XrayParts) do
            if D and D.Parent then pcall(function() D.LocalTransparencyModifier = 0 end) end
        end
        table.clear(XrayParts)
        Notify("الرؤية", "رؤية عبر الجدران متوقفة", P.Muted)
    end
end

local function SetSpin(On)
    Ext.Spin = On
    if On then
        if SpinConn then SpinConn:Disconnect() end
        SpinConn = RunService.Heartbeat:Connect(function()
            local Root = GetRoot()
            if Root and Ext.Spin then
                Root.CFrame = Root.CFrame * CFrame.Angles(0, math.rad(25), 0)
            end
        end)
        Notify("الرؤية", "الدوران مفعّل", P.Secondary)
    else
        if SpinConn then SpinConn:Disconnect(); SpinConn = nil end
        Notify("الرؤية", "الدوران متوقف", P.Muted)
    end
end

local function SetFreeze(On)
    Ext.Freeze = On
    local Root = GetRoot()
    if Root then Root.Anchored = On end
    Notify("الرؤية", On and "تجميد الموقع مفعّل" or "تجميد الموقع متوقف", On and P.Secondary or P.Muted)
end

local function SetZoom(On)
    Ext.Zoom = On
    if On then
        Player.CameraMaxZoomDistance = 1000
        Player.CameraMinZoomDistance = 0.5
        Notify("الكاميرا", "التقريب الحر مفعّل", P.Secondary)
    else
        Player.CameraMaxZoomDistance = OrigZoomMax
        Player.CameraMinZoomDistance = OrigZoomMin
        Notify("الكاميرا", "عاد التقريب الافتراضي", P.Muted)
    end
end

local function Spectate(Pl)
    local Cam = workspace.CurrentCamera
    if not Cam or not Pl then return end
    local Ch = Pl.Character
    local Hum = Ch and Ch:FindFirstChildOfClass("Humanoid")
    if Hum then
        Cam.CameraSubject = Hum
        Notify("المراقبة", "تراقب الآن: " .. Pl.DisplayName, P.Secondary)
    else
        Notify("المراقبة", "اللاعب غير جاهز", P.Glow)
    end
end

local function FPSBoost()
    task.spawn(function()
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        pcall(function() Lighting.GlobalShadows = false end)
        local Count = 0
        for _, D in ipairs(workspace:GetDescendants()) do
            if D:IsA("BasePart") then
                pcall(function()
                    D.Material = Enum.Material.SmoothPlastic
                    D.CastShadow = false
                end)
            elseif D:IsA("ParticleEmitter") or D:IsA("Trail") or D:IsA("Smoke") or D:IsA("Fire") then
                pcall(function() D.Enabled = false end)
            end
            Count += 1
            if Count % 400 == 0 then task.wait() end
        end
        Notify("الأداء", "تم رفع الـ FPS", P.Ok)
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [35]  MODULES · PLAYER HUB HELPERS
--══════════════════════════════════════════════════════════════════════════════

local PlayerFavorites  = {}
local PlayerHubSearch  = ""
local FavoriteOnly     = false

--══════════════════════════════════════════════════════════════════════════════
--  [36]  UI KIT · PAGE CONTENT MANAGEMENT
--══════════════════════════════════════════════════════════════════════════════

local LO = 0
local function NextLO()
    LO += 1
    return LO
end

local function ClearContent()
    for I = #PageConns, 1, -1 do
        local C2 = PageConns[I]
        if C2 then pcall(function() C2:Disconnect() end) end
        PageConns[I] = nil
    end
    table.clear(Toggles)
    LiveUpdate = nil
    LO = 0
    Content.ScrollingEnabled = true
    Content.CanvasPosition = Vector2.zero
    for _, Ch in ipairs(Content:GetChildren()) do
        if Ch:IsA("GuiObject") then Ch:Destroy() end
    end
end

local function Section(Txt)
    local Hld = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    local Dot = Make("Frame", {
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.new(0, 2, 0.5, -3),
        BackgroundColor3 = P.Primary,
        BorderSizePixel = 0,
        Parent = Hld,
    })
    Corner(Dot, 3)
    Bind(Dot, "BackgroundColor3", "Primary")

    local Lbl = TL(Hld, Txt, 11, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 0),
        Size = UDim2.new(1, -90, 1, 0),
    })
    Bind(Lbl, "TextColor3", "Secondary")

    local Line = Make("Frame", {
        Size = UDim2.new(0, 46, 0, 1),
        Position = UDim2.new(1, -46, 0.5, 0),
        BackgroundColor3 = P.Secondary,
        BackgroundTransparency = 0.75,
        BorderSizePixel = 0,
        Parent = Hld,
    })
    Bind(Line, "BackgroundColor3", "Secondary")
    return Hld
end

local function Hint(Txt)
    local Lbl = Make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = Txt,
        TextSize = 10,
        TextColor3 = P.Muted,
        Font = Enum.Font.GothamMedium,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Bind(Lbl, "TextColor3", "Muted")
    Make("UIPadding", {
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 3),
        PaddingLeft = UDim.new(0, 2),
        Parent = Lbl,
    })
    return Lbl
end

local function CardFrame(Height)
    local F = Make("Frame", {
        Size = UDim2.new(1, 0, 0, Height or 46),
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Corner(F, 12)
    Bind(F, "BackgroundColor3", "Card")
    local S = Stroke(F, P.Panel, 1, 0.75)
    return F, S
end

local function Divider()
    local D = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = P.Muted,
        BackgroundTransparency = 0.86,
        BorderSizePixel = 0,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Bind(D, "BackgroundColor3", "Muted")
    return D
end

--══════════════════════════════════════════════════════════════════════════════
--  [37]  UI KIT · TOGGLE
--══════════════════════════════════════════════════════════════════════════════

local function Toggle(Name, Desc, Get, Set)
    local F, S = CardFrame(Desc and 54 or 44)

    local Btn = Make("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Parent = F,
    })

    TL(F, Name, 11.5, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(14, Desc and 8 or 0),
        Size = UDim2.new(1, -90, 0, Desc and 16 or 44),
        TextYAlignment = Desc and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
    })
    Bind(F:FindFirstChildOfClass("TextLabel"), "TextColor3", "Text")

    if Desc then
        local D = TL(F, Desc, 9, P.Muted, Enum.Font.GothamMedium, {
            Position = UDim2.fromOffset(14, 28),
            Size = UDim2.new(1, -90, 0, 14),
        })
        Bind(D, "TextColor3", "Muted")
    end

    local Track = Make("Frame", {
        Size = UDim2.fromOffset(44, 24),
        Position = UDim2.new(1, -58, 0.5, -12),
        BackgroundColor3 = P.Bg,
        BorderSizePixel = 0,
        Parent = F,
    })
    Corner(Track, 12)
    Bind(Track, "BackgroundColor3", "Bg")
    local TrackStroke = Stroke(Track, P.Muted, 1, 0.7)

    local Knob = Make("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = P.Muted,
        BorderSizePixel = 0,
        Parent = Track,
    })
    Corner(Knob, 9)
    Bind(Knob, "BackgroundColor3", "Muted")

    local function Refresh(Anim)
        local On = false
        local Ok, Res = pcall(Get)
        if Ok then On = Res and true or false end
        local Info = TweenInfo.new(Anim and 0.2 or 0, Enum.EasingStyle.Quint)
        TweenService:Create(Knob, Info, {
            Position = On and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = On and P.Ok or P.Muted,
        }):Play()
        TweenService:Create(Track, Info, {
            BackgroundColor3 = On and P.Ok or P.Bg,
        }):Play()
        pcall(function() TrackStroke.Color = On and P.Ok or P.Muted end)
    end

    Btn.MouseButton1Click:Connect(function()
        local Ok, Res = pcall(Get)
        local New = not (Ok and Res)
        local Ok2, Err = pcall(Set, New)
        if not Ok2 then
            warn("[Zeo] Toggle error: " .. tostring(Err))
            Notify("تعذّر تغيير الحالة", tostring(Name), P.Glow)
        end
        Refresh(true)
    end)

    Toggles[#Toggles + 1] = Refresh
    Refresh(false)
    return F
end

--══════════════════════════════════════════════════════════════════════════════
--  [38]  UI KIT · ACTION BUTTON
--══════════════════════════════════════════════════════════════════════════════

local function ActionButton(Txt, Accent, Callback)
    local Col = Accent or P.Primary
    local B = Make("TextButton", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.12,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Corner(B, 12)
    Bind(B, "BackgroundColor3", "Card")

    local St = Stroke(B, Col, 1, 0.55)

    local Rail = Make("Frame", {
        Size = UDim2.new(0, 3, 1, -16),
        Position = UDim2.fromOffset(0, 8),
        BackgroundColor3 = Col,
        BorderSizePixel = 0,
        Parent = B,
    })
    Corner(Rail, 2)

    local Lbl = TL(B, Txt, 11.5, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 0),
        Size = UDim2.new(1, -50, 1, 0),
    })
    Bind(Lbl, "TextColor3", "Text")

    local Arrow = TL(B, "›", 16, Col, Enum.Font.GothamBold, {
        Position = UDim2.new(1, -30, 0, 0),
        Size = UDim2.fromOffset(20, 44),
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    local Shine = Make("Frame", {
        Size = UDim2.new(0, 40, 1, 0),
        Position = UDim2.new(0, -50, 0, 0),
        BackgroundColor3 = Col,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        Parent = B,
    })
    Corner(Shine, 12)

    AddPress(B, B)

    local Busy = false
    B.MouseButton1Click:Connect(function()
        if Busy then return end
        Busy = true
        TweenService:Create(Shine, TweenInfo.new(0.34, Enum.EasingStyle.Quad), {
            Position = UDim2.new(1, 50, 0, 0),
        }):Play()
        task.delay(0.4, function()
            if Shine.Parent then Shine.Position = UDim2.new(0, -50, 0, 0) end
        end)
        local Ok, Err = pcall(Callback or function() end)
        if not Ok then
            warn("[Zeo] Button error: " .. tostring(Err))
            Notify("خطأ", "تعذّر تنفيذ الإجراء", P.Glow)
        end
        task.delay(0.25, function() Busy = false end)
    end)

    return B
end

--══════════════════════════════════════════════════════════════════════════════
--  [39]  UI KIT · SLIDER
--══════════════════════════════════════════════════════════════════════════════

local function Slider(Name, MinV, MaxV, InitV, OnChange, Suffix)
    local F = CardFrame(60)

    TL(F, Name, 11.5, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -90, 0, 16),
    })
    Bind(F:FindFirstChildOfClass("TextLabel"), "TextColor3", "Text")

    local ValLbl = TL(F, tostring(math.floor(InitV + 0.5)) .. (Suffix or ""), 11.5, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.new(1, -80, 0, 8),
        Size = UDim2.fromOffset(66, 16),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    Bind(ValLbl, "TextColor3", "Secondary")

    local Track = Make("Frame", {
        Size = UDim2.new(1, -28, 0, 6),
        Position = UDim2.fromOffset(14, 40),
        BackgroundColor3 = P.Bg,
        BorderSizePixel = 0,
        Parent = F,
    })
    Corner(Track, 3)
    Bind(Track, "BackgroundColor3", "Bg")

    local Fill = Make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = P.Primary,
        BorderSizePixel = 0,
        Parent = Track,
    })
    Corner(Fill, 3)
    Bind(Fill, "BackgroundColor3", "Primary")

    local Knob = Make("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(0, 0, 0.5, -8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = P.Text,
        BorderSizePixel = 0,
        Parent = Track,
    })
    Corner(Knob, 8)
    Bind(Knob, "BackgroundColor3", "Text")

    local Inp = Make("TextButton", {
        Size = UDim2.new(1, 0, 0, 46),
        Position = UDim2.fromOffset(0, 18),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Parent = F,
    })

    local Value = InitV

    local function ApplyX(X)
        local Abs = Track.AbsolutePosition.X
        local Size = Track.AbsoluteSize.X
        if Size <= 0 then return end
        local Alpha = math.clamp((X - Abs) / Size, 0, 1)
        Value = MinV + (MaxV - MinV) * Alpha
        Value = math.floor(Value + 0.5)
        Fill.Size = UDim2.new(Alpha, 0, 1, 0)
        Knob.Position = UDim2.new(Alpha, 0, 0.5, 0)
        ValLbl.Text = tostring(Value) .. (Suffix or "")
        if OnChange then
            local Ok, Err = pcall(OnChange, Value)
            if not Ok then warn("[Zeo] Slider error: " .. tostring(Err)) end
        end
    end

    local Dragging = false
    Inp.InputBegan:Connect(function(I)
        if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then
            Dragging = true
            Content.ScrollingEnabled = false
            ApplyX(I.Position.X)
        end
    end)
    HoldConn(UIS.InputChanged:Connect(function(I)
        if not Dragging then return end
        if I.UserInputType == Enum.UserInputType.MouseMovement or I.UserInputType == Enum.UserInputType.Touch then
            ApplyX(I.Position.X)
        end
    end))
    HoldConn(UIS.InputEnded:Connect(function(I)
        if Dragging and (I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch) then
            Dragging = false
            Content.ScrollingEnabled = true
        end
    end))

    task.defer(function()
        local Alpha = 0
        if MaxV ~= MinV then Alpha = math.clamp((InitV - MinV) / (MaxV - MinV), 0, 1) end
        Fill.Size = UDim2.new(Alpha, 0, 1, 0)
        Knob.Position = UDim2.new(Alpha, 0, 0.5, 0)
    end)

    return F
end

--══════════════════════════════════════════════════════════════════════════════
--  [40]  UI KIT · PRESETS / GRID / TILES / STATS
--══════════════════════════════════════════════════════════════════════════════

local function Presets(List, OnPick)
    local Row = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Row,
    })
    for I, V in ipairs(List) do
        local B = Make("TextButton", {
            Size = UDim2.fromOffset(math.floor((Content.AbsoluteSize.X - 40) / #List) - 6, 32),
            BackgroundColor3 = P.Card,
            BackgroundTransparency = 0.25,
            Text = tostring(V),
            TextSize = 10.5,
            Font = Enum.Font.GothamBold,
            TextColor3 = P.Text,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = I,
            Parent = Row,
        })
        Corner(B, 9)
        Bind(B, "BackgroundColor3", "Card")
        Bind(B, "TextColor3", "Text")
        TrackStroke(Stroke(B, P.Secondary, 1, 0.65), "Secondary")
        AddPress(B, B)
        B.MouseButton1Click:Connect(function()
            if OnPick then pcall(OnPick, V) end
        end)
    end
    return Row
end

local function Grid(Cols, CellH)
    local G = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Make("UIGridLayout", {
        CellSize = UDim2.new(1 / Cols, -5, 0, CellH or 50),
        CellPadding = UDim2.fromOffset(6, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Parent = G,
    })
    return G
end

local function ToggleTile(G, Icon, Name, Get, Set)
    local B = Make("TextButton", {
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.15,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        Parent = G,
    })
    Corner(B, 11)
    Bind(B, "BackgroundColor3", "Card")
    local TileStroke = Stroke(B, P.Panel, 1, 0.7)

    local IconPlate = Make("Frame", {
        Size = UDim2.fromOffset(32, 26),
        Position = UDim2.fromOffset(8, 6),
        BackgroundColor3 = P.Bg,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Parent = B,
    })
    Corner(IconPlate, 8)
    Bind(IconPlate, "BackgroundColor3", "Bg")

    local IconLbl = TL(IconPlate, Icon, 13, P.Text, Enum.Font.GothamBold, {
        Size = UDim2.new(1, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    Bind(IconLbl, "TextColor3", "Text")

    local NameLbl = TL(B, Name, 9, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(8, 34),
        Size = UDim2.new(1, -14, 0, 12),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    Bind(NameLbl, "TextColor3", "Text")

    local Dot = Make("Frame", {
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.new(1, -14, 0, 8),
        BackgroundColor3 = P.Muted,
        BorderSizePixel = 0,
        Parent = B,
    })
    Corner(Dot, 3)
    Bind(Dot, "BackgroundColor3", "Muted")

    local function Refresh(Anim)
        local Ok, Res = pcall(Get)
        local On = Ok and Res and true or false
        local Info = TweenInfo.new(Anim and 0.18 or 0, Enum.EasingStyle.Quart)
        TweenService:Create(B, Info, {
            BackgroundColor3 = On and P.Ok or P.Card,
            BackgroundTransparency = On and 0.15 or 0.15,
        }):Play()
        TweenService:Create(Dot, Info, { BackgroundColor3 = On and P.Bg or P.Muted }):Play()
        TweenService:Create(NameLbl, Info, { TextColor3 = On and P.Bg or P.Text }):Play()
        TweenService:Create(IconLbl, Info, { TextColor3 = On and P.Bg or P.Text }):Play()
        pcall(function() TileStroke.Color = On and P.Ok or P.Panel end)
    end

    B.MouseButton1Click:Connect(function()
        local Ok, Res = pcall(Get)
        local New = not (Ok and Res)
        local Ok2, Err = pcall(Set, New)
        if not Ok2 then
            warn("[Zeo] Tile error: " .. tostring(Err))
            Notify("تعذّر تغيير الحالة", tostring(Name), P.Glow)
        end
        Refresh(true)
    end)

    AddPress(B, B)
    Toggles[#Toggles + 1] = Refresh
    Refresh(false)
    return B
end

local function StatTile(G, Icon, Title)
    local B = Make("Frame", {
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        Parent = G,
    })
    Corner(B, 11)
    Bind(B, "BackgroundColor3", "Card")
    TrackStroke(Stroke(B, P.Panel, 1, 0.7), "Panel")

    local IconLbl = TL(B, Icon, 11, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(8, 6),
        Size = UDim2.fromOffset(22, 14),
    })
    Bind(IconLbl, "TextColor3", "Secondary")

    local TitleLbl = TL(B, Title, 8.5, P.Muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(8, 30),
        Size = UDim2.new(1, -14, 0, 12),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    Bind(TitleLbl, "TextColor3", "Muted")

    local ValueLbl = TL(B, "—", 15, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(8, 10),
        Size = UDim2.new(1, -14, 0, 20),
        TextYAlignment = Enum.TextYAlignment.Bottom,
    })
    Bind(ValueLbl, "TextColor3", "Text")
    return ValueLbl
end

local function ChipRow(Items)
    local Row = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Row,
    })
    for I, Item in ipairs(Items) do
        local Chip = Make("Frame", {
            Size = UDim2.fromOffset(Item.Width or 110, 28),
            BackgroundColor3 = P.Card,
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            LayoutOrder = I,
            Parent = Row,
        })
        Corner(Chip, 8)
        Bind(Chip, "BackgroundColor3", "Card")
        TrackStroke(Stroke(Chip, Item.Color or P.Secondary, 1, 0.65), Item.Key or "Secondary")
        local L = TL(Chip, Item.Text, 9.5, P.Text, Enum.Font.GothamBold, {
            Size = UDim2.new(1, 0, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        Bind(L, "TextColor3", "Text")
        Item.Label = L
    end
    return Row
end

--══════════════════════════════════════════════════════════════════════════════
--  [41]  PAGES · HOME
--══════════════════════════════════════════════════════════════════════════════

local function Greeting()
    local H = tonumber(os.date("%H")) or 12
    if H < 12 then return "صباح الخير" end
    if H < 17 then return "طاب يومك" end
    if H < 21 then return "مساء الخير" end
    return "ليلة هادئة"
end

Pages["الرئيسية"] = function()
    ClearContent()

    ---------------------------------------------------------------- Hero card
    local Hero = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 88),
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Corner(Hero, 14)
    Bind(Hero, "BackgroundColor3", "Card")
    local HeroStroke = Stroke(Hero, P.Primary, 1.1, 0.55)
    TrackStroke(HeroStroke, "Primary")
    local HeroGrad = Make("UIGradient", {
        Color = ColorSequence.new(P.Card:Lerp(P.Primary, 0.0), P.Card:Lerp(P.Primary, 0.28)),
        Rotation = 35,
        Parent = Hero,
    })

    local Avatar = Make("ImageLabel", {
        Size = UDim2.fromOffset(58, 58),
        Position = UDim2.fromOffset(14, 15),
        BackgroundColor3 = P.Bg,
        BorderSizePixel = 0,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(Player.UserId) .. "&w=150&h=150",
        ScaleType = Enum.ScaleType.Crop,
        Parent = Hero,
    })
    Corner(Avatar, 14)
    Bind(Avatar, "BackgroundColor3", "Bg")
    TrackStroke(Stroke(Avatar, P.Primary, 1.4, 0.35), "Primary")

    local Greet = TL(Hero, Greeting() .. "، " .. Player.DisplayName, 14, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(84, 16),
        Size = UDim2.new(1, -160, 0, 18),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    Bind(Greet, "TextColor3", "Text")

    local SubTxt = TL(Hero, "لوحة التحكم جاهزة · " .. Config.Product .. " v" .. Config.Version, 9.5, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(84, 36),
        Size = UDim2.new(1, -120, 0, 14),
    })
    Bind(SubTxt, "TextColor3", "Muted")

    local ProBadge = Make("Frame", {
        Size = UDim2.fromOffset(58, 16),
        Position = UDim2.fromOffset(84, 56),
        BackgroundColor3 = P.Ok,
        BackgroundTransparency = 0.85,
        BorderSizePixel = 0,
        Parent = Hero,
    })
    Corner(ProBadge, 5)
    Bind(ProBadge, "BackgroundColor3", "Ok")
    TL(ProBadge, "● متصل", 8, P.Ok, Enum.Font.GothamBold, {
        Size = UDim2.new(1, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    local UptimeLbl = TL(Hero, "00:00", 11, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.new(1, -116, 0, 18),
        Size = UDim2.fromOffset(100, 16),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    Bind(UptimeLbl, "TextColor3", "Secondary")

    local UptimeSub = TL(Hero, "مدة الجلسة", 8.5, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.new(1, -116, 0, 38),
        Size = UDim2.fromOffset(100, 12),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    Bind(UptimeSub, "TextColor3", "Muted")

    -- عدد اللاعبين/الموقع
    local PlaceLbl = TL(Hero, "", 8.5, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.new(1, -160, 0, 60),
        Size = UDim2.fromOffset(144, 12),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    Bind(PlaceLbl, "TextColor3", "Muted")
    PlaceLbl.Text = "اللاعبون: " .. tostring(#Players:GetPlayers()) .. " · PlaceId " .. tostring(game.PlaceId)

    ---------------------------------------------------------------- Quick tiles
    Section("تحكم سريع")
    local Q = Grid(4, 56)
    ToggleTile(Q, "✈️", "طيران", function() return State.Flying end, function(V)
        if V then StartFly() else StopFly() end
    end)
    ToggleTile(Q, "🛡️", "حماية", function() return State.GodMode end, function(V)
        State.GodMode = V; ApplyGuard(V)
    end)
    ToggleTile(Q, "🧱", "عبور", function() return State.NoClip end, function(V) SetNoClip(V) end)
    ToggleTile(Q, "✨", "هالة", function() return State.Aura end, function(V) SetAura(V) end)

    ---------------------------------------------------------------- Live stats
    Section("مؤشرات حيّة")
    local S1 = Grid(4, 58)
    local FPSVal    = StatTile(S1, "⚡", "الإطارات")
    local PingVal   = StatTile(S1, "📶", "الاتصال")
    local PosVal    = StatTile(S1, "🧭", "الارتفاع")
    local SpeedVal  = StatTile(S1, "🚀", "السرعة")

    local S2 = Grid(4, 58)
    local HealthVal = StatTile(S2, "❤️", "الصحة")
    local TimeVal   = StatTile(S2, "🕐", "الوقت")
    local DistVal   = StatTile(S2, "📏", "المسافة")
    local PlayersVal= StatTile(S2, "👥", "اللاعبون")

    ---------------------------------------------------------------- Copy tools
    Section("نسخ سريع")
    ActionButton("نسخ الإحداثيات الحالية", P.Secondary, function()
        local Root = GetRoot()
        if not Root then Notify("الإحداثيات", "لا توجد شخصية", P.Glow); return end
        local Pos = Root.Position
        local Txt = string.format("%.1f, %.1f, %.1f", Pos.X, Pos.Y, Pos.Z)
        if CopyText(Txt) then Notify("الإحداثيات", Txt, P.Secondary)
        else Notify("الإحداثيات", Txt, P.Primary) end
    end)
    ActionButton("نسخ اسم المستخدم", P.Primary, function()
        if CopyText(Player.Name) then Notify("الاسم", Player.Name, P.Primary)
        else Notify("الاسم", Player.Name, P.Secondary) end
    end)
    ActionButton("نسخ معرّف السيرفر (JobId)", P.Glow, function()
        if CopyText(game.JobId) then Notify("JobId", game.JobId, P.Glow)
        else Notify("JobId", game.JobId, P.Secondary) end
    end)
    ActionButton("إصلاح الكاميرا", P.Ok, function()
        local Cam = workspace.CurrentCamera
        if Cam then
            Cam.CameraType = Enum.CameraType.Custom
            local Hum = GetHum()
            if Hum then Cam.CameraSubject = Hum end
            Cam.FieldOfView = OrigFOV
            Notify("الكاميرا", "تمت إعادة التهيئة", P.Ok)
        end
    end)
    ActionButton("إعادة اللوحة إلى المنتصف", P.Secondary, function()
        Main.Position = UDim2.new(0.5, 0, 0.5, -H / 2)
        Notify("الواجهة", "تمت إعادة التوسيط", P.Secondary)
    end)

    ---------------------------------------------------------------- Live update
    LiveUpdate = function()
        FPSVal.Text = tostring(State.FPS)
        PingVal.Text = tostring(State.Ping) .. "ms"
        local Root = GetRoot()
        if Root then
            PosVal.Text = string.format("%d", math.floor(Root.Position.Y))
            SpeedVal.Text = string.format("%d", math.floor((Root.AssemblyLinearVelocity or Vector3.zero).Magnitude + 0.5))
        else
            PosVal.Text = "—"
            SpeedVal.Text = "—"
        end
        local Hum = GetHum()
        HealthVal.Text = Hum and string.format("%d", math.floor(Hum.Health)) or "—"
        TimeVal.Text = string.format("%.0f:00", Lighting.ClockTime)
        DistVal.Text = Human(State.SessionTele.Distance) .. "m"
        PlayersVal.Text = tostring(#Players:GetPlayers())
        UptimeLbl.Text = ClockString(os.clock() - SessionStartedAt)
    end
    LiveUpdate()
end

--══════════════════════════════════════════════════════════════════════════════
--  [42]  PAGES · FLIGHT
--══════════════════════════════════════════════════════════════════════════════

Pages["طيران"] = function()
    ClearContent()

    ActionButton(State.Flying and "إيقاف الطيران" or "تشغيل الطيران  (F7)", P.Ok, function()
        if State.Flying then StopFly() else StartFly() end
        Pages["طيران"]()
    end)

    Section("إعدادات الطيران")
    Slider("السرعة", 10, 300, State.Speed, function(V) State.Speed = V end, " u/s")
    Presets({ 35, 70, 130, 220 }, function(V)
        State.Speed = V
        Notify("الطيران", "السرعة " .. tostring(V), P.Secondary)
        Pages["طيران"]()
    end)

    Toggle("قفل السرعة عند الحافة", "حركة سلسة بدل تسارع مفاجئ", function() return State.Accel end, function(V) State.Accel = V end)
    Toggle("تثبيت في الهواء", "يتوقف تجميداً سريعاً عند رفع الإصبع", function() return State.Hover end, function(V) State.Hover = V end)
    Toggle("أثر الطيران", "شريط لوني يتبع الشخصية أثناء التحليق", function() return State.FlyTrail end, function(V)
        State.FlyTrail = V
        if State.Flying then RefreshTrail() end
    end)
    Toggle("كاميرا ثلاثية الأبعاد", "توجيه الشخصية باتجاه الكاميرا", function() return State.Camera3D end, function(V) State.Camera3D = V end)
    Toggle("إعادة الطيران تلقائياً", "يعود الطيران بعد إعادة ظهور الشخصية", function() return State.AutoReFly end, function(V) State.AutoReFly = V end)

    Section("تحكم أثناء الطيران")
    Hint("W / S : تقدم وخلف   ·   A / D : جانبي\nSpace : صعود   ·   Shift / Ctrl : هبوط\nعلى الجوال استخدم أزرار الشريط السفلي ▲ ▼.")
end

--══════════════════════════════════════════════════════════════════════════════
--  [43]  PAGES · MOVEMENT
--══════════════════════════════════════════════════════════════════════════════

Pages["حركة"] = function()
    ClearContent()

    Section("سرعة الشخصية")
    Slider("سرعة المشي", 16, 140, State.WalkSpeed, function(V)
        State.WalkSpeed = V
        State.WalkSet = true
        local Hum = GetHum()
        if Hum then Hum.WalkSpeed = V end
    end, " u/s")

    Slider("قوة القفز", 30, 250, State.JumpPower, function(V)
        State.JumpPower = V
        State.JumpSet = true
        local Hum = GetHum()
        if Hum then
            Hum.UseJumpPower = true
            Hum.JumpPower = V
        end
    end)

    Slider("الجاذبية", 20, 300, State.Gravity, function(V)
        State.Gravity = V
        State.GravSet = true
        workspace.Gravity = V
    end)

    Section("ميزات الحركة")
    Toggle("قفز لا نهائي", "قفزات متتالية في الهواء", function() return State.InfJump end, function(V) State.InfJump = V end)
    Toggle("انتقال بالنقر", "Ctrl + النقر ينقلك إلى النقطة", function() return State.TapTP end, function(V) State.TapTP = V end)

    ActionButton("إعادة ضبط الحركة", P.Glow, function()
        State.WalkSet, State.JumpSet, State.GravSet = false, false, false
        State.WalkSpeed, State.JumpPower = OrigWalk, OrigJump
        State.Gravity = math.floor(OrigGravity + 0.5)
        local Hum = GetHum()
        if Hum then
            Hum.WalkSpeed = OrigWalk
            Hum.UseJumpPower = true
            Hum.JumpPower = OrigJump
        end
        workspace.Gravity = OrigGravity
        Notify("الحركة", "تمت إعادة الإعدادات", P.Secondary)
        Pages["حركة"]()
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [44]  PAGES · SPOTS + WAYPOINTS
--══════════════════════════════════════════════════════════════════════════════

Pages["أماكن"] = function()
    ClearContent()

    Section("حفظ المواقع")
    ActionButton("حفظ الموقع الحالي", P.Ok, function()
        SaveSpot("مكان")
        Pages["أماكن"]()
    end)
    Toggle("حفظ تلقائي كل 15 ثانية", "يحفظ موقعك تلقائياً", function() return State.AutoSave end, function(V) State.AutoSave = V end)
    Toggle("انتقال سلس", "انتقال تدريجي بدل القفز المفاجئ", function() return State.SmoothTP end, function(V) State.SmoothTP = V end)
    Toggle("حماية من السقوط", "يعيدك إلى آخر موقع آمن", function() return State.SafeSpot end, function(V) State.SafeSpot = V end)

    Section("المواقع المحفوظة")
    if #Spots == 0 then
        Hint("لا توجد مواقع محفوظة بعد. اضغط «حفظ الموقع الحالي».")
    else
        for I = #Spots, 1, -1 do
            local E = Spots[I]
            local F = CardFrame(40)
            local NumBadge = Make("Frame", {
                Size = UDim2.fromOffset(26, 20),
                Position = UDim2.fromOffset(8, 10),
                BackgroundColor3 = P.Secondary,
                BackgroundTransparency = 0.85,
                BorderSizePixel = 0,
                Parent = F,
            })
            Corner(NumBadge, 6)
            Bind(NumBadge, "BackgroundColor3", "Secondary")
            TL(NumBadge, tostring(I), 9, P.Secondary, Enum.Font.GothamBold, {
                Size = UDim2.new(1, 0, 1, 0),
                TextXAlignment = Enum.TextXAlignment.Center,
            })

            local Lbl = TL(F, E.Name, 10.5, P.Text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(40, 0),
                Size = UDim2.new(1, -130, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            Bind(Lbl, "TextColor3", "Text")

            local Go = Make("TextButton", {
                Size = UDim2.fromOffset(50, 26),
                Position = UDim2.new(1, -88, 0.5, -13),
                BackgroundColor3 = P.Ok,
                BackgroundTransparency = 0.82,
                Text = "انتقل",
                TextSize = 9.5,
                Font = Enum.Font.GothamBold,
                TextColor3 = P.Ok,
                AutoButtonColor = false,
                Parent = F,
            })
            Corner(Go, 8)
            AddPress(Go, Go)
            Go.MouseButton1Click:Connect(function() GoSpot(E) end)

            local Del = Make("TextButton", {
                Size = UDim2.fromOffset(30, 26),
                Position = UDim2.new(1, -34, 0.5, -13),
                BackgroundColor3 = DangerColor,
                BackgroundTransparency = 0.85,
                Text = "✕",
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                TextColor3 = DangerColor,
                AutoButtonColor = false,
                Parent = F,
            })
            Corner(Del, 8)
            AddPress(Del, Del)
            Del.MouseButton1Click:Connect(function()
                table.remove(Spots, I)
                Notify("الأماكن", "تم حذف الموقع", P.Muted)
                Pages["أماكن"]()
            end)
        end
    end

    ---------------------------------------------------------------- Waypoints
    Section("العلامات (Waypoints)")
    ActionButton("إضافة علامة في موقعي", P.Secondary, function()
        local Root = GetRoot()
        if not Root then Notify("العلامات", "لا توجد شخصية", P.Glow); return end
        AddWaypoint("علامة #" .. tostring(#Waypoints + 1), Root.Position)
        Pages["أماكن"]()
    end)

    if #Waypoints == 0 then
        Hint("العلامات تظهر في شريط البوصلة أعلى الشاشة مع الاتجاه والمسافة.")
    else
        for I = #Waypoints, 1, -1 do
            local Wp = Waypoints[I]
            local F = CardFrame(40)
            local NameLbl = TL(F, Wp.Name, 10.5, P.Text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -140, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            Bind(NameLbl, "TextColor3", "Text")

            local Active = (ActiveWaypoint == I)
            local Track = Make("TextButton", {
                Size = UDim2.fromOffset(48, 26),
                Position = UDim2.new(1, -106, 0.5, -13),
                BackgroundColor3 = Active and P.Glow or P.Card,
                BackgroundTransparency = Active and 0.15 or 0.4,
                Text = Active and "يتتبّع" or "تتبّع",
                TextSize = 9,
                Font = Enum.Font.GothamBold,
                TextColor3 = Active and P.Bg or P.Text,
                AutoButtonColor = false,
                Parent = F,
            })
            Corner(Track, 8)
            AddPress(Track, Track)
            Track.MouseButton1Click:Connect(function()
                ActiveWaypoint = (ActiveWaypoint == I) and nil or I
                RefreshCompass()
                Pages["أماكن"]()
            end)

            local Go = Make("TextButton", {
                Size = UDim2.fromOffset(44, 26),
                Position = UDim2.new(1, -54, 0.5, -13),
                BackgroundColor3 = P.Ok,
                BackgroundTransparency = 0.82,
                Text = "انتقل",
                TextSize = 9,
                Font = Enum.Font.GothamBold,
                TextColor3 = P.Ok,
                AutoButtonColor = false,
                Parent = F,
            })
            Corner(Go, 8)
            AddPress(Go, Go)
            Go.MouseButton1Click:Connect(function()
                GoWaypoint(I)
            end)

            local Del = Make("TextButton", {
                Size = UDim2.fromOffset(22, 26),
                Position = UDim2.new(1, -26, 0.5, -13),
                BackgroundColor3 = DangerColor,
                BackgroundTransparency = 0.88,
                Text = "✕",
                TextSize = 9,
                Font = Enum.Font.GothamBold,
                TextColor3 = DangerColor,
                AutoButtonColor = false,
                Parent = F,
            })
            Corner(Del, 8)
            AddPress(Del, Del)
            Del.MouseButton1Click:Connect(function()
                RemoveWaypoint(I)
                Pages["أماكن"]()
            end)
        end
    end
end

--══════════════════════════════════════════════════════════════════════════════
--  [45]  PAGES · GUARD
--══════════════════════════════════════════════════════════════════════════════

Pages["حماية"] = function()
    ClearContent()

    Section("الحماية")
    Toggle("حماية كاملة", "لا يمكن إنقاص صحتك أثناء تفعيلها", function() return State.GodMode end, function(V)
        State.GodMode = V
        ApplyGuard(V)
    end)
    Toggle("مانع الخمول", "يمنع طردك تلقائياً بسبب عدم النشاط", function() return State.AntiAFK end, function(V) SetAntiAFK(V) end)
    Toggle("حماية من السقوط", "يعيدك لمكان آمن إذا سقطت من الخريطة", function() return State.SafeSpot end, function(V) State.SafeSpot = V end)

    Section("مراقبة الصحة")
    Toggle("تنبيه الصحة المنخفضة", "إشعار عند انخفاض صحتك", function() return State.LowHealthAlert end, function(V) State.LowHealthAlert = V end)
    Slider("حد التنبيه", 5, 95, State.LowHealthLimit, function(V) State.LowHealthLimit = V end, " HP")

    Section("تنبيهات")
    Hint("الحماية تعمل على العميل فقط. بعض الألعاب تتحقق من القيم على الخادم وقد تعيد ضبطها أو تعتبر ذلك مخالفة. استخدمها بمسؤولية.")

    ActionButton("نسخ تقرير الحالة", P.Secondary, function()
        local Hum = GetHum()
        local Root = GetRoot()
        local Report = string.format(
            "Zeo Status Report\nPlayer: %s\nPlaceId: %s\nHealth: %s / %s\nPosition: %s\nFlying: %s\nGodMode: %s\nNoClip: %s\nFPS: %d\nPing: %d ms",
            Player.Name, tostring(game.PlaceId),
            Hum and tostring(math.floor(Hum.Health)) or "N/A",
            Hum and tostring(math.floor(Hum.MaxHealth)) or "N/A",
            Root and string.format("%.0f, %.0f, %.0f", Root.Position.X, Root.Position.Y, Root.Position.Z) or "N/A",
            tostring(State.Flying), tostring(State.GodMode), tostring(State.NoClip),
            State.FPS, State.Ping
        )
        if CopyText(Report) then Notify("التقرير", "تم النسخ إلى الحافظة", P.Ok)
        else Notify("التقرير", "تعذّر النسخ", P.Glow) end
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [46]  PAGES · WORLD
--══════════════════════════════════════════════════════════════════════════════

Pages["العالم"] = function()
    ClearContent()

    Section("الإضاءة والرؤية")
    Toggle("الوضع المضيء", "يرفع الإضاءة ويخفي الظلال", function() return State.Fullbright end, function(V) SetFullbright(V) end)
    Toggle("إلغاء الضباب", "يجعل الرؤية بعيدة وواضحة", function() return State.NoFog end, function(V) SetNoFog(V) end)
    Toggle("الهالة", "يبرز شخصيتك بإطار مضيء", function() return State.Aura end, function(V) SetAura(V) end)
    Toggle("ألوان متغيّرة", "يغيّر ألوان الهالة باستمرار", function() return State.Rainbow end, function(V) State.Rainbow = V end)

    Section("وقت اليوم")
    Slider("الساعة", 0, 24, State.Time, function(V)
        State.Time = V
        State.TimeSet = true
        Lighting.ClockTime = V
    end, " س")

    Section("مجال الرؤية")
    Slider("FOV", 40, 120, State.FOV, function(V)
        State.FOV = V
        State.FOVSet = true
        local Cam = workspace.CurrentCamera
        if Cam then Cam.FieldOfView = V end
    end, "°")

    ActionButton("استعادة الإعدادات الأصلية", P.Glow, function()
        State.Fullbright, State.NoFog, State.TimeSet, State.FOVSet = false, false, false, false
        State.FOV = math.floor(OrigFOV + 0.5)
        local Cam = workspace.CurrentCamera
        if Cam then Cam.FieldOfView = OrigFOV end
        Lighting.ClockTime = OrigLight.ClockTime
        EnforceWorld()
        Notify("العالم", "تمت الاستعادة", P.Secondary)
        Pages["العالم"]()
    end)

    Section("إضاءة الخريطة")
    ActionButton("إعادة توقيت السيرفر الافتراضي", P.Secondary, function()
        Lighting.ClockTime = OrigLight.ClockTime
        State.TimeSet = false
        Notify("العالم", "تم إرجاع الساعة الأصلية", P.Secondary)
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [47]  PAGES · QUICK TOOLS
--══════════════════════════════════════════════════════════════════════════════

Pages["أدوات سريعة"] = function()
    ClearContent()

    Section("معلومات الجلسة")
    local InfoCard = CardFrame(96)
    local InfoLbl = TL(InfoCard, "", 10, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -24, 1, -16),
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
    })
    Bind(InfoLbl, "TextColor3", "Muted")

    local function RefreshInfo()
        local Root = GetRoot()
        local Hum = GetHum()
        InfoLbl.Text = string.format(
            "اللاعب: %s  (%s)\nالخريطة: %s\nالسيرفر: %s\nمدة الجلسة: %s\nالمسافة المقطوعة: %s\nمرات الانتقال: %d\nمرات الطيران: %d\nالصحة: %s",
            Player.DisplayName, Player.Name,
            tostring(game.PlaceId), tostring(game.JobId),
            ClockString(os.clock() - SessionStartedAt),
            Human(State.SessionTele.Distance) .. " m",
            State.SessionTele.Teleports,
            State.SessionTele.Flights,
            Hum and string.format("%d / %d", math.floor(Hum.Health), math.floor(Hum.MaxHealth)) or "—"
        )
    end
    RefreshInfo()

    ActionButton("نسخ الإحداثيات", P.Secondary, function()
        local Root = GetRoot()
        if not Root then return end
        local Txt = string.format("%.1f, %.1f, %.1f", Root.Position.X, Root.Position.Y, Root.Position.Z)
        if CopyText(Txt) then Notify("الإحداثيات", Txt, P.Secondary) end
    end)
    ActionButton("نسخ اسم المستخدم", P.Primary, function()
        if CopyText(Player.Name) then Notify("الاسم", Player.Name, P.Primary) end
    end)
    ActionButton("نسخ معرّف السيرفر", P.Glow, function()
        if CopyText(game.JobId) then Notify("JobId", game.JobId, P.Glow) end
    end)
    ActionButton("نسخ ملخص الجلسة", P.Ok, function()
        local Summary = string.format(
            "Zeo Session\nPlayer: %s\nPlaceId: %s\nJobId: %s\nSession: %s\nDistance: %s\nTeleports: %d\nFPS: %d\nPing: %d ms",
            Player.Name, tostring(game.PlaceId), tostring(game.JobId),
            ClockString(os.clock() - SessionStartedAt), Human(State.SessionTele.Distance) .. " m",
            State.SessionTele.Teleports, State.FPS, State.Ping
        )
        if CopyText(Summary) then Notify("الملخص", "تم النسخ", P.Ok) end
    end)

    Section("أدوات فورية")
    ActionButton("إعادة ضبط الكاميرا", P.Secondary, function()
        local Cam = workspace.CurrentCamera
        if Cam then
            Cam.CameraType = Enum.CameraType.Custom
            local Hum = GetHum()
            if Hum then Cam.CameraSubject = Hum end
            Cam.FieldOfView = OrigFOV
            State.FOV = math.floor(OrigFOV + 0.5)
            State.FOVSet = false
            Notify("الكاميرا", "تمت إعادة التهيئة", P.Ok)
        end
    end)
    ActionButton("إعادة الشخصية", P.Glow, function()
        local Hum = GetHum()
        if Hum then Hum.Health = 0; Notify("الشخصية", "جارٍ إعادة الظهور", P.Glow) end
    end)
    ActionButton("إعادة الانضمام للسيرفر", DangerColor, function()
        Notify("السيرفر", "جارٍ إعادة الاتصال…", P.Secondary)
        task.wait(0.4)
        pcall(function() TeleportService:Teleport(game.PlaceId, Player) end)
    end)

    Section("تنبيه الصحة")
    Toggle("تنبيه الصحة المنخفضة", "إشعار عند انخفاض صحتك", function() return State.LowHealthAlert end, function(V) State.LowHealthAlert = V end)
    Slider("حد التنبيه", 5, 95, State.LowHealthLimit, function(V) State.LowHealthLimit = V end, " HP")

    LiveUpdate = RefreshInfo
end

--══════════════════════════════════════════════════════════════════════════════
--  [48]  PAGES · PLAYER TOOLS
--══════════════════════════════════════════════════════════════════════════════

Pages["أدوات اللاعب"] = function()
    ClearContent()

    Section("الرؤية والتحكم")
    local Vision = Grid(3, 58)
    ToggleTile(Vision, "👁️", "تمييز اللاعبين", function() return Ext.ESP end, SetESP)
    ToggleTile(Vision, "🧱", "رؤية عبر الجدران", function() return Ext.XRay end, SetXRay)
    ToggleTile(Vision, "🔭", "تقريب حر", function() return Ext.Zoom end, SetZoom)

    local Motion = Grid(2, 58)
    ToggleTile(Motion, "🌀", "دوران مستمر", function() return Ext.Spin end, SetSpin)
    ToggleTile(Motion, "❄️", "تجميد الموقع", function() return Ext.Freeze end, SetFreeze)

    Section("الأدوات المحمولة")
    local ToolStatus = Hint("جارٍ البحث عن أدوات…")
    local ToolHost = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ToolHost,
    })

    local function RefreshMapTools()
        for _, Ch in ipairs(ToolHost:GetChildren()) do
            if Ch:IsA("GuiObject") then Ch:Destroy() end
        end

        local Found = {}
        local Ch = Player.Character
        if Ch then
            for _, D in ipairs(Ch:GetChildren()) do
                if D:IsA("Tool") then Found[#Found + 1] = D end
            end
        end
        local Pack = Player:FindFirstChildOfClass("Backpack")
        if Pack then
            for _, D in ipairs(Pack:GetChildren()) do
                if D:IsA("Tool") then Found[#Found + 1] = D end
            end
        end

        ToolStatus.Text = "الأدوات المكتشفة: " .. tostring(#Found)
        if #Found == 0 then
            Hint("لا توجد أدوات حالياً. احصل على أداة من الخريطة ثم اضغط تحديث.")
            return
        end

        for I, T in ipairs(Found) do
            local F = Make("Frame", {
                Size = UDim2.new(1, 0, 0, 40),
                BackgroundColor3 = P.Card,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                LayoutOrder = I,
                Parent = ToolHost,
            })
            Corner(F, 10)
            Bind(F, "BackgroundColor3", "Card")
            TrackStroke(Stroke(F, P.Panel, 1, 0.7), "Panel")

            local L = TL(F, T.Name, 10.5, P.Text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -160, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            Bind(L, "TextColor3", "Text")

            local Equip = Make("TextButton", {
                Size = UDim2.fromOffset(56, 26),
                Position = UDim2.new(1, -128, 0.5, -13),
                BackgroundColor3 = P.Secondary,
                BackgroundTransparency = 0.85,
                Text = "تجهيز",
                TextSize = 9,
                Font = Enum.Font.GothamBold,
                TextColor3 = P.Secondary,
                AutoButtonColor = false,
                Parent = F,
            })
            Corner(Equip, 8)
            AddPress(Equip, Equip)
            Equip.MouseButton1Click:Connect(function()
                local H = GetHum()
                if H and T.Parent then
                    pcall(function() H:EquipTool(T) end)
                    Notify("الأدوات", "تم تجهيز: " .. T.Name, P.Secondary)
                end
            end)

            local Use = Make("TextButton", {
                Size = UDim2.fromOffset(56, 26),
                Position = UDim2.new(1, -68, 0.5, -13),
                BackgroundColor3 = P.Ok,
                BackgroundTransparency = 0.85,
                Text = "استخدام",
                TextSize = 9,
                Font = Enum.Font.GothamBold,
                TextColor3 = P.Ok,
                AutoButtonColor = false,
                Parent = F,
            })
            Corner(Use, 8)
            AddPress(Use, Use)
            Use.MouseButton1Click:Connect(function()
                pcall(function() T:Activate() end)
                Notify("الأدوات", "تم استخدام: " .. T.Name, P.Ok)
            end)
        end
    end

    ActionButton("تحديث الأدوات", P.Secondary, RefreshMapTools)
    RefreshMapTools()

    Section("أدوات اللعبة والأداء")
    ActionButton("رفع الأداء (FPS Boost)", P.Ok, FPSBoost)
    ActionButton("إعادة الاتصال", DangerColor, function()
        Notify("السيرفر", "جارٍ إعادة الاتصال…", P.Secondary)
        task.wait(0.4)
        pcall(function() TeleportService:Teleport(game.PlaceId, Player) end)
    end)

    Section("اللاعبون القريبون")
    local NearCard = CardFrame(0)
    NearCard.AutomaticSize = Enum.AutomaticSize.Y
    NearCard.Size = UDim2.new(1, 0, 0, 0)
    Make("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = NearCard,
    })
    Make("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = NearCard,
    })

    local function RefreshNear()
        for _, Ch in ipairs(NearCard:GetChildren()) do
            if Ch:IsA("GuiObject") then Ch:Destroy() end
        end
        local MyRoot = GetRoot()
        local List = {}
        for _, Pl in ipairs(Players:GetPlayers()) do
            if Pl ~= Player and Pl.Character then
                local R = Pl.Character:FindFirstChild("HumanoidRootPart")
                if R then
                    local Dist = MyRoot and (R.Position - MyRoot.Position).Magnitude or 0
                    List[#List + 1] = { Pl = Pl, Dist = Dist }
                end
            end
        end
        table.sort(List, function(A, B) return A.Dist < B.Dist end)

        if #List == 0 then
            local L = TL(NearCard, "لا يوجد لاعبون آخرون حالياً", 10, P.Muted, Enum.Font.GothamMedium, {
                Size = UDim2.new(1, 0, 0, 20),
            })
            Bind(L, "TextColor3", "Muted")
            return
        end

        for I = 1, math.min(#List, 6) do
            local E = List[I]
            local Row = Make("Frame", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                LayoutOrder = I,
                Parent = NearCard,
            })
            local L = TL(Row, E.Pl.DisplayName .. "  ·  " .. math.floor(E.Dist) .. "m", 10, P.Text, Enum.Font.GothamBold, {
                Size = UDim2.new(1, -60, 1, 0),
            })
            Bind(L, "TextColor3", "Text")

            local Btn = Make("TextButton", {
                Size = UDim2.fromOffset(50, 22),
                Position = UDim2.new(1, -50, 0.5, -11),
                BackgroundColor3 = P.Secondary,
                BackgroundTransparency = 0.85,
                Text = "مراقبة",
                TextSize = 8.5,
                Font = Enum.Font.GothamBold,
                TextColor3 = P.Secondary,
                AutoButtonColor = false,
                Parent = Row,
            })
            Corner(Btn, 7)
            AddPress(Btn, Btn)
            Btn.MouseButton1Click:Connect(function() Spectate(E.Pl) end)
        end
    end
    RefreshNear()

    Section("ملاحظة")
    Hint("هذه الأدوات تعمل على العميل فقط. لا يمكنها التأثير على لاعبين آخرين أو تعديل قيم السيرفر.")
end

--══════════════════════════════════════════════════════════════════════════════
--  [49]  PAGES · PLAYER HUB (radar + search)
--══════════════════════════════════════════════════════════════════════════════

Pages["مركز اللاعبين"] = function()
    ClearContent()

    Section("الرادار")
    local RadarCard = CardFrame(182)
    local Radar = Make("Frame", {
        Size = UDim2.fromOffset(144, 144),
        Position = UDim2.new(0.5, -72, 0, 10),
        BackgroundColor3 = P.Bg,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Parent = RadarCard,
    })
    Corner(Radar, 72)
    Bind(Radar, "BackgroundColor3", "Bg")
    TrackStroke(Stroke(Radar, P.Secondary, 1.5, 0.25), "Secondary")

    -- خطوط متقاطعة
    local HLine = Make("Frame", {
        Size = UDim2.new(1, -16, 0, 1),
        Position = UDim2.new(0, 8, 0.5, 0),
        BackgroundColor3 = P.Secondary,
        BackgroundTransparency = 0.72,
        BorderSizePixel = 0,
        Parent = Radar,
    })
    Bind(HLine, "BackgroundColor3", "Secondary")
    local VLine = Make("Frame", {
        Size = UDim2.new(0, 1, 1, -16),
        Position = UDim2.new(0.5, 0, 0, 8),
        BackgroundColor3 = P.Secondary,
        BackgroundTransparency = 0.72,
        BorderSizePixel = 0,
        Parent = Radar,
    })
    Bind(VLine, "BackgroundColor3", "Secondary")

    -- حلقة داخلية
    local InnerRing = Make("Frame", {
        Size = UDim2.fromScale(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = Radar,
    })
    Corner(InnerRing, 36)
    TrackStroke(Stroke(InnerRing, P.Secondary, 1, 0.8), "Secondary")

    local Center = Make("Frame", {
        Size = UDim2.fromOffset(9, 9),
        Position = UDim2.new(0.5, -4, 0.5, -4),
        BackgroundColor3 = P.Ok,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Radar,
    })
    Corner(Center, 5)
    Bind(Center, "BackgroundColor3", "Ok")

    local RadarNote = TL(RadarCard, "أنت في المنتصف • النطاق " .. State.RadarRange .. " متر", 9, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.new(0, 0, 1, -20),
        Size = UDim2.new(1, 0, 0, 14),
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    Bind(RadarNote, "TextColor3", "Muted")

    local RadarDots = {}

    local function UpdateRadar()
        if not Radar.Parent then return end
        local MyRoot = GetRoot()
        if not MyRoot then return end

        local Seen = {}
        for _, Pl in ipairs(Players:GetPlayers()) do
            if Pl ~= Player and Pl.Character then
                local R = Pl.Character:FindFirstChild("HumanoidRootPart")
                if R then
                    local Dot = RadarDots[Pl]
                    if not Dot then
                        Dot = Make("Frame", {
                            Size = UDim2.fromOffset(7, 7),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            BackgroundColor3 = P.Glow,
                            BorderSizePixel = 0,
                            ZIndex = 5,
                            Parent = Radar,
                        })
                        Corner(Dot, 4)
                        Bind(Dot, "BackgroundColor3", "Glow")
                        RadarDots[Pl] = Dot
                    end
                    local Delta = R.Position - MyRoot.Position
                    local Range = State.RadarRange
                    local X = math.clamp(Delta.X / Range, -1, 1)
                    local Z = math.clamp(Delta.Z / Range, -1, 1)
                    Dot.Position = UDim2.new(0.5, X * 62, 0.5, Z * 62)
                    Dot.Visible = true
                    Seen[Pl] = true
                end
            end
        end
        for Pl, Dot in pairs(RadarDots) do
            if not Seen[Pl] and Dot.Parent then Dot.Visible = false end
        end
    end

    task.spawn(function()
        while Radar.Parent and GUI.Parent do
            UpdateRadar()
            task.wait(0.15)
        end
    end)

    Slider("نطاق الرادار", 50, 1000, State.RadarRange, function(V)
        State.RadarRange = V
        RadarNote.Text = "أنت في المنتصف • النطاق " .. V .. " متر"
    end, " م")

    ---------------------------------------------------------------- Search
    Section("قائمة اللاعبين")
    local SearchCard = CardFrame(38)
    local SearchBox = Make("TextBox", {
        Size = UDim2.new(1, -16, 1, -8),
        Position = UDim2.fromOffset(8, 4),
        BackgroundColor3 = P.Bg,
        BorderSizePixel = 0,
        Text = PlayerHubSearch,
        PlaceholderText = "ابحث عن لاعب بالاسم...",
        PlaceholderColor3 = P.Muted,
        TextColor3 = P.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = SearchCard,
    })
    Corner(SearchBox, 9)
    Bind(SearchBox, "BackgroundColor3", "Bg")
    Bind(SearchBox, "TextColor3", "Text")
    Bind(SearchBox, "PlaceholderColor3", "Muted")
    TrackStroke(Stroke(SearchBox, P.Secondary, 1, 0.7), "Secondary")

    local PlayerList = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = NextLO(),
        Parent = Content,
    })
    Make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = PlayerList,
    })

    local function RebuildPlayers()
        for _, Ch in ipairs(PlayerList:GetChildren()) do
            if Ch:IsA("GuiObject") then Ch:Destroy() end
        end

        local Query = string.lower(PlayerHubSearch)
        local Shown = 0

        for _, Pl in ipairs(Players:GetPlayers()) do
            if Pl ~= Player then
                local Match = (Query == "") or string.find(string.lower(Pl.DisplayName), Query, 1, true) or string.find(string.lower(Pl.Name), Query, 1, true)
                if Match and (not FavoriteOnly or PlayerFavorites[Pl]) then
                    Shown += 1
                    local F = Make("Frame", {
                        Size = UDim2.new(1, 0, 0, 52),
                        BackgroundColor3 = P.Card,
                        BackgroundTransparency = 0.15,
                        BorderSizePixel = 0,
                        LayoutOrder = Shown,
                        Parent = PlayerList,
                    })
                    Corner(F, 11)
                    Bind(F, "BackgroundColor3", "Card")
                    TrackStroke(Stroke(F, P.Panel, 1, 0.7), "Panel")

                    local Av = Make("ImageLabel", {
                        Size = UDim2.fromOffset(36, 36),
                        Position = UDim2.fromOffset(8, 8),
                        BackgroundColor3 = P.Bg,
                        BorderSizePixel = 0,
                        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(Pl.UserId) .. "&w=100&h=100",
                        ScaleType = Enum.ScaleType.Crop,
                        Parent = F,
                    })
                    Corner(Av, 10)
                    Bind(Av, "BackgroundColor3", "Bg")

                    local Nl = TL(F, Pl.DisplayName, 10.5, P.Text, Enum.Font.GothamBold, {
                        Position = UDim2.fromOffset(52, 10),
                        Size = UDim2.new(1, -160, 0, 14),
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    })
                    Bind(Nl, "TextColor3", "Text")

                    local Sl = TL(F, "@" .. Pl.Name, 9, P.Muted, Enum.Font.GothamMedium, {
                        Position = UDim2.fromOffset(52, 26),
                        Size = UDim2.new(1, -160, 0, 12),
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    })
                    Bind(Sl, "TextColor3", "Muted")

                    -- ★ مفضّل
                    local Fav = Make("TextButton", {
                        Size = UDim2.fromOffset(26, 26),
                        Position = UDim2.new(1, -112, 0.5, -13),
                        BackgroundColor3 = P.Bg,
                        BackgroundTransparency = 0.4,
                        Text = PlayerFavorites[Pl] and "★" or "☆",
                        TextSize = 12,
                        Font = Enum.Font.GothamBold,
                        TextColor3 = P.Glow,
                        AutoButtonColor = false,
                        Parent = F,
                    })
                    Corner(Fav, 8)
                    AddPress(Fav, Fav)
                    Fav.MouseButton1Click:Connect(function()
                        PlayerFavorites[Pl] = not PlayerFavorites[Pl]
                        Fav.Text = PlayerFavorites[Pl] and "★" or "☆"
                        Notify("المفضّلة", PlayerFavorites[Pl] and ("أُضيف " .. Pl.DisplayName) or ("أُزيل " .. Pl.DisplayName), P.Glow)
                    end)

                    -- مراقبة
                    local Spec = Make("TextButton", {
                        Size = UDim2.fromOffset(26, 26),
                        Position = UDim2.new(1, -82, 0.5, -13),
                        BackgroundColor3 = P.Bg,
                        BackgroundTransparency = 0.4,
                        Text = "◉",
                        TextSize = 11,
                        Font = Enum.Font.GothamBold,
                        TextColor3 = P.Secondary,
                        AutoButtonColor = false,
                        Parent = F,
                    })
                    Corner(Spec, 8)
                    AddPress(Spec, Spec)
                    Spec.MouseButton1Click:Connect(function() Spectate(Pl) end)

                    -- انتقال
                    local Jump = Make("TextButton", {
                        Size = UDim2.fromOffset(26, 26),
                        Position = UDim2.new(1, -52, 0.5, -13),
                        BackgroundColor3 = P.Bg,
                        BackgroundTransparency = 0.4,
                        Text = "↗",
                        TextSize = 12,
                        Font = Enum.Font.GothamBold,
                        TextColor3 = P.Ok,
                        AutoButtonColor = false,
                        Parent = F,
                    })
                    Corner(Jump, 8)
                    AddPress(Jump, Jump)
                    Jump.MouseButton1Click:Connect(function()
                        local R = Pl.Character and Pl.Character:FindFirstChild("HumanoidRootPart")
                        local M = GetRoot()
                        if R and M then
                            M.CFrame = R.CFrame * CFrame.new(0, 0, 3.5)
                            State.SessionTele.Teleports += 1
                            Notify("الانتقال", "انتقلت قرب " .. Pl.DisplayName, P.Secondary)
                        else
                            Notify("الانتقال", "اللاعب غير جاهز", P.Glow)
                        end
                    end)
                end
            end
        end

        if Shown == 0 then
            local Empty = TL(PlayerList, "لا يوجد لاعبون مطابقون للبحث", 10, P.Muted, Enum.Font.GothamMedium, {
                Size = UDim2.new(1, 0, 0, 28),
                TextXAlignment = Enum.TextXAlignment.Center,
            })
            Bind(Empty, "TextColor3", "Muted")
        end
    end

    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        PlayerHubSearch = SearchBox.Text
        RebuildPlayers()
    end)

    local FavFilter = ActionButton("عرض اللاعبين المفضلين فقط", P.Glow, function()
        FavoriteOnly = not FavoriteOnly
        FavFilter.Text = FavoriteOnly and "عرض جميع اللاعبين" or "عرض اللاعبين المفضلين فقط"
        RebuildPlayers()
    end)

    ActionButton("الانتقال إلى أقرب لاعب", P.Secondary, function()
        local MyRoot = GetRoot()
        if not MyRoot then return end
        local Best, BestD = nil, math.huge
        for _, Pl in ipairs(Players:GetPlayers()) do
            if Pl ~= Player and Pl.Character then
                local R = Pl.Character:FindFirstChild("HumanoidRootPart")
                if R then
                    local D = (R.Position - MyRoot.Position).Magnitude
                    if D < BestD then Best, BestD = R, D end
                end
            end
        end
        if Best then
            MyRoot.CFrame = Best.CFrame * CFrame.new(0, 0, 3.5)
            State.SessionTele.Teleports += 1
            Notify("الانتقال", "انتقلت إلى أقرب لاعب", P.Secondary)
        else
            Notify("الانتقال", "لا يوجد لاعب قريب", P.Glow)
        end
    end)

    RebuildPlayers()

    Section("ملاحظات")
    Hint("هذه القائمة تعرض اللاعبين المتصلين فقط. الانتقال يتم في موقعك أنت ولا يؤثر على اللاعب الآخر. بعض الألعاب تمنع الانتقال عبر المناطق المحمية.")
end

--══════════════════════════════════════════════════════════════════════════════
--  [50]  PAGES · PERFORMANCE
--══════════════════════════════════════════════════════════════════════════════

local function ReadMemory()
    local Ok, Mb = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
    if Ok and Mb then return math.floor(Mb + 0.5) end
    return nil
end

Pages["مركز الأداء"] = function()
    ClearContent()

    Section("المؤشرات")
    local G = Grid(2, 58)
    local FPSVal    = StatTile(G, "⚡", "الإطارات")
    local PingVal   = StatTile(G, "📶", "الاتصال")
    local MemVal    = StatTile(G, "💾", "الذاكرة")
    local PlayVal   = StatTile(G, "👥", "اللاعبون")
    local UpVal     = StatTile(G, "⏱️", "مدة الجلسة")
    local DistVal   = StatTile(G, "📏", "المسافة")

    Section("مقياس الأداء")
    local MeterCard = CardFrame(64)
    local MeterBG = Make("Frame", {
        Size = UDim2.new(1, -24, 0, 10),
        Position = UDim2.fromOffset(12, 30),
        BackgroundColor3 = P.Bg,
        BorderSizePixel = 0,
        Parent = MeterCard,
    })
    Corner(MeterBG, 5)
    Bind(MeterBG, "BackgroundColor3", "Bg")

    local MeterFill = Make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = P.Ok,
        BorderSizePixel = 0,
        Parent = MeterBG,
    })
    Corner(MeterFill, 5)
    local MeterGrad = Make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,   P.Glow),
            ColorSequenceKeypoint.new(0.5, P.Secondary),
            ColorSequenceKeypoint.new(1,   P.Ok),
        }),
        Parent = MeterFill,
    })

    local MeterLbl = TL(MeterCard, "أداء ممتاز", 10, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -24, 0, 16),
    })
    Bind(MeterLbl, "TextColor3", "Text")

    local function UpdatePerformance()
        if not FPSVal.Parent then return false end
        FPSVal.Text = tostring(State.FPS)
        PingVal.Text = tostring(State.Ping) .. "ms"
        local Mem = ReadMemory()
        MemVal.Text = Mem and (tostring(Mem) .. " MB") or "غير متاح"
        PlayVal.Text = tostring(#Players:GetPlayers())
        UpVal.Text = ClockString(os.clock() - SessionStartedAt)
        DistVal.Text = Human(State.SessionTele.Distance) .. "m"

        local Ratio = math.clamp(State.FPS / 60, 0, 1)
        MeterFill.Size = UDim2.new(Ratio, 0, 1, 0)
        if Ratio > 0.75 then MeterLbl.Text = "أداء ممتاز"
        elseif Ratio > 0.45 then MeterLbl.Text = "أداء جيد"
        elseif Ratio > 0.25 then MeterLbl.Text = "أداء متوسط"
        else MeterLbl.Text = "أداء منخفض" end
        return true
    end

    UpdatePerformance()
    task.spawn(function()
        while UpdatePerformance() do task.wait(1) end
    end)

    Section("تنبيهات الأداء")
    Toggle("تنبيه انخفاض الإطارات", "إشعار عند هبوط الـ FPS", function() return State.FPSAlert end, function(V) State.FPSAlert = V end)
    Slider("حد التنبيه", 10, 55, State.FPSAlertLimit, function(V) State.FPSAlertLimit = V end, " FPS")

    Section("أدوات")
    ActionButton("رفع الأداء (FPS Boost)", P.Ok, FPSBoost)
    ActionButton("نسخ تقرير الأداء", P.Secondary, function()
        local Mem = ReadMemory()
        local Report = string.format(
            "Zeo Performance Report\nPlayer: %s\nPlaceId: %s\nJobId: %s\nPlayers: %d\nFPS: %d\nPing: %d ms\nMemory: %s\nHealth: %s\nSession: %d seconds",
            Player.Name, tostring(game.PlaceId), tostring(game.JobId),
            #Players:GetPlayers(), State.FPS, State.Ping,
            Mem and (tostring(Mem) .. " MB") or "N/A",
            (GetHum() and tostring(math.floor(GetHum().Health))) or "N/A",
            math.floor(os.clock() - SessionStartedAt)
        )
        if CopyText(Report) then Notify("التقرير", "تم نسخ تقرير الأداء", P.Ok)
        else Notify("التقرير", "تعذّر النسخ", P.Glow) end
    end)
    ActionButton("إصلاح الكاميرا", P.Secondary, function()
        local Cam = workspace.CurrentCamera
        if Cam then
            Cam.CameraType = Enum.CameraType.Custom
            local Hum = GetHum()
            if Hum then Cam.CameraSubject = Hum end
            Cam.FieldOfView = OrigFOV
            Notify("الكاميرا", "تمت إعادة التهيئة", P.Ok)
        end
    end)
    ActionButton("استعادة إعدادات الحركة", P.Glow, function()
        State.WalkSet, State.JumpSet, State.GravSet = false, false, false
        State.WalkSpeed, State.JumpPower = OrigWalk, OrigJump
        State.Gravity = math.floor(OrigGravity + 0.5)
        local Hum = GetHum()
        if Hum then
            Hum.WalkSpeed = OrigWalk
            Hum.UseJumpPower = true
            Hum.JumpPower = OrigJump
        end
        workspace.Gravity = OrigGravity
        Notify("الحركة", "تمت الاستعادة", P.Secondary)
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [51]  PAGES · SMART TASKS
--══════════════════════════════════════════════════════════════════════════════

local TaskAutoEnabled    = false
local TaskAutoBusy       = false
local TaskLastTrigger    = 0
local TaskAutoTriggered  = setmetatable({}, { __mode = "k" })
local TaskScanCache      = { Prompts = {}, Texts = {}, ScannedAt = 0 }

local function GetTaskDistance(Obj)
    local Root = GetRoot()
    if not Root or not Obj then return math.huge end
    local Part = Obj:IsA("BasePart") and Obj or Obj:FindFirstAncestorOfClass("BasePart")
    if not Part then return math.huge end
    return (Root.Position - Part.Position).Magnitude
end

local function ScanMapTasks()
    local Prompts, Texts = {}, {}
    local Root = GetRoot()

    for _, D in ipairs(workspace:GetDescendants()) do
        if D:IsA("ProximityPrompt") and D.Enabled then
            local Name = D.ObjectText
            if not Name or Name == "" then Name = D.ActionText end
            if not Name or Name == "" then
                local Par = D.Parent
                Name = Par and Par.Name or "تفاعل"
            end
            Prompts[#Prompts + 1] = {
                Object = D,
                Name = tostring(Name),
                Distance = GetTaskDistance(D),
                MaxActivationDistance = D.MaxActivationDistance or 10,
                HoldDuration = D.HoldDuration or 0,
            }
        end
    end

    local PGui = Player:FindFirstChildOfClass("PlayerGui")
    if PGui then
        local Keywords = { "quest", "mission", "objective", "task", "مهمة", "مهمات", "هدف", "المطلوب" }
        for _, D in ipairs(PGui:GetDescendants()) do
            if (D:IsA("TextLabel") or D:IsA("TextButton")) and D.Visible then
                local Value = D.Text
                if Value and #Value > 2 and #Value < 180 then
                    local Lower = string.lower(Value)
                    for _, Kw in ipairs(Keywords) do
                        if string.find(Lower, Kw, 1, true) then
                            Texts[#Texts + 1] = { Object = D, Text = Value }
                            break
                        end
                    end
                end
            end
        end
    end

    table.sort(Prompts, function(A, B) return A.Distance < B.Distance end)
    TaskScanCache = { Prompts = Prompts, Texts = Texts, ScannedAt = os.clock() }
    return TaskScanCache
end

local function TriggerTaskPrompt(Entry)
    if not Entry or not Entry.Object or not Entry.Object.Parent then
        return false, "المهمة غير متاحة"
    end
    local Dist = GetTaskDistance(Entry.Object)
    if Dist > (Entry.MaxActivationDistance or 10) + 2 then
        return false, "اقترب من المهمة أولاً (" .. tostring(math.floor(Dist)) .. " studs)"
    end
    local Ok = pcall(function()
        Entry.Object:InputHoldBegin()
        task.wait(math.max(0.05, Entry.HoldDuration or 0))
        Entry.Object:InputHoldEnd()
    end)
    if Ok then
        State.SessionTele.Interactions += 1
        return true, "تم التفاعل"
    end
    return false, "تعذر التفاعل مع هذه المهمة"
end

Pages["المهام الذكية"] = function()
    ClearContent()

    local Scan = ScanMapTasks()

    Section("مستكشف مهام الخريطة")
    Hint("يكشف التفاعلات العامة (ProximityPrompt) ويقرأ بعض نصوص الأهداف من واجهة اللاعب. هذا مستكشف عام ولا يدعم كل الألعاب.")

    ActionButton("إعادة فحص الخريطة", P.Secondary, function()
        ScanMapTasks()
        Pages["المهام الذكية"]()
    end)

    ActionButton("تفاعل مع أقرب مهمة", P.Ok, function()
        local Cache = ScanMapTasks()
        local First = Cache.Prompts[1]
        if not First then Notify("المهام", "لا توجد نقاط تفاعل حالياً", P.Glow); return end
        local Ok, Msg = TriggerTaskPrompt(First)
        Notify("المهام", Msg, Ok and P.Ok or P.Glow)
        Pages["المهام الذكية"]()
    end)

    Toggle("تفاعل تلقائي قريب", "يتفاعل تلقائياً مع أقرب مهمة عند الاقتراب", function() return TaskAutoEnabled end, function(V)
        TaskAutoEnabled = V
        Notify("المهام", V and "التفاعل التلقائي القريب مفعّل" or "تم إيقاف التفاعل التلقائي", V and P.Ok or P.Muted)
    end)

    ---------------------------------------------------------------- Prompts
    Section("نقاط التفاعل (" .. tostring(#Scan.Prompts) .. ")")
    if #Scan.Prompts == 0 then
        Hint("لا توجد نقاط ProximityPrompt حالياً. أعد الفحص بعد ظهور المهمة أو عند الاقتراب منها.")
    else
        for I = 1, math.min(#Scan.Prompts, 8) do
            local Entry = Scan.Prompts[I]
            local DistText = " • " .. tostring(math.floor(Entry.Distance)) .. " studs"
            ActionButton(Entry.Name .. DistText, P.Secondary, function()
                local Ok, Msg = TriggerTaskPrompt(Entry)
                Notify("المهام", Msg, Ok and P.Ok or P.Glow)
            end)
        end
    end

    ---------------------------------------------------------------- Texts
    Section("نصوص الأهداف (" .. tostring(#Scan.Texts) .. ")")
    if #Scan.Texts == 0 then
        Hint("لم يتم العثور على نصوص أهداف واضحة في واجهة اللاعب. بعض الألعاب تعرض المهام بطريقة مخصصة لا يمكن قراءتها بشكل عام.")
    else
        for I = 1, math.min(#Scan.Texts, 6) do
            local Entry = Scan.Texts[I]
            local F = CardFrame(42)
            local L = TL(F, Entry.Text, 9.5, P.Text, Enum.Font.GothamMedium, {
                Position = UDim2.fromOffset(12, 4),
                Size = UDim2.new(1, -24, 1, -8),
                TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Center,
            })
            Bind(L, "TextColor3", "Text")
        end
    end

    Section("ملاحظة")
    Hint("مهم: هذا مستكشف عام وليس نظام مهام موحداً لكل Roblox. إكمال المهام التي تعتمد على سكربتات أو شروط خاصة بالخريطة يحتاج دعماً مخصصاً لكل لعبة.")

    ---------------------------------------------------------------- Auto loop
    task.spawn(function()
        while Content.Parent and GUI.Parent do
            task.wait(0.75)
            if TaskAutoEnabled and not TaskAutoBusy and (os.clock() - TaskLastTrigger >= 2) then
                TaskAutoBusy = true
                local Cache = (os.clock() - (TaskScanCache.ScannedAt or 0) < 4) and TaskScanCache or ScanMapTasks()
                local Entry = Cache.Prompts[1]
                if Entry and not TaskAutoTriggered[Entry.Object] then
                    TaskLastTrigger = os.clock()
                    local Ok, Msg = TriggerTaskPrompt(Entry)
                    TaskAutoTriggered[Entry.Object] = true
                    if Ok then Notify("تم التفاعل", Entry.Name, P.Ok) end
                    task.wait(0.15)
                end
                TaskAutoBusy = false
            end
        end
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [52]  PAGES · SHORTCUTS
--══════════════════════════════════════════════════════════════════════════════

local function KeyRow(Keys, Title, Desc)
    local F = CardFrame(Desc and 50 or 40)

    local TLbl = TL(F, Title, 11, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(14, Desc and 7 or 0),
        Size = UDim2.new(1, -150, 0, Desc and 16 or 40),
        TextYAlignment = Desc and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
    })
    Bind(TLbl, "TextColor3", "Text")

    if Desc then
        local DLbl = TL(F, Desc, 9, P.Muted, Enum.Font.GothamMedium, {
            Position = UDim2.fromOffset(14, 26),
            Size = UDim2.new(1, -150, 0, 14),
        })
        Bind(DLbl, "TextColor3", "Muted")
    end

    local Caps = Make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        Position = UDim2.new(1, -10, 0, 0),
        AnchorPoint = Vector2.new(1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = F,
    })
    Make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Parent = Caps,
    })

    for I, K in ipairs(Keys) do
        local IsSep = (K == "+" or K == "/")
        local Cap = Make("TextLabel", {
            Size = UDim2.fromOffset(IsSep and 10 or math.max(24, #K * 8 + 12), 24),
            BackgroundColor3 = P.Bg,
            BackgroundTransparency = IsSep and 1 or 0.25,
            Text = K,
            TextSize = 9.5,
            Font = Enum.Font.GothamBlack,
            TextColor3 = IsSep and P.Muted or P.Secondary,
            LayoutOrder = I,
            BorderSizePixel = 0,
            Parent = Caps,
        })
        if not IsSep then
            Corner(Cap, 7)
            TrackStroke(Stroke(Cap, P.Secondary, 1, 0.6), "Secondary")
            Bind(Cap, "BackgroundColor3", "Bg")
        end
        Bind(Cap, "TextColor3", IsSep and "Muted" or "Secondary")
    end
    return F
end

Pages["الاختصارات"] = function()
    ClearContent()

    Section("اختصارات عامة")
    KeyRow({ "F6" }, "إظهار / إخفاء اللوحة", "الاختصار الرئيسي لفتح لوحة التحكم")
    KeyRow({ "F7" }, "تشغيل الطيران", "تبديل وضع الطيران فوراً")
    KeyRow({ "F8" }, "عبور الجدران", "تفعيل أو إيقاف المرور عبر الأجسام")
    KeyRow({ "Insert" }, "شريط الأزرار السريع", "إظهار أو إخفاء الشريط السفلي")
    KeyRow({ "Ctrl", "+", "K" }, "لوحة الأوامر", "ابحث ونفّذ أي إجراء بسرعة")

    Section("أثناء الطيران")
    KeyRow({ "W", "/", "S" }, "تقدم / خلف", "التحرك في اتجاه الكاميرا")
    KeyRow({ "A", "/", "D" }, "يمين / يسار", "التحرك الجانبي")
    KeyRow({ "Space" }, "صعود", "ارتفاع تدريجي ما دام المفتاح مضغوطاً")
    KeyRow({ "Shift", "/", "Ctrl" }, "هبوط", "هبوط تدريجي ما دام المفتاح مضغوطاً")

    Section("أدوات")
    KeyRow({ "Ctrl", "+", "Click" }, "انتقال بالنقر", "يعمل عند تفعيل ميزة الانتقال بالنقر")

    Hint("لا تعمل الاختصارات أثناء الكتابة داخل أي حقل نصي. على الجوال استخدم الزر العائم وشريط الأزرار السريع.")
end

--══════════════════════════════════════════════════════════════════════════════
--  [53]  PAGES · SETTINGS
--══════════════════════════════════════════════════════════════════════════════

Pages["إعدادات"] = function()
    ClearContent()

    ---------------------------------------------------------------- Themes
    Section("الثيمات")
    local TG = Grid(2, 54)
    for _, Name in ipairs(PaletteOrder) do
        local Pal = Palettes[Name]
        local Sel = (Name == State.Palette)
        local B = Make("TextButton", {
            BackgroundColor3 = Sel and P.Primary or P.Card,
            BackgroundTransparency = Sel and 0.72 or 0.2,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Parent = TG,
        })
        Corner(B, 11)
        TrackStroke(Stroke(B, Sel and P.Primary or P.Panel, 1, Sel and 0.2 or 0.75), Sel and "Primary" or "Panel")

        -- 3 نقاط ألوان
        for I, Col in ipairs({ Pal.Primary, Pal.Secondary, Pal.Glow }) do
            local D = Make("Frame", {
                Size = UDim2.fromOffset(10, 10),
                Position = UDim2.fromOffset(8 + (I - 1) * 12, 10),
                BackgroundColor3 = Col,
                BorderSizePixel = 0,
                Parent = B,
            })
            Corner(D, 5)
        end

        local L = TL(B, PaletteNames[Name] or Name, 10, Sel and P.Text or P.Text, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(8, 26),
            Size = UDim2.new(1, -16, 0, 14),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        Bind(L, "TextColor3", "Text")

        if Sel then
            local Check = TL(B, "✓", 12, P.Ok, Enum.Font.GothamBold, {
                Position = UDim2.new(1, -22, 0, 8),
                Size = UDim2.fromOffset(16, 16),
                TextXAlignment = Enum.TextXAlignment.Center,
            })
        end

        AddPress(B, B)
        B.MouseButton1Click:Connect(function()
            State.Palette = Name
            P = ResolvePalette(Name)
            ApplyTheme()
            Notify("الثيم", "تم اختيار: " .. (PaletteNames[Name] or Name), P.Primary)
            Pages["إعدادات"]()
        end)
    end

    Section("لون مخصص")
    Toggle("تفعيل اللون المخصص", "يتجاهل ألوان الثيم ويستخدم درجتك", function() return State.CustomHue end, function(V)
        State.CustomHue = V
        P = ResolvePalette(State.Palette)
        ApplyTheme()
        Pages["إعدادات"]()
    end)
    Slider("درجة اللون", 0, 360, State.HueValue, function(V)
        State.HueValue = V
        if State.CustomHue then
            P = ResolvePalette(State.Palette)
            ApplyTheme()
        end
    end, "°")

    Section("المظهر")
    Toggle("جزيئات الخلفية", "نقاط متحركة داخل النافذة", function() return State.Particles end, function(V)
        State.Particles = V
        FX.Visible = V
    end)
    Toggle("إطار متحرك", "تدرّج لوني يدور حول النافذة", function() return State.AnimBorder end, function(V)
        State.AnimBorder = V
        MainBorder.Transparency = V and 0.25 or 1
    end)
    Toggle("شريط الأزرار السريع", "الشريط السفلي في الشاشة", function() return State.ShowHUD end, function(V)
        State.ShowHUD = V
        HUD.Visible = V
    end)

    Slider("شفافية الخلفية", 0, 50, State.Glass, function(V)
        State.Glass = V
        ApplyGlass()
    end, "%")
    Slider("حجم الواجهة", 70, 125, State.UIScale, function(V)
        State.UIScale = V
        MainScale.Scale = V / 100
    end, "%")

    Section("الحفظ والاستعادة")
    ActionButton("حفظ الإعدادات", P.Ok, function()
        if SaveConfig() then Notify("الإعدادات", "تم الحفظ بنجاح", P.Ok)
        else Notify("الإعدادات", "الحفظ غير مدعوم في هذا المنفّذ", P.Glow) end
    end)
    ActionButton("تحميل الإعدادات", P.Secondary, function()
        if LoadConfig() then
            if not Palettes[State.Palette] then State.Palette = "ZeoDark" end
            P = ResolvePalette(State.Palette)
            ApplyTheme()
            ApplyGlass()
            MainScale.Scale = State.UIScale / 100
            FX.Visible = State.Particles
            HUD.Visible = State.ShowHUD
            Notify("الإعدادات", "تم تحميل الإعدادات", P.Secondary)
            Pages["إعدادات"]()
        else
            Notify("الإعدادات", "لا يوجد ملف إعدادات محفوظ", P.Glow)
        end
    end)
    ActionButton("تصفير كل الميزات", P.Glow, function()
        ResetFeatures()
        SyncToggles()
    end)

    Section("المطوّر والدعم")
    ActionButton("التواصل عبر تلجرام  (@" .. Config.TelegramUser .. ")", P.Primary, OpenTelegram)
    ActionButton("نسخ معلومات النظام", P.Secondary, function()
        local Info = string.format(
            "Zeo %s (%s)\nBuild: %s\nExecutor: %s\nPlaceId: %s\nJobId: %s",
            Config.Product, Config.Version, Config.Codename,
            tostring(identifyexecutor and select(1, pcall(identifyexecutor)) or "غير معروف"),
            tostring(game.PlaceId), tostring(game.JobId)
        )
        if CopyText(Info) then Notify("النظام", "تم النسخ", P.Secondary) end
    end)

    Section("إيقاف")
    ActionButton("إيقاف السكربت وإزالة الواجهة", DangerColor, function()
        Notify("النظام", "جارٍ إيقاف السكربت…", DangerColor)
        task.wait(0.35)
        StopFly(true)
        SetNoClip(false, true)
        SetAntiAFK(false, true)
        pcall(function() GUI:Destroy() end)
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [54]  NAVIGATION · TAB DEFINITIONS (grouped)
--══════════════════════════════════════════════════════════════════════════════

local TabGroups = {
    {
        Title = "الرئيسية",
        Tabs = {
            { "الرئيسية", "🏠", "الرئيسية" },
        },
    },
    {
        Title = "الحركة والطيران",
        Tabs = {
            { "طيران",       "✈️", "الطيران" },
            { "حركة",        "🏃", "الحركة" },
            { "أماكن",       "📍", "المواقع" },
        },
    },
    {
        Title = "الحماية والعالم",
        Tabs = {
            { "حماية",  "🛡️", "الحماية" },
            { "العالم", "🌍", "العالم" },
        },
    },
    {
        Title = "الأدوات",
        Tabs = {
            { "أدوات سريعة",  "🧰", "أدوات سريعة" },
            { "أدوات اللاعب", "⚡", "أدوات اللاعب" },
            { "المهام الذكية", "🎯", "المهام الذكية" },
        },
    },
    {
        Title = "المراكز",
        Tabs = {
            { "مركز اللاعبين", "📡", "مركز اللاعبين" },
            { "مركز الأداء",   "📈", "مركز الأداء" },
        },
    },
    {
        Title = "النظام",
        Tabs = {
            { "الاختصارات", "⌨️", "الاختصارات" },
            { "إعدادات",    "⚙️", "الإعدادات" },
        },
    },
}

local TabBtns = {}

local function RefreshTabs()
    for Name, T in pairs(TabBtns) do
        local Active = (Name == ActiveTabName)
        local Info = TweenInfo.new(0.18, Enum.EasingStyle.Quad)
        TweenService:Create(T.Btn, Info, {
            BackgroundColor3 = Active and P.Primary or P.Card,
            BackgroundTransparency = Active and 0.82 or 1,
        }):Play()
        TweenService:Create(T.Bar, Info, {
            Size = Active and UDim2.fromOffset(3, 18) or UDim2.fromOffset(3, 0),
            BackgroundColor3 = Active and P.Primary or P.Muted,
        }):Play()
        TweenService:Create(T.Icon, Info, {
            TextColor3 = Active and P.Primary or P.Muted,
        }):Play()
        TweenService:Create(T.Label, Info, {
            TextColor3 = Active and P.Text or P.Muted,
        }):Play()
    end
end

local function ShowPage(Name)
    if not Pages[Name] then return end
    ActiveTabName = Name
    local Ok, Err = pcall(Pages[Name])
    if not Ok then
        warn("[Zeo] Page error (" .. tostring(Name) .. "): " .. tostring(Err))
        Notify("تعذّر تحميل الصفحة", "حدث خطأ أثناء بناء الصفحة، حاول مرة أخرى", P.Glow)
    end
    RefreshTabs()

    PageGroup.GroupTransparency = 1
    PageGroup.Position = PageBase + UDim2.fromOffset(0, 10)
    TweenService:Create(PageGroup, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        GroupTransparency = 0,
        Position = PageBase,
    }):Play()
end

--══════════════════════════════════════════════════════════════════════════════
--  [55]  NAVIGATION · BUILD SIDEBAR
--══════════════════════════════════════════════════════════════════════════════

local SideOrder = 0
for _, Group in ipairs(TabGroups) do
    -- عنوان المجموعة
    SideOrder += 1
    local GroupLbl = Make("TextLabel", {
        Size = UDim2.new(1, -10, 0, 18),
        BackgroundTransparency = 1,
        Text = Group.Title,
        TextSize = 8.5,
        Font = Enum.Font.GothamBold,
        TextColor3 = P.Muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = SideOrder,
        Parent = TabHolder,
    })
    Bind(GroupLbl, "TextColor3", "Muted")
    Make("UIPadding", {
        PaddingLeft = UDim.new(0, 8),
        Parent = GroupLbl,
    })

    for _, Def in ipairs(Group.Tabs) do
        local Name, Icon, Label = Def[1], Def[2], Def[3]
        SideOrder += 1

        local B = Make("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = P.Card,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = SideOrder,
            Parent = TabHolder,
        })
        Corner(B, 10)

        local Bar = Make("Frame", {
            Size = UDim2.fromOffset(3, 0),
            Position = UDim2.new(0, 2, 0.5, -9),
            BackgroundColor3 = P.Muted,
            BorderSizePixel = 0,
            Parent = B,
        })
        Corner(Bar, 2)

        local IconLbl = TL(B, Icon, 12, P.Muted, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.fromOffset(22, 34),
            TextXAlignment = Enum.TextXAlignment.Center,
        })

        local LabelLbl = TL(B, Label, 10.5, P.Muted, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(34, 0),
            Size = UDim2.new(1, -40, 1, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

        AddPress(B, B)
        B.MouseButton1Click:Connect(function()
            ShowPage(Name)
        end)

        TabBtns[Name] = { Btn = B, Bar = Bar, Icon = IconLbl, Label = LabelLbl }
    end
end

RefreshTabs()

--══════════════════════════════════════════════════════════════════════════════
--  [56]  NAVIGATION · HUD DOCK WIRING
--══════════════════════════════════════════════════════════════════════════════

MakeHUD("Fly", "✈  طيران", 84, function()
    if State.Flying then StopFly() else StartFly() end
end)
MakeHUD("Up", "▲", 42, function() end)
MakeHUD("Down", "▼", 42, function() end)
MakeHUD("God", "◈  حماية", 84, function()
    State.GodMode = not State.GodMode
    ApplyGuard(State.GodMode)
    SyncToggles()
end)
MakeHUD("Panel", "☰", 42, function()
    ToggleMain()
end)

-- أزرار الصعود والهبوط: تعمل بالضغط المستمر
local function HoldHUD(KeyName, Dir)
    local E = HUDElements[KeyName]
    if not E or not E.Btn then return end
    local Btn = E.Btn
    local function On()
        if Dir == "Up" then State.Up = true else State.Down = true end
        PaintHUD(KeyName, true)
    end
    local function Off()
        if Dir == "Up" then State.Up = false else State.Down = false end
        PaintHUD(KeyName, false)
    end
    Btn.InputBegan:Connect(function(I)
        if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then On() end
    end)
    Btn.InputEnded:Connect(function(I)
        if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then Off() end
    end)
    Btn.MouseLeave:Connect(Off)
end
HoldHUD("Up", "Up")
HoldHUD("Down", "Down")

SyncToggles = function()
    for _, Fn in ipairs(Toggles) do
        pcall(Fn, false)
    end
end

UpdateHUD = function()
    PaintHUD("Fly", State.Flying)
    PaintHUD("God", State.GodMode)
    PaintHUD("Up", State.Up)
    PaintHUD("Down", State.Down)
end
UpdateHUD()

--══════════════════════════════════════════════════════════════════════════════
--  [57]  COMMAND PALETTE  (Ctrl+K)
--══════════════════════════════════════════════════════════════════════════════

local function RegisterCommand(Label, HintText, Callback)
    Commands[#Commands + 1] = { Label = Label, Hint = HintText, Run = Callback }
end

RegisterCommand("تشغيل / إيقاف الطيران", "F7", function()
    if State.Flying then StopFly() else StartFly() end
end)
RegisterCommand("عبور الجدران", "F8", function() SetNoClip(not State.NoClip) end)
RegisterCommand("حماية كاملة", "God Mode", function()
    State.GodMode = not State.GodMode
    ApplyGuard(State.GodMode)
end)
RegisterCommand("هالة مضيئة", "Aura", function() SetAura(not State.Aura) end)
RegisterCommand("الوضع المضيء", "Fullbright", function() SetFullbright(not State.Fullbright) end)
RegisterCommand("إلغاء الضباب", "No Fog", function() SetNoFog(not State.NoFog) end)
RegisterCommand("مانع الخمول", "Anti AFK", function() SetAntiAFK(not State.AntiAFK) end)
RegisterCommand("تمييز اللاعبين", "ESP", function() SetESP(not Ext.ESP) end)
RegisterCommand("رؤية عبر الجدران", "X-Ray", function() SetXRay(not Ext.XRay) end)
RegisterCommand("تقريب الكاميرا الحر", "Zoom", function() SetZoom(not Ext.Zoom) end)
RegisterCommand("رفع الأداء", "FPS Boost", FPSBoost)
RegisterCommand("حفظ الموقع الحالي", "Spot", function() SaveSpot("مكان") end)
RegisterCommand("إضافة علامة في موقعي", "Waypoint", function()
    local Root = GetRoot()
    if Root then AddWaypoint("علامة #" .. tostring(#Waypoints + 1), Root.Position) end
end)
RegisterCommand("إصلاح الكاميرا", "Camera", function()
    local Cam = workspace.CurrentCamera
    if Cam then
        Cam.CameraType = Enum.CameraType.Custom
        local Hum = GetHum()
        if Hum then Cam.CameraSubject = Hum end
        Cam.FieldOfView = OrigFOV
    end
    Notify("الكاميرا", "تمت إعادة التهيئة", P.Ok)
end)
RegisterCommand("تصفير كل الميزات", "Reset", function() ResetFeatures() end)
RegisterCommand("نسخ الإحداثيات", "Copy", function()
    local Root = GetRoot()
    if Root then
        local Txt = string.format("%.1f, %.1f, %.1f", Root.Position.X, Root.Position.Y, Root.Position.Z)
        if CopyText(Txt) then Notify("الإحداثيات", Txt, P.Secondary) end
    end
end)
RegisterCommand("إعادة ضبط الحركة", "Movement", function()
    State.WalkSet, State.JumpSet, State.GravSet = false, false, false
    State.WalkSpeed, State.JumpPower = OrigWalk, OrigJump
    State.Gravity = math.floor(OrigGravity + 0.5)
    local Hum = GetHum()
    if Hum then
        Hum.WalkSpeed = OrigWalk
        Hum.UseJumpPower = true
        Hum.JumpPower = OrigJump
    end
    workspace.Gravity = OrigGravity
    Notify("الحركة", "تمت الاستعادة", P.Secondary)
end)
RegisterCommand("التواصل عبر تلجرام", "@" .. Config.TelegramUser, OpenTelegram)
RegisterCommand("إيقاف السكربت", "Shutdown", function()
    StopFly(true)
    SetNoClip(false, true)
    SetAntiAFK(false, true)
    pcall(function() GUI:Destroy() end)
end)

for _, Def in ipairs(TabGroups) do
    for _, Tab in ipairs(Def.Tabs) do
        RegisterCommand("فتح صفحة: " .. Tab[3], "Page", function()
            ShowPage(Tab[1])
        end)
    end
end

local PaletteOpen = false
local PaletteFrame, PaletteSearch, PaletteList

local function BuildPalette()
    PaletteFrame = Make("Frame", {
        Name = "ZeoPalette",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(math.clamp(W - 60, 280, 460), 340),
        BackgroundColor3 = P.Bg,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 170,
        Parent = GUI,
    })
    Corner(PaletteFrame, 16)
    Bind(PaletteFrame, "BackgroundColor3", "Bg")
    local PStroke = Stroke(PaletteFrame, P.Primary, 1.6, 0.2)
    TrackStroke(PStroke, "Primary")

    local Head = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = P.Panel,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 171,
        Parent = PaletteFrame,
    })
    Corner(Head, 16)

    local Search = Make("TextBox", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.fromOffset(10, 8),
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Text = "",
        PlaceholderText = "اكتب اسم الإجراء...",
        PlaceholderColor3 = P.Muted,
        TextColor3 = P.Text,
        TextSize = 11.5,
        Font = Enum.Font.GothamMedium,
        ClearTextOnFocus = false,
        ZIndex = 172,
        Parent = Head,
    })
    Corner(Search, 9)
    Bind(Search, "BackgroundColor3", "Card")
    Bind(Search, "TextColor3", "Text")
    PaletteSearch = Search

    local List = Make("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -56),
        Position = UDim2.fromOffset(6, 50),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = P.Muted,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 172,
        Parent = PaletteFrame,
    })
    Make("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = List,
    })
    Make("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 4),
        Parent = List,
    })
    PaletteList = List

    local function Rebuild()
        for _, Ch in ipairs(List:GetChildren()) do
            if Ch:IsA("GuiObject") then Ch:Destroy() end
        end
        local Q = string.lower(Search.Text or "")
        local Shown = 0
        for _, Cmd in ipairs(Commands) do
            local Match = (Q == "") or string.find(string.lower(Cmd.Label), Q, 1, true)
            if Match then
                Shown += 1
                local Row = Make("TextButton", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundColor3 = P.Card,
                    BackgroundTransparency = 0.4,
                    Text = "",
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    LayoutOrder = Shown,
                    ZIndex = 173,
                    Parent = List,
                })
                Corner(Row, 9)
                Bind(Row, "BackgroundColor3", "Card")

                local L = TL(Row, Cmd.Label, 10.5, P.Text, Enum.Font.GothamBold, {
                    Position = UDim2.fromOffset(10, 0),
                    Size = UDim2.new(1, -90, 1, 0),
                    ZIndex = 174,
                })
                Bind(L, "TextColor3", "Text")

                local H = TL(Row, Cmd.Hint or "", 8.5, P.Muted, Enum.Font.GothamMedium, {
                    Position = UDim2.new(1, -70, 0, 0),
                    Size = UDim2.fromOffset(60, 34),
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 174,
                })
                Bind(H, "TextColor3", "Muted")

                Row.MouseButton1Click:Connect(function()
                    PaletteFrame.Visible = false
                    PaletteOpen = false
                    pcall(Cmd.Run)
                end)
            end
        end
        if Shown == 0 then
            local E = TL(List, "لا توجد نتائج", 10, P.Muted, Enum.Font.GothamMedium, {
                Size = UDim2.new(1, 0, 0, 30),
                TextXAlignment = Enum.TextXAlignment.Center,
                ZIndex = 174,
            })
            Bind(E, "TextColor3", "Muted")
        end
    end

    Search:GetPropertyChangedSignal("Text"):Connect(Rebuild)
    Runtime.RebuildPalette = Rebuild
    Rebuild()
end

BuildPalette()

local function TogglePalette()
    if not PaletteFrame then return end
    PaletteOpen = not PaletteOpen
    PaletteFrame.Visible = PaletteOpen
    if PaletteOpen then
        PaletteSearch.Text = ""
        if Runtime.RebuildPalette then Runtime.RebuildPalette() end
        task.defer(function() PaletteSearch:CaptureFocus() end)
    end
end

--══════════════════════════════════════════════════════════════════════════════
--  [58]  WINDOW · OPEN / CLOSE / MINIMIZE
--══════════════════════════════════════════════════════════════════════════════

local MainToken = 0

local function ToggleMain(Show)
    if not State.Authorized then return end
    if Show == nil then Show = not Main.Visible end
    MainToken += 1
    local Tok = MainToken

    if Show then
        Main.Visible = true
        local Target = State.UIScale / 100
        MainScale.Scale = Target * 0.85
        TweenService:Create(MainScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Scale = Target,
        }):Play()
    else
        TweenService:Create(MainScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Scale = (State.UIScale / 100) * 0.9,
        }):Play()
        task.delay(0.16, function()
            if Tok == MainToken then Main.Visible = false end
        end)
    end
end

MakeDraggable(Float, Float, function() ToggleMain() end)
MakeDraggable(Main, DragZone)
MakeDraggable(HUD, HUD)

-- زر التصغير
MinBtn.MouseButton1Click:Connect(function()
    State.Minimized = not State.Minimized
    local Min = State.Minimized
    SideBar.Visible = not Min
    PageGroup.Visible = not Min
    FX.Visible = (not Min) and State.Particles
    TweenService:Create(Main, TweenInfo.new(0.24, Enum.EasingStyle.Quint), {
        Size = Min and UDim2.fromOffset(W, TOP_H) or UDim2.fromOffset(W, H),
    }):Play()
    MinBtn.Text = Min and "▢" or "−"
end)

CloseBtn.MouseButton1Click:Connect(function()
    ToggleMain(false)
end)

--══════════════════════════════════════════════════════════════════════════════
--  [59]  KEYBINDS
--══════════════════════════════════════════════════════════════════════════════

Keep(UIS.InputBegan:Connect(function(Inp, Processed)
    if Processed or not State.Authorized then return end
    if UIS:GetFocusedTextBox() then return end

    local K = Inp.KeyCode
    if K == Enum.KeyCode.F6 then
        ToggleMain()
    elseif K == Enum.KeyCode.F7 then
        if State.Flying then StopFly() else StartFly() end
    elseif K == Enum.KeyCode.F8 then
        SetNoClip(not State.NoClip)
    elseif K == Enum.KeyCode.Insert then
        State.ShowHUD = not State.ShowHUD
        HUD.Visible = State.ShowHUD
        Notify("شريط الأزرار", State.ShowHUD and "ظاهر" or "مخفي", P.Secondary)
        SyncToggles()
    elseif K == Enum.KeyCode.K and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
        TogglePalette()
    end
end))

--══════════════════════════════════════════════════════════════════════════════
--  [60]  CHARACTER LIFECYCLE
--══════════════════════════════════════════════════════════════════════════════

local function BindCharacter(Char)
    StopFly(true)
    local Hum = Char:WaitForChild("Humanoid", 5)
    local Root = Char:WaitForChild("HumanoidRootPart", 5)
    if not Hum or not Root then return end

    if not State.WalkSet then OrigWalk = Hum.WalkSpeed end
    if not State.JumpSet then OrigJump = Hum.JumpPower end

    if State.WalkSet then Hum.WalkSpeed = State.WalkSpeed end
    if State.JumpSet then
        pcall(function()
            Hum.UseJumpPower = true
            Hum.JumpPower = State.JumpPower
        end)
    end

    task.delay(0.3, function()
        if State.NoClip then SetNoClip(true, true) end
        if State.GodMode then ApplyGuard(true, true) end
        if State.Aura then RefreshAura() end
    end)

    task.delay(0.6, function()
        if State.AutoReFly and not State.Flying then StartFly(true) end
    end)
end

if Player.Character then
    task.spawn(function() BindCharacter(Player.Character) end)
end
Keep(Player.CharacterAdded:Connect(function(Char)
    task.spawn(function() BindCharacter(Char) end)
end))

--══════════════════════════════════════════════════════════════════════════════
--  [61]  HEALTH MONITOR
--══════════════════════════════════════════════════════════════════════════════

task.spawn(function()
    local Alerted = false
    while GUI and GUI.Parent do
        task.wait(0.35)
        local Hum = GetHum()
        if Hum and State.LowHealthAlert then
            if Hum.Health <= State.LowHealthLimit and not Alerted and Hum.Health > 0 then
                Alerted = true
                Notify("تنبيه الصحة", "صحتك منخفضة: " .. math.floor(Hum.Health) .. " HP", DangerColor, 3)
            elseif Hum.Health > State.LowHealthLimit + 10 then
                Alerted = false
            end
        else
            Alerted = false
        end
    end
end)

--══════════════════════════════════════════════════════════════════════════════
--  [62]  LAUNCH
--══════════════════════════════════════════════════════════════════════════════

local function LaunchMainUI()
    State.Authorized = true
    Float.Visible = true
    HUD.Visible = State.ShowHUD
    ToggleMain(true)
    ShowPage(ActiveTabName)
    Notify("مرحباً " .. Player.DisplayName, "اكتمل التحميل — لوحة التحكم جاهزة للاستخدام", P.Ok, 3.2)
end

--══════════════════════════════════════════════════════════════════════════════
--  [63]  ACCESS · LICENCE VERIFICATION
--══════════════════════════════════════════════════════════════════════════════

local LastVerifyMessage = "تعذّر الوصول إلى خادم التحقق"

local function IsValidKey(InputKey)
    local Clean = string.gsub(tostring(InputKey or ""), "%s+", "")
    Clean = string.upper(Clean)
    if #Clean == 0 then
        LastVerifyMessage = "أدخل المفتاح أولاً"
        return false
    end

    local Request = request or http_request
    if typeof(Request) ~= "function" then
        if syn and typeof(syn.request) == "function" then
            Request = function(Opts) return syn.request(Opts) end
        elseif http and typeof(http.request) == "function" then
            Request = function(Opts) return http.request(Opts) end
        end
    end
    if typeof(Request) ~= "function" then
        LastVerifyMessage = "المنفّذ لا يدعم طلبات HTTP"
        return false
    end

    local Payload
    local OkEnc, Enc = pcall(function()
        return HttpService:JSONEncode({ key = Clean })
    end)
    if not OkEnc then
        LastVerifyMessage = "تعذر تجهيز طلب التحقق"
        return false
    end
    Payload = Enc

    local OkReq, Response = pcall(function()
        return Request({
            Url = Config.VerifyURL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
                ["Accept"] = "application/json",
            },
            Body = Payload,
            Timeout = 10,
        })
    end)

    if not OkReq or typeof(Response) ~= "table" then
        LastVerifyMessage = "تعذّر الاتصال بالخادم. تحقق من الشبكة وحاول مجدداً"
        return false
    end

    local StatusCode = Response.StatusCode or Response.Status or Response.status_code
    if StatusCode ~= 200 then
        LastVerifyMessage = "الخادم رفض طلب التحقق (" .. tostring(StatusCode) .. ")"
        return false
    end

    local Body = Response.Body or Response.body
    if typeof(Body) ~= "string" then
        LastVerifyMessage = "تعذر قراءة استجابة الخادم"
        return false
    end

    local OkDec, Result = pcall(function() return HttpService:JSONDecode(Body) end)
    if not OkDec or typeof(Result) ~= "table" then
        LastVerifyMessage = "استجابة الخادم غير صالحة"
        return false
    end

    if Result.valid == true then
        LastVerifyMessage = "تم قبول المفتاح"
        return true
    end

    LastVerifyMessage = Result.message or "المفتاح غير صالح أو انتهت صلاحيته"
    return false
end

local function Shake(Obj)
    local Seq = { 10, -10, 6, -6, 0 }
    local Base = Obj.Position
    for _, Off in ipairs(Seq) do
        TweenService:Create(Obj, TweenInfo.new(0.05, Enum.EasingStyle.Linear), {
            Position = Base + UDim2.fromOffset(Off, 0),
        }):Play()
        task.wait(0.05)
    end
    Obj.Position = Base
end

local KeyStore = {}

function KeyStore.Save(Key)
    if typeof(writefile) ~= "function" then return false end
    local Ok = pcall(function() writefile(Config.KeyFile, Key) end)
    return Ok
end

function KeyStore.Load()
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return nil end
    if not isfile(Config.KeyFile) then return nil end
    local Ok, Raw = pcall(readfile, Config.KeyFile)
    if not Ok or typeof(Raw) ~= "string" then return nil end
    local Clean = string.gsub(Raw, "%s+", "")
    if #Clean < 6 then return nil end
    return Clean
end

function KeyStore.Forget()
    if typeof(delfile) ~= "function" then return end
    pcall(delfile, Config.KeyFile)
end

--══════════════════════════════════════════════════════════════════════════════
--  [64]  ACCESS · KEY PANEL
--══════════════════════════════════════════════════════════════════════════════

local function ShowKeyBox(Prefill, Notice)
    local View = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 400)
    local KeyW = math.clamp(math.floor(View.X * 0.92), 296, 392)
    local KeyH = 352
    local Fit = math.clamp(math.min((View.X - 16) / KeyW, (View.Y - 16) / KeyH), 0.5, 1)

    local Frame = Make("CanvasGroup", {
        Name = "ZeoAccessPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(KeyW, KeyH),
        BackgroundColor3 = P.Bg,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        ZIndex = 190,
        Parent = GUI,
    })
    Corner(Frame, 22)
    Bind(Frame, "BackgroundColor3", "Bg")
    local FrameStroke = Stroke(Frame, P.Primary, 1.6, 0.1)
    local FrameGrad = Make("UIGradient", { Parent = FrameStroke })
    SpinGrad(FrameGrad, 5)

    local KScale = Make("UIScale", { Scale = Fit * 0.94, Parent = Frame })
    TweenService:Create(KScale, TweenInfo.new(0.3, Enum.EasingStyle.Quint), { Scale = Fit }):Play()
    TweenService:Create(Frame, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { GroupTransparency = 0 }):Play()

    ---------------------------------------------------------------- Header
    local Header = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 86),
        BackgroundColor3 = P.Panel,
        BorderSizePixel = 0,
        ZIndex = 191,
        Parent = Frame,
    })
    Corner(Header, 22)
    local HeaderGrad = Make("UIGradient", {
        Color = ColorSequence.new(P.Panel, P.Panel:Lerp(P.Primary, 0.24)),
        Rotation = 90,
        Parent = Header,
    })

    CreateLogo(Header, 54, 24).Position = UDim2.fromOffset(18, 16)

    local Brand = TL(Header, "ZEO", 22, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(84, 18),
        Size = UDim2.fromOffset(120, 24),
        ZIndex = 192,
    })
    Bind(Brand, "TextColor3", "Text")
    local BrandGrad = Make("UIGradient", { Parent = Brand })
    SpinGrad(BrandGrad, 5)

    local SubBrand = TL(Header, "ACCESS  ·  LICENSE VERIFICATION", 9, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(86, 47),
        Size = UDim2.new(1, -110, 0, 12),
        ZIndex = 192,
    })
    Bind(SubBrand, "TextColor3", "Muted")

    local StatusDot = Make("Frame", {
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.new(1, -24, 0, 16),
        BackgroundColor3 = P.Ok,
        BorderSizePixel = 0,
        ZIndex = 192,
        Parent = Header,
    })
    Corner(StatusDot, 4)
    Bind(StatusDot, "BackgroundColor3", "Ok")

    local DotTween = TweenService:Create(StatusDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        BackgroundTransparency = 0.6,
    })
    DotTween:Play()

    ---------------------------------------------------------------- Body
    local Title = TL(Frame, "تفعيل الترخيص", 16, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 98),
        Size = UDim2.new(1, -32, 0, 20),
        ZIndex = 192,
    })
    Bind(Title, "TextColor3", "Text")

    local Desc = TL(Frame, "أدخل مفتاح الوصول الخاص بك لفتح لوحة التحكم.", 10, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(16, 122),
        Size = UDim2.new(1, -32, 0, 14),
        ZIndex = 192,
    })
    Bind(Desc, "TextColor3", "Muted")

    local FieldLabel = TL(Frame, "مفتاح الوصول", 9, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(20, 148),
        Size = UDim2.new(1, -40, 0, 12),
        ZIndex = 192,
    })
    Bind(FieldLabel, "TextColor3", "Secondary")

    local Box = Make("TextBox", {
        Size = UDim2.new(1, -40, 0, 44),
        Position = UDim2.fromOffset(20, 164),
        BackgroundColor3 = P.Bg,
        BorderSizePixel = 0,
        Text = Prefill or "",
        PlaceholderText = "ZEO-XXXX-XXXX-XXXX",
        PlaceholderColor3 = P.Muted,
        TextColor3 = P.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 192,
        Parent = Frame,
    })
    Corner(Box, 12)
    Bind(Box, "BackgroundColor3", "Bg")
    Bind(Box, "TextColor3", "Text")
    Bind(Box, "PlaceholderColor3", "Muted")
    local BoxStroke = Stroke(Box, P.Primary, 1.25, 0.25)

    Box.Focused:Connect(function()
        TweenService:Create(BoxStroke, TweenInfo.new(0.15), { Color = P.Secondary, Thickness = 1.9, Transparency = 0 }):Play()
    end)
    Box.FocusLost:Connect(function(Enter)
        TweenService:Create(BoxStroke, TweenInfo.new(0.15), { Color = P.Primary, Thickness = 1.25, Transparency = 0.25 }):Play()
    end)

    Box:GetPropertyChangedSignal("Text"):Connect(function()
        local Txt = string.upper(string.gsub(Box.Text, "%s+", ""))
        if Txt ~= Box.Text then
            Box.Text = Txt
        end
    end)

    ---------------------------------------------------------------- Buttons
    local RowW = KeyW - 40
    local PasteW = math.floor(RowW * 0.3) - 4
    local CheckW = math.floor(RowW * 0.7) - 4

    local PasteBtn = Make("TextButton", {
        Size = UDim2.fromOffset(PasteW, 42),
        Position = UDim2.fromOffset(20, 220),
        BackgroundColor3 = P.Card,
        BackgroundTransparency = 0.2,
        Text = "لصق",
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextColor3 = P.Text,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 192,
        Parent = Frame,
    })
    Corner(PasteBtn, 11)
    Bind(PasteBtn, "BackgroundColor3", "Card")
    Bind(PasteBtn, "TextColor3", "Text")
    AddPress(PasteBtn, PasteBtn)

    local CheckBtn = Make("TextButton", {
        Size = UDim2.fromOffset(CheckW, 42),
        Position = UDim2.fromOffset(20 + PasteW + 4, 220),
        BackgroundColor3 = P.Primary,
        Text = "تأكيد المفتاح  →",
        TextSize = 11.5,
        Font = Enum.Font.GothamBold,
        TextColor3 = P.Bg,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 192,
        Parent = Frame,
    })
    Corner(CheckBtn, 11)
    local CheckGrad = Make("UIGradient", {
        Color = ColorSequence.new(P.Primary, P.Glow),
        Parent = CheckBtn,
    })
    AddPress(CheckBtn, CheckBtn)

    ---------------------------------------------------------------- Status line
    local Msg = TL(Frame, "●  النظام جاهز لاستقبال المفتاح", 9.5, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(20, 270),
        Size = UDim2.new(1, -40, 0, 14),
        ZIndex = 192,
    })
    Bind(Msg, "TextColor3", "Muted")

    local function SetStatus(Text, Col)
        Msg.Text = "●  " .. tostring(Text)
        Msg.TextColor3 = Col or P.Muted
        StatusDot.BackgroundColor3 = Col or P.Ok
    end

    if Notice then SetStatus(Notice, P.Glow) end

    ---------------------------------------------------------------- Remember
    local Remember = true
    local RemBtn = Make("TextButton", {
        Size = UDim2.fromOffset(KeyW - 40, 22),
        Position = UDim2.fromOffset(20, 294),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 192,
        Parent = Frame,
    })

    local CheckBox = Make("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromOffset(0, 3),
        BackgroundColor3 = P.Ok,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 192,
        Parent = RemBtn,
    })
    Corner(CheckBox, 5)
    local CheckMark = TL(CheckBox, "✓", 11, P.Bg, Enum.Font.GothamBold, {
        Size = UDim2.new(1, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 193,
    })
    local RemLbl = TL(RemBtn, "تذكّر المفتاح على هذا الجهاز", 9.5, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(24, 0),
        Size = UDim2.new(1, -24, 1, 0),
        ZIndex = 192,
    })
    Bind(RemLbl, "TextColor3", "Muted")

    RemBtn.MouseButton1Click:Connect(function()
        Remember = not Remember
        CheckBox.BackgroundTransparency = Remember and 0.15 or 1
        CheckMark.Visible = Remember
    end)

    if typeof(writefile) ~= "function" then
        RemBtn.Visible = false
    end

    ---------------------------------------------------------------- Help
    local HelpBtn = Make("TextButton", {
        Size = UDim2.new(1, -40, 0, 22),
        Position = UDim2.fromOffset(20, KeyH - 30),
        BackgroundTransparency = 1,
        Text = "لا تملك مفتاحاً؟ تواصل مع المطوّر عبر تلجرام",
        TextSize = 9,
        Font = Enum.Font.GothamMedium,
        TextColor3 = P.Secondary,
        AutoButtonColor = false,
        ZIndex = 192,
        Parent = Frame,
    })
    Bind(HelpBtn, "TextColor3", "Secondary")
    HelpBtn.MouseButton1Click:Connect(OpenTelegram)

    ---------------------------------------------------------------- Logic
    local Checking, Attempts, LockedUntil = false, 0, 0

    local TryKey
    local function DoTry()
        local RawKey = string.upper(string.gsub(Box.Text or "", "%s+", ""))
        if #RawKey == 0 then
            SetStatus("يرجى إدخال المفتاح أولاً", P.Glow)
            Shake(Frame)
            return
        end
        if os.clock() < LockedUntil then
            SetStatus("المحاولات موقوفة مؤقتاً، انتظر " .. math.ceil(LockedUntil - os.clock()) .. " ث", DangerColor)
            return
        end

        Checking = true
        CheckBtn.Text = "جارٍ التحقق من المفتاح..."
        SetStatus("يتم الاتصال بخادم التحقق بشكل آمن", P.Secondary)

        task.spawn(function()
            local Valid = IsValidKey(RawKey)
            if not Frame.Parent then return end

            if Valid then
                if Remember then KeyStore.Save(RawKey) else KeyStore.Forget() end
                SetStatus("تم قبول المفتاح  ✓", P.Ok)
                CheckBtn.Text = "تم التحقق"
                CheckBtn.BackgroundColor3 = P.Ok
                CheckBtn.TextColor3 = P.Bg
                CheckGrad.Color = ColorSequence.new(P.Ok, P.Ok)
                SetStatus("تم التحقق بنجاح. جارٍ فتح لوحة التحكم...", P.Ok)

                task.wait(0.25)
                TweenService:Create(Frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { GroupTransparency = 1 }):Play()
                task.wait(0.2)
                Frame:Destroy()
                LaunchMainUI()
            else
                Attempts += 1
                CheckBtn.Text = "إعادة المحاولة  ↻"
                SetStatus(tostring(LastVerifyMessage), P.Glow)
                Shake(Frame)

                if Attempts >= Config.MaxKeyAttempts then
                    Attempts = 0
                    LockedUntil = os.clock() + Config.KeyLockSeconds
                    SetStatus("محاولات خاطئة كثيرة، أعد المحاولة بعد " .. Config.KeyLockSeconds .. " ث", DangerColor)
                end
            end
            Checking = false
        end)
    end

    CheckBtn.MouseButton1Click:Connect(function()
        if Checking then return end
        DoTry()
    end)

    Box.FocusLost:Connect(function(Enter)
        if Enter and not Checking then DoTry() end
    end)

    PasteBtn.MouseButton1Click:Connect(function()
        local Fn = getclipboard or get_clipboard
        if typeof(Fn) ~= "function" then
            SetStatus("اللصق التلقائي غير مدعوم، الصق المفتاح يدوياً", P.Glow)
            return
        end
        local Ok, Clip = pcall(Fn)
        if not Ok or typeof(Clip) ~= "string" or #Clip == 0 then
            SetStatus("الحافظة فارغة", P.Glow)
            return
        end
        Box.Text = string.upper(string.gsub(Clip, "%s+", ""))
        SetStatus("تم لصق المفتاح من الحافظة", P.Secondary)
    end)
end

--══════════════════════════════════════════════════════════════════════════════
--  [65]  STARTUP SPLASH
--══════════════════════════════════════════════════════════════════════════════

task.spawn(function()
    local View = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 400)

    local Splash = Make("CanvasGroup", {
        Name = "ZeoStartup",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = P.Bg,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        GroupTransparency = 0,
        ZIndex = 200,
        Parent = GUI,
    })
    local SplashGrad = Make("UIGradient", {
        Color = ColorSequence.new(P.Bg, P.Bg:Lerp(P.Primary, 0.14)),
        Rotation = 90,
        Parent = Splash,
    })

    local SCard = Make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(340, 244),
        BackgroundColor3 = P.Panel,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ZIndex = 201,
        Parent = Splash,
    })
    Corner(SCard, 22)
    Bind(SCard, "BackgroundColor3", "Panel")

    local SBorder = Stroke(SCard, P.Primary, 1.5, 0.15)
    local SBorderGrad = Make("UIGradient", { Parent = SBorder })
    SpinGrad(SBorderGrad, 4.2)

    local SFit = math.clamp(math.min(((View.X or 800) - 16) / 340, 1), 0.6, 1)
    local SScale = Make("UIScale", { Scale = SFit * 0.88, Parent = SCard })
    TweenService:Create(SScale, TweenInfo.new(0.34, Enum.EasingStyle.Quint), { Scale = SFit }):Play()

    local SAccent = Make("Frame", {
        Size = UDim2.new(1, -40, 0, 3),
        Position = UDim2.fromOffset(20, 0),
        BackgroundColor3 = P.Primary,
        BorderSizePixel = 0,
        ZIndex = 202,
        Parent = SCard,
    })
    Corner(SAccent, 2)
    local SAccentGrad = Make("UIGradient", { Parent = SAccent })
    SAccentGrad.Color = GradSeq()

    CreateLogo(SCard, 64, 30).Position = UDim2.new(0.5, -32, 0, 22)

    local STitle = TL(SCard, "ZEO", 26, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(12, 94),
        Size = UDim2.new(1, -24, 0, 30),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 202,
    })
    Bind(STitle, "TextColor3", "Text")
    local STitleGrad = Make("UIGradient", { Parent = STitle })
    SpinGrad(STitleGrad, 4)

    local SSub = TL(SCard, string.upper(Config.Product) .. "  ·  v" .. Config.Version, 9, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(12, 127),
        Size = UDim2.new(1, -24, 0, 12),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 202,
    })
    Bind(SSub, "TextColor3", "Muted")

    local SStatus = TL(SCard, "تهيئة النواة والخدمات...", 10, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(24, 166),
        Size = UDim2.new(1, -100, 0, 14),
        ZIndex = 202,
    })
    Bind(SStatus, "TextColor3", "Muted")

    local SPercent = TL(SCard, "0%", 10, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.new(1, -74, 0, 166),
        Size = UDim2.fromOffset(50, 14),
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 202,
    })
    Bind(SPercent, "TextColor3", "Secondary")

    local BarBG = Make("Frame", {
        Size = UDim2.new(1, -48, 0, 6),
        Position = UDim2.fromOffset(24, 192),
        BackgroundColor3 = P.Bg,
        BorderSizePixel = 0,
        ZIndex = 202,
        Parent = SCard,
    })
    Corner(BarBG, 6)
    Bind(BarBG, "BackgroundColor3", "Bg")

    local BarFill = Make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = P.Primary,
        BorderSizePixel = 0,
        ZIndex = 203,
        Parent = BarBG,
    })
    Corner(BarFill, 6)
    local BarGrad = Make("UIGradient", {
        Color = ColorSequence.new(P.Primary, P.Secondary),
        Parent = BarFill,
    })

    local Credit = TL(SCard, "Engineered by " .. Config.Name, 8, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.new(0, 0, 1, -26),
        Size = UDim2.new(1, 0, 0, 12),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 202,
    })
    Bind(Credit, "TextColor3", "Muted")

    local Steps = {
        { "تهيئة النواة والخدمات...", 0.25, 0.2 },
        { "تحميل الثيمات والمكوّنات...", 0.55, 0.2 },
        { "تجهيز أدوات التحكم...", 0.85, 0.2 },
        { "اكتمل التحميل", 1, 0.16 },
    }

    for _, Step in ipairs(Steps) do
        SStatus.Text = Step[1]
        TweenService:Create(BarFill, TweenInfo.new(Step[3], Enum.EasingStyle.Quad), {
            Size = UDim2.new(Step[2], 0, 1, 0),
        }):Play()
        TweenService:Create(SPercent, TweenInfo.new(Step[3], Enum.EasingStyle.Quad), {
            Text = tostring(math.floor(Step[2] * 100)) .. "%",
        }):Play()
        task.wait(Step[3])
    end

    ---------------------------------------------------------------- Auto login
    local Saved = KeyStore.Load()
    local SavedOk = false

    if Config.KeySystemEnabled and Saved then
        SStatus.Text = "جارٍ التحقق من الترخيص المحفوظ..."
        task.wait(0.12)
        SavedOk = IsValidKey(Saved)
    end

    task.wait(0.12)
    TweenService:Create(Splash, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { GroupTransparency = 1 }):Play()
    task.wait(0.22)
    Splash:Destroy()

    if not Config.KeySystemEnabled or SavedOk then
        LaunchMainUI()
    else
        ShowKeyBox(Saved, Saved and tostring(LastVerifyMessage) or nil)
    end
end)

--══════════════════════════════════════════════════════════════════════════════
--  END OF FILE · ZEO MOBILEFLY PRO v3.0.0 "AURORA"
--══════════════════════════════════════════════════════════════════════════════
--[[APPEND_3]]

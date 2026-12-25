--[[
════════════════════════════════════════════════════════════════════════
   ZEO  ·  MOBILEFLY PRO
   Flight & Utility Suite for Roblox
   Version 2.0.0  ·  Engineered by Zeo  ·  Telegram: @zeo_3
────────────────────────────────────────────────────────────────────────
   Architecture
     · Theme engine     8 tokenised palettes with live re-skinning
     · UI kit           Toggle / Slider / Tile / Action / Toast components
     · Feature modules  Flight, Movement, Guard, World, Radar, Tasks
     · Access layer     Server-side key verification with attempt lockout
     · Persistence      JSON profile plus optional remembered licence
────────────────────────────────────────────────────────────────────────
   Shortcuts   F6 Panel  ·  F7 Flight  ·  F8 NoClip  ·  Insert Quick bar
════════════════════════════════════════════════════════════════════════
--]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")

local Player = Players.LocalPlayer

--==================== الإعدادات ====================
local Config = {
    Name = "Zeo",
    Product = "MobileFly Pro",
    Version = "2.0.0",
    KeySystemEnabled = true,
    TelegramUser = "zeo_3",
    TelegramURL = "https://t.me/zeo_3",
    VerifyURL = "https://api.zaio1.serv00.net/verify",
    SaveFile = "MobileFly_Z1.json",
    KeyFile = "MobileFly_Z1.key",
    MaxKeyAttempts = 5,
    KeyLockSeconds = 20
}

local function C(r, g, b) return Color3.fromRGB(r, g, b) end

local Palettes = {
    ZeoDark = { Bg = C(8,9,15), Sidebar = C(12,14,23), Panel = C(17,20,32), Card = C(25,29,46),
        Primary = C(138,92,255), Secondary = C(64,214,255), Glow = C(255,90,170), Ok = C(58,232,160),
        Text = C(240,243,255), Muted = C(140,150,182) },
    Ice = { Bg = C(6,13,20), Sidebar = C(10,22,34), Panel = C(14,31,48), Card = C(21,44,66),
        Primary = C(56,189,248), Secondary = C(125,240,255), Glow = C(99,102,241), Ok = C(74,222,190),
        Text = C(236,250,255), Muted = C(132,168,190) },
    Blood = { Bg = C(16,7,12), Sidebar = C(26,11,19), Panel = C(37,15,27), Card = C(54,22,38),
        Primary = C(244,63,94), Secondary = C(251,146,60), Glow = C(217,70,239), Ok = C(74,222,150),
        Text = C(255,242,246), Muted = C(186,142,158) },
    Matrix = { Bg = C(5,12,10), Sidebar = C(8,20,16), Panel = C(11,29,23), Card = C(17,43,34),
        Primary = C(16,185,129), Secondary = C(110,231,183), Glow = C(34,211,238), Ok = C(132,245,140),
        Text = C(232,255,246), Muted = C(118,170,150) },
    Gold = { Bg = C(14,11,6), Sidebar = C(24,19,10), Panel = C(35,28,14), Card = C(52,41,20),
        Primary = C(245,176,40), Secondary = C(253,224,130), Glow = C(249,115,22), Ok = C(163,230,53),
        Text = C(255,248,232), Muted = C(192,170,124) },
    Ocean = { Bg = C(5,10,24), Sidebar = C(9,18,40), Panel = C(13,27,58), Card = C(21,40,84),
        Primary = C(59,130,246), Secondary = C(34,211,238), Glow = C(139,92,246), Ok = C(52,211,153),
        Text = C(236,244,255), Muted = C(140,165,210) },
    Sakura = { Bg = C(19,9,16), Sidebar = C(31,14,26), Panel = C(44,20,37), Card = C(64,30,54),
        Primary = C(244,114,182), Secondary = C(251,207,232), Glow = C(168,85,247), Ok = C(134,239,172),
        Text = C(255,240,248), Muted = C(206,156,186) },
    Sunset = { Bg = C(16,8,14), Sidebar = C(28,12,24), Panel = C(41,17,35), Card = C(60,26,48),
        Primary = C(251,113,62), Secondary = C(253,200,72), Glow = C(236,72,153), Ok = C(110,231,160),
        Text = C(255,244,238), Muted = C(203,154,146) }
}
local PaletteOrder = {"ZeoDark","Ice","Blood","Matrix","Gold","Ocean","Sakura","Sunset"}
local PaletteNames = {
    ZeoDark = "أوبسيديان", Ice = "جليدي", Blood = "قرمزي", Matrix = "زمردي",
    Gold = "ذهبي ملكي", Ocean = "محيطي", Sakura = "ساكورا", Sunset = "غروب"
}
local DangerColor = C(215, 40, 95)

--==================== الحالة ====================
local OrigGravity = workspace.Gravity
local Cam0 = workspace.CurrentCamera
local OrigFOV = Cam0 and Cam0.FieldOfView or 70
local OrigWalk, OrigJump = 16, 50

local SessionStartedAt = os.clock()
local LastFPSAlertAt = 0
local Authorized = not Config.KeySystemEnabled

local State = {
    Palette = "ZeoDark", UIScale = 100, Glass = 8, Particles = true, AnimBorder = true, ShowHUD = false,
    Flying = false, Camera3D = true, Smooth = true, FlyTrail = true, AutoReFly = false, Speed = 70,
    NoClip = false, GodMode = false, SafeSpot = true, AntiAFK = false,
    WalkSpeed = 16, JumpPower = 50, WalkSet = false, JumpSet = false,
    Gravity = math.floor(OrigGravity + 0.5), GravSet = false,
    FOV = math.floor(OrigFOV + 0.5), FOVSet = false,
    InfJump = false, TapTP = false,
    Fullbright = false, NoFog = false, TimeSet = false, Time = 14, Aura = false, Rainbow = false,
    AutoSave = false, SmoothTP = true,
    Up = false, Down = false, Minimized = false, FPS = 60, Ping = 0,
    LowHealthAlert = false, LowHealthLimit = 30, FPSAlert = false, FPSAlertLimit = 25
}

local SaveKeys = {"Palette","UIScale","Glass","Particles","AnimBorder","ShowHUD","Speed","Camera3D",
    "Smooth","FlyTrail","AutoReFly","SafeSpot","SmoothTP","LowHealthAlert","LowHealthLimit","FPSAlert","FPSAlertLimit"}

local function SaveConfig()
    if typeof(writefile) ~= "function" then return false end
    local Data = {}
    for _, K in ipairs(SaveKeys) do Data[K] = State[K] end
    return (pcall(function() writefile(Config.SaveFile, HttpService:JSONEncode(Data)) end))
end

local function LoadConfig()
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return false end
    local Ok, Raw = pcall(function()
        if isfile(Config.SaveFile) then return readfile(Config.SaveFile) end
    end)
    if not Ok or not Raw then return false end
    local Ok2, Data = pcall(function() return HttpService:JSONDecode(Raw) end)
    if not Ok2 or typeof(Data) ~= "table" then return false end
    for _, K in ipairs(SaveKeys) do
        if Data[K] ~= nil and typeof(Data[K]) == typeof(State[K]) then State[K] = Data[K] end
    end
    return true
end

LoadConfig()
if not Palettes[State.Palette] then State.Palette = "ZeoDark" end
local P = Palettes[State.Palette]
local ActiveTabName = "الرئيسية"

--==================== تنظيف النسخة القديمة ====================
pcall(function() RunService:UnbindFromRenderStep("ZeoFly") end)

local Parent = Player:WaitForChild("PlayerGui")
if typeof(gethui) == "function" then
    local Ok, Res = pcall(gethui)
    if Ok and Res then Parent = Res end
end
local Old = Parent:FindFirstChild("ZeoScriptGUI")
if Old then Old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "ZeoScriptGUI"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 1000
GUI.IgnoreGuiInset = true
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = Parent

--==================== أدوات عامة ====================
local Global, PageConns, Toggles = {}, {}, {}
local function Keep(Conn) Global[#Global + 1] = Conn; return Conn end
local function HoldConn(Conn) PageConns[#PageConns + 1] = Conn; return Conn end

local Notify, RefreshTabs, UpdateHUD, SyncToggles, LiveUpdate
local Pages = {}

local function Make(Class, Props)
    local I = Instance.new(Class)
    local Par
    for K, V in pairs(Props) do
        if K == "Parent" then Par = V else I[K] = V end
    end
    I.Parent = Par
    return I
end

local function Corner(Obj, R)
    local U = Instance.new("UICorner")
    U.CornerRadius = UDim.new(0, R)
    U.Parent = Obj
    return U
end

local function Stroke(Obj, Col, Th, Tr)
    local S = Instance.new("UIStroke")
    S.Color = Col
    S.Thickness = Th or 1
    S.Transparency = Tr or 0
    S.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    S.Parent = Obj
    return S
end

local function TL(Parent, Txt, Size, Col, FontEnum, Props)
    local L = Instance.new("TextLabel")
    L.BackgroundTransparency = 1
    L.Text = Txt
    L.TextSize = Size
    L.TextColor3 = Col
    L.Font = FontEnum or Enum.Font.GothamBold
    L.TextXAlignment = Enum.TextXAlignment.Left
    if Props then for K, V in pairs(Props) do L[K] = V end end
    L.Parent = Parent
    return L
end

-- ربط الألوان بالثيم
local Themed, Grads = {}, {}

local function Bind(Obj, Prop, Key)
    Obj[Prop] = P[Key]
    Themed[#Themed + 1] = { Obj, Prop, Key }
    return Obj
end

local function GradSeq()
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, P.Primary),
        ColorSequenceKeypoint.new(0.5, P.Secondary),
        ColorSequenceKeypoint.new(1, P.Glow)
    })
end

local function SpinGrad(Grad, Dur)
    Grads[#Grads + 1] = Grad
    local T = TweenService:Create(Grad, TweenInfo.new(Dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
    T:Play()
    return T
end

local function ApplyTheme()
    for i = #Themed, 1, -1 do
        local T = Themed[i]
        if T[1]:IsDescendantOf(game) then T[1][T[2]] = P[T[3]] else table.remove(Themed, i) end
    end
    for i = #Grads, 1, -1 do
        local G = Grads[i]
        if G:IsDescendantOf(game) then G.Color = GradSeq() else table.remove(Grads, i) end
    end
    if RefreshTabs then RefreshTabs() end
    if UpdateHUD then UpdateHUD() end
end

-- تأثير الضغط
local function AddPress(Btn, Target)
    local Sc = Instance.new("UIScale")
    Sc.Parent = Target
    local function Down()
        TweenService:Create(Sc, TweenInfo.new(0.07), { Scale = 0.95 }):Play()
    end
    local function Up()
        TweenService:Create(Sc, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
    end
    Btn.InputBegan:Connect(function(I)
        if I.UserInputType == Enum.UserInputType.Touch or I.UserInputType == Enum.UserInputType.MouseButton1 then Down() end
    end)
    Btn.InputEnded:Connect(function(I)
        if I.UserInputType == Enum.UserInputType.Touch or I.UserInputType == Enum.UserInputType.MouseButton1 then Up() end
    end)
    Btn.MouseLeave:Connect(Up)
    return Sc
end

local function CopyText(Txt)
    local Fn = setclipboard or toclipboard or set_clipboard
    if typeof(Fn) == "function" then pcall(Fn, Txt); return true end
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

--==================== الإشعارات ====================
local NotifyHolder = Make("Frame", {
    Size = UDim2.fromOffset(272, 320), Position = UDim2.new(0, 14, 0, 70),
    BackgroundTransparency = 1, ZIndex = 140, Parent = GUI
})
Make("UIListLayout", {
    HorizontalAlignment = Enum.HorizontalAlignment.Left, SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 8), Parent = NotifyHolder
})
local NotifyOrder = 0

Notify = function(TitleText, SubText, Accent, Duration)
    Duration = Duration or 2.6
    local Col = Accent or P.Secondary

    -- رمز الإشعار حسب نوعه
    local Glyph = "i"
    if Col == P.Ok then Glyph = "✓"
    elseif Col == P.Glow or Col == DangerColor then Glyph = "!"
    elseif Col == P.Muted then Glyph = "•" end

    local Existing = {}
    for _, V in ipairs(NotifyHolder:GetChildren()) do
        if V:IsA("Frame") then Existing[#Existing + 1] = V end
    end
    if #Existing >= 4 then
        table.sort(Existing, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        Existing[1]:Destroy()
    end
    NotifyOrder += 1

    local Wrap = Make("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, LayoutOrder = NotifyOrder, Parent = NotifyHolder })
    local Card = Make("TextButton", {
        Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(-310, 0), BackgroundColor3 = P.Panel,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false, Parent = Wrap
    })
    Corner(Card, 14)
    Stroke(Card, Col, 1.2, 0.35)
    Make("UIGradient", { Color = ColorSequence.new(P.Card, P.Panel), Rotation = 0, Parent = Card })

    local Plate = Make("Frame", {
        Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(10, 12),
        BackgroundColor3 = Col:Lerp(P.Bg, 0.78), BorderSizePixel = 0, Parent = Card
    })
    Corner(Plate, 10)
    Stroke(Plate, Col, 1, 0.5)
    TL(Plate, Glyph, 16, Col, Enum.Font.GothamBlack, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })

    TL(Card, tostring(TitleText), 12, P.Text, Enum.Font.GothamBlack, {
        Position = UDim2.fromOffset(54, 8), Size = UDim2.new(1, -64, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd
    })
    TL(Card, tostring(SubText or ""), 11, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(54, 27), Size = UDim2.new(1, -64, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd
    })
    local Prog = Make("Frame", {
        Position = UDim2.new(0, 14, 1, -5), Size = UDim2.new(1, -28, 0, 2),
        BackgroundColor3 = Col, BorderSizePixel = 0, Parent = Card
    })
    Corner(Prog, 2)

    TweenService:Create(Card, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) }):Play()
    TweenService:Create(Prog, TweenInfo.new(Duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()

    local function Dismiss()
        if Wrap.Parent then
            TweenService:Create(Card, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.fromOffset(-310, 0) }):Play()
            task.wait(0.24)
            if Wrap.Parent then Wrap:Destroy() end
        end
    end
    Card.Activated:Connect(function() task.spawn(Dismiss) end)
    task.delay(Duration, Dismiss)
end

--==================== السحب ====================
local function MakeDraggable(Object, Handle, OnTap)
    local DragInput, Moved, StartVec, StartUI

    Keep(Handle.InputBegan:Connect(function(Input)
        if DragInput then return end
        if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
            DragInput = Input; Moved = false
            StartVec = Input.Position; StartUI = Object.Position
        end
    end))

    Keep(UIS.InputChanged:Connect(function(Input)
        if not DragInput then return end
        local Match = (Input == DragInput) or (DragInput.UserInputType == Enum.UserInputType.MouseButton1 and Input.UserInputType == Enum.UserInputType.MouseMovement)
        if not Match then return end
        local Delta = Input.Position - StartVec
        if math.abs(Delta.X) + math.abs(Delta.Y) > 8 then Moved = true end
        if Moved then
            Object.Position = UDim2.new(StartUI.X.Scale, StartUI.X.Offset + Delta.X, StartUI.Y.Scale, StartUI.Y.Offset + Delta.Y)
        end
    end))

    Keep(UIS.InputEnded:Connect(function(Input)
        if not DragInput then return end
        local Match = (Input == DragInput) or (DragInput.UserInputType == Enum.UserInputType.MouseButton1 and Input.UserInputType == Enum.UserInputType.MouseButton1)
        if not Match then return end
        local WasTap = not Moved
        DragInput = nil
        if WasTap and OnTap then OnTap() end
    end))
end

--==================== الشعار المتحرك ====================
-- شعار هندسي مجرد بدون أحرف أو أسماء إضافية
local function CreateLogo(ParentObj, SizePx, FontPx)
    local Frame = Make("Frame", {
        Size = UDim2.fromOffset(SizePx, SizePx), BackgroundColor3 = P.Panel,
        BorderSizePixel = 0, ClipsDescendants = false, Parent = ParentObj
    })
    Bind(Frame, "BackgroundColor3", "Panel")
    Corner(Frame, math.floor(SizePx * 0.30))

    local Outer = Stroke(Frame, Color3.new(1, 1, 1), math.max(1.5, SizePx * 0.055), 0.08)
    local OuterGrad = Instance.new("UIGradient")
    OuterGrad.Color = GradSeq()
    OuterGrad.Parent = Outer
    SpinGrad(OuterGrad, 2.8)

    local Orbit = Make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.72, 0.72), BackgroundTransparency = 1,
        Rotation = 0, Parent = Frame
    })
    Corner(Orbit, 999)
    local OrbitStroke = Stroke(Orbit, P.Secondary, math.max(1, SizePx * 0.035), 0.18)
    Bind(OrbitStroke, "Color", "Secondary")
    TweenService:Create(Orbit, TweenInfo.new(5.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()

    local InnerOrbit = Make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.49, 0.49), BackgroundTransparency = 1,
        Rotation = 45, Parent = Frame
    })
    Corner(InnerOrbit, math.max(4, math.floor(SizePx * 0.12)))
    local InnerStroke = Stroke(InnerOrbit, P.Primary, math.max(1, SizePx * 0.025), 0.12)
    Bind(InnerStroke, "Color", "Primary")
    TweenService:Create(InnerOrbit, TweenInfo.new(3.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = -315}):Play()

    TweenService:Create(Outer, TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Transparency = 0.42
    }):Play()

    local Core = Make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.34, 0.34), Rotation = 45,
        BackgroundColor3 = P.Secondary, BorderSizePixel = 0, Parent = Frame
    })
    Corner(Core, math.max(2, math.floor(SizePx * 0.07)))
    local CoreGrad = Instance.new("UIGradient")
    CoreGrad.Color = GradSeq()
    CoreGrad.Parent = Core
    SpinGrad(CoreGrad, 2.1)

    for i = 1, 4 do
        local Angle = math.rad((i - 1) * 90)
        local Dot = Make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5 + math.cos(Angle) * 0.34, 0, 0.5 + math.sin(Angle) * 0.34, 0),
            Size = UDim2.fromOffset(math.max(2, SizePx * 0.085), math.max(2, SizePx * 0.085)),
            BackgroundColor3 = (i % 2 == 0) and P.Primary or P.Secondary,
            BorderSizePixel = 0, Parent = Frame
        })
        Corner(Dot, 99)
        local Pulse = TweenService:Create(Dot, TweenInfo.new(0.75 + i * 0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
            BackgroundTransparency = 0.65,
            Size = UDim2.fromOffset(math.max(2, SizePx * 0.12), math.max(2, SizePx * 0.12))
        })
        Pulse:Play()
    end

    local Scale = Make("UIScale", {Scale = 1, Parent = Frame})
    TweenService:Create(Scale, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Scale = 1.055}):Play()
    return Frame
end

--==================== الزر العائم ====================
local Float = Make("TextButton", {
    Size = UDim2.fromOffset(40, 56), Position = UDim2.new(0, 10, 0.3, 0),
    BackgroundTransparency = 1, Text = "", Visible = false, ZIndex = 30, Parent = GUI
})
local FloatLogo = CreateLogo(Float, 40, 20)
FloatLogo.Position = UDim2.fromScale(0, 0)

--==================== شريط HUD السريع ====================
local HUD = Make("Frame", {
    AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16),
    Size = UDim2.fromOffset(0, 50), AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 0.06, BorderSizePixel = 0, Visible = false, ZIndex = 25, Parent = GUI
})
Bind(HUD, "BackgroundColor3", "Sidebar")
Corner(HUD, 17)
local HUDStroke = Stroke(HUD, P.Primary, 1.4, 0.3)
Bind(HUDStroke, "Color", "Primary")
Make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = HUD
})
Make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = HUD })

local HUDBtns = {}
local HUDOrder = 0
local function MakeHUD(Key, Label, Width, Cb)
    HUDOrder += 1
    local B = Make("TextButton", {
        Size = UDim2.fromOffset(Width, 36), Text = Label, TextSize = 11, Font = Enum.Font.GothamBlack,
        BackgroundColor3 = P.Card, TextColor3 = P.Text,
        AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = HUDOrder, Parent = HUD
    })
    Corner(B, 12)
    Stroke(B, P.Primary, 1, 0.7)
    AddPress(B, B)
    B.Activated:Connect(Cb)
    HUDBtns[Key] = B
    return B
end

--==================== النافذة الرئيسية ====================
local VX, VY = 812, 375
if Cam0 then VX, VY = Cam0.ViewportSize.X, Cam0.ViewportSize.Y end
local W = math.clamp(math.floor(VX * 0.88), 310, 620)
local H = math.clamp(math.floor(VY * 0.82), 250, 520)
local TOP_H = 48
local SIDE_W = math.clamp(math.floor(W * 0.25), 88, 132)

local Main = Make("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(W, H),
    Position = UDim2.new(0.5, 0, 0.5, -H / 2), BorderSizePixel = 0, ClipsDescendants = true,
    Visible = false, ZIndex = 10, Parent = GUI
})
Bind(Main, "BackgroundColor3", "Bg")
Corner(Main, 16)
local MainScale = Make("UIScale", { Scale = State.UIScale / 100, Parent = Main })

local MainStroke = Stroke(Main, Color3.new(1, 1, 1), 1.8, 0)
local MainGrad = Instance.new("UIGradient")
MainGrad.Color = GradSeq()
MainGrad.Parent = MainStroke
local BorderTween = SpinGrad(MainGrad, 3.4)

-- جزيئات متحركة في الخلفية
local FX = Make("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true,
    ZIndex = 1, Visible = State.Particles, Parent = Main
})
local Rand = Random.new()
for i = 1, 16 do
    local Sz = Rand:NextInteger(3, 8)
    local X = Rand:NextNumber(0.02, 0.98)
    local Dot = Make("Frame", {
        Size = UDim2.fromOffset(Sz, Sz), BackgroundTransparency = Rand:NextNumber(0.55, 0.88),
        BorderSizePixel = 0, Position = UDim2.new(X, 0, 1, Sz), Parent = FX
    })
    Corner(Dot, 8)
    Bind(Dot, "BackgroundColor3", (i % 2 == 0) and "Primary" or "Secondary")
    local Dur = Rand:NextNumber(5, 11)
    task.delay(Rand:NextNumber(0, Dur), function()
        if Dot.Parent then
            TweenService:Create(Dot, TweenInfo.new(Dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
                Position = UDim2.new(X, 0, -0.08, 0)
            }):Play()
        end
    end)
end

-- الشريط العلوي
local TopBar = Make("Frame", { Size = UDim2.new(1, 0, 0, TOP_H), BorderSizePixel = 0, ZIndex = 3, Parent = Main })
Bind(TopBar, "BackgroundColor3", "Sidebar")
do
    local TopLine = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
        BorderSizePixel = 0, BackgroundTransparency = 0.7, Parent = TopBar
    })
    Bind(TopLine, "BackgroundColor3", "Primary")
end

local TopLogo = CreateLogo(TopBar, 32, 16)
TopLogo.Position = UDim2.fromOffset(10, 8)

local TitleLbl = TL(TopBar, "ZEO", 16, Color3.new(1, 1, 1), Enum.Font.GothamBlack, {
    Position = UDim2.fromOffset(50, 6), Size = UDim2.fromOffset(150, 20)
})
local TitleGrad = Instance.new("UIGradient")
TitleGrad.Color = GradSeq()
TitleGrad.Parent = TitleLbl
SpinGrad(TitleGrad, 4)
do
    local SubLbl = TL(TopBar, Config.Product .. "  ·  v" .. Config.Version, 9, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(50, 26), Size = UDim2.fromOffset(190, 14)
    })
    Bind(SubLbl, "TextColor3", "Muted")
end

local StatChip = TL(TopBar, "-- FPS", 10, P.Secondary, Enum.Font.GothamBlack, {
    Size = UDim2.fromOffset(106, 24), Position = UDim2.new(1, -194, 0.5, -12),
    BackgroundTransparency = 0, TextXAlignment = Enum.TextXAlignment.Center
})
Bind(StatChip, "BackgroundColor3", "Card")
Bind(StatChip, "TextColor3", "Secondary")
Corner(StatChip, 12)

local MinBtn = Make("TextButton", {
    Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -76, 0.5, -14), Text = "–",
    TextSize = 16, Font = Enum.Font.GothamBlack, AutoButtonColor = false, BorderSizePixel = 0, Parent = TopBar
})
Bind(MinBtn, "BackgroundColor3", "Card")
Bind(MinBtn, "TextColor3", "Secondary")
Corner(MinBtn, 9)
AddPress(MinBtn, MinBtn)

local CloseBtn = Make("TextButton", {
    Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -40, 0.5, -14), Text = "✕",
    TextSize = 12, Font = Enum.Font.GothamBlack, AutoButtonColor = false, BorderSizePixel = 0,
    BackgroundColor3 = DangerColor, Parent = TopBar
})
Bind(CloseBtn, "TextColor3", "Text")
Corner(CloseBtn, 9)
AddPress(CloseBtn, CloseBtn)

-- الشريط الجانبي
local SideBar = Make("Frame", {
    Size = UDim2.new(0, SIDE_W, 1, -TOP_H), Position = UDim2.fromOffset(0, TOP_H),
    BorderSizePixel = 0, ZIndex = 2, Parent = Main
})
Bind(SideBar, "BackgroundColor3", "Sidebar")

local TabHolder = Make("ScrollingFrame", {
    Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 6), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(), Parent = SideBar
})
Make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabHolder })
do
    local SideLine = Make("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BorderSizePixel = 0, BackgroundTransparency = 0.8, ZIndex = 3, Parent = SideBar })
    Bind(SideLine, "BackgroundColor3", "Primary")
end

-- منطقة الصفحات (CanvasGroup للانتقال الناعم)
local PageBase = UDim2.new(0, SIDE_W + 6, 0, TOP_H + 6)
local PageGroup = Make("CanvasGroup", {
    Size = UDim2.new(1, -(SIDE_W + 12), 1, -(TOP_H + 12)), Position = PageBase,
    BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 2, Parent = Main
})
Bind(PageGroup, "BackgroundColor3", "Panel")
Corner(PageGroup, 12)
Bind(Stroke(PageGroup, P.Primary, 1, 0.85), "Color", "Primary")

local Content = Make("ScrollingFrame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = PageGroup
})
Bind(Content, "ScrollBarImageColor3", "Secondary")
Make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Content })
Make("UIPadding", {
    PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 12), Parent = Content
})

local function ApplyGlass()
    local T = State.Glass / 100
    Main.BackgroundTransparency = T
    TopBar.BackgroundTransparency = math.clamp(T + 0.05, 0, 1)
    SideBar.BackgroundTransparency = math.clamp(T + 0.05, 0, 1)
end
ApplyGlass()

--==================== ميزات: الحماية ====================
local GodHealthConn, GodStateConn

local function ApplyGuard(Enabled, Silent)
    if GodHealthConn then GodHealthConn:Disconnect(); GodHealthConn = nil end
    if GodStateConn then GodStateConn:Disconnect(); GodStateConn = nil end

    local Char = Player.Character
    local Hum = Char and Char:FindFirstChildOfClass("Humanoid")

    if Enabled then
        if not Hum then
            State.GodMode = false
            UpdateHUD()
            if not Silent then Notify("الحماية", "لا توجد شخصية الآن", P.Glow) end
            return
        end
        State.GodMode = true
        pcall(function()
            Hum.MaxHealth = 1e9
            Hum.Health = 1e9
            Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        end)
        GodHealthConn = Hum.HealthChanged:Connect(function()
            if State.GodMode and Hum.Parent and Hum.Health < Hum.MaxHealth then
                pcall(function() Hum.Health = Hum.MaxHealth end)
            end
        end)
        GodStateConn = Hum.StateChanged:Connect(function(_, NewState)
            if State.GodMode and NewState == Enum.HumanoidStateType.Dead then
                pcall(function()
                    Hum:ChangeState(Enum.HumanoidStateType.Running)
                    Hum.Health = Hum.MaxHealth
                end)
            end
        end)
        if not Silent then Notify("الحماية", "مفعّلة", P.Ok) end
    else
        State.GodMode = false
        if Hum then
            pcall(function()
                Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                Hum.MaxHealth = 100
                Hum.Health = 100
            end)
        end
        if not Silent then Notify("الحماية", "متوقفة", P.Muted) end
    end
    UpdateHUD()
end

-- اختراق الجدران
local NoClipConn, NoClipAddConn
local NoClipParts, NoClipOrig = {}, {}

local function CachePart(Part)
    if Part:IsA("BasePart") and NoClipOrig[Part] == nil then
        NoClipOrig[Part] = Part.CanCollide
        NoClipParts[Part] = true
    end
end

local function SetNoClip(Enabled, Silent)
    State.NoClip = Enabled
    if NoClipConn then NoClipConn:Disconnect(); NoClipConn = nil end
    if NoClipAddConn then NoClipAddConn:Disconnect(); NoClipAddConn = nil end
    if Enabled then
        table.clear(NoClipParts); table.clear(NoClipOrig)
        local Char = Player.Character
        if Char then
            for _, D in ipairs(Char:GetDescendants()) do CachePart(D) end
            NoClipAddConn = Char.DescendantAdded:Connect(CachePart)
        end
        NoClipConn = RunService.Stepped:Connect(function()
            for Part in pairs(NoClipParts) do
                if Part.Parent then
                    if Part.CanCollide then Part.CanCollide = false end
                else
                    NoClipParts[Part] = nil; NoClipOrig[Part] = nil
                end
            end
        end)
        if not Silent then Notify("المرور عبر الجدران", "مفعّل", P.Secondary) end
    else
        for Part, Orig in pairs(NoClipOrig) do
            if Part.Parent then Part.CanCollide = Orig end
        end
        table.clear(NoClipParts); table.clear(NoClipOrig)
        if not Silent then Notify("المرور عبر الجدران", "متوقف", P.Muted) end
    end
    if SyncToggles then SyncToggles() end
end

-- مانع الخمول
local AFKConn
local function SetAntiAFK(On, Silent)
    State.AntiAFK = On
    if AFKConn then AFKConn:Disconnect(); AFKConn = nil end
    if On then
        AFKConn = Player.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
        end)
        if not Silent then Notify("مانع الخمول", "مفعّل", P.Ok) end
    elseif not Silent then
        Notify("مانع الخمول", "متوقف", P.Muted)
    end
end

--==================== ميزات: الطيران ====================
local DiedConn, FlyAttach, LinVel, AlignO, Humanoid, OldRotate
local RenderBound = false
local FlyVel = Vector3.zero
local TrailObj, TrailA0, TrailA1

local function RemoveTrail()
    if TrailObj then TrailObj:Destroy(); TrailObj = nil end
    if TrailA0 then TrailA0:Destroy(); TrailA0 = nil end
    if TrailA1 then TrailA1:Destroy(); TrailA1 = nil end
end

local function RefreshTrail()
    RemoveTrail()
    if not (State.Flying and State.FlyTrail) then return end
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not Root then return end
    TrailA0 = Instance.new("Attachment"); TrailA0.Position = Vector3.new(0, 1, 0); TrailA0.Parent = Root
    TrailA1 = Instance.new("Attachment"); TrailA1.Position = Vector3.new(0, -1, 0); TrailA1.Parent = Root
    TrailObj = Instance.new("Trail")
    TrailObj.Attachment0 = TrailA0
    TrailObj.Attachment1 = TrailA1
    TrailObj.Lifetime = 0.7
    TrailObj.LightEmission = 1
    TrailObj.FaceCamera = true
    TrailObj.Color = ColorSequence.new(P.Primary, P.Secondary)
    TrailObj.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
    TrailObj.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
    TrailObj.Parent = Root
end

local function StopFly(Silent)
    local Was = State.Flying
    State.Flying = false
    State.Up = false
    State.Down = false
    if RenderBound then
        pcall(function() RunService:UnbindFromRenderStep("ZeoFly") end)
        RenderBound = false
    end
    if DiedConn then DiedConn:Disconnect(); DiedConn = nil end
    if LinVel then LinVel:Destroy(); LinVel = nil end
    if AlignO then AlignO:Destroy(); AlignO = nil end
    if FlyAttach then FlyAttach:Destroy(); FlyAttach = nil end
    RemoveTrail()
    if Humanoid and Humanoid.Parent then
        Humanoid.PlatformStand = false
        if OldRotate ~= nil then Humanoid.AutoRotate = OldRotate end
    end
    UpdateHUD()
    if Was and not Silent then Notify("الطيران", "متوقف", P.Glow) end
end

local function StartFly(Silent)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
    if not Root or not Hum or Hum.Health <= 0 then return end

    StopFly(true)
    Humanoid = Hum
    OldRotate = Hum.AutoRotate
    State.Flying = true
    FlyVel = Vector3.zero
    Hum.PlatformStand = true
    Hum.AutoRotate = false
    DiedConn = Hum.Died:Connect(function() StopFly(true) end)

    FlyAttach = Instance.new("Attachment")
    FlyAttach.Name = "ZeoFlyAttach"
    FlyAttach.Parent = Root

    LinVel = Instance.new("LinearVelocity")
    LinVel.Attachment0 = FlyAttach
    LinVel.MaxForce = 1e9
    LinVel.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    LinVel.RelativeTo = Enum.ActuatorRelativeTo.World
    LinVel.VectorVelocity = Vector3.zero
    LinVel.Parent = Root

    AlignO = Instance.new("AlignOrientation")
    AlignO.Mode = Enum.OrientationAlignmentMode.OneAttachment
    AlignO.Attachment0 = FlyAttach
    AlignO.RigidityEnabled = true
    AlignO.CFrame = Root.CFrame.Rotation
    AlignO.Parent = Root

    RenderBound = true
    RunService:BindToRenderStep("ZeoFly", Enum.RenderPriority.Character.Value + 1, function(Dt)
        if not State.Flying or not Root.Parent or not Humanoid or Humanoid.Health <= 0 or not LinVel then
            StopFly(true)
            return
        end
        local Cam = workspace.CurrentCamera
        local Move = Humanoid.MoveDirection
        local Vertical = (State.Up and 1 or 0) - (State.Down and 1 or 0)
        local Dir = Move

        if Cam and State.Camera3D and Move.Magnitude > 0.05 then
            local LocalMove = Cam.CFrame:VectorToObjectSpace(Move)
            Dir = (Cam.CFrame.LookVector * -LocalMove.Z) + (Cam.CFrame.RightVector * LocalMove.X)
            if Dir.Magnitude > 1 then Dir = Dir.Unit end
        end

        local Target = (Dir * State.Speed) + Vector3.new(0, Vertical * State.Speed, 0)
        if State.Smooth then
            FlyVel = FlyVel:Lerp(Target, math.clamp(Dt * 9, 0, 1))
        else
            FlyVel = Target
        end
        LinVel.VectorVelocity = FlyVel

        if Cam then
            local Look = Cam.CFrame.LookVector
            local Flat = Vector3.new(Look.X, 0, Look.Z)
            if Flat.Magnitude > 1e-3 then
                AlignO.CFrame = CFrame.lookAt(Vector3.zero, Flat.Unit)
            end
        end
    end)

    RefreshTrail()
    UpdateHUD()
    if not Silent then Notify("الطيران", "السرعة " .. State.Speed, P.Secondary) end
end

--==================== ميزات: الحركة والعالم ====================
local function GetHum()
    local Char = Player.Character
    return Char and Char:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
    local Char = Player.Character
    return Char and Char:FindFirstChild("HumanoidRootPart")
end

do
    local H0 = GetHum()
    if H0 then OrigWalk = H0.WalkSpeed; OrigJump = H0.JumpPower end
end

-- قفز لا نهائي
Keep(UIS.JumpRequest:Connect(function()
    if State.InfJump then
        local Hum = GetHum()
        if Hum then Hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

-- انتقال بالنقر
local function TapTeleport(Ray)
    local Root = GetRoot()
    if not Root then return end
    local Params = RaycastParams.new()
    Params.FilterType = Enum.RaycastFilterType.Exclude
    Params.FilterDescendantsInstances = { Player.Character }
    local Res = workspace:Raycast(Ray.Origin, Ray.Direction * 2000, Params)
    if Res then
        Root.AssemblyLinearVelocity = Vector3.zero
        Root.CFrame = CFrame.new(Res.Position + Vector3.new(0, 3.5, 0)) * Root.CFrame.Rotation
    end
end

Keep(UIS.TouchTapInWorld:Connect(function(Pos, Processed)
    if Processed or not State.TapTP then return end
    local Cam = workspace.CurrentCamera
    if Cam then TapTeleport(Cam:ScreenPointToRay(Pos.X, Pos.Y)) end
end))

Keep(UIS.InputBegan:Connect(function(Input, Processed)
    if Processed or not State.TapTP then return end
    if Input.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local Cam = workspace.CurrentCamera
        local M = UIS:GetMouseLocation()
        if Cam then TapTeleport(Cam:ViewportPointToRay(M.X, M.Y)) end
    end
end))

-- الإضاءة
local OrigLight = {
    Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
    GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
    ClockTime = Lighting.ClockTime
}

local function EnforceWorld()
    if State.Fullbright then
        Lighting.Brightness = 2
        Lighting.Ambient = C(190, 190, 190)
        Lighting.OutdoorAmbient = C(190, 190, 190)
        Lighting.GlobalShadows = false
    end
    if State.NoFog then
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 1e5
    end
    if State.TimeSet then Lighting.ClockTime = State.Time end
end

local function SetFullbright(On)
    State.Fullbright = On
    if On then
        EnforceWorld()
    else
        Lighting.Brightness = OrigLight.Brightness
        Lighting.Ambient = OrigLight.Ambient
        Lighting.OutdoorAmbient = OrigLight.OutdoorAmbient
        Lighting.GlobalShadows = OrigLight.GlobalShadows
    end
end

local function SetNoFog(On)
    State.NoFog = On
    if On then
        EnforceWorld()
    else
        Lighting.FogEnd = OrigLight.FogEnd
        Lighting.FogStart = OrigLight.FogStart
    end
end

-- هالة الشخصية
local AuraObj
local function RefreshAura()
    if AuraObj then AuraObj:Destroy(); AuraObj = nil end
    if not State.Aura then return end
    local Char = Player.Character
    if not Char then return end
    AuraObj = Instance.new("Highlight")
    AuraObj.Adornee = Char
    AuraObj.FillColor = P.Primary
    AuraObj.OutlineColor = P.Secondary
    AuraObj.FillTransparency = 0.55
    AuraObj.OutlineTransparency = 0
    AuraObj.Parent = Char
end

local function SetAura(On)
    State.Aura = On
    RefreshAura()
end

-- تصفير الميزات
local function ResetFeatures(Silent)
    State.WalkSet = false; State.JumpSet = false; State.FOVSet = false
    State.TimeSet = false; State.GravSet = false
    State.WalkSpeed = OrigWalk; State.JumpPower = OrigJump
    State.Gravity = math.floor(OrigGravity + 0.5); State.FOV = math.floor(OrigFOV + 0.5)
    local Hum = GetHum()
    if Hum then Hum.WalkSpeed = OrigWalk; Hum.JumpPower = OrigJump end
    workspace.Gravity = OrigGravity
    local Cam = workspace.CurrentCamera
    if Cam then Cam.FieldOfView = OrigFOV end
    SetFullbright(false); SetNoFog(false)
    Lighting.ClockTime = OrigLight.ClockTime
    State.InfJump = false; State.TapTP = false; State.Rainbow = false
    State.LowHealthAlert = false; State.LowHealthLimit = 30
    SetAura(false)
    SetAntiAFK(false, true)
    if not Silent then Notify("إعادة الضبط", "تم تصفير الميزات", P.Secondary) end
end

--==================== الأماكن ====================
local Spots, SpotCounter = {}, 0
local LastSafeCFrame

local function SaveSpot(Prefix)
    local Root = GetRoot()
    if not Root then return end
    SpotCounter += 1
    local Name = (Prefix or "مكان") .. " #" .. SpotCounter
    table.insert(Spots, { Name = Name, CFrame = Root.CFrame })
    if #Spots > 15 then table.remove(Spots, 1) end
    Notify("حفظ", Name, P.Secondary)
    if ActiveTabName == "أماكن" and Main.Visible and Pages["أماكن"] then Pages["أماكن"]() end
end

local function GoSpot(Entry)
    local Root = GetRoot()
    if not Root then return end
    local Target = Entry.CFrame + Vector3.new(0, 2, 0)
    Root.AssemblyLinearVelocity = Vector3.zero
    if State.SmoothTP then
        TweenService:Create(Root, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { CFrame = Target }):Play()
    else
        Root.CFrame = Target
    end
    Notify("تنقل", Entry.Name, P.Primary)
end

-- إنقاذ السقوط
task.spawn(function()
    while GUI.Parent do
        task.wait(0.2)
        local Root, Hum = GetRoot(), GetHum()
        if Root and Hum and Hum.Health > 0 then
            local Destroy = workspace.FallenPartsDestroyHeight
            if Destroy < -1e5 then Destroy = -500 end
            if Root.Position.Y < Destroy + 250 then
                if State.SafeSpot and LastSafeCFrame then
                    Root.AssemblyLinearVelocity = Vector3.zero
                    Root.CFrame = LastSafeCFrame + Vector3.new(0, 4, 0)
                    Notify("إنقاذ", "رجوع لمكان آمن", P.Secondary)
                end
            elseif not State.Flying and Hum.FloorMaterial ~= Enum.Material.Air then
                LastSafeCFrame = Root.CFrame
            end
        end
    end
end)

task.spawn(function()
    while GUI.Parent do
        task.wait(15)
        if State.AutoSave then SaveSpot("تلقائي") end
    end
end)

--==================== حلقات عامة (FPS / بينق / مؤثرات) ====================
do
    local Frames, LastT, Acc = 0, os.clock(), 0
    Keep(RunService.Heartbeat:Connect(function()
        Frames += 1
        local Now = os.clock()
        if Now - LastT >= 0.5 then
            State.FPS = math.floor(Frames / (Now - LastT) + 0.5)
            Frames = 0; LastT = Now
            local Ping = 0
            pcall(function() Ping = math.floor(Player:GetNetworkPing() * 2000) end)
            State.Ping = Ping
            StatChip.Text = State.FPS .. " FPS · " .. Ping .. "ms"
            if State.FPSAlert and State.FPS < (State.FPSAlertLimit or 25) then
                local AlertNow = os.clock()
                if not LastFPSAlertAt or AlertNow - LastFPSAlertAt >= 20 then
                    LastFPSAlertAt = AlertNow
                    if Notify then Notify("تنبيه الأداء", "معدل الإطارات نزل إلى " .. tostring(State.FPS) .. " FPS", P.Glow) end
                end
            end
            EnforceWorld()
            if LiveUpdate then LiveUpdate() end
        end
    end))

    Keep(RunService.RenderStepped:Connect(function()
        if State.FOVSet then
            local Cam = workspace.CurrentCamera
            if Cam then Cam.FieldOfView = State.FOV end
        end
        if State.Aura and State.Rainbow and AuraObj then
            local Hue = (os.clock() * 0.25) % 1
            AuraObj.FillColor = Color3.fromHSV(Hue, 0.85, 1)
            AuraObj.OutlineColor = Color3.fromHSV((Hue + 0.5) % 1, 0.85, 1)
        end
    end))
end

--==================== مفاتيح الكمبيوتر ====================
Keep(UIS.InputBegan:Connect(function(Input, Processed)
    if Processed or not State.Flying then return end
    if Input.KeyCode == Enum.KeyCode.Space then
        State.Up = true; State.Down = false; UpdateHUD()
    elseif Input.KeyCode == Enum.KeyCode.LeftShift or Input.KeyCode == Enum.KeyCode.LeftControl then
        State.Down = true; State.Up = false; UpdateHUD()
    end
end))

Keep(UIS.InputEnded:Connect(function(Input)
    if not State.Flying then return end
    if Input.KeyCode == Enum.KeyCode.Space then
        State.Up = false; UpdateHUD()
    elseif Input.KeyCode == Enum.KeyCode.LeftShift or Input.KeyCode == Enum.KeyCode.LeftControl then
        State.Down = false; UpdateHUD()
    end
end))

--==================== HUD ====================
MakeHUD("Fly", "✈  طيران", 80, function()
    if State.Flying then StopFly() else StartFly() end
end)
MakeHUD("Up", "▲", 42, function() end)
MakeHUD("Down", "▼", 42, function() end)
MakeHUD("God", "◈  حماية", 80, function() ApplyGuard(not State.GodMode) end)

-- أزرار الصعود والنزول: مسك بدل ضغطة (تمنع الضغط بالغلط)
local function HoldHUD(Key, Dir)
    local B, Active = HUDBtns[Key], nil
    B.InputBegan:Connect(function(I)
        if not State.Flying then return end
        if I.UserInputType == Enum.UserInputType.Touch or I.UserInputType == Enum.UserInputType.MouseButton1 then
            Active = I
            State.Up = Dir > 0
            State.Down = Dir < 0
            UpdateHUD()
        end
    end)
    B.InputEnded:Connect(function(I)
        if I == Active then
            Active = nil
            State.Up = false; State.Down = false
            UpdateHUD()
        end
    end)
end
HoldHUD("Up", 1)
HoldHUD("Down", -1)

SyncToggles = function()
    for _, R in ipairs(Toggles) do pcall(R, true) end
end

UpdateHUD = function()
    if not HUDBtns.Fly then return end
    local function Paint(B, On, Dim)
        TweenService:Create(B, TweenInfo.new(0.14), {
            BackgroundColor3 = On and P.Ok or P.Card,
            TextColor3 = On and P.Bg or P.Text,
            BackgroundTransparency = Dim and 0.55 or 0
        }):Play()
    end
    Paint(HUDBtns.Fly, State.Flying, false)
    Paint(HUDBtns.Up, State.Up, not State.Flying)
    Paint(HUDBtns.Down, State.Down, not State.Flying)
    Paint(HUDBtns.God, State.GodMode, false)
    HUDBtns.Up.Visible = true
    HUDBtns.Down.Visible = true
    SyncToggles()
end
UpdateHUD()

--==================== ميزات قوية ====================
local TeleportService = game:GetService("TeleportService")
local Ext = { ESP = false, XRay = false, Spin = false, Freeze = false, Zoom = false }
local PlayerFavorites = {}
local PlayerHubSearch = ""
local ESPObjs, XrayParts, SpinConn = {}, {}, nil
local OrigZoomMax, OrigZoomMin = Player.CameraMaxZoomDistance, Player.CameraMinZoomDistance

local function BuildESP(Pl)
    local Char = Pl.Character
    local Head = Char and Char:FindFirstChild("Head")
    if not Head then return end
    if ESPObjs[Pl] then ESPObjs[Pl]:Destroy() end
    local Hl = Instance.new("Highlight")
    Hl.Adornee = Char
    Hl.FillColor = P.Glow; Hl.OutlineColor = Color3.new(1, 1, 1)
    Hl.FillTransparency = 0.6
    Hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    local Bb = Instance.new("BillboardGui")
    Bb.Name = "Tag"; Bb.Adornee = Head; Bb.AlwaysOnTop = true
    Bb.Size = UDim2.fromOffset(140, 24); Bb.StudsOffset = Vector3.new(0, 2.5, 0)
    Bb.Parent = Hl
    TL(Bb, Pl.DisplayName, 12, Color3.new(1, 1, 1), Enum.Font.GothamBlack, {
        Name = "L", Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3
    })
    Hl.Parent = Char
    ESPObjs[Pl] = Hl
end

local function SetESP(On)
    Ext.ESP = On
    if not On then
        for _, O in pairs(ESPObjs) do O:Destroy() end
        table.clear(ESPObjs)
    end
    Notify("رصد اللاعبين", On and "مفعّل" or "متوقف", On and P.Ok or P.Muted)
end

task.spawn(function()
    while GUI.Parent do
        task.wait(0.5)
        if Ext.ESP then
            local My = GetRoot()
            for _, Pl in ipairs(Players:GetPlayers()) do
                if Pl ~= Player and Pl.Character then
                    local Hl = ESPObjs[Pl]
                    if not Hl or not Hl.Parent or Hl.Adornee ~= Pl.Character then
                        BuildESP(Pl); Hl = ESPObjs[Pl]
                    end
                    local R = Pl.Character:FindFirstChild("HumanoidRootPart")
                    local Lb = Hl and Hl:FindFirstChild("Tag") and Hl.Tag:FindFirstChild("L")
                    if Lb and R and My then
                        Lb.Text = Pl.DisplayName .. " · " .. math.floor((R.Position - My.Position).Magnitude) .. "m"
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
            if D:IsA("BasePart") and D.Transparency < 0.5
                and not (D.Parent and D.Parent:FindFirstChildOfClass("Humanoid")) then
                XrayParts[D] = true
                D.LocalTransparencyModifier = 0.7
            end
        end
    else
        for D in pairs(XrayParts) do
            if D.Parent then D.LocalTransparencyModifier = 0 end
        end
        table.clear(XrayParts)
    end
    Notify("الرؤية الموسّعة", On and "مفعّلة" or "متوقفة", On and P.Ok or P.Muted)
end

local function SetSpin(On)
    Ext.Spin = On
    if SpinConn then SpinConn:Disconnect(); SpinConn = nil end
    if On then
        SpinConn = RunService.Heartbeat:Connect(function()
            local R = GetRoot()
            if R then R.CFrame = R.CFrame * CFrame.Angles(0, math.rad(25), 0) end
        end)
    end
end

local function SetFreeze(On)
    Ext.Freeze = On
    local R = GetRoot()
    if R then R.Anchored = On end
end

local function SetZoom(On)
    Ext.Zoom = On
    Player.CameraMaxZoomDistance = On and 1000 or OrigZoomMax
    Player.CameraMinZoomDistance = On and 0.5 or OrigZoomMin
end

local function FPSBoost()
    task.spawn(function()
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        Lighting.GlobalShadows = false
        local N = 0
        for _, D in ipairs(workspace:GetDescendants()) do
            if D:IsA("BasePart") then
                D.Material = Enum.Material.SmoothPlastic; D.CastShadow = false
            elseif D:IsA("ParticleEmitter") or D:IsA("Trail") or D:IsA("Smoke") or D:IsA("Fire") then
                D.Enabled = false
            end
            N += 1
            if N % 400 == 0 then task.wait() end
        end
        Notify("الأداء", "تم رفع الـ FPS", P.Ok)
    end)
end

local function Spectate(Pl)
    local Cam = workspace.CurrentCamera
    local Hum = Pl and Pl.Character and Pl.Character:FindFirstChildOfClass("Humanoid") or GetHum()
    if Cam and Hum then Cam.CameraSubject = Hum end
end

--==================== مكونات الواجهة ====================
local LO = 0
local function NextLO() LO += 1; return LO end

local function ClearContent()
    for _, Conn in ipairs(PageConns) do Conn:Disconnect() end
    table.clear(PageConns)
    table.clear(Toggles)
    LiveUpdate = nil
    LO = 0
    Content.ScrollingEnabled = true
    for _, V in ipairs(Content:GetChildren()) do
        if V:IsA("GuiObject") then V:Destroy() end
    end
end

-- عنوان قسم مع خط فاصل متلاشٍ
local function Section(Txt)
    local F = Make("Frame", { Size = UDim2.new(1, -4, 0, 28), BackgroundTransparency = 1, LayoutOrder = NextLO(), Parent = Content })
    local Dot = Make("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0, 3, 0, 10), BackgroundColor3 = P.Secondary, BorderSizePixel = 0, Parent = F })
    Corner(Dot, 3)
    TL(F, Txt, 11, P.Text, Enum.Font.GothamBlack, { Size = UDim2.new(1, -18, 0, 26), Position = UDim2.fromOffset(16, 0) })
    local Line = Make("Frame", { Size = UDim2.new(1, -4, 0, 1), Position = UDim2.new(0, 2, 1, -2), BackgroundColor3 = P.Primary, BorderSizePixel = 0, Parent = F })
    Make("UIGradient", { Transparency = NumberSequence.new(0.35, 1), Parent = Line })
end

-- نص إرشادي (يرجع العنصر حتى يمكن تحديث نصه لاحقاً)
local function Hint(Txt)
    return TL(Content, Txt, 10, P.Muted, Enum.Font.GothamMedium, {
        Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        TextWrapped = true, LayoutOrder = NextLO()
    })
end

local function CardFrame(Height)
    local F = Make("Frame", { Size = UDim2.new(1, -4, 0, Height), BackgroundColor3 = P.Card, BorderSizePixel = 0, LayoutOrder = NextLO(), Parent = Content })
    Corner(F, 12)
    local S = Stroke(F, P.Primary, 1, 0.8)
    Make("UIGradient", { Color = ColorSequence.new(P.Card:Lerp(P.Text, 0.035), P.Card), Rotation = 90, Parent = F })
    return F, S
end

local function Toggle(Name, Desc, Get, Set)
    local F, S = CardFrame(Desc and 52 or 42)
    local Btn = Make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = F })
    AddPress(Btn, F)
    TL(F, Name, 12, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(14, Desc and 7 or 0), Size = UDim2.new(1, -84, 0, Desc and 18 or 42),
        TextTruncate = Enum.TextTruncate.AtEnd
    })
    if Desc then
        TL(F, Desc, 10, P.Muted, Enum.Font.GothamMedium, {
            Position = UDim2.fromOffset(14, 27), Size = UDim2.new(1, -84, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd
        })
    end
    local Track = Make("Frame", { Size = UDim2.fromOffset(44, 24), Position = UDim2.new(1, -58, 0.5, -12), BackgroundColor3 = P.Bg, BorderSizePixel = 0, Parent = F })
    Corner(Track, 12)
    local TrackStroke = Stroke(Track, P.Muted, 1, 0.6)
    local Knob = Make("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = P.Muted, BorderSizePixel = 0, Parent = Track })
    Corner(Knob, 9)

    local function Refresh(Anim)
        local On = Get() and true or false
        local Info = TweenInfo.new(Anim and 0.2 or 0, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TweenService:Create(Track, Info, { BackgroundColor3 = On and P.Ok:Lerp(P.Bg, 0.65) or P.Bg }):Play()
        TweenService:Create(TrackStroke, Info, { Color = On and P.Ok or P.Muted, Transparency = On and 0.1 or 0.6 }):Play()
        TweenService:Create(Knob, Info, {
            Position = On and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = On and P.Ok or P.Muted
        }):Play()
        TweenService:Create(S, Info, { Transparency = On and 0.35 or 0.8, Color = On and P.Ok or P.Primary }):Play()
    end
    Btn.Activated:Connect(function()
        local Ok, Err = pcall(function() Set(not Get()) end)
        if not Ok then
            warn("[Zeo] Toggle error: " .. tostring(Err))
            Notify("تعذّر تغيير الحالة", "حدث خطأ أثناء تنفيذ الأمر، حاول مرة أخرى", P.Glow)
        end
        Refresh(true)
    end)
    Toggles[#Toggles + 1] = Refresh
    Refresh(false)
end

local function ActionButton(Txt, Accent, Cb)
    local Col = Accent or P.Primary
    local Danger = (Col == DangerColor)
    local B = Make("TextButton", {
        Size = UDim2.new(1, -4, 0, 46), BackgroundColor3 = P.Card, Text = Txt,
        TextColor3 = Danger and C(255, 214, 224) or P.Text, TextSize = 12, TextWrapped = true,
        Font = Enum.Font.GothamBold, AutoButtonColor = false, BorderSizePixel = 0, Active = true,
        ClipsDescendants = true, LayoutOrder = NextLO(), Parent = Content
    })
    Corner(B, 12)
    local Edge = Stroke(B, Col, 1.2, 0.5)
    Make("UIGradient", {
        Color = ColorSequence.new(P.Card:Lerp(Col, 0.26), P.Card:Lerp(Col, 0.05)), Rotation = 0, Parent = B
    })
    local Rail = Make("Frame", {
        Size = UDim2.new(0, 3, 1, -20), Position = UDim2.fromOffset(8, 10),
        BackgroundColor3 = Col, BorderSizePixel = 0, Parent = B
    })
    Corner(Rail, 3)
    TL(B, "›", 20, Col, Enum.Font.GothamBlack, {
        Size = UDim2.fromOffset(20, 24), Position = UDim2.new(1, -26, 0.5, -12), TextXAlignment = Enum.TextXAlignment.Center
    })
    local Shine = Make("Frame", {
        Size = UDim2.new(0, 36, 1.4, 0), Position = UDim2.new(0, -50, -0.2, 0), Rotation = 18,
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0, Parent = B
    })

    local Busy = false
    B.Activated:Connect(function()
        if Busy then return end
        Busy = true
        TweenService:Create(Edge, TweenInfo.new(0.12), { Transparency = 0, Thickness = 1.8 }):Play()
        TweenService:Create(Shine, TweenInfo.new(0.34, Enum.EasingStyle.Quad), { Position = UDim2.new(1, 20, -0.2, 0) }):Play()
        task.delay(0.22, function()
            if Edge.Parent then TweenService:Create(Edge, TweenInfo.new(0.2), { Transparency = 0.5, Thickness = 1.2 }):Play() end
        end)
        task.delay(0.42, function()
            if Shine.Parent then Shine.Position = UDim2.new(0, -50, -0.2, 0) end
        end)
        local Ok, Err = pcall(Cb)
        if not Ok then
            warn("[Zeo] Button error: " .. tostring(Err))
            Notify("تعذّر تنفيذ الأمر", "حدث خطأ أثناء تشغيل الميزة، حاول مرة أخرى", P.Glow)
        end
        task.delay(0.25, function() Busy = false end)
    end)
    AddPress(B, B)
    return B
end

local function Slider(Name, MinV, MaxV, InitV, OnChange, Suffix)
    local F = CardFrame(58)
    TL(F, Name, 12, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -110, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd
    })
    local Val = TL(F, InitV .. (Suffix or ""), 11, P.Secondary, Enum.Font.GothamBlack, {
        Position = UDim2.new(1, -82, 0, 7), Size = UDim2.fromOffset(68, 20), TextXAlignment = Enum.TextXAlignment.Center,
        BackgroundTransparency = 0, BackgroundColor3 = P.Bg
    })
    Corner(Val, 8)
    local Track = Make("Frame", { Size = UDim2.new(1, -28, 0, 6), Position = UDim2.fromOffset(14, 38), BackgroundColor3 = P.Bg, BorderSizePixel = 0, Parent = F })
    Corner(Track, 6)
    local R0 = math.clamp((InitV - MinV) / (MaxV - MinV), 0, 1)
    local Fill = Make("Frame", { Size = UDim2.new(R0, 0, 1, 0), BackgroundColor3 = P.Secondary, BorderSizePixel = 0, Parent = Track })
    Corner(Fill, 6)
    Make("UIGradient", { Color = ColorSequence.new(P.Primary, P.Secondary), Parent = Fill })
    local Knob = Make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), Position = UDim2.new(R0, 0, 0.5, 0),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = Track
    })
    Corner(Knob, 8)
    Stroke(Knob, P.Secondary, 2.2, 0)

    local DragInput
    local function ApplyX(X)
        local R = math.clamp((X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
        local V = math.floor(MinV + (MaxV - MinV) * R + 0.5)
        Fill.Size = UDim2.new(R, 0, 1, 0)
        Knob.Position = UDim2.new(R, 0, 0.5, 0)
        Val.Text = V .. (Suffix or "")
        OnChange(V)
    end
    F.InputBegan:Connect(function(Inp)
        if DragInput then return end
        if Inp.UserInputType == Enum.UserInputType.Touch or Inp.UserInputType == Enum.UserInputType.MouseButton1 then
            DragInput = Inp
            Content.ScrollingEnabled = false
            ApplyX(Inp.Position.X)
        end
    end)
    HoldConn(UIS.InputChanged:Connect(function(Inp)
        if not DragInput then return end
        if Inp == DragInput or (DragInput.UserInputType == Enum.UserInputType.MouseButton1 and Inp.UserInputType == Enum.UserInputType.MouseMovement) then
            ApplyX(Inp.Position.X)
        end
    end))
    HoldConn(UIS.InputEnded:Connect(function(Inp)
        if not DragInput then return end
        if Inp == DragInput or (DragInput.UserInputType == Enum.UserInputType.MouseButton1 and Inp.UserInputType == Enum.UserInputType.MouseButton1) then
            DragInput = nil
            Content.ScrollingEnabled = true
        end
    end))
end

local function Presets(List, OnPick)
    local Row = Make("Frame", { Size = UDim2.new(1, -4, 0, 30), BackgroundTransparency = 1, LayoutOrder = NextLO(), Parent = Content })
    Make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), Parent = Row })
    local N = #List
    for _, V in ipairs(List) do
        local B = Make("TextButton", {
            Size = UDim2.new(1 / N, -((N - 1) * 6) / N, 1, 0), BackgroundColor3 = P.Card, Text = tostring(V),
            TextColor3 = P.Secondary, TextSize = 11, Font = Enum.Font.GothamBlack, AutoButtonColor = false, BorderSizePixel = 0, Parent = Row
        })
        Corner(B, 10)
        Stroke(B, P.Secondary, 1, 0.7)
        AddPress(B, B)
        B.Activated:Connect(function() OnPick(V) end)
    end
end

local function Grid(Cols, CellH)
    local F = Make("Frame", {
        Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = NextLO(), Parent = Content
    })
    Make("UIGridLayout", {
        CellPadding = UDim2.fromOffset(6, 6),
        CellSize = UDim2.new(1 / Cols, -((Cols - 1) * 6) / Cols, 0, CellH),
        SortOrder = Enum.SortOrder.LayoutOrder, Parent = F
    })
    return F
end

local GridOrder = 0
local function ToggleTile(G, Icon, Name, Get, Set)
    GridOrder += 1
    local B = Make("TextButton", { BackgroundColor3 = P.Card, Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = GridOrder, Parent = G })
    Corner(B, 14)
    local S = Stroke(B, P.Primary, 1.2, 0.7)
    Make("UIGradient", { Color = ColorSequence.new(P.Card:Lerp(P.Text, 0.04), P.Card:Lerp(P.Primary, 0.08)), Rotation = 90, Parent = B })
    local IconPlate = Make("Frame", { Size = UDim2.fromOffset(34, 28), Position = UDim2.new(0.5, -17, 0, 6), BackgroundColor3 = P.Bg, BorderSizePixel = 0, Parent = B })
    Corner(IconPlate, 9)
    local IconStroke = Stroke(IconPlate, P.Primary, 1, 0.45)
    local I = TL(IconPlate, Icon, 17, P.Text, Enum.Font.GothamBold, {
        Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center
    })
    local N = TL(B, Name, 10, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(3, 36), Size = UDim2.new(1, -6, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd
    })
    local StateDot = Make("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(1, -13, 0, 7), BackgroundColor3 = P.Muted, BorderSizePixel = 0, Parent = B })
    Corner(StateDot, 3)
    AddPress(B, B)
    local function Refresh(Anim)
        local On = Get() and true or false
        local Info = TweenInfo.new(Anim and 0.2 or 0, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        TweenService:Create(B, Info, { BackgroundColor3 = On and P.Card:Lerp(P.Ok, 0.2) or P.Card }):Play()
        TweenService:Create(S, Info, { Color = On and P.Ok or P.Primary, Transparency = On and 0.1 or 0.7, Thickness = On and 1.8 or 1.2 }):Play()
        TweenService:Create(IconPlate, Info, { BackgroundColor3 = On and P.Ok:Lerp(P.Bg, 0.72) or P.Bg }):Play()
        TweenService:Create(IconStroke, Info, { Color = On and P.Ok or P.Primary, Transparency = On and 0.1 or 0.45 }):Play()
        TweenService:Create(I, Info, { TextColor3 = On and P.Ok or P.Text }):Play()
        TweenService:Create(N, Info, { TextColor3 = On and P.Ok or P.Text }):Play()
        TweenService:Create(StateDot, Info, { BackgroundColor3 = On and P.Ok or P.Muted }):Play()
    end
    B.Activated:Connect(function()
        local Ok, Err = pcall(function() Set(not Get()) end)
        if not Ok then
            warn("[Zeo] Toggle error: " .. tostring(Err))
            Notify("تعذّر تشغيل الميزة", "تحقق من حالة الشخصية ثم حاول مجدداً", P.Glow)
        end
        Refresh(true)
    end)
    Toggles[#Toggles + 1] = Refresh
    Refresh(false)
end

local function StatTile(G, Icon, Title)
    GridOrder += 1
    local F = Make("Frame", { BackgroundColor3 = P.Card, BorderSizePixel = 0, LayoutOrder = GridOrder, Parent = G })
    Corner(F, 12)
    Stroke(F, P.Primary, 1, 0.82)
    Make("UIGradient", { Color = ColorSequence.new(P.Card:Lerp(P.Text, 0.04), P.Card), Rotation = 90, Parent = F })
    TL(F, Icon .. "  " .. Title, 10, P.Muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -14, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd
    })
    return TL(F, "--", 14, P.Text, Enum.Font.GothamBlack, {
        Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -14, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd
    })
end

--==================== الصفحات ====================
local function SetPalette(Name)
    if not Palettes[Name] then return end
    State.Palette = Name
    P = Palettes[Name]
    ApplyTheme()
    if AuraObj then AuraObj.FillColor = P.Primary; AuraObj.OutlineColor = P.Secondary end
    if State.Flying then RefreshTrail() end
    Notify("الثيم", PaletteNames[Name], P.Secondary)
    Pages[ActiveTabName]()
end

Pages["الرئيسية"] = function()
    ClearContent()
    GridOrder = 0

    -- بطاقة الترحيب
    local Hour = tonumber(os.date("%H")) or 12
    local Greeting = (Hour >= 5 and Hour < 12) and "صباح الخير" or ((Hour >= 12 and Hour < 18) and "طاب يومك" or "مساء الخير")
    local F = CardFrame(82)
    local Glow = Make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = F })
    Corner(Glow, 12)
    local GG = Make("UIGradient", {
        Color = ColorSequence.new(P.Primary, P.Secondary), Transparency = NumberSequence.new(0.78, 0.94), Parent = Glow
    })
    TweenService:Create(GG, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }):Play()
    local Av = Make("ImageLabel", {
        Size = UDim2.fromOffset(54, 54), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = P.Bg,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. Player.UserId .. "&w=150&h=150", BorderSizePixel = 0, Parent = F
    })
    Corner(Av, 27)
    Stroke(Av, P.Secondary, 2, 0)
    TL(F, Greeting, 10, P.Secondary, Enum.Font.GothamBold, { Position = UDim2.fromOffset(80, 13), Size = UDim2.new(1, -150, 0, 14) })
    TL(F, Player.DisplayName, 15, P.Text, Enum.Font.GothamBlack, {
        Position = UDim2.fromOffset(80, 28), Size = UDim2.new(1, -150, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd
    })
    TL(F, "@" .. Player.Name .. "  •  جلسة نشطة", 10, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(80, 52), Size = UDim2.new(1, -92, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd
    })
    local Badge = TL(F, "PRO", 9, P.Bg, Enum.Font.GothamBlack, {
        Size = UDim2.fromOffset(40, 18), Position = UDim2.new(1, -52, 0, 12), BackgroundTransparency = 0,
        BackgroundColor3 = P.Primary, TextXAlignment = Enum.TextXAlignment.Center
    })
    Corner(Badge, 9)

    Section("تحكم سريع")
    local Q = Grid(4, 54)
    ToggleTile(Q, "✈️", "طيران", function() return State.Flying end, function(V) if V then StartFly() else StopFly() end end)
    ToggleTile(Q, "🛡️", "حماية", function() return State.GodMode end, function(V) ApplyGuard(V) end)
    ToggleTile(Q, "👻", "عبور الجدران", function() return State.NoClip end, function(V) SetNoClip(V) end)
    ToggleTile(Q, "🦘", "قفز مفتوح", function() return State.InfJump end, function(V) State.InfJump = V end)

    Section("القياس المباشر")
    local G = Grid(3, 46)
    local FPSV = StatTile(G, "⚡", "FPS")
    local PingV = StatTile(G, "📶", "الاستجابة")
    local HPV = StatTile(G, "❤️", "الصحة")
    local SpdV = StatTile(G, "💨", "السرعة")
    local PosV = StatTile(G, "📍", "الموقع")
    local PlrV = StatTile(G, "👥", "اللاعبون")
    local SessionV = StatTile(G, "⏱️", "مدة الجلسة")
    PosV.TextSize = 11

    LiveUpdate = function()
        local Hum, Root = GetHum(), GetRoot()
        FPSV.Text = tostring(State.FPS)
        PingV.Text = State.Ping .. " ms"
        HPV.Text = Hum and ((Hum.MaxHealth > 1e6) and "∞" or tostring(math.floor(Hum.Health))) or "--"
        SpdV.Text = Root and tostring(math.floor(Root.AssemblyLinearVelocity.Magnitude)) or "--"
        if Root then
            PosV.Text = math.floor(Root.Position.X) .. ", " .. math.floor(Root.Position.Y) .. ", " .. math.floor(Root.Position.Z)
        else
            PosV.Text = "--"
        end
        PlrV.Text = tostring(#Players:GetPlayers())
        local Elapsed = math.max(0, math.floor(os.clock() - SessionStartedAt))
        local Hours = math.floor(Elapsed / 3600)
        local Minutes = math.floor((Elapsed % 3600) / 60)
        local Seconds = Elapsed % 60
        SessionV.Text = string.format("%02d:%02d:%02d", Hours, Minutes, Seconds)
    end
    LiveUpdate()

    Section("نسخ سريع")
    ActionButton("نسخ الإحداثيات الحالية", P.Secondary, function()
        local Root = GetRoot()
        if not Root then Notify("الإحداثيات", "الشخصية غير جاهزة حالياً", P.Glow); return end
        local V = Root.Position
        local Text = string.format("Vector3.new(%.2f, %.2f, %.2f)", V.X, V.Y, V.Z)
        CopyText(Text)
        Notify("الإحداثيات", "تم نسخ موقعك الحالي", P.Ok)
    end)
    ActionButton("نسخ اسم المستخدم", P.Primary, function()
        CopyText(Player.Name)
        Notify("الحساب", "تم نسخ اسم المستخدم", P.Ok)
    end)
    ActionButton("نسخ الموقع والاتجاه", P.Glow, function()
        local Root = GetRoot()
        if not Root then Notify("الموقع", "الشخصية غير جاهزة حالياً", P.Glow); return end
        local Pos, Rot = Root.Position, Root.Orientation
        CopyText(string.format("Position: %.2f, %.2f, %.2f\nRotation: %.1f, %.1f, %.1f", Pos.X, Pos.Y, Pos.Z, Rot.X, Rot.Y, Rot.Z))
        Notify("الموقع", "تم نسخ الموقع والاتجاه", P.Ok)
    end)

    Section("أدوات مساعدة")
    ActionButton("إصلاح الكاميرا واستعادة التقريب", P.Secondary, function()
        local Camera = workspace.CurrentCamera
        local Hum = GetHum()
        if Camera then
            Camera.CameraType = Enum.CameraType.Custom
            if Hum then Camera.CameraSubject = Hum end
            Camera.FieldOfView = OrigFOV
            State.FOVSet = false
            Notify("الكاميرا", "تمت إعادة الإعدادات للوضع الطبيعي", P.Ok)
        end
    end)
    ActionButton("إعادة اللوحة إلى منتصف الشاشة", P.Primary, function()
        Main.Position = UDim2.new(0.5, 0, 0.5, -Main.AbsoluteSize.Y / 2)
        Float.Position = UDim2.new(0, 10, 0.3, 0)
        Notify("الواجهة", "تمت إعادة ضبط موضع الواجهة", P.Ok)
    end)
end

Pages["طيران"] = function()
    ClearContent()
    Section("التحكم بالطيران")
    Toggle("تفعيل وضع الطيران", "الاتجاه من عصا الحركة والارتفاع من زاوية الكاميرا", function() return State.Flying end, function(V)
        if V then StartFly() else StopFly() end
    end)
    Slider("سرعة الطيران", 10, 300, State.Speed, function(V) State.Speed = V end)
    Presets({35, 70, 130, 220}, function(V) State.Speed = V; Pages["طيران"]() end)
    Toggle("طيران ثلاثي الأبعاد", "الحركة تتبع اتجاه نظر الكاميرا", function() return State.Camera3D end, function(V) State.Camera3D = V end)
    Toggle("تسارع سلس", "تسارع وتباطؤ تدريجي أثناء الطيران", function() return State.Smooth end, function(V) State.Smooth = V end)
    Toggle("أثر ضوئي", "مسار ملوّن خلف الشخصية أثناء الطيران", function() return State.FlyTrail end, function(V) State.FlyTrail = V; RefreshTrail() end)
    Toggle("استئناف الطيران تلقائياً", "يعيد تفعيل الطيران بعد إعادة الظهور", function() return State.AutoReFly end, function(V) State.AutoReFly = V end)
    Hint("لوحة المفاتيح: Space للصعود، وShift أو Ctrl للنزول. الجوال: اضغط مطولاً على ▲ ▼ في الشريط السفلي أثناء الطيران.")
end

Pages["حركة"] = function()
    ClearContent()
    Section("السرعة والقفز والجاذبية")
    Slider("سرعة المشي", 16, 140, State.WalkSpeed, function(V)
        State.WalkSpeed = V; State.WalkSet = true
        local Hum = GetHum()
        if Hum then Hum.WalkSpeed = V end
    end)
    Slider("قوة القفز", 30, 250, State.JumpPower, function(V)
        State.JumpPower = V; State.JumpSet = true
        local Hum = GetHum()
        if Hum then Hum.UseJumpPower = true; Hum.JumpPower = V end
    end)
    Slider("الجاذبية", 20, 300, State.Gravity, function(V)
        State.Gravity = V; State.GravSet = true
        workspace.Gravity = V
    end)
    Section("ميزات الحركة")
    Toggle("قفز لا نهائي", "قفزات متتالية في الهواء دون حد", function() return State.InfJump end, function(V) State.InfJump = V end)
    Toggle("انتقال بالنقر", "المس نقطة على الأرض للانتقال إليها (الكمبيوتر: Ctrl + نقر)", function() return State.TapTP end, function(V) State.TapTP = V end)
    ActionButton("إعادة ضبط الحركة", P.Glow, function()
        State.WalkSet = false; State.JumpSet = false; State.GravSet = false
        State.WalkSpeed = OrigWalk; State.JumpPower = OrigJump; State.Gravity = math.floor(OrigGravity + 0.5)
        local Hum = GetHum()
        if Hum then Hum.WalkSpeed = OrigWalk; Hum.JumpPower = OrigJump end
        workspace.Gravity = OrigGravity
        Notify("الحركة", "تمت استعادة القيم الأصلية", P.Secondary)
        Pages["حركة"]()
    end)
end

Pages["أماكن"] = function()
    ClearContent()
    Section("المواقع المحفوظة")
    ActionButton("حفظ موقعي الحالي", P.Secondary, function() SaveSpot("مكان") end)
    Toggle("حفظ تلقائي كل 15 ثانية", "يسجّل موقعك دورياً كنقطة استرجاع", function() return State.AutoSave end, function(V) State.AutoSave = V end)
    Toggle("انتقال انسيابي", "حركة انزلاق بدل الانتقال الفوري", function() return State.SmoothTP end, function(V) State.SmoothTP = V end)
    if #Spots == 0 then Hint("لا توجد مواقع محفوظة بعد. اضغط «حفظ موقعي الحالي» لإضافة أول نقطة.") end
    for Idx, Entry in ipairs(Spots) do
        local Row = CardFrame(38)
        local Badge = TL(Row, tostring(Idx), 11, P.Bg, Enum.Font.GothamBlack, {
            Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 0,
            BackgroundColor3 = P.Secondary, TextXAlignment = Enum.TextXAlignment.Center
        })
        Corner(Badge, 11)
        local Go = Make("TextButton", {
            Size = UDim2.new(1, -112, 1, 0), Position = UDim2.fromOffset(38, 0), BackgroundTransparency = 1,
            Text = Entry.Name, TextColor3 = P.Text, TextSize = 12, Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = Row
        })
        Go.Activated:Connect(function() GoSpot(Entry) end)
        local Del = Make("TextButton", {
            Size = UDim2.fromOffset(44, 24), Position = UDim2.new(1, -52, 0.5, -12), BackgroundColor3 = DangerColor,
            Text = "حذف", TextColor3 = Color3.new(1, 1, 1), TextSize = 10, Font = Enum.Font.GothamBlack,
            AutoButtonColor = false, Parent = Row
        })
        Corner(Del, 7)
        AddPress(Del, Del)
        Del.Activated:Connect(function() table.remove(Spots, Idx); Pages["أماكن"]() end)
    end
end

Pages["حماية"] = function()
    ClearContent()
    Section("الحماية والثبات")
    Toggle("وضع الحماية", "صحة مرتفعة جداً مع تعطيل حالة الموت", function() return State.GodMode end, function(V) ApplyGuard(V) end)
    Toggle("إنقاذ السقوط", "يعيدك إلى آخر موقع آمن عند السقوط خارج الخريطة", function() return State.SafeSpot end, function(V) State.SafeSpot = V end)
    Toggle("المرور عبر الجدران", "عبور الأجسام الصلبة دون تصادم", function() return State.NoClip end, function(V) SetNoClip(V) end)
    Toggle("مانع الخمول (Anti-AFK)", "يمنع فصلك بسبب عدم النشاط", function() return State.AntiAFK end, function(V) SetAntiAFK(V) end)
    Hint("تعمل هذه الحماية على جهازك فقط، ولا تمنع أي ضرر يحتسبه الخادم.")
end

Pages["العالم"] = function()
    ClearContent()
    Section("الإضاءة والرؤية")
    Toggle("إضاءة شاملة", "إزالة الظلال وإضاءة الخريطة بالكامل", function() return State.Fullbright end, function(V) SetFullbright(V) end)
    Toggle("بدون ضباب", "إلغاء الضباب لمسافة رؤية أبعد", function() return State.NoFog end, function(V) SetNoFog(V) end)
    Slider("وقت اليوم", 0, 24, State.Time, function(V)
        State.Time = V; State.TimeSet = true
        Lighting.ClockTime = V
    end, " س")
    Slider("مجال الرؤية (FOV)", 40, 120, State.FOV, function(V)
        State.FOV = V; State.FOVSet = true
    end)
    ActionButton("استعادة الوقت والرؤية الأصلية", P.Glow, function()
        State.TimeSet = false; State.FOVSet = false
        State.FOV = math.floor(OrigFOV + 0.5)
        Lighting.ClockTime = OrigLight.ClockTime
        local Cam = workspace.CurrentCamera
        if Cam then Cam.FieldOfView = OrigFOV end
        Pages["العالم"]()
    end)
    Section("مظهر الشخصية")
    Toggle("هالة متوهجة", "إطار متوهج حول شخصيتك (يظهر لك فقط)", function() return State.Aura end, function(V) SetAura(V) end)
    Toggle("هالة قوس قزح", "تدرّج ألوان متحرك باستمرار", function() return State.Rainbow end, function(V) State.Rainbow = V end)
end

Pages["إعدادات"] = function()
    ClearContent()
    GridOrder = 0
    Section("المظهر والثيمات")
    local TG = Grid(2, 52)
    for _, Name in ipairs(PaletteOrder) do
        GridOrder += 1
        local Pal = Palettes[Name]
        local Sel = (Name == State.Palette)
        local B = Make("TextButton", { BackgroundColor3 = Pal.Panel, Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = GridOrder, Parent = TG })
        Corner(B, 10)
        Stroke(B, Sel and Pal.Secondary or Pal.Card, Sel and 2.2 or 1, 0)
        for i, Key in ipairs({"Primary", "Secondary", "Glow"}) do
            local Dot = Make("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(8 + (i - 1) * 17, 9), BackgroundColor3 = Pal[Key], BorderSizePixel = 0, Parent = B })
            Corner(Dot, 7)
        end
        TL(B, PaletteNames[Name], 11, Pal.Text, Enum.Font.GothamBlack, { Position = UDim2.fromOffset(8, 28), Size = UDim2.new(1, -16, 0, 16) })
        if Sel then
            TL(B, "✓", 14, Pal.Ok, Enum.Font.GothamBlack, { Position = UDim2.new(1, -26, 0, 6), Size = UDim2.fromOffset(20, 20), TextXAlignment = Enum.TextXAlignment.Center })
        end
        AddPress(B, B)
        B.Activated:Connect(function() SetPalette(Name) end)
    end

    Section("الواجهة")
    Toggle("جزيئات متحركة", "تأثير جزيئات هادئة في الخلفية", function() return State.Particles end, function(V) State.Particles = V; FX.Visible = V end)
    Toggle("إطار متحرك", "تدرّج لوني متحرك على حدود النافذة", function() return State.AnimBorder end, function(V)
        State.AnimBorder = V
        if V then BorderTween:Play() else BorderTween:Pause() end
    end)
    Toggle("شريط الأزرار السريع", "شريط تحكم عائم أسفل الشاشة", function() return State.ShowHUD end, function(V) State.ShowHUD = V; HUD.Visible = V end)
    Slider("شفافية النافذة", 0, 50, State.Glass, function(V) State.Glass = V; ApplyGlass() end, "%")
    Slider("حجم الواجهة", 70, 125, State.UIScale, function(V) State.UIScale = V; MainScale.Scale = V / 100 end, "%")

    Section("الملف الشخصي")
    ActionButton("حفظ الإعدادات", P.Ok, function()
        if SaveConfig() then Notify("حفظ", "تم حفظ الإعدادات", P.Ok)
        else Notify("حفظ", "المنفّذ لا يدعم الحفظ", P.Glow) end
    end)
    ActionButton("تحميل الإعدادات", P.Secondary, function()
        if LoadConfig() then
            P = Palettes[State.Palette] or Palettes.ZeoDark
            ApplyTheme(); ApplyGlass()
            MainScale.Scale = State.UIScale / 100
            FX.Visible = State.Particles
            HUD.Visible = State.ShowHUD
            if State.AnimBorder then BorderTween:Play() else BorderTween:Pause() end
            Notify("تحميل", "تم تحميل الإعدادات", P.Ok)
            Pages["إعدادات"]()
        else
            Notify("تحميل", "لا يوجد ملف إعدادات محفوظ", P.Glow)
        end
    end)
    ActionButton("تصفير كل الميزات", P.Glow, function() ResetFeatures(); SyncToggles() end)

    Section("المطوّر والدعم")
    ActionButton("المطوّر: Zeo  ·  الإصدار " .. Config.Version, P.Primary, function() end)
    ActionButton("تلجرام: @" .. Config.TelegramUser, P.Secondary, OpenTelegram)
    ActionButton("نسخ رابط تلجرام", P.Ok, function()
        if CopyText(Config.TelegramURL) then Notify("تم النسخ", Config.TelegramURL, P.Ok)
        else Notify("الرابط", Config.TelegramURL, P.Secondary) end
    end)
    ActionButton("إيقاف السكربت وإزالة الواجهة", DangerColor, function()
        ResetFeatures(true)
        StopFly(true)
        SetNoClip(false, true)
        ApplyGuard(false, true)
        pcall(function() SetESP(false); SetXRay(false); SetSpin(false); SetFreeze(false); SetZoom(false); Spectate(nil) end)
        for _, Conn in ipairs(PageConns) do Conn:Disconnect() end
        for _, Conn in ipairs(Global) do Conn:Disconnect() end
        GUI:Destroy()
    end)
end

Pages["أدوات سريعة"] = function()
    ClearContent()
    Section("معلومات الجلسة")
    ActionButton("نسخ إحداثياتي الحالية", P.Secondary, function()
        local Root = GetRoot()
        if not Root then Notify("الإحداثيات", "الشخصية غير جاهزة", P.Glow); return end
        local Pos = Root.Position
        local TextValue = string.format("%.1f, %.1f, %.1f", Pos.X, Pos.Y, Pos.Z)
        if CopyText(TextValue) then
            Notify("تم النسخ", TextValue, P.Ok)
        else
            Notify("إحداثياتي", TextValue, P.Secondary)
        end
    end)
    ActionButton("نسخ اسم المستخدم", P.Primary, function()
        if CopyText(Player.Name) then Notify("تم النسخ", "@" .. Player.Name, P.Ok)
        else Notify("اسم المستخدم", "@" .. Player.Name, P.Secondary) end
    end)
    ActionButton("نسخ معرّف الخادم", P.Secondary, function()
        local Id = game.JobId
        if Id == "" then Id = "Studio / Local Session" end
        if CopyText(Id) then Notify("تم النسخ", "تم نسخ معرّف الجلسة", P.Ok)
        else Notify("معرّف الجلسة", Id, P.Secondary) end
    end)
    ActionButton("نسخ ملخص الجلسة", P.Glow, function()
        local Elapsed = math.max(0, math.floor(os.clock() - SessionStartedAt))
        local Summary = string.format("Zeo | اللاعب: %s | اللاعبين: %d | مدة الجلسة: %02d:%02d:%02d | FPS: %d | Ping: %d ms", Player.Name, #Players:GetPlayers(), math.floor(Elapsed/3600), math.floor(Elapsed/60)%60, Elapsed%60, math.floor(State.FPS or 0), math.floor(State.Ping or 0))
        if CopyText(Summary) then Notify("تم نسخ الملخص", "ملخص الجلسة صار بالحافظة", P.Ok)
        else Notify("ملخص الجلسة", Summary, P.Secondary) end
    end)

    Section("التنبيهات")
    Toggle("تنبيه انخفاض الصحة", "يعرض تنبيهاً عندما تنخفض صحتك عن الحد المحدد", function()
        return State.LowHealthAlert
    end, function(V)
        State.LowHealthAlert = V
        Notify("تنبيه الصحة", V and ("سيتم تنبيهك تحت " .. State.LowHealthLimit .. " HP") or "تم إيقاف التنبيه", V and P.Ok or P.Muted)
    end)
    Slider("حد تنبيه الصحة", 5, 95, State.LowHealthLimit, function(V)
        State.LowHealthLimit = V
    end, " HP")

    Section("إصلاحات سريعة")
    ActionButton("إعادة ضبط الكاميرا", P.Secondary, function()
        local Cam = workspace.CurrentCamera
        local Hum = GetHum()
        if Cam then
            Cam.CameraType = Enum.CameraType.Custom
            if Hum then Cam.CameraSubject = Hum end
            Cam.FieldOfView = OrigFOV
            State.FOVSet = false
            Notify("الكاميرا", "تمت إعادتها للوضع الطبيعي", P.Ok)
        end
    end)
    ActionButton("إعادة الشخصية", P.Glow, function()
        local Hum = GetHum()
        if Hum then
            Hum.Health = 0
            Notify("الشخصية", "جارٍ إعادة الشخصية", P.Secondary)
        else
            Notify("الشخصية", "الشخصية غير جاهزة", P.Glow)
        end
    end)
    ActionButton("إعادة الاتصال بالخادم", P.Primary, function()
        TeleportService:Teleport(game.PlaceId, Player)
    end)
    Hint("ملاحظة: نسخ النصوص يحتاج إلى منفّذ يدعم setclipboard أو وظيفة النسخ المكافئة.")
end

Pages["أدوات اللاعب"] = function()
    ClearContent()
    GridOrder = 0

    Section("كشف اللاعبين والرؤية")
    local Vision = Grid(3, 58)
    ToggleTile(Vision, "👁️", "أسماء ومسافة", function() return Ext.ESP end, SetESP)
    ToggleTile(Vision, "🧱", "رؤية عبر الجدران", function() return Ext.XRay end, SetXRay)
    ToggleTile(Vision, "🔭", "تحكم بالتقريب", function() return Ext.Zoom end, SetZoom)

    Section("التأثير على الشخصية")
    local Effects = Grid(2, 58)
    ToggleTile(Effects, "🌀", "تدوير الشخصية", function() return Ext.Spin end, SetSpin)
    ToggleTile(Effects, "🧊", "تجميد الشخصية", function() return Ext.Freeze end, SetFreeze)

    Section("أدوات الخريطة")
    local ToolStatus = Hint("جارٍ فحص الأدوات الموجودة في حقيبتك...")
    local ToolHost = Make("Frame", {
        Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = NextLO(), Parent = Content
    })
    Make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ToolHost })

    local function RefreshMapTools()
        for _, Child in ipairs(ToolHost:GetChildren()) do
            if Child:IsA("GuiObject") then Child:Destroy() end
        end
        local Found = {}
        local Backpack = Player:FindFirstChildOfClass("Backpack")
        if Backpack then
            for _, Item in ipairs(Backpack:GetChildren()) do
                if Item:IsA("Tool") then Found[#Found + 1] = Item end
            end
        end
        local Char = Player.Character
        if Char then
            for _, Item in ipairs(Char:GetChildren()) do
                if Item:IsA("Tool") then Found[#Found + 1] = Item end
            end
        end
        ToolStatus.Text = "الأدوات المكتشفة: " .. tostring(#Found)
        if #Found == 0 then
            Hint("لا توجد أدوات حالياً. احصل على أداة من الخريطة ثم اضغط «تحديث الأدوات».")
            return
        end
        for Index, Tool in ipairs(Found) do
            local Row = Make("Frame", {
                Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = P.Card,
                BorderSizePixel = 0, LayoutOrder = Index, Parent = ToolHost
            })
            Corner(Row, 9); Stroke(Row, P.Primary, 1, 0.78)
            TL(Row, "🧰 " .. Tool.Name, 10, P.Text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(9, 3), Size = UDim2.new(1, -112, 0, 35)
            })
            local Equip = Make("TextButton", {
                Size = UDim2.fromOffset(46, 28), Position = UDim2.new(1, -102, 0.5, -14),
                BackgroundColor3 = P.Secondary, Text = "تجهيز", TextColor3 = P.Bg,
                TextSize = 9, Font = Enum.Font.GothamBlack, BorderSizePixel = 0, Parent = Row
            })
            Corner(Equip, 7)
            Equip.Activated:Connect(function()
                local Hum = GetHum()
                local CurrentBackpack = Player:FindFirstChildOfClass("Backpack")
                if Hum and CurrentBackpack and Tool.Parent then
                    local Ok = pcall(function() Hum:EquipTool(Tool) end)
                    Notify("أدوات الخريطة", Ok and ("تم تجهيز " .. Tool.Name) or "تعذر تجهيز الأداة", Ok and P.Ok or P.Glow)
                else
                    Notify("أدوات الخريطة", "الأداة أو الشخصية غير متاحة", P.Glow)
                end
            end)
            local Use = Make("TextButton", {
                Size = UDim2.fromOffset(46, 28), Position = UDim2.new(1, -51, 0.5, -14),
                BackgroundColor3 = P.Primary, Text = "استخدام", TextColor3 = P.Text,
                TextSize = 9, Font = Enum.Font.GothamBlack, BorderSizePixel = 0, Parent = Row
            })
            Corner(Use, 7)
            Use.Activated:Connect(function()
                local Hum = GetHum()
                if Hum and Tool.Parent then
                    pcall(function() Hum:EquipTool(Tool) end)
                    local Ok, Err = pcall(function() Tool:Activate() end)
                    Notify("أدوات الخريطة", Ok and ("تم إرسال تفعيل " .. Tool.Name) or "تعذر تفعيل الأداة", Ok and P.Ok or P.Glow)
                else
                    Notify("أدوات الخريطة", "الأداة غير متاحة حالياً", P.Glow)
                end
            end)
        end
    end
    ActionButton("تحديث الأدوات", P.Secondary, RefreshMapTools)
    RefreshMapTools()

    Section("أدوات اللعبة والأداء")
    ActionButton("تحسين معدل الإطارات (FPS)", P.Ok, FPSBoost)
    ActionButton("إعادة الاتصال بالخادم", P.Secondary, function()
        TeleportService:Teleport(game.PlaceId, Player)
    end)

    Section("التنقل ومراقبة اللاعبين")
    ActionButton("إيقاف مراقبة اللاعب", P.Glow, function() Spectate(nil) end)
    for _, Pl in ipairs(Players:GetPlayers()) do
        if Pl ~= Player then
            ActionButton("انتقال إلى: " .. Pl.DisplayName, P.Primary, function()
                local R, M = Pl.Character and Pl.Character:FindFirstChild("HumanoidRootPart"), GetRoot()
                if R and M then M.CFrame = R.CFrame * CFrame.new(0, 0, 3) end
            end)
            ActionButton("مشاهدة اللاعب: " .. Pl.DisplayName, P.Secondary, function()
                Spectate(Pl)
            end)
        end
    end
end

--==================== مركز اللاعبين والرادار | V7 ====================
Pages["مركز اللاعبين"] = function()
    ClearContent()
    GridOrder = 0

    Section("الرادار المباشر")
    local RadarCard = CardFrame(174)
    local Radar = Make("Frame", {
        Size = UDim2.fromOffset(142, 142), AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 8), BackgroundColor3 = P.Bg,
        BorderSizePixel = 0, ClipsDescendants = true, Parent = RadarCard
    })
    Corner(Radar, 71); Stroke(Radar, P.Secondary, 1.5, 0.2)
    Make("Frame", { Size = UDim2.new(1, -18, 0, 1), Position = UDim2.new(0, 9, 0.5, 0), BackgroundColor3 = P.Secondary, BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = Radar })
    Make("Frame", { Size = UDim2.new(0, 1, 1, -18), Position = UDim2.new(0.5, 0, 0, 9), BackgroundColor3 = P.Secondary, BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = Radar })
    local Center = Make("Frame", { Size = UDim2.fromOffset(9, 9), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = P.Ok, BorderSizePixel = 0, Parent = Radar })
    Corner(Center, 8)
    local RadarDots = {}
    local RadarRange = 250
    local function UpdateRadar()
        if not Radar.Parent then return end
        local MyRoot = GetRoot()
        if not MyRoot then return end
        local Seen = {}
        for _, Pl in ipairs(Players:GetPlayers()) do
            if Pl ~= Player then
                local Root = Pl.Character and Pl.Character:FindFirstChild("HumanoidRootPart")
                if Root then
                    Seen[Pl] = true
                    local Delta = Root.Position - MyRoot.Position
                    local X = math.clamp(Delta.X / RadarRange, -1, 1)
                    local Z = math.clamp(Delta.Z / RadarRange, -1, 1)
                    local Dot = RadarDots[Pl]
                    if not Dot or not Dot.Parent then
                        Dot = Make("Frame", { Size = UDim2.fromOffset(7, 7), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = P.Glow, BorderSizePixel = 0, ZIndex = 3, Parent = Radar })
                        Corner(Dot, 7); RadarDots[Pl] = Dot
                    end
                    Dot.Position = UDim2.new(0.5, X * 58, 0.5, Z * 58)
                    Dot.Visible = true
                end
            end
        end
        for Pl, Dot in pairs(RadarDots) do
            if not Seen[Pl] then Dot:Destroy(); RadarDots[Pl] = nil end
        end
    end
    TL(RadarCard, "أنت في المنتصف • النطاق " .. RadarRange .. " متر", 9, P.Muted, Enum.Font.GothamMedium, {
        Size = UDim2.new(1, -12, 0, 14), Position = UDim2.new(0, 6, 1, -17), TextXAlignment = Enum.TextXAlignment.Center
    })
    task.spawn(function()
        while Radar.Parent and GUI.Parent do UpdateRadar(); task.wait(0.15) end
    end)

    Section("قائمة اللاعبين")
    local SearchCard = CardFrame(38)
    local SearchBox = Make("TextBox", {
        Size = UDim2.new(1, -16, 1, -8), Position = UDim2.fromOffset(8, 4),
        BackgroundColor3 = P.Bg, Text = PlayerHubSearch, PlaceholderText = "ابحث عن لاعب بالاسم...",
        TextColor3 = P.Text, PlaceholderColor3 = P.Muted, TextSize = 11,
        Font = Enum.Font.GothamBold, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Center,
        BorderSizePixel = 0, Parent = SearchCard
    })
    Corner(SearchBox, 9)
    local FavoriteOnly = false
    local ListHost = Make("Frame", { Size = UDim2.new(1, -4, 0, 0), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = NextLO(), Parent = Content })
    Make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ListHost })

    local function RebuildPlayers()
        if not ListHost.Parent then return end
        for _, Child in ipairs(ListHost:GetChildren()) do if Child:IsA("GuiObject") then Child:Destroy() end end
        local Query = string.lower(PlayerHubSearch or "")
        local Count = 0
        for _, Pl in ipairs(Players:GetPlayers()) do
            if Pl ~= Player then
                local Match = Query == "" or string.find(string.lower(Pl.Name), Query, 1, true) or string.find(string.lower(Pl.DisplayName), Query, 1, true)
                if Match and (not FavoriteOnly or PlayerFavorites[Pl.UserId]) then
                    Count += 1
                    local Row = Make("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = P.Card, BorderSizePixel = 0, LayoutOrder = Count, Parent = ListHost })
                    Corner(Row, 9); Stroke(Row, P.Primary, 1, 0.8)
                    local Avatar = Make("ImageLabel", { Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(7, 7), BackgroundColor3 = P.Bg, Image = "rbxthumb://type=AvatarHeadShot&id=" .. Pl.UserId .. "&w=100&h=100", BorderSizePixel = 0, Parent = Row })
                    Corner(Avatar, 18)
                    TL(Row, Pl.DisplayName, 10, P.Text, Enum.Font.GothamBlack, { Position = UDim2.fromOffset(48, 5), Size = UDim2.new(1, -150, 0, 16) })
                    local Root, MyRoot = Pl.Character and Pl.Character:FindFirstChild("HumanoidRootPart"), GetRoot()
                    local Distance = Root and MyRoot and math.floor((Root.Position - MyRoot.Position).Magnitude) or 0
                    TL(Row, "@" .. Pl.Name .. " • " .. Distance .. "m", 8, P.Muted, Enum.Font.GothamMedium, { Position = UDim2.fromOffset(48, 23), Size = UDim2.new(1, -150, 0, 14) })
                    local Fav = Make("TextButton", { Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -96, 0.5, -14), BackgroundColor3 = P.Bg, Text = PlayerFavorites[Pl.UserId] and "★" or "☆", TextColor3 = P.Secondary, TextSize = 18, Font = Enum.Font.GothamBlack, BorderSizePixel = 0, Parent = Row })
                    Corner(Fav, 8)
                    Fav.Activated:Connect(function() PlayerFavorites[Pl.UserId] = not PlayerFavorites[Pl.UserId]; Fav.Text = PlayerFavorites[Pl.UserId] and "★" or "☆" end)
                    local Go = Make("TextButton", { Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -62, 0.5, -14), BackgroundColor3 = P.Primary, Text = "↗", TextColor3 = P.Text, TextSize = 16, Font = Enum.Font.GothamBlack, BorderSizePixel = 0, Parent = Row })
                    Corner(Go, 8)
                    Go.Activated:Connect(function()
                        local Target = Pl.Character and Pl.Character:FindFirstChild("HumanoidRootPart")
                        local Mine = GetRoot()
                        if Target and Mine then Mine.CFrame = Target.CFrame * CFrame.new(0, 0, 3); Notify("انتقال", "تم الانتقال قرب " .. Pl.DisplayName, P.Ok)
                        else Notify("انتقال", "اللاعب غير متاح حالياً", P.Glow) end
                    end)
                    local Watch = Make("TextButton", { Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -28, 0.5, -14), BackgroundColor3 = P.Secondary, Text = "◉", TextColor3 = P.Bg, TextSize = 14, Font = Enum.Font.GothamBlack, BorderSizePixel = 0, Parent = Row })
                    Corner(Watch, 8); Watch.Activated:Connect(function() Spectate(Pl); Notify("المراقبة", "تشاهد " .. Pl.DisplayName, P.Secondary) end)
                end
            end
        end
        if Count == 0 then
            local Empty = Make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = P.Card, BorderSizePixel = 0, Parent = ListHost })
            Corner(Empty, 8)
            TL(Empty, "لا يوجد لاعبون مطابقون للبحث", 10, P.Muted, Enum.Font.GothamMedium, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
        end
    end
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function() PlayerHubSearch = SearchBox.Text; RebuildPlayers() end)
    RebuildPlayers()
    local FavFilter
    FavFilter = ActionButton("عرض اللاعبين المفضلين فقط", P.Glow, function()
        FavoriteOnly = not FavoriteOnly
        FavFilter.Text = FavoriteOnly and "عرض جميع اللاعبين" or "عرض المفضلين فقط"
        RebuildPlayers()
    end)
    ActionButton("تحديث قائمة اللاعبين", P.Secondary, RebuildPlayers)
    Section("إدارة اللاعبين")
    ActionButton("انتقل إلى أقرب لاعب", P.Primary, function()
        local Mine = GetRoot()
        if not Mine then Notify("التنقل", "شخصيتك غير جاهزة", P.Glow); return end
        local Best, BestDistance
        for _, Pl in ipairs(Players:GetPlayers()) do
            local Root = Pl ~= Player and Pl.Character and Pl.Character:FindFirstChild("HumanoidRootPart")
            if Root then
                local D = (Root.Position - Mine.Position).Magnitude
                if not BestDistance or D < BestDistance then Best, BestDistance = Root, D end
            end
        end
        if Best then
            Mine.CFrame = Best.CFrame * CFrame.new(0, 0, 3)
            Notify("التنقل", "تم الانتقال إلى أقرب لاعب", P.Ok)
        else
            Notify("التنقل", "لا يوجد لاعب متاح حالياً", P.Glow)
        end
    end)
    Hint("ملاحظة: سحب اللاعبين أو إقصاؤهم يتطلب أوامر خادم رسمية وصلاحيات من مطوّر الخريطة، والسكربت المحلي لا يستطيع تغيير موقع لاعب آخر أو التأثير عليه.")
    Hint("النجمة تحفظ اللاعب بالمفضلة خلال الجلسة الحالية. الرادار محلي ويعرض الاتجاه والمسافة التقريبية.")
end

--==================== مركز الأداء والتشخيص ====================
Pages["مركز الأداء"] = function()
    ClearContent()
    GridOrder = 0

    Section("مراقبة مباشرة")
    local G = Grid(2, 58)
    local FPSValue = StatTile(G, "⚡", "معدل الإطارات")
    local PingValue = StatTile(G, "📶", "زمن الاستجابة")
    local MemoryValue = StatTile(G, "🧠", "استهلاك الذاكرة")
    local PlayerValue = StatTile(G, "👥", "عدد اللاعبين")
    local HealthValue = StatTile(G, "❤️", "صحة الشخصية")
    local SessionValue = StatTile(G, "⏱️", "مدة الجلسة")

    local MeterCard = CardFrame(58)
    TL(MeterCard, "مؤشر سلاسة الأداء", 10, P.Muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(11, 6), Size = UDim2.new(1, -22, 0, 15)
    })
    local MeterBack = Make("Frame", {
        Size = UDim2.new(1, -22, 0, 10), Position = UDim2.fromOffset(11, 31),
        BackgroundColor3 = P.Bg, BorderSizePixel = 0, Parent = MeterCard
    })
    Corner(MeterBack, 8)
    local MeterFill = Make("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = P.Ok,
        BorderSizePixel = 0, Parent = MeterBack
    })
    Corner(MeterFill, 8)
    Make("UIGradient", { Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, P.Glow),
            ColorSequenceKeypoint.new(0.5, P.Secondary),
            ColorSequenceKeypoint.new(1, P.Ok)
        }), Parent = MeterFill })

    local function ReadMemory()
        local Value = nil
        pcall(function() Value = game:GetService("Stats"):GetTotalMemoryUsageMb() end)
        return Value and math.floor(Value + 0.5) or nil
    end
    local function UpdatePerformance()
        if not MeterCard.Parent then return false end
        local FPS = math.max(0, math.floor(State.FPS or 0))
        local Ping = math.max(0, math.floor(State.Ping or 0))
        local Hum = GetHum()
        local Elapsed = math.max(0, math.floor(os.clock() - SessionStartedAt))
        FPSValue.Text = tostring(FPS) .. " FPS"
        PingValue.Text = tostring(Ping) .. " ms"
        local Mem = ReadMemory()
        MemoryValue.Text = Mem and (tostring(Mem) .. " MB") or "غير متاح"
        PlayerValue.Text = tostring(#Players:GetPlayers())
        HealthValue.Text = Hum and (tostring(math.floor(Hum.Health)) .. " HP") or "--"
        SessionValue.Text = string.format("%02d:%02d:%02d", math.floor(Elapsed / 3600), math.floor(Elapsed / 60) % 60, Elapsed % 60)
        local Ratio = math.clamp(FPS / 60, 0, 1)
        TweenService:Create(MeterFill, TweenInfo.new(0.22, Enum.EasingStyle.Quad), { Size = UDim2.new(Ratio, 0, 1, 0) }):Play()
        return true
    end
    UpdatePerformance()
    task.spawn(function()
        while UpdatePerformance() do task.wait(1) end
    end)

    Section("تنبيهات الأداء")
    Toggle("تنبيه عند انخفاض FPS", "ينبهك إذا نزل الأداء عن الحد الذي تحدده", function()
        return State.FPSAlert
    end, function(V)
        State.FPSAlert = V
        LastFPSAlertAt = 0
        Notify("تنبيه الأداء", V and ("سيتم تنبيهك تحت " .. tostring(State.FPSAlertLimit) .. " FPS") or "تم إيقاف التنبيه", V and P.Ok or P.Muted)
    end)
    Slider("حد التنبيه", 10, 55, State.FPSAlertLimit or 25, function(V)
        State.FPSAlertLimit = V
    end, " FPS")

    Section("التشخيص والإصلاح")
    ActionButton("نسخ تقرير الأداء", P.Secondary, function()
        local Hum = GetHum()
        local Mem = ReadMemory()
        local Report = string.format(
            "Zeo Performance Report\nPlayer: %s\nPlaceId: %s\nJobId: %s\nPlayers: %d\nFPS: %d\nPing: %d ms\nMemory: %s\nHealth: %s\nSession: %d seconds",
            Player.Name, tostring(game.PlaceId), game.JobId ~= "" and game.JobId or "Local Session",
            #Players:GetPlayers(), math.floor(State.FPS or 0), math.floor(State.Ping or 0),
            Mem and (tostring(Mem) .. " MB") or "Unavailable",
            Hum and tostring(math.floor(Hum.Health)) or "Unavailable", math.floor(os.clock() - SessionStartedAt)
        )
        if CopyText(Report) then Notify("التشخيص", "تم نسخ تقرير الأداء", P.Ok)
        else Notify("تقرير الأداء", Report, P.Secondary) end
    end)
    ActionButton("إصلاح الكاميرا", P.Primary, function()
        local Cam, Hum = workspace.CurrentCamera, GetHum()
        if Cam then
            Cam.CameraType = Enum.CameraType.Custom
            if Hum then Cam.CameraSubject = Hum end
            Cam.FieldOfView = OrigFOV
            State.FOVSet = false
            Notify("الكاميرا", "تمت استعادة إعداداتها الأساسية", P.Ok)
        else
            Notify("الكاميرا", "الكاميرا غير متاحة حالياً", P.Glow)
        end
    end)
    ActionButton("استعادة إعدادات الحركة", P.Glow, function()
        State.WalkSet, State.JumpSet, State.GravSet = false, false, false
        State.WalkSpeed, State.JumpPower = OrigWalk, OrigJump
        State.Gravity = math.floor(OrigGravity + 0.5)
        local Hum = GetHum()
        if Hum then Hum.WalkSpeed = OrigWalk; Hum.UseJumpPower = true; Hum.JumpPower = OrigJump end
        workspace.Gravity = OrigGravity
        Notify("الحركة", "تمت استعادة إعدادات الحركة", P.Ok)
    end)
    Hint("الأرقام محلية للتشخيص فقط. قد يختلف استهلاك الذاكرة حسب الجهاز والمنفّذ، ولا توجد هنا أي محاولة لتجاوز أنظمة اللعبة أو إخفاء السكربت عنها.")
end

--==================== المهام الذكية: كشف عام ====================
local TaskAutoEnabled = false
local TaskAutoBusy = false
local TaskLastTrigger = 0
local TaskAutoTriggered = setmetatable({}, { __mode = "k" })
local TaskScanCache = { Prompts = {}, Texts = {}, ScannedAt = 0 }

local function GetTaskDistance(Obj)
    local Root = GetRoot()
    if not Root or not Obj or not Obj.Parent then return math.huge end
    local Part = Obj.Parent:IsA("BasePart") and Obj.Parent or Obj.Parent:FindFirstAncestorWhichIsA("BasePart")
    if not Part then return math.huge end
    return (Root.Position - Part.Position).Magnitude
end

local function ScanMapTasks()
    local Found, Seen = {}, {}
    local Texts, TextSeen = {}, {}
    local Ok = pcall(function()
        for _, Obj in ipairs(workspace:GetDescendants()) do
            if Obj:IsA("ProximityPrompt") and Obj.Enabled and not Seen[Obj] then
                Seen[Obj] = true
                local Label = Obj.ObjectText ~= "" and Obj.ObjectText or Obj.ActionText
                if Label == "" then Label = Obj.Parent and Obj.Parent.Name or "تفاعل" end
                Found[#Found + 1] = { Object = Obj, Name = tostring(Label), Action = tostring(Obj.ActionText), Distance = GetTaskDistance(Obj) }
            end
        end
        local Gui = Player:FindFirstChildOfClass("PlayerGui")
        if Gui then
            for _, Obj in ipairs(Gui:GetDescendants()) do
                if Obj:IsA("TextLabel") or Obj:IsA("TextButton") then
                    local Value = tostring(Obj.Text or "")
                    local Lower = string.lower(Value)
                    local HasTaskWord = string.find(Lower, "quest", 1, true) or string.find(Lower, "mission", 1, true)
                        or string.find(Lower, "objective", 1, true) or string.find(Lower, "task", 1, true)
                        or string.find(Value, "مهمة", 1, true) or string.find(Value, "مهمات", 1, true)
                        or string.find(Value, "هدف", 1, true) or string.find(Value, "المطلوب", 1, true)
                    if HasTaskWord and #Value > 2 and #Value < 180 and not TextSeen[Value] then
                        TextSeen[Value] = true
                        Texts[#Texts + 1] = Value
                    end
                end
            end
        end
    end)
    table.sort(Found, function(A, B) return A.Distance < B.Distance end)
    TaskScanCache = { Prompts = Found, Texts = Texts, ScannedAt = os.clock(), Ok = Ok }
    return TaskScanCache
end

local function TriggerTaskPrompt(Entry)
    local Prompt = Entry and Entry.Object
    if not Prompt or not Prompt.Parent or not Prompt.Enabled then return false, "المهمة غير متاحة" end
    local Distance = GetTaskDistance(Prompt)
    if Distance > (Prompt.MaxActivationDistance + 2) then
        return false, "اقترب من المهمة أولاً (" .. tostring(math.floor(Distance)) .. " studs)"
    end
    local Success = pcall(function()
        Prompt:InputHoldBegin()
        task.wait(math.max(0.05, Prompt.HoldDuration))
        Prompt:InputHoldEnd()
    end)
    return Success, Success and "تم إرسال التفاعل" or "تعذر التفاعل مع هذه المهمة"
end

Pages["المهام الذكية"] = function()
    ClearContent()
    local Scan = ScanMapTasks()
    Section("مستكشف مهام الخريطة")
    Hint("يكشف التفاعلات العامة ProximityPrompt ويقرأ بعض نصوص الأهداف الظاهرة. كل خريطة قد يستخدم نظام مهام خاص، لذلك لا يمكن ضمان اكتشاف كل المهام أو إكمالها تلقائياً.")
    local Status = "تم العثور على " .. tostring(#Scan.Prompts) .. " نقطة تفاعل و" .. tostring(#Scan.Texts) .. " نص هدف"
    Hint(Status)
    ActionButton("إعادة فحص الخريطة", P.Secondary, function()
        Pages["المهام الذكية"]()
    end)
    ActionButton("تفعيل أقرب مهمة", P.Glow, function()
        local Fresh = ScanMapTasks()
        local Entry = Fresh.Prompts[1]
        if not Entry then Notify("المهام", "لم يتم العثور على نقاط تفاعل في هذه الخريطة", P.Glow); return end
        local Ok, Message = TriggerTaskPrompt(Entry)
        Notify(Entry.Name, Message, Ok and P.Ok or P.Glow)
    end)
    Toggle("تفاعل تلقائي قريب", "يتفاعل مع أقرب ProximityPrompt ضمن مسافة تفعيله فقط", function()
        return TaskAutoEnabled
    end, function(Value)
        TaskAutoEnabled = Value
        if Value then
            task.spawn(function()
                while TaskAutoEnabled do
                    if not TaskAutoBusy and os.clock() - TaskLastTrigger >= 2 then
                        local Fresh = (os.clock() - (TaskScanCache.ScannedAt or 0) < 4) and TaskScanCache or ScanMapTasks()
                        local Entry
                        for _, Candidate in ipairs(Fresh.Prompts) do
                            if Candidate.Object and Candidate.Object.Parent and not TaskAutoTriggered[Candidate.Object]
                                and GetTaskDistance(Candidate.Object) <= Candidate.Object.MaxActivationDistance then
                                Entry = Candidate
                                break
                            end
                        end
                        if Entry then
                            TaskAutoBusy = true
                            TaskLastTrigger = os.clock()
                            local Ok, Message = TriggerTaskPrompt(Entry)
                            if Ok then
                                TaskAutoTriggered[Entry.Object] = true
                                Notify("تم التفاعل", Entry.Name, P.Ok)
                            else
                                Notify("التفاعل التلقائي", Message, P.Glow)
                                TaskAutoTriggered[Entry.Object] = true
                            end
                            task.wait(0.15)
                            TaskAutoBusy = false
                        end
                    end
                    task.wait(0.75)
                end
            end)
            Notify("المهام الذكية", "التفاعل التلقائي القريب مفعّل", P.Ok)
        else
            Notify("المهام الذكية", "تم إيقاف التفاعل التلقائي", P.Muted)
        end
    end)

    Section("نقاط التفاعل المكتشفة")
    if #Scan.Prompts == 0 then
        Hint("لا توجد نقاط ProximityPrompt حالياً. أعد الفحص بعد ظهور المهمة أو عند الاقتراب منها.")
    else
        for Index = 1, math.min(#Scan.Prompts, 8) do
            local Entry = Scan.Prompts[Index]
            local DistanceText = Entry.Distance < math.huge and (" • " .. tostring(math.floor(Entry.Distance)) .. " studs") or ""
            ActionButton("" .. Entry.Name .. DistanceText, P.Primary, function()
                local Ok, Message = TriggerTaskPrompt(Entry)
                Notify(Entry.Name, Message, Ok and P.Ok or P.Glow)
            end)
        end
    end
    Section("نصوص الأهداف الظاهرة")
    if #Scan.Texts == 0 then
        Hint("ما تم العثور على نصوص أهداف واضحة في واجهة اللاعب. بعض الألعاب تعرض المهام بطريقة مخصصة لا يمكن قراءتها بشكل عام.")
    else
        for Index = 1, math.min(#Scan.Texts, 6) do
            Hint("• " .. Scan.Texts[Index])
        end
    end
    Hint("مهم: هذا مستكشف عام وليس نظام مهام موحداً لكل Roblox. إكمال المهام التي تعتمد على سكربتات أو شروط خاصة بالخريطة يحتاج دعماً مخصصاً لكل لعبة.")
end

--==================== الاختصارات ====================
Pages["الاختصارات"] = function()
    ClearContent()
    Section("لوحة المفاتيح")
    local function KeyRow(Keys, Title, Desc)
        local F = CardFrame(Desc and 50 or 40)
        TL(F, Title, 12, P.Text, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, Desc and 7 or 0), Size = UDim2.new(1, -150, 0, Desc and 18 or 40),
            TextTruncate = Enum.TextTruncate.AtEnd
        })
        if Desc then
            TL(F, Desc, 10, P.Muted, Enum.Font.GothamMedium, {
                Position = UDim2.fromOffset(14, 27), Size = UDim2.new(1, -150, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd
            })
        end
        local Caps = Make("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(0, 26),
            AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = F
        })
        Make("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Caps
        })
        for Idx, K in ipairs(Keys) do
            local Sep = (K == "+" or K == "/")
            local Cap = Make("TextLabel", {
                Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = P.Bg, BackgroundTransparency = Sep and 1 or 0, Text = K,
                TextColor3 = Sep and P.Muted or P.Secondary, TextSize = 10, Font = Enum.Font.GothamBlack,
                BorderSizePixel = 0, LayoutOrder = Idx, Parent = Caps
            })
            if not Sep then
                Corner(Cap, 7)
                Stroke(Cap, P.Secondary, 1, 0.6)
                Make("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), Parent = Cap })
            end
        end
    end
    KeyRow({"F6"}, "إظهار / إخفاء اللوحة", "الاختصار الرئيسي لفتح لوحة التحكم")
    KeyRow({"F7"}, "تشغيل الطيران", "تبديل وضع الطيران فوراً")
    KeyRow({"F8"}, "عبور الجدران", "تفعيل أو إيقاف المرور عبر الأجسام")
    KeyRow({"Insert"}, "شريط الأزرار السريع", "إظهار أو إخفاء الشريط السفلي")
    Section("أثناء الطيران")
    KeyRow({"Space"}, "صعود", "ارتفاع تدريجي ما دام المفتاح مضغوطاً")
    KeyRow({"Shift", "/", "Ctrl"}, "نزول", "هبوط تدريجي ما دام المفتاح مضغوطاً")
    KeyRow({"Ctrl", "+", "Click"}, "انتقال بالنقر", "يعمل عند تفعيل ميزة الانتقال بالنقر")
    Hint("لا تعمل الاختصارات أثناء الكتابة داخل أي حقل نصي. على الجوال استخدم الزر العائم وشريط الأزرار السريع.")
end

--==================== التبويبات ====================
local TabDefs = {
    { "الرئيسية", "🏠", "الرئيسية" }, { "طيران", "✈️", "الطيران" }, { "حركة", "🏃", "الحركة" }, { "أماكن", "📍", "المواقع" },
    { "حماية", "🛡️", "الحماية" }, { "العالم", "🌍", "العالم" }, { "أدوات سريعة", "🧰", "أدوات سريعة" },
    { "أدوات اللاعب", "⚡", "أدوات اللاعب" }, { "مركز اللاعبين", "📡", "مركز اللاعبين" }, { "مركز الأداء", "📈", "مركز الأداء" },
    { "المهام الذكية", "🎯", "المهام الذكية" }, { "الاختصارات", "⌨️", "الاختصارات" }, { "إعدادات", "⚙️", "الإعدادات" }
}
local TabBtns = {}

RefreshTabs = function()
    for Name, T in pairs(TabBtns) do
        local Active = (Name == ActiveTabName)
        local Info = TweenInfo.new(0.18, Enum.EasingStyle.Quad)
        T.Btn.BackgroundColor3 = P.Primary
        TweenService:Create(T.Btn, Info, { BackgroundTransparency = Active and 0.78 or 1 }):Play()
        TweenService:Create(T.Bar, Info, { Size = UDim2.fromOffset(3, Active and 18 or 0), BackgroundColor3 = P.Secondary }):Play()
        TweenService:Create(T.Txt, Info, { TextColor3 = Active and P.Text or P.Muted }):Play()
    end
end

local function ShowPage(Name)
    ActiveTabName = Name
    RefreshTabs()
    local Ok, Err = pcall(Pages[Name])
    if not Ok then
        warn("[Zeo] Page error (" .. tostring(Name) .. "): " .. tostring(Err))
        Notify("تعذّر تحميل الصفحة", "حدث خطأ أثناء بناء الصفحة، حاول مرة أخرى", P.Glow)
    end
    PageGroup.GroupTransparency = 1
    PageGroup.Position = PageBase + UDim2.fromOffset(0, 10)
    TweenService:Create(PageGroup, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        GroupTransparency = 0, Position = PageBase
    }):Play()
end

for Idx, Def in ipairs(TabDefs) do
    local Name, Icon, Label = Def[1], Def[2], Def[3] or Def[1]
    local B = Make("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = P.Primary, BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = Idx, Parent = TabHolder
    })
    Corner(B, 10)
    local Bar = Make("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(3, 0),
        BackgroundColor3 = P.Secondary, BorderSizePixel = 0, Parent = B
    })
    Corner(Bar, 3)
    TL(B, Icon, 14, P.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(22, 34), TextXAlignment = Enum.TextXAlignment.Center
    })
    local Txt = TL(B, Label, 11, P.Muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -38, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd
    })
    AddPress(B, B)
    TabBtns[Name] = { Btn = B, Bar = Bar, Txt = Txt }
    B.Activated:Connect(function() ShowPage(Name) end)
end
RefreshTabs()

--==================== فتح / إغلاق / تصغير ====================
local MainToken = 0
local function ToggleMain(Show)
    if not Authorized then return end
    if Show == nil then Show = not Main.Visible end
    MainToken += 1
    local Tok = MainToken
    local Target = State.UIScale / 100
    if Show then
        MainScale.Scale = Target * 0.85
        Main.Visible = true
        TweenService:Create(MainScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = Target }):Play()
    else
        TweenService:Create(MainScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = Target * 0.85 }):Play()
        task.delay(0.16, function()
            if Tok == MainToken then Main.Visible = false end
        end)
    end
end

MakeDraggable(Float, Float, function() ToggleMain() end)
MakeDraggable(Main, TopBar)
MakeDraggable(HUD, HUD)

MinBtn.Activated:Connect(function()
    State.Minimized = not State.Minimized
    SideBar.Visible = not State.Minimized
    PageGroup.Visible = not State.Minimized
    FX.Visible = State.Particles and not State.Minimized
    TweenService:Create(Main, TweenInfo.new(0.24, Enum.EasingStyle.Quint), {
        Size = State.Minimized and UDim2.fromOffset(W, TOP_H) or UDim2.fromOffset(W, H)
    }):Play()
end)
CloseBtn.Activated:Connect(function() ToggleMain(false) end)

-- اختصارات لوحة المفاتيح (للأجهزة التي تدعم الكيبورد)
Keep(UIS.InputBegan:Connect(function(Input, Processed)
    if Processed or not Authorized or UIS:GetFocusedTextBox() then return end
    local K = Input.KeyCode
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
    end
end))

--==================== إعادة الظهور ====================
Keep(Player.CharacterAdded:Connect(function(Char)
    StopFly(true)
    local Hum = Char:WaitForChild("Humanoid", 5)
    Char:WaitForChild("HumanoidRootPart", 5)
    if Hum then
        if not State.WalkSet then OrigWalk = Hum.WalkSpeed end
        if not State.JumpSet then OrigJump = Hum.JumpPower end
        if State.WalkSet then Hum.WalkSpeed = State.WalkSpeed end
        if State.JumpSet then Hum.UseJumpPower = true; Hum.JumpPower = State.JumpPower end
    end
    if State.NoClip then task.wait(0.3); SetNoClip(true, true) end
    if State.GodMode then task.wait(0.25); ApplyGuard(true, true) end
    if State.Aura then RefreshAura() end
    if State.AutoReFly then task.wait(0.6); StartFly(true) end
end))

--==================== مراقبة الصحة ====================
task.spawn(function()
    local Alerted = false
    while GUI and GUI.Parent do
        if State.LowHealthAlert then
            local Hum = GetHum()
            if Hum and Hum.Health > 0 then
                if Hum.Health <= State.LowHealthLimit and not Alerted then
                    Alerted = true
                    Notify("تنبيه الصحة", "صحتك منخفضة: " .. math.floor(Hum.Health) .. " HP", P.Glow, 3)
                elseif Hum.Health > State.LowHealthLimit + 10 then
                    Alerted = false
                end
            else
                Alerted = false
            end
        else
            Alerted = false
        end
        task.wait(0.35)
    end
end)

--==================== الدخول ====================
local function LaunchMainUI()
    Authorized = true
    Float.Visible = true
    HUD.Visible = State.ShowHUD
    ToggleMain(true)
    ShowPage(ActiveTabName)
    Notify("مرحباً " .. Player.DisplayName, "اكتمل التحميل — لوحة التحكم جاهزة للاستخدام", P.Ok, 3.2)
end

local LastVerifyMessage = "تعذّر الوصول إلى خادم التحقق"

local function IsValidKey(InputKey)
    local Clean = tostring(InputKey or ""):gsub("%s+", ""):upper()
    if Clean == "" then
        LastVerifyMessage = "أدخل المفتاح أولاً"
        return false
    end

    -- يدعم أشهر واجهات HTTP الموجودة في منفذات Roblox.
    local HttpRequest = request or http_request
    if not HttpRequest and syn then HttpRequest = syn.request end
    if not HttpRequest and http and http.request then HttpRequest = http.request end
    if not HttpRequest then
        LastVerifyMessage = "المنفّذ لا يدعم طلبات HTTP"
        return false
    end

    local EncodedOK, Body = pcall(function()
        return HttpService:JSONEncode({
            key = Clean,
            user_id = tostring(Player.UserId),
            username = tostring(Player.Name),
            name = tostring(Player.DisplayName)
        })
    end)
    if not EncodedOK then
        LastVerifyMessage = "تعذر تجهيز طلب التحقق"
        return false
    end

    local RequestOK, Response = pcall(function()
        return HttpRequest({
            Url = Config.VerifyURL,
            Method = "POST",
            Timeout = 10,
            Headers = {
                ["Content-Type"] = "application/json",
                ["Accept"] = "application/json"
            },
            Body = Body
        })
    end)

    if not RequestOK or type(Response) ~= "table" then
        LastVerifyMessage = "تعذّر الاتصال بالخادم. تحقق من الشبكة وحاول مجدداً"
        return false
    end

    local StatusCode = tonumber(Response.StatusCode or Response.Status or Response.status_code)
    if StatusCode and StatusCode ~= 200 then
        LastVerifyMessage = "الخادم رفض طلب التحقق (" .. tostring(StatusCode) .. ")"
        return false
    end

    local ResponseBody = Response.Body or Response.body
    if type(ResponseBody) ~= "string" or ResponseBody == "" then
        LastVerifyMessage = "استجابة الخادم غير صالحة"
        return false
    end

    local DecodeOK, Result = pcall(function()
        return HttpService:JSONDecode(ResponseBody)
    end)
    if not DecodeOK or type(Result) ~= "table" then
        LastVerifyMessage = "تعذر قراءة استجابة الخادم"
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
    local Base = Obj.Position
    task.spawn(function()
        for _, Dx in ipairs({ 10, -10, 6, -6, 0 }) do
            TweenService:Create(Obj, TweenInfo.new(0.05), {
                Position = UDim2.new(Base.X.Scale, Base.X.Offset + Dx, Base.Y.Scale, Base.Y.Offset)
            }):Play()
            task.wait(0.05)
        end
    end)
end

-- تخزين المفتاح محلياً (اختياري) لتسجيل الدخول التلقائي
local KeyStore = {
    Save = function(Key)
        if typeof(writefile) == "function" then pcall(writefile, Config.KeyFile, Key) end
    end,
    Load = function()
        if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return nil end
        local Ok, Raw = pcall(function()
            if isfile(Config.KeyFile) then return readfile(Config.KeyFile) end
        end)
        if Ok and type(Raw) == "string" then
            local Clean = Raw:gsub("%s+", "")
            if #Clean >= 6 then return Clean end
        end
        return nil
    end,
    Forget = function()
        if typeof(delfile) == "function" then pcall(delfile, Config.KeyFile) end
    end
}

local function ShowKeyBox(Prefill, Notice)
    local View = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(390, 700)
    local KeyW = math.clamp(math.floor(View.X * 0.92), 296, 392)
    local KeyH = 352
    local Fit = math.clamp(math.min((View.X - 16) / KeyW, (View.Y - 16) / KeyH), 0.5, 1)

    local Frame = Make("CanvasGroup", {
        Name = "ZeoAccessPanel",
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(KeyW, KeyH),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = P.Sidebar,
        BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 190, Parent = GUI
    })
    Corner(Frame, 22)
    local FrameStroke = Stroke(Frame, Color3.new(1, 1, 1), 1.6, 0.1)
    local FrameGrad = Instance.new("UIGradient")
    FrameGrad.Color = GradSeq()
    FrameGrad.Parent = FrameStroke
    SpinGrad(FrameGrad, 5)
    local KScale = Make("UIScale", { Scale = Fit * 0.94, Parent = Frame })
    TweenService:Create(KScale, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = Fit }):Play()
    TweenService:Create(Frame, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { GroupTransparency = 0 }):Play()

    -- الترويسة
    local Header = Make("Frame", { Size = UDim2.new(1, 0, 0, 86), BackgroundColor3 = P.Panel, BorderSizePixel = 0, ZIndex = 191, Parent = Frame })
    Make("UIGradient", { Color = ColorSequence.new(P.Panel:Lerp(P.Primary, 0.24), P.Panel), Rotation = 0, Parent = Header })
    local HeaderLine = Make("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = P.Primary,
        BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 192, Parent = Header
    })
    local Logo = CreateLogo(Header, 54, 24)
    Logo.Position = UDim2.fromOffset(18, 16)
    TL(Header, "ZEO", 22, P.Text, Enum.Font.GothamBlack, { Position = UDim2.fromOffset(84, 18), Size = UDim2.new(1, -110, 0, 28), ZIndex = 193 })
    TL(Header, "ACCESS  ·  LICENSE VERIFICATION", 9, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(86, 47), Size = UDim2.new(1, -110, 0, 16), ZIndex = 193
    })
    local StatusDot = Make("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.new(1, -24, 0, 16),
        BackgroundColor3 = P.Ok, BorderSizePixel = 0, ZIndex = 194, Parent = Header
    })
    Corner(StatusDot, 4)
    TweenService:Create(StatusDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.6 }):Play()

    -- العناوين
    TL(Frame, "تفعيل الترخيص", 16, P.Text, Enum.Font.GothamBlack, {
        Position = UDim2.fromOffset(16, 98), Size = UDim2.new(1, -32, 0, 24),
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 193
    })
    TL(Frame, "أدخل مفتاح الوصول الخاص بك لفتح لوحة التحكم.", 10, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(16, 122), Size = UDim2.new(1, -32, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 193
    })

    -- حقل المفتاح
    local FieldLabel = TL(Frame, "مفتاح الوصول", 9, P.Secondary, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(20, 148), Size = UDim2.new(1, -40, 0, 14), ZIndex = 193
    })
    local Box = Make("TextBox", {
        Size = UDim2.new(1, -40, 0, 44), Position = UDim2.fromOffset(20, 166),
        BackgroundColor3 = P.Card, Text = Prefill or "", PlaceholderText = "ZEO-XXXX-XXXX-XXXX",
        TextColor3 = P.Text, PlaceholderColor3 = P.Muted, TextSize = 14, Font = Enum.Font.GothamBold,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Center, TextEditable = true,
        Active = true, ZIndex = 193, Parent = Frame
    })
    Corner(Box, 12)
    local BoxStroke = Stroke(Box, P.Primary, 1.25, 0.25)
    Box.Focused:Connect(function()
        TweenService:Create(BoxStroke, TweenInfo.new(0.14), { Color = P.Secondary, Thickness = 1.9, Transparency = 0 }):Play()
        FieldLabel.TextColor3 = P.Text
    end)
    Box.FocusLost:Connect(function()
        TweenService:Create(BoxStroke, TweenInfo.new(0.14), { Color = P.Primary, Thickness = 1.25, Transparency = 0.25 }):Play()
        FieldLabel.TextColor3 = P.Secondary
    end)
    -- تنظيف المفتاح تلقائياً: إزالة المسافات وتحويله لأحرف كبيرة
    local Cleaning = false
    Box:GetPropertyChangedSignal("Text"):Connect(function()
        if Cleaning then return end
        local Raw = Box.Text
        local Clean = string.upper((Raw:gsub("%s+", "")))
        if Clean ~= Raw then
            Cleaning = true
            Box.Text = Clean
            Cleaning = false
        end
    end)

    -- أزرار اللصق والتحقق
    local PasteBtn = Make("TextButton", {
        Size = UDim2.new(0.3, -4, 0, 42), Position = UDim2.fromOffset(20, 220), BackgroundColor3 = P.Card,
        Text = "لصق", TextColor3 = P.Secondary, TextSize = 12, Font = Enum.Font.GothamBlack,
        AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 193, Parent = Frame
    })
    PasteBtn.Size = UDim2.new(0, math.floor((KeyW - 40) * 0.3) - 4, 0, 42)
    Corner(PasteBtn, 12)
    Stroke(PasteBtn, P.Secondary, 1.1, 0.5)
    AddPress(PasteBtn, PasteBtn)

    local CheckBtn = Make("TextButton", {
        Size = UDim2.new(0, math.floor((KeyW - 40) * 0.7) - 4, 0, 42),
        Position = UDim2.fromOffset(20 + math.floor((KeyW - 40) * 0.3) + 4, 220),
        BackgroundColor3 = P.Primary, Text = "تأكيد المفتاح  →", TextColor3 = P.Text,
        TextSize = 12, Font = Enum.Font.GothamBlack, AutoButtonColor = false,
        BorderSizePixel = 0, Active = true, ZIndex = 193, Parent = Frame
    })
    Corner(CheckBtn, 12)
    Make("UIGradient", { Color = ColorSequence.new(P.Primary, P.Glow), Rotation = 0, Parent = CheckBtn })
    Stroke(CheckBtn, P.Secondary, 1.1, 0.35)
    AddPress(CheckBtn, CheckBtn)

    -- شريط الحالة
    local Msg = TL(Frame, "●  النظام جاهز لاستقبال المفتاح", 10, P.Muted, Enum.Font.GothamMedium, {
        Size = UDim2.new(1, -40, 0, 18), Position = UDim2.fromOffset(20, 270),
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 193
    })
    local function SetStatus(Text, Col)
        Msg.Text = "●  " .. Text
        Msg.TextColor3 = Col
        StatusDot.BackgroundColor3 = Col
    end
    if Notice then SetStatus(tostring(Notice), P.Glow) end

    -- خيار التذكّر
    local Remember = true
    local RemBtn = Make("TextButton", {
        Size = UDim2.new(1, -40, 0, 22), Position = UDim2.fromOffset(20, 294),
        BackgroundTransparency = 1, Text = "", ZIndex = 193, Parent = Frame
    })
    local Check = Make("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(0, 3), BackgroundColor3 = P.Primary, BorderSizePixel = 0, ZIndex = 194, Parent = RemBtn })
    Corner(Check, 5)
    local CheckMark = TL(Check, "✓", 12, P.Text, Enum.Font.GothamBlack, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 195 })
    TL(RemBtn, "تذكّر المفتاح على هذا الجهاز", 10, P.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0), ZIndex = 194
    })
    RemBtn.Activated:Connect(function()
        Remember = not Remember
        Check.BackgroundColor3 = Remember and P.Primary or P.Card
        CheckMark.Visible = Remember
    end)
    if typeof(writefile) ~= "function" then RemBtn.Visible = false end

    local HelpBtn = Make("TextButton", {
        Size = UDim2.new(1, -40, 0, 22), Position = UDim2.fromOffset(20, KeyH - 30),
        BackgroundTransparency = 1, Text = "لا تملك مفتاحاً؟ تواصل مع المطوّر عبر تلجرام",
        TextColor3 = P.Secondary, TextSize = 10, Font = Enum.Font.GothamBold,
        AutoButtonColor = false, ZIndex = 193, Parent = Frame
    })
    HelpBtn.Activated:Connect(OpenTelegram)

    PasteBtn.Activated:Connect(function()
        local Getter = getclipboard or get_clipboard
        if typeof(Getter) ~= "function" then
            SetStatus("اللصق التلقائي غير مدعوم، الصق المفتاح يدوياً", P.Muted)
            return
        end
        local Ok, Value = pcall(Getter)
        if Ok and type(Value) == "string" and Value ~= "" then
            Box.Text = Value
            SetStatus("تم لصق المفتاح من الحافظة", P.Secondary)
        else
            SetStatus("الحافظة فارغة", P.Muted)
        end
    end)

    local Checking, Attempts, LockedUntil = false, 0, 0
    local function TryKey()
        if Checking then return end
        if os.clock() < LockedUntil then
            SetStatus("المحاولات موقوفة مؤقتاً، انتظر " .. math.ceil(LockedUntil - os.clock()) .. " ث", P.Glow)
            Shake(Frame)
            return
        end
        local RawKey = tostring(Box.Text or "")
        if RawKey:gsub("%s+", "") == "" then
            SetStatus("يرجى إدخال المفتاح أولاً", P.Glow)
            Shake(Frame)
            return
        end

        Checking = true
        CheckBtn.Active = false
        CheckBtn.Text = "جارٍ التحقق من المفتاح..."
        SetStatus("يتم الاتصال بخادم التحقق بشكل آمن", P.Secondary)

        task.spawn(function()
            local Valid = IsValidKey(RawKey)
            if not Frame.Parent then return end
            if Valid then
                if Remember then KeyStore.Save((RawKey:gsub("%s+", ""))) else KeyStore.Forget() end
                CheckBtn.Text = "تم قبول المفتاح  ✓"
                CheckBtn.TextColor3 = P.Bg
                TweenService:Create(CheckBtn, TweenInfo.new(0.2), { BackgroundColor3 = P.Ok }):Play()
                SetStatus("تم التحقق بنجاح. جارٍ فتح لوحة التحكم...", P.Ok)
                task.wait(0.25)
                if Frame.Parent then
                    TweenService:Create(Frame, TweenInfo.new(0.18), { GroupTransparency = 1 }):Play()
                    task.wait(0.2)
                    if Frame.Parent then Frame:Destroy() end
                end
                LaunchMainUI()
            else
                Checking = false
                CheckBtn.Active = true
                CheckBtn.TextColor3 = P.Text
                CheckBtn.Text = "إعادة المحاولة  ↻"
                Attempts += 1
                if Attempts >= Config.MaxKeyAttempts then
                    Attempts = 0
                    LockedUntil = os.clock() + Config.KeyLockSeconds
                    SetStatus("محاولات خاطئة كثيرة، أعد المحاولة بعد " .. Config.KeyLockSeconds .. " ث", P.Glow)
                else
                    SetStatus(tostring(LastVerifyMessage), P.Glow)
                end
                Shake(Frame)
            end
        end)
    end
    CheckBtn.Activated:Connect(TryKey)
    Box.FocusLost:Connect(function(Enter) if Enter then TryKey() end end)
end

--==================== شاشة البداية ====================
do
    local Splash = Make("CanvasGroup", {
        Name = "ZeoStartup", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = P.Bg, BorderSizePixel = 0, GroupTransparency = 0,
        ZIndex = 200, Parent = GUI
    })
    Make("UIGradient", { Color = ColorSequence.new(P.Bg:Lerp(P.Primary, 0.14), P.Bg), Rotation = 90, Parent = Splash })

    local SCard = Make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(340, 244), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = P.Sidebar, BorderSizePixel = 0, Parent = Splash
    })
    Corner(SCard, 22)
    local SBorder = Stroke(SCard, Color3.new(1, 1, 1), 1.6, 0.1)
    local SBorderGrad = Instance.new("UIGradient")
    SBorderGrad.Color = GradSeq()
    SBorderGrad.Parent = SBorder
    SpinGrad(SBorderGrad, 4.2)
    local SFit = math.clamp(math.min(((workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 800) - 16) / 340, 1), 0.6, 1)
    local SScale = Make("UIScale", { Scale = SFit * 0.88, Parent = SCard })
    TweenService:Create(SScale, TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = SFit }):Play()

    local SAccent = Make("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = P.Secondary, BorderSizePixel = 0, Parent = SCard })
    Make("UIGradient", { Color = GradSeq(), Parent = SAccent })

    local SLogo = CreateLogo(SCard, 64, 30)
    SLogo.Position = UDim2.new(0.5, -32, 0, 22)
    local STitle = TL(SCard, "ZEO", 26, Color3.new(1, 1, 1), Enum.Font.GothamBlack, {
        Size = UDim2.new(1, -24, 0, 32), Position = UDim2.fromOffset(12, 94), TextXAlignment = Enum.TextXAlignment.Center
    })
    local STitleGrad = Instance.new("UIGradient")
    STitleGrad.Color = GradSeq()
    STitleGrad.Parent = STitle
    SpinGrad(STitleGrad, 4)
    TL(SCard, string.upper(Config.Product) .. "  ·  v" .. Config.Version, 9, P.Secondary, Enum.Font.GothamBold, {
        Size = UDim2.new(1, -24, 0, 15), Position = UDim2.fromOffset(12, 127), TextXAlignment = Enum.TextXAlignment.Center
    })
    local SStatus = TL(SCard, "تهيئة النواة والخدمات...", 10, P.Muted, Enum.Font.GothamMedium, {
        Size = UDim2.new(1, -96, 0, 18), Position = UDim2.fromOffset(24, 166)
    })
    local SPercent = TL(SCard, "0%", 10, P.Text, Enum.Font.GothamBlack, {
        Size = UDim2.fromOffset(50, 18), Position = UDim2.new(1, -74, 0, 166), TextXAlignment = Enum.TextXAlignment.Right
    })
    local BarBG = Make("Frame", { Size = UDim2.new(1, -48, 0, 6), Position = UDim2.fromOffset(24, 192), BackgroundColor3 = P.Card, BorderSizePixel = 0, Parent = SCard })
    Corner(BarBG, 6)
    local BarFill = Make("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = P.Secondary, BorderSizePixel = 0, Parent = BarBG })
    Corner(BarFill, 6)
    Make("UIGradient", { Color = GradSeq(), Parent = BarFill })
    TL(SCard, "Engineered by Zeo", 8, P.Muted, Enum.Font.GothamMedium, {
        Size = UDim2.new(1, -24, 0, 14), Position = UDim2.new(0, 12, 1, -28), TextXAlignment = Enum.TextXAlignment.Center
    })

    task.spawn(function()
        local Steps = {
            { Text = "تهيئة النواة والخدمات...", Progress = 0.25, Delay = 0.2 },
            { Text = "تحميل الثيمات والمكوّنات...", Progress = 0.55, Delay = 0.2 },
            { Text = "تجهيز أدوات التحكم...", Progress = 0.85, Delay = 0.2 },
            { Text = "اكتمل التحميل", Progress = 1, Delay = 0.16 }
        }
        for _, Step in ipairs(Steps) do
            if not Splash.Parent then return end
            SStatus.Text = Step.Text
            SPercent.Text = math.floor(Step.Progress * 100) .. "%"
            TweenService:Create(BarFill, TweenInfo.new(Step.Delay, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromScale(Step.Progress, 1)
            }):Play()
            task.wait(Step.Delay)
        end

        -- محاولة الدخول التلقائي بالمفتاح المحفوظ
        local Saved, SavedOk
        if Config.KeySystemEnabled then
            Saved = KeyStore.Load()
            if Saved then
                SStatus.Text = "جارٍ التحقق من الترخيص المحفوظ..."
                SavedOk = IsValidKey(Saved)
            end
        end

        task.wait(0.12)
        if not Splash.Parent then return end
        TweenService:Create(Splash, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { GroupTransparency = 1 }):Play()
        task.wait(0.22)
        if Splash.Parent then Splash:Destroy() end

        if not GUI.Parent then return end
        if not Config.KeySystemEnabled or SavedOk then
            LaunchMainUI()
        else
            ShowKeyBox(Saved, Saved and tostring(LastVerifyMessage) or nil)
        end
    end)
end

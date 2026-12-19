--==================================================
--                  Zeo سكربت
--             EDITION V5.3 (مراجَعة كاملة)
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

-- إعدادات المفاتيح والحساب
local Config = {
    KeySystemEnabled = true,
    TelegramUser = "zeo_3",
    TelegramURL = "https://t.me/zeo_3",
    ValidKeys = {
        "ZEO-VIP-2026",
        "ZEO-FREE-KEY"
    }
}

-- الألوان
local Palettes = {
    ZeoDark = {
        Bg = Color3.fromRGB(8, 7, 18),
        Sidebar = Color3.fromRGB(15, 12, 31),
        Panel = Color3.fromRGB(22, 18, 44),
        Card = Color3.fromRGB(34, 27, 64),
        Primary = Color3.fromRGB(195, 55, 255),
        Secondary = Color3.fromRGB(0, 245, 255),
        Glow = Color3.fromRGB(255, 45, 175),
        Ok = Color3.fromRGB(45, 255, 175),
        Text = Color3.fromRGB(252, 250, 255),
        Muted = Color3.fromRGB(175, 170, 215)
    },
    Ice = {
        Bg = Color3.fromRGB(6, 14, 22),
        Sidebar = Color3.fromRGB(10, 24, 38),
        Panel = Color3.fromRGB(15, 34, 54),
        Card = Color3.fromRGB(23, 50, 76),
        Primary = Color3.fromRGB(0, 235, 255),
        Secondary = Color3.fromRGB(120, 255, 90),
        Glow = Color3.fromRGB(0, 140, 255),
        Ok = Color3.fromRGB(80, 255, 200),
        Text = Color3.fromRGB(240, 254, 255),
        Muted = Color3.fromRGB(150, 195, 215)
    },
    Blood = {
        Bg = Color3.fromRGB(18, 6, 16),
        Sidebar = Color3.fromRGB(32, 11, 29),
        Panel = Color3.fromRGB(46, 16, 42),
        Card = Color3.fromRGB(68, 25, 62),
        Primary = Color3.fromRGB(255, 45, 145),
        Secondary = Color3.fromRGB(255, 195, 45),
        Glow = Color3.fromRGB(180, 60, 255),
        Ok = Color3.fromRGB(90, 255, 185),
        Text = Color3.fromRGB(255, 246, 252),
        Muted = Color3.fromRGB(215, 160, 195)
    }
}

local CurrentPalette = "ZeoDark"
local P = Palettes[CurrentPalette]
local DangerColor = Color3.fromRGB(185, 30, 85)

-- تنظيف النسخة القديمة
local Parent = Player:WaitForChild("PlayerGui")
if typeof(gethui) == "function" then
    local ok, res = pcall(gethui)
    if ok and res then Parent = res end
end

local Old = Parent:FindFirstChild("ZeoScriptGUI")
if Old then Old:Destroy() end

-- الحالة العامة
local State = {
    Flying = false,
    Camera3D = true,
    NoClip = false,
    GodMode = false,
    SafeSpot = true,
    AutoSave = false,
    ShowHUD = true,
    AutoReFly = false,
    SmoothTP = true,
    Speed = 70,
    WalkSpeed = 16,
    JumpPower = 50,
    WalkSet = false, -- لا نفرض السرعة إلا إذا عدّلها المستخدم
    JumpSet = false,
    Up = false,
    Down = false,
    Minimized = false
}

local Spots = {}
local SpotCounter = 0
local LastSafeCFrame = nil
local RenderBound = false
local ActiveTabName = "طيران"

local NoClipConn, NoClipAddConn
local NoClipParts, NoClipOrig = {}, {}
local GodHealthConn, GodStateConn
local DiedConn
local FlyAttach, LinVel, AlignO, Humanoid
local OldRotate

-- اتصالات عامة تُفصل عند إغلاق السكربت
local Global = {}
local function Keep(Conn)
    Global[#Global + 1] = Conn
    return Conn
end

-- اتصالات الصفحة الحالية (تُفصل عند تغيير التبويب)
local PageConns = {}
local function HoldConn(Conn)
    PageConns[#PageConns + 1] = Conn
    return Conn
end

-- دوال مُعلنة مسبقاً
local Notify
local RefreshTabs, UpdateHUD, UpdateBadge
local Pages = {}

-- ScreenGui
local GUI = Instance.new("ScreenGui")
GUI.Name = "ZeoScriptGUI"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 1000
GUI.IgnoreGuiInset = true
GUI.Parent = Parent

-- نظام الثيم: كل عنصر ثابت يُربط بمفتاح لون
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

local function ApplyTheme()
    for i = #Themed, 1, -1 do
        local T = Themed[i]
        if T[1]:IsDescendantOf(game) then
            T[1][T[2]] = P[T[3]]
        else
            table.remove(Themed, i)
        end
    end
    for i = #Grads, 1, -1 do
        local G = Grads[i]
        if G:IsDescendantOf(game) then
            G.Color = GradSeq()
        else
            table.remove(Grads, i)
        end
    end
    if RefreshTabs then RefreshTabs() end
    if UpdateHUD then UpdateHUD() end
    if UpdateBadge then UpdateBadge() end
end

-- نسخ النص وفتح تلجرام
local function CopyText(Txt)
    local fn = setclipboard or toclipboard or set_clipboard
    if typeof(fn) == "function" then
        pcall(fn, Txt)
        return true
    end
    return false
end

local function OpenTelegram()
    local opened = false
    local opener = open_url or openurl
    if typeof(opener) == "function" then
        opened = pcall(opener, Config.TelegramURL)
    end
    local copied = CopyText("@" .. Config.TelegramUser)
    if opened then
        Notify("تلجرام", "تم فتح @" .. Config.TelegramUser, P.Ok)
    elseif copied then
        Notify("تلجرام", "تم نسخ @" .. Config.TelegramUser, P.Secondary)
    else
        Notify("تلجرام", "@" .. Config.TelegramUser, P.Primary)
    end
end

-- الإشعارات
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Size = UDim2.fromOffset(240, 200)
NotifyHolder.Position = UDim2.new(1, -252, 0, 14)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.ZIndex = 140
NotifyHolder.Parent = GUI

local NotifyLayout = Instance.new("UIListLayout", NotifyHolder)
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifyLayout.Padding = UDim.new(0, 6)

local NotifyOrder = 0

Notify = function(TitleText, SubText, AccentOverride, Duration)
    Duration = Duration or 2.2
    local Col = AccentOverride or P.Secondary

    -- الحد الأقصى 4 إشعارات
    local Existing = {}
    for _, V in ipairs(NotifyHolder:GetChildren()) do
        if V:IsA("Frame") then Existing[#Existing + 1] = V end
    end
    if #Existing >= 4 then
        table.sort(Existing, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        Existing[1]:Destroy()
    end

    NotifyOrder += 1

    -- حاوية ثابتة يتحكم بها الـ Layout، والبطاقة الداخلية هي التي تتحرك
    local Wrap = Instance.new("Frame")
    Wrap.Size = UDim2.new(1, 0, 0, 50)
    Wrap.BackgroundTransparency = 1
    Wrap.LayoutOrder = NotifyOrder
    Wrap.ZIndex = 141
    Wrap.Parent = NotifyHolder

    local Card = Instance.new("Frame")
    Card.Size = UDim2.fromScale(1, 1)
    Card.Position = UDim2.fromOffset(280, 0)
    Card.BackgroundColor3 = P.Panel
    Card.BorderSizePixel = 0
    Card.ZIndex = 141
    Card.Parent = Wrap
    Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 11)

    local Stroke = Instance.new("UIStroke", Card)
    Stroke.Color = Col
    Stroke.Thickness = 1.8

    local Line = Instance.new("Frame")
    Line.Size = UDim2.new(0, 4, 1, -12)
    Line.Position = UDim2.fromOffset(6, 6)
    Line.BackgroundColor3 = Col
    Line.BorderSizePixel = 0
    Line.ZIndex = 142
    Line.Parent = Card
    Instance.new("UICorner", Line).CornerRadius = UDim.new(1, 0)

    local T = Instance.new("TextLabel")
    T.Size = UDim2.new(1, -22, 0, 18)
    T.Position = UDim2.fromOffset(17, 5)
    T.BackgroundTransparency = 1
    T.Text = TitleText
    T.TextColor3 = P.Text
    T.TextSize = 12
    T.Font = Enum.Font.GothamBlack
    T.TextXAlignment = Enum.TextXAlignment.Left
    T.ZIndex = 142
    T.Parent = Card

    local B = Instance.new("TextLabel")
    B.Size = UDim2.new(1, -22, 0, 18)
    B.Position = UDim2.fromOffset(17, 25)
    B.BackgroundTransparency = 1
    B.Text = SubText
    B.TextColor3 = P.Muted
    B.TextSize = 11
    B.Font = Enum.Font.GothamMedium
    B.TextXAlignment = Enum.TextXAlignment.Left
    B.ZIndex = 142
    B.Parent = Card

    TweenService:Create(Card, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(0, 0)
    }):Play()

    task.delay(Duration, function()
        if Wrap.Parent and Card.Parent then
            TweenService:Create(Card, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                Position = UDim2.fromOffset(280, 0)
            }):Play()
            task.wait(0.22)
            if Wrap.Parent then Wrap:Destroy() end
        end
    end)
end

-- سحب آمن: يتتبع إصبعاً واحداً ويميّز النقرة
local function MakeDraggable(Object, Handle, OnTap)
    local DragInput, Moved, StartVec, StartUI

    Keep(Handle.InputBegan:Connect(function(Input)
        if DragInput then return end
        if Input.UserInputType == Enum.UserInputType.Touch
            or Input.UserInputType == Enum.UserInputType.MouseButton1 then
            DragInput = Input
            Moved = false
            StartVec = Input.Position
            StartUI = Object.Position
        end
    end))

    Keep(UIS.InputChanged:Connect(function(Input)
        if not DragInput then return end
        local Match = (Input == DragInput)
            or (DragInput.UserInputType == Enum.UserInputType.MouseButton1
                and Input.UserInputType == Enum.UserInputType.MouseMovement)
        if not Match then return end
        local Delta = Input.Position - StartVec
        if math.abs(Delta.X) + math.abs(Delta.Y) > 8 then Moved = true end
        if Moved then
            Object.Position = UDim2.new(
                StartUI.X.Scale, StartUI.X.Offset + Delta.X,
                StartUI.Y.Scale, StartUI.Y.Offset + Delta.Y
            )
        end
    end))

    Keep(UIS.InputEnded:Connect(function(Input)
        if not DragInput then return end
        local Match = (Input == DragInput)
            or (DragInput.UserInputType == Enum.UserInputType.MouseButton1
                and Input.UserInputType == Enum.UserInputType.MouseButton1)
        if not Match then return end
        local WasTap = not Moved
        DragInput = nil
        if WasTap and OnTap then OnTap() end
    end))
end

-- شعار Z دوّار (دوران متكرر بدون حلقات)
local function CreateLogo(ParentObj, SizePx, FontPx)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.fromOffset(SizePx, SizePx)
    Frame.BorderSizePixel = 0
    Frame.Parent = ParentObj
    Bind(Frame, "BackgroundColor3", "Panel")
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(1, 0)

    local Stroke = Instance.new("UIStroke", Frame)
    Stroke.Color = Color3.new(1, 1, 1)
    Stroke.Thickness = 2.2

    local Grad = Instance.new("UIGradient")
    Grad.Color = GradSeq()
    Grad.Parent = Stroke
    Grads[#Grads + 1] = Grad

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.fromScale(1, 1)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = "Z"
    Lbl.TextSize = FontPx
    Lbl.Font = Enum.Font.GothamBlack
    Lbl.Parent = Frame
    Bind(Lbl, "TextColor3", "Text")

    TweenService:Create(Grad, TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
        Rotation = 360
    }):Play()

    return Frame, Grad
end

-- الزر العائم
local Float = Instance.new("TextButton")
Float.Size = UDim2.fromOffset(52, 52)
Float.Position = UDim2.new(0, 14, 0.3, 0)
Float.BackgroundTransparency = 1
Float.Text = ""
Float.Visible = false
Float.ZIndex = 30
Float.Parent = GUI

local FloatLogo = CreateLogo(Float, 52, 25)
FloatLogo.Position = UDim2.fromScale(0, 0)
FloatLogo.ZIndex = 30

-- شريط HUD
local HUD = Instance.new("Frame")
HUD.Size = UDim2.fromOffset(236, 40)
HUD.Position = UDim2.new(0, 14, 1, -56)
HUD.BackgroundTransparency = 0.08
HUD.BorderSizePixel = 0
HUD.Visible = false
HUD.ZIndex = 25
HUD.Parent = GUI
Bind(HUD, "BackgroundColor3", "Sidebar")
Instance.new("UICorner", HUD).CornerRadius = UDim.new(0, 11)

local HUDStroke = Instance.new("UIStroke", HUD)
HUDStroke.Thickness = 1.6
Bind(HUDStroke, "Color", "Secondary")

local HUDLayout = Instance.new("UIListLayout", HUD)
HUDLayout.FillDirection = Enum.FillDirection.Horizontal
HUDLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HUDLayout.VerticalAlignment = Enum.VerticalAlignment.Center
HUDLayout.Padding = UDim.new(0, 5)

local HUDBtns = {}

local function MakeHUD(Key, Label, Cb)
    local B = Instance.new("TextButton")
    B.Size = UDim2.fromOffset(52, 29)
    B.Text = Label
    B.TextSize = 11
    B.Font = Enum.Font.GothamBlack
    B.ZIndex = 26
    B.Parent = HUD
    Bind(B, "TextColor3", "Text")
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    B.Activated:Connect(Cb)
    HUDBtns[Key] = B
    return B
end

UpdateHUD = function()
    if not HUDBtns.Fly then return end
    HUDBtns.Fly.BackgroundColor3 = State.Flying and P.Ok or P.Primary
    HUDBtns.Up.BackgroundColor3 = State.Up and P.Secondary or P.Card
    HUDBtns.Down.BackgroundColor3 = State.Down and P.Secondary or P.Card
    HUDBtns.God.BackgroundColor3 = State.GodMode and P.Ok or P.Card
end

-- النافذة الرئيسية
local WIDE_W, WIDE_H = 490, 300
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(WIDE_W, WIDE_H)
Main.Position = UDim2.new(0.5, -WIDE_W / 2, 0.5, -WIDE_H / 2)
Main.BorderSizePixel = 0
Main.Visible = false
Main.ClipsDescendants = true
Main.ZIndex = 10
Main.Parent = GUI
Bind(Main, "BackgroundColor3", "Bg")
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.new(1, 1, 1)
MainStroke.Thickness = 2.3

local MainGrad = Instance.new("UIGradient")
MainGrad.Color = GradSeq()
MainGrad.Parent = MainStroke
Grads[#Grads + 1] = MainGrad
TweenService:Create(MainGrad, TweenInfo.new(3.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
    Rotation = 360
}):Play()

-- الشريط العلوي
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 12
TopBar.Parent = Main
Bind(TopBar, "BackgroundColor3", "Sidebar")

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -190, 1, 0)
TitleLbl.Position = UDim2.fromOffset(14, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "Zeo سكربت"
TitleLbl.TextSize = 17
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 13
TitleLbl.Parent = TopBar
Bind(TitleLbl, "TextColor3", "Text")

local ShieldBadge = Instance.new("TextLabel")
ShieldBadge.Size = UDim2.fromOffset(82, 22)
ShieldBadge.Position = UDim2.new(1, -172, 0.5, -11)
ShieldBadge.Text = "حماية: OFF"
ShieldBadge.TextSize = 10
ShieldBadge.Font = Enum.Font.GothamBlack
ShieldBadge.ZIndex = 13
ShieldBadge.Parent = TopBar
Bind(ShieldBadge, "BackgroundColor3", "Card")
Instance.new("UICorner", ShieldBadge).CornerRadius = UDim.new(1, 0)

UpdateBadge = function()
    ShieldBadge.Text = State.GodMode and "حماية: ON" or "حماية: OFF"
    ShieldBadge.TextColor3 = State.GodMode and P.Ok or P.Muted
end
UpdateBadge()

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(32, 28)
MinBtn.Position = UDim2.new(1, -78, 0.5, -14)
MinBtn.Text = "—"
MinBtn.TextSize = 15
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.ZIndex = 13
MinBtn.Parent = TopBar
Bind(MinBtn, "BackgroundColor3", "Card")
Bind(MinBtn, "TextColor3", "Secondary")
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(32, 28)
CloseBtn.Position = UDim2.new(1, -40, 0.5, -14)
CloseBtn.BackgroundColor3 = DangerColor
CloseBtn.Text = "×"
CloseBtn.TextSize = 19
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.ZIndex = 13
CloseBtn.Parent = TopBar
Bind(CloseBtn, "TextColor3", "Text")
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

-- شريط جانبي
local SideBar = Instance.new("Frame")
SideBar.Size = UDim2.new(0, 122, 1, -44)
SideBar.Position = UDim2.fromOffset(0, 44)
SideBar.BorderSizePixel = 0
SideBar.ZIndex = 11
SideBar.Parent = Main
Bind(SideBar, "BackgroundColor3", "Sidebar")

local SideLogo = CreateLogo(SideBar, 42, 19)
SideLogo.Position = UDim2.new(0.5, -21, 0, 8)

local TabHolder = Instance.new("ScrollingFrame")
TabHolder.Size = UDim2.new(1, -12, 1, -60)
TabHolder.Position = UDim2.fromOffset(6, 56)
TabHolder.BackgroundTransparency = 1
TabHolder.BorderSizePixel = 0
TabHolder.ScrollBarThickness = 0
TabHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabHolder.CanvasSize = UDim2.new()
TabHolder.ZIndex = 12
TabHolder.Parent = SideBar

local TabList = Instance.new("UIListLayout", TabHolder)
TabList.Padding = UDim.new(0, 5)

-- المحتوى
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -136, 1, -54)
Content.Position = UDim2.fromOffset(129, 49)
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.ZIndex = 11
Content.Parent = Main
Bind(Content, "BackgroundColor3", "Panel")
Bind(Content, "ScrollBarImageColor3", "Secondary")
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 12)

local ContentLayout = Instance.new("UIListLayout", Content)
ContentLayout.Padding = UDim.new(0, 6)

local ContentPad = Instance.new("UIPadding", Content)
ContentPad.PaddingTop = UDim.new(0, 8)
ContentPad.PaddingLeft = UDim.new(0, 8)
ContentPad.PaddingRight = UDim.new(0, 8)
ContentPad.PaddingBottom = UDim.new(0, 10)

-- الحماية من الموت
local function ApplyGuard(Enabled, Silent)
    if GodHealthConn then GodHealthConn:Disconnect(); GodHealthConn = nil end
    if GodStateConn then GodStateConn:Disconnect(); GodStateConn = nil end

    local Char = Player.Character
    local Hum = Char and Char:FindFirstChildOfClass("Humanoid")

    if Enabled then
        if not Hum then
            State.GodMode = false
            UpdateBadge(); UpdateHUD()
            if not Silent then Notify("الحماية", "لا توجد شخصية الآن", P.Glow) end
            return
        end
        State.GodMode = true
        local Cap = 1e9
        pcall(function()
            Hum.MaxHealth = Cap
            Hum.Health = Cap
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
    UpdateBadge(); UpdateHUD()
end

-- حفظ الأماكن والتنقل
local function SaveSpot(LabelPrefix)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not Root then return end
    SpotCounter += 1
    local Name = (LabelPrefix or "مكان") .. " #" .. SpotCounter
    table.insert(Spots, { Name = Name, CFrame = Root.CFrame })
    if #Spots > 15 then table.remove(Spots, 1) end
    Notify("حفظ", Name, P.Secondary)
    if ActiveTabName == "أماكن" and Main.Visible and Pages["أماكن"] then
        Pages["أماكن"]()
    end
end

local function GoSpot(Entry)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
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

-- إنقاذ السقوط (يحفظ فقط عندما تكون واقفاً على أرض)
task.spawn(function()
    while GUI.Parent do
        task.wait(0.2)
        local Char = Player.Character
        local Root = Char and Char:FindFirstChild("HumanoidRootPart")
        local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
        if Root and Hum and Hum.Health > 0 then
            local Destroy = workspace.FallenPartsDestroyHeight
            if Destroy < -1e5 then Destroy = -500 end
            local Threshold = Destroy + 250

            if Root.Position.Y < Threshold then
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

-- اختراق الجدران (يخزّن الأجزاء ويستعيد حالتها عند الإيقاف)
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
        table.clear(NoClipParts)
        table.clear(NoClipOrig)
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
                    NoClipParts[Part] = nil
                    NoClipOrig[Part] = nil
                end
            end
        end)
        if not Silent then Notify("اختراق", "مفعّل", P.Secondary) end
    else
        for Part, Orig in pairs(NoClipOrig) do
            if Part.Parent then Part.CanCollide = Orig end
        end
        table.clear(NoClipParts)
        table.clear(NoClipOrig)
        if not Silent then Notify("اختراق", "متوقف", P.Muted) end
    end
end

-- الطيران (LinearVelocity + AlignOrientation)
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
    RunService:BindToRenderStep("ZeoFly", Enum.RenderPriority.Character.Value + 1, function()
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

        LinVel.VectorVelocity = (Dir * State.Speed) + Vector3.new(0, Vertical * State.Speed, 0)

        if Cam then
            local Look = Cam.CFrame.LookVector
            local Flat = Vector3.new(Look.X, 0, Look.Z)
            if Flat.Magnitude > 1e-3 then
                AlignO.CFrame = CFrame.lookAt(Vector3.zero, Flat.Unit)
            end
        end
    end)

    UpdateHUD()
    if not Silent then Notify("الطيران", "السرعة " .. State.Speed, P.Secondary) end
end

-- أزرار HUD
MakeHUD("Fly", "طيران", function()
    if State.Flying then StopFly() else StartFly() end
end)
MakeHUD("Up", "صعود", function()
    State.Up = not State.Up; State.Down = false; UpdateHUD()
end)
MakeHUD("Down", "نزول", function()
    State.Down = not State.Down; State.Up = false; UpdateHUD()
end)
MakeHUD("God", "حماية", function() ApplyGuard(not State.GodMode) end)
UpdateHUD()

-- مفاتيح الكمبيوتر: Space للصعود، Shift/Ctrl للنزول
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

-- أدوات الواجهة
local function ClearContent()
    for _, C in ipairs(PageConns) do C:Disconnect() end
    table.clear(PageConns)
    Content.ScrollingEnabled = true
    for _, V in ipairs(Content:GetChildren()) do
        if V:IsA("GuiObject") then V:Destroy() end
    end
end

local function Section(Txt)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -4, 0, 22)
    L.BackgroundTransparency = 1
    L.Text = "◆ " .. Txt
    L.TextColor3 = P.Secondary
    L.TextSize = 12
    L.Font = Enum.Font.GothamBlack
    L.TextXAlignment = Enum.TextXAlignment.Right
    L.ZIndex = 12
    L.Parent = Content
    return L
end

local function Button(Txt, AccentCol, Cb)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, -4, 0, 34)
    B.BackgroundColor3 = P.Card
    B.Text = Txt
    B.TextColor3 = P.Text
    B.TextSize = 12
    B.Font = Enum.Font.GothamBold
    B.ZIndex = 12
    B.Parent = Content
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 9)
    local S = Instance.new("UIStroke", B)
    S.Color = AccentCol or P.Primary
    S.Thickness = 1.3
    B.Activated:Connect(Cb)
    return B
end

local function Presets(List, OnPick)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -4, 0, 30)
    Row.BackgroundTransparency = 1
    Row.ZIndex = 12
    Row.Parent = Content
    local Grid = Instance.new("UIListLayout", Row)
    Grid.FillDirection = Enum.FillDirection.Horizontal
    Grid.Padding = UDim.new(0, 5)
    local n = #List
    for _, v in ipairs(List) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1 / n, -((n - 1) * 5) / n, 1, 0)
        Btn.BackgroundColor3 = P.Card
        Btn.Text = tostring(v)
        Btn.TextColor3 = P.Secondary
        Btn.TextSize = 11
        Btn.Font = Enum.Font.GothamBlack
        Btn.ZIndex = 12
        Btn.Parent = Row
        Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
        Btn.Activated:Connect(function() OnPick(v) end)
    end
end

local function Slider(Prefix, MinV, MaxV, InitV, OnChange)
    local Holder = Instance.new("Frame")
    Holder.Size = UDim2.new(1, -4, 0, 44)
    Holder.BackgroundColor3 = P.Card
    Holder.ZIndex = 12
    Holder.Parent = Content
    Instance.new("UICorner", Holder).CornerRadius = UDim.new(0, 9)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -14, 0, 18)
    Lbl.Position = UDim2.fromOffset(7, 2)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = Prefix .. ": " .. InitV
    Lbl.TextColor3 = P.Text
    Lbl.TextSize = 11
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.ZIndex = 13
    Lbl.Parent = Holder

    local TrackF = Instance.new("Frame")
    TrackF.Size = UDim2.new(1, -14, 0, 7)
    TrackF.Position = UDim2.fromOffset(7, 28)
    TrackF.BackgroundColor3 = P.Bg
    TrackF.BorderSizePixel = 0
    TrackF.ZIndex = 13
    TrackF.Parent = Holder
    Instance.new("UICorner", TrackF).CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    local R = math.clamp((InitV - MinV) / (MaxV - MinV), 0, 1)
    Fill.Size = UDim2.new(R, 0, 1, 0)
    Fill.BackgroundColor3 = P.Secondary
    Fill.BorderSizePixel = 0
    Fill.ZIndex = 14
    Fill.Parent = TrackF
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    local DragInput
    local function ApplyX(X)
        local r = math.clamp((X - TrackF.AbsolutePosition.X) / math.max(TrackF.AbsoluteSize.X, 1), 0, 1)
        local val = math.floor(MinV + (MaxV - MinV) * r + 0.5)
        Fill.Size = UDim2.new(r, 0, 1, 0)
        Lbl.Text = Prefix .. ": " .. val
        OnChange(val)
    end

    TrackF.InputBegan:Connect(function(Inp)
        if DragInput then return end
        if Inp.UserInputType == Enum.UserInputType.Touch or Inp.UserInputType == Enum.UserInputType.MouseButton1 then
            DragInput = Inp
            Content.ScrollingEnabled = false -- لا تمرّر الصفحة أثناء السحب
            ApplyX(Inp.Position.X)
        end
    end)

    HoldConn(UIS.InputChanged:Connect(function(Inp)
        if not DragInput then return end
        if Inp == DragInput
            or (DragInput.UserInputType == Enum.UserInputType.MouseButton1
                and Inp.UserInputType == Enum.UserInputType.MouseMovement) then
            ApplyX(Inp.Position.X)
        end
    end))

    HoldConn(UIS.InputEnded:Connect(function(Inp)
        if not DragInput then return end
        if Inp == DragInput
            or (DragInput.UserInputType == Enum.UserInputType.MouseButton1
                and Inp.UserInputType == Enum.UserInputType.MouseButton1) then
            DragInput = nil
            Content.ScrollingEnabled = true
        end
    end))
end

-- الصفحات
Pages["طيران"] = function()
    ClearContent()
    Section("الطيران (" .. (State.Flying and "شغال" or "متوقف") .. ")")
    Button("تشغيل / إيقاف", P.Secondary, function()
        if State.Flying then StopFly() else StartFly() end
        Pages["طيران"]()
    end)
    Slider("السرعة", 10, 260, State.Speed, function(v) State.Speed = v end)
    Presets({35, 70, 130, 220}, function(v) State.Speed = v; Pages["طيران"]() end)
    Button("اتجاه الكاميرا: " .. (State.Camera3D and "نعم" or "لا"), P.Primary, function()
        State.Camera3D = not State.Camera3D; Pages["طيران"]()
    end)
    Button("رجوع بعد الموت: " .. (State.AutoReFly and "نعم" or "لا"), P.Glow, function()
        State.AutoReFly = not State.AutoReFly; Pages["طيران"]()
    end)
end

Pages["حماية"] = function()
    ClearContent()
    Section("الحماية")
    Button("عدم الموت: " .. (State.GodMode and "شغال" or "متوقف"), P.Ok, function()
        ApplyGuard(not State.GodMode); Pages["حماية"]()
    end)
    Button("إنقاذ السقوط: " .. (State.SafeSpot and "شغال" or "متوقف"), P.Secondary, function()
        State.SafeSpot = not State.SafeSpot; Pages["حماية"]()
    end)
    Button("اختراق الجدران: " .. (State.NoClip and "شغال" or "متوقف"), P.Primary, function()
        SetNoClip(not State.NoClip); Pages["حماية"]()
    end)
end

Pages["أماكن"] = function()
    ClearContent()
    Section("الأماكن")
    Button("حفظ مكاني", P.Secondary, function() SaveSpot("مكان") end)
    Button("حفظ تلقائي (15ث): " .. (State.AutoSave and "شغال" or "متوقف"), P.Ok, function()
        State.AutoSave = not State.AutoSave
        Pages["أماكن"]()
    end)
    Button("التنقل: " .. (State.SmoothTP and "سلس" or "فوري"), P.Primary, function()
        State.SmoothTP = not State.SmoothTP; Pages["أماكن"]()
    end)
    for idx, Entry in ipairs(Spots) do
        local Row = Instance.new("Frame")
        Row.Size = UDim2.new(1, -4, 0, 34)
        Row.BackgroundColor3 = P.Card
        Row.ZIndex = 12
        Row.Parent = Content
        Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 8)

        local Go = Instance.new("TextButton")
        Go.Size = UDim2.new(1, -50, 1, 0)
        Go.BackgroundTransparency = 1
        Go.Text = "↳ " .. Entry.Name
        Go.TextColor3 = P.Text
        Go.TextSize = 11
        Go.Font = Enum.Font.GothamBold
        Go.TextXAlignment = Enum.TextXAlignment.Left
        Go.ZIndex = 13
        Go.Parent = Row
        Go.Activated:Connect(function() GoSpot(Entry) end)

        local Del = Instance.new("TextButton")
        Del.Size = UDim2.fromOffset(40, 24)
        Del.Position = UDim2.new(1, -45, 0.5, -12)
        Del.BackgroundColor3 = DangerColor
        Del.Text = "حذف"
        Del.TextColor3 = P.Text
        Del.TextSize = 10
        Del.Font = Enum.Font.GothamBlack
        Del.ZIndex = 13
        Del.Parent = Row
        Instance.new("UICorner", Del).CornerRadius = UDim.new(0, 6)
        Del.Activated:Connect(function()
            table.remove(Spots, idx)
            Pages["أماكن"]()
        end)
    end
end

Pages["حركة"] = function()
    ClearContent()
    Section("الحركة")
    Slider("المشي", 16, 140, State.WalkSpeed, function(v)
        State.WalkSpeed = v
        State.WalkSet = true
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then H.WalkSpeed = v end
    end)
    Slider("القفز", 50, 200, State.JumpPower, function(v)
        State.JumpPower = v
        State.JumpSet = true
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then H.UseJumpPower = true; H.JumpPower = v end
    end)
end

Pages["ألوان"] = function()
    ClearContent()
    Section("الألوان")
    Button("شريط الأزرار: " .. (State.ShowHUD and "ظاهر" or "مخفي"), P.Secondary, function()
        State.ShowHUD = not State.ShowHUD
        HUD.Visible = State.ShowHUD
        Pages["ألوان"]()
    end)
    Presets({"ZeoDark", "Ice", "Blood"}, function(Name)
        CurrentPalette = Name
        P = Palettes[Name]
        ApplyTheme()
        Notify("الألوان", Name, P.Secondary)
        Pages["ألوان"]()
    end)
end

local function Unload()
    StopFly(true)
    SetNoClip(false, true)
    ApplyGuard(false, true)
    for _, C in ipairs(PageConns) do C:Disconnect() end
    for _, C in ipairs(Global) do C:Disconnect() end
    GUI:Destroy()
end

Pages["حساب"] = function()
    ClearContent()
    Section("الحساب")
    Button("المطور: Zeo", P.Primary, function() end)
    Button("تلجرام: @" .. Config.TelegramUser, P.Secondary, function() OpenTelegram() end)
    Button("نسخ الرابط", P.Ok, function()
        if CopyText(Config.TelegramURL) then
            Notify("تم النسخ", Config.TelegramURL, P.Ok)
        else
            Notify("الرابط", Config.TelegramURL, P.Secondary)
        end
    end)
    Button("إغلاق السكربت نهائياً", DangerColor, Unload)
end

-- أزرار الشريط الجانبي
local TabBtns = {}
RefreshTabs = function()
    for name, btn in pairs(TabBtns) do
        local active = (name == ActiveTabName)
        TweenService:Create(btn, TweenInfo.new(0.16), {
            BackgroundColor3 = active and P.Primary or P.Card
        }):Play()
    end
end

for _, name in ipairs({"طيران", "حماية", "أماكن", "حركة", "ألوان", "حساب"}) do
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, 0, 0, 29)
    B.Text = name
    B.TextSize = 11
    B.Font = Enum.Font.GothamBlack
    B.ZIndex = 12
    B.Parent = TabHolder
    Bind(B, "TextColor3", "Text")
    B.BackgroundColor3 = P.Card
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    TabBtns[name] = B
    B.Activated:Connect(function()
        ActiveTabName = name
        RefreshTabs()
        Pages[name]()
    end)
end
RefreshTabs()
Pages[ActiveTabName]()

-- السحب والتصغير
MakeDraggable(Float, Float, function() Main.Visible = not Main.Visible end)
MakeDraggable(Main, TopBar)
MakeDraggable(HUD, HUD)

MinBtn.Activated:Connect(function()
    State.Minimized = not State.Minimized
    SideBar.Visible = not State.Minimized
    Content.Visible = not State.Minimized
    TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
        Size = State.Minimized and UDim2.fromOffset(WIDE_W, 44) or UDim2.fromOffset(WIDE_W, WIDE_H)
    }):Play()
end)

CloseBtn.Activated:Connect(function() Main.Visible = false end)

-- إعادة الظهور
Keep(Player.CharacterAdded:Connect(function(Char)
    StopFly(true)
    local Hum = Char:WaitForChild("Humanoid", 5)
    Char:WaitForChild("HumanoidRootPart", 5)
    if Hum then
        if State.WalkSet then Hum.WalkSpeed = State.WalkSpeed end
        if State.JumpSet then
            Hum.UseJumpPower = true
            Hum.JumpPower = State.JumpPower
        end
    end
    if State.NoClip then task.wait(0.3); SetNoClip(true, true) end
    if State.GodMode then task.wait(0.25); ApplyGuard(true, true) end
    if State.AutoReFly then task.wait(0.6); StartFly(true) end
end))

-- التشغيل ونظام المفاتيح
local function LaunchMainUI()
    Float.Visible = true
    HUD.Visible = State.ShowHUD
    Main.Visible = true
    Notify("Zeo سكربت", "جاهز", P.Ok)
end

local function IsValidKey(InputKey)
    local Clean = tostring(InputKey or ""):gsub("%s+", ""):upper()
    for _, k in ipairs(Config.ValidKeys) do
        if Clean == k:upper() then return true end
    end
    return false
end

local function ShowKeyBox()
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.fromOffset(380, 215)
    Frame.Position = UDim2.new(0.5, -190, 0.5, -107)
    Frame.BackgroundColor3 = P.Sidebar
    Frame.BorderSizePixel = 0
    Frame.ZIndex = 130
    Frame.Parent = GUI
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 18)

    local Stroke = Instance.new("UIStroke", Frame)
    Stroke.Color = P.Secondary
    Stroke.Thickness = 2.2

    local Logo = CreateLogo(Frame, 46, 21)
    Logo.Position = UDim2.fromOffset(16, 14)
    Logo.ZIndex = 131

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -80, 0, 26)
    Title.Position = UDim2.fromOffset(72, 14)
    Title.BackgroundTransparency = 1
    Title.Text = "Zeo سكربت"
    Title.TextColor3 = P.Text
    Title.TextSize = 16
    Title.Font = Enum.Font.GothamBlack
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.ZIndex = 131
    Title.Parent = Frame

    local Sub = Instance.new("TextLabel")
    Sub.Size = UDim2.new(1, -80, 0, 20)
    Sub.Position = UDim2.fromOffset(72, 38)
    Sub.BackgroundTransparency = 1
    Sub.Text = "@" .. Config.TelegramUser
    Sub.TextColor3 = P.Muted
    Sub.TextSize = 11
    Sub.Font = Enum.Font.GothamBold
    Sub.TextXAlignment = Enum.TextXAlignment.Left
    Sub.ZIndex = 131
    Sub.Parent = Frame

    local Box = Instance.new("TextBox")
    Box.Size = UDim2.new(1, -32, 0, 42)
    Box.Position = UDim2.fromOffset(16, 76)
    Box.BackgroundColor3 = P.Card
    Box.Text = ""
    Box.PlaceholderText = "المفتاح"
    Box.TextColor3 = P.Text
    Box.PlaceholderColor3 = P.Muted
    Box.TextSize = 13
    Box.Font = Enum.Font.GothamBold
    Box.ClearTextOnFocus = false
    Box.ZIndex = 131
    Box.Parent = Frame
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 10)

    local CheckBtn = Instance.new("TextButton")
    CheckBtn.Size = UDim2.new(0.48, -20, 0, 40)
    CheckBtn.Position = UDim2.fromOffset(16, 132)
    CheckBtn.BackgroundColor3 = P.Primary
    CheckBtn.Text = "دخول"
    CheckBtn.TextColor3 = P.Text
    CheckBtn.TextSize = 12
    CheckBtn.Font = Enum.Font.GothamBlack
    CheckBtn.ZIndex = 131
    CheckBtn.Parent = Frame
    Instance.new("UICorner", CheckBtn).CornerRadius = UDim.new(0, 10)

    local TgBtn = Instance.new("TextButton")
    TgBtn.Size = UDim2.new(0.48, -20, 0, 40)
    TgBtn.Position = UDim2.new(0.5, 4, 0, 132)
    TgBtn.BackgroundColor3 = P.Card
    TgBtn.Text = "@" .. Config.TelegramUser
    TgBtn.TextColor3 = P.Secondary
    TgBtn.TextSize = 12
    TgBtn.Font = Enum.Font.GothamBlack
    TgBtn.ZIndex = 131
    TgBtn.Parent = Frame
    Instance.new("UICorner", TgBtn).CornerRadius = UDim.new(0, 10)

    local Msg = Instance.new("TextLabel")
    Msg.Size = UDim2.new(1, -32, 0, 22)
    Msg.Position = UDim2.fromOffset(16, 182)
    Msg.BackgroundTransparency = 1
    Msg.Text = ""
    Msg.TextColor3 = P.Glow
    Msg.TextSize = 11
    Msg.Font = Enum.Font.GothamBold
    Msg.ZIndex = 131
    Msg.Parent = Frame

    TgBtn.Activated:Connect(OpenTelegram)

    local function TryKey()
        if IsValidKey(Box.Text) then
            Frame:Destroy()
            LaunchMainUI()
        else
            Msg.Text = "المفتاح غلط"
            Notify("خطأ", "المفتاح غلط", P.Glow)
        end
    end

    CheckBtn.Activated:Connect(TryKey)
    Box.FocusLost:Connect(function(EnterPressed)
        if EnterPressed then TryKey() end
    end)
end

-- واجهة ترحيبية (CanvasGroup ليتلاشى كل شيء معاً)
local Splash = Instance.new("CanvasGroup")
Splash.Size = UDim2.fromScale(1, 1)
Splash.BackgroundColor3 = P.Bg
Splash.BorderSizePixel = 0
Splash.ZIndex = 120
Splash.Parent = GUI

local SplashCard = Instance.new("Frame")
SplashCard.Size = UDim2.fromOffset(290, 180)
SplashCard.Position = UDim2.new(0.5, -145, 0.5, -90)
SplashCard.BackgroundColor3 = P.Sidebar
SplashCard.BorderSizePixel = 0
SplashCard.ZIndex = 121
SplashCard.Parent = Splash
Instance.new("UICorner", SplashCard).CornerRadius = UDim.new(0, 18)

local SStroke = Instance.new("UIStroke", SplashCard)
SStroke.Color = Color3.new(1, 1, 1)
SStroke.Thickness = 2.2
local SGrad = Instance.new("UIGradient")
SGrad.Color = GradSeq()
SGrad.Parent = SStroke

local SLogo = CreateLogo(SplashCard, 66, 30)
SLogo.Position = UDim2.new(0.5, -33, 0, 16)
SLogo.ZIndex = 122

local STitle = Instance.new("TextLabel")
STitle.Size = UDim2.new(1, -20, 0, 30)
STitle.Position = UDim2.fromOffset(10, 92)
STitle.BackgroundTransparency = 1
STitle.Text = "Zeo سكربت"
STitle.TextColor3 = P.Text
STitle.TextSize = 22
STitle.Font = Enum.Font.GothamBlack
STitle.ZIndex = 122
STitle.Parent = SplashCard

local BarBG = Instance.new("Frame")
BarBG.Size = UDim2.new(1, -44, 0, 7)
BarBG.Position = UDim2.new(0, 22, 1, -28)
BarBG.BackgroundColor3 = P.Bg
BarBG.BorderSizePixel = 0
BarBG.ZIndex = 122
BarBG.Parent = SplashCard
Instance.new("UICorner", BarBG).CornerRadius = UDim.new(1, 0)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = P.Secondary
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 123
BarFill.Parent = BarBG
Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

task.spawn(function()
    TweenService:Create(BarFill, TweenInfo.new(1.1, Enum.EasingStyle.Quint), { Size = UDim2.fromScale(1, 1) }):Play()
    task.wait(1.3)
    local Fade = TweenService:Create(Splash, TweenInfo.new(0.3), { GroupTransparency = 1 })
    Fade:Play()
    task.wait(0.32)
    Splash:Destroy()

    if not GUI.Parent then return end
    if Config.KeySystemEnabled then
        ShowKeyBox()
    else
        LaunchMainUI()
    end
end)

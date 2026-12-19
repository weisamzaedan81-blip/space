--==================================================
--                  Zeo سكربت
--            ULTRA NEON WIDE V5.1
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

-- ثيمات نيون قوية ومتطورة
local Palettes = {
    HyperNeon = {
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
    CyberVolt = {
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
    PlasmaRose = {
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

local CurrentPalette = "HyperNeon"
local P = Palettes[CurrentPalette]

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
    VoidRescue = true,
    AutoSaveLoc = false,
    ShowHUD = true,
    AutoReFly = false,
    SmoothTP = true,
    Speed = 70,
    WalkSpeed = 16,
    JumpPower = 50,
    Up = false,
    Down = false,
    Minimized = false
}

local SavedLocations = {}
local LastSafeCFrame = nil
local RenderBound = false
local NoClipConn
local GodHealthConn
local GodStateConn
local DiedConn
local Velocity, Gyro, Humanoid
local OldRotate
local StyleHooks = {}
local ActiveTabName = "الطيران"

-- ScreenGui
local GUI = Instance.new("ScreenGui")
GUI.Name = "ZeoScriptGUI"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 1000
GUI.IgnoreGuiInset = true
GUI.Parent = Parent

-- إشعارات نيون
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Size = UDim2.fromOffset(240, 200)
NotifyHolder.Position = UDim2.new(1, -252, 0, 14)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.ZIndex = 90
NotifyHolder.Parent = GUI

local NotifyLayout = Instance.new("UIListLayout", NotifyHolder)
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifyLayout.Padding = UDim.new(0, 6)

local function Notify(TitleText, SubText, AccentOverride, Duration)
    Duration = Duration or 2.2
    local Col = AccentOverride or P.Secondary

    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, 0, 0, 50)
    Card.Position = UDim2.fromOffset(280, 0)
    Card.BackgroundColor3 = P.Panel
    Card.BorderSizePixel = 0
    Card.ZIndex = 91
    Card.Parent = NotifyHolder
    Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 11)

    local Stroke = Instance.new("UIStroke", Card)
    Stroke.Color = Col
    Stroke.Thickness = 1.8

    local Line = Instance.new("Frame")
    Line.Size = UDim2.new(0, 4, 1, -12)
    Line.Position = UDim2.fromOffset(6, 6)
    Line.BackgroundColor3 = Col
    Line.BorderSizePixel = 0
    Line.ZIndex = 92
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
    T.ZIndex = 92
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
    B.ZIndex = 92
    B.Parent = Card

    TweenService:Create(Card, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(0, 0)
    }):Play()

    task.delay(Duration, function()
        if Card and Card.Parent then
            local Out = TweenService:Create(Card, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                Position = UDim2.fromOffset(280, 0)
            })
            Out:Play()
            Out.Completed:Wait()
            if Card.Parent then Card:Destroy() end
        end
    end)
end

-- سحب آمن مع تمييز النقرة
local function MakeDraggable(Object, Handle, OnTap)
    local Dragging = false
    local Moved = false
    local StartInput
    local StartPos

    Handle.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = true
            Moved = false
            StartInput = Input.Position
            StartPos = Object.Position
        end
    end)

    UIS.InputChanged:Connect(function(Input)
        if Dragging and (Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType.MouseMovement) then
            local Delta = Input.Position - StartInput
            if Delta.Magnitude > 8 then Moved = true end
            Object.Position = UDim2.new(
                StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType.MouseButton1 then
            if Dragging and OnTap and not Moved then
                OnTap()
            end
            Dragging = false
        end
    end)
end

-- شعار Z نيون دوّار
local function CreateNeonLogo(ParentObj, SizePx, FontPx)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.fromOffset(SizePx, SizePx)
    Frame.BackgroundColor3 = P.Panel
    Frame.BorderSizePixel = 0
    Frame.Parent = ParentObj
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(1, 0)

    local Stroke = Instance.new("UIStroke", Frame)
    Stroke.Color = Color3.new(1, 1, 1)
    Stroke.Thickness = 2.2

    local Grad = Instance.new("UIGradient")
    Grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, P.Primary),
        ColorSequenceKeypoint.new(0.5, P.Secondary),
        ColorSequenceKeypoint.new(1, P.Glow)
    })
    Grad.Parent = Stroke

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.fromScale(1, 1)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = "Z"
    Lbl.TextColor3 = P.Text
    Lbl.TextSize = FontPx
    Lbl.Font = Enum.Font.GothamBlack
    Lbl.Parent = Frame

    task.spawn(function()
        while Frame.Parent do
            local T = TweenService:Create(Grad, TweenInfo.new(2, Enum.EasingStyle.Linear), { Rotation = Grad.Rotation + 180 })
            T:Play()
            T.Completed:Wait()
        end
    end)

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

local FloatLogo, FloatGrad = CreateNeonLogo(Float, 52, 25)
FloatLogo.Position = UDim2.fromScale(0, 0)
FloatLogo.ZIndex = 30

-- شريط HUD عائم سفلي بعيد عن التداخل
local HUD = Instance.new("Frame")
HUD.Size = UDim2.fromOffset(236, 40)
HUD.Position = UDim2.new(0, 14, 1, -56)
HUD.BackgroundColor3 = P.Sidebar
HUD.BackgroundTransparency = 0.08
HUD.BorderSizePixel = 0
HUD.Visible = false
HUD.ZIndex = 25
HUD.Parent = GUI
Instance.new("UICorner", HUD).CornerRadius = UDim.new(0, 11)

local HUDStroke = Instance.new("UIStroke", HUD)
HUDStroke.Color = P.Secondary
HUDStroke.Thickness = 1.6

local HUDLayout = Instance.new("UIListLayout", HUD)
HUDLayout.FillDirection = Enum.FillDirection.Horizontal
HUDLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HUDLayout.VerticalAlignment = Enum.VerticalAlignment.Center
HUDLayout.Padding = UDim.new(0, 5)

local function MakeHUD(Label, Col, Cb)
    local B = Instance.new("TextButton")
    B.Size = UDim2.fromOffset(52, 29)
    B.BackgroundColor3 = Col
    B.Text = Label
    B.TextColor3 = P.Text
    B.TextSize = 11
    B.Font = Enum.Font.GothamBlack
    B.ZIndex = 26
    B.Parent = HUD
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    B.Activated:Connect(Cb)
    return B
end

-- النافذة الأفقية المدمجة (490x300)
local WIDE_W, WIDE_H = 490, 300
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(WIDE_W, WIDE_H)
Main.Position = UDim2.new(0.5, -WIDE_W / 2, 0.5, -WIDE_H / 2)
Main.BackgroundColor3 = P.Bg
Main.BorderSizePixel = 0
Main.Visible = false
Main.ClipsDescendants = true
Main.ZIndex = 10
Main.Parent = GUI
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.new(1, 1, 1)
MainStroke.Thickness = 2.3

local MainGrad = Instance.new("UIGradient")
MainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, P.Primary),
    ColorSequenceKeypoint.new(0.5, P.Secondary),
    ColorSequenceKeypoint.new(1, P.Glow)
})
MainGrad.Parent = MainStroke

task.spawn(function()
    while Main.Parent do
        local T = TweenService:Create(MainGrad, TweenInfo.new(3.2, Enum.EasingStyle.Linear), { Rotation = MainGrad.Rotation + 180 })
        T:Play()
        T.Completed:Wait()
    end
end)

-- الشريط العلوي
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = P.Sidebar
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 12
TopBar.Parent = Main

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -190, 1, 0)
TitleLbl.Position = UDim2.fromOffset(14, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "Zeo سكربت"
TitleLbl.TextColor3 = P.Text
TitleLbl.TextSize = 17
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 13
TitleLbl.Parent = TopBar

local ShieldBadge = Instance.new("TextLabel")
ShieldBadge.Size = UDim2.fromOffset(82, 22)
ShieldBadge.Position = UDim2.new(1, -172, 0.5, -11)
ShieldBadge.BackgroundColor3 = P.Card
ShieldBadge.Text = "GOD: OFF"
ShieldBadge.TextColor3 = P.Muted
ShieldBadge.TextSize = 10
ShieldBadge.Font = Enum.Font.GothamBlack
ShieldBadge.ZIndex = 13
ShieldBadge.Parent = TopBar
Instance.new("UICorner", ShieldBadge).CornerRadius = UDim.new(1, 0)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(32, 28)
MinBtn.Position = UDim2.new(1, -78, 0.5, -14)
MinBtn.BackgroundColor3 = P.Card
MinBtn.Text = "—"
MinBtn.TextColor3 = P.Secondary
MinBtn.TextSize = 15
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.ZIndex = 13
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(32, 28)
CloseBtn.Position = UDim2.new(1, -40, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(185, 30, 85)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = P.Text
CloseBtn.TextSize = 19
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.ZIndex = 13
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

-- شريط جانبي للتبويبات واللوجو
local SideBar = Instance.new("Frame")
SideBar.Size = UDim2.new(0, 122, 1, -44)
SideBar.Position = UDim2.fromOffset(0, 44)
SideBar.BackgroundColor3 = P.Sidebar
SideBar.BorderSizePixel = 0
SideBar.ZIndex = 11
SideBar.Parent = Main

local SideLogo = CreateNeonLogo(SideBar, 44, 20)
SideLogo.Position = UDim2.new(0.5, -22, 0, 10)

local TabHolder = Instance.new("Frame")
TabHolder.Size = UDim2.new(1, -14, 1, -66)
TabHolder.Position = UDim2.fromOffset(7, 60)
TabHolder.BackgroundTransparency = 1
TabHolder.ZIndex = 12
TabHolder.Parent = SideBar

local TabList = Instance.new("UIListLayout", TabHolder)
TabList.Padding = UDim.new(0, 5)

-- منطقة المحتوى اليمنى
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -136, 1, -54)
Content.Position = UDim2.fromOffset(129, 49)
Content.BackgroundColor3 = P.Panel
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = P.Secondary
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.ZIndex = 11
Content.Parent = Main
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 12)

local ContentLayout = Instance.new("UIListLayout", Content)
ContentLayout.Padding = UDim.new(0, 6)

local ContentPad = Instance.new("UIPadding", Content)
ContentPad.PaddingTop = UDim.new(0, 8)
ContentPad.PaddingLeft = UDim.new(0, 8)
ContentPad.PaddingRight = UDim.new(0, 8)
ContentPad.PaddingBottom = UDim.new(0, 10)

-- ميزة عدم الموت (GodMode + Void Rescue)
local function ApplyGodMode(Enabled)
    State.GodMode = Enabled
    if GodHealthConn then GodHealthConn:Disconnect(); GodHealthConn = nil end
    if GodStateConn then GodStateConn:Disconnect(); GodStateConn = nil end

    ShieldBadge.Text = Enabled and "GOD: ON" or "GOD: OFF"
    ShieldBadge.TextColor3 = Enabled and P.Ok or P.Muted

    local Char = Player.Character
    local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
    if Enabled and Hum then
        pcall(function()
            Hum.MaxHealth = math.huge
            Hum.Health = math.huge
            Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        end)

        GodHealthConn = Hum.HealthChanged:Connect(function()
            if State.GodMode and Hum.Parent then
                pcall(function()
                    if Hum.Health < Hum.MaxHealth then Hum.Health = Hum.MaxHealth end
                end)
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
        Notify("عدم الموت", "درع الحماية مفعّل", P.Ok)
    elseif not Enabled then
        if Hum then
            pcall(function()
                Hum.MaxHealth = 100
                Hum.Health = 100
                Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            end)
        end
        Notify("عدم الموت", "تم إيقاف درع الحماية", P.Muted)
    end
end

-- حفظ المواقع والتنقل + الحفظ التلقائي
local function SaveLoc(LabelPrefix)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not Root then return end
    local Prefix = LabelPrefix or "نقطة"
    local Name = Prefix .. " #" .. tostring(#SavedLocations + 1)
    table.insert(SavedLocations, { Name = Name, CFrame = Root.CFrame })
    if #SavedLocations > 15 then
        table.remove(SavedLocations, 1)
    end
    Notify("تم الحفظ", Name, P.Secondary)
end

local function GoLoc(Entry)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not Root then return end
    if State.SmoothTP then
        TweenService:Create(Root, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {
            CFrame = Entry.CFrame + Vector3.new(0, 2, 0)
        }):Play()
    else
        Root.CFrame = Entry.CFrame + Vector3.new(0, 2, 0)
    end
    Notify("تنقل", "إلى " .. Entry.Name, P.Primary)
end

-- مراقبة المواقع الآمنة والإنقاذ من الفراغ + الحفظ التلقائي
task.spawn(function()
    while GUI.Parent do
        task.wait(0.4)
        local Char = Player.Character
        local Root = Char and Char:FindFirstChild("HumanoidRootPart")
        local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
        if Root and Hum and Hum.Health > 0 then
            if Root.Position.Y > -60 then
                LastSafeCFrame = Root.CFrame
            elseif State.VoidRescue and LastSafeCFrame then
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.CFrame = LastSafeCFrame + Vector3.new(0, 4, 0)
                Notify("إنقاذ الفراغ", "تم إرجاعك لموقع آمن", P.Secondary)
            end
        end
    end
end)

task.spawn(function()
    while GUI.Parent do
        task.wait(15)
        if State.AutoSaveLoc then
            SaveLoc("تلقائي")
        end
    end
end)

-- NoClip
local function SetNoClip(Enabled)
    State.NoClip = Enabled
    if NoClipConn then NoClipConn:Disconnect(); NoClipConn = nil end
    if Enabled then
        NoClipConn = RunService.Stepped:Connect(function()
            local Char = Player.Character
            if not Char then return end
            for _, Part in ipairs(Char:GetDescendants()) do
                if Part:IsA("BasePart") then Part.CanCollide = false end
            end
        end)
        Notify("NoClip", "اختراق الجدران مفعّل", P.Secondary)
    end
end

-- الطيران 3D
local function StopFly(Silent)
    local Was = State.Flying
    State.Flying = false
    State.Up = false
    State.Down = false

    if RenderBound then
        pcall(function() RunService:UnbindFromRenderStep("ZeoV5Fly") end)
        RenderBound = false
    end
    if DiedConn then DiedConn:Disconnect(); DiedConn = nil end
    if Velocity then Velocity:Destroy(); Velocity = nil end
    if Gyro then Gyro:Destroy(); Gyro = nil end
    if Humanoid and Humanoid.Parent then
        Humanoid.PlatformStand = false
        if OldRotate ~= nil then Humanoid.AutoRotate = OldRotate end
    end
    if Was and not Silent then Notify("الطيران", "تم إيقاف الطيران", P.Glow) end
end

local function StartFly(Silent)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
    if not Root or not Hum then return end

    StopFly(true)
    Humanoid = Hum
    OldRotate = Humanoid.AutoRotate
    State.Flying = true
    Humanoid.PlatformStand = true
    Humanoid.AutoRotate = false

    DiedConn = Humanoid.Died:Connect(function() StopFly(true) end)

    Velocity = Instance.new("BodyVelocity")
    Velocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    Velocity.Velocity = Vector3.zero
    Velocity.Parent = Root

    Gyro = Instance.new("BodyGyro")
    Gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    Gyro.P = 3500
    Gyro.CFrame = Root.CFrame
    Gyro.Parent = Root

    RenderBound = true
    RunService:BindToRenderStep("ZeoV5Fly", Enum.RenderPriority.Character.Value + 1, function()
        if not State.Flying or not Root.Parent or not Humanoid then
            StopFly(true)
            return
        end
        local Cam = workspace.CurrentCamera
        local Move = Humanoid.MoveDirection
        local Vertical = (State.Up and 1 or 0) - (State.Down and 1 or 0)

        if Cam and State.Camera3D and Move.Magnitude > 0.05 then
            local LocalMove = Cam.CFrame:VectorToObjectSpace(Move)
            local Dir = (Cam.CFrame.LookVector * -LocalMove.Z) + (Cam.CFrame.RightVector * LocalMove.X)
            if Dir.Magnitude > 1 then Dir = Dir.Unit end
            Velocity.Velocity = (Dir * State.Speed) + Vector3.new(0, Vertical * State.Speed, 0)
        else
            Velocity.Velocity = (Move * State.Speed) + Vector3.new(0, Vertical * State.Speed, 0)
        end

        if Cam then
            local Look = Cam.CFrame.LookVector
            local Flat = Vector3.new(Look.X, 0, Look.Z)
            if Flat.Magnitude > 1e-3 then
                Gyro.CFrame = CFrame.lookAt(Root.Position, Root.Position + Flat.Unit)
            end
        end
    end)

    if not Silent then Notify("الطيران", "مفعّل بسرعة " .. State.Speed, P.Secondary) end
end

-- أزرار HUD
MakeHUD("FLY", P.Primary, function() if State.Flying then StopFly() else StartFly() end end)
MakeHUD("UP", P.Card, function() State.Up = not State.Up; State.Down = false end)
MakeHUD("DOWN", P.Card, function() State.Down = not State.Down; State.Up = false end)
MakeHUD("GOD", P.Ok, function() ApplyGodMode(not State.GodMode) end)

-- أدوات بناء المحتوى
local function ClearContent()
    table.clear(StyleHooks)
    for _, V in ipairs(Content:GetChildren()) do
        if V:IsA("GuiObject") and V ~= ContentLayout and V ~= ContentPad then
            V:Destroy()
        end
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
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.ZIndex = 12
    L.Parent = Content
    table.insert(StyleHooks, function() L.TextColor3 = P.Secondary end)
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
    table.insert(StyleHooks, function() B.BackgroundColor3 = P.Card; S.Color = AccentCol or P.Primary end)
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

    local Track = Instance.new("Frame")
    Track.Size = UDim2.new(1, -14, 0, 7)
    Track.Position = UDim2.fromOffset(7, 28)
    Track.BackgroundColor3 = P.Bg
    Track.ZIndex = 13
    Track.Parent = Holder
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    local R = math.clamp((InitV - MinV) / (MaxV - MinV), 0, 1)
    Fill.Size = UDim2.new(R, 0, 1, 0)
    Fill.BackgroundColor3 = P.Secondary
    Fill.ZIndex = 14
    Fill.Parent = Track
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    local Drag = false
    local function ApplyX(X)
        local r = math.clamp((X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
        local val = math.floor(MinV + (MaxV - MinV) * r)
        Fill.Size = UDim2.new(r, 0, 1, 0)
        Lbl.Text = Prefix .. ": " .. val
        OnChange(val)
    end
    Track.InputBegan:Connect(function(Inp)
        if Inp.UserInputType == Enum.UserInputType.Touch or Inp.UserInputType == Enum.UserInputType.MouseButton1 then
            Drag = true; ApplyX(Inp.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(Inp)
        if Drag and (Inp.UserInputType == Enum.UserInputType.Touch or Inp.UserInputType == Enum.UserInputType.MouseMovement) then
            ApplyX(Inp.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(Inp)
        if Inp.UserInputType == Enum.UserInputType.Touch or Inp.UserInputType == Enum.UserInputType.MouseButton1 then Drag = false end
    end)
end

-- الصفحات
local Pages = {}

Pages["الطيران"] = function()
    ClearContent()
    Section("الطيران (" .. (State.Flying and "شغال" or "متوقف") .. ")")
    Button("تشغيل / إيقاف الطيران", P.Secondary, function()
        if State.Flying then StopFly() else StartFly() end
        Pages["الطيران"]()
    end)
    Slider("سرعة الطيران", 10, 260, State.Speed, function(v) State.Speed = v end)
    Presets({35, 70, 130, 220}, function(v) State.Speed = v; Pages["الطيران"]() end)
    Button("وضع الكاميرا 3D: " .. (State.Camera3D and "مفعّل" or "أفقي"), P.Primary, function()
        State.Camera3D = not State.Camera3D; Pages["الطيران"]()
    end)
    Button("إعادة الطيران بعد الموت: " .. (State.AutoReFly and "نعم" or "لا"), P.Glow, function()
        State.AutoReFly = not State.AutoReFly; Pages["الطيران"]()
    end)
end

Pages["الحماية"] = function()
    ClearContent()
    Section("درع عدم الموت والإنقاذ")
    Button("عدم الموت (God Mode): " .. (State.GodMode and "مفعّل" or "متوقف"), P.Ok, function()
        ApplyGodMode(not State.GodMode); Pages["الحماية"]()
    end)
    Button("الإنقاذ من الفراغ: " .. (State.VoidRescue and "مفعّل" or "متوقف"), P.Secondary, function()
        State.VoidRescue = not State.VoidRescue; Pages["الحماية"]()
    end)
    Button("NoClip: " .. (State.NoClip and "مفعّل" or "متوقف"), P.Primary, function()
        SetNoClip(not State.NoClip); Pages["الحماية"]()
    end)
end

Pages["المواقع"] = function()
    ClearContent()
    Section("حفظ المواقع والتنقل")
    Button("حفظ موقعي الحالي", P.Secondary, function() SaveLoc("نقطة"); Pages["المواقع"]() end)
    Button("حفظ تلقائي للمواقع (15ث): " .. (State.AutoSaveLoc and "مفعّل" or "متوقف"), P.Ok, function()
        State.AutoSaveLoc = not State.AutoSaveLoc
        Notify("حفظ تلقائي", State.AutoSaveLoc and "تم التفعيل" or "تم الإيقاف", P.Ok)
        Pages["المواقع"]()
    end)
    Button("نمط التنقل: " .. (State.SmoothTP and "سلس" or "فوري"), P.Primary, function()
        State.SmoothTP = not State.SmoothTP; Pages["المواقع"]()
    end)
    for idx, Entry in ipairs(SavedLocations) do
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
        Go.Activated:Connect(function() GoLoc(Entry) end)

        local Del = Instance.new("TextButton")
        Del.Size = UDim2.fromOffset(40, 24)
        Del.Position = UDim2.new(1, -45, 0.5, -12)
        Del.BackgroundColor3 = Color3.fromRGB(185, 30, 85)
        Del.Text = "حذف"
        Del.TextColor3 = P.Text
        Del.TextSize = 10
        Del.Font = Enum.Font.GothamBlack
        Del.ZIndex = 13
        Del.Parent = Row
        Instance.new("UICorner", Del).CornerRadius = UDim.new(0, 6)
        Del.Activated:Connect(function() table.remove(SavedLocations, idx); Pages["المواقع"]() end)
    end
end

Pages["الشخصية"] = function()
    ClearContent()
    Section("الحركة والقفز")
    Slider("سرعة المشي", 16, 140, State.WalkSpeed, function(v)
        State.WalkSpeed = v
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then H.WalkSpeed = v end
    end)
    Slider("قوة القفز", 50, 200, State.JumpPower, function(v)
        State.JumpPower = v
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then H.UseJumpPower = true; H.JumpPower = v end
    end)
end

Pages["النيون"] = function()
    ClearContent()
    Section("ألوان النيون و HUD")
    Button("شريط HUD العائم: " .. (State.ShowHUD and "ظاهر" or "مخفي"), P.Secondary, function()
        State.ShowHUD = not State.ShowHUD; HUD.Visible = State.ShowHUD; Pages["النيون"]()
    end)
    Presets({"HyperNeon", "CyberVolt", "PlasmaRose"}, function(Name)
        CurrentPalette = Name; P = Palettes[Name]
        Main.BackgroundColor3 = P.Bg; TopBar.BackgroundColor3 = P.Sidebar; SideBar.BackgroundColor3 = P.Sidebar
        Content.BackgroundColor3 = P.Panel; Content.ScrollBarImageColor3 = P.Secondary
        HUD.BackgroundColor3 = P.Sidebar; HUDStroke.Color = P.Secondary
        MainGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, P.Primary),
            ColorSequenceKeypoint.new(0.5, P.Secondary),
            ColorSequenceKeypoint.new(1, P.Glow)
        })
        FloatGrad.Color = MainGrad.Color
        Notify("النيون", "تم التفعيل: " .. Name, P.Secondary)
        Pages["النيون"]()
    end)
end

-- أزرار الشريط الجانبي
local TabBtns = {}
local function RefreshTabs()
    for name, btn in pairs(TabBtns) do
        local active = (name == ActiveTabName)
        TweenService:Create(btn, TweenInfo.new(0.16), {
            BackgroundColor3 = active and P.Primary or P.Card
        }):Play()
    end
end

for _, name in ipairs({"الطيران", "الحماية", "المواقع", "الشخصية", "النيون"}) do
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, 0, 0, 31)
    B.BackgroundColor3 = P.Card
    B.Text = name
    B.TextColor3 = P.Text
    B.TextSize = 11
    B.Font = Enum.Font.GothamBlack
    B.ZIndex = 12
    B.Parent = TabHolder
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
Player.CharacterAdded:Connect(function(Char)
    StopFly(true)
    local Hum = Char:WaitForChild("Humanoid", 5)
    if Hum then
        Hum.WalkSpeed = State.WalkSpeed
        Hum.UseJumpPower = true
        Hum.JumpPower = State.JumpPower
    end
    if State.GodMode then task.wait(0.25); ApplyGodMode(true) end
    if State.AutoReFly then task.wait(0.6); StartFly(true) end
end)

-- واجهة ترحيبية نيون ثم التشغيل
local Splash = Instance.new("Frame")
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
SGrad.Color = MainGrad.Color
SGrad.Parent = SStroke

local SLogo = CreateNeonLogo(SplashCard, 66, 30)
SLogo.Position = UDim2.new(0.5, -33, 0, 16)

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
    TweenService:Create(BarFill, TweenInfo.new(1.2, Enum.EasingStyle.Quint), { Size = UDim2.fromScale(1, 1) }):Play()
    task.wait(1.4)
    local Fade = TweenService:Create(Splash, TweenInfo.new(0.3), { BackgroundTransparency = 1 })
    Fade:Play()
    Fade.Completed:Wait()
    Splash:Destroy()

    Float.Visible = true
    HUD.Visible = State.ShowHUD
    Main.Visible = true
    Notify("Zeo سكربت", "نسخة النيون المدمجة جاهزة", P.Secondary)
end)

--==================================================
--                  Zeo سكربت
--               NEON EDITION V4
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

-- ثيمات مشعة واضحة
local Palettes = {
    NeonViolet = {
        Bg = Color3.fromRGB(11, 9, 22),
        Panel = Color3.fromRGB(22, 17, 38),
        Card = Color3.fromRGB(36, 27, 60),
        Primary = Color3.fromRGB(185, 70, 255),
        Secondary = Color3.fromRGB(0, 240, 255),
        Highlight = Color3.fromRGB(255, 95, 195),
        Text = Color3.fromRGB(252, 250, 255),
        Muted = Color3.fromRGB(175, 165, 205)
    },
    PlasmaCyan = {
        Bg = Color3.fromRGB(8, 16, 26),
        Panel = Color3.fromRGB(14, 28, 44),
        Card = Color3.fromRGB(22, 45, 68),
        Primary = Color3.fromRGB(0, 225, 255),
        Secondary = Color3.fromRGB(70, 255, 175),
        Highlight = Color3.fromRGB(140, 140, 255),
        Text = Color3.fromRGB(242, 253, 255),
        Muted = Color3.fromRGB(150, 190, 210)
    },
    SolarPink = {
        Bg = Color3.fromRGB(22, 9, 18),
        Panel = Color3.fromRGB(40, 16, 31),
        Card = Color3.fromRGB(62, 25, 48),
        Primary = Color3.fromRGB(255, 60, 145),
        Secondary = Color3.fromRGB(255, 200, 65),
        Highlight = Color3.fromRGB(175, 90, 255),
        Text = Color3.fromRGB(255, 246, 250),
        Muted = Color3.fromRGB(210, 160, 185)
    }
}

local CurrentPaletteName = "NeonViolet"
local P = Palettes[CurrentPaletteName]

-- تنظيف النسخة القديمة
local Parent = Player:WaitForChild("PlayerGui")
if typeof(gethui) == "function" then
    local ok, res = pcall(gethui)
    if ok and res then Parent = res end
end

local Old = Parent:FindFirstChild("ZeoScriptGUI")
if Old then Old:Destroy() end

-- الحالة والمواقع المحفوظة
local State = {
    Flying = false,
    Camera3D = true,
    NoClip = false,
    ShowHUD = true,
    AutoReFly = false,
    SmoothTP = true,
    Speed = 65,
    WalkSpeed = 16,
    JumpPower = 50,
    Up = false,
    Down = false,
    Minimized = false
}

local SavedLocations = {}
local RenderBound = false
local NoClipConn
local DiedConn
local Velocity, Gyro, Humanoid
local OldRotate
local StyleHooks = {}

-- إنشاء ScreenGui
local GUI = Instance.new("ScreenGui")
GUI.Name = "ZeoScriptGUI"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 1000
GUI.IgnoreGuiInset = true
GUI.Parent = Parent

-- حاوية الإشعارات المضيئة
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Size = UDim2.fromOffset(245, 240)
NotifyHolder.Position = UDim2.new(1, -258, 0, 22)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.ZIndex = 50
NotifyHolder.Parent = GUI

local NotifyLayout = Instance.new("UIListLayout", NotifyHolder)
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifyLayout.Padding = UDim.new(0, 7)

local function Notify(TitleText, SubText, ColorOverride, Duration)
    Duration = Duration or 2.4
    local Accent = ColorOverride or P.Secondary

    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, 0, 0, 56)
    Card.Position = UDim2.fromOffset(280, 0)
    Card.BackgroundColor3 = P.Panel
    Card.BorderSizePixel = 0
    Card.ZIndex = 51
    Card.Parent = NotifyHolder
    Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 12)

    local Stroke = Instance.new("UIStroke", Card)
    Stroke.Color = Accent
    Stroke.Thickness = 1.8

    local GlowBar = Instance.new("Frame")
    GlowBar.Size = UDim2.new(0, 5, 1, -12)
    GlowBar.Position = UDim2.fromOffset(7, 6)
    GlowBar.BackgroundColor3 = Accent
    GlowBar.BorderSizePixel = 0
    GlowBar.ZIndex = 52
    GlowBar.Parent = Card
    Instance.new("UICorner", GlowBar).CornerRadius = UDim.new(1, 0)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -26, 0, 20)
    Title.Position = UDim2.fromOffset(20, 6)
    Title.BackgroundTransparency = 1
    Title.Text = TitleText
    Title.TextColor3 = P.Text
    Title.TextSize = 13
    Title.Font = Enum.Font.GothamBlack
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.ZIndex = 52
    Title.Parent = Card

    local Body = Instance.new("TextLabel")
    Body.Size = UDim2.new(1, -26, 0, 20)
    Body.Position = UDim2.fromOffset(20, 28)
    Body.BackgroundTransparency = 1
    Body.Text = SubText
    Body.TextColor3 = P.Muted
    Body.TextSize = 12
    Body.Font = Enum.Font.GothamMedium
    Body.TextXAlignment = Enum.TextXAlignment.Left
    Body.ZIndex = 52
    Body.Parent = Card

    TweenService:Create(Card, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(0, 0)
    }):Play()

    task.delay(Duration, function()
        if Card and Card.Parent then
            local Out = TweenService:Create(Card, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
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
        if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
            if Dragging and OnTap and not Moved then
                OnTap()
            end
            Dragging = false
        end
    end)
end

-- لوجو Z متوهج متحرك
local function CreateLogoBadge(ParentObj, SizePx, TextSizePx)
    local Badge = Instance.new("Frame")
    Badge.Size = UDim2.fromOffset(SizePx, SizePx)
    Badge.BackgroundColor3 = P.Panel
    Badge.BorderSizePixel = 0
    Badge.Parent = ParentObj
    Instance.new("UICorner", Badge).CornerRadius = UDim.new(1, 0)

    local Stroke = Instance.new("UIStroke", Badge)
    Stroke.Color = P.Secondary
    Stroke.Thickness = 2.2

    local Grad = Instance.new("UIGradient")
    Grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, P.Primary),
        ColorSequenceKeypoint.new(0.5, P.Secondary),
        ColorSequenceKeypoint.new(1, P.Highlight)
    })
    Grad.Parent = Stroke

    local Letter = Instance.new("TextLabel")
    Letter.Size = UDim2.fromScale(1, 1)
    Letter.BackgroundTransparency = 1
    Letter.Text = "Z"
    Letter.TextColor3 = P.Text
    Letter.TextSize = TextSizePx
    Letter.Font = Enum.Font.GothamBlack
    Letter.Parent = Badge

    task.spawn(function()
        while Badge.Parent do
            local T = TweenService:Create(Grad, TweenInfo.new(2.2, Enum.EasingStyle.Linear), { Rotation = Grad.Rotation + 180 })
            T:Play()
            T.Completed:Wait()
        end
    end)

    return Badge, Stroke
end

-- الزر العائم الرئيسي
local Float = Instance.new("TextButton")
Float.Size = UDim2.fromOffset(58, 58)
Float.Position = UDim2.new(0, 18, 0.5, -29)
Float.BackgroundColor3 = P.Panel
Float.Text = ""
Float.Visible = false
Float.ZIndex = 20
Float.Parent = GUI
Instance.new("UICorner", Float).CornerRadius = UDim.new(1, 0)

local FloatLogo, FloatStroke = CreateLogoBadge(Float, 58, 28)
FloatLogo.Position = UDim2.fromScale(0, 0)
FloatLogo.ZIndex = 20

-- شريط HUD عائم للجوال
local HUD = Instance.new("Frame")
HUD.Size = UDim2.fromOffset(230, 48)
HUD.Position = UDim2.new(0.5, -115, 1, -115)
HUD.BackgroundColor3 = P.Panel
HUD.BackgroundTransparency = 0.12
HUD.BorderSizePixel = 0
HUD.Visible = false
HUD.ZIndex = 15
HUD.Parent = GUI
Instance.new("UICorner", HUD).CornerRadius = UDim.new(0, 14)

local HUDStroke = Instance.new("UIStroke", HUD)
HUDStroke.Color = P.Secondary
HUDStroke.Thickness = 1.6

local HUDLayout = Instance.new("UIListLayout", HUD)
HUDLayout.FillDirection = Enum.FillDirection.Horizontal
HUDLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HUDLayout.VerticalAlignment = Enum.VerticalAlignment.Center
HUDLayout.Padding = UDim.new(0, 6)

local function MakeHUDButton(Label, Col, Cb)
    local B = Instance.new("TextButton")
    B.Size = UDim2.fromOffset(50, 34)
    B.BackgroundColor3 = Col
    B.Text = Label
    B.TextColor3 = P.Text
    B.TextSize = 12
    B.Font = Enum.Font.GothamBlack
    B.ZIndex = 16
    B.Parent = HUD
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 9)
    B.Activated:Connect(Cb)
    return B
end

-- النافذة الرئيسية
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(332, 448)
Main.Position = UDim2.new(0.5, -166, 0.5, -224)
Main.BackgroundColor3 = P.Bg
Main.BorderSizePixel = 0
Main.Visible = false
Main.ClipsDescendants = true
Main.ZIndex = 10
Main.Parent = GUI
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 18)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = P.Primary
MainStroke.Thickness = 2.2

local MainGrad = Instance.new("UIGradient")
MainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, P.Primary),
    ColorSequenceKeypoint.new(0.5, P.Secondary),
    ColorSequenceKeypoint.new(1, P.Highlight)
})
MainGrad.Parent = MainStroke

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 54)
Header.BackgroundColor3 = P.Panel
Header.BorderSizePixel = 0
Header.ZIndex = 11
Header.Parent = Main

local MiniLogo = CreateLogoBadge(Header, 36, 18)
MiniLogo.Position = UDim2.fromOffset(10, 9)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -135, 1, 0)
TitleLbl.Position = UDim2.fromOffset(54, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "Zeo سكربت"
TitleLbl.TextColor3 = P.Text
TitleLbl.TextSize = 18
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 12
TitleLbl.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(34, 34)
MinBtn.Position = UDim2.new(1, -82, 0.5, -17)
MinBtn.BackgroundColor3 = P.Card
MinBtn.Text = "—"
MinBtn.TextColor3 = P.Secondary
MinBtn.TextSize = 16
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.ZIndex = 12
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 9)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(34, 34)
CloseBtn.Position = UDim2.new(1, -42, 0.5, -17)
CloseBtn.BackgroundColor3 = Color3.fromRGB(165, 35, 85)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = P.Text
CloseBtn.TextSize = 22
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.ZIndex = 12
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 9)

-- شريط التبويبات مع مؤشر متحرك
local Tabs = Instance.new("ScrollingFrame")
Tabs.Size = UDim2.new(1, -16, 0, 42)
Tabs.Position = UDim2.fromOffset(8, 62)
Tabs.BackgroundColor3 = P.Panel
Tabs.BorderSizePixel = 0
Tabs.ScrollBarThickness = 0
Tabs.ScrollingDirection = Enum.ScrollingDirection.X
Tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
Tabs.CanvasSize = UDim2.new()
Tabs.ZIndex = 11
Tabs.Parent = Main
Instance.new("UICorner", Tabs).CornerRadius = UDim.new(0, 11)

local TabLayout = Instance.new("UIListLayout", Tabs)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Padding = UDim.new(0, 6)

local TabPad = Instance.new("UIPadding", Tabs)
TabPad.PaddingLeft = UDim.new(0, 5)
TabPad.PaddingRight = UDim.new(0, 5)

local Indicator = Instance.new("Frame")
Indicator.Size = UDim2.fromOffset(74, 3)
Indicator.Position = UDim2.fromOffset(13, 102)
Indicator.BackgroundColor3 = P.Secondary
Indicator.BorderSizePixel = 0
Indicator.ZIndex = 13
Indicator.Parent = Main
Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)

-- منطقة المحتوى
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -16, 1, -122)
Content.Position = UDim2.fromOffset(8, 112)
Content.BackgroundColor3 = P.Panel
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = P.Primary
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.ZIndex = 11
Content.Parent = Main
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 14)

local Layout = Instance.new("UIListLayout", Content)
Layout.Padding = UDim.new(0, 8)

local Padding = Instance.new("UIPadding", Content)
Padding.PaddingTop = UDim.new(0, 10)
Padding.PaddingLeft = UDim.new(0, 10)
Padding.PaddingRight = UDim.new(0, 10)
Padding.PaddingBottom = UDim.new(0, 12)

-- أدوات الفيزياء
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
    else
        Notify("NoClip", "تم إيقاف اختراق الجدران", P.Muted)
    end
end

local function StopFly(Silent)
    local WasFlying = State.Flying
    State.Flying = false
    State.Up = false
    State.Down = false

    if RenderBound then
        pcall(function() RunService:UnbindFromRenderStep("ZeoV4Fly") end)
        RenderBound = false
    end
    if DiedConn then DiedConn:Disconnect(); DiedConn = nil end
    if Velocity then Velocity:Destroy(); Velocity = nil end
    if Gyro then Gyro:Destroy(); Gyro = nil end

    if Humanoid and Humanoid.Parent then
        Humanoid.PlatformStand = false
        if OldRotate ~= nil then Humanoid.AutoRotate = OldRotate end
    end
    if WasFlying and not Silent then Notify("الطيران", "تم إيقاف الطيران", P.Highlight) end
end

local function StartFly(Silent)
    local Char = Player.Character
    if not Char then return end
    local Root = Char:FindFirstChild("HumanoidRootPart")
    local Hum = Char:FindFirstChildOfClass("Humanoid")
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
    RunService:BindToRenderStep("ZeoV4Fly", Enum.RenderPriority.Character.Value + 1, function()
        if not State.Flying or not Root.Parent or not Humanoid or Humanoid.Health <= 0 then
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

-- نظام حفظ المواقع والتنقل إليها
local function SaveCurrentLocation(CustomName)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not Root then
        Notify("المواقع", "تعذر التقاط موقعك الحالي", P.Highlight)
        return
    end
    local Name = (CustomName and CustomName ~= "") and CustomName or ("موقع #" .. tostring(#SavedLocations + 1))
    table.insert(SavedLocations, { Name = Name, CFrame = Root.CFrame })
    Notify("تم الحفظ", "حُفظ: " .. Name, P.Secondary)
end

local function TeleportToLocation(Entry)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not Root then return end

    if State.SmoothTP then
        local Info = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local T = TweenService:Create(Root, Info, { CFrame = Entry.CFrame + Vector3.new(0, 2, 0) })
        T:Play()
    else
        Root.CFrame = Entry.CFrame + Vector3.new(0, 2, 0)
    end
    Notify("تنقل", "تم الانتقال إلى " .. Entry.Name, P.Primary)
end

-- أزرار HUD العائمة
MakeHUDButton("FLY", P.Primary, function()
    if State.Flying then StopFly() else StartFly() end
end)
MakeHUDButton("UP", P.Card, function()
    State.Up = not State.Up; State.Down = false
    Notify("الارتفاع", State.Up and "صعود مفعّل" or "إيقاف الصعود")
end)
MakeHUDButton("DOWN", P.Card, function()
    State.Down = not State.Down; State.Up = false
    Notify("الارتفاع", State.Down and "نزول مفعّل" or "إيقاف النزول")
end)
MakeHUDButton("TP", P.Secondary, function()
    if #SavedLocations > 0 then
        TeleportToLocation(SavedLocations[#SavedLocations])
    else
        Notify("المواقع", "احفظ موقعاً أولاً", P.Highlight)
    end
end)

-- بناء عناصر المحتوى
local function ClearContent()
    table.clear(StyleHooks)
    for _, V in ipairs(Content:GetChildren()) do
        if V:IsA("GuiObject") and V ~= Layout and V ~= Padding then
            V:Destroy()
        end
    end
end

local function AddSection(Title)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -4, 0, 28)
    L.BackgroundTransparency = 1
    L.Text = "✦ " .. Title
    L.TextColor3 = P.Secondary
    L.TextSize = 14
    L.Font = Enum.Font.GothamBlack
    L.TextXAlignment = Enum.TextXAlignment.Right
    L.ZIndex = 12
    L.Parent = Content
    table.insert(StyleHooks, function() L.TextColor3 = P.Secondary end)
    return L
end

local function AddButton(Text, AccentCol, Cb)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, -4, 0, 42)
    B.BackgroundColor3 = P.Card
    B.Text = Text
    B.TextColor3 = P.Text
    B.TextSize = 13
    B.Font = Enum.Font.GothamBold
    B.ZIndex = 12
    B.Parent = Content
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 10)
    local S = Instance.new("UIStroke", B)
    S.Color = AccentCol or P.Primary
    S.Thickness = 1.2
    B.Activated:Connect(function()
        TweenService:Create(B, TweenInfo.new(0.12), { BackgroundColor3 = AccentCol or P.Primary }):Play()
        task.delay(0.14, function()
            if B.Parent then
                TweenService:Create(B, TweenInfo.new(0.18), { BackgroundColor3 = P.Card }):Play()
            end
        end)
        Cb()
    end)
    table.insert(StyleHooks, function()
        B.BackgroundColor3 = P.Card
        B.TextColor3 = P.Text
        S.Color = AccentCol or P.Primary
    end)
    return B
end

local function AddPresets(List, OnPick)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -4, 0, 38)
    Row.BackgroundTransparency = 1
    Row.ZIndex = 12
    Row.Parent = Content

    local Grid = Instance.new("UIListLayout", Row)
    Grid.FillDirection = Enum.FillDirection.Horizontal
    Grid.Padding = UDim.new(0, 6)

    local n = #List
    for _, v in ipairs(List) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1 / n, -((n - 1) * 6) / n, 1, 0)
        Btn.BackgroundColor3 = P.Card
        Btn.Text = tostring(v)
        Btn.TextColor3 = P.Secondary
        Btn.TextSize = 13
        Btn.Font = Enum.Font.GothamBlack
        Btn.ZIndex = 12
        Btn.Parent = Row
        Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 9)
        Btn.Activated:Connect(function() OnPick(v) end)
        table.insert(StyleHooks, function()
            Btn.BackgroundColor3 = P.Card
            Btn.TextColor3 = P.Secondary
        end)
    end
end

local function AddSlider(Prefix, MinV, MaxV, InitV, OnChange)
    local Holder = Instance.new("Frame")
    Holder.Size = UDim2.new(1, -4, 0, 54)
    Holder.BackgroundColor3 = P.Card
    Holder.ZIndex = 12
    Holder.Parent = Content
    Instance.new("UICorner", Holder).CornerRadius = UDim.new(0, 10)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -16, 0, 22)
    Lbl.Position = UDim2.fromOffset(8, 3)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = Prefix .. ": " .. InitV
    Lbl.TextColor3 = P.Text
    Lbl.TextSize = 12
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.ZIndex = 13
    Lbl.Parent = Holder

    local Track = Instance.new("Frame")
    Track.Size = UDim2.new(1, -16, 0, 9)
    Track.Position = UDim2.fromOffset(8, 34)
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
        if Inp.UserInputType == Enum.UserInputType.Touch or Inp.UserInputType == Enum.UserInputType.MouseButton1 then
            Drag = false
        end
    end)
end

-- الصفحات المتحركة
local function AnimateContentIn()
    Content.CanvasPosition = Vector2.zero
    for i, Child in ipairs(Content:GetChildren()) do
        if Child:IsA("GuiObject") and Child ~= Layout and Child ~= Padding then
            local Orig = Child.Position
            Child.Position = UDim2.new(Orig.X.Scale, Orig.X.Offset + 18, Orig.Y.Scale, Orig.Y.Offset)
            TweenService:Create(Child, TweenInfo.new(0.18 + math.min(i * 0.025, 0.2), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = Orig
            }):Play()
        end
    end
end

local function PageFly()
    ClearContent()
    AddSection("نظام الطيران")
    local Status = AddSection("الحالة: " .. (State.Flying and "شغال" or "متوقف"))

    AddButton("تشغيل / إيقاف الطيران", P.Secondary, function()
        if State.Flying then StopFly() else StartFly() end
        Status.Text = "✦ الحالة: " .. (State.Flying and "شغال" or "متوقف")
    end)

    AddSlider("سرعة الطيران", 10, 250, State.Speed, function(v) State.Speed = v end)
    AddPresets({30, 65, 120, 200}, function(v)
        State.Speed = v
        Notify("السرعة", "تم ضبط السرعة على " .. v, P.Secondary)
        PageFly()
    end)

    AddButton("وضع الكاميرا 3D: " .. (State.Camera3D and "مفعّل" or "أفقي"), P.Primary, function()
        State.Camera3D = not State.Camera3D
        PageFly()
    end)

    AddButton("إعادة الطيران بعد الموت: " .. (State.AutoReFly and "نعم" or "لا"), P.Highlight, function()
        State.AutoReFly = not State.AutoReFly
        PageFly()
    end)
    AnimateContentIn()
end

local function PageLocations()
    ClearContent()
    AddSection("حفظ المواقع والتنقل")

    AddButton("حفظ موقعي الحالي", P.Secondary, function()
        SaveCurrentLocation()
        PageLocations()
    end)

    AddButton("نمط التنقل: " .. (State.SmoothTP and "سلس (Tween)" or "فوري"), P.Primary, function()
        State.SmoothTP = not State.SmoothTP
        PageLocations()
    end)

    if #SavedLocations == 0 then
        AddSection("لا توجد مواقع محفوظة بعد")
    else
        for idx, Entry in ipairs(SavedLocations) do
            local Row = Instance.new("Frame")
            Row.Size = UDim2.new(1, -4, 0, 42)
            Row.BackgroundColor3 = P.Card
            Row.ZIndex = 12
            Row.Parent = Content
            Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 10)

            local GoBtn = Instance.new("TextButton")
            GoBtn.Size = UDim2.new(1, -56, 1, 0)
            GoBtn.BackgroundTransparency = 1
            GoBtn.Text = "↳ " .. Entry.Name
            GoBtn.TextColor3 = P.Text
            GoBtn.TextSize = 13
            GoBtn.Font = Enum.Font.GothamBold
            GoBtn.TextXAlignment = Enum.TextXAlignment.Left
            GoBtn.ZIndex = 13
            GoBtn.Parent = Row
            GoBtn.Activated:Connect(function() TeleportToLocation(Entry) end)

            local DelBtn = Instance.new("TextButton")
            DelBtn.Size = UDim2.fromOffset(44, 30)
            DelBtn.Position = UDim2.new(1, -50, 0.5, -15)
            DelBtn.BackgroundColor3 = Color3.fromRGB(165, 35, 85)
            DelBtn.Text = "حذف"
            DelBtn.TextColor3 = P.Text
            DelBtn.TextSize = 11
            DelBtn.Font = Enum.Font.GothamBlack
            DelBtn.ZIndex = 13
            DelBtn.Parent = Row
            Instance.new("UICorner", DelBtn).CornerRadius = UDim.new(0, 8)
            DelBtn.Activated:Connect(function()
                table.remove(SavedLocations, idx)
                PageLocations()
            end)
        end
    end
    AnimateContentIn()
end

local function PagePlayer()
    ClearContent()
    AddSection("الشخصية")
    AddSlider("سرعة المشي", 16, 120, State.WalkSpeed, function(v)
        State.WalkSpeed = v
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then H.WalkSpeed = v end
    end)
    AddSlider("قوة القفز", 50, 180, State.JumpPower, function(v)
        State.JumpPower = v
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then H.UseJumpPower = true; H.JumpPower = v end
    end)
    AddButton("NoClip: " .. (State.NoClip and "مفعّل" or "متوقف"), P.Secondary, function()
        SetNoClip(not State.NoClip)
        PagePlayer()
    end)
    AnimateContentIn()
end

local function ApplyPalette(Name)
    if not Palettes[Name] then return end
    CurrentPaletteName = Name
    P = Palettes[Name]

    Main.BackgroundColor3 = P.Bg
    Header.BackgroundColor3 = P.Panel
    Tabs.BackgroundColor3 = P.Panel
    Content.BackgroundColor3 = P.Panel
    Content.ScrollBarImageColor3 = P.Primary
    Indicator.BackgroundColor3 = P.Secondary
    HUD.BackgroundColor3 = P.Panel
    HUDStroke.Color = P.Secondary
    MainGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, P.Primary),
        ColorSequenceKeypoint.new(0.5, P.Secondary),
        ColorSequenceKeypoint.new(1, P.Highlight)
    })
    for _, Fn in ipairs(StyleHooks) do pcall(Fn) end
end

local function PageStyle()
    ClearContent()
    AddSection("ألوان مشعة وواجهة")
    AddButton("شريط HUD العائم: " .. (State.ShowHUD and "ظاهر" or "مخفي"), P.Secondary, function()
        State.ShowHUD = not State.ShowHUD
        HUD.Visible = State.ShowHUD
        PageStyle()
    end)
    AddPresets({"NeonViolet", "PlasmaCyan", "SolarPink"}, function(Name)
        ApplyPalette(Name)
        Notify("الثيم", "تم التفعيل: " .. Name, P.Secondary)
        PageStyle()
    end)
    AnimateContentIn()
end

-- إنشاء التبويبات
local TabButtons = {}
local function AddTab(Label, PageFn)
    local B = Instance.new("TextButton")
    B.Size = UDim2.fromOffset(78, 32)
    B.BackgroundColor3 = P.Card
    B.Text = Label
    B.TextColor3 = P.Text
    B.TextSize = 12
    B.Font = Enum.Font.GothamBlack
    B.ZIndex = 12
    B.Parent = Tabs
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    table.insert(TabButtons, B)
    table.insert(StyleHooks, function() B.BackgroundColor3 = P.Card; B.TextColor3 = P.Text end)

    B.Activated:Connect(function()
        local TargetX = B.AbsolutePosition.X - Main.AbsolutePosition.X + 2
        TweenService:Create(Indicator, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
            Position = UDim2.fromOffset(TargetX, 102),
            Size = UDim2.fromOffset(B.AbsoluteSize.X - 4, 3)
        }):Play()
        PageFn()
    end)
end

AddTab("الطيران", PageFly)
AddTab("المواقع", PageLocations)
AddTab("الشخصية", PagePlayer)
AddTab("الألوان", PageStyle)
PageFly()

-- السحب والتحكم
MakeDraggable(Float, Float, function()
    Main.Visible = not Main.Visible
end)
MakeDraggable(Main, Header)
MakeDraggable(HUD, HUD)

MinBtn.Activated:Connect(function()
    State.Minimized = not State.Minimized
    Tabs.Visible = not State.Minimized
    Indicator.Visible = not State.Minimized
    Content.Visible = not State.Minimized
    TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
        Size = State.Minimized and UDim2.fromOffset(332, 54) or UDim2.fromOffset(332, 448)
    }):Play()
end)

CloseBtn.Activated:Connect(function()
    Main.Visible = false
end)

Player.CharacterAdded:Connect(function(Char)
    StopFly(true)
    local Hum = Char:WaitForChild("Humanoid", 5)
    if Hum then
        Hum.WalkSpeed = State.WalkSpeed
        Hum.UseJumpPower = true
        Hum.JumpPower = State.JumpPower
    end
    if State.AutoReFly then
        task.wait(0.6)
        StartFly(true)
        Notify("Auto-ReFly", "تمت استعادة الطيران", P.Secondary)
    end
end)

-- الواجهة الترحيبية المتحركة ثم التشغيل
local Splash = Instance.new("Frame")
Splash.Size = UDim2.fromScale(1, 1)
Splash.BackgroundColor3 = P.Bg
Splash.BorderSizePixel = 0
Splash.ZIndex = 100
Splash.Parent = GUI

local SplashCard = Instance.new("Frame")
SplashCard.Size = UDim2.fromOffset(270, 210)
SplashCard.Position = UDim2.new(0.5, -135, 0.5, -105)
SplashCard.BackgroundColor3 = P.Panel
SplashCard.BorderSizePixel = 0
SplashCard.ZIndex = 101
SplashCard.Parent = Splash
Instance.new("UICorner", SplashCard).CornerRadius = UDim.new(0, 22)

local SplashStroke = Instance.new("UIStroke", SplashCard)
SplashStroke.Color = P.Secondary
SplashStroke.Thickness = 2.4

local SplashLogo = CreateLogoBadge(SplashCard, 78, 38)
SplashLogo.Position = UDim2.new(0.5, -39, 0, 22)

local SplashTitle = Instance.new("TextLabel")
SplashTitle.Size = UDim2.new(1, -20, 0, 34)
SplashTitle.Position = UDim2.fromOffset(10, 110)
SplashTitle.BackgroundTransparency = 1
SplashTitle.Text = "Zeo سكربت"
SplashTitle.TextColor3 = P.Text
SplashTitle.TextSize = 24
SplashTitle.Font = Enum.Font.GothamBlack
SplashTitle.ZIndex = 102
SplashTitle.Parent = SplashCard

local BarBG = Instance.new("Frame")
BarBG.Size = UDim2.new(1, -44, 0, 8)
BarBG.Position = UDim2.new(0, 22, 1, -34)
BarBG.BackgroundColor3 = P.Bg
BarBG.BorderSizePixel = 0
BarBG.ZIndex = 102
BarBG.Parent = SplashCard
Instance.new("UICorner", BarBG).CornerRadius = UDim.new(1, 0)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = P.Secondary
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 103
BarFill.Parent = BarBG
Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

task.spawn(function()
    TweenService:Create(BarFill, TweenInfo.new(1.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.fromScale(1, 1)
    }):Play()
    task.wait(1.55)

    local Fade = TweenService:Create(Splash, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {
        BackgroundTransparency = 1
    })
    TweenService:Create(SplashCard, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {
        Position = UDim2.new(0.5, -135, 0.42, -105)
    }):Play()
    Fade:Play()
    Fade.Completed:Wait()
    Splash:Destroy()

    Float.Visible = true
    HUD.Visible = State.ShowHUD
    Main.Visible = true
    Notify("Zeo سكربت", "أهلاً بك — الواجهة جاهزة", P.Secondary)
end)

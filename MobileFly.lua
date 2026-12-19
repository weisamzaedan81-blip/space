--==================================================
--                 ZEO V3
--              NEBULA EDITION
--              Creator: Zeo
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

-- إعدادات التصميم
local Theme = {
    Background = Color3.fromRGB(13, 11, 20),
    Panel = Color3.fromRGB(27, 20, 39),
    Element = Color3.fromRGB(43, 31, 59),
    Accent = Color3.fromRGB(164, 80, 255),
    Light = Color3.fromRGB(205, 145, 255),
    Cyan = Color3.fromRGB(75, 220, 235),
    Text = Color3.fromRGB(250, 245, 255),
    SubText = Color3.fromRGB(170, 155, 190)
}

-- تنظيف النسخة القديمة
local Parent = Player:WaitForChild("PlayerGui")
if typeof(gethui) == "function" then
    local success, result = pcall(gethui)
    if success and result then
        Parent = result
    end
end

local Old = Parent:FindFirstChild("ZeoNebula")
if Old then Old:Destroy() end

-- المتغيرات
local Flying = false
local RenderBound = false
local Speed = 60
local Up = false
local Down = false
local Velocity, Gyro, Humanoid
local OldRotate
local DiedConn

-- إنشاء الواجهة
local GUI = Instance.new("ScreenGui")
GUI.Name = "ZeoNebula"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 999
GUI.Parent = Parent

-- حاوية الإشعارات الصغيرة
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Name = "NotifyHolder"
NotifyHolder.Size = UDim2.fromOffset(230, 220)
NotifyHolder.Position = UDim2.new(1, -242, 0, 16)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.Parent = GUI

local NotifyLayout = Instance.new("UIListLayout", NotifyHolder)
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifyLayout.Padding = UDim.new(0, 6)

local function Notify(TitleText, BodyText, Duration)
    Duration = Duration or 2.2

    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, 0, 0, 52)
    Card.Position = UDim2.fromOffset(260, 0)
    Card.BackgroundColor3 = Theme.Panel
    Card.BorderSizePixel = 0
    Card.Parent = NotifyHolder

    Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 10)

    local Stroke = Instance.new("UIStroke", Card)
    Stroke.Color = Theme.Accent
    Stroke.Thickness = 1.5

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(0, 4, 1, -10)
    Bar.Position = UDim2.fromOffset(6, 5)
    Bar.BackgroundColor3 = Theme.Cyan
    Bar.BorderSizePixel = 0
    Bar.Parent = Card
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -22, 0, 20)
    Title.Position = UDim2.fromOffset(16, 5)
    Title.BackgroundTransparency = 1
    Title.Text = TitleText
    Title.TextColor3 = Theme.Text
    Title.TextSize = 13
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Card

    local Body = Instance.new("TextLabel")
    Body.Size = UDim2.new(1, -22, 0, 20)
    Body.Position = UDim2.fromOffset(16, 25)
    Body.BackgroundTransparency = 1
    Body.Text = BodyText
    Body.TextColor3 = Theme.SubText
    Body.TextSize = 12
    Body.Font = Enum.Font.Gotham
    Body.TextXAlignment = Enum.TextXAlignment.Left
    Body.Parent = Card

    TweenService:Create(
        Card,
        TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Position = UDim2.fromOffset(0, 0) }
    ):Play()

    task.delay(Duration, function()
        if Card and Card.Parent then
            local OutTween = TweenService:Create(
                Card,
                TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Position = UDim2.fromOffset(260, 0), BackgroundTransparency = 1 }
            )
            OutTween:Play()
            OutTween.Completed:Wait()
            Card:Destroy()
        end
    end)
end

-- الزر العائم
local Float = Instance.new("TextButton")
Float.Name = "ZeoButton"
Float.Size = UDim2.fromOffset(55, 55)
Float.Position = UDim2.new(0, 20, 0.5, -25)
Float.BackgroundColor3 = Theme.Accent
Float.Text = "Z"
Float.TextColor3 = Theme.Text
Float.TextSize = 26
Float.Font = Enum.Font.GothamBold
Float.Parent = GUI

Instance.new("UICorner", Float).CornerRadius = UDim.new(1, 0)

local FloatGradient = Instance.new("UIGradient")
FloatGradient.Color = ColorSequence.new(Theme.Light, Theme.Accent)
FloatGradient.Rotation = 45
FloatGradient.Parent = Float

-- النافذة
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(310, 390)
Main.Position = UDim2.new(0.5, -155, 0.5, -195)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.Visible = false
Main.ClipsDescendants = true
Main.Parent = GUI

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)

local Border = Instance.new("UIStroke", Main)
Border.Color = Theme.Accent
Border.Thickness = 2

local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 19, 55)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 20, 29))
})
Gradient.Rotation = 35
Gradient.Parent = Main

-- العنوان
local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, -90, 0, 48)
Header.Position = UDim2.fromOffset(12, 0)
Header.BackgroundTransparency = 1
Header.Text = "ZEO  |  NEBULA"
Header.TextColor3 = Theme.Text
Header.TextSize = 19
Header.Font = Enum.Font.GothamBold
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Parent = Main

-- زر الإغلاق
local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(35, 34)
Close.Position = UDim2.new(1, -43, 0, 7)
Close.BackgroundColor3 = Color3.fromRGB(100, 35, 60)
Close.Text = "×"
Close.TextColor3 = Theme.Text
Close.TextSize = 24
Close.Parent = Main
Instance.new("UICorner", Close)

-- شريط التبويبات
local Tabs = Instance.new("ScrollingFrame")
Tabs.Size = UDim2.new(1, -12, 0, 42)
Tabs.Position = UDim2.fromOffset(6, 50)
Tabs.BackgroundTransparency = 1
Tabs.ScrollBarThickness = 0
Tabs.ScrollingDirection = Enum.ScrollingDirection.X
Tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
Tabs.CanvasSize = UDim2.new()
Tabs.Parent = Main

local TabLayout = Instance.new("UIListLayout", Tabs)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)

-- منطقة المحتوى
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -12, 1, -120)
Content.Position = UDim2.fromOffset(6, 98)
Content.BackgroundColor3 = Theme.Panel
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Theme.Accent
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.Parent = Main

Instance.new("UICorner", Content)

local Layout = Instance.new("UIListLayout", Content)
Layout.Padding = UDim.new(0, 7)

local Padding = Instance.new("UIPadding", Content)
Padding.PaddingTop = UDim.new(0, 8)
Padding.PaddingLeft = UDim.new(0, 8)
Padding.PaddingRight = UDim.new(0, 8)

-- عناصر الواجهة
local function AddButton(Name, Callback)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, -4, 0, 42)
    B.BackgroundColor3 = Theme.Element
    B.Text = Name
    B.TextColor3 = Theme.Text
    B.TextSize = 14
    B.Font = Enum.Font.GothamBold
    B.Parent = Content

    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 9)

    local S = Instance.new("UIStroke", B)
    S.Color = Theme.Accent
    S.Transparency = 0.8

    B.Activated:Connect(Callback)
    return B
end

local function AddLabel(Name)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -4, 0, 30)
    L.BackgroundTransparency = 1
    L.Text = Name
    L.TextColor3 = Theme.Light
    L.TextSize = 14
    L.Font = Enum.Font.GothamBold
    L.Parent = Content
    return L
end

local function AddPresetRow(Presets, OnSelect)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -4, 0, 38)
    Row.BackgroundTransparency = 1
    Row.Parent = Content

    local Grid = Instance.new("UIListLayout", Row)
    Grid.FillDirection = Enum.FillDirection.Horizontal
    Grid.Padding = UDim.new(0, 6)

    local Count = #Presets
    local WidthScale = 1 / Count

    for _, Val in ipairs(Presets) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(WidthScale, -((Count - 1) * 6) / Count, 1, 0)
        Btn.BackgroundColor3 = Theme.Element
        Btn.Text = tostring(Val)
        Btn.TextColor3 = Theme.Cyan
        Btn.TextSize = 13
        Btn.Font = Enum.Font.GothamBold
        Btn.Parent = Row

        Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
        local Stroke = Instance.new("UIStroke", Btn)
        Stroke.Color = Theme.Accent
        Stroke.Transparency = 0.7

        Btn.Activated:Connect(function()
            OnSelect(Val)
        end)
    end
end

local function Clear()
    for _, V in ipairs(Content:GetChildren()) do
        if V:IsA("GuiObject") and V ~= Layout and V ~= Padding then
            V:Destroy()
        end
    end
end

-- إيقاف الطيران
local function StopFly()
    local WasFlying = Flying
    Flying = false
    Up = false
    Down = false

    if RenderBound then
        pcall(function()
            RunService:UnbindFromRenderStep("ZeoMovement")
        end)
        RenderBound = false
    end

    if DiedConn then
        DiedConn:Disconnect()
        DiedConn = nil
    end

    if Velocity then
        Velocity:Destroy()
        Velocity = nil
    end

    if Gyro then
        Gyro:Destroy()
        Gyro = nil
    end

    if Humanoid and Humanoid.Parent then
        Humanoid.PlatformStand = false
        if OldRotate ~= nil then
            Humanoid.AutoRotate = OldRotate
        end
    end

    if WasFlying then
        Notify("الطيران", "تم إيقاف الطيران")
    end
end

-- تشغيل الطيران
local function StartFly()
    local Character = Player.Character
    if not Character then
        Notify("تنبيه", "الشخصية غير موجودة حالياً")
        return
    end

    local Root = Character:FindFirstChild("HumanoidRootPart")
    local Hum = Character:FindFirstChildOfClass("Humanoid")
    if not Root or not Hum then return end

    StopFly()

    Humanoid = Hum
    OldRotate = Humanoid.AutoRotate
    Flying = true

    Humanoid.PlatformStand = true
    Humanoid.AutoRotate = false

    DiedConn = Humanoid.Died:Connect(function()
        StopFly()
    end)

    Velocity = Instance.new("BodyVelocity")
    Velocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    Velocity.Velocity = Vector3.zero
    Velocity.Parent = Root

    Gyro = Instance.new("BodyGyro")
    Gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    Gyro.P = 3000
    Gyro.CFrame = Root.CFrame
    Gyro.Parent = Root

    RenderBound = true
    RunService:BindToRenderStep(
        "ZeoMovement",
        Enum.RenderPriority.Character.Value + 1,
        function()
            if not Flying or not Root.Parent or not Humanoid or Humanoid.Health <= 0 then
                StopFly()
                return
            end

            local Camera = workspace.CurrentCamera
            local Move = Humanoid.MoveDirection
            local Vertical = (Up and 1 or 0) - (Down and 1 or 0)

            if Velocity then
                Velocity.Velocity = Move * Speed + Vector3.new(0, Vertical * Speed, 0)
            end

            if Gyro and Camera then
                local Look = Camera.CFrame.LookVector
                local Flat = Vector3.new(Look.X, 0, Look.Z)
                if Flat.Magnitude > 1e-3 then
                    Gyro.CFrame = CFrame.lookAt(Root.Position, Root.Position + Flat.Unit)
                end
            end
        end
    )

    Notify("الطيران", "تم تشغيل الطيران بسرعة " .. Speed)
end

-- الصفحات
local function Home()
    Clear()
    AddLabel("✦ نظام الطيران")

    local StatusLabel = AddLabel("الحالة: " .. (Flying and "شغال" or "متوقف"))
    local SpeedLabel = AddLabel("السرعة الحالية: " .. Speed)

    local function SetSpeed(NewSpeed)
        Speed = math.clamp(NewSpeed, 10, 200)
        SpeedLabel.Text = "السرعة الحالية: " .. Speed
        Notify("السرعة", "تم ضبط السرعة على " .. Speed)
    end

    AddButton("تشغيل / إيقاف الطيران", function()
        if Flying then
            StopFly()
        else
            StartFly()
        end
        StatusLabel.Text = "الحالة: " .. (Flying and "شغال" or "متوقف")
    end)

    AddLabel("سرعات جاهزة")
    AddPresetRow({30, 60, 120, 200}, SetSpeed)

    AddButton("زيادة السرعة +10", function()
        SetSpeed(Speed + 10)
    end)

    AddButton("تقليل السرعة -10", function()
        SetSpeed(Speed - 10)
    end)

    AddButton("صعود", function()
        Up = not Up
        Down = false
        Notify("الارتفاع", Up and "الصعود مفعّل" or "تم إيقاف الصعود")
    end)

    AddButton("نزول", function()
        Down = not Down
        Up = false
        Notify("الارتفاع", Down and "النزول مفعّل" or "تم إيقاف النزول")
    end)

    AddButton("إيقاف جميع حركات الطيران", function()
        StopFly()
        StatusLabel.Text = "الحالة: متوقف"
    end)
end

local function CharacterPage()
    Clear()
    AddLabel("✦ إعدادات الشخصية")

    AddButton("زيادة سرعة المشي", function()
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then
            H.WalkSpeed = math.min(H.WalkSpeed + 5, 100)
            Notify("المشي", "السرعة: " .. H.WalkSpeed)
        end
    end)

    AddButton("تقليل سرعة المشي", function()
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then
            H.WalkSpeed = math.max(H.WalkSpeed - 5, 5)
            Notify("المشي", "السرعة: " .. H.WalkSpeed)
        end
    end)

    AddButton("إعادة السرعة الطبيعية", function()
        local H = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if H then
            H.WalkSpeed = 16
            Notify("المشي", "تمت الإعادة إلى 16")
        end
    end)

    AddButton("إيقاف الطيران", StopFly)
end

local function Settings()
    Clear()
    AddLabel("✦ إعدادات الواجهة")

    AddButton("تكبير الواجهة", function()
        Main.Size = UDim2.fromOffset(340, 420)
        Notify("الواجهة", "تم تكبير النافذة")
    end)

    AddButton("تصغير الواجهة", function()
        Main.Size = UDim2.fromOffset(280, 340)
        Notify("الواجهة", "تم تصغير النافذة")
    end)

    AddButton("الحجم الطبيعي", function()
        Main.Size = UDim2.fromOffset(310, 390)
        Notify("الواجهة", "تمت إعادة الحجم الطبيعي")
    end)

    AddButton("إخفاء القائمة", function()
        Main.Visible = false
    end)

    AddLabel("ZEO NEBULA V3")
    AddLabel("تصميم خاص - المطور Zeo")
end

-- التبويبات
local function NewTab(Name, Callback)
    local B = Instance.new("TextButton")
    B.Size = UDim2.fromOffset(92, 36)
    B.BackgroundColor3 = Theme.Element
    B.Text = Name
    B.TextColor3 = Theme.Text
    B.TextSize = 12
    B.Font = Enum.Font.GothamBold
    B.Parent = Tabs

    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    B.Activated:Connect(Callback)
end

NewTab("الرئيسية", Home)
NewTab("الشخصية", CharacterPage)
NewTab("الإعدادات", Settings)

Home()

-- سحب النافذة والزر مع حماية اللمس
local function MakeDraggable(Object, Handle, IsToggleButton)
    local Dragging = false
    local Moved = false
    local StartInput
    local StartPosition

    Handle.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.Touch
        or Input.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = true
            Moved = false
            StartInput = Input.Position
            StartPosition = Object.Position
        end
    end)

    UIS.InputChanged:Connect(function(Input)
        if Dragging and (
            Input.UserInputType == Enum.UserInputType.Touch
            or Input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local Delta = Input.Position - StartInput
            if Delta.Magnitude > 8 then
                Moved = true
            end
            Object.Position = UDim2.new(
                StartPosition.X.Scale,
                StartPosition.X.Offset + Delta.X,
                StartPosition.Y.Scale,
                StartPosition.Y.Offset + Delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.Touch
        or Input.UserInputType == Enum.UserInputType.MouseButton1 then
            if Dragging and IsToggleButton and not Moved then
                Main.Visible = not Main.Visible
            end
            Dragging = false
        end
    end)
end

MakeDraggable(Main, Header, false)
MakeDraggable(Float, Float, true)

Close.Activated:Connect(function()
    Main.Visible = false
end)

-- إعادة ضبط عند الموت
Player.CharacterAdded:Connect(function()
    StopFly()
end)

Notify("ZEO V3 NEBULA", "تم تحميل السكربت بنجاح")
print("ZEO V3 NEBULA LOADED")

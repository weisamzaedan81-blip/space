
--====================================
-- ZEO | MOBILE FLY
-- المطور: Zeo
-- المكتبة: Kavo UI
--====================================

local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"
))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

-- الوان الواجهة
local Colors = {
    SchemeColor = Color3.fromRGB(155, 75, 255),
    Background = Color3.fromRGB(18, 15, 25),
    Header = Color3.fromRGB(35, 20, 55),
    TextColor = Color3.fromRGB(255, 255, 255),
    ElementColor = Color3.fromRGB(45, 30, 65)
}

local Window = Library.CreateLib("Zeo", Colors)

-- المتغيرات
local Flying = false
local Up = false
local Down = false
local Speed = 60

local Velocity, Gyro, Humanoid
local OldAutoRotate

-- ايقاف الطيران
local function StopFly()
    Flying = false
    RunService:UnbindFromRenderStep("ZeoFly")

    if Velocity then
        Velocity:Destroy()
        Velocity = nil
    end

    if Gyro then
        Gyro:Destroy()
        Gyro = nil
    end

    if Humanoid then
        Humanoid.PlatformStand = false
        Humanoid.AutoRotate = OldAutoRotate
    end
end

-- تشغيل الطيران
local function StartFly()
    local Character = Player.Character
    if not Character then return end

    local Root = Character:FindFirstChild("HumanoidRootPart")
    Humanoid = Character:FindFirstChildOfClass("Humanoid")

    if not Root or not Humanoid then return end

    OldAutoRotate = Humanoid.AutoRotate
    Flying = true

    Humanoid.PlatformStand = true
    Humanoid.AutoRotate = false

    Velocity = Instance.new("BodyVelocity")
    Velocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    Velocity.Parent = Root

    Gyro = Instance.new("BodyGyro")
    Gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    Gyro.Parent = Root

    RunService:BindToRenderStep(
        "ZeoFly",
        Enum.RenderPriority.Character.Value + 1,
        function()
            if not Flying or not Root.Parent then
                StopFly()
                return
            end

            local Camera = workspace.CurrentCamera
            local Move = Humanoid.MoveDirection

            local Vertical = (Up and 1 or 0)
                - (Down and 1 or 0)

            Velocity.Velocity =
                Move * Speed + Vector3.new(0, Vertical * Speed, 0)

            Gyro.CFrame = Camera.CFrame
        end
    )
end

-- التبويب الرئيسي
local Main = Window:NewTab("الرئيسية")
local Flight = Main:NewSection("نظام الطيران")

Flight:NewLabel("مرحباً بك في سكربت Zeo")

Flight:NewToggle("تشغيل الطيران", "تشغيل وإيقاف", function(State)
    if State then
        StartFly()
    else
        StopFly()
    end
end)

Flight:NewSlider("سرعة الطيران", "تحكم بالسرعة", 200, 10, function(Value)
    Speed = Value
end)

Flight:NewToggle("الصعود المستمر", "رفع الشخصية", function(State)
    Up = State
end)

Flight:NewToggle("النزول المستمر", "خفض الشخصية", function(State)
    Down = State
end)

Flight:NewButton("إيقاف الطيران", "إيقاف الحركة الجوية", function()
    StopFly()
    Up = false
    Down = false
end)

-- تبويب الشخصية
local CharacterTab = Window:NewTab("الشخصية")
local CharacterSection = CharacterTab:NewSection("إعدادات الشخصية")

CharacterSection:NewButton("إعادة الشخصية", "إعادة الظهور", function()
    StopFly()
    Player.Character:BreakJoints()
end)

CharacterSection:NewSlider("سرعة المشي", "سرعة الشخصية", 100, 16, function(Value)
    local Character = Player.Character
    local Hum = Character and Character:FindFirstChildOfClass("Humanoid")

    if Hum then
        Hum.WalkSpeed = Value
    end
end)

-- تبويب المعلومات
local Info = Window:NewTab("المعلومات")
local InfoSection = Info:NewSection("حول السكربت")

InfoSection:NewLabel("اسم السكربت: Zeo")
InfoSection:NewLabel("الإصدار: 1.0")
InfoSection:NewLabel("المطور: Zeo")
InfoSection:NewLabel("الواجهة: Kavo UI")
InfoSection:NewLabel("التصميم: بنفسجي وأسود")

-- تنظيف عند الموت
Player.CharacterAdded:Connect(function()
    StopFly()
    Up = false
    Down = false
end)

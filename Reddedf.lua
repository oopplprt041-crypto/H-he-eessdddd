-- LocalScript (StarterGui)

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local localPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")

-- กันซ้ำ
if localPlayer.PlayerGui:FindFirstChild("DayLightGUI") then
    localPlayer.PlayerGui:FindFirstChild("DayLightGUI"):Destroy()
end

-- GUI หลัก
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DayLightGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = localPlayer:WaitForChild("PlayerGui")

-- กรอบเล็กๆ ที่ลากได้
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 120, 0, 40)
frame.Position = UDim2.new(0, 20, 0, 200)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Active = true
frame.Draggable = true -- ✅ ทำให้ลากได้ (PC + มือถือใหม่ๆ จะใช้ Active + Input ด้านล่างแทน)
frame.Parent = screenGui

local cornerFrame = Instance.new("UICorner")
cornerFrame.CornerRadius = UDim.new(0, 8)
cornerFrame.Parent = frame

-- ปุ่ม
local button = Instance.new("TextButton")
button.Size = UDim2.new(1, -6, 1, -6)
button.Position = UDim2.new(0, 3, 0, 3)
button.Text = "วานลิต กลางคืน"
button.TextScaled = true
button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Parent = frame

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = button

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(0, 200, 255)
stroke.Parent = button

-- โหมด
local isDay = false
local oldSettings = {
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    FogColor = Lighting.FogColor
}

-- ฟังก์ชันเปิด–ปิด
button.MouseButton1Click:Connect(function()
    if not isDay then
        -- เปิดกลางวัน + ลบหมอก
        Lighting.Brightness = 2.5
        Lighting.Ambient = Color3.fromRGB(180, 180, 180)
        Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.FogStart = 0
        Lighting.FogColor = Color3.fromRGB(255, 255, 255)

        button.Text = "วานลิต กลางวัน"
        stroke.Color = Color3.fromRGB(255, 200, 0)
        isDay = true
    else
        -- คืนค่ากลางคืน + หมอกเดิม
        Lighting.Brightness = oldSettings.Brightness
        Lighting.Ambient = oldSettings.Ambient
        Lighting.OutdoorAmbient = oldSettings.OutdoorAmbient
        Lighting.ClockTime = oldSettings.ClockTime
        Lighting.FogEnd = oldSettings.FogEnd
        Lighting.FogStart = oldSettings.FogStart
        Lighting.FogColor = oldSettings.FogColor

        button.Text = "วานลิต กลางคืน"
        stroke.Color = Color3.fromRGB(0, 200, 255)
        isDay = false
    end
end)

-- 🟢 ทำให้ลากได้ (มือถือก็ใช้ได้)
local dragging = false
local dragInput, dragStart, startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

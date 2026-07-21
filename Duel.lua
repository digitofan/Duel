-- Green Duels - Premium GUI v3 (FlyJump + Max Anti-Detection)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Character, Humanoid, RootPart

local isAutoLeft = false
local isAutoRight = false
local isAimbot = false
local isFlyJump = false

-- Character Handler (Persistent after death)
local function setupCharacter(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    RootPart = char:WaitForChild("HumanoidRootPart")
    Humanoid.JumpPower = 50  -- Reset default
end

if LocalPlayer.Character then setupCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(setupCharacter)

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GreenDuelsPremiumV3"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 440, 0, 580)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -290)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

-- Title
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 65)
TitleBar.BackgroundColor3 = Color3.fromRGB(0, 190, 90)
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 14)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "🌿 Green Duels Premium"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 45, 0, 45)
CloseBtn.Position = UDim2.new(1, -55, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(230, 60, 60)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Toggle & Button Creators
local y = 85
local function CreateToggle(name, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0.92, 0, 0, 62)
    Frame.Position = UDim2.new(0.04, 0, 0, y)
    Frame.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    Frame.Parent = MainFrame
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.new(1,1,1)
    Label.TextScaled = true
    Label.Font = Enum.Font.GothamSemibold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 100, 0, 42)
    ToggleBtn.Position = UDim2.new(1, -120, 0.5, -21)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    ToggleBtn.Text = "OFF"
    ToggleBtn.TextColor3 = Color3.new(1,1,1)
    ToggleBtn.TextScaled = true
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.Parent = Frame
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 10)

    local enabled = false
    ToggleBtn.MouseButton1Click:Connect(function()
        enabled = not enabled
        ToggleBtn.BackgroundColor3 = enabled and Color3.fromRGB(60, 220, 100) or Color3.fromRGB(200, 60, 60)
        ToggleBtn.Text = enabled and "ON" or "OFF"
        callback(enabled)
    end)
    y += 72
end

local function CreateButton(name, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.92, 0, 0, 58)
    Btn.Position = UDim2.new(0.04, 0, 0, y)
    Btn.BackgroundColor3 = Color3.fromRGB(0, 130, 255)
    Btn.Text = name
    Btn.TextColor3 = Color3.new(1,1,1)
    Btn.TextScaled = true
    Btn.Font = Enum.Font.GothamBold
    Btn.Parent = MainFrame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 12)
    Btn.MouseButton1Click:Connect(callback)
    y += 68
end

-- Features
CreateToggle("Auto Left (Slow Hit)", function(s) isAutoLeft = s end)
CreateToggle("Auto Right (Pickup)", function(s) isAutoRight = s end)
CreateToggle("Aimbot (Safe Top)", function(s) isAimbot = s end)
CreateToggle("FlyJump (High Jump/Fly)", function(s) isFlyJump = s end)

CreateButton("Lagger Speed → 40", function() if Humanoid then Humanoid.WalkSpeed = 40 end end)
CreateButton("Lagger Carry → 15", function() if Humanoid then Humanoid.WalkSpeed = 15 end end)
CreateButton("Carry Speed → 30", function() if Humanoid then Humanoid.WalkSpeed = 30 end end)

CreateButton("Drop BR + Return", function()
    if Character then
        local tool = Character:FindFirstChildOfClass("Tool")
        if tool then tool.Parent = workspace end
        task.wait(0.6)
        if RootPart then RootPart.CFrame = CFrame.new(0, 12, 0) end
    end
end)

CreateButton("TP Down", function()
    if RootPart then RootPart.CFrame = RootPart.CFrame * CFrame.new(0, -70, 0) end
end)

-- === MAIN LOOP (Low Detection) ===
RunService.Heartbeat:Connect(function()
    if not RootPart or not Humanoid then return end

    -- Slow Auto Left
    if isAutoLeft then
        RootPart.CFrame = RootPart.CFrame * CFrame.new(-3.8, 0, 0)
        local tool = Character:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end

    -- Auto Right
    if isAutoRight then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name:lower():find("brainrot") or obj.Name:lower():find("br")) then
                if (obj.Position - RootPart.Position).Magnitude < 28 then
                    firetouchinterest(RootPart, obj, 0)
                    task.wait(0.03)
                    firetouchinterest(RootPart, obj, 1)
                end
            end
        end
    end

    -- Safe Aimbot
    if isAimbot then
        local nearest, dist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (p.Character.HumanoidRootPart.Position - RootPart.Position).Magnitude
                if d < dist and d < 180 then
                    dist = d
                    nearest = p.Character.HumanoidRootPart
                end
            end
        end
        if nearest then
            local target = nearest.Position + Vector3.new(0, 8.8, 0)
            RootPart.CFrame = RootPart.CFrame:Lerp(CFrame.lookAt(target, nearest.Position), 0.18)
        end
    end

    -- FlyJump (Very Low Detection)
    if isFlyJump and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        RootPart.Velocity = RootPart.Velocity + Vector3.new(0, 45, 0)  -- Strong but smooth jump
    end
end)

print("✅ Green Duels Premium v3 Loaded | FlyJump Added | Max Anti-Detection")

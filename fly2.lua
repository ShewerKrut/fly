-- Создаем ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FlyGUI"
ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

-- Создаем основной фрейм
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 120, 0, 50)
MainFrame.Position = UDim2.new(0, 20, 0.5, -25)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BackgroundTransparency = 0.3
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

-- Создаем скругление углов
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Создаем кнопку
local FlyButton = Instance.new("TextButton")
FlyButton.Name = "FlyButton"
FlyButton.Size = UDim2.new(1, -20, 1, -20)
FlyButton.Position = UDim2.new(0, 10, 0, 10)
FlyButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
FlyButton.BackgroundTransparency = 0.2
FlyButton.Text = "Toggle fly"
FlyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FlyButton.TextSize = 14
FlyButton.Font = Enum.Font.Gotham
FlyButton.AutoButtonColor = true
FlyButton.Parent = MainFrame

-- Скругление для кнопки
local ButtonCorner = Instance.new("UICorner")
ButtonCorner.CornerRadius = UDim.new(0, 6)
ButtonCorner.Parent = FlyButton

-- Переменные для полета
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local flyEnabled = false
local flying = false
local bodyVelocity
local bodyGyro

-- Функция для включения/выключения полета
local function toggleFlight()
    flyEnabled = not flyEnabled
    
    if flyEnabled then
        FlyButton.Text = "Disable Fly"
        FlyButton.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
        
        -- Включаем полет
        if not flying then
            flying = true
            
            -- Создаем BodyVelocity для движения
            bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.Name = "FlyVelocity"
            bodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
            bodyVelocity.P = 10000
            bodyVelocity.Parent = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart")
            
            -- Создаем BodyGyro для стабилизации
            bodyGyro = Instance.new("BodyGyro")
            bodyGyro.Name = "FlyGyro"
            bodyGyro.MaxTorque = Vector3.new(50000, 50000, 50000)
            bodyGyro.P = 3000
            bodyGyro.CFrame = (character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart")).CFrame
            bodyGyro.Parent = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart")
            
            -- Меняем состояние Humanoid
            humanoid.PlatformStand = true
        end
    else
        FlyButton.Text = "Включить полет"
        FlyButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        
        -- Выключаем полет
        if flying then
            flying = false
            
            -- Удаляем физические объекты
            if bodyVelocity then
                bodyVelocity:Destroy()
                bodyVelocity = nil
            end
            
            if bodyGyro then
                bodyGyro:Destroy()
                bodyGyro = nil
            end
            
            -- Возвращаем нормальное состояние
            humanoid.PlatformStand = false
        end
    end
end

-- Функция для обработки управления полетом
local function handleFlight(input, gameProcessed)
    if not flyEnabled or not flying then return end
    if gameProcessed then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local camera = workspace.CurrentCamera
    local forward = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector
    
    local velocity = Vector3.new(0, 0, 0)
    local speed = 50 -- Скорость полета
    
    -- Управление WASD
    if input.KeyCode == Enum.KeyCode.W then
        velocity = velocity + forward * speed
    elseif input.KeyCode == Enum.KeyCode.S then
        velocity = velocity - forward * speed
    elseif input.KeyCode == Enum.KeyCode.A then
        velocity = velocity - right * speed
    elseif input.KeyCode == Enum.KeyCode.D then
        velocity = velocity + right * speed
    elseif input.KeyCode == Enum.KeyCode.Space then
        velocity = velocity + Vector3.new(0, speed, 0)
    elseif input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.LeftControl then
        velocity = velocity - Vector3.new(0, speed, 0)
    end
    
    -- Обновляем скорость
    if bodyVelocity and velocity.Magnitude > 0 then
        bodyVelocity.Velocity = velocity
    elseif bodyVelocity then
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    end
    
    -- Обновляем вращение
    if bodyGyro then
        bodyGyro.CFrame = CFrame.new(rootPart.Position, rootPart.Position + forward)
    end
end

-- Обработчик нажатия кнопки
FlyButton.MouseButton1Click:Connect(toggleFlight)

-- Обработчик клавиш для управления полетом
game:GetService("UserInputService").InputBegan:Connect(handleFlight)

-- Обработчик остановки движения
game:GetService("UserInputService").InputEnded:Connect(function(input, gameProcessed)
    if not flyEnabled or not flying then return end
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.S or
       input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.D or
       input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.LeftShift or
       input.KeyCode == Enum.KeyCode.LeftControl then
        if bodyVelocity then
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        end
    end
end)

-- Обработчик для переподключения при смерти/респавне
player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    humanoid = character:WaitForChild("Humanoid")
    
    -- Сбрасываем полет при респавне
    if flyEnabled then
        flyEnabled = false
        flying = false
        FlyButton.Text = "Включить полет"
        FlyButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    end
end)

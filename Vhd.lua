-- ═══════════════════════════════════════════════════════════════════
-- AIMBOT | PRISON LIFE | МОБИЛЬНАЯ ВЕРСИЯ
-- КНОПКА СНИЗУ СЛЕВА
-- ═══════════════════════════════════════════════════════════════════

local hubParent = nil
if gethui then
    hubParent = gethui()
else
    hubParent = game:GetService("CoreGui")
end

local gui = Instance.new("ScreenGui")
gui.Name = "MobileAimbot"
gui.ResetOnSpawn = false
gui.Parent = hubParent

-- ═══════════════════════════════════════════════════════════════════
-- КНОПКА СНИЗУ СЛЕВА
-- ═══════════════════════════════════════════════════════════════════
local aimbotBtn = Instance.new("TextButton")
aimbotBtn.Size = UDim2.new(0, 90, 0, 90)
aimbotBtn.Position = UDim2.new(0.02, 0, 0.85, 0) -- Слева снизу
aimbotBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
aimbotBtn.Text = "🎯\nOFF"
aimbotBtn.TextColor3 = Color3.new(1, 1, 1)
aimbotBtn.TextSize = 20
aimbotBtn.Font = Enum.Font.GothamBold
aimbotBtn.Parent = gui

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(1, 0)
btnCorner.Parent = aimbotBtn

local btnStroke = Instance.new("UIStroke")
btnStroke.Color = Color3.fromRGB(255, 255, 255)
btnStroke.Thickness = 3
btnStroke.Transparency = 0.5
btnStroke.Parent = aimbotBtn

-- Индикатор статуса
local indicator = Instance.new("Frame")
indicator.Size = UDim2.new(0, 18, 0, 18)
indicator.Position = UDim2.new(0.7, 0, 0.7, 0)
indicator.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
indicator.BorderSizePixel = 0
indicator.Parent = aimbotBtn

local indCorner = Instance.new("UICorner")
indCorner.CornerRadius = UDim.new(1, 0)
indCorner.Parent = indicator

-- ═══════════════════════════════════════════════════════════════════
-- AIMBOT ЛОГИКА
-- ═══════════════════════════════════════════════════════════════════
local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local aimbotActive = false
local connection = nil
local screenCenter = nil

local function updateScreenCenter()
    local viewport = game:GetService("Workspace").CurrentCamera.ViewportSize
    screenCenter = Vector2.new(viewport.X / 2, viewport.Y / 2)
end
updateScreenCenter()

local function isEnemy(targetPlayer)
    if targetPlayer == player then return false end
    
    local playerTeam = player.Team
    local targetTeam = targetPlayer.Team
    
    if not playerTeam or not targetTeam then
        return true
    end
    
    if playerTeam.Name == "Criminals" and targetTeam.Name == "Guards" then
        return true
    elseif playerTeam.Name == "Guards" and targetTeam.Name == "Criminals" then
        return true
    end
    
    return false
end

local function getHeadPosition(character)
    local head = character:FindFirstChild("Head")
    if head and head.Parent then 
        return head.Position 
    end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp and hrp.Parent then 
        return hrp.Position + Vector3.new(0, 2.2, 0)
    end
    
    local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    if torso and torso.Parent then
        return torso.Position + Vector3.new(0, 1.5, 0)
    end
    
    return nil
end

local function getClosestEnemy()
    local closest = nil
    local closestDistance = 500
    
    for _, targetPlayer in pairs(game:GetService("Players"):GetPlayers()) do
        if isEnemy(targetPlayer) then
            local character = targetPlayer.Character
            if character and character.Parent then
                local headPos = getHeadPosition(character)
                if headPos then
                    local screenPos, onScreen = camera:WorldToViewportPoint(headPos)
                    if onScreen then
                        local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        if distance < closestDistance then
                            closest = targetPlayer
                            closestDistance = distance
                        end
                    end
                end
            end
        end
    end
    
    return closest
end

local function aimAtTarget(target)
    if not target then return end
    
    local character = target.Character
    if not character or not character.Parent then return end
    
    local headPos = getHeadPosition(character)
    if not headPos then return end
    
    camera.CFrame = CFrame.new(camera.CFrame.Position, headPos)
end

local function startAimbot()
    if connection then connection:Disconnect() end
    
    connection = game:GetService("RunService").RenderStepped:Connect(function()
        if aimbotActive then
            local target = getClosestEnemy()
            if target then
                aimAtTarget(target)
            end
        end
    end)
end

local function stopAimbot()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- ═══════════════════════════════════════════════════════════════════
-- УПРАВЛЕНИЕ (НАЖАТИЕ НА КНОПКУ)
-- ═══════════════════════════════════════════════════════════════════
local function toggleAimbot()
    aimbotActive = not aimbotActive
    
    if aimbotActive then
        aimbotBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        aimbotBtn.Text = "🎯\nON"
        indicator.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        startAimbot()
        print("✅ AIMBOT ВКЛЮЧЕН")
    else
        aimbotBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        aimbotBtn.Text = "🎯\nOFF"
        indicator.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        stopAimbot()
        print("❌ AIMBOT ВЫКЛЮЧЕН")
    end
end

-- Нажатие на кнопку (для телефона)
aimbotBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        toggleAimbot()
    end
end)

-- Для мыши
aimbotBtn.MouseButton1Click:Connect(toggleAimbot)

-- Хоткей Q
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Q then
        toggleAimbot()
    end
end)

-- ═══════════════════════════════════════════════════════════════════
-- ОБНОВЛЕНИЕ КАМЕРЫ
-- ═══════════════════════════════════════════════════════════════════
game:GetService("RunService").RenderStepped:Connect(function()
    camera = workspace.CurrentCamera
    if screenCenter == nil then
        updateScreenCenter()
    end
end)

game:GetService("Workspace").CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScreenCenter)

-- ═══════════════════════════════════════════════════════════════════
-- ИНФОРМАЦИЯ ПРИ ЗАПУСКЕ
-- ═══════════════════════════════════════════════════════════════════
task.wait(1)
local enemyCount = 0
for _, p in pairs(game:GetService("Players"):GetPlayers()) do
    if isEnemy(p) then
        enemyCount = enemyCount + 1
    end
end

print("✅ AIMBOT ДЛЯ PRISON LIFE ЗАГРУЖЕН!")
print("📱 Кнопка снизу слева")
print("🎯 Найден врагов: " .. enemyCount)
print("🟢 Нажми на кнопку - включится аимбот")
print("⌨️ Или нажми клавишу Q")

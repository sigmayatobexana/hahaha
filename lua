local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = game.Players.LocalPlayer

-- RemoteEvents
local damageRemote = ReplicatedStorage:WaitForChild("jdskhfsIIIllliiIIIdchgdIiIIIlIlIli")
local fireballRemote = ReplicatedStorage:WaitForChild("SkillsInRS"):WaitForChild("RemoteEvent")

-- Настройки
local settings = {
    autoAttackActive = false,
    currentTarget = nil,
    safePlayers = {},
    attackRadius = 50,
    teleportOffset = Vector3.new(0, -6, 0),
    attackInterval = 0.1,
    fireballInterval = 0.2,
    checkInterval = 0.5,
    lyingAnimation = false,
    guiMinimized = false
}

-- Таблица для хранения подсветки игроков
local playerHighlights = {}

-- Функция создания компактной GUI
local function createCompactGUI()
    -- Удаляем старый GUI если есть
    if player.PlayerGui:FindFirstChild("CompactAuraGUI") then
        player.PlayerGui.CompactAuraGUI:Destroy()
    end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "CompactAuraGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = player.PlayerGui

    -- Основной фрейм (компактный размер)
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = settings.guiMinimized and UDim2.new(0, 60, 0, 35) or UDim2.new(0, 200, 0, 250)
    mainFrame.Position = settings.guiMinimized and UDim2.new(0, 5, 1, -40) or UDim2.new(0, 5, 0.5, -125)
    mainFrame.AnchorPoint = settings.guiMinimized and Vector2.new(0, 1) or Vector2.new(0, 0.5)
    mainFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.2)
    mainFrame.BackgroundTransparency = 0.3
    mainFrame.BorderSizePixel = 2
    mainFrame.BorderColor3 = Color3.new(0.4, 0.4, 0.6)
    mainFrame.Parent = screenGui

    -- Заголовок с кнопкой сворачивания
    local titleFrame = Instance.new("Frame")
    titleFrame.Size = UDim2.new(1, 0, 0, 25)
    titleFrame.Position = UDim2.new(0, 0, 0, 0)
    titleFrame.BackgroundColor3 = Color3.new(0.2, 0.2, 0.3)
    titleFrame.BorderSizePixel = 0
    titleFrame.Parent = mainFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0.7, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.Text = settings.guiMinimized and "⚡" or "AURA"
    titleLabel.TextColor3 = Color3.new(1, 1, 1)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = settings.guiMinimized and 14 or 12
    titleLabel.Parent = titleFrame

    local minimizeButton = Instance.new("TextButton")
    minimizeButton.Size = UDim2.new(0.3, 0, 1, 0)
    minimizeButton.Position = UDim2.new(0.7, 0, 0, 0)
    minimizeButton.Text = settings.guiMinimized and "📂" or "📁"
    minimizeButton.TextColor3 = Color3.new(1, 1, 1)
    minimizeButton.BackgroundColor3 = Color3.new(0.3, 0.3, 0.4)
    minimizeButton.Font = Enum.Font.GothamBold
    minimizeButton.TextSize = 10
    minimizeButton.Parent = titleFrame

    -- Содержимое GUI (видимо только когда не свернуто)
    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, 0, 1, -25)
    contentFrame.Position = UDim2.new(0, 0, 0, 25)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Visible = not settings.guiMinimized
    contentFrame.Parent = mainFrame

    -- Кнопка вкл/выкл
    local toggleButton = Instance.new("TextButton")
    toggleButton.Size = UDim2.new(0.9, 0, 0, 30)
    toggleButton.Position = UDim2.new(0.05, 0, 0, 5)
    toggleButton.Text = settings.autoAttackActive and "ON" or "OFF"
    toggleButton.TextColor3 = Color3.new(1, 1, 1)
    toggleButton.BackgroundColor3 = settings.autoAttackActive and Color3.new(0, 0.5, 0) or Color3.new(0.5, 0, 0)
    toggleButton.Font = Enum.Font.GothamBold
    toggleButton.TextSize = 12
    toggleButton.Parent = contentFrame

    -- Текущая цель
    local targetLabel = Instance.new("TextLabel")
    targetLabel.Size = UDim2.new(0.9, 0, 0, 20)
    targetLabel.Position = UDim2.new(0.05, 0, 0.15, 0)
    targetLabel.Text = "Цель: Нет"
    targetLabel.TextColor3 = Color3.new(1, 1, 1)
    targetLabel.BackgroundTransparency = 1
    targetLabel.Font = Enum.Font.Gotham
    targetLabel.TextSize = 10
    targetLabel.TextXAlignment = Enum.TextXAlignment.Left
    targetLabel.Parent = contentFrame

    -- Раздел белого списка
    local safeLabel = Instance.new("TextLabel")
    safeLabel.Size = UDim2.new(0.9, 0, 0, 15)
    safeLabel.Position = UDim2.new(0.05, 0, 0.27, 0)
    safeLabel.Text = "Белый список:"
    safeLabel.TextColor3 = Color3.new(1, 1, 1)
    safeLabel.BackgroundTransparency = 1
    safeLabel.Font = Enum.Font.Gotham
    safeLabel.TextSize = 9
    safeLabel.TextXAlignment = Enum.TextXAlignment.Left
    safeLabel.Parent = contentFrame

    -- Поле для ввода имени
    local addBox = Instance.new("TextBox")
    addBox.Size = UDim2.new(0.6, 0, 0, 20)
    addBox.Position = UDim2.new(0.05, 0, 0.35, 0)
    addBox.PlaceholderText = "Имя"
    addBox.Text = ""
    addBox.TextColor3 = Color3.new(0, 0, 0)
    addBox.BackgroundColor3 = Color3.new(1, 1, 1)
    addBox.Font = Enum.Font.Gotham
    addBox.TextSize = 10
    addBox.Parent = contentFrame

    -- Кнопка добавления
    local addButton = Instance.new("TextButton")
    addButton.Size = UDim2.new(0.3, 0, 0, 20)
    addButton.Position = UDim2.new(0.65, 0, 0.35, 0)
    addButton.Text = "+"
    addButton.TextColor3 = Color3.new(1, 1, 1)
    addButton.BackgroundColor3 = Color3.new(0, 0.5, 0)
    addButton.Font = Enum.Font.GothamBold
    addButton.TextSize = 12
    addButton.Parent = contentFrame

    -- Список безопасных игроков с прокруткой
    local safeScroll = Instance.new("ScrollingFrame")
    safeScroll.Size = UDim2.new(0.9, 0, 0, 80)
    safeScroll.Position = UDim2.new(0.05, 0, 0.5, 0)
    safeScroll.BackgroundColor3 = Color3.new(0.05, 0.05, 0.1)
    safeScroll.BackgroundTransparency = 0.5
    safeScroll.BorderSizePixel = 1
    safeScroll.ScrollBarThickness = 4
    safeScroll.Parent = contentFrame

    local safeListLayout = Instance.new("UIListLayout")
    safeListLayout.Parent = safeScroll

    -- Кнопка очистки списка
    local clearButton = Instance.new("TextButton")
    clearButton.Size = UDim2.new(0.9, 0, 0, 20)
    clearButton.Position = UDim2.new(0.05, 0, 0.85, 0)
    clearButton.Text = "Очистить"
    clearButton.TextColor3 = Color3.new(1, 1, 1)
    clearButton.BackgroundColor3 = Color3.new(0.7, 0.2, 0.2)
    clearButton.Font = Enum.Font.Gotham
    clearButton.TextSize = 10
    clearButton.Parent = contentFrame

    -- Функция обновления списка безопасных игроков
    local function updateSafeList()
        safeScroll:ClearAllChildren()
        
        for i, safeName in pairs(settings.safePlayers) do
            local playerFrame = Instance.new("Frame")
            playerFrame.Size = UDim2.new(1, 0, 0, 18)
            playerFrame.BackgroundTransparency = 1
            
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(0.7, 0, 1, 0)
            nameLabel.Text = safeName
            nameLabel.TextColor3 = Color3.new(1, 1, 1)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Font = Enum.Font.Gotham
            nameLabel.TextSize = 8
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.Parent = playerFrame
            
            local removeButton = Instance.new("TextButton")
            removeButton.Size = UDim2.new(0.25, 0, 0.7, 0)
            removeButton.Position = UDim2.new(0.75, 0, 0.15, 0)
            removeButton.Text = "X"
            removeButton.TextColor3 = Color3.new(1, 1, 1)
            removeButton.BackgroundColor3 = Color3.new(0.7, 0.1, 0.1)
            removeButton.Font = Enum.Font.GothamBold
            removeButton.TextSize = 8
            removeButton.Parent = playerFrame
            
            removeButton.MouseButton1Click:Connect(function()
                table.remove(settings.safePlayers, i)
                updateSafeList()
                updatePlayerHighlights()
            end)
            
            playerFrame.Parent = safeScroll
        end
        
        safeScroll.CanvasSize = UDim2.new(0, 0, 0, #settings.safePlayers * 18)
    end

    -- Функция поиска игроков по первой букве
    local function findPlayersByFirstLetter(letter)
        local foundPlayers = {}
        letter = string.lower(letter)
        
        for _, targetPlayer in pairs(Players:GetPlayers()) do
            if targetPlayer ~= player and string.lower(string.sub(targetPlayer.Name, 1, 1)) == letter then
                table.insert(foundPlayers, targetPlayer.Name)
            end
        end
        
        return foundPlayers
    end

    -- Функция переключения режима сворачивания
    local function toggleMinimize()
        settings.guiMinimized = not settings.guiMinimized
        
        if settings.guiMinimized then
            -- Сворачиваем в левый нижний угол
            mainFrame.Position = UDim2.new(0, 5, 1, -40)
            mainFrame.AnchorPoint = Vector2.new(0, 1)
            mainFrame.Size = UDim2.new(0, 60, 0, 35)
            contentFrame.Visible = false
            minimizeButton.Text = "📂"
            titleLabel.Text = "⚡"
            titleLabel.TextSize = 14
        else
            -- Разворачиваем
            mainFrame.Position = UDim2.new(0, 5, 0.5, -125)
            mainFrame.AnchorPoint = Vector2.new(0, 0.5)
            mainFrame.Size = UDim2.new(0, 200, 0, 250)
            contentFrame.Visible = true
            minimizeButton.Text = "📁"
            titleLabel.Text = "AURA"
            titleLabel.TextSize = 12
        end
    end

    -- Обработчик кнопки сворачивания
    minimizeButton.MouseButton1Click:Connect(toggleMinimize)

    -- Обработчик кнопки вкл/выкл
    toggleButton.MouseButton1Click:Connect(function()
        settings.autoAttackActive = not settings.autoAttackActive
        
        if settings.autoAttackActive then
            toggleButton.Text = "ON"
            toggleButton.BackgroundColor3 = Color3.new(0, 0.5, 0)
            updatePlayerHighlights()
        else
            toggleButton.Text = "OFF"
            toggleButton.BackgroundColor3 = Color3.new(0.5, 0, 0)
            settings.currentTarget = nil
            targetLabel.Text = "Цель: Нет"
            resetLyingPosition()
            clearPlayerHighlights()
        end
    end)

    -- Обработчик кнопки добавления
    addButton.MouseButton1Click:Connect(function()
        local inputText = addBox.Text
        if inputText ~= "" then
            -- Если введена только одна буква, добавляем всех игроков с этой буквы
            if string.len(inputText) == 1 then
                local foundPlayers = findPlayersByFirstLetter(inputText)
                for _, playerName in pairs(foundPlayers) do
                    local alreadyExists = false
                    for _, safeName in pairs(settings.safePlayers) do
                        if safeName == playerName then
                            alreadyExists = true
                            break
                        end
                    end
                    
                    if not alreadyExists then
                        table.insert(settings.safePlayers, playerName)
                    end
                end
            else
                -- Добавляем конкретного игрока
                local alreadyExists = false
                for _, safeName in pairs(settings.safePlayers) do
                    if safeName == inputText then
                        alreadyExists = true
                        break
                    end
                end
                
                if not alreadyExists then
                    table.insert(settings.safePlayers, inputText)
                end
            end
            
            addBox.Text = ""
            updateSafeList()
            updatePlayerHighlights()
        end
    end)

    -- Обработчик кнопки очистки
    clearButton.MouseButton1Click:Connect(function()
        settings.safePlayers = {}
        updateSafeList()
        updatePlayerHighlights()
    end)

    -- Инициализация
    updateSafeList()

    return {
        GUI = screenGui,
        TargetLabel = targetLabel,
        ToggleButton = toggleButton,
        MinimizeButton = minimizeButton,
        ContentFrame = contentFrame,
        MainFrame = mainFrame
    }
end

-- Функции для подсветки игроков
local function createPlayerHighlight(targetPlayer)
    if playerHighlights[targetPlayer] then return end
    
    if targetPlayer.Character then
        local highlight = Instance.new("Highlight")
        highlight.Name = "AuraHighlight"
        highlight.FillColor = Color3.fromRGB(255, 165, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 200, 0)
        highlight.FillTransparency = 0.7
        highlight.OutlineTransparency = 0.3
        highlight.Parent = targetPlayer.Character
        
        playerHighlights[targetPlayer] = highlight
    end
end

local function removePlayerHighlight(targetPlayer)
    if playerHighlights[targetPlayer] then
        playerHighlights[targetPlayer]:Destroy()
        playerHighlights[targetPlayer] = nil
    end
end

function updatePlayerHighlights()
    if not settings.autoAttackActive then return end
    
    for _, targetPlayer in pairs(Players:GetPlayers()) do
        if targetPlayer ~= player and isPlayerAlive(targetPlayer) and not isPlayerSafe(targetPlayer) then
            createPlayerHighlight(targetPlayer)
        else
            removePlayerHighlight(targetPlayer)
        end
    end
end

function clearPlayerHighlights()
    for targetPlayer, highlight in pairs(playerHighlights) do
        if highlight then
            highlight:Destroy()
        end
    end
    playerHighlights = {}
end

-- Проверка безопасных игроков
local function isPlayerSafe(targetPlayer)
    for _, safeName in pairs(settings.safePlayers) do
        if safeName == targetPlayer.Name then
            return true
        end
    end
    return false
end

-- Проверка жив ли игрок
local function isPlayerAlive(targetPlayer)
    if not targetPlayer.Character then return false end
    local humanoid = targetPlayer.Character:FindFirstChild("Humanoid")
    return humanoid and humanoid.Health > 0
end

-- Проверка есть ли у игрока SafeZoneShield
local function hasSafeZoneShield(targetPlayer)
    if not targetPlayer.Character then return false end
    
    local playerName = targetPlayer.Name
    local safeZoneShield = workspace:FindFirstChild(playerName)
    
    if safeZoneShield then
        local shield = safeZoneShield:FindFirstChild("SafeZoneShield")
        if shield then
            return true
        end
    end
    
    return false
end

-- Функция для создания позы лежания
local function setLyingPosition()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if humanoid and rootPart then
        settings.lyingAnimation = true
        humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
        
        spawn(function()
            while settings.lyingAnimation and humanoid and rootPart do
                rootPart.CFrame = rootPart.CFrame * CFrame.Angles(math.rad(-90), 0, 0)
                wait(0.1)
            end
        end)
    end
end

-- Функция для восстановления нормального положения
local function resetLyingPosition()
    settings.lyingAnimation = false
    
    if player.Character then
        local humanoid = player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
end

-- Телепортация ПОД игрока с позой лежания
local function teleportUnderPlayer(targetPlayer)
    if not targetPlayer.Character then return false end
    
    local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    
    if not targetRoot or not myRoot then return false end
    
    local teleportPosition = targetRoot.Position + settings.teleportOffset
    
    pcall(function()
        myRoot.CFrame = CFrame.new(teleportPosition)
    end)
    
    setLyingPosition()
    
    return true
end

-- Атака игрока
local function attackPlayer(targetPlayer)
    if not targetPlayer.Character then return end
    
    local humanoid = targetPlayer.Character:FindFirstChild("Humanoid")
    if humanoid then
        pcall(function()
            local args = { humanoid, 1 }
            damageRemote:FireServer(unpack(args))
        end)
    end
end

-- Атака файрболом
local function launchFireballAtPlayer(targetPlayer)
    if not targetPlayer.Character then return end
    
    local rootPart = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if rootPart then
        pcall(function()
            local args = { rootPart.Position, "NewFireball" }
            fireballRemote:FireServer(unpack(args))
        end)
    end
end

-- Поиск ближайшего живого игрока БЕЗ SafeZoneShield
local function findNearestTarget()
    local nearestPlayer = nil
    local nearestDistance = math.huge
    local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    
    if not myRoot then return nil end
    
    for _, target in pairs(Players:GetPlayers()) do
        if target ~= player and not isPlayerSafe(target) and isPlayerAlive(target) then
            if not hasSafeZoneShield(target) then
                local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
                if targetRoot then
                    local distance = (myRoot.Position - targetRoot.Position).Magnitude
                    if distance < nearestDistance then
                        nearestDistance = distance
                        nearestPlayer = target
                    end
                end
            end
        end
    end
    
    return nearestPlayer
end

-- Создаем компактную GUI сразу
local guiElements = createCompactGUI()

-- Обработчик появления новых игроков
Players.PlayerAdded:Connect(function(newPlayer)
    if settings.autoAttackActive then
        updatePlayerHighlights()
    end
end)

Players.PlayerRemoving:Connect(function(leavingPlayer)
    removePlayerHighlight(leavingPlayer)
end)

-- Обработчик появления персонажей
local function onCharacterAdded(character)
    if settings.autoAttackActive then
        wait(1)
        updatePlayerHighlights()
    end
end

for _, targetPlayer in pairs(Players:GetPlayers()) do
    targetPlayer.CharacterAdded:Connect(onCharacterAdded)
end

-- Основной цикл атаки
spawn(function()
    local lastFireballTime = 0
    
    while true do
        if settings.autoAttackActive and player.Character then
            if not settings.currentTarget or not isPlayerAlive(settings.currentTarget) or hasSafeZoneShield(settings.currentTarget) then
                settings.currentTarget = findNearestTarget()
                
                if settings.currentTarget then
                    guiElements.TargetLabel.Text = "Цель: " .. settings.currentTarget.Name
                else
                    guiElements.TargetLabel.Text = "Цель: Нет"
                    resetLyingPosition()
                end
            end
            
            if settings.currentTarget and isPlayerAlive(settings.currentTarget) and not hasSafeZoneShield(settings.currentTarget) then
                teleportUnderPlayer(settings.currentTarget)
                attackPlayer(settings.currentTarget)
                
                if tick() - lastFireballTime >= settings.fireballInterval then
                    launchFireballAtPlayer(settings.currentTarget)
                    lastFireballTime = tick()
                end
            else
                resetLyingPosition()
            end
        else
            resetLyingPosition()
        end
        
        wait(settings.attackInterval)
    end
end)

-- Дополнительная проверка целей
spawn(function()
    while true do
        if settings.autoAttackActive and settings.currentTarget then
            if not isPlayerAlive(settings.currentTarget) or hasSafeZoneShield(settings.currentTarget) then
                settings.currentTarget = findNearestTarget()
                
                if settings.currentTarget then
                    guiElements.TargetLabel.Text = "Цель: " .. settings.currentTarget.Name
                else
                    guiElements.TargetLabel.Text = "Цель: Нет"
                    resetLyingPosition()
                end
            end
        end
        wait(settings.checkInterval)
    end
end)

-- Горячая клавиша для сворачивания/разворачивания
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.F2 then
        settings.guiMinimized = not settings.guiMinimized
        
        if settings.guiMinimized then
            -- Сворачиваем в левый нижний угол
            guiElements.MainFrame.Position = UDim2.new(0, 5, 1, -40)
            guiElements.MainFrame.AnchorPoint = Vector2.new(0, 1)
            guiElements.MainFrame.Size = UDim2.new(0, 60, 0, 35)
            guiElements.ContentFrame.Visible = false
            guiElements.MinimizeButton.Text = "📂"
            guiElements.TitleLabel.Text = "⚡"
            guiElements.TitleLabel.TextSize = 14
        else
            -- Разворачиваем
            guiElements.MainFrame.Position = UDim2.new(0, 5, 0.5, -125)
            guiElements.MainFrame.AnchorPoint = Vector2.new(0, 0.5)
            guiElements.MainFrame.Size = UDim2.new(0, 200, 0, 250)
            guiElements.ContentFrame.Visible = true
            guiElements.MinimizeButton.Text = "📁"
            guiElements.TitleLabel.Text = "AURA"
            guiElements.TitleLabel.TextSize = 12
        end
    end
end)

-- Постоянная проверка и восстановление GUI
spawn(function()
    while true do
        wait(5)
        if not guiElements.GUI or not guiElements.GUI.Parent then
            print("Восстанавливаем компактную GUI...")
            guiElements = createCompactGUI()
        end
    end
end)

-- Восстановление GUI при респавне
player.CharacterAdded:Connect(function()
    wait(2)
    if not guiElements.GUI or not guiElements.GUI.Parent then
        guiElements = createCompactGUI()
    end
    resetLyingPosition()
    if settings.autoAttackActive then
        updatePlayerHighlights()
    end
end)

print("⚡️ КОМПАКТНАЯ ТЕЛЕПОРТ-АУРА АКТИВИРОВАНА!")
print("⚡️ GUI размер: 200x250 (развернуто), 60x35 (свернуто)")
print("⚡️ F2 - свернуть/развернуть GUI")
print("⚡️ Кнопка 📁 - свернуть в левый нижний угол")
print("⚡️ Вражеские игроки подсвечиваются оранжевым!")

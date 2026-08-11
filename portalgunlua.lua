-- =====================================================
--  ПОРТАЛЬНАЯ ПУШКА РИКА  (для экзекьютора)
--  Версия: 2.0 (Breadteam)
--  Активация: клавиша F (можно сменить)
--  Функции: GUI с вводом ID плейса, анимация портала,
--           телепорт через TeleportService (с fallback)
-- =====================================================

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

local gui = nil
local portalModel = nil

-- ===== СОЗДАНИЕ КРАСИВОЙ АНИМАЦИИ ПОРТАЛА =====
local function createPortal(targetPos)
    if portalModel and portalModel.Parent then portalModel:Destroy() end
    portalModel = Instance.new("Model")
    portalModel.Name = "RickPortal"
    portalModel.Parent = workspace

    -- Сфера свечения
    local sphere = Instance.new("Part")
    sphere.Size = Vector3.new(2,2,2)
    sphere.Shape = Enum.PartType.Ball
    sphere.BrickColor = BrickColor.new("Cyan")
    sphere.Material = Enum.Material.Neon
    sphere.Anchored = true
    sphere.CanCollide = false
    sphere.Transparency = 0.3
    sphere.Position = targetPos
    sphere.Parent = portalModel

    -- Кольцо 1 (горизонтальное)
    local ring1 = Instance.new("Part")
    ring1.Size = Vector3.new(6,0.3,6)
    ring1.Shape = Enum.PartType.Cylinder
    ring1.BrickColor = BrickColor.new("Bright blue")
    ring1.Material = Enum.Material.Neon
    ring1.Anchored = true
    ring1.CanCollide = false
    ring1.Transparency = 0.4
    ring1.Position = targetPos
    ring1.Parent = portalModel

    -- Кольцо 2 (вертикальное)
    local ring2 = ring1:Clone()
    ring2.Size = Vector3.new(6,6,0.3)
    ring2.BrickColor = BrickColor.new("Deep blue")
    ring2.Orientation = Vector3.new(0,0,90)
    ring2.Parent = portalModel

    -- Кольцо 3 (диагональное)
    local ring3 = ring1:Clone()
    ring3.Size = Vector3.new(6,6,0.3)
    ring3.BrickColor = BrickColor.new("White")
    ring3.Orientation = Vector3.new(45,0,45)
    ring3.Parent = portalModel

    -- Частицы
    local particles = Instance.new("ParticleEmitter")
    particles.Texture = "rbxassetid://123456789" -- можно заменить на свою
    particles.Rate = 200
    particles.Lifetime = NumberRange.new(0.5,1)
    particles.SpreadAngle = Vector2.new(360,360)
    particles.Speed = NumberRange.new(5,10)
    particles.Color = ColorSequence.new(Color3.fromRGB(0,255,255))
    particles.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(1,1)})
    particles.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,0.5), NumberSequenceKeypoint.new(1,0.1)})
    particles.Parent = sphere

    -- Звук (опционально, можно убрать)
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9120398412" -- замени на свой ID или удали
    sound.Volume = 0.5
    sound.Parent = sphere
    sound:Play()

    -- Анимация вращения
    local runService = game:GetService("RunService")
    local angle = 0
    local conn
    conn = runService.Heartbeat:Connect(function(dt)
        if not portalModel or not portalModel.Parent then conn:Disconnect() return end
        angle = angle + dt*2
        ring1.Orientation = Vector3.new(0, math.deg(angle), 0)
        ring2.Orientation = Vector3.new(0, math.deg(angle), 90)
        ring3.Orientation = Vector3.new(math.deg(angle), 0, 45)
        sphere.Transparency = 0.2 + 0.2*math.sin(angle*2)
    end)

    -- Автоудаление через 6 секунд (если не использован)
    game:GetService("Debris"):AddItem(portalModel, 6)
    return portalModel
end

-- ===== ТЕЛЕПОРТАЦИЯ =====
local function teleportToPlace(placeId)
    if not placeId or type(placeId) ~= "number" or placeId < 1 then
        return false
    end

    local pos = rootPart.Position + Vector3.new(0,2,0)
    createPortal(pos)
    wait(1.5)

    -- Пробуем стандартный TeleportService
    local success, err = pcall(function()
        game:GetService("TeleportService"):Teleport(placeId, player)
    end)
    if success then
        return true
    end

    -- Если не сработало – пробуем костыль через HttpService (для некоторых эксплойтов)
    pcall(function()
        local http = game:GetService("HttpService")
        local url = "https://www.roblox.com/games/" .. tostring(placeId)
        if syn and syn.request then
            syn.request({Url = url, Method = "GET"})
        elseif http and http:GetAsync then
            http:GetAsync(url)
        end
    end)

    return false
end

-- ===== СОЗДАНИЕ GUI =====
local function createGUI()
    if gui and gui.Parent then gui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "PortalGunGUI"
    screenGui.Parent = player.PlayerGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0,450,0,280)
    frame.Position = UDim2.new(0.5,-225,0.5,-140)
    frame.BackgroundColor3 = Color3.fromRGB(10,10,20)
    frame.BorderSizePixel = 3
    frame.BorderColor3 = Color3.fromRGB(0,255,255)
    frame.BackgroundTransparency = 0.15
    frame.Parent = screenGui

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1,0,0,50)
    title.Text = "🔫 ПОРТАЛЬНАЯ ПУШКА РИКА"
    title.TextColor3 = Color3.fromRGB(0,255,255)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 24
    title.Parent = frame

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(0.8,0,0,45)
    input.Position = UDim2.new(0.1,0,0.3,0)
    input.PlaceholderText = "Введите ID плейса (например: 1818)"
    input.Text = ""
    input.BackgroundColor3 = Color3.fromRGB(40,40,60)
    input.TextColor3 = Color3.fromRGB(255,255,255)
    input.Font = Enum.Font.Gotham
    input.TextSize = 18
    input.ClearTextOnFocus = false
    input.Parent = frame

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.5,0,0,55)
    button.Position = UDim2.new(0.25,0,0.6,0)
    button.Text = "🌀 ТЕЛЕПОРТ"
    button.BackgroundColor3 = Color3.fromRGB(0,200,200)
    button.TextColor3 = Color3.fromRGB(0,0,0)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 22
    button.Parent = frame

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0.12,0,0.12,0)
    closeBtn.Position = UDim2.new(0.88,-5,0,5)
    closeBtn.Text = "✕"
    closeBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
    closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.Parent = frame
    closeBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
        gui = nil
    end)

    button.MouseButton1Click:Connect(function()
        local placeId = tonumber(input.Text)
        if not placeId or placeId < 1 then
            title.Text = "❌ НЕВЕРНЫЙ ID"
            wait(0.8)
            title.Text = "🔫 ПОРТАЛЬНАЯ ПУШКА РИКА"
            return
        end
        screenGui:Destroy()
        gui = nil
        teleportToPlace(placeId)
    end)

    gui = screenGui
end

-- ===== ВКЛЮЧЕНИЕ ПО КЛАВИШЕ F =====
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F then
        if gui and gui.Parent then
            gui:Destroy()
            gui = nil
        else
            createGUI()
        end
    end
end)

print("🍞 Портальная пушка Рика загружена! Нажми F, чтобы открыть меню.")
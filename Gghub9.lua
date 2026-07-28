--[[
    GG HUB v7.2 - INSTANT AIMBOT FIX
    Для DeltaX | Аим: МГНОВЕННОЕ прилипание к голове
    Фиксы: аим не сходит с ума после килла, флинг работает по клику
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Настройки
local Settings = {
    Aimbot = false,
    AimbotFOV = 300,
    WallCheck = true,
    
    Fling = false,
    FlingPower = 15,
    
    ESP = true,
    ESPMaxDistance = 600
}

-- Предыдущая цель аимбота (чтобы отслеживать смерть)
local LastTarget = nil

-- ============== ФУНКЦИЯ ОПРЕДЕЛЕНИЯ КОМАНДЫ ==============
local function GetLocalTeam()
    local char = LocalPlayer.Character
    if char then
        if LocalPlayer.Team then
            return LocalPlayer.Team
        end
        if char:FindFirstChild("TeamColor") then
            return char.TeamColor
        end
        if char:FindFirstChild("Team") then
            return char.Team.Value
        end
    end
    if LocalPlayer.Team then
        return LocalPlayer.Team
    end
    return nil
end

local function IsEnemy(player)
    local myTeam = GetLocalTeam()
    if not myTeam then return true end
    
    local theirChar = player.Character
    if not theirChar then return false end
    
    if player.Team and myTeam then
        return player.Team ~= myTeam
    end
    
    if theirChar:FindFirstChild("TeamColor") and myTeam and typeof(myTeam) == "BrickColor" then
        return theirChar.TeamColor ~= myTeam
    end
    
    return true
end

local function IsOnMap(player)
    local char = player.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    if char.Parent ~= Workspace then return false end
    return true
end

-- ПРОВЕРКА: жив ли игрок
local function IsAlive(player)
    local char = player.Character
    if not char then return false end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end
    return humanoid.Health > 0
end

-- ============== GUI ==============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GGHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local GGButton = Instance.new("TextButton")
GGButton.Size = UDim2.new(0, 45, 0, 45)
GGButton.Position = UDim2.new(1, -55, 0.01, 10)
GGButton.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
GGButton.BorderSizePixel = 0
GGButton.Text = "GG"
GGButton.TextSize = 18
GGButton.Font = Enum.Font.GothamBold
GGButton.TextColor3 = Color3.fromRGB(255, 0, 100)
GGButton.Parent = ScreenGui

local GGCorner = Instance.new("UICorner")
GGCorner.CornerRadius = UDim.new(0, 12)
GGCorner.Parent = GGButton

local GGStroke = Instance.new("UIStroke")
GGStroke.Thickness = 2
GGStroke.Color = Color3.fromRGB(255, 0, 100)
GGStroke.Parent = GGButton

local MainMenu = Instance.new("Frame")
MainMenu.Size = UDim2.new(0, 280, 0, 380)
MainMenu.Position = UDim2.new(0.5, -140, 0.5, -190)
MainMenu.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainMenu.BorderSizePixel = 0
MainMenu.Visible = false
MainMenu.Active = true
MainMenu.Draggable = true
MainMenu.Parent = ScreenGui

local MenuCorner = Instance.new("UICorner")
MenuCorner.CornerRadius = UDim.new(0, 14)
MenuCorner.Parent = MainMenu

local MenuStroke = Instance.new("UIStroke")
MenuStroke.Thickness = 2
MenuStroke.Color = Color3.fromRGB(255, 0, 100)
MenuStroke.Parent = MainMenu

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Header.BorderSizePixel = 0
Header.Parent = MainMenu

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 14)
HeaderCorner.Parent = Header

local HeaderGrad = Instance.new("UIGradient")
HeaderGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 100)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 0, 60))
})
HeaderGrad.Parent = Header

local HeaderText = Instance.new("TextLabel")
HeaderText.Size = UDim2.new(1, 0, 1, 0)
HeaderText.BackgroundTransparency = 1
HeaderText.Text = "GG HUB v7.2"
HeaderText.TextSize = 20
HeaderText.Font = Enum.Font.GothamBold
HeaderText.TextColor3 = Color3.fromRGB(255, 255, 255)
HeaderText.Parent = Header

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -10, 1, -55)
ScrollFrame.Position = UDim2.new(0, 5, 0, 50)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 0, 100)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 450)
ScrollFrame.Parent = MainMenu

local function MakeSection(name, yPos)
    local sec = Instance.new("TextLabel")
    sec.Size = UDim2.new(1, 0, 0, 28)
    sec.Position = UDim2.new(0, 0, 0, yPos)
    sec.BackgroundColor3 = Color3.fromRGB(255, 0, 100)
    sec.BackgroundTransparency = 0.8
    sec.BorderSizePixel = 0
    sec.Text = "  " .. name
    sec.TextSize = 14
    sec.Font = Enum.Font.GothamBold
    sec.TextColor3 = Color3.fromRGB(255, 255, 255)
    sec.TextXAlignment = Enum.TextXAlignment.Left
    sec.Parent = ScrollFrame
    
    local secCorner = Instance.new("UICorner")
    secCorner.CornerRadius = UDim.new(0, 6)
    secCorner.Parent = sec
end

local function MakeToggle(name, yPos, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 44)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BorderSizePixel = 0
    frame.Parent = ScrollFrame
    
    local fcorner = Instance.new("UICorner")
    fcorner.CornerRadius = UDim.new(0, 10)
    fcorner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextColor3 = Color3.fromRGB(240, 240, 240)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 50, 0, 26)
    btn.Position = UDim2.new(1, -60, 0.5, -13)
    btn.BackgroundColor3 = default and Color3.fromRGB(255, 0, 100) or Color3.fromRGB(45, 45, 45)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = frame
    
    local bcorner = Instance.new("UICorner")
    bcorner.CornerRadius = UDim.new(1, 0)
    bcorner.Parent = btn
    
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 22, 0, 22)
    dot.Position = default and UDim2.new(1, -24, 0, 2) or UDim2.new(0, 2, 0, 2)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dot.BorderSizePixel = 0
    dot.Parent = btn
    
    local dcorner = Instance.new("UICorner")
    dcorner.CornerRadius = UDim.new(1, 0)
    dcorner.Parent = dot
    
    local enabled = default
    if callback then callback(enabled) end
    
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        btn.BackgroundColor3 = enabled and Color3.fromRGB(255, 0, 100) or Color3.fromRGB(45, 45, 45)
        dot:TweenPosition(enabled and UDim2.new(1, -24, 0, 2) or UDim2.new(0, 2, 0, 2), "Out", "Quad", 0.2)
        if callback then callback(enabled) end
    end)
    
    return yPos + 48
end

local function MakeSlider(name, yPos, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 56)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BorderSizePixel = 0
    frame.Parent = ScrollFrame
    
    local fcorner = Instance.new("UICorner")
    fcorner.CornerRadius = UDim.new(0, 10)
    fcorner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -24, 0, 18)
    label.Position = UDim2.new(0, 12, 0, 6)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. default
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, -24, 0, 8)
    bg.Position = UDim2.new(0, 12, 0, 32)
    bg.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    bg.BorderSizePixel = 0
    bg.Parent = frame
    
    local bgcorner = Instance.new("UICorner")
    bgcorner.CornerRadius = UDim.new(1, 0)
    bgcorner.Parent = bg
    
    local fill = Instance.new("Frame")
    local pct = (default - min) / (max - min)
    fill.Size = UDim2.new(pct, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 0, 100)
    fill.BorderSizePixel = 0
    fill.Parent = bg
    
    local fillcorner = Instance.new("UICorner")
    fillcorner.CornerRadius = UDim.new(1, 0)
    fillcorner.Parent = fill
    
    local drag = false
    
    local function update()
        local mp = UserInputService:GetMouseLocation()
        local sp = bg.AbsolutePosition.X
        local ss = bg.AbsoluteSize.X
        local a = math.clamp((mp.X - sp) / ss, 0, 1)
        local v = math.floor((min + (max - min) * a) * 100) / 100
        
        fill.Size = UDim2.new(a, 0, 1, 0)
        label.Text = name .. ": " .. v
        if callback then callback(v) end
    end
    
    bg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = true
            update()
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if drag then update() end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end)
    
    return yPos + 60
end

local y = 8
MakeSection("🎯 АИМБОТ", y)
y = y + 32
y = MakeToggle("Включить", y, false, function(v) Settings.Aimbot = v end)
y = MakeToggle("Проверка стен", y, true, function(v) Settings.WallCheck = v end)
y = MakeSlider("ФОВ (радиус)", y, 100, 800, 300, function(v) Settings.AimbotFOV = v end)
y = y + 10

MakeSection("💨 ФЛИНГ", y)
y = y + 32
y = MakeToggle("Включить", y, false, function(v) Settings.Fling = v end)
y = MakeSlider("Сила", y, 1, 20, 15, function(v) Settings.FlingPower = v end)
y = y + 10

MakeSection("👁 ESP", y)
y = y + 32
y = MakeToggle("Включить", y, true, function(v) Settings.ESP = v end)
y = MakeSlider("Дистанция", y, 100, 800, 600, function(v) Settings.ESPMaxDistance = v end)

ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, y + 30)

GGButton.MouseButton1Click:Connect(function()
    MainMenu.Visible = not MainMenu.Visible
end)

-- ============== ESP ==============
local ESPCache = {}

local function CreateESP(player)
    if player == LocalPlayer then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillTransparency = 1
    highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
    highlight.OutlineTransparency = 0
    highlight.Enabled = false
    highlight.Parent = player.Character or nil
    
    ESPCache[player] = highlight
    
    player.CharacterAdded:Connect(function(char)
        highlight.Parent = char
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    CreateESP(player)
end

Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(player)
    if ESPCache[player] then
        ESPCache[player]:Destroy()
        ESPCache[player] = nil
    end
end)

local function UpdateESP()
    for player, highlight in pairs(ESPCache) do
        pcall(function()
            if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
                highlight.Enabled = false
                return
            end
            
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health <= 0 then
                highlight.Enabled = false
                return
            end
            
            local hrp = player.Character.HumanoidRootPart
            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
            
            if dist > Settings.ESPMaxDistance then
                highlight.Enabled = false
                return
            end
            
            highlight.Enabled = Settings.ESP
            
            if dist < 50 then
                highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
            elseif dist < 200 then
                highlight.OutlineColor = Color3.fromRGB(255, 150, 0)
            else
                highlight.OutlineColor = Color3.fromRGB(255, 255, 0)
            end
        end)
    end
end

-- ============== АИМБОТ (МГНОВЕННЫЙ) ==============
local function IsTargetVisible(targetPos)
    if not Settings.WallCheck then return true end
    
    local char = LocalPlayer.Character
    if not char then return false end
    
    local camPos = Camera.CFrame.Position
    local dir = (targetPos - camPos)
    local dist = dir.Magnitude
    
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Blacklist
    rp.FilterDescendantsInstances = {char}
    
    local result = Workspace:Raycast(camPos, dir.Unit * dist, rp)
    
    if result then
        local parent = result.Instance.Parent
        while parent do
            local plr = Players:GetPlayerFromCharacter(parent)
            if plr and plr ~= LocalPlayer then
                return true
            end
            parent = parent.Parent
        end
        return false
    end
    
    return true
end

local function GetBestTarget()
    local bestTarget = nil
    local bestDistance = Settings.AimbotFOV
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            -- Проверка: на карте
            if not IsOnMap(player) then continue end
            -- Проверка: враг
            if not IsEnemy(player) then continue end
            -- Проверка: жив (СТРОГАЯ)
            if not IsAlive(player) then continue end
            
            local head = player.Character:FindFirstChild("Head")
            if head then
                if IsTargetVisible(head.Position) then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    
                    if onScreen then
                        local distanceFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        
                        if distanceFromCenter < bestDistance then
                            bestDistance = distanceFromCenter
                            bestTarget = player
                        end
                    end
                end
            end
        end
    end
    
    return bestTarget
end

local function AimbotLoop()
    if not Settings.Aimbot then
        LastTarget = nil
        return
    end
    
    -- Проверяем: если предыдущая цель мертва или невалидна — сбрасываем
    if LastTarget then
        if not IsAlive(LastTarget) or not IsOnMap(LastTarget) or not LastTarget.Character or not LastTarget.Character:FindFirstChild("Head") then
            LastTarget = nil
        end
    end
    
    local target = GetBestTarget()
    
    -- Если нашли новую цель
    if target then
        LastTarget = target
        
        local head = target.Character:FindFirstChild("Head")
        if head then
            -- МГНОВЕННОЕ наведение на голову — РЕЗКОСТЬ СОХРАНЕНА!
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
        end
    else
        -- Цели нет — не дёргаем камеру
        LastTarget = nil
    end
end

-- ============== ФЛИНГ (ПОЛНОСТЬЮ ПЕРЕПИСАН) ==============
local function FlingPlayer(targetPlayer)
    if not targetPlayer or targetPlayer == LocalPlayer then return end
    
    local char = targetPlayer.Character
    if not char then return end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    
    if not hrp or not humanoid or humanoid.Health <= 0 then return end
    
    -- СИЛЬНЫЙ толчок вверх + случайное горизонтальное смещение
    local power = 50000 * Settings.FlingPower
    local rx = math.random(-2000, 2000) * Settings.FlingPower
    local rz = math.random(-2000, 2000) * Settings.FlingPower
    
    local force = Vector3.new(rx, power, rz)
    
    -- Основной толчок
    hrp.Velocity = force
    hrp.AssemblyLinearVelocity = force
    
    -- Дополнительные импульсы для гарантированного полёта
    spawn(function()
        for i = 1, 5 do
            wait(0.05)
            pcall(function()
                if hrp and hrp.Parent then
                    hrp.Velocity = hrp.Velocity + Vector3.new(0, power * 0.3, 0)
                    hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + Vector3.new(0, power * 0.3, 0)
                end
            end)
        end
    end)
end

-- Флинг по клику на ЛЮБУЮ часть тела
local function OnFlingInput(input, gp)
    if gp then return end
    if not Settings.Fling then return end
    
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        
        -- Получаем позицию клика в 3D мире
        local mousePos = UserInputService:GetMouseLocation()
        local ray = Camera:ViewportPointToRay(mousePos.X, mousePos.Y)
        
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Blacklist
        rayParams.FilterDescendantsInstances = {LocalPlayer.Character or {}}
        
        local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, rayParams)
        
        if result then
            local hitPart = result.Instance
            -- Ищем родительский персонаж
            local parent = hitPart.Parent
            while parent do
                local plr = Players:GetPlayerFromCharacter(parent)
                if plr and plr ~= LocalPlayer then
                    -- Нашли игрока! Отправляем в стратосферу
                    FlingPlayer(plr)
                    return
                end
                parent = parent.Parent
            end
            
            -- Также проверяем, не попали ли напрямую в часть Character
            if hitPart.Parent and hitPart.Parent:IsA("Model") then
                local plr = Players:GetPlayerFromCharacter(hitPart.Parent)
                if plr and plr ~= LocalPlayer then
                    FlingPlayer(plr)
                    return
                end
            end
        end
    end
end

-- ============== ГЛАВНЫЙ ЦИКЛ ==============
RunService.RenderStepped:Connect(function()
    UpdateESP()
    AimbotLoop()
end)

UserInputService.InputBegan:Connect(OnFlingInput)

print("GG HUB v7.2 - INSTANT AIMBOT | DeltaX Ready | Аим не сходит с ума + Флинг по клику на любую часть тела")

-- GIGIHUB Script for Steal a Brainrot
-- Right Side GUI with All Features
-- Color: Neon Lilac/Purple Theme
-- v3: Auto-ON at start (except Spin Bot), Minimize Button

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local character
local hrp
local hum

-- Character Setup
local function setupCharacter(char)
    character = char
    hrp = character:WaitForChild("HumanoidRootPart")
    hum = character:WaitForChild("Humanoid")
end

if player.Character then
    setupCharacter(player.Character)
end

player.CharacterAdded:Connect(setupCharacter)

-- ========================================
-- COLORS (Neon Lilac / Purple)
-- ========================================
local NEON_LILAC   = Color3.fromRGB(200, 80, 255)   -- outline / accents
local LILAC_DIM    = Color3.fromRGB(160, 60, 210)   -- button ON color
local LILAC_DARK   = Color3.fromRGB(30,  10,  50)   -- dark bg tint
local WHITE        = Color3.fromRGB(255, 255, 255)
local GRAY_OFF     = Color3.fromRGB(80,  80,  80)

-- ========================================
-- INSTA GRAB VARIABLES
-- ========================================
local INSTA_GRAB_CONFIG = { AUTO_STEAL_NEAREST = true }   -- starts ON
local AnimalsData = require(ReplicatedStorage:WaitForChild("Datas"):WaitForChild("Animals"))
local allAnimalsCache = {}
local PromptMemoryCache = {}
local InternalStealCache = {}
local AUTO_STEAL_PROX_RADIUS = 55
local IsStealing = false
local StealProgress = 0
local stealConnection = nil

-- Feature state variables (all ON except spinEnabled)
local speedActive      = true
local speedConnection
local jumpConnection
local STEAL_SPEED  = 29
local NORMAL_SPEED = 56
local JUMP_POWER   = 50

local spinEnabled      = false   -- SPIN BOT starts OFF
local SpinSpeed        = 100
local unwalkActive     = true
local antiLagEnabled   = true
local antiDeathEnabled = true
local antiDeathConnection

local antiRagdollEnabled   = true
local antiRagdollConnection = nil

local optimizerEnabled = true
local originalTransparency = {}
local xrayActive = false

-- ========================================
-- CREATE ScreenGui
-- ========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GigiHubGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = player:WaitForChild("PlayerGui")

-- ========================================
-- MINI LOGO (shown when minimized)
-- ========================================
local MiniLogo = Instance.new("TextButton")
MiniLogo.Size = UDim2.new(0, 52, 0, 52)
MiniLogo.Position = UDim2.new(1, -70, 0.5, -26)
MiniLogo.BackgroundColor3 = LILAC_DARK
MiniLogo.BackgroundTransparency = 0.1
MiniLogo.Text = "GH"
MiniLogo.TextColor3 = NEON_LILAC
MiniLogo.TextSize = 16
MiniLogo.Font = Enum.Font.GothamBold
MiniLogo.BorderSizePixel = 0
MiniLogo.Visible = false
MiniLogo.Parent = ScreenGui

local MiniLogoCorner = Instance.new("UICorner")
MiniLogoCorner.CornerRadius = UDim.new(1, 0)
MiniLogoCorner.Parent = MiniLogo

local MiniLogoStroke = Instance.new("UIStroke")
MiniLogoStroke.Color = NEON_LILAC
MiniLogoStroke.Thickness = 2
MiniLogoStroke.Parent = MiniLogo

-- Animate mini logo glow
spawn(function()
    while MiniLogoStroke and MiniLogoStroke.Parent do
        for i = 0, 1, 0.1 do
            if not MiniLogoStroke or not MiniLogoStroke.Parent then break end
            MiniLogoStroke.Thickness = 2 + i * 2
            MiniLogoStroke.Transparency = i * 0.4
            wait(0.04)
        end
        for i = 1, 0, -0.1 do
            if not MiniLogoStroke or not MiniLogoStroke.Parent then break end
            MiniLogoStroke.Thickness = 2 + i * 2
            MiniLogoStroke.Transparency = i * 0.4
            wait(0.04)
        end
    end
end)

-- ========================================
-- MAIN FRAME
-- ========================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 390)
MainFrame.Position = UDim2.new(1, -280, 0.5, -195)
MainFrame.BackgroundColor3 = Color3.fromRGB(5, 0, 12)
MainFrame.BackgroundTransparency = 0.45
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 15)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = NEON_LILAC
MainStroke.Thickness = 3
MainStroke.Parent = MainFrame

-- Neon Lilac Glowing Animation
spawn(function()
    while MainStroke and MainStroke.Parent do
        for i = 0, 1, 0.05 do
            if not MainStroke or not MainStroke.Parent then break end
            MainStroke.Thickness = 3 + (i * 2)
            MainStroke.Transparency = i * 0.35
            wait(0.05)
        end
        for i = 1, 0, -0.05 do
            if not MainStroke or not MainStroke.Parent then break end
            MainStroke.Thickness = 3 + (i * 2)
            MainStroke.Transparency = i * 0.35
            wait(0.05)
        end
    end
end)

-- ========================================
-- HEADER: Title + FPS + PING + Close (X)
-- ========================================

-- X / Minimize Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(130, 0, 200)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = WHITE
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.ZIndex = 10
CloseBtn.Parent = MainFrame

local CloseBtnCorner = Instance.new("UICorner")
CloseBtnCorner.CornerRadius = UDim.new(0, 8)
CloseBtnCorner.Parent = CloseBtn

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -110, 0, 36)
Title.BackgroundTransparency = 1
Title.Text = "GIGI HUB 👑"
Title.TextColor3 = NEON_LILAC
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

-- FPS Label
local FPSLabel = Instance.new("TextLabel")
FPSLabel.Size = UDim2.new(0, 60, 0, 18)
FPSLabel.Position = UDim2.new(1, -128, 0, 4)
FPSLabel.BackgroundTransparency = 1
FPSLabel.Text = "FPS: 60"
FPSLabel.TextColor3 = Color3.fromRGB(180, 255, 180)
FPSLabel.TextSize = 11
FPSLabel.Font = Enum.Font.GothamBold
FPSLabel.TextXAlignment = Enum.TextXAlignment.Right
FPSLabel.Parent = MainFrame

-- PING Label
local PingLabel = Instance.new("TextLabel")
PingLabel.Size = UDim2.new(0, 70, 0, 18)
PingLabel.Position = UDim2.new(1, -128, 0, 20)
PingLabel.BackgroundTransparency = 1
PingLabel.Text = "PING: 0ms"
PingLabel.TextColor3 = Color3.fromRGB(180, 180, 255)
PingLabel.TextSize = 11
PingLabel.Font = Enum.Font.GothamBold
PingLabel.TextXAlignment = Enum.TextXAlignment.Right
PingLabel.Parent = MainFrame

-- Update FPS and PING
local Stats = game:GetService("Stats")
spawn(function()
    while MainFrame and MainFrame.Parent do
        local fps = math.floor(1 / RunService.RenderStepped:Wait())
        FPSLabel.Text = "FPS: " .. tostring(fps)
        local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        PingLabel.Text = "PING: " .. tostring(ping) .. "ms"
        wait(0.5)
    end
end)

-- ESP Toggle Button
local ESPToggle = Instance.new("TextButton")
ESPToggle.Size = UDim2.new(0, 40, 0, 28)
ESPToggle.Position = UDim2.new(1, -75, 0, 4)
ESPToggle.BackgroundColor3 = LILAC_DIM   -- starts ON (lilac = active)
ESPToggle.Text = "ESP"
ESPToggle.TextColor3 = WHITE
ESPToggle.TextSize = 11
ESPToggle.Font = Enum.Font.GothamBold
ESPToggle.BorderSizePixel = 0
ESPToggle.Parent = MainFrame

local ESPCorner = Instance.new("UICorner")
ESPCorner.CornerRadius = UDim.new(0, 8)
ESPCorner.Parent = ESPToggle

-- Minimize / Expand Logic
local isMinimized = false

local function setMinimized(state)
    isMinimized = state
    MainFrame.Visible = not state
    MiniLogo.Visible = state
end

CloseBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
MiniLogo.MouseButton1Click:Connect(function() setMinimized(false) end)

-- ========================================
-- ScrollingFrame
-- ========================================
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -16, 1, -46)
ScrollFrame.Position = UDim2.new(0, 8, 0, 42)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = NEON_LILAC
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.Parent = MainFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = ScrollFrame

Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 10)
end)

-- ========================================
-- Progress Bar
-- ========================================
local progressBarBg = Instance.new("Frame")
progressBarBg.Size = UDim2.new(0, 400, 0, 12)
progressBarBg.Position = UDim2.new(0.5, -200, 0, 10)
progressBarBg.BackgroundColor3 = Color3.fromRGB(30, 10, 50)
progressBarBg.BorderSizePixel = 0
progressBarBg.Visible = false
progressBarBg.Parent = ScreenGui

Instance.new("UICorner", progressBarBg).CornerRadius = UDim.new(1, 0)

local progressBarFill = Instance.new("Frame")
progressBarFill.Size = UDim2.new(0, 0, 1, 0)
progressBarFill.BackgroundColor3 = NEON_LILAC
progressBarFill.BorderSizePixel = 0
progressBarFill.Parent = progressBarBg

Instance.new("UICorner", progressBarFill).CornerRadius = UDim.new(1, 0)

-- ========================================
-- createFeature: returns (frame, btn, setFn)
-- startOn = true → button starts green/active
-- ========================================
local function createFeature(name, startOn, callback)
    local FeatureFrame = Instance.new("Frame")
    FeatureFrame.Size = UDim2.new(1, 0, 0, 40)
    FeatureFrame.BackgroundColor3 = Color3.fromRGB(20, 8, 35)
    FeatureFrame.BorderSizePixel = 0
    FeatureFrame.Parent = ScrollFrame

    local FeatureCorner = Instance.new("UICorner")
    FeatureCorner.CornerRadius = UDim.new(0, 10)
    FeatureCorner.Parent = FeatureFrame

    -- Subtle lilac border on each row
    local RowStroke = Instance.new("UIStroke")
    RowStroke.Color = Color3.fromRGB(100, 30, 150)
    RowStroke.Thickness = 1
    RowStroke.Transparency = 0.5
    RowStroke.Parent = FeatureFrame

    local FeatureLabel = Instance.new("TextLabel")
    FeatureLabel.Size = UDim2.new(1, -65, 1, 0)
    FeatureLabel.Position = UDim2.new(0, 8, 0, 0)
    FeatureLabel.BackgroundTransparency = 1
    FeatureLabel.Text = name
    FeatureLabel.TextColor3 = WHITE
    FeatureLabel.TextSize = 12
    FeatureLabel.Font = Enum.Font.GothamBold
    FeatureLabel.TextXAlignment = Enum.TextXAlignment.Left
    FeatureLabel.Parent = FeatureFrame

    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Size = UDim2.new(0, 46, 0, 26)
    ToggleButton.Position = UDim2.new(1, -54, 0.5, -13)
    ToggleButton.BackgroundColor3 = startOn and LILAC_DIM or GRAY_OFF
    ToggleButton.Text = ""
    ToggleButton.BorderSizePixel = 0
    ToggleButton.Parent = FeatureFrame

    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(0, 8)
    ToggleCorner.Parent = ToggleButton

    local isActive = startOn

    ToggleButton.MouseButton1Click:Connect(function()
        isActive = not isActive
        ToggleButton.BackgroundColor3 = isActive and LILAC_DIM or GRAY_OFF
        callback(isActive)
    end)

    local function setState(state)
        isActive = state
        ToggleButton.BackgroundColor3 = isActive and LILAC_DIM or GRAY_OFF
    end

    return FeatureFrame, ToggleButton, setState
end

-- ========================================
-- INSTA GRAB FUNCTIONS
-- ========================================
local function getHRP()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
end

local function isMyBase(plotName)
    local plot = workspace.Plots:FindFirstChild(plotName)
    if not plot then return false end
    local sign = plot:FindFirstChild("PlotSign")
    if sign then
        local yourBase = sign:FindFirstChild("YourBase")
        if yourBase and yourBase:IsA("BillboardGui") then
            return yourBase.Enabled == true
        end
    end
    return false
end

local function scanSinglePlot(plot)
    if not plot or not plot:IsA("Model") then return end
    if isMyBase(plot.Name) then return end
    local podiums = plot:FindFirstChild("AnimalPodiums")
    if not podiums then return end
    for _, podium in ipairs(podiums:GetChildren()) do
        if podium:IsA("Model") and podium:FindFirstChild("Base") then
            local animalName = "Unknown"
            local spawnPart = podium.Base:FindFirstChild("Spawn")
            if spawnPart then
                for _, child in ipairs(spawnPart:GetChildren()) do
                    if child:IsA("Model") and child.Name ~= "PromptAttachment" then
                        animalName = child.Name
                        local animalInfo = AnimalsData[animalName]
                        if animalInfo and animalInfo.DisplayName then
                            animalName = animalInfo.DisplayName
                        end
                        break
                    end
                end
            end
            table.insert(allAnimalsCache, {
                name = animalName,
                plot = plot.Name,
                slot = podium.Name,
                worldPosition = podium:GetPivot().Position,
                uid = plot.Name .. "_" .. podium.Name,
            })
        end
    end
end

local function initializeScanner()
    task.wait(2)
    local plots = workspace:WaitForChild("Plots", 10)
    if not plots then return end
    for _, plot in ipairs(plots:GetChildren()) do
        if plot:IsA("Model") then scanSinglePlot(plot) end
    end
    task.spawn(function()
        while task.wait(5) do
            allAnimalsCache = {}
            for _, plot in ipairs(plots:GetChildren()) do
                if plot:IsA("Model") then scanSinglePlot(plot) end
            end
        end
    end)
end

local function findProximityPromptForAnimal(animalData)
    if not animalData then return nil end
    local cachedPrompt = PromptMemoryCache[animalData.uid]
    if cachedPrompt and cachedPrompt.Parent then return cachedPrompt end
    local plot = workspace.Plots:FindFirstChild(animalData.plot)
    if not plot then return nil end
    local podiums = plot:FindFirstChild("AnimalPodiums")
    if not podiums then return nil end
    local podium = podiums:FindFirstChild(animalData.slot)
    if not podium then return nil end
    local base = podium:FindFirstChild("Base")
    if not base then return nil end
    local spawnPart = base:FindFirstChild("Spawn")
    if not spawnPart then return nil end
    local attach = spawnPart:FindFirstChild("PromptAttachment")
    if not attach then return nil end
    for _, p in ipairs(attach:GetChildren()) do
        if p:IsA("ProximityPrompt") then
            PromptMemoryCache[animalData.uid] = p
            return p
        end
    end
    return nil
end

local function buildStealCallbacks(prompt)
    if InternalStealCache[prompt] then return end
    local data = { holdCallbacks = {}, triggerCallbacks = {}, ready = true }
    local ok1, conns1 = pcall(getconnections, prompt.PromptButtonHoldBegan)
    if ok1 and type(conns1) == "table" then
        for _, conn in ipairs(conns1) do
            if type(conn.Function) == "function" then
                table.insert(data.holdCallbacks, conn.Function)
            end
        end
    end
    local ok2, conns2 = pcall(getconnections, prompt.Triggered)
    if ok2 and type(conns2) == "table" then
        for _, conn in ipairs(conns2) do
            if type(conn.Function) == "function" then
                table.insert(data.triggerCallbacks, conn.Function)
            end
        end
    end
    if (#data.holdCallbacks > 0) or (#data.triggerCallbacks > 0) then
        InternalStealCache[prompt] = data
    end
end

local function executeInternalStealAsync(prompt)
    local data = InternalStealCache[prompt]
    if not data or not data.ready then return false end
    data.ready = false
    IsStealing = true
    StealProgress = 0
    progressBarBg.Visible = true
    task.spawn(function()
        if #data.holdCallbacks > 0 then
            for _, fn in ipairs(data.holdCallbacks) do task.spawn(fn) end
        end
        local startTime = tick()
        local stealTime = 1.287
        while tick() - startTime < stealTime do
            StealProgress = (tick() - startTime) / stealTime
            task.wait(0.05)
        end
        StealProgress = 1
        if #data.triggerCallbacks > 0 then
            for _, fn in ipairs(data.triggerCallbacks) do task.spawn(fn) end
        end
        task.wait(0.1)
        data.ready = true
        task.wait(0.3)
        IsStealing = false
        StealProgress = 0
        progressBarBg.Visible = false
    end)
    return true
end

local function getNearestAnimal()
    local h = getHRP()
    if not h then return nil end
    local nearest = nil
    local minDist = math.huge
    for _, animalData in ipairs(allAnimalsCache) do
        if isMyBase(animalData.plot) then continue end
        if animalData.worldPosition then
            local dist = (h.Position - animalData.worldPosition).Magnitude
            if dist < minDist and dist <= AUTO_STEAL_PROX_RADIUS then
                minDist = dist
                nearest = animalData
            end
        end
    end
    return nearest
end

local function autoStealLoop()
    if stealConnection then stealConnection:Disconnect() end
    stealConnection = RunService.Heartbeat:Connect(function()
        if not INSTA_GRAB_CONFIG.AUTO_STEAL_NEAREST then return end
        if IsStealing then return end
        local targetAnimal = getNearestAnimal()
        if not targetAnimal then return end
        local prompt = PromptMemoryCache[targetAnimal.uid]
        if not prompt or not prompt.Parent then
            prompt = findProximityPromptForAnimal(targetAnimal)
        end
        if prompt then
            buildStealCallbacks(prompt)
            if InternalStealCache[prompt] then
                executeInternalStealAsync(prompt)
            end
        end
    end)
end

-- Progress Bar Update Loop
task.spawn(function()
    while task.wait(0.03) do
        if IsStealing then
            local tween = TweenService:Create(
                progressBarFill,
                TweenInfo.new(0.1, Enum.EasingStyle.Linear),
                {Size = UDim2.new(StealProgress, 0, 1, 0)}
            )
            tween:Play()
        else
            if progressBarFill.Size.X.Scale > 0 then
                progressBarFill.Size = UDim2.new(math.max(0, progressBarFill.Size.X.Scale - 0.03), 0, 1, 0)
            end
        end
    end
end)

-- ========================================
-- FEATURE LOGIC FUNCTIONS
-- ========================================

-- SPIN BOT
local function enableSpin()
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if root:FindFirstChild("GigiSpin") then root.GigiSpin:Destroy() end
    local bav = Instance.new("BodyAngularVelocity")
    bav.Name = "GigiSpin"
    bav.Parent = root
    bav.MaxTorque = Vector3.new(0, math.huge, 0)
    bav.AngularVelocity = Vector3.new(0, SpinSpeed, 0)
end

local function disableSpin()
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if root:FindFirstChild("GigiSpin") then root.GigiSpin:Destroy() end
end

-- ANTI DEATH
local function enableAntiDeath()
    if character and character:FindFirstChild("Humanoid") then
        antiDeathConnection = character.Humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            if character.Humanoid.Health <= 0 then
                character.Humanoid.Health = 100
            end
        end)
    end
end

local function disableAntiDeath()
    if antiDeathConnection then
        antiDeathConnection:Disconnect()
        antiDeathConnection = nil
    end
end

-- ANTI LAG
local antiLagConnection
local function enableAntiLag()
    if antiLagConnection then return end
    antiLagConnection = RunService.Heartbeat:Connect(function()
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then root.Anchored = false end
        end
    end)
end

local function disableAntiLag()
    if antiLagConnection then
        antiLagConnection:Disconnect()
        antiLagConnection = nil
    end
end

-- ANTI RAGDOLL
local function enableAntiRagdoll()
    if antiRagdollConnection then return end
    antiRagdollConnection = RunService.Heartbeat:Connect(function()
        if not antiRagdollEnabled then return end
        local char = player.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            local humState = humanoid:GetState()
            if humState == Enum.HumanoidStateType.Physics
                or humState == Enum.HumanoidStateType.Ragdoll
                or humState == Enum.HumanoidStateType.FallingDown then
                humanoid:ChangeState(Enum.HumanoidStateType.Running)
                workspace.CurrentCamera.CameraSubject = humanoid
                pcall(function()
                    if player.Character then
                        local PlayerModule = player.PlayerScripts:FindFirstChild("PlayerModule")
                        if PlayerModule then
                            local Controls = require(PlayerModule:FindFirstChild("ControlModule"))
                            Controls:Enable()
                        end
                    end
                end)
                if root then
                    root.Velocity = Vector3.new(0, 0, 0)
                    root.RotVelocity = Vector3.new(0, 0, 0)
                end
            end
        end
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("Motor6D") and obj.Enabled == false then obj.Enabled = true end
        end
    end)
end

local function disableAntiRagdoll()
    if antiRagdollConnection then
        antiRagdollConnection:Disconnect()
        antiRagdollConnection = nil
    end
end

-- OPTIMIZER + XRAY
local function enableOptimizer()
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        Lighting.GlobalShadows = false
        Lighting.Brightness = 3
        Lighting.FogEnd = 9e9
    end)
    pcall(function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            pcall(function()
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                    obj:Destroy()
                elseif obj:IsA("BasePart") then
                    obj.CastShadow = false
                    obj.Material = Enum.Material.Plastic
                end
            end)
        end
    end)
    xrayActive = true
    pcall(function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Anchored and
                (obj.Name:lower():find("base") or (obj.Parent and obj.Parent.Name:lower():find("base"))) then
                originalTransparency[obj] = obj.LocalTransparencyModifier
                obj.LocalTransparencyModifier = 0.85
            end
        end
    end)
end

local function disableOptimizer()
    if xrayActive then
        for part, value in pairs(originalTransparency) do
            if part then part.LocalTransparencyModifier = value end
        end
        originalTransparency = {}
        xrayActive = false
    end
end

-- SPEED BOOSTER start/stop helpers
local function startSpeed()
    if speedConnection then return end
    speedConnection = RunService.Heartbeat:Connect(function()
        if character and character.Parent and hrp and hrp.Parent and hum then
            local moveDirection = hum.MoveDirection
            if moveDirection.Magnitude > 0 then
                local isSteal = hum.WalkSpeed < 25
                local currentSpeed = isSteal and STEAL_SPEED or NORMAL_SPEED
                hrp.AssemblyLinearVelocity = Vector3.new(
                    moveDirection.X * currentSpeed,
                    hrp.AssemblyLinearVelocity.Y,
                    moveDirection.Z * currentSpeed
                )
            end
        end
    end)
    jumpConnection = UserInputService.JumpRequest:Connect(function()
        if character and hrp and hum then
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, JUMP_POWER, hrp.AssemblyLinearVelocity.Z)
        end
    end)
end

local function stopSpeed()
    if speedConnection then speedConnection:Disconnect() speedConnection = nil end
    if jumpConnection then jumpConnection:Disconnect() jumpConnection = nil end
end

-- ========================================
-- ESP FUNCTIONS
-- ========================================
local espEnabled = true   -- starts ON
local espConnections = {}

local function createESP(plr)
    if plr == player then return end
    if not plr.Character then return end
    if plr.Character:FindFirstChild("GigiESP_HB") then return end
    local char = plr.Character
    local hrpE = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not (hrpE and head) then return end
    local hitbox = Instance.new("BoxHandleAdornment")
    hitbox.Name = "GigiESP_HB"
    hitbox.Adornee = hrpE
    hitbox.Size = Vector3.new(4, 6, 2)
    hitbox.Color3 = NEON_LILAC
    hitbox.Transparency = 0.55
    hitbox.ZIndex = 10
    hitbox.AlwaysOnTop = true
    hitbox.Parent = char
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "GigiESP_BB"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = char
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = plr.DisplayName or plr.Name
    label.TextColor3 = NEON_LILAC
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.TextStrokeTransparency = 0.6
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Parent = billboard
end

local function removeESP(plr)
    if not plr.Character then return end
    local hb = plr.Character:FindFirstChild("GigiESP_HB")
    local bb = plr.Character:FindFirstChild("GigiESP_BB")
    if hb then hb:Destroy() end
    if bb then bb:Destroy() end
end

local function enableESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            if plr.Character then createESP(plr) end
            local conn = plr.CharacterAdded:Connect(function()
                task.wait(0.1)
                if espEnabled then createESP(plr) end
            end)
            table.insert(espConnections, conn)
        end
    end
    local playerAddedConn = Players.PlayerAdded:Connect(function(plr)
        if plr == player then return end
        local c = plr.CharacterAdded:Connect(function()
            task.wait(0.1)
            if espEnabled then createESP(plr) end
        end)
        table.insert(espConnections, c)
    end)
    table.insert(espConnections, playerAddedConn)
end

local function disableESP()
    for _, plr in ipairs(Players:GetPlayers()) do removeESP(plr) end
    for _, conn in ipairs(espConnections) do
        if conn and conn.Connected then conn:Disconnect() end
    end
    espConnections = {}
end

-- ESP Toggle Button Click (starts ON)
ESPToggle.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    ESPToggle.BackgroundColor3 = espEnabled and LILAC_DIM or GRAY_OFF
    if espEnabled then
        enableESP()
        game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "ESP ON"; Duration = 2; })
    else
        disableESP()
        game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "ESP OFF"; Duration = 2; })
    end
end)

-- ========================================
-- CREATE ALL FEATURE BUTTONS
-- (startOn = true for all except SPIN BOT)
-- ========================================

createFeature("INSTA GRAB", true, function(isActive)
    INSTA_GRAB_CONFIG.AUTO_STEAL_NEAREST = isActive
    if not isActive then progressBarBg.Visible = false end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "INSTA GRAB " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

createFeature("SPEED BOOSTER", true, function(isActive)
    speedActive = isActive
    if isActive then
        startSpeed()
    else
        stopSpeed()
    end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "SPEED " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

createFeature("SPIN BOT", false, function(isActive)   -- starts OFF
    spinEnabled = isActive
    if isActive then
        enableSpin()
    else
        disableSpin()
    end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "SPIN BOT " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

createFeature("UNWALK", true, function(isActive)
    unwalkActive = isActive
    if isActive then
        if character then
            local animate = character:FindFirstChild("Animate")
            if animate then animate.Disabled = true end
            if hum then
                local animator = hum:FindFirstChildOfClass("Animator")
                if animator then
                    for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop() end
                end
            end
        end
    else
        if character then
            local animate = character:FindFirstChild("Animate")
            if animate then animate.Disabled = false end
        end
    end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "UNWALK " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

createFeature("ANTI LAG", true, function(isActive)
    antiLagEnabled = isActive
    if isActive then enableAntiLag() else disableAntiLag() end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "ANTI LAG " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

createFeature("ANTI DEATH", true, function(isActive)
    antiDeathEnabled = isActive
    if isActive then enableAntiDeath() else disableAntiDeath() end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "ANTI DEATH " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

createFeature("ANTI RAGDOLL", true, function(isActive)
    antiRagdollEnabled = isActive
    if isActive then enableAntiRagdoll() else disableAntiRagdoll() end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "ANTI RAGDOLL " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

createFeature("OPTIMIZER + XRAY", true, function(isActive)
    optimizerEnabled = isActive
    if isActive then enableOptimizer() else disableOptimizer() end
    game.StarterGui:SetCore("SendNotification", { Title = "GIGI HUB👑"; Text = "OPTIMIZER + XRAY " .. (isActive and "ON" or "OFF"); Duration = 2; })
end)

-- ========================================
-- Character Respawn Handler
-- ========================================
player.CharacterAdded:Connect(function(char)
    setupCharacter(char)
    task.wait(0.5)
    if unwalkActive then
        local animate = char:FindFirstChild("Animate")
        if animate then animate.Disabled = true end
    end
    if spinEnabled then enableSpin() end
    if antiDeathEnabled then enableAntiDeath() end
    if antiRagdollEnabled then
        if antiRagdollConnection then antiRagdollConnection:Disconnect() antiRagdollConnection = nil end
        enableAntiRagdoll()
    end
    if speedActive then stopSpeed() startSpeed() end
end)

-- ========================================
-- INITIALIZE - Start active features
-- ========================================
initializeScanner()
autoStealLoop()

task.spawn(function()
    task.wait(1.5)
    -- Start all features that were ON by default
    INSTA_GRAB_CONFIG.AUTO_STEAL_NEAREST = true
    startSpeed()
    enableAntiLag()
    enableAntiDeath()
    enableAntiRagdoll()
    enableOptimizer()
    enableESP()

    -- Unwalk
    if character then
        local animate = character:FindFirstChild("Animate")
        if animate then animate.Disabled = true end
        if hum then
            local animator = hum:FindFirstChildOfClass("Animator")
            if animator then
                for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop() end
            end
        end
    end
end)

game.StarterGui:SetCore("SendNotification", {
    Title = "GIGI HUB 👑";
    Text = "Todos los features activados! (Spin Bot = OFF)";
    Duration = 3;
})

print("========================================")
print("GIGI HUB 👑 - Loaded")
print("INSTA GRAB | SPEED | UNWALK | ANTI LAG")
print("ANTI DEATH | ANTI RAGDOLL | OPTIMIZER+XRAY | ESP")
print("SPIN BOT = OFF por defecto")
print("Click ✕ para minimizar | Click GH para volver")
print("========================================")

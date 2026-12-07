-- ==========================================
-- JV MENU PRO | MURDER MYSTERY 2
-- Executor: Delta (Otimizado para Delta)
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedFirst = getgenv().ReplicatedFirst or game:ReplicatedFirst

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Camera = workspace.CurrentCamera
local VirtualUser = LocalPlayer:WaitForChild("VirtualUser")

-- ==========================================
-- CONFIG & STATE
-- ==========================================
local Config = {
    -- Combat
    AutoKill = true,
    KillAuraRange = 30,
    Headshot = true,
    AutoCrit = true,
    AimFOV = 10, -- Campo de visão do aimbot
    
    -- Movement
    Speed = 16,
    JumpPower = 50,
    NoClip = false,
    
    -- Utilities
    ESP = true,
    ESPInnocent = Color3.fromRGB(0, 255, 128),
    ESPAssassin = Color3.fromRGB(255, 50, 50),
    ESPDetective = Color3.fromRGB(50, 100, 255),
    ESPDistance = true,
    
    -- Flings
    FlingEnabled = false,
    FlingDirection = "Forward", -- Forward, Left, Right, Up, Down
    FlingPower = 100,
    
    -- Game Logic
    GodMode = false,
    AutoVote = true,
    VoteTarget = "Correct", -- Correct, Wrong, Random
    AutoPick = false,
    
    -- UI
    Minimized = false
}

local State = {
    IsRunning = true,
    LastAttack = tick(),
    AttackCooldown = 0.22, -- MM2 base attack speed
    CurrentTarget = nil,
    IsDragging = false,
    DragStart = Vector2.zero,
    FrameStartPos = Vector2.zero,
    RoundEnd = false
}

-- ==========================================
-- UI FRAMEWORK (PRO)
-- ==========================================
local function CreateInstance(className, properties, children)
    local instance = Instance.new(className)
    if properties then
        for i, v in pairs(properties) do
            instance[i] = v
        end
    end
    if children then
        for i, v in pairs(children) do
            v.Parent = instance
        end
    end
    return instance
end

local function CreateUI(parent, className, props)
    local obj = CreateInstance(className, props)
    obj.Parent = parent
    return obj
end

local function CreateTextButton(parent, text, props)
    local btn = CreateUI(parent, "TextButton", {
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.fromRGB(45, 45, 45),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextScaled = true,
        Size = UDim2.new(0, 120, 0, 30),
        AutoButtonColor = true
    })
    if props then
        for i, v in pairs(props) do
            btn[i] = v
        end
    end
    return btn
end

local function CreateTextLabel(parent, text, props)
    local label = CreateUI(parent, "TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextScaled = true,
        Size = UDim2.new(0, 120, 0, 20),
        BorderSizePixel = 0
    })
    if props then
        for i, v in pairs(props) do
            label[i] = v
        end
    end
    return label
end

local function CreateFrame(parent, props)
    local frame = CreateUI(parent, "Frame", {
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        BorderSizePixel = 0,
        Size = UDim2.new(0,

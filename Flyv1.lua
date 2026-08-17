--[[
    GLASS FLY MENU — Script de vol avec menu style "verre" (iOS)
    ------------------------------------------------------------
    INSTALLATION :
    1. Dans Roblox Studio, ouvre l'Explorer.
    2. Place ce script dans StarterPlayer > StarterPlayerScripts
       en tant que LocalScript.
    3. Lance le jeu (Play). Un bouton flottant "+" apparaît en bas
       à droite : clique dessus pour ouvrir le menu.

    FONCTIONNALITÉS :
    - Interrupteur (switch) pour activer/désactiver le vol
    - Slider pour choisir la vitesse (10 à 300 studs/s)
    - 4 préréglages de vitesse rapides
    - Menu déplaçable (glisser la barre du haut)
    - Menu redimensionnable (glisser le coin bas-droit)
    - Noclip automatique activé pendant le vol
    - Animations façon iOS (ressort, fondu, pop du bouton)
    - Touche F = raccourci pour activer/désactiver le vol
    - Espace = monter, Maj (Shift) = descendre
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--============================================================
-- CONFIGURATION
--============================================================
local CONFIG = {
    MinSpeed = 10,
    MaxSpeed = 300,
    DefaultSpeed = 60,
    MinFrameSize = Vector2.new(260, 260),
    MaxFrameSize = Vector2.new(520, 520),
}

local COLORS = {
    Glass = Color3.fromRGB(28, 28, 33),
    Stroke = Color3.fromRGB(255, 255, 255),
    Accent = Color3.fromRGB(10, 132, 255),
    Green = Color3.fromRGB(52, 199, 89),
    Text = Color3.fromRGB(245, 245, 245),
    SubText = Color3.fromRGB(170, 170, 180),
    Track = Color3.fromRGB(70, 70, 76),
    PresetBg = Color3.fromRGB(50, 50, 56),
}

--============================================================
-- OUTIL DE CRÉATION D'INSTANCES
--============================================================
local function create(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

local function addPressFeedback(button)
    local scale = Instance.new("UIScale")
    scale.Parent = button
    button.MouseButton1Down:Connect(function()
        TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Scale = 0.93 }):Play()
    end)
    local function release()
        TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
    end
    button.MouseButton1Up:Connect(release)
    button.MouseLeave:Connect(release)
end

--============================================================
-- CONSTRUCTION DE L'INTERFACE
--============================================================
local screenGui = create("ScreenGui", {
    Name = "GlassFlyMenu",
    ResetOnSpawn = false,
    DisplayOrder = 50,
})

-- ===== BOUTON FLOTTANT (ouvrir/fermer) =====
local fabButton = create("TextButton", {
    Name = "FAB",
    Size = UDim2.fromOffset(56, 56),
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -24, 1, -24),
    BackgroundColor3 = COLORS.Accent,
    BackgroundTransparency = 0.1,
    Text = "+",
    TextColor3 = COLORS.Text,
    TextSize = 30,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Parent = screenGui,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
    create("UIStroke", { Color = COLORS.Stroke, Transparency = 0.75, Thickness = 1 }),
})
addPressFeedback(fabButton)

-- ===== FENÊTRE PRINCIPALE (verre) =====
local mainFrame = create("CanvasGroup", {
    Name = "MainFrame",
    Size = UDim2.fromOffset(300, 360),
    Position = UDim2.new(0.5, -150, 0.5, -180),
    BackgroundColor3 = COLORS.Glass,
    BackgroundTransparency = 0.12,
    GroupTransparency = 1,
    Visible = false,
    Parent = screenGui,
}, {
    create("UICorner", { CornerRadius = UDim.new(0, 20) }),
    create("UIStroke", { Color = COLORS.Stroke, Transparency = 0.82, Thickness = 1 }),
    create("UIGradient", {
        Rotation = 60,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.5, 0.97),
            NumberSequenceKeypoint.new(1, 0.88),
        }),
    }),
})
local mainScale = create("UIScale", { Scale = 0.001, Parent = mainFrame })

-- Barre du haut (zone de déplacement)
local topBar = create("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundTransparency = 1,
    Active = true,
    Parent = mainFrame,
})

create("TextLabel", {
    Text = "Vol",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = COLORS.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 0),
    Size = UDim2.new(1, -60, 1, 0),
    Parent = topBar,
})

local closeButton = create("TextButton", {
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextColor3 = COLORS.Text,
    BackgroundColor3 = COLORS.Track,
    BackgroundTransparency = 0.3,
    AutoButtonColor = false,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.fromOffset(26, 26),
    Parent = topBar,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
})
addPressFeedback(closeButton)

-- Zone de contenu
local content = create("Frame", {
    Name = "Content",
    Position = UDim2.new(0, 0, 0, 44),
    Size = UDim2.new(1, 0, 1, -44),
    BackgroundTransparency = 1,
    Parent = mainFrame,
})
create("UIPadding", {
    PaddingLeft = UDim.new(0, 16),
    PaddingRight = UDim.new(0, 16),
    PaddingTop = UDim.new(0, 6),
    PaddingBottom = UDim.new(0, 12),
    Parent = content,
})
create("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 16),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = content,
})

-- ----- Ligne interrupteur Vol -----
local switchRow = create("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    LayoutOrder = 1,
    Parent = content,
})
create("TextLabel", {
    Text = "Activer le vol",
    Font = Enum.Font.Gotham,
    TextSize = 15,
    TextColor3 = COLORS.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Size = UDim2.new(0.6, 0, 1, 0),
    Parent = switchRow,
})
local switchTrack = create("TextButton", {
    Text = "",
    AutoButtonColor = false,
    BackgroundColor3 = COLORS.Track,
    Size = UDim2.fromOffset(46, 26),
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, 0, 0.5, 0),
    Parent = switchRow,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
})
local switchKnob = create("Frame", {
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    Size = UDim2.fromOffset(22, 22),
    Position = UDim2.new(0, 2, 0.5, -11),
    Parent = switchTrack,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

-- ----- Section vitesse -----
local speedSection = create("Frame", {
    Size = UDim2.new(1, 0, 0, 74),
    BackgroundTransparency = 1,
    LayoutOrder = 2,
    Parent = content,
})
local speedLabel = create("TextLabel", {
    Text = "Vitesse : " .. CONFIG.DefaultSpeed .. " studs/s",
    Font = Enum.Font.Gotham,
    TextSize = 14,
    TextColor3 = COLORS.SubText,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 20),
    Parent = speedSection,
})
local sliderTrack = create("Frame", {
    BackgroundColor3 = COLORS.Track,
    Position = UDim2.new(0, 0, 0, 32),
    Size = UDim2.new(1, 0, 0, 6),
    Parent = speedSection,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
})
local sliderFill = create("Frame", {
    BackgroundColor3 = COLORS.Accent,
    Size = UDim2.new(0, 0, 1, 0),
    Parent = sliderTrack,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
})
local sliderKnob = create("Frame", {
    BackgroundColor3 = Color

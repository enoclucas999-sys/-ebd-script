-- ══════════════════════════════════════════════════════
--  Exército Brasileiro Delta  |  EBD Script  |  v2.0
--  Mobile + PC  |  Delta Executor
--  Features: Key Screen · Aimbot · Burlas · Routes
-- ══════════════════════════════════════════════════════

-- ─────────────────────────────────────────────
-- SERVICES
-- ─────────────────────────────────────────────
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local Camera           = workspace.CurrentCamera
local LocalPlayer      = Players.LocalPlayer

-- ─────────────────────────────────────────────
-- DETECÇÃO DE PLATAFORMA
-- ─────────────────────────────────────────────
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- ─────────────────────────────────────────────
-- KEY SYSTEM
-- Troque VALID_KEY pela sua key real.
-- Funciona com qualquer string que você definir.
-- ─────────────────────────────────────────────
local VALID_KEY = "EBD-FREE-2025"   -- ← mude aqui

-- ─────────────────────────────────────────────
-- CONFIG
-- ─────────────────────────────────────────────
local Config = {
    AimbotEnabled  = false,
    AimbotFOV      = 300,
    AimbotPart     = "Head",
    AimbotSmooth   = 0.15,
    ShowFOV        = true,
    NoclipEnabled  = false,
    SpeedEnabled   = false,
    SpeedValue     = 36,
    InfiniteJump   = false,
    RouteSmooth    = 0.08,
    Recording      = false,
    RecordInterval = 0.3,
}

local State = {
    RunningRoute  = false,
    StopRoute     = false,
    RecordedRoute = {},
    LastRecord    = 0,
    FOVCircle     = nil,
    AimbotActive  = false,
    KeyValidated  = false,
}

-- ─────────────────────────────────────────────
-- HELPERS
-- ─────────────────────────────────────────────
local function getChar()  return LocalPlayer.Character end
local function getHRP()   local c=getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum()   local c=getChar() return c and c:FindFirstChildOfClass("Humanoid") end

local function setCollision(state)
    local c = getChar()
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = state end
    end
end

local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(60,60,80)
    s.Thickness = thickness or 1
    s.Parent = parent
    return s
end

local function tween(obj, props, t, style)
    TweenService:Create(obj, TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad), props):Play()
end

-- ─────────────────────────────────────────────
-- SCREENGUIA RAIZ
-- ─────────────────────────────────────────────
local SG = Instance.new("ScreenGui")
SG.Name           = "EBD_v2"
SG.ResetOnSpawn   = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.IgnoreGuiInset = true
SG.Parent         = game:GetService("CoreGui")

-- ══════════════════════════════════════════════
--  KEY SCREEN
-- ══════════════════════════════════════════════

local KeyScreen = Instance.new("Frame")
KeyScreen.Size            = UDim2.new(1, 0, 1, 0)
KeyScreen.BackgroundColor3= Color3.fromRGB(8, 8, 14)
KeyScreen.BorderSizePixel = 0
KeyScreen.ZIndex          = 10
KeyScreen.Parent          = SG

-- fundo gradient sutil
local bg = Instance.new("UIGradient")
bg.Color    = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(14, 14, 24)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8,  8,  14)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(14, 8,  20)),
})
bg.Rotation = 135
bg.Parent   = KeyScreen

-- card central
local Card = Instance.new("Frame")
Card.Size            = isMobile
    and UDim2.new(0.9, 0, 0, 420)
    or  UDim2.new(0, 400, 0, 420)
Card.AnchorPoint     = Vector2.new(0.5, 0.5)
Card.Position        = UDim2.new(0.5, 0, 0.5, 0)
Card.BackgroundColor3= Color3.fromRGB(16, 16, 26)
Card.BorderSizePixel = 0
Card.ZIndex          = 11
Card.Parent          = KeyScreen
corner(Card, 18)
stroke(Card, Color3.fromRGB(50, 50, 80), 1.5)

-- linha topo vermelha
local TopBar = Instance.new("Frame")
TopBar.Size            = UDim2.new(1, 0, 0, 5)
TopBar.BackgroundColor3= Color3.fromRGB(220, 30, 30)
TopBar.BorderSizePixel = 0
TopBar.ZIndex          = 12
TopBar.Parent          = Card

local topGrad = Instance.new("UIGradient")
topGrad.Color  = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(220, 30, 30)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 80, 80)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(220, 30, 30)),
})
topGrad.Parent = TopBar

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 18)
topCorner.Parent = TopBar

-- ícone / logo
local IconFrame = Instance.new("Frame")
IconFrame.Size            = UDim2.new(0, 72, 0, 72)
IconFrame.Position        = UDim2.new(0.5, -36, 0, 24)
IconFrame.BackgroundColor3= Color3.fromRGB(220, 30, 30)
IconFrame.BorderSizePixel = 0
IconFrame.ZIndex          = 12
IconFrame.Parent          = Card
corner(IconFrame, 20)

local IconLbl = Instance.new("TextLabel")
IconLbl.Size            = UDim2.new(1, 0, 1, 0)
IconLbl.BackgroundTransparency = 1
IconLbl.Text            = "⚔"
IconLbl.TextSize        = 32
IconLbl.Font            = Enum.Font.GothamBold
IconLbl.TextColor3      = Color3.fromRGB(255, 255, 255)
IconLbl.ZIndex          = 13
IconLbl.Parent          = IconFrame

-- título
local KeyTitle = Instance.new("TextLabel")
KeyTitle.Size            = UDim2.new(1, -40, 0, 32)
KeyTitle.Position        = UDim2.new(0, 20, 0, 108)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text            = "Exército Brasileiro Delta"
KeyTitle.TextColor3      = Color3.fromRGB(255, 255, 255)
KeyTitle.TextSize        = isMobile and 18 or 20
KeyTitle.Font            = Enum.Font.GothamBold
KeyTitle.TextXAlignment  = Enum.TextXAlignment.Center
KeyTitle.ZIndex          = 12
KeyTitle.Parent          = Card

local KeySub = Instance.new("TextLabel")
KeySub.Size            = UDim2.new(1, -40, 0, 22)
KeySub.Position        = UDim2.new(0, 20, 0, 140)
KeySub.BackgroundTransparency = 1
KeySub.Text            = "ACESSO EBD  ·  v2.0"
KeySub.TextColor3      = Color3.fromRGB(120, 120, 150)
KeySub.TextSize        = 12
KeySub.Font            = Enum.Font.Gotham
KeySub.TextXAlignment  = Enum.TextXAlignment.Center
KeySub.ZIndex          = 12
KeySub.Parent          = Card

-- game badge
local GameBadge = Instance.new("Frame")
GameBadge.Size            = UDim2.new(0, 220, 0, 32)
GameBadge.Position        = UDim2.new(0.5, -110, 0, 172)
GameBadge.BackgroundColor3= Color3.fromRGB(22, 22, 36)
GameBadge.BorderSizePixel = 0
GameBadge.ZIndex          = 12
GameBadge.Parent          = Card
corner(GameBadge, 8)
stroke(GameBadge, Color3.fromRGB(50,50,80))

local dot = Instance.new("Frame")
dot.Size            = UDim2.new(0, 8, 0, 8)
dot.Position        = UDim2.new(0, 10, 0.5, -4)
dot.BackgroundColor3= Color3.fromRGB(0, 220, 80)
dot.BorderSizePixel = 0
dot.ZIndex          = 13
dot.Parent          = GameBadge
corner(dot, 4)

local GameLbl = Instance.new("TextLabel")
GameLbl.Size            = UDim2.new(1, -28, 1, 0)
GameLbl.Position        = UDim2.new(0, 24, 0, 0)
GameLbl.BackgroundTransparency = 1
GameLbl.Text            = "Exército Brasileiro RP"
GameLbl.TextColor3      = Color3.fromRGB(200, 200, 220)
GameLbl.TextSize        = 13
GameLbl.Font            = Enum.Font.Gotham
GameLbl.TextXAlignment  = Enum.TextXAlignment.Left
GameLbl.ZIndex          = 13
GameLbl.Parent          = GameBadge

-- input key
local KeyBox = Instance.new("Frame")
KeyBox.Size            = UDim2.new(1, -40, 0, 48)
KeyBox.Position        = UDim2.new(0, 20, 0, 218)
KeyBox.BackgroundColor3= Color3.fromRGB(22, 22, 36)
KeyBox.BorderSizePixel = 0
KeyBox.ZIndex          = 12
KeyBox.Parent          = Card
corner(KeyBox, 10)
stroke(KeyBox, Color3.fromRGB(55, 55, 85), 1.5)

local LockIcon = Instance.new("TextLabel")
LockIcon.Size            = UDim2.new(0, 36, 1, 0)
LockIcon.BackgroundTransparency = 1
LockIcon.Text            = "🔑"
LockIcon.TextSize        = 18
LockIcon.Font            = Enum.Font.Gotham
LockIcon.ZIndex          = 13
LockIcon.Parent          = KeyBox

local KeyInput = Instance.new("TextBox")
KeyInput.Size            = UDim2.new(1, -44, 1, -2)
KeyInput.Position        = UDim2.new(0, 40, 0, 1)
KeyInput.BackgroundTransparency = 1
KeyInput.PlaceholderText = "Cole sua key aqui..."
KeyInput.PlaceholderColor3 = Color3.fromRGB(80, 80, 110)
KeyInput.Text            = ""
KeyInput.TextColor3      = Color3.fromRGB(220, 220, 240)
KeyInput.TextSize        = isMobile and 13 or 14
KeyInput.Font            = Enum.Font.GothamMono
KeyInput.ClearTextOnFocus= false
KeyInput.ZIndex          = 13
KeyInput.Parent          = KeyBox

-- status
local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size            = UDim2.new(1, -40, 0, 22)
StatusLbl.Position        = UDim2.new(0, 20, 0, 272)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text            = ""
StatusLbl.TextColor3      = Color3.fromRGB(220, 60, 60)
StatusLbl.TextSize        = 12
StatusLbl.Font            = Enum.Font.Gotham
StatusLbl.TextXAlignment  = Enum.TextXAlignment.Left
StatusLbl.ZIndex          = 12
StatusLbl.Parent          = Card

-- botão Validar
local ValidBtn = Instance.new("TextButton")
ValidBtn.Size            = UDim2.new(0.52, -26, 0, 48)
ValidBtn.Position        = UDim2.new(0, 20, 0, 300)
ValidBtn.BackgroundColor3= Color3.fromRGB(240, 240, 245)
ValidBtn.Text            = "▶  Validar"
ValidBtn.TextColor3      = Color3.fromRGB(10, 10, 20)
ValidBtn.TextSize        = isMobile and 14 or 15
ValidBtn.Font            = Enum.Font.GothamBold
ValidBtn.ZIndex          = 12
ValidBtn.Parent          = Card
corner(ValidBtn, 10)

-- botão Key Grátis
local FreeBtn = Instance.new("TextButton")
FreeBtn.Size            = UDim2.new(0.48, -14, 0, 48)
FreeBtn.Position        = UDim2.new(0.52, 6, 0, 300)
FreeBtn.BackgroundColor3= Color3.fromRGB(22, 22, 36)
FreeBtn.Text            = "🔗  Key Grátis"
FreeBtn.TextColor3      = Color3.fromRGB(200, 200, 220)
FreeBtn.TextSize        = isMobile and 13 or 14
FreeBtn.Font            = Enum.Font.Gotham
FreeBtn.ZIndex          = 12
FreeBtn.Parent          = Card
corner(FreeBtn, 10)
stroke(FreeBtn, Color3.fromRGB(55, 55, 85))

-- aviso salvar
local SaveNote = Instance.new("TextLabel")
SaveNote.Size            = UDim2.new(1, -40, 0, 20)
SaveNote.Position        = UDim2.new(0, 20, 0, 358)
SaveNote.BackgroundTransparency = 1
SaveNote.Text            = "A key será salva após a validação."
SaveNote.TextColor3      = Color3.fromRGB(80, 80, 110)
SaveNote.TextSize        = 11
SaveNote.Font            = Enum.Font.Gotham
SaveNote.TextXAlignment  = Enum.TextXAlignment.Center
SaveNote.ZIndex          = 12
SaveNote.Parent          = Card

-- key link (mude para o seu link de key real)
FreeBtn.MouseButton1Click:Connect(function()
    setclipboard("https://linkvertise.com/SUA_KEY_AQUI")
    StatusLbl.Text      = "• Link copiado! Cole no navegador."
    StatusLbl.TextColor3= Color3.fromRGB(80, 200, 120)
end)

-- ─────────────────────────────────────────────
-- VALIDAÇÃO
-- ─────────────────────────────────────────────
local function openMainGUI() end  -- declarado abaixo

ValidBtn.MouseButton1Click:Connect(function()
    local typed = KeyInput.Text:gsub("%s", "")
    if typed == VALID_KEY then
        StatusLbl.Text       = "• Key válida! Carregando..."
        StatusLbl.TextColor3 = Color3.fromRGB(80, 200, 120)
        tween(Card, { Position = UDim2.new(0.5, 0, -0.6, 0) }, 0.4, Enum.EasingStyle.Back)
        task.wait(0.5)
        KeyScreen:Destroy()
        State.KeyValidated = true
        openMainGUI()
    else
        StatusLbl.Text       = "• Key incorreta ou inválida"
        StatusLbl.TextColor3 = Color3.fromRGB(220, 60, 60)
        stroke(KeyBox, Color3.fromRGB(220, 60, 60), 2)
        task.delay(1.5, function()
            stroke(KeyBox, Color3.fromRGB(55, 55, 85), 1.5)
        end)
    end
end)

-- ══════════════════════════════════════════════
--  MAIN GUI  (abre após validação)
-- ══════════════════════════════════════════════

-- ─────────────────────────────────────────────
-- AIMBOT
-- ─────────────────────────────────────────────
if Drawing then
    State.FOVCircle           = Drawing.new("Circle")
    State.FOVCircle.Visible   = false
    State.FOVCircle.Radius    = Config.AimbotFOV
    State.FOVCircle.Color     = Color3.fromRGB(255, 100, 100)
    State.FOVCircle.Thickness = 1.5
    State.FOVCircle.Filled    = false
    State.FOVCircle.NumSides  = 64
end

local function getBestTarget()
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local best, bd = nil, Config.AimbotFOV
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        local c = p.Character
        if not c then continue end
        local part = c:FindFirstChild(Config.AimbotPart) or c:FindFirstChild("HumanoidRootPart")
        if not part then continue end
        local hum = c:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        local sp, vis = Camera:WorldToViewportPoint(part.Position)
        if vis then
            local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
            if d < bd then bd, best = d, p end
        end
    end
    return best
end

-- PC: segura Q
UserInputService.InputBegan:Connect(function(i, g)
    if g then return end
    if i.KeyCode == Enum.KeyCode.Q then State.AimbotActive = true end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Q then State.AimbotActive = false end
end)

RunService.RenderStepped:Connect(function()
    if not State.KeyValidated then return end
    if State.FOVCircle then
        State.FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        State.FOVCircle.Radius   = Config.AimbotFOV
        State.FOVCircle.Visible  = Config.ShowFOV and Config.AimbotEnabled
    end
    if not Config.AimbotEnabled then return end
    -- mobile: sempre ativo; PC: hold Q
    if not isMobile and not State.AimbotActive then return end
    local target = getBestTarget()
    if not target then return end
    local c = target.Character
    if not c then return end
    local part = c:FindFirstChild(Config.AimbotPart) or c:FindFirstChild("HumanoidRootPart")
    if not part then return end
    Camera.CFrame = Camera.CFrame:Lerp(
        CFrame.lookAt(Camera.CFrame.Position, part.Position),
        Config.AimbotSmooth
    )
end)

-- ─────────────────────────────────────────────
-- BURLAS
-- ─────────────────────────────────────────────
RunService.Stepped:Connect(function()
    if Config.NoclipEnabled then setCollision(false) end
end)

RunService.Heartbeat:Connect(function()
    local hum = getHum()
    if not hum then return end
    if Config.SpeedEnabled and not State.RunningRoute then
        hum.WalkSpeed = Config.SpeedValue
    elseif not State.RunningRoute then
        hum.WalkSpeed = 16
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump then
        local hum = getHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ─────────────────────────────────────────────
-- ROTAS
-- ─────────────────────────────────────────────
--[[
    COMO USAR O GRAVADOR:
    1. Clique em "⏺ Gravar" na GUI
    2. Percorra o caminho desejado
    3. Clique em "⏹ Parar" — a tabela aparece no console
    4. Cole os Vector3 no bloco de rota correspondente

    Estrutura de waypoint:
    { pos=Vector3, speed=number, jump=bool, noclip=bool, delay=number }
]]

local Routes = {

    -- ══ SEM BURLAS ══════════════════════════════
    { name="Rota A — Sem Burlas",  burla=false, waypoints={
        { pos=Vector3.new(  0, 5,   0), speed=50, jump=false, delay=0   },
        { pos=Vector3.new( 12, 5,   0), speed=50, jump=false, delay=0   },
        { pos=Vector3.new( 24, 5,  -8), speed=50, jump=true,  delay=0.1 },
        { pos=Vector3.new( 36,11,  -8), speed=50, jump=false, delay=0   },
        { pos=Vector3.new( 48,11,   0), speed=50, jump=true,  delay=0.1 },
        { pos=Vector3.new( 60, 5,   8), speed=50, jump=false, delay=0   },
    }},

    { name="Rota B — Sem Burlas",  burla=false, waypoints={
        { pos=Vector3.new(  0, 5,   0), speed=46, jump=false, delay=0   },
        { pos=Vector3.new(  8, 5,  12), speed=46, jump=true,  delay=0.1 },
        { pos=Vector3.new( 16, 9,  20), speed=46, jump=false, delay=0   },
        { pos=Vector3.new( 32, 9,  28), speed=46, jump=false, delay=0   },
        { pos=Vector3.new( 48, 5,  32), speed=46, jump=true,  delay=0.1 },
        { pos=Vector3.new( 64, 5,  28), speed=46, jump=false, delay=0   },
    }},

    { name="Duas Torres — Sem Burlas", burla=false, waypoints={
        { pos=Vector3.new(  0, 5,   0), speed=50, jump=false, delay=0    },
        { pos=Vector3.new( 10, 5,   0), speed=50, jump=false, delay=0    },
        { pos=Vector3.new( 10,14,   0), speed=50, jump=true,  delay=0.1  },
        { pos=Vector3.new( 10,24,   0), speed=50, jump=true,  delay=0.1  },
        { pos=Vector3.new( 10,36,   0), speed=50, jump=true,  delay=0.15 },
        { pos=Vector3.new( 10,42,   0), speed=40, jump=false, delay=0.2  },
        { pos=Vector3.new( 10,42,  20), speed=40, jump=false, delay=0    },
        { pos=Vector3.new( 10,42,  40), speed=40, jump=false, delay=0.1  },
        { pos=Vector3.new( 10,32,  40), speed=50, jump=false, delay=0    },
        { pos=Vector3.new( 10,22,  40), speed=50, jump=false, delay=0    },
        { pos=Vector3.new( 10,12,  40), speed=50, jump=false, delay=0    },
        { pos=Vector3.new( 10, 5,  40), speed=50, jump=false, delay=0    },
    }},

    -- ══ COM BURLAS ══════════════════════════════
    { name="Rota A — Com Burlas",  burla=true, waypoints={
        { pos=Vector3.new(  0, 5,   0), speed=80, noclip=true,  jump=false, delay=0 },
        { pos=Vector3.new( 20, 5,   0), speed=80, noclip=true,  jump=false, delay=0 },
        { pos=Vector3.new( 36, 5, -10), speed=80, noclip=true,  jump=false, delay=0 },
        { pos=Vector3.new( 50,13, -10), speed=80, noclip=false, jump=false, delay=0 },
        { pos=Vector3.new( 64, 5,   8), speed=80, noclip=false, jump=false, delay=0 },
    }},

    { name="Rota B — Speed Boost", burla=true, waypoints={
        { pos=Vector3.new(  0, 5,   0), speed=90, noclip=false, jump=true,  delay=0.05 },
        { pos=Vector3.new( 18, 5,  10), speed=90, noclip=false, jump=true,  delay=0.05 },
        { pos=Vector3.new( 36, 5,  20), speed=90, noclip=true,  jump=false, delay=0    },
        { pos=Vector3.new( 56, 5,  10), speed=90, noclip=true,  jump=false, delay=0    },
        { pos=Vector3.new( 72, 5,   0), speed=90, noclip=false, jump=false, delay=0    },
    }},

    { name="Duas Torres — Com Burlas", burla=true, waypoints={
        { pos=Vector3.new(  0, 5,   0), speed=90, noclip=true, jump=false, delay=0   },
        { pos=Vector3.new( 10,42,   0), speed=90, noclip=true, jump=false, delay=0.1 },
        { pos=Vector3.new( 10,42,  40), speed=90, noclip=true, jump=false, delay=0.1 },
        { pos=Vector3.new( 10, 5,  40), speed=90, noclip=true, jump=false, delay=0   },
    }},
}

-- ─────────────────────────────────────────────
-- EXECUTOR DE ROTA
-- ─────────────────────────────────────────────
local function executeRoute(route)
    if State.RunningRoute then return end
    State.RunningRoute = true
    State.StopRoute    = false

    for _, wp in ipairs(route.waypoints) do
        if State.StopRoute then break end
        local hrp = getHRP()
        local hum = getHum()
        if not hrp or not hum then break end

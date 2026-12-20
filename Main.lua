-- Cute Hub | LocalScript: GUI arrastável (paisagem) com abas Combat / Farm (Farm + Chests) / Stats / Teleports / Visuals / Player / Settings (v7: animação de abertura + personalização)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer

-- só roda nesse jogo (PlaceId); em qualquer outro a GUI nem é criada
local ALLOWED_PLACE_ID = 75616037906915
if game.PlaceId ~= ALLOWED_PLACE_ID then
	warn("[CombatGui] Wrong game (PlaceId " .. tostring(game.PlaceId) .. "), GUI not loaded.")
	return
end

-- ================= CONFIG =================
local MIN_DELAY = 0  -- segundos entre cada soco (0 = mais rápido possível)
local MAX_DELAY = 1  -- segundos entre cada soco (mais lento)
local delay = 0.1

-- Farm
local FARM_HEIGHT = 10   -- altura (studs) acima do inimigo
local FARM_ALTERNATE = false -- true = alterna "em cima" <-> "no inimigo"; false = fica direto no inimigo
local FARM_ALT_TIME = 0.25 -- segundos entre alternar (só se FARM_ALTERNATE = true)
local FARM_SPEED = 120   -- velocidade de voo (studs por segundo)

-- Quests / inimigos por level (do maior minLevel para o menor)
local QUEST_LEVELS = {
	-- Fountain City (nomes das quests "FountainQuest" 1/2 confirmados; o 3 e os do Upper Skylands abaixo seguem o padrão do jogo, confira no console F9)
	{minLevel = 650, quest = "FountainQuest",  number = 2, enemy = "Galley Captain",   spawn = Vector3.new(5910, 38, 3991)},
	{minLevel = 625, quest = "FountainQuest",  number = 1, enemy = "Galley Pirate",    spawn = Vector3.new(5910, 38, 3991)},
	-- Upper Skylands
	{minLevel = 550, quest = "SkyExp2Quest",   number = 2, enemy = "Royal Soldier",    spawn = Vector3.new(-7822, 5606, -1458)},
	{minLevel = 525, quest = "SkyExp2Quest",   number = 1, enemy = "Royal Squad",      spawn = Vector3.new(-7822, 5606, -1458)},
	{minLevel = 475, quest = "SkyExp1Quest",   number = 2, enemy = "Shanda",           spawn = Vector3.new(-4663, 862, -1778)},
	{minLevel = 450, quest = "SkyExp1Quest",   number = 1, enemy = "God's Guard",      spawn = Vector3.new(-4663, 862, -1778)},
	-- Underwater City
	{minLevel = 400, quest = "FishmanQuest",   number = 2, enemy = "Fishman Commando", spawn = Vector3.new(61118, 19, 1567)},
	{minLevel = 375, quest = "FishmanQuest",   number = 1, enemy = "Fishman Warrior",  spawn = Vector3.new(61118, 19, 1567)},
	-- Magma Village
	{minLevel = 325, quest = "MagmaQuest",     number = 2, enemy = "Military Spy",     spawn = Vector3.new(-5324, 9, 8521)},
	{minLevel = 300, quest = "MagmaQuest",     number = 1, enemy = "Military Soldier", spawn = Vector3.new(-5324, 9, 8521)},
	-- Colosseum
	{minLevel = 275, quest = "ColosseumQuest", number = 2, enemy = "Gladiator",        spawn = Vector3.new(-1577, 8, -2988)},
	{minLevel = 250, quest = "ColosseumQuest", number = 1, enemy = "Toga Warrior",     spawn = Vector3.new(-1872, 49, -2913)},
	-- Prison (levels 190-249)
	{minLevel = 210, quest = "PrisonerQuest",  number = 2, enemy = "Dangerous Prisoner", spawn = Vector3.new(5099, 1, 1055)},
	{minLevel = 190, quest = "PrisonerQuest",  number = 1, enemy = "Prisoner",         spawn = Vector3.new(5099, 0, 474)},
	-- Skylands
	{minLevel = 175, quest = "SkyQuest",       number = 2, enemy = "Dark Master",      spawn = Vector3.new(-5210, 389, -2300)},
	{minLevel = 150, quest = "SkyQuest",       number = 1, enemy = "Sky Bandit",       spawn = Vector3.new(-4950, 278, -2860)},
	{minLevel = 120, quest = "MarineQuest2", number = 1, enemy = "Chief Petty Officer", spawn = Vector3.new(-4632, 21, 4415)},
	{minLevel = 100, quest = "SnowQuest",   number = 2, enemy = "Snowman",        spawn = Vector3.new(1252, 106, -1485)},
	{minLevel = 90,  quest = "SnowQuest",   number = 1, enemy = "Snow Bandit",    spawn = Vector3.new(1316, 88, -1313)},
	{minLevel = 75, quest = "DesertQuest",  number = 2, enemy = "Desert Officer", spawn = Vector3.new(1597, 2, 4356)},
	{minLevel = 60, quest = "DesertQuest",  number = 1, enemy = "Desert Bandit",  spawn = Vector3.new(910, 7, 4386)},
	-- spawn    = ponto onde o inimigo aparece (o script teleporta pra lá se ele não existir)
	-- fallback = inimigo alternativo se mesmo assim ele não spawnar
	-- ATENÇÃO: confira os nomes ("Brute", "Bobby") em workspace.Enemies e o Number do level 55
	{minLevel = 55, quest = "BuggyQuest1",  number = 2, enemy = "Bobby",        spawn = Vector3.new(-1104, 32, 4113)},
	{minLevel = 40, quest = "BuggyQuest1",  number = 2, enemy = "Brute",        spawn = Vector3.new(-1246, 15, 4302)},
	{minLevel = 30, quest = "BuggyQuest1",  number = 1, enemy = "Pirate",       spawn = Vector3.new(-1132, 5, 3835)},
	{minLevel = 15, quest = "JungleQuest",  number = 2, enemy = "Gorilla",      zone = "Jungle"},
	{minLevel = 5,  quest = "JungleQuest",  number = 1, enemy = "Monkey",       zone = "Jungle"},
	{minLevel = 0,  quest = "BanditQuest1", number = 1, enemy = "Bandit",       zone = "Bandit"},
}
local QUEST_COOLDOWN = 3 -- segundos entre tentativas de pegar a quest
-- nome do NPC em workspace.NPCs de cada quest (tem prioridade sobre a coordenada abaixo, que fica de reserva
-- caso o NPC ainda não tenha carregado). Adicione aqui os outros: QuestTable = "Nome do NPC"
-- (valor = um nome, ou uma lista de nomes: usa o primeiro que existir em workspace.NPCs)
local QUEST_NPCS = {
	BanditQuest1   = "Bandit Quest Giver",
	JungleQuest    = "Adventurer",
	BuggyQuest1    = "Pirate Adventurer",
	DesertQuest    = "Desert Adventurer",
	SnowQuest      = "Villager",
	MarineQuest2   = "Marine",
	SkyQuest       = "Sky Adventurer",
	PrisonerQuest  = {"Jail Keeper", "Head Jailer"},
	ColosseumQuest = "Colosseum Quest Giver",
	MagmaQuest     = "The Mayor",
	FishmanQuest   = {"Submerged Quest Giver 1", "Submerged Quest Giver 2", "King Neptune"},
	SkyExp1Quest   = "Mole",
	SkyExp2Quest   = "Sky Quest Giver 2",
	FountainQuest  = "Freezeburg Quest Giver",
}
-- posição do NPC de cada quest (o script teleporta até lá antes de pedir a quest, se estiver longe)
local QUEST_GIVERS = {
	SkyQuest       = Vector3.new(-4840, 717, -2620), -- Sky Bandit (1) e Dark Master (2): mesmo NPC
	BanditQuest1   = Vector3.new(1061, 16, 1548),
	JungleQuest    = Vector3.new(-1602, 37, 153),
	BuggyQuest1    = Vector3.new(-1140, 5, 3827),
	DesertQuest    = Vector3.new(897, 6, 4390),
	SnowQuest      = Vector3.new(1387, 87, -1298),
	MarineQuest2   = Vector3.new(-5035, 29, 4324),
	PrisonerQuest  = Vector3.new(5310, 1, 475),
	ColosseumQuest = Vector3.new(-1578, 7, -2984),
	MagmaQuest     = Vector3.new(-5316, 12, 8517),
	FishmanQuest   = Vector3.new(61122, 18, 1569),
	FountainQuest  = Vector3.new(5258, 38, 4050),
}
local SPAWN_WAIT = 6      -- segundos esperando no ponto de spawn antes de desistir do inimigo
local FALLBACK_TIME = 90  -- segundos usando o inimigo alternativo antes de tentar o principal de novo

-- Chests
local CHEST_WAIT = 0.35        -- segundos parado em cada baú (ajustável no slider da aba Chests)
local CHEST_PASS_DELAY = 1.5   -- segundos entre uma volta completa e a próxima
local CHEST_OFFSET = Vector3.new(0, 0, 0) -- deslocamento em relação ao baú (0 = teleporta em cima da peça)
local CHEST_WAIT_MIN = 0.05
local CHEST_WAIT_MAX = 2

-- Stats
local STAT_OPTIONS = {"Melee", "Defense", "Sword", "Gun", "Blox Fruit"}
local STAT_POINTS = 1       -- pontos por disparo (o número do remote)

-- cor do texto de cada stat (nas opções e no quadrado, fundo escuro)
local STAT_COLORS = {
	["Melee"]      = Color3.fromRGB(235, 90, 90),   -- vermelho
	["Defense"]    = Color3.fromRGB(95, 160, 245),  -- azul
	["Sword"]      = Color3.fromRGB(95, 205, 120),  -- verde
	["Gun"]        = Color3.fromRGB(230, 200, 80),  -- amarelo
	["Blox Fruit"] = Color3.fromRGB(170, 110, 235), -- roxo
}
local STAT_DELAY = 0.2      -- segundos entre cada rodada de upgrade
local autoPunch = false
local punchStep = 1 -- número do soco (1 a 4)
local running = true

-- ================= GUI BASE =================
local gui = Instance.new("ScreenGui")
gui.Name = "CombatGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- ================= TEMAS =================
local THEME_FILE = "CombatGui_theme.txt" -- só funciona se o executor tiver writefile/readfile

local THEMES = {
	-- Cute Hub: tema todo preto (mantém o nome "Cute Hub" e a logo da bolinha)
	["Cute"] = {
		bg = Color3.fromRGB(10, 10, 10), title = Color3.fromRGB(0, 0, 0), panel = Color3.fromRGB(0, 0, 0),
		btn = Color3.fromRGB(22, 22, 22), btnSel = Color3.fromRGB(48, 48, 48), accent = Color3.fromRGB(78, 78, 78),
		on = Color3.fromRGB(110, 226, 196), off = Color3.fromRGB(30, 30, 30), close = Color3.fromRGB(170, 60, 80),
		text = Color3.fromRGB(235, 235, 235), track = Color3.fromRGB(45, 45, 45), knob = Color3.fromRGB(230, 230, 230),
		stroke = Color3.fromRGB(160, 160, 160),
		titleText = Color3.fromRGB(255, 255, 255),
		ballBorder = Color3.fromRGB(0, 0, 0),       -- contorno da bolinha (preto)
		ballBg = Color3.fromRGB(0, 0, 0),           -- fundo atrás da logo da bolinha
		espColor = Color3.fromRGB(0, 0, 0),          -- ESP color when "Theme color" is on (black, matches the theme)
	},
	-- tudo preto com bordas vermelhas; também troca o nome e a logo da GUI
	["Redz Hub"] = {
		bg = Color3.fromRGB(8, 8, 8), title = Color3.fromRGB(0, 0, 0), panel = Color3.fromRGB(0, 0, 0),
		btn = Color3.fromRGB(14, 14, 14), btnSel = Color3.fromRGB(45, 0, 0), accent = Color3.fromRGB(180, 0, 0),
		on = Color3.fromRGB(150, 0, 0), off = Color3.fromRGB(14, 14, 14), close = Color3.fromRGB(120, 0, 0),
		text = Color3.fromRGB(240, 240, 240), track = Color3.fromRGB(45, 0, 0), knob = Color3.fromRGB(255, 0, 0),
		stroke = Color3.fromRGB(255, 0, 0),
		border = Color3.fromRGB(255, 0, 0),        -- borda vermelha em janela, botões e painéis
		espColor = Color3.fromRGB(255, 0, 0),      -- cor do ESP quando "Theme color" está ligado
		titleText = Color3.fromRGB(255, 255, 255),
		hubName = "Redz Hub",
		logo = "rbxassetid://88275547120392",
	},
	["Gray"] = {
		bg = Color3.fromRGB(58, 58, 62), title = Color3.fromRGB(46, 46, 50), panel = Color3.fromRGB(48, 48, 52),
		btn = Color3.fromRGB(82, 82, 87), btnSel = Color3.fromRGB(108, 108, 114), accent = Color3.fromRGB(122, 122, 132),
		on = Color3.fromRGB(72, 128, 92), off = Color3.fromRGB(70, 70, 75), close = Color3.fromRGB(150, 72, 72),
		text = Color3.fromRGB(224, 224, 228), track = Color3.fromRGB(96, 96, 101), knob = Color3.fromRGB(190, 190, 196),
		stroke = Color3.fromRGB(165, 165, 172),
	},
	["Graphite"] = {
		bg = Color3.fromRGB(30, 30, 33), title = Color3.fromRGB(22, 22, 25), panel = Color3.fromRGB(26, 26, 29),
		btn = Color3.fromRGB(50, 50, 54), btnSel = Color3.fromRGB(70, 70, 76), accent = Color3.fromRGB(90, 90, 100),
		on = Color3.fromRGB(55, 110, 75), off = Color3.fromRGB(42, 42, 46), close = Color3.fromRGB(125, 55, 55),
		text = Color3.fromRGB(210, 210, 214), track = Color3.fromRGB(65, 65, 70), knob = Color3.fromRGB(165, 165, 170),
		stroke = Color3.fromRGB(140, 140, 145),
	},
	["Dark Blue"] = {
		bg = Color3.fromRGB(28, 34, 48), title = Color3.fromRGB(20, 25, 38), panel = Color3.fromRGB(24, 30, 42),
		btn = Color3.fromRGB(44, 54, 76), btnSel = Color3.fromRGB(62, 76, 106), accent = Color3.fromRGB(70, 100, 170),
		on = Color3.fromRGB(50, 125, 95), off = Color3.fromRGB(38, 46, 66), close = Color3.fromRGB(140, 60, 70),
		text = Color3.fromRGB(205, 214, 230), track = Color3.fromRGB(58, 70, 96), knob = Color3.fromRGB(170, 182, 205),
		stroke = Color3.fromRGB(150, 165, 195),
	},
	["Dark Purple"] = {
		bg = Color3.fromRGB(36, 30, 48), title = Color3.fromRGB(28, 22, 38), panel = Color3.fromRGB(30, 25, 42),
		btn = Color3.fromRGB(58, 48, 78), btnSel = Color3.fromRGB(80, 66, 108), accent = Color3.fromRGB(120, 85, 180),
		on = Color3.fromRGB(60, 125, 95), off = Color3.fromRGB(48, 40, 64), close = Color3.fromRGB(140, 55, 75),
		text = Color3.fromRGB(218, 210, 232), track = Color3.fromRGB(72, 62, 96), knob = Color3.fromRGB(185, 172, 208),
		stroke = Color3.fromRGB(165, 150, 195),
	},
	["Dark Green"] = {
		bg = Color3.fromRGB(30, 40, 34), title = Color3.fromRGB(22, 30, 26), panel = Color3.fromRGB(26, 35, 30),
		btn = Color3.fromRGB(46, 62, 52), btnSel = Color3.fromRGB(64, 86, 72), accent = Color3.fromRGB(70, 140, 95),
		on = Color3.fromRGB(60, 150, 100), off = Color3.fromRGB(40, 54, 45), close = Color3.fromRGB(140, 60, 60),
		text = Color3.fromRGB(210, 228, 215), track = Color3.fromRGB(58, 76, 64), knob = Color3.fromRGB(172, 195, 178),
		stroke = Color3.fromRGB(150, 175, 158),
	},
}
local THEME_ORDER = {"Cute", "Redz Hub", "Gray", "Graphite", "Dark Blue", "Dark Purple", "Dark Green"}

local themeName = "Cute" -- tema padrão (se não houver um salvo)
pcall(function()
	if isfile and readfile and isfile(THEME_FILE) then
		local saved = readfile(THEME_FILE)
		if THEMES[saved] then themeName = saved end
	end
end)

local T = {} -- cores do tema atual (lidas na hora de pintar)
for k, v in pairs(THEMES[themeName]) do T[k] = v end

local restylers = {}
-- registra uma função que pinta um elemento; roda agora e a cada troca de tema
local function reg(fn, inst)
	table.insert(restylers, {fn = fn, inst = inst})
	fn()
end

local function applyTheme(name)
	local th = THEMES[name]
	if not th then return end
	themeName = name
	for k in pairs(T) do T[k] = nil end
	for k, v in pairs(th) do T[k] = v end
	local alive = {}
	for _, r in ipairs(restylers) do
		if not r.inst or r.inst:IsDescendantOf(gui) then
			r.fn()
			table.insert(alive, r)
		end
	end
	restylers = alive
end

-- ================= HELPERS DE UI =================
local orderCounter = 0

local function corner(inst, radius)
	local c = Instance.new("UICorner")
	if typeof(radius) == "UDim" then
		c.CornerRadius = radius
	else
		c.CornerRadius = UDim.new(0, radius :: any)
	end
	c.Parent = inst
	return c
end

local function newLabel(parent, text, size, pos, textSize)
	local l = Instance.new("TextLabel")
	l.Size = size
	if pos then l.Position = pos end
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = Enum.Font.FredokaOne
	l.TextSize = textSize or 13
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	reg(function() l.TextColor3 = T.text end, l)
	return l
end

-- borda do tema (só existe quando o tema define "border", ex.: Redz Hub)
local function setBorder(inst, thickness)
	local st = inst:FindFirstChild("ThemeBorder")
	if T.border then
		if not st then
			st = Instance.new("UIStroke")
			st.Name = "ThemeBorder"
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = inst
		end
		st.Thickness = thickness or 1.5
		st.Color = T.border
		st.Enabled = true
	elseif st then
		st.Enabled = false
	end
end

local function restyleButton(b)
	b.TextColor3 = b:GetAttribute("textColor") or T.text
	local on = b:GetAttribute("sel")
	b.BackgroundColor3 = on and T[b:GetAttribute("selKey") or "accent"] or T.btn
	local s = b:FindFirstChild("UIStroke") -- contorno de seleção (não é a borda do tema)
	if s then s.Color = T.stroke end
	setBorder(b)
end

-- botão/chip: fundo T.btn, ou cor de seleção quando o atributo "sel" é true
local function newButton(parent, text, size, pos, textSize, radius)
	local b = Instance.new("TextButton")
	b.Size = size
	if pos then b.Position = pos end
	b.Text = text
	b.Font = Enum.Font.FredokaOne
	b.TextSize = textSize or 13
	b.BorderSizePixel = 0
	orderCounter += 1
	b.LayoutOrder = orderCounter
	b.Parent = parent
	corner(b, radius or 6)
	reg(function() restyleButton(b) end, b)
	return b
end

local function paintSel(btn, on)
	btn:SetAttribute("sel", on and true or false)
	restyleButton(btn)
end

-- contorno de seleção (ao redor do botão, não do texto)
local function addStroke(btn)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Enabled = false
	stroke.Parent = btn
	restyleButton(btn)
	return stroke
end

-- interruptor estilo iOS: texto à esquerda e uma pílula com bolinha branca à direita
local function newToggle(parent, label, size, pos, textSize, initial, onChange)
	local b = Instance.new("TextButton")
	b.Size = size
	if pos then b.Position = pos end
	b.Font = Enum.Font.FredokaOne
	b.TextSize = textSize or 13
	b.Text = "" -- o texto fica num TextLabel próprio (UIPadding empurraria a pílula junto)
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	orderCounter += 1
	b.LayoutOrder = orderCounter
	b.Parent = parent
	corner(b, 8)

	local ph = math.clamp(size.Y.Offset - 10, 14, 22) -- altura da pílula
	local pw = math.floor(ph * 1.9 + 0.5)             -- largura da pílula

	local txt = Instance.new("TextLabel")
	txt.BackgroundTransparency = 1
	txt.Position = UDim2.new(0, 8, 0, 0)
	txt.Size = UDim2.new(1, -(pw + 22), 1, 0)
	txt.Font = Enum.Font.FredokaOne
	txt.TextSize = textSize or 13
	txt.Text = label
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.TextTruncate = Enum.TextTruncate.AtEnd
	txt.Parent = b

	local pill = Instance.new("Frame")
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.new(1, -8, 0.5, 0)
	pill.Size = UDim2.fromOffset(pw, ph)
	pill.BorderSizePixel = 0
	pill.Parent = b
	corner(pill, UDim.new(1, 0))

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Size = UDim2.fromOffset(ph - 4, ph - 4)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = pill
	corner(knob, UDim.new(1, 0))

	local tog = {value = initial and true or false, btn = b}
	local function paint(animate)
		b.BackgroundColor3 = T.btn
		txt.TextColor3 = T.text
		pill.BackgroundColor3 = tog.value and T.on or T.track
		local goal = tog.value and UDim2.new(1, -(ph - 2), 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		if animate then
			game:GetService("TweenService"):Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {Position = goal}):Play()
		else
			knob.Position = goal
		end
		setBorder(b)
	end
	function tog.set(v)
		tog.value = v and true or false
		paint(true)
	end
	b.MouseButton1Click:Connect(function()
		tog.value = not tog.value
		paint(true)
		if onChange then onChange(tog.value) end
	end)
	reg(function() paint(false) end, b)
	return tog
end

-- slider horizontal; onAlpha(0..1) é chamado enquanto arrasta
local function newSlider(parent, barPos, onAlpha, fillColor)
	local barF = Instance.new("Frame")
	barF.Size = UDim2.new(1, -16, 0, 8)
	barF.Position = barPos
	barF.BorderSizePixel = 0
	barF.Parent = parent
	corner(barF, UDim.new(1, 0))

	local fillF = Instance.new("Frame")
	fillF.BorderSizePixel = 0
	fillF.Parent = barF
	corner(fillF, UDim.new(1, 0))

	local knobF = Instance.new("Frame")
	knobF.Size = UDim2.new(0, 16, 0, 16)
	knobF.AnchorPoint = Vector2.new(0.5, 0.5)
	knobF.BorderSizePixel = 0
	knobF.Parent = barF
	corner(knobF, UDim.new(1, 0))

	reg(function()
		barF.BackgroundColor3 = T.track
		fillF.BackgroundColor3 = fillColor or T.accent
		knobF.BackgroundColor3 = T.knob
	end, barF)

	local slider = {}
	function slider.setAlpha(a)
		fillF.Size = UDim2.new(a, 0, 1, 0)
		knobF.Position = UDim2.new(a, 0, 0.5, 0)
	end

	local sliding = false
	local function update(input)
		local a = math.clamp((input.Position.X - barF.AbsolutePosition.X) / barF.AbsoluteSize.X, 0, 1)
		onAlpha(a)
	end

	barF.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			update(input)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			update(input)
		end
	end)

	return slider
end

local function newLayout(parent, horizontal, padding)
	local l = Instance.new("UIListLayout")
	if horizontal then l.FillDirection = Enum.FillDirection.Horizontal end
	l.Padding = UDim.new(0, padding)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = parent
	return l
end

-- ================= JANELA PRINCIPAL =================
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 480, 0, 290)
main.Position = UDim2.new(0.5, -240, 0.5, -145)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
corner(main, 10)
reg(function()
	main.BackgroundColor3 = T.bg
	setBorder(main, 2)
end, main)

-- Barra de título (usada para arrastar)
local title = Instance.new("Frame")
title.Size = UDim2.new(1, 0, 0, 32)
title.BorderSizePixel = 0
title.Parent = main
corner(title, 10)
reg(function() title.BackgroundColor3 = T.title end, title)

local titleLabel = newLabel(title, "Cute Hub", UDim2.new(1, -40, 1, 0), UDim2.new(0, 12, 0, 0), 14)
reg(function()
	titleLabel.TextColor3 = T.titleText or T.text -- o tema pode ter cor própria pro título
	titleLabel.Text = T.hubName or "Cute Hub"      -- e nome próprio (Redz Hub)
end, titleLabel)

-- logo redonda ao lado do nome da GUI: <logo> <nome>
do
	local LOGO_SIZE = 26 -- diâmetro (px); a barra tem 32 de altura
	local LOGO_X = 8     -- distância da borda esquerda
	local GAP = 8        -- espaço entre a logo e o nome

	local titleLogo = Instance.new("ImageLabel")
	titleLogo.Name = "TitleLogo"
	titleLogo.AnchorPoint = Vector2.new(0, 0.5)
	titleLogo.Position = UDim2.new(0, LOGO_X, 0.5, 0)
	titleLogo.Size = UDim2.fromOffset(LOGO_SIZE, LOGO_SIZE)
	titleLogo.BackgroundTransparency = 1
	titleLogo.ScaleType = Enum.ScaleType.Crop
	titleLogo.Parent = title
	corner(titleLogo, UDim.new(1, 0)) -- círculo

	-- empurra o nome pra direita da logo
	local textX = LOGO_X + LOGO_SIZE + GAP
	titleLabel.Position = UDim2.new(0, textX, 0, 0)
	titleLabel.Size = UDim2.new(1, -(textX + 36), 1, 0) -- sobra espaço pro botão X

	reg(function() titleLogo.Image = T.logo or "rbxassetid://88844953578085" end, titleLogo)
end

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 4)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.TextSize = 12
closeBtn.BorderSizePixel = 0
closeBtn.Parent = title
corner(closeBtn, 6)
reg(function()
	closeBtn.BackgroundColor3 = T.close
	closeBtn.TextColor3 = T.text
	setBorder(closeBtn)
end, closeBtn)

local chestsOn = false -- (declarado aqui para o botão fechar poder desligar)

closeBtn.MouseButton1Click:Connect(function()
	running = false
	autoPunch = false
	chestsOn = false
	gui:Destroy()
end)

-- ================= ARRASTAR =================
do
	local dragging, dragStart, startPos

	title.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ================= ABAS (barra lateral à esquerda) =================
local tabBar = Instance.new("ScrollingFrame")
tabBar.Size = UDim2.new(0, 90, 1, -44)
tabBar.Position = UDim2.new(0, 8, 0, 38)
tabBar.BackgroundTransparency = 1
tabBar.BorderSizePixel = 0
tabBar.ScrollBarThickness = 3
tabBar.ScrollBarImageColor3 = Color3.fromRGB(150, 150, 150)
tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
tabBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabBar.ScrollingDirection = Enum.ScrollingDirection.Y
tabBar.Parent = main
newLayout(tabBar, false, 2)

local pages = {}
local tabButtons = {}

local function selectTab(name)
	for n, page in pairs(pages) do
		page.Visible = (n == name)
		paintSel(tabButtons[n], n == name)
	end
end

local function createTab(name)
	local btn = newButton(tabBar, name, UDim2.new(1, -6, 0, 26), nil, 13) -- tamanho normal; a barra de abas rola pra baixo (a aba Keys só existe pros admins)

	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, -114, 1, -46)
	page.Position = UDim2.new(0, 106, 0, 38)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = main

	pages[name] = page
	tabButtons[name] = btn
	btn.MouseButton1Click:Connect(function() selectTab(name) end)
	return page
end

local combatPage = createTab("Combat")
local farmPage = createTab("Farm")
local statsPage = createTab("Stats")
local teleportPage = createTab("Teleports")
local visualsPage = createTab("Visuals")
createTab("Player") -- (sem local: o script já está perto do limite de 200 variáveis locais)
createTab("Quests") -- (sem local: o script já está perto do limite de 200 variáveis locais)
createTab("Shop")
createTab("Fighting Style") -- (sem local; conteúdo na aba mais abaixo)
tabButtons["Fighting Style"].TextSize = 12
-- aba Keys: só aparece pros admins (nick exato, sem diferenciar maiúsculas); sem local novo, pelo mesmo motivo
if ({pedromurilofdhvc = true, pedromurilofdhvc_2 = true})[string.lower(player.Name)] then
	gui:SetAttribute("IsAdmin", true)
	createTab("Keys")
end
local settingsPage = createTab("Settings")

-- ================= TOGGLE AUTO PUNCH =================
local punchT
local function setAutoPunch(state)
	autoPunch = state
	punchT.set(state)
end
punchT = newToggle(combatPage, "Auto Punch", UDim2.new(1, 0, 0, 36), nil, 14, false, function(v)
	autoPunch = v
end)

-- ================= SLIDER DE VELOCIDADE =================
local speedLabel = newLabel(combatPage, "", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 46), 13)

local delaySlider
local function setDelay(value)
	delay = math.clamp(math.floor(value * 100 + 0.5) / 100, MIN_DELAY, MAX_DELAY)
	local alpha = (delay - MIN_DELAY) / (MAX_DELAY - MIN_DELAY)
	delaySlider.setAlpha(alpha)
	speedLabel.Text = ("Delay: %.2fs%s"):format(delay, delay == 0 and " (MAX)" or "")
end
delaySlider = newSlider(combatPage, UDim2.new(0, 8, 0, 78), function(alpha)
	setDelay(MIN_DELAY + alpha * (MAX_DELAY - MIN_DELAY))
end)
setDelay(delay)

-- ================= AUTO CLICK =================
-- Equipa o Combat e dispara o clique de duas formas:
--  1) Tool:Activate()  (clique virtual direto na ferramenta)
--  2) VirtualUser:ClickButton1()  (clique virtual de input, sem mover o mouse real)
-- Assim, se uma das formas não funcionar no jogo, a outra cobre.
local autoClick = false -- começa DESLIGADO

-- (guardado dentro de punchT pra não criar mais variáveis locais: o script está perto do limite)
punchT.click = newToggle(combatPage, "Auto Click", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 108), 13, false, function(v)
	autoClick = v
end)
punchT.setClick = function(state)
	autoClick = state
	punchT.click.set(state)
end

-- ================= AUTO USE ABILITIES =================
local ABILITY_LIST = {"Z", "X", "C", "V", "B"} -- teclas disponíveis pra selecionar
local selectedKeys = {"Z", "X"}                -- selecionadas (na ordem em que foram marcadas)
local ABILITY_DELAY = 1         -- segundos entre cada rodada de habilidades
local autoAbilities = false

-- ferramenta da backpack escolhida pra usar (Auto Click e habilidades)
local selectedTool = "" -- escolhida automaticamente (a que você está segurando ou a 1ª da backpack)

local function equipSelected()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	if char:FindFirstChild(selectedTool) then return end -- já está na mão
	local bp = player:FindFirstChild("Backpack")
	local t = bp and bp:FindFirstChild(selectedTool)
	if t and t:IsA("Tool") then
		hum:EquipTool(t)
	end
end

newToggle(combatPage, "Auto Use Abilities", UDim2.new(1, 0, 0, 30), UDim2.new(0, 0, 0, 146), 13, false, function(v)
	autoAbilities = v
end)

-- (inside do...end: the script top level is close to Lua's 200 local variables limit)
do
-- Presses the selected keys for real (like a physical keyboard press), so the game's own input handler runs.
-- Order of methods: VirtualInputManager:SendKeyEvent -> executor keypress/keyrelease -> (last resort) the SkillState remote.
local ABILITY_HOLD = 0.12     -- seconds each key stays pressed
local ABILITY_KEY_GAP = 0.15  -- seconds between two keys in the same round
local VK = {Z = 0x5A, X = 0x58, C = 0x43, V = 0x56, B = 0x42} -- Windows virtual-key codes (for keypress/keyrelease)

local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)

local function tapKey(key)
	local kc = Enum.KeyCode[key]
	if VIM and kc then
		local okDown = pcall(function() VIM:SendKeyEvent(true, kc, false, game) end)
		if okDown then
			task.wait(ABILITY_HOLD)
			pcall(function() VIM:SendKeyEvent(false, kc, false, game) end) -- always release
			return "vim"
		end
	end
	if keypress and keyrelease and VK[key] then
		local okDown = pcall(keypress, VK[key])
		if okDown then
			task.wait(ABILITY_HOLD)
			pcall(keyrelease, VK[key])
			return "keypress"
		end
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild("SkillState")
	if remote then
		pcall(function() remote:FireServer("HoldStart", key, 0) end)
		return "remote"
	end
	return nil
end

local abilityMethodWarned = false
task.spawn(function()
	while running do
		if autoAbilities then
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 and not UIS:GetFocusedTextBox() then
				pcall(equipSelected) -- make sure the selected tool is in hand
				if not char:FindFirstChild(selectedTool) then
					task.wait(0.15) -- give the equip a moment to finish
				end
				for _, key in ipairs(table.clone(selectedKeys)) do
					if not (running and autoAbilities) then break end
					local used = tapKey(key)
					if used == "remote" and not abilityMethodWarned then
						abilityMethodWarned = true
						warn("[CombatGui] No VirtualInputManager/keypress available: falling back to the SkillState remote")
					end
					task.wait(ABILITY_KEY_GAP)
				end
			end
			task.wait(ABILITY_DELAY)
		else
			task.wait(0.1)
		end
	end
end)
end

-- seletor da ferramenta da backpack (lista as tools que você tem)
local toolBtn = newButton(combatPage, "Tool: none", UDim2.new(0.5, -4, 0, 30), UDim2.new(0.5, 4, 0, 108), 13, 8)
toolBtn.TextTruncate = Enum.TextTruncate.AtEnd

local toolList = Instance.new("ScrollingFrame")
toolList.Size = UDim2.new(0.5, -4, 0, 64)
toolList.Position = UDim2.new(0.5, 4, 0, 140)
toolList.BorderSizePixel = 0
toolList.ScrollBarThickness = 3
toolList.CanvasSize = UDim2.new(0, 0, 0, 0)
toolList.AutomaticCanvasSize = Enum.AutomaticSize.Y
toolList.Visible = false
toolList.ZIndex = 10
toolList.Parent = combatPage
corner(toolList, 6)
reg(function()
	toolList.BackgroundColor3 = T.panel
	toolList.ScrollBarImageColor3 = T.knob
	setBorder(toolList)
end, toolList)
newLayout(toolList, false, 3)

local function refreshToolList()
	for _, child in ipairs(toolList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local names, seen = {}, {}
	local function collect(container)
		if not container then return end
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") and not seen[item.Name] then
				seen[item.Name] = true
				table.insert(names, item.Name)
			end
		end
	end
	collect(player:FindFirstChild("Backpack"))
	collect(player.Character)

	for _, name in ipairs(names) do
		local b = newButton(toolList, name, UDim2.new(1, -6, 0, 24), nil, 13)
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.ZIndex = 11
		paintSel(b, name == selectedTool)
		b.MouseButton1Click:Connect(function()
			selectedTool = name
			toolBtn.Text = "Tool: " .. name
			toolList.Visible = false
		end)
	end
end

toolBtn.MouseButton1Click:Connect(function()
	toolList.Visible = not toolList.Visible
	if toolList.Visible then refreshToolList() end
end)

-- escolhe sozinho a ferramenta: a que você está segurando, senão a 1ª da backpack.
-- Se a escolhida sumir (não existe mais), troca de novo.
do
	local function toolExists(name)
		if name == "" then return false end
		local bp = player:FindFirstChild("Backpack")
		local tool = (player.Character and player.Character:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
		return tool ~= nil and tool:IsA("Tool")
	end
	local function autoPickTool()
		if toolExists(selectedTool) then return end
		local pick
		local char = player.Character
		local held = char and char:FindFirstChildOfClass("Tool")
		if held then
			pick = held.Name
		else
			local bp = player:FindFirstChild("Backpack")
			local first = bp and bp:FindFirstChildOfClass("Tool")
			pick = first and first.Name
		end
		selectedTool = pick or ""
		toolBtn.Text = "Tool: " .. (pick or "none")
	end
	task.spawn(function()
		while running do
			pcall(autoPickTool)
			task.wait(1)
		end
	end)
end

-- seletor de teclas (clique pra marcar/desmarcar, igual ao seletor de Stats)
local keyRow = Instance.new("Frame")
keyRow.Size = UDim2.new(1, 0, 0, 24)
keyRow.Position = UDim2.new(0, 0, 0, 180)
keyRow.BackgroundTransparency = 1
keyRow.Parent = combatPage
newLayout(keyRow, true, 4)

local keyButtons = {}

local function refreshKeys()
	for name, btn in pairs(keyButtons) do
		local on = table.find(selectedKeys, name) ~= nil
		paintSel(btn, on)
		btn.UIStroke.Enabled = on
	end
end

for _, name in ipairs(ABILITY_LIST) do
	local btn = newButton(keyRow, name, UDim2.new(1 / #ABILITY_LIST, -4, 1, 0), nil, 13)
	addStroke(btn)
	keyButtons[name] = btn

	btn.MouseButton1Click:Connect(function()
		local index = table.find(selectedKeys, name)
		if index then
			table.remove(selectedKeys, index)
		else
			table.insert(selectedKeys, name)
		end
		refreshKeys()
	end)
end
refreshKeys()

local function clickCombat()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end

	local tool = char:FindFirstChild(selectedTool)
	if not (tool and tool:IsA("Tool")) then
		local bp = player:FindFirstChild("Backpack")
		local bpTool = bp and bp:FindFirstChild(selectedTool)
		if bpTool and bpTool:IsA("Tool") then
			hum:EquipTool(bpTool)
			-- espera o equip terminar de verdade antes de clicar
			local t0 = os.clock()
			repeat
				task.wait()
				tool = char:FindFirstChild(selectedTool)
			until (tool and tool:IsA("Tool")) or os.clock() - t0 > 0.5
		end
	end
	if not (tool and tool:IsA("Tool") and tool.Parent == char) then return end

	pcall(function() tool:Activate() end)
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton1(Vector2.new(0, 0))
	end)
end

-- ================= LOOP DO AUTO PUNCH =================
-- Auto Punch fires Character.<selected tool>.RemoteEvent:FireServer("CM1", step).
-- The tool name comes from the "Tool:" selector in Combat (selectedTool).
local function getRemote()
	local char = player.Character
	local tool = char and char:FindFirstChild(selectedTool) -- equipped (same path as the game's own call)
	if not tool then
		local bp = player:FindFirstChild("Backpack")
		tool = bp and bp:FindFirstChild(selectedTool)
	end
	return tool and tool:FindFirstChild("RemoteEvent")
end

task.spawn(function()
	while running do
		if autoPunch then
			pcall(equipSelected) -- the selected tool must be in hand
			local remote = getRemote()
			if remote then
				pcall(function()
					remote:FireServer("CM1", punchStep) -- "CM1" fixo, número de 1 a 4
					punchStep = punchStep % 4 + 1       -- 1 -> 2 -> 3 -> 4 -> 1
				end)
			end
			if autoClick then
				pcall(clickCombat)
			end
			task.wait(delay)
		else
			task.wait(0.1)
		end
	end
end)


-- ================= ABA FARM: sub-abas Farm / Chests =================
local subRow = Instance.new("Frame")
subRow.Size = UDim2.new(1, 0, 0, 24)
subRow.BackgroundTransparency = 1
subRow.Parent = farmPage
newLayout(subRow, true, 6)

local farmMain = Instance.new("Frame") -- conteúdo da sub-aba Farm
farmMain.Size = UDim2.new(1, 0, 1, -30)
farmMain.Position = UDim2.new(0, 0, 0, 30)
farmMain.BackgroundTransparency = 1
farmMain.Parent = farmPage

local chestPage = Instance.new("Frame") -- conteúdo da sub-aba Chests
chestPage.Size = UDim2.new(1, 0, 1, -30)
chestPage.Position = UDim2.new(0, 0, 0, 30)
chestPage.BackgroundTransparency = 1
chestPage.Visible = false
chestPage.Parent = farmPage

local bountyPage = Instance.new("Frame") -- conteúdo da sub-aba Bounty
bountyPage.Size = UDim2.new(1, 0, 1, -30)
bountyPage.Position = UDim2.new(0, 0, 0, 30)
bountyPage.BackgroundTransparency = 1
bountyPage.Visible = false
bountyPage.Parent = farmPage

local subPages = {Farm = farmMain, Chests = chestPage, Bounty = bountyPage}
do -- conteúdo da sub-aba Fruit (sem variável local nova: o script está perto do limite de locals)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 1, -30)
	f.Position = UDim2.new(0, 0, 0, 30)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.Parent = farmPage
	subPages.Fruit = f
end
local subButtons = {}

local function selectSub(name)
	for n, p in pairs(subPages) do
		p.Visible = (n == name)
		paintSel(subButtons[n], n == name)
	end
end

for _, name in ipairs({"Farm", "Chests", "Bounty", "Fruit"}) do
	local chip = newButton(subRow, name, UDim2.new(0, 84, 1, 0), nil, 13)
	subButtons[name] = chip
	chip.MouseButton1Click:Connect(function()
		-- Chests e Bounty so abrem com acesso Premuin (key CHECK-MATE / STAFF ou as duas keys)
		if (name == "Chests" or name == "Bounty") and gui:GetAttribute("Premium") ~= true then
			local ev = gui:FindFirstChild("PremiumLocked")
			if ev then ev:Fire() end
			return
		end
		selectSub(name)
	end)
end
selectSub("Farm")

-- ===== Premuin lock: aviso "Premuin Only" (sem variaveis locais novas no escopo principal) =====
do
	local lockEv = Instance.new("BindableEvent")
	lockEv.Name = "PremiumLocked"
	lockEv.Parent = gui
	local openEv = Instance.new("BindableEvent")
	openEv.Name = "PremiumOpenKey"
	openEv.Parent = gui

	-- chips Chests/Bounty ficam apagados enquanto estiverem bloqueados
	local function refreshLocks()
		local prem = gui:GetAttribute("Premium") == true
		for _, n in ipairs({"Chests", "Bounty"}) do
			local c = subButtons[n]
			if c then c.TextTransparency = prem and 0 or 0.55 end
		end
		if prem then
			local toast = gui:FindFirstChild("PremiumToast")
			if toast then toast:Destroy() end
		end
	end
	gui:GetAttributeChangedSignal("Premium"):Connect(refreshLocks)
	refreshLocks()

	local token = 0
	lockEv.Event:Connect(function()
		local old = gui:FindFirstChild("PremiumToast")
		if old then old:Destroy() end
		token = token + 1
		local my = token

		local toast = Instance.new("Frame")
		toast.Name = "PremiumToast"
		toast.AnchorPoint = Vector2.new(0.5, 1)
		toast.Position = UDim2.new(0.5, 0, 1, -24)
		toast.Size = UDim2.fromOffset(300, 76)
		toast.BorderSizePixel = 0
		toast.ZIndex = 200
		toast.Parent = gui
		corner(toast, 10)
		reg(function()
			toast.BackgroundColor3 = T.bg
			setBorder(toast, 2)
		end, toast)

		local title = newLabel(toast, "Premuin Only", UDim2.new(1, -20, 0, 28), UDim2.new(0, 14, 0, 6), 16)
		title.TextXAlignment = Enum.TextXAlignment.Center
		title.Size = UDim2.new(1, -28, 0, 28)

		local link = Instance.new("TextButton")
		link.Size = UDim2.new(1, -28, 0, 32)
		link.Position = UDim2.new(0, 14, 0, 36)
		link.BackgroundTransparency = 1
		link.Text = "Click Here if you want to unlock premuin"
		link.Font = Enum.Font.FredokaOne
		link.TextSize = 12
		link.TextWrapped = true
		link.Parent = toast
		reg(function() link.TextColor3 = T.accent or T.text end, link)
		link.MouseButton1Click:Connect(function()
			toast:Destroy()
			openEv:Fire()
		end)

		for _, d in ipairs(toast:GetDescendants()) do
			if d:IsA("GuiObject") then d.ZIndex = 201 end
		end
		task.delay(7, function()
			if token == my and toast.Parent then toast:Destroy() end
		end)
	end)
end

-- ================= AUTO FARM =================
local farming = false
local bountying = false -- true enquanto o Auto Bounty está ligado
local farmSession = 0
local questBusy = false
local lastQuestName = nil
local lastQuest = 0
local farmConn
local farmEnabledPunch = false
local currentTarget
local phaseUp = true
local lastSwitch = 0
local chestBusy = false -- true enquanto o Auto Collect Chests está teleportando (pausa o voo do farm)

local startFarm, stopFarm, stopBounty
local farmT = newToggle(farmMain, "Auto Farm", UDim2.new(0.5, -4, 0, 36), nil, 14, false, function()
	if farming then stopFarm() else startFarm() end
end)

local statusLabel = newLabel(farmMain, "Target: none", UDim2.new(0.5, -4, 0, 20), UDim2.new(0, 0, 0, 46), 13)
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd

local autoQuest = false
newToggle(farmMain, "Auto Get Quest", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 74), 13, false, function(v)
	autoQuest = v
end)

-- ================= ESCOLHER ZONA (Auto / Bandit / Jungle) =================
local farmMode = "Level"   -- "Level" = escolhe sozinho pelo level | "Selected" = usa a zona escolhida
local farmZone = "Bandit"  -- (antigo) primeiro inimigo marcado; a seleção de verdade é a tabela farmSel
local farmSel = {Bandit = true} -- inimigos marcados no modo Selected (pode marcar vários)

local zoneRow = Instance.new("ScrollingFrame") -- rola de lado quando tem muitos inimigos
zoneRow.Size = UDim2.new(1, 0, 0, 26)
zoneRow.Position = UDim2.new(0, 0, 0, 140)
zoneRow.Visible = false -- só aparece no modo Selecionado
zoneRow.BorderSizePixel = 0
zoneRow.CanvasSize = UDim2.new(0, 0, 0, 0)
zoneRow.AutomaticCanvasSize = Enum.AutomaticSize.X
zoneRow.ScrollingDirection = Enum.ScrollingDirection.X
zoneRow.ScrollBarThickness = 3
zoneRow.BackgroundTransparency = 1
zoneRow.Parent = farmMain
reg(function() zoneRow.ScrollBarImageColor3 = T.knob end, zoneRow)
newLayout(zoneRow, true, 6)

local zoneButtons = {}

local function refreshZones()
	for name, btn in pairs(zoneButtons) do
		paintSel(btn, farmSel[name] == true)
	end
end

for _, name in ipairs({"Bandit", "Monkey", "Gorilla", "Pirate", "Brute", "Bobby", "Desert Bandit", "Desert Officer", "Snow Bandit", "Snowman", "Chief Petty Officer", "Sky Bandit", "Dark Master", "Prisoner", "Dangerous Prisoner", "Toga Warrior", "Gladiator", "Military Soldier", "Military Spy", "Fishman Warrior", "Fishman Commando", "God's Guard", "Shanda", "Royal Squad", "Royal Soldier", "Galley Pirate", "Galley Captain"}) do
	local btn = newButton(zoneRow, name, UDim2.new(0, 86, 1, -6), nil, 13)
	zoneButtons[name] = btn

	btn.MouseButton1Click:Connect(function()
		if farmSel[name] then
			-- desmarca (mas sempre sobra pelo menos um)
			local n = 0
			for _ in pairs(farmSel) do n += 1 end
			if n <= 1 then return end
			farmSel[name] = nil
			if currentTarget and string.gsub(currentTarget.Name, "%s*[%[%(].*$", "") == name then currentTarget = nil end
		else
			farmSel[name] = true
		end
		farmZone = name
		refreshZones()
	end)
end
refreshZones()

-- ================= MODO: Level / Selecionado =================
local modeRow = Instance.new("Frame")
modeRow.Size = UDim2.new(1, 0, 0, 24)
modeRow.Position = UDim2.new(0, 0, 0, 112)
modeRow.BackgroundTransparency = 1
modeRow.Parent = farmMain
newLayout(modeRow, true, 6)

local modeButtons = {}

local function refreshModes()
	for key, btn in pairs(modeButtons) do
		paintSel(btn, key == farmMode)
	end
	zoneRow.Visible = (farmMode == "Selected")
end

for _, info in ipairs({{"Level", "Level Mode"}, {"Selected", "Selected Mode"}}) do
	local key, text = info[1], info[2]
	local btn = newButton(modeRow, text, UDim2.new(1 / 2, -3, 1, 0), nil, 12)
	modeButtons[key] = btn

	btn.MouseButton1Click:Connect(function()
		farmMode = key
		currentTarget = nil -- escolhe novo alvo no novo modo
		refreshModes()
	end)
end
refreshModes()

-- ================= MODO DE MOVIMENTO DO FARM (Fly / Teleport / Instant) =================
-- seletor igual ao da aba Stats/Chests: quadrado mostra o escolhido + lista de opções
do
	local MODES = {"Fly", "Teleport", "Instant"}
	local LIST_H = #MODES * 24 + (#MODES - 1) * 4
	gui:SetAttribute("FarmMove", "Fly")

	local box = Instance.new("TextButton")
	box.Size = UDim2.new(0.5, -4, 0, 24)
	box.Position = UDim2.new(0.5, 4, 0, 56)
	box.Text = ""
	box.Font = Enum.Font.FredokaOne
	box.TextSize = 12
	box.AutoButtonColor = false
	box.BorderSizePixel = 0
	box.Parent = farmMain
	corner(box, 6)

	local list = Instance.new("Frame")
	list.Size = UDim2.new(0.5, -4, 0, LIST_H)
	list.Position = UDim2.new(0.5, 4, 0, 84)
	list.BorderSizePixel = 0
	list.Visible = false
	list.ZIndex = 30
	list.Parent = farmMain
	corner(list, 6)
	reg(function()
		list.BackgroundColor3 = T.bg
		setBorder(list)
	end, list)
	newLayout(list, false, 4)

	local btns = {}
	local function refresh()
		local cur = gui:GetAttribute("FarmMove")
		box.Text = "Move: " .. tostring(cur)
		box.BackgroundColor3 = T.panel
		box.TextColor3 = T.text
		setBorder(box)
		for name, b in pairs(btns) do
			local on = name == cur
			paintSel(b, on)
			b.UIStroke.Enabled = on
		end
	end
	reg(refresh, box)

	for _, name in ipairs(MODES) do
		local b = newButton(list, name, UDim2.new(1, 0, 0, 24), nil, 13)
		b:SetAttribute("selKey", "btnSel")
		addStroke(b)
		btns[name] = b
		b.MouseButton1Click:Connect(function()
			gui:SetAttribute("FarmMove", name)
			list.Visible = false
			refresh()
		end)
	end
	for _, d in ipairs(list:GetDescendants()) do
		if d:IsA("GuiObject") then d.ZIndex = 31 end
	end

	box.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
	refresh()
end

-- ================= NOCLIP (enquanto o Auto Farm ou o Auto Chest estiver ligado) =================
local noclip = true
local chestNoclip = true -- noclip do Auto Collect Chests (toggle na sub-aba Chests)
local noclipParts = {}

local function restoreCollision()
	for part in pairs(noclipParts) do
		if part and part.Parent then
			part.CanCollide = true
		end
	end
	table.clear(noclipParts)
end

newToggle(farmMain, "Noclip", UDim2.new(0.5, -4, 0, 24), UDim2.new(0.5, 4, 0, 84), 12, true, function(v)
	noclip = v
	if not noclip then restoreCollision() end
end)

RunService.Stepped:Connect(function()
	if not running or not (((farming or bountying) and noclip) or (chestsOn and chestNoclip and gui:GetAttribute("ChestMode") ~= "Instant")) then return end
	local char = player.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			noclipParts[part] = true
			part.CanCollide = false
		end
	end
end)

-- ================= RESPAWN AT THE SAME PLACE =================
-- se morrer, ao renascer volta pro lugar onde estava (sem variaveis locais novas no escopo principal)
do
	local keepSpot = false
	local deathCF

	newToggle(farmMain, "Respawn at the same place", UDim2.new(0.5, -4, 0, 24), UDim2.new(0.5, 4, 0, 0), 11, false, function(v)
		keepSpot = v
		if not v then deathCF = nil end
	end)

	local function hook(char)
		local hum = char:WaitForChild("Humanoid", 10)
		local root = char:WaitForChild("HumanoidRootPart", 10)
		if not (hum and root) then return end

		-- acabou de renascer depois de morrer: volta pro lugar da morte (reaplica por 1s pra vencer o teleporte do spawn)
		if keepSpot and deathCF then
			local target = deathCF
			deathCF = nil
			task.spawn(function()
				local t0 = os.clock()
				repeat
					if not (running and root.Parent) then return end
					root.CFrame = target
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
					task.wait(0.1)
				until os.clock() - t0 >= 1
			end)
		end

		-- guarda a ultima posicao em que estava vivo
		local lastAlive = root.CFrame
		local conn = RunService.Heartbeat:Connect(function()
			if hum.Health > 0 and root.Parent then lastAlive = root.CFrame end
		end)
		hum.Died:Connect(function()
			conn:Disconnect()
			if keepSpot then deathCF = lastAlive end
		end)
	end

	player.CharacterAdded:Connect(hook)
	if player.Character then task.spawn(hook, player.Character) end
end

-- ================= FICAR EM CIMA DO INIMIGO (e continuar atacando) =================
local HOVER_HEIGHT = 6 -- altura (studs) acima do inimigo (perto pro golpe pegar)
local hoverAbove = true

newToggle(farmMain, "Hover Above", UDim2.new(0.5, -4, 0, 24), UDim2.new(0.5, 4, 0, 28), 12, true, function(v)
	hoverAbove = v
end)

-- ================= SLIDER DE VELOCIDADE DO FLY =================
local FLY_MIN = 20
local FLY_MAX = 300

local flyLabel = newLabel(farmMain, "", UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 168), 13)

local flySlider
local function setFlySpeed(value)
	FARM_SPEED = math.clamp(math.floor(value + 0.5), FLY_MIN, FLY_MAX)
	local alpha = (FARM_SPEED - FLY_MIN) / (FLY_MAX - FLY_MIN)
	flySlider.setAlpha(alpha)
	flyLabel.Text = ("Fly speed: %d"):format(FARM_SPEED)
end
flySlider = newSlider(farmMain, UDim2.new(0, 8, 0, 194), function(alpha)
	setFlySpeed(FLY_MIN + alpha * (FLY_MAX - FLY_MIN))
end)
setFlySpeed(FARM_SPEED)

local function getEnemyRoot(enemy)
	if enemy:IsA("BasePart") then return enemy end
	if enemy:IsA("Model") then
		return enemy.PrimaryPart
			or enemy:FindFirstChild("HumanoidRootPart")
			or enemy:FindFirstChildWhichIsA("BasePart", true)
	end
end

-- true se o inimigo sumiu, morreu ou ficou invisível
local function isGone(enemy)
	if not enemy or not enemy.Parent then return true end
	local hum = enemy:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then return true end

	local hasPart, anyVisible = false, false
	local parts = enemy:IsA("BasePart") and {enemy} or enemy:GetDescendants()
	for _, p in ipairs(parts) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			hasPart = true
			if p.Transparency < 1 then
				anyVisible = true
				break
			end
		end
	end
	if not hasPart then
		local root = getEnemyRoot(enemy)
		return root ~= nil and root.Transparency >= 1
	end
	return not anyVisible
end

local function getLevel()
	-- o level fica em LocalPlayer.Level
	local lv = player:FindFirstChild("Level")
	if not lv then
		local data = player:FindFirstChild("Data")
		lv = data and data:FindFirstChild("Level")
	end
	if not lv then
		local ls = player:FindFirstChild("leaderstats")
		lv = ls and ls:FindFirstChild("Level")
	end
	return lv and tonumber(lv.Value) or 1
end

-- escolhe a quest e o inimigo de acordo com o level
-- modo Selected: guarda o inimigo atual em QUEST_LEVELS.sel (sem local novo: o script está no limite de locals)
QUEST_LEVELS.sel = {cfg = nil, t = 0}
local function getBaseQuestConfig()
	-- zona escolhida manualmente (Bandit / Jungle)
	if farmMode == "Selected" then
		-- farmSel guarda os NOMES dos inimigos marcados (pode ser mais de um)
		local SEL = QUEST_LEVELS.sel
		local now = os.clock()
		local function alive(name)
			local folder = workspace:FindFirstChild("Enemies")
			if not folder then return false end
			for _, e in ipairs(folder:GetChildren()) do
				if (string.gsub(e.Name, "%s*[%[%(].*$", "")) == name and not isGone(e) and getEnemyRoot(e) then
					return true
				end
			end
			return false
		end
		-- reavalia no máx. 2x por segundo (essa função é chamada todo frame)
		if not (SEL.cfg and farmSel[SEL.cfg.enemy] and now - SEL.t < 0.5) then
			SEL.t = now
			-- continua no atual enquanto ainda tiver dele vivo; se acabou, vai pro próximo marcado que tenha
			if not (SEL.cfg and farmSel[SEL.cfg.enemy] and alive(SEL.cfg.enemy)) then
				local pick
				for _, cfg in ipairs(QUEST_LEVELS) do
					if farmSel[cfg.enemy] and alive(cfg.enemy) then
						pick = cfg
						break
					end
				end
				if not pick and not (SEL.cfg and farmSel[SEL.cfg.enemy]) then
					-- nenhum vivo e o atual foi desmarcado: pega o primeiro marcado e espera renascer
					for _, cfg in ipairs(QUEST_LEVELS) do
						if farmSel[cfg.enemy] then pick = cfg break end
					end
				end
				if pick then SEL.cfg = pick end
			end
		end
		if SEL.cfg and farmSel[SEL.cfg.enemy] then return SEL.cfg end
	end

	local level = getLevel()
	for _, cfg in ipairs(QUEST_LEVELS) do
		if level >= cfg.minLevel then
			return cfg
		end
	end
	return QUEST_LEVELS[#QUEST_LEVELS]
end

-- config efetiva: a normal, ou o fallback temporário (ex.: Gorilla King -> Gorilla)
local fallbackCfg, fallbackBase, fallbackUntil = nil, nil, 0

local function getQuestConfig()
	local base = getBaseQuestConfig()
	if fallbackCfg and fallbackBase == base and os.clock() < fallbackUntil then
		return fallbackCfg
	end
	return base
end

local function hasActiveQuest()
	local pgui = player:FindFirstChild("PlayerGui")
	local m = pgui and pgui:FindFirstChild("Main")
	local quest = m and m:FindFirstChild("Quest")
	return quest ~= nil and quest:IsA("GuiObject") and quest.Visible
end

local function requestQuest()
	if questBusy then return end
	questBusy = true
	lastQuest = os.clock()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild("QuestRequest")
	if remote then
		local cfg = getQuestConfig()
		-- o servidor aceita a quest de qualquer distância: pede direto, sem ir até o NPC
		local ok, result = pcall(function()
			return remote:InvokeServer("StartQuest", {
				Number = cfg.number,
				Table = cfg.quest,
			})
		end)
		gui:SetAttribute("QuestTp", false)
		if ok then
			lastQuestName = cfg.quest .. ":" .. cfg.number
		end
		print("[CombatGui] Quest:", cfg.quest, "| level:", getLevel(), "| ok:", ok, "| result:", result)
	else
		warn("[CombatGui] Remotes.QuestRequest not found")
	end
	questBusy = false
end

local function getNearestEnemy(fromPos, enemyName)
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return nil end
	local best, bestDist
	for _, enemy in ipairs(folder:GetChildren()) do
		-- nome EXATO (ignora tag de level tipo "Pirate [Lv. 35]"), pra "Pirate" não pegar "Female Pirate" etc.
		local baseName = (string.gsub(enemy.Name, "%s*[%[%(].*$", ""))
		local nameOk = not enemyName or baseName == enemyName
		-- "Gorilla" não deve pegar o "Gorilla King"
		if nameOk and enemyName == "Gorilla" and string.find(enemy.Name, "King", 1, true) then
			nameOk = false
		end
		if nameOk and not isGone(enemy) then
			local root = getEnemyRoot(enemy)
			if root then
				local d = (root.Position - fromPos).Magnitude
				if not bestDist or d < bestDist then
					best, bestDist = enemy, d
				end
			end
		end
	end
	return best
end

-- procura o inimigo da quest atual; se não tiver nenhum spawnado,
-- tenta o de cima (level maior) e o de baixo (level menor), indo se afastando
local lastDebug = 0

local function findTargetNeighbors(pos)
	local cfg = getQuestConfig()
	local t = getNearestEnemy(pos, cfg.enemy)
	if t then return t end

	local idx
	for i, c in ipairs(QUEST_LEVELS) do
		if c == cfg then idx = i break end
	end
	if not idx then return nil end

	for step = 1, #QUEST_LEVELS do
		for _, j in ipairs({idx - step, idx + step}) do -- acima, depois abaixo
			local c = QUEST_LEVELS[j]
			-- no modo Level nunca vai atrás de inimigo de level maior que o seu (antes ia pro Toga Warrior 250 estando no 231)
			if c and (farmMode == "Selected" or c.minLevel <= getLevel()) then
				t = getNearestEnemy(pos, c.enemy)
				if t then return t end
			end
		end
	end
	return nil
end

-- ponto para onde o farm teleporta enquanto espera o inimigo spawnar (nil = nenhum)
local searchGoal = nil
local searchSince = {}

local function findTarget(pos)
	searchGoal = nil
	local cfg = getQuestConfig()

	-- 1) o inimigo da quest já existe
	local t = getNearestEnemy(pos, cfg.enemy)
	if t then
		searchSince[cfg] = nil
		return t
	end

	-- 2) não existe: fica esperando ele renascer (Level e Selected). Vai até o ponto de spawn, se tiver, e NÃO pula
	--    pro inimigo de cima/de baixo. O texto de status mostra "Waiting for spawn".
	if not searchSince[cfg] then searchSince[cfg] = os.clock() end
	searchGoal = cfg.spawn
	return nil
end

stopFarm = function()
	farming = false
	farmSession += 1
	if farmConn then
		farmConn:Disconnect()
		farmConn = nil
	end
	currentTarget = nil
	statusLabel.Text = "Target: none"
	farmT.set(false)

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
	restoreCollision()

	if farmEnabledPunch then
		setAutoPunch(false)
		farmEnabledPunch = false
	end
	if punchT.farmClick then -- o Farm ligou o Auto Click: desliga junto
		punchT.setClick(false)
		punchT.farmClick = false
	end
end

startFarm = function()
	if bountying and stopBounty then stopBounty() end -- Farm e Bounty não rodam juntos
	farming = true
	farmT.set(true)

	farmSession += 1
	local session = farmSession

	task.spawn(function()
		-- 0) tenta ampliar o raio de simulação (só funciona se o executor tiver essas funções)
		pcall(function() sethiddenproperty(player, "SimulationRadius", math.huge) end)
		pcall(function() sethiddenproperty(player, "MaxSimulationRadius", math.huge) end)
		pcall(function() setsimulationradius(math.huge, math.huge) end)

		-- 1) pega a quest primeiro
		if autoQuest then
			requestQuest()
		end
		if not farming or session ~= farmSession then return end

		-- 2) depois liga o auto punch e começa a voar
		farmEnabledPunch = not autoPunch
		setAutoPunch(true) -- farm sempre com auto punch ligado
		punchT.farmClick = not autoClick -- só desliga depois se foi o Farm que ligou
		punchT.setClick(true) -- farm também liga o auto click

		farmConn = RunService.Heartbeat:Connect(function(dt)
			if not running then
				stopFarm()
				return
			end

			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not root or not hum then return end

			-- o Auto Collect Chests está teleportando: não mexe na posição agora
			if chestBusy then return end
			if gui:GetAttribute("QuestTp") then return end -- foi até o NPC pegar a quest

			-- mantém a quest ativa (sem travar o loop)
			if autoQuest and not questBusy and os.clock() - lastQuest >= QUEST_COOLDOWN then
				-- pede se a quest do level mudou (ex.: Bandit -> Monkey) ou se não há quest ativa
				local qcfg = getQuestConfig()
				if lastQuestName ~= (qcfg.quest .. ":" .. qcfg.number) or not hasActiveQuest() then
					task.spawn(requestQuest)
				end
			end

			-- escolhe outro alvo se o atual sumiu/ficou invisível
			if not currentTarget or isGone(currentTarget) then
				currentTarget = findTarget(root.Position)
				if currentTarget then
					statusLabel.Text = "Target: " .. currentTarget.Name
				else
					local cfg = getQuestConfig()
					statusLabel.Text = "Waiting for respawn: " .. cfg.enemy
					-- debug (a cada 5s): mostra no console (F9) o que existe em workspace.Enemies
					if os.clock() - lastDebug > 5 then
						lastDebug = os.clock()
						local folder = workspace:FindFirstChild("Enemies")
						if folder then
							local names, seen = {}, {}
							for _, e in ipairs(folder:GetChildren()) do
								if not seen[e.Name] then
									seen[e.Name] = true
									table.insert(names, e.Name)
								end
							end
							print("[CombatGui] Searching:", cfg.enemy, "| enemies in folder:", #folder:GetChildren(), "| names:", table.concat(names, ", "))
						else
							warn("[CombatGui] workspace.Enemies not found")
						end
					end
				end
			end
			if not currentTarget then
				if searchGoal then
					-- teleporta pro ponto de spawn e fica lá esperando o inimigo aparecer
					hum.PlatformStand = true
					if (root.Position - searchGoal).Magnitude > 20 then
						local rot = root.CFrame - root.CFrame.Position
						root.CFrame = CFrame.new(searchGoal) * rot
					end
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
				end
				return
			end

			local enemyRoot = getEnemyRoot(currentTarget)
			if not enemyRoot then
				currentTarget = nil
				return
			end

			local base = enemyRoot.Position

			-- alterna entre em cima do inimigo e no inimigo
			if FARM_ALTERNATE and os.clock() - lastSwitch >= FARM_ALT_TIME then
				phaseUp = not phaseUp
				lastSwitch = os.clock()
			end

			local pos = enemyRoot.Position
			if FARM_ALTERNATE and phaseUp then
				pos = pos + Vector3.new(0, FARM_HEIGHT, 0)
			end

			-- fica em cima do inimigo e continua atacando (o Auto Punch segue disparando)
			local faceDown = false -- de frente pra baixo, pro hitbox do golpe (que fica na frente) pegar o inimigo
			if hoverAbove and not FARM_ALTERNATE then
				faceDown = true
				pos = base + Vector3.new(0, HOVER_HEIGHT, 0)
			end

			-- movimento: Fly (original, voa na velocidade do slider) | Teleport (aparece no alvo, só reposiciona se afastar) | Instant (trava exatamente no ponto todo frame)
			hum.PlatformStand = true
			local current = root.Position
			local offset = pos - current
			local dist = offset.Magnitude
			local newPos = pos
			local moveMode = gui:GetAttribute("FarmMove")
			if moveMode == "Teleport" then
				if dist <= 3 then newPos = current end -- já está no ponto: não mexe (evita tremer)
			elseif moveMode == "Instant" then
				newPos = pos
			elseif dist > 0.01 then
				local step = math.min(dist, FARM_SPEED * dt)
				newPos = current + offset.Unit * step
			end
			local rotation = root.CFrame - root.CFrame.Position
			if faceDown then
				rotation = CFrame.Angles(-math.pi / 2, 0, 0) -- olhando reto pra baixo, pro inimigo
			end
			root.CFrame = CFrame.new(newPos) * rotation
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end)
	end)
end


-- ================= SUB-ABA BOUNTY: PERSEGUE OS PLAYERS =================
-- Voa até o player mais perto e fica em cima dele atacando até ele morrer, sumir/ficar invisível ou sair.
-- Quem já foi visitado não é perseguido de novo; quando todos já foram, a lista reinicia.
local BOUNTY_HEIGHT = 6      -- studs acima do alvo (de frente pra baixo, pro golpe pegar)
local BOUNTY_TIMEOUT = 20    -- segundos sem tirar vida do alvo => desiste dele (ex.: zona segura / escudo)
local BOUNTY_SPEED = 1000    -- velocidade de voo do Bounty (studs por segundo)

local bountyDone = {}        -- [Player] = true: já visitado (morreu, ficou invisível, saiu ou deu timeout)
local bountyTarget = nil
local bountyConn = nil
local bountyEnabledPunch = false
local bountyHp, bountyHpTime = 0, 0

local bountyT
local startBounty

local bountyStatus = newLabel(bountyPage, "Bounty: stopped", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 46), 13)
bountyStatus.TextTruncate = Enum.TextTruncate.AtEnd

local function bountyParts(p)
	local char = p.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return char, hum, root
end

-- true se o jogo está mostrando "SafeZone" ou "PvpDisabled" (não dá pra atacar nessa posição)
local function bountyBlocked()
	local pgui = player:FindFirstChild("PlayerGui")
	local main = pgui and pgui:FindFirstChild("Main")
	local hud = main and main:FindFirstChild("BottomHUDList")
	if not hud then return false end
	for _, n in ipairs({"SafeZone", "PvpDisabled"}) do
		local g = hud:FindFirstChild(n)
		if g and g:IsA("GuiObject") and g.Visible then return true end
	end
	return false
end

-- escolhe o player mais perto que ainda não foi visitado; devolve (alvo, quantos faltam, quantos outros players existem)
local function pickBountyTarget(fromPos)
	local best, bestDist
	local remaining, others = 0, 0
	local myLevel = getLevel()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			others += 1
			if not bountyDone[p] then
				local char, hum, root = bountyParts(p)
				-- level do outro player (mesmos lugares onde o seu level é lido)
				local lv = p:FindFirstChild("Level")
				if not lv then
					local d = p:FindFirstChild("Data")
					lv = d and d:FindFirstChild("Level")
				end
				if not lv then
					local ls = p:FindFirstChild("leaderstats")
					lv = ls and ls:FindFirstChild("Level")
				end
				local theirLevel = lv and tonumber(lv.Value)
				if theirLevel and theirLevel > myLevel then
					bountyDone[p] = true -- level maior que o seu: não vai atrás (conta como visitado)
				elseif char and hum and root and (hum.Health <= 0 or isGone(char)) then
					bountyDone[p] = true -- já está morto/invisível: conta como visitado
				else
					remaining += 1
					if char and hum and root then
						local d = (root.Position - fromPos).Magnitude
						if not bestDist or d < bestDist then best, bestDist = p, d end
					end
				end
			end
		end
	end
	return best, remaining, others
end

-- ================= BOUNTY: TROCA DE SERVIDOR (em vez de reiniciar a lista) =================
-- Quando todos os players do servidor já foram visitados, entra em OUTRO servidor com pelo menos
-- BOUNTY_MIN_PLAYERS players (nunca o mesmo, e evita os últimos visitados). Se o script rodar de novo no servidor
-- novo (ex.: o executor roda ele sozinho ao entrar), o Auto Bounty volta ligado.
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local BOUNTY_MIN_PLAYERS = 5      -- só entra em servidor com pelo menos isso de players
local BOUNTY_HOP_COOLDOWN = 8     -- segundos mínimos entre tentativas de troca
local HOP_FILE_FLAG = "CombatGui_resume_bounty.txt"   -- marca "religar o Bounty no servidor novo"
local HOP_FILE_HISTORY = "CombatGui_servers.json"     -- últimos servidores visitados
local bountyHopping = false
local bountyLastHop = 0
local bountyStartAt = 0

local function safeIsFile(path)
	if not isfile then return false end
	local ok, r = pcall(isfile, path)
	return ok and r == true
end

local function loadHistory()
	if not readfile or not safeIsFile(HOP_FILE_HISTORY) then return {} end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(HOP_FILE_HISTORY)) end)
	return (ok and type(data) == "table") and data or {}
end

local function saveHistory(list)
	if not writefile then return end
	pcall(function() writefile(HOP_FILE_HISTORY, HttpService:JSONEncode(list)) end)
end

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and #body > 0 then return body end
	local req = (syn and syn.request) or http_request or request
	if req then
		local ok2, res = pcall(req, {Url = url, Method = "GET"})
		if ok2 and type(res) == "table" and type(res.Body) == "string" then return res.Body end
	end
	return nil
end

-- escolhe um servidor público com BOUNTY_MIN_PLAYERS+ players, que não seja o atual (prefere os não visitados há pouco)
local function findBountyServer()
	local history = loadHistory()
	local seen = {}
	for _, id in ipairs(history) do seen[id] = true end

	local fresh, any = {}, {}
	local cursor = nil
	for _ = 1, 5 do
		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
			.. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"
		if cursor then url = url .. "&cursor=" .. cursor end
		local body = httpGet(url)
		if not body then break end
		local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok or type(data) ~= "table" or type(data.data) ~= "table" then break end
		for _, sv in ipairs(data.data) do
			local playing, maxP = sv.playing or 0, sv.maxPlayers or 0
			if sv.id ~= game.JobId and playing >= BOUNTY_MIN_PLAYERS and playing < maxP then
				table.insert(any, sv.id)
				if not seen[sv.id] then table.insert(fresh, sv.id) end
			end
		end
		if #fresh >= 5 then break end
		cursor = data.nextPageCursor
		if type(cursor) ~= "string" or cursor == "" then break end
		task.wait(0.4)
	end

	local pool = #fresh > 0 and fresh or any
	if #pool == 0 then return nil, history end
	return pool[math.random(1, #pool)], history
end

local function bountyHop(reason)
	if bountyHopping or os.clock() - bountyLastHop < BOUNTY_HOP_COOLDOWN then return end
	bountyHopping = true
	bountyLastHop = os.clock()
	bountyStatus.Text = "Bounty: " .. reason .. ", searching for server..."

	task.spawn(function()
		local id, history = findBountyServer()
		if not bountying then
			bountyHopping = false
			return
		end
		if not id then
			bountyStatus.Text = "Bounty: no server with " .. BOUNTY_MIN_PLAYERS .. "+ players, retrying"
			bountyHopping = false
			return
		end

		-- guarda o histórico e a marca pra religar o Bounty lá
		table.insert(history, game.JobId)
		table.insert(history, id)
		while #history > 20 do table.remove(history, 1) end
		saveHistory(history)
		if writefile then pcall(writefile, HOP_FILE_FLAG, "1") end

		bountyStatus.Text = "Bounty: joining another server..."
		local ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, player) end)
		if not ok then
			bountyHopping = false
			return
		end
		task.delay(25, function() bountyHopping = false end) -- se o teleport não aconteceu, libera pra tentar de novo
	end)
end

TeleportService.TeleportInitFailed:Connect(function()
	bountyHopping = false
end)

-- se acabou de chegar aqui vindo de uma troca do Bounty, religa o Auto Bounty
local bountyResume = false
if readfile and safeIsFile(HOP_FILE_FLAG) then
	local ok, txt = pcall(readfile, HOP_FILE_FLAG)
	bountyResume = ok and txt == "1"
	if writefile then pcall(writefile, HOP_FILE_FLAG, "0") end
end

stopBounty = function()
	bountying = false
	bountyHopping = false
	bountyTarget = nil
	if bountyConn then
		bountyConn:Disconnect()
		bountyConn = nil
	end
	bountyT.set(false)
	bountyStatus.Text = "Bounty: stopped"

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
	if not (farming and noclip) then restoreCollision() end

	if bountyEnabledPunch then
		setAutoPunch(false)
		bountyEnabledPunch = false
	end
end

startBounty = function()
	if farming then stopFarm() end -- Farm e Bounty não rodam juntos
	bountying = true
	bountyT.set(true)
	bountyTarget = nil
	table.clear(bountyDone)
	bountyEnabledPunch = not autoPunch
	setAutoPunch(true)
	bountyStatus.Text = "Bounty: searching..."
	bountyStartAt = os.clock()
	bountyHopping = false
	bountyConn = RunService.Heartbeat:Connect(function(dt)
		if not running then
			stopBounty()
			return
		end

		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end
		if chestBusy then return end -- o Auto Collect Chests está teleportando

		-- o alvo atual acabou? (morreu, saiu, ficou invisível ou não toma dano)
		if bountyTarget then
			local tchar, thum, troot = bountyParts(bountyTarget)
			local finished = false
			if not bountyTarget.Parent then
				finished = true -- saiu do jogo
			elseif not (tchar and thum and troot) or thum.Health <= 0 or isGone(tchar) then
				finished = true -- morreu / respawnando / invisível
			else
				if thum.Health < bountyHp then bountyHpTime = os.clock() end
				bountyHp = thum.Health
				if os.clock() - bountyHpTime > BOUNTY_TIMEOUT then finished = true end
				-- zona segura / PvP desligado: troca de player na hora (só conta depois que chegou perto do alvo,
				-- senão o aviso de quando você ainda está saindo de uma zona segura descartaria todo mundo)
				if not finished and (root.Position - troot.Position).Magnitude <= BOUNTY_HEIGHT + 20 and bountyBlocked() then
					finished = true
				end
			end
			if finished then
				bountyDone[bountyTarget] = true -- não vai de novo até a lista reiniciar
				bountyTarget = nil
			end
		end

		-- procura o próximo
		if not bountyTarget then
			local t, remaining, others = pickBountyTarget(root.Position)
			if t then
				bountyTarget = t
				local _, thum = bountyParts(t)
				bountyHp = thum and thum.Health or 0
				bountyHpTime = os.clock()
				bountyStatus.Text = "Target: " .. t.DisplayName .. " | remaining: " .. remaining
			else
				if others > 0 and remaining == 0 then
					bountyHop("everyone visited") -- troca de servidor em vez de reiniciar a lista
				elseif others == 0 and os.clock() - bountyStartAt > 6 then
					bountyHop("empty server")
				elseif not bountyHopping then
					bountyStatus.Text = others == 0 and "Bounty: no other players" or "Bounty: waiting for players"
				end
				-- sem alvo: fica parado onde está
				hum.PlatformStand = true
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				return
			end
		end

		local tchar, thum, troot = bountyParts(bountyTarget)
		if not (tchar and thum and troot) then return end

		local height, faceDown = BOUNTY_HEIGHT, true

		-- voa até ficar em cima do alvo e acompanha o movimento dele
		hum.PlatformStand = true
		local goal = troot.Position + Vector3.new(0, height, 0)
		local current = root.Position
		local offset = goal - current
		local dist = offset.Magnitude
		local newPos = goal
		local bMove = gui:GetAttribute("BountyMove")
		if bMove == "Teleport" then
			if dist <= 3 then newPos = current end -- já está no ponto: não mexe (evita tremer)
		elseif bMove == "Instant" then
			newPos = goal
		elseif dist > 0.01 then
			local step = math.min(dist, BOUNTY_SPEED * dt)
			newPos = current + offset.Unit * step
		end
		local rotation = root.CFrame - root.CFrame.Position
		if faceDown then
			rotation = CFrame.Angles(-math.pi / 2, 0, 0)
		end
		root.CFrame = CFrame.new(newPos) * rotation
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
end

bountyT = newToggle(bountyPage, "Auto Bounty", UDim2.new(0.5, -4, 0, 36), nil, 14, false, function()
	if bountying then stopBounty() else startBounty() end
end)

local bountyResetBtn = newButton(bountyPage, "Reset list", UDim2.new(0.5, -4, 0, 36), UDim2.new(0.5, 4, 0, 0), 13, 8)
bountyResetBtn.MouseButton1Click:Connect(function()
	table.clear(bountyDone)
	bountyTarget = nil
end)

newLabel(bountyPage, "Chases each player until they die or turn invisible (skips anyone with a higher level than yours); after everyone was visited, joins another server with 5+ players.",
	UDim2.new(1, 0, 0, 48), UDim2.new(0, 0, 0, 108), 12).TextWrapped = true

-- seletor do modo de movimento do Bounty (Fly / Teleport / Instant), igual ao do Farm
do
	local MODES = {"Fly", "Teleport", "Instant"}
	gui:SetAttribute("BountyMove", "Fly")

	local box = Instance.new("TextButton")
	box.Size = UDim2.new(0.5, -4, 0, 26)
	box.Position = UDim2.new(0, 0, 0, 74)
	box.Text = ""
	box.Font = Enum.Font.FredokaOne
	box.TextSize = 13
	box.AutoButtonColor = false
	box.BorderSizePixel = 0
	box.Parent = bountyPage
	corner(box, 6)

	local list = Instance.new("Frame")
	list.Size = UDim2.new(0.5, -4, 0, #MODES * 24 + (#MODES - 1) * 4)
	list.Position = UDim2.new(0, 0, 0, 104)
	list.BorderSizePixel = 0
	list.Visible = false
	list.ZIndex = 30
	list.Parent = bountyPage
	corner(list, 6)
	reg(function()
		list.BackgroundColor3 = T.bg
		setBorder(list)
	end, list)
	newLayout(list, false, 4)

	local btns = {}
	local function refresh()
		local cur = gui:GetAttribute("BountyMove")
		box.Text = "Move: " .. tostring(cur)
		box.BackgroundColor3 = T.panel
		box.TextColor3 = T.text
		setBorder(box)
		for name, b in pairs(btns) do
			local on = name == cur
			paintSel(b, on)
			b.UIStroke.Enabled = on
		end
	end
	reg(refresh, box)

	for _, name in ipairs(MODES) do
		local b = newButton(list, name, UDim2.new(1, 0, 0, 24), nil, 13)
		b:SetAttribute("selKey", "btnSel")
		addStroke(b)
		btns[name] = b
		b.MouseButton1Click:Connect(function()
			gui:SetAttribute("BountyMove", name)
			list.Visible = false
			refresh()
		end)
	end
	for _, d in ipairs(list:GetDescendants()) do
		if d:IsA("GuiObject") then d.ZIndex = 31 end
	end
	box.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
	refresh()
end

if bountyResume then
	task.spawn(function()
		-- so religa o Bounty se o acesso Premuin estiver liberado (espera ate 2 min pelo key system)
		local waited = 0
		while running and gui:GetAttribute("Premium") ~= true and waited < 120 do
			task.wait(1)
			waited = waited + 1
		end
		if not (running and gui:GetAttribute("Premium") == true) then return end
		task.wait(4)
		if running and not bountying then startBounty() end
	end)
end

-- ================= SUB-ABA CHESTS: AUTO COLLECT =================
-- Teleporta (um por vez) para cada item dentro de workspace.Chests. Pastas aninhadas são percorridas.
-- Estrutura real dos baús no jogo: NÃO confirmada — use "List chests (F9)" para ver o que existe na pasta.
local chestReturn = true -- volta ao ponto onde você estava ao desligar (só se o Auto Farm estiver desligado)

local chestStatus = newLabel(chestPage, "Chests: stopped", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 46), 13)
chestStatus.TextTruncate = Enum.TextTruncate.AtEnd

newToggle(chestPage, "Auto Chests", UDim2.new(0.5, -4, 0, 36), nil, 13, false, function(v)
	chestsOn = v
end)

local function collectChestList()
	local list = {}
	local folder = workspace:FindFirstChild("Chests")
	if not folder then return list, false end
	local function walk(container)
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Folder") then
				walk(item)
			else
				table.insert(list, item)
			end
		end
	end
	walk(folder)
	return list, true
end

local function getChestPart(chest)
	if chest:IsA("BasePart") then return chest end
	if chest:IsA("Model") then
		return chest.PrimaryPart or chest:FindFirstChildWhichIsA("BasePart", true)
	end
	return chest:FindFirstChildWhichIsA("BasePart", true)
end

-- extras (só se o executor tiver as funções): simula o toque e aciona ProximityPrompt do baú
local function triggerChest(chest, part, root)
	if firetouchinterest then
		pcall(function()
			firetouchinterest(root, part, 0)
			firetouchinterest(root, part, 1)
		end)
	end
	if fireproximityprompt then
		for _, d in ipairs(chest:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				pcall(fireproximityprompt, d)
			end
		end
	end
end

local listBtn = newButton(chestPage, "List chests (F9)", UDim2.new(0.5, -4, 0, 36), UDim2.new(0.5, 4, 0, 0), 13, 8)
listBtn.MouseButton1Click:Connect(function()
	local list, found = collectChestList()
	if not found then
		warn("[CombatGui] workspace.Chests not found")
		chestStatus.Text = "workspace.Chests does not exist"
		return
	end
	chestStatus.Text = "Chests in folder: " .. #list
	print("[CombatGui] workspace.Chests:", #list, "itens")
	for i, c in ipairs(list) do
		if i > 40 then
			print("[CombatGui] ... +" .. (#list - 40) .. " items")
			break
		end
		local part = getChestPart(c)
		print("[CombatGui]", i, c.ClassName, c.Name,
			part and ("part: " .. part.Name .. " @ " .. tostring(part.Position)) or "no BasePart (will be ignored)")
	end
end)

newToggle(chestPage, "Return to origin", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 74), 13, true, function(v)
	chestReturn = v
end)

newToggle(chestPage, "Noclip", UDim2.new(0.5, -4, 0, 30), UDim2.new(0.5, 4, 0, 74), 13, true, function(v)
	chestNoclip = v
	if not v and not ((farming or bountying) and noclip) then restoreCollision() end
end)

-- com noclip ligado, o personagem fica "preso" dentro do baú (posição travada a cada frame)
local lastCF -- onde ficar travado (baú atual, ou o ponto inicial)
local function holdChest(t, part)
	if not (chestNoclip and lastCF) then
		task.wait(t)
		return
	end
	local t0 = os.clock()
	repeat
		if not (running and chestsOn) then return end
		local char = player.Character
		local r = char and char:FindFirstChild("HumanoidRootPart")
		-- sem personagem (morto/respawnando): NÃO sai daqui; espera um frame e tenta de novo
		-- (antes ele retornava sem yield e o loop principal travava até o Roblox matar a thread)
		if r then
			if part and part.Parent then lastCF = part.CFrame + CHEST_OFFSET end
			r.CFrame = lastCF
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
		RunService.Heartbeat:Wait()
	until os.clock() - t0 >= t
end

-- sem baús: fica teleportando de mapa em mapa (workspace.Map) pra o jogo fazer os baús nascerem
local chestRoam: {step: (() -> string?)?} = {} -- chestRoam.step é preenchido pela aba Teleports
local chestRoamOn = true
local CHEST_ROAM_WAIT = 0 -- segundos em cada mapa antes de ir pro próximo (0 = troca a cada frame)

newToggle(chestPage, "Roam maps", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 160), 13, true, function(v)
	chestRoamOn = v
end)

-- modo do Auto Chests, seletor igual ao da aba Stats (quadrado mostra o escolhido + lista de opcoes):
-- Teleport (vai ate cada bau) | Instant (toca todos os TouchInterests sem sair do lugar) | Fly (voa ate cada bau)
do
	local MODES = {"Teleport", "Instant", "Fly"}
	local LIST_H = #MODES * 24 + (#MODES - 1) * 4
	gui:SetAttribute("ChestMode", "Teleport")

	local modeBox = Instance.new("TextButton")
	modeBox.Size = UDim2.new(0.5, -4, 0, 30)
	modeBox.Position = UDim2.new(0.5, 4, 0, 160)
	modeBox.Text = ""
	modeBox.Font = Enum.Font.FredokaOne
	modeBox.TextSize = 14
	modeBox.AutoButtonColor = false
	modeBox.BorderSizePixel = 0
	modeBox.Parent = chestPage
	corner(modeBox, 6)

	-- lista de opcoes: abre por cima dos controles (acima do quadrado) e fecha ao escolher
	local modeList = Instance.new("Frame")
	modeList.Size = UDim2.new(0.5, -4, 0, LIST_H)
	modeList.Position = UDim2.new(0.5, 4, 0, 160 - LIST_H - 4)
	modeList.BorderSizePixel = 0
	modeList.Visible = false
	modeList.ZIndex = 30
	modeList.Parent = chestPage
	corner(modeList, 6)
	reg(function()
		modeList.BackgroundColor3 = T.bg
		setBorder(modeList)
	end, modeList)
	newLayout(modeList, false, 4)

	local modeButtons = {}
	local function refreshMode()
		local cur = gui:GetAttribute("ChestMode")
		modeBox.Text = "Mode: " .. tostring(cur)
		modeBox.BackgroundColor3 = T.panel
		modeBox.TextColor3 = T.text
		setBorder(modeBox)
		for name, btn in pairs(modeButtons) do
			local on = name == cur
			paintSel(btn, on)
			btn.UIStroke.Enabled = on
		end
	end
	reg(refreshMode, modeBox)

	for _, name in ipairs(MODES) do
		local btn = newButton(modeList, name, UDim2.new(1, 0, 0, 24), nil, 13)
		btn:SetAttribute("selKey", "btnSel")
		addStroke(btn)
		modeButtons[name] = btn
		btn.MouseButton1Click:Connect(function()
			gui:SetAttribute("ChestMode", name)
			modeList.Visible = false
			refreshMode()
		end)
	end

	-- filhos acima do fundo da lista (o ScreenGui pode usar ZIndex global: sem isso o texto some atras do fundo)
	for _, d in ipairs(modeList:GetDescendants()) do
		if d:IsA("GuiObject") then d.ZIndex = 31 end
	end

	modeBox.MouseButton1Click:Connect(function()
		modeList.Visible = not modeList.Visible
	end)
	refreshMode()
end

local function roamMaps(idleText)
	local name = chestRoamOn and chestRoam.step and chestRoam.step()
	if not name then
		chestStatus.Text = idleText
		holdChest(1)
		return
	end
	chestBusy = true
	chestStatus.Text = "No chests: going to " .. name
	local char = player.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if r then lastCF = r.CFrame end -- com noclip, fica travado no mapa até o próximo
	holdChest(CHEST_ROAM_WAIT)
	chestBusy = false
end

local chestWaitLabel = newLabel(chestPage, "", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 112), 13)
local chestWaitSlider
local function setChestWait(value)
	CHEST_WAIT = math.clamp(math.floor(value * 100 + 0.5) / 100, CHEST_WAIT_MIN, CHEST_WAIT_MAX)
	chestWaitSlider.setAlpha((CHEST_WAIT - CHEST_WAIT_MIN) / (CHEST_WAIT_MAX - CHEST_WAIT_MIN))
	chestWaitLabel.Text = ("Wait time per chest: %.2fs"):format(CHEST_WAIT)
end
chestWaitSlider = newSlider(chestPage, UDim2.new(0, 8, 0, 142), function(alpha)
	setChestWait(CHEST_WAIT_MIN + alpha * (CHEST_WAIT_MAX - CHEST_WAIT_MIN))
end)
setChestWait(CHEST_WAIT)

task.spawn(function()
	local wasOn = false
	local home -- CFrame de onde você estava quando ligou
	local lastWarn = 0
	local didTp = false -- true se o Auto Chests teleportou o personagem (pra "Return to origin")

	while running do
		if chestsOn then
			-- cada volta roda protegida: se der erro, o loop NÃO morre (antes ele parava pra sempre)
			local okLap, errLap = pcall(function()
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local myHum = char and char:FindFirstChildOfClass("Humanoid")
			if not wasOn then
				wasOn = true
				home = root and root.CFrame
				lastCF = home
				didTp = false
			end

			-- morto / respawnando: espera e continua depois (sempre com yield)
			if not (root and myHum and myHum.Health > 0) then
				chestBusy = false
				chestStatus.Text = "Chests: waiting for respawn..."
				task.wait(0.3)
				return
			end
			if not home then home = root.CFrame end

			local list, found = collectChestList()

			-- ===== modo Instant: toca todos os TouchInterests de uma vez, sem teleportar =====
			if gui:GetAttribute("ChestMode") == "Instant" then
				if not found then
					chestStatus.Text = "workspace.Chests does not exist"
					task.wait(1)
				elseif #list == 0 then
					chestStatus.Text = "Chests: none right now"
					task.wait(0.5)
				elseif not firetouchinterest then
					chestStatus.Text = "Instant needs firetouchinterest (not supported here)"
					task.wait(1)
				else
					local n = 0
					for _, chest in ipairs(list) do
						if chest.Parent then
							local touched = false
							for _, d in ipairs(chest:GetDescendants()) do
								if d:IsA("TouchInterest") and d.Parent and d.Parent:IsA("BasePart") then
									touched = true
									pcall(function()
										firetouchinterest(root, d.Parent, 0)
										firetouchinterest(root, d.Parent, 1)
									end)
								end
							end
							local part = getChestPart(chest)
							if part then
								if not touched then triggerChest(chest, part, root) end
								n = n + 1
							end
						end
					end
					chestStatus.Text = ("Instant: touched %d chests"):format(n)
					task.wait(0.1)
				end
				return
			end
			didTp = true

			if not found then
				chestStatus.Text = "workspace.Chests does not exist"
				if os.clock() - lastWarn > 5 then
					lastWarn = os.clock()
					warn("[CombatGui] workspace.Chests not found")
				end
				roamMaps("workspace.Chests does not exist")
			elseif #list == 0 then
				roamMaps("Chests: none right now")
			else
				chestBusy = true
					local visited = 0
				for i, chest in ipairs(list) do
					if not (running and chestsOn) then break end
					char = player.Character
					root = char and char:FindFirstChild("HumanoidRootPart")
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if root and hum and hum.Health > 0 and chest.Parent then
						local part = getChestPart(chest)
						if part then
								visited += 1
							chestStatus.Text = ("Chest %d/%d: %s"):format(i, #list, chest.Name)
							-- modo Fly: voa ate o bau (350 studs/s) em vez de aparecer nele
							if gui:GetAttribute("ChestMode") == "Fly" then
								local tFly = os.clock()
								while running and chestsOn and part.Parent and root.Parent do
									local off = (part.Position + CHEST_OFFSET) - root.Position
									local dist = off.Magnitude
									if dist <= 1 or os.clock() - tFly > 10 then break end
									local dtFly = RunService.Heartbeat:Wait()
									local rot = root.CFrame - root.CFrame.Position
									root.CFrame = CFrame.new(root.Position + off.Unit * math.min(dist, 350 * dtFly)) * rot
									root.AssemblyLinearVelocity = Vector3.zero
									root.AssemblyAngularVelocity = Vector3.zero
									lastCF = root.CFrame
								end
							end
							lastCF = part.CFrame + CHEST_OFFSET -- dentro do baú
							root.CFrame = lastCF
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
							triggerChest(chest, part, root)
							holdChest(CHEST_WAIT, part)
						end
					end
				end
				chestBusy = false
					if chestsOn then
						if visited == 0 then
							-- itens na pasta mas nenhum com parte carregada (ex.: StreamingEnabled): vai pros mapas
							roamMaps("Chests: none collectable right now")
						else
							chestStatus.Text = "Chests: full lap (" .. visited .. ")"
							holdChest(CHEST_PASS_DELAY)
						end
					end
				end
			end)
			if not okLap then
				chestBusy = false
				warn("[CombatGui] Auto Chests error (continuing):", errLap)
				task.wait(0.5)
			end
		else
			if wasOn then
				wasOn = false
				chestBusy = false
				chestStatus.Text = "Chests: stopped"
				lastCF = nil
				if not ((farming or bountying) and noclip) then restoreCollision() end
				if chestReturn and home and didTp and not farming then
					local char = player.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if root then
						root.CFrame = home
						root.AssemblyLinearVelocity = Vector3.zero
					end
				end
				home = nil
			end
			task.wait(0.1)
		end
	end
end)


-- ================= SUB-ABA FRUIT: TELEPORTA PRAS FRUTAS DO WORKSPACE =================
-- Procura qualquer Tool dentro de workspace cujo nome TERMINA em "Fruit" (ex.: "Bomb Fruit"), ignorando as que já
-- estão na mão de alguém, e teleporta em cima da mais próxima até ela sumir (pegar). Usa a mesma função de toque /
-- ProximityPrompt do Auto Chests. Pausa o voo do Auto Farm enquanto teleporta.
do
	local fruitPage = subPages.Fruit
	local F = {on = false, set = {}, skip = {}, back = true}

	function F.isFruit(inst)
		return inst:IsA("Tool") and string.sub(string.lower(inst.Name), -5) == "fruit"
	end

	-- devolve a parte pra onde teleportar, ou nil se a fruta sumiu / está na mão de alguém
	function F.valid(t)
		if not t.Parent or not t:IsDescendantOf(workspace) then return nil end
		local par = t.Parent
		if par:IsA("Model") and par:FindFirstChildOfClass("Humanoid") then return nil end
		return t:FindFirstChild("Handle") or t:FindFirstChildWhichIsA("BasePart", true)
	end

	function F.scan()
		table.clear(F.set)
		for _, d in ipairs(workspace:GetDescendants()) do
			if F.isFruit(d) then F.set[d] = true end
		end
	end

	function F.nearest(pos)
		local best, bestPart, bestDist, count = nil, nil, nil, 0
		for t in pairs(F.set) do
			local part = F.valid(t)
			if not part then
				F.set[t] = nil
			elseif not F.skip[t] then
				count += 1
				local d = (part.Position - pos).Magnitude
				if not bestDist or d < bestDist then best, bestPart, bestDist = t, part, d end
			end
		end
		return best, bestPart, count
	end

	-- teleporta em cima da fruta e tenta pegar até ela sumir (máx. 2s); se não sumir, ignora ela
	function F.collect(tool)
		local t0 = os.clock()
		repeat
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local part = F.valid(tool)
			if not (root and part and running) then return end
			root.CFrame = part.CFrame
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			triggerChest(tool, part, root)
			RunService.Heartbeat:Wait()
		until os.clock() - t0 > 2 or not F.valid(tool)
		if F.valid(tool) then F.skip[tool] = true end
	end

	F.status = newLabel(fruitPage, "Fruits: stopped", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 46), 13)
	F.status.TextTruncate = Enum.TextTruncate.AtEnd

	newToggle(fruitPage, "Auto Fruit", UDim2.new(0.5, -4, 0, 36), nil, 14, false, function(v)
		F.on = v
		if F.conn then
			F.conn:Disconnect()
			F.conn = nil
		end
		if v then
			table.clear(F.skip)
			F.scan()
			F.conn = workspace.DescendantAdded:Connect(function(d)
				if F.isFruit(d) then F.set[d] = true end
			end)
		else
			chestBusy = false
			F.status.Text = "Fruits: stopped"
		end
	end)

	newToggle(fruitPage, "Return to origin", UDim2.new(0.5, -4, 0, 36), UDim2.new(0.5, 4, 0, 0), 12, true, function(v)
		F.back = v
	end)

	local listFruitBtn = newButton(fruitPage, "List (F9)", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 74), 13, 8)
	listFruitBtn.MouseButton1Click:Connect(function()
		F.scan()
		local n = 0
		for t in pairs(F.set) do
			local part = F.valid(t)
			if part then
				n += 1
				print("[CombatGui] Fruit:", t:GetFullName(), "@", tostring(part.Position))
			end
		end
		F.status.Text = "Fruits in workspace: " .. n
	end)

	local goFruitBtn = newButton(fruitPage, "Go to nearest", UDim2.new(0.5, -4, 0, 30), UDim2.new(0.5, 4, 0, 74), 12, 8)
	goFruitBtn.MouseButton1Click:Connect(function()
		if F.on then return end -- o Auto Fruit já faz isso sozinho
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		F.scan()
		local tool = F.nearest(root.Position)
		if not tool then
			F.status.Text = "No fruit in workspace"
			return
		end
		F.status.Text = "Going to: " .. tool.Name
		task.spawn(function()
			chestBusy = true
			F.collect(tool)
			chestBusy = false
		end)
	end)

	newLabel(fruitPage, "Finds Tools in workspace whose name ends in \"Fruit\" and teleports to them.",
		UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 112), 12).TextWrapped = true

	-- ===== Auto Spin: compra com Candy (>= 100) e o giro grátis (BFRandom) a cada 2 horas =====
	F.spin = {on = false, lastFree = nil}
	local SPIN_CANDY_MIN = 100
	local SPIN_FREE_EVERY = 2 * 3600 -- segundos

	F.spin.status = newLabel(fruitPage, "Auto Spin: stopped", UDim2.new(1, 0, 0, 36), UDim2.new(0, 0, 0, 196), 12)
	F.spin.status.TextWrapped = true
	F.spin.status.TextYAlignment = Enum.TextYAlignment.Top

	-- InvokeServer sem travar o loop se o servidor nunca responder (espera até 5s)
	function F.spin.call(remoteName, ...)
		local args = table.pack(...)
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local remote = remotes and remotes:FindFirstChild(remoteName)
		if not remote then
			warn("[CombatGui] Remotes." .. remoteName .. " not found")
			return false
		end
		local done, ok, res = false, false, nil
		task.spawn(function()
			ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
			done = true
		end)
		local t0 = os.clock()
		while not done and os.clock() - t0 < 5 do task.wait(0.1) end
		print("[CombatGui] Auto Spin:", remoteName, "| ok:", done and ok, "| result:", res)
		return done and ok, res
	end

	function F.spin.candy()
		local data = player:FindFirstChild("Data")
		local c = data and data:FindFirstChild("Candy")
		if c and c:IsA("ValueBase") then return tonumber(c.Value) or 0 end
		return 0
	end

	newToggle(fruitPage, "Auto Spin", UDim2.new(1, 0, 0, 36), UDim2.new(0, 0, 0, 156), 14, false, function(v)
		F.spin.on = v
		if v then
			F.spin.lastFree = nil -- giro grátis na hora e depois a cada 2h
		else
			F.spin.status.Text = "Auto Spin: stopped"
		end
	end)

	task.spawn(function()
		while running and gui.Parent ~= nil do
			if F.spin.on then
				-- giro grátis a cada 2 horas
				if not F.spin.lastFree or os.clock() - F.spin.lastFree >= SPIN_FREE_EVERY then
					F.spin.status.Text = "Auto Spin: free spin..."
					F.spin.call("BFRandom", "Buy")
					F.spin.lastFree = os.clock()
				end
				-- Candy: enquanto tiver 100 ou mais
				local candy = F.spin.candy()
				while F.spin.on and running and candy >= SPIN_CANDY_MIN do
					F.spin.status.Text = ("Auto Spin: Candy %d, buying..."):format(candy)
					F.spin.call("TestingEvent", "CandyFruit", "Buy", 1, 1)
					task.wait(1)
					local after = F.spin.candy()
					if after >= candy then task.wait(10) end -- a compra não gastou Candy (falhou?): não fica spammando
					candy = after
				end
				if F.spin.on then
					local nextFree = math.max(0, SPIN_FREE_EVERY - (os.clock() - (F.spin.lastFree or os.clock())))
					F.spin.status.Text = ("Auto Spin: Candy %d (needs %d) | free spin in %dh %02dm"):format(
						candy, SPIN_CANDY_MIN, math.floor(nextFree / 3600), math.floor(nextFree % 3600 / 60))
				end
				task.wait(2)
			else
				task.wait(0.5)
			end
		end
	end)

	task.spawn(function()
		local home
		while running do
			if F.on then
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 then
					local tool, _, n = F.nearest(root.Position)
					if tool then
						chestBusy = true
						if not home then home = root.CFrame end
						F.status.Text = ("Going to: %s (%d)"):format(tool.Name, n)
						F.collect(tool)
					else
						if home then
							if F.back and not farming and not bountying and not chestsOn then
								local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
								if r then
									r.CFrame = home
									r.AssemblyLinearVelocity = Vector3.zero
								end
							end
							home = nil
						end
						if not chestsOn then chestBusy = false end
						F.status.Text = "Fruits: none right now"
						task.wait(0.4)
					end
				else
					task.wait(0.3)
				end
			else
				home = nil
				task.wait(0.2)
			end
		end
	end)

	gui.Destroying:Connect(function()
		F.on = false
		if F.conn then F.conn:Disconnect() end
	end)
end

-- ================= ABA QUESTS: AUTO SABER =================
-- Sequência: 6 pontos (tocha) -> segura a Torch 5s -> pega o Cup -> espera 3s -> ShankPuzzleRequest -> RichManRequest("Talk")
-- -> equipa a Relic -> vai até o Saber Expert e mata. Desliga sozinho no fim.
-- (função própria: o topo do script já está no limite de variáveis locais)
;(function()
	local page = pages["Quests"]
	local Q = {on = false, busy = false}

	local TORCH_SPOTS = {
		Vector3.new(-1420, 49, 22), Vector3.new(-1180, 20, 188), Vector3.new(-1648, 24, 438),
		Vector3.new(-1325, 30, -461), Vector3.new(-1152, 3, -701), Vector3.new(-1609, 12, 165),
	}
	local P = {
		torch   = Vector3.new(1114, 5, 4352),
		cup     = Vector3.new(1114, 8, 4366),
		wait3   = Vector3.new(1395, 38, -1322),
		shank   = Vector3.new(1458, 89, -1389),
		richman = Vector3.new(-910, 14, 4079),
		expert  = Vector3.new(-1407, 30, 5),
	}
	local HOLD_TORCH, HOLD_WAIT = 5, 3  -- segundos parado
	local TOOL_TIMEOUT = 10             -- segundos esperando um item aparecer
	local EXPERT_TIMEOUT = 25           -- segundos esperando o Saber Expert aparecer

	Q.tog = newToggle(page, "Auto Saber", UDim2.new(1, 0, 0, 36), nil, 14, false, function(v)
		if v and Q.busy then
			Q.tog.set(false)
			Q.status.Text = "Still stopping the last run, try again"
			return
		end
		Q.on = v
		if not v then
			Q.status.Text = "Stopped"
		else
			task.spawn(Q.start)
		end
	end)
	Q.status = newLabel(page, "Auto Saber: stopped", UDim2.new(1, 0, 0, 36), UDim2.new(0, 0, 0, 44), 13)
	Q.status.TextWrapped = true
	Q.status.TextYAlignment = Enum.TextYAlignment.Top
	newLabel(page, "Torch spots -> hold Torch -> Cup -> Shank puzzle -> Rich Man -> Relic -> kills the Saber Expert, then turns itself off.",
		UDim2.new(1, 0, 0, 70), UDim2.new(0, 0, 0, 86), 12).TextWrapped = true

	local function alive() return Q.on and running and gui.Parent ~= nil end
	local function say(t) Q.status.Text = t end

	local function getChar()
		local char = player.Character
		return char, char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
	end

	local function tp(pos)
		local _, root = getChar()
		if not root then return false end
		pcall(function() player:RequestStreamAroundAsync(pos) end) -- ajuda o jogo a carregar a área
		_, root = getChar()
		if not root then return false end
		root.CFrame = CFrame.new(pos)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		return true
	end

	local function findTool(name)
		local lname = string.lower(name)
		local boxes = {}
		if player.Character then table.insert(boxes, player.Character) end
		local bp = player:FindFirstChild("Backpack")
		if bp then table.insert(boxes, bp) end
		for _, box in ipairs(boxes) do
			for _, t in ipairs(box:GetChildren()) do
				if t:IsA("Tool") and string.lower(t.Name) == lname then return t end
			end
		end
	end

	local function equip(name)
		local t = findTool(name)
		local char, _, hum = getChar()
		if t and hum and hum.Health > 0 and t.Parent ~= char then
			pcall(function() hum:EquipTool(t) end)
		end
		return t
	end

	local function waitTool(name, timeout)
		local t0 = os.clock()
		while alive() and os.clock() - t0 < timeout do
			if findTool(name) then return true end
			task.wait(0.2)
		end
		return findTool(name) ~= nil
	end

	-- fica parado em pos por sec segundos (com a ferramenta toolName na mão, se tiver)
	local function hold(sec, pos, toolName)
		local t0 = os.clock()
		while alive() and os.clock() - t0 < sec do
			if toolName then equip(toolName) end
			local _, root = getChar()
			if root then
				if (root.Position - pos).Magnitude > 8 then root.CFrame = CFrame.new(pos) end
				root.AssemblyLinearVelocity = Vector3.zero
			end
			task.wait(0.2)
		end
	end

	-- aciona ProximityPrompts / ClickDetectors / toques perto de você (só funciona se o executor tiver essas funções)
	local function poke(range)
		local _, root = getChar()
		if not root then return end
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
				local part = d.Parent
				if part and part:IsA("BasePart") and (part.Position - root.Position).Magnitude <= range then
					if d:IsA("ProximityPrompt") and fireproximityprompt then
						pcall(fireproximityprompt, d)
					elseif d:IsA("ClickDetector") and fireclickdetector then
						pcall(fireclickdetector, d)
					end
				end
			end
		end
	end

	local function click()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton1(Vector2.new(0, 0))
		end)
	end

	-- InvokeServer sem travar a rotina se o servidor nunca responder (espera até 5s)
	local function invoke(remoteName, ...)
		local args = table.pack(...)
		local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 5)
		local remote = remotes and remotes:WaitForChild(remoteName, 5)
		if not remote then
			warn("[CombatGui] Remotes." .. remoteName .. " not found")
			return false
		end
		local done, ok, res = false, false, nil
		task.spawn(function()
			ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
			done = true
		end)
		local t0 = os.clock()
		while not done and os.clock() - t0 < 5 do task.wait(0.1) end
		print("[CombatGui] " .. remoteName .. ":", done and ok or "no response", res)
		return done and ok
	end

	local function findExpert()
		local folder = workspace:FindFirstChild("Enemies")
		if not folder then return nil end
		for _, e in ipairs(folder:GetChildren()) do
			local base = (string.gsub(e.Name, "%s*[%[%(].*$", ""))
			if base == "Saber Expert" and not isGone(e) then return e end
		end
	end

	local function fail(msg)
		warn("[CombatGui] Auto Saber: " .. msg)
		say("Failed: " .. msg)
		Q.on = false
		Q.tog.set(false)
	end

	local function run()
		if farming then stopFarm() end
		if bountying then stopBounty() end

		-- 1) pontos da tocha
		for i, pos in ipairs(TORCH_SPOTS) do
			if not alive() then return end
			say(("Torch spot %d/%d"):format(i, #TORCH_SPOTS))
			tp(pos)
			task.wait(0.8)
			poke(30)
			task.wait(0.4)
		end
		say("Waiting for the Torch...")
		if not waitTool("Torch", TOOL_TIMEOUT) then return fail("Torch not received") end

		-- 2) segura a Torch parado
		say("Holding the Torch (" .. HOLD_TORCH .. "s)")
		tp(P.torch)
		hold(HOLD_TORCH, P.torch, "Torch")
		if not alive() then return end

		-- 3) Cup
		say("Waiting for the Cup...")
		tp(P.cup)
		task.wait(0.5)
		poke(30)
		if not waitTool("Cup", TOOL_TIMEOUT) then return fail("Cup not received") end

		-- 4) parado 3s
		say("Waiting (" .. HOLD_WAIT .. "s)")
		tp(P.wait3)
		hold(HOLD_WAIT, P.wait3, "Cup")
		if not alive() then return end

		-- 5) Shank puzzle
		say("Shank puzzle...")
		tp(P.shank)
		task.wait(0.5)
		click()
		invoke("ShankPuzzleRequest")
		if not alive() then return end

		-- 6) Rich Man
		say("Talking to the Rich Man...")
		tp(P.richman)
		task.wait(0.5)
		click()
		invoke("RichManRequest", "Talk")
		if not alive() then return end

		-- 7) Relic
		say("Waiting for the Relic...")
		if not waitTool("Relic", TOOL_TIMEOUT) then return fail("Relic not received") end
		equip("Relic")
		tp(P.expert)
		task.wait(0.5)
		click()

		-- 8) Saber Expert
		say("Waiting for the Saber Expert...")
		local expert
		local t0 = os.clock()
		while alive() and os.clock() - t0 < EXPERT_TIMEOUT do
			expert = findExpert()
			if expert then break end
			hold(0.3, P.expert, "Relic")
		end
		if not alive() then return end
		if not expert then return fail("Saber Expert not in workspace.Enemies") end

		say("Killing the Saber Expert...")
		local punchWasOff, clickWasOff = not autoPunch, not autoClick
		setAutoPunch(true)
		punchT.setClick(true)
		while alive() and not isGone(expert) do
			local _, root, hum = getChar()
			local er = getEnemyRoot(expert)
			if root and hum and er then
				hum.PlatformStand = true
				root.CFrame = CFrame.new(er.Position + Vector3.new(0, HOVER_HEIGHT, 0)) * CFrame.Angles(-math.pi / 2, 0, 0)
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
			RunService.Heartbeat:Wait()
		end
		local _, _, hum = getChar()
		if hum then hum.PlatformStand = false end
		if punchWasOff then setAutoPunch(false) end
		if clickWasOff then punchT.setClick(false) end

		if alive() then
			say("Done! Saber Expert is dead.")
			Q.on = false
			Q.tog.set(false)
		end
	end

	Q.start = function()
		Q.busy = true
		local ok, err = pcall(run)
		if not ok then
			warn("[CombatGui] Auto Saber error:", err)
			say("Error (see F9)")
		end
		local _, _, hum = getChar()
		if hum then hum.PlatformStand = false end
		Q.on = false
		Q.tog.set(false)
		Q.busy = false
	end
end)()

-- ================= ABA SHOP: COMPRAS (espadas, habilidades, spin de fruta) =================
-- Cada botão chama o remote da compra; a lista rola pra baixo quando passa do tamanho da janela.
-- (função própria: o topo do script já está no limite de variáveis locais)
;(function()
	local page = pages["Shop"]
	local busy = false

	local status = newLabel(page, "Shop: pick an item", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 0), 13)
	status.TextTruncate = Enum.TextTruncate.AtEnd

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, 0, 1, -26)
	list.Position = UDim2.new(0, 0, 0, 26)
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = page
	corner(list, 6)
	reg(function()
		list.BackgroundColor3 = T.panel
		list.ScrollBarImageColor3 = T.knob
		setBorder(list)
	end, list)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = list
	newLayout(list, false, 5)

	local function buy(label, remoteName, ...)
		if busy then return end
		busy = true
		local args = table.pack(...)
		status.Text = "Buying " .. label .. "..."
		task.spawn(function()
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local remote = remotes and remotes:FindFirstChild(remoteName)
			if not remote then
				status.Text = "Remotes." .. remoteName .. " not found"
				warn("[CombatGui] Remotes." .. remoteName .. " not found")
				busy = false
				return
			end
			local done, ok, res = false, false, nil
			task.spawn(function()
				ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
				done = true
			end)
			local t0 = os.clock()
			while not done and os.clock() - t0 < 5 do task.wait(0.1) end
			print("[CombatGui] Shop:", label, "| ok:", done and ok, "| result:", res)
			if not done then
				status.Text = label .. ": no response"
			elseif not ok then
				status.Text = label .. ": error (see F9)"
			else
				status.Text = label .. ": " .. tostring(res == nil and "sent" or res)
			end
			busy = false
		end)
	end

	local function header(text)
		local l = newLabel(list, text, UDim2.new(1, 0, 0, 20), nil, 14)
		orderCounter += 1
		l.LayoutOrder = orderCounter
	end

	local function item(label, remoteName, ...)
		local args = table.pack(...)
		local b = newButton(list, label, UDim2.new(1, 0, 0, 28), nil, 13, 6)
		b.MouseButton1Click:Connect(function()
			buy(label, remoteName, table.unpack(args, 1, args.n))
		end)
	end

	header("Swords")
	item("Bisento", "SwordDealerRequest", "Buy", "Bisento")
	item("Dual Katana", "SwordDealerRequest", "Buy", "Dual Katana")
	item("Iron Mace", "SwordDealerRequest", "Buy", "Iron Mace")
	item("Katana", "SwordDealerRequest", "Buy", "Katana")
	item("Cutlass", "SwordDealerRequest", "Buy", "Cutlass")

	header("Abilities")
	item("Geppo", "AbilityTeacherRequest", "Buy", "Geppo")
	item("Buso", "AbilityTeacherRequest", "Buy", "Buso")
	item("Flash Step", "AbilityTeacherRequest", "Buy", "FlashStep")

	header("Guns")
	item("Slingshot", "GunDealerRequest", "Buy", "Slingshot")
	item("Musket", "GunDealerRequest", "Buy", "Musket")
	item("Flintlock", "GunDealerRequest", "Buy", "Flintlock")

	header("Fruits")
	item("Spin Fruit", "BFRandom", "Buy")
end)()

-- ================= ABA FIGHTING STYLE: COMPRAR / EQUIPAR =================
;(function()
	local page = pages["Fighting Style"]
	local busy = false
	local status = newLabel(page, "Fighting Style: pick one", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 0), 13)
	status.TextTruncate = Enum.TextTruncate.AtEnd

	local function act(action, style)
		if busy then return end
		busy = true
		status.Text = action .. " " .. style .. "..."
		task.spawn(function()
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local remote = remotes and remotes:FindFirstChild("FightStyleRequest")
			if not remote then
				status.Text = "Remotes.FightStyleRequest not found"
				busy = false
				return
			end
			local done, ok, res = false, false, nil
			task.spawn(function()
				ok, res = pcall(function() return remote:InvokeServer(action, style) end)
				done = true
			end)
			local t0 = os.clock()
			while not done and os.clock() - t0 < 5 do task.wait(0.1) end
			print("[CombatGui] FightStyle:", action, style, "| ok:", done and ok, "| result:", res)
			if not done then
				status.Text = style .. ": no response"
			elseif not ok then
				status.Text = style .. ": error (see F9)"
			else
				status.Text = action .. " " .. style .. ": " .. tostring(res == nil and "sent" or res)
			end
			busy = false
		end)
	end

	for i, style in ipairs({"Electric", "Black Leg", "Water Kung Fu"}) do
		local y = 28 + (i - 1) * 34
		newLabel(page, style, UDim2.new(0.4, 0, 0, 28), UDim2.new(0, 0, 0, y), 14)
		local buyB = newButton(page, "Buy", UDim2.new(0.3, -6, 0, 28), UDim2.new(0.4, 2, 0, y), 13, 6)
		buyB.MouseButton1Click:Connect(function() act("Buy", style) end)
		local eqB = newButton(page, "Equip", UDim2.new(0.3, -6, 0, 28), UDim2.new(0.7, 2, 0, y), 13, 6)
		eqB.MouseButton1Click:Connect(function() act("Equip", style) end)
	end
end)()

-- ================= ESTATÍSTICAS (AUTO UPGRADE) - 2 colunas =================
local upgrading = false
local selectedStats = {} -- na ordem em que foram selecionadas

-- coluna esquerda
newToggle(statsPage, "Auto Upgrade", UDim2.new(0.5, -4, 0, 36), nil, 14, false, function(v)
	upgrading = v
end)

-- quadrado que mostra o PRIMEIRO stat selecionado
local dropBox = Instance.new("TextButton")
dropBox.Size = UDim2.new(0.5, -4, 0, 30)
dropBox.Position = UDim2.new(0, 0, 0, 46)
dropBox.Text = ""
dropBox.Font = Enum.Font.FredokaOne
dropBox.TextSize = 14
dropBox.AutoButtonColor = false
dropBox.BorderSizePixel = 0
dropBox.Parent = statsPage
corner(dropBox, 6)

-- coluna direita: lista de stats
local optionsFrame = Instance.new("Frame")
optionsFrame.Size = UDim2.new(0.5, -4, 0, #STAT_OPTIONS * 28)
optionsFrame.Position = UDim2.new(0.5, 4, 0, 0)
optionsFrame.BackgroundTransparency = 1
optionsFrame.Visible = true
optionsFrame.Parent = statsPage
newLayout(optionsFrame, false, 4)

local optionButtons = {}

local function refreshStats()
	-- o quadrado mostra o primeiro selecionado (vazio se nenhum), na cor dele
	local first = selectedStats[1]
	dropBox.Text = first or ""
	dropBox.BackgroundColor3 = T.panel
	setBorder(dropBox)
	local statCols = T.statColors or STAT_COLORS
	dropBox.TextColor3 = first and statCols[first] or T.text
	for name, btn in pairs(optionButtons) do
		btn:SetAttribute("textColor", statCols[name] or T.text)
		local on = table.find(selectedStats, name) ~= nil
		paintSel(btn, on)
		btn.UIStroke.Enabled = on
	end
end
reg(refreshStats, dropBox)

for _, name in ipairs(STAT_OPTIONS) do
	local btn = newButton(optionsFrame, name, UDim2.new(1, 0, 0, 24), nil, 13)
	btn:SetAttribute("textColor", STAT_COLORS[name] or T.text)
	btn:SetAttribute("selKey", "btnSel")
	addStroke(btn)
	optionButtons[name] = btn

	btn.MouseButton1Click:Connect(function()
		local index = table.find(selectedStats, name)
		if index then
			table.remove(selectedStats, index)
		else
			table.insert(selectedStats, name)
		end
		refreshStats()
	end)
end

-- clicar no quadrado abre/fecha as opções (a seleção continua guardada)
dropBox.MouseButton1Click:Connect(function()
	optionsFrame.Visible = not optionsFrame.Visible
end)

refreshStats()

task.spawn(function()
	while running do
		if upgrading and #selectedStats > 0 then
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local remote = remotes and remotes:FindFirstChild("RequestAddStat")
			if remote then
				for _, stat in ipairs(selectedStats) do
					pcall(function()
						remote:FireServer(stat, STAT_POINTS)
					end)
				end
			end
			task.wait(STAT_DELAY)
		else
			task.wait(0.1)
		end
	end
end)


do
-- ================= ABA TELEPORTS (workspace.Map) =================
-- Lista cada Model dentro de workspace.Map e teleporta você pra ele ao clicar.
-- Pastas dentro do Map são percorridas; só entram na lista os Models.
local TELEPORT_RAY_UP = 60      -- altura (studs) acima do modelo de onde o raio desce procurando o chão
local TELEPORT_LAND_OFFSET = 6  -- quanto acima do chão você aparece
local TELEPORT_FALLBACK_UP = 15 -- se não achar chão, aparece tanto acima do centro do modelo

local tpStatus = newLabel(teleportPage, "Maps: -", UDim2.new(1, -100, 0, 24), UDim2.new(0, 0, 0, 0), 13)
tpStatus.TextTruncate = Enum.TextTruncate.AtEnd

local tpRefreshBtn = newButton(teleportPage, "Refresh", UDim2.new(0, 92, 0, 24), UDim2.new(1, -92, 0, 0), 13, 8)

local tpList = Instance.new("ScrollingFrame")
tpList.Size = UDim2.new(1, 0, 1, -30)
tpList.Position = UDim2.new(0, 0, 0, 30)
tpList.BorderSizePixel = 0
tpList.ScrollBarThickness = 4
tpList.CanvasSize = UDim2.new(0, 0, 0, 0)
tpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
tpList.Parent = teleportPage
corner(tpList, 6)
reg(function()
	tpList.BackgroundColor3 = T.panel
	tpList.ScrollBarImageColor3 = T.knob
	setBorder(tpList)
end, tpList)

local tpPad = Instance.new("UIPadding")
tpPad.PaddingTop = UDim.new(0, 6)
tpPad.PaddingBottom = UDim.new(0, 6)
tpPad.PaddingLeft = UDim.new(0, 6)
tpPad.PaddingRight = UDim.new(0, 10)
tpPad.Parent = tpList

local tpGrid = Instance.new("UIGridLayout")
tpGrid.CellSize = UDim2.new(0.5, -3, 0, 28)
tpGrid.CellPadding = UDim2.new(0, 6, 0, 6)
tpGrid.SortOrder = Enum.SortOrder.LayoutOrder
tpGrid.Parent = tpList

-- lista fixa de locais (substitui os mapas de workspace.Map)
local TELEPORT_SPOTS = {
	{"Windmill", 1092, 18, 1447}, {"Town", -688, 15, 1583}, {"Sky Area 2", -7822, 5606, -1458},
	{"Sky Area 1", -4663, 862, -1778}, {"Sky", -5018, 9, -2391}, {"Prision", 5271, 88, 748},
	{"Pirate Town", -1216, 4, 3921}, {"Mob Boss", -2799, 13, 5423}, {"Marine Start", -2924, 41, 2003},
	{"Marine Base", -5023, 28, 4327}, {"Magma", -5357, 9, 8527}, {"Jungle", -1444, 61, -37},
	{"Ice", 1386, 87, -1340}, {"Fountain City", 5910, 38, 3991}, {"Desert", 931, 6, 4481},
	{"Colosseum", -1683, 39, -3149}, {"UnderWater City", 61165, 6, 1820},
}
local function collectMaps()
	local list = {}
	for _, d in ipairs(TELEPORT_SPOTS) do
		table.insert(list, {Name = d[1], pos = Vector3.new(d[2], d[3], d[4])})
	end
	return list, true
end

local function teleportToMap(model)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (root and hum and hum.Health > 0) then
		tpStatus.Text = "No living character"
		return
	end
	if type(model) == "table" then -- ponto fixo (UnderWater City)
		pcall(function() player:RequestStreamAroundAsync(model.pos) end)
		root.CFrame = CFrame.new(model.pos)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		tpStatus.Text = "Teleported: " .. model.Name
		return
	end
	if not model.Parent then
		tpStatus.Text = "Map no longer exists (Refresh)"
		return
	end

	local ok, boxCF, boxSize = pcall(function() return model:GetBoundingBox() end)
	local center = ok and boxCF.Position or model:GetPivot().Position
	local sizeY = ok and boxSize.Y or 0

	-- ajuda o jogo a carregar a área (StreamingEnabled)
	pcall(function() player:RequestStreamAroundAsync(center) end)

	-- desce um raio de cima do modelo pra achar o chão e não cair no vazio / dentro de parede
	local target = center + Vector3.new(0, TELEPORT_FALLBACK_UP, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {model}
	local origin = center + Vector3.new(0, sizeY / 2 + TELEPORT_RAY_UP, 0)
	local hit = workspace:Raycast(origin, Vector3.new(0, -(sizeY + TELEPORT_RAY_UP * 2), 0), params)
	if hit then
		target = hit.Position + Vector3.new(0, TELEPORT_LAND_OFFSET, 0)
	end

	root.CFrame = CFrame.new(target)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	tpStatus.Text = "Teleported: " .. model.Name
end

-- usado pelo Auto Collect Chests: vai pro próximo mapa da lista a cada chamada
local roamIndex = 0
chestRoam.step = function()
	local list, found = collectMaps()
	if not found or #list == 0 then return nil end
	roamIndex = roamIndex % #list + 1
	local m = list[roamIndex]
	teleportToMap(m)
	return m.Name
end

local function refreshTeleports()
	for _, child in ipairs(tpList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local list, found = collectMaps()
	if not found then
		tpStatus.Text = "workspace.Map does not exist"
		warn("[CombatGui] workspace.Map not found")
		return
	end
	tpStatus.Text = "Locations: " .. #list
	for _, model in ipairs(list) do
		local b = newButton(tpList, model.Name, UDim2.new(0, 100, 0, 28), nil, 13, 6)
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.MouseButton1Click:Connect(function()
			teleportToMap(model)
		end)
	end
end

tpRefreshBtn.MouseButton1Click:Connect(refreshTeleports)
tabButtons["Teleports"].MouseButton1Click:Connect(refreshTeleports) -- atualiza ao abrir a aba
refreshTeleports()
end


do
-- ================= ABA VISUALS (ESP nos inimigos de workspace.Enemies) =================
-- Boxes + Lines + Glow, com cor rainbow. Tudo feito com Frames/Highlight nativos (não precisa de Drawing).
local espOn = false
local espBoxes, espLines, espGlow, espRainbow = true, true, true, true
local espNames, espHealth = true, true
local espMaxDist = 2000
local ESP_DIST_MIN, ESP_DIST_MAX = 100, 5000
local ESP_MAX_GLOW = 20                          -- o Roblox limita Highlights ativos ao mesmo tempo
local ESP_STATIC_COLOR = Color3.fromRGB(255, 60, 60) -- cor quando o Rainbow está desligado
local ESP_RAINBOW_SPEED = 0.25                   -- voltas de cor por segundo
local ESP_RAINBOW_SPREAD = 0                     -- 0 = todos os inimigos com a mesma cor; ex.: 0.07 = cada um com um tom

local espThemeColor = false           -- true = usa a cor do tema (Redz Hub = vermelho)
local espCustom = ESP_STATIC_COLOR      -- cor escolhida na sub-aba Cores
local rainbowTog, themeTog              -- (um liga => o outro desliga)

local espGui = Instance.new("ScreenGui")
espGui.Name = "CombatGuiESP"
espGui.ResetOnSpawn = false
espGui.IgnoreGuiInset = true
espGui.DisplayOrder = 5
espGui.Parent = player:WaitForChild("PlayerGui")

local espObjs = {} -- [model] = {box, stroke, line, hl}

local function destroyEsp(model)
	local o = espObjs[model]
	if not o then return end
	o.box:Destroy()
	o.line:Destroy()
	o.name:Destroy()
	o.hpBack:Destroy()
	o.hpText:Destroy()
	if o.hl then o.hl:Destroy() end
	espObjs[model] = nil
end

local function clearEsp()
	for model in pairs(espObjs) do destroyEsp(model) end
end

gui.Destroying:Connect(function()
	clearEsp()
	espGui:Destroy()
end)

local function makeEsp(model)
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false
	box.Parent = espGui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = box

	local line = Instance.new("Frame")
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Visible = false
	line.Parent = espGui

	local nameL = Instance.new("TextLabel")
	nameL.BackgroundTransparency = 1
	nameL.AnchorPoint = Vector2.new(0.5, 1)
	nameL.Size = UDim2.fromOffset(200, 14)
	nameL.Font = Enum.Font.FredokaOne
	nameL.TextSize = 13
	nameL.TextStrokeTransparency = 0.3
	nameL.Visible = false
	nameL.Parent = espGui

	local hpBack = Instance.new("Frame")
	hpBack.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	hpBack.BorderSizePixel = 0
	hpBack.Visible = false
	hpBack.Parent = espGui
	local hpFill = Instance.new("Frame")
	hpFill.BorderSizePixel = 0
	hpFill.AnchorPoint = Vector2.new(0, 1)
	hpFill.Position = UDim2.new(0, 0, 1, 0)
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.Parent = hpBack

	local hpText = Instance.new("TextLabel")
	hpText.BackgroundTransparency = 1
	hpText.AnchorPoint = Vector2.new(0.5, 0)
	hpText.Size = UDim2.fromOffset(200, 13)
	hpText.Font = Enum.Font.FredokaOne
	hpText.TextSize = 12
	hpText.TextColor3 = Color3.fromRGB(255, 255, 255)
	hpText.TextStrokeTransparency = 0.3
	hpText.Visible = false
	hpText.Parent = espGui

	local o = {box = box, stroke = stroke, line = line, hl = nil,
		name = nameL, hpBack = hpBack, hpFill = hpFill, hpText = hpText}
	espObjs[model] = o
	return o
end

-- ----- UI: sub-abas ESP / Cores -----
local visSubRow = Instance.new("Frame")
visSubRow.Size = UDim2.new(1, 0, 0, 24)
visSubRow.BackgroundTransparency = 1
visSubRow.Parent = visualsPage
newLayout(visSubRow, true, 6)

local espMain = Instance.new("Frame") -- conteúdo da sub-aba ESP
espMain.Size = UDim2.new(1, 0, 1, -30)
espMain.Position = UDim2.new(0, 0, 0, 30)
espMain.BackgroundTransparency = 1
espMain.Parent = visualsPage

local espColors = Instance.new("Frame") -- conteúdo da sub-aba Cores
espColors.Size = UDim2.new(1, 0, 1, -30)
espColors.Position = UDim2.new(0, 0, 0, 30)
espColors.BackgroundTransparency = 1
espColors.Visible = false
espColors.Parent = visualsPage

local spinMain = Instance.new("Frame") -- conteúdo da sub-aba SpinBot
spinMain.Size = UDim2.new(1, 0, 1, -30)
spinMain.Position = UDim2.new(0, 0, 0, 30)
spinMain.BackgroundTransparency = 1
spinMain.Visible = false
spinMain.Parent = visualsPage

local visSubPages = {ESP = espMain, Colors = espColors, SpinBot = spinMain}
local visSubButtons = {}
local function selectVisSub(name)
	for n, pg in pairs(visSubPages) do
		pg.Visible = (n == name)
		paintSel(visSubButtons[n], n == name)
	end
end
for _, name in ipairs({"ESP", "Colors", "SpinBot"}) do
	local chip = newButton(visSubRow, name, UDim2.new(0, 90, 1, 0), nil, 13)
	visSubButtons[name] = chip
	chip.MouseButton1Click:Connect(function() selectVisSub(name) end)
end
selectVisSub("ESP")

-- estado do ESP numa tabela só (uma variável local em vez de várias)
local ES = {enemies = false, players = false, lastScan = 0}
function ES.update()
	espOn = ES.enemies or ES.players
	ES.lastScan = 0 -- força um novo scan já
	if not espOn then clearEsp() end
end
newToggle(espMain, "ESP Enemies", UDim2.new(0.5, -4, 0, 36), nil, 13, false, function(v)
	ES.enemies = v
	ES.update()
end)
newToggle(espMain, "ESP Players", UDim2.new(0.5, -4, 0, 36), UDim2.new(0.5, 4, 0, 0), 13, false, function(v)
	ES.players = v
	ES.update()
end)
newToggle(espMain, "Boxes", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 46), 13, true, function(v) espBoxes = v end)
newToggle(espMain, "Lines", UDim2.new(0.5, -4, 0, 30), UDim2.new(0.5, 4, 0, 46), 13, true, function(v) espLines = v end)
newToggle(espMain, "Glow", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 84), 13, true, function(v) espGlow = v end)
rainbowTog = newToggle(espMain, "Rainbow", UDim2.new(0.5, -4, 0, 30), UDim2.new(0.5, 4, 0, 84), 13, true, function(v)
	espRainbow = v
	if v and themeTog then
		espThemeColor = false
		themeTog.set(false)
	end
end)

newToggle(espMain, "Names", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 122), 13, true, function(v) espNames = v end)
newToggle(espMain, "Health", UDim2.new(0.5, -4, 0, 30), UDim2.new(0.5, 4, 0, 122), 13, true, function(v) espHealth = v end)

local espDistLabel = newLabel(espMain, "", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 160), 13)
local espDistSlider
local function setEspDist(value)
	espMaxDist = math.clamp(math.floor(value / 50 + 0.5) * 50, ESP_DIST_MIN, ESP_DIST_MAX)
	espDistSlider.setAlpha((espMaxDist - ESP_DIST_MIN) / (ESP_DIST_MAX - ESP_DIST_MIN))
	espDistLabel.Text = ("Max distance: %d studs"):format(espMaxDist)
end
espDistSlider = newSlider(espMain, UDim2.new(0, 8, 0, 190), function(alpha)
	setEspDist(ESP_DIST_MIN + alpha * (ESP_DIST_MAX - ESP_DIST_MIN))
end)
setEspDist(espMaxDist)

-- ----- sub-aba Cores: "Theme color" + RGB (0-255) + cores prontas -----
themeTog = newToggle(espColors, "Theme color", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 0), 13, false, function(v)
	espThemeColor = v
	if v then
		espRainbow = false
		rainbowTog.set(false)
	end
end)

local swatch = Instance.new("TextLabel") -- prévia da cor escolhida
swatch.Size = UDim2.new(0.5, -4, 0, 30)
swatch.Position = UDim2.new(0.5, 4, 0, 0)
swatch.Font = Enum.Font.FredokaOne
swatch.TextSize = 14
swatch.BorderSizePixel = 0
swatch.Parent = espColors
corner(swatch, 8)

local rgbVals = {math.floor(ESP_STATIC_COLOR.R * 255 + 0.5), math.floor(ESP_STATIC_COLOR.G * 255 + 0.5), math.floor(ESP_STATIC_COLOR.B * 255 + 0.5)}
local rgbChans = {
	{"R", Color3.fromRGB(255, 80, 80)},
	{"G", Color3.fromRGB(80, 230, 110)},
	{"B", Color3.fromRGB(90, 140, 255)},
}
local rgbSliders, rgbLabels = {}, {}

local function refreshRGB()
	for i, ch in ipairs(rgbChans) do
		rgbSliders[i].setAlpha(rgbVals[i] / 255)
		rgbLabels[i].Text = ("%s: %d"):format(ch[1], rgbVals[i])
	end
	local r, g, b = rgbVals[1], rgbVals[2], rgbVals[3]
	espCustom = Color3.fromRGB(r, g, b)
	swatch.BackgroundColor3 = espCustom
	swatch.Text = ("#%02X%02X%02X"):format(r, g, b)
	swatch.TextColor3 = (0.299 * r + 0.587 * g + 0.114 * b) > 150 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
end

for i, ch in ipairs(rgbChans) do
	local y = 40 + (i - 1) * 40
	rgbLabels[i] = newLabel(espColors, "", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, y), 13)
	rgbSliders[i] = newSlider(espColors, UDim2.new(0, 8, 0, y + 24), function(alpha)
		rgbVals[i] = math.floor(alpha * 255 + 0.5)
		refreshRGB()
	end, ch[2])
end
refreshRGB()

local function setCustomColor(c)
	rgbVals = {math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)}
	refreshRGB()
end

local ESP_PRESETS = {
	Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 140, 0), Color3.fromRGB(255, 230, 0),
	Color3.fromRGB(0, 255, 80), Color3.fromRGB(0, 230, 255), Color3.fromRGB(40, 90, 255),
	Color3.fromRGB(170, 60, 255), Color3.fromRGB(255, 100, 200), Color3.fromRGB(255, 255, 255),
}
for i, c in ipairs(ESP_PRESETS) do
	local pb = Instance.new("TextButton")
	pb.Size = UDim2.fromOffset(26, 24)
	pb.Position = UDim2.fromOffset((i - 1) * 32, 160)
	pb.Text = ""
	pb.BackgroundColor3 = c
	pb.BorderSizePixel = 0
	pb.AutoButtonColor = false
	pb.Parent = espColors
	corner(pb, 6)
	pb.MouseButton1Click:Connect(function() setCustomColor(c) end)
end

local colorHint = newLabel(espColors, "The chosen color only applies with Rainbow and Theme color off.",
	UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, 188), 11)
colorHint.TextWrapped = true
colorHint.TextYAlignment = Enum.TextYAlignment.Top

-- ----- loop de desenho -----
local function fmtNum(n)
	n = math.floor(n + 0.5)
	if n >= 1e9 then return ("%.1fB"):format(n / 1e9) end
	if n >= 1e6 then return ("%.1fM"):format(n / 1e6) end
	if n >= 1e4 then return ("%.1fK"):format(n / 1e3) end
	return tostring(n)
end

local enemyCache = {}
local function scanEnemies()
	table.clear(enemyCache)
	if ES.enemies then
		local folder = workspace:FindFirstChild("Enemies")
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if m:IsA("Model") then table.insert(enemyCache, m) end
			end
		end
	end
	if ES.players then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p.Character then table.insert(enemyCache, p.Character) end
		end
	end
end

local espConn
espConn = RunService.RenderStepped:Connect(function()
	if not running then
		espConn:Disconnect()
		clearEsp()
		return
	end
	if not espOn then return end

	local cam = workspace.CurrentCamera
	if not cam then return end

	local now = os.clock()
	if now - ES.lastScan > 0.5 then
		ES.lastScan = now
		scanEnemies()
	end

	local camPos = cam.CFrame.Position
	local vp = cam.ViewportSize
	local seen = {}
	local glowCount = 0

	for i, model in ipairs(enemyCache) do
		local hum = model.Parent and model:FindFirstChildOfClass("Humanoid")
		local root = hum and model:FindFirstChild("HumanoidRootPart")
		if root and hum.Health > 0 and (root.Position - camPos).Magnitude <= espMaxDist then
			seen[model] = true
			local o = espObjs[model] or makeEsp(model)
			local color
			if espRainbow then
				color = Color3.fromHSV((now * ESP_RAINBOW_SPEED + i * ESP_RAINBOW_SPREAD) % 1, 1, 1)
			elseif espThemeColor then
				color = T.espColor or T.border or T.accent -- cor do tema atual
			else
				color = espCustom                          -- cor escolhida no RGB
			end

			-- Glow (Highlight)
			if espGlow then
				if not o.hl and glowCount < ESP_MAX_GLOW then
					local hl = Instance.new("Highlight")
					hl.Adornee = model
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillTransparency = 0.55
					hl.OutlineTransparency = 0
					hl.Parent = model
					o.hl = hl
				end
				if o.hl then
					glowCount += 1
					o.hl.Enabled = true
					o.hl.FillColor = color
					o.hl.OutlineColor = color
				end
			elseif o.hl then
				o.hl.Enabled = false
			end

			-- Box / Line / Name / Health (caixa baseada no HumanoidRootPart, não no modelo inteiro)
			local drawn = false
			if espBoxes or espLines or espNames or espHealth then
				local cf = root.CFrame
				local hx, hy, hz = root.Size.X, root.Size.Y * 1.3, root.Size.Z -- meia-largura/altura/profundidade
				local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
				for sx = -1, 1, 2 do
					for sy = -1, 1, 2 do
						for sz = -1, 1, 2 do
							local v = cam:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(hx * sx, hy * sy, hz * sz)))
							if v.Z > 0 then
								drawn = true
								minX = math.min(minX, v.X); maxX = math.max(maxX, v.X)
								minY = math.min(minY, v.Y); maxY = math.max(maxY, v.Y)
							end
						end
					end
				end
				if drawn then
					local w = math.max(maxX - minX, 4)
					local h = math.max(maxY - minY, 4)
					local cx = (minX + maxX) / 2
					if espBoxes then
						o.box.Position = UDim2.fromOffset(minX, minY)
						o.box.Size = UDim2.fromOffset(w, h)
						o.stroke.Color = color
					end
					if espLines then
						local fx, fy = vp.X / 2, vp.Y
						local dx, dy = cx - fx, maxY - fy
						local len = math.sqrt(dx * dx + dy * dy)
						o.line.Position = UDim2.fromOffset((fx + cx) / 2, (fy + maxY) / 2)
						o.line.Size = UDim2.fromOffset(len, 2)
						o.line.Rotation = math.deg(math.atan2(dy, dx))
						o.line.BackgroundColor3 = color
					end
					if espNames then
						o.name.Position = UDim2.fromOffset(cx, minY - 2)
						local plr = Players:GetPlayerFromCharacter(model)
						o.name.Text = plr and plr.DisplayName or model.Name
						o.name.TextColor3 = color
					end
					if espHealth then
						local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
						o.hpBack.Position = UDim2.fromOffset(minX - 6, minY)
						o.hpBack.Size = UDim2.fromOffset(3, h)
						o.hpFill.Size = UDim2.new(1, 0, frac, 0)
						o.hpFill.BackgroundColor3 = Color3.fromHSV(frac * 0.33, 1, 1)
						o.hpText.Position = UDim2.fromOffset(cx, maxY + 2)
						o.hpText.Text = fmtNum(hum.Health) .. " / " .. fmtNum(hum.MaxHealth)
					end
				end
			end
			o.box.Visible = drawn and espBoxes
			o.line.Visible = drawn and espLines
			o.name.Visible = drawn and espNames
			o.hpBack.Visible = drawn and espHealth
			o.hpText.Visible = drawn and espHealth
		end
	end

	-- remove o que sumiu / morreu / ficou longe
	for model in pairs(espObjs) do
		if not seen[model] then destroyEsp(model) end
	end
end)

-- ================= SPINBOT (Visuals > SpinBot) =================
-- gira o seu personagem sem parar (efeito no seu client; pausa sozinho com Auto Farm / Auto Bounty ligado,
-- porque eles precisam mirar o golpe)
local SPIN_MIN, SPIN_MAX = 90, 3600 -- graus por segundo
local spinOn = false
local spinSpeed = 720

local spinLabel = newLabel(spinMain, "", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 46), 13)
local spinSlider
local function setSpinSpeed(value)
	spinSpeed = math.clamp(math.floor(value / 30 + 0.5) * 30, SPIN_MIN, SPIN_MAX)
	spinSlider.setAlpha((spinSpeed - SPIN_MIN) / (SPIN_MAX - SPIN_MIN))
	spinLabel.Text = ("Spin speed: %d deg/s"):format(spinSpeed)
end
spinSlider = newSlider(spinMain, UDim2.new(0, 8, 0, 72), function(alpha)
	setSpinSpeed(SPIN_MIN + alpha * (SPIN_MAX - SPIN_MIN))
end)
setSpinSpeed(spinSpeed)

local function restoreAutoRotate()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.AutoRotate = true end
end

newToggle(spinMain, "SpinBot", UDim2.new(1, 0, 0, 36), nil, 14, false, function(v)
	spinOn = v
	if not v then restoreAutoRotate() end
end)

newLabel(spinMain, "Pauses automatically while Auto Farm or Auto Bounty is on.",
	UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 100), 12).TextWrapped = true

RunService.Heartbeat:Connect(function(dt)
	if not running or not spinOn then return end
	if farming or bountying then return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	hum.AutoRotate = false -- senão o jogo tenta virar o personagem de volta
	root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spinSpeed * dt), 0)
end)

gui.Destroying:Connect(function()
	spinOn = false
	pcall(restoreAutoRotate)
end)
end


-- ================= ABA PLAYER: SUB-ABAS (Geral / Haki) =================
do
	local pg = pages["Player"]
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 24)
	row.BackgroundTransparency = 1
	row.Parent = pg
	newLayout(row, true, 6)

	local sub = {}
	for _, name in ipairs({"General", "Haki"}) do
		local f = Instance.new("Frame")
		f.Name = (name == "General") and "PMain" or "PHaki"
		f.Size = UDim2.new(1, 0, 1, -30)
		f.Position = UDim2.new(0, 0, 0, 30)
		f.BackgroundTransparency = 1
		f.Visible = (name == "General")
		f.Parent = pg
		sub[name] = {frame = f, chip = newButton(row, name, UDim2.new(0, 90, 1, 0), nil, 13)}
	end
	local function pick(n)
		for k, v in pairs(sub) do
			v.frame.Visible = (k == n)
			paintSel(v.chip, k == n)
		end
	end
	for k, v in pairs(sub) do
		v.chip.MouseButton1Click:Connect(function() pick(k) end)
	end
	pick("General")
end

-- ================= ABA PLAYER: DODGE + TELEPORTE PRA FRENTE =================
-- Com o toggle ligado, toda vez que o remote CommE:FireServer("Dodge") for disparado (pelo próprio jogo, ex.: ao
-- apertar a tecla de dodge, ou pelo botão abaixo) você é teleportado DODGE_DISTANCE studs pra frente.
-- Detectar o disparo do jogo precisa de hookmetamethod no executor; o botão funciona mesmo sem ele.
do
	local playerPage = pages["Player"].PMain
	local DODGE_DISTANCE = 50 -- studs pra frente
	local dodgeTp = false
	local selfFire = false    -- true enquanto o próprio botão dispara (pra não teleportar duas vezes)

	local function dodgeForward()
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum and hum.Health > 0) then return end
		local look = root.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.01 then flat = look end -- olhando reto pra cima/baixo
		root.CFrame = root.CFrame + flat.Unit * DODGE_DISTANCE
		root.AssemblyLinearVelocity = Vector3.zero
	end

	local function getCommE()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		return remotes and remotes:FindFirstChild("CommE")
	end

	local playerStatus = newLabel(playerPage, "", UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 170), 12)
	playerStatus.TextWrapped = true
	playerStatus.TextYAlignment = Enum.TextYAlignment.Top

	newToggle(playerPage, "Fast Dash (50 studs)", UDim2.new(1, 0, 0, 36), nil, 14, false, function(v)
		dodgeTp = v
	end)

	local dodgeBtn = newButton(playerPage, "Fast Dash now", UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0, 42), 13, 8)
	dodgeBtn.MouseButton1Click:Connect(function()
		local remote = getCommE()
		if not remote then
			playerStatus.Text = "Remotes.CommE not found"
			return
		end
		selfFire = true
		pcall(function() remote:FireServer("Dodge") end)
		selfFire = false
		if dodgeTp then dodgeForward() end
	end)

	-- detecta o Dodge disparado pelo jogo
	local hookOk = false
	if hookmetamethod and getnamecallmethod then
		local wrap = newcclosure or function(f) return f end
		local old
		hookOk = pcall(function()
			old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
				if dodgeTp and running and not selfFire
					and typeof(self) == "Instance" and self.Name == "CommE"
					and getnamecallmethod() == "FireServer" then
					-- só teleporta se for exatamente FireServer("Dodge"): qualquer outro argumento é ignorado
					if select("#", ...) == 1 and (...) == "Dodge" then task.defer(dodgeForward) end
				end
				return old(self, ...)
			end))
		end)
	end
	playerStatus.Text = hookOk
		and "Detects the Fast Dash fired by the game and teleports forward."
		or "Your executor has no hookmetamethod: use the Fast Dash now button."
end

-- ================= ABA PLAYER: WALKSPEED E JUMPPOWER (slider + interruptor) =================
-- O slider escolhe o valor; o interruptor liga/desliga. Ligado, o valor é reaplicado todo frame
-- (o jogo costuma resetar). Desligado, volta ao padrão (WalkSpeed 16 / JumpPower 50).
do
	local playerPage = pages["Player"].PMain
	local WS_MIN, WS_MAX, WS_DEFAULT = 16, 300, 16
	local JP_MIN, JP_MAX, JP_DEFAULT = 50, 500, 50
	local S = {ws = WS_DEFAULT, jp = JP_DEFAULT, wsOn = false, jpOn = false}

	local function getHum()
		local char = player.Character
		return char and char:FindFirstChildOfClass("Humanoid")
	end

	-- WalkSpeed
	local wsLabel = newLabel(playerPage, "", UDim2.new(0.5, -4, 0, 24), UDim2.new(0, 0, 0, 78), 13)
	local wsSlider
	local function setWs(value)
		S.ws = math.clamp(math.floor(value + 0.5), WS_MIN, WS_MAX)
		wsSlider.setAlpha((S.ws - WS_MIN) / (WS_MAX - WS_MIN))
		wsLabel.Text = ("WalkSpeed: %d"):format(S.ws)
	end
	wsSlider = newSlider(playerPage, UDim2.new(0, 8, 0, 108), function(alpha)
		setWs(WS_MIN + alpha * (WS_MAX - WS_MIN))
	end)
	setWs(S.ws)
	newToggle(playerPage, "Enable", UDim2.new(0.5, -4, 0, 24), UDim2.new(0.5, 4, 0, 78), 12, false, function(v)
		S.wsOn = v
		if not v then
			local hum = getHum()
			if hum then hum.WalkSpeed = WS_DEFAULT end
		end
	end)

	-- JumpPower
	local jpLabel = newLabel(playerPage, "", UDim2.new(0.5, -4, 0, 24), UDim2.new(0, 0, 0, 122), 13)
	local jpSlider
	local function setJp(value)
		S.jp = math.clamp(math.floor(value + 0.5), JP_MIN, JP_MAX)
		jpSlider.setAlpha((S.jp - JP_MIN) / (JP_MAX - JP_MIN))
		jpLabel.Text = ("JumpPower: %d"):format(S.jp)
	end
	jpSlider = newSlider(playerPage, UDim2.new(0, 8, 0, 152), function(alpha)
		setJp(JP_MIN + alpha * (JP_MAX - JP_MIN))
	end)
	setJp(S.jp)
	newToggle(playerPage, "Enable", UDim2.new(0.5, -4, 0, 24), UDim2.new(0.5, 4, 0, 122), 12, false, function(v)
		S.jpOn = v
		if not v then
			local hum = getHum()
			if hum then hum.JumpPower = JP_DEFAULT end
		end
	end)

	-- reaplica em Stepped (antes da física) e Heartbeat, e também na hora que o jogo tentar resetar o valor
	local hooked = setmetatable({}, {__mode = "k"})
	local function apply()
		if not running then return end
		local hum = getHum()
		if not hum then return end
		if not hooked[hum] then
			hooked[hum] = true
			hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
				if running and S.wsOn and hum.WalkSpeed ~= S.ws then hum.WalkSpeed = S.ws end
			end)
			hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
				if running and S.jpOn and hum.JumpPower ~= S.jp then hum.JumpPower = S.jp end
			end)
		end
		if S.wsOn and hum.WalkSpeed ~= S.ws then hum.WalkSpeed = S.ws end
		if S.jpOn then
			if not hum.UseJumpPower then hum.UseJumpPower = true end
			if hum.JumpPower ~= S.jp then hum.JumpPower = S.jp end
		end
	end
	RunService.Stepped:Connect(apply)
	RunService.Heartbeat:Connect(apply)

	gui.Destroying:Connect(function()
		local hum = getHum()
		if hum then
			hum.WalkSpeed = WS_DEFAULT
			hum.JumpPower = JP_DEFAULT
		end
	end)
end

-- ================= ABA PLAYER > HAKI =================
-- Liga o interruptor e aperte E: a tela escurece, os outros players ganham contorno branco brilhante e,
-- nos pés deles, aparece o inventário (ícone do item, ou o nome se ele não tiver ícone).
-- Obs.: na maioria dos jogos a mochila dos OUTROS players não replica pro seu client; aí só aparece o item
-- equipado. Se o jogo guarda o inventário numa pasta (player.Inventory ou player.Data.Inventory), ela também é lida.
do
	local TweenService = game:GetService("TweenService")
	local pgui = player:WaitForChild("PlayerGui")
	local hakiPage = pages["Player"].PHaki
	local HAKI_KEY = Enum.KeyCode.E
	local FEET_DROP = 3 -- studs abaixo do centro do personagem (pés)
	local HAKI_RANGE = 200      -- até aqui: contorno branco + inventário nos pés
	local HAKI_NAME_RANGE = 500 -- de HAKI_RANGE até aqui: só o nome no torso (além disso, nada)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local H = {enabled = false, active = false, dark = 0.35, objs = {}}

	-- escurecimento da tela (fica atrás da GUI do jogo e da sua GUI)
	local shadeGui = Instance.new("ScreenGui")
	shadeGui.Name = "CombatGuiHakiShade"
	shadeGui.ResetOnSpawn = false
	shadeGui.IgnoreGuiInset = true
	shadeGui.DisplayOrder = -10
	shadeGui.Parent = pgui
	H.shade = Instance.new("Frame")
	H.shade.Size = UDim2.fromScale(1, 1)
	H.shade.BackgroundColor3 = Color3.new(0, 0, 0)
	H.shade.BackgroundTransparency = 1
	H.shade.BorderSizePixel = 0
	H.shade.Active = false
	H.shade.Parent = shadeGui

	-- inventários nos pés (ficam acima do escurecimento)
	H.boardGui = Instance.new("ScreenGui")
	H.boardGui.Name = "CombatGuiHakiBoards"
	H.boardGui.ResetOnSpawn = false
	H.boardGui.IgnoreGuiInset = true
	H.boardGui.DisplayOrder = 6
	H.boardGui.Parent = pgui

	function H.fade()
		local goal = (H.enabled and H.active) and (1 - H.dark) or 1
		TweenService:Create(H.shade, TweenInfo.new(0.25), {BackgroundTransparency = goal}):Play()
	end

	function H.collect(p)
		local items, seen = {}, {}
		local function add(name, image)
			if seen[name] then return end
			seen[name] = true
			table.insert(items, {name = name, image = image or ""})
		end
		local function scan(container)
			if not container then return end
			for _, it in ipairs(container:GetChildren()) do
				if it:IsA("Tool") then add(it.Name, it.TextureId) end
			end
		end
		scan(p.Character)
		scan(p:FindFirstChild("Backpack"))
		local folders = {}
		local a = p:FindFirstChild("Inventory")
		if a then table.insert(folders, a) end
		local d = p:FindFirstChild("Data")
		local b = d and d:FindFirstChild("Inventory")
		if b then table.insert(folders, b) end
		for _, inv in ipairs(folders) do
			for _, it in ipairs(inv:GetChildren()) do
				if it:IsA("Tool") then add(it.Name, it.TextureId) else add(it.Name, "") end
			end
		end
		return items
	end

	function H.build(p, char)
		local o = {char = char, count = 0}
		local hl = Instance.new("Highlight")
		hl.Adornee = char
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = WHITE
		hl.FillTransparency = 0.75
		hl.OutlineColor = WHITE
		hl.OutlineTransparency = 0
		hl.Parent = char
		o.hl = hl

		-- nome no torso (só aparece quando o player está longe: HAKI_RANGE até HAKI_NAME_RANGE)
		local nm = Instance.new("TextLabel")
		nm.BackgroundTransparency = 1
		nm.AnchorPoint = Vector2.new(0.5, 0.5)
		nm.Size = UDim2.fromOffset(200, 16)
		nm.Font = Enum.Font.FredokaOne
		nm.TextSize = 14
		nm.TextColor3 = WHITE
		nm.TextStrokeTransparency = 0.3
		nm.Text = p:IsA("Player") and p.DisplayName or (string.gsub(p.Name, "%s*[%[%(].*$", "")) -- inimigo: nome sem a tag de level
		nm.Visible = false
		nm.Parent = H.boardGui
		o.name = nm

		local board = Instance.new("Frame")
		board.BackgroundTransparency = 1
		board.AnchorPoint = Vector2.new(0.5, 0)
		board.Size = UDim2.fromOffset(40, 40)
		board.Visible = false
		board.Parent = H.boardGui
		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
		lay.Padding = UDim.new(0, 4)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = board
		o.board = board

		H.objs[p] = o
		return o
	end

	function H.fill(o, items)
		for _, c in ipairs(o.board:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		o.count = #items
		o.board.Size = UDim2.fromOffset(math.max(#items, 1) * 42, 40)
		for i, it in ipairs(items) do
			local cell = Instance.new("Frame")
			cell.LayoutOrder = i
			cell.Size = UDim2.fromOffset(38, 38)
			cell.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
			cell.BackgroundTransparency = 0.25
			cell.BorderSizePixel = 0
			cell.Parent = o.board
			corner(cell, 6)
			local st = Instance.new("UIStroke")
			st.Color = WHITE
			st.Thickness = 1
			st.Parent = cell
			if it.image ~= "" then
				local img = Instance.new("ImageLabel")
				img.BackgroundTransparency = 1
				img.Position = UDim2.new(0, 3, 0, 3)
				img.Size = UDim2.new(1, -6, 1, -6)
				img.ScaleType = Enum.ScaleType.Fit
				img.Image = it.image
				img.Parent = cell
			else
				local t = Instance.new("TextLabel")
				t.BackgroundTransparency = 1
				t.Position = UDim2.new(0, 2, 0, 2)
				t.Size = UDim2.new(1, -4, 1, -4)
				t.Font = Enum.Font.FredokaOne
				t.TextScaled = true
				t.TextWrapped = true
				t.TextColor3 = WHITE
				t.Text = it.name
				t.Parent = cell
			end
		end
	end

	function H.destroy(p)
		local o = H.objs[p]
		if not o then return end
		if o.hl then o.hl:Destroy() end
		if o.board then o.board:Destroy() end
		if o.name then o.name:Destroy() end
		H.objs[p] = nil
	end

	function H.clearAll()
		for p in pairs(H.objs) do H.destroy(p) end
	end

	function H.refresh()
		if not (H.enabled and H.active) then
			H.clearAll()
			return
		end
		local seen = {}
		local myChar = player.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and myRoot then
				local char = p.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local dist = root and (root.Position - myRoot.Position).Magnitude
				if root and dist <= HAKI_NAME_RANGE then
					seen[p] = true
					local o = H.objs[p]
					if o and o.char ~= char then
						H.destroy(p)
						o = nil
					end
					if not o then o = H.build(p, char) end
					o.root = root
					if dist <= HAKI_RANGE then -- só lê o inventário de quem está perto
						local items = H.collect(p)
						local parts = {}
						for _, it in ipairs(items) do table.insert(parts, it.name .. "|" .. it.image) end
						local sig = table.concat(parts, ";")
						if sig ~= o.sig then
							o.sig = sig
							H.fill(o, items)
						end
					end
				end
			end
		end
		-- inimigos de workspace.Enemies (contorno branco perto, só o nome longe; não têm inventário)
		local folder = H.enemies and workspace:FindFirstChild("Enemies")
		if folder and myRoot then
			for _, m in ipairs(folder:GetChildren()) do
				if m:IsA("Model") then
					local root = m:FindFirstChild("HumanoidRootPart")
					local hum = m:FindFirstChildOfClass("Humanoid")
					if root and hum and hum.Health > 0 and (root.Position - myRoot.Position).Magnitude <= HAKI_NAME_RANGE then
						seen[m] = true
						local o = H.objs[m]
						if not o then o = H.build(m, m) end
						o.root = root
					end
				end
			end
		end
		for p in pairs(H.objs) do
			if not seen[p] then H.destroy(p) end
		end
	end

	-- UI
	H.status = newLabel(hakiPage, "Haki: off", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 42), 13)
	H.status.TextTruncate = Enum.TextTruncate.AtEnd

	function H.setActive(v)
		H.active = (v and H.enabled) and true or false
		H.status.Text = H.active and "Haki: ACTIVE (E turns off)" or (H.enabled and "Haki: ready (press E)" or "Haki: off")
		H.fade()
		if H.active then H.refresh() else H.clearAll() end
	end

	newToggle(hakiPage, "Haki (E key)", UDim2.new(1, 0, 0, 36), nil, 14, false, function(v)
		H.enabled = v
		H.setActive(false)
	end)

	H.darkLabel = newLabel(hakiPage, "", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 68), 13)
	local function setDark(value)
		H.dark = math.clamp(math.floor(value * 100 + 0.5) / 100, 0.1, 0.9)
		H.darkSlider.setAlpha((H.dark - 0.1) / 0.8)
		H.darkLabel.Text = ("Darkness: %d%%"):format(math.floor(H.dark * 100 + 0.5))
		if H.active then H.shade.BackgroundTransparency = 1 - H.dark end
	end
	H.darkSlider = newSlider(hakiPage, UDim2.new(0, 8, 0, 94), function(alpha)
		setDark(0.1 + alpha * 0.8)
	end)
	setDark(H.dark)

	newLabel(hakiPage, "Press E to toggle Haki. Shows items (icon or name) at the feet of other players.",
		UDim2.new(1, 0, 0, 48), UDim2.new(0, 0, 0, 114), 12).TextWrapped = true

	H.enemies = true
	newToggle(hakiPage, "Include enemies", UDim2.new(1, 0, 0, 30), UDim2.new(0, 0, 0, 166), 13, true, function(v)
		H.enemies = v
	end)

	UIS.InputBegan:Connect(function(input, gp)
		if gp or not running or not H.enabled then return end
		if input.KeyCode == HAKI_KEY then H.setActive(not H.active) end
	end)

	-- posiciona os inventários nos pés (RenderStepped, igual ao ESP)
	RunService.RenderStepped:Connect(function()
		if not running or not (H.enabled and H.active) then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local myChar = player.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		for _, o in pairs(H.objs) do
			local root = o.root
			if root and root.Parent and o.board then
				-- checa a distância todo frame
				local dist = myRoot and (root.Position - myRoot.Position).Magnitude or math.huge
				local near = dist <= HAKI_RANGE
				local far = not near and dist <= HAKI_NAME_RANGE
				o.hl.Enabled = near

				local v, onScreen = cam:WorldToViewportPoint(root.Position - Vector3.new(0, FEET_DROP, 0))
				if near and onScreen and v.Z > 0 then
					o.board.Position = UDim2.fromOffset(v.X, v.Y)
					o.board.Visible = o.count > 0
				else
					o.board.Visible = false
				end

				-- longe: só o nome, no torso (HumanoidRootPart)
				local tv, tOn = cam:WorldToViewportPoint(root.Position)
				if far and tOn and tv.Z > 0 then
					o.name.Position = UDim2.fromOffset(tv.X, tv.Y)
					o.name.Visible = true
				else
					o.name.Visible = false
				end
			end
		end
	end)

	task.spawn(function()
		while running do
			pcall(H.refresh)
			task.wait(0.2)
		end
	end)

	gui.Destroying:Connect(function()
		H.enabled, H.active = false, false
		pcall(H.clearAll)
		shadeGui:Destroy()
		H.boardGui:Destroy()
	end)
end

-- ================= SETTINGS (TEMA DA GUI) =================
newLabel(settingsPage, "GUI Theme:", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 0), 14)

local themeGrid = Instance.new("Frame")
themeGrid.Size = UDim2.new(1, 0, 0, 100)
themeGrid.Position = UDim2.new(0, 0, 0, 28)
themeGrid.BackgroundTransparency = 1
themeGrid.Parent = settingsPage

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 112, 0, 30)
grid.CellPadding = UDim2.new(0, 6, 0, 6)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = themeGrid

local themeButtons = {}

local function refreshThemes()
	for name, btn in pairs(themeButtons) do
		paintSel(btn, name == themeName)
	end
end

for _, name in ipairs(THEME_ORDER) do
	local btn = newButton(themeGrid, name, UDim2.new(0, 112, 0, 30), nil, 13)
	themeButtons[name] = btn
	btn.MouseButton1Click:Connect(function()
		applyTheme(name)
		refreshThemes()
		pcall(function()
			if writefile then writefile(THEME_FILE, name) end
		end)
	end)
end
refreshThemes()

newLabel(settingsPage, "The chosen theme is remembered if your executor has writefile.",
	UDim2.new(1, 0, 0, 32), UDim2.new(0, 0, 0, 136), 12).TextWrapped = true

-- ================= PERSONALIZAÇÃO + ANIMAÇÃO DE ABERTURA + BOLINHA =================
-- (tudo dentro de um "do" pra não gastar variáveis locais do topo do script)
;(function() -- função própria: tem o limite de 200 locais só pra ela (o topo do script já está lotado)
	local CAS = game:GetService("ContextActionService")
	local TweenService = game:GetService("TweenService")
	local HttpSvc = game:GetService("HttpService")
	local ACTION = "CombatGuiToggleKey"
	local CFG_FILE = "CombatGui_settings.json" -- só funciona se o executor tiver writefile/readfile
	local BALL_IMAGE = "rbxassetid://88844953578085" -- logo (a imagem é quadrada; o UICorner deixa redonda)
	local DRAG_THRESHOLD = 5 -- pixels; menos que isso conta como clique

	local EASE_QUAD, EASE_BACK, EASE_QUINT = Enum.EasingStyle.Quad, Enum.EasingStyle.Back, Enum.EasingStyle.Quint
	local DIR_OUT, DIR_IN, DIR_INOUT = Enum.EasingDirection.Out, Enum.EasingDirection.In, Enum.EasingDirection.InOut

	-- ---------- configurações (salvas em arquivo) ----------
	local DEFAULTS = {
		intro = true,        -- toca a animação da bolinha ao executar o script
		pop = true,          -- animação de pop ao abrir/fechar a janela
		speed = 1,           -- velocidade das animações (0.5x a 2.5x)
		trans = 0,           -- transparência da janela (0 a 0.6)
		radius = 10,         -- arredondamento dos cantos da janela
		ball = 50,           -- tamanho da bolinha (px)
		showBall = true,     -- mostrar a bolinha depois da animação
		limb = "Theme",       -- cor dos braços e pernas
		key = "RightShift",  -- tecla de abrir/fechar
	}
	local cfg = {}
	for k, v in pairs(DEFAULTS) do cfg[k] = v end

	pcall(function()
		if isfile and readfile and isfile(CFG_FILE) then
			local d = HttpSvc:JSONDecode(readfile(CFG_FILE))
			for k, v in pairs(d) do
				if DEFAULTS[k] ~= nil and type(v) == type(DEFAULTS[k]) then cfg[k] = v end
			end
		end
	end)
	cfg.speed = math.clamp(cfg.speed, 0.5, 2.5)
	cfg.trans = math.clamp(cfg.trans, 0, 0.6)
	cfg.radius = math.clamp(cfg.radius, 0, 20)
	cfg.ball = math.clamp(cfg.ball, 36, 80)

	local saveToken = 0
	local function save() -- salva 0.6s depois da última mudança (não escreve a cada tick do slider)
		saveToken += 1
		local mine = saveToken
		task.delay(0.6, function()
			if mine ~= saveToken then return end
			pcall(function()
				if writefile then writefile(CFG_FILE, HttpSvc:JSONEncode(cfg)) end
			end)
		end)
	end

	local function keyEnum()
		local ok, k = pcall(function() return Enum.KeyCode[cfg.key] end)
		return (ok and k) or Enum.KeyCode.RightShift
	end

	local LIMB_COLORS = {
		{"Theme", nil}, -- usa a cor da borda/contorno do tema atual
		{"Pink", Color3.fromRGB(255, 150, 190)},
		{"Yellow", Color3.fromRGB(255, 214, 90)},
		{"Green", Color3.fromRGB(110, 226, 160)},
		{"Purple", Color3.fromRGB(170, 130, 240)},
		{"White", Color3.fromRGB(240, 240, 240)},
		{"Black", Color3.fromRGB(20, 20, 20)},
	}
	local function limbColor()
		for _, e in ipairs(LIMB_COLORS) do
			if e[1] == cfg.limb and e[2] then return e[2] end
		end
		return T.ballBorder or T.border or T.stroke -- no Cute: preto
	end

	-- ---------- janela: transparência, cantos e "pop" ----------
	-- a janela passa a ter AnchorPoint central (o pop cresce do meio); a posição visual é a mesma
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = main.Position + UDim2.fromOffset(main.Size.X.Offset / 2, main.Size.Y.Offset / 2)
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = main

	local mainCorner = main:FindFirstChildOfClass("UICorner")
	local titleCorner = title:FindFirstChildOfClass("UICorner")
	local function applyWindow()
		main.BackgroundTransparency = cfg.trans
		title.BackgroundTransparency = cfg.trans
		if mainCorner then mainCorner.CornerRadius = UDim.new(0, cfg.radius) end
		if titleCorner then titleCorner.CornerRadius = UDim.new(0, cfg.radius) end
	end

	-- ---------- bolinha (clique abre/fecha, arrastar move) ----------
	local ball = Instance.new("ImageLabel") -- só visual; quem recebe o clique é o "hit" (dentro do círculo)
	ball.Name = "ToggleBall"
	ball.Size = UDim2.fromOffset(cfg.ball, cfg.ball)
	ball.Position = UDim2.new(0, 16, 0.5, -cfg.ball / 2)
	ball.BorderSizePixel = 0
	ball.Image = BALL_IMAGE
	ball.ScaleType = Enum.ScaleType.Crop
	ball.ZIndex = 50
	ball.Parent = gui
	corner(ball, UDim.new(1, 0)) -- redonda

	local ballStroke = Instance.new("UIStroke")
	ballStroke.Thickness = 2
	ballStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ballStroke.Parent = ball

	reg(function()
		ball.BackgroundColor3 = T.ballBg or T.btn
		ballStroke.Color = T.ballBorder or T.border or T.accent
		ball.Image = T.logo or BALL_IMAGE -- a logo muda com o tema
	end, ball)

	local function applyBallSize(newSize) -- muda o tamanho mantendo o centro no mesmo lugar
		local old = ball.Size.X.Offset
		ball.Size = UDim2.fromOffset(newSize, newSize)
		local p = ball.Position
		ball.Position = UDim2.new(p.X.Scale, p.X.Offset + (old - newSize) / 2, p.Y.Scale, p.Y.Offset + (old - newSize) / 2)
	end

	-- área clicável: um quadrado transparente INSCRITO no círculo (70% do diâmetro)
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.AnchorPoint = Vector2.new(0.5, 0.5)
	hit.Position = UDim2.fromScale(0.5, 0.5)
	hit.Size = UDim2.fromScale(0.7, 0.7)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.BorderSizePixel = 0
	hit.ZIndex = 51
	hit.Parent = ball

	-- ---------- estado da animação ----------
	local introBusy, skipIntro, toggling, listening = false, false, false, false
	local activeTweens = {}

	local function alive() return gui.Parent ~= nil end

	-- tween que respeita a velocidade; se a intro foi pulada, aplica o valor final na hora
	local function tw(obj, t, props, style, dir)
		if skipIntro then
			for k, v in pairs(props) do obj[k] = v end
			return nil
		end
		local tween = TweenService:Create(obj,
			TweenInfo.new(math.max(t / cfg.speed, 0.03), style or EASE_QUAD, dir or DIR_OUT), props)
		activeTweens[tween] = true
		tween.Completed:Connect(function() activeTweens[tween] = nil end)
		tween:Play()
		return tween
	end

	local function twWait(...)
		local tween = tw(...)
		if tween then tween.Completed:Wait() end
	end

	local function pause(t)
		if skipIntro then return end
		local t0 = os.clock()
		while alive() and not skipIntro and os.clock() - t0 < t / cfg.speed do
			RunService.RenderStepped:Wait()
		end
	end

	-- roda fn(tempoDaAnimação, alpha 0..1) a cada frame durante "dur" segundos
	local function loop(dur, fn)
		local d = dur / cfg.speed
		local t0 = os.clock()
		while alive() and not skipIntro do
			local e = os.clock() - t0
			if e >= d then break end
			fn(e * cfg.speed, e / d)
			RunService.RenderStepped:Wait()
		end
	end

	-- ---------- o personagem (bolinha + braços + pernas) ----------
	local function buildActor()
		local S = cfg.ball
		local col = limbColor()

		local actor = Instance.new("Frame")
		actor.Name = "BallActor"
		actor.AnchorPoint = Vector2.new(0.5, 0.5)
		actor.Size = UDim2.fromOffset(S, S)
		actor.BackgroundTransparency = 1
		actor.ZIndex = 100
		actor.Visible = false

		local us = Instance.new("UIScale") -- escala tudo junto (bolinha + membros) pro efeito de "chegar perto"
		us.Parent = actor

		local body = Instance.new("ImageLabel")
		body.Name = "Body"
		body.Size = UDim2.fromScale(1, 1)
		body.BorderSizePixel = 0
		body.Image = T.logo or BALL_IMAGE
		body.BackgroundColor3 = T.ballBg or T.btn
		body.ScaleType = Enum.ScaleType.Crop
		body.ZIndex = 3 -- acima dos membros: eles parecem sair de trás da bolinha
		body.Parent = actor
		corner(body, UDim.new(1, 0))
		local st = Instance.new("UIStroke")
		st.Thickness = 2
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Color = T.ballBorder or T.border or T.accent
		st.Parent = body

		-- cada membro = "pivot" minúsculo no ombro/quadril (é ele que gira) + barra que pende dele + ponta redonda (mão/pé)
		local limbs = {}
		local function makeLimb(name, x, y, w, len, rest)
			local pivot = Instance.new("Frame")
			pivot.Name = name
			pivot.AnchorPoint = Vector2.new(0.5, 0.5)
			pivot.Position = UDim2.fromScale(x, y)
			pivot.Size = UDim2.fromOffset(2, 2)
			pivot.BackgroundTransparency = 1
			pivot.ZIndex = 1
			pivot.Rotation = rest
			pivot.Visible = false
			pivot.Parent = actor

			local l = Instance.new("Frame")
			l.AnchorPoint = Vector2.new(0.5, 0)
			l.Position = UDim2.fromScale(0.5, 0.5)
			l.Size = UDim2.fromOffset(w, 0)
			l.BackgroundColor3 = col
			l.BorderSizePixel = 0
			l.Parent = pivot
			corner(l, UDim.new(1, 0))

			local tip = Instance.new("Frame")
			tip.AnchorPoint = Vector2.new(0.5, 0.5)
			tip.Position = UDim2.fromScale(0.5, 1)
			tip.Size = UDim2.fromOffset(w * 1.5, w * 1.5)
			tip.BackgroundColor3 = col
			tip.BorderSizePixel = 0
			tip.Parent = l
			corner(tip, UDim.new(1, 0))

			limbs[name] = {pivot = pivot, limb = l, len = len, w = w, rest = rest}
		end
		local armW, armL, legW, legL = S * 0.13, S * 0.42, S * 0.16, S * 0.38
		makeLimb("armL", 0.06, 0.58, armW, armL, 12)
		makeLimb("armR", 0.94, 0.58, armW, armL, -12)
		makeLimb("legL", 0.32, 0.90, legW, legL, 0)
		makeLimb("legR", 0.68, 0.90, legW, legL, 0)

		return {actor = actor, body = body, scale = us, limbs = limbs}
	end

	local function popLimbs(a, out) -- out = true: braços/pernas saem; false: somem
		for _, m in pairs(a.limbs) do
			if out then m.pivot.Visible = true end
			tw(m.limb, 0.4, {Size = UDim2.fromOffset(m.w, out and m.len or 0)}, EASE_BACK, out and DIR_OUT or DIR_IN)
		end
		pause(0.45)
		if not out then
			for _, m in pairs(a.limbs) do m.pivot.Visible = false end
		end
	end

	local function wave(a, both, dur) -- acena com o braço direito (ou os dois)
		local armR, armL = a.limbs.armR.pivot, a.limbs.armL.pivot
		loop(dur, function(e)
			local up = math.min(e / 0.25, 1) -- levanta o braço no começo
			local w = math.sin(e * 13) * 22 * up
			armR.Rotation = -12 + (-128) * up + w
			if both then armL.Rotation = 12 + 128 * up - w end
		end)
		tw(armR, 0.25, {Rotation = -12})
		if both then tw(armL, 0.25, {Rotation = 12}) end
		pause(0.28)
	end

	local function walkToCamera(a, dur, target) -- anda em direção à tela: pernas alternam e a bolinha vai crescendo
		local legL, legR = a.limbs.legL.pivot, a.limbs.legR.pivot
		local armL, armR = a.limbs.armL.pivot, a.limbs.armR.pivot
		loop(dur, function(e, alpha)
			local w = e * 10
			local s = math.sin(w)
			legL.Rotation = 30 * s
			legR.Rotation = -30 * s
			armL.Rotation = 12 - 22 * s
			armR.Rotation = -12 - 22 * s
			local k = alpha * alpha * (3 - 2 * alpha) -- suaviza começo e fim
			local cur = 1 + (target - 1) * k
			a.scale.Scale = cur
			a.actor.Position = UDim2.new(0.5, 0, 0.5 + 0.04 * k, -math.abs(s) * 4 * cur) -- "pulinho" a cada passo
			a.actor.Rotation = 4 * math.sin(w * 0.5)
		end)
		a.scale.Scale = target
		tw(legL, 0.2, {Rotation = 0})
		tw(legR, 0.2, {Rotation = 0})
		tw(armL, 0.2, {Rotation = 12})
		tw(armR, 0.2, {Rotation = -12})
		tw(a.actor, 0.2, {Rotation = 0, Position = UDim2.new(0.5, 0, 0.54, 0)})
		pause(0.25)
	end

	-- ---------- abrir / fechar a janela ----------
	local function openMain()
		main.Visible = true
		if cfg.pop and not skipIntro then
			mainScale.Scale = 0.6
			TweenService:Create(mainScale,
				TweenInfo.new(0.4 / cfg.speed, EASE_BACK, DIR_OUT), {Scale = 1}):Play()
		else
			mainScale.Scale = 1
		end
	end

	-- ---------- a sequência completa ----------
	local function runIntro()
		if introBusy or not alive() then return end
		introBusy, skipIntro = true, false
		main.Visible = false
		mainScale.Scale = 1
		ball.Visible = false

		local a = buildActor()
		a.actor.Parent = gui

		pcall(function()
			local S = cfg.ball
			local vh = gui.AbsoluteSize.Y
			if vh < 50 then vh = workspace.CurrentCamera.ViewportSize.Y end
			local target = math.clamp(vh * 0.5 / S, 2.5, 7) -- tamanho final: ~metade da altura da tela

			-- 1) vem rolando do lado direito da tela até o meio
			a.actor.Position = UDim2.new(1, S, 0.5, 0)
			a.actor.Visible = true
			tw(a.body, 1.1, {Rotation = -720}, EASE_QUAD, DIR_OUT) -- 2 voltas completas: chega com a logo em pé
			twWait(a.actor, 1.1, {Position = UDim2.new(0.5, 0, 0.5, 0)}, EASE_QUAD, DIR_OUT)

			-- 2) pulinho de chegada
			twWait(a.actor, 0.14, {Position = UDim2.new(0.5, 0, 0.5, -S * 0.6)}, EASE_QUAD, DIR_OUT)
			twWait(a.actor, 0.14, {Position = UDim2.new(0.5, 0, 0.5, 0)}, EASE_QUAD, DIR_IN)

			-- 3) aparecem pernas e braços, e ela acena
			popLimbs(a, true)
			wave(a, false, 1.5)

			-- 4) anda até bem na frente da tela (fica grande)
			walkToCamera(a, 2.4, target)

			-- 5) acena de novo (agora com os dois braços)
			wave(a, true, 1.5)

			-- 6) pernas e braços somem
			popLimbs(a, false)

			-- 7) volta pro lugar da bolinha (encolhendo e girando)
			local home = ball.Position
			local homeCenter = UDim2.new(home.X.Scale, home.X.Offset + S / 2, home.Y.Scale, home.Y.Offset + S / 2)
			tw(a.scale, 0.9, {Scale = 1}, EASE_QUINT, DIR_INOUT)
			tw(a.body, 0.9, {Rotation = 0}, EASE_QUAD, DIR_OUT) -- gira de volta (2 voltas) e termina em pé
			twWait(a.actor, 0.9, {Position = homeCenter}, EASE_QUINT, DIR_INOUT)

			-- 8) "pop" ao encaixar no lugar
			twWait(a.scale, 0.12, {Scale = 1.25}, EASE_QUAD, DIR_OUT)
			twWait(a.scale, 0.25, {Scale = 1}, EASE_BACK, DIR_OUT)
		end)

		-- fim (ou pulou): limpa, mostra a bolinha de verdade e abre a janela
		a.actor:Destroy()
		if alive() then
			ball.Visible = cfg.showBall
			openMain()
		end
		introBusy, skipIntro = false, false
		for tween in pairs(activeTweens) do tween:Cancel() end
	end

	local function toggleGui()
		if listening then return end
		if introBusy then -- apertar o atalho / clicar durante a animação pula ela
			skipIntro = true
			for tween in pairs(activeTweens) do tween:Cancel() end
			return
		end
		if toggling then return end
		if main.Visible then
			if cfg.pop then
				toggling = true
				local t = TweenService:Create(mainScale,
					TweenInfo.new(0.2 / cfg.speed, EASE_BACK, DIR_IN), {Scale = 0.6})
				t:Play()
				t.Completed:Wait()
				main.Visible = false
				mainScale.Scale = 1
				toggling = false
			else
				main.Visible = false
			end
		else
			openMain()
		end
	end

	-- ---------- atalho de teclado (configurável) ----------
	-- Prioridade alta + Sink: a tecla não chega no shift lock do Roblox.
	local function bindKey()
		pcall(function() CAS:UnbindAction(ACTION) end)
		CAS:BindActionAtPriority(ACTION, function(_, state)
			if state == Enum.UserInputState.Begin then
				task.spawn(toggleGui)
			end
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value, keyEnum())
	end

	gui.Destroying:Connect(function()
		pcall(function() CAS:UnbindAction(ACTION) end)
	end)

	-- ---------- ball grows arms and legs while dragged (and walks) ----------
	local drag = {} -- drag.a = actor currently shown, drag.conn = RenderStepped connection

	local function startDragActor()
		if drag.a or introBusy then return end
		local a = buildActor()
		a.actor.Parent = gui
		local S = ball.Size.X.Offset
		local function place(bob)
			local p = ball.Position
			a.actor.Position = UDim2.new(p.X.Scale, p.X.Offset + S / 2, p.Y.Scale, p.Y.Offset + S / 2 - (bob or 0))
		end
		place(0)
		a.actor.Visible = true
		ball.Visible = false -- the actor takes the ball's place while dragging
		for _, m in pairs(a.limbs) do
			m.pivot.Visible = true
			TweenService:Create(m.limb, TweenInfo.new(0.25 / cfg.speed, EASE_BACK, DIR_OUT),
				{Size = UDim2.fromOffset(m.w, m.len)}):Play()
		end
		drag.a = a

		local lastX, lastY = ball.Position.X.Offset, ball.Position.Y.Offset
		local phase, amp, tilt = 0, 0, 0
		drag.conn = RunService.RenderStepped:Connect(function(dt)
			if not alive() then
				if drag.conn then drag.conn:Disconnect() drag.conn = nil end
				return
			end
			if dt <= 0 then return end
			local px, py = ball.Position.X.Offset, ball.Position.Y.Offset
			local vx, vy = (px - lastX) / dt, (py - lastY) / dt
			lastX, lastY = px, py
			local speed = math.sqrt(vx * vx + vy * vy)

			-- walk only while the ball is actually moving; ease in/out of the walk cycle
			amp += ((speed > 15 and 1 or 0) - amp) * math.min(dt * 12, 1)
			phase += dt * (8 + math.min(speed / 50, 8))
			local sw = math.sin(phase) * amp

			local L = a.limbs
			L.legL.pivot.Rotation = 30 * sw
			L.legR.pivot.Rotation = -30 * sw
			L.armL.pivot.Rotation = L.armL.rest - 22 * sw
			L.armR.pivot.Rotation = L.armR.rest + 22 * sw

			tilt += (math.clamp(vx / 80, -10, 10) - tilt) * math.min(dt * 10, 1)
			a.actor.Rotation = tilt
			place(math.abs(sw) * 4)
		end)
	end

	local function stopDragActor()
		local a = drag.a
		if not a then return end
		drag.a = nil
		if drag.conn then
			drag.conn:Disconnect()
			drag.conn = nil
		end
		TweenService:Create(a.actor, TweenInfo.new(0.15), {Rotation = 0}):Play()
		for _, m in pairs(a.limbs) do
			TweenService:Create(m.pivot, TweenInfo.new(0.15), {Rotation = m.rest}):Play()
			TweenService:Create(m.limb, TweenInfo.new(0.2 / cfg.speed, EASE_BACK, DIR_IN),
				{Size = UDim2.fromOffset(m.w, 0)}):Play()
		end
		task.delay(0.25 / cfg.speed, function()
			a.actor:Destroy()
			if alive() and not introBusy then ball.Visible = cfg.showBall end
		end)
	end

	-- ---------- arrastar / clicar na bolinha ----------
	local dragging, moved = false, false
	local dragStart, startPos, dragInput

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragInput = input
			dragStart = input.Position
			startPos = ball.Position
		end
	end)

	-- soltar o clique/toque: abre/fecha se não arrastou
	UIS.InputEnded:Connect(function(input)
		if not dragging then return end
		local sameTouch = input == dragInput
		local mouseUp = input.UserInputType == Enum.UserInputType.MouseButton1
			and dragInput.UserInputType == Enum.UserInputType.MouseButton1
		if sameTouch or mouseUp then
			dragging = false
			stopDragActor()
			if not moved then task.spawn(toggleGui) end
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if not moved and delta.Magnitude > DRAG_THRESHOLD then
				moved = true
				startDragActor()
			end
			if moved then
				ball.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end
	end)

	-- ================= SETTINGS: PERSONALIZAÇÃO =================
	-- a página Settings agora rola (ScrollingFrame); o conteúdo antigo (temas) é movido pra dentro dela
	local sc = Instance.new("ScrollingFrame")
	sc.Name = "SettingsScroll"
	sc.Size = UDim2.fromScale(1, 1)
	sc.BackgroundTransparency = 1
	sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 4
	sc.ScrollingDirection = Enum.ScrollingDirection.Y
	sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	for _, ch in ipairs(settingsPage:GetChildren()) do ch.Parent = sc end
	sc.Parent = settingsPage
	reg(function() sc.ScrollBarImageColor3 = T.accent end, sc)

	-- enquanto arrasta um slider, a página não rola junto (importante no celular)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sc.ScrollingEnabled = true
		end
	end)

	local y = 180 -- o conteúdo antigo (temas) termina em ~168
	local setters = {}

	local function header(text)
		newLabel(sc, text, UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, y), 14)
		y += 26
	end

	local function toggleRow(label, key, onChange)
		local t = newToggle(sc, label, UDim2.new(1, -8, 0, 30), UDim2.new(0, 0, 0, y), 13, cfg[key], function(v)
			cfg[key] = v
			if onChange then onChange(v) end
			save()
		end)
		setters[key] = function(v)
			t.set(v)
			cfg[key] = v
			if onChange then onChange(v) end
		end
		y += 36
	end

	local function sliderRow(key, min, max, step, fmt, onChange)
		local lab = newLabel(sc, "", UDim2.new(1, -8, 0, 18), UDim2.new(0, 0, 0, y), 13)
		local s
		local function set(v)
			v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
			cfg[key] = v
			s.setAlpha((v - min) / (max - min))
			lab.Text = fmt(v)
			if onChange then onChange(v) end
		end
		s = newSlider(sc, UDim2.new(0, 8, 0, y + 24), function(alpha)
			sc.ScrollingEnabled = false
			set(min + alpha * (max - min))
			save()
		end)
		setters[key] = set
		set(cfg[key])
		y += 42
	end

	header("Animations")
	toggleRow("Opening animation (on execute)", "intro")
	toggleRow("Pop when opening/closing window", "pop")
	sliderRow("speed", 0.5, 2.5, 0.1, function(v) return ("Animation speed: %.1fx"):format(v) end)
	local replayBtn = newButton(sc, "Run Anim Again", UDim2.new(1, -8, 0, 30), UDim2.new(0, 0, 0, y), 13)
	replayBtn.MouseButton1Click:Connect(function() task.spawn(runIntro) end)
	y += 40

	header("Appearance")
	sliderRow("trans", 0, 0.6, 0.05, function(v)
		return ("Window transparency: %d%%"):format(math.floor(v * 100 + 0.5))
	end, applyWindow)
	sliderRow("radius", 0, 20, 1, function(v) return ("Rounded corners: %dpx"):format(v) end, applyWindow)
	sliderRow("ball", 36, 80, 1, function(v) return ("Ball size: %dpx"):format(v) end, applyBallSize)
	toggleRow("Show ball", "showBall", function(v)
		if not introBusy then ball.Visible = v end
	end)

	newLabel(sc, "Arms and legs color:", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, y), 13)
	y += 24
	local chipFrame = Instance.new("Frame")
	chipFrame.Size = UDim2.new(1, -8, 0, 64)
	chipFrame.Position = UDim2.new(0, 0, 0, y)
	chipFrame.BackgroundTransparency = 1
	chipFrame.Parent = sc
	local chipGrid = Instance.new("UIGridLayout")
	chipGrid.CellSize = UDim2.new(0, 84, 0, 28)
	chipGrid.CellPadding = UDim2.new(0, 6, 0, 6)
	chipGrid.SortOrder = Enum.SortOrder.LayoutOrder
	chipGrid.Parent = chipFrame
	local chips = {}
	local function refreshChips()
		for n, b in pairs(chips) do paintSel(b, n == cfg.limb) end
	end
	for _, e in ipairs(LIMB_COLORS) do
		local b = newButton(chipFrame, e[1], UDim2.new(0, 84, 0, 28), nil, 12)
		chips[e[1]] = b
		b.MouseButton1Click:Connect(function()
			cfg.limb = e[1]
			refreshChips()
			save()
		end)
	end
	refreshChips()
	y += 72

	header("Keybind")
	local keyBtn = newButton(sc, "", UDim2.new(1, -8, 0, 30), UDim2.new(0, 0, 0, y), 13)
	local function refreshKeyBtn() keyBtn.Text = "Key: " .. cfg.key .. " (click to change)" end
	refreshKeyBtn()
	keyBtn.MouseButton1Click:Connect(function()
		if listening then return end
		listening = true
		keyBtn.Text = "Press a key... (Esc cancels)"
		local conn
		conn = UIS.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			conn:Disconnect()
			if input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode ~= Enum.KeyCode.Unknown then
				cfg.key = input.KeyCode.Name
				bindKey()
				save()
			end
			refreshKeyBtn()
			task.delay(0.2, function() listening = false end) -- evita o próprio aperto abrir/fechar a GUI
		end)
	end)
	y += 40

	local resetBtn = newButton(sc, "Reset customization", UDim2.new(1, -8, 0, 30), UDim2.new(0, 0, 0, y), 13)
	resetBtn.MouseButton1Click:Connect(function()
		for k, v in pairs(DEFAULTS) do
			if setters[k] then
				setters[k](v)
			else
				cfg[k] = v
			end
		end
		refreshChips()
		bindKey()
		refreshKeyBtn()
		save()
	end)
	y += 40

	sc.CanvasSize = UDim2.new(0, 0, 0, y + 8)

	-- ---------- KEY SYSTEM (runs BEFORE the opening animation) ----------
	-- Key = base32 of [issued-at time | random nonce | HMAC-SHA256 tag]. It is generated by keygen.html (same SECRET) and
	-- checked here offline: valid signature + issued less than 24 hours ago.
	local keySys = {}
	do
		-- ===== key system core (pure functions: SHA-256, HMAC-SHA256, base32, key check) =====
		local KEY_SECRET = "I72rfR9OpRymjrch5voEjuEOzVrYfXq5oZ3yQ3gu" -- MUST be identical to SECRET in keygen.html
		local KEY_LIFETIME = 24 * 60 * 60 -- seconds a key stays valid after it was generated
		local KEY_PREFIX = "CUTE-"

		local band, bor, bxor, bnot, rrot, rshift = bit32.band, bit32.bor, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift
		local K = {
			0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5,
			0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
			0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
			0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
			0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
			0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
			0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
			0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
			0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
			0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
			0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
			0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
			0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
			0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
			0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
			0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
		}
		local H0 = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19}

		local function sha256(msg)
			local h = {H0[1], H0[2], H0[3], H0[4], H0[5], H0[6], H0[7], H0[8]}
			local len = #msg
			local bits = len * 8
			msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64)
				.. string.char(0, 0, 0, 0, band(rshift(bits, 24), 255), band(rshift(bits, 16), 255), band(rshift(bits, 8), 255), band(bits, 255))
			for i = 1, #msg, 64 do
				local w = {}
				for j = 0, 15 do
					local a, b, c, d = string.byte(msg, i + j * 4, i + j * 4 + 3)
					w[j] = a * 16777216 + b * 65536 + c * 256 + d
				end
				for j = 16, 63 do
					local x, y = w[j - 15], w[j - 2]
					local s0 = bxor(rrot(x, 7), rrot(x, 18), rshift(x, 3))
					local s1 = bxor(rrot(y, 17), rrot(y, 19), rshift(y, 10))
					w[j] = (w[j - 16] + s0 + w[j - 7] + s1) % 4294967296
				end
				local a, b, c, d, e, f, g, hh = h[1], h[2], h[3], h[4], h[5], h[6], h[7], h[8]
				for j = 0, 63 do
					local S1 = bxor(rrot(e, 6), rrot(e, 11), rrot(e, 25))
					local ch = bxor(band(e, f), band(bnot(e), g))
					local t1 = (hh + S1 + ch + K[j + 1] + w[j]) % 4294967296
					local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
					local maj = bxor(band(a, b), band(a, c), band(b, c))
					local t2 = (S0 + maj) % 4294967296
					hh = g; g = f; f = e
					e = (d + t1) % 4294967296
					d = c; c = b; b = a
					a = (t1 + t2) % 4294967296
				end
				h[1] = (h[1] + a) % 4294967296; h[2] = (h[2] + b) % 4294967296
				h[3] = (h[3] + c) % 4294967296; h[4] = (h[4] + d) % 4294967296
				h[5] = (h[5] + e) % 4294967296; h[6] = (h[6] + f) % 4294967296
				h[7] = (h[7] + g) % 4294967296; h[8] = (h[8] + hh) % 4294967296
			end
			local out = {}
			for i = 1, 8 do
				local x = h[i]
				out[i] = string.char(rshift(x, 24), band(rshift(x, 16), 255), band(rshift(x, 8), 255), band(x, 255))
			end
			return table.concat(out)
		end

		local function hmacSha256(key, msg)
			if #key > 64 then key = sha256(key) end
			key = key .. string.rep("\0", 64 - #key)
			local ipad, opad = {}, {}
			for i = 1, 64 do
				local kb = string.byte(key, i)
				ipad[i] = string.char(bxor(kb, 0x36))
				opad[i] = string.char(bxor(kb, 0x5c))
			end
			return sha256(table.concat(opad) .. sha256(table.concat(ipad) .. msg))
		end

		local B32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
		local function base32Decode(s)
			local out, acc, nbits = {}, 0, 0
			for i = 1, #s do
				local v = string.find(B32, string.sub(s, i, i), 1, true)
				if not v then return nil end
				acc = acc * 32 + (v - 1)
				nbits = nbits + 5
				if nbits >= 8 then
					nbits = nbits - 8
					local p = 2 ^ nbits
					out[#out + 1] = string.char(math.floor(acc / p) % 256)
					acc = acc % p
				end
			end
			return table.concat(out)
		end

		-- layout of the 20 key bytes: [1-4] issued-at unix time (big endian) | [5-12] random nonce | [13-20] first 8 bytes of HMAC(secret, bytes 1-12)
		-- returns ok, message, secondsLeft
		local function checkKey(raw, now, secret, prefix)
			prefix = prefix or KEY_PREFIX
			local k = string.upper(tostring(raw or "")):gsub("%s", "")
			if k == "" then return false, "Paste your key first" end
			if string.sub(k, 1, #prefix) == prefix then k = string.sub(k, #prefix + 1) end
			k = k:gsub("-", "")
			if #k ~= 32 then return false, "Invalid key format" end
			local bytes = base32Decode(k)
			if not bytes or #bytes ~= 20 then return false, "Invalid key format" end

			local expected = string.sub(hmacSha256(secret or KEY_SECRET, string.sub(bytes, 1, 12)), 1, 8)
			local got = string.sub(bytes, 13, 20)
			local diff = 0
			for i = 1, 8 do diff = bor(diff, bxor(string.byte(expected, i), string.byte(got, i))) end
			if diff ~= 0 then return false, "Invalid key" end

			local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
			local issued = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
			local age = now - issued
			if age < -300 then return false, "Invalid key (issued in the future, check your clock)" end
			if age >= KEY_LIFETIME then return false, "Key expired - generate a new one" end
			return true, "Key accepted", KEY_LIFETIME - age
		end

		-- ===== Keys personalizadas (geradas na aba Keys): NOME-<código assinado> =====
		-- O código no fim carrega: hora de criação (4 bytes) | horas de validade (2) | usos (1, 0 = ilimitado) | flags (1, bit 1 = Premium)
		-- | assinatura HMAC de 6 bytes que cobre o NOME também. Tudo é checado offline; os usos são contados num arquivo local
		-- (precisa de writefile/readfile), então valem por máquina.
		local CUSTOM_DB_FILE = "CombatGui_customkeys.json"

		local function base32Encode(s)
			local out, acc, nbits = {}, 0, 0
			for i = 1, #s do
				acc = acc * 256 + string.byte(s, i)
				nbits = nbits + 8
				while nbits >= 5 do
					nbits = nbits - 5
					local p = 2 ^ nbits
					local v = math.floor(acc / p) % 32
					out[#out + 1] = string.sub(B32, v + 1, v + 1)
					acc = acc % p
				end
			end
			if nbits > 0 then
				local v = (acc * 2 ^ (5 - nbits)) % 32
				out[#out + 1] = string.sub(B32, v + 1, v + 1)
			end
			return table.concat(out)
		end

		local function customMac(name, body)
			return string.sub(hmacSha256(KEY_SECRET, "CK|" .. name .. "|" .. body), 1, 6)
		end

		local function customDB()
			local db = {}
			pcall(function()
				if isfile and readfile and isfile(CUSTOM_DB_FILE) then
					local d = HttpSvc:JSONDecode(readfile(CUSTOM_DB_FILE))
					if type(d) == "table" then db = d end
				end
			end)
			return db
		end

		-- devolve ok, mensagem, segundos restantes, premium. Mensagem "NOTCUSTOM" = nem tem o formato de key personalizada.
		-- consume = true conta um uso (digitar a key); false só confere (key salva de uma execução anterior).
		local function checkCustom(raw, now, consume)
			local k = string.upper(tostring(raw or "")):gsub("%s", "")
			local name, payload = string.match(k, "^([A-Z0-9%-]+)%-([A-Z2-7]+)$")
			if not name or #payload ~= 23 then return false, "NOTCUSTOM" end
			local bytes = base32Decode(payload)
			if not bytes or #bytes ~= 14 then return false, "NOTCUSTOM" end

			local body = string.sub(bytes, 1, 8)
			local expected, got = customMac(name, body), string.sub(bytes, 9, 14)
			local diff = 0
			for i = 1, 6 do diff = bor(diff, bxor(string.byte(expected, i), string.byte(got, i))) end
			if diff ~= 0 then return false, "Invalid key" end

			local b1, b2, b3, b4, h1, h2, uses, flags = string.byte(body, 1, 8)
			local issued = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
			local life = (h1 * 256 + h2) * 3600
			local age = now - issued
			if age < -300 then return false, "Invalid key (issued in the future, check your clock)" end
			if age >= life then return false, "Key expired - generate a new one" end
			local left = life - age
			local premium = band(flags, 1) == 1
			local timeTxt = ("%dh %dm left"):format(math.floor(left / 3600), math.floor(left % 3600 / 60))

			if uses == 0 then
				return true, "Key accepted - " .. timeTxt, left, premium
			end
			if not (writefile and readfile and isfile) then
				return false, "This key needs file support (writefile/readfile)"
			end
			local db = customDB()
			local used = tonumber(db[payload]) or 0
			if not consume then
				if used <= 0 then return false, "Key not activated" end
				return true, "Key accepted - " .. timeTxt, left, premium
			end
			if used >= uses then return false, ("Key already used %d times"):format(uses) end
			used = used + 1
			db[payload] = used
			if not pcall(writefile, CUSTOM_DB_FILE, HttpSvc:JSONEncode(db)) then
				return false, "Could not save key usage"
			end
			return true, ("Key accepted - use %d/%d - %s"):format(used, uses, timeTxt), left, premium
		end

		-- gera uma key personalizada: devolve key, nil  ou  nil, erro
		keySys.generate = function(name, hours, uses, premium, now)
			name = string.upper(tostring(name or "")):gsub("[^A-Z0-9%-]", "")
			name = (string.gsub(name, "^%-+", ""))
			name = (string.gsub(name, "%-+$", ""))
			if #name < 1 or #name > 24 then return nil, "Name must have 1-24 characters (A-Z, 0-9, -)" end
			hours = math.floor(tonumber(hours) or 0)
			uses = math.floor(tonumber(uses) or -1)
			if hours < 1 or hours > 65535 then return nil, "Hours must be between 1 and 65535" end
			if uses < 0 or uses > 255 then return nil, "Uses must be between 0 and 255 (0 = unlimited)" end
			local t = math.floor(now)
			local body = string.char(
				band(rshift(t, 24), 255), band(rshift(t, 16), 255), band(rshift(t, 8), 255), band(t, 255),
				rshift(hours, 8), band(hours, 255), uses, premium and 1 or 0
			)
			return name .. "-" .. base32Encode(body .. customMac(name, body)), nil
		end

		-- key normal (CUTE-...) primeiro; se não for, tenta como key personalizada
		keySys.check = function(raw, now, consume)
			local ok, msg, left = checkKey(raw, now)
			if ok then return ok, msg, left end
			local cok, cmsg, cleft, cprem = checkCustom(raw, now, consume)
			if cmsg ~= "NOTCUSTOM" then return cok, cmsg, cleft, cprem end
			return ok, msg, left
		end

		-- ===== Premuin Key System: outro secret e outro prefixo (keys do key system normal NAO servem aqui) =====
		local PREMIUM_SECRET = "nMLiNEQZcriKpQpBgAmHQgVQ9kQhozvaTR8sN2nB" -- MUST be identical to SECRET in your premuin keygen.html
		local PREMIUM_PREFIX = "PREMUIN-"
		keySys.checkPremium = function(raw, now) return checkKey(raw, now, PREMIUM_SECRET, PREMIUM_PREFIX) end
	end

	local KEY_FILE = "CombatGui_key.txt" -- remembers the last accepted key (needs writefile/readfile)
	local KEY_LINK = "https://work.ink/3fCN/cute-hub-key-system"                  -- optional: URL where you host keygen.html; adds a "Get Key" button that copies it

	local PREMIUM_KEY_LINK = "" -- link do "Premuin Key System" (onde se gera a 2a key); vazio = sem botao Get Key
	local PREMIUM_FILE = "CombatGui_premium_key.txt" -- lembra a 2a key aceita (precisa de writefile/readfile)

	local MASTER_KEY = "CUTE-ADMIN-PREMUIN-CHECK-MATE-AURA" -- permanent key: never expires
	local function isMaster(text)
		return type(text) == "string" and (text:gsub("^%s+", ""):gsub("%s+$", "")) == MASTER_KEY
	end

	-- chave de reviewer: vale 24h a partir do 1o uso e so pode ser usada 2 vezes
	local REVIEWER_KEY = "CUTE-REVIEWER-STAFF-PREMUIN"
	local REVIEWER_FILE = "CombatGui_reviewer.txt" -- guarda "inicio|usos" (precisa de writefile/readfile)
	local REVIEWER_LIFETIME = 24 * 3600
	local REVIEWER_MAX_USES = 2
	local function isReviewer(text)
		return type(text) == "string" and (text:gsub("^%s+", ""):gsub("%s+$", "")) == REVIEWER_KEY
	end
	-- consome um uso; devolve ok, mensagem, segundos restantes
	local function reviewerUse(now)
		if not (writefile and readfile and isfile) then
			return false, "Reviewer key needs file support (writefile/readfile)"
		end
		local start, uses = nil, 0
		pcall(function()
			if isfile(REVIEWER_FILE) then
				local a, b = tostring(readfile(REVIEWER_FILE)):match("^(%d+)|(%d+)$")
				if a and b then start, uses = tonumber(a), tonumber(b) end
			end
		end)
		if not start then start, uses = now, 0 end -- 1o uso: o relogio de 24h comeca agora
		if now - start >= REVIEWER_LIFETIME then return false, "Reviewer key expired" end
		if uses >= REVIEWER_MAX_USES then return false, "Reviewer key already used " .. REVIEWER_MAX_USES .. " times" end
		uses = uses + 1
		local saved = pcall(writefile, REVIEWER_FILE, start .. "|" .. uses)
		if not saved then return false, "Could not save reviewer key usage" end
		local left = REVIEWER_LIFETIME - (now - start)
		return true, ("Key accepted - use %d/%d - %dh %dm left"):format(uses, REVIEWER_MAX_USES, math.floor(left / 3600), math.floor(left % 3600 / 60)), left
	end

	local function nowSeconds() -- server time (harder to fake than the local clock); falls back to os.time()
		local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
		if ok and type(t) == "number" and t > 1e9 then return math.floor(t) end
		return os.time()
	end

	-- ---------- aba Keys (só admins): gera keys escolhendo nome, horas, usos e Premium ----------
	do
		local page = pages["Keys"]
		if page and gui:GetAttribute("IsAdmin") then
			local K = {premium = false}

			local function mkBox(placeholder, size, pos)
				local b = Instance.new("TextBox")
				b.Size = size
				b.Position = pos
				b.BorderSizePixel = 0
				b.ClearTextOnFocus = false
				b.ClipsDescendants = true
				b.Text = ""
				b.PlaceholderText = placeholder
				b.Font = Enum.Font.FredokaOne
				b.TextSize = 13
				b.Parent = page
				corner(b, 6)
				reg(function()
					b.BackgroundColor3 = T.btn
					b.TextColor3 = T.text
					b.PlaceholderColor3 = T.track
					setBorder(b)
				end, b)
				return b
			end

			K.name = mkBox("Key name (empty = random), e.g. CUTE-67AURA", UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0, 0))
			K.hours = mkBox("Hours (e.g. 24)", UDim2.new(0.5, -4, 0, 28), UDim2.new(0, 0, 0, 34))
			K.uses = mkBox("Uses (0 = unlimited)", UDim2.new(0.5, -4, 0, 28), UDim2.new(0.5, 4, 0, 34))
			newToggle(page, "Premium", UDim2.new(0.5, -4, 0, 30), UDim2.new(0, 0, 0, 68), 13, false, function(v)
				K.premium = v
			end)
			local genBtn = newButton(page, "Generate", UDim2.new(0.5, -4, 0, 30), UDim2.new(0.5, 4, 0, 68), 13, 8)
			K.out = mkBox("The generated key appears here", UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0, 104))
			local copyBtn = newButton(page, "Copy", UDim2.new(0.5, -4, 0, 28), UDim2.new(0, 0, 0, 138), 13, 8)
			K.status = newLabel(page, "", UDim2.new(1, 0, 0, 44), UDim2.new(0, 0, 0, 172), 12)
			K.status.TextWrapped = true
			K.status.TextYAlignment = Enum.TextYAlignment.Top

			local function randName()
				local chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
				local s = {}
				for i = 1, 5 do
					local r = math.random(1, #chars)
					s[i] = string.sub(chars, r, r)
				end
				return "CUTE-" .. table.concat(s)
			end

			genBtn.MouseButton1Click:Connect(function()
				local name = K.name.Text
				if (string.gsub(name, "%s", "")) == "" then name = randName() end
				local key, err = keySys.generate(name, K.hours.Text, K.uses.Text, K.premium, nowSeconds())
				if not key then
					K.status.TextColor3 = T.close
					K.status.Text = err
					return
				end
				K.out.Text = key
				K.status.TextColor3 = T.on
				local uses = math.floor(tonumber(K.uses.Text) or 0)
				K.status.Text = ("Key generated: %sh, %s%s"):format(
					tostring(math.floor(tonumber(K.hours.Text) or 0)),
					uses == 0 and "unlimited uses" or (uses .. (uses == 1 and " use" or " uses")),
					K.premium and ", Premium" or "")
			end)

			copyBtn.MouseButton1Click:Connect(function()
				if K.out.Text == "" then return end
				local ok = setclipboard and pcall(setclipboard, K.out.Text)
				K.status.TextColor3 = T.text
				K.status.Text = ok and "Copied to the clipboard" or "No clipboard support: select the key text and copy it"
			end)
		end
	end

	-- everything stays hidden until a valid key is accepted
	main.Visible = false
	ball.Visible = false

	local function startUI(secondsLeft)
		-- the key has a lifetime: when it runs out, the hub closes (a new key is needed on the next execution)
		if secondsLeft then
			task.delay(secondsLeft, function()
				if alive() then
					warn("[CombatGui] Key expired, closing.")
					running = false
					gui:Destroy()
				end
			end)
		end
		applyWindow()
		bindKey()
		if cfg.intro then
			task.spawn(function()
				task.wait(0.3)
				runIntro()
			end)
		else
			main.Visible = true
			ball.Visible = cfg.showBall
		end
	end

	local function showKeyWindow()
		local win = Instance.new("Frame")
		win.Name = "KeySystem"
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.Size = UDim2.fromOffset(340, 196)
		win.BorderSizePixel = 0
		win.Active = true
		win.Parent = gui
		corner(win, 10)
		reg(function()
			win.BackgroundColor3 = T.bg
			setBorder(win, 2)
		end, win)

		local head = newLabel(win, "", UDim2.new(1, -56, 0, 28), UDim2.new(0, 14, 0, 8), 15)
		reg(function()
			head.Text = (T.hubName or "Cute Hub") .. " - Key System"
			head.TextColor3 = T.titleText or T.text
		end, head)

		local xBtn = newButton(win, "X", UDim2.fromOffset(24, 24), UDim2.new(1, -34, 0, 10), 12, 6)
		reg(function() xBtn.BackgroundColor3 = T.close end, xBtn)
		xBtn.MouseButton1Click:Connect(function()
			running = false
			gui:Destroy()
		end)

		local sub = newLabel(win, "Paste your key below. Every key works for 24 hours.", UDim2.new(1, -28, 0, 32), UDim2.new(0, 14, 0, 40), 12)
		sub.TextWrapped = true
		sub.TextYAlignment = Enum.TextYAlignment.Top

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -28, 0, 34)
		box.Position = UDim2.new(0, 14, 0, 76)
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = false
		box.ClipsDescendants = true
		box.Text = ""
		box.PlaceholderText = "CUTE-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX"
		box.Font = Enum.Font.FredokaOne
		box.TextSize = 12
		box.Parent = win
		corner(box, 6)
		reg(function()
			box.BackgroundColor3 = T.btn
			box.TextColor3 = T.text
			box.PlaceholderColor3 = T.track
			setBorder(box)
		end, box)

		local status = newLabel(win, "", UDim2.new(1, -28, 0, 20), UDim2.new(0, 14, 0, 116), 12)
		status.TextTruncate = Enum.TextTruncate.AtEnd

		local hasLink = KEY_LINK ~= ""
		local checkBtn = newButton(win, "Check Key",
			hasLink and UDim2.new(0.5, -18, 0, 34) or UDim2.new(1, -28, 0, 34), UDim2.new(0, 14, 0, 146), 13, 8)
		if hasLink then
			local getBtn = newButton(win, "Get Key", UDim2.new(0.5, -18, 0, 34), UDim2.new(0.5, 4, 0, 146), 13, 8)
			getBtn.MouseButton1Click:Connect(function()
				local copied = false
				if setclipboard then copied = pcall(setclipboard, KEY_LINK) end
				status.TextColor3 = T.text
				status.Text = copied and "Link copied - open it in your browser" or KEY_LINK
			end)
		end

		-- janela movel: arrasta segurando em qualquer parte livre (mouse ou toque)
		do
			local dragging, dragStart, startPos
			win.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					dragStart = input.Position
					startPos = win.Position
					input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							dragging = false
						end
					end)
				end
			end)
			local moveConn
			moveConn = UIS.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch) then
					local delta = input.Position - dragStart
					win.Position = UDim2.new(
						startPos.X.Scale, startPos.X.Offset + delta.X,
						startPos.Y.Scale, startPos.Y.Offset + delta.Y
					)
				end
			end)
			win.Destroying:Connect(function()
				if moveConn then moveConn:Disconnect() end
			end)
		end

		local passed = false
		local function submit()
			if passed then return end
			local master = isMaster(box.Text)
			local reviewer = isReviewer(box.Text)
			local ok, msg, left, premiumKey
			if master then
				ok, msg, left = true, "Key accepted", nil
			elseif reviewer then
				ok, msg, left = reviewerUse(nowSeconds())
			else
				ok, msg, left, premiumKey = keySys.check(box.Text, nowSeconds(), true)
			end
			if not ok then
				status.TextColor3 = T.close
				status.Text = msg
				return
			end
			passed = true
			if master or reviewer or premiumKey == true then gui:SetAttribute("Premium", true) end
			pcall(function()
				if writefile and not reviewer then writefile(KEY_FILE, master and MASTER_KEY or box.Text) end
			end)
			status.TextColor3 = T.on
			if reviewer or premiumKey ~= nil then -- key de reviewer / personalizada: a mensagem já traz usos e tempo
				status.Text = msg
			elseif left then
				status.Text = ("Key accepted - %dh %dm left"):format(math.floor(left / 3600), math.floor(left % 3600 / 60))
			else
				status.Text = "Key accepted - permanent"
			end
			task.delay(0.6, function()
				if not alive() then return end
				win:Destroy()
				startUI(left)
			end)
		end
		checkBtn.MouseButton1Click:Connect(submit)
		box.FocusLost:Connect(function(enterPressed)
			if enterPressed then submit() end
		end)
	end

	-- ===== Premuin Key System: 2a janela, abre pelo aviso "Premuin Only" =====
	local function showPremiumWindow()
		if gui:GetAttribute("Premium") == true then return end
		if gui:FindFirstChild("PremiumKeySystem") then return end

		local win = Instance.new("Frame")
		win.Name = "PremiumKeySystem"
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.Size = UDim2.fromOffset(340, 196)
		win.BorderSizePixel = 0
		win.Active = true
		win.ZIndex = 150
		win.Parent = gui
		corner(win, 10)
		reg(function()
			win.BackgroundColor3 = T.bg
			setBorder(win, 2)
		end, win)

		local head = newLabel(win, "Premuin Key System", UDim2.new(1, -56, 0, 28), UDim2.new(0, 14, 0, 8), 15)
		reg(function() head.TextColor3 = T.titleText or T.text end, head)

		local xBtn = newButton(win, "X", UDim2.fromOffset(24, 24), UDim2.new(1, -34, 0, 10), 12, 6)
		reg(function() xBtn.BackgroundColor3 = T.close end, xBtn)
		xBtn.MouseButton1Click:Connect(function() win:Destroy() end) -- fecha so esta janela

		local sub = newLabel(win, "Do the key system again and paste your Premuin key below. It works for 24 hours.", UDim2.new(1, -28, 0, 32), UDim2.new(0, 14, 0, 40), 12)
		sub.TextWrapped = true
		sub.TextYAlignment = Enum.TextYAlignment.Top

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -28, 0, 34)
		box.Position = UDim2.new(0, 14, 0, 76)
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = false
		box.ClipsDescendants = true
		box.Text = ""
		box.PlaceholderText = "PREMUIN-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX"
		box.Font = Enum.Font.FredokaOne
		box.TextSize = 12
		box.Parent = win
		corner(box, 6)
		reg(function()
			box.BackgroundColor3 = T.btn
			box.TextColor3 = T.text
			box.PlaceholderColor3 = T.track
			setBorder(box)
		end, box)

		local status = newLabel(win, "", UDim2.new(1, -28, 0, 20), UDim2.new(0, 14, 0, 116), 12)
		status.TextTruncate = Enum.TextTruncate.AtEnd

		local hasLink = PREMIUM_KEY_LINK ~= ""
		local checkBtn = newButton(win, "Check Key",
			hasLink and UDim2.new(0.5, -18, 0, 34) or UDim2.new(1, -28, 0, 34), UDim2.new(0, 14, 0, 146), 13, 8)
		if hasLink then
			local getBtn = newButton(win, "Get Key", UDim2.new(0.5, -18, 0, 34), UDim2.new(0.5, 4, 0, 146), 13, 8)
			getBtn.MouseButton1Click:Connect(function()
				local copied = false
				if setclipboard then copied = pcall(setclipboard, PREMIUM_KEY_LINK) end
				status.TextColor3 = T.text
				status.Text = copied and "Link copied - open it in your browser" or PREMIUM_KEY_LINK
			end)
		end

		-- janela movel
		do
			local dragging, dragStart, startPos
			win.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					dragStart = input.Position
					startPos = win.Position
					input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then dragging = false end
					end)
				end
			end)
			local moveConn
			moveConn = UIS.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch) then
					local delta = input.Position - dragStart
					win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
						startPos.Y.Scale, startPos.Y.Offset + delta.Y)
				end
			end)
			win.Destroying:Connect(function()
				if moveConn then moveConn:Disconnect() end
			end)
		end

		for _, d in ipairs(win:GetDescendants()) do
			if d:IsA("GuiObject") then d.ZIndex = 151 end
		end

		local done = false
		local function submit()
			if done then return end
			local ok, msg = keySys.checkPremium(box.Text, nowSeconds())
			if not ok then
				status.TextColor3 = T.close
				status.Text = msg
				return
			end
			done = true
			pcall(function()
				if writefile then writefile(PREMIUM_FILE, box.Text) end
			end)
			status.TextColor3 = T.on
			status.Text = "Premuin unlocked!"
			gui:SetAttribute("Premium", true)
			task.delay(0.8, function()
				if win.Parent then win:Destroy() end
			end)
		end
		checkBtn.MouseButton1Click:Connect(submit)
		box.FocusLost:Connect(function(enterPressed)
			if enterPressed then submit() end
		end)
	end
	do
		local openEv = gui:FindFirstChild("PremiumOpenKey")
		if openEv then openEv.Event:Connect(showPremiumWindow) end
	end

	-- a key saved by a previous run skips the window while it is still valid
	local savedLeft, savedMaster, savedPrem
	pcall(function()
		if isfile and readfile and isfile(KEY_FILE) then
			local saved = readfile(KEY_FILE)
			if isMaster(saved) then
				savedMaster = true
				return
			end
			local ok, _, left, prem = keySys.check(saved, nowSeconds(), false)
			if ok then
				savedLeft = left
				savedPrem = prem == true
			end
		end
	end)
	-- 2a key (Premuin) salva por uma execucao anterior: libera Chests/Bounty se ainda valer
	if savedMaster then
		gui:SetAttribute("Premium", true)
	elseif savedLeft then
		if savedPrem then gui:SetAttribute("Premium", true) end
		pcall(function()
			if isfile and readfile and isfile(PREMIUM_FILE) then
				local pok = keySys.checkPremium(readfile(PREMIUM_FILE), nowSeconds())
				if pok then gui:SetAttribute("Premium", true) end
			end
		end)
	end
	if savedMaster then
		startUI(nil)
	elseif savedLeft then
		startUI(savedLeft)
	else
		showKeyWindow()
	end
end)()

selectTab("Combat")

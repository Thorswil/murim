-- Commandes, affichage et effets. Aucun dégât n'est décidé ici.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local folder = ReplicatedStorage:WaitForChild("Murim")
local Config = require(folder:WaitForChild("Config"))
local Style = require(folder:WaitForChild("Style"))
local actionEvent = folder:WaitForChild("Action")
local stateEvent = folder:WaitForChild("State")
local fxEvent = folder:WaitForChild("Fx")
local workshop = folder:WaitForChild("Workshop")
local arena = Workspace:WaitForChild("MurimArena")
local fighters = arena:WaitForChild("Combattants")
local camera = Workspace.CurrentCamera

local INK, PAPER, RED = Color3.fromRGB(22, 16, 20), Color3.fromRGB(245, 238, 226), Color3.fromRGB(190, 35, 35)
local GREY = Color3.fromRGB(95, 85, 88)
local KEYCOLOR = { L = Color3.fromRGB(70, 140, 220), H = Color3.fromRGB(215, 70, 50), P = Color3.fromRGB(215, 165, 45) }

local state = { Techs = {}, Weapon = "Epee", Color = 1 }
local panelOpen = false
local placing = false -- choix du terrain de secte en cours

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
-- Touches : celles du joueur, ou celles d'origine
local ACTIONS = {} -- [action] = fonction
local capturing = nil -- action dont on change la touche
-- Roblox nomme les touches d'après leur place sur un clavier anglais : la touche gravée M d'un clavier français s'y appelle Semicolon
local function keyOf(id)
	local own = state.Keys
	if own and own[id] then return own[id] end
	if id == "Carte" then
		local ok, text = pcall(function() return UserInputService:GetStringForKeyCode(Enum.KeyCode.Semicolon) end)
		if ok and type(text) == "string" and string.upper(text) == "M" then
			for _, key in pairs(own or {}) do if key == "Semicolon" then return "M" end end
			return "Semicolon"
		end
	end
	return Config.KeyActions[id][2]
end
local DIGITS = { Zero = "0", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9" }
local OTHERS = { Clic = "Clic", LeftShift = "Maj gauche", RightShift = "Maj droite", LeftControl = "Ctrl gauche", RightControl = "Ctrl droite", LeftAlt = "Alt", CapsLock = "Verr. maj" }
local function keyName(key)
	if DIGITS[key] or OTHERS[key] then return DIGITS[key] or OTHERS[key] end
	-- Le nom gravé sur le clavier du joueur : A sur un clavier français, Q sur un anglais
	local ok, text = pcall(function() return UserInputService:GetStringForKeyCode(Enum.KeyCode[key]) end)
	return ok and text ~= "" and string.upper(text) or key
end
local function keyed(text)
	return (string.gsub(text, "%[(%w+)%]", function(id) return Config.KeyActions[id] and keyName(keyOf(id)) or nil end))
end
local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o) end
local function stroke(o, color, t) make("UIStroke", { Color = color, Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function label(props, parent)
	local base = {
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextColor3 = PAPER, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
	}
	for k, v in pairs(props) do base[k] = v end
	return make("TextLabel", base, parent)
end
local function button(props, parent)
	local base = {
		BackgroundColor3 = GREY, Font = Enum.Font.GothamBold, TextColor3 = PAPER, TextSize = 15,
		AutoButtonColor = true, BorderSizePixel = 0, TextWrapped = true,
	}
	for k, v in pairs(props) do base[k] = v end
	local b = make("TextButton", base, parent)
	round(b)
	return b
end

local gui = make("ScreenGui", { Name = "MurimHUD", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))

------------------------------------------------------------------
-- Vie, Qi, suite de touches
------------------------------------------------------------------
local hud = make("Frame", { Size = UDim2.new(0, 280, 0, 92), Position = UDim2.new(0, 14, 0, 14), BackgroundTransparency = 1 }, gui)
local function bar(y, h, color, name)
	local back = make("Frame", { Size = UDim2.new(1, 0, 0, h), Position = UDim2.new(0, 0, 0, y), BackgroundColor3 = INK, BorderSizePixel = 0 }, hud)
	round(back, 4)
	stroke(back, INK, 3)
	local fill = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, back)
	round(fill, 4)
	local text = label({ Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 8, 0, 0), Text = name, TextSize = 13, ZIndex = 3 }, back)
	return fill, text
end
local hpFill, hpText = bar(0, 24, RED, "Vie")
local qiFill, qiText = bar(32, 18, Config.Colors[1].Color, "Qi")
local staminaFill = bar(55, 8, Color3.fromRGB(240, 175, 70), "") -- endurance du corps
local weaponText = label({ Size = UDim2.new(1, 160, 0, 20), Position = UDim2.new(0, 2, 0, 66), TextStrokeTransparency = 0.3, TextSize = 14, Text = "" }, hud)

local resRow = make("Frame", { Size = UDim2.new(0, 330, 0, 24), Position = UDim2.new(0, 0, 0, 90), BackgroundTransparency = 1 }, hud)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, resRow)
local RESCOLOR = { Or = Color3.fromRGB(255, 205, 80), Bois = Color3.fromRGB(190, 215, 110), Pierre = Color3.fromRGB(205, 200, 195), Fer = Color3.fromRGB(240, 150, 100) }
for i, id in ipairs(Config.ResOrder) do
	local l = label({
		Size = UDim2.new(0, 76, 1, 0), BackgroundTransparency = 0.2, BackgroundColor3 = INK, TextColor3 = RESCOLOR[id], TextSize = 13, LayoutOrder = i,
		TextXAlignment = Enum.TextXAlignment.Center, Text = id,
	}, resRow)
	round(l, 5)
	-- L'or reste affiché ; le reste n'apparaît que lorsqu'il change
	local seen = 0
	l.Visible = id == "Or"
	local function update()
		l.Text = id .. " " .. (player:GetAttribute(id) or 0)
		if id == "Or" then return end
		seen += 1
		local n = seen
		l.Visible = n > 1
		task.delay(5, function() if seen == n then l.Visible = false end end)
	end
	player:GetAttributeChangedSignal(id):Connect(update)
	update()
end

-- Objectif du tuto, puis identité une fois né
local goalBox = label({
	Size = UDim2.new(0, 330, 0, 44), Position = UDim2.new(0, 0, 0, 120), BackgroundTransparency = 0.2, BackgroundColor3 = INK, TextSize = 14, Text = "", Visible = false,
	TextXAlignment = Enum.TextXAlignment.Center,
}, hud)
round(goalBox, 6)
-- Recherché, ou en prison
local lawBox = button({
	Size = UDim2.new(0, 330, 0, 40), Position = UDim2.new(0, 0, 0, 170), BackgroundColor3 = Color3.fromRGB(120, 24, 26), TextSize = 14, Text = "", Visible = false,
}, hud)
-- Une secte t'en veut : elle aussi te cherche
local feudBox = button({
	Size = UDim2.new(0, 330, 0, 40), Position = UDim2.new(0, 0, 0, 170), BackgroundColor3 = Color3.fromRGB(74, 30, 92), TextSize = 14, Text = "", Visible = false,
}, hud)
local function feuds()
	local list = {}
	for id, n in string.gmatch(player:GetAttribute("Rancune") or "", "(%w+):(%d+)") do table.insert(list, { Id = id, N = tonumber(n) }) end
	return list
end
local function drawFeud()
	local top = feuds()[1]
	feudBox.Visible = top ~= nil
	if not top then return end
	local name = top.Id
	for _, d in ipairs(Config.Domains) do if d.Id == top.Id then name = d.Name end end
	feudBox.Position = UDim2.new(0, 0, 0, lawBox.Visible and 214 or 170)
	feudBox.Text = "Recherché par : " .. name .. "  ·  " .. top.N .. (top.N >= Config.Grudge.Hunters and "\nLeurs chasseurs te suivent partout. Paie à leur porte" or "\nFais-toi oublier, ou paie à leur porte (" .. top.N .. " or)")
end
local function drawLaw()
	local prize, jail = player:GetAttribute("Prime") or 0, player:GetAttribute("Prison") or 0
	local left = math.ceil(jail - Workspace:GetServerTimeNow())
	local contract = player:GetAttribute("Contrat") or 0
	lawBox.Visible = prize > 0 or jail > 0 or contract > 0
	if jail > 0 then
		lawBox.Text = "En prison : " .. string.format("%d:%02d", math.max(0, left) // 60, math.max(0, left) % 60) .. "\nPayer l'amende et sortir (" .. math.max(10, prize) .. " or)"
	elseif prize <= 0 then
		lawBox.Text = "Contrat sur ta tête  ·  " .. contract .. " or\nMéfie-toi des chasseurs. Il se rachète au tableau des avis"
	else
		lawBox.Text = "Recherché  ·  prime de " .. prize .. " or" .. (prize >= Config.OutlawAt and "\nLes autres joueurs peuvent t'arrêter" or "\nPaie ou rends-toi au poste de garde")
	end
end
task.spawn(function()
	while true do
		drawLaw()
		drawFeud()
		task.wait(0.5)
	end
end)
-- Sauvegarde coupée : ça se voit tout le temps, pas seulement deux secondes
local noSave = label({
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0, 380, 0, 40), Text = "Sauvegarde coupée : cette partie ne sera pas gardée.\nStudio : publie le jeu et active l'accès aux API.", TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0.1, BackgroundColor3 = Color3.fromRGB(120, 24, 26), Visible = false, ZIndex = 6,
}, gui)
round(noSave, 6)
player:GetAttributeChangedSignal("Sauve"):Connect(function() noSave.Visible = (player:GetAttribute("Sauve") or 0) < 0 end)
noSave.Visible = (player:GetAttribute("Sauve") or 0) < 0
local function drawGoal()
	local n = player:GetAttribute("Tuto")
	local goal = Config.Tuto[n or 0]
	goalBox.Visible = n ~= nil and (n > 0 or state.Mission ~= nil) -- identité et talent sont dans « Mon personnage »
	goalBox.TextColor3 = n == 0 and PAPER or Color3.fromRGB(255, 215, 110)
	if goal then
		goalBox.Text = "Tuto " .. n .. " / " .. #Config.Tuto .. " : " .. keyed(goal.Text) .. (goal.Need > 1 and "   " .. (player:GetAttribute("TutoN") or 0) .. " / " .. goal.Need or "")
	elseif n and n > 0 then
		goalBox.Text = "Tuto fini : franchis la Porte du murim, dans la cour du dojo"
	elseif state.Birth then
		local m = state.Mission
		local info = m and Config.Missions[m.Id]
		goalBox.Text = info and "Mission : " .. info.Name .. (info.Give and "" or "   " .. m.N .. " / " .. info.Need) or ""
	end
	-- Le voile de la porte s'allume quand on peut la franchir
	local gate = arena:FindFirstChild("PorteMurim")
	local veil = gate and gate:FindFirstChild("Voile")
	if veil then
		local ready = n ~= nil and (n == 0 or n > #Config.Tuto) -- 0 : déjà né
		veil.Material = ready and Enum.Material.Neon or Enum.Material.SmoothPlastic
		veil.Color = ready and Color3.fromRGB(150, 205, 255) or Color3.fromRGB(30, 26, 40)
		veil.Transparency = ready and 0.25 or 0
	end
end
player:GetAttributeChangedSignal("Tuto"):Connect(drawGoal)
player:GetAttributeChangedSignal("TutoN"):Connect(drawGoal)

local comboRow = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -120), Size = UDim2.new(0, 340, 0, 50), BackgroundTransparency = 1 }, gui)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
	Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
}, comboRow)
local comboCount, comboLast = 0, 0
local function showKey(key)
	local t = os.clock()
	if t - comboLast > Config.ComboWindow or comboCount >= Config.MaxSeq then
		for _, c in ipairs(comboRow:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
		comboCount = 0
	end
	comboLast = t
	comboCount += 1
	local k = label({
		Size = UDim2.new(0, 46, 0, 46), BackgroundTransparency = 0, BackgroundColor3 = KEYCOLOR[key], Text = string.sub(Config.KeyNames[key], 1, utf8.offset(Config.KeyNames[key], 3) - 1),
		TextXAlignment = Enum.TextXAlignment.Center, TextSize = 20, LayoutOrder = comboCount,
	}, comboRow)
	round(k, 23)
	stroke(k, INK, 3)
end

local techList = make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 204), Size = UDim2.new(0, 250, 0, 220), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, techList)
local cooldowns = {}

local function seqText(seq, start)
	local t = {}
	for i = 1, #seq do t[i] = Config.KeyNames[string.sub(seq, i, i)] end
	return Config.Starts[start or "Neutre"].Sign .. table.concat(t, " · ")
end

local function drawTechs()
	for _, c in ipairs(techList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
	cooldowns = {}
	for i, tech in ipairs(state.Techs) do
		local f = make("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = INK, BackgroundTransparency = 0.15, BorderSizePixel = 0, LayoutOrder = i, ClipsDescendants = true }, techList)
		round(f)
		local cd = make("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = GREY, BackgroundTransparency = 0.4, BorderSizePixel = 0 }, f)
		local m = tech.Mastery[state.Weapon]
		label({ Position = UDim2.new(0, 10, 0, 5), Size = UDim2.new(1, -20, 0, 18), Text = tech.Name, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false, ZIndex = 2 }, f)
		label({ Position = UDim2.new(0, 10, 0, 23), Size = UDim2.new(1, -20, 0, 16), Text = seqText(tech.Seq, tech.Start), TextSize = 12, Font = Enum.Font.GothamMedium, ZIndex = 2 }, f)
		label({
			Position = UDim2.new(0, 10, 0, 39), Size = UDim2.new(1, -20, 0, 14), TextSize = 12, Font = Enum.Font.Gotham, ZIndex = 2,
			Text = m.Stars > 0 and ("Maîtrise : " .. m.Stars .. " / 12 étoiles") or ("À réapprendre : " .. m.Xp .. " / " .. Config.LearnNeed(state.Build and state.Build.Biblio)),
			TextColor3 = m.Stars > 0 and Color3.fromRGB(255, 215, 110) or Color3.fromRGB(255, 150, 130),
		}, f)
		table.insert(cooldowns, { Frame = cd, Ready = tech.Ready, Time = math.max(0.1, tech.CooldownTime) })
	end
end

local tellBox = label({
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 196), Size = UDim2.new(0, 0, 0, 34), AutomaticSize = Enum.AutomaticSize.XY, Text = "", TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0.2, BackgroundColor3 = INK, Visible = false, ZIndex = 5,
}, gui)
round(tellBox, 8)
make("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, tellBox)
make("UISizeConstraint", { MaxSize = Vector2.new(620, 90) }, tellBox)
local tellId = 0
local function tell(text)
	tellId += 1
	local id = tellId
	tellBox.Text, tellBox.Visible = keyed(text), text ~= ""
	task.delay(2.2 + #text * 0.02, function() if tellId == id then tellBox.Visible = false end end)
end

local help = label({
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.new(0.9, 0, 0, 40), TextSize = 14, Font = Enum.Font.GothamMedium,
	TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4,
	Text = "", Visible = false,
}, gui)

-- L'aide et la liste des techniques ne se montrent que si on les demande
local helpOn = false
local function showHelp(on)
	helpOn = on
	techList.Visible = on
	help.Visible = on and not (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
	help.Text = keyed("[L] : légère   ·   [H] : lourde   ·   [P] : parade   ·   [Esquive] : esquive   ·   [Cible] : verrouiller   ·   [Leger] maintenu : pas léger   ·   [Mediter] : méditer   ·   [Epee] [Poing] [Lance] : arme\n[Perso] : mon personnage   ·   [Atelier] : techniques   ·   [Secte] : secte   ·   [QG] : QG   ·   Espace contre un mur : grimper   ·   [Aide] : cacher")
end
ACTIONS.Aide = function() showHelp(not helpOn) end
local function helpForTuto()
	local n = player:GetAttribute("Tuto") or 0
	showHelp(n > 0 and n <= #Config.Tuto)
end
helpForTuto()
player:GetAttributeChangedSignal("Tuto"):Connect(helpForTuto)

------------------------------------------------------------------
-- Commandes
------------------------------------------------------------------
local function myRoot()
	local c = player.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then return root, hum end
	return nil
end

local function ringed(pos)
	local d = pos - Config.RingCenter
	return Vector3.new(d.X, 0, d.Z).Magnitude <= Config.RingRadius
end

local duel = {} -- verrouillage et rythme des coups, rempli par le module Duel
local faceId = 0
local function faceNearest()
	local root, hum = myRoot()
	if not root then return end
	local best, dist = nil, 15
	local function look(model)
		local r, h = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health > 0 then
			local d = (r.Position - root.Position).Magnitude
			if d < dist then best, dist = r, d end
		end
	end
	for _, m in ipairs(fighters:GetChildren()) do look(m) end
	if ringed(root.Position) then
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and other.Character then
				local r = other.Character:FindFirstChild("HumanoidRootPart")
				if r and ringed(r.Position) then look(other.Character) end
			end
		end
	end
	best = duel.Target and duel.Target() or best
	if not best then return end
	local target = Vector3.new(best.Position.X, root.Position.Y, best.Position.Z)
	if (target - root.Position).Magnitude < 0.5 then return end
	faceId += 1
	local id = faceId
	hum.AutoRotate = false
	root.CFrame = CFrame.lookAt(root.Position, target)
	task.delay(0.35, function() if faceId == id and hum.Parent then hum.AutoRotate = true end end)
end

local function slide(velocity, seconds)
	local root = myRoot()
	if not root then return end
	local att = make("Attachment", {}, root)
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	lv.MaxAxesForce = Vector3.new(1e5, 0, 1e5)
	lv.VectorVelocity = Vector3.new(velocity.X, 0, velocity.Z)
	lv.Parent = root
	Debris:AddItem(lv, seconds)
	Debris:AddItem(att, seconds)
	return lv
end

local function stunned()
	local c = player.Character
	return c and (c:GetAttribute("Etourdi") or 0) > Workspace:GetServerTimeNow()
end

local guardHeld = false
local function press(key)
	if panelOpen or placing or not myRoot() then return end
	if key == "P" then guardHeld = true end
	if stunned() then
		-- La garde se lèvera dès la fin de l'étourdissement
		if key == "P" then actionEvent:FireServer("key", key) end
		return
	end
	-- Position à cet instant : elle choisit la variante de la suite
	local _, hum = myRoot()
	local start, dir, look = "Neutre", hum.MoveDirection, camera.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if hum.FloorMaterial == Enum.Material.Air then
		start = "Air"
	elseif dir.Magnitude > 0.1 and look.Magnitude > 0.01 then
		local f = dir.Unit:Dot(look.Unit)
		start = f > 0.6 and "Avant" or f < -0.6 and "Arriere" or "Cote"
	end
	faceNearest()
	showKey(key)
	actionEvent:FireServer("key", key, start)
end
local function release()
	guardHeld = false
	actionEvent:FireServer("release")
end
-- En garde, on reste tourné vers l'adversaire
task.spawn(function()
	while true do
		task.wait(0.12)
		if guardHeld and not stunned() then faceNearest() end
	end
end)

local nextDodge = 0
local function dodge()
	local root, hum = myRoot()
	if panelOpen or not root or stunned() or os.clock() < nextDodge then return end
	nextDodge = os.clock() + (state.Town and state.Town.Manuals.Nuage and 0.85 or 1) * Config.BodyFx({ town = state.Town }, "Dodge", 1)
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then dir = -root.CFrame.LookVector end
	actionEvent:FireServer("dodge")
	slide(dir * 60, 0.2)
end

local setPanel -- défini avec l'atelier

local wantLight = false -- pas léger demandé
ACTIONS.L, ACTIONS.H, ACTIONS.P = function() press("L") end, function() press("H") end, function() press("P") end
ACTIONS.Esquive = dodge
ACTIONS.Cible = function() if not panelOpen and not placing and duel.Lock then duel.Lock() end end
ACTIONS.Leger = function() wantLight = true end
ACTIONS.Mediter = function() if not panelOpen and not placing then actionEvent:FireServer("meditate") end end
for id, which in pairs({ Atelier = "lab", Secte = "sect", QG = "hq", Perso = "me" }) do ACTIONS[id] = function() if not placing then setPanel(which) end end end
for _, id in ipairs(Config.WeaponOrder) do ACTIONS[id] = function() if not placing then actionEvent:FireServer("weapon", id) end end end
local function pressed(input, id)
	local key = keyOf(id)
	return key == "Clic" and input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == key
end
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or capturing or UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.K and player:GetAttribute("Admin") and not placing then return setPanel("admin") end
	for id, run in pairs(ACTIONS) do if pressed(input, id) then return run() end end
end)
UserInputService.InputEnded:Connect(function(input)
	if pressed(input, "P") then release() end
	if pressed(input, "Leger") then wantLight = false end
end)
UserInputService.WindowFocusReleased:Connect(function() wantLight = false end)

-- Boutons pour téléphone
if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
	local function touch(text, x, y, size, color, down, up)
		local b = button({
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, x, 1, y), Size = UDim2.new(0, size, 0, size),
			Text = text, BackgroundColor3 = color, BackgroundTransparency = 0.15, TextSize = 13,
		}, gui)
		b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		stroke(b, INK, 3)
		b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then down() end end)
		if up then b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then up() end end) end
	end
	touch("Légère", -170, -60, 70, KEYCOLOR.L, function() press("L") end)
	touch("Lourde", -165, -140, 66, KEYCOLOR.H, function() press("H") end)
	touch("Parade", -90, -165, 66, KEYCOLOR.P, function() press("P") end, release)
	touch("Esquive", -245, -50, 58, GREY, dodge)
	touch("Cible", -245, -118, 50, GREY, function() ACTIONS.Cible() end)
	touch("Qi", -240, -118, 48, GREY, function() actionEvent:FireServer("meditate") end)
	touch("Secte", -92, -240, 48, GREY, function() setPanel("sect") end)
	touch("QG", -92, -300, 48, GREY, function() setPanel("hq") end)
	touch("Arme", -30, -215, 48, GREY, function()
		local i = table.find(Config.WeaponOrder, state.Weapon) or 1
		actionEvent:FireServer("weapon", Config.WeaponOrder[i % #Config.WeaponOrder + 1])
	end)
	touch("Léger", -300, -90, 52, GREY, function() wantLight = not wantLight end)
	touch("Moi", -30, -272, 48, GREY, function() setPanel("me") end)
	comboRow.Position = UDim2.new(0.5, -40, 1, -70)
else
	-- Deux petits boutons discrets, pour qui ne connaît pas les touches
	for i, b in ipairs({ { "?", "Aide" }, { "人", "Perso" } }) do
		local q = button({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12 - (i - 1) * 42, 1, -12), Size = UDim2.new(0, 36, 0, 36), Text = b[1], TextSize = 17, BackgroundColor3 = INK, BackgroundTransparency = 0.25 }, gui)
		q.Activated:Connect(function() ACTIONS[b[2]]() end)
	end
end

------------------------------------------------------------------
-- Menus : atelier et secte
------------------------------------------------------------------
local OFF = Color3.fromRGB(60, 50, 56)
local fx = {} -- effets, remplis plus bas
fx.feuds = feuds

-- Un menu = un cadre, une liste qui défile, et des fonctions pour y ajouter des lignes
local function newPanel(titleText, footer)
	local ui = { refreshers = {}, order = 0 }
	local frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.94, 0, 0.88, 0),
		BackgroundColor3 = INK, BorderSizePixel = 0, Visible = false, ZIndex = 10,
	}, gui)
	make("UISizeConstraint", { MaxSize = Vector2.new(620, 720) }, frame)
	round(frame, 8)
	stroke(frame, RED, 3)
	label({ Position = UDim2.new(0, 18, 0, 10), Size = UDim2.new(1, -80, 0, 32), Text = titleText, TextSize = 24 }, frame)
	ui.Frame = frame
	ui.Close = button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.new(0, 40, 0, 36), Text = "X", BackgroundColor3 = RED, Modal = true }, frame) -- Modal : libère la souris en première personne
	ui.List = make("ScrollingFrame", {
		Position = UDim2.new(0, 14, 0, 52), Size = UDim2.new(1, -28, 1, -52 - footer), BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6,
	}, frame)
	make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, ui.List)
	make("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingLeft = UDim.new(0, 2) }, ui.List)
	ui.Message = label({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -52), Size = UDim2.new(1, -36, 0, 22), Text = "", TextSize = 14 }, frame)

	function ui.next()
		ui.order += 1
		return ui.order
	end
	function ui.refresh()
		for _, f in ipairs(ui.refreshers) do f() end
	end
	function ui.onRefresh(f) table.insert(ui.refreshers, f) end
	function ui.title(text)
		return label({ Size = UDim2.new(1, 0, 0, 22), Text = text, TextSize = 17, TextColor3 = Color3.fromRGB(255, 190, 120), LayoutOrder = ui.next() }, ui.List)
	end
	function ui.note(height, get)
		local l = label({ Size = UDim2.new(1, 0, 0, height), TextSize = 14, Font = Enum.Font.Gotham, Text = "", LayoutOrder = ui.next(), TextYAlignment = Enum.TextYAlignment.Top }, ui.List)
		ui.onRefresh(function() l.Text = get() end)
		return l
	end
	function ui.choices(options, get, set, perRow)
		perRow = perRow or #options
		local rows = math.ceil(#options / perRow)
		local box = make("Frame", { Size = UDim2.new(1, 0, 0, rows * 42 - 4), BackgroundTransparency = 1, LayoutOrder = ui.next() }, ui.List)
		for i, o in ipairs(options) do
			local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
			local b = button({
				Position = UDim2.new(col / perRow, 2, 0, row * 42), Size = UDim2.new(1 / perRow, -4, 0, 38), Text = o.Text, TextSize = o.Size or 13,
			}, box)
			b.Activated:Connect(function()
				set(o.Id)
				ui.refresh()
			end)
			ui.onRefresh(function() b.BackgroundColor3 = get() == o.Id and (o.Color or RED) or OFF end)
		end
	end
	function ui.input(placeholder, max, get, set)
		local box = make("TextBox", {
			Size = UDim2.new(1, -4, 0, 38), BackgroundColor3 = PAPER, TextColor3 = INK, PlaceholderText = placeholder, PlaceholderColor3 = GREY,
			Text = "", Font = Enum.Font.GothamBold, TextSize = 16, ClearTextOnFocus = false, BorderSizePixel = 0, LayoutOrder = ui.next(),
		}, ui.List)
		round(box)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local length = utf8.len(box.Text)
			if length and length > max then
				box.Text = string.sub(box.Text, 1, (utf8.offset(box.Text, max + 1) or max + 1) - 1)
			end
			set(box.Text)
		end)
		ui.onRefresh(function() if box.Text ~= get() then box.Text = get() end end)
	end
	function ui.say(ok, text)
		ui.Message.Text = keyed(text)
		ui.Message.TextColor3 = ok and Color3.fromRGB(140, 230, 160) or Color3.fromRGB(255, 150, 130)
	end
	return ui
end

local function optionsFrom(order, source)
	local out = {}
	for i, id in ipairs(order) do out[i] = { Id = id, Text = source[id].Name } end
	return out
end
local function optionsList(names, size)
	local out = {}
	for i, name in ipairs(names) do out[i] = { Id = i, Text = name, Size = size } end
	return out
end
local colorOptions = {}
for i, c in ipairs(Config.Colors) do colorOptions[i] = { Id = i, Text = c.Name, Color = c.Color } end

local sending = false
local function ask(ui, kind, slot, spec)
	if sending then return false end
	sending = true
	ui.say(true, "...")
	local ok, success, text = pcall(function() return workshop:InvokeServer(kind, slot, spec) end)
	sending = false
	ui.say(ok and success, ok and text or "Le serveur n'a pas répondu.")
	return ok and success
end

------------------------------------------------------------------
-- Atelier de techniques
------------------------------------------------------------------
local lab = newPanel("Atelier de techniques", 78)
local slot = 1
local function blank()
	return {
		Name = "", Weapon = state.Weapon, Principle = "Rapide", Flaw = "Aucune", Stats = { Puissance = 3, Portee = 2, Zone = 2, Vitesse = 3 },
		Seq = "", Start = "Neutre", Shape = math.random(1, Config.ShapeCount), Style = math.random(0, Config.MaxStyle),
	}
end
local draft = blank()
local function loadSlot(i)
	slot = i
	draft = blank()
	for _, tech in ipairs(state.Techs) do
		if tech.Slot == i then
			draft = {
				Name = tech.Name, Weapon = tech.Weapon, Principle = tech.Principle, Flaw = tech.Flaw,
				Stats = table.clone(tech.Stats), Seq = tech.Seq, Start = tech.Start or "Neutre", Shape = tech.Shape, Style = tech.Style,
			}
		end
	end
end

lab.title("Emplacement")
local openSlot -- ouvre l'atelier sur une place
do
	local numbers = {}
	for i = 1, Config.Slots do numbers[i] = tostring(i) end
	lab.choices(optionsList(numbers), function() return slot end, function(i)
		if i > (state.Slots or 3) then return lab.say(false, "Place fermée : " .. (state.Martial or 0) .. " / " .. Config.SlotNeed[i] .. " d'expérience martiale.") end
		loadSlot(i)
	end)
	lab.note(20, function() return (state.Slots or 3) .. " places ouvertes sur " .. Config.Slots .. ". Les autres s'ouvrent en progressant." end)
	openSlot = function(i)
		loadSlot(i)
		lab.refresh()
	end
end
lab.title("Nom")
lab.input("Ex. : Pétales du Dernier Hiver", 30, function() return draft.Name end, function(v) draft.Name = v end)

lab.title("Animation")
lab.note(34, function() return "Chaque style a ses propres gestes. Change-le jusqu'à trouver le tien, puis regarde ton personnage le faire." end)
local styleRow = make("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = lab.next() }, lab.List)
local reroll = button({ Position = UDim2.new(0, 2, 0, 0), Size = UDim2.new(0.5, -4, 1, 0), Text = "Autre style" }, styleRow)
local watchIt = button({ Position = UDim2.new(0.5, 2, 0, 0), Size = UDim2.new(0.5, -4, 1, 0), Text = "Voir l'animation", BackgroundColor3 = KEYCOLOR.L }, styleRow)
lab.title("Forme de l'aura")
lab.choices(optionsList(Style.Shapes), function() return draft.Shape end, function(v) draft.Shape = v end, 4)
lab.title("Couleur de l'aura")
lab.choices(colorOptions, function() return state.Color end, function(i)
	if state.Sect then
		lab.say(false, "La couleur vient de ta secte : change-la dans le menu Secte.")
		return
	end
	state.Color = i
	task.spawn(function() workshop:InvokeServer("color", i) end)
end)

lab.title("Arme de départ")
lab.choices(optionsFrom(Config.WeaponOrder, Config.Weapons), function() return draft.Weapon end, function(v) draft.Weapon = v end)
lab.title("Principe")
lab.choices(optionsFrom(Config.PrincipleOrder, Config.Principles), function() return draft.Principle end, function(v) draft.Principle = v end)
lab.note(34, function()
	return Config.Principles[draft.Principle].Desc .. (Config.ExtraPoints(state.Sect, draft.Principle) > 0 and " Ta secte suit ce principe : +1 point." or "")
end)
lab.title("Faiblesse")
lab.choices(optionsFrom(Config.FlawOrder, Config.Flaws), function() return draft.Flaw end, function(v) draft.Flaw = v end)
lab.note(20, function() return Config.Flaws[draft.Flaw].Desc end)

local function pointsLeft()
	local total = Config.Budget + Config.Flaws[draft.Flaw].Bonus + Config.ExtraPoints(state.Sect, draft.Principle)
	for _, id in ipairs(Config.StatOrder) do total -= draft.Stats[id] end
	return total
end
local pointsTitle = lab.title("Points")
lab.onRefresh(function()
	local left = pointsLeft()
	pointsTitle.Text = left >= 0 and ("Points à répartir : " .. left) or ("Trop de points : enlève-en " .. -left)
end)
for _, id in ipairs(Config.StatOrder) do
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = lab.next() }, lab.List)
	label({ Size = UDim2.new(0, 100, 1, 0), Text = Config.StatNames[id], TextSize = 15 }, row)
	local minus = button({ Position = UDim2.new(0, 104, 0, 0), Size = UDim2.new(0, 40, 1, 0), Text = "-", TextSize = 20 }, row)
	local plus = button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 40, 1, 0), Text = "+", TextSize = 20 }, row)
	local cells = {}
	local track = make("Frame", { Position = UDim2.new(0, 150, 0, 8), Size = UDim2.new(1, -196, 1, -16), BackgroundTransparency = 1 }, row)
	for i = 1, Config.MaxStat do
		cells[i] = make("Frame", { Position = UDim2.new((i - 1) / Config.MaxStat, 2, 0, 0), Size = UDim2.new(1 / Config.MaxStat, -4, 1, 0), BorderSizePixel = 0 }, track)
		round(cells[i], 3)
	end
	minus.Activated:Connect(function()
		draft.Stats[id] = math.max(0, draft.Stats[id] - 1)
		lab.refresh()
	end)
	plus.Activated:Connect(function()
		if draft.Stats[id] < Config.MaxStat and pointsLeft() > 0 then draft.Stats[id] += 1 end
		lab.refresh()
	end)
	lab.onRefresh(function()
		for i, c in ipairs(cells) do c.BackgroundColor3 = i <= draft.Stats[id] and Config.Colors[state.Color].Color or OFF end
	end)
end

lab.title("Départ")
do
	local starts = {}
	for i, id in ipairs(Config.StartOrder) do starts[i] = { Id = id, Text = Config.Starts[id].Name } end
	lab.choices(starts, function() return draft.Start end, function(v) draft.Start = v end)
	lab.note(34, function() return Config.Starts[draft.Start].Desc end)
end
lab.title("Suite de touches (3 à 6)")
local seqLabel = label({ Size = UDim2.new(1, 0, 0, 24), TextSize = 17, LayoutOrder = lab.next(), Text = "" }, lab.List)
lab.onRefresh(function() seqLabel.Text = draft.Seq == "" and "Appuie sur les touches ci-dessous" or seqText(draft.Seq, draft.Start) end)
lab.choices({
	{ Id = "L", Text = "Légère" }, { Id = "H", Text = "Lourde" }, { Id = "P", Text = "Parade" }, { Id = "x", Text = "Effacer" },
}, function() return nil end, function(k)
	if k == "x" then draft.Seq = "" elseif #draft.Seq < Config.MaxSeq then draft.Seq ..= k end
end)
lab.title("Résultat")
lab.note(66, function()
	local r = Config.Compute(draft, draft.Weapon, 1)
	return string.format(
		"Dégâts %d%s   ·   Portée %d   ·   Jusqu'à %d cibles\nQi %d   ·   Attente %d s   ·   Préparation %.2f s%s",
		math.floor(r.Damage + 0.5), r.Hits > 1 and " en 3 coups" or "", math.floor(r.Range + 0.5), r.Targets, r.Cost, r.Cooldown, r.Windup,
		r.SelfDamage > 0 and "   ·   Te coûte 10 de vie" or "")
end)
local create = button({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -10), Size = UDim2.new(0.68, -18, 0, 40), Text = "Créer la technique", BackgroundColor3 = RED, TextSize = 17 }, lab.Frame)
local forget = button({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -10), Size = UDim2.new(0.32, -14, 0, 40), Text = "Oublier" }, lab.Frame)
create.Activated:Connect(function() ask(lab, "create", slot, draft) end)
forget.Activated:Connect(function()
	if ask(lab, "delete", slot) then
		draft = blank()
		lab.refresh()
	end
end)

reroll.Activated:Connect(function()
	draft.Style = math.random(0, Config.MaxStyle)
	lab.say(true, "Style n° " .. draft.Style)
end)
local previewing = false
watchIt.Activated:Connect(function()
	local root = myRoot()
	if previewing or not root then return end
	previewing = true
	lab.Frame.Visible = false
	-- Recule la caméra pour voir son personnage, même en première personne
	local minZoom = player.CameraMinZoomDistance
	player.CameraMinZoomDistance = math.min(14, player.CameraMaxZoomDistance)
	local r = Config.Compute(draft, draft.Weapon, 1)
	local seed, color = Style.Seed(draft.Style, player.UserId), Config.Colors[state.Color].Color
	fx.cast({ Model = player.Character, Name = draft.Name == "" and "Sans nom" or draft.Name, Color = color, Time = r.Windup, Seed = seed, Hits = r.Hits })
	task.wait(r.Windup)
	for i = 1, r.Hits do
		root = myRoot()
		if root then
			fx.tech({ CF = root.CFrame, Range = r.Range, Angle = r.Angle, Color = color, Principle = draft.Principle, Index = i, Seed = seed, Shape = draft.Shape })
		end
		task.wait(0.14)
	end
	task.wait(1.1)
	player.CameraMinZoomDistance = minZoom
	previewing = false
	if panelOpen then lab.Frame.Visible = true end
end)

------------------------------------------------------------------
-- Secte
------------------------------------------------------------------
local hallUi = newPanel("Fonder ta secte", 78)
local sect = {
	Name = "", Motto = "", Weapon = "Epee", Philosophy = "Force", Ban = "Aucun", Color = 1, Shape = 1, Glyph = 1,
	Ranks = table.clone(Config.DefaultRanks),
}
local sealNote = hallUi.note(38, function()
	return state.Seal and "Tu as le Sceau du maître. Une secte peut être modifiée après sa fondation."
		or "Il te faut le Sceau : bats le maître du dojo sur l'estrade. Tu peux déjà préparer ta secte ici."
end)
hallUi.onRefresh(function() sealNote.TextColor3 = state.Seal and Color3.fromRGB(140, 230, 160) or Color3.fromRGB(255, 190, 120) end)

local crest = make("Frame", { Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = PAPER, BorderSizePixel = 0, LayoutOrder = hallUi.next() }, hallUi.List)
round(crest, 6)
local crestBox = make("Frame", { Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(0, 100, 0, 100), BackgroundTransparency = 1 }, crest)
local crestName = label({ Position = UDim2.new(0, 132, 0, 18), Size = UDim2.new(1, -146, 0, 46), Text = "", TextSize = 22, TextColor3 = INK, Font = Enum.Font.GothamBlack }, crest)
local crestMotto = label({ Position = UDim2.new(0, 132, 0, 66), Size = UDim2.new(1, -146, 0, 40), Text = "", TextSize = 14, TextColor3 = INK, Font = Enum.Font.GothamMedium }, crest)
local function drawCrest()
	crestName.Text = sect.Name == "" and "Secte sans nom" or sect.Name
	crestMotto.Text = sect.Motto
end
hallUi.onRefresh(function()
	crestBox:ClearAllChildren()
	Config.DrawEmblem(crestBox, sect)
	drawCrest()
end)

hallUi.title("Nom de la secte")
hallUi.input("Ex. : Secte de la Lune Noire", 30, function() return sect.Name end, function(v)
	sect.Name = v
	drawCrest()
end)
hallUi.title("Devise")
hallUi.input("Ex. : Tomber sept fois, frapper la huitième", 60, function() return sect.Motto end, function(v)
	sect.Motto = v
	drawCrest()
end)
hallUi.title("Blason")
hallUi.choices(optionsList(Config.EmblemShapes), function() return sect.Shape end, function(v) sect.Shape = v end)
hallUi.choices(optionsList(Config.Glyphs, 24), function() return sect.Glyph end, function(v) sect.Glyph = v end, 5)
hallUi.note(20, function() return "Symbole : " .. Config.GlyphNames[sect.Glyph] end)
hallUi.title("Couleur de la secte et de l'aura")
hallUi.choices(colorOptions, function() return sect.Color end, function(v) sect.Color = v end)
hallUi.title("Voie")
hallUi.choices(optionsFrom(Config.WeaponOrder, Config.Weapons), function() return sect.Weapon end, function(v) sect.Weapon = v end)
hallUi.note(20, function() return "Tes techniques progressent deux fois plus vite avec cette arme." end)
hallUi.title("Philosophie")
hallUi.choices(optionsFrom(Config.PhilosophyOrder, Config.Philosophies), function() return sect.Philosophy end, function(v) sect.Philosophy = v end)
hallUi.note(36, function()
	local p = Config.Philosophies[sect.Philosophy]
	return p.Desc .. " Une technique au principe « " .. Config.Principles[p.Principle].Name .. " » reçoit 1 point de plus."
end)
hallUi.title("Interdit")
hallUi.choices(optionsFrom(Config.BanOrder, Config.Bans), function() return sect.Ban end, function(v) sect.Ban = v end)
hallUi.note(36, function() return Config.Bans[sect.Ban].Desc .. (sect.Ban ~= "Aucun" and " Une faute coupe le bonus 45 s." or "") end)
hallUi.title("Rangs, du plus bas au plus haut")
for i, default in ipairs(Config.DefaultRanks) do
	hallUi.input(default, 24, function() return sect.Ranks[i] end, function(v) sect.Ranks[i] = v end)
end
local found = button({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -28, 0, 40), Text = "Fonder la secte", BackgroundColor3 = RED, TextSize = 17 }, hallUi.Frame)
hallUi.onRefresh(function()
	found.Text = state.Sect and "Enregistrer les changements" or state.Seal and "Fonder la secte" or "Sceau du maître requis"
	found.BackgroundColor3 = state.Seal and RED or OFF
end)
found.Activated:Connect(function() ask(hallUi, "sect", nil, sect) end)

------------------------------------------------------------------
-- Quartier général et marché
------------------------------------------------------------------
local hqUi = newPanel("Quartier général", 44)
hqUi.Message.Position = UDim2.new(0, 18, 1, -10)
hqUi.note(76, function()
	local function step(ok, text) return (ok and "[fait]  " or "[à faire]  ") .. text end
	if state.Land then
		return "Ta secte est installée. Pose tes plans où tu veux, puis trouve un charpentier : celui de la ville, ou un joueur. Après une défaite, tu te réveilles ici."
	end
	return table.concat({
		step(state.Seal, "1. Battre le maître du dojo pour obtenir son Sceau"),
		step(state.Sect ~= nil, "2. Fonder ta secte (touche Y, bouton rouge en bas)"),
		step(false, "3. Aller où tu veux dans la vallée, puis choisir l'endroit ci-dessous (" .. Config.PlotCost .. " or)"),
	}, "\n")
end)
local chooseLand -- défini avec le placement
local landButton = button({ Size = UDim2.new(1, -4, 0, 40), LayoutOrder = hqUi.next(), Text = "", TextSize = 15 }, hqUi.List)
landButton.Activated:Connect(function() if state.Sect then chooseLand() end end)
hqUi.onRefresh(function()
	landButton.Text = (state.Land and "Déplacer mon QG" or "Choisir l'endroit de ma secte") .. " (" .. Config.PlotCost .. " or)"
	landButton.BackgroundColor3 = state.Sect and KEYCOLOR.L or GREY
end)
local plan = {} -- outils du chef de secte, remplis avec le placement
local function pieceOf(kind)
	for _, piece in ipairs(state.Pieces or {}) do if piece.Kind == kind then return piece end end
	return nil
end
local function jobText(job)
	if not job.Mode then return "Plan posé : va voir un charpentier" end
	if job.Mode == "npc" then
		local left = math.max(0, job.EndsAt - (state.Now or 0) - (os.clock() - (state.At or 0)))
		return left <= 2 and "Chantier : presque fini" or string.format("Chantier : encore %d min %02d s", math.floor(left / 60), math.floor(left % 60))
	end
	return "Chantier : " .. job.Done .. " / " .. Config.Strikes[job.Target] .. " coups de marteau"
end
hqUi.title("Bâtiments")
for _, id in ipairs(Config.BuildingOrder) do
	local info = Config.Buildings[id]
	local card = make("Frame", { Size = UDim2.new(1, -4, 0, 122), BackgroundColor3 = OFF, BorderSizePixel = 0, LayoutOrder = hqUi.next() }, hqUi.List)
	round(card, 6)
	local name = label({ Position = UDim2.new(0, 12, 0, 8), Size = UDim2.new(1, -24, 0, 20), Text = "", TextSize = 17, TextColor3 = Color3.fromRGB(255, 190, 120) }, card)
	local desc = label({ Position = UDim2.new(0, 12, 0, 30), Size = UDim2.new(1, -24, 0, 44), Text = "", TextSize = 13, Font = Enum.Font.Gotham, TextYAlignment = Enum.TextYAlignment.Top }, card)
	local up = button({ Position = UDim2.new(0, 12, 0, 78), Size = UDim2.new(1, -24, 0, 34), Text = "", BackgroundColor3 = RED, TextSize = 14 }, card)
	up.Activated:Connect(function()
		local piece = pieceOf(id)
		if not state.Land then return end
		if not piece then
			plan.place(id)
		elseif piece.Job then
			if not piece.Job.Mode then ask(hqUi, "unpiece", piece.Uid) end
		elseif piece.Level < Config.MaxLevel then
			ask(hqUi, "upgrade", piece.Uid)
		end
	end)
	hqUi.onRefresh(function()
		local piece = pieceOf(id)
		local level = piece and piece.Level or 0
		local cost = Config.BuildCost(id, level + 1)
		name.Text = info.Name .. (level > 0 and "   ·   niveau " .. level .. " / " .. Config.MaxLevel or "")
		desc.Text = piece and piece.Job and jobText(piece.Job) .. "\nMatériaux : " .. Config.CostText(Config.BuildCost(id, piece.Job.Target)) .. ", plus la main-d'œuvre"
			or info.Desc .. "\n" .. Config.BuildingEffect(id, level)
		local text, color = "Niveau maximum", GREY
		if not state.Land then
			text = "Il te faut d'abord un terrain"
		elseif not piece then
			text, color = "Poser le plan   (" .. Config.CostText(cost) .. ")", RED
		elseif piece.Job then
			text, color = piece.Job.Mode and "Chantier en cours" or "Annuler le plan", GREY
		elseif cost then
			text, color = "Plan d'agrandissement   (" .. Config.CostText(cost) .. ")", RED
		end
		up.Text, up.BackgroundColor3 = text, color
	end)
end
hqUi.title("Décorer et aménager")
local tools = {}
for i, tool in ipairs({ { "Modifier : déplacer ou retirer", KEYCOLOR.L, function() plan.edit() end }, { "", KEYCOLOR.P, function() ask(hqUi, "expand") end } }) do
	local b = button({ Size = UDim2.new(1, -4, 0, 38), LayoutOrder = hqUi.next(), Text = tool[1], BackgroundColor3 = tool[2] }, hqUi.List)
	b.Activated:Connect(function() if state.Land then tool[3]() end end)
	tools[i] = b
end
hqUi.onRefresh(function()
	local cost = Config.LandCost[(state.Size or 1) + 1]
	tools[2].Text = cost and "Agrandir le terrain   (" .. Config.CostText(cost) .. ")" or "Terrain au maximum"
end)
hqUi.note(20, function()
	local n = 0
	for _, piece in ipairs(state.Pieces or {}) do if not Config.Pieces[piece.Kind].Building then n += 1 end end
	return "Décorations : " .. n .. " / " .. Config.MaxDeco[state.Size or 1]
end)
do
	local options = {}
	for i, id in ipairs(Config.DecoOrder) do options[i] = { Id = id, Text = Config.Pieces[id].Name .. "\n" .. Config.CostText(Config.Pieces[id].Cost), Size = 12 } end
	hqUi.choices(options, function() return nil end, function(id) if state.Land then plan.place(id) end end, 3)
	local function colors(list)
		local out = {}
		for i, c in ipairs(list) do out[i] = { Id = i, Text = c.Name, Size = 12 } end
		return out
	end
	local function set(field, i)
		local look = table.clone(state.Look or { Roof = 1, Wall = 1 })
		look[field] = i
		task.spawn(ask, hqUi, "look", look)
	end
	hqUi.title("Couleur des toits")
	hqUi.choices(colors(Config.Roofs), function() return (state.Look or {}).Roof end, function(i) set("Roof", i) end)
	hqUi.title("Couleur des murs")
	hqUi.choices(colors(Config.Walls), function() return (state.Look or {}).Wall end, function(i) set("Wall", i) end)
end
hqUi.note(40, function() return "Bambou mûr : forêt à l'ouest. Pierre et fer : Mont de Fer à l'est. Or : bandits et marché." end)

local marketUi = newPanel("Marché", 44)
marketUi.Message.Position = UDim2.new(0, 18, 1, -10)
for i, offer in ipairs(Config.Offers) do
	local b = button({
		Size = UDim2.new(1, -4, 0, 42), LayoutOrder = marketUi.next(), BackgroundColor3 = offer.Give.Or and RED or KEYCOLOR.L,
		Text = offer.Name .. (offer.Give.Or and "   (coûte " .. offer.Give.Or .. " or)" or "   (rapporte " .. offer.Get.Or .. " or)"),
	}, marketUi.List)
	b.Activated:Connect(function() ask(marketUi, "trade", i) end)
end

-- Le charpentier de la ville
local carpUi = newPanel("Maître charpentier", 44)
carpUi.Message.Position = UDim2.new(0, 18, 1, -10)
carpUi.note(56, function()
	return "« Montre-moi tes plans. Je construis du simple, lentement, et je me fais payer. Pour du beau, trouve un joueur charpentier : il est plus rapide et moins cher. »"
end)
carpUi.title("Tes plans")
for _, id in ipairs(Config.BuildingOrder) do
	local b = button({ Size = UDim2.new(1, -4, 0, 50), LayoutOrder = carpUi.next(), Text = "" }, carpUi.List)
	b.Activated:Connect(function()
		local piece = pieceOf(id)
		if piece and piece.Job and not piece.Job.Mode then ask(carpUi, "hire", piece.Uid) end
	end)
	carpUi.onRefresh(function()
		local piece = pieceOf(id)
		local job = piece and piece.Job
		local text, color = "pas de plan (touche U)", OFF
		if job and job.Mode then
			text = jobText(job)
		elseif job and job.Target > Config.NpcMaxLevel then
			text = "niveau " .. job.Target .. " : seulement un joueur charpentier"
		elseif job then
			text = "engager pour le niveau " .. job.Target .. "\n" .. Config.CostText(Config.WithLabour(Config.BuildCost(id, job.Target), Config.NpcLabour[job.Target])) .. "   ·   " .. Config.NpcTime[job.Target] / 60 .. " min"
			color = RED
		end
		b.Text, b.BackgroundColor3 = Config.Pieces[id].Name .. " : " .. text, color
	end)
end
carpUi.title("Le métier")
carpUi.note(74, function()
	local craft = state.Craft or { Level = 0, Xp = 0 }
	if craft.Level == 0 then return "Deviens charpentier pour construire toi-même, et pour les autres sectes contre de l'or. Tu gardes tout le reste de ta progression." end
	return "Charpentier niveau " .. craft.Level .. " / " .. Config.MaxCraft .. (craft.Level < Config.MaxCraft and "   ·   " .. craft.Xp .. " / " .. Config.CraftNeed(craft.Level) .. " coups" or "")
		.. "\nApproche-toi du panneau d'un plan : tu proposes tes services, puis tu martèles. Il faut le même niveau que le bâtiment."
end)
do
	local learn = button({ Size = UDim2.new(1, -4, 0, 40), LayoutOrder = carpUi.next(), Text = "Devenir charpentier", BackgroundColor3 = KEYCOLOR.L }, carpUi.List)
	learn.Activated:Connect(function() ask(carpUi, "craft") end)
	carpUi.onRefresh(function() learn.Visible = (state.Craft or { Level = 0 }).Level == 0 end)
end

-- Services de Luoyang : une même fenêtre simple pour chaque lieu
local cityUi = {}
do
	local function big(ui, text, color, run)
		local b = button({ Size = UDim2.new(1, -4, 0, 44), LayoutOrder = ui.next(), Text = "", BackgroundColor3 = color }, ui.List)
		b.Activated:Connect(run)
		ui.onRefresh(function()
			local t = text()
			b.Visible = t ~= nil
			b.Text = t or ""
		end)
		return b
	end
	local function panel(id, title)
		local ui = newPanel(title, 44)
		ui.Message.Position = UDim2.new(0, 18, 1, -10)
		cityUi[id] = ui
		return ui
	end

@@TOWN@@
	local screen = {
		make = make, label = label, button = button, round = round, stroke = stroke, fx = fx, gui = gui, player = player, INK = INK, PAPER = PAPER, RED = RED, OFF = OFF, GREEN = KEYCOLOR.L,
		ACTIONS = ACTIONS, keyed = keyed, big = big, ask = ask, panel = panel, state = function() return state end, send = function(...) actionEvent:FireServer(...) end,
		free = function() return not panelOpen and not placing end, setPanel = function(id) setPanel(id) end,
	}
	require(folder:WaitForChild("OmbresEcran"))(screen)
	require(folder:WaitForChild("LigneeEcran"))(screen)
	require(folder:WaitForChild("EveilEcran")).Panels(screen)
	screen.hud, screen.release = hud, release
	function screen.hit(key, start) -- une touche de suite, comme si on l'avait pressée
		if stunned() or not myRoot() then return false end
		faceNearest()
		showKey(key)
		actionEvent:FireServer("key", key, start)
		return true
	end
	require(folder:WaitForChild("ConfortEcran")).Panels(screen)
	require(folder:WaitForChild("VoieEcran"))(screen)
	require(folder:WaitForChild("QiEcran")).Panels(screen)
	local clinic = panel("clinic", "Clinique des Cent Herbes")
	clinic.note(44, function() return "« Montre-moi ça. Oui… oui. Tu vivras. »" end)
	big(clinic, function() return "Se faire soigner   (" .. Config.HealCost .. " or)" end, RED, function() ask(clinic, "care") end)

	local travel = panel("travel", "Relais de voyage")
	travel.note(44, function() return "Un relais visité une fois à pied reste ouvert pour toujours. Trajet : " .. Config.TravelCost .. " or." end)
	for i, relay in ipairs(Config.Relays) do
		local b = big(travel, function() return (state.Seen or {})[i] and relay.Name or (relay.Hidden and "???" or relay.Name) .. "   (pas encore visité)" end, OFF, function()
			if not (state.Seen or {})[i] then return end
			ask(travel, "travel", i)
		end)
		travel.onRefresh(function() b.BackgroundColor3 = (state.Seen or {})[i] and KEYCOLOR.L or OFF end)
	end

	local guard = panel("guard", "Poste de garde de Luoyang")
	guard.note(44, function()
		local prize = player:GetAttribute("Prime") or 0
		return prize > 0 and "« Ce visage… Je l'ai affiché ce matin. » Prime sur ta tête : " .. prize .. " or." or "« Rien contre toi. Garde ta lame au fourreau, et ça restera ainsi. »"
	end)
	big(guard, function()
		local prize = player:GetAttribute("Prime") or 0
		return prize > 0 and "Payer l'amende   (" .. math.max(10, prize) .. " or)\nTon affiche est déchirée tout de suite" or nil
	end, RED, function() ask(guard, "fine", "payer") end)
	big(guard, function() return (player:GetAttribute("Prime") or 0) > 0 and "Me rendre\nPeine de prison réduite de moitié" or nil end, OFF, function()
		ask(guard, "fine", "rendre")
		if (player:GetAttribute("Prison") or 0) > 0 then setPanel(nil) end
	end)
	player:GetAttributeChangedSignal("Prime"):Connect(function() if guard.Frame.Visible then guard.refresh() end end)

	local alliance = panel("alliance", "Bureau de l'Alliance murim")
	alliance.note(24, function() return "Réputation : " .. (state.Rep or 0) .. "   ·   " .. Config.FameName(state.Rep or 0) end)
	alliance.note(40, function()
		local m = state.Mission
		local info = m and Config.Missions[m.Id]
		return info and "En cours : " .. info.Text .. (info.Give and "" or "   " .. m.N .. " / " .. info.Need) or "Choisis une mission. Une seule à la fois."
	end)
	big(alliance, function() return state.Mission and "Rendre la mission" or nil end, RED, function() ask(alliance, "mission", "rendre") end)
	big(alliance, function() return state.Mission and "Abandonner" or nil end, OFF, function() ask(alliance, "mission", "laisser") end)
	for i, mission in ipairs(Config.Missions) do
		big(alliance, function()
			return not state.Mission and mission.Name .. "   (+" .. mission.Gold .. " or, +" .. mission.Rep .. " réputation)\n" .. mission.Text or nil
		end, OFF, function() ask(alliance, "mission", i) end)
	end
end

-- Menu admin
local adminUi = newPanel("Menu admin", 44)
adminUi.Message.Position = UDim2.new(0, 18, 1, -10)
adminUi.title("Débloquer")
for _, action in ipairs(Config.AdminActions) do
	local b = button({ Size = UDim2.new(1, -4, 0, 38), LayoutOrder = adminUi.next(), Text = action.Name, BackgroundColor3 = action.Confirm and RED or OFF }, adminUi.List)
	local sure = false
	b.Activated:Connect(function()
		if action.Confirm and not sure then
			sure = true
			b.Text = "Sûr ? Tout sera effacé. Clique encore."
			task.delay(3, function()
				sure = false
				b.Text = action.Name
			end)
			return
		end
		ask(adminUi, "admin", action.Id)
	end)
end
adminUi.title("Se téléporter")
local placeOptions = {}
for i, place in ipairs(Config.AdminPlaces) do placeOptions[i] = { Id = i, Text = place.Name } end
adminUi.choices(placeOptions, function() return nil end, function(i) task.spawn(ask, adminUi, "goto", i) end, 4)

local panels = { lab = lab, sect = hallUi, hq = hqUi, market = marketUi, admin = adminUi, carp = carpUi }
for id, ui in pairs(cityUi) do panels[id] = ui end
for _, id in ipairs(Config.ResOrder) do
	player:GetAttributeChangedSignal(id):Connect(function() if hqUi.Frame.Visible then hqUi.refresh() end end)
end

local current
-- En première personne la caméra bloque la souris à chaque image : on la relâche juste après elle
local function freeMouse()
	RunService:UnbindFromRenderStep("MurimSouris")
	if panelOpen then
		RunService:BindToRenderStep("MurimSouris", Enum.RenderPriority.Camera.Value + 1, function()
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
		end)
	end
end
setPanel = function(which)
	if current == which then which = nil end
	for id, ui in pairs(panels) do ui.Frame.Visible = id == which end
	current = which
	panelOpen = which ~= nil
	freeMouse()
	if which == "lab" then
		lab.Message.Text = ""
		loadSlot(slot)
		lab.refresh()
	elseif which == "sect" then
		hallUi.Message.Text = ""
		if state.Sect then
			sect = table.clone(state.Sect)
			sect.Ranks = table.clone(state.Sect.Ranks)
		end
		hallUi.refresh()
	elseif which then
		panels[which].Message.Text = ""
		panels[which].refresh()
	end
end
for _, ui in pairs(panels) do ui.Close.Activated:Connect(function() setPanel(nil) end) end
local function openAt(modelName, which)
	local prompt = arena:WaitForChild(modelName):WaitForChild("Table"):WaitForChild("ProximityPrompt")
	prompt.Triggered:Connect(function()
		if current ~= which then setPanel(which) end
		local folk = require(folder:WaitForChild("Habitants"))
		if folk.Greet and string.sub(modelName, 1, 4) == "Lieu" then folk.Greet(string.sub(modelName, 5)) end
	end)
end
lawBox.Activated:Connect(function()
	if (player:GetAttribute("Prison") or 0) <= 0 then return end
	local _, text = workshop:InvokeServer("fine", "payer")
	tell(text or "Réessaie.")
end)
feudBox.Activated:Connect(function()
	local top = feuds()[1]
	if not top then return end
	local _, text = workshop:InvokeServer("pardon", top.Id)
	tell(text or "Réessaie.")
end)
task.spawn(openAt, "Atelier", "lab")
task.spawn(openAt, "Autel", "sect")
task.spawn(openAt, "Marche", "market")
task.spawn(openAt, "Charpentier", "carp")
for place, which in pairs({
	LieuAuberge = "inn", LieuThe = "tea", LieuTailleur = "tailor", LieuArmurerie = "armoury", LieuApothicaire = "pharmacy", LieuBanque = "bank", LieuLibrairie = "library", LieuTrone = "throne", LieuClinique = "clinic", LieuForge = "forge", LieuRelais = "travel", LieuAlliance = "alliance", LieuSiege = "alliance", LieuGuilde = "market", LieuMenuisier = "carp", LieuGarde = "guard",
	Relais1 = "travel", Relais3 = "travel", Relais4 = "travel",
}) do task.spawn(openAt, place, which) end
for _, w in ipairs(Config.Workshops) do task.spawn(openAt, w.Kind .. w.Id, w.Kind == "Forge" and "forge" or "alchimie") end
-- Le temps restant des chantiers défile
task.spawn(function()
	while true do
		task.wait(1)
		if current == "hq" or current == "carp" or current == "library" then panels[current].refresh() end
	end
end)

-- Bannières du dojo : chacun y voit le blason de sa propre secte
local function drawBanners()
	local banners = arena:FindFirstChild("Bannieres")
	if not banners then return end
	for _, b in ipairs(banners:GetChildren()) do
		local surface = b:FindFirstChildOfClass("SurfaceGui")
		if surface then
			surface:ClearAllChildren()
			if state.Sect then
				b.Color = Config.Colors[state.Sect.Color].Color
				local box = make("Frame", { Position = UDim2.new(0.1, 0, 0.2, 0), Size = UDim2.new(0.8, 0, 0.5, 0), BackgroundTransparency = 1 }, surface)
				Config.DrawEmblem(box, state.Sect)
			else
				label({ Size = UDim2.new(1, 0, 1, 0), Text = "武", TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center }, surface)
			end
		end
	end
end

-- Repère visible de loin au-dessus de son QG
local beacon = make("Part", { Name = "RepereQG", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(1, 1, 1) }, nil)
local beaconGui = make("BillboardGui", { Size = UDim2.new(0, 160, 0, 24), AlwaysOnTop = true, LightInfluence = 0 }, beacon)
local beaconText = label({ Size = UDim2.new(1, 0, 1, 0), Text = "", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2 }, beaconGui)
local function placeBeacon()
	local land = state.Land
	beacon.Parent = land and Workspace or nil
	if land then beacon.Position = Vector3.new(land.X, land.Y + 50, land.Z) end
end

stateEvent.OnClientEvent:Connect(function(s)
	state = s
	s.At = os.clock()
	qiFill.BackgroundColor3 = Config.Colors[s.Color].Color
	drawTechs()
	if helpOn then showHelp(true) end
	drawBanners()
	placeBeacon()
	drawGoal()
	-- Ce que l'on a déjà pris disparaît de la salle secrète, pour soi seulement
	local secret = arena:FindFirstChild("Secret")
	for _, d in ipairs(secret and secret:GetChildren() or {}) do
		local gone = s.Relic and string.sub(d.Name, 1, 4) == "Lame" or s.Elixir and string.sub(d.Name, 1, 6) == "Elixir"
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = gone and 1 or 0
			for _, c in ipairs(d:GetChildren()) do if c:IsA("ProximityPrompt") or c:IsA("PointLight") then c.Enabled = not gone end end
		end
	end
	if current then panels[current].refresh() end
end)
task.spawn(function() workshop:InvokeServer("get") end)

------------------------------------------------------------------
-- Animation du corps, articulation par articulation
------------------------------------------------------------------
local posing = {} -- [Model] = technique en cours
local sitting = {} -- [Model] = 0 à 1
local holds = {} -- [Model] = garde ou escalade en cours
local relax, applyPose
do
local JOINT = {
	RS = "RightShoulder", RE = "RightElbow", RW = "RightWrist", LS = "LeftShoulder", LE = "LeftElbow", W = "Waist", N = "Neck",
	RH = "RightHip", RK = "RightKnee", LH = "LeftHip", LK = "LeftKnee", R = "Root",
}
local bodies = setmetatable({}, { __mode = "k" }) -- [Model] = articulations
local written = setmetatable({}, { __mode = "k" }) -- dernière valeur posée par nous

local function jointsOf(model)
	local found = bodies[model]
	if found and found.R and found.R.Parent then return found end
	found = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
			for id, name in pairs(JOINT) do
				if d.Name == name then found[id] = d end
			end
		end
	end
	bodies[model] = found
	return found
end
function relax(model)
	for _, joint in pairs(jointsOf(model)) do
		if written[joint] == joint.Transform then joint.Transform = CFrame.identity end
		written[joint] = nil
	end
end
local LEGS = { RH = true, RK = true, LH = true, LK = true, R = true }
function applyPose(model, pose, weight, lift, upper)
	for id, joint in pairs(jointsOf(model)) do
		local v = pose[id]
		if not v or upper and LEGS[id] then continue end
		-- Une pose peut ne donner que les premiers angles : les autres valent 0
		local goal = CFrame.Angles(math.rad(v[1] or 0), math.rad(v[2] or 0), math.rad(v[3] or 0))
		if id == "R" then goal = CFrame.new(v[4] or 0, (v[5] or 0) + (lift or 0), v[6] or 0) * goal end
		-- Si aucune animation n'a bougé l'articulation depuis nous, on repart de zéro
		local from = joint.Transform
		if written[joint] == from then from = CFrame.identity end
		joint.Transform = from:Lerp(goal, weight)
		written[joint] = joint.Transform
	end
end
end
RunService.Stepped:Connect(function(_, dt)
	for model, p in pairs(posing) do
		local t = os.clock() - p.Start
		if t >= p.Built.Length or not model.Parent then
			posing[model] = nil
			relax(model)
		else
			local pose, weight = Style.Sample(p.Built, t)
			-- Frapper en courant : le buste frappe, les jambes continuent
			local root = p.Built.Swing and model:FindFirstChild("HumanoidRootPart")
			local v = root and root.AssemblyLinearVelocity
			applyPose(model, pose, weight, nil, v and v.X * v.X + v.Z * v.Z > 16)
		end
	end
	-- Garde et escalade
	for model, h in pairs(holds) do
		if not model.Parent then
			holds[model] = nil
		else
			local climb = model:GetAttribute("Grimpe")
			local goal = (climb or model:GetAttribute("Garde")) and 1 or 0
			h.k += math.clamp(goal - h.k, -dt * 7, dt * 12)
			if climb then
				local root = model:FindFirstChild("HumanoidRootPart")
				h.y = root and h.y + (root.Position - (h.last or root.Position)).Magnitude or h.y
				h.last = root and root.Position
				h.Pose = Style.Climb(math.sin(h.y * 0.9))
			elseif goal == 1 then
				h.Pose, h.last = Style.Guards[model:GetAttribute("Geste") or "Poing"] or Style.Guards.Poing, nil
			end
			if h.k <= 0 and goal == 0 then
				holds[model] = nil
				relax(model)
			elseif h.Pose and not posing[model] then
				applyPose(model, h.Pose, h.k)
			end
		end
	end
	for model, k in pairs(sitting) do
		if not model.Parent then
			sitting[model] = nil
		else
			local beaten = model:GetAttribute("Genou")
			local goal = (beaten or model:GetAttribute("Medite")) and 1 or 0
			k += math.clamp(goal - k, -dt * 4, dt * 2.5)
			sitting[model] = k
			if k > 0 then
				-- Respiration lente, le corps flotte un peu
				local breath = math.sin(os.clock() * 1.6)
				if beaten then
					-- Vaincu : un genou à terre, il reprend son souffle
					applyPose(model, Style.Kneel, k, breath * 0.04)
				else
					local pose = table.clone(Style.Meditation)
					pose.W = { breath * 2.5, 0, 0 }
					applyPose(model, pose, k, 0.25 + breath * 0.15)
				end
			elseif goal == 0 then
				sitting[model] = nil
				relax(model)
			end
		end
	end
end)

local function meditation(model)
	local old = model:FindFirstChild("AuraMeditation", true)
	if old then old:Destroy() end
	local root = model:FindFirstChild("HumanoidRootPart")
	if not model:GetAttribute("Medite") or not root then return end
	sitting[model] = sitting[model] or 0
	local owner = Players:GetPlayerFromCharacter(model)
	local index = owner == player and state.Color or (owner and owner:GetAttribute("Couleur")) or 1
	local soul = Config.QiAttr[model:GetAttribute("Souffle") or ""] -- le Qi de la maison dont il porte l'art
	local color = soul and soul.Main or Config.Colors[index].Color
	local at = make("Attachment", { Name = "AuraMeditation", Position = Vector3.new(0, -2.4, 0) }, root)
	make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(color, soul and soul.Second or PAPER), LightEmission = 0.8,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(1.6, 2.6), Rate = 22, Speed = NumberRange.new(1.5, 3), SpreadAngle = Vector2.new(55, 55),
		Acceleration = Vector3.new(0, 1.5, 0), RotSpeed = NumberRange.new(-60, 60),
	}, at)
	make("PointLight", { Color = color, Range = 12, Brightness = 2 }, at)
	-- Cercles de Qi qui se resserrent
	task.spawn(function()
		while at.Parent and model:GetAttribute("Medite") do
			fx.ring(root.Position - Vector3.new(0, 2.7, 0), color, 9, 1.5, 1.8)
			if fx.breath then fx.breath(model, root) end
			task.wait(1.4)
		end
	end)
end

------------------------------------------------------------------
-- Effets
------------------------------------------------------------------
local fxFolder = make("Folder", { Name = "MurimEffets" }, Workspace)
local function fxPart(props)
	local base = {
		Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		Material = Enum.Material.Neon, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
	}
	for k, v in pairs(props) do base[k] = v end
	return make("Part", base, fxFolder)
end
local function fade(p, seconds, goal)
	goal = goal or {}
	goal.Transparency = 1
	TweenService:Create(p, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	Debris:AddItem(p, seconds + 0.05)
end

-- Croissant de lumière devant l'attaquant
local function arc(cf, radius, angle, color, thickness, seconds, tilt)
	local base = cf * CFrame.Angles(0, 0, tilt or 0)
	local n = math.clamp(math.floor(angle / 12), 4, 30)
	for i = 0, n - 1 do
		local f = (i + 0.5) / n
		local a = math.rad(-angle / 2 + angle * f)
		local width = thickness * (angle >= 360 and 1 or math.sin(f * math.pi) + 0.15)
		local seg = 2 * radius * math.sin(math.rad(angle / n) / 2) + 0.15
		local at = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -radius)
		local p = fxPart({ Size = Vector3.new(seg, 0.12, width), CFrame = at, Color = color, Transparency = 0.1 })
		fade(p, seconds, { CFrame = at * CFrame.new(0, 0, -1.2) })
	end
end

local function shake(power)
	local _, hum = myRoot()
	if not hum then return end
	task.spawn(function()
		for i = 1, 6 do
			local k = power * (1 - i / 7)
			hum.CameraOffset = Vector3.new((math.random() - 0.5) * k, (math.random() - 0.5) * k, 0)
			RunService.RenderStepped:Wait()
		end
		hum.CameraOffset = Vector3.zero
	end)
end

local STYLES = {
	hit = { Color = PAPER, Size = 26 }, tech = { Color = Color3.fromRGB(255, 200, 70), Size = 38 },
	parry = { Color = Color3.fromRGB(120, 220, 255), Size = 26 }, ["break"] = { Color = Color3.fromRGB(255, 90, 60), Size = 26 },
	info = { Color = Color3.fromRGB(200, 200, 215), Size = 22 }, block = { Color = Color3.fromRGB(235, 200, 110), Size = 24 }, gain = { Color = Color3.fromRGB(255, 215, 90), Size = 28 },
}
local function near(pos) return (pos - camera.CFrame.Position).Magnitude < 160 end

-- Un cercle au sol qui passe d'une taille à l'autre
fx.shake = shake
function fx.ring(pos, color, from, to, seconds)
	if not near(pos) then return end
	local p = fxPart({
		Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, from, from), Color = color, Transparency = 0.65,
		CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2),
	})
	fade(p, seconds, { Size = Vector3.new(0.12, to, to) })
end
function fx.pop(d)
	if not near(d.Pos) then return end
	local s = STYLES[d.Style] or STYLES.hit
	local holder = fxPart({ Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Position = d.Pos + Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1) })
	local bb = make("BillboardGui", { Size = UDim2.new(0, 240, 0, 50), AlwaysOnTop = true, StudsOffset = Vector3.new(0, 0, 0) }, holder)
	local l = label({
		Size = UDim2.new(1, 0, 1, 0), Text = d.Text, TextColor3 = s.Color, TextSize = s.Size, Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0, TextStrokeColor3 = INK,
	}, bb)
	TweenService:Create(bb, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(holder, 1)
end
function fx.slash(d)
	if d.Model and posing[d.Model] and not posing[d.Model].Built.Swing then posing[d.Model].Start = math.min(posing[d.Model].Start, os.clock() - posing[d.Model].Built.Length) end -- un coup normal coupe la fin du geste
	if not near(d.CF.Position) then return end
	arc(d.CF, d.Range * 0.7, d.Angle, PAPER, d.Heavy and 1.6 or 0.9, d.Heavy and 0.28 or 0.18, d.Heavy and 0.7 or math.random() - 0.5)
end
function fx.spark(d)
	if not near(d.Pos) then return end
	local anchor = fxPart({ Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Position = d.Pos })
	make("Sound", { SoundId = "rbxasset://sounds/unsheath.wav", Volume = d.Perfect and 1 or 0.5, PlaybackSpeed = d.Perfect and 1.5 or 2.2, PlayOnRemove = true }, anchor)
	Debris:AddItem(anchor, 0.05)
	if d.Perfect then
		local flash = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.5, 1.5, 1.5), Position = d.Pos, Color = Color3.fromRGB(150, 225, 255), Transparency = 0.2 })
		fade(flash, 0.3, { Size = Vector3.new(11, 11, 11) })
	end
	for _ = 1, 8 do
		local dir = Vector3.new(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5) * 7
		local p = fxPart({ Size = Vector3.new(0.12, 0.12, 0.8), CFrame = CFrame.lookAt(d.Pos, d.Pos + dir), Color = Color3.fromRGB(255, 225, 140) })
		fade(p, 0.3, { Position = d.Pos + dir })
	end
end
function fx.impact(d)
	local color = d.Color or PAPER
	local p = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), Position = d.Pos, Color = color, Transparency = 0.3 })
	fade(p, 0.22, { Size = Vector3.new(6, 6, 6) })
	local mine = player.Character ~= nil and (d.By == player.Character or d.On == player.Character)
	if mine then shake(d.Color and 0.9 or 0.35) end
	if mine and d.Final then
		-- Coup final : la caméra se resserre un instant
		camera.FieldOfView = 48
		TweenService:Create(camera, TweenInfo.new(0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { FieldOfView = 70 }):Play()
	end
end
function fx.warn(d)
	local head = d.Model and d.Model:FindFirstChild("Head")
	if not head then return end
	local bb = make("BillboardGui", { Size = UDim2.new(0, 60, 0, 60), StudsOffset = Vector3.new(0, 2.6, 0), AlwaysOnTop = true }, head)
	label({ Size = UDim2.new(1, 0, 1, 0), Text = "!", TextColor3 = d.Light and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(255, 60, 40), TextSize = d.Light and 30 or 50, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0 }, bb)
	Debris:AddItem(bb, d.Time)
end
function fx.cast(d)
	local root = d.Model and d.Model:FindFirstChild("HumanoidRootPart")
	if not root or not near(root.Position) then return end
	if d.Seed then posing[d.Model] = { Start = os.clock(), Built = Style.Build(d.Seed, d.Time, d.Hits or 1, d.Model:GetAttribute("Geste")) } end
	-- Nom de la technique, façon case de manhwa
	local bb = make("BillboardGui", { Size = UDim2.new(0, 460, 0, 60), StudsOffset = Vector3.new(0, 5.5, 0), AlwaysOnTop = true }, root)
	local l = label({
		Size = UDim2.new(1, 0, 1, 0), Text = d.Name, TextSize = d.Full and 42 or 34, Font = Enum.Font.GothamBlack, TextColor3 = d.Color,
		TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0, TextStrokeColor3 = INK,
	}, bb)
	l.Rotation = -4
	Debris:AddItem(bb, d.Time + 1.1)
	for i = 1, d.Full and 3 or 1 do
		local ring = fxPart({
			Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.15, 11 + i * 4, 11 + i * 4), Color = d.Color, Transparency = 0.55,
			CFrame = CFrame.new(root.Position - Vector3.new(0, 2.7, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		})
		fade(ring, d.Time + 0.15, { Size = Vector3.new(0.15, 2, 2) })
	end
	local light = make("PointLight", { Color = d.Color, Brightness = 5, Range = 18 }, root)
	Debris:AddItem(light, d.Time + 0.3)
end
-- Formes d'aura. cf : position et direction, r : portée, a : ouverture, f : signature du style
local shapes = {}
shapes[1] = function(cf, r, a, c1, c2, f, full) -- croissants
	for i = 1, full and 4 or 2 do
		arc(cf * CFrame.new(0, (i - 1) * 0.35, 0), r * (0.5 + 0.22 * math.min(i, 3)), a, i % 2 == 0 and c2 or c1, (2.6 / i + 0.4) * f.Size, 0.3 + i * 0.05, f.Tilt * (i % 2 == 0 and -1 or 1))
	end
end
-- Envoie des morceaux en éventail devant le lanceur
local function fan(cf, a, n, build)
	for i = 0, n - 1 do
		local spread = n == 1 and 0 or (i / (n - 1) - 0.5) * math.min(a, 330)
		build(cf * CFrame.Angles(0, math.rad(spread), 0), i, n)
	end
end
shapes[2] = function(cf, r, a, c1, c2, f, full) -- pétales
	fan(cf, a, f.Count * (full and 3 or 2), function(dir, i)
		local start = dir * CFrame.new(0, f.Lift - 0.6 + (i % 3) * 0.7, -1.5)
		local p = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.7, 0.7, 0.7) * f.Size, CFrame = start, Color = i % 2 == 0 and c1 or c2 })
		fade(p, 0.45 + (i % 4) * 0.07, { CFrame = start * CFrame.new(f.Twist * 3, math.sin(i) * 1.5, -r * 0.85), Size = Vector3.new(0.15, 0.15, 0.15) })
	end)
end
shapes[3] = function(cf, r, a, c1, c2, f, full) -- lances
	fan(cf, a * 0.8, math.ceil(f.Count * (full and 0.9 or 0.6)), function(dir, i)
		local start = dir * CFrame.new(0, f.Lift * 0.5 + (i % 2) * 0.6, -2)
		local p = fxPart({ Size = Vector3.new(0.25, 0.25, 2.5 + 2 * f.Size), CFrame = start, Color = i % 2 == 0 and c1 or c2 })
		fade(p, 0.32, { CFrame = start * CFrame.new(0, 0, -r * 0.85), Size = Vector3.new(0.08, 0.08, 6 * f.Size) })
	end)
end
shapes[4] = function(cf, r, _, c1, c2, f, full) -- spirale
	local n = full and 34 or 22
	for i = 0, n - 1 do
		local k = i / n
		local turn = k * math.pi * (3 + f.Size * 2) * (f.Twist < 0 and -1 or 1)
		local w = 0.6 + k * 2.2 * f.Size
		local at = cf * CFrame.new(math.cos(turn) * w, math.sin(turn) * w, -1 - k * r)
		local p = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9) * f.Size, CFrame = at, Color = i % 3 == 0 and c2 or c1, Transparency = 0.1 })
		fade(p, 0.22 + k * 0.35, { Size = Vector3.new(0.1, 0.1, 0.1) })
	end
end
shapes[5] = function(cf, r, a, c1, c2, f, full) -- lotus qui s'ouvre
	local center = a >= 360 and cf * CFrame.new(0, -2.4, 0) or cf * CFrame.new(0, -2.4, -r * 0.6)
	for ring = 1, full and 3 or 2 do
		local n = f.Count + ring * 2
		for i = 0, n - 1 do
			local base = center * CFrame.Angles(0, i / n * math.pi * 2 + ring * 0.3, 0)
			local p = fxPart({ Size = Vector3.new(0.9 * f.Size, 0.12, 2.4), CFrame = base * CFrame.Angles(1.3, 0, 0) * CFrame.new(0, 0, -1), Color = ring % 2 == 0 and c2 or c1 })
			fade(p, 0.5 + ring * 0.08, { CFrame = base * CFrame.Angles(0.75 - ring * 0.22, 0, 0) * CFrame.new(0, 0, -r * 0.18 * ring - 1) })
		end
	end
end
shapes[6] = function(cf, r, a, c1, c2, f, full) -- griffes
	for i = -1, full and 2 or 1 do
		arc(cf * CFrame.new(0, 0, i * 0.9) * CFrame.Angles(0, 0, 0.6 + f.Tilt * 0.4), r * 0.7, math.min(a, 150), i == 0 and c2 or c1, 0.75 * f.Size, 0.32, i * 0.12)
	end
end
shapes[7] = function(cf, r, a, c1, c2, f, full) -- foudre
	fan(cf, a * 0.7, math.ceil(f.Count * (full and 0.7 or 0.45)), function(dir, i)
		local from = (dir * CFrame.new(0, f.Lift * 0.6, -1)).Position
		for k = 1, 5 do
			local to = (dir * CFrame.new((math.random() - 0.5) * 2.6 * f.Size, f.Lift * 0.6 + (math.random() - 0.5) * 2, -1 - r * 0.85 * k / 5)).Position
			local p = fxPart({ Size = Vector3.new(0.22, 0.22, (to - from).Magnitude + 0.1), CFrame = CFrame.lookAt((from + to) / 2, to), Color = (i + k) % 2 == 0 and c2 or c1 })
			fade(p, 0.16 + k * 0.05)
			from = to
		end
	end)
end
shapes[8] = function(cf, r, a, c1, c2, f, full) -- anneaux
	for i = 1, full and 5 or 3 do
		local at = a >= 360 and cf * CFrame.new(0, (i - 2) * 1.4, 0) or cf * CFrame.new(0, 0, -r * 0.24 * i) * CFrame.Angles(math.pi / 2 + f.Tilt * 0.4, 0, 0)
		arc(at, a >= 360 and r * 0.75 or 1.2 + i * 0.6 * f.Size, 360, i % 2 == 0 and c2 or c1, 0.35, 0.25 + i * 0.07, 0)
	end
end

function fx.tech(d)
	if not near(d.CF.Position) then return end
	local f = Style.Build(d.Seed, 0.4, 1).Fx
	local h, s, v = d.Color:ToHSV()
	local second = d.Qi and Config.QiAttr[d.Qi].Second or Color3.fromHSV((h + f.Hue) % 1, s * 0.45, math.min(1, v + 0.15))
	-- Les coups d'une même technique alternent leur inclinaison
	local cf = d.Index % 2 == 0 and d.CF * CFrame.Angles(0, 0, -f.Twist * 0.7) or d.CF
	shapes[d.Shape](cf, d.Range, d.Angle, d.Color, second, f, d.Full)
	if d.Principle == "Lourd" then
		fx.ring((d.CF * CFrame.new(0, -2.6, -d.Range * 0.6)).Position, d.Color, 4, 20, 0.4)
	end
end
function fx.found(d)
	tell(d.Master .. " fonde la secte « " .. d.Sect.Name .. " »")
	for i = 1, 5 do
		task.delay(i * 0.25, fx.ring, Config.RingCenter + Vector3.new(0, 0.4, 0), Config.Colors[d.Sect.Color].Color, 6, 56, 1.1)
	end
end
-- Le film de la naissance. Le serveur nous garde à l'abri jusqu'à « woke ».
function fx.birth(d)
	setPanel(nil)
	task.spawn(function()
		local fine, why = pcall(function()
			require(folder:WaitForChild("Naissance")).Play({
				gui = gui, applyPose = applyPose, body = state.Town and state.Town.Constitution,
				busy = function(on)
					placing = on
					game:GetService("ProximityPromptService").Enabled = not on
				end,
			}, d, function() actionEvent:FireServer("woke") end)
		end)
		if not fine then
			warn("[Murim]", why)
			gui.Enabled = true
			placing = false
			game:GetService("ProximityPromptService").Enabled = true
			camera.CameraType = Enum.CameraType.Custom
			actionEvent:FireServer("woke")
		end
	end)
end
-- Un charpentier propose ses services
function fx.offer(d)
	local old = gui:FindFirstChild("Contrat")
	if old then old:Destroy() end
	local box = make("Frame", { Name = "Contrat", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.new(0, 300, 0, 170), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 20 }, gui)
	round(box, 8)
	stroke(box, KEYCOLOR.P, 3)
	label({ Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 22), Text = "Contrat de charpentier", TextSize = 17, TextColor3 = Color3.fromRGB(255, 190, 120), ZIndex = 21 }, box)
	label({ Position = UDim2.new(0, 14, 0, 36), Size = UDim2.new(1, -28, 0, 72), Text = d.Who .. " propose de construire : " .. d.What .. ".\nPrix total : " .. d.Cost .. ".", TextSize = 14, Font = Enum.Font.GothamMedium, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 21 }, box)
	local function answer(yes)
		box:Destroy()
		local ok, _, text = pcall(function() return workshop:InvokeServer("accept", yes) end)
		tell(ok and text or "Le serveur n'a pas répondu.")
	end
	local yes = button({ Position = UDim2.new(0, 14, 1, -46), Size = UDim2.new(0.5, -20, 0, 36), Text = "Signer (V)", BackgroundColor3 = RED, ZIndex = 21 }, box)
	local no = button({ Position = UDim2.new(0.5, 6, 1, -46), Size = UDim2.new(0.5, -20, 0, 36), Text = "Refuser (N)", ZIndex = 21 }, box)
	yes.Activated:Connect(function() answer(true) end)
	no.Activated:Connect(function() answer(false) end)
	local keys
	keys = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.V then answer(true) elseif input.KeyCode == Enum.KeyCode.N then answer(false) end
	end)
	box.Destroying:Once(function() keys:Disconnect() end)
	Debris:AddItem(box, 25)
end
function fx.built(d)
	for i = 1, 4 do task.delay(i * 0.18, fx.ring, d.Pos - Vector3.new(0, 2.7, 0), d.Color, 4, 45, 0.9) end
end
function fx.shield(d)
	if not d.Model or not d.Model.Parent then return end
	local h = make("Highlight", { FillColor = d.Color, FillTransparency = 0.6, OutlineColor = d.Color, Adornee = d.Model }, fxFolder)
	Debris:AddItem(h, d.Time)
end
function fx.push(v)
	slide(v, 0.18)
end
function fx.dash(d)
	local root = myRoot()
	if root then slide(root.CFrame.LookVector * d.Speed, d.Time) end
end
fx.tell = tell
function fx.folk(list)
	local folk = require(folder:WaitForChild("Habitants"))
	if folk.Tell then folk.Tell(list) else for _, d in ipairs(list) do folk.Status[d.I] = d end end
end
function fx.leap(d) -- pas léger d'un garde
	for _, pos in ipairs({ d.From, d.To }) do if near(pos) then fx.ring(pos - Vector3.new(0, 2.4, 0), PAPER, 1, 9, 0.35) end end
end
require(folder:WaitForChild("QiEcran")).Effects({ fx = fx, make = make, near = near, fxPart = fxPart, fade = fade, arc = arc, fxFolder = fxFolder, player = player })
require(folder:WaitForChild("Duel")).Start({
	fx = fx, make = make, near = near, fxPart = fxPart, fade = fade, player = player, posing = posing, relax = relax, applyPose = applyPose, gui = gui,
	fighters = fighters, myRoot = myRoot, ringed = ringed, tell = tell, face = faceNearest,
	busy = function(model) return holds[model] ~= nil or (sitting[model] or 0) > 0 end, closed = function() return panelOpen or placing ~= nil and placing ~= false end,
}, duel)
require(folder:WaitForChild("EveilEcran")).Effects({
	fx = fx, make = make, near = near, fxPart = fxPart, fade = fade, fxFolder = fxFolder, player = player, posing = posing, relax = relax, applyPose = applyPose, fighters = fighters, myRoot = myRoot,
	state = function() return state end, send = function(...) actionEvent:FireServer(...) end, closed = function() return panelOpen or placing ~= nil and placing ~= false end,
})
-- Le Qi arrive en privé. Posé ici, l'attribut reste sur cet écran : ni le serveur ni les autres ne le voient.
function fx.qi(q, max)
	player:SetAttribute("Qi", q)
	player:SetAttribute("QiMax", max)
end
fxEvent.OnClientEvent:Connect(function(kind, ...)
	local f = fx[kind]
	if f then f(...) end
end)

-- Contour noir des combattants, style manhwa
local function outline(model)
	if not model or model:FindFirstChild("ContourMurim") then return end
	local h = make("Highlight", {
		Name = "ContourMurim", FillTransparency = 1, OutlineColor = INK, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.Occluded,
	}, model)
	-- Doré : en garde. Rouge : étourdi.
	local function update()
		local dazed = (model:GetAttribute("Etourdi") or 0) - Workspace:GetServerTimeNow()
		if dazed > 0.2 then
			h.FillColor, h.FillTransparency, h.OutlineColor = Color3.fromRGB(255, 60, 50), 0.6, INK
			task.delay(dazed + 0.05, function() if h.Parent then update() end end)
		elseif model:GetAttribute("Garde") then
			h.FillColor, h.FillTransparency, h.OutlineColor = KEYCOLOR.P, 0.75, KEYCOLOR.P
		else
			h.FillTransparency, h.OutlineColor = 1, INK
		end
	end
	model:GetAttributeChangedSignal("Etourdi"):Connect(update)
	model:GetAttributeChangedSignal("Garde"):Connect(update)
	local function hold() holds[model] = holds[model] or { k = 0, y = 0 } end
	model:GetAttributeChangedSignal("Garde"):Connect(hold)
	model:GetAttributeChangedSignal("Grimpe"):Connect(hold)
	model:GetAttributeChangedSignal("Medite"):Connect(function() meditation(model) end)
	model:GetAttributeChangedSignal("Genou"):Connect(function() sitting[model] = sitting[model] or 0 end)
end
for _, m in ipairs(fighters:GetChildren()) do outline(m) end
fighters.ChildAdded:Connect(outline)
local function watch(p)
	p.CharacterAdded:Connect(outline)
	if p.Character then outline(p.Character) end
end
Players.PlayerAdded:Connect(watch)
for _, p in ipairs(Players:GetPlayers()) do watch(p) end

RunService.Heartbeat:Connect(function()
	local _, hum = myRoot()
	local hp = hum and hum.Health / math.max(1, hum.MaxHealth) or 0
	hpFill.Size = UDim2.new(hp, 0, 1, 0)
	hpText.Text = hum and "Vie " .. math.ceil(hum.Health / (state.Veil or 1)) .. " / " .. math.floor(hum.MaxHealth / (state.Veil or 1) + 0.5) or "Vie 0"
	local qi = player:GetAttribute("Qi") or 0
	qiFill.Size = UDim2.new(math.min(1, qi / (player:GetAttribute("QiMax") or Config.MaxQi)), 0, 1, 0)
	qiText.Text = "Qi " .. qi
	staminaFill.Size = UDim2.new(math.min(1, (player:GetAttribute("Endurance") or 100) / (player:GetAttribute("EnduranceMax") or 100)), 0, 1, 0)
	weaponText.Text = Config.Weapons[state.Weapon].Name .. (state.Relic and state.Weapon == "Epee" and " (" .. Config.Relic.Name .. ")" or "")
		.. (player:GetAttribute("Medite") and "   ·   Tu médites" or "")
	local t = Workspace:GetServerTimeNow()
	for _, c in ipairs(cooldowns) do
		c.Frame.Size = UDim2.new(math.clamp((c.Ready - t) / c.Time, 0, 1), 0, 1, 0)
	end
	if comboCount > 0 and os.clock() - comboLast > Config.ComboWindow then
		comboCount = 0
		for _, c in ipairs(comboRow:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
	end
end)

------------------------------------------------------------------
-- Voyager : nom des lieux et pas légers
------------------------------------------------------------------
local placeName = label({
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 240), Size = UDim2.new(0.8, 0, 0, 50), Text = "", TextSize = 40, Font = Enum.Font.GothamBlack,
	TextXAlignment = Enum.TextXAlignment.Center, TextStrokeColor3 = INK, TextTransparency = 1, TextStrokeTransparency = 1,
}, gui)
local placeSub = label({
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 290), Size = UDim2.new(0.8, 0, 0, 24), Text = "", TextSize = 17,
	TextXAlignment = Enum.TextXAlignment.Center, TextStrokeColor3 = INK, TextTransparency = 1, TextStrokeTransparency = 1,
}, gui)
local function announce(name, sub)
	placeName.Text, placeSub.Text = name, sub
	for _, l in ipairs({ placeName, placeSub }) do
		l.TextTransparency, l.TextStrokeTransparency = 0, 0.1
		TweenService:Create(l, TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 1.8), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end
end
fx.announce = announce
local function whereAmI(pos)
	local hqs = arena:FindFirstChild("Sieges")
	for _, hq in ipairs(hqs and hqs:GetChildren() or {}) do
		local x, z = hq:GetAttribute("X"), hq:GetAttribute("Z")
		if x and z and Vector3.new(pos.X - x, 0, pos.Z - z).Magnitude < 75 then return hq:GetAttribute("Secte") or "Secte", "Territoire de secte" end
	end
	for _, place in ipairs(Config.Places) do
		if Vector3.new(pos.X - place.X, 0, pos.Z - place.Z).Magnitude < place.R then return place.Name, place.Sub end
	end
	return nil, nil
end
task.spawn(function()
	local last
	while true do
		task.wait(0.4)
		local root = myRoot()
		if root then
			local name, sub = whereAmI(root.Position)
			if name and name ~= last then announce(name, sub) end
			last = name or last
			if beacon.Parent then
				local d = (beacon.Position - root.Position).Magnitude
				beaconText.Text = "QG · " .. math.floor(d) .. " m"
				beaconGui.Enabled = d > 110
			end
		end
	end
end)

-- Pas léger (qinggong) : tant que la touche est tenue. Plus on a de Qi, plus on file.
do
	local lastHealth, calm, asked, jumps = 0, 0, 0, {}
	RunService.Heartbeat:Connect(function(dt)
		local root, hum = myRoot()
		if not root then return end
		if hum.Health < lastHealth then calm = 0 end
		lastHealth = hum.Health
		calm += dt
		local model = player.Character
		local on = model:GetAttribute("Leger") == true
		local wish = wantLight and calm > 1.5 and hum.MoveDirection.Magnitude > 0.1 and not panelOpen and not placing and not guardHeld
		if wish ~= on and os.clock() > asked then
			asked = os.clock() + 0.25
			actionEvent:FireServer("light", wish)
		end
		local fast = wish and on
		local speedMult = state.Speed or 1 -- reçu en privé : un attribut public trahirait le royaume
		local goal = (fast and Config.LightSpeed(player:GetAttribute("Qi") or 0, player:GetAttribute("QiMax") or Config.MaxQi) or Config.WalkSpeed) * speedMult
		if fast then goal *= state.Rush or 1 end
		if os.clock() < (duel.Until or 0) then goal *= Config.SwingSpeed end -- on frappe sans s'arrêter
		if (model:GetAttribute("Ralenti") or 0) > Workspace:GetServerTimeNow() then goal *= 0.55 end
		if math.abs(hum.WalkSpeed - goal) > 0.05 then hum.WalkSpeed = goal > hum.WalkSpeed and math.min(goal, hum.WalkSpeed + dt * 45) or math.max(goal, hum.WalkSpeed - dt * 90) end
		-- Des bonds plus longs aussi
		local base = jumps[hum]
		if not base then
			jumps = { [hum] = { hum.JumpPower, hum.JumpHeight } }
			base = jumps[hum]
		end
		local boost = fast and (player:GetAttribute("Qi") or 0) > 0
		local high = state.Jump or 1 -- le royaume donne la hauteur ; la puissance en est la racine
		hum.JumpPower, hum.JumpHeight = base[1] * (boost and 1.3 or 1) * math.sqrt(high), base[2] * (boost and 1.65 or 1) * high
	end)
	-- Tout le monde voit le souffle sous les pieds, et la course bras en arrière
	local nextPuff, leaning = 0, {}
	RunService.Stepped:Connect(function()
		local puff = os.clock() > nextPuff
		if puff then nextPuff = os.clock() + 0.28 end
		for _, other in ipairs(Players:GetPlayers()) do
			local model = other.Character
			local body = model and model:FindFirstChild("HumanoidRootPart")
			if body and model:GetAttribute("Leger") and body.AssemblyLinearVelocity.Magnitude > 18 and near(body.Position) then
				leaning[model] = true
				if not posing[model] then applyPose(model, { W = { -16 }, N = { 14 }, RS = { -46, 0, 14 }, RE = { 14 }, LS = { -46, 0, -14 }, LE = { 14 } }, 0.85) end
				if puff then fx.ring(body.Position - Vector3.new(0, 2.7, 0), Config.Colors[other:GetAttribute("Couleur") or 1].Color, 0.6, 3.6, 0.35) end
			elseif model and leaning[model] then
				leaning[model] = nil
				relax(model)
			end
		end
	end)
	-- Ranger son arme : à la hanche ou derrière l'épaule. Dégainer : un éclair.
	local stance, moves = {}, {}
	RunService.Stepped:Connect(function()
		for _, other in ipairs(Players:GetPlayers()) do
			local model = other.Character
			if model then
				local kind = model:GetAttribute("Range") or false
				if stance[model] ~= nil and stance[model] ~= kind then
					moves[model] = { At = os.clock(), Kind = kind or stance[model], Time = kind and 0.75 or 0.22 }
					local head = model:FindFirstChild("Head")
					if head then
						local s = make("Sound", { SoundId = "rbxasset://sounds/unsheath.wav", PlaybackSpeed = kind and 0.8 or 1.25, Volume = 0.35, RollOffMaxDistance = 60 }, head)
						s:Play()
						Debris:AddItem(s, 3)
					end
				end
				stance[model] = kind
			end
		end
		for model, move in pairs(moves) do
			local u = (os.clock() - move.At) / move.Time
			if u >= 1 or not model.Parent or posing[model] or model:GetAttribute("Forge") then
				moves[model] = nil
				if model.Parent and not posing[model] then relax(model) end
			else
				local k = math.sin(math.pi * u)
				applyPose(model, move.Kind == "Dos" and { RS = { 172, 0, -14 }, RE = { 96 }, W = { 4, 14 }, N = { -6, -10 } }
					or { RS = { 46, 0, -64 }, RE = { 62 }, LS = { 14, 0, -10 }, LE = { 58 }, W = { -4, 22 }, N = { -14, 20 } }, k)
			end
		end
		for model in pairs(stance) do if not model.Parent then stance[model] = nil end end
	end)
	-- En première personne, Roblox cache tout le corps : on garde l'arme et l'avant-bras
	RunService:BindToRenderStep("MurimArme", Enum.RenderPriority.Camera.Value + 2, function()
		local model = player.Character
		local head = model and model:FindFirstChild("Head")
		if not head or (camera.CFrame.Position - head.Position).Magnitude > 1.6 then return end
		local arm = not model:GetAttribute("Range") and model:FindFirstChild("ArmeMurim") or nil
		for _, q in ipairs(arm and arm:GetChildren() or {}) do if q:IsA("BasePart") then q.LocalTransparencyModifier = 0 end end
		for _, n in ipairs({ "RightHand", "RightLowerArm" }) do
			local q = arm and model:FindFirstChild(n)
			if q then q.LocalTransparencyModifier = 0 end
		end
	end)
@@SMITHY@@
@@WORLD@@
end

------------------------------------------------------------------
-- Saut mural : en l'air contre un mur, un appui sur Espace. Escalade : garder Espace appuyé, puis avancer pour monter
------------------------------------------------------------------
do
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	local UP = Vector3.new(0, 1, 0)
	local climbing, vaulting = false, false
	local normal = Vector3.new(0, 0, 1)
	local startedAt, endedAt, lastJump, airSince = 0, 0, 0, nil
	local leaps, flight = 0, nil -- sauts faits depuis le sol, saut en cours
	local pressedAt, wish, leapAt = 0, nil, 0 -- dernier appui sur Espace, appui arrivé juste avant le mur, dernier rebond

	local function cast(from, dir) return Workspace:Raycast(from, dir, params) end
	local function steep(hit) return hit ~= nil and math.abs(hit.Normal.Y) < 0.6 end
	local function level(v) return Vector3.new(v.X, 0, v.Z) end

	local function stop(push)
		if not climbing then return end
		climbing, vaulting = false, false
		endedAt = os.clock()
		actionEvent:FireServer("climb", false)
		local root, hum = myRoot()
		if not root then return end
		hum.PlatformStand = false
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
		root.AssemblyLinearVelocity = push or Vector3.zero
	end

	local function barred() return panelOpen or placing or stunned() or player:GetAttribute("Medite") or (player:GetAttribute("Prison") or 0) > 0 or player.Character ~= nil and player.Character:GetAttribute("Vol") == "Epee" end
	local function ignore()
		local ignored = { fighters }
		for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignored, p.Character) end end
		params.FilterDescendantsInstances = ignored
	end
	local function start()
		local root, hum = myRoot()
		if not root or barred() or (player:GetAttribute("Endurance") or 0) < 5 then return end
		ignore()
		local hit = cast(root.Position, root.CFrame.LookVector * 3.4)
		if not steep(hit) or level(hit.Normal).Magnitude < 0.1 then return end
		normal = level(hit.Normal).Unit
		climbing, startedAt = true, os.clock()
		if flight then
			flight.Push:Destroy()
			flight = nil
		end
		hum.PlatformStand = true
		actionEvent:FireServer("climb", true)
	end

	-- Passe par-dessus un rebord, en deux temps : dehors et en haut, puis dessus
	local function vault(points)
		vaulting = true
		task.spawn(function()
			for _, goal in ipairs(points) do
				local root = myRoot()
				if not root or not climbing then break end
				local from = root.Position
				local seconds = math.clamp((goal - from).Magnitude / 26, 0.1, 0.7)
				local t = 0
				while t < seconds and climbing do
					t += RunService.PreSimulation:Wait()
					root = myRoot()
					if not root then break end
					local pos = from:Lerp(goal, math.min(1, t / seconds))
					root.CFrame = CFrame.lookAt(pos, pos - normal)
					root.AssemblyLinearVelocity = Vector3.zero
				end
			end
			stop(-normal * 4)
		end)
	end

	-- Cherche où prendre pied au sommet
	local function overTop(pos)
		local down = cast(pos - normal * 2.6 + UP * 4, UP * -8)
		if down and down.Normal.Y > 0.5 and not cast(down.Position + UP * 0.3, UP * 4.6) then
			local top = down.Position + UP * 3.1
			vault({ Vector3.new(pos.X, math.max(pos.Y, top.Y), pos.Z), top })
			return true
		end
		return false
	end
	-- Un toit dépasse : on cherche son bord en s'écartant du mur
	local function aroundEave(pos)
		for out = 2, 14 do
			local q = pos + normal * out
			if cast(pos, normal * (out + 1)) then return false end
			if not cast(q, UP * 16) then
				local down = cast(q - normal * 2 + UP * 16, UP * -18)
				if down and down.Position.Y > pos.Y and down.Normal.Y > 0.5 then
					local top = down.Position + UP * 3.1
					local side = pos + normal * (out + 0.8)
					vault({ side, Vector3.new(side.X, top.Y, side.Z), top })
					return true
				end
			end
		end
		return false
	end

	-- Le mur que l'on touche, de face, de côté ou de dos : le plus proche
	local function touched(reach)
		local root, hum = myRoot()
		if not root then return nil end
		ignore()
		local best
		local look, side = level(root.CFrame.LookVector), level(root.CFrame.RightVector)
		for _, dir in ipairs({ level(hum.MoveDirection), level(root.AssemblyLinearVelocity), look, side, -side, -look, look + side, look - side }) do
			if dir.Magnitude > 0.1 then
				local hit = cast(root.Position, dir.Unit * reach)
				if steep(hit) and level(hit.Normal).Magnitude > 0.1 and (not best or hit.Distance < best.Distance) then best = hit end
			end
		end
		return best and level(best.Normal).Unit
	end
	-- Le rebond : tout de suite, vers là où l'on se dirige, sinon vers là où l'on regarde
	local function leap(from)
		local root, hum = myRoot()
		if not root then return end
		local body = player:GetAttribute("Corps") or 0
		wish = nil
		if leaps >= Config.Leaps(body) or (player:GetAttribute("Endurance") or 0) < Config.LeapCost then
			if os.clock() - leapAt > 0.25 then tell(leaps >= Config.Leaps(body) and "Plus de saut : touche le sol pour te reposer" or "Plus d'endurance") end
			leapAt = os.clock()
			stop(normal * 34 + UP * 38)
			return
		end
		leaps += 1
		normal = from
		local look, power = camera.CFrame.LookVector, math.sqrt(state.Jump or 1)
		local dir = Config.WallLeap(from, hum.MoveDirection, look)
		local speed = Config.LeapSpeed(body) * power
		actionEvent:FireServer("leap")
		stop()
		leapAt, endedAt = os.clock(), os.clock()
		if flight then flight.Push:Destroy() end
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
		root.CFrame = CFrame.lookAt(root.Position, root.Position + dir)
		root.AssemblyLinearVelocity = dir * speed + UP * (46 + body * 0.6 + math.clamp(look.Y, 0, 0.8) * 14) * power -- lever les yeux fait monter plus haut
		flight = { Dir = dir, Speed = speed, Start = os.clock(), Push = slide(dir * speed, 0.45) }
		fx.ring(root.Position, Config.Colors[state.Color].Color, 2, 9, 0.35)
	end
	-- Un appui sur Espace. Au sol, c'est un saut normal ; un peu trop tôt avant le mur, il compte quand même à l'impact.
	local function tap()
		local t = os.clock()
		pressedAt = t
		if vaulting or barred() then return end
		if climbing then
			leap(normal)
		elseif airSince and t - leapAt > 0.12 then
			local wall = touched(3.4)
			if wall then leap(wall) else wish = t end
		end
	end

	RunService.PreSimulation:Connect(function(dt)
		local root, hum = myRoot()
		if not root then flight = nil end
		if flight and root then
			local age = os.clock() - flight.Start
			if age > 0.45 or age > 0.15 and hum.FloorMaterial ~= Enum.Material.Air or age > 0.1 and steep(cast(root.Position, flight.Dir * 2.6)) then
				flight.Push:Destroy() -- sol ou mur d'en face : plus rien ne pousse, prêt à rebondir
				flight = nil
			elseif hum.MoveDirection.Magnitude > 0.1 then
				-- On garde la main sur sa trajectoire
				local dir = level(flight.Dir:Lerp(hum.MoveDirection, math.min(1, dt * 4)))
				if dir.Magnitude > 0.1 then
					flight.Dir = dir.Unit
					flight.Push.VectorVelocity = flight.Dir * flight.Speed
				end
			end
		end
		if not root then
			if climbing then climbing, vaulting = false, false end
			airSince = nil
			return
		end
		if hum.FloorMaterial == Enum.Material.Air then airSince = airSince or os.clock() else airSince, leaps, wish = nil, climbing and leaps or 0, nil end
		if wish and not climbing then
			if os.clock() - wish > 0.22 or barred() then wish = nil else
				local wall = touched(3)
				if wall then leap(wall) end
			end
		end
		if not climbing or vaulting then return end
		if stunned() or panelOpen or (player:GetAttribute("Endurance") or 0) < 1 then
			stop(normal * 8)
			return
		end
		local pos = root.Position
		local hit = cast(pos + normal * 0.5, -normal * 5)
		if not hit then
			if not overTop(pos) then stop(UP * 20 - normal * 10) end
			return
		end
		if hit.Normal.Y >= 0.6 then -- pente assez douce : on marche
			stop(UP * 12 - normal * 10)
			return
		end
		local flat = level(hit.Normal)
		if flat.Magnitude > 0.1 then normal = flat.Unit end
		local right = UP:Cross(normal)
		local move = hum.MoveDirection
		local up, side = -move:Dot(normal), move:Dot(right)
		local speed = 11 * (1 + 0.02 * (player:GetAttribute("Corps") or 0))
		if up > 0.3 and cast(pos, UP * 3.4) then
			if aroundEave(pos) then return end
			up = 0
		elseif up < -0.3 and cast(pos, UP * -3.3) then
			stop(normal * 4) -- les pieds touchent le sol
			return
		end
		if side ~= 0 and (cast(pos, right * math.sign(side) * 2) or not cast(pos + right * side * 0.8 + normal * 0.5, -normal * 6)) then side = 0 end
		local step = (UP * up + right * side) * speed * dt
		-- Avance le long de la paroi en gardant la même distance avec elle
		local gap = (hit.Position + normal * 1.7 - pos):Dot(normal)
		local goal = pos + step + normal * gap * 0.4
		root.CFrame = CFrame.lookAt(goal, goal - normal)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)

	-- Le jeu se réserve Espace pour sauter : on écoute quand même l'appui, sauf pendant qu'on écrit
	UserInputService.InputBegan:Connect(function(input)
		if (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA) and not UserInputService:GetFocusedTextBox() then tap() end
	end)
	UserInputService.JumpRequest:Connect(function()
		local t = os.clock()
		local fresh = t - lastJump > 0.12 -- la touche tenue envoie des demandes sans arrêt
		lastJump = t
		if fresh and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then return tap() end
		-- Espace gardé appuyé contre un mur : on grimpe
		if not climbing and airSince and t - pressedAt > 0.3 and t - airSince > 0.12 and t - endedAt > 0.45 then start() end
	end)
	player.CharacterAdded:Connect(function() climbing, vaulting, flight, leaps, wish = false, false, nil, 0, nil end)
end

------------------------------------------------------------------
-- Placer : le terrain, les bâtiments, les décorations
------------------------------------------------------------------
do
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain, arena:WaitForChild("Sol") }
	params.IgnoreWater = true
	local function ground(x, z)
		local hit = Workspace:Raycast(Vector3.new(x, 900, z), Vector3.new(0, -1000, 0), params)
		return hit and hit.Position.Y or nil
	end
	local GREEN, NO = Color3.fromRGB(90, 220, 130), Color3.fromRGB(235, 70, 60)
	local tool -- outil en cours : { Choices, Frame, Model, Info }

	local function finish()
		placing = false
		game:GetService("ProximityPromptService").Enabled = true
		RunService:UnbindFromRenderStep("MurimTerrain")
		if tool then
			tool.Model:Destroy()
			tool.Frame:Destroy()
		end
		tool = nil
	end
	local busy = false
	local function send(kind, arg)
		if busy then return false end
		busy = true
		local ok, success, text = pcall(function() return workshop:InvokeServer(kind, arg) end)
		busy = false
		tell(ok and text or "Le serveur n'a pas répondu.")
		return ok and success
	end
	-- Ouvre un outil avec sa barre de boutons. choices : { texte, touche, couleur, action }
	local function open(choices, step)
		if tool then finish() end
		setPanel(nil)
		if not myRoot() then return end
		placing = true
		game:GetService("ProximityPromptService").Enabled = false -- E sert à poser
		local frame = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -64), Size = UDim2.new(0, 470, 0, 78), BackgroundColor3 = INK, BackgroundTransparency = 0.15, BorderSizePixel = 0 }, gui)
		round(frame, 8)
		local info = label({ Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -20, 0, 26), Text = "", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center }, frame)
		local mine = { Choices = choices, Frame = frame, Info = info, Model = make("Model", { Name = "Placement" }, Workspace) }
		tool = mine
		for i, c in ipairs(choices) do
			local b = button({ Position = UDim2.new((i - 1) / #choices, 6, 0, 34), Size = UDim2.new(1 / #choices, -12, 0, 36), Text = c[1] .. " (" .. c[2].Name .. ")", BackgroundColor3 = c[3] }, frame)
			b.Activated:Connect(c[4])
		end
		RunService:BindToRenderStep("MurimTerrain", Enum.RenderPriority.Camera.Value + 2, function()
			local root = myRoot()
			if root then step(mine, root) else finish() end
		end)
	end
	local function shape(owner, size, offset)
		local p = make("Part", {
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Transparency = 0.6, Size = size,
		}, owner.Model)
		return { Part = p, Offset = offset }
	end
	local function show(owner, shapes, cf, fine, text)
		for _, p in ipairs(shapes) do
			p.Part.CFrame = cf * p.Offset
			p.Part.Color = fine and GREEN or NO
		end
		owner.Info.Text = text
		owner.Info.TextColor3 = fine and GREEN or Color3.fromRGB(255, 150, 130)
	end
	local function heading(root)
		local look = camera.CFrame.LookVector
		look = Vector3.new(look.X, 0, look.Z)
		return look.Magnitude > 0.05 and look.Unit or root.CFrame.LookVector
	end

	-- Le terrain de la secte
	chooseLand = function()
		local start = myRoot()
		if not start then return end
		local half = Config.LandHalf[state.Size or 1]
		local look = start.CFrame.LookVector
		local turn = math.floor(math.deg(math.atan2(-look.X, -look.Z)) / 15 + 0.5) * 15 + 180
		local spot, shapes
		local nextCheck, height, fine, text = 0, nil, false, ""
		open({
			{ "Installer", Enum.KeyCode.E, RED, function() if spot and send("settle", spot) then finish() end end },
			{ "Tourner", Enum.KeyCode.R, KEYCOLOR.L, function() turn += 15 end },
			{ "Annuler", Enum.KeyCode.X, GREY, finish },
		}, function(owner, root)
			if not shapes then
				shapes = { shape(owner, Vector3.new(half * 2, 1, half * 2), CFrame.new()), shape(owner, Vector3.new(16, 1.4, 14), CFrame.new(0, 0, -half - 7)) }
				-- Quatre murs de lumière et un grand poteau à chaque coin, visibles de loin
				for side = 0, 3 do
					local turnTo = CFrame.Angles(0, side * math.pi / 2, 0)
					table.insert(shapes, shape(owner, Vector3.new(half * 2, 9, 0.5), turnTo * CFrame.new(0, 1, -half)))
					table.insert(shapes, shape(owner, Vector3.new(1.8, 44, 1.8), turnTo * CFrame.new(-half, 12, -half)))
				end
			end
			local at = root.Position + heading(root) * (half + 30)
			spot = { X = math.floor(at.X), Z = math.floor(at.Z), Turn = turn % 360 }
			if os.clock() >= nextCheck then
				nextCheck = os.clock() + 0.15
				local others = {}
				local hqs = arena:FindFirstChild("Sieges")
				for _, hq in ipairs(hqs and hqs:GetChildren() or {}) do
					if hq.Name ~= "QG_" .. player.UserId and hq:GetAttribute("X") then
						table.insert(others, { X = hq:GetAttribute("X"), Z = hq:GetAttribute("Z"), Half = hq:GetAttribute("Half") })
					end
				end
				local y, reason = Config.CheckLand({ X = spot.X, Z = spot.Z, Turn = spot.Turn, Half = half }, ground, others)
				fine = y ~= nil
				height = y or (ground(spot.X, spot.Z) or root.Position.Y - 3) + 1
				text = fine and "Tu peux t'installer ici pour " .. Config.PlotCost .. " or." or tostring(reason)
			end
			show(owner, shapes, Config.LandCFrame({ X = spot.X, Y = height, Z = spot.Z, Turn = spot.Turn }), fine, text)
		end)
	end

	-- Pendant qu'on construit, un mur de lumière montre jusqu'où va le terrain
	local function border(owner)
		if owner.Border == state.Land.Half then return end
		owner.Border = state.Land.Half
		local color = Config.Colors[state.Color].Color
		local cf, half = Config.LandCFrame(state.Land), state.Land.Half
		for side = 0, 3 do
			local wall = shape(owner, Vector3.new(half * 2, 7, 0.3), CFrame.new())
			wall.Part.CFrame = cf * CFrame.Angles(0, side * math.pi / 2, 0) * CFrame.new(0, 3.5, -half)
			wall.Part.Color, wall.Part.Transparency = color, 0.82
			local line = shape(owner, Vector3.new(half * 2, 0.4, 0.5), CFrame.new())
			line.Part.CFrame = wall.Part.CFrame * CFrame.new(0, 3.5, 0)
			line.Part.Color, line.Part.Transparency = color, 0.1
		end
	end
	-- Point visé sur le terrain, en coordonnées du terrain
	local function aim(root)
		local land = state.Land
		local at = root.Position + heading(root) * 25
		if UserInputService.KeyboardEnabled then
			local m = UserInputService:GetMouseLocation()
			local ray = camera:ViewportPointToRay(m.X, m.Y)
			if ray.Direction.Y < -0.02 then
				local hit = ray.Origin + ray.Direction * ((land.Y - ray.Origin.Y) / ray.Direction.Y)
				local d = Vector3.new(hit.X - root.Position.X, 0, hit.Z - root.Position.Z)
				at = d.Magnitude < 90 and hit or root.Position + d.Unit * 90
			end
		end
		return Config.LandCFrame(land):PointToObjectSpace(Vector3.new(at.X, land.Y, at.Z))
	end
	local function near(root)
		local land = state.Land
		return land and Vector3.new(root.Position.X - land.X, 0, root.Position.Z - land.Z).Magnitude < land.Half * 1.42 + 40
	end

	function plan.place(kind, moved)
		local root0 = myRoot()
		if not root0 or not state.Land then return end
		if not near(root0) then
			tell("Rejoins d'abord ton terrain")
			return
		end
		local info = Config.Pieces[kind]
		local turn = moved and moved.Turn or 0
		local piece, shapes
		open({
			{ moved and "Déplacer" or "Poser", Enum.KeyCode.E, RED, function()
				if not piece then return end
				local done = send("piece", { Kind = kind, X = piece.X, Z = piece.Z, Turn = piece.Turn, Uid = moved and moved.Uid })
				if done and moved then plan.edit() elseif done and info.Building then finish() end -- une décoration peut se poser en série
			end },
			{ "Tourner", Enum.KeyCode.R, KEYCOLOR.L, function() turn = (turn + 15) % 360 end },
			{ "Fini", Enum.KeyCode.X, GREY, finish },
		}, function(owner, root)
			if not state.Land then
				finish()
				return
			end
			border(owner)
			shapes = shapes or {
				shape(owner, Vector3.new(info.W, info.Building and 12 or 3, info.D), CFrame.new(0, info.Building and 6 or 1.5, 0)),
				shape(owner, Vector3.new(math.min(9, info.W * 0.5), 1, 2), CFrame.new(0, 0.6, -info.D / 2 - 1)), -- côté de l'entrée
			}
			local p = aim(root)
			piece = { Kind = kind, X = math.floor(p.X + 0.5), Z = math.floor(p.Z + 0.5), Turn = turn }
			local ok, reason = Config.CheckPiece(piece, state.Pieces, state.Size, moved and moved.Uid)
			local price = moved and (info.Building and moved.Level > 0 and Config.CostText(Config.MoveCost) or "gratuit") or info.Building and "le plan est gratuit" or Config.CostText(info.Cost)
			show(owner, shapes, Config.LandCFrame(state.Land) * Config.PieceCFrame(piece), ok, ok and info.Name .. " : " .. price or tostring(reason))
		end)
	end

	function plan.edit()
		local root0 = myRoot()
		if not root0 or not state.Land then return end
		if not near(root0) then
			tell("Rejoins d'abord ton terrain")
			return
		end
		local target, shapes
		open({
			{ "Déplacer", Enum.KeyCode.E, KEYCOLOR.L, function() if target then plan.place(target.Kind, target) end end },
			{ "Retirer", Enum.KeyCode.R, RED, function() if target then send("unpiece", target.Uid) end end },
			{ "Fini", Enum.KeyCode.X, GREY, finish },
		}, function(owner, root)
			if not state.Land then
				finish()
				return
			end
			border(owner)
			shapes = shapes or { shape(owner, Vector3.new(1, 1, 1), CFrame.new()) }
			local p = aim(root)
			local best = 1
			target = nil
			for _, piece in ipairs(state.Pieces) do
				local info = Config.Pieces[piece.Kind]
				local v = Config.PieceCFrame(piece):PointToObjectSpace(Vector3.new(p.X, 0, p.Z))
				-- 0 au centre, 1 au bord ; les petites pièces sont plus faciles à viser
				local d = math.max(math.abs(v.X) / (info.W / 2 + 1), math.abs(v.Z) / (info.D / 2 + 1))
				if d < best then best, target = d, piece end
			end
			local box = shapes[1].Part
			box.Transparency = target and 0.6 or 1
			if target then
				local info = Config.Pieces[target.Kind]
				box.Size = Vector3.new(info.W, info.Building and 14 or 5, info.D)
				show(owner, shapes, Config.LandCFrame(state.Land) * Config.PieceCFrame(target) * CFrame.new(0, box.Size.Y / 2, 0), true, info.Name)
			else
				owner.Info.Text = "Vise une pièce de ta secte"
			end
		end)
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if not tool or processed then return end
		for _, c in ipairs(tool.Choices) do
			if input.KeyCode == c[2] then
				c[4]()
				return
			end
		end
	end)
end

-- Bulles d'action : un sceau rouge avec la touche, et une plaque d'encre
do
	local service = game:GetService("ProximityPromptService")
	local BRUSH, GILT = Color3.fromRGB(28, 20, 24), Color3.fromRGB(214, 172, 92)
	service.PromptShown:Connect(function(prompt, input)
		if prompt.Style ~= Enum.ProximityPromptStyle.Custom then return end
		local touch = input == Enum.ProximityPromptInputType.Touch
		local wide = math.clamp(math.max(utf8.len(prompt.ObjectText) or 0, (utf8.len(prompt.ActionText) or 0) * 1.25) * 8.6 + 84, 150, 330)
		local board = make("BillboardGui", {
			Name = "BulleMurim", Adornee = prompt.Parent, AlwaysOnTop = true, LightInfluence = 0, Active = true, ResetOnSpawn = false,
			Size = UDim2.new(0, wide, 0, 58), StudsOffsetWorldSpace = Vector3.new(0, prompt.Name == "ProximityPrompt" and prompt.Parent.Name == "Oreille" and 0 or 2.2, 0),
			SizeOffset = prompt.Parent.Name == "Oreille" and Vector2.new(0.62, 0) or Vector2.new(0, 0.3),
		}, player.PlayerGui)
		local plate = make("TextButton", {
			Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 10, 0.5, 0), Size = UDim2.new(1, -22, 0, 46),
			BackgroundColor3 = BRUSH, BackgroundTransparency = 0.08, BorderSizePixel = 0,
		}, board)
		make("UICorner", { CornerRadius = UDim.new(0, 7) }, plate)
		make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 130, 140)), Rotation = 90 }, plate)
		-- Un filet doré en haut et en bas, comme un rouleau
		for _, y in ipairs({ 0, 1 }) do
			make("Frame", { AnchorPoint = Vector2.new(0.5, y), Position = UDim2.new(0.5, 0, y, y == 0 and 3 or -3), Size = UDim2.new(1, -16, 0, 1), BackgroundColor3 = GILT, BorderSizePixel = 0, BackgroundTransparency = 0.3 }, plate)
		end
		local gauge = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -2), Size = UDim2.new(0, 0, 0, 3), BackgroundColor3 = GILT, BorderSizePixel = 0 }, plate)
		label({ Position = UDim2.new(0, 38, 0, 5), Size = UDim2.new(1, -46, 0, 15), Text = prompt.ObjectText, TextSize = 12, TextColor3 = GILT, Font = Enum.Font.GothamMedium, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }, plate)
		label({ Position = UDim2.new(0, 38, 0, 20), Size = UDim2.new(1, -46, 0, 21), Text = prompt.ActionText, TextSize = 17, TextColor3 = PAPER, Font = Enum.Font.GothamBold, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }, plate)
		-- Le sceau
		local seal = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(0, 42, 0, 42), BackgroundColor3 = Color3.fromRGB(178, 32, 30), BorderSizePixel = 0, Rotation = -5, ZIndex = 3 }, plate)
		make("UICorner", { CornerRadius = UDim.new(0, 5) }, seal)
		make("UIStroke", { Color = BRUSH, Thickness = 2 }, seal)
		local inner = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, -9, 1, -9), BackgroundTransparency = 1, ZIndex = 4 }, seal)
		make("UIStroke", { Color = Color3.fromRGB(255, 226, 200), Thickness = 1.5, Transparency = 0.25 }, inner)
		label({ Size = UDim2.new(1, 0, 1, 0), Text = touch and "話" or UserInputService:GetStringForKeyCode(input == Enum.ProximityPromptInputType.Gamepad and prompt.GamepadKeyCode or prompt.KeyboardKeyCode), TextSize = 21, Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(255, 240, 222), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5 }, seal)
		local scale = make("UIScale", { Scale = 0.6 }, plate)
		TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()

		local links = {}
		local tween
		table.insert(links, prompt.PromptButtonHoldBegan:Connect(function()
			tween = TweenService:Create(gauge, TweenInfo.new(prompt.HoldDuration, Enum.EasingStyle.Linear), { Size = UDim2.new(1, -16, 0, 3) })
			tween:Play()
		end))
		table.insert(links, prompt.PromptButtonHoldEnded:Connect(function()
			if tween then tween:Cancel() end
			gauge.Size = UDim2.new(0, 0, 0, 3)
		end))
		-- Au doigt ou à la souris, on appuie sur la plaque
		local held = false
		local function letGo()
			if held then
				held = false
				prompt:InputHoldEnd()
			end
		end
		plate.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				held = true
				prompt:InputHoldBegin()
			end
		end)
		table.insert(links, UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then letGo() end
		end))
		prompt.PromptHidden:Once(function()
			letGo()
			for _, link in ipairs(links) do link:Disconnect() end
			board:Destroy()
		end)
	end)
end

-- Les habitants des Plaines centrales, et le jour qui passe
task.spawn(function()
	require(folder:WaitForChild("Habitants")).Start({
		make = make, label = label, step = function(pos, distance) if fx.footstep then fx.footstep(pos, distance) end end, root = function() return (myRoot()) end, busy = function() return placing end,
		fame = function() return state.Rep or 0, Config.FameName(state.Rep or 0) end, side = function() return state.Faction end,
	})
end)

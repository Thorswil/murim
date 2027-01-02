-- Écran du joueur : vie, Qi, objectifs, avis de recherche, suite de touches, messages, aide. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
return function(S)
local player, Config, arena, INK, PAPER, RED, GREY, KEYCOLOR, state = S.player, S.Config, S.arena, S.INK, S.PAPER, S.RED, S.GREY, S.KEYCOLOR, S.state
local ACTIONS, make, keyed, round, stroke, label, button, gui, myRoot = S.ACTIONS, S.make, S.keyed, S.round, S.stroke, S.label, S.button, S.gui, S.myRoot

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

-- Sous les barres : l'or et la quête, que l'on peut replier au doigt, puis les avis de recherche et l'escouade
local side = make("Frame", { Name = "Colonne", Size = UDim2.new(0, 330, 0, 24), Position = UDim2.new(0, 0, 0, 90), BackgroundTransparency = 1 }, hud)
local loose = make("Frame", { Name = "Repliable", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, side)
local below = make("Frame", { Name = "Avis", Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 80), BackgroundTransparency = 1 }, side)
local resRow = make("Frame", { Size = UDim2.new(0, 330, 0, 24), BackgroundTransparency = 1 }, loose)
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
	Size = UDim2.new(0, 330, 0, 48), Position = UDim2.new(0, 0, 0, 28), BackgroundTransparency = 0.2, BackgroundColor3 = INK, TextSize = 14, Text = "", Visible = false,
	TextXAlignment = Enum.TextXAlignment.Center,
}, loose)
round(goalBox, 6)
-- Recherché, ou en prison
local lawBox = button({
	Size = UDim2.new(0, 330, 0, 40), BackgroundColor3 = Color3.fromRGB(120, 24, 26), TextSize = 14, Text = "", Visible = false,
}, below)
-- Une secte t'en veut : elle aussi te cherche
local feudBox = button({
	Size = UDim2.new(0, 330, 0, 40), BackgroundColor3 = Color3.fromRGB(74, 30, 92), TextSize = 14, Text = "", Visible = false,
}, below)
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
	feudBox.Position = UDim2.new(0, 0, 0, lawBox.Visible and 44 or 0)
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
	goalBox.TextSize = n == 0 and 12 or 14
	if goal then
		goalBox.Text = "Tuto " .. n .. " / " .. #Config.Tuto .. " : " .. keyed(goal.Text) .. (goal.Need > 1 and "   " .. (player:GetAttribute("TutoN") or 0) .. " / " .. goal.Need or "")
	elseif n and n > 0 then
		goalBox.Text = "Tuto fini : franchis la Porte du murim, dans la cour du dojo"
	elseif state.Birth then
		local q = Config.QuestTracked(state)
		goalBox.Visible = q ~= nil
		goalBox.Text = q and q.Name .. (q.Need > 1 and not q.Done and "   " .. q.N .. " / " .. q.Need or "") .. "\n" .. keyed(q.Text) or ""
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
			Text = m.Stars > 0 and ("Maîtrise : " .. m.Stars .. " / 12" .. (Config.FormText(tech, m.Stars) and ", " .. Config.FormText(tech, m.Stars) or " étoiles")) or ("À réapprendre : " .. m.Xp .. " / " .. Config.LearnNeed(state.Build and state.Build.Biblio)),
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
S.onSize(function(small)
	tellBox.Position = UDim2.new(0.5, 0, 0, small and 112 or 196)
	tellBox.TextSize = small and 14 or 18
	techList.Position = UDim2.new(1, -14, 0, small and 104 or 204)
end)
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
	help.Visible = on and not S.onTouch()
	help.Text = keyed("[L] : légère   ·   [H] : lourde   ·   [P] : parade   ·   [Esquive] : esquive   ·   [Cible] : verrouiller   ·   [Leger] maintenu : pas léger   ·   [Mediter] : méditer   ·   [Epee] [Poing] [Lance] : arme\n[Perso] : mon personnage   ·   [Atelier] : techniques   ·   [Secte] : secte   ·   [QG] : QG   ·   Espace contre un mur : grimper   ·   [Aide] : cacher")
end
local function redrawHelp() if helpOn then showHelp(true) end end
ACTIONS.Aide = function() showHelp(not helpOn) end
local function helpForTuto()
	local n = player:GetAttribute("Tuto") or 0
	showHelp(n > 0 and n <= #Config.Tuto)
end
helpForTuto()
player:GetAttributeChangedSignal("Tuto"):Connect(helpForTuto)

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

S.side, S.below, S.loose, S.resRow, S.goalBox = side, below, loose, resRow, goalBox
S.hud, S.qiFill, S.lawBox, S.feudBox, S.feuds, S.drawGoal, S.comboRow, S.showKey, S.seqText = hud, qiFill, lawBox, feudBox, feuds, drawGoal, comboRow, showKey, seqText
S.drawTechs, S.tell, S.redrawHelp = drawTechs, tell, redrawHelp
end

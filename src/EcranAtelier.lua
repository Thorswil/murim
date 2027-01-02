-- Écran du joueur : l'atelier de techniques. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
return function(S)
local player, Config, Style, workshop, RED, KEYCOLOR, state, flag, fx = S.player, S.Config, S.Style, S.workshop, S.RED, S.KEYCOLOR, S.state, S.flag, S.fx
local make, round, label, button, myRoot, seqText, OFF, newPanel, optionsFrom = S.make, S.round, S.label, S.button, S.myRoot, S.seqText, S.OFF, S.newPanel, S.optionsFrom
local optionsList, colorOptions, ask = S.optionsList, S.colorOptions, S.ask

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

function lab.reload() loadSlot(slot) end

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
-- Apprises dans un livre : elles ne se créent pas, elles se posent dans une place libre
for _, id in ipairs(Config.BookTechOrder) do
	local b = button({ Size = UDim2.new(1, -4, 0, 38), LayoutOrder = lab.next(), Text = "", BackgroundColor3 = KEYCOLOR.L, Visible = false }, lab.List)
	lab.onRefresh(function()
		local known = ((state.Lore or {}).Techs or {})[id]
		for _, tech in ipairs(state.Techs) do if tech.Book == id then known = nil end end
		b.Visible = known == true
		b.Text = "Poser « " .. Config.BookTechs[id].Name .. " »   ·   apprise dans un livre"
	end)
	b.Activated:Connect(function() ask(lab, "savoir", id) end)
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
	local seed, color = Style.Seed(draft.Style, player.UserId), Config.QiColor(state)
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
	if flag.panel then lab.Frame.Visible = true end
end)

S.lab, S.openSlot = lab, openSlot
end

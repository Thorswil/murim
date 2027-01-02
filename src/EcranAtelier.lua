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
local wanted -- technique que l'on vient de poser : l'atelier s'ouvre sur elle dès que le serveur répond
local function official() return draft.Book ~= nil or draft.Base ~= nil end -- d'une maison ou d'un livre : nom et chiffres fixés
local function loadSlot(i)
	slot = i
	draft = blank()
	for _, tech in ipairs(state.Techs) do
		if tech.Slot == i then
			draft = {
				Name = tech.Name, Weapon = tech.Weapon, Principle = tech.Principle, Flaw = tech.Flaw,
				Stats = table.clone(tech.Stats), Seq = tech.Seq, Start = tech.Start or "Neutre", Shape = tech.Shape, Style = tech.Style,
				Vfx = tech.Vfx, Book = tech.Book, Base = tech.Base, Filled = true,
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
-- Apprises dans sa maison ou dans un livre : elles ne se créent pas, elles se posent dans une place libre. Un bouton n'existe que s'il sert.
do
	local order, pool = lab.next(), {}
	lab.onRefresh(function()
		if wanted then
			for _, tech in ipairs(state.Techs) do
				if tech.Book == wanted or wanted == "Base" and tech.Base and tech.Base == (state.Learn or {}).House then
					wanted = nil
					loadSlot(tech.Slot)
					break
				end
			end
		end
		local n, known, placed = 0, (state.Learn or {}).Techs or {}, {}
		for _, tech in ipairs(state.Techs) do if tech.Book then placed[tech.Book] = true end end
		local list = (state.Learn or {}).Lost and { "Base" } or {}
		for _, id in ipairs(Config.BookTechOrder) do if known[id] and not placed[id] then table.insert(list, id) end end
		for _, id in ipairs(list) do
			do
				n += 1
				local row = pool[n]
				if not row then
					row = { Button = button({ Size = UDim2.new(1, -4, 0, 38), LayoutOrder = order, Text = "", BackgroundColor3 = KEYCOLOR.L }, lab.List) }
					pool[n] = row
					row.Button.Activated:Connect(function()
						local id = row.Id
						if not ask(lab, "savoir", id) then return end
						wanted = id
						lab.refresh()
					end)
				end
				local spec = id == "Base" and Config.HouseTechs[state.Learn.Lost] or Config.BookTechs[id]
				row.Id, row.Button.Visible = id, true
				row.Button.Text = "Poser « " .. spec.Name .. " »" .. (spec.Tier and "   ·   " .. Config.Tiers[spec.Tier].Name or "")
			end
		end
		for i = n + 1, #pool do pool[i].Button.Visible = false end
	end)
end
lab.title("Nom")
local fixed = {} -- { premier, dernier } : ce qui n'a de sens que pour une technique à soi
local nameTag = lab.note(40, function()
	local spec = official() and Config.TechSpec(draft)
	return spec and "« " .. spec.Name .. " »" .. (spec.Tier and "\n" .. Config.Tiers[spec.Tier].Name .. ", art officiel" or "\nArt officiel") or ""
end)
lab.onRefresh(function() nameTag.Visible = official() end)
table.insert(fixed, { lab.order + 1, lab.order + 1 })
lab.input("Ex. : Pétales du Dernier Hiver", 30, function() return draft.Name end, function(v) draft.Name = v end)

lab.title("Animation")
lab.note(34, function() return "Chaque style a ses propres gestes. Change-le jusqu'à trouver le tien, puis regarde ton personnage le faire." end)
local styleRow = make("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = lab.next() }, lab.List)
local reroll = button({ Position = UDim2.new(0, 2, 0, 0), Size = UDim2.new(0.5, -4, 1, 0), Text = "Autre style" }, styleRow)
local watchIt = button({ Position = UDim2.new(0.5, 2, 0, 0), Size = UDim2.new(0.5, -4, 1, 0), Text = "Voir l'animation", BackgroundColor3 = KEYCOLOR.L }, styleRow)
-- Le style des effets : celui de sa maison, ou un autre que l'on a débloqué. L'image seule change, jamais la puissance.
lab.title("Style des effets")
do
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = lab.next() }, lab.List)
	local back = button({ Position = UDim2.new(0, 2, 0, 0), Size = UDim2.new(0, 44, 1, 0), Text = "<", TextSize = 20 }, row)
	local name = label({ Position = UDim2.new(0, 52, 0, 0), Size = UDim2.new(1, -104, 1, 0), Text = "", TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center }, row)
	local ahead = button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 0), Size = UDim2.new(0, 44, 1, 0), Text = ">", TextSize = 20 }, row)
	local function options()
		local out, open = { false }, (state.Learn or {}).Vfx or {}
		for _, d in ipairs(Config.Domains) do if open[d.Id] and d.Id ~= state.Soul then table.insert(out, d.Id) end end
		return out
	end
	local function house(id) for _, d in ipairs(Config.Domains) do if d.Id == id then return d.Name end end end
	local function turn(way)
		local list = options()
		local id = list[((table.find(list, draft.Vfx or false) or 1) - 1 + way) % #list + 1] or nil
		if draft.Filled and not ask(lab, "vfx", { Slot = slot, Id = id }) then return end
		draft.Vfx = id
		lab.refresh()
	end
	back.Activated:Connect(function() turn(-1) end)
	ahead.Activated:Connect(function() turn(1) end)
	lab.onRefresh(function()
		local many, look = #options() > 1, Config.QiLook(draft.Vfx or state.Soul, state.High)
		back.Visible, ahead.Visible = many, many
		name.Text = draft.Vfx and house(draft.Vfx) or state.Soul and house(state.Soul) .. " (le tien)" or "Sans maison"
		name.TextColor3 = look and look.Main or Config.Colors[state.Color].Color
	end)
end
local first = lab.order + 1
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

table.insert(fixed, { first, lab.order })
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
		"Dégâts %d%s   ·   Portée %d   ·   Jusqu'à %d cibles\nQi %d   ·   Attente %.1f s   ·   Préparation %.2f s%s",
		math.floor(r.Damage + 0.5), r.Hits > 1 and " en 3 coups" or "", math.floor(r.Range + 0.5), r.Targets, r.Cost, r.Cooldown, r.Windup,
		r.SelfDamage > 0 and "   ·   Te coûte 10 de vie" or "")
end)
local create = button({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -10), Size = UDim2.new(0.68, -18, 0, 40), Text = "Créer la technique", BackgroundColor3 = RED, TextSize = 17 }, lab.Frame)
local forget = button({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -10), Size = UDim2.new(0.32, -14, 0, 40), Text = "Oublier" }, lab.Frame)
create.Activated:Connect(function()
	if official() then ask(lab, "suite", { Slot = slot, Seq = draft.Seq, Start = draft.Start }) else ask(lab, "create", slot, draft) end
end)
lab.onRefresh(function()
	local mine = not official()
	create.Text = mine and "Créer la technique" or "Enregistrer la suite"
	reroll.Visible = mine
	for _, c in ipairs(lab.List:GetChildren()) do
		if c:IsA("GuiObject") then
			for _, range in ipairs(fixed) do if c.LayoutOrder >= range[1] and c.LayoutOrder <= range[2] then c.Visible = mine end end
		end
	end
end)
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
	local qi = draft.Vfx or state.Soul
	local look = Config.QiLook(qi, state.High)
	local seed, color = Style.Seed(draft.Style, player.UserId), look and look.Main or Config.QiColor(state)
	local stars = 1
	for _, tech in ipairs(state.Techs) do if tech.Slot == slot then stars = tech.Mastery[state.Weapon].Stars end end
	local forms, all = Config.Forms(draft, stars)
	local part = forms and forms / all or nil
	fx.cast({ Qi = qi, Part = part, Model = player.Character, Name = draft.Name == "" and "Sans nom" or draft.Name, Color = color, Time = r.Windup, Seed = seed, Hits = r.Hits })
	task.wait(r.Windup)
	for i = 1, r.Hits do
		root = myRoot()
		if root then
			fx.tech({ Qi = qi, Part = part, Model = player.Character, CF = root.CFrame, Range = r.Range, Angle = r.Angle, Color = color, Principle = draft.Principle, Index = i, Seed = seed, Shape = draft.Shape })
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

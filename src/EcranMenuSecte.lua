-- Écran du joueur : fonder sa secte, quartier général, marché, charpentier. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
return function(S)
local Config, INK, PAPER, RED, GREY, KEYCOLOR, state, make, round = S.Config, S.INK, S.PAPER, S.RED, S.GREY, S.KEYCOLOR, S.state, S.make, S.round
local label, button, OFF, newPanel, optionsFrom, optionsList, colorOptions, ask = S.label, S.button, S.OFF, S.newPanel, S.optionsFrom, S.optionsList, S.colorOptions, S.ask

------------------------------------------------------------------
-- Secte
------------------------------------------------------------------
local hallUi = newPanel("Fonder ta secte", 78)
local sect = {
	Name = "", Motto = "", Weapon = "Epee", Philosophy = "Force", Ban = "Aucun", Color = 1, Shape = 1, Glyph = 1,
	Ranks = table.clone(Config.DefaultRanks),
}
-- La secte déjà fondée reprend sa place dans le formulaire
function hallUi.reload()
	if not state.Sect then return end
	sect = table.clone(state.Sect)
	sect.Ranks = table.clone(state.Sect.Ranks)
end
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
local plan = {} -- outils du chef de secte, remplis avec le placement
local landButton = button({ Size = UDim2.new(1, -4, 0, 40), LayoutOrder = hqUi.next(), Text = "", TextSize = 15 }, hqUi.List)
landButton.Activated:Connect(function() if state.Sect then plan.land() end end)
hqUi.onRefresh(function()
	landButton.Text = (state.Land and "Déplacer mon QG" or "Choisir l'endroit de ma secte") .. " (" .. Config.PlotCost .. " or)"
	landButton.BackgroundColor3 = state.Sect and KEYCOLOR.L or GREY
end)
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

S.hallUi, S.hqUi, S.plan, S.marketUi, S.carpUi = hallUi, hqUi, plan, marketUi, carpUi
end

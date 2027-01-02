	-- Mon personnage : statut, inventaire, techniques et touches dans une seule fenêtre
	local me = panel("me", "Mon personnage")
	local Cultivation, Factions = require(folder:WaitForChild("Cultivation")), require(folder:WaitForChild("Factions"))
	local tab = "Statut"
	me.choices({ { Id = "Statut", Text = "Statut" }, { Id = "Voie", Text = "Cultivation", Size = 12 }, { Id = "Sac", Text = "Inventaire" }, { Id = "Techs", Text = "Techniques" }, { Id = "Touches", Text = "Touches" } }, function() return tab end, function(v) tab = v end)
	local pages = {}
	local function page(id, build)
		local first = me.order + 1
		build()
		pages[id] = { first, me.order }
	end
	local function attr(id, other) return player:GetAttribute(id) or other or 0 end
	local LIGHT, DIM = Color3.fromRGB(255, 215, 110), GREY:Lerp(PAPER, 0.35)
	-- Une ligne : nom à gauche, valeur à droite, et une jauge si on en donne une
	local function row(name, get, gauge, color)
		local f = make("Frame", { Size = UDim2.new(1, -4, 0, gauge and 34 or 24), BackgroundTransparency = 1, LayoutOrder = me.next() }, me.List)
		label({ Size = UDim2.new(0.5, 0, 0, 22), Text = name, TextSize = 14, TextColor3 = DIM }, f)
		local v = label({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0.62, 0, 0, 22), Text = "", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right }, f)
		local fill
		if gauge then
			local back = make("Frame", { Position = UDim2.new(0, 0, 0, 24), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = OFF, BorderSizePixel = 0 }, f)
			round(back, 3)
			fill = make("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = color or RED, BorderSizePixel = 0 }, back)
			round(fill, 3)
		end
		me.onRefresh(function()
			v.Text = get()
			if fill then fill.Size = UDim2.new(math.clamp(gauge(), 0, 1), 0, 1, 0) end
		end)
		return f
	end
	local function percent(v) return "+" .. (string.gsub(string.format("%.1f", v * 100), "%.", ",")) .. " %" end

	page("Statut", function()
		me.title("Identité")
		row("Nom", function() return player.DisplayName end)
		row("Sauvegarde", function()
			local at = player:GetAttribute("Sauve")
			if not at then return "Chargement…" elseif at < 0 then return "Coupée : rien ne sera gardé" elseif at == 0 then return "En cours…" end
			local ago = math.max(0, math.floor(Workspace:GetServerTimeNow() - at))
			return ago < 60 and "Gardée il y a " .. ago .. " s" or "Gardée il y a " .. ago // 60 .. " min"
		end)
		row("Rang", function() return state.Birth and state.Cult and Cultivation.Rank(state.Cult) or "Pas encore né dans le murim" end)
		row("Faction", function() return state.Faction and Factions.RankName(state.Faction.Id, state.Faction.Rank) .. ", " .. Factions.ById[state.Faction.Id].Name or "Aucune" end)
		row("Origine", function() return state.Birth and Config.OriginText(state.Birth) or "-" end)
		row("Talent", function() return state.Birth and Config.Talents[state.Birth.Talent].Name or "-" end)
		local function body() return Config.Constitutions[mine().Constitution or ""] end
		row("Constitution", function() return body() and body().Name .. (body().Tier ~= "" and ", " .. body().Tier or "") or "-" end)
		me.note(36, function() return body() and body().Text or "Elle se révèle à la naissance." end)
		row("Aura montrée", function()
			local c = state.Cult
			return c and c.MaskedRealm and Cultivation.Realms[c.MaskedRealm].Name .. " (masquée)" or "La vraie"
		end)
		row("Secte", function() return state.Sect and state.Sect.Name or "Aucune" end)
		row("Renommée", function() return Config.FameName(state.Rep or 0) .. "  (" .. (state.Rep or 0) .. ")" end)
		row("Prime sur ma tête", function() return attr("Prime") > 0 and attr("Prime") .. " or" or "Aucune" end)
		row("Sectes qui me cherchent", function()
			local names = {}
			for _, f in ipairs(fx.feuds()) do
				for _, d in ipairs(Config.Domains) do if d.Id == f.Id then table.insert(names, d.Name .. " (" .. f.N .. ")") end end
			end
			return #names > 0 and table.concat(names, ", ") or "Aucune"
		end)
		me.title("Corps et souffle")
		local function health()
			local _, hum = myRoot()
			local veil = state.Veil or 1 -- sous un masque, le personnage montre une vie plus petite que la vraie
			return hum and hum.Health / veil or 0, hum and math.floor(hum.MaxHealth / veil + 0.5) or 100
		end
		row("Vie", function()
			local a, b = health()
			return math.ceil(a) .. " / " .. math.floor(b)
		end, function()
			local a, b = health()
			return a / b
		end, RED)
		row("Qi", function() return attr("Qi") .. " / " .. attr("QiMax", Config.MaxQi) end, function() return attr("Qi") / attr("QiMax", Config.MaxQi) end, Config.QiColor(state))
		row("Endurance", function() return math.floor(attr("Endurance", 100)) .. " / " .. attr("EnduranceMax", 100) end, function() return attr("Endurance", 100) / attr("EnduranceMax", 100) end, Color3.fromRGB(240, 175, 70))
		row("Arts externes", function() return "Niveau " .. attr("Corps") .. " / " .. Config.MaxBody end, function() return attr("CorpsXp") end, Color3.fromRGB(190, 215, 110))
		row("Expérience martiale", function()
			local need = Config.SlotNeed[(state.Slots or 3) + 1]
			return (state.Martial or 0) .. (need and " / " .. need .. " pour la " .. (state.Slots or 3) + 1 .. "e technique" or "  (toutes les places ouvertes)")
		end, function() return (state.Martial or 0) / (Config.SlotNeed[(state.Slots or 3) + 1] or 1) end, LIGHT)
		me.title("Au combat")
		row("Coups à l'épée", function()
			local w = mine()
			local blade = w.Blades[w.Hold]
			local power = Config.BodyPower(attr("Corps")) * (1 + Config.ForgePower * (state.Forge or 0)) * (blade and 1 + Config.BladePower(blade) or state.Relic and Config.Relic.Basic or 1)
			return percent(power - 1) .. " de dégâts"
		end)
		row("Coups à mains nues", function() return percent(Config.BodyPower(attr("Corps")) - 1) .. " de dégâts" end)
		row("Armure", function()
			local armour = Config.Armours[mine().Armour]
			return armour and "-" .. math.floor(armour.Guard * 100 + 0.5) .. " % de dégâts reçus" or "Aucune"
		end)
		row("Vitesse en pas léger", function() return math.floor(Config.LightSpeed(attr("Qi"), attr("QiMax", Config.MaxQi)) * (state.Speed or 1) * (state.Rush or 1) + 0.5) .. "   (marche : " .. math.floor(Config.WalkSpeed * (state.Speed or 1) + 0.5) .. ")" end)
		row("Sauts de mur en mur", function() return tostring(Config.Leaps(attr("Corps"), state.Cult and state.Cult.Realm)) end)
		me.title("Où m'améliorer")
		me.note(150, function()
			local w, tips = mine(), {}
			local function tip(on, text) if on and #tips < 5 then table.insert(tips, "·  " .. text) end end
			local weak
			for _, tech in ipairs(state.Techs) do
				local m = tech.Mastery[state.Weapon]
				if m.Stars < Config.MaxStars and (not weak or m.Stars < weak[2]) then weak = { tech.Name, m.Stars } end
			end
			tip(not state.Birth, "Franchis la Porte du murim pour naître")
			tip(state.Birth and not state.Sect, state.Seal and "Fonde ta secte ([Secte])" or "Bats le maître du dojo pour recevoir son Sceau")
			tip(weak, weak and "Utilise « " .. weak[1] .. " » au combat : " .. weak[2] .. " / 12 étoiles avec cette arme" or "")
			tip(attr("Corps") < Config.MaxBody, "Grimpe murs et falaises : vie, force et sauts")
			tip(#state.Techs < (state.Slots or 3), "Il te reste une place de technique ([Atelier])")
			tip((state.Forge or 0) < #Config.ForgeCost, "Fais affûter tes armes à la forge de Luoyang")
			tip(#w.Blades == 0, "Forge ta propre épée")
			tip(w.Armour == 0, "L'armurerie vend de quoi encaisser")
			tip(true, "Fouille la librairie : cinq manuels rares s'y cachent")
			return keyed(table.concat(tips, "\n"))
		end)
	end)

	-- La voie : royaume, souffle, méridiens, neigong
	page("Voie", function()
		local function c() return state.Cult or Cultivation.Fresh() end
		me.title("Royaume")
		row("Rang", function() return state.Birth and Cultivation.Rank(c()) or "Pas encore né dans le murim" end)
		row("Stade", function()
			if Cultivation.AtPeak(c()) then return c().Realm < Cultivation.MaxRealm and keyed("percée possible : médite, puis [Percee]") or "au sommet" end
			return math.floor(c().Xp) .. " / " .. Cultivation.Need(c())
		end, function() return c().Xp / Cultivation.Need(c()) end, Color3.fromRGB(255, 205, 80))
		me.note(40, function() return "« " .. Cultivation.Realms[c().Realm].Text .. " »" end)
		row("Ce qu'il t'apporte", function() return "+" .. Cultivation.QiBonus(c()) .. " Qi, +" .. Cultivation.HpBonus(c()) .. " vie, " .. percent(Cultivation.Force(c()) - 1) .. " de force" end)
		row("Déviation de Qi", function() return c().Injury < 1 and "Aucune" or math.ceil(c().Injury) .. " / 100" end, function() return c().Injury / 100 end)
		row("Toxicité", function() return c().Toxicity < 1 and "Corps pur" or math.ceil(c().Toxicity) .. " / 100" .. (c().Toxicity >= Cultivation.ToxicPoison and ", poison" or c().Toxicity >= Cultivation.ToxicWeak and ", pilules à moitié" or "") end, function() return c().Toxicity / 100 end, Color3.fromRGB(120, 170, 80))
		me.title("Capacités")
		me.note(290, function()
			local out = {}
			for i = 1, math.min(Cultivation.MaxRealm, c().Realm + 1) do
				for _, g in ipairs(Cultivation.Realms[i].Gifts) do table.insert(out, (i <= c().Realm and "·  " or "◦  " .. Cultivation.Realms[i].Name .. " : ") .. g[1] .. (g[2] and "" or "  (à venir)")) end
			end
			while #out > 12 do table.remove(out, 1) end
			return table.concat(out, "\n")
		end)
		me.title("Méridiens")
		me.note(76, function()
			local main, extra = Cultivation.Opened(c())
			if main + extra + Cultivation.TornCount(c()) == 0 then return c().Realm < 3 and "Tous fermés. On les ouvre à partir de « Deuxième Classe »." or "Aucun n'est ouvert." end
			local names = {}
			for _, id in ipairs(extra > 0 and Cultivation.Extra or Cultivation.Main) do if c().Meridians[id] then table.insert(names, id .. (c().Torn[id] and " (abîmé)" or "")) end end
			return "Principaux : " .. main .. " / 12   ·   Extraordinaires : " .. extra .. " / 8\n" .. table.concat(names, ", ")
		end)
		big(me, function()
			local id, cost = Cultivation.NextMeridian(c())
			return id and "Ouvrir : " .. id .. "\nEn méditant, " .. cost .. " Qi" or nil
		end, GREEN, function() ask(me, "meridien", "Qi") end)
		big(me, function()
			local id = Cultivation.NextMeridian(c())
			return id and (mine().Pills.Qi or 0) > 0 and "Forcer le passage avec une pilule de Qi   (x" .. mine().Pills.Qi .. ")\nTon sang se charge" or nil
		end, OFF, function() ask(me, "meridien", "Pilule") end)
		me.note(36, function()
			local n, left = 0, 0
			for _, t in pairs(c().Torn) do n, left = n + 1, math.max(left, t) end
			return n > 0 and n .. (n > 1 and " méridiens abîmés" or " méridien abîmé") .. " : ton Qi fuit. Médite (" .. math.ceil(left / Config.Tear.Calm / 60) .. " min) ou va voir le médecin." or ""
		end)
		me.title("Neigong")
		me.note(56, function() return c().Realm < 2 and "Un corps mortel ne sent pas encore le Qi. Réussis ta première percée." or "Un seul circule à la fois. On apprend celui d'une maison en battant son maître, en entrant chez elle." end)
		for _, id in ipairs(Cultivation.NeigongOrder) do
			local b = big(me, function()
				local f = state.Faction
				if c().Realm < 2 or id == "Demon" and not Factions.Demonic(f, state.Line) then return nil end
				if id ~= "Commun" and id ~= "Demon" and not (state.Arts or {})[id] and not (f and f.Id == id) and Config.BirthHouse(state.Birth) ~= id and not ((state.Learn or {}).Methods or {})[id] then return nil end
				return Cultivation.Neigong[id].Name .. (c().Neigong == id and "   ·   circule" or "") .. "\n" .. Cultivation.NeigongText(id)
			end, OFF, function() ask(me, "neigong", id) end)
			me.onRefresh(function() b.BackgroundColor3 = c().Neigong == id and GREEN or OFF end)
		end
		me.title("Ma faction")
		me.note(56, function()
			local f = state.Faction
			if not f then return "Aucune. Chaque domaine a son registre, à côté de son relais." end
			return Factions.RankName(f.Id, f.Rank) .. ", " .. Factions.ById[f.Id].Name .. "\nMérite : " .. f.Merit .. (f.Rank < 5 and " / " .. Factions.Merit[f.Rank + 1] or "")
		end)
		big(me, function() return state.Faction and "Regarder ma plaque" or nil end, OFF, function() fx.plaque({ Id = state.Faction.Id, Rank = state.Faction.Rank }) end)
		me.note(44, function()
			local list = {}
			for id, untilTime in pairs(state.Passes or {}) do
				if untilTime > os.time() then table.insert(list, (id == "Alliance" and "toutes les sectes honnêtes" or Factions.ById[id].Name) .. " (" .. math.ceil((untilTime - os.time()) / 3600) .. " h)") end
			end
			return #list > 0 and "Laissez-passer : " .. table.concat(list, ", ") or "Aucun laissez-passer. On en demande un au garde, devant la porte."
		end)
		big(me, function()
			local a = (state.Spy or {}).Plate
			if not a or a.Until <= os.time() then return nil end
			return (a.On and "Ôter" or "Enfiler") .. " mon déguisement : " .. Factions.ById[a.Id].Name .. "   (encore " .. math.ceil((a.Until - os.time()) / 3600) .. " h)"
		end, OFF, function() ask(me, "disguise") end)
		me.note(24, function()
			local m = (state.Spy or {}).Mole
			return m and "Infiltré pour " .. (m.For == "Alliance" and "l'Alliance" or "le Culte") .. "   ·   " .. m.N .. " rapports" or "Missions d'espion réussies : " .. ((state.Spy or {}).Trust or 0)
		end)
		big(me, function() return state.Faction and state.Faction.Rank >= 4 and "Appeler mes hommes" or nil end, OFF, function() ask(me, "call") end)
	end)

	page("Sac", function()
		me.title("Ressources")
		for _, id in ipairs(Config.ResOrder) do row(id, function() return tostring(attr(id)) end) end
		row("Or à la banque", function() return tostring(mine().Bank) end)
		me.title("Pilules")
		for i, id in ipairs(Config.PillOrder) do
			big(me, function()
				local n = mine().Pills[id] or 0
				return Config.Pills[id].Name .. "  x" .. n .. (((mine().Pure or {})[id] or 0) > 0 and " (" .. mine().Pure[id] .. " pure)" or "") .. (n > 0 and "   ·   avaler (" .. keyName(keyOf("Pilule" .. i)) .. ")" or "") .. "\n" .. Config.Pills[id].Text
			end, OFF, function() ask(me, "swallow", id) end)
		end
		big(me, function() return "Manuscrits   ·   " .. #(state.Scrolls or {}) .. " / " .. Config.Scroll.Max end, OFF, function() fx.manuel(nil) end)
		me.title("Équipement")
		row("Tenue", function()
			local w = mine()
			return w.Outfit and Config.Outfits[w.Outfit].Name .. ", " .. Config.WearText(w.Owned[w.Outfit] or 100) or "Mes propres vêtements"
		end)
		row("Armure", function() return mine().Armour > 0 and Config.Armours[mine().Armour].Name or "Aucune" end)
		row("Affûtage", function() return (state.Forge or 0) .. " / " .. #Config.ForgeCost end)
		row("Trésors", function() return (state.Relic and Config.Relic.Name or "") .. (state.Relic and state.Elixir and ", " or "") .. (state.Elixir and Config.Elixir.Name or "") .. (not state.Relic and not state.Elixir and "Aucun" or "") end)
		me.title("Épées forgées")
		me.note(36, function() return #mine().Blades == 0 and "Aucune : la forge de Luoyang t'attend." or keyed("Clique pour la prendre. En jeu, appuie sur [Epee] quand tu as déjà l'épée pour passer à la suivante.") end)
		for i = 0, Config.MaxBlades do
			local b = big(me, function()
				if i == 0 then return #mine().Blades > 0 and (state.Relic and Config.Relic.Name or "Mon ancienne épée") .. (mine().Hold == 0 and "   ·   équipée" or "") or nil end
				local blade = mine().Blades[i]
				return blade and "« " .. blade.Name .. " »   ·   " .. Config.Grade(blade.Quality) .. ", " .. blade.Quality .. " / 100" .. (mine().Hold == i and "   ·   équipée" or "") or nil
			end, OFF, function() ask(me, "hold", i) end)
			b.Size = UDim2.new(1, -4, 0, 34)
			me.onRefresh(function() b.BackgroundColor3 = mine().Hold == i and GREEN or OFF end)
		end
		me.title("Manuels lus")
		me.note(170, function()
			local out = {}
			for _, m in ipairs(Config.Manuals) do if mine().Manuals[m.Id] then table.insert(out, "« " .. m.Name .. " » : " .. Config.BookText(m)) end end
			for id, m in pairs(Config.RareManuals) do if (state.Read or {})["Rare" .. id] then table.insert(out, "« " .. m.Name .. " » : " .. Config.BookText(m)) end end
			return #out > 0 and table.concat(out, "\n") or "Aucun. La librairie de Luoyang en cache cinq."
		end)
	end)

	page("Techs", function()
		me.note(40, function() return "Places : " .. #state.Techs .. " / " .. (state.Slots or 3) .. ". Les suivantes s'ouvrent avec l'expérience martiale (étoiles de tes techniques + arts externes), jusqu'à " .. Config.Slots .. "." end)
		for i = 1, Config.Slots do
			big(me, function()
				if i > (state.Slots or 3) then return i <= (state.Slots or 3) + 1 and "Place " .. i .. " fermée   ·   " .. (state.Martial or 0) .. " / " .. Config.SlotNeed[i] .. " d'expérience martiale" or nil end
				for _, tech in ipairs(state.Techs) do
					if tech.Slot == i then return tech.Name .. "\n" .. seqText(tech.Seq, tech.Start) .. "   ·   " .. tech.Mastery[state.Weapon].Stars .. " / 12 étoiles" .. (Config.Forms(tech, 1) and "   ·   " .. Config.FormText(tech, tech.Mastery[state.Weapon].Stars) or "") end
				end
				return "Place " .. i .. " libre   ·   créer une technique"
			end, OFF, function()
				if i > (state.Slots or 3) then return end
				setPanel("lab")
				openSlot(i)
			end)
		end
		-- Le répertoire de sa maison : ce que l'on sait, et ce qu'il reste à mériter
		me.title("Arts de ma maison")
		me.note(20, function() return not (state.Learn or {}).House and "Entre dans une maison pour apprendre les siens." or "" end)
		for i = 1, 6 do
			local function line() return (Config.Repertoire[(state.Learn or {}).House or ""] or {})[i] end
			local function known(l) return l.Tier == "Base" or state.Learn.Techs[l.Id] or l.Method and state.Learn.Methods[l.Method] end
			local b = big(me, function()
				local l = line()
				if not l then return nil end
				local on, out = nil, Config.Tiers[l.Tier].Name
				for _, tech in ipairs(state.Techs) do if tech.Book == l.Id or l.Tier == "Base" and tech.Base == l.House then on = tech end end
				if not known(l) then out ..= "   ·   " .. Config.TierNeed(l.House, l.Tier)
				elseif not l.Weapon then out ..= "   ·   méthode de cultivation"
				elseif on and l.formes then out ..= "   ·   " .. Config.FormText(on, on.Mastery[state.Weapon].Stars)
				elseif on then out ..= "   ·   " .. on.Mastery[state.Weapon].Stars .. " / 12 étoiles"
				else out ..= l.Tier == "Base" and "   ·   oubliée" or "   ·   à poser dans l'Atelier" end
				return "« " .. l.Name .. " »\n" .. out
			end, OFF, function()
				local l = line()
				if l and l.Tier ~= "Base" and l.Weapon and known(l) then setPanel("lab") end
			end)
			me.onRefresh(function() local l = line() b.BackgroundColor3 = l and known(l) and GREEN or OFF end)
		end
	end)

	-- Arts gagnés chez les maîtres des domaines, rangés avec les techniques
	do
		local last = pages.Techs
		me.title("Arts des grands domaines")
		me.note(40, function() return "Bats un maître de domaine pour apprendre son art. Un seul se porte à la fois. Clique pour le porter ou l'ôter." end)
		for _, d in ipairs(Config.Domains) do
			local art = Config.Arts[d.Id]
			local b = big(me, function()
				if not (state.Arts or {})[d.Id] then return "???   ·   " .. d.Name end
				return "« " .. art.Name .. " »   ·   " .. d.Name .. (state.Art == d.Id and "   ·   porté" or "") .. "\n" .. art.Text
			end, OFF, function() ask(me, "art", state.Art ~= d.Id and d.Id or false) end)
			me.onRefresh(function() b.BackgroundColor3 = state.Art == d.Id and GREEN or OFF end)
		end
		me.title("Tenues des domaines")
		for _, d in ipairs(Config.Domains) do
			local b = big(me, function() return ((state.Arts or {})[d.Id] or (mine().Owned or {})[d.Id]) and Config.Outfits[d.Id].Name .. (mine().Outfit == d.Id and "   ·   portée" or "") or nil end, OFF, function() ask(me, "robe", d.Id) end)
			b.Size = UDim2.new(1, -4, 0, 32)
			me.onRefresh(function() b.BackgroundColor3 = mine().Outfit == d.Id and GREEN or OFF end)
		end
		last[2] = me.order
	end

	page("Touches", function()
		me.title("Son")
		for _, id in ipairs({ "Musique", "Ambiance" }) do
			local b = big(me, function() return id .. " : " .. (fx.muted and fx.muted[id] and "non" or "oui") end, OFF, function()
				if fx.muted then fx.muted[id] = not fx.muted[id] end
				me.refresh()
			end)
			b.Size = UDim2.new(1, -4, 0, 32)
		end
		me.title("Touches")
		me.note(40, function() return flag.capturing and "Appuie sur la nouvelle touche pour « " .. Config.KeyActions[flag.capturing][1] .. " ». Échap pour annuler." or "Clique sur une ligne, puis appuie sur la touche que tu veux. Si elle sert déjà, les deux sont échangées." end)
		for _, id in ipairs(Config.KeyOrder) do
			local b = big(me, function() return Config.KeyActions[id][1] .. "   ·   " .. (flag.capturing == id and "…" or keyName(keyOf(id))) end, OFF, function()
				flag.capturing = id
				me.refresh()
			end)
			b.Size = UDim2.new(1, -4, 0, 32)
			me.onRefresh(function() b.BackgroundColor3 = flag.capturing == id and RED or OFF end)
		end
		big(me, function() return "Remettre les touches d'origine" end, RED, function() ask(me, "keys", {}) end)
	end)
	UserInputService.InputBegan:Connect(function(input)
		local id = flag.capturing
		if not id then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 and id ~= "L" or input.UserInputType ~= Enum.UserInputType.Keyboard and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		local key = input.UserInputType == Enum.UserInputType.MouseButton1 and "Clic" or input.KeyCode.Name
		task.wait() -- la touche choisie ne doit rien déclencher maintenant
		flag.capturing = nil
		if key == "Escape" or not me.Frame.Visible then return me.refresh() end
		if table.find(Config.KeyTaken, key) then
			me.refresh()
			return me.say(false, "Cette touche est réservée au jeu, choisis-en une autre.")
		end
		local map, old = {}, keyOf(id)
		for _, other in ipairs(Config.KeyOrder) do map[other] = keyOf(other) end
		for other, k in pairs(map) do if k == key then map[other] = old end end
		map[id] = key
		ask(me, "keys", map)
		me.refresh()
	end)
	me.Frame:GetPropertyChangedSignal("Visible"):Connect(function() flag.capturing = nil end)
	me.onRefresh(function()
		for id, range in pairs(pages) do
			for _, c in ipairs(me.List:GetChildren()) do
				if c:IsA("GuiObject") and c.LayoutOrder >= range[1] and c.LayoutOrder <= range[2] then
					if id ~= tab then c.Visible = false elseif not c:IsA("TextButton") then c.Visible = true end
				end
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			if me.Frame.Visible and (tab == "Statut" or tab == "Voie") then me.refresh() end
		end
	end)

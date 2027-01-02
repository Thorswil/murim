--!nocheck
-- Serveur : le menu admin (essais de Lionel).
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
return function(S)
	local Config, Cultivation, addRes, alive, applyBody, birth, dress, giveWeapon, law, maxQi, ombres, quarters = S.Config, S.Cultivation, S.addRes, S.alive, S.applyBody, S.birth, S.dress, S.giveWeapon, S.law, S.maxQi, S.ombres, S.quarters
	local releaseLand, sendState, setQi, setStamina, site, starterTech, stopClimbing, town = S.releaseLand, S.sendState, S.setQi, S.setStamina, S.site, S.starterTech, S.stopClimbing, S.town

	local admin = {}
	function admin.wanted(p, player)
		if p.jail then return "Tu es en prison : efface d'abord ta prime." end
		law.crime(player, p, 150, 0, "Accusé")
		if p.ent and law.near(p.ent.root.Position) then law.chase(player, p, 3) end
		return "Prime sur ta tête : " .. p.wanted .. " or. Va voir le mur des recherchés, place centrale de Luoyang."
	end
	function admin.clean(p, player)
		law.free(player, p)
		p.grudge, p.feud = {}, nil
		law.remember(player, p)
		return "Ton nom est propre, et tu es libre."
	end
	function admin.fame(p) p.rep += 50 return "Réputation : " .. p.rep .. ", " .. Config.FameName(p.rep) .. "." end
	function admin.tuto(p, player)
		if p.birth then return "Le tuto est déjà fini." end
		p.tuto, p.tutoN = #Config.Tuto + 1, 0
		birth.show(player, p)
		return "Tuto fini : la Porte du murim est ouverte, dans la cour du dojo."
	end
	for _, id in ipairs(Config.OriginOrder) do
		admin["naitre" .. id] = function(p, player)
			if p.dream then return "Attends la fin du songe." end
			p.tuto = #Config.Tuto + 1
			birth.start(player, p, id)
			return Config.OriginText(p.birth) .. ", talent " .. string.lower(Config.Talents[p.birth.Talent].Name) .. "."
		end
	end
	-- Pour essayer chaque corps, dans l'ordre
	function admin.corps(p, player, e)
		local order = Config.ConstitutionOrder
		p.town.Constitution = order[(table.find(order, p.town.Constitution or "Ordinaire") or 1) % #order + 1]
		p.cultivation.SwordMastery = 1
		applyBody(e, false)
		sendState(player)
		local def = Config.Constitutions[p.town.Constitution]
		return def.Name .. (def.Tier ~= "" and " (" .. def.Tier .. ")" or "") .. " : " .. def.Text
	end
	function admin.arts(p)
		for _, d in ipairs(Config.Domains) do
			p.arts[d.Id] = p.arts[d.Id] or { N = 1, At = 0 }
			p.town.Owned[d.Id] = 100
		end
		return "Les " .. #Config.Domains .. " arts, leurs tenues et leurs neigong sont à toi (Mon personnage, Techniques)."
	end
	function admin.seal(p) p.seal = true return "Tu as le Sceau du maître." end
	function admin.res(_, player)
		for _, id in ipairs(Config.ResOrder) do addRes(player, id, 500) end
		return "+500 de chaque ressource."
	end
	function admin.body(p, _, e)
		p.body.Level, p.body.Xp = math.min(Config.MaxBody, p.body.Level + 2), 0
		applyBody(e, true)
		return "Arts externes niveau " .. p.body.Level .. ", " .. Config.Leaps(p.body.Level, p.cultivation.Realm) .. " saut(s) de mur en mur."
	end
	function admin.stars(p)
		for _, tech in pairs(p.techs) do
			for _, m in pairs(tech.Mastery) do m.Stars, m.Xp = Config.MaxStars, 0 end
		end
		return "Toutes tes techniques sont à 12 étoiles."
	end
	function admin.relic(p, _, e)
		p.relic, p.elixir = true, true
		giveWeapon(e, p.weapon)
		applyBody(e, false)
		return "Tu as la Lame du Silence et l'élixir."
	end
	function admin.craft(p) p.craft = { Level = Config.MaxCraft, Xp = 0 } return "Tu es maître charpentier." end
	function admin.finish(p, player)
		local n = 0
		for _, piece in ipairs(p.pieces) do
			if piece.Job then
				n += 1
				site.finish(player, p, piece)
			end
		end
		return n .. " chantier(s) terminé(s)."
	end
	function admin.manuel(_, player)
		local _, text = town.savoir.give(player, "EpeeDivine")
		return text
	end
	function admin.repertoire(p)
		local id = p.faction and p.faction.Id or Config.BirthHouse(p.birth)
		if not id then return "Il te faut d'abord une maison." end
		local n = 0
		for _, line in ipairs(Config.Repertoire[id]) do
			if line.Tier ~= "Base" then
				n += 1
				if line.Weapon then p.lore.Techs[line.Id] = true end
				if line.Method then p.lore.Methods[line.Method] = true end
			end
		end
		return n .. " arts appris : pose-les dans l'Atelier ([Atelier])."
	end
	function admin.circuit(p, player)
		local order = Cultivation.NeigongOrder
		p.circuitN = (p.circuitN or 0) % #order + 1
		S.fxEvent:FireClient(player, "circuit", { Id = order[p.circuitN], Now = true })
		return Cultivation.Neigong[order[p.circuitN]].Name
	end
	-- Voir les effets de chaque secte sans changer de maison : rien que l'image, sur l'écran de l'admin, aucun dégât
	local function scene(i, e)
		local home = Config.Domains[i]
		local high = home == nil
		local id = high and "Culte" or home.Id
		local q = Config.QiLook(id, high)
		return { Model = e.model, Qi = id, High = high, Name = high and "Démon Céleste et Lune de Sang" or home.Name, Color = q.Main, Shape = q.Shape }
	end
	function admin.vfx(p, player, e)
		p.vfxAt = (p.vfxAt or 0) % (#Config.Domains + 1) + 1
		local one = scene(p.vfxAt, e)
		S.fxEvent:FireClient(player, "vfxTest", { one })
		return one.Name .. " (" .. p.vfxAt .. " / " .. #Config.Domains + 1 .. ")"
	end
	function admin.vfxTout(_, player, e)
		local list = {}
		for i = 1, #Config.Domains + 1 do list[i] = scene(i, e) end
		S.fxEvent:FireClient(player, "vfxTest", list)
		return "Les " .. #list .. " effets à la suite, une minute et demie. Ferme le menu et regarde."
	end
	function admin.heal(_, _, e)
		e.hum.Health = e.hum.MaxHealth
		setQi(e, maxQi(e))
		setStamina(e, math.huge)
		return "Vie et Qi au maximum."
	end
	function admin.god(p)
		p.god = not p.god
		return p.god and "Tu es invincible." or "Tu n'es plus invincible."
	end
	function admin.reset(p, player, e)
		releaseLand(p)
		p.wantedLand, p.sect, p.seal, p.god, p.relic, p.elixir = nil, nil, false, false, false, false
		p.techs, p.weapon, p.color = { starterTech() }, "Epee", 1
		p.pieces, p.models, p.size, p.look, p.craft = {}, {}, 1, { Roof = 1, Wall = 1 }, { Level = 0, Xp = 0 }
		site.count(p)
		p.body = { Level = 0, Xp = 0 }
		p.arts, p.art = {}, nil
		p.cultivation, p.trial, p.epiphany, p.nextEpiphany, p.qiSeal = Cultivation.Fresh(), nil, nil, nil, nil
		p.faction, p.fiefs, p.racket, p.saved, p.callAt = nil, {}, {}, nil, nil
		p.line, p.lineTech = { Heirs = {}, Prize = 0 }, nil
		town.line.show(player, p)
		p.passes, p.met, p.heat, p.rounds, p.costume = {}, {}, nil, nil, nil
		ombres.unpack(p, {})
		quarters.unpack(p, {})
		p.brew = nil
		town.eveil.unpack(p, {}, function() end)
		town.confort.unpack(p, { Fog = "" })
		for _, m in ipairs(town.lots) do if m.unpack then m.unpack(p, {}, function() end) end end
		p.blocked, p.torn = nil, nil
		town.confort.show(player, p)
		town.eveil.land(e)
		p.birth, p.tuto, p.tutoN = nil, 1, 0
		p.rep, p.mission, p.seen, p.forge, p.rested = 0, nil, table.create(#Config.Relays, false), 0, 0
		p.town, p.tiger, p.pillAt, p.slots = town.fresh(), nil, nil, 3
		town.savoir.unpack(p, {})
		law.free(player, p)
		p.crimes, p.grudge, p.feud = 0, {}, nil
		law.remember(player, p)
		birth.show(player, p)
		for id, n in pairs(Config.StartRes) do addRes(player, id, n - p.res[id]) end
		player:SetAttribute("Arme", "Epee")
		giveWeapon(e, "Epee")
		dress(e)
		applyBody(e, true)
		return "Partie remise à zéro."
	end
	local function teleport(p, player, e, place)
		if p.jail then return false, "Tu es en prison : utilise d'abord « Effacer ma prime »." end
		local goal
		if place.X then
			goal = Vector3.new(place.X, place.Y, place.Z)
		elseif p.land then
			goal = (Config.LandCFrame(p.land) * CFrame.new(0, 4, -20)).Position
		else
			return false, "Tu n'as pas encore de QG."
		end
		stopClimbing(e)
		pcall(function() player:RequestStreamAroundAsync(goal, 3) end)
		if not alive(e) then return false, "Réessaie après ta réapparition." end
		e.model:PivotTo(CFrame.new(goal))
		return true, "Te voilà : " .. place.Name .. "."
	end
	return { admin = admin, teleport = teleport }
end

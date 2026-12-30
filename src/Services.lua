--!nocheck
-- Serveur : les demandes du chef de secte, missions, relais et voyages.
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
return function(S)
	local Config, addRes, alive, drawHQ, flat, ground, nearEnough, now, pay, profiles, saveSoon, sendState = S.Config, S.addRes, S.alive, S.drawHQ, S.flat, S.ground, S.nearEnough, S.now, S.pay, S.profiles, S.saveSoon, S.sendState
	local site, stopClimbing, takeLand, tell, town = S.site, S.stopClimbing, S.takeLand, S.tell, S.town

	-- Demandes du chef de secte. Chacune renvoie true ou false, puis un texte.
	site.actions = {}
	local function whole(v, lo, hi) return type(v) == "number" and v == v and v >= lo and v <= hi and v % 1 == 0 end
	function site.actions.piece(player, p, a)
		if not p.land then return false, "Choisis d'abord où installer ta secte." end
		if type(a) ~= "table" or not whole(a.X, -80, 80) or not whole(a.Z, -80, 80) or not whole(a.Turn, 0, 359) then return false, "Endroit illisible." end
		local moved = a.Uid ~= nil and site.find(p, a.Uid) or nil
		if a.Uid ~= nil and not moved then return false, "Cette pièce n'existe plus." end
		local kind = moved and moved.Kind or a.Kind
		local info = type(kind) == "string" and Config.Pieces[kind]
		if not info then return false, "Pièce inconnue." end
		local new = { Kind = kind, X = a.X, Z = a.Z, Turn = a.Turn }
		local ok, reason = Config.CheckPiece(new, p.pieces, p.size, moved and moved.Uid)
		if not ok then return false, reason end
		if moved then
			if info.Building and moved.Level > 0 and not pay(player, Config.MoveCost) then return false, "Déplacer un bâtiment coûte " .. Config.CostText(Config.MoveCost) .. "." end
			moved.X, moved.Z, moved.Turn = a.X, a.Z, a.Turn
			new = moved
		else
			if not info.Building and not pay(player, info.Cost) then return false, "Il te faut " .. Config.CostText(info.Cost) .. "." end
			new.Uid, new.Level = p.nextUid, info.Building and 0 or 1
			if info.Building then new.Job = { Target = 1 } end
			p.nextUid += 1
			table.insert(p.pieces, new)
		end
		site.draw(player, p, new)
		if kind == "Dojo" then site.dummies(p) end
		saveSoon(p)
		sendState(player)
		if moved then return true, info.Name .. " : déplacé." end
		return true, info.Building and "Plan posé ! Va voir un charpentier, en ville ou parmi les joueurs." or info.Name .. " : posé."
	end
	function site.actions.unpiece(player, p, uid)
		local piece, index = site.find(p, uid)
		if not piece then return false, "Cette pièce n'existe plus." end
		local info = Config.Pieces[piece.Kind]
		local text
		if not info.Building then
			for id, n in pairs(info.Cost) do addRes(player, id, math.floor(n / 2)) end
			text = info.Name .. " : retiré, moitié du prix rendue."
		elseif piece.Job and not piece.Job.Mode then
			text = "Plan annulé."
		else
			return false, piece.Job and "Le chantier a commencé." or "Un bâtiment se déplace, mais ne se retire pas."
		end
		if info.Building and piece.Level > 0 then
			piece.Job = nil
			site.draw(player, p, piece)
		else
			table.remove(p.pieces, index)
			if p.models[uid] then p.models[uid].Model:Destroy() end
			p.models[uid] = nil
		end
		saveSoon(p)
		sendState(player)
		return true, text
	end
	function site.actions.upgrade(player, p, uid)
		local piece = site.find(p, uid)
		if not piece or not Config.Pieces[piece.Kind].Building then return false, "Bâtiment inconnu." end
		if piece.Job then return false, "Il y a déjà un plan pour ce bâtiment." end
		if piece.Level >= Config.MaxLevel then return false, "Ce bâtiment est déjà au niveau maximum." end
		piece.Job = { Target = piece.Level + 1 }
		site.draw(player, p, piece)
		saveSoon(p)
		sendState(player)
		return true, "Plan d'agrandissement posé. Va voir un charpentier."
	end
	function site.actions.hire(player, p, uid)
		local piece = site.find(p, uid)
		local job = piece and piece.Job
		if not job or job.Mode then return false, "Aucun plan en attente." end
		if not nearEnough(player, Config.Carpenter, 28) and not nearEnough(player, Config.CitySpot("Menuisier"), 30) then return false, "Le charpentier est trop loin." end
		if not p.land then return false, "Ta secte n'est pas installée sur ce serveur." end
		if job.Target > Config.NpcMaxLevel then return false, "Je ne sais pas faire aussi beau. Trouve un joueur charpentier de niveau " .. job.Target .. "." end
		local cost = Config.WithLabour(Config.BuildCost(piece.Kind, job.Target), Config.NpcLabour[job.Target])
		if not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
		job.Mode, job.EndsAt = "npc", os.time() + Config.NpcTime[job.Target]
		site.draw(player, p, piece)
		saveSoon(p)
		sendState(player)
		return true, "Marché conclu ! Mes hommes finiront dans " .. Config.NpcTime[job.Target] / 60 .. " minutes, même si tu pars."
	end
	function site.actions.craft(player, p)
		if not nearEnough(player, Config.Carpenter, 28) and not nearEnough(player, Config.CitySpot("Menuisier"), 30) then return false, "Le charpentier est trop loin." end
		if p.craft.Level > 0 then return false, "Tu es déjà charpentier." end
		p.craft = { Level = 1, Xp = 0 }
		saveSoon(p)
		sendState(player)
		return true, "Te voilà apprenti charpentier ! Utilise le panneau d'un plan pour proposer tes services."
	end
	function site.actions.accept(player, p, yes)
		local offer = site.offers[player]
		site.offers[player] = nil
		if not offer or offer.Until < now() then return false, "La proposition a expiré." end
		local worker = profiles[offer.Worker]
		if yes ~= true then
			if worker then tell(offer.Worker, "Le chef de secte a refusé") end
			return true, "Proposition refusée."
		end
		local piece = site.find(p, offer.Uid)
		if not worker or not piece or not piece.Job or piece.Job.Mode then return false, "Ce n'est plus possible." end
		local labour = Config.PlayerLabour[piece.Job.Target]
		local cost = Config.WithLabour(Config.BuildCost(piece.Kind, piece.Job.Target), labour)
		if not pay(player, cost) then
			tell(offer.Worker, "Le chef de secte n'a pas de quoi payer")
			return false, "Il te faut " .. Config.CostText(cost) .. "."
		end
		site.begin(player, p, piece, offer.Worker, labour)
		return true, "Contrat signé !"
	end
	function site.actions.look(player, p, a)
		if type(a) ~= "table" or not whole(a.Roof, 1, #Config.Roofs) or not whole(a.Wall, 1, #Config.Walls) then return false, "Couleur inconnue." end
		p.look = { Roof = a.Roof, Wall = a.Wall }
		p.dirty = true
		drawHQ(player, p)
		sendState(player)
		return true, "Couleurs changées."
	end
	function site.actions.expand(player, p)
		local cost = Config.LandCost[p.size + 1]
		if not cost then return false, "Ton terrain est déjà au maximum." end
		if not p.land then return false, "Choisis d'abord où installer ta secte." end
		local spot = { X = p.land.X, Z = p.land.Z, Turn = p.land.Turn }
		p.size += 1
		local ok, reason = takeLand(player, p, spot, cost)
		if not ok then
			p.size -= 1
			return false, reason
		end
		saveSoon(p)
		sendState(player)
		return true, "Ton terrain s'agrandit !"
	end

	-- Services de Luoyang et missions
	function site.mission(player, id)
		local p = profiles[player]
		if p and p.loaded and town.journal then town.journal.event(player, p, id) end
		local mission = p and p.mission and Config.Missions[p.mission.Id]
		if not mission or (mission.On or mission.Id) ~= id or p.mission.N >= mission.Need then return end
		p.mission.N += 1
		p.dirty = true
		tell(player, mission.Name .. " : " .. p.mission.N .. " / " .. mission.Need .. (p.mission.N >= mission.Need and ". Va chercher ta récompense à l'Alliance !" or ""))
		sendState(player)
	end
	local function atPlace(player, id) return nearEnough(player, Config.CitySpot(id), 30) end
	function site.actions.mission(player, p, id)
		if not atPlace(player, "Alliance") and not nearEnough(player, Config.Siege, 20) then return false, "Le bureau de l'Alliance est trop loin." end
		if id == "rendre" then
			local mission = p.mission and Config.Missions[p.mission.Id]
			if not mission then return false, "Tu n'as pas de mission." end
			if mission.Give then
				if not pay(player, mission.Give) then return false, "Il manque : " .. Config.CostText(mission.Give) .. "." end
			elseif p.mission.N < mission.Need then
				return false, "Ce n'est pas encore fait."
			end
			p.mission = nil
			p.quests.Faits += 1
			local neat = p.town.Outfit and Config.WearText(p.town.Owned[p.town.Outfit]) == "propre" and Config.NeatRep or 0
			p.rep += mission.Rep + neat
			addRes(player, "Or", mission.Gold)
			saveSoon(p)
			sendState(player)
			return true, "Bien joué : +" .. mission.Gold .. " or, +" .. (mission.Rep + neat) .. " de réputation" .. (neat > 0 and " (tenue propre)" or "") .. ". On te dit « " .. Config.FameName(p.rep) .. " »."
		elseif id == "laisser" then
			p.mission = nil
			saveSoon(p)
			sendState(player)
			return true, "Mission abandonnée."
		end
		if not whole(id, 1, #Config.Missions) then return false, "Mission inconnue." end
		if p.mission then return false, "Finis d'abord ta mission en cours." end
		local wish = Config.Missions[id]
		if p.rep < (wish.Fame or 0) then return false, "« Pas pour un débutant. » Il faut " .. wish.Fame .. " de réputation." end
		p.mission = { Id = id, N = 0, Until = wish.Time and os.time() + wish.Time * 60 or nil }
		p.quests.Suivi = "Contrat"
		saveSoon(p)
		sendState(player)
		return true, Config.Missions[id].Text
	end
	function site.actions.care(player, p)
		if not atPlace(player, "Clinique") then return false, "La clinique est trop loin." end
		local e = p.ent
		if e.hum.Health >= e.hum.MaxHealth and not next(p.cultivation.Torn) then return false, "Tu es en pleine santé. Garde ton or." end
		if not pay(player, { Or = Config.HealCost }) then return false, "Il te faut " .. Config.HealCost .. " or." end
		local torn = town.meridiens.heal(player, p)
		e.hum.Health = e.hum.MaxHealth
		return true, torn and "Vingt aiguilles d'argent. Tes méridiens tiennent à nouveau." or "Le médecin referme tes blessures."
	end
	function site.actions.forge(player, p)
		if not atPlace(player, "Forge") then return false, "La forge est trop loin." end
		local cost = Config.ForgeCost[p.forge + 1]
		if not cost then return false, "Je ne peux pas faire mieux. Il faudrait un forgeron de légende." end
		if not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
		p.forge += 1
		saveSoon(p)
		sendState(player)
		return true, "Tes armes sont affûtées : +" .. math.floor(p.forge * Config.ForgePower * 100 + 0.5) .. " % de dégâts à l'épée et à la lance."
	end
	function site.actions.travel(player, p, id)
		local goal = whole(id, 1, #Config.Relays) and Config.Relays[id]
		if not goal then return false, "Relais inconnu." end
		local here
		for i, relay in ipairs(Config.Relays) do if nearEnough(player, Vector3.new(relay.X, (relay.Y or 0) + 3, relay.Z), 32) then here = i end end
		if not here then return false, "Le relais est trop loin." end
		if here == id then return false, "Tu y es déjà." end
		if not p.seen[id] then return false, "Va d'abord là-bas à pied une fois." end
		local mission = p.mission and Config.Missions[p.mission.Id]
		if mission and mission.X and p.mission.N == 0 and flat(Vector3.new(goal.X, 0, goal.Z), Vector3.new(mission.X, 0, mission.Z)) < 150 then
			return false, "Ta mission se fait à pied : le relais refuse de porter ce colis."
		end
		if not pay(player, { Or = Config.TravelCost }) then return false, "Il te faut " .. Config.TravelCost .. " or." end
		local pos = Vector3.new(goal.X, (goal.Y or 0) + 4, goal.Z)
		stopClimbing(p.ent)
		pcall(function() player:RequestStreamAroundAsync(pos, 3) end)
		if not p.ent or not alive(p.ent) then return false, "Réessaie." end
		p.ent.model:PivotTo(CFrame.new(pos))
		return true, "Te voilà à destination : " .. goal.Name .. "."
	end
	-- Relais découverts et livraisons
	task.spawn(function()
		while true do
			task.wait(1)
			for player, p in pairs(table.clone(profiles)) do
				local e = p.ent
				if p.loaded and e and alive(e) and not p.dream then
					-- Filet de sécurité : passé sous la carte, on est remonté sur le sol au même endroit
					local at = e.root.Position
					local floor = at.X > 1010 and Config.Ground(at.X, at.Z) or 0
					if at.Y < floor - 14 then
						pcall(function() player:RequestStreamAroundAsync(Vector3.new(at.X, floor, at.Z), 3) end)
						if alive(e) then
							stopClimbing(e)
							e.root.AssemblyLinearVelocity = Vector3.zero
							e.model:PivotTo(CFrame.new(at.X, math.max(ground(at.X, at.Z) or floor, floor) + 5, at.Z))
							e.invuln = now() + 3
						end
					end
					for i, relay in ipairs(Config.Relays) do
						if not p.seen[i] and flat(e.root.Position, Vector3.new(relay.X, 0, relay.Z)) < 45 then
							p.seen[i] = true
							p.dirty = true
							tell(player, "Relais découvert : " .. relay.Name)
							sendState(player)
						end
					end
					local mission = p.mission and Config.Missions[p.mission.Id]
					if mission and mission.X and p.mission.N == 0 and flat(e.root.Position, Vector3.new(mission.X, 0, mission.Z)) < 60 then
						p.mission.Until = nil -- arrivé : le temps ne compte plus
						site.mission(player, mission.Id)
					end
				end
			end
		end
	end)
	return { whole = whole, atPlace = atPlace }
end

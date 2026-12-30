--!nocheck
-- Serveur : le journal. Le fil de l'histoire et les épreuves d'entrée avancent ici ; les contrats de l'Alliance restent dans Services.
return function(ctx)
	local j = {}
	local Config, tell, fxEvent, alive = ctx.Config, ctx.tell, ctx.fxEvent, ctx.alive
	local C = ctx.Cultivation

	-- Ce que l'on peut lire à tout moment sur un joueur
	local STATE = {
		Royaume = function(p) return p.cultivation.Realm end,
		Contrats = function(p) return p.quests.Faits end,
		Maison = function(p) return (p.faction or p.sect) and 1 or 0 end,
		Portes = function(p) return p.mazes and p.mazes.Zhuge and 1 or 0 end,
		Lecons = function(p)
			local n = 0
			for _ in pairs(p.hermits or {}) do n += 1 end
			return n
		end,
		Meridiens = function(p)
			local n = 0
			for _ in pairs(p.cultivation.Meridians) do n += 1 end
			return n
		end,
	}
	function j.unpack(p, data, int)
		local d = type(data.Quetes) == "table" and data.Quetes or {}
		p.quests = { Fil = int(d.Fil, 1, #Config.Story + 1) or 1, N = 0, Faits = int(d.Faits, 0, 1000000) or 0, Passe = {}, Suivi = table.find(Config.TrackOrder, d.Suivi) and d.Suivi or d.Suivi == "Rien" and "Rien" or "Fil" }
		local q = p.quests
		q.N = int(d.N, 0, Config.Story[q.Fil] and Config.Story[q.Fil].Need or 1) or 0
		for id in pairs(Config.Entries) do if type(d.Passe) == "table" and d.Passe[id] == true then q.Passe[id] = true end end
		local e = d.Entree
		if type(e) == "table" and type(e.Id) == "string" and Config.Entries[e.Id] then
			local step = int(e.Step, 1, #Config.Entries[e.Id] + 1) or 1
			q.Entree = { Id = e.Id, Step = step, N = int(e.N, 0, 1000) or 0 }
		end
		-- Une partie d'avant les quêtes : ce qui est déjà vécu ne se rejoue pas, et ne se paie pas deux fois
		p.catchUp = data.Quetes == nil and type(data.Birth) == "table" or nil
	end
	function j.pack(p, out)
		local q = p.quests
		out.Quetes = { Fil = q.Fil, N = q.N, Faits = q.Faits, Passe = q.Passe, Entree = q.Entree, Suivi = q.Suivi }
	end

	local function changed(player, p, big)
		p.dirty = true
		if big then ctx.saveSoon(p) end
		ctx.sendState(player)
	end
	-- Assis, le compte monte chaque seconde : on ne le renvoie que toutes les cinq
	local function counted(player, p, n, sitting) if not sitting or n % 5 == 0 then changed(player, p) end end
	local function near(e, at, r)
		local x, z = Config.QuestAt(at, e.root.Position.X, e.root.Position.Z)
		return x ~= nil and (e.root.Position.X - x) ^ 2 + (e.root.Position.Z - z) ^ 2 < r * r
	end
	-- Avancement d'une étape à cet instant ; nil si rien ne bouge
	local function measure(p, e, step, n)
		if step.Do == "Etat" then return math.min(step.Need, STATE[step.Key](p)) end
		if step.Do == "Aller" then return near(e, step.At, step.R) and 1 or n end
		if step.Do == "Mediter" then return e.meditating and near(e, step.At, step.R) and n + 1 or n end
		return n
	end
	function j.advance(player, p, free)
		local q = p.quests
		local step = Config.Story[q.Fil]
		if not step then return end
		q.Fil, q.N = q.Fil + 1, 0
		if free then return end
		if step.Gold then ctx.addRes(player, "Or", step.Gold) end
		p.rep += step.Rep or 0
		local after = Config.Story[q.Fil]
		fxEvent:FireClient(player, "quete", { Name = step.Name, Gold = step.Gold, Rep = step.Rep, Next = after and after.Text or Config.StoryEnd })
		changed(player, p, true)
	end
	local function entryStep(player, p)
		local e = p.quests.Entree
		local steps = Config.Entries[e.Id]
		e.Step, e.N = e.Step + 1, 0
		tell(player, steps[e.Step] and steps[e.Step].Text or "Épreuve réussie. Va écrire ton nom au registre")
		changed(player, p, true)
	end
	-- Un combat gagné, un défi, un raid : appelé avec le même nom que les contrats
	function j.event(player, p, key)
		local q = p.quests
		if not q or not p.birth then return end
		local step = Config.Story[q.Fil]
		if step and step.Do == "Battre" and step.Key == key then
			q.N += 1
			if q.N >= step.Need then j.advance(player, p) else changed(player, p) end
		end
		local e = q.Entree
		local now = e and Config.Entries[e.Id][e.Step]
		if now and now.Do == "Battre" and now.Key == key then
			e.N += 1
			if e.N >= now.Need then entryStep(player, p) else changed(player, p) end
		end
	end
	-- Avant d'écrire son nom : vrai si la maison ouvre son registre, sinon faux et ce qu'elle attend
	function j.entry(player, p, id)
		local q, steps = p.quests, Config.Entries[id]
		if not steps or q.Passe[id] or p.arts[id] then return true end -- qui a battu le maître n'a plus rien à prouver
		local e = q.Entree
		if not e or e.Id ~= id then
			q.Entree, q.Suivi = { Id = id, Step = 1, N = 0 }, "Entree"
			changed(player, p, true)
			return false, "« Montre d'abord qui tu es. » " .. steps[1].Text
		end
		local now = steps[e.Step]
		if now and now.Do == "Donner" then
			if not ctx.pay(player, now.Give) then return false, now.Text .. " Il manque : " .. Config.CostText(now.Give) .. "." end
			e.Step, e.N = e.Step + 1, 0
			now = steps[e.Step]
			changed(player, p, true)
		end
		if now then return false, now.Text end
		q.Passe[id], q.Entree = true, nil
		if q.Suivi == "Entree" then q.Suivi = "Fil" end
		changed(player, p, true)
		return true
	end
	function ctx.actions.quete(player, p, what)
		local q = p.quests
		if what == "laisser" then
			if not q.Entree then return false, "Aucune épreuve en cours." end
			q.Entree = nil
			if q.Suivi == "Entree" then q.Suivi = "Fil" end
			changed(player, p, true)
			return true, "Épreuve abandonnée. Leur registre reste ouvert."
		end
		if what ~= "Rien" and not table.find(Config.TrackOrder, what) then return false, "Quête inconnue." end
		q.Suivi = q.Suivi == what and "Rien" or what
		changed(player, p)
		return true, q.Suivi == "Rien" and "Plus aucun repère à l'écran." or "Le repère te montre le chemin."
	end

	function j.step(player, p, e, dt)
		p.questAt = (p.questAt or 0) + dt
		if p.questAt < 1 then return end
		p.questAt -= 1
		local q = p.quests
		if not p.birth or p.dream or not alive(e) then return end
		if p.catchUp then
			p.catchUp = nil
			local old = p.rep >= 60 or p.cultivation.Realm >= 4
			while true do
				local step = Config.Story[q.Fil]
				if not step or not (step.Do == "Etat" and STATE[step.Key](p) >= step.Need or old and (step.Do ~= "Etat" or step.Key == "Contrats")) then break end
				j.advance(player, p, true)
			end
			return changed(player, p)
		end
		local step = Config.Story[q.Fil]
		if step then
			local n = measure(p, e, step, q.N)
			if n >= (step.Need or 1) then
				j.advance(player, p)
			elseif n ~= q.N then
				q.N = n
				counted(player, p, n, step.Do == "Mediter")
			end
		end
		local entry = q.Entree
		local now = entry and Config.Entries[entry.Id][entry.Step]
		if now and now.Do ~= "Donner" then
			local n = measure(p, e, now, entry.N)
			if n >= (now.Need or 1) then
				entryStep(player, p)
			elseif n ~= entry.N then
				entry.N = n
				counted(player, p, n, now.Do == "Mediter")
			end
		end
		-- Contrats : méditer quelque part, ou arriver à temps
		local m = p.mission and Config.Missions[p.mission.Id]
		if m and p.mission.N < m.Need then
			if m.Sit and e.meditating and near(e, m.At, m.R) then
				p.mission.N += 1
				if p.mission.N >= m.Need then tell(player, m.Name .. " : c'est fait. Va chercher ta récompense à l'Alliance") end
				counted(player, p, p.mission.N >= m.Need and 0 or p.mission.N, true)
			elseif p.mission.Until and os.time() > p.mission.Until then
				p.mission = nil
				tell(player, "Trop tard : « " .. m.Name .. " » est perdu")
				changed(player, p, true)
			end
		end
	end
	function ctx.admin.quete(p, player)
		if not Config.Story[p.quests.Fil] then return "L'histoire est finie." end
		j.advance(player, p)
		return "Étape suivante de l'histoire."
	end
	return j
end

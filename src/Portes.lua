--!nocheck
-- Serveur : plaques d'identité, laissez-passer, gardes aux portes des sectes, audience des chefs.
local folder = game:GetService("ReplicatedStorage"):WaitForChild("Murim")
local F, C = require(folder:WaitForChild("Factions")), require(folder:WaitForChild("Cultivation"))
return function(ctx)
	local portes = {}
	local Config, now, tell, fxEvent, profiles, alive, flat = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive, ctx.flat
	local law, Folk = ctx.law, ctx.Folk
	local rng = Random.new()
	local GRACE = 10 -- secondes pour faire demi-tour une fois vu
	local orthodox = {}
	for _, id in ipairs(F.Orthodox) do orthodox[id] = true end

	-- Chaque porte : ses deux gardes et son chef, pris parmi les habitants
	local gates = {}
	for _, d in ipairs(Config.Domains) do gates[d.Id] = { D = d, Center = Config.DomainPoint(d, 0, 0, 0), At = Config.DomainPoint(d, 0, 0, -d.Front - 9), Guards = {}, Reach = d.Front - 12 } end
	for i, who in ipairs(Folk.List) do
		local g = who.House and gates[who.House]
		if g then
			if who.Extra.Master then g.Chief = i
			elseif who.Plan.Fixed and string.find(who.Job, "^Garde") then table.insert(g.Guards, i) end
		end
	end
	local function say(i, text) law.show({ { I = i, Kind = "Voit", Say = text, Free = now() } }) end
	local function guardSays(g, pos, text)
		local best, far
		for _, i in ipairs(g.Guards) do
			local gap = (Folk.List[i].Plan.Fixed.Position - pos).Magnitude
			if not far or gap < far then best, far = i, gap end
		end
		if best then say(best, text) end
	end

	--------------------------------------------------------------
	-- Qui a le droit d'entrer ? Renvoie la raison, ou nil.
	--------------------------------------------------------------
	function portes.right(p, id)
		local t = os.time()
		if F.Open[id] then return "Ouvert" end
		if p.faction and p.faction.Id == id then return "Plaque" end
		if (p.passes[id] or 0) > t then return "Passe" end
		if (p.passes.Alliance or 0) > t and not F.Outlaw[id] then return "Alliance" end
		if p.arts[id] then return "Vainqueur" end
		local family = p.birth and p.birth.Family and Config.Families[p.birth.Family]
		if family and (family.Id or family.Name) == id then return "Famille" end
		return nil
	end
	local GREET = { Plaque = "Plaque reconnue. Entre.", Passe = "Laissez-passer en règle. Entre.", Alliance = "Le sceau de l'Alliance. Entre, et tiens-toi bien.", Vainqueur = "Tu as battu notre maître. La porte t'est ouverte.", Famille = "Bienvenue chez toi.", Ouvert = "Pas de porte, pas de garde. Entre donc." }
	local function done(player, p)
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	local function grant(player, p, id, days)
		p.passes[id] = os.time() + days * 86400
		done(player, p)
	end
	-- On se présente au garde
	function portes.present(player, id)
		local p, g = profiles[player], gates[id]
		local e = p and p.ent
		if not p or not p.loaded or not e or not alive(e) or p.jail or p.dream or not p.birth or (e.root.Position - g.At).Magnitude > 60 then return end
		local pos, d = e.root.Position, g.D
		local function answer(text) guardSays(g, pos, text) end
		if p.feud then return answer("Pose ton arme d'abord !") end
		if (p.grudge[id] or 0) >= 1 then return answer("Toi ? Paie d'abord réparation, ou disparais.") end
		local right = portes.right(p, id)
		if right then
			if right == "Plaque" then fxEvent:FireClient(player, "plaque", { Id = id, Rank = p.faction.Rank }) end
			return answer(GREET[right])
		end
		if not F.Outlaw[id] and p.wanted > 0 then return answer("Ta tête est affichée à Luoyang. Dehors.") end
		if p.faction and p.faction.Id == "Culte" and orthodox[id] then return answer("Une plaque du Culte ! Recule, ou je sonne l'alarme.") end
		local mission = p.mission and Config.Missions[p.mission.Id]
		if mission and mission.Id == id then
			grant(player, p, id, 1)
			return answer("Une lettre pour nous ? Tiens, un laissez-passer pour la journée.")
		end
		if not F.Outlaw[id] and p.rep >= F.PassFame then
			grant(player, p, id, 1)
			return answer("J'ai entendu parler de toi. Voilà un laissez-passer, bon jusqu'à demain.")
		end
		-- Un inconnu paie : on annonce le prix, il se représente pour accepter
		local price = F.PassPrice[F.Outlaw[id] and "Ombre" or "Ecole"]
		if not e.toll or e.toll.Id ~= id or now() > e.toll.Until then
			e.toll = { Id = id, Until = now() + 20 }
			return answer((F.Outlaw[id] and "Péage : " or "Je ne te connais pas. Une offrande de ") .. price .. " or, et tu entres jusqu'à demain. Alors ?")
		end
		e.toll = nil
		if p.res.Or < price then return answer("Pas d'or, pas de porte.") end
		ctx.addRes(player, "Or", -price)
		grant(player, p, id, 1)
		tell(player, "Laissez-passer pour " .. d.Name .. ", jusqu'à demain")
		answer("Voilà ton laissez-passer. Ne le perds pas.")
	end

	--------------------------------------------------------------
	-- Entrer sans droit : il faut encore être vu
	--------------------------------------------------------------
	-- Chance par seconde qu'un membre remarque l'intrus. Le royaume et la discrétion comptent, l'allure et la nuit aussi.
	function portes.sight(p, e, id, job)
		local rank = string.find(job, "^Maître") and 5 or string.find(job, "^Ancien") and 4 or string.find(job, "^Garde") and 3 or 2
		local gap = rank + (C.SectSense[id] or 0) - C.Stealth(p.cultivation)
		local speed = Vector3.new(e.root.AssemblyLinearVelocity.X, 0, e.root.AssemblyLinearVelocity.Z).Magnitude
		local hour = Config.Hour(now())
		return math.clamp((0.16 + 0.05 * gap) * (speed > 22 and 1.8 or speed < 4 and 0.45 or 1) * ((hour > 21 or hour < 5) and 0.6 or 1), 0.01, 0.6)
	end
	local SEE = 64 -- portée du regard
	local function spotted(p, e, g, t)
		local pos = e.root.Position
		for i, who in ipairs(Folk.List) do
			if who.House == g.D.Id and Folk.Close(who, pos, SEE) then
				local s = Folk.Status[i]
				if not (s and s.Free > t) then
					local cf, _, _, kind = Folk.Now(i, t)
					local far = cf and (cf.Position - pos).Magnitude or SEE
					-- De près on ne rate rien ; à l'autre bout de la cour, il faut de bons yeux
					if far < SEE and kind ~= "Dort" and math.abs(cf.Position.Y - pos.Y) < 9 and rng:NextNumber() < portes.sight(p, e, g.D.Id, who.Job) * (1.2 - far / SEE) then return i end
				end
			end
		end
		return nil
	end
	-- Chaque seconde, pour chaque joueur en vie
	function portes.step(player, p, e, t)
		portes.wear(p, e)
		local pos, here = e.root.Position, nil
		if pos.X < 1012 or not p.birth then p.door = nil return end
		for _, g in pairs(gates) do
			if flat(pos, g.Center) < g.Reach + 60 then here = g break end
		end
		if not here then p.door = nil return end
		local id = here.D.Id
		local door = p.door
		if not door or door.Id ~= id then door = { Id = id } p.door = door end
		local right = portes.right(p, id)
		if flat(pos, here.Center) > here.Reach then
			-- Devant la porte : le garde interpelle une fois
			if door.Seen then
				door.Seen = nil
				tell(player, "Tu es ressorti à temps")
			end
			if (pos - here.At).Magnitude < 34 and not door.Hailed then
				door.Hailed = true
				if right == "Plaque" then
					fxEvent:FireClient(player, "plaque", { Id = id, Rank = p.faction.Rank })
					guardSays(here, pos, F.RankName(id, p.faction.Rank) .. ". Passe.")
				elseif not right and (p.grudge[id] or 0) < 1 then
					guardSays(here, pos, "Halte ! Ta plaque, ou ton laissez-passer.")
				end
			end
			return
		end
		if right or p.god or p.feud or p.duel then door.Seen = nil return end
		if door.Seen then
			if t - door.Seen >= GRACE then
				door.Seen = nil
				p.rep = math.max(0, p.rep - 1)
				law.offend(player, p, id, F.Intrusion)
				law.avenge(player, p, id, 0.4)
				tell(player, "L'alarme sonne : tu es un intrus")
			end
			return
		end
		if p.wary and t < p.wary then return end
		local i = spotted(p, e, here, t)
		if i then
			door.Seen = t
			say(i, "Un intrus ! Où est ta plaque ?")
			tell(player, "On t'a vu entrer sans plaque : ressors, tu as " .. GRACE .. " secondes")
		elseif not door.Quiet then
			door.Quiet = true
			tell(player, "Tu es entré sans te présenter. Personne ne t'a vu… pour l'instant")
		end
	end
	-- La plaque pend à la ceinture de celui qui sert une faction
	function portes.wear(p, e)
		local id = p.faction and p.faction.Id or nil
		if e.plaque == id then return end
		e.plaque = id
		local old = e.model:FindFirstChild("Plaque")
		if old then old:Destroy() end
		local torso = id and (e.model:FindFirstChild("LowerTorso") or e.model:FindFirstChild("Torso"))
		if not torso then return end
		local part = Instance.new("Part")
		part.Name, part.Size, part.Color, part.Material = "Plaque", Vector3.new(0.34, 0.6, 0.1), gates[id].D.Color:Lerp(Color3.fromRGB(60, 40, 26), 0.45), Enum.Material.Wood
		part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1 = torso, part
		weld.C0 = CFrame.new(torso.Size.X * 0.34, torso.Name == "Torso" and -0.85 or -0.2, -torso.Size.Z / 2 - 0.08)
		weld.Parent = part
		part.Parent = e.model
	end

	--------------------------------------------------------------
	-- L'audience d'un chef de secte, dans la salle du haut
	--------------------------------------------------------------
	function portes.chief(id) return gates[id].Chief and Folk.List[gates[id].Chief].Plan.Fixed.Position or nil end
	function portes.audience(player, id)
		local p, g = profiles[player], gates[id]
		local e = p and p.ent
		if not p or not p.loaded or not e or not alive(e) or p.jail or p.dream or not p.birth or (e.root.Position - portes.chief(id)).Magnitude > 26 then return end
		if p.feud then return end
		if (p.grudge[id] or 0) >= 10 then
			say(g.Chief, "Tu oses monter jusqu'ici ?")
			return law.avenge(player, p, id, 1)
		end
		if not portes.right(p, id) then say(g.Chief, "Tu es passé devant tous mes gardes. Intéressant. Parle.") else say(g.Chief, p.met[id] and "Encore toi. Parle." or "Tu es monté jusqu'ici. Parle.") end
		if not p.met[id] then
			p.met[id] = true
			tell(player, Config.Arts[id].Master .. " accepte de te recevoir : tu peux maintenant le défier, à la stèle")
			done(player, p)
		end
		fxEvent:FireClient(player, "panneau", "faction", id)
	end
	function portes.mayChallenge(player, p, d)
		if p.met[d.Id] or p.arts[d.Id] then return true end
		tell(player, Config.Arts[d.Id].Master .. " ne descend pas pour un inconnu. Monte d'abord lui demander audience, tout en haut du bâtiment principal")
		return false
	end
	-- Le sceau de l'Alliance ouvre toutes les portes honnêtes
	function portes.seal(player, p)
		if p.wanted > 0 then return false, "« Un homme recherché, avec mon sceau ? »" end
		if p.rep < F.SealFame then return false, "« Il faut " .. F.SealFame .. " de réputation pour porter mon sceau. »" end
		if (p.passes.Alliance or 0) > os.time() + 86400 then return false, "« Tu l'as déjà, mon sceau. »" end
		grant(player, p, "Alliance", 3)
		return true, "Laissez-passer de l'Alliance : trois jours, dans toutes les sectes honnêtes."
	end

	--------------------------------------------------------------
	-- Les invites, posées sur les gardes et devant les chefs
	--------------------------------------------------------------
	local function spot(name, pos, action, object, use)
		local model = ctx.Build.model(ctx.arena, name, true)
		local part = ctx.Build.part(model, Vector3.new(1, 1, 1), CFrame.new(pos), Color3.new(), Enum.Material.Wood, { Name = "Table", Transparency = 1, CanCollide = false, CanQuery = false })
		local prompt = ctx.Build.prompt(part, action, object, 0, 11)
		if prompt then prompt.Triggered:Connect(use) end
	end
	for _, d in ipairs(Config.Domains) do
		local g = gates[d.Id]
		for n, i in ipairs(g.Guards) do spot("Garde" .. n .. d.Id, Folk.List[i].Plan.Fixed.Position + Vector3.new(0, 3, 0), "Se présenter", "Garde", function(player) portes.present(player, d.Id) end) end
		if g.Chief then
			local cf = Folk.List[g.Chief].Plan.Fixed
			spot("Audience" .. d.Id, (cf * CFrame.new(0, 2.5, -4)).Position, "Demander audience", Config.Arts[d.Id].Master, function(player) portes.audience(player, d.Id) end)
		end
	end

	function portes.unpack(p, data, int)
		p.passes, p.met = {}, {}
		local a, b = type(data.Passes) == "table" and data.Passes or {}, type(data.Met) == "table" and data.Met or {}
		local most = os.time() + 3 * 86400
		p.passes.Alliance = int(a.Alliance, 0, most)
		for _, d in ipairs(Config.Domains) do
			p.passes[d.Id] = int(a[d.Id], 0, most)
			if b[d.Id] == true then p.met[d.Id] = true end
		end
	end
	return portes
end

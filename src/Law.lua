--!nocheck
-- Serveur : la loi de Luoyang, la rancune des maisons, les primes.
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
return function(S)
	local Config, Folk, addRes, alive, arena, atHQ, brain, buildHuman, ents, face, fiefs, fighters = S.Config, S.Folk, S.addRes, S.alive, S.arena, S.atHQ, S.brain, S.buildHuman, S.ents, S.face, S.fiefs, S.fighters
	local flat, foeFight, fxEvent, giveWeapon, ground, inRing, law, mayAttack, nearEnough, newEnt, now, ombres = S.flat, S.foeFight, S.fxEvent, S.giveWeapon, S.ground, S.inRing, S.law, S.mayAttack, S.nearEnough, S.newEnt, S.now, S.ombres
	local pay, play, portes, profiles, saveSoon, sendState, site, stopClimbing, stopMeditating, tell, town, walkAnim = S.pay, S.play, S.portes, S.profiles, S.saveSoon, S.sendState, S.site, S.stopClimbing, S.stopMeditating, S.tell, S.town, S.walkAnim

	------------------------------------------------------------------
	-- La loi de Luoyang : agressions, témoins, gardes, prison et mur des recherchés
	------------------------------------------------------------------
	function law.near(pos, reach) return flat(pos, Config.Plains) < (reach or 1150) end
	function law.jailed(p) return p ~= nil and p.jail ~= nil end

	-- Montre à tout le monde l'état des habitants qui ne suivent plus leur journée
	function law.show(list)
		for _, d in ipairs(list) do Folk.Status[d.I] = d end
		fxEvent:FireAllClients("folk", list)
	end
	function law.sync(player)
		local list, t = {}, now()
		for i, s in pairs(Folk.Status) do
			if s.Free + 8 > t then table.insert(list, s) else Folk.Status[i] = nil end
		end
		if #list > 0 then fxEvent:FireClient(player, "folk", list) end
	end
	-- Les passants proches se figent de peur, l'un d'eux appelle la garde
	function law.scare(pos, victim)
		local t, list = now(), {}
		for i, who in ipairs(Folk.List) do
			if #list >= 7 then break end
			if i ~= victim and not Folk.IsGuard(who) and not who.House and Folk.Close(who, pos, 40) then
				local s = Folk.Status[i]
				local cf = (not s or s.Free < t) and Folk.Now(i, t)
				if cf and flat(cf.Position, pos) < 24 then
					table.insert(list, { I = i, Kind = "Peur", At = cf, Free = t + 4 + #list % 3, Say = #list == 0 and "À la garde ! À la garde !" or nil })
				end
			end
		end
		if #list > 0 then law.show(list) end
	end

	function law.mark(player, p)
		player:SetAttribute("Prime", p.wanted)
		player:SetAttribute("Prison", p.jail or 0)
		law.stale = true
	end
	function law.crime(player, p, bounty, shame, text)
		p.wanted = math.min(Config.MaxWanted, p.wanted + bounty)
		p.rep = math.max(0, p.rep - shame)
		p.crimes += 1
		law.mark(player, p)
		saveSoon(p)
		sendState(player)
		tell(player, text .. " : ta tête vaut " .. p.wanted .. " or")
	end

	-- Un coup donné dans la foule. Le serveur sait où est chaque habitant : l'écran du joueur n'a rien à dire.
	function law.hit(e, range, angle, damage, max)
		local player = e.player
		local p = player and profiles[player]
		if not p or p.jail or p.dream then return end
		local origin, look, t = e.root.Position, e.root.CFrame.LookVector, now()
		look = Vector3.new(look.X, 0, look.Z)
		look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, -1)
		local minDot = math.cos(math.rad(math.min(angle, 360) / 2))
		local found = {}
		for i, who in ipairs(Folk.List) do
			local s = Folk.Status[i]
			if Folk.Close(who, origin, range + 40) and not (s and s.Free > t and (s.Kind == "Sonne" or s.Kind == "Parti")) then
				local cf = Folk.Now(i, t)
				if cf then
					local d = Vector3.new(cf.Position.X - origin.X, 0, cf.Position.Z - origin.Z)
					if d.Magnitude <= range + 1.5 and math.abs(cf.Position.Y + 3 - origin.Y) < 7 and (angle >= 360 or d.Magnitude < 2.5 or d.Unit:Dot(look) >= minDot) then
						table.insert(found, { I = i, CF = cf, D = d.Magnitude })
					end
				end
			end
		end
		table.sort(found, function(a, b) return a.D < b.D end)
		for k = 1, math.min(max, #found) do law.hurt(player, p, found[k].I, found[k].CF, damage) end
	end
	function law.hurt(player, p, i, cf, damage)
		local who, t = Folk.List[i], now()
		local pos = cf.Position + Vector3.new(0, 3, 0)
		local duel = who.House and site.dueling and site.dueling[who.House]
		if duel then return end -- pendant un défi, les spectateurs s'écartent tout seuls
		if p.ent then p.ent.fought = t end
		fxEvent:FireAllClients("spark", { Pos = pos })
		if who.Hermit then return town.maitres.struck(player, p, who.Hermit, pos) end
		if who.House then return law.affront(player, p, i, cf, damage) end
		if Folk.IsGuard(who) then
			-- Un garde ne se laisse pas faire : il dégaine
			law.crime(player, p, Config.Crimes.Garde, 3, "Tu frappes un garde")
			law.summon(player, p, i, cf)
			law.chase(player, p, 0.5)
			return
		end
		local h = law.health[i]
		if not h or t - h.T > 60 then h = { HP = Config.FolkHealth, T = t } end
		law.health[i] = h
		damage = math.max(1, math.floor(damage + 0.5))
		local fresh = h.HP == Config.FolkHealth
		h.HP, h.T = h.HP - damage, t
		fxEvent:FireAllClients("pop", { Pos = pos + Vector3.new(0, 2, 0), Text = tostring(damage), Style = "hit" })
		if h.HP <= 0 then
			law.health[i] = nil
			law.show({ { I = i, Kind = "Sonne", At = cf, Free = t + Config.KoTime } })
			law.crime(player, p, Config.Crimes.Ko, 6, "Tu as assommé " .. who.Name)
		else
			law.show({ { I = i, Kind = "Peur", At = cf, Free = t + 6, Say = fresh and "Aïe ! Au secours !" or nil } })
			law.crime(player, p, fresh and Config.Crimes.Coup or 5, fresh and 2 or 0, "Agression")
		end
		law.scare(cf.Position, i)
		if not law.near(cf.Position) then return end -- loin de Luoyang, pas de garde : seule la prime reste
		law.chase(player, p, law.near(cf.Position, 330) and 2.5 or 9)
	end

	-- Gardes : de vrais combattants, envoyés par la ville
	local GUARD = { Tier = 2, Qi = "Alliance", Weapon = "Lance", Light = 7, Heavy = 13, Health = 130, Speed = 19, Color = Color3.fromRGB(200, 60, 50) }
	-- Le chef de l'Alliance : si on lève la main sur lui, il se lève
	local CHIEF = { Tier = 4, Qi = "Alliance", Title = "Chef de l'Alliance", Cloth = Color3.fromRGB(46, 58, 110), Name = "Neuf bannières", Weapon = "Epee", Light = 13, Heavy = 24, Tech = 34, TechDelay = 6, Color = Color3.fromRGB(235, 235, 245), Seed = 909, Shape = 1, Health = 560, Speed = 21, Boss = true }
	local CAPTAIN = { Tier = 3, Qi = "Alliance", Name = "Lance du Tigre blanc", Weapon = "Lance", Light = 10, Heavy = 18, Tech = 26, TechDelay = 7, Color = Color3.fromRGB(235, 235, 245), Seed = 1313, Shape = 2, Health = 280, Speed = 21, Boss = true }
	function law.armour(model, captain)
		local iron, cloth, gold = Color3.fromRGB(66, 68, 80), captain and Color3.fromRGB(150, 36, 36) or Color3.fromRGB(46, 58, 92), Color3.fromRGB(205, 160, 65)
		local function piece(limb, size, offset, color, material)
			local host = model:FindFirstChild(limb)
			if not host then return end
			local q = Instance.new("Part")
			q.Size, q.Color, q.Material = size, color, material or Enum.Material.Metal
			q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
			q.CFrame = host.CFrame * offset
			q.Parent = model
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = host, q, q
		end
		piece("Head", Vector3.new(1.4, 0.7, 1.4), CFrame.new(0, 0.55, 0), iron)
		piece("Head", Vector3.new(0.14, captain and 1.3 or 0.6, 0.6), CFrame.new(0, 1.3, 0), Color3.fromRGB(190, 36, 36), Enum.Material.Fabric)
		piece("Head", Vector3.new(1.5, 0.8, 0.25), CFrame.new(0, 0, 0.7), iron)
		for k = 0, 2 do piece("UpperTorso", Vector3.new(2.12, 0.42, 1.16), CFrame.new(0, 0.5 - k * 0.48, 0), k % 2 == 0 and iron or cloth) end
		piece("UpperTorso", Vector3.new(0.8, 0.8, 0.12), CFrame.new(0, 0.2, -0.62) * CFrame.Angles(0, 0, math.pi / 4), gold)
		piece("LowerTorso", Vector3.new(2.1, 1.3, 1.15), CFrame.new(0, -0.6, 0), cloth, Enum.Material.Fabric)
		for _, limb in ipairs({ "RightUpperArm", "LeftUpperArm" }) do piece(limb, Vector3.new(1.25, 0.6, 1.25), CFrame.new(0, 0.5, 0), iron) end
	end
	function law.count(player, house)
		local all, mine = 0, 0
		for g in pairs(law.guards) do
			if (g.house ~= nil) == (house ~= nil) then all += 1 end
			if g.law == player and g.house == house then mine += 1 end
		end
		return mine, all
	end
	-- L'apparence exacte de l'habitant i, la même que sur l'écran des joueurs (module Habitants)
	function law.look(i)
		local who = Folk.List[i]
		return { Seed = i * 3 + 1, Job = who.Extra.Style or who.Job, Scale = who.Extra.Scale }
	end
	-- Un garde en faction quitte son poste et devient un combattant
	function law.summon(player, p, i, cf)
		local t = now()
		law.show({ { I = i, Kind = "Parti", At = cf, Free = t + 90 } })
		task.spawn(law.run, player, p, Folk.List[i].Job == "Garde" and GUARD or Folk.List[i].Job == "Chef de l'Alliance" and CHIEF or CAPTAIN, cf + Vector3.new(0, 3, 0), nil, law.look(i))
	end
	function law.level(p) return p.wanted >= 300 and 3 or p.wanted >= 100 and 2 or 1 end
	function law.chase(player, p, delay)
		local c = p.hunt
		if c then
			c.Seen = now()
			return
		end
		c = { Seen = now() + delay }
		p.hunt = c
		task.delay(delay, function()
			if p.hunt ~= c or profiles[player] ~= p or p.jail or p.wanted <= 0 then
				if p.hunt == c then p.hunt = nil end
				return
			end
			tell(player, "La garde arrive !")
			-- D'abord les gardes les plus proches, puis des renforts
			local e = p.ent
			if not e or not alive(e) then return end
			local near, t = {}, now()
			for i, who in ipairs(Folk.List) do
				local s = Folk.Status[i]
				if who.Job == "Garde" and Folk.Close(who, e.root.Position, 110) and not (s and s.Free > t) then
					local cf = Folk.Now(i, t)
					local d = cf and flat(cf.Position, e.root.Position) or math.huge
					if d < 110 then table.insert(near, { I = i, CF = cf, D = d }) end
				end
			end
			table.sort(near, function(a, b) return a.D < b.D end)
			local mine, all = law.count(player)
			local need = math.min(1 + law.level(p) - mine, Config.MaxGuards - all)
			for k = 1, need do
				if near[k] then
					law.summon(player, p, near[k].I, near[k].CF)
				else
					local a = k * 2.4
					local at = e.root.Position + Vector3.new(math.cos(a) * 34, 3, math.sin(a) * 34)
					task.spawn(law.run, player, p, k == need and law.level(p) == 3 and CAPTAIN or GUARD, CFrame.new(at))
				end
			end
		end)
	end
	-- Le pas léger : un garde bloqué bondit près du fuyard
	function law.leap(e, target)
		local from, back = target.root.Position, target.root.CFrame.LookVector * -6
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { fighters, target.model }
		local wall = Workspace:Raycast(from, back, params)
		local goal = wall and from + (wall.Position - from) * 0.6 or from + back
		fxEvent:FireAllClients("leap", { From = e.root.Position, To = goal })
		e.model:PivotTo(CFrame.new(goal + Vector3.new(0, 2, 0)))
		e.root.AssemblyLinearVelocity = Vector3.zero
	end
	function law.run(player, p, spec, at, house, look)
		local ok, model, hum, root = pcall(buildHuman, spec.Title or spec.Boss and "Capitaine de la garde" or "Garde de Luoyang", spec.Cloth or spec.Boss and Color3.fromRGB(130, 34, 34) or Color3.fromRGB(46, 58, 92), Color3.fromRGB(36, 32, 40), spec.Health, spec.Speed, at)
		if not ok or not hum or not root then
			warn("[Murim] Un garde n'a pas pu apparaître :", model)
			return
		end
		model.Parent = fighters
		pcall(function() root:SetNetworkOwner(nil) end)
		local e = newEnt(model, hum, root, nil)
		e.law, e.boss, e.hitBy, e.nextTech, e.house = player, spec.Boss, {}, now() + 3, house
		law.guards[e] = true
		look = look or spec.Look or { Job = spec.Boss and "Capitaine de la garde" or "Garde", Seed = math.random(1, 900) }
		if not town.skin(e, look, spec.Weapon, house) and not house then pcall(law.armour, model, spec.Boss) end
		giveWeapon(e, spec.Weapon)
		play(e, "Idle")
		local rng = Random.new()
		local stuckAt, best = now(), math.huge
		while alive(e) do
			task.wait(0.12)
			local target = p.ent
			if profiles[player] ~= p or p.jail or not target or not alive(target) then break end
			local hunt = p.hunt
			if house then
				hunt = p.feud
				if not hunt or hunt.Id ~= house or not p.grudge[house] or flat(target.root.Position, hunt.Center) > hunt.Reach then break end
			elseif p.wanted <= 0 or not hunt or not law.near(target.root.Position) then
				break
			end
			local t, dist = now(), (target.root.Position - root.Position).Magnitude
			if dist < 90 then hunt.Seen = math.max(hunt.Seen, t) end
			local moving = false
			if t < e.stun then
				hum:MoveTo(root.Position)
				stuckAt = t
			elseif brain.far(e, target, spec, rng, dist) then
				stuckAt = t
			elseif dist > 7 then
				if dist < best - 2 or dist > best + 25 then best, stuckAt = dist, t end
				if (t - stuckAt > 3 and dist < 90) or root.Position.Y < target.root.Position.Y - 60 then
					law.leap(e, target)
					best, stuckAt = math.huge, t
				elseif dist > 13 or mayAttack(e, target) then
					hum:MoveTo(target.root.Position)
					moving = true
				else
					hum:MoveTo(root.Position)
					face(e, target)
					stuckAt = t
				end
			else
				best, stuckAt = math.huge, t
				if mayAttack(e, target) then
					foeFight(e, target, spec, rng)
					task.wait(rng:NextNumber(0.1, 0.4))
				end
			end
			walkAnim(e, moving)
		end
		ents[model] = nil
		law.guards[e] = nil
		hum:MoveTo(root.Position)
		walkAnim(e, false)
		if hum.Health <= 0 and profiles[player] == p and e.hitBy[player] then
			if house then law.offend(player, p, house, Config.Grudge.Ko) else law.crime(player, p, Config.Crimes.GardeKo, 5, "Un garde est à terre") end
		end
		task.wait(hum.Health <= 0 and 3 or 2)
		model:Destroy()
	end

	------------------------------------------------------------------
	-- Les rancunes : frapper un membre d'une secte, c'est se faire rechercher par elle
	------------------------------------------------------------------
	law.house = {}
	for _, d in ipairs(Config.Domains) do law.house[d.Id] = d end
	function law.remember(player, p)
		local list = {}
		for id, n in pairs(p.grudge) do if n >= 1 then table.insert(list, { id, math.ceil(n) }) end end
		table.sort(list, function(a, b) return a[2] > b[2] or a[2] == b[2] and a[1] < b[1] end)
		for i, g in ipairs(list) do list[i] = g[1] .. ":" .. g[2] end
		local text = table.concat(list, ",")
		if player:GetAttribute("Rancune") ~= text then player:SetAttribute("Rancune", text) end
	end
	function law.offend(player, p, id, points)
		fiefs.betray(player, p, id)
		local had = p.grudge[id] or 0
		p.grudge[id] = math.min(Config.Grudge.Max, had + points)
		law.remember(player, p)
		saveSoon(p)
		local name = law.house[id].Name
		if had < 1 then
			tell(player, "Tu es recherché par : " .. name)
		elseif had < Config.Grudge.Hunters and p.grudge[id] >= Config.Grudge.Hunters then
			p.ambush = now() + 60
			tell(player, name .. " envoie ses chasseurs après toi")
		end
	end
	-- Un combattant de la maison, selon son rang
	function law.warrior(id, job, i)
		local art, cloth = Config.Arts[id], Config.Outfits[id].A
		local k = art.Power
		local master = string.find(job, "^Maître") ~= nil
		local elder = string.find(job, "^Ancien") ~= nil
		local guard = string.find(job, "^Garde") ~= nil or string.find(job, "^Chasseur") ~= nil
		local inner = i ~= nil and not master and not elder and not guard and i % 3 == 0 -- un disciple sur trois est déjà de la cour intérieure
		local spec = {
			Tier = master and 4 or elder and 3 or (guard or inner) and 2 or 1, Qi = id,
			Title = master and art.Master or inner and "Disciple interne · " .. law.house[id].Name or string.match(job, "^%S+") .. " · " .. law.house[id].Name, Cloth = cloth, Weapon = art.Weapon, Color = law.house[id].Color,
			Health = math.floor((master and 420 or elder and 170 or guard and 115 or inner and 105 or 85) * k), Light = (master and 10 or elder and 8 or guard and 7 or 6) * k, Heavy = (master and 18 or elder and 14 or guard and 12 or 10) * k,
			Speed = master and 27 or elder and 23 or inner and 20 or 18, -- le royaume se voit dans les jambes
			Look = { Job = (master and "Maître " or elder and "Ancien " or guard and "Garde " or "Disciple ") .. id, Seed = i and i * 3 + 1 or math.random(1, 900) },
		}
		if master then spec.Boss, spec.Tech, spec.TechDelay, spec.Name, spec.Seed, spec.Shape = true, 26 * k, 7, art.Tech, #id * 311, #id % 6 + 1 end
		return spec
	end
	-- Un membre de la maison quitte ce qu'il faisait et se jette dans le combat
	function law.rise(player, p, i, cf)
		local who = Folk.List[i]
		law.show({ { I = i, Kind = "Parti", At = cf, Free = now() + 60 } })
		task.spawn(law.run, player, p, law.warrior(who.House, who.Job, i), cf + Vector3.new(0, 3, 0), who.House, law.look(i))
	end
	function law.affront(player, p, i, cf, damage)
		local who = Folk.List[i]
		fxEvent:FireAllClients("pop", { Pos = cf.Position + Vector3.new(0, 5, 0), Text = tostring(math.max(1, math.floor(damage + 0.5))), Style = "hit" })
		law.offend(player, p, who.House, Config.Grudge.Coup)
		p.rep = math.max(0, p.rep - 1)
		law.avenge(player, p, who.House, 1.2)
		-- Il ne tombe pas : il se défend
		local mine, all = law.count(player, who.House)
		if p.feud and p.feud.Id == who.House and mine < 5 and all < 24 then
			law.rise(player, p, i, cf)
		else
			law.show({ { I = i, Kind = "Peur", At = cf, Free = now() + 5 } })
		end
	end
	-- Toute la maison se met en chasse. ambush : ses chasseurs l'ont rattrapé loin de chez eux.
	function law.avenge(player, p, id, delay, ambush)
		local e = p.ent
		if not e or not alive(e) then return end
		local c = p.feud
		if c then
			if c.Id == id then c.Seen = math.max(c.Seen, now()) end
			return
		end
		local d = law.house[id]
		local center = Config.DomainPoint(d, 0, 0, 0)
		local reach = Config.Vengeful[id] or d.R + 140
		if ambush or flat(e.root.Position, center) > reach then center, reach = e.root.Position, 240 end
		c = { Id = id, Center = center, Reach = reach, Seen = now() + delay }
		p.feud = c
		task.delay(delay, function()
			if p.feud ~= c or profiles[player] ~= p then return end
			e = p.ent
			if p.jail or not p.grudge[id] or not e or not alive(e) then
				p.feud = nil
				return
			end
			tell(player, ambush and "Embuscade ! " .. d.Name .. " t'a retrouvé" or d.Name .. " se lève contre toi !")
			local grudge, near, t = p.grudge[id], {}, now()
			if not ambush then
				for i, who in ipairs(Folk.List) do
					local s = Folk.Status[i]
					if who.House == id and not (s and s.Free > t) and (grudge >= 300 or not string.find(who.Job, "^Maître")) and Folk.Close(who, e.root.Position, 90) then
						local cf = Folk.Now(i, t)
						local far = cf and (cf.Position - e.root.Position).Magnitude or math.huge
						if far < 90 then table.insert(near, { I = i, CF = cf, D = far }) end
					end
				end
				table.sort(near, function(a, b) return a.D < b.D end)
			end
			local mine, all = law.count(player, id)
			local level = grudge >= 300 and 3 or grudge >= 100 and 2 or 1
			for k = 1, math.min(1 + level - mine, 24 - all) do
				if near[k] then
					law.rise(player, p, near[k].I, near[k].CF)
				else
					local a = k * 2.4
					local x, z = e.root.Position.X + math.cos(a) * 32, e.root.Position.Z + math.sin(a) * 32
					local y = ground(x, z) or e.root.Position.Y
					if math.abs(y - e.root.Position.Y) > 30 then y = e.root.Position.Y end
					task.spawn(law.run, player, p, law.warrior(id, k == 1 and level == 3 and "Ancien" or ambush and "Chasseur" or "Garde"), CFrame.new(x, math.max(y, e.root.Position.Y - 3) + 3, z), id)
				end
			end
		end)
	end
	-- Battu par une secte : elle ne tue pas, elle humilie
	function law.spare(player, p, id)
		local e, d = p.ent, law.house[id]
		if not e then return end
		local home = Config.DomainPoint(d, 0, 0, 0)
		local loss = math.min(p.res.Or, 80, math.floor(p.res.Or * 0.1))
		if loss > 0 then addRes(player, "Or", -loss) end
		p.grudge[id] = math.floor((p.grudge[id] or 0) / 2)
		if p.grudge[id] < 10 then p.grudge[id] = nil end
		p.feud, p.wary = nil, now() + 60
		e.invuln = now() + 5
		e.hum.Health = math.max(1, e.hum.MaxHealth * 0.4)
		law.remember(player, p)
		saveSoon(p)
		sendState(player)
		stopClimbing(e)
		if flat(e.root.Position, home) < d.R + 60 then
			local out = Config.DomainPoint(d, 0, 0, -d.Front - 40)
			local y = math.max(ground(out.X, out.Z) or out.Y, Config.Ground(out.X, out.Z))
			e.root.AssemblyLinearVelocity = Vector3.zero
			e.model:PivotTo(CFrame.new(out.X, y + 4, out.Z))
			tell(player, "On te jette devant la porte" .. (loss > 0 and ", la bourse plus légère : -" .. loss .. " or" or ""))
		else
			tell(player, "« Que ça te serve de leçon. »" .. (loss > 0 and " Ils prennent " .. loss .. " or" or ""))
		end
	end
	-- Chaque seconde : l'oubli, la fuite, les visages reconnus, les embuscades
	function law.brood(player, p, e, t)
		local c = p.feud
		if c then
			if flat(e.root.Position, c.Center) > c.Reach or t - c.Seen > 14 then
				p.feud, p.wary = nil, t + 25
				tell(player, "Tu as semé tes poursuivants. " .. law.house[c.Id].Name .. " n'oublie pas.")
			elseif t - c.Seen > 4 and law.count(player, c.Id) == 0 then
				p.feud, p.wary = nil, t + 10
			end
			return
		end
		local worst, most, gone = nil, 0, false
		for id, n in pairs(p.grudge) do
			n = math.max(fiefs.floor(p, id), n - Config.Grudge.Fade / 60)
			if n <= 0 then
				p.grudge[id], gone = nil, true
				tell(player, law.house[id].Name .. " t'a oublié")
				saveSoon(p)
			else
				p.grudge[id] = n
				if n > most then worst, most = id, n end
			end
		end
		if worst or gone then law.remember(player, p) end
		p.wary = p.wary or t + 60 -- on ne tombe pas dans une embuscade en arrivant dans le jeu
		if not worst or t < p.wary or p.god then return end
		local pos = e.root.Position
		for id, n in pairs(p.grudge) do
			if n >= 10 and flat(pos, Config.DomainPoint(law.house[id], 0, 0, 0)) < law.house[id].R + 60 then
				for i, who in ipairs(Folk.List) do
					local s = Folk.Status[i]
					if who.House == id and not (s and s.Free > t) and Folk.Close(who, pos, 32) then
						local cf = Folk.Now(i, t)
						if cf and flat(cf.Position, pos) < 32 and math.abs(cf.Position.Y - pos.Y) < 14 then
							law.show({ { I = i, Say = "C'est toi ! Tu as osé revenir !", Kind = "Voit", Free = t } })
							law.avenge(player, p, id, 1)
							return
						end
					end
				end
				return -- chez eux, on se fait repérer ; pas d'embuscade
			end
		end
		-- Les chasseurs attendent un endroit désert, jamais la ville ni ta secte
		if most >= Config.Grudge.Hunters and t > (p.ambush or 0) and p.birth and pos.X > 1010 and not law.near(pos, 380) and not atHQ(e) and not p.hunt then
			for _, d in ipairs(Config.Domains) do if flat(pos, Config.DomainPoint(d, 0, 0, 0)) < d.R + 40 then return end end
			p.ambush = t + (Config.Vengeful[worst] and 240 or 420)
			law.avenge(player, p, worst, 0.6, true)
		end
	end
	-- Présenter ses excuses, la bourse ouverte, devant leur porte
	function site.actions.pardon(player, p, id)
		local d = type(id) == "string" and law.house[id]
		local n = d and p.grudge[id]
		if not n then return false, "Cette secte ne te reproche rien." end
		if p.feud then return false, "Trop tard pour parler : ils te poursuivent !" end
		if not nearEnough(player, Config.DomainPoint(d, 0, 3, -d.Front), 60) then return false, "Va devant la porte de " .. d.Name .. " pour payer réparation." end
		local cost = { Or = math.max(10, math.ceil(n)) }
		if not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
		p.grudge[id] = nil
		law.remember(player, p)
		saveSoon(p)
		sendState(player)
		return true, "Réparation acceptée. " .. d.Name .. " ne te cherche plus."
	end

	-- Prison
	function law.cell(p) return Config.Cells[(p.cell or 1)] end
	function law.lock(p)
		local e = p.ent
		if not e or not alive(e) then return end
		stopClimbing(e)
		stopMeditating(e)
		e.blocking, e.guard, e.buffer = false, false, ""
		e.token += 1
		e.cast = 0
		e.model:SetAttribute("Garde", false)
		pcall(function() e.player:RequestStreamAroundAsync(law.cell(p), 3) end)
		if p.jail and alive(e) then
			e.root.AssemblyLinearVelocity = Vector3.zero
			e.model:PivotTo(CFrame.new(law.cell(p)))
		end
	end
	function law.arrest(player, p, by, short)
		if p.jail then return end
		local seconds = math.clamp(math.floor(p.wanted * 0.6), Config.JailMin, Config.JailMax)
		if short then seconds = math.max(Config.JailMin, math.floor(seconds / 2)) end
		p.jail, p.hunt = os.time() + seconds, nil
		-- La cellule la moins remplie
		local count = {}
		for _, other in pairs(profiles) do if other ~= p and other.jail then count[other.cell or 1] = (count[other.cell or 1] or 0) + 1 end end
		p.cell = 1
		for i = 2, #Config.Cells do if (count[i] or 0) < (count[p.cell] or 0) then p.cell = i end end
		local e = p.ent
		if e then
			e.invuln = now() + 4
			e.hum.Health = e.hum.MaxHealth
		end
		law.mark(player, p)
		saveSoon(p)
		law.lock(p)
		fxEvent:FireAllClients("tell", by and by.DisplayName .. " a capturé " .. player.DisplayName .. ", recherché pour " .. p.wanted .. " or" or player.DisplayName .. " est en prison à Luoyang")
	end
	function law.free(player, p, text)
		local inside = p.jail ~= nil
		p.jail, p.wanted, p.hunt = nil, 0, nil
		law.mark(player, p)
		saveSoon(p)
		sendState(player)
		if inside and p.ent and alive(p.ent) then p.ent.model:PivotTo(CFrame.new(Config.JailExit)) end
		if text then tell(player, text) end
	end
	-- Le coup de grâce ne tue pas un recherché : il l'arrête. Renvoie true si c'est le cas.
	function law.fall(a, b, damage)
		local p = b.player and profiles[b.player]
		if not p or b.hum.Health > damage then return false end
		if a.house then
			law.spare(b.player, p, a.house)
			return true
		end
		if a.player and not inRing(b.root.Position) then town.line.collect(a.player, b.player, p) end
		if p.wanted <= 0 then return false end
		if a.law then
			law.arrest(b.player, p)
			return true
		end
		if a.player and not inRing(b.root.Position) then
			-- Un chasseur de primes : il touche ce que le criminel peut payer
			local prize = math.min(p.wanted, p.res.Or)
			addRes(b.player, "Or", -prize)
			addRes(a.player, "Or", prize)
			local hunter = profiles[a.player]
			if prize > 0 then hunter.rep += 2 end
			saveSoon(hunter)
			sendState(a.player)
			law.arrest(b.player, p, a.player)
			tell(a.player, "Prime touchée : +" .. prize .. " or")
			return true
		end
		return false
	end
	-- Un recherché peut être attaqué dans les Plaines, et il a le droit de se défendre contre qui l'a frappé
	function law.price(p) return math.max(p.wanted, p.line.Prize) end
	function law.outlaw(a, b)
		local pa, pb = profiles[a.player], profiles[b.player]
		if not pa or not pb or pa.jail or pb.jail or not law.near(b.root.Position) then return false end
		if law.price(pb) >= Config.OutlawAt then return true end
		return law.price(pa) >= Config.OutlawAt and (a.huntedBy and a.huntedBy[b.player] or 0) > now()
	end

	function site.actions.fine(player, p, how)
		if p.wanted <= 0 and not p.jail then return false, "Ton nom est propre. Reste comme ça." end
		if not p.jail and not nearEnough(player, Config.CitySpot("Garde"), 34) then return false, "Le poste de garde est trop loin." end
		if how == "rendre" then
			if p.jail then return false, "Tu es déjà en cellule." end
			law.arrest(player, p, nil, true)
			return true, "Tu te rends : ta peine est réduite de moitié."
		end
		local cost = { Or = math.max(10, p.wanted) }
		if not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
		law.free(player, p)
		return true, "Amende payée. Le capitaine déchire ton affiche."
	end

	-- Chaque seconde : fin de peine, fuite réussie, garde qui reconnaît un visage
	function law.tick()
		local t = now()
		for player, p in pairs(table.clone(profiles)) do
			local e = p.ent
			if p.loaded and e and alive(e) and not p.dream then
				if p.jail then
					if os.time() >= p.jail then
						law.free(player, p, "Tu as purgé ta peine. Marche droit.")
					elseif (e.root.Position - law.cell(p)).Magnitude > 9 then
						law.lock(p)
					end
				else
					law.brood(player, p, e, t)
					ombres.back(player, p, e)
					portes.step(player, p, e, t)
					ombres.step(player, p, e, t)
				end
				if p.jail then
					p.feud = nil
				elseif p.hunt then
					if t - p.hunt.Seen > 14 or not law.near(e.root.Position) then
						p.hunt = nil
						p.calm = t + 25
						tell(player, "Tu as semé la garde. Ton affiche est sur le mur des recherchés.")
					elseif law.count(player) == 0 and t - p.hunt.Seen > 4 then
						p.hunt = nil -- tous à terre : des renforts viendront s'il reste en vue
						p.calm = t + 12
					end
				elseif p.wanted > 0 and t > (p.calm or 0) and law.near(e.root.Position) then
					for i, who in ipairs(Folk.List) do
						local s = Folk.Status[i]
						if Folk.IsGuard(who) and Folk.Close(who, e.root.Position, 32) and not (s and s.Free > t) then
							local cf = Folk.Now(i, t)
							if cf and flat(cf.Position, e.root.Position) < 32 and math.abs(cf.Position.Y - e.root.Position.Y) < 14 then
								law.show({ { I = i, Say = "C'est le visage de l'affiche !", Kind = "Voit", Free = t } })
								law.chase(player, p, 1)
								break
							end
						end
					end
				end
			end
		end
	end

	-- Le mur des recherchés : les joueurs présents, puis les plus recherchés de tous les serveurs
	do
		local ok, result = pcall(function() return DataStoreService:GetOrderedDataStore("Murim_Recherches_v1") end)
		law.store = ok and result or nil
	end
	law.names, law.far, law.posted = {}, {}, {}
	function law.publish(player, p)
		if not law.store or not p.canSave or p.posted == p.wanted then return end
		local value = p.wanted
		local ok = pcall(function()
			if value > 0 then law.store:SetAsync(tostring(player.UserId), value) else law.store:RemoveAsync(tostring(player.UserId)) end
		end)
		if ok then p.posted = value end
	end
	function law.refresh()
		if not law.store then return end
		local ok, page = pcall(function() return law.store:GetSortedAsync(false, 12):GetCurrentPage() end)
		if not ok then return end
		local far = {}
		for _, row in ipairs(page) do
			local id = tonumber(row.key)
			if id and id > 0 and type(row.value) == "number" and row.value > 0 then
				if not law.names[id] then
					local fine, name = pcall(function() return Players:GetNameFromUserIdAsync(id) end)
					law.names[id] = fine and name or nil
				end
				if law.names[id] then table.insert(far, { Id = id, Name = law.names[id], Prize = row.value }) end
			end
		end
		law.far, law.stale = far, true
	end
	function law.list()
		local out, here = {}, {}
		for player, p in pairs(profiles) do
			here[player.UserId] = true
			if p.loaded and p.wanted + p.line.Prize > 0 then table.insert(out, { Id = player.UserId, Name = player.DisplayName, Prize = p.wanted + p.line.Prize, Caught = p.jail ~= nil, Here = true }) end
		end
		for _, row in ipairs(law.far) do if not here[row.Id] then table.insert(out, row) end end
		table.sort(out, function(a, b) return a.Prize > b.Prize end)
		return out
	end
	function law.poster(sheet, row)
		local old = sheet:FindFirstChild("Avis")
		if old then old:Destroy() end
		sheet.Transparency = row and 0 or 1
		if not row then return end
		local g = Instance.new("SurfaceGui")
		g.Name, g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance = "Avis", Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(270, 280), 0.6, 120
		local ink = Color3.fromRGB(52, 30, 24)
		local function line(y, h, text, color, font)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency, l.Position, l.Size = 1, UDim2.new(0, 10, 0, y), UDim2.new(1, -20, 0, h)
			l.Text, l.TextColor3, l.Font, l.TextScaled = text, color or ink, font or Enum.Font.GothamBlack, true
			l.Parent = g
			return l
		end
		line(8, 40, "RECHERCHÉ", Color3.fromRGB(160, 30, 28))
		local photo = Instance.new("ImageLabel")
		photo.AnchorPoint, photo.Position, photo.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 52), UDim2.new(0, 140, 0, 140)
		photo.BackgroundColor3, photo.BorderSizePixel = Color3.fromRGB(206, 184, 140), 0
		photo.Image, photo.ImageColor3 = "rbxthumb://type=AvatarBust&id=" .. row.Id .. "&w=180&h=180", Color3.fromRGB(255, 236, 206)
		photo.Parent = g
		line(196, 34, row.Name, ink, Enum.Font.GothamBold)
		line(232, 40, row.Prize .. " or", Color3.fromRGB(130, 84, 20))
		if row.Caught then
			local stamp = line(100, 50, "ARRÊTÉ", Color3.fromRGB(190, 24, 24))
			stamp.Rotation, stamp.BackgroundTransparency, stamp.BackgroundColor3, stamp.ZIndex = -18, 0.15, Color3.fromRGB(240, 224, 190), 3
		end
		g.Parent = sheet
	end
	function law.draw()
		law.stale = false
		local list = law.list()
		for _, name in ipairs({ "Avis1", "Avis2" }) do
			local wall = arena:FindFirstChild(name)
			for i = 1, 8 do
				local sheet = wall and wall:FindFirstChild("Affiche" .. i)
				local row = list[i]
				local key = name .. i
				local look = row and row.Id .. "/" .. row.Prize .. "/" .. tostring(row.Caught) or ""
				if sheet and law.posted[key] ~= look then
					law.posted[key] = look
					law.poster(sheet, row)
				end
			end
		end
	end
	task.spawn(function()
		local n = 0
		while true do
			task.wait(1)
			n += 1
			local fine, why = pcall(law.tick)
			if not fine then warn("[Murim] Garde :", why) end
			if n % 90 == 5 then task.spawn(law.refresh) end
			if law.stale and n % 3 == 0 or n == 1 then
				fine, why = pcall(law.draw)
				if not fine then warn("[Murim] Affiches :", why) end
			end
		end
	end)
end

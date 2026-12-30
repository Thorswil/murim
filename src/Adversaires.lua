--!nocheck
-- Serveur : mannequins, maître du dojo, bandits, et le corps des combattants du jeu.
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
local Players = game:GetService("Players")
return function(S)
	local ANIM, Config, addRes, alive, arena, birth, brain, ents, fiefs, fighters, findTargets, flat = S.ANIM, S.Config, S.addRes, S.alive, S.arena, S.birth, S.brain, S.ents, S.fiefs, S.fighters, S.findTargets, S.flat
	local fxEvent, giveWeapon, inRing, law, newEnt, now, play, profiles, saveSoon, sendState, site, strike = S.fxEvent, S.giveWeapon, S.inRing, S.law, S.newEnt, S.now, S.play, S.profiles, S.saveSoon, S.sendState, S.site, S.strike
	local tell, town = S.tell, S.town

	------------------------------------------------------------------
	-- Mannequins (posés par l'installateur) et maître du dojo
	------------------------------------------------------------------
	for _, model in ipairs(fighters:GetChildren()) do
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		if hum and root then
			local e = newEnt(model, hum, root, nil)
			e.static = true
			if model:GetAttribute("Frappe") then
				task.spawn(function()
					while model.Parent do
						task.wait(2.6)
						if now() >= e.stun and #findTargets(e, 9, 360, 1) > 0 then
							local target = findTargets(e, 9, 360, 1)[1]
							local pos = root.Position
							local look = Vector3.new(target.root.Position.X, pos.Y, target.root.Position.Z)
							if (look - pos).Magnitude > 0.5 then model:PivotTo(CFrame.lookAt(pos, look)) end
							fxEvent:FireAllClients("warn", { Model = model, Time = 0.6 })
							task.wait(0.6)
							fxEvent:FireAllClients("slash", { CF = root.CFrame, Range = 9, Angle = 140, Heavy = true, Weapon = "Lance" })
							for _, b in ipairs(findTargets(e, 9, 140, 4)) do strike(e, b, 8, { Stun = 0.2, Knock = 12 }) end
						end
					end
				end)
			end
		end
	end

	local HOME = CFrame.new(Config.RingCenter + Vector3.new(0, 4, -16)) * CFrame.Angles(0, math.pi, 0)

	local function buildHuman(name, cloth, legs, health, speed, at)
		local desc = Instance.new("HumanoidDescription")
		desc.HeadColor = Color3.fromRGB(225, 180, 145)
		desc.TorsoColor, desc.LeftArmColor, desc.RightArmColor = cloth, cloth, cloth
		desc.LeftLegColor, desc.RightLegColor = legs, legs
		local model = Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
		model.Name = name
		local animate = model:FindFirstChild("Animate")
		if animate then animate:Destroy() end
		local hum = model:FindFirstChildOfClass("Humanoid")
		hum.MaxHealth, hum.Health = health, health
		hum.WalkSpeed = speed
		hum.DisplayName = name
		model:PivotTo(at)
		-- Un coup ne fait plus basculer personne ; un vaincu met un genou à terre au lieu de s'écrouler
		hum.BreakJointsOnDeath, hum.RequiresNeck = false, false
		for _, s in ipairs({ "FallingDown", "Ragdoll", "Tripped" }) do pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType[s], false) end) end
		local root = model:FindFirstChild("HumanoidRootPart")
		hum.Died:Once(function()
			local e = ents[model]
			if e then for _, track in pairs(e.tracks) do track:Stop(0.1) end end
			if root and root.Parent then
				root.AssemblyLinearVelocity = Vector3.zero
				local look = root.CFrame.LookVector
				look = Vector3.new(look.X, 0, look.Z)
				if look.Magnitude > 0.05 then root.CFrame = CFrame.lookAt(root.Position, root.Position + look) end
				root.Anchored = true
			end
			model:SetAttribute("Genou", true)
		end)
		return model, hum, root
	end

	local function nearestInRing(e)
		local best, dist = nil, math.huge
		for _, b in pairs(ents) do
			if b.player and alive(b) and inRing(b.root.Position) then
				local d = (b.root.Position - e.root.Position).Magnitude
				if d < dist then best, dist = b, d end
			end
		end
		return best, dist
	end

	local function face(e, target)
		local a, b = e.root.Position, target.root.Position
		local look = Vector3.new(b.X, a.Y, b.Z)
		if (look - a).Magnitude > 0.5 then e.root.CFrame = CFrame.lookAt(a, look) end
	end

	local ORANGE = Color3.fromRGB(255, 120, 60)
	local MASTER = { Name = "Lune Brisée", Weapon = "Epee", Light = 8, Heavy = 15, Tech = 26, TechDelay = 9, Color = ORANGE, Seed = 4242, Shape = 3 }

	local function foeAttack(e, target, kind, spec)
		local windup = kind == "tech" and 1 or kind == "heavy" and 0.65 or 0.45
		e.token += 1
		local token = e.token
		face(e, target)
		e.hum:Move(Vector3.zero)
		if kind == "tech" then
			fxEvent:FireAllClients("cast", { Model = e.model, Name = spec.Name, Color = spec.Color, Time = windup, Seed = spec.Seed, Hits = 1 })
		else
			fxEvent:FireAllClients("warn", { Model = e.model, Time = windup, Light = kind == "light" })
			town.swing(e, kind == "heavy", windup, kind == "light" and 0.3 or 0.6)
		end
		task.wait(windup)
		if e.token ~= token or not alive(e) then return end
		if kind == "tech" then
			fxEvent:FireAllClients("tech", { CF = e.root.CFrame, Range = 13, Angle = 110, Color = spec.Color, Principle = "Lourd", Index = 1, Seed = spec.Seed, Shape = spec.Shape })
			for _, b in ipairs(findTargets(e, 13, 110, 4)) do
				strike(e, b, spec.Tech, { Break = true, Knock = 50, Stun = 0.4, Tech = true, Color = spec.Color })
			end
		else
			local heavy = kind == "heavy"
			fxEvent:FireAllClients("slash", { CF = e.root.CFrame, Range = 8, Angle = heavy and 120 or 80, Heavy = heavy, Weapon = spec.Weapon, Model = e.model })
			for _, b in ipairs(findTargets(e, 8, 100, heavy and 3 or 1)) do
				strike(e, b, heavy and spec.Heavy or spec.Light, { Stun = heavy and 0.4 or 0.15, Knock = heavy and 25 or 4, Heavy = heavy })
			end
		end
		task.wait(kind == "light" and 0.3 or 0.6)
	end

	-- Au contact : technique, coup léger, coup lourd ou garde
	local function foeFight(e, target, spec, rng)
		if brain.fight(e, target, spec, rng) then return end
		e.hum:MoveTo(e.root.Position)
		local roll = rng:NextNumber()
		if spec.Tech and not spec.Tier and now() > e.nextTech then
			e.nextTech = now() + spec.TechDelay
			foeAttack(e, target, "tech", spec)
		elseif roll < 0.5 then
			foeAttack(e, target, "light", spec)
		elseif roll < 0.75 then
			foeAttack(e, target, "heavy", spec)
		else
			face(e, target)
			e.blocking, e.blockStart = true, now() - 1
			e.model:SetAttribute("Garde", true)
			task.wait(rng:NextNumber(0.6, 1.1))
			e.blocking = false
			e.model:SetAttribute("Garde", false)
		end
	end

	local function walkAnim(e, moving)
		if moving then
			play(e, "Run")
		elseif e.tracks.Run and e.tracks.Run.IsPlaying then
			e.tracks.Run:Stop(0.15)
		end
	end

	local function runMaster()
		local rng = Random.new()
		while true do
			local ok, model, hum, root = pcall(buildHuman, "Maître du dojo", Color3.fromRGB(35, 32, 45), Color3.fromRGB(20, 18, 25), 300, 13, HOME)
			if not ok or not hum or not root then
				warn("[Murim] Le maître n'a pas pu apparaître :", model)
				task.wait(10)
				continue
			end
			model.Parent = fighters
			pcall(function() root:SetNetworkOwner(nil) end)
			local e = newEnt(model, hum, root, nil)
			e.boss = true
			e.hitBy = {}
			town.skin(e, { Job = "Maître du dojo", Seed = 77 }, "Epee")
			giveWeapon(e, "Epee")
			play(e, "Idle")
			e.nextTech = now() + 8
			while alive(e) do
				task.wait(0.1)
				if root.Position.Y < Config.RingCenter.Y - 30 then model:PivotTo(HOME) end
				local target, dist = nearestInRing(e)
				local moving = false
				if now() < e.stun then
					hum:MoveTo(root.Position)
				elseif not target then
					-- Personne sur l'estrade : il rentre et récupère
					if (root.Position - HOME.Position).Magnitude > 6 then
						hum:MoveTo(HOME.Position)
						moving = true
					end
					hum.Health = math.min(hum.MaxHealth, hum.Health + 3)
				elseif dist > 6.5 then
					hum:MoveTo(target.root.Position)
					moving = true
				else
					foeFight(e, target, MASTER, rng)
				end
				walkAnim(e, moving)
			end
			ents[model] = nil
			fxEvent:FireAllClients("tell", "Le maître s'incline. Il revient dans 6 secondes.")
			for player in pairs(e.hitBy) do
				local p = profiles[player]
				birth.step(player, "Maitre", 1)
				if p and not p.seal then
					p.seal = true
					saveSoon(p)
					sendState(player)
					tell(player, p.birth and "Le maître te remet son Sceau : tu peux fonder ta secte ([Secte])" or "Le maître te remet son Sceau, la clé du vrai murim")
				end
			end
			task.wait(6)
			model:Destroy()
		end
	end
	task.spawn(runMaster)

	-- Marchand et charpentier derrière leur comptoir
	task.spawn(function()
		for _, npc in ipairs({
			{ "Marchand", Color3.fromRGB(120, 45, 60), Config.Market + Vector3.new(0, 3.7, 1), Config.Town },
			{ "Maître charpentier", Color3.fromRGB(125, 90, 55), Config.Carpenter + Vector3.new(0, 3.8, 0), Config.Town },
		}) do
			local at = CFrame.lookAt(npc[3], Vector3.new(npc[4].X, npc[3].Y, npc[4].Z))
			local ok, model, hum, root = pcall(buildHuman, npc[1], npc[2], Color3.fromRGB(50, 42, 40), 100, 0, at)
			if ok and hum and root then
				root.Anchored = true
				model.Parent = arena
				town.skin({ model = model }, { Job = npc[1], Seed = 41 }, "Poing")
				local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator")
				animator.Parent = hum
				local anim = Instance.new("Animation")
				anim.AnimationId = ANIM.Idle
				pcall(function()
					local track = animator:LoadAnimation(anim)
					track.Looped = true
					track:Play()
				end)
			else
				warn("[Murim] PNJ absent :", model)
			end
		end
	end)
	-- Avancée des chantiers
	task.spawn(function()
		while true do
			task.wait(2)
			site.tick()
		end
	end)

	------------------------------------------------------------------
	-- Bandits
	------------------------------------------------------------------
	local BANDIT = { Tier = 1, Qi = "ForetVerte", Weapon = "Epee", Light = 6, Heavy = 11, Health = 70, Speed = 14, Gold = 8, Respawn = 25 }
	local CHIEF = {
		Tier = 3, Qi = "ForetVerte", Name = "Croc du Loup Noir", Weapon = "Lance", Light = 9, Heavy = 16, Tech = 24, TechDelay = 8, Color = Color3.fromRGB(190, 60, 255), Seed = 777, Shape = 6,
		Health = 260, Speed = 13, Gold = 45, Iron = 4, Respawn = 75, Boss = true,
	}
	local SIGHT, LEASH = 30, 65

	local function nearestPlayer(from, center, reach, side)
		local best, dist = nil, math.huge
		for _, b in pairs(ents) do
			if b.player and alive(b) and flat(b.root.Position, center) <= LEASH and not fiefs.friend(b.player, side) then
				local d = (b.root.Position - from).Magnitude
				if d < dist and d <= reach then best, dist = b, d end
			end
		end
		return best, dist
	end
	local function anyoneNear(center)
		for _, b in pairs(ents) do
			if b.player and flat(b.root.Position, center) < 220 then return true end
		end
		return false
	end
	-- Deux bandits au plus frappent le même joueur en même temps
	local function mayAttack(e, target)
		target.pressed = target.pressed or {}
		local n = 0
		for foe, untilTime in pairs(target.pressed) do
			if untilTime < now() or not alive(foe) then target.pressed[foe] = nil elseif foe ~= e then n += 1 end
		end
		if n >= 2 then return false end
		target.pressed[e] = now() + 2
		return true
	end

	local CULTIST = { Tier = 1, Qi = "Culte", Title = "Fidèle du culte", Mission = "Culte", Look = "Culte", Weapon = "Epee", Light = 8, Heavy = 14, Health = 95, Speed = 15, Gold = 14, Respawn = 30 }
	local PRIEST = {
		Tier = 3, Qi = "Culte", Title = "Prêtre de sang", Mission = "Culte", Look = "Culte", Name = "Main écarlate", Weapon = "Poing", Light = 11, Heavy = 19, Tech = 28, TechDelay = 7, Color = Color3.fromRGB(230, 40, 50), Seed = 666, Shape = 4,
		Health = 340, Speed = 15, Gold = 70, Iron = 5, Respawn = 90, Boss = true,
	}
	local function runBandit(spec, camp, index)
		local rng = Random.new()
		local floor = camp.Y or 0
		local center = Vector3.new(camp.X, floor, camp.Z)
		local angle = index * 1.7
		local home = CFrame.new(camp.X + math.cos(angle) * 11, floor + 4, camp.Z + math.sin(angle) * 11) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
		while true do
			while not anyoneNear(center) do task.wait(2) end
			local ok, model, hum, root = pcall(buildHuman, spec.Title or spec.Boss and "Chef des bandits" or "Bandit",
				spec.Boss and Color3.fromRGB(80, 25, 30) or Color3.fromRGB(95, 80, 55), Color3.fromRGB(45, 38, 35), spec.Health, spec.Speed, home)
			if not ok or not hum or not root then
				warn("[Murim] Un bandit n'a pas pu apparaître :", model)
				task.wait(15)
				continue
			end
			model.Parent = fighters
			pcall(function() root:SetNetworkOwner(nil) end)
			local e = newEnt(model, hum, root, nil)
			e.boss = spec.Boss
			local job = spec.Look and (spec.Boss and "Ancien " or "Disciple ") .. spec.Look or spec.Boss and "Chef des bandits" or "Bandit"
			town.skin(e, { Job = job, Seed = math.floor(camp.X) % 997 + index * 13 + 1 }, spec.Weapon, spec.Look or "ForetVerte")
			e.side = spec.Look or "ForetVerte" -- les siens ne l'attaquent pas
			e.hitBy = {}
			e.nextTech = now() + 4
			giveWeapon(e, spec.Weapon)
			play(e, "Idle")
			local angry
			while alive(e) do
				task.wait(0.12)
				if root.Position.Y < floor - 20 then model:PivotTo(home) end
				local target, dist = nearestPlayer(root.Position, center, angry and LEASH * 2 or SIGHT, e.side)
				angry = target ~= nil
				local moving = false
				if now() < e.stun then
					hum:MoveTo(root.Position)
				elseif not target then
					if flat(root.Position, home.Position) > 5 then
						hum:MoveTo(home.Position)
						moving = true
					end
					hum.Health = math.min(hum.MaxHealth, hum.Health + spec.Health * 0.01)
					if not anyoneNear(center) then task.wait(1) end
				elseif brain.far(e, target, spec, rng, dist) then
					moving = false
				elseif dist > 6.5 then
					-- Garde un peu d'écart si deux autres sont déjà au contact
					if dist > 13 or mayAttack(e, target) then
						hum:MoveTo(target.root.Position)
						moving = true
					else
						hum:MoveTo(root.Position)
						face(e, target)
					end
				elseif mayAttack(e, target) then
					foeFight(e, target, spec, rng)
					task.wait(spec.Boss and 0.1 or rng:NextNumber(0.2, 0.6))
				end
				walkAnim(e, moving)
			end
			ents[model] = nil
			if hum.Health <= 0 then
				for player in pairs(e.hitBy) do
					if profiles[player] then
						site.mission(player, spec.Mission or spec.Boss and "Chef" or "Bandit")
						if spec.Look and Config.Arts[spec.Look] then law.offend(player, profiles[player], spec.Look, spec.Boss and Config.Grudge.Ko or Config.Grudge.Coup) end
						if profiles[player].faction then fiefs.merit(player, profiles[player], spec.Boss and 10 or 2) end
						addRes(player, "Or", spec.Gold)
						if spec.Iron then addRes(player, "Fer", spec.Iron) end
						fxEvent:FireClient(player, "pop", { Pos = root.Position + Vector3.new(0, 4, 0), Text = "+" .. spec.Gold .. " or" .. (spec.Iron and ", +" .. spec.Iron .. " fer" or ""), Style = "gain" })
					end
				end
			end
			task.wait(3)
			model:Destroy()
			task.wait(spec.Respawn)
		end
	end
	for _, camp in ipairs(Config.Camps) do
		local cult = camp.Kind == "Culte"
		for i = 1, camp.Count do task.spawn(runBandit, cult and CULTIST or BANDIT, camp, i) end
		if camp.Boss then task.spawn(runBandit, cult and PRIEST or CHIEF, camp, 0) end
	end
	return { buildHuman = buildHuman, face = face, foeFight = foeFight, walkAnim = walkAnim, nearestPlayer = nearestPlayer, mayAttack = mayAttack }
end

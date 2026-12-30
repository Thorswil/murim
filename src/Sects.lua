--!nocheck
-- Serveur : les défis des grands domaines.
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
return function(S)
	local Config, Folk, addRes, alive, arena, brain, buildHuman, dress, ents, face, fiefs, fighters = S.Config, S.Folk, S.addRes, S.alive, S.arena, S.brain, S.buildHuman, S.dress, S.ents, S.face, S.fiefs, S.fighters
	local flat, foeFight, fxEvent, giveWeapon, mayAttack, nearestPlayer, newEnt, now, play, portes, profiles, saveSoon = S.flat, S.foeFight, S.fxEvent, S.giveWeapon, S.mayAttack, S.nearestPlayer, S.newEnt, S.now, S.play, S.portes, S.profiles, S.saveSoon
	local sendState, setQi, site, tell, town, walkAnim = S.sendState, S.setQi, S.site, S.tell, S.town, S.walkAnim

	------------------------------------------------------------------
	-- Les défis des grands domaines
	------------------------------------------------------------------
	do
		local busy = {}
		site.dueling = busy
		-- Un combattant du domaine : il se bat sur l'estrade tant que le défi dure
		local function fighter(fight, spec, at)
			local ok, model, hum, root = pcall(buildHuman, spec.Title, spec.Cloth, Color3.fromRGB(45, 38, 35), spec.Health, spec.Speed, CFrame.lookAt(at, Vector3.new(fight.Center.X, at.Y, fight.Center.Z)))
			if not ok or not hum or not root then
				warn("[Murim] Un combattant n'a pas pu apparaître :", model)
				return nil
			end
			model.Parent = fighters
			pcall(function() root:SetNetworkOwner(nil) end)
			local e = newEnt(model, hum, root, nil)
			town.skin(e, { Job = (spec.Tier == 4 and "Maître " or spec.Tier == 3 and "Ancien " or "Disciple ") .. fight.Id, Seed = spec.Tier == 4 and Folk.Master(fight.Id) or math.floor(at.X * 7 + at.Z * 3) % 900 + 1 }, spec.Weapon, fight.Id)
			e.boss, e.hitBy, e.nextTech = spec.Boss, {}, now() + 5
			giveWeapon(e, spec.Weapon)
			play(e, "Idle")
			task.spawn(function()
				local rng = Random.new()
				task.wait(1.4) -- le salut
				while alive(e) and fight.On do
					task.wait(0.12)
					if root.Position.Y < fight.Center.Y - 25 then model:PivotTo(CFrame.new(at)) end
					local target, dist = nearestPlayer(root.Position, fight.Center, 90)
					local moving = false
					if now() < e.stun or not target then
						hum:MoveTo(root.Position)
					elseif brain.far(e, target, spec, rng, dist) then
						moving = false
					elseif dist > 6.5 then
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
				for player in pairs(e.hitBy) do fight.Hit[player] = true end
				task.wait(fight.On and 2.5 or 0)
				model:Destroy()
			end)
			return e
		end
		local function near(player, fight)
			local e = profiles[player] and profiles[player].ent
			return e and alive(e) and flat(e.root.Position, fight.Center) < 62
		end
		-- Fait venir une vague et attend sa fin. Faux si plus personne ne se bat.
		local function wave(fight, specs)
			local foes = {}
			for i, spec in ipairs(specs) do
				local a = i / #specs * math.pi * 2 + 0.6
				local e = fighter(fight, spec, fight.Center + Vector3.new(math.cos(a) * 13, 3.2, math.sin(a) * 13))
				if e then table.insert(foes, e) end
			end
			if #foes < #specs then return false end
			while true do
				task.wait(0.4)
				local left = 0
				for _, e in ipairs(foes) do if alive(e) then left += 1 end end
				if left == 0 then return true end
				if not near(fight.Player, fight) then return false end
			end
		end
		local function reward(player, d, art)
			local p = profiles[player]
			if not p or not p.loaded then return end
			local won, t = p.arts[d.Id], os.time()
			site.mission(player, "Defi")
			if p.faction and p.faction.Id == d.Id or not won or t - won.At >= Config.TrialRest then fiefs.beaten(player, p, d.Id) end
			if won and t - won.At < Config.TrialRest then
				tell(player, art.Master .. " s'incline. Reviens dans " .. math.ceil((Config.TrialRest - (t - won.At)) / 60) .. " min pour une vraie récompense.")
				return
			end
			local home = p.birth and p.birth.Family and (Config.Families[p.birth.Family].Id or Config.Families[p.birth.Family].Name) == d.Id
			local gold, rep = (won and 40 or 120) * (home and 2 or 1), won and 3 or 15
			p.arts[d.Id] = { N = (won and won.N or 0) + 1, At = t }
			p.rep += rep
			addRes(player, "Or", gold)
			if not won then
				p.town.Owned[d.Id] = 100
				p.art = p.art or d.Id
				tell(player, "Art appris : « " .. art.Name .. " ». " .. art.Text .. " Tu gagnes aussi la tenue du domaine.")
			else
				tell(player, art.Master .. " s'incline : +" .. gold .. " or, +" .. rep .. " de réputation")
			end
			fxEvent:FireClient(player, "won", { Id = d.Id, New = not won, Gold = gold, Rep = rep, Home = home or nil })
			saveSoon(p)
			sendState(player)
		end
		local function challenge(player, d)
			local p = profiles[player]
			local center = Config.DomainPoint(d, d.Arena.X, d.Arena.Y, d.Arena.Z)
			if not p or not p.loaded or p.jail or p.dream or not p.ent or not alive(p.ent) or flat(p.ent.root.Position, center) > 60 then return end
			if not portes.mayChallenge(player, p, d) then return end
			if busy[d.Id] then return tell(player, "Un défi est déjà en cours ici. Tu peux aider, ou attendre ton tour.") end
			local art = Config.Arts[d.Id]
			local fight = { Id = d.Id, Center = center, Player = player, On = true, Hit = {} }
			busy[d.Id] = fight
			p.duel = fight
			local hard, cloth = art.Power, Config.Outfits[d.Id].A
			local function spec(tier, title, health, light, heavy, speed) return { Tier = tier, Qi = d.Id, Title = title, Cloth = cloth, Weapon = art.Weapon, Health = math.floor(health * hard), Light = light * hard, Heavy = heavy * hard, Speed = speed } end
			local pupil, elder, master = spec(1, "Disciple", 60, 6, 10, 14), spec(3, "Ancien", 130, 8, 14, 15), spec(4, art.Master, 380, 10, 18, 15)
			master.Boss, master.Tech, master.TechDelay, master.Name, master.Color, master.Seed, master.Shape = true, 26 * hard, 7, art.Tech, d.Color, #d.Id * 311, #d.Id % 6 + 1
			task.spawn(function()
				local ok, won = pcall(function()
					for i, step in ipairs({ { "Trois disciples s'avancent", { pupil, pupil, pupil } }, { "Deux anciens quittent leur siège", { elder, elder } }, { art.Master .. " descend lui-même", { master } } }) do
						fxEvent:FireClient(player, "trial", { Step = i, Text = step[1], Name = d.Name })
						task.wait(2)
						if not near(player, fight) or not wave(fight, step[2]) then return false end
						-- Un souffle entre deux vagues
						local e = profiles[player] and profiles[player].ent
						if e and alive(e) and i < 3 then
							e.hum.Health = math.min(e.hum.MaxHealth, e.hum.Health + e.hum.MaxHealth * 0.3)
							setQi(e, e.qi + 30)
						end
					end
					return true
				end)
				if not ok then warn("[Murim] Défi interrompu :", won) end
				fight.On = false
				if profiles[player] == p and p.duel == fight then p.duel = nil end
				if ok and won then
					fight.Hit[player] = true
					for who in pairs(fight.Hit) do pcall(reward, who, d, art) end
				elseif profiles[player] then
					tell(player, "Le défi est perdu. La stèle t'attend, quand tu seras prêt.")
				end
				task.wait(6)
				busy[d.Id] = nil
			end)
		end
		for _, d in ipairs(Config.Domains) do
			task.spawn(function()
				local stone = arena:WaitForChild("Defi" .. d.Id, 30)
				local slab = stone and stone:WaitForChild("Table", 10)
				local prompt = slab and slab:WaitForChild("ProximityPrompt", 10)
				if prompt then prompt.Triggered:Connect(function(player) challenge(player, d) end) end
			end)
		end
		-- Choisir l'art porté, ou la tenue gagnée
		function site.actions.art(player, p, id)
			if id == false then
				p.art = nil
			elseif type(id) == "string" and p.arts[id] and Config.Arts[id] then
				if now() < (p.ent.fought or 0) + 5 then return false, "Pas en plein combat." end
				p.art = id
			else
				return false, "Tu n'as pas encore gagné cet art."
			end
			saveSoon(p)
			sendState(player)
			return true, p.art and "Tu portes l'art « " .. Config.Arts[id].Name .. " »." or "Tu ne portes plus d'art."
		end
		function site.actions.robe(player, p, id)
			if type(id) ~= "string" or not Config.Arts[id] or not p.town.Owned[id] then return false, "Tu n'as pas encore gagné cette tenue." end
			p.town.Outfit = p.town.Outfit ~= id and id or nil
			dress(p.ent)
			saveSoon(p)
			sendState(player)
			return true, p.town.Outfit and Config.Outfits[id].Name .. "." or "Tu remets tes propres vêtements."
		end
	end
end

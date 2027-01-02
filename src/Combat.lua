--!nocheck
-- Serveur : la tête des combattants du jeu. Chacun a une réserve de Qi, des techniques selon son niveau et un temps de repos entre deux.
-- Sans Qi, il se bat avec son arme, comme tout le monde. Reçoit les outils du script principal (ctx) et rend la table « brain ».
local Workspace = game:GetService("Workspace")
return function(ctx)
	local brain = {}
	local Config, now, alive, fxEvent = ctx.Config, ctx.now, ctx.alive, ctx.fxEvent
	local MOVES, TIERS = Config.FoeMoves, Config.FoeTiers

	-- Première fois qu'il se bat : il reçoit son Qi, et son arme en prend la couleur
	local function ready(e, spec)
		if e.tier then return end
		e.tier, e.soul = spec.Tier, spec.Qi
		local tier = TIERS[e.tier]
		e.qiMax, e.qi, e.qiAt = tier.Qi, tier.Qi, now()
		e.cool, e.gapAt = {}, now() + 1.5
		e.model:SetAttribute("Souffle", spec.Qi)
		e.model:SetAttribute("Lame", tier.Aura)
		if spec.Qi == "Culte" and e.tier == 4 then e.model:SetAttribute("Haut", true) end
		-- Un cri de sa maison au premier échange, une fois sur deux
		local voice = ctx.Folk and ctx.Folk.Voice and ctx.Folk.Voice[spec.Qi]
		if voice and math.random() < (e.boss and 1 or 0.5) then ctx.pop(e, voice.Cri[math.random(1, #voice.Cri)], "info") end
	end
	local function breathe(e)
		local t = now()
		e.qi = math.min(e.qiMax, e.qi + (t - e.qiAt) * TIERS[e.tier].Regen)
		e.qiAt = t
	end
	local function able(e, name)
		return e.qi >= MOVES[name].Cost and now() >= (e.cool[name] or 0)
	end
	local function spend(e, name)
		e.qi -= MOVES[name].Cost
		e.cool[name] = now() + MOVES[name].Cool
	end

	-- Multiplicateur de résistance/immunité (0 = immunisé, 1 = normal) pour Poison, Brulure, Slow…
	-- Branche neigong (Tang), talents (Celeste), constitutions (ex. Diamant) et surcharges p.resist / target.resist.
	function brain.getResist(target, effectType)
		local mult = 1
		if not target or not effectType then return mult end
		if target.resist and type(target.resist[effectType]) == "number" then mult *= target.resist[effectType] end
		local p = target.player and ctx.profiles[target.player]
		if p then
			if p.resist and type(p.resist[effectType]) == "number" then mult *= p.resist[effectType] end
			if ctx.Cultivation and ctx.Cultivation.ResistOf then mult *= ctx.Cultivation.ResistOf(p, effectType) end
		end
		return math.clamp(mult, 0, 1.5) -- au-dessus de 1 : une faiblesse
	end

	-- DoT protégé : un seul actif à la fois, non létal, épargne loi/god/jail/invuln et respecte getResist.
	function brain.dot(b, effectType, dmg, ticks, every, word, from) -- from : celui qui l'inflige
		if not b or b.static or not alive(b) or b.law then return end
		local p = b.player and ctx.profiles[b.player]
		if p and (p.god or p.jail) then return end
		if now() < (b.dotAt or 0) then return end
		local mult = brain.getResist(b, effectType)
		if mult <= 0 then return end
		if effectType == "Poison" and from and from.player then mult *= Config.BodyFx(ctx.profiles[from.player], "Dot", 1) end
		mult *= b.veil or 1
		-- L'arrondi se fait sur le total : une résistance compte même sur un poison qui ne retire qu'un point à la fois
		local each = dmg * mult
		if math.floor(each * ticks + 0.5) <= 0 then return end
		b.dotAt = now() + ticks * every
		if ctx.ail then ctx.ail(b, effectType, ticks * every) end
		local label = word or effectType
		for i = 1, ticks do
			task.delay(i * every, function()
				local perTick = math.floor(each * i + 0.5) - math.floor(each * (i - 1) + 0.5)
				local q = b.player and ctx.profiles[b.player]
				if perTick <= 0 or not alive(b) or (q and (q.god or q.jail)) or b.hum.Health <= perTick + 1 or now() < b.invuln then return end
				b.hum:TakeDamage(perTick)
				-- Le nom du mal ne regarde que celui qui le subit ; les autres voient un coup
				if b.player then ctx.fxEvent:FireClient(b.player, "pop", { Pos = b.root.Position + Vector3.new(0, 3, 0), Text = label .. "  " .. perTick, Style = "tech" })
				else ctx.pop(b, tostring(perTick), "hit") end
			end)
		end
	end

	-- L'effet du Qi d'une maison sur celui qui vient d'être touché (joueurs et combattants du jeu)
	function brain.element(a, b, id)
		local q = id and Config.QiAttr[id]
		local el = q and Config.QiElements[q.Element]
		if not el or b.static or not alive(b) then return end
		if el.Slow then ctx.slow(b, el.Slow, q.Element) end
		if el.Push then ctx.push(b, a.root.Position, el.Push) end
		if el.Guard then a.reduce = math.max(a.reduce, now() + el.Guard) end
		if el.Leech then a.hum.Health = math.min(a.hum.MaxHealth, a.hum.Health + el.Leech * (a.veil or 1)) end
		if el.Dot then brain.dot(b, q.Element, el.Dot, el.Ticks, el.Every, el.Word, a) end
	end

	-- Prépare un geste. Faux si on l'a interrompu.
	local function wind(e, target, seconds, name, hits, full)
		e.token += 1
		local token, q = e.token, Config.QiAttr[e.soul]
		e.blocking = false
		e.model:SetAttribute("Garde", false)
		e.cast = now() + seconds
		ctx.face(e, target)
		e.hum:Move(Vector3.zero)
		fxEvent:FireAllClients("cast", { Model = e.model, Name = name, Color = q.Main, Qi = e.soul, Time = seconds, Seed = #name * 97 + #e.soul * 311, Hits = hits or 1, Full = full })
		task.wait(seconds)
		return e.token == token and alive(e), token
	end
	local function burst(e, move, i, damage, shape, full)
		local q = Config.QiAttr[e.soul]
		local range = move.Range * (q.Wide and move.Angle < 360 and 1.15 or 1)
		fxEvent:FireAllClients("tech", {
			Model = e.model, CF = e.root.CFrame, Range = range, Angle = move.Angle, Color = q.Main, Qi = e.soul, Principle = move.Break and "Lourd" or "Vif", Index = i, Seed = #e.soul * 311 + i, Shape = shape or q.Shape, Full = full,
		})
		local token = e.token
		for _, b in ipairs(ctx.findTargets(e, range, move.Angle, 4)) do
			local hit = ctx.strike(e, b, damage, { Break = move.Break and i == move.Hits, Knock = move.Break and 45 or 14, Stun = 0.35, Tech = true, Color = q.Main })
			if hit and i == 1 then brain.element(e, b, e.soul) end
			if e.token ~= token then return false end -- parade parfaite : il est étourdi, sa technique s'arrête là
		end
		return true
	end
	local function power(e, spec, move) return spec.Heavy * move.Power * Config.ArtFx(e.soul, "Tech") end

	local act = {}
	local function cut(name, label, shape, full)
		act[name] = function(e, target, spec)
			local move = MOVES[name]
			local ok = wind(e, target, move.Wind, label(e), move.Hits, full)
			if not ok then return end
			local damage = power(e, spec, move)
			if name == "Ultime" and spec.Tech then damage = math.max(damage, spec.Tech) end
			for i = 1, move.Hits do
				if not burst(e, move, i, damage / move.Hits, shape, full) or not alive(e) then return end
				if i < move.Hits then
					local token = e.token
					task.wait(0.28)
					if e.token ~= token or not alive(e) then return end
					ctx.face(e, target)
				end
			end
			task.wait(0.5) -- le moment de le punir
		end
	end
	local function named(i) return function(e) return Config.QiAttr[e.soul].Moves[i] end end
	cut("Estoc", named(1), 3)
	cut("Art", named(2))
	cut("Enchainement", named(2), 1)
	cut("Ultime", function(e) return Config.Arts[e.soul] and Config.Arts[e.soul].Tech or "Lance du Tigre blanc" end, nil, true)
	cut("Zone", named(3))
	local zone = act.Zone
	function act.Zone(e, target, spec)
		local move = MOVES.Zone
		fxEvent:FireAllClients("zone", { Pos = e.root.Position, R = move.Range + 1.5, Time = move.Wind, Qi = e.soul }) -- le cercle à quitter
		zone(e, target, spec)
	end
	-- L'intention meurtrière : l'air devient lourd, les jambes ne répondent plus
	function act.Intention(e, target)
		local move = MOVES.Intention
		if not wind(e, target, move.Wind, "") then return end
		fxEvent:FireAllClients("intention", { Pos = e.root.Position, R = move.Range, Qi = e.soul })
		for _, b in ipairs(ctx.findTargets(e, move.Range, 360, 8)) do ctx.slow(b, move.Slow) end
	end

	-- Au contact. Vrai si le combattant sait se battre avec le Qi (il a agi) ; faux : l'ancien combat simple.
	function brain.fight(e, target, spec, rng)
		if not spec.Tier then return false end
		ready(e, spec)
		breathe(e)
		e.hum:MoveTo(e.root.Position)
		local t = now()
		local cast, swing = target.cast > t, target.busy > t
		-- Il lit ton geste : un maître se dérobe, un disciple interne pare
		if cast and e.tier == 4 and able(e, "Esquive") and rng:NextNumber() < 0.6 then
			spend(e, "Esquive")
			ctx.face(e, target)
			e.invuln = t + 0.45
			local from = e.root.Position
			local side = e.root.CFrame.RightVector * (rng:NextNumber() < 0.5 and -1 or 1)
			e.root.AssemblyLinearVelocity = side * 42 - e.root.CFrame.LookVector * 14
			fxEvent:FireAllClients("leap", { From = from, To = from + side * 7 })
			task.wait(0.35)
			return true
		end
		if (cast or swing) and e.tier >= 2 and able(e, "Contre") and rng:NextNumber() < 0.25 + e.tier * 0.08 then
			spend(e, "Contre")
			ctx.face(e, target)
			e.blocking, e.blockStart = true, now()
			e.model:SetAttribute("Garde", true)
			task.wait(rng:NextNumber(0.5, 0.8))
			e.blocking = false
			e.model:SetAttribute("Garde", false)
			return true
		end
		if t >= e.gapAt then
			local pick
			if e.tier == 4 and e.hum.Health < e.hum.MaxHealth * 0.6 and able(e, "Ultime") then
				pick = "Ultime"
			else
				local list = {}
				for _, name in ipairs(TIERS[e.tier].Moves) do if name ~= "Ultime" and able(e, name) then table.insert(list, name) end end
				if #list > 0 then pick = list[rng:NextInteger(1, #list)] end
			end
			if pick then
				spend(e, pick)
				act[pick](e, target, spec)
				e.gapAt = now() + TIERS[e.tier].Gap * rng:NextNumber(0.9, 1.4)
				return true
			end
		end
		return false -- pas de Qi ou pas encore prêt : coups simples et garde
	end

	-- Une lame de Qi file droit devant. Un mur l'arrête, un saut de côté l'évite.
	local function blade(e, target, spec)
		local move, q = MOVES.Geomgi, Config.QiAttr[e.soul]
		if not wind(e, target, move.Wind, q.Moves[4]) then return end
		ctx.face(e, target)
		local from, dir = e.root.Position, e.root.CFrame.LookVector
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { ctx.fighters, target.model }
		local wall = Workspace:Raycast(from, dir * move.Range, params)
		local reach = wall and (wall.Position - from).Magnitude or move.Range
		local half = 3 * (q.Wide or 1)
		fxEvent:FireAllClients("lame", { CF = CFrame.lookAt(from, from + dir), Reach = reach, Speed = move.Speed, Half = half, Qi = e.soul })
		local damage = power(e, spec, move)
		task.spawn(function()
			local start, seen = now(), {}
			local gone = 0
			while gone < reach do
				task.wait(0.03)
				local last = gone
				gone = math.min(reach, (now() - start) * move.Speed)
				for _, b in pairs(ctx.ents) do
					if not seen[b] and ctx.hostile(e, b) then
						local d = b.root.Position - from
						local along = d.X * dir.X + d.Z * dir.Z
						local off = math.abs(d.X * dir.Z - d.Z * dir.X)
						if along >= last - 1.5 and along <= gone + 1.5 and off <= half and math.abs(d.Y) < 5.5 then
							seen[b] = true
							if ctx.strike(e, b, damage, { Knock = 20, Stun = 0.3, Tech = true, Color = q.Main }) then brain.element(e, b, e.soul) end
						end
					end
				end
			end
		end)
		task.wait(0.35)
	end
	-- De loin, avant d'approcher. Vrai s'il a pris son temps pour agir.
	function brain.far(e, target, spec, rng, dist)
		if not spec.Tier or dist < 10 or dist > 60 then return false end
		ready(e, spec)
		breathe(e)
		local level = math.abs(target.root.Position.Y - e.root.Position.Y) < 5
		if e.tier == 4 and level and dist > 14 and now() >= e.gapAt and able(e, "Geomgi") then
			spend(e, "Geomgi")
			blade(e, target, spec)
			e.gapAt = now() + TIERS[4].Gap * rng:NextNumber(0.9, 1.4)
			return true
		end
		-- Le pas léger : quelques pas trois fois plus vite, puis le souffle retombe
		if dist < 24 and level and not e.pace and not e.rush and able(e, "Pas") then
			spend(e, "Pas")
			local speed = e.hum.WalkSpeed
			e.rush = true
			e.hum.WalkSpeed = speed * 2.2
			fxEvent:FireAllClients("leap", { From = e.root.Position, To = e.root.Position })
			task.delay(0.5, function()
				e.rush = nil
				if e.pace then e.pace = speed else e.hum.WalkSpeed = speed end
			end)
		end
		return false
	end
	return brain
end

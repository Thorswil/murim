--!nocheck
-- Serveur : dernière position, marche dans l'air et vol sur l'épée, techniques secrètes, emblèmes, exercices du corps.
local Workspace, Debris = game:GetService("Workspace"), game:GetService("Debris")
local RunService = game:GetService("RunService")
local folder = game:GetService("ReplicatedStorage"):WaitForChild("Murim")
local C = require(folder:WaitForChild("Cultivation"))
return function(ctx)
	local eveil = {}
	local Config, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive
	local V3 = Vector3.new
	local function finite(v, lo, hi) return type(v) == "number" and v == v and v >= lo and v <= hi end
	-- Ce qui retient au sol, dit en clair
	local function hold(p, e)
		return not p.loaded and "Tes données se chargent encore" or p.jail and "Pas depuis une cellule" or p.dream and "Pas dans un rêve" or (e.asleep or e.forging) and "Termine d'abord ce que tu fais"
			or p.brew and "Ton chaudron t'attend : termine d'abord" or p.trial and "Ta percée est en cours" or p.lift and "Repose d'abord la pierre" or nil
	end
	local function free(p, e) return p.loaded and not p.jail and not p.dream and not e.asleep and not e.forging and not p.brew and not p.trial and not p.lift end

	--------------------------------------------------------------
	-- La dernière position : gardée tant qu'on a les pieds quelque part, rendue à l'arrivée
	--------------------------------------------------------------
	local B, P = Config.Bounds, Config.Plains
	local feet = RaycastParams.new()
	feet.RespectCanCollide = true
	local function ignore()
		local list = { ctx.fighters }
		for player in pairs(profiles) do if player.Character then table.insert(list, player.Character) end end
		feet.FilterDescendantsInstances = list
	end
	local function under(pos, up, down) return Workspace:Raycast(pos + V3(0, up, 0), V3(0, -(up + down), 0), feet) end
	-- Y a-t-il la place de se tenir debout ici ? La carte a pu changer depuis la dernière visite.
	local function roomy(pos)
		local clear = true
		pcall(function()
			local o = OverlapParams.new()
			o.RespectCanCollide = true
			o.FilterDescendantsInstances = feet.FilterDescendantsInstances
			clear = #Workspace:GetPartBoundsInBox(CFrame.new(pos + V3(0, 0.6, 0)), V3(2, 4, 2), o) == 0
		end)
		return clear
	end
	local function stand(pos)
		if pos.X > 1010 and pos.Y < Config.Ground(pos.X, pos.Z) - 14 then return nil end -- sous la carte
		local hit = under(pos, 1.5, 14)
		local at = hit and hit.Position + V3(0, 3.1, 0)
		return at and roomy(at) and at or nil
	end
	local function safe(l)
		local pos = V3(l.X, l.Y, l.Z)
		local at = stand(pos)
		if at then return at end
		-- Un mur ou un étage a bougé : le sol libre le plus proche
		for _, r in ipairs({ 0, 8, 16, 28, 44 }) do
			for i = 0, r == 0 and 0 or 7 do
				local x, z = l.X + math.cos(i * math.pi / 4) * r, l.Z + math.sin(i * math.pi / 4) * r
				local y = ctx.ground(x, z)
				if y then
					at = stand(V3(x, y + 3.1, z))
					if at then return at end
				end
			end
		end
		return nil
	end
	function eveil.back(player, p, e)
		if p.placed or not p.loaded or not e or not alive(e) then return end
		p.placed = true
		if p.jail then return end
		local l, goal = p.last, nil
		if l then
			pcall(function() player:RequestStreamAroundAsync(V3(l.X, l.Y, l.Z), 3) end)
			task.wait(0.2)
			ignore()
			local at = safe(l)
			goal = at and CFrame.new(at) * CFrame.Angles(0, l.A or 0, 0)
		end
		if not goal and p.land then goal = Config.LandCFrame(p.land) * CFrame.new(0, 4, -20) end
		if not goal and p.birth then goal = CFrame.new(Config.Arrival) end
		if not goal or p.ent ~= e or not alive(e) or p.jail or p.dream then return end
		if not l then pcall(function() player:RequestStreamAroundAsync(goal.Position, 3) end) end
		e.invuln = math.max(e.invuln, now() + 5)
		e.model:PivotTo(goal)
	end
	local function remember(p, e)
		if not p.placed or p.jail or p.dream or e.asleep or e.climbing or e.air or not alive(e) then return end
		local pos = e.root.Position
		ignore()
		if not under(pos, 0, 6) then return end
		local look = e.root.CFrame.LookVector
		p.last = { X = math.floor(pos.X * 10) / 10, Y = math.floor(pos.Y * 10) / 10, Z = math.floor(pos.Z * 10) / 10, A = math.floor(math.atan2(-look.X, -look.Z) * 100) / 100 }
	end

	--------------------------------------------------------------
	-- Ce que la sauvegarde rend, sans lui faire confiance
	--------------------------------------------------------------
	function eveil.unpack(p, data, int)
		local l = data.At
		p.last = type(l) == "table" and finite(l.X, -900, P.X + B.X1 + 200) and finite(l.Y, -40, 900) and finite(l.Z, B.Z0 - 200, B.Z1 + 200) and { X = l.X, Y = l.Y, Z = l.Z, A = finite(l.A, -7, 7) and l.A or 0 } or nil
		p.arcanes = {}
		for id in pairs(Config.Arcanes) do if type(data.Arcanes) == "table" and data.Arcanes[id] == true then p.arcanes[id] = true end end
		p.arcane = type(data.Arcane) == "string" and p.arcanes[data.Arcane] and data.Arcane or nil
		p.arcaneAt = {}
		for id, a in pairs(Config.Arcanes) do p.arcaneAt[id] = type(data.ArcaneAt) == "table" and int(data.ArcaneAt[id], 0, os.time() + a.Cool) or nil end
		local b = type(data.Body) == "table" and data.Body or {}
		p.body.Bath, p.body.Soak = int(b.Bath, 0, os.time() + Config.Bath.Rest), int(b.Soak, 0, os.time() + Config.Bath.Soak)
	end

	--------------------------------------------------------------
	-- Pas du vide et vol sur l'épée. L'écran bouge le corps ; le serveur dit qui en a le droit, et compte le Qi.
	--------------------------------------------------------------
	function eveil.land(e, why)
		if not e.air then return end
		e.air = nil
		e.model:SetAttribute("Vol", nil)
		if why and e.player then tell(e.player, why) end
	end
	function eveil.fly(player, p, e, kind)
		local function tell(who, text)
			if RunService:IsStudio() then print("[Murim] Vol : " .. text) end
			ctx.tell(who, text)
		end
		if kind == false then return eveil.land(e) end
		local spec, t = (kind == "Vide" or kind == "Epee") and Config.Air[kind], now()
		if not spec then return end
		if e.air == kind then return eveil.land(e, "Tu te laisses redescendre") end
		local why = hold(p, e) or (t < e.stun or t < e.cast) and "Attends d'avoir fini ton geste"
		if why then return tell(player, why) end
		if kind == "Vide" and p.cultivation.Realm < spec.Realm then return tell(player, "L'air ne te porte pas encore : il faut le royaume « " .. C.Realms[spec.Realm].Name .. " »") end
		if kind == "Epee" then
			if (p.cultivation.SwordMastery or 1) < spec.Sword then return tell(player, "Ton épée ne t'obéit pas encore : il faut la maîtrise « " .. C.SwordNames[spec.Sword] .. " »") end
			if p.weapon ~= "Epee" then return tell(player, "Prends d'abord ton épée") end
			if t < (e.fought or 0) + Config.Air.Calm then return tell(player, "Pas en plein combat") end
		end
		if e.root.Position.X < 1012 then return tell(player, "Le Qi est trop mince ici. Attends d'avoir passé la Porte") end
		if p.cultivation.StealthActive then return tell(player, "Ton souffle est retenu : relâche-le d'abord") end
		if e.qi < Config.Air.Start + spec.Qi then return tell(player, "Pas assez de Qi") end
		ctx.stopMeditating(e)
		ctx.stopClimbing(e)
		e.blocking, e.guard = false, false
		e.model:SetAttribute("Garde", false)
		ctx.setQi(e, e.qi - Config.Air.Start)
		e.air = kind
		e.model:SetAttribute("Vol", kind)
		tell(player, kind == "Vide" and "L'air te porte : avance, saute pour monter" or "Ton épée te porte : elle va où tu regardes")
	end
	-- Courir sur l'eau : le client pose le pied, le serveur voit l'eau et prend le Qi
	local wet = RaycastParams.new()
	local function onWater(p, e, dt)
		local at = e.root.Position
		wet.FilterDescendantsInstances = { e.model }
		local hit = not p.cultivation.StealthActive and Workspace:Raycast(at, Vector3.new(0, -7, 0), wet)
		if hit and hit.Material == Enum.Material.Water then ctx.setQi(e, e.qi - Config.Air.Eau.Qi * dt) end
	end
	local function airborne(p, e, dt)
		if not free(p, e) or e.climbing or e.meditating or now() < e.stun or e.root.Position.X < 1012 or p.cultivation.StealthActive or e.air == "Epee" and p.weapon ~= "Epee" then return eveil.land(e) end
		local cost = Config.Air[e.air].Qi * (now() < (e.fought or 0) + 5 and Config.Air.Fight or 1)
		ctx.setQi(e, e.qi - cost * dt)
		if e.qi < 1 then eveil.land(e, "Plus de Qi : l'air te lâche") end
	end

	--------------------------------------------------------------
	-- L'emblème de la maison : derrière qui médite, et au passage d'un palier de maître
	--------------------------------------------------------------
	local function shown(p) -- la maison que l'on montre ; rien si l'on cache sa force ou son emblème
		local c = p.cultivation
		if p.discret and p.discret.Embleme then return nil end
		if c.StealthActive or c.MaskedRealm and c.MaskedRealm < c.Realm then return nil end
		local id = ctx.ombres.badge(p) or p.faction and p.faction.Id
		return id and Config.GreatHouse(id) and id or nil
	end
	function eveil.rise(player, p, e)
		if p.cultivation.Realm < Config.EmblemRealm then return end
		local id = shown(p)
		if id then return fxEvent:FireAllClients("embleme", { Model = e.model, Id = id }) end
		id = p.faction and p.faction.Id
		-- Sous un masque, lui seul le voit
		if id and Config.GreatHouse(id) then fxEvent:FireClient(player, "embleme", { Model = e.model, Id = id }) end
	end

	--------------------------------------------------------------
	-- Les techniques secrètes
	--------------------------------------------------------------
	local function learn(player, haven)
		local p, id = profiles[player], haven.Arcane
		local e, a = p and p.ent, Config.Arcanes[id]
		if not e or not alive(e) or not free(p, e) or (e.root.Position - haven.Stele.Position).Magnitude > 18 then return end
		if p.arcanes[id] then return tell(player, "« " .. a.Name .. " » : tu en rêves déjà la nuit") end
		if p.cultivation.Realm < a.Realm then return tell(player, "Les caractères bougent quand tu les regardes. Reviens au royaume « " .. C.Realms[a.Realm].Name .. " »") end
		p.arcanes[id] = true
		p.arcane = p.arcane or id
		fxEvent:FireAllClients("ring", e.root.Position, Color3.fromRGB(230, 190, 110), 2, 16, 1)
		tell(player, "Technique " .. string.lower(Config.ArcaneTiers[a.Tier]) .. " : « " .. a.Name .. " »")
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	for i, haven in ipairs(Config.Havens) do
		task.spawn(function()
			local m = ctx.arena:WaitForChild("Stele" .. i, 30)
			local slab = m and m:WaitForChild("Table", 10)
			local prompt = slab and slab:WaitForChild("ProximityPrompt", 10)
			if prompt then prompt.Triggered:Connect(function(player) learn(player, haven) end) end
		end)
	end
	function ctx.actions.arcane(player, p, id)
		if type(id) ~= "string" or not Config.Arcanes[id] or not p.arcanes[id] then return false, "Tu ne connais pas cette technique." end
		p.arcane = id
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, "« " .. Config.Arcanes[id].Name .. " » est prête sous ta main."
	end
	function eveil.cast(player, p, e)
		local id = p.arcane
		local a, t = id and Config.Arcanes[id], now()
		if not a then return tell(player, "Tu ne connais aucune technique secrète. Des stèles dorment dans les lieux spirituels") end
		if not free(p, e) or e.climbing or t < e.stun or t < e.cast or t < e.busy then return end
		local c = p.cultivation
		if c.Realm < a.Realm then return tell(player, "Ton corps ne la supporte plus : royaume « " .. C.Realms[a.Realm].Name .. " »") end
		if ctx.sealed(p) then return tell(player, "Déviation de Qi : ton souffle ne répond plus (" .. math.ceil(p.qiSeal - t) .. " s)") end
		local left = (p.arcaneAt[id] or 0) - os.time() -- à la montre : se déconnecter ne la rend pas
		if left > 0 then return tell(player, a.Name .. " : encore " .. left .. " s") end
		if e.qi < a.Qi then return tell(player, "Pas assez de Qi : il en faut " .. a.Qi) end
		local full = e.hum.MaxHealth
		if a.Life and e.hum.Health <= full * (a.Life + 0.05) or a.Left and e.hum.Health < full * 0.5 then return tell(player, "Dans cet état, elle te tuerait") end
		-- Ce qui blesse se demande deux fois
		if a.Tier > 1 and (e.sure ~= id or t > (e.sureAt or 0)) then
			e.sure, e.sureAt = id, t + 3
			return tell(player, a.Name .. " : " .. (a.Tier == 3 and "tu finiras au bord de la mort" or "ton corps va payer") .. ". Appuie encore")
		end
		e.sure = nil
		ctx.stopMeditating(e)
		p.arcaneAt[id] = os.time() + a.Cool
		ctx.setQi(e, e.qi - a.Qi)
		e.blocking = false
		e.model:SetAttribute("Garde", false)
		e.token += 1
		local token = e.token
		e.cast = t + a.Wind + 0.15 + 0.2 * ((a.Hits or 1) - 1)
		e.busy = e.cast
		local soul = Config.QiOf(p)
		local color = a.Tier > 1 and Color3.fromRGB(190, 20, 34) or soul and Config.QiAttr[soul].Main or Config.Colors[p.color].Color
		local seed = 6000 + a.Shape * 131
		fxEvent:FireAllClients("cast", { Qi = soul, Model = e.model, Name = a.Name, Color = color, Time = a.Wind, Full = true, Seed = seed, Hits = a.Hits or 1 })
		ctx.saveSoon(p)
		task.delay(a.Wind, function()
			if e.token ~= token or not alive(e) then return end -- interrompue : le Qi est perdu, pas le sang
			if a.Life then e.hum.Health = math.max(1, e.hum.Health - full * a.Life) elseif a.Left then e.hum.Health = math.max(1, full * a.Left) end
			if a.Injury then c.Injury = math.min(100, c.Injury + a.Injury * Config.BodyFx(p, "Injury", 1)) end
			if a.Seal then p.qiSeal = now() + a.Seal end
			if a.Tier > 1 then fxEvent:FireAllClients("deviation", e.model) end
			if a.Power then
				e.fury, e.furyPower = now() + a.Time, a.Power
				tell(player, "Ton sang brûle : " .. a.Time .. " secondes")
			end
			local purse = {} -- pas de plafond de palier ici (a.Cap), mais l'écart de royaume et le seuil de survie comptent
			for i = 1, a.Damage and a.Hits or 0 do
				if e.token ~= token or not alive(e) then break end
				fxEvent:FireAllClients("tech", { Model = e.model, CF = e.root.CFrame, Range = a.Range, Angle = a.Angle, Color = color, Qi = soul, Principle = "Lourd", Seed = seed, Shape = a.Shape, Index = i, Full = true })
				for _, b in ipairs(ctx.findTargets(e, a.Range, a.Angle, 10)) do
					local damage = a.Damage / a.Hits
					if b.player then damage = math.min(damage, b.hum.MaxHealth / (b.veil or 1) * a.Cap / a.Hits) end
					ctx.strike(e, b, damage, { Break = i == a.Hits, Knock = i == a.Hits and 50 or 8, Stun = 0.4, Tech = true, Purse = purse, Color = color })
					if e.token ~= token then break end
				end
				ctx.law.hit(e, a.Range, a.Angle, a.Damage / a.Hits, 10)
				if i < a.Hits then task.wait(0.2) end
			end
			if profiles[player] == p then ctx.sendState(player) end
		end)
	end

	--------------------------------------------------------------
	-- Haltères de pierre : cinq souffles, cinq efforts. Endurance, jamais de Qi.
	--------------------------------------------------------------
	local L = Config.Lift
	local taken = {}
	local function drop(player, p, e, lift, text)
		if p.lift ~= lift then return end
		p.lift, taken[lift.I] = nil, nil
		if lift.Stone then lift.Stone:Destroy() end
		if lift.Bar then lift.Bar:SetAttribute("Pris", nil) end
		if e.model.Parent then e.model:SetAttribute("Haltere", nil) end
		fxEvent:FireClient(player, "epreuve", nil)
		if text then tell(player, text) end
	end
	local function hold(e, size)
		local hand = e.model:FindFirstChild("RightHand") or e.model:FindFirstChild("Right Arm")
		if not hand then return nil end
		local m = Instance.new("Model")
		m.Name = "PierreLevee"
		for i, s in ipairs({ { V3(5, 0.4, 0.4), 0 }, { V3(1.1, size, size), -2.5 }, { V3(1.1, size, size), 2.5 } }) do
			local q = Instance.new("Part")
			q.Size, q.Color, q.Material = s[1], i == 1 and Color3.fromRGB(74, 52, 40) or Color3.fromRGB(134, 128, 120), i == 1 and Enum.Material.Wood or Enum.Material.Rock
			q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = hand, q, CFrame.new(-1.1 + s[2], -0.3, 0)
			w.Parent, q.Parent = q, m
		end
		m.Parent = e.model
		return m
	end
	function eveil.lift(player, i, bar)
		local p, spot = profiles[player], Config.Yard.Lifts[i]
		local e, w = p and p.ent, Config.Weights[spot.Weight]
		if not e or not alive(e) or not free(p, e) or e.air or e.climbing or (e.root.Position - spot.CF.Position).Magnitude > 14 then return end
		if now() < (e.fought or 0) + 5 then return tell(player, "Reprends ton souffle d'abord") end
		if taken[i] then return tell(player, "Quelqu'un s'en sert déjà") end
		if p.body.Level < w.Level then return tell(player, "Elle ne bouge pas d'un pouce. Arts externes niveau " .. w.Level) end
		if p.body.Level >= Config.MaxBody then return tell(player, "Ton corps n'a plus rien à apprendre d'une pierre") end
		if p.body.Level >= w.Top then return tell(player, "Trop légère pour toi maintenant : prends la suivante") end
		if e.stamina < w.Stamina then return tell(player, "Tes bras tremblent encore : attends que l'endurance remonte") end
		ctx.stopMeditating(e)
		ctx.setStamina(e, e.stamina - w.Stamina)
		local at = now() + 0.4
		local lift = { I = i, At = at, Hits = 0, Next = 1, From = spot.CF.Position + V3(0, 3, 0), Stone = hold(e, w.Size), Bar = bar }
		p.lift, taken[i] = lift, true
		if bar then bar:SetAttribute("Pris", true) end
		e.model:PivotTo(spot.CF * CFrame.new(0, 3.2, 0.6))
		e.model:SetAttribute("Haltere", at)
		fxEvent:FireClient(player, "epreuve", { At = at, Beats = L.Beats, Window = L.Window, Need = 3, Title = w.Name .. " : pousse ([Percee]) quand le cercle touche l'anneau" })
		task.spawn(function()
			local last = at + L.Beats[#L.Beats] + L.Window + 0.4
			while p.lift == lift and now() < last do
				task.wait(0.2)
				if profiles[player] ~= p or p.ent ~= e or not alive(e) or (e.fought or 0) > at or (e.root.Position - lift.From).Magnitude > 9 then return drop(player, p, e, lift, "La pierre t'échappe") end
			end
			drop(player, p, e, lift)
			if lift.Hits == 0 then return tell(player, "La pierre a gagné. Cette fois") end
			tell(player, lift.Hits .. " levées sur " .. #L.Beats .. (lift.Hits == #L.Beats and ", parfait" or ""))
			ctx.trainBody(e, w.Xp * lift.Hits / #L.Beats * (lift.Hits == #L.Beats and 1.2 or 1))
			ctx.sendState(player)
		end)
	end
	function eveil.beat(player, p, at)
		local lift, t = p.lift, now()
		if not lift then return end
		if type(at) ~= "number" or at ~= at or math.abs(at - t) > 0.5 then at = t end
		local dt = at - lift.At
		while L.Beats[lift.Next] and dt > L.Beats[lift.Next] + L.Window do lift.Next += 1 end
		local beat = L.Beats[lift.Next]
		if not beat or dt < beat - 0.7 then return end
		local good = math.abs(dt - beat) <= L.Window
		if good then lift.Hits += 1 end
		fxEvent:FireClient(player, "souffle", { I = lift.Next, Good = good })
		lift.Next += 1
	end
	-- Un mannequin forme les débutants : passé un certain niveau, la paille n'apprend plus rien
	function eveil.dummy(e, heavy)
		local p = profiles[e.player]
		if p and p.body.Level < Config.Dummy.Top then ctx.trainBody(e, heavy and Config.Dummy.Heavy or Config.Dummy.Light) end
	end

	--------------------------------------------------------------
	-- Bain d'herbes : le corps boit, et l'entraînement qui suit rapporte davantage
	--------------------------------------------------------------
	local T = Config.Bath
	local full = {}
	function eveil.bath(player, i)
		local p, cf = profiles[player], Config.Yard.Baths[i]
		local e = p and p.ent
		if not e or not alive(e) or not free(p, e) or e.air or e.climbing or (e.root.Position - cf.Position).Magnitude > 16 then return end
		if now() < (e.fought or 0) + 8 then return tell(player, "On n'entre pas couvert de sang. Attends un peu") end
		if full[i] then return tell(player, "La cuve est prise. Prends l'autre") end
		local rest = (p.body.Bath or 0) - os.time()
		if rest > 0 then return tell(player, "Ta peau en est encore pleine : reviens dans " .. math.ceil(rest / 60) .. " min") end
		if not ctx.pay(player, { Or = T.Or }) then return tell(player, "Il te faut " .. T.Or .. " or d'herbes") end
		ctx.stopMeditating(e)
		full[i], e.asleep = true, true
		e.blocking = false
		e.model:SetAttribute("Garde", false)
		e.token += 1
		e.busy, e.invuln = now() + T.Time, now() + T.Time
		p.body.Bath = os.time() + T.Rest
		e.root.Anchored = true
		e.model:PivotTo(cf * CFrame.new(0, 2.3, 0))
		e.model:SetAttribute("Bain", true)
		tell(player, "Ça brûle. C'est que ça marche")
		task.delay(T.Time, function()
			full[i], e.asleep = nil, nil
			if not e.root.Parent then return end
			e.root.Anchored = false
			e.model:SetAttribute("Bain", nil)
			if profiles[player] ~= p or p.ent ~= e or not alive(e) then return end
			e.model:PivotTo(cf * CFrame.new(0, 3.2, -6))
			local c = p.cultivation
			c.Toxicity = math.max(0, c.Toxicity - T.Purge)
			e.hum.Health = e.hum.MaxHealth
			ctx.trainBody(e, Config.BodyNeed(p.body.Level) * T.Part)
			p.body.Soak = os.time() + T.Soak
			ctx.saveSoon(p)
			ctx.sendState(player)
			tell(player, "Le corps a bu les herbes : pendant 5 minutes, l'entraînement rapporte moitié plus")
		end)
	end
	for _, group in ipairs({ { "Haltere", Config.Yard.Lifts, eveil.lift }, { "Bain", Config.Yard.Baths, eveil.bath } }) do
		for i in ipairs(group[2]) do
			task.spawn(function()
				local m = ctx.arena:WaitForChild(group[1] .. i, 30)
				local top = m and m:WaitForChild("Table", 10)
				local prompt = top and top:WaitForChild("ProximityPrompt", 10)
				if prompt then prompt.Triggered:Connect(function(player) group[3](player, i, m) end) end
			end)
		end
	end

	--------------------------------------------------------------
	-- Un quart de seconde
	--------------------------------------------------------------
	function eveil.step(p, e, dt)
		if not p.loaded then return end
		if e.air then airborne(p, e, dt) elseif e.light and p.cultivation.Realm >= Config.Air.Eau.Realm then onWater(p, e, dt) end
		local id = e.meditating and shown(p) or nil
		if e.model:GetAttribute("Embleme") ~= id then e.model:SetAttribute("Embleme", id) end
		e.lastAt = (e.lastAt or 0) + dt
		if e.lastAt >= 1 then
			e.lastAt = 0
			remember(p, e)
		end
	end

	-- Essais
	function ctx.admin.arcanes(p)
		for id in pairs(Config.Arcanes) do p.arcanes[id] = true end
		p.arcane, p.arcaneAt = p.arcane or "Tonnerre", {}
		return "Les six techniques secrètes, prêtes. Choisis avec la touche [Arcanes]."
	end
	function ctx.admin.transcender(p, player, e)
		if not p.birth then return "Il faut d'abord être né." end
		local c = p.cultivation
		c.Realm, c.Stage, c.Xp, c.Injury, p.qiSeal = 6, 1, 0, 0, nil
		if not c.Neigong then c.Neigong = "Commun" end
		C.Open(c)
		ctx.applyBody(e, true)
		ctx.setQi(e, math.huge)
		eveil.rise(player, p, e)
		return C.Rank(c) .. "."
	end
	return eveil
end

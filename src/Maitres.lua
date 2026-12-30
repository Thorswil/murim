--!nocheck
-- Serveur : les maîtres cachés. Un balayeur, un ermite, un gardien, un joueur de go. Ils ne se disent maîtres de rien.
-- S'incliner trois fois, l'arme rangée, ouvre une leçon par jour.
return function(ctx)
	local m = {}
	local Config, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive
	local C, R = ctx.Cultivation, Config.HermitRule
	local byId, spots = {}, {}
	for _, h in ipairs(Config.Hermits) do byId[h.Id] = h end

	function m.unpack(p, data, int)
		p.hermits = {}
		local saved = type(data.Maitres) == "table" and data.Maitres or {}
		for id in pairs(byId) do
			local s = saved[id]
			if type(s) == "table" then p.hermits[id] = { N = int(s.N, 0, 100000) or 0, At = int(s.At, 0, os.time()) or 0 } end
		end
		p.bows, p.sulk, p.lesson = {}, {}, nil
	end
	function m.pack(p, out) out.Maitres = p.hermits end

	-- Le respect se voit : arme rangée, pas de course, pas de sang sur les mains, aucune dette envers la maison
	local function rude(p, e, h)
		if (p.sulk[h.Id] or 0) > now() then return "Il ne te regarde plus. Reviens plus tard" end
		if p.weapon ~= "Poing" and not e.sheathed then return "Il regarde ta lame, puis le chemin par où tu es venu" end
		if e.light or e.air then return "« On ne s'incline pas en courant. »" end
		if p.cultivation.KillingIntent then return "Il pose la main sur ton épaule. Tes genoux plient. « Range ça. »" end
		if now() < (e.fought or -math.huge) + 10 then return "« Tu sens encore le combat. Assieds-toi d'abord. »" end
		if (p.grudge[h.House] or 0) >= 1 then return "« Ils te cherchent, là-haut. Va régler ça. »" end
		return nil
	end
	local function teach(player, p, e, h)
		local s = p.hermits[h.Id] or { N = 0, At = 0 }
		local first = s.N == 0
		p.hermits[h.Id] = { N = s.N + 1, At = os.time() }
		local text = h.Done
		if h.Gift == "Corps" then
			ctx.trainBody(e, R.Body)
		elseif h.Gift == "Souffle" then
			ctx.voie.addXp(player, p, e, R.Breath * math.max(1, p.cultivation.Realm))
		elseif h.Gift == "Sens" and first then
			p.cultivation.Perception = math.min(10, p.cultivation.Perception + 1)
			text ..= " Tu perçois mieux le Qi des autres."
		elseif h.Gift == "Portes" then
			ctx.formations.learn(player, p, h.House)
		end
		if not first and (h.Gift == "Sens" or h.Gift == "Portes") then ctx.voie.addXp(player, p, e, R.Breath) end
		fxEvent:FireAllClients("ring", e.root.Position - Vector3.new(0, 2.6, 0), Config.QiAttr[h.House].Main, 1, 16, 1.1)
		tell(player, text)
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	local function finish(player, p, e, l)
		if p.lesson ~= l then return end
		p.lesson = nil
		fxEvent:FireClient(player, "epreuve", nil)
		if profiles[player] ~= p or p.ent ~= e or not alive(e) then return end
		if l.Hits >= R.Need then return teach(player, p, e, l.H) end
		tell(player, l.Broken and "Tu t'éloignes. Il n'a rien dit, rien promis" or "« Non. » Il recommence, comme si tu n'étais pas là")
	end
	function m.bow(player, h)
		local p = profiles[player]
		local e = p and p.ent
		if not p or not p.loaded or not p.birth or not e or not alive(e) or p.jail or p.dream then return end
		if (e.root.Position - spots[h.Id]).Magnitude > 14 or p.lesson or p.trial or p.brew or p.lift or e.forging then return end
		local why = rude(p, e, h)
		if why then
			p.bows[h.Id] = nil
			return tell(player, why)
		end
		local t, b = now(), p.bows[h.Id]
		if not b or t - b.At > R.Forget then b = { N = 0, At = -math.huge } end
		if t - b.At < R.Gap then return end
		p.bows[h.Id] = b
		b.N, b.At = b.N + 1, t
		ctx.stopMeditating(e)
		fxEvent:FireAllClients("incline", e.model)
		if b.N < R.Bows then return tell(player, h.Bows[b.N]) end
		p.bows[h.Id] = nil
		local met = p.hermits[h.Id]
		if met and os.time() - met.At < R.Day then return tell(player, "« Une leçon par jour. Le reste, c'est à toi de le faire. »") end
		local l = { H = h, At = t + 1, Next = 1, Hits = 0, From = e.root.Position }
		p.lesson = l
		fxEvent:FireClient(player, "epreuve", { At = l.At, Beats = R.Beats, Window = R.Window, Need = R.Need, Title = h.Task .. " ([Percee]) quand le cercle touche l'anneau" })
		task.spawn(function()
			local last = l.At + R.Beats[#R.Beats] + R.Window + 0.6
			while p.lesson == l and now() < last do
				task.wait(0.2)
				if profiles[player] ~= p or p.ent ~= e or not alive(e) or (e.fought or 0) > t or (e.root.Position - l.From).Magnitude > 9 then
					l.Broken, l.Hits = true, 0
					break
				end
			end
			finish(player, p, e, l)
		end)
	end
	function m.beat(player, p, at)
		local l, t = p.lesson, now()
		if not l then return end
		if type(at) ~= "number" or at ~= at or math.abs(at - t) > 0.5 then at = t end
		local dt = at - l.At
		while R.Beats[l.Next] and dt > R.Beats[l.Next] + R.Window do l.Next += 1 end
		local beat = R.Beats[l.Next]
		if not beat or dt < beat - 0.6 then return end
		local good = math.abs(dt - beat) <= R.Window
		if good then l.Hits += 1 end
		fxEvent:FireClient(player, "souffle", { I = l.Next, Good = good })
		l.Next += 1
	end
	-- Lever la main sur lui : il n'est plus là où l'on frappe
	function m.struck(player, p, id, pos)
		local h, e = byId[id], p.ent
		if not h or not e or (p.sulk[id] or 0) > now() + R.Sulk - 1 then return end
		p.sulk[id], p.bows[id], p.lesson = now() + R.Sulk, nil, nil
		fxEvent:FireClient(player, "epreuve", nil)
		local away = Vector3.new(e.root.Position.X - pos.X, 0, e.root.Position.Z - pos.Z)
		ctx.push(e, e.root.Position - (away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1)), 75)
		fxEvent:FireAllClients("ring", pos, Config.QiAttr[h.House].Main, 1, 24, 0.5)
		tell(player, "Deux doigts. Tu n'as rien vu venir. « Reviens quand tu sauras saluer. »")
	end
	-- Jauger un maître caché n'apprend rien, et c'est déjà un indice
	function m.gauge(e)
		for id, at in pairs(spots) do
			local d = at - e.root.Position
			if d.Magnitude < 14 and (d.Magnitude < 5 or e.root.CFrame.LookVector:Dot(d.Unit) > 0.6) then return "Un vieil homme. Aucun Qi. Vraiment aucun ?" end
		end
		return nil
	end

	for i, who in ipairs(ctx.Folk.List) do
		local h = who.Hermit and byId[who.Hermit]
		if h then
			local at = who.Plan.Fixed.Position + Vector3.new(0, 3, 0)
			spots[h.Id] = at
			local part = Instance.new("Part")
			part.Name, part.Size, part.Position = "Maitre_" .. h.Id, Vector3.new(1, 1, 1), at + Vector3.new(0, -1.4, 0)
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency = true, false, false, false, 1
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance = "S'incliner", h.Job, 0.6, 9
			prompt.RequiresLineOfSight, prompt.Style = false, Enum.ProximityPromptStyle.Custom
			prompt.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow -- à côté de la bulle « Parler », pas à sa place
			prompt.Parent = part
			part.Parent = ctx.arena
			prompt.Triggered:Connect(function(player) m.bow(player, h) end)
		end
	end
	return m
end

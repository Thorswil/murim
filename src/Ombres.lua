--!nocheck
-- Serveur : souffle caché, déguisements, soupçon, missions d'espion, infiltrés. Le joueur ne reçoit que ce qui le concerne.
local folder = game:GetService("ReplicatedStorage"):WaitForChild("Murim")
local F, C, S = require(folder:WaitForChild("Factions")), require(folder:WaitForChild("Cultivation")), require(folder:WaitForChild("Espions"))
return function(ctx)
	local ombres = {}
	local Config, now, tell, fxEvent, profiles, alive, flat = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive, ctx.flat
	local law, Folk, portes = ctx.law, ctx.Folk, ctx.portes
	local rng = Random.new()
	local house = F.ById
	local function done(player, p, text)
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, text
	end

	--------------------------------------------------------------
	-- Les salles : chaque plancher intérieur est relevé une fois, au démarrage
	--------------------------------------------------------------
	local rooms, papers = {}, {}
	for _, d in ipairs(Config.Domains) do rooms[d.Id] = {} end
	for _, part in ipairs(ctx.arena:GetDescendants()) do
		if part.Name == "Dedans" and part:IsA("BasePart") then
			for _, d in ipairs(Config.Domains) do
				if flat(part.Position, Config.DomainPoint(d, 0, 0, 0)) < d.R + 40 then table.insert(rooms[d.Id], { CF = part.CFrame, W = part.Size.X / 2, D = part.Size.Z / 2 }) break end
			end
		end
	end
	ombres.rooms, ombres.papers = rooms, papers
	local function within(room, pos, high)
		local q = room.CF:PointToObjectSpace(pos)
		return math.abs(q.X) < room.W - 0.5 and math.abs(q.Z) < room.D - 0.5 and q.Y > -1.5 and q.Y < (high or 9)
	end
	function ombres.inside(id, pos)
		for _, room in ipairs(rooms[id]) do if within(room, pos) then return room end end
		return nil
	end
	-- Les papiers : juste sous la salle du maître ; à défaut, dans la première salle venue
	for _, d in ipairs(Config.Domains) do
		local seat, best = portes.chief(d.Id), nil
		if seat then
			for _, room in ipairs(rooms[d.Id]) do
				local below = seat.Y - room.CF.Position.Y
				local under = below > 6 and flat(room.CF.Position, seat) < room.W + room.D
				if under and (not best or not best.Under or below < best.Below) or not best then best = { CF = room.CF, Below = below, Under = under, W = room.W, D = room.D } end
			end
		end
		papers[d.Id] = best and (best.CF * CFrame.new(best.W * 0.45, 2.5, 0)).Position or seat
	end

	--------------------------------------------------------------
	-- Respiration de la Tortue
	--------------------------------------------------------------
	local function level(p) return math.min(S.Breath.Max, p.spy.Breath // S.Breath.Step) end
	local function hush(e, on)
		e.model:SetAttribute("Tortue", on or nil)
		e.hum.DisplayDistanceType = on and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
	end
	function ombres.breathe(player, p, e, on, why)
		local c = p.cultivation
		if on == nil then on = not c.StealthActive end
		if on == c.StealthActive then return end
		if on then
			if c.Realm < S.Breath.Realm then return tell(player, "Tu ne sens pas encore ton Qi : il faut le royaume « " .. C.Realms[S.Breath.Realm].Name .. " »") end
			if now() < (e.fought or -math.huge) + 5 then return tell(player, "Ton cœur bat trop fort pour se taire") end
			if e.qi < S.Breath.Start then return tell(player, "Pas assez de Qi") end
			ctx.setQi(e, e.qi - S.Breath.Start)
			tell(player, "Respiration de la Tortue : ton cœur ralentit. Marche doucement")
		else
			tell(player, why or "Ton souffle revient")
		end
		c.Tortoise, c.StealthActive = level(p), on
		hush(e, on)
		ctx.sendState(player)
	end

	--------------------------------------------------------------
	-- Costume et fausse plaque
	--------------------------------------------------------------
	local function plate(p)
		local a = p.spy.Plate
		return a and a.On and a.Until > os.time() and a or nil
	end
	function ombres.badge(p) local a = plate(p) return a and a.Id or nil end
	local function wear(p)
		local a = plate(p)
		p.costume = a and Config.Outfits[a.Id] or nil -- jamais dans p.town : ce qui s'y trouve est sauvegardé
		if p.ent and alive(p.ent) then ctx.dress(p.ent, p) end
	end
	local function strip(p)
		p.spy.Plate = nil
		wear(p)
	end

	--------------------------------------------------------------
	-- Où sont les employeurs
	--------------------------------------------------------------
	local spots = { Alliance = Config.Trone, Culte = portes.chief("Culte") }
	local second = {} -- un réseau peut avoir une deuxième oreille : le vallon de la Secte Hao
	for _, who in ipairs(Folk.List) do if who.Extra.Net then (who.Extra.Second and second or spots)[who.Extra.Net] = who.Plan.Fixed.Position end end
	ombres.net, ombres.second = spots, second
	local function close(player, pos) return pos ~= nil and ctx.nearEnough(player, pos + Vector3.new(0, 2, 0), 26) end
	local function at(player, net) return close(player, spots[net]) or close(player, second[net]) end
	-- Ce réseau accepte-t-il de te parler ?
	local function known(p, net)
		if not p.birth then return "Franchis d'abord la Porte du murim." end
		local side = p.spy.Mole and p.spy.Mole.For
		if net == "Alliance" and side ~= "Alliance" then
			if side == "Culte" or p.faction and F.Outlaw[p.faction.Id] then return "« Je sais très bien qui te nourrit. Dehors. »" end
			if p.wanted > 0 then return "« Un espion recherché, c'est un mauvais espion. »" end
			if p.rep < F.PassFame then return "« Fais d'abord parler de toi. » Il faut " .. F.PassFame .. " de réputation." end
		elseif net == "Culte" and side ~= "Culte" and not (p.faction and p.faction.Id == "Culte" and not side) then
			return "« Les ombres ne parlent qu'aux fidèles. »"
		end
		return nil
	end

	--------------------------------------------------------------
	-- Missions
	--------------------------------------------------------------
	-- Un disciple qui marche dehors, choisi au hasard dans la maison
	local function quarry(id)
		local list = {}
		for i, who in ipairs(Folk.List) do if who.House == id and who.Plan.Tour then table.insert(list, i) end end
		return #list > 0 and list[rng:NextInteger(1, #list)] or nil
	end
	local function aim(player, p)
		local j = p.spy.Job
		if not j then return fxEvent:FireClient(player, "cible", nil) end
		if j.Kind == "Suivre" and not j.Done then j.Who = j.Who or quarry(j.Id) end
		local goal = j.Done and spots[j.Net] or j.Kind == "Voler" and papers[j.Id] or j.Kind == "Ecouter" and portes.chief(j.Id) or nil
		fxEvent:FireClient(player, "cible", { Pos = goal, Who = not j.Done and j.Who or nil, Text = j.Done and "Faire ton rapport" or S.Jobs[j.Kind].Name })
	end
	local function finish(player, p)
		local j = p.spy.Job
		j.Done, j.Who = true, nil
		tell(player, "Tu as ce qu'il faut. Ressors, et fais ton rapport : " .. S.Nets[j.Net].Name)
		aim(player, p)
		done(player, p)
	end
	local function drop(player, p)
		p.spy.Job = nil
		aim(player, p)
	end
	function ctx.actions.spyjob(player, p, a)
		if type(a) ~= "table" then return false, "Demande incomplète." end
		local net, kind, id = a.Net, a.Kind, a.Id
		local n = type(net) == "string" and S.Nets[net]
		if not n or type(kind) ~= "string" or not table.find(n.Jobs, kind) or type(id) ~= "string" or not S.Target(net, kind, id) then return false, "Personne ne demande ça." end
		if not at(player, net) then return false, "Trop loin pour parler bas." end
		local no = known(p, net)
		if no then return false, no end
		if p.spy.Job then return false, "Finis d'abord ta mission en cours." end
		if now() < (p.spyRest or 0) then return false, "« Laisse retomber la poussière. » Encore " .. math.ceil(p.spyRest - now()) .. " s." end
		if p.faction and p.faction.Id == id and not (p.spy.Mole and p.spy.Mole.For == net) then return false, "Espionner les tiens ? Pas pour nous." end
		p.spy.Job = { Net = net, Kind = kind, Id = id, Done = false, N = 0 }
		aim(player, p)
		return done(player, p, S.Jobs[kind].Name .. ", " .. house[id].Name .. ". " .. S.Jobs[kind].Text)
	end
	function ctx.actions.spyleave(player, p)
		if not p.spy.Job then return false, "Aucune mission en cours." end
		drop(player, p)
		p.spyRest = now() + S.Rest
		return done(player, p, "Mission abandonnée.")
	end
	function ctx.actions.spyreport(player, p, net)
		local j = p.spy.Job
		if not j or j.Net ~= net then return false, "Tu n'as rien pour nous." end
		if not at(player, net) then return false, "Trop loin pour parler bas." end
		if not j.Done then return false, "Reviens quand ce sera fait." end
		local no = known(p, net)
		if no then return false, no end
		local mole = p.spy.Mole
		local gold = S.Pay(j.Kind, j.Id)
		if mole and mole.For == net and mole.In == j.Id then
			gold = math.floor(gold * S.Mole.Bonus)
			mole.N += 1
			mole.Heat = math.min(99, mole.Heat + S.Mole.Heat)
		end
		p.spy.Job, p.spyRest = nil, now() + S.Rest
		p.spy.Trust += 1
		if net == "Alliance" then p.rep += 3 elseif net == "Culte" and p.faction and p.faction.Id == "Culte" then ctx.fiefs.merit(player, p, 15) end
		ctx.addRes(player, "Or", gold)
		aim(player, p)
		return done(player, p, "« Bon travail. » +" .. gold .. " or.")
	end
	-- Les papiers du maître
	local function search(player, id)
		local p = profiles[player]
		local e = p and p.ent
		if not p or not p.loaded or not e or not alive(e) or p.jail or p.dream or p.feud or (e.root.Position - papers[id]).Magnitude > 14 then return end
		local j = p.spy.Job
		if j and j.Kind == "Voler" and j.Id == id and not j.Done then
			p.heat = math.min(95, (p.heat or 0) + 20) -- le papier craque
			finish(player, p)
		else
			tell(player, "Des comptes, des lettres. Rien qui te serve")
		end
	end
	for _, d in ipairs(Config.Domains) do
		if papers[d.Id] and not F.Open[d.Id] then portes.spot("Papiers" .. d.Id, papers[d.Id], "Fouiller", "Papiers du maître", function(player) search(player, d.Id) end, 2.5) end
	end

	--------------------------------------------------------------
	-- Acheter : costume, plaque, rondes
	--------------------------------------------------------------
	function ctx.actions.spyplate(player, p, a)
		if type(a) ~= "table" or type(a.Id) ~= "string" or not house[a.Id] or F.Open[a.Id] or type(a.Grade) ~= "number" or not S.Plates[a.Grade] then return false, "Cette plaque n'existe pas." end
		local g = S.Plates[a.Grade]
		if not at(player, "Hao") then return false, "Trop loin pour parler bas." end
		local no = known(p, "Hao")
		if no then return false, no end
		if p.spy.Trust < g.Trust then return false, "« Travaille d'abord pour quelqu'un. » Il faut " .. g.Trust .. " missions d'espion réussies." end
		if p.res.Or < g.Or then return false, "Il te faut " .. g.Or .. " or." end
		ctx.addRes(player, "Or", -g.Or)
		p.spy.Plate = { Id = a.Id, Grade = a.Grade, Until = os.time() + S.PlateDays * 86400, On = false }
		wear(p)
		return done(player, p, "Costume et plaque " .. g.Name .. " : " .. house[a.Id].Name .. ". Enfile-les loin des regards (Mon personnage).")
	end
	function ctx.actions.disguise(player, p)
		local a = p.spy.Plate
		if not a or a.Until <= os.time() then return false, "Tu n'as aucun déguisement." end
		if p.feud or ctx.fighting(p) then return false, "Pas en plein combat." end
		local e = p.ent
		if e and p.door and ombres.inside(p.door.Id, e.root.Position) then return false, "Pas ici : on te verrait." end
		a.On = not a.On
		wear(p)
		return done(player, p, a.On and "Te voilà « " .. F.RankName(a.Id, a.Grade) .. " ». Marche comme eux." or "Tu remets tes propres vêtements.")
	end
	function ctx.actions.spyrounds(player, p, a)
		if type(a) ~= "table" or type(a.Net) ~= "string" or type(a.Id) ~= "string" or not house[a.Id] or F.Open[a.Id] then return false, "On ne vend pas ça." end
		local n = S.Nets[a.Net]
		if not n or not n.Rounds then return false, "On ne vend pas ça." end
		if not at(player, a.Net) then return false, "Trop loin pour parler bas." end
		local no = known(p, a.Net)
		if no then return false, no end
		if p.res.Or < n.Rounds then return false, "Il te faut " .. n.Rounds .. " or." end
		ctx.addRes(player, "Or", -n.Rounds)
		p.rounds = p.rounds or {}
		p.rounds[a.Id] = now() + S.RoundsTime
		return done(player, p, "Tu connais leurs rondes pour vingt minutes : " .. house[a.Id].Name .. ".")
	end

	--------------------------------------------------------------
	-- Agents doubles
	--------------------------------------------------------------
	local function swap(player, p, f) -- changer de camp, sans que les secrets suivent
		local old = p.faction
		p.faction = f
		if old and p.cultivation.Neigong == old.Id and not p.arts[old.Id] and not (f and f.Id == old.Id) then p.cultivation.Neigong = p.cultivation.Realm >= 2 and "Commun" or nil end
		if p.ent then ctx.applyBody(p.ent, false) end
	end
	function ctx.actions.mole(player, p, net)
		local list = type(net) == "string" and S.MoleIn[net]
		if not list then return false, "Personne ne demande ça." end
		if not at(player, net) then return false, "Trop loin pour parler bas." end
		local no = known(p, net)
		if no then return false, no end
		local m = p.spy.Mole
		if m then
			-- Rentrer : on retrouve son nom, et une prime par rapport
			if p.spy.Job then return false, "Finis d'abord ta mission en cours." end
			local gold = math.min(10, m.N) * S.Mole.Prize
			p.spy.Mole = nil
			swap(player, p, m.Keep)
			if gold > 0 then ctx.addRes(player, "Or", gold) end
			law.remember(player, p)
			return done(player, p, "« Tu peux redevenir toi-même. »" .. (gold > 0 and " +" .. gold .. " or." or ""))
		end
		if p.spy.Job or p.feud then return false, "Pas maintenant." end
		if net == "Alliance" and p.rep < S.Mole.Fame then return false, "« Il me faut quelqu'un de sûr. » Il faut " .. S.Mole.Fame .. " de réputation." end
		if net == "Culte" and p.faction.Rank < S.Mole.Rank then return false, "« Prouve d'abord ta foi. » Il faut le rang de " .. F.RankName("Culte", S.Mole.Rank) .. "." end
		local free = {}
		for _, id in ipairs(list) do if net == "Culte" or (p.grudge[id] or 0) < 10 then table.insert(free, id) end end
		if #free == 0 then return false, "« Ils connaissent déjà ton visage. »" end
		local id = free[rng:NextInteger(1, #free)]
		p.spy.Mole = { For = net, In = id, Heat = 0, N = 0, Keep = p.faction }
		p.grudge[id] = nil -- un nouveau nom, un passé propre
		swap(player, p, { Id = id, Merit = 0, Rank = 1, Day = 0 })
		law.remember(player, p)
		fxEvent:FireClient(player, "serment", { Id = id, Rank = F.RankName(id, 1) })
		return done(player, p, "On t'a fait un passé. Pour tous, tu sers maintenant " .. house[id].Name .. ".")
	end
	local quit = ctx.actions.quit
	function ctx.actions.quit(player, p, ...)
		if p.spy.Mole then return false, "Tu es infiltré : seul celui qui t'envoie peut te rappeler." end
		return quit(player, p, ...)
	end

	--------------------------------------------------------------
	-- Démasqué
	--------------------------------------------------------------
	function ombres.unmask(player, p, e, id, text)
		p.heat = 0
		local a, j, mole = plate(p), p.spy.Job, p.spy.Mole
		if a then strip(p) end
		if j and j.Id == id then drop(player, p) p.spyRest = now() + S.Rest end
		p.passes[id] = nil
		local cost = F.Intrusion
		if mole and mole.In == id then
			p.spy.Mole = nil
			swap(player, p, mole.Keep)
			cost = F.LeavePrice[id] or 60
			tell(player, "Ta couverture est tombée. " .. house[id].Name .. " sait qui t'envoie")
		elseif p.faction and p.faction.Id == id then
			cost = 0 -- surpris à fouiller chez les siens : du mérite en moins, pas la guerre
			p.faction.Merit = math.max(0, p.faction.Merit - 20)
			tell(player, "Les tiens t'ont surpris : -20 de mérite")
		end
		if p.cultivation.StealthActive then ombres.breathe(player, p, e, false, "On t'a vu") end
		if a then tell(player, "Démasqué ! Ta fausse plaque est confisquée") end
		fxEvent:FireClient(player, "soupcon", 0)
		if cost > 0 then
			p.rep = math.max(0, p.rep - 1)
			law.offend(player, p, id, cost)
			law.avenge(player, p, id, 0.4)
			if text then tell(player, text) end
		end
		done(player, p)
	end
	-- Un membre de la maison jauge un faux frère ; un souffle caché n'offre rien à lire
	function ombres.gauged(player, p, other, q, b)
		if not q.spy then return nil end
		local a = plate(q)
		if q.cultivation.StealthActive and not C.Senses(p.cultivation, p.faction and p.faction.Id, q.cultivation, Config.Night(now())) then return "Tu ne sens personne. Pourtant…" end
		if a and p.faction and p.faction.Id == a.Id and C.Senses(p.cultivation, p.faction.Id, q.cultivation, Config.Night(now())) then
			q.heat = math.min(S.Caught, (q.heat or 0) + 50)
			tell(other, player.DisplayName .. " regarde ta plaque de trop près")
			return "Sa plaque est fausse !"
		end
		return nil
	end

	--------------------------------------------------------------
	-- Chaque seconde. Renvoie true si le joueur est couvert ou légitime : la porte n'a rien à dire
	--------------------------------------------------------------
	local SEE = 64
	local function watch(p, e, id, t, cover)
		local pos, most, who = e.root.Position, 0, nil
		for i, w in ipairs(Folk.List) do
			if w.House == id and Folk.Close(w, pos, SEE) then
				local s = Folk.Status[i]
				if not (s and s.Free > t and s.Kind ~= "Voit") then
					local cf, _, _, kind = Folk.Now(i, t)
					local far = cf and (cf.Position - pos).Magnitude or SEE
					if far < SEE and kind ~= "Dort" and math.abs(cf.Position.Y - pos.Y) < 9 then
						local rise = S.Rise({ Sight = portes.sight(p, e, id, w.Job), Far = far / SEE, Plate = cover, Breath = p.cultivation.StealthActive, Rounds = p.rounds and (p.rounds[id] or 0) > t, Elder = string.find(w.Job, "^Maître") or string.find(w.Job, "^Ancien") })
						if rise > most then most, who = rise, i end
					end
				end
			end
		end
		return most, who
	end
	function ombres.step(player, p, e, t)
		local c, spy = p.cultivation, p.spy
		local id = p.door and p.door.Id
		local pos = e.root.Position
		local room = id and ombres.inside(id, pos) or nil
		-- Le souffle : il coûte du Qi, et ne supporte ni la course ni les coups
		if c.StealthActive then
			local v = e.root.AssemblyLinearVelocity
			ctx.setQi(e, e.qi - S.BreathDrain(level(p)))
			if e.qi < 1 then ombres.breathe(player, p, e, false, "Plus de Qi : ton souffle revient d'un coup")
			elseif t < (e.fought or -math.huge) + 1 then ombres.breathe(player, p, e, false, "Le combat réveille ton cœur")
			elseif Vector3.new(v.X, 0, v.Z).Magnitude > 24 then ombres.breathe(player, p, e, false, "Tu cours : ton souffle s'entend")
			end
		end
		if spy.Plate and spy.Plate.Until <= os.time() then
			strip(p)
			tell(player, "Ta fausse plaque ne trompe plus personne : elle a trop servi")
			done(player, p)
		end
		if spy.Mole then spy.Mole.Heat = math.max(0, spy.Mole.Heat - S.Mole.Fade) end
		local j = spy.Job
		-- Suivre quelqu'un : dehors comme dedans
		if j and j.Kind == "Suivre" and not j.Done then
			if not j.Who then aim(player, p) end
			local cf = j.Who and Folk.Now(j.Who, t)
			if cf then
				local far = (cf.Position - pos).Magnitude
				if far < S.Jobs.Suivre.Near then
					if j.N > 0 then tell(player, "Il s'est retourné. Recommence, de plus loin") end
					j.N = 0
				elseif far < S.Jobs.Suivre.Far then
					j.N += 1
					if j.N % 10 == 0 and j.N < S.Jobs.Suivre.Need then tell(player, "Tu le suis : " .. j.N .. " / " .. S.Jobs.Suivre.Need) end
					if j.N >= S.Jobs.Suivre.Need then finish(player, p) end
				end
			end
		end
		if p.feud or p.duel or p.god or not id or F.Open[id] then
			if (p.heat or 0) > 0 then p.heat = 0 fxEvent:FireClient(player, "soupcon", 0) end
			return p.feud ~= nil
		end
		local busy = j ~= nil and j.Id == id and j.Kind ~= "Suivre" and not j.Done
		local right = portes.right(p, id)
		local a = plate(p)
		local cover = a and a.Id == id and a.Grade or (right and busy) and 3 or nil -- celui qui a sa plaque et une mission trahit, sous un bon masque
		local before = p.heat or 0
		if room and (busy or not right) then
			local rise, who = watch(p, e, id, t, cover)
			if spy.Mole and spy.Mole.In == id then rise *= 1 + spy.Mole.Heat / 60 end
			if c.MaskedRealm and c.MaskedRealm < c.Realm then rise *= 0.8 end
			rise *= Config.BodyFx(p, "Heat", 1)
			p.heat = rise > 0 and math.min(S.Caught, before + rise) or math.max(0, before - S.Cool)
			if c.StealthActive and rise > 0 and spy.Breath < S.Breath.Step * S.Breath.Max then
				spy.Breath += 1
				if spy.Breath % S.Breath.Step == 0 then
					c.Tortoise = level(p)
					done(player, p)
					tell(player, "Respiration de la Tortue, niveau " .. c.Tortoise)
				end
			end
			if who and before < S.Doubt and p.heat >= S.Doubt then portes.say(who, cover and "Je ne t'ai jamais vu, toi…" or "Il y a quelqu'un ?") end
			if p.heat >= S.Caught and (cover or p.door.Warned) then
				if who then portes.say(who, cover and "Un espion ! Fermez les portes !" or "Il est encore là ! À moi !") end
				p.door.Warned = nil
				ombres.unmask(player, p, e, id, "L'alarme sonne")
				return true
			elseif p.heat >= S.Caught then
				p.door.Warned = t
				p.heat = 40
				if who then portes.say(who, "Un intrus ! Où est ta plaque ?") end
				tell(player, "On t'a vu : cette salle est réservée aux membres. Ressors")
			end
			-- Écouter à travers le plancher
			if busy and j.Kind == "Ecouter" then
				local seat, k = portes.chief(id), S.Jobs.Ecouter
				if seat and flat(seat, pos) < k.Far and math.abs(seat.Y - pos.Y) < k.High then
					j.N += 1
					if j.N % 5 == 0 and j.N < k.Need then tell(player, "Tu écoutes : " .. j.N .. " / " .. k.Need) end
					if j.N >= k.Need then finish(player, p) end
				end
			end
		else
			p.heat = math.max(0, before - S.Cool)
			if p.door.Warned and not room and t - p.door.Warned > 3 and p.heat == 0 then p.door.Warned = nil end
		end
		if math.floor(p.heat / 4) ~= math.floor(before / 4) then fxEvent:FireClient(player, "soupcon", p.heat) end
		return false
	end
	-- Après une naissance, une mort ou une arrivée : le costume et le repère reviennent
	function ombres.back(player, p, e)
		if e.shadow then return end
		e.shadow = true
		if p.cultivation.StealthActive then p.cultivation.StealthActive = false end
		p.cultivation.Tortoise = level(p)
		if plate(p) then wear(p) end
		if p.spy.Job then aim(player, p) end
	end
	function ombres.unpack(p, data) p.spy = S.Unpack(data.Spy, p.faction, os.time()) end

	local function ear(name, net, pos) portes.spot(name, pos + Vector3.new(0, 2, 0), "Parler bas", S.Nets[net].Name, function(player) fxEvent:FireClient(player, "reseau", net) end) end
	for net, pos in pairs(spots) do if net == "Hao" or net == "Mendiants" then ear("Reseau" .. net, net, pos) end end
	for net, pos in pairs(second) do ear("Vallon" .. net, net, pos) end

	-- Boutons d'essai
	function ctx.admin.espion(p, player)
		p.spy.Trust = math.max(p.spy.Trust, 5)
		p.spyRest = 0
		done(player, p)
		return "Les réseaux te font confiance."
	end
	return ombres
end

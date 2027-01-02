--!nocheck
-- Serveur : rejoindre une faction et en devenir chef, villages protégés, raids de bandits, tributs.
local folder = game:GetService("ReplicatedStorage"):WaitForChild("Murim")
local F, C = require(folder:WaitForChild("Factions")), require(folder:WaitForChild("Cultivation"))
return function(ctx)
	local fiefs = { Raids = {} }
	local Config, now, tell, fxEvent, profiles, ents, alive, flat = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.ents, ctx.alive, ctx.flat
	local law, Folk = ctx.law, ctx.Folk
	local rng = Random.new()
	local house = F.ById
	local function done(player, p, text)
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, text
	end

	--------------------------------------------------------------
	-- Qui se bat contre qui. nil : la règle habituelle décide.
	-- e.side : faction d'un personnage ; e.ally : joueur qu'il suit ; e.prey : seule faction qu'un gardien combat
	--------------------------------------------------------------
	function fiefs.side(e)
		if e.player then
			local p = profiles[e.player]
			return p and p.faction and p.faction.Id
		end
		return e.side
	end
	function fiefs.hostile(a, b)
		if a.player and b.player or not (a.side or b.side) then return nil end
		if a.static or b.static then return false end
		if a.ally and b.player or b.ally and a.player then return false end
		local sa, sb = fiefs.side(a), fiefs.side(b)
		if not a.player and not b.player then
			if a.law or b.law then return false end
			return sa ~= nil and sb ~= nil and sa ~= sb and (a.prey == nil or a.prey == sb) and (b.prey == nil or b.prey == sa)
		end
		if a.prey then return sb == a.prey end
		if b.prey then return sa == b.prey end -- on ne blesse pas les gardiens par mégarde
		return sa == nil or sb == nil or sa ~= sb
	end
	function fiefs.friend(player, side)
		local p = profiles[player]
		return side ~= nil and p ~= nil and p.faction ~= nil and p.faction.Id == side
	end

	--------------------------------------------------------------
	-- Mérite et rangs
	--------------------------------------------------------------
	function fiefs.merit(player, p, n)
		local f = p.faction
		if not f then return end
		f.Merit = math.clamp(f.Merit + n, 0, 100000)
		local rank = f.Rank == 5 and 5 or F.MeritRank(f.Merit, p.cultivation.Realm)
		if rank > f.Rank then
			tell(player, house[f.Id].Name .. " : te voilà " .. F.RankName(f.Id, rank))
			if rank == 2 then tell(player, "Tu connais maintenant le neigong de ta faction (Mon personnage, Cultivation)") end
		end
		f.Rank = math.max(f.Rank, rank)
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	-- Un maître vient d'être battu en défi
	function fiefs.beaten(player, p, id)
		local f = p.faction
		if not f then return end
		if f.Id ~= id then return fiefs.merit(player, p, F.Raise.Maitre) end
		if f.Rank == 5 then return end
		if f.Rank == 4 and f.Merit >= F.Merit[5] and p.cultivation.Realm >= F.Realm[5] then
			f.Rank = 5
			fxEvent:FireAllClients("tell", player.DisplayName .. " a renversé " .. Config.Arts[id].Master .. " : " .. F.RankName(id, 5) .. " !")
			fxEvent:FireClient(player, "chef", { Name = F.RankName(id, 5), Id = id })
			ctx.saveSoon(p)
			ctx.sendState(player)
		else
			tell(player, "Tu l'as battu, mais les tiens ne te suivraient pas encore : il faut " .. F.Merit[5] .. " de mérite et le rang de " .. F.RankName(id, 4))
		end
	end
	-- Le Culte ne quitte jamais l'esprit des neuf sectes
	function fiefs.floor(p, id) return p.faction and p.faction.Id == "Culte" and not (p.spy and p.spy.Mole) and table.find(F.Orthodox, id) and F.CultGrudge or 0 end
	-- Frapper les siens coûte du mérite
	function fiefs.betray(player, p, id)
		if p.faction and p.faction.Id == id then
			p.faction.Merit = math.max(0, p.faction.Merit - 20)
			tell(player, "Tu lèves la main sur les tiens : -20 de mérite")
		end
	end
	local function boardSpot(d)
		local relay
		for _, r in ipairs(Config.Relays) do if r.Name == d.Name then relay = r break end end
		if not relay then return nil end
		return Vector3.new(relay.X + 12, relay.Y or 0, relay.Z + 4)
	end
	local chiefs = {}
	for _, who in ipairs(Folk.List) do if who.Extra.Master then chiefs[who.House] = who.Plan.Fixed.Position end end
	local function atBoard(player, id)
		if chiefs[id] and ctx.nearEnough(player, chiefs[id], 26) then return true end -- ou devant le chef lui-même
		local spot = boardSpot(house[id])
		return spot ~= nil and ctx.nearEnough(player, spot + Vector3.new(0, 3, 0), 40)
	end
	fiefs.atBoard = atBoard
	function ctx.actions.join(player, p, id)
		local d = type(id) == "string" and house[id]
		if not d then return false, "Faction inconnue." end
		if not p.birth then return false, "Franchis d'abord la Porte du murim." end
		if not atBoard(player, id) then return false, "Le registre de " .. d.Name .. " est trop loin." end
		if p.faction then return false, p.faction.Id == id and "Ton nom est déjà dans ce registre." or "Tu sers déjà " .. house[p.faction.Id].Name .. ". Quitte-les d'abord." end
		if (p.grudge[id] or 0) >= 1 then return false, d.Name .. " te cherche. Paie d'abord réparation à leur porte." end
		if not F.Outlaw[id] then
			if p.wanted > 0 then return false, "« Ta tête est affichée à Luoyang. Reviens quand ton nom sera propre. »" end
			if p.rep < F.JoinFame then return false, "« On ne te connaît pas. » Il faut " .. F.JoinFame .. " de réputation." end
		end
		local open, why = ctx.journal.entry(player, p, id)
		if not open then return false, why end
		p.faction = { Id = id, Merit = 0, Rank = 1, Day = 0 }
		if p.art ~= id then p.art = p.arts[id] and id or nil end -- le Qi prend tout de suite la couleur de la maison ; un autre art gagné se reporte quand on veut
		ctx.house(player, p, id)
		if id == "Culte" then
			for _, o in ipairs(F.Orthodox) do p.grudge[o] = math.max(p.grudge[o] or 0, 30) end
			law.remember(player, p)
		end
		fxEvent:FireClient(player, "serment", { Id = id, Rank = F.RankName(id, 1) })
		return done(player, p, "Ton nom est dans le registre : " .. F.RankName(id, 1) .. ". Sa tenue, son arme et son souffle sont à toi.")
	end
	function ctx.actions.quit(player, p)
		local f = p.faction
		if not f then return false, "Tu ne sers personne." end
		if p.feud or ctx.fighting(p) then return false, "Pas en plein combat." end
		p.faction = nil
		-- Les secrets de la faction repartent avec elle, sauf ceux appris en battant le maître
		if p.cultivation.Neigong == f.Id and not p.arts[f.Id] then p.cultivation.Neigong = "Commun" end
		if p.ent then ctx.applyBody(p.ent, false) end
		ctx.unhouse(p, f.Id)
		-- Élevé là sans l'avoir choisi, et rien reçu depuis : on peut partir la tête haute
		if p.birth and Config.RaisedBy[p.birth.Origin] == f.Id and f.Rank == 1 and f.Merit == 0 then return done(player, p, house[f.Id].Name .. " te laisse aller. « La porte reste ouverte. »") end
		law.offend(player, p, f.Id, F.LeavePrice[f.Id] or 25)
		return done(player, p, house[f.Id].Name .. " ne te pardonne pas ton départ.")
	end
	function ctx.actions.wage(player, p)
		local f = p.faction
		if not f then return false, "Tu ne sers personne." end
		if not atBoard(player, f.Id) then return false, "La solde se touche au registre de ta faction." end
		local today = os.time() // 86400
		if f.Day >= today then return false, "Tu as déjà touché ta solde aujourd'hui." end
		f.Day = today
		ctx.addRes(player, "Or", F.Wage[f.Rank])
		return done(player, p, "Solde de " .. F.RankName(f.Id, f.Rank) .. " : +" .. F.Wage[f.Rank] .. " or.")
	end

	--------------------------------------------------------------
	-- Un combattant de faction : pillard, gardien d'un village, ou homme de main
	--------------------------------------------------------------
	local function foeNear(e, center, reach)
		local best, dist = nil, reach
		for _, b in pairs(ents) do
			if b ~= e and alive(b) and not b.static and (not center or flat(b.root.Position, center) < reach + 40) and fiefs.hostile(e, b) then
				-- Un village en feu a mieux à faire que de courir après un passant qui n'a rien demandé
				local d = (b.root.Position - e.root.Position).Magnitude
				if d < dist then best, dist = b, d end
			end
		end
		return best, dist
	end
	local function spawn(id, job, at, setup)
		local spec = law.warrior(id, job)
		if setup.Tier then spec.Tier = setup.Tier end
		local ok, model, hum, root = pcall(ctx.buildHuman, setup.Title or spec.Title, spec.Cloth, Color3.fromRGB(45, 38, 35), spec.Health, setup.Speed or 17, at)
		if not ok or not hum or not root then
			warn("[Murim] Un membre de faction n'a pas pu apparaître :", model)
			return nil
		end
		model.Parent = ctx.fighters
		pcall(function() root:SetNetworkOwner(nil) end)
		local e = ctx.newEnt(model, hum, root, nil)
		ctx.skin(e, spec.Look, spec.Weapon, id)
		e.side, e.hitBy, e.nextTech, e.boss = id, {}, now() + 5, spec.Boss
		e.prey, e.ally = setup.Prey, setup.Ally
		ctx.giveWeapon(e, spec.Weapon)
		ctx.play(e, "Idle")
		task.spawn(function()
			local mind = Random.new()
			while alive(e) and setup.On() do
				task.wait(0.15)
				local home = setup.Home()
				if root.Position.Y < home.Y - 40 then model:PivotTo(CFrame.new(home + Vector3.new(0, 4, 0))) end
				local target, dist = foeNear(e, home, setup.Sight)
				local moving = false
				if now() < e.stun then
					hum:MoveTo(root.Position)
				elseif target then
					if ctx.brain.far(e, target, spec, mind, dist) then
						moving = false
					elseif dist > 6.5 then
						if dist > 13 or not target.player or ctx.mayAttack(e, target) then
							hum:MoveTo(target.root.Position)
							moving = true
						else
							hum:MoveTo(root.Position)
							ctx.face(e, target)
						end
					elseif not target.player or ctx.mayAttack(e, target) then
						ctx.foeFight(e, target, spec, mind)
						task.wait(mind:NextNumber(0.2, 0.6))
					end
				elseif flat(root.Position, home) > (setup.Close or 5) then
					if flat(root.Position, home) > 130 then model:PivotTo(CFrame.new(home + Vector3.new(0, 4, 0))) else hum:MoveTo(home) end
					moving = true
				else
					hum:MoveTo(root.Position)
				end
				ctx.walkAnim(e, moving)
			end
			ents[model] = nil
			if hum.Health <= 0 and setup.Fallen then setup.Fallen(e) end
			task.wait(hum.Health <= 0 and 3 or 0.5)
			model:Destroy()
		end)
		return e
	end
	local function stand(x, y, z) return Vector3.new(x, math.max(ctx.ground(x, z) or y, y - 6), z) end

	--------------------------------------------------------------
	-- Hommes de main : à partir du quatrième rang, on ne marche plus seul
	--------------------------------------------------------------
	function ctx.actions.call(player, p)
		local f, e = p.faction, p.ent
		if not f or f.Rank < 4 then return false, "Personne ne te suit encore. Monte jusqu'au rang de " .. (f and F.RankName(f.Id, 4) or "chef") .. "." end
		if not e or not alive(e) or p.jail then return false, "Pas maintenant." end
		local left = math.ceil((p.callAt or 0) - now())
		if left > 0 then return false, "Tes hommes se reposent encore : " .. left .. " s." end
		p.callAt = now() + 420
		local untilTime = now() + 180
		-- Ses disciples directs d'abord, l'héritier en tête ; des gardes complètent
		local team = {}
		for _, h in ipairs(p.line and p.line.Heirs or {}) do if h.Id == 0 and h.House == f.Id then table.insert(team, h.Rank == "Heritier" and 1 or #team + 1, h) end end
		local n = math.max(f.Rank == 5 and 3 or 2, #team)
		for i = 1, n do
			local a, h = i / n * math.pi * 2, team[i]
			local offset = Vector3.new(math.cos(a) * 7, 0, math.sin(a) * 7)
			spawn(f.Id, (h or i == 1 and f.Rank == 5) and "Ancien" or "Garde", CFrame.new(e.root.Position + offset + Vector3.new(0, 2, 0)), {
				Ally = player, Speed = 24, Sight = 34, Close = 6, Tier = h and h.Rank == "Heritier" and 4 or nil, Title = h and h.Name .. " · " .. F.DirectName[h.Rank] or F.RankName(f.Id, 2) .. " de " .. player.DisplayName,
				On = function() return now() < untilTime and profiles[player] == p and p.faction == f and p.ent ~= nil and alive(p.ent) end,
				Home = function() return p.ent and p.ent.root.Position + offset or e.root.Position end,
			})
		end
		return true, "Tes hommes arrivent. Ils se battent à tes côtés trois minutes."
	end

	--------------------------------------------------------------
	-- Villages : la peur, les raids, les gardiens
	--------------------------------------------------------------
	local function centre(f) return Vector3.new(f.X, f.Y or 0, f.Z) end
	local BEG = { "Pitié, la récolte a été mauvaise !", "Prenez tout, mais laissez les enfants !", "On a déjà payé le mois dernier…", "Quelqu'un ! Aidez-nous !" }
	local THANKS = { "Ils sont partis ! Merci, merci !", "Mes enfants te doivent la vie.", "On racontera ce jour-là." }
	-- Les gens du village réagissent : Kind « Peur » ou « Voit »
	local function crowd(f, kind, lines, seconds)
		local t, list, pos = now(), {}, centre(f)
		for i, who in ipairs(Folk.List) do
			if #list >= 9 then break end
			local s = Folk.Status[i]
			if not who.House and not Folk.IsGuard(who) and not (s and s.Free > t and s.Kind ~= "Peur") and Folk.Close(who, pos, f.R) then
				local cf = Folk.Now(i, t)
				if cf and flat(cf.Position, pos) < f.R then
					table.insert(list, { I = i, Kind = kind, At = kind == "Peur" and cf or nil, Free = kind == "Peur" and t + seconds or t, Say = #list % 4 == 0 and lines[rng:NextInteger(1, #lines)] or nil })
				end
			end
		end
		if #list > 0 then law.show(list) end
		return #list
	end
	fiefs.crowd = crowd
	local function near(f, reach)
		local list = {}
		for player, p in pairs(profiles) do
			if p.loaded and p.birth and not p.jail and not p.dream and p.ent and alive(p.ent) and flat(p.ent.root.Position, centre(f)) < reach then table.insert(list, player) end
		end
		return list
	end
	local function finish(raid, how)
		if not raid.On then return end
		raid.On = false
		local f = raid.Fief
		fiefs.Raids[f.Id] = nil
		for _, player in ipairs(near(f, 420)) do fxEvent:FireClient(player, "raid", nil) end
		if how == "sauve" then
			crowd(f, "Voit", THANKS, 0)
			for player in pairs(raid.Heroes) do
				local p = profiles[player]
				if p then
					local gold = 25 + 10 * p.cultivation.Realm
					ctx.addRes(player, "Or", gold)
					p.rep += 6
					p.saved = p.saved or {}
					p.saved[f.Id] = now() + 600
					if p.faction and p.faction.Id == f.Guard then fiefs.merit(player, p, F.Raise.Raid * 2) elseif p.faction and not F.Outlaw[p.faction.Id] then fiefs.merit(player, p, F.Raise.Raid) end
					tell(player, f.Name .. " est sauf : +" .. gold .. " or, +6 de réputation" .. (p.sect and p.land and not p.fiefs[f.Id] and ". L'ancien veut te parler (son panneau)" or ""))
					ctx.saveSoon(p)
					ctx.sendState(player)
				end
			end
		elseif how == "pille" then
			for _, player in ipairs(near(f, 420)) do
				local p = profiles[player]
				if fiefs.friend(player, f.Threat) then
					ctx.addRes(player, "Or", 20)
					fiefs.merit(player, p, F.Raise.Raid)
					tell(player, f.Name .. " a payé. Ta part : 20 or")
				else
					tell(player, f.Name .. " a payé le tribut. Les pillards repartent")
				end
				if p.fiefs[f.Id] then
					p.fiefs[f.Id] = os.time()
					ctx.sendState(player)
				end
			end
		end
	end
	function fiefs.raid(f)
		if fiefs.Raids[f.Id] then return end
		local raid = { Fief = f, On = true, Until = now() + F.RaidTime, Left = 3, Heroes = {} }
		fiefs.Raids[f.Id] = raid
		local c = centre(f)
		for i = 1, 3 do
			local a = i / 3 * math.pi * 2 + rng:NextNumber(0, 1)
			local post = stand(f.X + math.cos(a) * 13, f.Y or 0, f.Z + math.sin(a) * 13)
			local e = spawn(f.Threat, i == 1 and "Garde" or "Disciple", CFrame.new(stand(f.X + math.cos(a) * 34, f.Y or 0, f.Z + math.sin(a) * 34) + Vector3.new(0, 4, 0)), {
				Title = i == 1 and "Percepteur · " .. house[f.Threat].Name or F.RankName(f.Threat, 2), Sight = 26, Close = 4,
				On = function() return raid.On end, Home = function() return post end,
				Fallen = function(e)
					for player in pairs(e.hitBy) do
						raid.Heroes[player] = true
						if profiles[player] then law.offend(player, profiles[player], f.Threat, 10) end
					end
					raid.Left -= 1
					if raid.Left <= 0 then finish(raid, "sauve") end
				end,
			})
			if not e then raid.Left -= 1 end
		end
		if raid.Left <= 0 then return finish(raid) end
		for _, player in ipairs(near(f, 420)) do
			fxEvent:FireClient(player, "raid", { Name = f.Name, By = house[f.Threat].Name, Until = raid.Until, X = c.X, Z = c.Z, Mine = fiefs.friend(player, f.Threat) or nil })
		end
		task.spawn(function()
			local helped = false
			while raid.On do
				crowd(f, "Peur", BEG, 6)
				task.wait(5)
				local left = raid.Until - now()
				-- La secte qui veille sur ce village finit par arriver
				if raid.On and not helped and left < F.RaidTime - 35 then
					helped = true
					for i = 1, 2 do
						local at = stand(f.X + i * 8 - 12, f.Y or 0, f.Z + 40)
						spawn(f.Guard, "Garde", CFrame.new(at + Vector3.new(0, 4, 0)), {
							Prey = f.Threat, Title = "Gardien · " .. house[f.Guard].Name, Sight = 90, Close = 12, Speed = 19,
							On = function() return raid.On end, Home = function() return c end,
						})
					end
					for _, player in ipairs(near(f, 420)) do tell(player, house[f.Guard].Name .. " envoie ses gardiens") end
				end
				if raid.On and left <= 0 then finish(raid, "pille") end
			end
		end)
	end
	-- Un raid ne commence que s'il y a quelqu'un pour le voir
	task.spawn(function()
		local at = {}
		while true do
			task.wait(5)
			for _, f in ipairs(F.Fiefs) do
				if #near(f, f.R + 70) > 0 then
					at[f.Id] = at[f.Id] or now() + F.RaidFirst
					if now() >= at[f.Id] and not fiefs.Raids[f.Id] then
						at[f.Id] = now() + rng:NextNumber(F.RaidRest[1], F.RaidRest[2]) + F.RaidTime
						fiefs.raid(f)
					end
				end
			end
		end
	end)

	--------------------------------------------------------------
	-- Le panneau de l'ancien : protéger, percevoir, rançonner
	--------------------------------------------------------------
	local function atFief(player, id)
		local f = type(id) == "string" and F.Fief[id]
		if not f then return nil, "Village inconnu." end
		if not ctx.nearEnough(player, Vector3.new(f.X + f.Board[1], (f.Ground or f.Y or 0) + 3, f.Z + f.Board[2]), 40) then return nil, "Va voir l'ancien du village." end
		if fiefs.Raids[id] then return nil, "Pas pendant le raid !" end
		return f
	end
	function ctx.actions.protect(player, p, id)
		local f, why = atFief(player, id)
		if not f then return false, why end
		if not p.sect or not p.land then return false, "« Protégés par qui ? » Il te faut ta propre secte, et un terrain." end
		if p.fiefs[id] then return false, "Ta bannière y flotte déjà." end
		if not p.saved or (p.saved[id] or 0) < now() then return false, "« Prouve-le. » Repousse d'abord un raid sur ce village." end
		p.fiefs[id] = os.time()
		fxEvent:FireAllClients("tell", f.Name .. " passe sous la protection de « " .. p.sect.Name .. " »")
		p.rep += 5
		return done(player, p, f.Name .. " te confie sa sécurité. Repasse chercher son tribut.")
	end
	function ctx.actions.tribute(player, p, id)
		local f, why = atFief(player, id)
		if not f then return false, why end
		if not p.fiefs[id] then return false, "Ce village ne te doit rien." end
		local gold = F.Tribute(p.fiefs[id], os.time())
		if gold < 1 then return false, "« Laisse-nous le temps de vendre la récolte. »" end
		p.fiefs[id] = os.time()
		ctx.addRes(player, "Or", gold)
		return done(player, p, "Tribut de " .. f.Name .. " : +" .. gold .. " or.")
	end
	function ctx.actions.racket(player, p, id)
		local f, why = atFief(player, id)
		if not f then return false, why end
		local g = p.faction
		if not g or not F.Outlaw[g.Id] then return false, "Tu n'as pas la tête d'un bandit. Il faut servir une faction hors-la-loi." end
		if p.fiefs[id] then return false, "Rançonner ceux que tu protèges ? Même les bandits ont honte." end
		local left = math.ceil((p.racket[id] or 0) + F.RacketRest - os.time())
		if left > 0 then return false, "Ils n'ont plus rien. Reviens dans " .. math.ceil(left / 60) .. " min." end
		p.racket[id] = os.time()
		local gold = F.RacketGold[g.Rank]
		ctx.addRes(player, "Or", gold)
		crowd(f, "Peur", BEG, 12)
		law.crime(player, p, 30, 6, "Tu rançonnes " .. f.Name)
		law.offend(player, p, f.Guard, 25)
		fiefs.merit(player, p, F.Raise.Tribut)
		-- Les protecteurs du village ne laissent pas passer
		if not p.god then law.avenge(player, p, f.Guard, 7, true) end
		return done(player, p, "Tribut arraché : +" .. gold .. " or, +" .. F.Raise.Tribut .. " de mérite. " .. house[f.Guard].Name .. " arrive !")
	end

	--------------------------------------------------------------
	-- Registres devant chaque domaine, panneaux des villages
	--------------------------------------------------------------
	local M, DARK, WOOD, GOLD = Enum.Material, Color3.fromRGB(44, 32, 30), Color3.fromRGB(112, 76, 50), Color3.fromRGB(226, 184, 96)
	local function board(name, at, turn, title, action, object, color, open)
		local Build = ctx.Build
		local model = Build.model(ctx.arena, name, true)
		local cf = CFrame.new(at) * CFrame.Angles(0, turn, 0)
		for _, x in ipairs({ -3, 3 }) do Build.part(model, Vector3.new(0.5, 8, 0.5), cf * CFrame.new(x, 4, 0), DARK, M.Wood) end
		Build.part(model, Vector3.new(8, 0.4, 2.4), cf * CFrame.new(0, 8.1, 0), color, M.WoodPlanks)
		local slab = Build.part(model, Vector3.new(5.6, 4, 0.4), cf * CFrame.new(0, 5, 0), WOOD, M.WoodPlanks, { Name = "Table" })
		Build.write(slab, title, Enum.NormalId.Front, GOLD)
		Build.write(slab, title, Enum.NormalId.Back, GOLD)
		local prompt = Build.prompt(slab, action, object, 0, 13)
		if prompt then prompt.Triggered:Connect(open) end
	end
	for _, d in ipairs(Config.Domains) do
		local at = boardSpot(d)
		if at then
			at = Vector3.new(at.X, math.max(at.Y, ctx.ground(at.X, at.Z) or at.Y), at.Z)
			board("Registre" .. d.Id, at, 0, F.Outlaw[d.Id] and "Serment" or "Registre", "Rejoindre", d.Name, d.Color, function(player) fxEvent:FireClient(player, "panneau", "faction", d.Id) end)
		end
	end
	for _, f in ipairs(F.Fiefs) do
		local x, z = f.X + f.Board[1], f.Z + f.Board[2]
		f.Ground = ctx.ground(x, z) or f.Y or 0
		board("Fief" .. f.Id, Vector3.new(x, f.Ground, z), 0, f.Name, "Parler à l'ancien", f.Name, Color3.fromRGB(150, 60, 44), function(player) fxEvent:FireClient(player, "panneau", "fief", f.Id) end)
	end

	--------------------------------------------------------------
	-- Sauvegarde et essais
	--------------------------------------------------------------
	function fiefs.unpack(p, data, int)
		local f = data.Faction
		p.faction, p.fiefs, p.racket = nil, {}, {}
		if type(f) == "table" and type(f.Id) == "string" and house[f.Id] then
			p.faction = { Id = f.Id, Merit = int(f.Merit, 0, 100000) or 0, Rank = int(f.Rank, 1, 5) or 1, Day = int(f.Day, 0, 1000000) or 0 }
		end
		for id in pairs(F.Fief) do
			p.fiefs[id] = type(data.Fiefs) == "table" and int(data.Fiefs[id], 0, os.time()) or nil
			p.racket[id] = type(data.Racket) == "table" and int(data.Racket[id], 0, os.time()) or nil
		end
	end
	function ctx.admin.merite(p, player)
		if not p.faction then return "Rejoins d'abord une faction (le registre à côté de chaque relais)." end
		fiefs.merit(player, p, 150)
		return F.RankName(p.faction.Id, p.faction.Rank) .. ", " .. p.faction.Merit .. " de mérite."
	end
	function ctx.admin.raid(p)
		local best, far = nil, math.huge
		for _, f in ipairs(F.Fiefs) do
			local d = p.ent and flat(p.ent.root.Position, centre(f)) or math.huge
			if d < far then best, far = f, d end
		end
		if far > 400 then return "Va d'abord dans un village (le plus proche : " .. best.Name .. ")." end
		if fiefs.Raids[best.Id] then return "Un raid est déjà en cours." end
		task.spawn(fiefs.raid, best)
		return "Raid sur " .. best.Name .. "."
	end
	return fiefs
end

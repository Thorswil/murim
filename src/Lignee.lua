--!nocheck
-- Serveur : disciples directs et arts transmis, secte du joueur (affiliation, dissolution), renaissance, primes posées par les joueurs.
-- p.line, sauvegardé : { Master = qui m'a choisi, Heirs = mes disciples directs, Vassal = la grande maison dont ma secte dépend, Teach = la technique que je transmets, Prize = l'or posé sur ma tête }
local Players = game:GetService("Players")
local folder = game:GetService("ReplicatedStorage"):WaitForChild("Murim")
local F, C = require(folder:WaitForChild("Factions")), require(folder:WaitForChild("Cultivation"))
return function(ctx)
	local line = {}
	local Config, now, tell, fxEvent, profiles, alive, flat = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive, ctx.flat
	local law, fiefs, house = ctx.law, ctx.fiefs, F.ById
	local rng = Random.new()
	local function done(player, p, text)
		ctx.saveSoon(p)
		ctx.sendState(player)
		return true, text
	end
	local function byId(id)
		for player, p in pairs(profiles) do if player.UserId == id then return player, p end end
		return nil
	end
	function line.fresh() return { Heirs = {}, Prize = 0 } end
	local function masked(p) return p.spy ~= nil and p.spy.Mole ~= nil end -- infiltré sous un faux nom : sa vraie maison l'attend

	--------------------------------------------------------------
	-- Qui est chef, et de quoi. Une maison passe avant la secte qu'on a fondée.
	--------------------------------------------------------------
	local function realm(p) -- renvoie la maison (Id), ou "" pour sa propre secte, ou nil
		if masked(p) then return nil end
		if p.faction and p.faction.Rank == 5 then return p.faction.Id end
		return p.sect and "" or nil
	end
	line.realm = realm
	local function count(p, rank)
		local n = 0
		for _, h in ipairs(p.line.Heirs) do if h.Rank == rank then n += 1 end end
		return n
	end
	local function room(p, rank) return count(p, rank) < F.Direct[rank].Max end

	-- La technique qu'un chef de secte transmet : une copie propre, sans la maîtrise de celui qui l'a créée
	local function copy(tech)
		return tech and { Name = tech.Name, Weapon = tech.Weapon, Principle = tech.Principle, Flaw = tech.Flaw, Seq = tech.Seq, Start = tech.Start, Stats = table.clone(tech.Stats), Shape = tech.Shape, Style = tech.Style } or nil
	end
	local function key(tech)
		if not tech then return "" end
		local out = { tostring(tech.Name), tostring(tech.Weapon), tostring(tech.Principle), tostring(tech.Flaw), tostring(tech.Seq), tostring(tech.Start), tostring(tech.Shape), tostring(tech.Style) }
		local names = {}
		for k in pairs(tech.Stats or {}) do table.insert(names, tostring(k)) end
		table.sort(names)
		for _, k in ipairs(names) do table.insert(out, k .. tostring(tech.Stats[k])) end
		return table.concat(out, "|")
	end
	local function teach(p) 
		local t = p.line.Teach and p.techs[p.line.Teach]
		return t and not t.Book and t or nil -- l'art d'une maison ou d'un livre ne se donne pas
	end
	local function live(m) -- la technique reçue, prête à être lancée
		if not m.Tech then return nil end
		local clean = Config.Validate(m.Tech, {}, 1)
		if not clean then return nil end
		clean.Mastery = {}
		for id in pairs(Config.Weapons) do clean.Mastery[id] = { Stars = 3, Xp = 0 } end
		clean.Ready, clean.CooldownTime = 0, 1
		return clean
	end

	--------------------------------------------------------------
	-- Remet chaque lien en accord avec la réalité : un titre perdu ne laisse rien derrière lui
	--------------------------------------------------------------
	function line.settle(player, p)
		local l, changed = p.line, false
		if masked(p) then return false end
		local mine = realm(p)
		for i = #l.Heirs, 1, -1 do
			local h = l.Heirs[i]
			local q, qp = nil, nil
			if h.Id > 0 then q, qp = byId(h.Id) end
			local gone = (h.House or "") ~= mine
			if not gone and qp and qp.loaded and not masked(qp) then gone = not qp.line.Master or qp.line.Master.By ~= player.UserId end
			if gone then
				table.remove(l.Heirs, i)
				changed = true
				if qp and qp.loaded and qp.line.Master and qp.line.Master.By == player.UserId then
					qp.line.Master, qp.lineTech = nil, nil
					tell(q, player.DisplayName .. " n'est plus ton maître")
					ctx.saveSoon(qp)
					ctx.sendState(q)
				end
			end
		end
		local m = l.Master
		if m then
			local gone = m.House ~= nil and (not p.faction or p.faction.Id ~= m.House or p.faction.Rank == 5)
			local _, bp = nil, nil
			if m.By then _, bp = byId(m.By) end
			if not gone and bp and bp.loaded and not masked(bp) then
				gone = true
				for _, h in ipairs(bp.line.Heirs) do
					if h.Id == player.UserId then
						gone = false
						if m.Rank ~= h.Rank then m.Rank, changed = h.Rank, true end
					end
				end
				if not gone and not m.House then
					local tech = copy(teach(bp))
					if key(tech) ~= key(m.Tech) then
						m.Tech, p.lineTech, changed = tech, nil, true
						if tech then tell(player, m.Name .. " te transmet « " .. tech.Name .. " »") end
					end
				end
			end
			if gone then l.Master, p.lineTech, changed = nil, nil, true end
		end
		if l.Vassal and not p.sect then l.Vassal, changed = nil, true end
		-- La méthode du Démon Céleste ne reste pas dans un corps qui n'y a plus droit
		if p.cultivation.Neigong == "Demon" and not F.Demonic(p.faction, l) then
			p.cultivation.Neigong = (p.arts.Culte or p.faction and p.faction.Id == "Culte" and p.faction.Rank >= 2) and "Culte" or "Commun"
			if p.ent then ctx.applyBody(p.ent, false) end
			changed = true
		end
		if changed then
			ctx.saveSoon(p)
			ctx.sendState(player)
		end
		return changed
	end
	task.spawn(function()
		while true do
			task.wait(3)
			for player, p in pairs(table.clone(profiles)) do
				if p.loaded and not p.dream then
					local ok, why = pcall(line.settle, player, p)
					if not ok then warn("[Murim] Lignée :", why) end
				end
			end
		end
	end)

	--------------------------------------------------------------
	-- L'art transmis : celui de la maison, ou la technique confiée par son maître
	--------------------------------------------------------------
	function line.cast(player, p, e)
		line.settle(player, p)
		local spec = not masked(p) and F.Secret(p.faction, p.line)
		if not spec then
			local m = p.line.Master
			if m and not m.House then
				if not m.Tech then return tell(player, m.Name .. " ne t'a encore rien transmis") end
				p.lineTech = p.lineTech or live(m)
				if p.lineTech then return ctx.cast(e, p.lineTech) end
			end
			return tell(player, "Personne ne t'a transmis d'art secret (touche [Lignee])")
		end
		local t = now()
		if p.jail or e.climbing or e.asleep or t < e.stun or t < e.cast or t < e.busy then return end
		if ctx.sealed(p) then return tell(player, "Déviation de Qi : ton souffle ne répond plus") end
		if t < (p.secretAt or 0) then return tell(player, "« " .. spec.Name .. " » revient dans " .. math.ceil(p.secretAt - t) .. " s") end
		if e.qi < spec.Cost then return tell(player, "Pas assez de Qi : il en faut " .. spec.Cost) end
		ctx.setQi(e, e.qi - spec.Cost)
		p.secretAt = t + spec.Cool
		ctx.stopMeditating(e)
		e.blocking = false
		e.model:SetAttribute("Garde", false)
		e.token += 1
		local token, id = e.token, spec.House
		local q = Config.QiAttr[id]
		e.cast = t + spec.Wind + 0.15 + 0.2 * (spec.Hits - 1)
		e.busy = e.cast
		fxEvent:FireAllClients("cast", { Qi = id, Model = e.model, Name = spec.Name, Color = q.Main, Time = spec.Wind, Full = spec.Supreme, Seed = #spec.Name * 97 + #id * 311, Hits = spec.Hits })
		task.delay(spec.Wind, function()
			if e.token ~= token or not alive(e) then return end
			local cap = Config.Tiers[spec.Supreme and "Secret" or "Elite"].Cap
			local damage = math.min(cap, spec.Damage * Config.ArtFx(id, "Tech"))
			local purse = {}
			for i = 1, spec.Hits do
				if e.token ~= token or not alive(e) then return end
				fxEvent:FireAllClients("tech", { Model = e.model, CF = e.root.CFrame, Range = spec.Range, Angle = spec.Angle, Color = q.Main, Qi = id, Principle = spec.Supreme and "Lourd" or "Vif", Seed = #id * 311 + i, Shape = q.Shape, Index = i, Full = spec.Supreme })
				for _, b in ipairs(ctx.findTargets(e, spec.Range, spec.Angle, 5)) do
					local hit = ctx.strike(e, b, damage / spec.Hits, { Break = spec.Supreme and i == spec.Hits, Knock = i == spec.Hits and 45 or 12, Stun = 0.35, Tech = true, Purse = purse, Cap = cap, Color = q.Main })
					if hit and i == 1 then ctx.brain.element(e, b, id) end
					if e.token ~= token then return end -- parade parfaite : tout s'arrête
				end
				law.hit(e, spec.Range, spec.Angle, damage / spec.Hits, 4)
				if i < spec.Hits then task.wait(0.2) end
			end
		end)
	end

	--------------------------------------------------------------
	-- Devenir disciple direct : du chef de la maison (habitant), ou d'un joueur devenu chef
	--------------------------------------------------------------
	function ctx.actions.disciple(player, p)
		local f = p.faction
		if not f or masked(p) then return false, "Il faut d'abord servir une maison, sous ton vrai nom." end
		if f.Rank == 5 then return false, "C'est toi, le chef." end
		if not fiefs.atBoard(player, f.Id) then return false, "Présente-toi devant le chef, ou au registre de " .. house[f.Id].Name .. "." end
		local m = p.line.Master
		if m and m.By then return false, "Tu as déjà un maître : " .. m.Name .. "." end
		local rank = m and "Heritier" or "Elite"
		if m and m.Rank == "Heritier" then return false, "Tu es déjà son héritier." end
		local need = F.Direct[rank]
		if f.Rank < need.Rank or f.Merit < need.Merit then return false, "« Pas encore. » Il faut le rang de " .. F.RankName(f.Id, need.Rank) .. " et " .. need.Merit .. " de mérite." end
		if rank == "Heritier" and not p.arts[f.Id] then return false, "« Bats-moi une fois sur l'estrade, et on en reparlera. »" end
		local taken = 0
		for other, q in pairs(profiles) do
			local o = q.line and q.line.Master
			if other ~= player and q.loaded and o and o.House == f.Id and not o.By and o.Rank == rank then taken += 1 end
		end
		if taken >= need.Max then return false, "« Mes places sont prises. » " .. F.DirectName[rank] .. " : " .. need.Max .. " au plus." end
		p.line.Master = { House = f.Id, Rank = rank, Name = Config.Arts[f.Id].Master }
		fxEvent:FireClient(player, "lien", { Name = p.line.Master.Name, Text = F.DirectName[rank] })
		return done(player, p, "Te voilà " .. string.lower(F.DirectName[rank]) .. ". Il te transmet « " .. F.Secret(f, p.line).Name .. " ».")
	end
	local GIVEN = { "Wei", "Mei", "Fang", "Bao", "Lan", "Jun", "Ying", "Tao", "Xiu", "Hong", "Ping", "Lei", "Qing", "Shan", "Yue", "Dong" }
	-- Nommer : spec = { Id = joueur, ou 0 pour un disciple de la maison ; Rank }
	function ctx.actions.nommer(player, p, spec)
		if type(spec) ~= "table" or type(spec.Rank) ~= "string" or not F.Direct[spec.Rank] or type(spec.Id) ~= "number" then return false, "Choix illisible." end
		local mine = realm(p)
		if not mine then return false, "Seul un chef nomme ses disciples directs." end
		if not room(p, spec.Rank) then return false, F.DirectName[spec.Rank] .. " : " .. F.Direct[spec.Rank].Max .. " au plus. Renvoie d'abord quelqu'un." end
		if spec.Id == 0 then
			if mine == "" then return false, "Ta secte n'a pas encore d'élèves : choisis un joueur." end
			if not fiefs.atBoard(player, mine) then return false, "On choisit parmi les siens : va au registre de " .. house[mine].Name .. "." end
			local name = GIVEN[rng:NextInteger(1, #GIVEN)] .. " " .. GIVEN[rng:NextInteger(1, #GIVEN)]
			table.insert(p.line.Heirs, { Id = 0, Name = name, Rank = spec.Rank, House = mine })
			return done(player, p, name .. " s'agenouille : " .. string.lower(F.DirectName[spec.Rank]) .. ". Il viendra quand tu appelleras tes hommes.")
		end
		local target, q = byId(spec.Id)
		if not target or target == player or not q.loaded or not q.birth or q.dream then return false, "Personne à choisir." end
		if not p.ent or not q.ent or not alive(p.ent) or not alive(q.ent) or flat(p.ent.root.Position, q.ent.root.Position) > 45 then return false, "Il est trop loin." end
		if q.line.Master then return false, target.DisplayName .. " a déjà un maître." end
		if mine ~= "" and (not q.faction or q.faction.Id ~= mine or q.faction.Rank < 2) then return false, "Il doit servir ta maison, au rang de " .. F.RankName(mine, 2) .. " au moins." end
		if mine ~= "" and masked(q) then return false, "Quelque chose cloche chez cet élève…" end
		if now() < (q.offerRest or 0) then return false, "Laisse-lui le temps de réfléchir." end
		q.offerRest = now() + 30
		q.offer = { By = player, Rank = spec.Rank, Of = mine, Until = now() + 60 }
		fxEvent:FireClient(target, "offre", { Name = player.DisplayName, Rank = F.DirectName[spec.Rank], Of = mine == "" and p.sect.Name or house[mine].Name })
		return true, "Tu tends la main à " .. target.DisplayName .. ". À lui de répondre."
	end
	function ctx.actions.repondre(player, p, yes)
		local o = p.offer
		p.offer = nil
		if not o or now() > o.Until then return false, "Plus personne n'attend ta réponse." end
		local bp = profiles[o.By]
		if yes ~= true then
			if bp then tell(o.By, player.DisplayName .. " refuse, poliment") end
			return true, "Tu refuses, poliment."
		end
		if not bp or realm(bp) ~= o.Of or not room(bp, o.Rank) then return false, "La place n'est plus libre." end
		if p.line.Master then return false, "Tu as déjà un maître." end
		if o.Of ~= "" and (masked(p) or not p.faction or p.faction.Id ~= o.Of or p.faction.Rank == 5) then return false, "Tu ne sers plus cette maison." end
		local mine = o.Of ~= "" and o.Of or nil
		table.insert(bp.line.Heirs, { Id = player.UserId, Name = player.DisplayName, Rank = o.Rank, House = mine })
		p.line.Master = { By = o.By.UserId, Name = o.By.DisplayName, Rank = o.Rank, House = mine, Tech = not mine and copy(teach(bp)) or nil }
		p.lineTech = nil
		tell(o.By, player.DisplayName .. " s'agenouille : " .. F.DirectName[o.Rank])
		done(o.By, bp, "")
		fxEvent:FireClient(player, "lien", { Name = o.By.DisplayName, Text = F.DirectName[o.Rank] })
		return done(player, p, "Tu as un maître. Son art est à toi (touche [Transmis]).")
	end
	function ctx.actions.renvoyer(player, p, i)
		local h = type(i) == "number" and p.line.Heirs[i]
		if not h then return false, "Personne à cette place." end
		table.remove(p.line.Heirs, i)
		local q, qp = nil, nil
		if h.Id > 0 then q, qp = byId(h.Id) end
		if qp and qp.loaded then line.settle(q, qp) end
		return done(player, p, h.Name .. " n'est plus ton disciple direct.")
	end
	-- Un disciple reste libre de partir
	function ctx.actions.partir(player, p)
		local m = p.line.Master
		if not m then return false, "Tu n'as pas de maître." end
		p.line.Master, p.lineTech = nil, nil
		local b, bp = nil, nil
		if m.By then b, bp = byId(m.By) end
		if bp and bp.loaded then line.settle(b, bp) end
		line.settle(player, p)
		return done(player, p, "Tu salues " .. m.Name .. " une dernière fois. Son art reste avec lui.")
	end
	function ctx.actions.transmettre(player, p, slot)
		if realm(p) ~= "" then return false, "Une maison transmet son propre art. Ta secte, elle, transmet une de tes techniques." end
		if type(slot) ~= "number" or not p.techs[slot] then return false, "Choisis une de tes techniques." end
		if p.techs[slot].Book then return false, "Cet art vient d'un livre ou d'une maison : transmets une technique à toi." end
		p.line.Teach = slot
		for _, h in ipairs(p.line.Heirs) do
			local q, qp = byId(h.Id)
			if qp and qp.loaded then line.settle(q, qp) end
		end
		return done(player, p, "Tes disciples directs apprennent « " .. p.techs[slot].Name .. " ».")
	end

	--------------------------------------------------------------
	-- Sa propre secte : dépendre d'une grande maison, reprendre sa liberté, ou tout arrêter
	--------------------------------------------------------------
	function ctx.actions.affilier(player, p, id)
		local d = type(id) == "string" and house[id]
		if not d then return false, "Maison inconnue." end
		if not p.sect then return false, "Fonde d'abord ta propre secte." end
		if p.line.Vassal then return false, "Ta secte dépend déjà de " .. house[p.line.Vassal.Id].Name .. "." end
		if not fiefs.atBoard(player, id) then return false, "Le registre de " .. d.Name .. " est trop loin." end
		if (p.grudge[id] or 0) >= 1 then return false, d.Name .. " te cherche. Paie d'abord réparation à leur porte." end
		if not F.Outlaw[id] and (p.wanted > 0 or p.rep < F.JoinFame) then return false, "« Il nous faut un nom propre, et connu. » " .. F.JoinFame .. " de réputation, sans prime de la garde." end
		p.line.Vassal = { Id = id, Day = 0 }
		if id == "Culte" then
			for _, o in ipairs(F.Orthodox) do p.grudge[o] = math.max(p.grudge[o] or 0, 30) end
			law.remember(player, p)
		end
		fxEvent:FireAllClients("tell", "La secte « " .. p.sect.Name .. " » s'affilie à " .. d.Name)
		return done(player, p, "Ta secte est affiliée à " .. d.Name .. " : leurs portes te sont ouvertes, et ils te versent " .. F.VassalPay .. " or par jour.")
	end
	function ctx.actions.subside(player, p)
		local v = p.line.Vassal
		if not v then return false, "Ta secte ne dépend de personne." end
		if not fiefs.atBoard(player, v.Id) then return false, "Le subside se touche au registre de " .. house[v.Id].Name .. "." end
		local today = os.time() // 86400
		if v.Day >= today then return false, "Déjà touché aujourd'hui." end
		v.Day = today
		ctx.addRes(player, "Or", F.VassalPay)
		return done(player, p, "Subside de " .. house[v.Id].Name .. " : +" .. F.VassalPay .. " or.")
	end
	function ctx.actions.independance(player, p)
		local v = p.line.Vassal
		if not v then return false, "Ta secte est déjà indépendante." end
		p.line.Vassal = nil
		if p.sect then fxEvent:FireAllClients("tell", "La secte « " .. p.sect.Name .. " » ne dépend plus de " .. house[v.Id].Name) end
		return done(player, p, "Ta secte est indépendante.")
	end
	-- La secte s'éteint ; ses bâtiments restent en réserve et reviendront avec la prochaine
	local function dissolve(p)
		ctx.releaseLand(p)
		p.wantedLand, p.sect, p.fiefs = nil, nil, {}
		p.line.Vassal, p.line.Teach = nil, nil
	end
	function ctx.actions.dissoudre(player, p)
		if not p.sect then return false, "Tu n'as pas de secte." end
		if ctx.fighting(p) then return false, "Pas en plein combat." end
		local name = p.sect.Name
		dissolve(p)
		line.settle(player, p)
		if p.ent and alive(p.ent) then ctx.clothe(p.ent) end
		fxEvent:FireAllClients("tell", "La secte « " .. name .. " » n'est plus")
		return done(player, p, "Ta secte est dissoute. Ses bâtiments t'attendent si tu en fondes une autre.")
	end

	--------------------------------------------------------------
	-- Renaître : on ne revient jamais chef. Ni maison, ni secte, ni disciples, ni maître, ni tenue d'avant.
	--------------------------------------------------------------
	function line.reborn(player, p)
		local prize = p.line.Prize
		p.faction, p.callAt, p.offer, p.lineTech, p.costume, p.duel = nil, nil, nil, nil, nil, nil
		if p.spy then p.spy.Mole = nil end
		if p.sect then dissolve(p) end
		local old = p.line
		p.line = line.fresh()
		p.line.Prize = prize -- changer de vie n'efface pas un contrat
		-- Les anciens disciples et l'ancien maître présents l'apprennent tout de suite
		for _, h in ipairs(old.Heirs) do
			local q, qp = nil, nil
			if h.Id > 0 then q, qp = byId(h.Id) end
			if qp and qp.loaded then line.settle(q, qp) end
		end
		if old.Master and old.Master.By then
			local b, bp = byId(old.Master.By)
			if bp and bp.loaded then line.settle(b, bp) end
		end
		local c = p.cultivation
		if c.Neigong and c.Neigong ~= "Commun" and not p.arts[c.Neigong] and not ctx.savoir.method(p, c.Neigong) then c.Neigong = c.Realm >= 2 and "Commun" or nil end
		p.town.Outfit = nil
	end

	--------------------------------------------------------------
	-- Primes posées par les joueurs. L'or est pris tout de suite et gardé avec la tête visée ; la garde ne s'en mêle pas.
	--------------------------------------------------------------
	local P = F.Prize
	local rest = {} -- [commanditaire/cible] = pas avant
	local function show(player, p)
		player:SetAttribute("Contrat", p.line.Prize)
		law.stale = true
	end
	line.show = show
	local walls = {}
	function line.nearWall(player)
		for _, pos in ipairs(walls) do if ctx.nearEnough(player, pos, 26) then return true end end
		return false
	end
	function ctx.actions.prime(player, p, spec)
		if type(spec) ~= "table" or type(spec.Id) ~= "number" or not table.find(P.Sums, spec.Sum) then return false, "Avis illisible." end
		if not line.nearWall(player) then return false, "Il faut être devant un tableau des avis." end
		if p.jail then return false, "Pas depuis une cellule." end
		if not p.birth then return false, "Franchis d'abord la Porte du murim." end
		local target, q = byId(spec.Id)
		if not target or not q.loaded then return false, "Cette personne n'est plus là." end
		if target == player then return false, "Sur ta propre tête ? Va plutôt dormir." end
		if not q.birth or q.dream then return false, "Il n'est pas encore né au murim : personne ne le cherche." end
		if now() < (q.prizeCalm or 0) then return false, "On vient de toucher sa prime. Attends " .. math.ceil((q.prizeCalm - now()) / 60) .. " min." end
		local pair = player.UserId .. "/" .. target.UserId
		if now() < (rest[pair] or 0) then return false, "Tu as déjà payé pour cette tête. Attends " .. math.ceil((rest[pair] - now()) / 60) .. " min." end
		if q.line.Prize + spec.Sum > P.Max then return false, "Sa tête vaut déjà " .. q.line.Prize .. " or : " .. P.Max .. " au plus." end
		local cost, e = P.Cost(spec.Sum), p.ent
		if not e or not alive(e) then return false, "Pas maintenant." end
		if e.qi < P.Qi then return false, "Il faut " .. P.Qi .. " Qi pour sceller l'avis." end
		if not ctx.pay(player, { Or = cost }) then return false, "Il te faut " .. cost .. " or : la prime, et la part du crieur." end
		ctx.setQi(e, e.qi - P.Qi)
		rest[pair] = now() + P.Rest
		q.line.Prize += spec.Sum
		show(target, q)
		tell(target, "Quelqu'un a mis " .. spec.Sum .. " or sur ta tête. Total : " .. q.line.Prize .. " or")
		ctx.saveSoon(q)
		ctx.sendState(target)
		return done(player, p, "Avis scellé : " .. q.line.Prize .. " or pour qui battra " .. target.DisplayName .. ".")
	end
	-- La cible peut acheter le silence du crieur
	function ctx.actions.rachat(player, p)
		local n = p.line.Prize
		if n <= 0 then return false, "Personne n'a payé pour ta tête." end
		if not line.nearWall(player) then return false, "Il faut être devant un tableau des avis." end
		if ctx.fighting(p) then return false, "Pas en plein combat." end
		if not ctx.pay(player, { Or = n }) then return false, "Il te faut " .. n .. " or." end
		p.line.Prize = 0
		show(player, p)
		return done(player, p, "Le crieur arrache l'avis. « Je n'ai jamais vu ce visage. »")
	end
	-- Un joueur vient d'abattre celui que l'on cherche
	function line.collect(hunter, target, q)
		local n, h = q.line.Prize, profiles[hunter]
		if n <= 0 or not h or hunter == target then return end
		q.line.Prize, q.prizeCalm = 0, now() + P.Calm
		show(target, q)
		ctx.addRes(hunter, "Or", n)
		h.rep += 1
		tell(hunter, "Contrat rempli : +" .. n .. " or")
		tell(target, hunter.DisplayName .. " a touché l'or posé sur ta tête")
		for player, p in pairs({ [hunter] = h, [target] = q }) do
			ctx.saveSoon(p)
			ctx.sendState(player)
		end
	end
	task.spawn(function()
		for _, name in ipairs({ "Avis1", "Avis2" }) do
			local wall = ctx.arena:WaitForChild(name, 30)
			local board = wall and (wall:FindFirstChild("Affiche2") or wall:FindFirstChildWhichIsA("BasePart"))
			if board then
				table.insert(walls, board.Position)
				local prompt = ctx.Build.prompt(board, "Lire", "Avis de recherche", 0, 13)
				if prompt then prompt.Triggered:Connect(function(player) fxEvent:FireClient(player, "avis") end) end
			end
		end
	end)

	--------------------------------------------------------------
	-- Sauvegarde. Tout est relu avec méfiance.
	--------------------------------------------------------------
	local function text(v) return type(v) == "string" and string.sub(v, 1, 60) or "?" end
	function line.unpack(player, p, data, int)
		local raw, l = type(data.Line) == "table" and data.Line or {}, line.fresh()
		p.line, p.lineTech = l, nil
		l.Prize = int(raw.Prize, 0, P.Max) or 0
		l.Teach = int(raw.Teach, 1, Config.Slots)
		if type(raw.Vassal) == "table" and house[raw.Vassal.Id] and p.sect then l.Vassal = { Id = raw.Vassal.Id, Day = int(raw.Vassal.Day, 0, 1000000) or 0 } end
		local m = raw.Master
		if type(m) == "table" and F.Direct[m.Rank] and (m.House == nil or house[m.House]) and (m.House or int(m.By, 1, 1e15)) then
			l.Master = { House = m.House, Rank = m.Rank, By = int(m.By, 1, 1e15), Name = text(m.Name), Tech = not m.House and type(m.Tech) == "table" and Config.Validate(m.Tech, {}, 1) and m.Tech or nil }
		end
		for _, h in ipairs(type(raw.Heirs) == "table" and raw.Heirs or {}) do
			if type(h) == "table" and F.Direct[h.Rank] and room(p, h.Rank) and (h.House == nil or house[h.House]) then
				table.insert(l.Heirs, { Id = int(h.Id, 0, 1e15) or 0, Name = text(h.Name), Rank = h.Rank, House = h.House })
			end
		end
		show(player, p)
	end
	-- Pour essayer
	function ctx.admin.chef(p, player)
		if not p.faction or masked(p) then return "Rejoins d'abord une faction (le registre à côté de chaque relais)." end
		p.faction.Rank, p.faction.Merit = 5, math.max(p.faction.Merit, F.Merit[5])
		line.settle(player, p)
		return "Te voilà " .. F.RankName(p.faction.Id, 5) .. "."
	end
	function ctx.admin.contrat(p, player)
		p.line.Prize = math.min(P.Max, p.line.Prize + 100)
		show(player, p)
		return "Ta tête vaut " .. p.line.Prize .. " or pour les autres joueurs."
	end
	return line
end

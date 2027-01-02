--!nocheck
-- Serveur : méditation, XP de cultivation, percées, déviation de Qi, toxicité, épiphanies, jaugeage.
-- Reçoit du script principal les outils dont il a besoin (ctx) et rend la table « voie ».
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Murim"):WaitForChild("Cultivation"))
local F = require(game:GetService("ReplicatedStorage"):WaitForChild("Murim"):WaitForChild("Factions"))
return function(ctx)
	local voie = {}
	local Config, now, tell, fxEvent = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent
	local rng = Random.new()

	-- Les points de vie se comptent à l'échelle montrée (e.veil), voir applyBody
	local function hurt(e, amount, floor) -- la douleur ne tue pas : elle s'arrête à une part de la vie
		local low = e.hum.MaxHealth * floor
		if e.hum.Health > low then e.hum.Health = math.max(low, e.hum.Health - amount * (e.veil or 1)) end
	end
	local function talent(p) return p.birth and Config.Talents[p.birth.Talent].Gain or 1 end
	function voie.epiphany(p) return (p.epiphany or 0) > now() end
	function voie.sealed(p) return (p.qiSeal or 0) > now() end
	-- Une salle de méditation ne sert que si l'on médite chez soi
	local function options(p, e, zone)
		return { Talent = talent(p) * Config.BodyFx(p, "Cultiv", 1), Hall = ctx.atHQ(e) and math.min(3, p.build.Meditation) or 0, Zone = zone, Tide = e and e.tide, Crane = p.town.Manuals.Grue, Epiphany = voie.epiphany(p) }
	end
	-- Ce que l'écran du joueur montre. Cela ne part qu'à lui : son vrai royaume n'est jamais visible des autres.
	function voie.show(player, p, e, zoneName, zone)
		local c = p.cultivation
		fxEvent:FireClient(player, "voie", {
			Realm = c.Realm, Stage = c.Stage, Xp = c.Xp, Injury = c.Injury, Toxicity = c.Toxicity, Zone = zoneName, Mult = zone, Tide = e and e.tide, Pole = e and e.pole,
			Rate = e and e.meditating and p.birth and C.Rate(c, options(p, e, zone or 1)) or nil, Epiphany = p.epiphany, Seal = p.qiSeal, Peak = C.AtPeak(c), Trial = p.trial ~= nil,
		})
	end
	local function grown(player, p, e)
		ctx.applyBody(e, false)
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	local function openMeridians(player, p, e)
		local n = C.Blocked(p.cultivation)
		if n > (p.blocked or 0) then
			tell(player, n == 1 and "Un méridien bloqué est à ta portée : [Perso], Cultivation" or n .. " méridiens bloqués à ta portée : [Perso], Cultivation")
			ctx.sendState(player)
		end
		p.blocked = n
	end
	function voie.addXp(player, p, e, amount)
		local c = p.cultivation
		if C.AtPeak(c) then return end
		c.Xp += amount
		p.dirty = true
		while c.Stage < 3 and c.Xp >= C.Need(c) do
			c.Xp -= C.Need(c)
			c.Stage += 1
			tell(player, "Ton souffle s'approfondit : " .. C.Rank(c))
			fxEvent:FireAllClients("ring", e.root.Position, C.Realms[C.Shown(c)].Color, 2, 14, 0.8)
			ctx.eveil.rise(player, p, e)
			grown(player, p, e)
		end
		if c.Stage == 3 and c.Xp >= C.Need(c) then
			c.Xp = C.Need(c)
			tell(player, c.Realm < C.MaxRealm and "Tu touches le plafond de ton royaume. En méditant, appuie sur [Percee]" or "Il n'y a plus rien au-dessus de toi")
			grown(player, p, e)
		end
		openMeridians(player, p, e)
	end
	function voie.bless(player, p)
		p.epiphany, p.nextEpiphany = now() + C.EpiphanyTime, now() + 1200
		tell(player, "Épiphanie ! Pendant une minute, tu cultives cinq fois plus vite et ta percée est assurée")
		if p.ent then fxEvent:FireAllClients("epiphanie", p.ent.model, C.EpiphanyTime) end
	end
	local function chance(player, p, odds)
		if not p.birth or voie.epiphany(p) or (p.nextEpiphany or 0) > now() then return end
		if rng:NextNumber() < odds then voie.bless(player, p) end
	end
	-- Un coup vient de toucher : une compréhension soudaine peut naître au milieu du combat
	function voie.fought(player)
		local p = ctx.profiles[player]
		if p and p.loaded then chance(player, p, 1 / 900) end
	end

	--------------------------------------------------------------
	-- La percée
	--------------------------------------------------------------
	local function fail(player, p, e, text)
		local c = p.cultivation
		p.trial = nil
		c.Injury = math.min(100, c.Injury + C.TrialInjury(c) * Config.BodyFx(p, "Injury", 1))
		c.Xp = math.max(0, c.Xp - C.Need(c) * 0.1)
		p.qiSeal = now() + C.SealTime
		hurt(e, e.hum.MaxHealth / (e.veil or 1) * 0.2, 0.1)
		ctx.stopMeditating(e)
		fxEvent:FireClient(player, "epreuve", nil)
		fxEvent:FireAllClients("deviation", e.model)
		tell(player, text .. " Déviation de Qi : tes techniques sont bloquées " .. C.SealTime .. " s")
		grown(player, p, e)
		voie.show(player, p, e)
	end
	-- La foudre céleste. Sous un masque, le ciel ne trahit personne : lui seul la voit.
	local function storm(player, c, kind, d)
		if C.Shown(c) < c.Realm then fxEvent:FireClient(player, kind, d) else fxEvent:FireAllClients(kind, d) end
	end
	local function bolt(player, p, e) -- un souffle manqué, et le ciel frappe
		if not p.trial or not p.trial.Storm then return end
		hurt(e, e.hum.MaxHealth / (e.veil or 1) * Config.Storm.Hurt, Config.Storm.Low)
		storm(player, p.cultivation, "foudre", { Model = e.model, N = 1, Hit = true })
	end
	local function win(player, p, e)
		local c = p.cultivation
		p.trial = nil
		c.Realm, c.Stage, c.Xp = c.Realm + 1, 1, 0
		c.Injury = 0
		if c.Realm == 2 and not c.Neigong then c.Neigong = "Commun" end
		C.SyncSword(c)
		grown(player, p, e)
		e.hum.Health = e.hum.MaxHealth
		ctx.setQi(e, math.huge)
		fxEvent:FireClient(player, "epreuve", nil)
		-- Les autres voient la lumière, pas le nom du royaume
		fxEvent:FireAllClients("percee", e.model, C.Shown(c) == 4)
		fxEvent:FireClient(player, "royaume", c.Realm)
		if C.StormOf(c.Realm) then storm(player, c, "foudre", { Model = e.model, N = C.StormOf(c.Realm) }) end
		ctx.eveil.rise(player, p, e)
		voie.show(player, p, e)
	end
	function voie.breakthrough(player, p, e)
		local c, t = p.cultivation, now()
		if p.trial then return voie.beat(player, p, t) end
		if p.brew then return end
		if not p.birth then return tell(player, "Franchis d'abord la Porte du murim") end
		if c.Realm >= C.MaxRealm then return tell(player, "Il n'y a plus de royaume au-dessus du tien") end
		if not C.AtPeak(c) then return tell(player, "Il te faut d'abord remplir le stade du Pic : " .. C.Rank(c) .. " aujourd'hui") end
		if C.Blocked(c) > 0 then return tell(player, "Il te reste " .. C.Blocked(c) .. " méridiens bloqués : ouvre-les d'abord ([Perso], Cultivation)") end
		if next(c.Torn) then return tell(player, "Un méridien est encore abîmé : médite, ou va voir le médecin") end
		if not e.meditating then return tell(player, "Une percée se tente en méditant ([Mediter])") end
		if voie.sealed(p) then return tell(player, "Ton Qi est encore en désordre : " .. math.ceil(p.qiSeal - t) .. " s") end
		local trial = C.Trial(c, talent(p))
		trial.Window = math.min(0.4, trial.Window * ctx.quarters.calm(e.root.Position) * Config.BodyFx(p, "Calm", 1))
		trial.At, trial.Hits, trial.Next = t, 0, 1
		trial.Storm = C.StormOf(c.Realm + 1) ~= nil
		p.trial = trial
		if trial.Storm then storm(player, c, "tribulation", { Model = e.model, Time = trial.Beats[#trial.Beats] + 2 }) end
		fxEvent:FireClient(player, "epreuve", { At = t, Beats = trial.Beats, Window = trial.Window, Need = trial.Need, Realm = c.Realm + 1 })
	end
	-- Une respiration. L'écran donne l'heure de l'appui ; on ne le croit qu'à une demi-seconde près.
	function voie.beat(player, p, at)
		local trial, t = p.trial, now()
		if not trial then return end
		if type(at) ~= "number" or at ~= at or math.abs(at - t) > 0.5 then at = t end
		local dt = at - trial.At
		-- Les souffles dépassés sont manqués
		while trial.Beats[trial.Next] and dt > trial.Beats[trial.Next] + trial.Window do
			trial.Next += 1
			bolt(player, p, p.ent)
		end
		local beat = trial.Beats[trial.Next]
		if not beat or dt < beat - 0.7 then return end -- bien trop tôt : on ne compte rien
		local good = math.abs(dt - beat) <= trial.Window
		if good then trial.Hits += 1 else bolt(player, p, p.ent) end
		fxEvent:FireClient(player, "souffle", { I = trial.Next, Good = good })
		trial.Next += 1
	end

	--------------------------------------------------------------
	-- Un quart de seconde de la vie d'un joueur
	--------------------------------------------------------------
	function voie.regen(p, e)
		if p.cultivation.StealthActive then return 0 end -- un souffle qui se cache ne rend rien
		local pos = e.root.Position
		return C.Regen(p.cultivation, not ctx.atHQ(e) and pos.X > 1010 and not ctx.near(pos, 380)) * (e.meditating and e.zone or 1) * Config.BodyFx(p, "QiRegen", 1)
	end
	function voie.step(player, p, e, dt)
		if not p.loaded or p.dream then return end
		local c, t = p.cultivation, now()
		e.voieAt = (e.voieAt or 0) + dt
		local second = e.voieAt >= 1
		if second then e.voieAt -= 1 end
		if p.trial then
			local last = p.trial.Beats[#p.trial.Beats] + p.trial.Window + 0.5
			-- Les souffles laissés passer, une fois sûr qu'aucun appui n'est encore en route
			while p.trial.Beats[p.trial.Next] and t - p.trial.At > p.trial.Beats[p.trial.Next] + p.trial.Window + 0.55 do
				p.trial.Next += 1
				bolt(player, p, e)
			end
			if not e.meditating then
				fail(player, p, e, "Ta percée est interrompue.")
			elseif t - p.trial.At > last then
				if C.TrialWon(p.trial, p.trial.Hits, p.birth and p.birth.Talent, voie.epiphany(p), rng:NextNumber()) then win(player, p, e) else fail(player, p, e, "Ton souffle se brise.") end
			end
			return
		end
		if e.meditating then
			if second or not e.zone then
				local place
				e.zoneName, e.zone, place = C.Zone(e.root.Position)
				e.tide, e.pole = C.Tide(c, place, Config.Night(t))
			end
			if p.birth then
				voie.addXp(player, p, e, C.Rate(c, options(p, e, e.zone)) * dt)
				if second then chance(player, p, e.zone / 1500) end
			end
			c.Injury = math.max(0, c.Injury - 0.7 * dt)
			c.Toxicity = math.max(0, c.Toxicity - C.Purge * C.NeigongFx(c, "Poison", 1) * Config.BodyFx(p, "Purge", 1) * dt)
			if second then voie.show(player, p, e, e.zoneName, e.zone) end
		else
			e.zone, e.tide = nil, nil
			if c.Injury > 0 then c.Injury = math.max(0, c.Injury - 0.08 * dt) end
			if c.Injury >= C.InjuryBad then hurt(e, (1 + c.Injury / 40) * dt, 0.3) end
			if c.Toxicity >= C.ToxicPoison then hurt(e, 2.5 * dt, 0.3) end
			if second and (c.Injury > 0 or c.Toxicity > 0 or e.voieShown) then voie.show(player, p, e) end
			e.voieShown = c.Injury > 0 or c.Toxicity > 0
		end
	end

	--------------------------------------------------------------
	-- Pilules : renvoie la force de la pilule (0 : elle empoisonne)
	--------------------------------------------------------------
	function voie.swallow(player, p, e, id, pure) -- pure : sortie d'un feu parfait
		local c = p.cultivation
		if id == "Purge" then
			c.Toxicity = math.max(0, c.Toxicity - C.PurgePill)
			voie.show(player, p, e)
			return 1
		end
		local power = C.PillPower(c.Toxicity)
		c.Toxicity = math.min(100, c.Toxicity + (C.PillToxin[id] or 0) * (pure and Config.Pure.Toxin or 1))
		if pure then power *= Config.Pure.Power end
		if power == 0 then hurt(e, 15, 0.05) end
		voie.show(player, p, e)
		return power
	end

	--------------------------------------------------------------
	-- Neigong et jaugeage
	--------------------------------------------------------------
	function voie.knows(p, id)
		if id == "Commun" then return p.cultivation == nil or p.cultivation.Realm >= 2 end
		if id == "Demon" then return not (p.spy and p.spy.Mole) and F.Demonic(p.faction, p.line) end -- le chef du Culte et son héritier
		if p.lore and ctx.savoir.method(p, id) then return true end -- apprise dans un livre, ou enseignée à son rang
		return p.arts[id] ~= nil or p.faction ~= nil and p.faction.Id == id or Config.BirthHouse(p.birth) == id -- dès le premier rang, ou de naissance
	end
	function ctx.actions.neigong(player, p, id)
		local e, c = p.ent, p.cultivation
		if not e or type(id) ~= "string" or not C.Neigong[id] then return false, "Méthode inconnue." end
		if c.Realm < 2 then return false, "Tu ne sens pas encore le Qi : réussis d'abord ta première percée." end
		if not voie.knows(p, id) then return false, "Personne ne t'a enseigné cette méthode." end
		if p.trial then return false, "Pas en pleine percée." end
		if now() < (e.fought or 0) + 5 then return false, "Pas en plein combat." end
		c.Neigong = id
		local first = not p.lore.Studied[id]
		if first then ctx.savoir.soon(p) end -- première étude : la scène des méridiens
		grown(player, p, e)
		return true, C.Neigong[id].Name .. " : " .. C.NeigongText(id) .. "."
	end
	-- Jauger la personne la plus proche devant soi. Le serveur ne dit que ce que le joueur a le droit de comprendre.
	function voie.gauge(player, p, e)
		if p.cultivation.Realm < 2 then return tell(player, "Tu ne sens pas encore le Qi des autres") end
		if (e.gaugeAt or 0) > now() then return end
		e.gaugeAt = now() + 1
		local best, far, look = nil, 60, e.root.CFrame.LookVector
		for _, b in pairs(ctx.ents) do
			if b ~= e and not b.static and ctx.alive(b) then
				local d = b.root.Position - e.root.Position
				if d.Magnitude < far and (d.Magnitude < 6 or look:Dot(d.Unit) > 0.5) then best, far = b, d.Magnitude end
			end
		end
		if not best then return tell(player, ctx.maitres.gauge(e) or "Personne devant toi à jauger") end
		local q = best.player and ctx.profiles[best.player]
		local seen = C.Gauge(p.cultivation, q and q.cultivation or C.FoeRealm(best.hum.MaxHealth, best.boss))
		local text = seen.Text
		local spied = q and ctx.ombres.gauged(player, p, best.player, q, best)
		if spied then return fxEvent:FireClient(player, "jauge", { Model = best.model, Text = spied, Kind = "Vague" }) end
		if seen.Kind == "Exact" and q and q.sect then text ..= ", secte « " .. q.sect.Name .. " »" end
		fxEvent:FireClient(player, "jauge", { Model = best.model, Text = text, Kind = seen.Kind })
	end

	--------------------------------------------------------------
	-- Boutons d'essai du menu admin
	--------------------------------------------------------------
	function ctx.admin.stade(p, player, e)
		if not p.birth then return "Il faut d'abord être né." end
		local c = p.cultivation
		if c.Stage < 3 then
			c.Stage, c.Xp = c.Stage + 1, 0
		elseif c.Realm < C.MaxRealm then
			c.Realm, c.Stage, c.Xp = c.Realm + 1, 1, 0
			fxEvent:FireAllClients("percee", e.model, C.Shown(c) == 4)
			fxEvent:FireClient(player, "royaume", c.Realm)
			if not c.Neigong then c.Neigong = "Commun" end
		end
		ctx.eveil.rise(player, p, e)
		C.Open(c)
		ctx.applyBody(e, true)
		return C.Rank(c) .. "."
	end
	function ctx.admin.pic(p, _, e)
		if not p.birth then return "Il faut d'abord être né." end
		local c = p.cultivation
		c.Stage = 3
		c.Xp = C.Need(c)
		C.Open(c)
		ctx.applyBody(e, false)
		return C.Rank(c) .. ", plein. Médite, puis tente la percée."
	end
	function ctx.admin.foudre(p, player, e)
		fxEvent:FireAllClients("tribulation", { Model = e.model, Time = 5 })
		task.delay(3, function() if e.model.Parent then fxEvent:FireAllClients("foudre", { Model = e.model, N = Config.Storm.Bolts[C.MaxRealm] }) end end)
		return "Lève les yeux."
	end
	function ctx.admin.epiphanie(p, player) voie.bless(player, p) return "Épiphanie : une minute." end
	function ctx.admin.deviation(p, player, e)
		local c = p.cultivation
		if c.Injury > 0 or c.Toxicity > 0 or voie.sealed(p) then
			c.Injury, c.Toxicity, p.qiSeal = 0, 0, nil
			voie.show(player, p, e)
			return "Qi apaisé, corps purgé."
		end
		c.Injury, c.Toxicity = 60, 70
		voie.show(player, p, e)
		return "Déviation 60, toxicité 70. Reclique pour guérir."
	end
	return voie
end

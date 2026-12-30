--!nocheck
-- Serveur : ouvrir ses méridiens un à un, les abîmer, les laisser guérir.
return function(ctx)
	local mer = {}
	local Config, now, tell, fxEvent, alive = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.alive
	local C, T = ctx.Cultivation, Config.Tear

	local function changed(player, p, e)
		if e then
			ctx.applyBody(e, false)
			ctx.setQi(e, e.qi) -- le Qi ne dépasse pas une réserve plus petite
			ctx.voie.show(player, p, e)
		end
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	mer.changed = changed

	-- how : "Qi" (le sien) ou "Pilule" (une pilule de Qi, et ce qu'elle a d'impur)
	function ctx.actions.meridien(player, p, how)
		local e, c = p.ent, p.cultivation
		if how ~= "Qi" and how ~= "Pilule" then return false, "Méthode inconnue." end
		if not e or not alive(e) or p.jail or p.dream or p.trial or p.lift or p.brew or p.lesson then return false, "Pas maintenant." end
		local id, cost = C.NextMeridian(c)
		if not id then return false, c.Realm < 3 and "Tes méridiens dorment encore : ils s'éveillent en « Deuxième Classe »." or C.AtPeak(c) and "Plus aucun blocage." or "Aucun blocage à ta portée : cultive encore." end
		if not e.meditating then return false, "On ouvre un méridien en méditant." end
		if ctx.voie.sealed(p) then return false, "Ton Qi est en désordre." end
		if now() < (p.openAt or 0) then return false, "Laisse le souffle retomber." end
		if how == "Qi" then
			if e.qi < cost then return false, "Il te faut " .. cost .. " Qi." end
			ctx.setQi(e, e.qi - cost)
		else
			if p.town.Pills.Qi < 1 then return false, "Tu n'as pas de pilule de Qi." end
			if C.PillPower(c.Toxicity) == 0 then return false, "Ton sang est trop chargé : purifie-toi d'abord." end
			p.town.Pills.Qi -= 1
			p.town.Pure.Qi = math.min(p.town.Pure.Qi or 0, p.town.Pills.Qi)
			c.Toxicity = math.min(100, c.Toxicity + C.PillToxin.Qi)
		end
		p.openAt = now() + 1.5
		c.Meridians[id] = true
		fxEvent:FireAllClients("ring", e.root.Position - Vector3.new(0, 2.6, 0), C.Realms[C.Shown(c)].Color, 1, 9, 0.6)
		changed(player, p, e)
		return true, "Méridien ouvert : " .. id .. "."
	end

	local function tear(player, p, why)
		local id = C.Tear(p.cultivation, T)
		if not id then return end
		tell(player, why .. " Méridien abîmé : " .. id .. ". Méditer le répare")
		changed(player, p, p.ent)
		return id
	end
	-- Vaincu au combat : le corps revient, le Qi moins vite
	function mer.fell(player, p, e)
		if not p.loaded or (e.fought or -math.huge) < now() - 20 or p.cultivation.Realm < 3 then return end
		p.torn = "Ta défaite t'a coûté."
	end
	function mer.back(player, p)
		local why = p.torn
		p.torn = nil
		if why then tear(player, p, why) end
	end
	-- Trois poisons en une minute, ou un sang trop chargé trop longtemps
	function mer.poison(e)
		local p = e.player and ctx.profiles[e.player]
		if not p or not p.loaded then return end
		local t = now()
		if t - (e.poisonAt or -math.huge) > T.PoisonSpan then e.poisonAt, e.poisons = t, 0 end
		e.poisons += 1
		if e.poisons >= T.Poison then
			e.poisonAt, e.poisons = nil, 0
			tear(e.player, p, "Le poison a rongé trop loin.")
		end
	end
	function mer.heal(player, p)
		if next(p.cultivation.Torn) == nil then return false end
		p.cultivation.Torn = {}
		changed(player, p, p.ent)
		return true
	end
	function mer.step(player, p, e, dt)
		local c = p.cultivation
		if c.Toxicity >= C.ToxicPoison then
			e.toxic = (e.toxic or 0) + dt
			if e.toxic >= T.Toxic then
				e.toxic = 0
				tear(player, p, "Ton sang est du poison.")
			end
		else
			e.toxic = nil
		end
		if next(c.Torn) == nil then return end
		p.dirty = true
		local healed = C.Mend(c, dt * (e.meditating and T.Calm or 1))
		if #healed > 0 then
			tell(player, "Méridien guéri : " .. table.concat(healed, ", "))
			changed(player, p, e)
		end
	end
	function ctx.admin.meridien(p, player, e)
		if p.cultivation.Realm < 3 then return "Il faut d'abord être en Deuxième Classe." end
		if next(p.cultivation.Torn) then
			mer.heal(player, p)
			return "Méridiens guéris."
		end
		return tear(player, p, "Essai.") and "Un méridien abîmé." or "Aucun méridien ouvert."
	end
	return mer
end

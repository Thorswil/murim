--!nocheck
-- Serveur : les escouades. Quatre joueurs au plus ; entre eux, ni coup, ni technique, ni poison, sauf dans le cercle du dojo.
local Players = game:GetService("Players")
return function(ctx)
	local band = {}
	local Config, now, tell, fxEvent, profiles = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles
	local R = Config.Band

	local function send(player)
		local p = profiles[player]
		if not p then return end
		local list = {}
		for i, q in ipairs(p.band and p.band.List or {}) do list[i] = { Id = q.UserId, Name = q.DisplayName } end
		local ask = p.bandAsk
		fxEvent:FireClient(player, "escouade", { List = list, Ask = ask and ask.Until > now() and { Name = ask.From.DisplayName, Until = ask.Until } or nil })
	end
	local function all(b) for _, q in ipairs(b.List) do send(q) end end
	function band.mates(a, b)
		local pa, pb = profiles[a], profiles[b]
		if not pa or not pb or a == b then return false end
		if pa.band and pa.band == pb.band then return true end
		return (pa.truce and pa.truce[b] or 0) > now() -- on ne quitte pas l'escouade pour frapper dans le dos
	end
	function band.leave(player, p, how)
		local b = p.band
		if not b then return end
		if b.circle and (b.List[1] == player or #b.List <= 2) then ctx.formations.close(b, "Le cercle se rompt") end
		p.band = nil
		table.remove(b.List, table.find(b.List, player))
		local t = now() + R.Truce
		p.truce = p.truce or {}
		for _, q in ipairs(b.List) do
			local pq = profiles[q]
			if pq then
				p.truce[q], pq.truce = t, pq.truce or {}
				pq.truce[player] = t
				tell(q, player.DisplayName .. (how or " quitte l'escouade"))
			end
		end
		if #b.List == 1 then -- seul, ce n'est plus une escouade
			local last = profiles[b.List[1]]
			if last then last.band = nil end
		end
		all(b)
		send(player)
	end

	local acts = {}
	function acts.inviter(player, p, id)
		if p.jail or p.dream then return false, "Pas maintenant." end
		if p.band and p.band.List[1] ~= player then return false, "Seul le meneur invite." end
		if p.band and #p.band.List >= R.Max then return false, "L'escouade est complète : " .. R.Max .. " au plus." end
		local other = type(id) == "number" and id == id and Players:GetPlayerByUserId(id) or nil
		local q = other and profiles[other]
		if not q or not q.loaded or other == player then return false, "Ce joueur n'est plus là." end
		if q.band then return false, other.DisplayName .. " a déjà une escouade." end
		if q.bandAsk and q.bandAsk.Until > now() then return false, other.DisplayName .. " réfléchit déjà à une invitation." end
		local ask = { From = player, Until = now() + R.Ask }
		q.bandAsk = ask
		send(other)
		tell(other, player.DisplayName .. " t'invite dans son escouade : [Escouade]")
		task.delay(R.Ask + 0.1, function()
			if q.bandAsk == ask then
				q.bandAsk = nil
				send(other)
			end
		end)
		return true, "Invitation envoyée à " .. other.DisplayName .. "."
	end
	function acts.repondre(player, p, yes)
		local ask = p.bandAsk
		p.bandAsk = nil
		send(player)
		if not ask or ask.Until < now() then return false, "L'invitation a expiré." end
		local host = ask.From
		local h = profiles[host]
		if yes ~= true then
			if h then tell(host, player.DisplayName .. " refuse") end
			return true, "Invitation refusée."
		end
		if not h or p.band or h.band and h.band.List[1] ~= host then return false, "Cette escouade n'existe plus." end
		if h.band and #h.band.List >= R.Max then return false, "L'escouade est complète." end
		h.band = h.band or { List = { host } }
		table.insert(h.band.List, player)
		p.band = h.band
		all(p.band)
		for _, q in ipairs(p.band.List) do if q ~= player then tell(q, player.DisplayName .. " rejoint l'escouade") end end
		return true, "Te voilà dans l'escouade de " .. host.DisplayName .. "."
	end
	function acts.quitter(player, p)
		if not p.band then return false, "Tu voyages seul." end
		band.leave(player, p)
		return true, "Tu reprends la route seul."
	end
	function acts.exclure(player, p, id)
		if not p.band or p.band.List[1] ~= player then return false, "Seul le meneur peut le faire." end
		for _, q in ipairs(p.band.List) do
			if q.UserId == id and q ~= player and profiles[q] then
				band.leave(q, profiles[q], " n'est plus dans l'escouade")
				tell(q, "On t'a retiré de l'escouade")
				return true, q.DisplayName .. " n'est plus dans l'escouade."
			end
		end
		return false, "Ce joueur n'est pas avec toi."
	end
	function ctx.actions.escouade(player, p, a)
		local run = type(a) == "table" and type(a.K) == "string" and acts[a.K]
		if not run then return false, "Demande inconnue." end
		return run(player, p, a.V)
	end
	return band
end

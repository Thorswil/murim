--!nocheck
-- Serveur : les manuscrits. La copie d'un manuel se porte sur soi : elle se donne, se vole, se perd en tombant.
-- Un exemplaire n'est jamais à deux endroits : il quitte une liste et entre dans l'autre d'un seul geste, côté serveur.
-- Le volé perd le livre, jamais ce qu'il a déjà appris.
local Players = game:GetService("Players")
return function(ctx)
	local scrolls = {}
	local Config, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive
	local C, R = ctx.Cultivation, Config.Scroll
	local serial = 0
	local function uid()
		serial += 1
		return serial
	end
	function scrolls.unpack(p, data, int)
		p.scrolls, p.copyAt = {}, int(data.Copie, 0, os.time()) or 0
		for _, b in ipairs(type(data.Manuscrits) == "table" and data.Manuscrits or {}) do
			local books = type(b) == "table" and type(b.Id) == "string" and Config.Grimoires[b.Id]
			local n, left = books and int(b.N, 1, #books), books and int(b.Left, 1, R.Left)
			if n and left and #p.scrolls < R.Max then table.insert(p.scrolls, { Id = b.Id, N = n, Left = left, Uid = uid() }) end
		end
	end
	function scrolls.pack(p, out) out.Manuscrits, out.Copie = p.scrolls, p.copyAt end

	local function free(p) return p and p.loaded and not p.jail and not p.dream and p.ent and alive(p.ent) end
	local function done(...)
		for _, player in ipairs({ ... }) do
			local p = profiles[player]
			ctx.saveSoon(p)
			ctx.sendState(player)
		end
	end
	local function move(from, i, to) table.insert(to.scrolls, (table.remove(from.scrolls, i))) end
	local function find(p, id)
		for i, b in ipairs(p.scrolls) do if b.Uid == id then return i, b end end
		return nil
	end
	-- Le joueur le plus proche ; test(q, e, écart) décide s'il convient
	local function nearest(player, e, reach, test)
		local best, who = reach, nil
		for _, other in ipairs(Players:GetPlayers()) do
			local q = profiles[other]
			if other ~= player and free(q) then
				local gap = q.ent.root.Position - e.root.Position
				if gap.Magnitude <= best and (not test or test(q, q.ent, gap)) then best, who = gap.Magnitude, other end
			end
		end
		return who
	end

	local acts = {}
	function acts.copier(player, p, e, v)
		local id, n = type(v) == "table" and v.Id, type(v) == "table" and v.N
		local book = type(id) == "string" and type(n) == "number" and Config.Grimoires[id] and Config.Grimoires[id][n]
		if not book then return false, "Manuel inconnu." end
		if not p.read[id .. n] then return false, "On ne recopie que ce que l'on connaît." end
		local desk = ctx.arena:FindFirstChild("Manuel" .. n .. id)
		local top = desk and desk:FindFirstChild("Table")
		if not top or (top.Position - e.root.Position).Magnitude > 18 then return false, "Il faut l'original sous les yeux." end
		if #p.scrolls >= R.Max then return false, "Tes manches sont pleines : " .. R.Max .. " manuscrits au plus." end
		if os.time() - p.copyAt < R.Day then return false, "Ta main tremble encore : une copie par jour." end
		if not ctx.pay(player, { Or = R.Cost * n }) then return false, "Il te faut " .. R.Cost * n .. " or d'encre et de papier." end
		p.copyAt = os.time()
		table.insert(p.scrolls, { Id = id, N = n, Left = R.Left, Uid = uid() })
		done(player)
		return true, Config.ScrollName(p.scrolls[#p.scrolls]) .. " recopié. Ne le laisse pas voir."
	end
	function acts.lire(player, p, e, v)
		local i, b = find(p, v)
		if not b then return false, "Tu ne l'as plus." end
		local book = Config.Grimoires[b.Id][b.N]
		if p.read[b.Id .. b.N] then return false, "Tu le connais déjà par cœur." end
		if p.cultivation.Realm < book.Rank + 1 then return false, "Les lignes se brouillent : il faut être " .. C.Realms[book.Rank + 1].Name .. "." end
		if not e.meditating then return false, "Un manuel se lit en méditant." end
		p.read[b.Id .. b.N] = true
		if book.Gain == "Sens" then p.cultivation.Perception = math.min(10, p.cultivation.Perception + 2) end
		b.Left -= 1
		if b.Left <= 0 then table.remove(p.scrolls, i) end
		local more = ctx.savoir.learn(p, book)
		ctx.applyBody(e, false)
		done(player)
		return true, "« " .. book.Name .. " » : " .. book.Text .. "." .. more .. (b.Left <= 0 and " L'encre s'efface sous tes yeux." or "")
	end
	function acts.donner(player, p, e, v)
		local i, b = find(p, v)
		if not b then return false, "Tu ne l'as plus." end
		local other = nearest(player, e, R.Reach)
		if not other then return false, "Personne à portée de main." end
		local q = profiles[other]
		if #q.scrolls >= R.Max then return false, other.DisplayName .. " a les manches pleines." end
		move(p, i, q)
		done(player, other)
		tell(other, player.DisplayName .. " te confie " .. Config.ScrollName(b))
		return true, Config.ScrollName(b) .. " confié à " .. other.DisplayName .. "."
	end
	function acts.jeter(player, p, _, v)
		local i, b = find(p, v)
		if not b then return false, "Tu ne l'as plus." end
		table.remove(p.scrolls, i)
		done(player)
		return true, Config.ScrollName(b) .. " part en cendres."
	end
	-- La main dans la manche : dans le dos, souffle retenu, et mieux caché que l'autre n'est attentif
	function acts.voler(player, p, e)
		local t = now()
		if t < (p.pickAt or 0) then return false, "Attends que ta main cesse de trembler." end
		if not p.cultivation.StealthActive then return false, "On te sentirait venir. Retiens ton souffle d'abord." end
		local other = nearest(player, e, R.Steal, function(q, b, gap)
			return q.ent.root.CFrame.LookVector:Dot(gap.Magnitude > 0.1 and gap.Unit or Vector3.new(0, 0, -1)) > 0.2 -- il nous tourne le dos
		end)
		if not other then return false, "Personne ne te tourne le dos d'assez près." end
		local q = profiles[other]
		if ctx.mates(player, other) then return false, "Pas à un allié." end
		if q.cultivation.Realm < R.Realm then return false, "Ses manches sont vides. C'est encore un enfant du murim." end
		p.pickAt = t + R.Rest
		if #q.scrolls == 0 or t < (q.robbedAt or 0) then return false, "Rien dans ses manches." end
		if #p.scrolls >= R.Max then return false, "Tes propres manches sont pleines." end
		if C.Senses(q.cultivation, q.faction and q.faction.Id, p.cultivation, Config.Night(t)) then
			ctx.law.crime(player, p, Config.Crimes.Coup, 1, "Main dans la manche")
			tell(other, player.DisplayName .. " vient de fouiller ta manche !")
			fxEvent:FireClient(other, "ring", e.root.Position, Color3.fromRGB(200, 40, 40), 1, 8, 0.6)
			return false, "Une main se referme sur ton poignet. On t'a senti."
		end
		q.robbedAt = t + R.Safe
		local b = q.scrolls[#q.scrolls]
		move(q, #q.scrolls, p)
		done(player, other)
		task.delay(8, function() if profiles[other] == q then tell(other, "Ta manche est légère. " .. Config.ScrollName(b) .. " a disparu") end end)
		return true, Config.ScrollName(b) .. " change de manche."
	end
	function ctx.actions.livre(player, p, arg)
		local act = type(arg) == "table" and type(arg.K) == "string" and acts[arg.K]
		if not act then return false, "Geste inconnu." end
		if not free(p) or p.trial or p.brew or p.lesson or p.lift then return false, "Pas maintenant." end
		if arg.K ~= "lire" and now() < (p.ent.fought or -math.huge) + 5 then return false, "Pas en plein combat." end
		return act(player, p, p.ent, arg.V)
	end
	-- Vaincu par un autre joueur : un manuscrit change de main
	function scrolls.fell(player, p, e)
		if not p.loaded or #p.scrolls == 0 then return end
		local t, best, who = now(), 0, nil
		for other, till in pairs(e.huntedBy or {}) do
			local q = profiles[other]
			if till > t and till > best and free(q) and #q.scrolls < R.Max and (q.ent.root.Position - e.root.Position).Magnitude < R.Fall then best, who = till, other end
		end
		if not who then return end
		local b = p.scrolls[#p.scrolls]
		move(p, #p.scrolls, profiles[who])
		done(player, who)
		tell(who, "Tu ramasses " .. Config.ScrollName(b))
		tell(player, Config.ScrollName(b) .. " est resté là-bas. Ce que tu as lu, personne ne le reprend")
	end
	return scrolls
end

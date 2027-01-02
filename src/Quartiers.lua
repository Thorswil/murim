--!nocheck
-- Serveur : ce que les bâtiments d'une secte apportent. Manuels de la bibliothèque, chaudron d'alchimie, forge de la secte.
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Murim"):WaitForChild("Cultivation"))
local F = require(game:GetService("ReplicatedStorage"):WaitForChild("Murim"):WaitForChild("Factions"))
return function(ctx)
	local quarters = {}
	local Config, now, tell, fxEvent, profiles, alive = ctx.Config, ctx.now, ctx.tell, ctx.fxEvent, ctx.profiles, ctx.alive
	local function close(player, pos, reach)
		local e = profiles[player] and profiles[player].ent
		return e and alive(e) and (e.root.Position - pos).Magnitude <= reach
	end

	--------------------------------------------------------------
	-- La bibliothèque : un manuel par étage, chacun demande un rang
	--------------------------------------------------------------
	function quarters.unpack(p, data)
		p.read = {}
		for id in pairs(Config.RareManuals) do if type(data.Read) == "table" and data.Read["Rare" .. id] == true then p.read["Rare" .. id] = true end end
		local saved = type(data.Read) == "table" and data.Read or {}
		for id, books in pairs(Config.Grimoires) do
			for i in ipairs(books) do if saved[id .. i] == true then p.read[id .. i] = true end end
		end
	end
	function quarters.study(player, id, i)
		local p, book = profiles[player], Config.Grimoires[id] and Config.Grimoires[id][i]
		if not p or not p.loaded or not book or p.jail or p.dream then return end
		if p.read[id .. i] then return fxEvent:FireClient(player, "manuel", { Id = id, N = i }) end -- déjà lu : on peut le recopier
		if not p.faction or p.faction.Id ~= id then return tell(player, "Le manuel est scellé. Seuls les membres de la secte peuvent l'ouvrir") end
		if p.faction.Rank < book.Rank then return tell(player, "Le sceau tient bon : il faut être " .. F.RankName(id, book.Rank)) end
		p.read[id .. i] = true
		if book.Gain == "Sens" then p.cultivation.Perception = math.min(10, p.cultivation.Perception + 2) end
		fxEvent:FireAllClients("ring", p.ent.root.Position, Config.QiAttr[id].Main, 2, 12, 0.9)
		tell(player, "« " .. book.Name .. " » : " .. book.Text .. "." .. ctx.savoir.learn(p, book))
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	for id, books in pairs(Config.Grimoires) do
		for i in ipairs(books) do
			task.spawn(function()
				local desk = ctx.arena:WaitForChild("Manuel" .. i .. id, 30)
				local top = desk and desk:WaitForChild("Table", 10)
				local prompt = top and top:WaitForChild("ProximityPrompt", 10)
				if prompt then prompt.Triggered:Connect(function(player) if close(player, top.Position, 16) then quarters.study(player, id, i) end end) end
			end)
		end
	end

	--------------------------------------------------------------
	-- Ateliers de secte : ouverts à ceux que la secte laisse entrer
	--------------------------------------------------------------
	function quarters.shop(player, kind)
		local p = profiles[player]
		if not p then return nil end
		for _, w in ipairs(Config.Workshops) do
			if w.Kind == kind and close(player, w.CF.Position, 26) then return w, ctx.portes.right(p, w.Id) ~= nil end
		end
		return nil
	end

	--------------------------------------------------------------
	-- L'alchimie : on choisit la pilule, puis on attise le feu au bon moment
	--------------------------------------------------------------
	local BREW = Config.Brew
	local function price(id)
		local cost = {}
		for k, n in pairs(Config.Pills[id].Cost) do cost[k] = math.max(1, math.ceil(n * BREW.Price)) end
		return cost
	end
	quarters.price = price
	local function finish(player, p, e, brew)
		if p.brew ~= brew then return end
		p.brew = nil
		if e.model.Parent then e.model:SetAttribute("Forge", nil) end
		fxEvent:FireClient(player, "epreuve", nil)
		if profiles[player] ~= p or p.ent ~= e or not alive(e) then return end
		if brew.Broken then return tell(player, "Tu as quitté le feu : la préparation est perdue") end
		local n = brew.Hits >= #BREW.Beats and 2 or brew.Hits >= #BREW.Beats - 1 and 1 or 0
		n = math.min(n, Config.MaxPills - p.town.Pills[brew.Id])
		if n <= 0 then return tell(player, "Le chaudron fume noir. Rien à sauver") end
		p.town.Pills[brew.Id] += n
		if n == 2 then p.town.Pure[brew.Id] = math.min(p.town.Pills[brew.Id], (p.town.Pure[brew.Id] or 0) + 1) end -- un feu parfait donne une pilule pure
		tell(player, Config.Pills[brew.Id].Name .. " : +" .. n .. (n == 2 and ", dont une pure" or ""))
		ctx.saveSoon(p)
		ctx.sendState(player)
	end
	function ctx.actions.brew(player, p, id)
		local e = p.ent
		if type(id) ~= "string" or not Config.Pills[id] then return false, "Recette inconnue." end
		local w, right = quarters.shop(player, "Alchimie")
		if not w then return false, "Le chaudron est trop loin." end
		if not right then return false, "L'alchimiste te barre la route : il faut une plaque ou un laissez-passer." end
		if p.brew or p.trial or p.lift or e.forging or p.jail then return false, "Pas maintenant." end
		if now() < (e.fought or 0) + 5 then return false, "Tu sors d'un combat : reprends ton souffle d'abord." end
		if p.town.Pills[id] >= Config.MaxPills then return false, "Ta bourse à pilules est pleine." end
		if not ctx.pay(player, price(id)) then return false, "Il te faut " .. Config.CostText(price(id)) .. "." end
		ctx.stopMeditating(e)
		local at = now() + 0.8
		local brew = { Id = id, At = at, Hits = 0, Next = 1, From = e.root.Position }
		p.brew = brew
		e.model:SetAttribute("Forge", "Chauffe")
		fxEvent:FireClient(player, "epreuve", { At = at, Beats = BREW.Beats, Window = BREW.Window, Need = #BREW.Beats - 1, Title = Config.Pills[id].Name .. " : attise ([Percee]) quand le cercle touche l'anneau" })
		task.spawn(function()
			local last = at + BREW.Beats[#BREW.Beats] + BREW.Window + 0.4
			while p.brew == brew and now() < last do
				task.wait(0.2)
				if profiles[player] ~= p or p.ent ~= e or not alive(e) or (e.fought or 0) > at or (e.root.Position - brew.From).Magnitude > 9 then
					brew.Broken = true
					break
				end
			end
			finish(player, p, e, brew)
		end)
		return true, "Le feu prend."
	end
	-- Un coup de soufflet. L'écran donne l'heure ; on ne le croit qu'à une demi-seconde près.
	function quarters.beat(player, p, at)
		local brew, t = p.brew, now()
		if not brew then return end
		if type(at) ~= "number" or at ~= at or math.abs(at - t) > 0.5 then at = t end
		local dt = at - brew.At
		while BREW.Beats[brew.Next] and dt > BREW.Beats[brew.Next] + BREW.Window do brew.Next += 1 end
		local beat = BREW.Beats[brew.Next]
		if not beat or dt < beat - 0.7 then return end
		local good = math.abs(dt - beat) <= BREW.Window
		if good then brew.Hits += 1 end
		fxEvent:FireClient(player, "souffle", { I = brew.Next, Good = good })
		brew.Next += 1
	end
	-- La grotte de réclusion rend la percée plus douce
	function quarters.calm(pos)
		for _, cave in ipairs(Config.Caves) do
			if (pos - cave.At).Magnitude < cave.R then return cave.Calm end
		end
		return 1
	end
	return quarters
end

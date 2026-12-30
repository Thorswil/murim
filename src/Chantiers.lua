--!nocheck
-- Serveur : les pièces de la secte, leurs chantiers et le terrain.
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
local Workspace = game:GetService("Workspace")
return function(S)
	local Build, Config, addRes, alive, clearHQ, ents, fighters, flat, fxEvent, ground, harvest, hqs = S.Build, S.Config, S.addRes, S.alive, S.clearHQ, S.ents, S.fighters, S.flat, S.fxEvent, S.ground, S.harvest, S.hqs
	local nature, newEnt, now, pay, play, profiles, releaseLand, saveSoon, sendState, site, tell = S.nature, S.newEnt, S.now, S.pay, S.play, S.profiles, S.releaseLand, S.saveSoon, S.sendState, S.site, S.tell

	function site.colors(p) return { Roof = Config.Roofs[p.look.Roof].Color, Wall = Config.Walls[p.look.Wall].Color } end
	function site.cf(p, piece) return Config.LandCFrame(p.land) * Config.PieceCFrame(piece) end
	function site.find(p, uid)
		for i, piece in ipairs(p.pieces) do if piece.Uid == uid then return piece, i end end
		return nil, nil
	end
	-- Avancement de 0 à 1, ou nil tant que ce n'est qu'un plan
	function site.progress(piece)
		local job = piece.Job
		if not job or not job.Mode then return nil end
		if job.Mode == "npc" then return math.clamp(1 - (job.EndsAt - os.time()) / Config.NpcTime[job.Target], 0, 1) end
		return math.clamp(job.Done / Config.Strikes[job.Target], 0, 1)
	end
	-- Les bonus viennent des bâtiments terminés
	function site.count(p)
		for _, id in ipairs(Config.BuildingOrder) do p.build[id] = 0 end
		for _, piece in ipairs(p.pieces) do
			if Config.Pieces[piece.Kind].Building then p.build[piece.Kind] = piece.Level end
		end
	end
	function site.label(piece, board)
		if not board then return end
		local f = site.progress(piece)
		local name = Config.Pieces[piece.Kind].Name .. (piece.Job.Target > 1 and " niveau " .. piece.Job.Target or "")
		board.Panneau.Texte.Text = name .. "\n" .. (f and "Chantier : " .. math.floor(f * 100) .. " %" or "Plan : il faut un charpentier")
	end
	function site.dummies(p)
		for _, model in ipairs(p.dummies) do
			ents[model] = nil
			model:Destroy()
		end
		p.dummies = {}
		for _, piece in ipairs(p.pieces) do
			if p.hq and piece.Kind == "Dojo" and piece.Level > 0 then
				for i = 0, piece.Level do
					local at = site.cf(p, piece) * CFrame.new((i - piece.Level / 2) * 7, 0, -(9 + piece.Level) - 5)
					local model, hum, root = Build.dummy(fighters, at, "Mannequin", false)
					newEnt(model, hum, root, nil).static = true
					table.insert(p.dummies, model)
				end
			end
		end
	end
	function site.draw(player, p, piece)
		if not p.hq then return end
		local old = p.models[piece.Uid]
		if old then old.Model:Destroy() end
		local f = site.progress(piece)
		local model, board = Build.piece(p.hq, site.cf(p, piece), piece, p.sect, Config, site.colors(p), f and math.floor(f * 8) / 8)
		p.models[piece.Uid] = { Model = model, Board = board, Stage = f and math.floor(f * 8) }
		if board then
			site.label(piece, board)
			board.ProximityPrompt.Enabled = not piece.Job.Mode or piece.Job.Mode == "player"
			board.ProximityPrompt.Triggered:Connect(function(worker) site.work(worker, player, piece.Uid, board) end)
		end
	end
	function site.finish(player, p, piece)
		piece.Level = piece.Job.Target
		piece.Job = nil
		site.count(p)
		site.draw(player, p, piece)
		if piece.Kind == "Dojo" then site.dummies(p) end
		saveSoon(p)
		sendState(player)
		if p.land then fxEvent:FireAllClients("built", { Pos = site.cf(p, piece).Position + Vector3.new(0, 3, 0), Color = Config.Colors[p.color].Color }) end
		tell(player, Config.Pieces[piece.Kind].Name .. " : niveau " .. piece.Level .. " terminé !")
	end
	-- Un joueur utilise le panneau d'un chantier
	function site.work(worker, owner, uid, board)
		local c, p = profiles[worker], profiles[owner]
		local piece = p and site.find(p, uid)
		local job = piece and piece.Job
		if not c or not c.loaded or not job or not c.ent or not alive(c.ent) or (c.ent.root.Position - board.Position).Magnitude > 20 then return end
		if job.Mode == "npc" then return end
		if c.craft.Level < 1 then
			tell(worker, "Il faut un charpentier : va voir celui de la ville")
			return
		elseif c.craft.Level < job.Target then
			tell(worker, "Il faut être charpentier niveau " .. job.Target)
			return
		end
		if not job.Mode then
			if worker == owner then
				local cost = Config.BuildCost(piece.Kind, job.Target)
				if not pay(owner, cost) then
					tell(owner, "Il te faut " .. Config.CostText(cost))
					return
				end
				site.begin(owner, p, piece, worker, 0)
			else
				local offer = site.offers[owner]
				if offer and offer.Until > now() then
					tell(worker, "Le chef de secte répond déjà à une proposition")
					return
				end
				local labour = Config.PlayerLabour[job.Target]
				site.offers[owner] = { Worker = worker, Uid = uid, Until = now() + 25 }
				fxEvent:FireClient(owner, "offer", {
					Who = worker.DisplayName, What = Config.Pieces[piece.Kind].Name .. " niveau " .. job.Target,
					Cost = Config.CostText(Config.WithLabour(Config.BuildCost(piece.Kind, job.Target), labour)),
				})
				tell(worker, "Proposition envoyée au chef de secte : tu gagnerais " .. labour .. " or")
			end
			return
		end
		-- Le chantier est payé : on martèle
		if job.Builder and job.Builder ~= worker and profiles[job.Builder] and now() - (job.Last or 0) < 45 then
			tell(worker, "Un autre charpentier travaille ici")
			return
		end
		if now() < (c.nextStrike or 0) then return end
		c.nextStrike = now() + 0.6
		job.Builder, job.Last = worker, now()
		job.Done += 1
		p.dirty, c.dirty = true, true
		play(c.ent, "Heavy", 1.4)
		fxEvent:FireAllClients("spark", { Pos = board.Position })
		if c.craft.Level < Config.MaxCraft then
			c.craft.Xp += 1
			if c.craft.Xp >= Config.CraftNeed(c.craft.Level) then
				c.craft.Level, c.craft.Xp = c.craft.Level + 1, 0
				tell(worker, "Charpentier niveau " .. c.craft.Level .. " !")
				sendState(worker)
			end
		end
		if job.Done >= Config.Strikes[job.Target] then
			if job.Labour > 0 then
				addRes(worker, "Or", job.Labour)
				tell(worker, "Chantier fini : +" .. job.Labour .. " or")
				saveSoon(c)
			end
			site.finish(owner, p, piece)
		else
			local shown = p.models[uid]
			if shown and shown.Stage ~= math.floor(site.progress(piece) * 8) then site.draw(owner, p, piece) else site.label(piece, board) end
		end
	end
	function site.begin(owner, p, piece, worker, labour)
		piece.Job.Mode, piece.Job.Done, piece.Job.Labour = "player", 0, labour
		piece.Job.Builder, piece.Job.Last = worker, now()
		site.draw(owner, p, piece)
		saveSoon(p)
		sendState(owner)
		tell(worker, "Le chantier commence : utilise le panneau pour marteler")
	end
	-- Chantiers du PNJ, y compris le temps passé hors ligne
	function site.tick()
		for player, p in pairs(table.clone(profiles)) do
			for _, piece in ipairs(p.loaded and table.clone(p.pieces) or {}) do
				if piece.Job and piece.Job.Mode == "npc" and profiles[player] == p then
					local f, shown = site.progress(piece), p.models[piece.Uid]
					if f >= 1 then
						site.finish(player, p, piece)
					elseif shown and shown.Stage ~= math.floor(f * 8) then
						site.draw(player, p, piece)
					elseif shown then
						site.label(piece, shown.Board)
					end
				end
			end
		end
	end

	local function drawHQ(player, p)
		clearHQ(p)
		p.models = {}
		if not p.land or not p.sect then return end
		p.hq = Build.land(hqs, "QG_" .. player.UserId, Config.LandCFrame(p.land), p.sect, Config, p.land.Depth, ground, p.land.Half, site.colors(p))
		-- L'herbe haute ne doit pas percer les sols de la secte
		pcall(function()
			local mid, side = Vector3.new(p.land.X, p.land.Y or 0, p.land.Z), p.land.Half * 1.5 + 12
			Workspace.Terrain:ReplaceMaterial(Region3.new(mid - Vector3.new(side, 60, side), mid + Vector3.new(side, 40, side)):ExpandToGrid(4), 4, Enum.Material.Grass, Enum.Material.LeafyGrass)
		end)
		p.hq:SetAttribute("X", p.land.X)
		p.hq:SetAttribute("Z", p.land.Z)
		p.hq:SetAttribute("Half", p.land.Half)
		p.hq:SetAttribute("Secte", p.sect.Name)
		for _, piece in ipairs(p.pieces) do site.draw(player, p, piece) end
		site.dummies(p)
	end
	local function otherLands(p)
		local list = {}
		for _, other in pairs(profiles) do
			if other ~= p and other.land then table.insert(list, other.land) end
		end
		return list
	end
	-- spot : { X, Z, Turn }. Renvoie true, ou false et la raison.
	local function takeLand(player, p, spot, cost)
		spot.Half = Config.LandHalf[p.size]
		local y, depth = Config.CheckLand(spot, ground, otherLands(p))
		if not y then return false, depth end
		if cost and not pay(player, cost) then return false, "Il te faut " .. Config.CostText(cost) .. "." end
		releaseLand(p)
		p.land = { X = spot.X, Y = y, Z = spot.Z, Turn = spot.Turn, Depth = depth, Half = spot.Half }
		for _, group in ipairs({ nature, harvest }) do
			for _, item in ipairs(group:GetChildren()) do
				local x, z = item:GetAttribute("X"), item:GetAttribute("Z")
				if x and flat(Vector3.new(x, 0, z), Vector3.new(spot.X, 0, spot.Z)) < spot.Half * 1.42 + 8 then
					table.insert(p.cleared, { item, group })
					item.Parent = nil
				end
			end
		end
		drawHQ(player, p)
		return true
	end
	-- Au chargement : l'endroit choisi, sinon le plus proche qui convient
	local function restoreLand(player, p, wanted)
		if not p.sect then return end
		if takeLand(player, p, wanted) then return end
		for ring = 1, 8 do
			for i = 0, 11 do
				local a = i / 12 * math.pi * 2
				local spot = { X = wanted.X + math.cos(a) * ring * 70, Z = wanted.Z + math.sin(a) * ring * 70, Turn = wanted.Turn }
				if takeLand(player, p, spot) then
					p.wantedLand = wanted -- on garde le vrai endroit en mémoire
					tell(player, "Ton terrain est pris sur ce serveur : ton QG est juste à côté")
					return
				end
			end
		end
		p.wantedLand = wanted
		tell(player, "Aucune place près de ton terrain sur ce serveur : ton QG t'attend")
	end

	function site.pack(p)
		local out = {}
		for i, piece in ipairs(p.pieces) do
			local job = piece.Job
			out[i] = {
				Uid = piece.Uid, Kind = piece.Kind, X = piece.X, Z = piece.Z, Turn = piece.Turn, Level = piece.Level,
				Job = job and { Target = job.Target, Mode = job.Mode, EndsAt = job.EndsAt, Done = job.Done, Labour = job.Labour } or nil,
			}
		end
		return out
	end
	-- Relit les pièces sauvegardées, ou convertit les trois bâtiments fixes des anciennes versions
	function site.unpack(p, data, int)
		p.size = int(data.Size, 1, 3) or 1
		if type(data.Look) == "table" then p.look = { Roof = int(data.Look.Roof, 1, #Config.Roofs) or 1, Wall = int(data.Look.Wall, 1, #Config.Walls) or 1 } end
		if type(data.Craft) == "table" then p.craft = { Level = int(data.Craft.Level, 0, Config.MaxCraft) or 0, Xp = int(data.Craft.Xp, 0, 1000) or 0 } end
		p.pieces = {}
		local seen = {}
		if type(data.Pieces) == "table" then
			for _, raw in ipairs(data.Pieces) do
				local info = type(raw) == "table" and Config.Pieces[raw.Kind]
				local x, z, turn = int(raw.X, -80, 80), int(raw.Z, -80, 80), int(raw.Turn, 0, 359)
				if info and x and z and turn and not (info.Building and seen[raw.Kind]) and #p.pieces < 120 then
					seen[raw.Kind] = true
					local piece = { Uid = p.nextUid, Kind = raw.Kind, X = x, Z = z, Turn = turn, Level = int(raw.Level, 0, Config.MaxLevel) or 0 }
					p.nextUid += 1
					local job = raw.Job
					if info.Building and type(job) == "table" and int(job.Target, 1, Config.MaxLevel) == piece.Level + 1 then
						piece.Job = { Target = piece.Level + 1 }
						if job.Mode == "npc" and Config.NpcTime[job.Target] then
							piece.Job.Mode, piece.Job.EndsAt = "npc", int(job.EndsAt, 0, os.time() + 3600) or os.time()
						elseif job.Mode == "player" then
							piece.Job.Mode, piece.Job.Done, piece.Job.Labour = "player", int(job.Done, 0, 99) or 0, int(job.Labour, 0, 999) or 0
						end
					end
					if piece.Level > 0 or piece.Job then table.insert(p.pieces, piece) end
				end
			end
		elseif type(data.Build) == "table" then
			for _, id in ipairs(Config.BuildingOrder) do
				local level = int(data.Build[id], 0, Config.MaxLevel) or 0
				if level > 0 then
					local info = Config.Buildings[id]
					table.insert(p.pieces, { Uid = p.nextUid, Kind = id, X = info.X, Z = info.Z, Turn = info.Turn % 360, Level = level })
					p.nextUid += 1
				end
			end
		end
		site.count(p)
	end
	return { drawHQ = drawHQ, takeLand = takeLand, restoreLand = restoreLand }
end

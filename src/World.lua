------------------------------------------------------------------
-- Le monde : carte, défis des domaines, et tous les sons
------------------------------------------------------------------
do
	local SoundService = game:GetService("SoundService")
	local ContentProvider = game:GetService("ContentProvider")
	local S = Config.Sounds
	local P = Config.Plains

	--------------------------------------------------------------
	-- Sons
	--------------------------------------------------------------
	local function group(name, volume)
		local g = make("SoundGroup", { Name = name, Volume = volume }, SoundService)
		return g
	end
	for _, n in ipairs({ "MurimEffets", "MurimAmbiance", "MurimMusique" }) do
		local old = SoundService:FindFirstChild(n)
		if old then old:Destroy() end
	end
	local effects, ambience, music = group("MurimEffets", 1), group("MurimAmbiance", 1), group("MurimMusique", 1)
	local broken = {} -- sons que Roblox refuse : on prend celui de secours
	local function url(id) return type(id) == "number" and "rbxassetid://" .. id or "rbxasset://sounds/" .. id end
	task.spawn(function()
		-- Il faut charger de vrais objets Sound : donner les numéros seuls fait croire à Roblox que ce sont des images
		local all = {}
		for _, s in pairs(S) do for _, id in ipairs(s.Ids) do table.insert(all, make("Sound", { SoundId = url(id) }, nil)) end end
		pcall(function()
			ContentProvider:PreloadAsync(all, function(id, status)
				if status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut then broken[id] = true end
			end)
		end)
		for _, sound in ipairs(all) do
			if sound.IsLoaded then broken[sound.SoundId] = nil end
			sound:Destroy()
		end
	end)
	-- Joue un son à un endroit (ou partout si where est nil). loud et speed s'ajoutent au réglage du son.
	local function play(name, where, loud, speed)
		local s = S[name]
		if not s then return end
		local id = url(s.Ids[math.random(1, #s.Ids)])
		local pitch = s.Speed or 1
		if broken[id] then
			if not s.Spare then return end
			id, pitch = url(s.Spare), s.SpareSpeed or 1
		end
		local host = where
		if typeof(where) == "Vector3" then
			host = fxPart({ Name = "Bruit", Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Position = where })
			Debris:AddItem(host, s.Life or 3)
		end
		local sound = make("Sound", {
			SoundId = id, Volume = (s.Volume or 0.5) * (loud or 1), PlaybackSpeed = pitch * (speed or 1) * (0.92 + math.random() * 0.16),
			RollOffMinDistance = s.Near or 9, RollOffMaxDistance = s.Far or 90, RollOffMode = Enum.RollOffMode.InverseTapered, SoundGroup = effects,
		}, host or gui)
		sound:Play()
		Debris:AddItem(sound, s.Life or 3)
		return sound
	end

	-- Pas : le bruit dépend du sol
	local GROUND = {}
	for kind, list in pairs({
		PasHerbe = { "Grass", "LeafyGrass" }, PasTerre = { "Ground", "Mud", "Sand", "Sandstone", "Rock", "Limestone", "Basalt" }, PasBois = { "Wood", "WoodPlanks", "Fabric" }, PasEau = { "Glass", "Water", "Glacier", "Ice" }, PasNeige = { "Snow" },
	}) do for _, n in ipairs(list) do GROUND[Enum.Material[n]] = kind end end
	local walked, wasAir, lastPos = 0, false, nil
	RunService.Heartbeat:Connect(function()
		local root, hum = myRoot()
		if not root then
			lastPos = nil
			return
		end
		-- Le bruit de pas d'origine de Roblox ferait doublon
		local running = root:FindFirstChild("Running")
		if running and running:IsA("Sound") and running.Volume > 0 then running.Volume = 0 end
		local pos = root.Position
		local floor = hum.FloorMaterial
		if floor == Enum.Material.Air then
			wasAir, lastPos = root.AssemblyLinearVelocity.Y < -28 or wasAir, pos
			return
		end
		local kind = GROUND[floor] or "PasPierre"
		if wasAir then
			wasAir = false
			play(kind, root, 1.5, 0.8) -- réception
		end
		if lastPos then
			local step = Vector3.new(pos.X - lastPos.X, 0, pos.Z - lastPos.Z).Magnitude
			if step < 4 then walked += step end
			local speed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
			local stride = speed > 26 and 9.5 or speed > 18 and 7.6 or 5.6
			if walked > stride and hum.MoveDirection.Magnitude > 0.1 then
				walked = 0
				play(kind, root, player.Character:GetAttribute("Tortue") and 0.12 or speed > 26 and 0.55 or 1, speed > 18 and 1.12 or 1) -- pas léger : à peine un souffle
			end
		end
		lastPos = pos
	end)
	-- Les autres joueurs et les habitants marchent aussi avec bruit
	local others = {}
	RunService.Heartbeat:Connect(function()
		for _, other in ipairs(Players:GetPlayers()) do
			local model = other ~= player and other.Character
			local root, hum = model and model:FindFirstChild("HumanoidRootPart"), model and model:FindFirstChildOfClass("Humanoid")
			if root and hum and near(root.Position) then
				local o = others[other] or { At = root.Position, Far = 0 }
				others[other] = o
				local d = Vector3.new(root.Position.X - o.At.X, 0, root.Position.Z - o.At.Z).Magnitude
				o.At = root.Position
				if d < 4 and hum.FloorMaterial ~= Enum.Material.Air then o.Far += d end
				if o.Far > 6 then
					o.Far = 0
					if model:GetAttribute("Tortue") then continue end
					play(GROUND[hum.FloorMaterial] or "PasPierre", root, 0.7)
				end
			else
				others[other] = nil
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(other) others[other] = nil end)
	function fx.footstep(pos, distance)
		local kind = "PasPierre"
		if (pos - P).Magnitude > 290 then
			local d = fx.domainAt(pos)
			kind = d and (d.Id == "Glace" and "PasNeige" or "PasPierre") or "PasTerre"
		end
		play(kind, pos, 0.5 * (1 - distance / 60))
	end

	-- Coups
	local function add(name, extra)
		local base = fx[name]
		fx[name] = function(d)
			base(d)
			if d then extra(d) end
		end
	end
	local lastFight = 0
	local function mine(d) return player.Character and (d.By == player.Character or d.On == player.Character or d.Model == player.Character) end
	add("slash", function(d)
		if not near(d.CF.Position) then return end
		play(d.Weapon == "Poing" and "Poing" or d.Heavy and "EpeeLourde" or "EpeeLegere", d.CF.Position, d.Heavy and 1.15 or 0.85)
	end)
	add("impact", function(d)
		if not near(d.Pos) then return end
		local who = d.By and Players:GetPlayerFromCharacter(d.By)
		local fist = who and who:GetAttribute("Arme") == "Poing"
		play(d.Color and "GrosImpact" or fist and "ImpactPoing" or "ImpactLame", d.Pos)
		if d.Final then play("Tambour", d.Pos, 0.9) end
		if mine(d) then lastFight = os.clock() end
	end)
	add("spark", function(d)
		if near(d.Pos) then play("Metal", d.Pos, d.Perfect and 1.3 or 0.8, d.Perfect and 1.1 or 1) end
	end)
	add("cast", function(d)
		local root = d.Model and d.Model:FindFirstChild("HumanoidRootPart")
		if root and near(root.Position) then play("Souffle", root, 0.9) end
	end)
	function fx.tonnerre(pos, big)
		play("GrosImpact", pos, big and 1.6 or 1.1, 0.55)
		play("Tambour", pos, big and 1.8 or 1.2, 0.6)
	end
	add("tech", function(d)
		if near(d.CF.Position) then
			play("EpeeLourde", d.CF.Position, 1.4, 0.8)
			play("Tambour", d.CF.Position, 0.5, 1.2)
		end
	end)

	-- Ambiances en boucle : chacune monte ou descend selon l'endroit et l'heure
	local loops = {}
	local function loop(name, id, volume, where)
		local s = make("Sound", { Name = name, SoundId = url(id), Looped = true, Volume = 0, SoundGroup = where or ambience }, SoundService)
		loops[name] = { Sound = s, Full = volume, Want = 0 }
		return loops[name]
	end
	for name, a in pairs(Config.Ambience) do loop(name, a[1], a[2], a[3] and music or ambience) end
	local muted = { Musique = false, Ambiance = false }
	fx.muted = muted
	local function here(pos)
		for _, d in ipairs(Config.Domains) do
			if Vector3.new(pos.X - P.X - d.X, 0, pos.Z - d.Z).Magnitude < d.R then return d end
		end
		return nil
	end
	fx.domainAt = here
	-- Fleuve, lac ou mer : y a-t-il de l'eau tout près ?
	local function water(pos)
		if pos.X < 1010 or pos.Y > 45 then return 0 end
		local x, z = pos.X - P.X, pos.Z
		for ring, r in ipairs({ 14, 38, 66 }) do
			for a = 0, 7 do
				local h, stuff = Config.Height(x + math.cos(a * math.pi / 4) * r, z + math.sin(a * math.pi / 4) * r)
				if h < Config.WaterY and stuff ~= "Glace" then return 1.2 - ring * 0.3 end
			end
		end
		return 0
	end
	task.spawn(function()
		local river, beat = 0, 0
		while true do
			task.wait(0.25)
			local root = myRoot()
			local pos = root and root.Position or camera.CFrame.Position
			local hour = Config.Hour(Workspace:GetServerTimeNow())
			local day = math.clamp(math.min(hour - 5, 20.5 - hour), 0, 1)
			local city = math.clamp((330 - (Vector3.new(pos.X, 0, pos.Z) - P).Magnitude) / 160, 0, 1)
			local village = math.clamp((130 - (Vector3.new(pos.X, 0, pos.Z) - Config.Town).Magnitude) / 60, 0, 1)
			local domain = here(pos)
			local fight = os.clock() - lastFight < 9
			beat += 1
			if beat % 4 == 1 then river = water(pos) end
			for _, h in ipairs(Config.Havens) do if h.Kind == "Cascade" then river = math.max(river, math.clamp((95 - (pos - h.At).Magnitude) / 60, 0, 1)) end end
			if domain and (domain.Id == "Murong" or domain.Id == "Zhuge") then river = math.max(river, 0.6) end
			local cult = domain and domain.Id == "Culte"
			local dream = Workspace:FindFirstChild("SongeNaissance") ~= nil
			for _, l in pairs(loops) do l.Want = 0 end
			if not dream and not muted.Ambiance then
				loops.Foule.Want = math.max(city, village * 0.6) * (0.25 + 0.75 * day)
				loops.Oiseaux.Want = cult and 0 or day * (1 - city * 0.75)
				loops.Grillons.Want = cult and 0 or (1 - day) * (1 - city * 0.5)
				loops.Vent.Want = math.clamp((pos.Y - 20) / 60, 0, 1) * 0.8 + (cult and 0.7 or 0.12)
				loops.Riviere.Want = river
			end
			if not muted.Musique and not dream then
				local tune = fight and "MusiqueCombat" or cult and "MusiqueCulte" or (domain or city > 0) and "MusiqueCalme" or nil
				if tune then loops[tune].Want = 1 end
			end
			for _, l in pairs(loops) do
				local goal = l.Want * l.Full
				local v = l.Sound.Volume
				local fade = 0.25 / (goal > v and 2.5 or 3.5) * l.Full
				l.Sound.Volume = goal > v and math.min(goal, v + fade) or math.max(goal, v - fade)
				if l.Sound.Volume > 0.001 and not l.Sound.IsPlaying then l.Sound:Play() elseif l.Sound.Volume <= 0.001 and goal == 0 and l.Sound.IsPlaying then l.Sound:Pause() end
			end
		end
	end)
	-- Bruits de la ville : l'enclume le jour, les cloches des temples, le gong du soir
	task.spawn(function()
		local forge = Config.CitySpot("Forge") + Vector3.new(14, 0, 0)
		local bell
		for _, b in ipairs(Config.City) do if b.Kind == "Temple" then bell = Config.CityPoint(b, 0, 10, 8) end end
		local shaolin = Config.DomainPoint(Config.Domains[1], -70, 44, -160)
		local beat, lastHour = 0, nil
		while true do
			task.wait(0.55)
			beat += 1
			local hour = Config.Hour(Workspace:GetServerTimeNow())
			local eye = camera.CFrame.Position
			if muted.Ambiance then continue end
			if hour > 6.5 and hour < 19 and beat % 9 < 4 and (eye - forge).Magnitude < 110 then play("Enclume", forge, beat % 9 == 0 and 1 or 0.7) end
			local whole = math.floor(hour)
			if lastHour and whole ~= lastHour and (whole == 6 or whole == 12 or whole == 18 or whole == 21) then
				if (eye - bell).Magnitude < 400 then play(whole >= 18 and "Gong" or "Cloche", bell) end
				if (eye - shaolin).Magnitude < 700 then play("Cloche", shaolin, 1.4, 0.6) end
			end
			lastHour = whole
		end
	end)

	--------------------------------------------------------------
	-- Défis
	--------------------------------------------------------------
	local ROUND = { "Première vague", "Deuxième vague", "Le maître" }
	function fx.trial(d)
		announce(ROUND[d.Step], d.Text)
		play("Gong", nil, 0.7, d.Step == 3 and 0.8 or 1)
		lastFight = os.clock()
	end
	function fx.won(d)
		local art = Config.Arts[d.Id]
		announce(d.New and "« " .. art.Name .. " »" or "Victoire", (d.New and art.Text .. "  " or "") .. "+" .. d.Gold .. " or, +" .. d.Rep .. " de réputation" .. (d.Home and "  ·  Ta famille est fière de toi" or ""))
		play("Gong", nil, 1, 1.15)
	end

	--------------------------------------------------------------
	-- Carte du monde
	--------------------------------------------------------------
	local PARCH, BROWN = Color3.fromRGB(226, 206, 164), Color3.fromRGB(92, 62, 40)
	local frame = make("Frame", { Name = "Carte", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.9, 0, 0.9, 0), BackgroundColor3 = PARCH, BorderSizePixel = 0, Visible = false, ZIndex = 30 }, gui)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, frame)
	round(frame, 10)
	stroke(frame, BROWN, 5)
	local sheets, arrow, home = {}, nil, nil
	local function dot(parent, x, y, size, color, z)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, y, 0), Size = UDim2.new(size, 0, size, 0), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z or 33 }, parent)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
		return f
	end
	local function line(parent, x1, y1, x2, y2, wide, color, fade, z)
		local len = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
		make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((x1 + x2) / 2, 0, (y1 + y2) / 2, 0), Size = UDim2.new(len + wide * 0.6, 0, wide, 0), Rotation = math.deg(math.atan2(y2 - y1, x2 - x1)), BackgroundColor3 = color, BackgroundTransparency = fade, BorderSizePixel = 0, ZIndex = z }, parent)
	end
	-- En bas : ce que la souris montre, à quelle distance et dans quelle direction
	local LEGEND = "Flèche rouge : toi   ·   Losange vert : ta secte   ·   Passe la souris sur un lieu"
	local info
	local WINDS = { "à l'est", "au sud-est", "au sud", "au sud-ouest", "à l'ouest", "au nord-ouest", "au nord", "au nord-est" }
	local function describe(place, name)
		local root = myRoot()
		if not root then return name end
		local dx, dz = place.X - root.Position.X, place.Z - root.Position.Z
		local far = math.sqrt(dx * dx + dz * dz)
		if far < (place.R or 40) then return name .. "   ·   tu y es" end
		return name .. "   ·   " .. (place.Sub and place.Sub .. "   ·   " or "") .. math.floor(far / 10 + 0.5) * 10 .. " pas " .. WINDS[math.floor(math.atan2(dz, dx) / (math.pi / 4) + 0.5) % 8 + 1]
	end
	local function sheet(center, half, test, land)
		local f = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 31 }, frame)
		local function at(x, z) return 0.5 + (x - center.X) / (half * 2), 0.5 + (z - center.Z) / (half * 2) end
		local s = { Frame = f, At = at, Test = test, Land = land, Refresh = {}, Marks = {} }
		table.insert(sheets, s)
		for _, road in ipairs(Config.Roads) do
			-- Le sentier d'un lieu caché n'est dessiné nulle part
			local last, secret = road[#road], false
			for _, d in ipairs(Config.Domains) do if d.Hidden and (last[1] - P.X - d.X) ^ 2 + (last[2] - d.Z) ^ 2 < (d.R + 60) ^ 2 then secret = true end end
			if test(road[2][1]) and not secret then
				for i = 2, #road - 1 do
					local x1, y1 = at(road[i][1], road[i][2])
					local x2, y2 = at(road[i + 1][1], road[i + 1][2])
					line(f, x1, y1, x2, y2, land and 0.0028 or 0.006, BROWN, land and 0.3 or 0.45, 32)
				end
			end
		end
		-- Chaque nom cherche une place libre autour de sa marque
		local taken = {}
		local function free(x, y, w, h)
			if x - w / 2 < 0.012 or x + w / 2 > 0.988 or y - h / 2 < 0.05 or y + h / 2 > 0.955 then return false end
			for _, t in ipairs(taken) do if math.abs(x - t[1]) < (w + t[3]) / 2 and math.abs(y - t[2]) < (h + t[4]) / 2 then return false end end
			return true
		end
		local function write(x, y, size, text, h, props)
			local w = utf8.len(text) * h * 0.52
			local spot
			for _, o in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 }, { 0.75, 1 }, { -0.75, 1 }, { 0.75, -1 }, { -0.75, -1 } }) do
				local px, py = x + o[1] * (size / 2 + w / 2 + 0.003), y + o[2] * (size / 2 + h / 2 + 0.002)
				if free(px, py, w, h) then
					spot = { px, py, w, h }
					break
				end
			end
			if not spot then return nil end
			table.insert(taken, spot)
			local base = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(spot[1], 0, spot[2], 0), Size = UDim2.new(w * 1.15, 0, h, 0), Text = text, TextScaled = true, TextWrapped = false, TextColor3 = INK, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamMedium, TextStrokeColor3 = PARCH, TextStrokeTransparency = 0.5, ZIndex = 35 }
			for k, v in pairs(props or {}) do base[k] = v end
			return label(base, f)
		end
		local list = {}
		for _, place in ipairs(Config.Places) do if test(place.X) then table.insert(list, place) end end
		local function rank(p) return p.Domain and 1 or p.R > 250 and not p.Mount and 0 or p.Mount and 3 or 2 end
		table.sort(list, function(a, b) local x, y = rank(a), rank(b) return x < y or x == y and a.Z < b.Z end)
		for _, place in ipairs(list) do
			local k, x, y = rank(place), at(place.X, place.Z)
			local size = not land and (k == 0 and 0.09 or 0.022) or k == 0 and 0.044 or k == 1 and 0.034 or 0.012
			table.insert(taken, { x, y, size, size })
		end
		for _, place in ipairs(list) do
			local k = rank(place)
			local x, y = at(place.X, place.Z)
			local domain, relay
			for _, d in ipairs(Config.Domains) do if d.Id == place.Domain then domain = d end end
			for i, r in ipairs(Config.Relays) do if domain and r.Name == domain.Name then relay = i end end
			local size = not land and (k == 0 and 0.09 or 0.022) or k == 0 and 0.044 or k == 1 and 0.034 or 0.012
			local mark, glyph
			if place.Mount then
				mark = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, y, 0), Size = UDim2.new(0.03, 0, 0.03, 0), Text = "▲", TextScaled = true, TextColor3 = Color3.fromRGB(108, 88, 70), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 32 }, f)
			else
				mark = dot(f, x, y, size, domain and domain.Color or k == 0 and RED or BROWN)
				if domain or k == 0 then
					stroke(mark, BROWN, 2)
					glyph = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.78, 0, 0.78, 0), Text = domain and domain.Glyph or "洛", TextScaled = true, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 34 }, mark)
					local image = domain and not place.Hidden and Config.EmblemImage(domain.Id)
					if image then
						glyph.Text = ""
						make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, make("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit, ZIndex = 34 }, mark))
					end
				end
			end
			local h = not land and 0.026 or k == 0 and 0.022 or k == 1 and 0.0165 or 0.013
			local text = write(x, y, place.Mount and 0.022 or size, place.Name, h, { Font = (domain or k == 0) and Enum.Font.GothamBlack or Enum.Font.GothamMedium, TextColor3 = place.Mount and Color3.fromRGB(96, 76, 58) or INK })
			table.insert(s.Marks, { Place = place, Mark = mark, Glyph = glyph, Text = text, Color = domain and domain.Color or k == 0 and RED or BROWN })
			-- Ce qui se cache ne se montre qu'à ceux qui l'ont trouvé
			local function known() return not place.Hidden or relay ~= nil and state.Seen ~= nil and state.Seen[relay] == true end
			mark.Active = true
			mark.MouseEnter:Connect(function() info.Text = known() and describe(place, place.Name) or "Un lieu caché. Personne n'en parle, et ce silence veut dire quelque chose." end)
			mark.MouseLeave:Connect(function() info.Text = LEGEND end)
			if place.Hidden then
				table.insert(s.Refresh, function()
					local on = known()
					if glyph then glyph.Text = on and domain.Glyph or "?" end
					mark.BackgroundColor3 = on and domain.Color or Color3.fromRGB(70, 60, 60)
					if text then text.Text = on and place.Name or "???" end
				end)
			end
		end
	end
	-- Le fond peint : mers, glaces, déserts et montagnes, lus dans le vrai relief
	local PAINT = {
		Mer = Color3.fromRGB(150, 182, 186), Glace = Color3.fromRGB(226, 234, 236), Sable = Color3.fromRGB(232, 208, 150), Neige = Color3.fromRGB(238, 236, 228),
		Haut = Color3.fromRGB(184, 160, 122), Mont = Color3.fromRGB(202, 182, 140), Noir = Color3.fromRGB(150, 122, 112), Vert = Color3.fromRGB(212, 208, 156),
	}
	local cult
	for _, d in ipairs(Config.Domains) do if d.Id == "Culte" then cult = d end end
	local function paint(s, center, half)
		local N = 108
		local step = half * 2 / N
		local b = Config.Bounds
		for j = 0, N - 1 do
			local z = center.Z - half + (j + 0.5) * step
			local from, kind = 0, nil
			for i = 0, N do
				local x = center.X - P.X - half + (i + 0.5) * step
				local now
				if i < N and x > b.X0 and x < b.X1 and z > b.Z0 and z < b.Z1 then
					local h, stuff = Config.Height(x, z)
					now = stuff == "Glace" and "Glace" or h < Config.WaterY and "Mer" or (x - cult.X) ^ 2 + (z - cult.Z) ^ 2 < 640000 and "Noir" or h > 230 and "Neige" or h > 125 and "Haut" or x < -1700 and z < -1130 and z > -2200 and "Sable" or h > 70 and "Mont" or "Vert"
				elseif i < N then
					now = z >= b.Z1 and "Mer" or x >= b.X1 and "Mer" or nil
				end
				if now ~= kind or i == N then
					if kind then make("Frame", { Position = UDim2.new(from / N, 0, j / N, 0), Size = UDim2.new((i - from) / N + 0.0006, 0, 1 / N + 0.0006, 0), BackgroundColor3 = PAINT[kind], BorderSizePixel = 0, ZIndex = 30 }, s.Frame) end
					from, kind = i, now
				end
			end
			if j % 8 == 7 then task.wait() end
		end
		for _, r in ipairs(Config.RiverLines) do
			for i = 3, #r - 2, 2 do
				local c = r[math.min(i + 2, #r)]
				local x1, y1 = s.At(r[i][1] + P.X, r[i][2])
				local x2, y2 = s.At(c[1] + P.X, c[2])
				if math.max(r[i][1], c[1]) < b.X1 then line(s.Frame, x1, y1, x2, y2, 0.007, Color3.fromRGB(112, 156, 172), 0, 31) end
			end
		end
	end
	local MIDDLE = P + Vector3.new((Config.Bounds.X0 + Config.Bounds.X1) / 2, 0, (Config.Bounds.Z0 + Config.Bounds.Z1) / 2)
	local HALF = (Config.Bounds.Z1 - Config.Bounds.Z0) / 2 + 20
	sheet(MIDDLE, HALF, function(x) return x > 800 end, true)
	sheet(Vector3.zero, 760, function(x) return x <= 800 end, false)
	label({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.008, 0), Size = UDim2.new(0.5, 0, 0.034, 0), Text = "Carte du Murim", TextScaled = true, TextColor3 = INK, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 36 }, frame)
	local band = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1, 0, 0.036, 0), BackgroundColor3 = PARCH, BorderSizePixel = 0, ZIndex = 35 }, frame)
	info = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.96, 0, 0.72, 0), Text = LEGEND, TextScaled = true, TextColor3 = BROWN, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 36 }, band)
	local Confort = require(folder:WaitForChild("ConfortEcran"))
	local painted = false
	home = dot(frame, 0, 0, 0.022, Color3.fromRGB(70, 170, 95), 35)
	home.Rotation = 45
	local goal = dot(frame, 0, 0, 0.024, Color3.fromRGB(255, 205, 80), 36) -- la quête suivie
	goal.Name, goal.Rotation, goal.Visible = "RepereQuete", 45, false
	stroke(goal, INK, 2)
	arrow = label({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0.05, 0, 0.05, 0), Text = "▲", TextScaled = true, TextColor3 = RED, TextStrokeColor3 = PAPER, TextStrokeTransparency = 0, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 36 }, frame)
	local function showMap(on)
		if on and (flag.panel or flag.placing) then return end
		frame.Visible, flag.map = on, on
		if not on then return end
		if not painted then
			painted = true
			task.spawn(paint, sheets[1], MIDDLE, HALF)
		end
		for _, s in ipairs(sheets) do for _, f in ipairs(s.Refresh) do f() end end
	end
	ACTIONS.Carte = function() showMap(not frame.Visible) end
	UserInputService.InputBegan:Connect(function(input) if input.KeyCode == Enum.KeyCode.Escape then showMap(false) end end)
	RunService.Heartbeat:Connect(function()
		if not frame.Visible then return end
		if flag.panel then return showMap(false) end
		local root = myRoot()
		if not root then return end
		for _, s in ipairs(sheets) do
			local on = s.Test(root.Position.X)
			s.Frame.Visible = on
			if on then
				local x, y = s.At(root.Position.X, root.Position.Z)
				local look = root.CFrame.LookVector
				arrow.Position = UDim2.new(math.clamp(x, 0.02, 0.98), 0, math.clamp(y, 0.02, 0.98), 0)
				arrow.Rotation = math.deg(math.atan2(look.X, -look.Z))
				local land = state.Land
				home.Visible = type(land) == "table" and s.Test(land.X) or false
				local q = Confort.Goal
				goal.Visible = q ~= nil and s.Test(q.X)
				if goal.Visible then
					local gx, gy = s.At(q.X, q.Z)
					goal.Position = UDim2.new(gx, 0, gy, 0)
				end
				if home.Visible then
					local hx, hy = s.At(land.X, land.Z)
					home.Position = UDim2.new(hx, 0, hy, 0)
				end
			end
		end
	end)
	-- La mini-carte et le brouillard : module ConfortEcran
	require(folder:WaitForChild("ConfortEcran")).Map({ fx = fx, make = make, label = label, stroke = stroke, gui = gui, player = player, corner = corner, myRoot = myRoot, sheets = sheets, frame = frame, middle = MIDDLE, half = HALF, state = function() return state end, open = function() ACTIONS.Carte() end })
	-- Sur téléphone : un doigt sur la carte la referme
	if UserInputService.TouchEnabled then
		frame.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch then showMap(false) end end)
	end
end

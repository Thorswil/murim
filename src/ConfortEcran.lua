--!nocheck
-- Écran du joueur : mini-carte et brouillard, maux que l'on subit, escouade, discrétion, techniques lancées d'une touche.
local Players, RunService, Workspace = game:GetService("Players"), game:GetService("RunService"), game:GetService("Workspace")
local StarterGui, UserInputService = game:GetService("StarterGui"), game:GetService("UserInputService")
local Config = require(script.Parent:WaitForChild("Config"))
local F = Config.Fog
local MID = Enum.TextXAlignment.Center
local E = { Seen = {}, Band = {}, Watch = {}, On = true }
local ALLY = Color3.fromRGB(90, 190, 240)
local function v2(x, y) return UDim2.new(0, x, 0, y) end

-- Parcouru ? Hors de la grille (la vallée du dojo), tout est connu
function E.Known(X, Z)
	local cell = F.Cell(X, Z)
	return cell == nil or E.Seen[cell] == true
end
-- Un lieu qui se cache n'existe que pour qui l'a trouvé
function E.Found(place, state)
	if not place.Hidden then return true end
	for i, r in ipairs(Config.Relays) do if r.Name == place.Name then return state.Seen ~= nil and state.Seen[i] == true end end
	return false
end

------------------------------------------------------------------
-- Maux, escouade, discrétion, touches directes
------------------------------------------------------------------
function E.Panels(ctx)
	local fx, make, label, button, round, stroke, player = ctx.fx, ctx.make, ctx.label, ctx.button, ctx.round, ctx.stroke, ctx.player
	local function S() return ctx.state() end

	function fx.brume(d)
		if d.All then E.Seen = F.Unpack(d.All) end
		for _, cell in ipairs(d.Add or {}) do E.Seen[cell] = true end
		for _, f in ipairs(E.Watch) do f() end
	end

	-- Une pastille par mal, à droite de la vie : son signe, et le temps qu'il reste
	local row = make("Frame", { Name = "Maux", Position = UDim2.new(1, 10, 0, 0), Size = v2(200, 46), BackgroundTransparency = 1 }, ctx.hud)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local ails = {}
	for i, id in ipairs(Config.AilmentOrder) do
		local a = Config.Ailments[id]
		local box = make("Frame", { Name = id, Size = v2(38, 46), BackgroundColor3 = ctx.INK, BackgroundTransparency = 0.15, BorderSizePixel = 0, Visible = false, LayoutOrder = i }, row)
		round(box, 6)
		stroke(box, a.Color, 2)
		label({ Size = UDim2.new(1, 0, 0, 26), Text = a.Glyph, TextSize = 20, TextColor3 = a.Color, Font = Enum.Font.GothamBlack, TextXAlignment = MID }, box)
		label({ Position = v2(-6, 25), Size = UDim2.new(1, 12, 0, 13), Text = a.Name, TextSize = 9, TextWrapped = false, TextXAlignment = MID }, box)
		local bar = make("Frame", { Position = UDim2.new(0, 3, 1, -5), Size = UDim2.new(1, -6, 0, 2), BackgroundColor3 = a.Color, BorderSizePixel = 0 }, box)
		ails[id] = { Box = box, Bar = bar, Until = 0, Time = 1 }
	end
	function fx.statut(d)
		local a = ails[d.Kind]
		if not a then return end
		if d.Until > a.Until then a.Until, a.Time = d.Until, math.max(0.1, d.Time) end
		-- Posé ici, l'attribut reste sur cet écran : il ralentit mes pas, personne d'autre ne le voit
		if (d.Kind == "Gel" or d.Kind == "Ralenti") and player.Character then
			player.Character:SetAttribute("Ralenti", math.max(player.Character:GetAttribute("Ralenti") or 0, d.Until))
		end
	end
	player.CharacterAdded:Connect(function() for _, a in pairs(ails) do a.Until = 0 end end)

	-- Les compagnons, sous la vie : un nom, une barre
	local mates = make("Frame", { Name = "Escouade", Position = v2(0, 86), Size = v2(170, 130), BackgroundTransparency = 1 }, ctx.below or ctx.hud)
	make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, mates)
	local lines = {}
	for i = 1, Config.Band.Max - 1 do
		local box = make("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = ctx.INK, BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false, LayoutOrder = i }, mates)
		round(box, 5)
		local name = label({ Position = v2(8, 3), Size = UDim2.new(1, -16, 0, 14), Text = "", TextSize = 12, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }, box)
		local back = make("Frame", { Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 4), BackgroundColor3 = ctx.OFF, BorderSizePixel = 0 }, box)
		local fill = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = ALLY, BorderSizePixel = 0 }, back)
		lines[i] = { Box = box, Name = name, Fill = fill }
	end
	local ask
	local ui = ctx.panel("escouade", "Escouade")
	function fx.escouade(d)
		E.Band, ask = {}, d.Ask
		E.Mine = d.List
		for _, m in ipairs(d.List) do if m.Id ~= player.UserId then table.insert(E.Band, m) end end
		if ui.Frame.Visible then ui.refresh() end
	end
	local clock = 0
	RunService.Heartbeat:Connect(function(dt)
		clock += dt
		if clock < 0.1 then return end
		clock = 0
		local t = Workspace:GetServerTimeNow()
		for _, a in pairs(ails) do
			local left = a.Until - t
			a.Box.Visible = left > 0
			if left > 0 then a.Bar.Size = UDim2.new(math.min(1, left / a.Time), -6 * math.min(1, left / a.Time), 0, 2) end
		end
		for i, l in ipairs(lines) do
			local m = E.Band[i]
			local other = m and Players:GetPlayerByUserId(m.Id)
			local hum = other and other.Character and other.Character:FindFirstChildOfClass("Humanoid")
			l.Box.Visible = m ~= nil
			if m then
				l.Name.Text = m.Name
				l.Fill.Size = UDim2.new(hum and math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1) or 0, 0, 1, 0)
			end
		end
	end)

	-- Le panneau
	local function act(k, v) ctx.ask(ui, "escouade", { K = k, V = v }) end
	local function leads() return E.Mine == nil or #E.Mine == 0 or E.Mine[1].Id == player.UserId end
	ui.note(24, function() return #E.Band > 0 and "Entre vous, aucun coup ne porte, sauf dans le cercle du dojo." or "Jusqu'à " .. Config.Band.Max .. " joueurs, sans se blesser entre vous." end)
	ctx.big(ui, function() return ask and ask.Until > Workspace:GetServerTimeNow() and "Rejoindre " .. ask.Name or nil end, ctx.GREEN, function() act("repondre", true) end)
	ctx.big(ui, function() return ask and ask.Until > Workspace:GetServerTimeNow() and "Refuser" or nil end, ctx.OFF, function() act("repondre", false) end)
	for i = 1, Config.Band.Max - 1 do
		ctx.big(ui, function()
			local m = E.Band[i]
			return m and m.Name .. (E.Mine[1].Id == m.Id and "   ·   meneur" or leads() and "   ·   retirer" or "") or nil
		end, ctx.OFF, function() if E.Band[i] and leads() then act("exclure", E.Band[i].Id) end end)
	end
	ctx.big(ui, function() return #E.Band > 0 and E.Mine[1].Id == player.UserId and ctx.keyed("Former ou rompre le cercle ([Formation])\nMoins de dégâts pour tous, contre ton Qi") or nil end, ctx.GREEN, function() ctx.send("formation") end)
	ctx.big(ui, function() return #E.Band > 0 and "Quitter l'escouade" or nil end, ctx.RED, function() act("quitter") end)
	-- Les joueurs les plus proches, à inviter
	local function around(n)
		if not leads() or #E.Band >= Config.Band.Max - 1 then return nil end
		local list, me = {}, player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		for _, other in ipairs(Players:GetPlayers()) do
			local mine = other == player
			for _, m in ipairs(E.Band) do mine = mine or m.Id == other.UserId end
			local root = not mine and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
			if not mine then table.insert(list, { Who = other, D = root and me and (root.Position - me.Position).Magnitude or 1e9 }) end
		end
		table.sort(list, function(a, b) return a.D < b.D end)
		return list[n] and list[n].Who
	end
	for i = 1, 6 do
		ctx.big(ui, function() local who = around(i) return who and "Inviter " .. who.DisplayName or nil end, ctx.OFF, function() local who = around(i) if who then act("inviter", who.UserId) end end)
	end
	ui.title("Discrétion")
	local function hidden(k) return (S().Discret or {})[k] end
	ctx.big(ui, function() return "Uniforme : " .. (hidden("Tenue") and "caché" or "montré") end, ctx.OFF, function() ctx.send("discret", "Tenue") end)
	ctx.big(ui, function() return "Emblème et nom de secte : " .. (hidden("Embleme") and "cachés" or "montrés") end, ctx.OFF, function() ctx.send("discret", "Embleme") end)
	ui.title("Affichage")
	local Q = require(script.Parent:WaitForChild("Qualite"))
	local NAMES, NEXT = { Auto = "automatique", Legere = "légère", Complete = "complète" }, { Auto = "Legere", Legere = "Complete", Complete = "Auto" }
	local function quality()
		Q.Set(NEXT[Q.Choice])
		ctx.send("qualite", Q.Choice)
		return "Effets : qualité " .. NAMES[Q.Choice]
	end
	function ctx.ACTIONS.Qualite() fx.tell(quality()) end
	ctx.big(ui, function() return "Effets (auras, fumées, particules) : " .. NAMES[Q.Choice] .. (Q.Choice == "Auto" and (Q.Low and "   ·   légère ici" or "   ·   complète ici") or "") end, ctx.OFF, function()
		quality()
		ui.refresh()
	end)
	ctx.big(ui, function() return "Mini-carte : " .. (E.On and "affichée" or "cachée") end, ctx.OFF, function()
		E.On = not E.On
		ui.refresh()
	end)
	function ctx.ACTIONS.Escouade() if ui.Frame.Visible then ctx.setPanel(nil) elseif ctx.free() then ctx.setPanel("escouade") end end
	function ctx.ACTIONS.Discret() if ctx.free() then ctx.send("discret", "Tout") end end

	-- Une touche joue toute la suite d'une technique, au rythme des doigts : même prix, même repos, mêmes coups
	local playing = false
	for n = 1, Config.QuickTechs do
		ctx.ACTIONS["Tech" .. n] = function()
			if playing or not ctx.free() then return end
			local tech
			for _, q in ipairs(S().Techs or {}) do if q.Slot == n then tech = q end end
			if not tech then return fx.tell("Place " .. n .. " libre : crée une technique avec [Atelier]") end
			local wait = tech.Ready and tech.Ready - Workspace:GetServerTimeNow() or 0
			if wait > 0 then return fx.tell(tech.Name .. " : encore " .. math.ceil(wait) .. " s") end
			playing = true
			task.spawn(function()
				for i = 1, #tech.Seq do
					local key = string.sub(tech.Seq, i, i)
					if not ctx.free() or not ctx.hit(key, tech.Start or "Neutre") then break end
					if key == "P" then ctx.release() end
					task.wait(0.14)
				end
				playing = false
			end)
		end
	end
end

------------------------------------------------------------------
-- La carte : la grande (brouillard par-dessus) et la petite, en haut à droite
------------------------------------------------------------------
local FOG = Color3.fromRGB(104, 100, 98)
local INK, PAPER, RED = Color3.fromRGB(40, 28, 22), Color3.fromRGB(245, 238, 226), Color3.fromRGB(190, 35, 35)
local LAND = {
	Mer = Color3.fromRGB(120, 164, 176), Glace = Color3.fromRGB(226, 234, 236), Neige = Color3.fromRGB(238, 236, 228), Haut = Color3.fromRGB(168, 144, 110),
	Mont = Color3.fromRGB(190, 170, 128), Vert = Color3.fromRGB(196, 198, 142), Route = Color3.fromRGB(220, 190, 140),
}
function E.Ground(X, Z)
	if X < 1000 then return LAND.Vert end
	local x, B = X - Config.Plains.X, Config.Bounds
	if x < B.X0 or x > B.X1 or Z < B.Z0 or Z > B.Z1 then return LAND.Mer end
	if not E.Known(X, Z) then return FOG end
	local h, stuff = Config.Height(x, Z)
	return stuff == "Glace" and LAND.Glace or stuff == "Route" and LAND.Route or h < Config.WaterY and LAND.Mer or h > 230 and LAND.Neige or h > 125 and LAND.Haut or h > 70 and LAND.Mont or LAND.Vert
end
-- Le signe d'un lieu : { texte, couleur du fond ou nil, couleur du texte, taille }
function E.Sign(place)
	for _, d in ipairs(Config.Domains) do if d.Id == place.Domain then return { d.Glyph, d.Color, PAPER, 20 } end end
	if place.Name == "Luoyang" then return { "洛", RED, PAPER, 24 } end
	if place.Mount then return { "▲", nil, Color3.fromRGB(108, 88, 70), 14 } end
	if place.Kind == "Cascade" or place.Kind == "Falaise" or place.Kind == "Grotte" then return { "★", nil, Color3.fromRGB(60, 120, 170), 16 } end
	if place.Kind == "Corps" then return { "◆", nil, Color3.fromRGB(170, 80, 40), 15 } end
	return { "■", nil, INK, 11 }
end

function E.Map(ctx)
	local fx, make, label, stroke, gui, player = ctx.fx, ctx.make, ctx.label, ctx.stroke, ctx.gui, ctx.player
	local function S() return ctx.state() end

	-- La grande carte : une bande grise par suite de cases inconnues ; les lieux inconnus restent, sans leur couleur
	local big = ctx.sheets[1]
	local bands, drawn = {}, false
	local function veil()
		drawn = true
		local n, wide = 0, ctx.half * 2
		for j = 0, F.Rows - 1 do
			local from
			for i = 0, F.Cols do
				local dark = i < F.Cols and not E.Seen[j * F.Cols + i + 1]
				if dark and not from then
					from = i
				elseif not dark and from then
					n += 1
					local f = bands[n] or make("Frame", { BackgroundColor3 = FOG, BackgroundTransparency = 0.18, BorderSizePixel = 0, ZIndex = 32 }, big.Frame)
					bands[n] = f
					local x, y = big.At(Config.Plains.X + Config.Bounds.X0 + from * F.Step, Config.Bounds.Z0 + j * F.Step)
					local x2 = big.At(math.min(Config.Plains.X + Config.Bounds.X1, Config.Plains.X + Config.Bounds.X0 + i * F.Step), 0)
					local tall = math.min(F.Step, Config.Bounds.Z1 - Config.Bounds.Z0 - j * F.Step)
					f.Position, f.Size, f.Visible = UDim2.new(x, 0, y, 0), UDim2.new(x2 - x, 0, tall / wide + 0.0004, 0), true
					from = nil
				end
			end
		end
		for i = n + 1, #bands do bands[i].Visible = false end
		for _, m in ipairs(big.Marks) do
			local on = E.Known(m.Place.X, m.Place.Z)
			if E.Found(m.Place, S()) then
				if m.Place.Mount then m.Mark.TextTransparency = on and 0 or 0.6 else m.Mark.BackgroundColor3 = on and m.Color or Color3.fromRGB(128, 122, 118) end
			end
			if m.Text then m.Text.TextTransparency = on and 0 or 0.45 end
		end
	end
	table.insert(big.Refresh, veil)
	table.insert(E.Watch, function() if drawn and ctx.frame.Visible then veil() end end)

	-- La petite : des dalles que l'on déplace au lieu d'en créer, sous un cadre qui rogne
	local touch = Workspace.CurrentCamera.ViewportSize.Y < 500
	local SIDE, SPAN, TILE = touch and 84 or 100, 640, 80
	local scale = SIDE / SPAN
	local N = math.ceil(SPAN / TILE) + 1
	local box = make("TextButton", { Name = "MiniCarte", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = v2(SIDE, SIDE), Text = "", AutoButtonColor = false, BackgroundColor3 = FOG, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2 }, gui)
	stroke(box, Color3.fromRGB(92, 62, 40), 2)
	box.Activated:Connect(function() ctx.open() end)
	if ctx.corner then ctx.corner(box) end
	local sheet = make("Frame", { Size = v2(1, 1), BackgroundTransparency = 1, ZIndex = 2 }, box)
	local tiles = {}
	for k = 1, N * N do tiles[k] = { F = make("Frame", { Size = v2(TILE * scale + 1, TILE * scale + 1), BorderSizePixel = 0, ZIndex = 2 }, sheet) } end
	local signs = {}
	for _, place in ipairs(Config.Places) do
		local g = E.Sign(place)
		local f = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(place.X * scale, place.Z * scale), Size = v2(g[4] - 3, g[4] - 3), Text = g[1], TextSize = g[2] and g[4] - 9 or g[4] - 3, TextColor3 = g[3], BackgroundTransparency = g[2] and 0 or 1, BackgroundColor3 = g[2] or PAPER, Font = Enum.Font.GothamBlack, TextXAlignment = MID, TextWrapped = false, ZIndex = place.Mount and 3 or 4 }, sheet)
		if g[2] then make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f) end
		table.insert(signs, { Place = place, F = f, Sign = g })
	end
	local function spot(color, z)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(6, 6), BackgroundColor3 = color, BorderSizePixel = 0, Visible = false, ZIndex = z }, box)
		stroke(f, INK, 1)
		return f
	end
	local home = spot(Color3.fromRGB(70, 170, 95), 5)
	home.Rotation = 45
	local goal = spot(Color3.fromRGB(255, 205, 80), 7)
	goal.Name, goal.Size, goal.Rotation = "RepereQuete", v2(9, 9), 45
	local allies = {}
	for i = 1, Config.Band.Max - 1 do
		allies[i] = spot(ALLY, 6)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, allies[i])
	end
	local arrow = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = v2(14, 14), Text = "▲", TextSize = 12, TextColor3 = RED, TextStrokeColor3 = PAPER, TextStrokeTransparency = 0, TextXAlignment = MID, ZIndex = 7 }, box)

	local stale = true
	table.insert(E.Watch, function() stale = true end)
	-- Un symbole connu a sa couleur ; une maison dont on a seulement entendu parler est un « ? » gris ; le reste ne se montre pas
	local function name()
		for _, s in ipairs(signs) do
			local on, found = E.Known(s.Place.X, s.Place.Z), E.Found(s.Place, S())
			local famed = s.Sign[2] ~= nil and not s.Place.Hidden
			s.F.Visible = on and found or famed
			s.F.Text = on and s.Sign[1] or "?"
			if s.Sign[2] then s.F.BackgroundColor3 = on and s.Sign[2] or Color3.fromRGB(70, 66, 66) end
		end
	end
	-- Toujours visible, même hors du cadre : ramené au bord
	local function pin(f, X, Z, at)
		local x, y = (X - at.X) * scale, (Z - at.Z) * scale
		local edge = SIDE / 2 - 7
		f.Position = UDim2.new(0.5, math.clamp(x, -edge, edge), 0.5, math.clamp(y, -edge, edge))
		f.Visible = true
	end
	local listed, clock, seen = nil, 1, 0
	RunService.Heartbeat:Connect(function(dt)
		clock += dt
		if clock < 0.05 then return end
		clock = 0
		local root = ctx.myRoot()
		local on = E.On and root ~= nil and not ctx.frame.Visible and Workspace:FindFirstChild("SongeNaissance") == nil
		box.Visible = on
		-- La liste des joueurs de Roblox prend la même place
		if listed ~= not E.On then
			listed = not E.On
			pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, listed) end)
		end
		if not on then return end
		local at, look = root.Position, root.CFrame.LookVector
		sheet.Position = UDim2.new(0.5, -at.X * scale, 0.5, -at.Z * scale)
		arrow.Rotation = math.deg(math.atan2(look.X, -look.Z))
		local i0, j0 = math.floor((at.X - SPAN / 2) / TILE), math.floor((at.Z - SPAN / 2) / TILE)
		for i = i0, i0 + N - 1 do
			for j = j0, j0 + N - 1 do
				local t = tiles[i % N * N + j % N + 1]
				if stale or t.I ~= i or t.J ~= j then
					t.I, t.J = i, j
					t.F.Position = v2(i * TILE * scale, j * TILE * scale)
					t.F.BackgroundColor3 = E.Ground((i + 0.5) * TILE, (j + 0.5) * TILE)
				end
			end
		end
		seen += 1
		if stale or seen % 40 == 0 then name() end -- un relais découvert peut révéler un lieu caché
		stale = false
		local land = S().Land
		if type(land) == "table" and land.X then pin(home, land.X, land.Z, at) else home.Visible = false end
		if E.Goal then pin(goal, E.Goal.X, E.Goal.Z, at) else goal.Visible = false end -- la quête suivie
		for i, f in ipairs(allies) do
			local m = E.Band[i]
			local other = m and Players:GetPlayerByUserId(m.Id)
			local r = other and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
			if r then pin(f, r.Position.X, r.Position.Z, at) else f.Visible = false end
		end
	end)
end
return E

-- Écran du joueur : brume des formations, cercle d'escouade, foudre céleste, salut aux maîtres cachés, manuscrits.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
local folder = script.Parent
local Config = require(folder:WaitForChild("Config"))
local X = {}
local V3 = Vector3.new

------------------------------------------------------------------
-- Manuscrits et cercle : les boutons
------------------------------------------------------------------
function X.Panels(ctx)
	local fx, S = ctx.fx, ctx.state
	local desk -- le manuel ouvert devant soi, s'il y en a un
	local ui = ctx.panel("livres", "Manuscrits")
	local function act(k, v) ctx.ask(ui, "livre", { K = k, V = v }) end
	local function knows(b) return (S().Read or {})[b.Id .. b.N] end
	ui.note(38, function()
		return "Une copie se confie, se vole, se perd en tombant. Ce que tu as lu reste à toi."
	end)
	ctx.big(ui, function()
		return desk and "Recopier " .. Config.ScrollName(desk) .. "   (" .. Config.Scroll.Cost * desk.N .. " or)\nUne copie par jour" or nil
	end, ctx.GREEN, function() if desk then act("copier", { Id = desk.Id, N = desk.N }) end end)
	for i = 1, Config.Scroll.Max do
		local function book() return (S().Scrolls or {})[i] end
		ui.note(30, function()
			local b = book()
			return b and Config.ScrollName(b) .. "   ·   " .. Config.BookText(Config.Grimoires[b.Id][b.N]) .. "   ·   " .. b.Left .. (b.Left > 1 and " lectures" or " lecture") or i == 1 and "Tes manches sont vides." or ""
		end)
		ctx.big(ui, function() local b = book() return b and not knows(b) and "Lire, en méditant" or nil end, ctx.OFF, function() if book() then act("lire", book().Uid) end end)
		ctx.big(ui, function() return book() and "Confier au joueur le plus proche" or nil end, ctx.OFF, function() if book() then act("donner", book().Uid) end end)
		ctx.big(ui, function() return book() and "Brûler" or nil end, ctx.OFF, function() if book() then act("jeter", book().Uid) end end)
	end
	ctx.big(ui, function() return "Glisser la main dans la manche d'un autre\nDans son dos, souffle retenu" end, ctx.RED, function() act("voler") end)
	function X.open(d)
		desk = d
		ctx.setPanel("livres")
	end
	function fx.manuel(d) X.open(d) end -- devant le manuel d'une secte que l'on connaît déjà
	function ctx.ACTIONS.Formation() if ctx.free() then ctx.send("formation") end end
end

------------------------------------------------------------------
-- Ce que l'on voit
------------------------------------------------------------------
function X.Effects(ctx)
	local fx, make, near, fxPart, fade, player = ctx.fx, ctx.make, ctx.near, ctx.fxPart, ctx.fade, ctx.player
	local rng = Random.new()
	local WHITE, VIOLET, DARK = Color3.fromRGB(236, 232, 255), Color3.fromRGB(150, 120, 255), Color3.fromRGB(26, 24, 36)
	local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
	local function rootOf(model) return model and model:FindFirstChild("HumanoidRootPart") end
	local function seq(...)
		local list, a = {}, { ... }
		for i = 1, #a, 2 do table.insert(list, NumberSequenceKeypoint.new(a[i], a[i + 1])) end
		return NumberSequence.new(list)
	end

	-- Le ciel se ferme : nuages lourds au-dessus de lui, lumière qui baisse pour les plus proches
	local dim, dimUntil
	function fx.tribulation(d)
		local root = rootOf(d.Model)
		if not root or not near(root.Position) then return end
		local sky = fxPart({ Name = "Tribulation", Size = V3(70, 4, 70), Transparency = 1, Position = root.Position + V3(0, 64, 0) })
		make("ParticleEmitter", {
			Texture = SMOKE, Color = ColorSequence.new(DARK, Color3.fromRGB(70, 60, 96)), LightEmission = 0, LightInfluence = 0.4, Rate = 26, Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(1, 4),
			SpreadAngle = Vector2.new(180, 180), RotSpeed = NumberRange.new(-14, 14), Rotation = NumberRange.new(0, 360), Size = seq(0, 12, 1, 30), Transparency = seq(0, 1, 0.25, 0.35, 0.75, 0.45, 1, 1),
		}, sky)
		task.delay(d.Time, function() for _, e in ipairs(sky:GetChildren()) do e.Enabled = false end end)
		Debris:AddItem(sky, d.Time + 5)
		dim = dim or make("ColorCorrectionEffect", { Name = "CielFerme", Brightness = 0, Saturation = 0 }, Lighting)
		dimUntil = os.clock() + d.Time
		TweenService:Create(dim, TweenInfo.new(1.2), { Brightness = -0.12, Saturation = -0.3 }):Play()
		task.delay(d.Time, function()
			if dim and os.clock() >= dimUntil - 0.05 then TweenService:Create(dim, TweenInfo.new(2), { Brightness = 0, Saturation = 0 }):Play() end
		end)
		task.spawn(function() -- lueurs muettes dans les nuages
			while os.clock() < dimUntil and sky.Parent do
				local glow = make("PointLight", { Color = VIOLET, Range = 60, Brightness = 2 }, sky)
				Debris:AddItem(glow, 0.12)
				task.wait(rng:NextNumber(0.5, 1.3))
			end
		end)
	end

	-- Un éclair : une ligne brisée du ciel jusqu'à lui, et parfois une branche
	local function segment(a, b, w, color, life)
		local p = fxPart({ Name = "Foudre", Size = V3(w, w, (b - a).Magnitude + w), CFrame = CFrame.lookAt((a + b) / 2, b), Color = color, Transparency = 0 })
		fade(p, life, { Size = V3(w * 0.2, w * 0.2, (b - a).Magnitude) })
	end
	local function bolt(foot, big)
		local top = foot + V3(rng:NextNumber(-14, 14), 62, rng:NextNumber(-14, 14))
		local from, n = top, 8
		for i = 1, n do
			local k = i / n
			local to = i == n and foot or top:Lerp(foot, k) + V3(rng:NextNumber(-5, 5), 0, rng:NextNumber(-5, 5)) * (1 - k * 0.6)
			segment(from, to, big and 1.3 or 0.8, WHITE, 0.35)
			segment(from, to, big and 2.6 or 1.6, VIOLET, 0.22)
			if i > 2 and i < n and rng:NextNumber() < 0.4 then segment(to, to + V3(rng:NextNumber(-12, 12), -rng:NextNumber(4, 10), rng:NextNumber(-12, 12)), 0.5, WHITE, 0.25) end
			from = to
		end
		local flash = fxPart({ Name = "Eclat", Size = V3(1, 1, 1), Transparency = 1, Position = foot + V3(0, 3, 0) })
		local light = make("PointLight", { Color = WHITE, Range = 46, Brightness = big and 5 or 3 }, flash)
		TweenService:Create(light, TweenInfo.new(0.4), { Brightness = 0 }):Play()
		Debris:AddItem(flash, 0.5)
		if fx.tonnerre then fx.tonnerre(foot, big) end
		fx.ring(foot + V3(0, 0.3, 0), VIOLET, 1, big and 26 or 14, 0.7)
	end
	function fx.foudre(d)
		for i = 1, d.N do
			local root = rootOf(d.Model)
			if not root then return end
			if near(root.Position) then
				local last = i == d.N and not d.Hit
				-- Les coups de la réussite tombent autour de lui ; le dernier passe à travers lui
				local a, r = i / d.N * math.pi * 2 + rng:NextNumber(0, 0.6), (last or d.Hit) and 0 or rng:NextNumber(7, 13)
				bolt(root.Position + V3(math.cos(a) * r, -2.8, math.sin(a) * r), last)
				if d.Model == player.Character then fx.shake(last and 1.2 or 0.5) end
			end
			if i < d.N then task.wait(i == d.N - 1 and 0.7 or 0.28) end
		end
	end

	-- Le cercle d'une escouade, qui suit son meneur
	local rings = {}
	function fx.cercle(d)
		if not d or not d.Model then return end
		local c = rings[d.Model]
		if c and c.N ~= d.N then
			c.Part:Destroy()
			c = nil
		end
		if not c then
			c = { N = d.N, Part = fxPart({ Name = "Cercle", Size = V3(Config.Circle.Reach * 2, 0.1, Config.Circle.Reach * 2), Transparency = 1 }) }
			for i = 1, d.N * 2 do -- autant de traits doubles que de compagnons
				local a = i / d.N * math.pi
				make("Attachment", { Name = "P" .. i, Position = V3(math.cos(a), 0, math.sin(a)) * Config.Circle.Reach * 0.9 }, c.Part)
			end
			for i = 1, d.N * 2 do
				make("Beam", {
					Attachment0 = c.Part["P" .. i], Attachment1 = c.Part["P" .. ((i + (d.N > 2 and 1 or 0)) % (d.N * 2) + 1)], Width0 = 0.5, Width1 = 0.5, FaceCamera = true, LightEmission = 0.6,
					Color = ColorSequence.new(Color3.fromRGB(235, 200, 120)), Transparency = NumberSequence.new(0.55),
				}, c.Part)
			end
			rings[d.Model] = c
		end
		c.Until = os.clock() + d.Time
	end

	-- Le salut
	local BOW = { RS = { 74, 0, -34 }, RE = { 62 }, LS = { 74, 0, 34 }, LE = { 62 }, W = { -46 }, N = { -14 }, RH = { 4 }, LH = { 4 } }
	local bows = {}
	function fx.incline(model) if model then bows[model] = os.clock() end end

	-- La brume des formations : elle ne cache l'entrée qu'à ceux qui ne savent pas lire les portes
	local banks = {}
	for _, dom in ipairs(Config.Domains) do
		local m = Config.Mazes[dom.Id]
		if m then
			local b = { Id = dom.Id, CF = Config.DomainFrame(dom), M = m, On = false, List = {} }
			for i = 0, 15 do -- des bancs sur l'eau, plus serrés du côté de l'entrée ; jamais sur le pont
				local a = -math.pi / 2 + (i < 10 and (i - 4.5) * 0.17 or (i - 12.5) * 0.7 + math.pi)
				local r = m.R * (i % 2 == 0 and 0.86 or 0.62)
				local p = fxPart({ Name = "BrumePortes", Size = V3(54, 2, 54), Transparency = 1, CFrame = b.CF * CFrame.new(m.X + math.cos(a) * r, 5, m.Z + math.sin(a) * r) })
				table.insert(b.List, make("ParticleEmitter", {
					Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(226, 226, 240)), LightEmission = 0.1, LightInfluence = 1, Rate = 3, Lifetime = NumberRange.new(6, 9), Speed = NumberRange.new(0.3, 1.2), Enabled = false,
					Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-5, 5), Size = seq(0, 16, 1, 30), Transparency = seq(0, 1, 0.3, 0.55, 0.7, 0.6, 1, 1),
				}, p))
			end
			table.insert(banks, b)
		end
	end
	local clock = 1
	local function mist()
		local eye = Workspace.CurrentCamera.CFrame.Position
		for _, b in ipairs(banks) do
			local d = b.CF:PointToObjectSpace(eye)
			local state = ctx.state()
			local open = (state.Mazes or {})[b.Id] or state.Faction and state.Faction.Id == b.Id
			local on = not open and d.X * d.X + d.Z * d.Z < 520 * 520
			if on ~= b.On then
				b.On = on
				for _, e in ipairs(b.List) do e.Enabled = on end
			end
		end
	end
	RunService.Stepped:Connect(function(_, dt)
		clock += dt
		if clock > 0.8 then
			clock = 0
			mist()
		end
		for model, c in pairs(rings) do
			local root = rootOf(model)
			if not root or os.clock() > c.Until then
				c.Part:Destroy()
				rings[model] = nil
			else
				c.Part.CFrame = CFrame.new(root.Position - V3(0, 2.7, 0)) * CFrame.Angles(0, os.clock() * 0.3, 0)
			end
		end
		for model, at in pairs(bows) do
			local t = os.clock() - at
			if t > 1.7 or not model.Parent then
				bows[model] = nil
				if model.Parent then ctx.relax(model) end
			elseif not ctx.posing[model] then
				ctx.applyPose(model, BOW, math.clamp(math.min(t / 0.45, (1.7 - t) / 0.45), 0, 1))
			end
		end
	end)
end
return X

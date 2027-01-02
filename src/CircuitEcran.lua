--!nocheck
-- Écran du joueur : la première étude d'une méthode de cultivation. Une silhouette assise, et le Qi qui passe de point en point.
-- Une seule scène à la fois, tout est détruit à la fin ; en qualité légère, quatre fois moins de particules.
local TweenService, RunService, Debris = game:GetService("TweenService"), game:GetService("RunService"), game:GetService("Debris")
local Config = require(script.Parent:WaitForChild("Config"))
local C = require(script.Parent:WaitForChild("Cultivation"))
-- Points d'acupuncture, sur une feuille de 300 par 330
local P = {
	Dantian = { 150, 214 }, Plexus = { 150, 172 }, Coeur = { 150, 136 }, Gorge = { 150, 97 }, Front = { 150, 54 }, Sommet = { 150, 28 },
	EpauleG = { 110, 124 }, CoudeG = { 84, 190 }, PaumeG = { 132, 232 }, EpauleD = { 190, 124 }, CoudeD = { 216, 190 }, PaumeD = { 168, 232 },
	HancheG = { 112, 250 }, GenouG = { 62, 276 }, PiedG = { 134, 292 }, HancheD = { 188, 250 }, GenouD = { 238, 276 }, PiedD = { 166, 292 },
}
local PATHS = {
	{ "Dantian", "Plexus", "Coeur", "EpauleG", "CoudeG", "PaumeG", "PaumeD", "CoudeD", "EpauleD", "Gorge", "Front", "Sommet" },
	{ "Dantian", "HancheG", "GenouG", "PiedG", "PiedD", "GenouD", "HancheD", "Plexus", "Coeur", "Gorge", "Front", "Sommet" },
	{ "Sommet", "Front", "Gorge", "EpauleD", "CoudeD", "PaumeD", "PaumeG", "CoudeG", "EpauleG", "Coeur", "Plexus", "Dantian" }, -- à rebours : Culte et arts de sang
}
local BACKWARD = { Culte = true, Demon = true, Sang = true, HallMort = true }
local BODY = { { 150, 96, 150, 112, 24 }, { 112, 128, 188, 128, 30 }, { 150, 130, 150, 236, 74 }, { 110, 128, 84, 190, 24 }, { 84, 190, 132, 232, 21 }, { 190, 128, 216, 190, 24 }, { 216, 190, 168, 232, 21 }, { 118, 254, 62, 276, 34 }, { 62, 278, 166, 294, 27 }, { 182, 254, 238, 276, 34 }, { 238, 278, 134, 294, 27 } }
local TIME = 5.2
return function(ctx)
	local make, label, fx, gui, player = ctx.make, ctx.label, ctx.fx, ctx.gui, ctx.player
	local Q = require(script.Parent:WaitForChild("Qualite"))
	local rng = Random.new()
	local playing, waiting
	local function disc(par, x, y, r, color, clear, z)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, r * 2, 0, r * 2), BackgroundColor3 = color, BackgroundTransparency = clear or 0, BorderSizePixel = 0, ZIndex = z or 3 }, par)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		return f
	end
	local function line(par, x1, y1, x2, y2, w, color, clear, z)
		local dx, dy = x2 - x1, y2 - y1
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, (x1 + x2) / 2, 0, (y1 + y2) / 2), Size = UDim2.new(0, math.sqrt(dx * dx + dy * dy) + w, 0, w), Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = color, BackgroundTransparency = clear or 0, BorderSizePixel = 0, ZIndex = z or 2 }, par)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		return f
	end
	local function tween(o, seconds, goal) TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play() end
	-- Une onde qui s'ouvre
	local function ripple(par, x, y, from, to, color, seconds)
		local f = disc(par, x, y, from, color, 1, 4)
		local s = make("UIStroke", { Color = color, Thickness = 3 }, f)
		tween(f, seconds, { Size = UDim2.new(0, to * 2, 0, to * 2) })
		tween(s, seconds, { Transparency = 1 })
		Debris:AddItem(f, seconds + 0.05)
	end
	local function chime(par, n)
		-- Gamme chinoise : cinq notes, chaque point un peu plus haut
		local scale = { 1, 1.122, 1.26, 1.498, 1.682 }
		make("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.18, PlaybackSpeed = 0.5 * scale[(n - 1) % 5 + 1] * 2 ^ ((n - 1) // 5) }, par):Play()
	end
	local function colors(id)
		local book, house = Config.BookMethods[id], Config.QiLook(id == "Demon" and "Culte" or id, id == "Demon")
		local main = book and book.Color or house and house.Main or Config.QiColor(ctx.state())
		return main, main:Lerp(Color3.new(1, 1, 1), 0.6)
	end

	local function stop()
		if not playing then return end
		playing.Beat:Disconnect()
		playing.Root:Destroy()
		playing = nil
	end
	local function play(id)
		stop()
		local main, pale = colors(id)
		local n = 0
		for i = 1, #id do n += string.byte(id, i) end
		local path = PATHS[BACKWARD[id] and 3 or n % 2 + 1]
		local root = make("CanvasGroup", { Name = "Circuit", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.44, 0), Size = UDim2.new(0, 300, 0, 372), BackgroundColor3 = Color3.fromRGB(12, 12, 20), BackgroundTransparency = 0.25, GroupTransparency = 1, ZIndex = 8 }, gui)
		make("UICorner", { CornerRadius = UDim.new(0, 18) }, root)
		make("UIScale", { Scale = ctx.touch() and 0.72 or 1 }, root)
		-- La silhouette : une seule teinte, les morceaux se fondent
		local SKIN = Color3.fromRGB(58, 60, 84):Lerp(main, 0.15)
		disc(root, 150, 58, 27, SKIN, 0, 1)
		disc(root, 150, 29, 9, SKIN, 0, 1) -- le chignon
		for _, b in ipairs(BODY) do line(root, b[1], b[2], b[3], b[4], b[5], SKIN, 0, 1) end
		local glow = disc(root, 150, 214, 20, main, 0.85, 2)
		label({ Position = UDim2.new(0, 8, 1, -46), Size = UDim2.new(1, -16, 0, 34), Text = C.Neigong[id].Name, TextSize = 18, TextColor3 = pale, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, ZIndex = 5 }, root)
		local legs, dots, total = {}, {}, 0
		for i, name in ipairs(path) do
			local at = P[name]
			dots[i] = disc(root, at[1], at[2], 4, main, 0.55, 4)
			if i > 1 then
				local from = P[path[i - 1]]
				local long = math.sqrt((at[1] - from[1]) ^ 2 + (at[2] - from[2]) ^ 2)
				line(root, from[1], from[2], at[1], at[2], 2, main, 0.8, 2)
				legs[i - 1] = { From = from, To = at, At = total, Long = long, Line = line(root, from[1], from[2], at[1], at[2], 5, main, 1, 3) }
				total += long
			end
		end
		local function spot(d) -- où est le Qi après avoir parcouru d
			for _, l in ipairs(legs) do
				if d <= l.At + l.Long then
					local k = math.clamp((d - l.At) / l.Long, 0, 1)
					return l.From[1] + (l.To[1] - l.From[1]) * k, l.From[2] + (l.To[2] - l.From[2]) * k
				end
			end
			local last = legs[#legs].To
			return last[1], last[2]
		end
		local comet = {}
		for i = 1, Q.Low and 3 or 7 do comet[i] = disc(root, -50, -50, 7.5 - i * 0.8, i == 1 and Color3.new(1, 1, 1) or pale, i * 0.11, 5) end
		-- Un appui la passe ; un coup reçu la coupe
		make("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 9 }, root).Activated:Connect(stop)
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local health = hum and hum.Health
		local scene = { Root = root, T = 0, Lit = 0, Due = 0 }
		playing = scene
		tween(root, 0.4, { GroupTransparency = 0 })
		local function light(i)
			scene.Lit = i
			dots[i].BackgroundTransparency, dots[i].BackgroundColor3 = 0, pale
			dots[i].Size = UDim2.new(0, 20, 0, 20)
			tween(dots[i], 0.45, { Size = UDim2.new(0, 11, 0, 11) })
			local at = P[path[i]]
			ripple(root, at[1], at[2], 5, 20, main, 0.55)
			chime(root, i)
		end
		-- Le circuit est complet : tout résonne, dans le corps puis autour de lui
		local function resonate()
			scene.Done = true
			for _, c in ipairs(comet) do c.Visible = false end
			for _, l in ipairs(legs) do
				l.Line.BackgroundColor3 = Color3.new(1, 1, 1)
				tween(l.Line, 0.9, { BackgroundColor3 = main })
			end
			for k = 0, Q.Low and 1 or 2 do task.delay(k * 0.22, function() if playing == scene then ripple(root, 150, 172, 20, 170, k % 2 == 0 and pale or main, 1) end end) end
			tween(glow, 0.9, { Size = UDim2.new(0, 230, 0, 230), BackgroundTransparency = 1 })
			chime(root, 11)
			local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if body then
				for k = 0, 2 do task.delay(k * 0.2, function() if body.Parent then fx.ring(body.Position - Vector3.new(0, 2.6, 0), k % 2 == 0 and main or pale, 1, 10 + k * 5, 0.9) end end) end
			end
			task.delay(1.6, function() if playing == scene then tween(root, 0.5, { GroupTransparency = 1 }) end end)
			task.delay(2.2, function() if playing == scene then stop() end end)
		end
		scene.Beat = RunService.RenderStepped:Connect(function(dt)
			if scene.Done then return end
			if hum and hum.Health < health - 1 then return stop() end
			scene.T += dt
			local k = math.clamp((scene.T - 0.5) / TIME, 0, 1)
			if scene.T < 0.5 then return end
			local d = k * total
			if scene.Lit == 0 then light(1) end
			for i, l in ipairs(legs) do
				if d > l.At then
					local part = math.clamp((d - l.At) / l.Long, 0, 1)
					local x, y = l.From[1] + (l.To[1] - l.From[1]) * part, l.From[2] + (l.To[2] - l.From[2]) * part
					l.Line.BackgroundTransparency = 0.1
					l.Line.Position, l.Line.Size = UDim2.new(0, (l.From[1] + x) / 2, 0, (l.From[2] + y) / 2), UDim2.new(0, l.Long * part + 5, 0, 5)
					if part >= 1 and scene.Lit < i + 1 then light(i + 1) end
				end
			end
			for i, c in ipairs(comet) do
				local x, y = spot(math.max(0, d - (i - 1) * 7))
				c.Position = UDim2.new(0, x, 0, y)
			end
			glow.BackgroundTransparency = 0.8 - 0.35 * k + 0.06 * math.sin(scene.T * 6)
			scene.Due += dt * (Q.Low and 4 or 16)
			while scene.Due >= 1 do
				scene.Due -= 1
				local x, y = spot(d)
				local f = disc(root, x + rng:NextNumber(-5, 5), y + rng:NextNumber(-5, 5), rng:NextNumber(1, 2.4), pale, 0.1, 4)
				tween(f, 0.9, { Position = UDim2.new(0, x + rng:NextNumber(-22, 22), 0, y - rng:NextNumber(14, 40)), BackgroundTransparency = 1 })
				Debris:AddItem(f, 0.95)
			end
			if k >= 1 then resonate() end
		end)
	end
	function fx.circuit(d)
		if type(d) ~= "table" or not C.Neigong[d.Id] then return end
		if d.Now then
			ctx.setPanel(nil)
			waiting = nil
			return play(d.Id)
		end
		-- Un menu est ouvert : la scène attend qu'on le ferme
		waiting = d.Id
		task.spawn(function()
			while waiting == d.Id do
				if ctx.free() then
					waiting = nil
					return play(d.Id)
				end
				task.wait(0.5)
			end
		end)
	end
end

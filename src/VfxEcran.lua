--!nocheck
-- Écran du joueur : joue les effets décrits dans VfxSectes quand une technique part, tranche ou touche.
-- Rien ne reste : les éclats viennent d'une réserve fixe que l'on réutilise, tout le reste part avec Debris.
-- Qualité légère : quatre fois moins d'éclats, pas de lumière sur les impacts secondaires, motifs au sol deux fois plus courts.
local TweenService, RunService, Workspace, Debris = game:GetService("TweenService"), game:GetService("RunService"), game:GetService("Workspace"), game:GetService("Debris")
local V = require(script.Parent:WaitForChild("VfxSectes"))
local M = {}
local V3, CF, ANG, PI = Vector3.new, CFrame.new, CFrame.Angles, math.pi
local BLACK, WHITE = Color3.fromRGB(12, 10, 14), Color3.fromRGB(255, 255, 255)
local SPARK, SMOKE, FIRE = "rbxasset://textures/particles/sparkles_main.dds", "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds"

-- Une sorte d'éclat : forme, taille, poids (studs/s²), freinage, vie
local NEON, FLAT = Enum.Material.Neon, Enum.Material.SmoothPlastic
local KINDS = {
	petales = { "Sphere", V3(0.55, 0.07, 0.36), -4, 2, 1.1, FLAT }, plumes = { "Sphere", V3(0.2, 0.05, 1.1), -2.5, 3, 1.5, FLAT },
	feuilles = { "Sphere", V3(0.14, 0.05, 0.85), -5, 2, 1, FLAT }, flammes = { "Sphere", V3(0.34, 0.6, 0.34), 9, 2.5, 0.55, NEON },
	sombres = { "Sphere", V3(0.45, 0.8, 0.45), 8, 2.5, 0.75, NEON }, foudre = { "Brick", V3(0.07, 0.07, 1.1), 0, 3, 0.22, NEON },
	givre = { "Wedge", V3(0.18, 0.3, 0.9), -9, 1.5, 0.8, Enum.Material.Glass }, ondes = { "Brick", V3(0.1, 0.1, 0.7), 0, 4, 0.45, NEON },
	sang = { "Sphere", V3(0.2, 0.2, 0.42), -30, 0.3, 0.8, FLAT }, gouttes = { "Sphere", V3(0.2, 0.2, 0.34), -26, 0.4, 0.75, Enum.Material.Glass },
	etoiles = { "Brick", V3(0.38, 0.05, 0.38), -1, 2.5, 0.9, NEON }, rune = { "Brick", V3(0.34, 0.05, 0.34), 1, 3, 0.8, NEON },
	pierre = { "Brick", V3(0.55, 0.45, 0.5), -34, 0.3, 0.8, Enum.Material.Slate }, ecorce = { "Brick", V3(0.22, 0.14, 0.9), -30, 0.4, 0.85, Enum.Material.Wood },
	ames = { "Sphere", V3(0.5, 0.5, 0.9), 3.5, 1.2, 1.2, NEON }, brume = { "Sphere", V3(0.3, 0.3, 0.3), 1, 3, 0.7, NEON },
}
local STONE, BARK = Color3.fromRGB(104, 92, 82), Color3.fromRGB(96, 64, 40)

function M.Start(ctx)
	local fx, make, near, fxPart, fade, arc, player, grip = ctx.fx, ctx.make, ctx.near, ctx.fxPart, ctx.fade, ctx.arc, ctx.player, ctx.grip
	local Q = require(script.Parent:WaitForChild("Qualite"))
	local rng = Random.new()
	local function R(a, b) return rng:NextNumber(a, b) end
	local folder = make("Folder", { Name = "MurimVfx" }, Workspace)

	------------------------------------------------------------------
	-- La réserve d'éclats : un seul battement les fait tous voler
	------------------------------------------------------------------
	local MAX, free, flying = 240, {}, {}
	local made = 0
	local AWAY = CF(0, -450, 0)
	local function shard(kind, color, at, v, size, life)
		if #flying >= (Q.Low and MAX / 4 or MAX) then return end
		local k = KINDS[kind]
		local s = table.remove(free)
		if not s then
			made += 1
			s = { Part = make("Part", { Name = "Eclat", Size = V3(1, 1, 1), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, CFrame = AWAY }, folder) }
			s.Mesh = make("SpecialMesh", { MeshType = Enum.MeshType.Brick }, s.Part)
		end
		s.Mesh.MeshType, s.Mesh.Scale = Enum.MeshType[k[1]], k[2] * (size or 1)
		s.Part.Material, s.Part.Color, s.Part.Transparency = k[6], color, kind == "ames" and 0.45 or 0.05
		s.P, s.V, s.K, s.Age, s.Life = at, v, k, 0, (life or k[5]) * R(0.75, 1.2)
		s.Spin, s.Turn, s.Aim = V3(R(-5, 5), R(-5, 5), R(-5, 5)), R(0, 6), k[1] == "Brick" and k[2].Z > 0.6 or kind == "sang" or kind == "gouttes" or kind == "ames"
		flying[#flying + 1] = s
	end
	local function amount(n) return math.max(1, math.ceil(n * (Q.Low and 0.25 or 1))) end
	-- Gerbe devant cf : ouverture en degrés, vitesse, élan vers le haut
	local function spray(kind, a, b, cf, n, angle, speed, up, size)
		n = amount(n)
		for i = 1, n do
			local dir = (cf * ANG(0, math.rad(R(-angle / 2, angle / 2)), 0)).LookVector
			shard(kind, i % 2 == 0 and a or b, cf.Position + dir * R(0.3, 1.5) + V3(0, R(-0.6, 0.9), 0), dir * speed * R(0.5, 1.1) + V3(0, up * R(0.4, 1.2), 0), (size or 1) * R(0.7, 1.25))
		end
	end

	------------------------------------------------------------------
	-- Motifs à plat : dessinés sur une plaque invisible, sans aucune image à charger
	------------------------------------------------------------------
	local plates = 0
	local function disc(par, x, y, r, color, clear)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, y, 0), Size = UDim2.new(r * 2, 0, r * 2, 0), BackgroundColor3 = color, BackgroundTransparency = clear or 0, BorderSizePixel = 0 }, par)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		return f
	end
	local function ring(par, r, thick, color) make("UIStroke", { Color = color, Thickness = thick }, disc(par, 0.5, 0.5, r, color, 1)) end
	-- Un trait à la distance r du centre, dans la direction a ; long : vers l'extérieur ; large : en travers
	local function bar(par, a, r, long, large, color, soft, side)
		local x, y = 0.5 + math.sin(a) * r + math.cos(a) * (side or 0), 0.5 - math.cos(a) * r + math.sin(a) * (side or 0)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, y, 0), Size = UDim2.new(large, 0, long, 0), Rotation = math.deg(a), BackgroundColor3 = color, BorderSizePixel = 0 }, par)
		if soft then make("UICorner", { CornerRadius = UDim.new(1, 0) }, f) end
		return f
	end
	local DRAW = {}
	function DRAW.Anneau(g, p) ring(g, 0.44, 12, p.couleurPrincipale) ring(g, 0.38, 4, p.couleurSecondaire) end
	function DRAW.Ondes(g, p) for i = 1, 4 do ring(g, 0.11 * i, 3 + i, i % 2 == 0 and p.couleurPrincipale or p.couleurSecondaire) end end
	local function taiji(g, x, r, dark, light)
		disc(g, 0.5, 0.5, r, dark)
		local half = disc(g, 0.5, 0.5, r, light)
		make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) }) }, half)
		for s = -1, 1, 2 do
			disc(g, 0.5, 0.5 + s * r / 2, r / 2, s < 0 and light or dark)
			disc(g, 0.5, 0.5 + s * r / 2, r / 7, s < 0 and dark or light)
		end
	end
	function DRAW.Taiji(g, p) taiji(g, 0.5, 0.42, p.couleurPrincipale, p.couleurSecondaire) ring(g, 0.45, 7, p.couleurSecondaire) end
	local TRIGRAMS = { { 1, 1, 1 }, { 0, 1, 1 }, { 0, 1, 0 }, { 0, 0, 1 }, { 0, 0, 0 }, { 1, 0, 0 }, { 1, 0, 1 }, { 1, 1, 0 } }
	function DRAW.Bagua(g, p)
		taiji(g, 0.5, 0.13, p.couleurPrincipale, p.couleurSecondaire)
		ring(g, 0.2, 4, p.couleurSecondaire)
		ring(g, 0.47, 7, p.couleurPrincipale)
		for i, lines in ipairs(TRIGRAMS) do
			local a = (i - 1) * PI / 4
			for k, whole in ipairs(lines) do
				local r = 0.22 + k * 0.055
				if whole == 1 then bar(g, a, r, 0.026, 0.19, p.couleurSecondaire) else for s = -1, 1, 2 do bar(g, a, r, 0.026, 0.08, p.couleurSecondaire, nil, s * 0.055) end end
			end
		end
	end
	local MANTRA = { "唵", "嘛", "呢", "叭", "咪", "吽" }
	function DRAW.Roue(g, p)
		ring(g, 0.46, 8, p.couleurPrincipale)
		ring(g, 0.32, 5, p.couleurSecondaire)
		disc(g, 0.5, 0.5, 0.07, p.couleurPrincipale)
		for i = 0, 7 do bar(g, i * PI / 4, 0.19, 0.25, 0.022, p.couleurPrincipale) end
		for i, t in ipairs(MANTRA) do
			local a = i * PI / 3
			make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5 + math.sin(a) * 0.39, 0, 0.5 - math.cos(a) * 0.39, 0), Size = UDim2.new(0.11, 0, 0.11, 0), Rotation = math.deg(a), BackgroundTransparency = 1, Text = t, TextScaled = true, TextColor3 = p.couleurPrincipale }, g)
		end
	end
	local function flower(g, n, r, long, large, a, b)
		for i = 0, n - 1 do bar(g, i * 2 * PI / n, r, long, large, i % 2 == 0 and a or b, true) end
	end
	function DRAW.Fleur(g, p) flower(g, 5, 0.24, 0.36, 0.27, p.couleurPrincipale, p.couleurPrincipale) flower(g, 5, 0.17, 0.18, 0.12, p.couleurSecondaire, p.couleurSecondaire) disc(g, 0.5, 0.5, 0.06, p.couleurPointe) end
	function DRAW.Lotus(g, p) flower(g, 12, 0.3, 0.3, 0.13, p.couleurPrincipale, p.couleurSecondaire) flower(g, 8, 0.15, 0.22, 0.11, p.couleurSecondaire, p.couleurPrincipale) disc(g, 0.5, 0.5, 0.06, p.couleurSecondaire) end
	function DRAW.Flocon(g, p)
		for i = 0, 5 do
			local a = i * PI / 3
			bar(g, a, 0.23, 0.44, 0.02, p.couleurSecondaire)
			for k = 1, 2 do for s = -1, 1, 2 do
				local r = 0.14 + k * 0.1
				local f = bar(g, a, r + 0.03, 0.13 - k * 0.02, 0.015, p.couleurPrincipale, nil, s * 0.04)
				f.Rotation += s * 50
			end end
		end
		ring(g, 0.1, 4, p.couleurPrincipale)
	end
	function DRAW.Soleil(g, p) ring(g, 0.24, 14, p.couleurPrincipale) for i = 0, 15 do bar(g, i * PI / 8, 0.37, i % 2 == 0 and 0.2 or 0.11, 0.028, i % 2 == 0 and p.couleurPrincipale or p.couleurSecondaire, true) end end
	function DRAW.Fissures(g, p)
		for i = 0, 6 do
			local a = i * 2 * PI / 7 + R(-0.25, 0.25)
			for k = 1, 3 do
				local bend, r = a + R(-0.14, 0.14), k * 0.145 - 0.06
				bar(g, bend, r, 0.17, 0.05 - k * 0.011, p.couleurPrincipale)
				bar(g, bend, r, 0.165, 0.03 - k * 0.007, BLACK)
			end
		end
	end
	function DRAW.Griffe(g, p) for s = -1, 1 do bar(g, 0, 0, 0.86 - math.abs(s) * 0.16, 0.06, p.couleurSecondaire, true, s * 0.17) bar(g, 0, 0, 0.8 - math.abs(s) * 0.16, 0.03, BLACK, true, s * 0.17) end end
	function DRAW.Flaque(g, p) disc(g, 0.5, 0.5, 0.2, p.couleurPrincipale, 0.15) for i = 1, 9 do local a, r = R(0, 6.3), R(0.14, 0.4) disc(g, 0.5 + math.sin(a) * r, 0.5 - math.cos(a) * r, R(0.03, 0.13), i % 3 == 0 and p.couleurSecondaire or p.couleurPrincipale, 0.15) end end
	function DRAW.Lune(g, p)
		disc(g, 0.5, 0.5, 0.42, p.couleurSecondaire)
		disc(g, 0.55, 0.47, 0.37, p.couleurPrincipale)
		ring(g, 0.46, 9, p.couleurSecondaire)
		for i = 0, 11 do bar(g, i * PI / 6, 0.47, 0.05, 0.02, p.couleurPointe, true) end
	end
	-- cf : à plat (Y vers le haut) ou dressé ; la taille va de « from » à « to »
	local function plate(motif, p, cf, from, to, seconds, turn, clear)
		if plates >= (Q.Low and 4 or 12) then return end
		plates += 1
		task.delay(seconds + 0.05, function() plates -= 1 end)
		local host = make("Part", { Name = "Motif", Size = V3(from, 0.05, from), CFrame = cf, Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, folder)
		local g
		for _, face in ipairs({ "Top", cf.UpVector.Y < 0.7 and "Bottom" or nil }) do
			local gui = make("SurfaceGui", { Face = Enum.NormalId[face], SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(400, 400), LightInfluence = 0, Brightness = Q.Low and 1 or 1.6, AlwaysOnTop = false }, host)
			g = make("CanvasGroup", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, GroupTransparency = clear or 0.15 }, gui)
			DRAW[motif](g, p)
			TweenService:Create(g, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { GroupTransparency = 1 }):Play()
		end
		TweenService:Create(host, TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = V3(to, 0.05, to), CFrame = cf * ANG(0, turn or 0, 0) }):Play()
		Debris:AddItem(host, seconds + 0.05)
	end
	local fighters = Workspace:WaitForChild("MurimArena"):FindFirstChild("Combattants") or Workspace:FindFirstChild("Combattants", true)
	-- Le sol sous un point, dans le sens de la pente
	local function ground(cf, model)
		local params = RaycastParams.new()
		local skip = { folder, ctx.fxFolder }
		for _, o in ipairs({ fighters or false, player.Character or false, model or false }) do if o then table.insert(skip, o) end end
		params.FilterDescendantsInstances = skip
		local hit = Workspace:Raycast(cf.Position + V3(0, 1, 0), V3(0, -14, 0), params)
		local _, yaw = cf:ToOrientation()
		if not hit or not hit.Position then return CF(cf.Position - V3(0, 2.65, 0)) * ANG(0, yaw, 0) end
		local up = hit.Normal
		local look = cf.LookVector - up * cf.LookVector:Dot(up)
		if look.Magnitude < 0.05 then look = V3(0, 0, -1) end
		return CFrame.lookAt(hit.Position + up * 0.08, hit.Position + up * 0.08 + look, up)
	end
	local function floorMark(p, cf, model, scale)
		local s = p.effetSol
		if s.motif == "Aucun" then return end
		plate(s.motif, p, ground(cf, model), s.taille * 0.35 * scale, s.taille * scale, s.duree * (Q.Low and 0.5 or 1), s.tour)
	end
	-- Un anneau d'onde dressé face à cf
	local function wave(p, cf, to, seconds) plate("Anneau", p, cf * ANG(-PI / 2, 0, 0), 1, to, seconds, 0, 0.25) end

	local clouds = 0
	local function cloud(at, wide, n, texture, a, b, size, life, up, speed, glow, clear)
		if clouds >= (Q.Low and 4 or 14) then return end
		clouds += 1
		task.delay(life + 0.3, function() clouds -= 1 end)
		local host = fxPart({ Size = V3(math.max(1, wide), 0.3, math.max(1, wide)), CFrame = at, Transparency = 1 })
		make("ParticleEmitter", {
			Texture = texture, Color = ColorSequence.new(a, b), LightEmission = glow, Rate = 0, Lifetime = NumberRange.new(life * 0.6, life), Drag = 2,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.4), NumberSequenceKeypoint.new(0.4, size), NumberSequenceKeypoint.new(1, size * 1.3) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, clear or 0.35), NumberSequenceKeypoint.new(0.6, 0.65), NumberSequenceKeypoint.new(1, 1) }),
			Speed = NumberRange.new(speed * 0.4, speed), SpreadAngle = Vector2.new(180, 180), Acceleration = V3(0, up, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
		}, host):Emit(amount(n))
		Debris:AddItem(host, life + 0.3)
	end
	local function beamPart(from, to, w, color, seconds) fade(fxPart({ Size = V3(w, w, math.max(0.1, (to - from).Magnitude)), CFrame = CFrame.lookAt((from + to) / 2, to), Color = color }), seconds) end
	local function bolt(cf, r, a, b, w)
		local from = cf.Position
		for k = 1, 5 do
			local to = (cf * CF(R(-1, 1), R(-0.9, 1.1), -r * k / 5)).Position
			beamPart(from, to, w, k % 2 == 0 and a or b, 0.12 + k * 0.03)
			from = to
		end
	end

	------------------------------------------------------------------
	-- Le motif propre à chaque secte. cf : où et vers où, r : portée, big : technique à son sommet
	------------------------------------------------------------------
	local SIGN = {}
	local function build(cf, go, seconds, list, clear)
		for _, q in ipairs(list) do
			local p = fxPart({ Size = q[1], CFrame = cf * q[2], Color = q[3], Transparency = clear or 0.35, Material = q[4] or NEON })
			if q[5] then p.Shape = Enum.PartType.Ball end
			fade(p, seconds, { CFrame = cf * go * q[2] })
		end
	end
	function SIGN.Paume(p, cf, r, big)
		local k, a, b = big and 1.5 or 1.1, p.couleurPrincipale, p.couleurSecondaire
		local list = { { V3(2.1, 2.1, 0.5) * k, CF(), a }, { V3(0.5, 1.3, 0.45) * k, CF(-1.3 * k, -0.1 * k, 0) * ANG(0, 0, 0.7), b } }
		for i = -1.5, 1.5 do list[#list + 1] = { V3(0.44, 1.7 - math.abs(i) * 0.2, 0.42) * k, CF(i * 0.53 * k, 1.8 * k, 0), a } end
		build(cf * CF(0, 0.3, -2.5), CF(0, 0, -r * 0.75), 0.6, list)
		spray("rune", p.couleurPrincipale, p.couleurSecondaire, cf, 10, 120, 12, 3)
	end
	function SIGN.Pruniers(p, cf, r, big)
		for i = 1, big and 3 or 2 do arc(cf * CF(0, i * 0.5 - 0.8, 0), r * (0.55 + i * 0.12), 150, i == 2 and p.couleurPointe or p.couleurSecondaire, 0.28, 0.3, i % 2 == 0 and 0.5 or -0.5) end
		local n = amount(big and 46 or 30)
		for i = 1, n do
			local a = math.rad((i / n - 0.5) * 150)
			local dir = cf * ANG(0, a, 0)
			shard("petales", i % 5 == 0 and p.couleurPointe or i % 2 == 0 and p.couleurPrincipale or p.couleurSecondaire, (dir * CF(0, math.sin(a) * 1.4 + R(-0.4, 0.4), -r * R(0.45, 0.75))).Position, dir.RightVector * R(3, 9) + dir.LookVector * R(1, 6) + V3(0, R(0, 4), 0), R(0.8, 1.4))
		end
	end
	function SIGN.Spirale(p, cf, r, big)
		for s = 0, 1 do
			local n = Q.Low and 7 or 18
			local from
			for i = 0, n do
				local k = i / n
				local a = k * PI * (big and 5 or 4) + s * PI
				local to = (cf * CF(math.cos(a) * (0.6 + k * 1.9), math.sin(a) * (0.6 + k * 1.9), -1 - k * r * 0.85)).Position
				if from then beamPart(from, to, 0.28, s == 0 and p.couleurPrincipale or p.couleurSecondaire, 0.35 + k * 0.4) end
				from = to
			end
		end
		if big then plate("Taiji", p, cf * CF(0, 0.5, -r * 0.5) * ANG(-PI / 2, 0, 0), 2, 9, 0.9, 2.6, 0.3) end
	end
	function SIGN.Nuages(p, cf, r)
		for i = -1, 1 do
			local lane = cf * ANG(0, i * 0.28, 0)
			for s = 0, 1 do local b = fxPart({ Size = V3(2.6 - s, 0.08, 0.3), CFrame = lane * CF(0, i * 0.5, -2 - s * 0.3) * ANG(0, 0, i * 0.5), Color = s == 0 and p.couleurPrincipale or p.couleurSecondaire }) fade(b, 0.38, { CFrame = lane * CF(0, i * 0.5, -r) * ANG(0, 0, i * 0.5) }) end
		end
		cloud(cf * CF(0, -1, -r * 0.35), r * 0.6, 12, SMOKE, p.couleurSecondaire, p.couleurSecondaire, 2.4, 1, 0.6, 5, 0.3, 0.5)
	end
	function SIGN.Lotus(p, cf, r, big)
		local n = amount(big and 30 or 20)
		for i = 1, n do
			local dir = cf * ANG(0, math.rad((i / n - 0.5) * 200), 0)
			shard("petales", i % 3 == 0 and p.couleurSecondaire or p.couleurPrincipale, (dir * CF(0, -0.8, -r * 0.4)).Position, dir.LookVector * 5 + V3(0, 5 * math.cos((i / n - 0.5) * PI), 0), 1.35, 1.3)
		end
		cloud(cf * CF(0, 0, -r * 0.4), r * 0.5, 14, SPARK, p.couleurSecondaire, p.couleurPrincipale, 0.45, 1, 1.5, 4, 1, 0.1)
	end
	function SIGN.SeptPoings(p, cf, r, big)
		for i = 1, Q.Low and 3 or big and 7 or 4 do task.delay((i - 1) * 0.07, wave, p, cf * CF(0, 0, -1.5 - r * 0.11 * i), 3 + i * 1.1, 0.35) end
	end
	function SIGN.Bambou(p, cf, r)
		arc(cf, r * 0.8, 140, p.couleurPrincipale, 0.18, 0.2, 0.25)
		arc(cf * CF(0, 0.15, 0), r * 0.74, 120, p.couleurSecondaire, 0.14, 0.26, 0.25)
		for s = -1, 1, 2 do spray("feuilles", p.couleurPrincipale, p.couleurSecondaire, cf * CF(0, 0, -r * 0.45) * ANG(0, s * PI / 2, 0), 12, 50, 13, 4) end
	end
	function SIGN.Grue(p, cf, r)
		for i = -1, 1 do
			local lane = cf * ANG(0, i * 0.12, 0) * CF(i * 0.6, i * 0.35, 0)
			local b = fxPart({ Size = V3(0.16, 0.16, 2), CFrame = lane * CF(0, 0, -2), Color = i == 0 and p.couleurSecondaire or p.couleurPrincipale })
			fade(b, 0.3, { CFrame = lane * CF(0, 0, -r * 0.6), Size = V3(0.06, 0.06, r) })
		end
		spray("plumes", p.couleurSecondaire, p.couleurSecondaire, cf * CF(0, 0.6, -r * 0.3), 9, 200, 6, 4)
		cloud(cf * CF(0, 0, -r * 0.5), 2, 6, SPARK, WHITE, p.couleurPrincipale, 0.6, 0.5, 0, 6, 1, 0)
	end
	-- Une tête de dragon qui file, gueule ouverte, son corps ondule derrière
	function SIGN.Dragon(p, cf, r, big)
		local k, a, b = big and 1.5 or 1.1, p.couleurPrincipale, p.couleurSecondaire
		local list = {
			{ V3(1.5, 0.9, 1.9) * k, CF(0, 0.45 * k, 0), a }, { V3(1.1, 0.5, 1.5) * k, CF(0, 0.5 * k, -1.5 * k), a }, { V3(1, 0.3, 1.9) * k, CF(0, -0.5 * k, -0.9 * k) * ANG(-0.35, 0, 0), b },
		}
		for s = -1, 1, 2 do
			list[#list + 1] = { V3(0.2, 0.2, 1.7) * k, CF(s * 0.55 * k, 1.3 * k, 0.9 * k) * ANG(0.5, s * 0.25, 0), b }
			list[#list + 1] = { V3(0.34, 0.34, 0.34) * k, CF(s * 0.62 * k, 0.75 * k, -0.7 * k), WHITE, NEON, true }
			list[#list + 1] = { V3(0.08, 0.08, 2.4) * k, CF(s * 0.9 * k, 0.3 * k, -1.2 * k) * ANG(0.2, s * 2.5, 0), a }
		end
		for i = 1, Q.Low and 3 or 6 do list[#list + 1] = { V3(1, 1, 1) * k * (1.5 - i * 0.16), CF(math.sin(i * 1.1) * 0.8 * k, math.cos(i * 0.9) * 0.5 * k, (0.8 + i) * k), i % 2 == 0 and b or a, NEON, true } end
		build(cf * CF(0, 0.2, -2.5), CF(0, 0.6, -r * 0.8), 0.65, list, 0.3)
		for i = 1, 2 do cloud(cf * CF(0, -1.8, -r * 0.3 * i), 2 + i * 2, 9, SMOKE, a, b, 2 + i * 0.6, 0.9, 1, 7, 0.1, 0.5) end
	end
	function SIGN.Sabre(p, cf, r, big)
		for s = 0, big and 2 or 1 do arc(cf * CF(0, s * 0.35, 0), r * (0.62 + s * 0.13), 150, s == 1 and p.couleurSecondaire or p.couleurPrincipale, 2.6 - s * 0.5, 0.34 + s * 0.05, 0.6) end
		spray("pierre", STONE, p.couleurSecondaire, cf * CF(0, -1.8, -r * 0.45), 12, 130, 15, 15)
		spray("flammes", p.couleurPrincipale, p.couleurSecondaire, cf * CF(0, 0, -r * 0.4), 10, 140, 12, 2, 0.7)
	end
	function SIGN.Foudre(p, cf, r, big)
		for i = 1, Q.Low and 2 or big and 5 or 3 do bolt(cf * ANG(0, R(-0.6, 0.6), 0) * CF(0, R(-0.3, 0.8), -1), r * 0.9, p.couleurPrincipale, p.couleurSecondaire, 0.13) end
		arc(cf, r * 0.75, 130, p.couleurSecondaire, 0.35, 0.22, 0.4)
	end
	function SIGN.Aiguilles(p, cf, r, big)
		local n = Q.Low and 4 or big and 14 or 9
		for i = 1, n do
			local lane = cf * ANG(R(-0.06, 0.1), ((i - 0.5) / n - 0.5) * 1.1, 0) * CF(0, R(-0.3, 0.7), 0)
			fade(fxPart({ Size = V3(0.05, 0.05, 2), CFrame = lane * CF(0, 0, -1.5), Color = i % 3 == 0 and p.couleurPrincipale or p.couleurSecondaire }), 0.2 + R(0, 0.08), { CFrame = lane * CF(0, 0, -r) })
		end
		cloud(cf * CF(0, -2, -r * 0.7), r * 0.6, 10, SMOKE, p.couleurPrincipale, p.couleurSecondaire, 2.6, 1.8, 0.1, 1.5, 0.15, 0.5)
	end
	function SIGN.Etoiles(p, cf, r, big)
		arc(cf, r * 0.7, 170, p.couleurSecondaire, 0.3, 0.35, -0.3)
		spray("etoiles", p.couleurSecondaire, p.couleurPrincipale, cf, big and 26 or 16, 160, 15, 4)
		cloud(cf * CF(0, 0.4, -r * 0.4), r * 0.6, 10, SPARK, WHITE, p.couleurSecondaire, 0.5, 0.9, 0, 3, 1, 0)
	end
	function SIGN.Bagua(p, cf, r, big)
		for i = 1, 2 do task.delay(i * 0.14, function() plate("Anneau", p, ground(cf * CF(0, 0, -r * 0.55)), 3, 9 + i * 4 + (big and 4 or 0), 0.55, 0, 0.2) end) end
		spray("rune", p.couleurSecondaire, p.couleurPrincipale, cf * CF(0, -1.5, -r * 0.55), 14, 360, 4, 11)
	end
	function SIGN.Lune(p, cf, r, big)
		for s = 0, big and 2 or 1 do
			local at = cf * CF(0, s * 0.55 - 0.3, 0)
			local tilt = s % 2 == 0 and 0.55 or -0.55
			arc(at * CF(0, -0.07, 0), r * (0.66 + s * 0.1), 160, p.bord, 2.4, 0.5, tilt) -- le bord rouge dépasse sous la lame noire
			arc(at * CF(0, 0.07, 0), r * (0.66 + s * 0.1), 156, p.couleurPrincipale, 1.6, 0.55, tilt)
		end
		cloud(cf * CF(0, -1, -r * 0.4), r * 0.6, 14, FIRE, p.couleurPrincipale, p.couleurSecondaire, 2.4, 0.9, 7, 4, 0, 0.1)
		cloud(cf * CF(0, -0.5, -r * 0.4), r * 0.4, 6, SPARK, p.couleurPointe, p.couleurSecondaire, 0.9, 0.8, 4, 5, 0.9, 0.1)
		spray("sombres", p.couleurPrincipale, p.bord, cf * CF(0, -1, -r * 0.3), 16, 200, 6, 5)
	end
	function SIGN.FlammeSacree(p, cf, r)
		arc(cf, r * 0.7, 130, p.couleurPrincipale, 0.8, 0.3, 0.4)
		cloud(cf * CF(0, -0.6, -r * 0.45), r * 0.5, 10, FIRE, p.couleurSecondaire, p.couleurPrincipale, 1.8, 0.6, 7, 4, 0.8, 0.2)
		spray("flammes", p.couleurPrincipale, p.couleurSecondaire, cf, 8, 110, 10, 3)
	end
	function SIGN.Ames(p, cf, r, big)
		for s = -1, 1 do
			local from
			for i = 0, Q.Low and 5 or 11 do
				local k = i / (Q.Low and 5 or 11)
				local to = (cf * ANG(0, s * 0.35, 0) * CF(math.sin(k * 7 + s) * 1.3, math.cos(k * 5 + s) * 0.7, -1 - k * r)).Position
				if from then beamPart(from, to, 0.55 * (1 - k) + 0.1, s == 0 and p.couleurSecondaire or p.couleurPrincipale, 0.45 + k * 0.4) end
				from = to
			end
		end
		cloud(cf * CF(0, -1.8, -r * 0.5), r * 0.7, 12, SMOKE, p.couleurSecondaire, p.couleurPrincipale, 2.8, 1.5, 0.4, 2, 0, 0.5)
		spray("ames", p.couleurPointe, p.couleurPointe, cf * CF(0, -0.5, -r * 0.4), big and 12 or 7, 300, 4, 2)
	end
	function SIGN.Sang(p, cf, r, big)
		for i = 1, 2 do arc(cf * CF(0, i * 0.5 - 0.7, 0), r * (0.5 + i * 0.14), 190, i == 1 and p.couleurPrincipale or p.couleurSecondaire, 0.9 - i * 0.2, 0.5, i == 1 and 0.45 or -0.3) end
		spray("sang", p.couleurPrincipale, p.couleurPrincipale, cf * CF(0, 0.3, -r * 0.3), big and 32 or 22, 150, 14, 10)
	end
	function SIGN.Haches(p, cf, r)
		arc(cf, r * 0.62, 120, p.couleurPrincipale, 2, 0.28, 0.9)
		spray("ecorce", p.couleurSecondaire, BARK, cf * CF(0, -1.6, -r * 0.5), 14, 200, 11, 15)
		spray("feuilles", p.couleurPrincipale, p.couleurPrincipale, cf * CF(0, 0, -r * 0.4), 8, 200, 7, 7)
		cloud(cf * CF(0, -2, -r * 0.5), r * 0.5, 9, SMOKE, p.couleurSecondaire, BARK, 2.3, 0.9, 1, 5, 0, 0.5)
	end
	function SIGN.Vagues(p, cf, r, big)
		for i = 1, big and 4 or 3 do arc(cf * CF(0, i * 0.45 - 1.2, 0), r * (0.45 + i * 0.12), 150 - i * 12, i % 2 == 0 and p.couleurSecondaire or p.couleurPrincipale, 1.1 - i * 0.18, 0.34 + i * 0.07, 0.15 * i) end
		spray("gouttes", p.couleurSecondaire, p.couleurPrincipale, cf * CF(0, -0.5, -r * 0.5), 18, 150, 11, 10)
	end
	function SIGN.Cristaux(p, cf, r, big)
		local base = ground(cf)
		for i = 1, Q.Low and 3 or big and 9 or 6 do
			local k = i / (big and 9 or 6)
			local at = base * CF(R(-1.6, 1.6), 0, -2 - k * r * 0.85) * ANG(R(-0.35, 0.35), R(0, 3), R(-0.35, 0.35))
			local tall = R(1.6, 2.6) + k * 2
			local c = fxPart({ Size = V3(0.7, 0.4, 0.7), CFrame = at, Color = i % 2 == 0 and p.couleurSecondaire or p.couleurPrincipale, Material = Enum.Material.Glass, Transparency = 0.15 })
			TweenService:Create(c, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = V3(0.7, tall, 0.7), CFrame = at * CF(0, tall * 0.45, 0) }):Play()
			task.delay(Q.Low and 0.3 or 0.6, function() if c.Parent then fade(c, 0.35) end end)
			Debris:AddItem(c, 1.2)
		end
		cloud(cf * CF(0, 1.5, -r * 0.4), r * 0.6, 16, SPARK, p.couleurSecondaire, p.couleurPrincipale, 0.35, 1.3, -3, 3, 0.8, 0.1)
	end
	function SIGN.Griffes(p, cf, r, big)
		for i = -1, 1 do arc(cf * CF(i * 0.5, i * 0.85, 0), r * 0.68, 125, i == 0 and p.couleurSecondaire or p.couleurPrincipale, big and 0.85 or 0.65, 0.3, 0.75) end
		cloud(cf * CF(0, -2.2, 0), 3, 9, SMOKE, p.couleurPrincipale, STONE, 2, 0.7, 1, 8, 0, 0.5)
	end
	function SIGN.Soleil(p, cf, r, big)
		plate("Soleil", p, cf * CF(0, 1, -1.5) * ANG(-PI / 2, 0, 0), 2, big and 14 or 10, 0.7, 0.9, 0.15)
		for i = 1, 2 do cloud(cf * CF(0, -2, -r * 0.3 * i), r * 0.5, 8, FIRE, p.couleurPrincipale, p.couleurSecondaire, 2, 0.9, 11, 2, 0.9, 0.35) end
		spray("flammes", p.couleurPrincipale, p.couleurSecondaire, cf, 12, 360, 13, 3)
	end
	function SIGN.Cloche(p, cf, r, big)
		for i = 1, big and 3 or 2 do
			task.delay((i - 1) * 0.16, function()
				local d = fxPart({ Shape = Enum.PartType.Ball, Size = V3(3, 3, 3), CFrame = CF(cf.Position - V3(0, 2, 0)), Color = i % 2 == 0 and p.couleurPrincipale or p.couleurSecondaire, Transparency = 0.72 })
				fade(d, 0.55, { Size = V3(1, 1, 1) * r * 1.5 })
			end)
		end
	end
	function SIGN.Ombre(p, cf, r)
		arc(cf, r * 0.6, 90, Color3.fromRGB(200, 204, 212), 0.14, 0.12, 0.3)
		cloud(cf * CF(0, -1.5, -1), 1.5, 4, SMOKE, p.couleurPrincipale, p.couleurPrincipale, 1.3, 0.45, 0.5, 3, 0, 0.55)
	end

	------------------------------------------------------------------
	-- Le sillage de l'arme, ou des poings : les éclats naissent sur la lame, là où elle passe
	------------------------------------------------------------------
	local wakes = {}
	local function still(w) for _, t in ipairs(w.Trails) do t.Enabled = false end end
	local function wake(model, p, seconds, sober)
		if wakes[model] then
			still(wakes[model])
			wakes[model] = nil
		end
		local hand, edge, armed = grip(model)
		if not hand then return end
		local shape = p.formeTrainee
		local w = { Hands = { hand }, Edge = edge, P = p, Stop = os.clock() + seconds, Due = 0, Trails = {}, Sober = sober }
		local other = not armed and (model:FindFirstChild("LeftHand") or model:FindFirstChild("Left Arm"))
		if other then w.Hands[2] = other end
		local gone = seconds + shape.duree + 0.1
		for _, h in ipairs(w.Hands) do
			for i = 1, sober and 1 or shape.lames do
				local side = V3((i - (shape.lames + 1) / 2) * 0.55, 0, 0)
				local half = edge * (0.5 - 0.5 * math.min(1, shape.epaisseur))
				local a, b = make("Attachment", { Position = half + side }, h), make("Attachment", { Position = edge * (1 + math.max(0, shape.epaisseur - 1) * 0.35) + side }, h)
				for layer = p.bord and not sober and 1 or 2, 2 do -- lame noire bordée de rouge : une seconde traînée au bord, sans recouvrir la première
					local from, to = a, b
					if layer == 1 then
						from, to = b, make("Attachment", { Position = b.Position + edge * 0.22 }, h)
						Debris:AddItem(to, gone)
					end
					local t = make("Trail", {
						Attachment0 = from, Attachment1 = to, Color = ColorSequence.new(layer == 1 and p.bord or shape.couleur, layer == 1 and p.bord or p.couleurSecondaire), LightEmission = (p.bord and layer == 2 or p.couleurPointe and p.signature == "Ames") and 0 or 0.7,
						Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, sober and 0.6 or shape.transparence), NumberSequenceKeypoint.new(1, 1) }),
						WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.3) }),
						Lifetime = shape.duree * (sober and 0.5 or 1), MinLength = 0.05, FaceCamera = false,
					}, h)
					Debris:AddItem(t, gone)
					table.insert(w.Trails, t)
				end
				Debris:AddItem(a, gone)
				Debris:AddItem(b, gone)
			end
			-- Foudre qui court le long de la lame
			if p.typeParticule == "foudre" and not sober then
				w.Nodes = w.Nodes or {}
				local last
				for i = 0, 4 do
					local node = make("Attachment", { Position = edge * (i / 4) }, h)
					Debris:AddItem(node, seconds)
					if i > 0 and i < 4 then table.insert(w.Nodes, { node, edge * (i / 4) }) end
					if last then Debris:AddItem(make("Beam", { Attachment0 = last, Attachment1 = node, Color = ColorSequence.new(p.couleurSecondaire, p.couleurPrincipale), LightEmission = 1, FaceCamera = true, Width0 = 0.16, Width1 = 0.16, Segments = 1, Transparency = NumberSequence.new(0.1) }, h), seconds) end
					last = node
				end
			end
		end
		wakes[model] = w
	end
	local RATE = { petales = 46, flammes = 34, foudre = 16, givre = 24, brume = 12, ondes = 14, plumes = 9, feuilles = 20, sang = 30, etoiles = 20, rune = 14 }
	local function tint(p, i) return i % 5 == 0 and p.couleurPointe or i % 2 == 0 and p.couleurSecondaire or p.couleurPrincipale end

	RunService.Heartbeat:Connect(function(dt)
		dt = math.min(dt, 0.1)
		local t = os.clock()
		for model, w in pairs(wakes) do
			if t >= w.Stop or not model.Parent then
				still(w)
				wakes[model] = nil
			else
				w.Due += dt * RATE[w.P.typeParticule] * (Q.Low and 0.25 or 1) * (w.Sober and 0.2 or 1)
				while w.Due >= 1 do
					w.Due -= 1
					local h = w.Hands[rng:NextInteger(1, #w.Hands)]
					local kind = w.P.signature == "Lune" and "sombres" or w.P.signature == "Vagues" and "gouttes" or w.P.signature == "Ames" and "ames" or w.P.typeParticule
					shard(kind, tint(w.P, rng:NextInteger(1, 10)), (h.CFrame * CF(w.Edge * R(0.35, 1.05))).Position, V3(R(-1, 1), R(-0.5, 1.2), R(-1, 1)), 0.75)
				end
				for _, n in ipairs(w.Nodes or {}) do n[1].Position = n[2] + V3(R(-0.3, 0.3), R(-0.3, 0.3), R(-0.15, 0.15)) end
			end
		end
		if #flying == 0 then return end
		local parts, frames, n = {}, {}, 0
		for i = #flying, 1, -1 do
			local s = flying[i]
			s.Age += dt
			local k = s.K
			n += 1
			parts[n] = s.Part
			if s.Age >= s.Life then
				frames[n] = AWAY
				s.Part.Transparency = 1
				flying[i] = flying[#flying]
				flying[#flying] = nil
				free[#free + 1] = s
			else
				s.V = s.V * math.max(0, 1 - k[4] * dt) + V3(0, k[3] * dt, 0)
				s.P += s.V * dt
				local left = 1 - s.Age / s.Life
				if left < 0.4 then s.Part.Transparency = 1 - left * 2.3 end
				if s.Aim and s.V.Magnitude > 0.2 then
					frames[n] = CFrame.lookAt(s.P, s.P + s.V)
				else
					local a = s.Turn + s.Age
					frames[n] = CF(s.P) * ANG(s.Spin.X * a, s.Spin.Y * a, s.Spin.Z * a)
				end
			end
		end
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)

	------------------------------------------------------------------
	-- Branchement sur les événements du combat
	------------------------------------------------------------------
	-- Le profil d'un combattant, et s'il doit rester discret. Aura masquée ou couleurs cachées : un Qi pâle, sans maison. Hao : discret, avec ses couleurs.
	local PALE = Color3.fromRGB(198, 206, 220)
	local HIDDEN = { couleurPrincipale = PALE, couleurSecondaire = PALE, typeParticule = "ondes", signature = "Ombre", formeTrainee = { couleur = PALE, transparence = 0.5, epaisseur = 0.4, duree = 0.2, lames = 1 }, effetSol = { motif = "Aucun" }, effetImpact = { flash = 0, secousse = 0, eclats = 6, matiere = "ondes", anneaux = 0 }, sobre = true }
	local function read(id, model, high)
		if model and model:GetAttribute("Sobre") then return HIDDEN, true end
		if high == nil then high = model and model:GetAttribute("Haut") end
		local p = V.Get(id, high)
		return p, p and p.sobre or false
	end
	local function hook(name, run)
		local old = fx[name]
		fx[name] = function(d) run(d, old) end
	end
	local function close(pos) return (pos - Workspace.CurrentCamera.CFrame.Position).Magnitude < 95 end
	hook("cast", function(d, old)
		local p, sober = read(d.Qi, d.Model, d.High)
		if not p then return old(d) end
		d.Sober, d.Full = sober, d.Full and not Q.Low
		if p == HIDDEN then d.Color = PALE end
		old(d)
		local root = d.Model and d.Model:FindFirstChild("HumanoidRootPart")
		if not root or not near(root.Position) then return end
		wake(d.Model, p, d.Time + 0.14 * (d.Hits or 1) + 0.25, sober)
		if sober or not close(root.Position) then return end
		-- Le motif se charge sous lui ; chez les stratèges, là où le coup va tomber
		local at = p.solCible and root.CFrame * CF(0, 0, -8) or root.CFrame
		local s = p.effetSol
		if p.solCible or s.motif == "Taiji" or s.motif == "Roue" or s.motif == "Lune" then plate(s.motif, p, ground(at, d.Model), s.taille * 0.25, s.taille * 0.8, (d.Time + 0.5) * (Q.Low and 0.6 or 1), s.tour, 0.35) end
	end)
	hook("tech", function(d, old)
		local p, sober = read(d.Qi, d.Model, d.High)
		if not p or not near(d.CF.Position) then return old(d) end
		local part = Q.Low and 0 or d.Part or 0 -- plus de formes connues, des effets un peu plus amples ; rien de plus en qualité légère
		local r = math.clamp(d.Range, 6, 20) * (1 + 0.12 * part)
		if sober then return SIGN.Ombre(p, d.CF, r) end
		d.Full, d.Second = d.Full and not Q.Low, p.couleurSecondaire
		old(d)
		if not close(d.CF.Position) then return end
		if (d.Index or 1) == 1 then
			SIGN[p.signature](p, d.CF, r, d.Full)
			floorMark(p, p.solCible and d.CF * CF(0, 0, -r * 0.55) or d.CF, d.Model, (d.Angle and d.Angle >= 360 and 1.3 or 1) * (1 + 0.15 * part))
			if part > 0 then spray(p.effetImpact.matiere, p.couleurPrincipale, p.couleurSecondaire, d.CF, 8 * part, 110, 12, 3) end
		else
			spray(p.effetImpact.matiere, p.couleurPrincipale, p.couleurSecondaire, d.CF, 8, 110, 12, 3)
		end
	end)
	hook("slash", function(d, old)
		old(d)
		if not d.Model or not d.Model:GetAttribute("Lame") or not near(d.CF.Position) then return end
		local p, sober = read(d.Model:GetAttribute("Souffle"), d.Model)
		if p and not sober then spray(p.effetImpact.matiere, p.couleurPrincipale, p.couleurSecondaire, d.CF * CF(0, 0, -d.Range * 0.4), d.Heavy and 8 or 4, 110, 8, 3, 0.8) end
	end)
	local lastHit = setmetatable({}, { __mode = "k" })
	hook("impact", function(d, old)
		local by = d.By
		if d.Color and by and by:GetAttribute("Sobre") then d.Color = PALE end
		old(d)
		local tech = d.Color ~= nil
		if not by or not near(d.Pos) or not tech and not by:GetAttribute("Lame") then return end
		local p, sober = read(d.Qi or by:GetAttribute("Souffle"), by, d.High)
		if not p then return end
		local hit, t = p.effetImpact, os.clock()
		local first = t - (lastHit[by] or 0) > 0.3 -- les cibles suivantes du même coup sont secondaires
		lastHit[by] = t
		local root = by:FindFirstChild("HumanoidRootPart")
		local way = root and (d.Pos - root.Position) or V3(0, 0, -1)
		way = V3(way.X, 0, way.Z)
		local cf = CFrame.lookAt(d.Pos, d.Pos + (way.Magnitude > 0.1 and way or V3(0, 0, -1)))
		local a, b = p.couleurPrincipale, p.couleurSecondaire
		if hit.matiere == "pierre" then a, b = STONE, p.couleurSecondaire elseif hit.matiere == "ecorce" then a, b = BARK, p.couleurSecondaire elseif hit.matiere == "ames" then a, b = p.couleurPointe, p.couleurSecondaire elseif hit.matiere == "sang" then b = a end
		spray(hit.matiere, a, b, cf, hit.eclats * (tech and 1 or 0.35) * (first and 1 or 0.5) * (sober and 0.3 or 1), 120, 15, 6)
		if not tech or sober then return end
		if first or not Q.Low then
			local lamp = fxPart({ Size = V3(0.2, 0.2, 0.2), Position = d.Pos, Transparency = 1 })
			local l = make("PointLight", { Color = p.couleurPointe and p.bord and p.couleurPointe or p.couleurSecondaire, Brightness = (first and 4 or 2) * hit.flash, Range = 12 }, lamp)
			TweenService:Create(l, TweenInfo.new(0.2), { Brightness = 0 }):Play()
			Debris:AddItem(lamp, 0.25)
		end
		if not first or not close(d.Pos) then return end
		for i = 1, hit.anneaux do task.delay((i - 1) * 0.08, wave, p, cf, 4 + i * 2, 0.35) end
		if p.brumeBasse then cloud(CF(d.Pos - V3(0, 2, 0)), 5, 9, SMOKE, p.couleurPrincipale, p.couleurSecondaire, 2.4, 2, 0.05, 1, 0.15, 0.5) end
		if hit.secousse > 0.9 and player.Character and (by == player.Character or d.On == player.Character) then fx.shake(hit.secousse * 0.8) end
	end)

	------------------------------------------------------------------
	-- Essai depuis le menu admin : rien que l'image, aucun dégât
	------------------------------------------------------------------
	local show = 0
	function fx.vfxTest(list)
		show += 1
		local mine = show
		task.spawn(function()
			for _, d in ipairs(list) do
				local root = d.Model and d.Model:FindFirstChild("HumanoidRootPart")
				if show ~= mine or not root then return end
				fx.cast({ Qi = d.Qi, High = d.High, Model = d.Model, Name = d.Name, Color = d.Color, Time = 0.6, Hits = 2, Seed = 4242, Full = true })
				task.wait(0.6)
				for i = 1, 2 do
					fx.tech({ Qi = d.Qi, High = d.High, Model = d.Model, CF = root.CFrame, Range = 13, Angle = 110, Color = d.Color, Principle = "Vif", Seed = 4242, Shape = d.Shape, Index = i, Full = true })
					fx.impact({ Qi = d.Qi, High = d.High, By = d.Model, Pos = (root.CFrame * CF(0, 0, -9)).Position, Color = d.Color })
					task.wait(0.35)
				end
				task.wait(1.3)
			end
		end)
	end
	ctx.stats = function() return { Flying = #flying, Made = made, Free = #free, Plates = plates, Clouds = clouds, Folder = folder, Wakes = wakes } end
end
return M

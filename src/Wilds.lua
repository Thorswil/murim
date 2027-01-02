------------------------------------------------------------------
-- La campagne : lieux à découvrir, bords de route, collines et forêts
------------------------------------------------------------------
do
	local P = Config.Plains
	local rgb, V3, CF = Color3.fromRGB, Vector3.new, CFrame.new
	local function rad(x, y, z) return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end
	local Q = { CanCollide = false, CanQuery = false, CastShadow = false }
	local PAL = { Wall = rgb(214, 190, 155), Post = DARK, Tile = rgb(74, 78, 92), Ridge = rgb(52, 46, 48), Trim = rgb(120, 70, 45), Stone = rgb(150, 146, 138), Flag = RED }
	local function cottage(k, x, z, turn, n)
		local tile = ({ rgb(120, 96, 62), rgb(74, 78, 92), rgb(96, 62, 48) })[n % 3 + 1]
		Build.house(k.Model, k.At(x, 0, z, turn), 18 + n % 3 * 2, 13, 8, DARK, n % 2 == 0 and rgb(196, 170, 130) or WHITE, tile)
		local at = k.At(x, 0, z, turn)
		k.put(4, 1.4, 1.6, at * CF(-7, 1.6, -9), WOOD, M.WoodPlanks)
		cylinder(2.2, 1.2, at * CF(12, 1.1, -5), rgb(150, 92, 62), M.Slate, k.Model)
		for i = 0, 3 do cylinder(5, 0.45, at * CF(12.4, 0.6 + math.floor(i / 2) * 0.9, 2 + i % 2 * 1.1) * rad(90, 0, 0) * rad(0, 0, 90), rgb(140, 96, 62), M.Wood, k.Model) end
	end
	local function field(k, x, z, w, d, kind)
		k.box(w, 0.5, d, x, -0.1, z, kind == "Riz" and rgb(110, 150, 140) or rgb(112, 84, 56), kind == "Riz" and M.Glass or M.Ground)
		for i = 0, math.floor(d / 5) - 1 do k.box(w - 3, 1.5, 1, x, 0.3, z - d / 2 + 3 + i * 5, kind == "Riz" and rgb(130, 175, 70) or kind == "Ble" and rgb(214, 180, 86) or rgb(92, 140, 66), M.Grass, 0, Q) end
	end
	local draw = {}
	function draw.Hameau(k, s)
		cylinder(2.4, 2.6, k.At(0, 1.2, 0), STONE, M.Slate, k.Model)
		cylinder(0.2, 2.2, k.At(0, 2.5, 0), rgb(60, 120, 150), M.Glass, k.Model)
		k.pavilion(0, 0, 22, 9)
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2 + 0.4
			cottage(k, math.cos(a) * 52, math.sin(a) * 46, math.deg(math.atan2(math.cos(a), math.sin(a))), i + math.floor(s.X))
		end
		for i = 0, 5 do field(k, -100 + i % 3 * 36, 86 + math.floor(i / 3) * 34, 32, 30, ({ "Ble", "Chou", "Riz" })[i % 3 + 1]) end
		for i = 0, 8 do local a = i * 0.7 k.tree(i % 3 == 0 and "Saule" or "Erable", math.cos(a) * 82, 0, math.sin(a) * 74, 1.2) end
		for i = 0, 5 do k.lantern(-14 + i % 2 * 28, 0, -20 + math.floor(i / 2) * 18) end
	end
	-- Champ de bataille : des centaines de lames et les os d'une bête
	function draw.Bataille(k)
		k.disc(0.3, 92, 0, -0.05, 0, rgb(104, 92, 74), M.Ground)
		for i = 1, 60 do
			local a, r = rng:NextNumber(0, 6.28), 16 + rng:NextNumber(0, 1) ^ 0.6 * 76
			k.sword(k.At(math.cos(a) * r, -0.6, math.sin(a) * r) * rad(rng:NextNumber(-22, 22), rng:NextNumber(0, 180), rng:NextNumber(-22, 22)), rng:NextNumber(5, 9), rgb(120, 112, 104), rgb(70, 44, 36))
		end
		k.sword(k.At(0, -2, 26) * rad(6, 20, -9), 62, rgb(134, 126, 120), rgb(110, 26, 30))
		local BONE = rgb(222, 212, 190)
		for i = 0, 9 do -- colonne et côtes
			local z, s = -52 + i * 7, 1 - math.abs(i - 4) * 0.1
			k.egg(4, 4, 6, k.At(-30, 5 + s * 9, z), BONE, M.Marble)
			for _, q in ipairs({ -1, 1 }) do
				k.put(1.6, 11 * s, 1.8, k.At(-30, 9 + s * 5, z) * CF(q * 7 * s, -1, 0) * rad(0, 0, q * 32), BONE, M.Marble)
				k.put(1.4, 9 * s, 1.6, k.At(-30, 4 * s, z) * CF(q * 8.6 * s, 0, 0) * rad(0, 0, q * -16), BONE, M.Marble)
			end
		end
		k.egg(15, 12, 20, k.At(-30, 9, -70), BONE, M.Marble)
		k.put(10, 5, 15, k.At(-30, 4, -80), BONE, M.Marble)
		for _, q in ipairs({ -1, 1 }) do
			k.egg(4, 4, 3, k.At(-30 + q * 4.6, 10.6, -78.6), DARK, M.Slate, Q)
			k.put(2, 16, 2, k.At(-30 + q * 6, 19, -62) * rad(34, 0, q * -20), BONE, M.Marble)
			for i = 0, 3 do k.put(1, 3.4, 1, k.At(-30 + q * 4, 1.2, -86 + i * 3.4), BONE, M.Marble) end
		end
		for i = 0, 7 do local a = i * 0.8 k.tree("Mort", math.cos(a) * 84, 0, math.sin(a) * 80, 1.6) end
	end
	function draw.Pics(k)
		for i = 1, 24 do
			local a, r = rng:NextNumber(0, 6.28), math.sqrt(rng:NextNumber(0.02, 1)) * 135
			local x, z, h, w = math.cos(a) * r, math.sin(a) * r, rng:NextNumber(60, 190), rng:NextNumber(10, 20)
			k.spike(x, z, h, w, M.Limestone)
			for n = 1, 2 do k.tree("Pin", x + rng:NextNumber(-w, w) * 0.5, h - 1, z + rng:NextNumber(-w, w) * 0.5, 0.9) end
		end
		k.pavilion(0, 0, 0, 14)
	end
	-- L'arbre millénaire : on le voit d'une vallée à l'autre
	function draw.Ginkgo(k)
		local bark = rgb(84, 62, 48)
		k.disc(1.4, 40, 0, -0.4, 0, rgb(186, 158, 74), M.Grass)
		for i = 0, 8 do local a = i / 9 * 6.28 k.beam(V3(math.cos(a) * 24, -1, math.sin(a) * 24), V3(math.cos(a) * 3, 13, math.sin(a) * 3), 4, 4, bark, M.Wood) end
		k.col(58, 8, 0, 0, 0, bark)
		for i = 0, 7 do
			local a = i / 8 * 6.28
			k.beam(V3(0, 38 + i * 3, 0), V3(math.cos(a) * 34, 62 + i * 3, math.sin(a) * 34), 4.4, 4.4, bark, M.Wood)
			k.egg(40, 25, 40, k.At(math.cos(a) * 35, 68 + i * 3, math.sin(a) * 35), rgb(230, 184 + i % 3 * 10, 66), M.Grass, Q)
		end
		k.egg(54, 34, 54, k.At(0, 98, 0), rgb(240, 200, 80), M.Grass, Q)
		for i = 0, 11 do local a = i / 12 * 6.28 k.box(0.4, 5, 0.1, math.cos(a) * 9, 6, math.sin(a) * 9, RED, M.Fabric, math.deg(-a) + 90, Q) k.lantern(math.cos(a) * 44, 0, math.sin(a) * 44) end
		k.pavilion(-62, 0, 10, 12) k.pavilion(62, 0, -14, 12)
	end
	function draw.Ruine(k)
		local S = rgb(142, 138, 124)
		k.box(110, 3, 90, 0, 0, 0, S, M.Cobblestone)
		k.stairs(0, 0, -53, 26, 5, 0.6, 1.6)
		for i = 0, 11 do
			local x, z = -42 + i % 6 * 17, i < 6 and -28 or 28
			local h = 5 + (i * 7 % 5) * 4
			k.col(h, 1.8, x, 3, z, i % 3 == 0 and rgb(120, 50, 42) or S, M.Slate)
			if i % 4 == 1 then cylinder(14, 1.8, k.At(x + 7, 4.8, z + 6, 34), S, M.Slate, k.Model) end
		end
		k.roof(k.At(-24, 9, 20) * rad(0, 0, 21), 46, 30, { Tile = rgb(88, 84, 78) })
		k.box(12, 6, 12, 14, 3, 14, S, M.Slate)
		k.egg(11, 12, 9, k.At(14, 14, 14) * rad(0, 0, 8), rgb(158, 152, 136), M.Rock) -- bouddha sans tête, sa tête au sol
		k.egg(16, 6, 12, k.At(14, 10, 14), rgb(158, 152, 136), M.Rock)
		k.egg(7, 8, 7, k.At(27, 5.6, 3) * rad(30, 40, 60), rgb(158, 152, 136), M.Rock)
		for i = 0, 15 do k.egg(rng:NextNumber(4, 9), 2.4, rng:NextNumber(4, 9), k.At(rng:NextNumber(-54, 54), 3.4, rng:NextNumber(-42, 42)), rgb(92, 124, 70), M.Grass, Q) end
		for i = 0, 9 do local a = i * 0.66 k.tree(i % 2 == 0 and "Pin" or "Mort", math.cos(a) * 74, 0, math.sin(a) * 66, 1.5) end
	end
	function draw.Sources(k)
		for i = 0, 4 do
			local a, r = i * 1.257, 16 + i % 2 * 6
			local x, z = math.cos(a) * 34, math.sin(a) * 30
			k.disc(1.2, r + 2.4, x, 0, z, rgb(150, 142, 130), M.Rock)
			local pool = k.disc(0.4, r, x, 0.95, z, rgb(120, 206, 206), M.Glass)
			if i % 2 == 0 then
				local s = Instance.new("Smoke")
				s.Opacity, s.RiseVelocity, s.Size = 0.1, 3, 6
				s.Parent = pool
			end
			for n = 0, 9 do local b = n * 0.63 k.egg(4, 3, 4, k.At(x + math.cos(b) * (r + 2), 1, z + math.sin(b) * (r + 2)), rgb(130 + n % 3 * 10, 126, 118), M.Rock) end
		end
		k.hall(0, 0, 82, 0, 50, 24, { H = 11, Floors = 2, Sign = "Bains de la Grue" })
		for i = 0, 13 do local a = i * 0.45 k.tree(i % 3 == 0 and "Erable" or i % 3 == 1 and "Bambou" or "Pin", math.cos(a) * 76, 0, math.sin(a) * 66 - 6, 1.3) end
	end
	function draw.Bambous(k)
		for i = 1, 90 do
			local a, r = rng:NextNumber(0, 6.28), math.sqrt(rng:NextNumber(0.06, 1)) * 135
			local x, z = math.cos(a) * r, math.sin(a) * r
			if math.abs(x) > 8 then k.tree("Bambou", x, 0, z, 1.35) end
		end
		k.box(8, 0.3, 270, 0, 0, 0, rgb(150, 136, 110), M.Cobblestone)
		k.pavilion(0, 0, 0, 13)
		for i = -5, 5 do if i ~= 0 then k.lantern(i % 2 == 0 and 7 or -7, 0, i * 24) end end
	end
	-- La stèle où dort une technique secrète
	local function stele(k, s)
		for i, h in ipairs(Config.Havens) do
			if h.Name == s.Name then
				k.put(5, 1.2, 3.4, h.Stele * CF(0, 0.6, 0), STONE, M.Slate)
				k.egg(5, 2.4, 1.8, h.Stele * CF(0, 8.6, 0), rgb(92, 90, 96), M.Slate)
				local m = Build.model(arena, "Stele" .. i, true)
				local slab = part(V3(3.8, 7.6, 1), h.Stele * CF(0, 4.9, 0), rgb(92, 90, 96), M.Slate, { Name = "Table" }, m)
				Build.write(slab, "秘", Enum.NormalId.Front, Color3.fromRGB(230, 190, 110))
				Build.prompt(slab, "Lire", "Stèle ancienne", 2.5, 11)
			end
		end
	end
	local ROCK, WET = rgb(124, 120, 116), rgb(92, 92, 96)
	-- Une paroi, un voile d'eau, un bassin, et une pierre plate juste sous la chute
	function draw.Cascade(k, s)
		k.box(66, 46, 18, 0, -1, 49, ROCK, M.Rock) k.box(40, 14, 14, 0, 45, 51, ROCK, M.Rock)
		for i = 0, 15 do
			local x = -36 + i % 8 * 10.3
			if math.abs(x) > 9 or i > 7 then k.egg(17 + i % 3 * 3, 22 + i % 4 * 5, 13, k.At(x, i < 8 and 8 + i % 3 * 4 or 33 + i % 3 * 5, i < 8 and 40 or 42) * rad(0, 0, i * 13 % 17 - 8), i % 2 == 0 and ROCK or WET, M.Rock) end
		end
		for _, x in ipairs({ -28, -15, 15, 28 }) do k.tree("Pin", x, math.abs(x) > 20 and 44 or 58, 51, 1.1) end
		local BLUE, FOAM = rgb(150, 206, 222), rgb(236, 246, 250)
		k.box(15, 61, 1, 0, 1, 34, BLUE, M.Glass, 0, { CanCollide = false, CanQuery = false, Transparency = 0.35, CastShadow = false }):AddTag("Cascade")
		for i = -2, 2 do k.box(1.1, 60, 0.4, i * 2.9 + (i % 2) * 0.6, 1.4, 33.4, FOAM, M.SmoothPlastic, 0, { CanCollide = false, CanQuery = false, Transparency = 0.45, CastShadow = false }) end
		k.disc(1.4, 25, 0, -0.5, 19, rgb(116, 110, 104), M.Rock) k.disc(0.4, 22.5, 0, 0.75, 19, rgb(86, 156, 176), M.Glass)
		k.disc(0.3, 9, 0, 1, 31, FOAM, M.SmoothPlastic).Transparency = 0.5
		for i = 0, 17 do local a = i / 18 * 6.28 if math.sin(a) > -0.94 then k.egg(5 + i % 3, 3.4, 4.6, k.At(math.cos(a) * 24, 0.8, 19 + math.sin(a) * 24), i % 2 == 0 and ROCK or WET, M.Rock) end end
		k.disc(1.6, 4.6, 0, 0.4, 27, rgb(150, 146, 140), M.Slate)
		for i = 0, 3 do k.disc(1.5, 2, i % 2 * 1.6 - 0.8, 0.2, 1 + i * 5.4, rgb(150, 146, 140), M.Slate) end
		k.pavilion(30, 0, -12, 13)
		for i = 0, 9 do local a = 2.6 + i * 0.42 k.tree(i % 3 == 0 and "Saule" or "Pin", math.cos(a) * 56, 0, math.sin(a) * 52, 1.3) end
		for i = -1, 1, 2 do k.lantern(i * 8, 0, -26) end
		stele(k, s)
	end
	-- Trois rochers en escalier de géant : on grimpe, ou l'on saute
	function draw.Falaise(k, s)
		local function mesa(x, z, h, r)
			k.spike(x, z, h - 4, r)
			k.disc(6, r - 1, x, h - 5.4, z, ROCK, M.Rock) k.disc(0.4, r - 2, x, h + 0.3, z, rgb(120, 150, 92), M.Grass)
		end
		mesa(0, 18, 62, 16) mesa(-32, 0, 20, 9) mesa(-34, 32, 42, 9)
		k.disc(0.5, 5, 0, 62.6, 14, rgb(170, 162, 150), M.Marble) k.disc(0.6, 3.6, 0, 62.6, 14, rgb(226, 178, 92), M.Marble)
		k.tree("Pin", 8, 62.6, 27, 1.5) k.tree("Pin", -34, 42.5, 36, 0.9)
		k.lantern(9, 62.6, 9)
		k.pavilion(28, 0, -20, 12)
		for i = 0, 9 do local a = 3 + i * 0.42 k.tree("Pin", math.cos(a) * 58, 0, math.sin(a) * 52, 1.4) end
		for i = 0, 6 do k.egg(6 + i % 3 * 2, 5, 6, k.At(-46 + i * 15, 1, -8 - i % 2 * 9), i % 2 == 0 and ROCK or WET, M.Rock) end
		stele(k, s)
	end
	-- Un dôme de roche où le Qi a poussé en cristaux
	function draw.Grotte(k, s)
		local gem = s.X > 0 and { rgb(120, 230, 210), rgb(90, 190, 220) } or { rgb(200, 150, 255), rgb(150, 110, 240) }
		k.disc(0.8, 33, 0, -0.1, 8, rgb(104, 98, 98), M.Slate)
		for i = 0, 11 do
			local a = math.rad(i * 30)
			local x, z = math.sin(a) * 30, 8 - math.cos(a) * 30
			if i ~= 0 then
				k.box(17, 23, 7, x, 0, z, ROCK, M.Rock, -i * 30)
				k.egg(20, 24 + i % 3 * 5, 13, k.At(math.sin(a) * 34, 7, 8 - math.cos(a) * 34) * rad(0, -i * 30, i % 2 * 8 - 4), i % 2 == 0 and ROCK or WET, M.Rock)
				if i % 2 == 0 then k.egg(5, 9, 5, k.At(math.sin(a) * 25, 2, 8 - math.cos(a) * 25), WET, M.Slate) end
			end
			k.egg(2, 5 + i % 4 * 2, 2, k.At(math.sin(a * 1.7) * 17, 21, 8 + math.cos(a * 2.3) * 16), WET, M.Slate, Q)
		end
		k.box(17, 9, 7, 0, 14, -22, ROCK, M.Rock) k.disc(7, 34, 0, 22, 8, ROCK, M.Rock) k.egg(60, 22, 58, k.At(0, 27, 8), ROCK, M.Rock) k.egg(48, 14, 44, k.At(2, 34, 10), rgb(104, 128, 72), M.Grass)
		k.disc(0.7, 7, 0, 0.6, 8, rgb(150, 142, 140), M.Marble) k.disc(0.1, 6.2, 0, 1.26, 8, gem[2], M.Neon, 0) k.disc(0.2, 5.7, 0, 1.26, 8, rgb(196, 186, 184), M.Marble)
		for i = 0, 9 do
			local a = i / 10 * 6.28 + 0.3
			local x, z = math.sin(a) * 20, 8 - math.cos(a) * 20
			if math.abs(x) > 6 or z > 0 then
				local c = k.put(1.4, 5 + i % 3 * 2.4, 1.4, k.At(x, 2.4, z) * rad(i * 47 % 30 - 15, i * 40, i * 31 % 30 - 15), i % 2 == 0 and gem[1] or rgb(236, 230, 255), M.Neon, Q)
				if i % 4 == 0 then k.glow(c, gem[2], 30, 0.55) end
			end
		end
		for i = -1, 1, 2 do k.lantern(i * 12, 0, -34) end
		for i = 0, 11 do local a = i * 0.5 + 2.4 k.tree(i % 3 == 0 and "Erable" or "Pin", math.cos(a) * 58, 0, 6 + math.sin(a) * 54, 1.3) end
		stele(k, s)
	end
	-- La cour où l'on forge le corps : mannequins, haltères de pierre, bains d'herbes sous un toit
	function draw.Corps(k, s)
		k.box(92, 0.5, 60, 0, -0.1, -8, rgb(176, 166, 148), M.Cobblestone)
		k.hall(0, 0, 40, 0, 56, 22, { H = 12, Sign = "Corps de Fer", Inside = function() end })
		for i = 0, 7 do Build.dummy(fighters, k.At(8 + i % 4 * 9, 0.4, -16 + math.floor(i / 4) * 14), "Mannequin", false) end
		for i, l in ipairs(Config.Yard.Lifts) do
			local w = Config.Weights[l.Weight]
			local m = Build.model(arena, "Haltere" .. i, true)
			part(V3(9, 0.5, 6), l.CF * CF(0, 0.2, 0), rgb(120, 112, 104), M.Slate, nil, m)
			local bar = part(V3(5.4, 0.45, 0.45), l.CF * CF(0, w.Size / 2 + 0.5, -1.6), DARK, M.Wood, { Name = "Table" }, m)
			for _, q in ipairs({ -1, 1 }) do cylinder(1.1, w.Size / 2, l.CF * CF(q * 2.7, w.Size / 2 + 0.5, -1.6) * rad(0, 0, 90), rgb(134, 128, 120), M.Rock, m) end
			Build.prompt(bar, "Soulever", w.Name, 0, 9)
		end
		for i = 0, 2 do k.rack(k.At(-20 + i * 14, 0.4, 14, 180)) end
		for i = -1, 1, 2 do k.lantern(i * 44, 0, -34) k.tree("Pin", i * 52, 0, 10, 1.4) k.tree("Erable", i * 50, 0, -22, 1.3) end
		for i = 0, 3 do k.box(0.5, 9, 0.5, -45 + i * 30, 0, -39, DARK, M.Wood) k.box(0.2, 5, 2.6, -45 + i * 30, 4, -37.6, RED, M.Fabric, 0, Q) end
	end

	for _, s in ipairs(Config.Spots) do
		draw[s.Kind](Kit.new("Lieu", CF(P.X + s.X, s.Y + 0.2, s.Z) * CFrame.Angles(0, math.rad(s.Turn or 0), 0), PAL), s)
	end

	-- Les cuves d'herbes, dans la cour du corps et aux Sources de la Grue
	for i, at in ipairs(Config.Yard.Baths) do
		local m = Build.model(arena, "Bain" .. i, true)
		cylinder(2.6, 3.4, at * CF(0, 1.3, 0), rgb(116, 78, 50), M.WoodPlanks, m) cylinder(0.3, 3.55, at * CF(0, 2.1, 0), rgb(70, 62, 54), M.Metal, m)
		local water = cylinder(0.2, 3.05, at * CF(0, 2.66, 0), rgb(84, 120, 62), M.Glass, m)
		water.Name = "Table"
		water:AddTag("Encens")
		Build.prompt(water, "Se plonger", "Bain d'herbes", 0, 10)
	end

	-- Bords de route : tous les cent pas, quelque chose à voir
	local side = Kit.new("Bords", CF(0, 0.2, 0), PAL)
	local used = {}
	local function clear(x, z, r)
		local pos = V3(x, 0, z)
		if (pos - P).Magnitude < 318 or not Config.InPlains(x, z) or Config.RoadDistance(x, z) < r + 7 then return false end
		for _, place in ipairs(Config.Places) do if place.X > 1010 and not place.Mount and (pos - V3(place.X, 0, place.Z)).Magnitude < math.max(60, place.R - 15) + r then return false end end
		for _, camp in ipairs(Config.Camps) do if (pos - V3(camp.X, 0, camp.Z)).Magnitude < 42 + r then return false end end
		for _, relay in ipairs(Config.Relays) do if (pos - V3(relay.X, 0, relay.Z)).Magnitude < 22 + r then return false end end
		for _, u in ipairs(used) do if (pos - u[1]).Magnitude < u[2] + r then return false end end
		return true
	end
	-- Sol d'un point ; rien si c'est de l'eau, de la glace ou une pente trop raide pour y poser r studs de décor
	local function soil(x, z, r, steep)
		local lx = x - P.X
		local h, stuff = Relief.at(lx, z)
		if h < 1.5 or stuff == "Glace" then return end
		local low, high = h, h
		for _, o in ipairs({ { r, 0 }, { -r, 0 }, { 0, r }, { 0, -r } }) do
			local q = Relief.at(lx + o[1], z + o[2])
			low, high = math.min(low, q), math.max(high, q)
		end
		if high - low > steep then return end
		return (low + h) / 2
	end
	local stops = {
		{ 9, function(k, at) -- autel
			k.put(7, 1.4, 6, at * CF(0, 0.7, 0), STONE, M.Slate)
			k.put(5, 4.6, 3.6, at * CF(0, 3.7, 0.6), RED, M.Wood)
			k.egg(1.8, 2.6, 1.6, at * CF(0, 3.2, -1.6), rgb(216, 170, 70), M.Metal)
			k.roof(at * CF(0, 6.6, 0.4), 9, 8)
			for i = -1, 1 do k.put(0.16, 1.4, 0.16, at * CF(i * 0.6, 2.1, -2.5), rgb(220, 120, 70), M.Neon, Q) end
		end },
		{ 15, function(k, at) -- échoppe de thé
			k.put(16, 0.6, 12, at * CF(0, 0.3, 0), WOOD, M.WoodPlanks)
			for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do cylinder(8, 0.4, at * CF(a * 7, 4.4, b * 5), DARK, M.Wood, k.Model) end end
			k.roof(at * CF(0, 9, 0), 20, 16, { Tile = rgb(150, 122, 78) })
			k.put(10, 2.6, 2, at * CF(0, 1.9, 3), WOOD, M.WoodPlanks)
			for i = -1, 1 do k.put(3, 1.8, 3, at * CF(i * 5, 1.5, -2.4), WOOD, M.Wood) k.egg(1, 1, 1, at * CF(i * 5, 2.9, -2.4), rgb(150, 190, 180)) end
			local flag = k.put(0.2, 4.4, 2.8, at * CF(9.6, 6, -4), RED, M.Fabric, Q)
			Build.write(flag, "茶", Enum.NormalId.Left, C.Gold) Build.write(flag, "茶", Enum.NormalId.Right, C.Gold)
		end },
		{ 20, function(k, at, n) -- ferme
			Build.house(k.Model, at, 18, 13, 8, DARK, rgb(196, 170, 130), rgb(130, 104, 66))
			for i = 0, 2 do cylinder(4.4, 2.4, at * CF(-14, 2.2, -5 + i * 6), rgb(214, 178, 96), M.Grass, k.Model) end
			for i = 0, 3 do k.put(7, 0.4, 0.4, at * CF(-9 + i * 7, 2, -13), WOOD, M.Wood) k.put(0.6, 3, 0.6, at * CF(-12 + i * 7, 1.5, -13), WOOD, M.Wood) end
		end },
		{ 9, function(k, at) -- tour de guet
			for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do cylinder(26, 0.6, at * CF(a * 4.4, 13, b * 4.4) * rad(b * 3, 0, a * -3), DARK, M.Wood, k.Model) end end
			k.put(11, 0.7, 11, at * CF(0, 22, 0), WOOD, M.WoodPlanks)
			for i = 0, 3 do k.put(11, 2, 0.4, at * CFrame.Angles(0, i * math.pi / 2, 0) * CF(0, 23.6, 5.3), RED, M.Wood) end
			k.spire(at * CF(0, 29, 0), 14)
			for i = 0, 3 do cylinder(5.8, 0.3, at * CFrame.Angles(0, i * math.pi / 2, 0) * CF(0, 26, 4.6) * rad(0, 0, 0), DARK, M.Wood, k.Model) end
		end },
		{ 12, function(k, at) -- charrette renversée
			k.put(9, 0.6, 5, at * CF(0, 2.6, 0) * rad(0, 0, 24), WOOD, M.WoodPlanks)
			for _, b in ipairs({ -1, 1 }) do cylinder(0.6, 2.4, at * CF(-2, 2, b * 3.2) * rad(0, 90, 0), DARK, M.Wood, k.Model) end
			for i = 0, 4 do k.put(2.4, 2.4, 2.4, at * CF(5 + i % 3 * 2.8, 1.2, -3 + i * 1.7) * rad(0, i * 30, 0), i % 2 == 0 and WOOD or rgb(196, 160, 96), M.WoodPlanks) end
		end },
		{ 11, function(k, at) -- tombes
			for i = 0, 4 do
				local g = at * CF(-8 + i * 4, 0, i % 2 * 3)
				k.egg(3.4, 2, 5, g * CF(0, 0.3, 2.6), rgb(108, 118, 74), M.Grass)
				k.put(1.8, 3.4 + i % 2, 0.5, g * CF(0, 1.6, 0) * rad(0, 0, (i - 2) * 3), STONE, M.Slate)
			end
		end },
		{ 14, function(k, at) -- lac aux nénuphars
			cylinder(0.5, 13, at * CF(0, 0.05, 0), rgb(186, 172, 134), M.Sand, k.Model)
			cylinder(0.5, 11.6, at * CF(0, 0.15, 0), rgb(82, 146, 168), M.Glass, k.Model)
			for i = 0, 6 do cylinder(0.2, 1.3, at * CF(math.cos(i * 2.4) * (3 + i), 0.5, math.sin(i * 2.4) * (3 + i)), rgb(84, 140, 80), M.Grass, k.Model).CanCollide = false end
		end },
		{ 8, function(k, at) k.lantern(0, -50, 0) end },
	}
	stops[8] = { 7, function(k, at) -- stèle
		k.put(5, 1.2, 4, at * CF(0, 0.6, 0), STONE, M.Slate)
		k.put(3.4, 7, 1, at * CF(0, 4.6, 0), rgb(120, 116, 110), M.Slate)
		k.egg(4, 2, 1.6, at * CF(0, 8.4, 0), rgb(120, 116, 110), M.Slate)
	end }
	-- Chaque région a ses arbres : désert nu, sapins au nord, bambous et saules au sud, arbres morts près du culte
	local function kindAt(x, z, n)
		if (x + 500) ^ 2 + (z - 3080) ^ 2 < 900 ^ 2 or (x + 1950) ^ 2 + (z - 2900) ^ 2 < 640 ^ 2 or x < -1700 and z < -1130 then return "Mort" end
		if z < -1200 or x < -2250 then return "Pin" end
		if z > 1700 then return n % 3 == 0 and "Bambou" or "Saule" end
		if x < -1400 and z > 200 then return n % 3 == 0 and "Pin" or "Bambou" end
		if (x + 920) ^ 2 + (z + 70) ^ 2 < 620 ^ 2 then return n % 3 == 0 and "Pin" or "Prunier" end
		return ({ "Erable", "Pin", "Saule", "Pin", "Prunier" })[n % 5 + 1]
	end
	local turn = 0
	-- Rien ne se dresse devant une grande porte : elle se voit de loin
	local function gateNear(pos)
		for _, d in ipairs(Config.Domains) do
			local g = Config.DomainPoint(d, 0, 0, -d.Front)
			if (pos.X - g.X) ^ 2 + (pos.Z - g.Z) ^ 2 < 130 ^ 2 then return true end
		end
		return false
	end
	for _, road in ipairs(Config.Roads) do
		for i = 2, #road - 1 do
			local a, b = V3(road[i][1], 0, road[i][2]), V3(road[i + 1][1], 0, road[i + 1][2])
			if a.X > 1010 then
				local dir, len = (b - a).Unit, (b - a).Magnitude
				local across = V3(-dir.Z, 0, dir.X)
				for step = 40, len - 10, 58 do
					turn += 1
					local s = turn % 2 == 0 and 1 or -1
					local stop = stops[turn * 5 % #stops + 1]
					local pos = a + dir * step + across * s * (road[1] / 2 + stop[1] + 6)
					local y = not gateNear(pos) and clear(pos.X, pos.Z, stop[1]) and soil(pos.X, pos.Z, stop[1] * 0.8, 2.6)
					if y then
						table.insert(used, { pos, stop[1] })
						-- La façade regarde le chemin
						stop[2](side, CFrame.lookAt(pos + V3(0, y + 0.1, 0), pos + V3(0, y + 0.1, 0) - across * s), turn)
					end
					local tree = a + dir * (step + 20) - across * s * (road[1] / 2 + 9)
					local ty = not gateNear(tree) and clear(tree.X, tree.Z, 2) and soil(tree.X, tree.Z, 3, 5)
					if ty then side.tree(kindAt(tree.X - P.X, tree.Z, turn), tree.X, ty - 0.4, tree.Z, 1.25) end
				end
			end
		end
	end

	-- Bois : chaque région a ses arbres
	local wild = Kit.new("Bois", CF(0, 0, 0), PAL)
	local B = Config.Bounds
	for _ = 1, 430 do
		local cx, cz = P.X + rng:NextNumber(B.X0 + 200, B.X1 - 100), rng:NextNumber(B.Z0 + 200, B.Z1 - 500)
		local bare = cx - P.X < -1700 and cz < -1130
		for i = 1, bare and 2 or 6 do
			local x, z = cx + rng:NextNumber(-46, 46), cz + rng:NextNumber(-46, 46)
			local y = clear(x, z, 5) and soil(x, z, 3, 6.5)
			if y and y < 230 then
				local pos = V3(x, y, z)
				local m = plant("Nature", pos)
				if i == 6 then
					local s = rng:NextNumber(5, 12)
					part(V3(s * 1.4, s, s), CF(pos + V3(0, s * 0.25, 0)) * rad(rng:NextNumber(-20, 20), rng:NextNumber(0, 180), 0), rgb(132, 126, 118), M.Rock, nil, m)
				else
					wild.into(m)
					wild.tree(kindAt(x - P.X, z, i), x, y - 0.6, z, rng:NextNumber(1, 1.9))
				end
			end
		end
	end
	wild.into(nil)
	-- Du bois à ramasser : au bord des chemins, et près du registre de chaque secte
	local function pile(x, z)
		local y = clear(x, z, 3) and soil(x, z, 3, 2.4)
		if not y then return false end
		local at = V3(x, y, z)
		table.insert(used, { at, 5 })
		Build.node(nodes, "Bois", CF(at) * rad(0, rng:NextNumber(0, 180), 0), rng, "Tas de bois", true)
		return true
	end
	for _, relay in ipairs(Config.Relays) do
		if relay.X > 1010 and not relay.Hidden then
			local n = 0
			for k = 0, 71 do
				local a, r = k * 2.4, 32 + k * 1.1
				if n < 4 and pile(relay.X + math.cos(a) * r, relay.Z + math.sin(a) * r) then n += 1 end
			end
		end
	end
	for _, road in ipairs(Config.Roads) do
		for i = 2, #road - 1 do
			local a, b = V3(road[i][1], 0, road[i][2]), V3(road[i + 1][1], 0, road[i + 1][2])
			if a.X > 1010 then
				local dir, len = (b - a).Unit, (b - a).Magnitude
				for step = 70, len - 20, 190 do
					local s = step % 380 < 190 and 1 or -1
					for try = 0, 4 do
						local at = a + dir * (step + try * 9) + V3(-dir.Z, 0, dir.X) * s * (road[1] / 2 + 13)
						if pile(at.X, at.Z) then break end
					end
				end
			end
		end
	end
end

@@KIT@@
------------------------------------------------------------------
-- Les vingt-trois domaines du murim
------------------------------------------------------------------
do
	local rgb, V3, CF = Color3.fromRGB, Vector3.new, CFrame.new
	local function rad(x, y, z) return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end
	local Q = { CanCollide = false, CanQuery = false, CastShadow = false }
	local build = {}
	-- Place des duels : disque, bord, et la borne où l'on lance le défi
	local function duel(k, d, color, edge)
		local a = d.Arena
		k.disc(0.5, 30, a.X, a.Y - 0.42, a.Z, edge, M.Slate)
		k.disc(0.5, 27, a.X, a.Y - 0.34, a.Z, color, M.Marble)
		k.disc(0.5, 9, a.X, a.Y - 0.3, a.Z, edge, M.Marble)
		k.disc(0.5, 7.6, a.X, a.Y - 0.26, a.Z, color, M.Marble)
		for i = 0, 7 do
			local t = i / 8 * math.pi * 2 + math.pi / 8
			k.lantern(a.X + math.cos(t) * 32, a.Y, a.Z + math.sin(t) * 32)
		end
		-- La stèle du défi, à côté de l'estrade
		local stone = Build.model(arena, "Defi" .. d.Id, true)
		local at = k.At(a.X + 24, a.Y, a.Z - 26)
		part(V3(5, 1.2, 3), at * CF(0, 0.6, 0), DARK, M.Slate, nil, stone)
		local slab = part(V3(4, 8, 1.2), at * CF(0, 5, 0), k.Pal.Stone, M.Slate, { Name = "Table" }, stone)
		Build.write(slab, d.Glyph, Enum.NormalId.Front, C.Gold, k.Seal)
		Build.write(slab, d.Glyph, Enum.NormalId.Back, C.Gold, k.Seal)
		Build.prompt(slab, "Défier", d.Name, 0.4, 14)
	end

@@DOMAINES2@@
	--------------------------------------------------------------
	-- Peng : forteresse de pierre et sabres géants
	--------------------------------------------------------------
	function build.Peng(k, d)
		local IRON, FLAG = rgb(150, 152, 160), rgb(170, 44, 36)
		k.box(364, 0.6, 440, 0, 0, 0, rgb(132, 120, 106), M.Cobblestone)
		local function rampart(x1, z1, x2, z2)
			local a, b = V3(x1, 0.6, z1), V3(x2, 0.6, z2)
			k.beam(a + V3(0, 14, 0), b + V3(0, 14, 0), 14, 28, rgb(126, 116, 106), M.Brick)
			k.beam(a + V3(0, 2.4, 0), b + V3(0, 2.4, 0), 17, 4.8, rgb(96, 88, 82), M.Rock)
			k.beam(a + V3(0, 28.2, 0), b + V3(0, 28.2, 0), 16, 1.2, rgb(150, 138, 124), M.Slate)
			local len = (b - a).Magnitude
			local side = (b - a).Unit
			for i = 0, math.floor(len / 9) do
				local p = a:Lerp(b, i / math.floor(len / 9))
				for _, o in ipairs({ -6.4, 6.4 }) do k.box(4, 3.6, 4, p.X - side.Z * o, 29, p.Z + side.X * o, rgb(126, 116, 106), M.Brick) end
			end
		end
		for _, s in ipairs({ -1, 1 }) do
			rampart(s * 48, -214, s * 176, -214)
			rampart(s * 176, -214, s * 176, 214)
			for _, z in ipairs({ -214, 0, 214 }) do
				k.box(34, 42, 34, s * 176, 0.6, z, rgb(116, 106, 98), M.Brick)
				k.box(39, 2, 39, s * 176, 42.6, z, rgb(150, 138, 124), M.Slate)
				for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do k.col(9, 1, s * 176 + a * 14, 44.6, z + b * 14, DARK) end end
				k.roof(k.At(s * 176, 54, z), 42, 42, { Skirt = 0.3 })
				k.brazier(s * 176, 44.6, z, nil, 2)
			end
			-- Un grand sabre planté de chaque côté de la porte : il l'encadre sans la cacher
			local saber = k.At(s * 43, 0.6, -230) * rad(0, 0, s * -9)
			k.put(6.4, 50, 1.6, saber * CF(0, 25, 0), IRON, M.Metal)
			k.put(2.8, 48, 2, saber * CF(s * 3.1, 26, 0), rgb(208, 210, 218), M.Metal, Q)
			k.put(9, 1.8, 9, saber * CF(0, 50, 0), C.Gold, M.Metal)
			k.put(2.6, 13, 2.6, saber * CF(0, 57, 0), FLAG, M.Fabric)
			k.ring(saber * CF(0, 65, 0), 2.6, 0.8, C.Gold, M.Metal, 12)
			k.hall(s * 126, 0.6, -110, s * 90, 78, 34, { H = 14, Floors = 1, Base = 3, Sign = s < 0 and "Grande forge" or "Salle des banquets", Inside = s < 0 and function(cf, w)
				for i = -1, 1 do
					local p = cf * CF(i * w * 0.28, 0, 8)
					k.put(9, 6, 7, p * CF(0, 3, 0), rgb(96, 86, 80), M.Brick)
					local e = k.put(6, 2.4, 0.8, p * CF(0, 3, -3.4), rgb(255, 120, 50), M.Neon, Q)
					k.glow(e, rgb(255, 150, 90), 22, 0.8)
					k.put(4, 1.4, 1.8, p * CF(0, 3, -9), IRON, M.Metal)
					k.put(2, 2.4, 1.4, p * CF(0, 1.2, -9), DARK, M.Wood)
				end
			end or nil })
			k.hall(s * 126, 0.6, 72, s * 90, 78, 34, { H = 14, Floors = 2, Base = 3, Sign = s < 0 and "Caserne" or "Salle des sabres" })
			for i = 0, 4 do k.banner(s * 42, 0.6, -190 + i * 40, 26, "刀", FLAG, s < 0 and 180 or 0) end
			-- Rochers et haltères de pierre pour l'entraînement
			for i = 0, 4 do
				local at = k.At(s * (62 + i % 2 * 12), 0.6, -4 + i * 12)
				k.put(6, 0.8, 0.8, at * CF(0, 2.4 + i * 0.2, 0), DARK, M.Wood)
				for _, q in ipairs({ -1, 1 }) do cylinder(1.8, 2 + i * 0.24, at * CF(q * 3.6, 2.4 + i * 0.2, 0), k.Pal.Stone, M.Rock, k.Model) end
			end
		end
		k.gate(0, 0.6, -214, 0, 24, 32, "Peng", 2)
		duel(k, d, rgb(166, 150, 130), rgb(110, 40, 34))
		-- Le donjon
		k.terrace(-72, 72, 60, 176, 0.6, 21, rgb(112, 102, 94), M.Brick)
		k.stairs(0, 0.6, 9, 36, 34, 0.6, 1.5)
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 8 do k.box(5, 4, 4, s * (22 + i * 6), 21, 61.5, rgb(126, 116, 106), M.Brick) end
			k.brazier(s * 24, 21, 70, nil, 2)
		end
		k.hall(0, 21, 124, 0, 104, 56, { H = 22, Floors = 3, Base = 4, Top = true, Sign = "Donjon du Tigre", Inside = function(cf, w, dd)
			k.put(32, 1.8, 12, cf * CF(0, 0.9, dd * 0.32), k.Pal.Stone, M.Slate)
			k.put(8, 3, 5, cf * CF(0, 3.2, dd * 0.33), DARK, M.Wood)
			k.put(9, 9, 1, cf * CF(0, 8, dd * 0.38), rgb(190, 130, 60), M.Fabric)
			for i = -2, 2 do if i ~= 0 then k.put(1.6, 14, 0.5, cf * CF(i * 9, 9, dd * 0.46) * rad(0, 0, i * 8), IRON, M.Metal) end end
			for _, s in ipairs({ -1, 1 }) do k.put(6, 2.6, dd * 0.5, cf * CF(s * w * 0.2, 1.3, -4), WOOD, M.WoodPlanks) end
		end })
		k.mount(-240, 150, 120, 70, M.Rock) k.mount(245, 120, 130, 74, M.Rock) k.mount(0, 290, 190, 110, M.Rock, M.Snow)
	end

	--------------------------------------------------------------
	-- Zhuge : un lac, huit portes et une sphère des étoiles
	--------------------------------------------------------------
	function build.Zhuge(k, d)
		local WATER, VIOLET, BRASS = rgb(74, 128, 156), rgb(130, 90, 170), rgb(196, 156, 74)
		k.disc(0.5, 262, 0, -0.1, 10, rgb(196, 184, 148), M.Sand)
		k.disc(0.5, 252, 0, 0.15, 10, WATER, M.Glass).Reflectance = 0.18
		k.arch(0, 0.4, -248, 0, 20, 24, "諸葛")
		local function deck(x1, z1, x2, z2, w)
			k.beam(V3(x1, 2.5, z1), V3(x2, 2.5, z2), w, 1, rgb(140, 96, 66), M.WoodPlanks)
			local a, b = V3(x1, 3, z1), V3(x2, 3, z2)
			local side = (b - a).Unit
			a, b = a + side * w * 0.62, b - side * w * 0.62 -- les rambardes s'arrêtent avant le coude, pour laisser passer
			local len = (b - a).Magnitude
			for _, o in ipairs({ -w / 2, w / 2 }) do
				local off = V3(-side.Z * o, 0, side.X * o)
				k.beam(a + off + V3(0, 2.6, 0), b + off + V3(0, 2.6, 0), 0.4, 0.4, VIOLET, M.Wood)
				for i = 0, math.floor(len / 9) do local p = a:Lerp(b, i / math.max(1, math.floor(len / 9))) + off k.box(0.6, 5.4, 0.6, p.X, 0.4, p.Z, DARK, M.Wood, 0, { CastShadow = false }) end
			end
		end
		-- Pont en zigzag : les mauvais esprits ne tournent pas
		k.stairs(0, 0, -246, 14, 5, 0.6, 1.4)
		k.box(16, 3, 10, 0, 0, -234, k.Pal.Stone, M.Slate)
		deck(0, -230, 26, -206, 12) deck(26, -206, -26, -176, 12) deck(-26, -176, 0, -121, 12)
		-- Île des duels et anneau des huit portes
		k.disc(3, 40, 0, 0, d.Arena.Z, k.Pal.Stone, M.Rock)
		duel(k, d, rgb(212, 206, 222), VIOLET)
		k.disc(3, 66, 0, 0, 46, k.Pal.Stone, M.Rock)
		k.disc(0.3, 64, 0, 2.8, 46, rgb(196, 190, 204), M.Cobblestone)
		deck(0, -46, 0, -18, 16)
		local names = { "休", "生", "傷", "杜", "景", "死", "驚", "開" }
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2 + math.pi / 8
			local x, z = math.sin(a) * 158, 46 + math.cos(a) * 140
			if z > -60 then
				k.disc(3, 27, x, 0, z, k.Pal.Stone, M.Rock)
				k.disc(0.3, 25.6, x, 2.8, z, rgb(110, 146, 92), M.Grass)
				local face = math.deg(math.atan2(-(0 - x), -(46 - z)))
				if i % 2 == 0 then k.pagoda(x, 3, z, 13, 3 + i % 3, face) else k.hall(x, 3, z, face, 26, 18, { H = 11, Floors = 2, Base = 1.6, Lamp = rgb(190, 140, 255) }) end
				local ux, uz = -x / math.sqrt(x * x + (46 - z) ^ 2), (46 - z) / math.sqrt(x * x + (46 - z) ^ 2)
				deck(x + ux * 24, z + uz * 24, -ux * 62, 46 - uz * 62, 9)
				local gx, gz = x + ux * 30, z + uz * 30
				k.arch(gx, 3, gz, face, 9, 15, names[i + 1])
				for n = 0, 1 do k.tree(n == 0 and "Saule" or "Pin", x + math.cos(a + n * 2 + 1) * 20, 3, z + math.sin(a + n * 2 + 1) * 20, 1.1) end
			end
		end
		-- Stèles du labyrinthe : elles portent les huit signes
		for i = 0, 15 do
			local a = i / 16 * math.pi * 2 + 0.2
			if math.abs(math.cos(a)) < 0.93 or math.sin(a) > 0 then
				local at = k.At(math.cos(a) * 54, 3, 46 + math.sin(a) * 54, -math.deg(a) + 90)
				local slab = k.put(6, 13, 1.6, at * CF(0, 6.5, 0), rgb(110, 104, 124), M.Slate)
				Build.write(slab, names[i % 8 + 1], Enum.NormalId.Front, rgb(210, 170, 255))
				Build.write(slab, names[i % 8 + 1], Enum.NormalId.Back, rgb(210, 170, 255))
			end
		end
		-- La tour des huit portes, puis la sphère des étoiles à son sommet
		local top = k.hall(0, 3, 50, 0, 58, 44, { H = 18, Floors = 4, Taper = 0.86, Rooms = { "Dortoir" }, Base = 3, Lamp = rgb(190, 140, 255), Top = true, Sign = "Tour des Huit Portes", Inside = function(cf, w, dd)
			k.put(20, 1, 14, cf * CF(0, 2.8, 2), DARK, M.Wood) -- table de guerre
			for i = 0, 15 do k.put(1.1, rng:NextNumber(0.4, 2), 1.1, cf * CF(rng:NextNumber(-9, 9), 3.8, 2 + rng:NextNumber(-6, 6)), i % 2 == 0 and VIOLET or RED, M.Wood, Q) end
			for _, s in ipairs({ -1, 1 }) do k.put(1, 2.4, 12, cf * CF(s * 8, 1.2, 2), DARK, M.Wood) k.put(12, 10, 0.3, cf * CF(s * 16, 7, dd * 0.47), rgb(236, 222, 186), M.Fabric, Q) end
		end })
		local star = k.At(0, 3 + top + 42, 50)
		k.put(3, 26, 3, star * CF(0, -26, 0), BRASS, M.Metal)
		k.ring(star, 20, 1.6, BRASS, M.Metal, 32)
		k.ring(star * rad(0, 90, 0), 18, 1.3, BRASS, M.Metal, 30)
		k.ring(star * rad(66, 0, 20), 22.4, 1.1, rgb(214, 180, 255), M.Neon, 34)
		k.egg(9, 9, 9, star, rgb(200, 160, 255), M.Neon, Q)
		for i = 0, 9 do k.egg(2, 2, 2, star * rad(i * 47, i * 73, 0) * CF(0, 0, 15), rgb(255, 236, 190), M.Neon, Q) end
		-- Lotus
		for i = 1, 46 do
			local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(74, 240)
			local x, z = math.sin(a) * r, 10 + math.cos(a) * r
			k.disc(0.2, rng:NextNumber(2, 4), x, 0.6, z, rgb(84, 140, 80), M.Grass).CanCollide = false
			if i % 3 == 0 then k.egg(2.2, 1.8, 2.2, k.At(x, 1.5, z), rgb(240, 170, 205), M.SmoothPlastic, Q) end
		end
	end

	--------------------------------------------------------------
	-- Murong : palais sur l'eau et miroir de lune
	--------------------------------------------------------------
	function build.Murong(k, d)
		local WATER, TEAL = rgb(84, 156, 176), rgb(70, 160, 170)
		k.disc(0.5, 262, 0, -0.1, 10, rgb(190, 186, 160), M.Sand)
		k.disc(0.5, 252, 0, 0.15, 10, WATER, M.Glass).Reflectance = 0.3
		-- Pont en arc
		k.box(24, 1.4, 18, 0, 0, -238, k.Pal.Stone, M.Slate)
		local function moonBridge(z1, z2, w, rise)
			local n, last = 14, nil
			for i = 0, n do
				local t = i / n
				local p = V3(0, 1.2 + math.sin(t * math.pi) * rise + t * 1.4, z1 + (z2 - z1) * t)
				if last then
					k.beam(last, p, w, 1.2, rgb(214, 210, 200), M.Marble)
					for _, s in ipairs({ -1, 1 }) do
						local o = V3(s * w / 2, 2.8, 0)
						k.beam(last + o, p + o, 0.8, 0.8, TEAL, M.Wood)
						k.box(0.8, 3, 0.8, s * w / 2, p.Y, p.Z, WHITE, M.Marble, 0, { CastShadow = false })
					end
				end
				last = p
			end
		end
		k.arch(0, 1.2, -236, 0, 18, 24, "慕容")
		moonBridge(-230, -118, 15, 12)
		k.disc(3, 50, 0, 0, d.Arena.Z, k.Pal.Stone, M.Rock)
		duel(k, d, rgb(226, 236, 236), TEAL)
		moonBridge(-24, 8, 18, 3)
		-- La grande île et la résidence
		k.box(236, 3, 170, 0, 0, 92, k.Pal.Stone:Lerp(DARK, 0.1), M.Rock)
		k.box(232, 0.3, 166, 0, 2.8, 92, rgb(198, 200, 192), M.Cobblestone)
		k.hall(0, 3, 96, 0, 104, 48, { H = 20, Floors = 3, Base = 4, Lamp = rgb(150, 230, 230), Top = true, Sign = "Palais du Miroir", Inside = function(cf, w, dd)
			k.put(30, 1.6, 11, cf * CF(0, 0.8, dd * 0.32), WHITE, M.Marble)
			k.put(6, 2, 4, cf * CF(0, 2.6, dd * 0.33), DARK, M.Wood)
			k.ring(cf * CF(0, 9, dd * 0.44), 6.4, 0.9, C.Gold, M.Metal, 24)
			cylinder(0.4, 6, cf * CF(0, 9, dd * 0.45) * rad(0, 90, 0), rgb(214, 240, 244), M.Glass, k.Model).Reflectance = 0.6
		end })
		for _, s in ipairs({ -1, 1 }) do
			k.hall(s * 90, 3, 44, s * 90, 50, 26, { H = 12, Floors = 1, Lamp = rgb(150, 230, 230), Sign = s < 0 and "Maison des enfants" or "Salle des reflets", Inside = s < 0 and function(cf, w)
				for i = -1, 1 do -- la chambre où l'on a grandi
					k.put(5, 1.6, 8, cf * CF(i * w * 0.28, 0.8, 7), WOOD, M.WoodPlanks)
					k.put(4.6, 0.5, 6, cf * CF(i * w * 0.28, 1.8, 6.6), i == 0 and TEAL or rgb(196, 90, 90), M.Fabric)
				end
				k.put(6, 1.6, 4, cf * CF(-6, 0.8, -4), DARK, M.Wood)
				k.put(0.4, 4, 0.7, cf * CF(-6, 1.9, -4) * rad(90, 40, 0), WOOD, M.Wood, Q) -- épée d'enfant
			end or nil })
			k.hall(s * 88, 3, 134, s * 90, 58, 28, { H = 12, Floors = 2, Lamp = rgb(150, 230, 230) })
			-- Pavillons sur pilotis
			for i, q in ipairs({ { 132, -40 }, { 168, 30 }, { 150, 150 } }) do
				k.disc(3, 13, s * q[1], 0, q[2], k.Pal.Stone, M.Rock)
				k.pavilion(s * q[1], 3, q[2], 14, i * 20)
			end
			k.beam(V3(s * 118, 2.6, 40), V3(s * 156, 2.6, 31), 7, 0.8, WOOD, M.WoodPlanks)
			k.beam(V3(s * 118, 2.6, 140), V3(s * 139, 2.6, 147), 7, 0.8, WOOD, M.WoodPlanks)
			k.beam(V3(s * 47, 2.6, -62), V3(s * 121, 2.6, -43), 7, 0.8, WOOD, M.WoodPlanks)
			for i = 0, 4 do k.tree("Saule", s * (34 + i * 17), 3, 16 + i % 2 * 5, 1.5) end
			for i = 0, 7 do
				local a = s * (0.5 + i * 0.32)
				k.tree(i % 3 == 0 and "Pin" or "Saule", math.sin(a) * 268, 0, 10 - math.cos(a) * 268, 1.7)
			end
			for i = 0, 3 do k.lantern(s * 22, 3, 14 + i * 12) end
		end
		-- Le Miroir de lune, debout sur l'eau derrière le palais
		k.box(40, 5, 14, 0, 0, 214, k.Pal.Stone, M.Slate)
		k.ring(k.At(0, 64, 214), 58, 7, rgb(212, 226, 228), M.Marble, 44)
		k.ring(k.At(0, 64, 210), 54, 1.6, rgb(150, 236, 240), M.Neon, 44)
		k.ring(k.At(0, 64, 210), 62, 1.6, C.Gold, M.Metal, 44)
		for i = 1, 40 do
			local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(150, 244)
			k.disc(0.2, rng:NextNumber(2, 4), math.sin(a) * r, 0.6, 10 + math.cos(a) * r, rgb(84, 150, 96), M.Grass).CanCollide = false
		end
	end

@@AILES@@@@HUA@@@@SHAOLIN@@@@WUDANG@@@@TANG@@@@NAMGUNG@@@@CULTE@@@@HAO@@	local PAL = {
		Wudang = { Wall = rgb(226, 232, 228), Post = rgb(40, 56, 64), Tile = rgb(44, 98, 104), Ridge = rgb(28, 44, 52), Trim = rgb(80, 150, 150), Stone = rgb(150, 154, 152), Flag = rgb(60, 120, 130), Rug = rgb(40, 80, 90) },
		Kunlun = { Wall = rgb(236, 242, 248), Post = rgb(58, 84, 120), Tile = rgb(110, 150, 190), Ridge = rgb(66, 96, 136), Trim = rgb(180, 212, 236), Stone = rgb(196, 206, 218), Flag = rgb(110, 160, 210), Rug = rgb(90, 130, 180) },
		Emei = { Wall = rgb(250, 240, 234), Post = rgb(150, 70, 84), Tile = rgb(206, 160, 70), Ridge = rgb(140, 90, 40), Trim = rgb(220, 130, 150), Stone = rgb(206, 198, 188), Flag = rgb(230, 150, 175), Rug = rgb(190, 90, 120) },
		Kongtong = { Wall = rgb(206, 164, 120), Post = rgb(96, 52, 36), Tile = rgb(140, 70, 48), Ridge = rgb(80, 40, 32), Trim = rgb(196, 120, 60), Stone = rgb(158, 110, 78), Flag = rgb(170, 90, 60), Rug = rgb(140, 60, 40) },
		Qingcheng = { Wall = rgb(190, 176, 146), Post = rgb(66, 56, 44), Tile = rgb(62, 92, 72), Ridge = rgb(40, 56, 46), Trim = rgb(110, 150, 110), Stone = rgb(134, 138, 128), Flag = rgb(90, 150, 110), Rug = rgb(70, 110, 80) },
		Zhongnan = { Wall = rgb(228, 230, 236), Post = rgb(56, 66, 96), Tile = rgb(84, 96, 126), Ridge = rgb(48, 56, 80), Trim = rgb(130, 146, 190), Stone = rgb(156, 160, 170), Flag = rgb(90, 106, 156), Rug = rgb(60, 74, 112) },
		Mendiants = { Wall = rgb(168, 142, 106), Post = rgb(92, 70, 50), Tile = rgb(110, 96, 82), Ridge = rgb(74, 62, 52), Trim = rgb(140, 96, 60), Stone = rgb(130, 122, 110), Flag = rgb(150, 120, 70), Rug = rgb(130, 80, 50) },
		ForetVerte = { Wall = rgb(134, 98, 64), Post = rgb(76, 52, 38), Tile = rgb(86, 74, 50), Ridge = rgb(58, 44, 34), Trim = rgb(90, 120, 60), Stone = rgb(120, 112, 98), Flag = rgb(70, 110, 56), Rug = rgb(100, 60, 40) },
		CoursDeau = { Wall = rgb(214, 200, 172), Post = rgb(92, 58, 42), Tile = rgb(56, 96, 130), Ridge = rgb(40, 62, 86), Trim = rgb(196, 84, 60), Stone = rgb(150, 146, 138), Flag = rgb(50, 100, 150), Rug = rgb(60, 90, 130) },
		HallMort = { Wall = rgb(74, 74, 86), Post = rgb(34, 34, 42), Tile = rgb(42, 42, 52), Ridge = rgb(26, 26, 34), Trim = rgb(150, 150, 170), Stone = rgb(84, 84, 96), Floor = rgb(70, 70, 80), Flag = rgb(206, 206, 216), Rug = rgb(60, 60, 76) },
		Sang = { Wall = rgb(78, 34, 40), Post = rgb(44, 22, 28), Tile = rgb(60, 20, 28), Ridge = rgb(110, 14, 22), Trim = rgb(160, 20, 30), Stone = rgb(70, 46, 50), Floor = rgb(66, 36, 40), Flag = rgb(150, 14, 24), Rug = rgb(120, 10, 18) },
		Glace = { Wall = rgb(232, 242, 250), Post = rgb(120, 166, 206), Tile = rgb(150, 196, 228), Ridge = rgb(96, 146, 194), Trim = rgb(210, 236, 250), Stone = rgb(196, 220, 238), Floor = rgb(226, 240, 250), Flag = rgb(130, 190, 236), Rug = rgb(120, 170, 214) },
		Bete = { Wall = rgb(186, 146, 94), Post = rgb(112, 74, 44), Tile = rgb(140, 116, 62), Ridge = rgb(92, 66, 40), Trim = rgb(200, 130, 50), Stone = rgb(130, 124, 106), Flag = rgb(200, 120, 40), Rug = rgb(170, 90, 40) },
		Soleil = { Wall = rgb(232, 202, 146), Post = rgb(150, 62, 40), Tile = rgb(222, 168, 58), Ridge = rgb(150, 70, 40), Trim = rgb(240, 190, 80), Stone = rgb(206, 172, 118), Flag = rgb(236, 150, 50), Rug = rgb(180, 60, 40) },
		Potala = { Wall = rgb(242, 236, 224), Post = rgb(120, 34, 36), Tile = rgb(214, 164, 60), Ridge = rgb(110, 30, 34), Trim = rgb(230, 180, 70), Stone = rgb(198, 186, 166), Flag = rgb(160, 40, 44), Rug = rgb(150, 36, 40) },
		Shaolin = { Wall = rgb(206, 116, 62), Post = rgb(128, 34, 28), Tile = rgb(224, 160, 58), Ridge = rgb(120, 62, 36), Trim = rgb(40, 92, 86), Stone = rgb(176, 168, 154), Floor = rgb(188, 180, 164), Flag = rgb(196, 96, 48), Rug = rgb(150, 60, 34) },
		Culte = { Wall = rgb(214, 194, 164), Post = rgb(116, 30, 32), Tile = rgb(126, 40, 36), Ridge = rgb(196, 148, 62), Trim = rgb(206, 158, 66), Stone = rgb(158, 138, 122), Floor = rgb(170, 148, 128), Flag = rgb(150, 34, 34), Flame = rgb(255, 170, 90), Rug = rgb(140, 30, 34) },
		Hao = { Wall = rgb(226, 206, 190), Post = rgb(104, 40, 60), Tile = rgb(92, 52, 92), Ridge = rgb(60, 32, 62), Trim = rgb(206, 120, 140), Stone = rgb(152, 142, 146), Floor = rgb(156, 138, 134), Flag = rgb(176, 50, 96), Flame = rgb(255, 160, 130), Rug = rgb(140, 40, 76) },
		Namgung = { Wall = rgb(240, 242, 246), Post = rgb(52, 74, 118), Tile = rgb(48, 98, 172), Ridge = rgb(34, 52, 92), Trim = rgb(96, 140, 200), Stone = rgb(198, 202, 210), Flag = rgb(60, 110, 190), Rug = rgb(50, 84, 150) },
		Tang = { Wall = rgb(74, 82, 74), Post = rgb(34, 40, 36), Tile = rgb(38, 66, 52), Ridge = rgb(24, 30, 28), Trim = rgb(54, 130, 84), Stone = rgb(112, 120, 108), Flag = rgb(54, 130, 84), Flame = rgb(160, 230, 110), Rug = rgb(40, 90, 60) },
		Peng = { Wall = rgb(196, 172, 142), Post = rgb(84, 44, 32), Tile = rgb(128, 50, 40), Ridge = rgb(70, 32, 28), Trim = rgb(180, 60, 45), Stone = rgb(134, 124, 114), Flag = rgb(170, 44, 36), Rug = rgb(140, 40, 32) },
		Zhuge = { Wall = rgb(228, 222, 234), Post = rgb(62, 46, 80), Tile = rgb(96, 68, 136), Ridge = rgb(50, 38, 68), Trim = rgb(150, 112, 190), Stone = rgb(160, 154, 168), Flag = rgb(130, 90, 170), Flame = rgb(214, 170, 255), Rug = rgb(90, 60, 130) },
		Murong = { Wall = rgb(236, 240, 236), Post = rgb(44, 84, 90), Tile = rgb(52, 130, 138), Ridge = rgb(32, 62, 70), Trim = rgb(110, 190, 190), Stone = rgb(178, 184, 182), Flag = rgb(70, 160, 170), Flame = rgb(170, 236, 236), Rug = rgb(50, 120, 128) },
		MontHua = { Wall = rgb(244, 236, 230), Post = rgb(96, 40, 52), Tile = rgb(72, 66, 84), Ridge = rgb(120, 48, 70), Trim = rgb(206, 100, 136), Stone = rgb(176, 170, 164), Flag = rgb(196, 70, 110), Flame = rgb(255, 190, 200), Rug = rgb(180, 70, 104) },
	}
	for _, d in ipairs(Config.Domains) do
		local k = Kit.new("Domaine" .. d.Id, Config.DomainFrame(d), PAL[d.Id])
		k.Seal = Config.EmblemImage(d.Id)
		build[d.Id](k, d)
		-- Une maison sans porte ni bannière montre quand même son image à l'entrée
		if k.Seal and not k.Shown then for _, s in ipairs({ -1, 1 }) do k.banner(s * 16, -3, -d.Front - 12, 24, d.Glyph, nil, s < 0 and 180 or 0) end end
		task.wait() -- l'installation respire entre deux domaines
	end
end

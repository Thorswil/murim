	--------------------------------------------------------------
	-- Mont Hua, secte pilote : huit niveaux, du portail au palais. Chaque terrasse est un seul bloc : la hauteur ne coûte rien.
	--------------------------------------------------------------
	function build.MontHua(k, d)
		local PINK, MARB = rgb(196, 70, 110), rgb(226, 220, 214)
		local ROCK = rgb(158, 150, 138)
		for _, q in ipairs({ { 0, 505, 430, 190 }, { -225, 340, 310, 125 }, { 230, 345, 330, 130 }, { -300, 120, 210, 90 }, { 305, 110, 220, 92 } }) do k.mount(q[1], q[2], q[3], q[4], M.Limestone, M.Snow) end
		for _, s in ipairs({ -1, 1 }) do for i = 0, 3 do k.mount(s * (i == 0 and 146 or 168), -66 + i * 82, i == 0 and 40 or 74 + i * 16, i == 0 and 34 or 44, M.Limestone) end end
		for i = 0, 9 do k.spike((i % 2 == 0 and 1 or -1) * rng:NextNumber(205, 290), -230 + i * 26, rng:NextNumber(60, 170), rng:NextNumber(12, 22)) end
		-- Bord d'une terrasse, ouvert au milieu pour l'escalier ; puis ses deux côtés
		local function edge(half, gap, z, y) for _, s in ipairs({ -1, 1 }) do k.rail(s * gap, z, s * half, z, y) end end
		local function sides(half, z0, z1, y) for _, s in ipairs({ -1, 1 }) do k.rail(s * half, z0, s * half, z1, y) end end
		local function plum(x, y, z, size) k.tree("Prunier", x, y, z, size or 1.5) end
		local function incense(x, y, z)
			k.col(2.6, 1.7, x, y, z, rgb(92, 78, 52), M.Metal) k.col(0.5, 2.1, x, y + 2.6, z, rgb(150, 122, 62), M.Metal)
			k.put(0.6, 0.6, 0.6, k.At(x, y + 3.2, z), rgb(255, 150, 90), M.Neon, Q):AddTag("Encens")
		end

		-- 1. Le grand portail : quatre piliers, deux toits l'un sur l'autre, le nom de la secte
		for _, s in ipairs({ -1, 1 }) do
			for i, px in ipairs({ 14, 27 }) do
				local h = i == 1 and 34 or 25
				k.box(8, 4.4, 8, s * px, 0, -276, MARB, M.Marble) k.box(6.6, 1, 6.6, s * px, 4.4, -276, k.Pal.Stone, M.Slate)
				k.col(h - 5.4, 2.1, s * px, 5.4, -276, k.Pal.Post) k.col(1.2, 2.5, s * px, h - 4, -276, C.Gold, M.Metal)
			end
			k.box(13, 3, 2.6, s * 20.5, 18, -276, k.Pal.Trim, M.Wood) k.box(10, 4.4, 1, s * 20.5, 21.4, -276, DARK, M.Wood)
			k.roof(k.At(s * 21, 26.6, -276), 21, 15)
			k.lion(s * 12, 0, -289, 0, 1.3)
		end
		k.box(34, 3, 2.8, 0, 22.6, -276, k.Pal.Trim, M.Wood) k.box(36, 2.4, 3, 0, 32, -276, k.Pal.Trim, M.Wood)
		local board = k.box(22, 6.6, 1, 0, 25.5, -276, DARK, M.Wood)
		Build.write(board, "華山", Enum.NormalId.Front, C.Gold) Build.write(board, "華山", Enum.NormalId.Back, C.Gold)
		local top, tw = k.roof(k.At(0, 35, -276), 44, 19, { Flat = true, Skirt = 0.3 })
		k.box(26, 4, 6, 0, 37, -276, k.Pal.Wall, M.Plaster) k.box(27, 0.8, 7, 0, 40.4, -276, k.Pal.Trim, M.Wood)
		k.roof(k.At(0, 41.4, -276), 37, 16)
		for _, s in ipairs({ -1, 1 }) do k.wall(s * 34, -276, s * 118, -262, 13) for i = 0, 1 do plum(s * (52 + i * 34), 0, -250 + i * 8, 1.9) end end

		-- 2. La longue montée : trois volées de trente marches, et des jardins à chaque palier
		k.terrace(-64, 64, -222, -166, 0, 18, ROCK, M.Rock) k.terrace(-88, 88, -166, -110, 0, 36, ROCK, M.Rock)
		for i = 0, 2 do k.stairs(0, i * 18, -264 + i * 56, 28, 30, 0.6, 1.4) end
		for n, q in ipairs({ { 64, -222, 18 }, { 88, -166, 36 } }) do
			edge(q[1] - 1, 17, q[2] + 1, q[3]) sides(q[1] - 1, q[2] + 1, q[2] + 54, q[3])
			for _, s in ipairs({ -1, 1 }) do
				k.pavilion(s * (q[1] - 18), q[3], q[2] + 32, 13)
				for i = 0, 1 + n do plum(s * (26 + i * 17), q[3], q[2] + (i % 2 == 0 and 44 or 14), 1.3 + i % 3 * 0.2) end
				k.lantern(s * 19, q[3], q[2] + 6)
			end
		end
		for _, s in ipairs({ -1, 1 }) do k.lantern(s * 20, 0, -258) end

		-- 3. La cour d'entraînement : de grandes dalles, pas un brin d'herbe
		k.terrace(-120, 120, -110, -10, 0, 54, ROCK, M.Rock)
		k.box(234, 0.12, 94, 0, 53.92, -60, MARB, M.Marble)
		for i = -5, 5 do k.box(0.5, 0.03, 94, i * 21, 54.04, -60, k.Pal.Stone, M.Slate, 0, Q) end
		for i = -2, 1 do k.box(234, 0.03, 0.5, 0, 54.04, -49 + i * 22, k.Pal.Stone, M.Slate, 0, Q) end
		edge(119, 17, -109, 54)
		for _, s in ipairs({ -1, 1 }) do
			k.rail(s * 119, -108, s * 119, -80, 54) k.rail(s * 119, -66, s * 119, -12, 54) -- les ponts partent entre les deux
			for i = 0, 3 do k.banner(s * 50, 54, -102 + i * 26, 24, "梅", PINK, s < 0 and 180 or 0) end
			for i = 0, 1 do k.rack(k.At(s * 112, 54, -50 + i * 20) * rad(0, s * 90, 0)) end
			for i = 0, 1 do plum(s * (52 + i * 46), 54, -18, 1.9) end
			incense(s * 20, 54, -100)
		end
		for i = 0, 3 do for j = 0, 1 do k.dummy(k.At(-96 + j * 18, 54.04, -96 + i * 18)) end end
		duel(k, d, rgb(240, 226, 226), rgb(176, 84, 112))

		-- 4. Le quartier externe : un dortoir à étage et le réfectoire
		k.terrace(-140, 140, -10, 75, 0, 64.8, ROCK, M.Rock)
		k.stairs(0, 54, -35.2, 30, 18, 0.6, 1.4)
		k.hall(-104, 64.8, 32, -90, 64, 30, { H = 12, Floors = 2, Rooms = { "Dortoir" }, Sign = "Dortoir" })
		k.hall(104, 64.8, 32, 90, 64, 30, { H = 16, Sign = "Réfectoire" })
		edge(139, 18, -9, 64.8) sides(139, -8, 74, 64.8)
		for _, s in ipairs({ -1, 1 }) do
			plum(s * 40, 64.8, 12, 1.6) k.lantern(s * 22, 64.8, 0)
			k.banner(s * 30, 64.8, 30, 18, "華", PINK, s < 0 and 180 or 0)
		end

		-- 5. Le quartier interne : pavillons, jardin, bassin
		k.terrace(-140, 140, 75, 160, 0, 75.6, ROCK, M.Rock)
		k.stairs(0, 64.8, 49.8, 28, 18, 0.6, 1.4)
		k.hall(-110, 75.6, 118, -90, 50, 26, { H = 12, Room = "Dortoir", Sign = "Prunier blanc" })
		k.hall(110, 75.6, 118, 90, 50, 26, { H = 12, Room = "Etude", Sign = "Lune sur la neige" })
		edge(139, 17, 76, 75.6) sides(139, 77, 159, 75.6)
		k.disc(1.3, 19, -50, 75.6, 118, MARB, M.Marble) k.disc(0.3, 17.4, -50, 76.8, 118, rgb(74, 138, 150), M.Glass)
		for i = 0, 8 do local a = i * 0.7 k.egg(2.2 + i % 3, 0.24, 2.2 + i % 3, k.At(-50 + math.cos(a) * (9 + i % 4 * 2), 77.2, 118 + math.sin(a) * (9 + i % 4 * 2)), rgb(80, 142, 92), M.Grass, Q) end
		for i = 0, 7 do -- le pont en arc
			local function h(t) return 76.4 + math.sin(t * math.pi) * 5 end
			local a, b = V3(-50, h(i / 8), 96 + i * 5.5), V3(-50, h((i + 1) / 8), 101.5 + i * 5.5)
			k.beam(a, b, 7, 0.7, rgb(150, 50, 60), M.WoodPlanks)
			for _, s in ipairs({ -3.3, 3.3 }) do k.beam(a + V3(s, 3, 0), b + V3(s, 3, 0), 0.4, 0.5, rgb(176, 60, 70), M.Wood) if i % 2 == 0 then k.box(0.5, 3.2, 0.5, a.X + s, a.Y, a.Z, rgb(176, 60, 70), M.Wood, 0, Q) end end
		end
		k.pavilion(52, 75.6, 118, 16, 0)
		for i = 0, 4 do local a = i * 1.3 k.egg(5 + i % 3 * 2, 6 + i % 2 * 5, 5, k.At(52 + math.cos(a) * 21, 77, 118 + math.sin(a) * 21, i * 40), rgb(140, 136, 130), M.Slate) end
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 1 do plum(s * (30 + i * 32), 75.6, i % 2 == 0 and 88 or 151, 1.5 + i * 0.15) end
			k.lantern(s * 20, 75.6, 84)
		end

		-- 6. Les bâtiments utiles : bibliothèque, alchimie, forge
		k.terrace(-138, 138, 160, 258, 0, 86.4, ROCK, M.Rock)
		k.stairs(0, 75.6, 134.8, 28, 18, 0.6, 1.4)
		edge(137, 17, 161, 86.4) sides(137, 162, 250, 86.4)
		-- Un lutrin à chaque étage : le manuel qu'il porte dépend du rang
		local books = Config.Grimoires.MontHua
		k.hall(-100, 86.4, 206, -90, 66, 34, { H = 14, Floors = 3, Rooms = { "Etude", "Etude" }, Sign = "Bibliothèque", Each = function(floor, cf, _, depth)
			local at = cf * CF(0, 0, -depth * 0.12)
			local desk = Build.model(arena, "Manuel" .. floor .. d.Id, true)
			part(V3(3.4, 2.6, 1.8), at * CF(0, 1.3, 0), DARK, M.Wood, nil, desk)
			part(V3(3, 0.35, 2), at * CF(0, 2.9, 0) * CFrame.Angles(-0.4, 0, 0), floor == 3 and C.Gold or floor == 2 and rgb(190, 196, 206) or rgb(150, 110, 70), floor == 1 and M.Wood or M.Metal, { Name = "Table" }, desk)
			part(V3(2.4, 0.2, 1.5), at * CF(0, 3.16, 0) * CFrame.Angles(-0.4, 0, 0), rgb(244, 236, 214), M.Fabric, nil, desk)
			Build.prompt(desk:FindFirstChild("Table") or desk, "Étudier", books[floor].Name, 1.5, 9)
		end })
		k.hall(104, 86.4, 187, 90, 38, 26, { H = 12, Sign = "Alchimie", Inside = function(cf, w, dd, h)
			k.furnish("Remedes", cf, w, dd, h)
			-- Le grand chaudron tripode, au milieu
			for i = 0, 2 do k.put(0.7, 2.4, 0.7, cf * CFrame.Angles(0, i * 2.09, 0) * CF(0, 1.2, 1.7), rgb(70, 62, 52), M.Metal) end
			k.egg(6, 5, 6, cf * CF(0, 3.8, 0), rgb(112, 92, 56), M.Metal)
			k.put(4.6, 0.3, 4.6, cf * CF(0, 6.1, 0), rgb(120, 200, 150), M.Neon, Q):AddTag("Encens")
			k.put(3, 0.5, 3, cf * CF(0, 0.3, 0), rgb(255, 120, 50), M.Neon, Q)
			local desk = Build.model(arena, "Alchimie" .. d.Id, true)
			part(V3(1, 1, 1), cf * CF(0, 3, -3.4), DARK, M.Wood, { Name = "Table", Transparency = 1, CanCollide = false, CanQuery = false }, desk)
			Build.prompt(desk:FindFirstChild("Table") or desk, "Préparer une pilule", "Chaudron", 0, 11)
		end })
		k.hall(104, 86.4, 234, 90, 30, 24, { H = 12, Sign = "Forge", Inside = function(cf)
			local IRON, WARM = rgb(78, 78, 90), rgb(255, 120, 40)
			k.put(9, 3.6, 4, cf * CF(0, 1.8, 9.4), rgb(96, 82, 78), M.Brick) k.put(9.4, 6, 3.4, cf * CF(0, 8.6, 9.8), rgb(96, 82, 78), M.Brick)
			k.glow(k.put(6, 0.8, 2.4, cf * CF(0, 3.9, 8.6), WARM, M.Neon, Q), rgb(255, 150, 80), 14, 0.6)
			for _, x in ipairs({ 7.4, -7.4 }) do -- mêmes places que Config.Anvils : brasero, enclume, seau de trempe
				k.put(1.8, 1.7, 1.8, cf * CF(x, 0.9, -3), DARK, M.Wood) k.put(2.8, 0.6, 1.1, cf * CF(x, 2.3, -3), IRON, M.Metal) k.put(0.9, 0.3, 0.6, cf * CF(x + 1.8, 2.4, -3), IRON, M.Metal)
				k.put(1.6, 1.6, 1.6, cf * CF(x - 2.7, 0.8, -3.6), WOOD, M.WoodPlanks) k.put(1.3, 0.1, 1.3, cf * CF(x - 2.7, 1.62, -3.6), rgb(70, 120, 150), M.Glass, Q)
				k.put(1.5, 1.5, 1.5, cf * CF(x + 3, 0.75, -5.4), rgb(84, 74, 74), M.Slate) k.put(1, 0.3, 1, cf * CF(x + 3, 1.62, -5.4), WARM, M.Neon, Q)
				k.rack(cf * CF(x + (x > 0 and 2 or -2), 0, 10.4))
			end
			local desk = Build.model(arena, "Forge" .. d.Id, true)
			part(V3(1, 1, 1), cf * CF(0, 3, 6.4), DARK, M.Wood, { Name = "Table", Transparency = 1, CanCollide = false, CanQuery = false }, desk)
			Build.prompt(desk:FindFirstChild("Table") or desk, "Forger", "Forge de la secte", 0, 11)
		end })
		for _, s in ipairs({ -1, 1 }) do plum(s * 34, 86.4, 176, 1.7) k.lantern(s * 26, 86.4, 200) incense(s * 28, 86.4, 214) end

		-- 7. La grotte de réclusion, creusée dans la falaise qui porte le palais
		k.box(68, 86.3, 64, -54, 0, 282, ROCK, M.Rock) -- son socle
		k.box(6, 24, 64, -85, 86.4, 282, ROCK, M.Rock) k.box(68, 24, 9, -54, 86.4, 309.5, ROCK, M.Rock)
		k.box(26, 24, 7, -75, 86.4, 253.5, ROCK, M.Rock) k.box(24, 24, 7, -32, 86.4, 253.5, ROCK, M.Rock) k.box(18, 9, 7, -53, 101.4, 253.5, ROCK, M.Rock)
		k.box(68, 5, 64, -54, 105.3, 282, ROCK, M.Rock)
		k.box(60, 0.2, 50, -51, 86.45, 281, rgb(110, 104, 104), M.Slate, 0, { Name = "Dedans" })
		for _, s in ipairs({ -1, 1 }) do k.egg(8, 19, 7, k.At(-53 + s * 11, 93, 249.6) * rad(0, 0, s * 8), ROCK, M.Rock) end
		k.egg(26, 6, 6, k.At(-53, 102.4, 249.4), ROCK, M.Rock, Q)
		k.sign(9, 2.6, -53, 103.4, 246, "Réclusion", C.Gold)
		for i = 0, 11 do -- roches des parois et stalactites
			local a = i / 12 * math.pi * 2 + 0.26
			local x, z = -51 + math.cos(a) * 28, 281 + math.sin(a) * 22
			if z > 262 or math.abs(x + 53) > 13 then k.egg(9 + i % 3 * 2, 12 + i % 4 * 3, 8, k.At(x, 90, z), ROCK:Lerp(DARK, 0.2), M.Slate) end
			k.egg(2.2, 6 + i % 4 * 2, 2.2, k.At(-51 + math.cos(a * 3) * 20, 104.5, 281 + math.sin(a * 2) * 17), ROCK:Lerp(DARK, 0.15), M.Slate, Q)
		end
		k.disc(1, 8.5, -51, 86.6, 284, rgb(150, 142, 140), M.Marble) k.disc(0.12, 7.6, -51, 87.56, 284, rgb(255, 214, 226), M.Neon) k.disc(0.2, 6.9, -51, 87.56, 284, rgb(196, 186, 184), M.Marble)
		for i = 0, 7 do -- cristaux de Qi
			local a = i / 8 * math.pi * 2 + 0.5
			local gem = k.put(1.4, 5 + i % 3 * 2, 1.4, k.At(-51 + math.cos(a) * 19, 88.6, 283 + math.sin(a) * 16) * rad(i * 47 % 26 - 13, i * 40, i * 31 % 26 - 13), i % 2 == 0 and rgb(255, 170, 200) or rgb(236, 226, 255), M.Neon, Q)
			if i % 4 == 0 then k.glow(gem, rgb(255, 190, 215), 34, 0.6) end
		end

		-- 8. Le palais du chef : quarante marches, un tapis rouge, et tout le domaine à ses pieds
		k.terrace(-20, 88, 250, 314, 0, 110.4, ROCK, M.Rock)
		k.box(178, 1.4, 66, 0, 108.95, 282, MARB, M.Slate) k.box(173, 0.12, 61, 0, 110.32, 282, MARB, M.Marble)
		k.stairs(0, 86.4, 206, 44, 40, 0.6, 1.1)
		k.beam(V3(0, 87.08, 206), V3(0, 110.5, 248.9), 13, 0.12, rgb(168, 34, 42), M.Fabric, Q)
		k.box(13, 0.06, 40, 0, 86.42, 185, rgb(168, 34, 42), M.Fabric, 0, Q) k.box(13, 0.06, 8, 0, 110.44, 253, rgb(168, 34, 42), M.Fabric, 0, Q)
		edge(87, 25, 251, 110.4) sides(87, 252, 313, 110.4)
		k.hall(0, 110.4, 286, 0, 112, 38, { H = 20, Floors = 3, Base = 2.4, Lamp = rgb(255, 170, 190), Top = true, Sign = "Hall de la Fleur de prunier", Inside = function(cf, w, dd)
			k.put(28, 1.6, 9, cf * CF(26, 0.8, dd * 0.28), MARB, M.Marble)
			k.put(20, 12, 0.3, cf * CF(26, 9, dd * 0.47), rgb(244, 236, 220), M.Fabric, Q)
			for i = 0, 11 do k.egg(1.6, 1.6, 0.4, cf * CF(19 + i * 1.3, 7 + (i * 5 % 7), dd * 0.46), rgb(236, 120, 160), M.SmoothPlastic, Q) end
			k.put(12, 0.08, dd * 0.9, cf * CF(0, 0.12, 0), rgb(168, 34, 42), M.Fabric, Q)
		end })
		for _, s in ipairs({ -1, 1 }) do
			k.brazier(s * 31, 110.4, 253, rgb(255, 150, 120), 1.3) k.lion(s * 30, 86.4, 203, 0, 1.6)
			plum(s * 76, 110.4, 262, 1.6) plum(s * 76, 110.4, 300, 1.8) k.banner(s * 68, 110.4, 256, 26, "華", PINK, s < 0 and 180 or 0)
		end

		-- Les pics voisins et leurs ponts suspendus
		local function rope(a, b, w)
			local n, last = math.floor((b - a).Magnitude / 7), nil
			for i = 0, n do
				local t = i / n
				local p = a:Lerp(b, t) - V3(0, math.sin(t * math.pi) * 5, 0)
				if last then
					k.beam(last, p, w, 0.5, i % 2 == 0 and rgb(140, 98, 66) or rgb(122, 84, 56), M.WoodPlanks)
					for _, s in ipairs({ -1, 1 }) do
						local side = (b - a).Unit
						local o = V3(-side.Z * s * w / 2, 3, side.X * s * w / 2)
						k.beam(last + o, p + o, 0.3, 0.3, rgb(196, 170, 120), M.Fabric)
						if i % 2 == 0 then k.box(0.4, 3.4, 0.4, p.X + o.X, p.Y - 0.2, p.Z + o.Z, DARK, M.Wood, 0, { CastShadow = false }) end
					end
				end
				last = p
			end
		end
		for i, q in ipairs({ { -236, -30, 70, 26 }, { 238, -10, 84, 28 }, { 232, -120, 102, 20 } }) do
			local x, z, h, r = q[1], q[2], q[3], q[4]
			k.spike(x, z, h - 4, r * 0.8)
			k.disc(6, r, x, h - 5.4, z, ROCK, M.Rock) k.disc(0.4, r - 1, x, h + 0.3, z, rgb(120, 150, 92), M.Grass)
			if i == 3 then k.pagoda(x, h + 0.6, z, 12, 3) else k.pavilion(x, h + 0.6, z, 14, i * 30) end
			for n = 0, 1 do local a = n * 2.6 + 0.78 k.tree(n % 2 == 0 and "Prunier" or "Pin", x + math.cos(a) * (r - 5), h + 0.6, z + math.sin(a) * (r - 5), 1.2) end
		end
		rope(V3(-119, 54.2, -73), V3(-212, 70.6, -36), 6) rope(V3(119, 54.2, -73), V3(214, 84.6, -22), 6) rope(V3(238, 84.6, -36), V3(233, 102.6, -102), 6)
	end


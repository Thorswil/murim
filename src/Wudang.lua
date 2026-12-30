	--------------------------------------------------------------
	-- Wudang : la montée des nuages, la cour du Taiji, et le palais d'or au bord du ciel
	--------------------------------------------------------------
	function build.Wudang(k, d)
		local INK, SNOW, GOLD, ROCK = rgb(34, 40, 46), rgb(232, 234, 230), rgb(214, 170, 70), rgb(132, 138, 140)
		for _, q in ipairs({ { 0, 505, 440, 190 }, { -225, 350, 330, 125 }, { 232, 350, 300, 125 }, { 310, 130, 230, 88 }, { -320, 190, 190, 80 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Snow) end
		for _, s in ipairs({ -1, 1 }) do for i, z in ipairs({ 150, 236 }) do k.mount(s * 172, z, 92 + i * 14, 42, M.Rock) end end
		for i = 0, 9 do k.spike((i % 2 == 0 and 1 or -1) * rng:NextNumber(180, 290), -236 + i * 14, rng:NextNumber(50, 150), rng:NextNumber(10, 20)) end -- la forêt de pics, dans la brume
		local function edge(...) wing.edge(k, ...) end
		local function sides(...) wing.sides(k, ...) end
		local function pine(x, y, z, size) k.tree("Pin", x, y, z, size or 1.5) end

		-- 1. La porte
		k.gate(0, 0, -272, 0, 24, 24, "武當", 2)
		for _, s in ipairs({ -1, 1 }) do k.wall(s * 39, -272, s * 122, -258, 13) for i = 0, 1 do pine(s * (54 + i * 34), 0, -250 + i * 6, 1.8) end end

		-- 2. La montée des nuages : la stèle portée par la tortue, puis l'étang où l'on dépose son épée
		k.terrace(-64, 64, -214, -160, 0, 18, ROCK, M.Rock) k.terrace(-92, 92, -160, -104, 0, 36, ROCK, M.Rock)
		for i = 0, 2 do k.stairs(0, i * 18, -256 + i * 55 - (i == 2 and 1 or 0), 28, 30, 0.6, 1.4) end
		edge(63, 17, -213, 18) sides(63, -212, -161, 18) edge(91, 17, -159, 36) sides(91, -158, -105, 36)
		for _, s in ipairs({ -1, 1 }) do
			local c = k.At(s * 44, 18, -186)
			k.egg(9, 4.6, 12, c * CF(0, 2.2, 0), rgb(110, 118, 114), M.Slate) k.egg(3, 3, 5, c * CF(0, 3, -7), rgb(110, 118, 114), M.Slate) k.put(5, 13, 1.6, c * CF(0, 10, 0.6), INK, M.Marble) k.put(6, 2.4, 2.4, c * CF(0, 17, 0.6), rgb(110, 118, 114), M.Slate)
			pine(s * 28, 18, -170, 1.3) k.lantern(s * 19, 18, -206) k.lantern(s * 34, 36, -150)
			k.disc(1.2, 15, s * 56, 36, -132, k.Pal.Stone, M.Marble) k.disc(0.3, 13.6, s * 56, 37.1, -132, rgb(92, 150, 158), M.Glass)
			for i = 0, 3 do k.sword(k.At(s * (47 + i * 6), 36.6, -132 + i % 2 * 7, i * 50) * rad(i * 4 - 6, 0, 0), 9, rgb(196, 206, 214), INK) end
			pine(s * 80, 36, -114, 1.4)
		end

		-- 3. La cour du Taiji
		k.terrace(-125, 125, -104, 0, 0, 54, ROCK, M.Rock)
		k.box(240, 0.12, 98, 0, 53.92, -52, rgb(186, 190, 188), M.Marble)
		for i = -4, 4 do k.box(0.5, 0.03, 98, i * 27, 54.04, -52, k.Pal.Stone, M.Slate, 0, Q) end
		edge(124, 17, -103, 54)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 124, -102, s * 124, -78, 54) k.rail(s * 124, -62, s * 124, -2, 54) end
		duel(k, d, SNOW, INK)
		local a = d.Arena
		for i = 0, 12 do local t = math.pi * i / 12 k.disc(0.5, 4 + 9.5 * math.sin(t), a.X + (t / math.pi - 0.5) * 34, a.Y - 0.24, a.Z - 6 * math.sin(t * 2), INK, M.Marble) end
		k.disc(0.5, 3, a.X - 12, a.Y - 0.2, a.Z - 2, SNOW, M.Marble) k.disc(0.5, 3, a.X + 13, a.Y - 0.2, a.Z + 5, INK, M.Marble)
		for _, s in ipairs({ -1, 1 }) do
			local c = k.At(s * 46, 54, -14) -- grues de bronze
			k.put(5, 3, 5, c * CF(0, 1.5, 0), INK, M.Slate) k.col(7, 0.24, s * 46, 57, -14, GOLD, M.Metal) k.egg(3, 3, 6, c * CF(0, 11, 0), GOLD, M.Metal) k.put(0.7, 6, 0.7, c * CF(0, 14, -2.6) * rad(20, 0, 0), GOLD, M.Metal) k.egg(1.3, 1.3, 2.6, c * CF(0, 17, -4), GOLD, M.Metal)
			for i = 0, 2 do k.banner(s * 52, 54, -96 + i * 30, 22, ({ "太", "極", "道" })[i + 1], k.Pal.Flag, s < 0 and 180 or 0) end
			k.rack(k.At(s * 117, 54, -34) * rad(0, s * 90, 0)) pine(s * 104, 54, -14, 1.7) wing.incense(k, s * 21, 54, -96)
		end
		k.stairs(0, 54, -25.2, 30, 18, 0.6, 1.4)

		-- 4. Le quartier des disciples : dortoir à étage et maison du thé
		k.terrace(-140, 140, 0, 84, 0, 64.8, ROCK, M.Rock)
		edge(139, 18, 1, 64.8) sides(139, 2, 82, 64.8)
		k.hall(-104, 64.8, 42, -90, 64, 30, { H = 12, Floors = 2, Rooms = { "Dortoir" }, Sign = "Dortoir" })
		k.hall(104, 64.8, 42, 90, 64, 30, { H = 15, Sign = "Thé et réfectoire" })
		for _, s in ipairs({ -1, 1 }) do pine(s * 40, 64.8, 16, 1.6) pine(s * 46, 64.8, 68, 1.4) k.lantern(s * 22, 64.8, 10) end
		k.stairs(0, 64.8, 58.8, 28, 18, 0.6, 1.4)

		-- 5. La cour des deux souffles : mains souples d'un côté, épées de l'autre, Xuanwu au milieu des pins
		k.terrace(-140, 140, 84, 166, 0, 75.6, ROCK, M.Rock)
		edge(139, 17, 85, 75.6) k.rail(-139, 96, -139, 164, 75.6) k.rail(139, 86, 139, 164, 75.6)
		k.hall(-108, 75.6, 130, -90, 50, 28, { H = 13, Room = "Exercice", Sign = "Mains souples" })
		k.hall(108, 75.6, 130, 90, 50, 28, { H = 13, Room = "Exercice", Sign = "Salle des épées" })
		local t = k.At(-48, 75.6, 126)
		k.disc(1.4, 10, -48, 75.6, 126, INK, M.Marble) k.egg(13, 7, 16, t * CF(0, 4.4, 0), rgb(70, 92, 88), M.Slate) k.egg(4, 4, 7, t * CF(0, 6, -10), rgb(70, 92, 88), M.Slate)
		for i = 0, 11 do local r = i * 0.75 k.egg(2.6, 2.6, 3.6, t * CF(math.cos(r) * (7.6 - i * 0.42), 5 + i * 0.75, math.sin(r) * (8.6 - i * 0.5)) * CFrame.Angles(0, -r, 0), rgb(58, 112, 96), M.Slate) end
		k.pavilion(48, 75.6, 126, 16)
		for _, s in ipairs({ -1, 1 }) do pine(s * 30, 75.6, 98, 1.5) pine(s * 66, 75.6, 156, 1.4) k.lantern(s * 20, 75.6, 93) end
		k.stairs(0, 75.6, 140.8, 28, 18, 0.6, 1.4)

		-- 6. Les bâtiments utiles, puis la grotte de réclusion
		k.terrace(-138, 138, 166, 262, 0, 86.4, ROCK, M.Rock)
		edge(137, 17, 167, 86.4) sides(137, 168, 254, 86.4)
		wing.library(k, d, "Pavillon du Tao") wing.alchemy(k, d, "Fourneau des immortels") wing.forge(k, d, "Forge aux épées")
		wing.cave(k, d, 28.8, ROCK, { rgb(130, 220, 230), rgb(180, 236, 240) })
		for _, s in ipairs({ -1, 1 }) do pine(s * 34, 86.4, 182, 1.6) wing.incense(k, s * 28, 86.4, 208) end

		-- 7. Le palais d'or : quarante-huit marches, un toit que l'on voit briller depuis la plaine
		k.terrace(-20, 88, 254, 318, 0, 115.2, ROCK, M.Rock)
		k.box(178, 1.4, 66, 0, 113.75, 286, k.Pal.Stone, M.Slate) k.box(173, 0.12, 61, 0, 115.12, 286, SNOW, M.Marble)
		k.stairs(0, 86.4, 206, 44, 48, 0.6, 1)
		edge(87, 25, 255, 115.2) sides(87, 256, 317, 115.2)
		local tile = k.Pal.Tile
		k.Pal.Tile = GOLD
		k.hall(0, 115.2, 290, 0, 100, 38, { H = 19, Floors = 3, Base = 2.4, Top = true, Sign = "Palais d'or", Inside = function(cf)
			for i = 0, 2 do k.put(16 - i * 4, 1, 9 - i * 2, cf * CF(0, i + 0.5, 9.6), INK, M.Marble) end
			statue(k, cf * CF(0, 3, 9.6), 1, GOLD, GOLD, { Mat = M.Metal })
		end })
		k.Pal.Tile = tile
		for _, s in ipairs({ -1, 1 }) do k.brazier(s * 31, 115.2, 257, nil, 1.3) k.lion(s * 30, 86.4, 202, 0, 1.5) pine(s * 76, 115.2, 266, 1.5) pine(s * 76, 115.2, 304, 1.7) end

		-- Les pics et leurs ponts. À gauche, l'ermitage relie la cour du Taiji à celle des deux souffles ; à droite, la pagode, puis l'épée du fondateur
		wing.peak(k, -232, -4, 66, 27, ROCK, "Pin") k.pavilion(-232, 66.6, -4, 14, 30)
		wing.peak(k, 236, -12, 84, 27, ROCK, "Pin") k.pagoda(236, 84.6, -12, 12, 4)
		wing.peak(k, 230, -122, 104, 20, ROCK, "Pin") k.sword(k.At(230, 104, -122) * rad(3, 20, 4), 40, rgb(206, 218, 226), INK, rgb(150, 236, 240))
		wing.rope(k, V3(-124, 54.2, -70), V3(-208, 66.6, -16), 6) wing.rope(k, V3(-213, 66.6, 15), V3(-139, 75.8, 90), 6)
		wing.rope(k, V3(124, 54.2, -70), V3(212, 84.6, -24), 6) wing.rope(k, V3(236, 84.6, -38), V3(231, 104.6, -104), 6)
	end


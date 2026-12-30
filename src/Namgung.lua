	--------------------------------------------------------------
	-- Famille Namgung : un manoir d'empereurs, tout en symétrie, et sa cour d'épée sous la lame du ciel
	--------------------------------------------------------------
	function build.Namgung(k, d)
		local STEEL, AZURE, GOLD, ROCK = rgb(206, 216, 230), rgb(60, 110, 190), rgb(206, 166, 84), rgb(158, 164, 174)
		for _, q in ipairs({ { 0, 510, 300, 175 }, { -220, 370, 230, 120 }, { 220, 370, 230, 120 }, { 285, 190, 150, 74 }, { -285, 190, 150, 74 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Snow) end
		local function edge(...) wing.edge(k, ...) end
		local function sides(...) wing.sides(k, ...) end
		local function pine(x, y, z, size) k.tree("Pin", x, y, z, size or 1.5) end

		-- 1. La grande porte et les remparts
		k.gate(0, 0, -258, 0, 24, 28, "Namgung", 2)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 40, -258, s * 172, -258, 17, 0, 4) k.wall(s * 172, -258, s * 172, -204, 17, 0, 4)
			k.lion(s * 25, 0, -276, 0, 1.6) for i = 0, 1 do pine(s * (70 + i * 54), 0, -232, 1.5) end
		end
		k.stairs(0, 0, -225.2, 40, 18, 0.6, 1.4)

		-- 2. L'avenue des ancêtres : une épée de pierre par génération, dressée dans l'eau
		k.terrace(-172, 172, -200, -104, 0, 10.8, ROCK, M.Limestone)
		k.box(60, 0.12, 94, 0, 10.72, -152, rgb(214, 218, 226), M.Marble)
		edge(171, 23, -199, 10.8) sides(171, -198, -106, 10.8)
		for _, s in ipairs({ -1, 1 }) do
			k.box(22, 0.8, 76, s * 46, 10.6, -152, rgb(96, 160, 196), M.Glass, 0, { Reflectance = 0.2 })
			for _, o in ipairs({ { 0, -38.6, 24, 1.4 }, { 0, 38.6, 24, 1.4 }, { -11.6, 0, 1.4, 78 }, { 11.6, 0, 1.4, 78 } }) do k.box(o[3], 1.4, o[4], s * 46 + o[1], 10.8, -152 + o[2], WHITE, M.Marble) end
			for i = 0, 2 do
				k.box(7, 4, 7, s * 46, 10.8, -178 + i * 26, WHITE, M.Marble) k.sword(k.At(s * 46, 14.2, -178 + i * 26), 26, STEEL, AZURE)
				if i < 2 then k.tree("Saule", s * 70, 10.8, -178 + i * 48, 1.4) end
			end
			k.hall(s * 122, 10.8, -152, s * 90, 56, 30, { H = 13, Sign = s < 0 and "Pavillon du Ciel" or "Pavillon des Invités" })
			k.lantern(s * 27, 10.8, -192)
		end
		k.stairs(0, 10.8, -129.2, 40, 18, 0.6, 1.4)

		-- 3. La cour d'épée : marbre blanc, bordée des lames des vaincus
		k.terrace(-150, 150, -104, 0, 0, 21.6, ROCK, M.Limestone)
		k.box(140, 0.12, 98, 0, 21.52, -52, rgb(226, 230, 236), M.Marble)
		edge(149, 23, -103, 21.6) sides(149, -102, -2, 21.6)
		duel(k, d, rgb(236, 240, 246), AZURE)
		for i = 0, 7 do -- huit rayons partent de l'arène, comme une rose des vents
			local a = i * 45
			k.put(1, 0.06, 12, k.At(d.Arena.X, 21.66, d.Arena.Z, a) * CF(0, 0, -38), i % 2 == 0 and AZURE or GOLD, M.Marble, Q)
		end
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 8 do -- le jardin des lames
				local x, z = s * (90 + i % 3 * 20), -90 + math.floor(i / 3) * 30
				k.box(4, 1.2, 4, x, 21.6, z, k.Pal.Stone, M.Slate) k.sword(k.At(x, 22.4, z, i * 40) * rad(i % 3 * 4 - 4, 0, i % 2 * 5), 9 + i % 3 * 2, STEEL, i % 3 == 0 and GOLD or AZURE)
			end
			for i = 0, 3 do k.banner(s * 64, 21.6, -94 + i * 25, 22, ({ "南", "宮", "劍", "帝" })[i + 1], AZURE, s < 0 and 180 or 0) end
			k.rack(k.At(s * 143, 21.6, -40) * rad(0, s * 90, 0)) k.dummy(k.At(s * 84, 21.6, -12))
		end
		k.stairs(0, 21.6, -25.2, 36, 18, 0.6, 1.4)

		-- 4. L'aile des disciples et celle des banquets
		k.terrace(-150, 150, 0, 84, 0, 32.4, ROCK, M.Limestone)
		edge(149, 21, 1, 32.4) sides(149, 2, 82, 32.4)
		k.hall(-106, 32.4, 42, -90, 66, 32, { H = 13, Floors = 2, Rooms = { "Dortoir" }, Sign = "Dortoir" })
		k.hall(106, 32.4, 42, 90, 66, 32, { H = 15, Sign = "Salle des banquets" })
		for _, s in ipairs({ -1, 1 }) do
			k.box(20, 0.5, 30, s * 54, 32.2, 44, rgb(96, 160, 196), M.Glass, 0, { Reflectance = 0.2 }) k.box(23, 0.9, 33, s * 54, 31.7, 44, WHITE, M.Marble)
			for i = 0, 2 do k.egg(3, 0.4, 3, k.At(s * (49 + i * 5), 32.9, 36 + i * 8), rgb(86, 140, 90), M.Grass, Q) k.egg(1.4, 1.2, 1.4, k.At(s * (49 + i * 5), 33.4, 36 + i * 8), rgb(246, 226, 236), M.SmoothPlastic, Q) end
			pine(s * 40, 32.4, 14, 1.5)
		end
		k.stairs(0, 32.4, 58.8, 34, 18, 0.6, 1.4)

		-- 5. La salle des lames et celle des ancêtres, face à face
		k.terrace(-150, 150, 84, 166, 0, 43.2, ROCK, M.Limestone)
		edge(149, 20, 85, 43.2)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 149, 106, s * 149, 164, 43.2) end -- les ponts partent devant
		k.hall(-108, 43.2, 131, -90, 52, 30, { H = 15, Room = "Exercice", Sign = "Salle des lames" })
		k.hall(108, 43.2, 131, 90, 52, 30, { H = 15, Sign = "Salle des ancêtres" })
		for _, s in ipairs({ -1, 1 }) do
			k.box(6, 3, 6, s * 50, 43.2, 130, WHITE, M.Marble) k.sword(k.At(s * 50, 45.6, 130), 20, STEEL, GOLD) pine(s * 30, 43.2, 98, 1.4) k.lantern(s * 23, 43.2, 92)
		end
		k.stairs(0, 43.2, 140.8, 34, 18, 0.6, 1.4)

		-- 6. Les bâtiments utiles, puis la grotte
		k.terrace(-140, 140, 166, 262, 0, 54, ROCK, M.Limestone)
		edge(139, 20, 167, 54) sides(139, 168, 254, 54)
		wing.library(k, d, "Bibliothèque de l'Azur") wing.alchemy(k, d, "Remèdes du manoir") wing.forge(k, d, "Forge impériale")
		wing.cave(k, d, 28.8, ROCK, { rgb(120, 170, 255), rgb(170, 205, 255) })
		for _, s in ipairs({ -1, 1 }) do pine(s * 36, 54, 182, 1.6) wing.incense(k, s * 30, 54, 208) end

		-- 7. Le palais de l'Azur, et derrière lui l'Épée du Ciel, que l'on voit depuis les remparts de Luoyang
		k.terrace(-20, 96, 254, 318, 0, 82.8, ROCK, M.Limestone)
		k.box(194, 1.4, 66, 0, 81.35, 286, k.Pal.Stone, M.Slate) k.box(189, 0.12, 61, 0, 82.72, 286, WHITE, M.Marble)
		k.stairs(0, 54, 206, 48, 48, 0.6, 1)
		edge(95, 27, 255, 82.8) sides(95, 256, 317, 82.8)
		k.hall(0, 82.8, 290, 0, 118, 42, { H = 21, Floors = 3, Base = 2.4, Top = true, Sign = "Palais de l'Azur", Inside = function(cf, _, dd)
			local at = cf * CF(0, 0, dd * 0.24)
			k.put(28, 1.4, 9, at * CF(0, 0.7, 0), WHITE, M.Marble) k.put(6, 2, 4, at * CF(0, 2.4, 0.6), rgb(120, 70, 45), M.Wood) k.put(7, 7, 0.8, at * CF(0, 6, 2.8), AZURE, M.Fabric)
			for i = -2, 2 do if i ~= 0 then k.sword(at * CF(i * 5.4, 1.4, 2.4), 11, STEEL, AZURE) end end
		end })
		for _, s in ipairs({ -1, 1 }) do k.brazier(s * 33, 82.8, 257, rgb(150, 190, 255), 1.3) k.lion(s * 32, 54, 202, 0, 1.6) pine(s * 84, 82.8, 266, 1.6) k.banner(s * 74, 82.8, 258, 26, "帝", AZURE, s < 0 and 180 or 0) end
		k.spike(0, 350, 116, 26, M.Limestone)
		k.sword(k.At(0, 108, 350) * rad(0, 0, 5), 150, rgb(190, 206, 226), AZURE, rgb(150, 205, 255))

		-- Les tours jumelles, une de chaque côté, reliées à la terrasse des ancêtres
		for _, s in ipairs({ -1, 1 }) do
			wing.peak(k, s * 236, 46, 60, 28, ROCK, "Pin") k.pagoda(s * 236, 60.6, 46, 13, 4)
			wing.rope(k, V3(s * 149, 43.4, 95), V3(s * 211, 60.6, 58), 6)
		end
	end


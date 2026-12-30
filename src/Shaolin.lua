	--------------------------------------------------------------
	-- Shaolin : de l'allée des lions au Hall du Grand Héros, six terrasses sous le Bouddha de la falaise
	--------------------------------------------------------------
	function build.Shaolin(k, d)
		local OCHRE, GOLD, ROCK = rgb(196, 96, 48), rgb(226, 172, 66), rgb(152, 140, 122)
		for _, q in ipairs({ { 0, 520, 380, 210 }, { -230, 400, 290, 145 }, { 235, 410, 310, 145 }, { -330, 230, 190, 100 }, { 335, 240, 200, 105 }, { -310, -30, 110, 74 }, { 312, -40, 120, 74 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Snow) end
		for _, s in ipairs({ -1, 1 }) do for _, z in ipairs({ -210, -130, -50, 150, 235, 310 }) do k.mount(s * 200, z, 44 + (z + 210) * 0.16, 42, M.Grass) end end
		local function edge(...) wing.edge(k, ...) end
		local function sides(...) wing.sides(k, ...) end

		-- 1. L'allée des lions, puis trente-six marches
		k.arch(0, 0, -338, 0, 26, 30, "少林寺")
		k.box(30, 0.5, 50, 0, 0, -312, rgb(190, 184, 172), M.Cobblestone)
		for i = 0, 1 do for _, s in ipairs({ -1, 1 }) do k.lion(s * 21, 0, -328 + i * 30, 0, 1.3) k.tree("Pin", s * 34, 0, -322 + i * 26, 1.7) end end
		k.stairs(0, 0, -290, 34, 36, 0.6, 1.4)

		-- 2. La grande porte, la cloche et le tambour
		k.terrace(-172, 172, -239.6, -125, 0, 21.6, ROCK, M.Rock)
		k.gate(0, 21.6, -214, 0, 22, 26, "Temple Shaolin", 2)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 36, -214, s * 168, -214, 13, 21.6, 3) k.wall(s * 168, -214, s * 168, -127, 13, 21.6, 3)
			k.rail(s * 20, -238, s * 170, -238, 21.6)
			local x = s * 70
			k.box(26, 14, 26, x, 21.6, -160, OCHRE, M.Plaster) k.box(28, 1.4, 28, x, 35.4, -160, k.Pal.Stone, M.Slate)
			for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do k.col(15, 1.1, x + a * 11, 36.8, -160 + b * 11, RED) end end
			k.roof(k.At(x, 52.6, -160), 38, 38, { Skirt = 0.28 })
			if s < 0 then
				k.col(8, 3.8, x, 40.5, -160, rgb(156, 124, 62), M.Metal) k.disc(0.8, 4.4, x, 40, -160, rgb(130, 100, 50), M.Metal) k.box(1, 4, 1, x, 48.5, -160, DARK, M.Wood)
			else
				cylinder(9, 4.6, k.At(x, 43, -160) * rad(90, 0, 0), RED, M.Wood, k.Model) cylinder(9.3, 4.1, k.At(x, 43, -160) * rad(90, 0, 0), rgb(236, 220, 186), M.Fabric, k.Model)
				k.box(6, 2.6, 8, x, 36.8, -160, DARK, M.Wood)
			end
			for i = 0, 2 do k.tree(i == 1 and "Erable" or "Pin", s * (106 + i * 22), 21.6, -188 + i % 2 * 34, 1.4) end
			k.tree("Pin", s * 34, 21.6, -186, 1.3) k.lantern(s * 24, 21.6, -172)
		end
		k.stairs(0, 21.6, -158.6, 34, 24, 0.6, 1.4)

		-- 3. La cour des dix-huit arts : les pieux à gauche, la forêt des pagodes à droite
		k.terrace(-165, 165, -125, -20, 0, 36, ROCK, M.Rock)
		edge(164, 20, -124, 36) sides(164, -123, -22, 36)
		duel(k, d, rgb(216, 206, 186), rgb(150, 70, 40))
		for i = 0, 23 do k.col(2.5 + (i * 7 % 5) * 1.1, 0.9, -152 + i % 4 * 6.2, 36, -112 + math.floor(i / 4) * 6.4, WOOD) end
		for i = 0, 3 do k.dummy(k.At(-112 + i * 16, 36, -114)) end
		for i = 0, 1 do k.rack(k.At(-116 + i * 14, 36, -29)) end
		for i = 0, 14 do -- une pagode par ancien maître
			local x, z, h, w, y = 84 + i % 5 * 16 + rng:NextNumber(-2, 2), -104 + math.floor(i / 5) * 24, rng:NextInteger(3, 5), rng:NextNumber(4, 5.6), 36
			k.box(w + 2, 1.4, w + 2, x, y, z, k.Pal.Stone, M.Slate) y += 1.4
			for f = 1, h do
				local fw = w * (1 - f * 0.09)
				k.box(fw, 3, fw, x, y, z, rgb(178, 168, 150), M.Brick) k.box(fw + 1.6, 0.6, fw + 1.6, x, y + 3, z, rgb(120, 112, 102), M.Slate) y += 3.6
			end
			k.box(0.8, 2.4, 0.8, x, y, z, rgb(150, 140, 122), M.Slate)
		end
		for _, s in ipairs({ -1, 1 }) do for i = 0, 2 do k.banner(s * 45, 36, -112 + i * 38, 20, ({ "武", "禪", "力" })[i + 1], OCHRE, s < 0 and 180 or 0) end end
		k.stairs(0, 36, -45.2, 34, 18, 0.6, 1.4)

		-- 4. Le quartier des moines : dortoir à étage et réfectoire
		k.terrace(-165, 165, -20, 68, 0, 46.8, ROCK, M.Rock)
		edge(164, 20, -19, 46.8) sides(164, -18, 66, 46.8)
		k.hall(-116, 46.8, 25, -90, 68, 30, { H = 12, Floors = 2, Rooms = { "Dortoir" }, Sign = "Dortoir des moines" })
		k.hall(116, 46.8, 25, 90, 64, 30, { H = 15, Sign = "Réfectoire" })
		for _, s in ipairs({ -1, 1 }) do
			k.tree("Pin", s * 40, 46.8, 0, 1.6) k.tree("Erable", s * 62, 46.8, 54, 1.4) k.lantern(s * 24, 46.8, -10)
		end
		k.stairs(0, 46.8, 42.8, 34, 18, 0.6, 1.4)

		-- 5. La cour du silence : le grand brûle-encens entre la méditation et les hommes de bronze
		k.terrace(-165, 165, 68, 150, 0, 57.6, ROCK, M.Rock)
		edge(164, 20, 69, 57.6)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 164, 92, s * 164, 148, 57.6) end -- les ponts partent devant
		k.hall(-116, 57.6, 113, -90, 54, 28, { H = 13, Sign = "Salle du silence", Inside = function(cf, w, dd)
			for i = 0, 11 do k.put(2.8, 0.4, 2.8, cf * CF((i % 4 - 1.5) * w * 0.21, 0.2, (math.floor(i / 4) - 0.6) * dd * 0.24), rgb(176, 120, 60), M.Fabric, Q) end
			k.put(15, 9, 0.3, cf * CF(0, 6.4, dd * 0.46), rgb(240, 232, 212), M.Fabric, Q) k.ring(cf * CF(0, 6.4, dd * 0.44), 3.2, 0.5, DARK, M.Fabric, 18)
		end })
		k.hall(116, 57.6, 113, 90, 54, 28, { H = 15, Sign = "Hommes de bronze", Inside = function(cf, w)
			for i = 0, 2 do
				for _, s in ipairs({ -1, 1 }) do
					local at, BRONZE = cf * CF((i - 1) * w * 0.27, 0, s * 7.4) * rad(0, s > 0 and 0 or 180, 0), rgb(176, 122, 58)
					k.put(2.4, 3, 2.4, at * CF(0, 1.5, 0), DARK, M.Slate) k.put(2, 2.6, 1.2, at * CF(0, 6.6, 0), BRONZE, M.Metal) k.egg(1.5, 1.6, 1.5, at * CF(0, 8.8, 0), BRONZE, M.Metal)
					for _, q in ipairs({ -1, 1 }) do
						k.put(0.8, 2.4, 0.9, at * CF(q * 0.6, 4.2, q * -0.5) * rad(q * 14, 0, 0), BRONZE, M.Metal) k.put(0.7, 0.7, 2.6, at * CF(q * 1.3, 7 - q * 0.6, -1.3), BRONZE, M.Metal)
					end
				end
			end
		end })
		local b = rgb(104, 88, 58)
		k.disc(1.6, 9, 0, 57.6, 98, k.Pal.Stone, M.Slate) k.col(5.4, 5.6, 0, 61.4, 98, b, M.Metal) k.col(1.1, 6.6, 0, 66.4, 98, GOLD, M.Metal)
		for i = 0, 2 do local a = i / 3 * math.pi * 2 k.col(3, 0.9, math.cos(a) * 4.4, 59, 98 + math.sin(a) * 4.4, b, M.Metal) end
		for i = -1, 1 do k.box(0.35, 3.4, 0.35, i * 2, 67.4, 98, rgb(214, 120, 70), M.Neon, 0, Q):AddTag("Encens") end
		for _, s in ipairs({ -1, 1 }) do k.tree("Pin", s * 46, 57.6, 86, 1.6) k.tree("Pin", s * 46, 57.6, 138, 1.5) k.lion(s * 27, 57.6, 122, 0, 1.5) end
		k.stairs(0, 57.6, 124.8, 34, 18, 0.6, 1.4)

		-- 6. Les bâtiments utiles, puis la grotte où Bodhidharma regarda le mur
		k.terrace(-150, 150, 150, 246, 0, 68.4, ROCK, M.Rock)
		edge(149, 20, 151, 68.4) sides(149, 152, 238, 68.4)
		wing.library(k, d, "Pavillon des sutras") wing.alchemy(k, d, "Remèdes des moines") wing.forge(k, d, "Forge du bronze")
		wing.cave(k, d, 24, ROCK, { rgb(255, 200, 110), rgb(255, 214, 150) })
		for _, s in ipairs({ -1, 1 }) do k.tree("Pin", s * 36, 68.4, 166, 1.7) wing.incense(k, s * 30, 68.4, 200) end

		-- 7. Le Hall du Grand Héros : quarante marches, et le Bouddha d'or assis au fond
		k.terrace(-20, 92, 238, 302, 0, 92.4, ROCK, M.Rock)
		k.box(186, 1.4, 66, 0, 90.95, 270, k.Pal.Stone, M.Slate) k.box(181, 0.12, 61, 0, 92.32, 270, k.Pal.Floor, M.Cobblestone)
		k.stairs(0, 68.4, 194, 48, 40, 0.6, 1.1)
		edge(91, 27, 239, 92.4) sides(91, 240, 301, 92.4)
		k.hall(0, 92.4, 274, 0, 116, 40, { H = 24, Floors = 3, Base = 2.4, Top = true, Sign = "Hall du Grand Héros", Inside = function(cf, _, dd)
			local at = cf * CF(0, 0, dd * 0.24)
			for i = 0, 9 do k.egg(4.4, 3, 6, at * rad(0, i * 36, 0) * CF(0, 1.6, -5), rgb(214, 130, 120), M.Marble) end
			k.egg(15, 5, 10, at * CF(0, 4.4, 0), GOLD, M.Metal) k.egg(9.4, 11, 6.6, at * CF(0, 9.4, 0.6), GOLD, M.Metal) k.egg(5.2, 6, 5.2, at * CF(0, 16.4, 0), GOLD, M.Metal)
			k.egg(2.6, 2, 2.6, at * CF(0, 19.6, 0.2), rgb(60, 50, 80), M.Metal, Q) k.ring(at * CF(0, 14, 3.4), 7.4, 0.6, GOLD, M.Neon, 20)
			for _, s in ipairs({ -1, 1 }) do k.egg(3, 8, 3, at * CF(s * 5, 9.4, -0.6) * rad(18, 0, s * 14), GOLD, M.Metal) end
			k.put(14, 2.6, 2.6, at * CF(0, 1.3, -9.6), WOOD, M.WoodPlanks)
		end })
		for _, s in ipairs({ -1, 1 }) do k.brazier(s * 33, 92.4, 242, nil, 1.3) k.lion(s * 32, 68.4, 190, 0, 1.6) k.tree("Pin", s * 80, 92.4, 250, 1.5) end

		-- Deux pics reliés à la cour du silence : la grande pagode et l'ermitage
		wing.peak(k, 232, 62, 74, 27, ROCK, "Pin") k.pagoda(232, 74.6, 62, 17, 7)
		wing.peak(k, -230, 58, 68, 24, ROCK, "Erable") k.pavilion(-230, 68.6, 58, 14, 30)
		wing.rope(k, V3(164, 57.8, 80), V3(208, 74.6, 70), 6) wing.rope(k, V3(-164, 57.8, 80), V3(-209, 68.6, 67), 6)

		-- Le Bouddha de la falaise, visible depuis la route
		local at, S, S2 = k.At(0, 122, 352), rgb(172, 164, 150), rgb(150, 142, 130)
		local function e(w, h, dd, x, y, z, color, rx, rz) k.egg(w, h, dd, at * CF(x, y, z) * rad(rx, 0, rz), color or S, M.Rock) end
		k.put(150, 100, 40, at * CF(0, -24, 16), S2, M.Rock)
		for i = -4, 4 do e(18, 15, 20, i * 15, 27, -4 - (4 - math.abs(i)) * 1.6, i % 2 == 0 and S or S2) end
		e(112, 30, 50, 0, 41, 6) -- jambes croisées
		for _, s in ipairs({ -1, 1 }) do
			e(50, 22, 34, s * 30, 42, -4) e(22, 62, 26, s * 33, 77, 6, S, -8, s * 15) e(30, 15, 18, s * 13, 54, -14, S, 0, s * 12) e(6, 20, 9, s * 16.5, 127, 7) -- genoux, bras, mains, oreilles
			k.put(9, 1.6, 1.4, at * CF(s * 7, 131, -10.6) * rad(0, 0, s * -7), DARK, M.Rock, Q) k.put(8, 1, 1.2, at * CF(s * 7, 136, -11) * rad(0, 0, s * -12), S2, M.Rock, Q)
		end
		e(66, 72, 42, 0, 82, 8) e(20, 16, 18, 0, 113, 6) e(34, 40, 32, 0, 130, 5) e(5.6, 11, 6, 0, 127, -10.5) e(3, 3, 2, 0, 140, -10.6, rgb(214, 172, 80))
		k.put(9, 1.6, 1.4, at * CF(0, 119, -9.6), DARK, M.Rock, Q)
		e(35, 18, 33, 0, 145, 6, rgb(92, 88, 96)) e(15, 14, 15, 0, 156, 7, rgb(92, 88, 96))
		for i = -2, 2 do k.put(3, 60, 1.4, at * CF(i * 9, 82 - math.abs(i) * 4, -13 + math.abs(i) * 2.6) * rad(0, 0, i * 8 + 12), S2, M.Rock, Q) end
		k.ring(at * CF(0, 128, 18), 34, 3, GOLD, M.Metal, 32)
	end


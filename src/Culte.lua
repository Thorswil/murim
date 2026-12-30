	--------------------------------------------------------------
	-- Culte du Démon céleste : une vallée close, un rempart pourpre, et partout la Flamme divine
	--------------------------------------------------------------
	function build.Culte(k, d)
		local CRIMSON, IVORY, GOLD, LAVA, DARKRED = rgb(132, 34, 34), rgb(222, 206, 178), rgb(206, 158, 66), rgb(255, 96, 34), rgb(74, 28, 30)
		local ROCK, FIRE = rgb(128, 104, 92), rgb(255, 150, 70)
		for _, q in ipairs({ { 0, 520, 420, 190 }, { -225, 440, 330, 135 }, { 232, 440, 350, 135 }, { -335, 270, 270, 105 }, { 335, 260, 280, 105 }, { -345, 60, 200, 82 }, { 350, 40, 210, 82 }, { -335, -130, 150, 64 }, { 335, -140, 160, 64 } }) do k.mount(q[1], q[2], q[3], q[4], M.Basalt, M.Sandstone) end
		for i = 0, 11 do if i < 6 or i > 8 then k.spike((i % 2 == 0 and 1 or -1) * rng:NextNumber(238, 280), -290 + i * 44, rng:NextNumber(45, 120), rng:NextNumber(8, 15), M.Sandstone) end end
		local function edge(...) wing.edge(k, ...) end
		local function sides(...) wing.sides(k, ...) end
		-- La Flamme divine : le seul symbole du Culte. at : son pied ; s : sa taille
		local function flame(at, s)
			local function tongue(w, h, dd, x, y, turn, color) return k.egg(w * s, h * s, dd * s, at * CF(x * s, y * s, 0) * rad(0, 0, turn), color, M.Neon, Q) end
			tongue(9.6, 13, 3.6, 0, 6.5, 0, rgb(255, 88, 26)) tongue(4.4, 13, 3, 0.7, 14, -7, rgb(255, 88, 26))
			tongue(3.6, 11, 3, -3.6, 9, 9, rgb(255, 104, 30)) tongue(3.6, 9, 3, 3.9, 7.6, -12, rgb(255, 104, 30))
			tongue(6.4, 9.4, 4.6, 0, 5.4, 0, rgb(255, 176, 54)) tongue(2.8, 8, 4, 0.4, 10, -6, rgb(255, 176, 54))
			return tongue(3.4, 6.4, 5.6, 0, 4.2, 0, rgb(255, 242, 206))
		end

		-- 1. Le chemin des fidèles, puis le fleuve de feu
		k.box(500, 1, 74, 0, 0, -283, rgb(116, 98, 88), M.Sandstone)
		k.box(500, 0.5, 44, 0, 0, -226, LAVA, M.CrackedLava, 0, { Name = "Lave" })
		for i = -2, 2 do k.glow(k.box(1, 0.2, 1, i * 90, 0.5, -226, LAVA, M.Neon, 0, Q), rgb(255, 110, 50), 50, 1) end
		k.box(500, 1, 560, 0, 0, 76, rgb(112, 96, 88), M.Sandstone)
		k.arch(0, 1, -306, 0, 24, 30, "聖火")
		for i = 0, 2 do for _, s in ipairs({ -1, 1 }) do -- des stèles d'ivoire, chacune sa flamme
			local at = k.At(s * 24, 1, -294 + i * 18)
			k.put(5, 11, 3, at * CF(0, 5.5, 0), IVORY, M.Marble) k.put(6, 1.2, 4, at * CF(0, 11.6, 0), GOLD, M.Metal) flame(at * CF(0, 12, 0), 0.4)
		end end
		k.box(24, 1.2, 52, 0, 1, -226, rgb(150, 132, 118), M.Slate)
		for _, s in ipairs({ -1, 1 }) do k.box(1.4, 3, 52, s * 12, 1, -226, IVORY, M.Marble) for i = 0, 2 do k.brazier(s * 13, 4, -248 + i * 22, FIRE, 0.7) end end

		-- 2. Le rempart, et la Flamme au-dessus de la porte : on la voit avant tout le reste
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 48, -186, s * 214, -186, 34, 1, 9) k.wall(s * 214, -186, s * 214, 250, 28, 1, 8)
			for _, x in ipairs({ 116, 214 }) do
				k.box(24, 48, 24, s * x, 1, -186, rgb(142, 60, 50), M.Brick) k.box(25, 2.4, 25, s * x, 34, -186, IVORY, M.Marble) k.box(28, 2, 28, s * x, 49, -186, GOLD, M.Wood)
				k.spire(k.At(s * x, 52, -186), 34, { Steep = 1.2, Tip = GOLD })
				flame(k.At(s * x, 12, -198.6), 0.8)
			end
		end
		do
			local at = k.At(0, 1, -186)
			for _, s in ipairs({ -1, 1 }) do
				k.put(36, 60, 20, at * CF(s * 32, 30, 0), rgb(142, 60, 50), M.Brick)
				for i = 0, 1 do k.put(37, 2.4, 21, at * CF(s * 32, 14 + i * 26, 0), IVORY, M.Marble) end
				k.put(8, 34, 0.8, at * CF(s * 34, 24, -10.6), CRIMSON, M.Fabric) k.put(8.6, 1.4, 1.4, at * CF(s * 34, 41.6, -10.8), GOLD, M.Metal) flame(at * CF(s * 34, 22, -11.2), 0.42)
				k.brazier(s * 19, 1, -201, FIRE, 1.6)
			end
			k.put(28, 30, 20, at * CF(0, 45, 0), rgb(142, 60, 50), M.Brick)
			cylinder(1.4, 17, at * CF(0, 45, -10.6) * rad(90, 0, 0), GOLD, M.Metal, k.Model) cylinder(1.6, 15.4, at * CF(0, 45, -10.8) * rad(90, 0, 0), DARKRED, M.Marble, k.Model)
			k.glow(flame(at * CF(0, 33, -12.4), 1.22), FIRE, 60, 1.2)
			k.put(100, 4, 24, at * CF(0, 63, 0), GOLD, M.Wood) k.roof(at * CF(0, 66, 0), 92, 34, { Tip = GOLD })
		end
		k.stairs(0, 1, -160, 36, 36, 0.6, 1.4)

		-- 3. La cour du serment
		k.terrace(-165, 165, -109.6, -5, 1, 22.6, ROCK, M.Sandstone)
		edge(164, 21, -108, 22.6) sides(164, -107, -7, 22.6)
		duel(k, d, rgb(206, 188, 160), CRIMSON)
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 2 do
				local z = -96 + i * 36
				k.col(22, 2, s * 56, 22.6, z, IVORY, M.Marble) k.col(1.6, 3, s * 56, 44.6, z, GOLD, M.Metal) flame(k.At(s * 56, 45.6, z), 0.7)
				k.banner(s * 74, 22.6, z, 26, ({ "聖", "火", "天" })[i + 1], CRIMSON, s < 0 and 180 or 0)
			end
			for i = 0, 6 do k.sword(k.At(s * (96 + i % 4 * 16), 22.4, -88 + math.floor(i / 4) * 40) * rad(i % 3 * 9 - 9, i * 50, i % 2 * 10 - 5), 9 + i % 3 * 2, rgb(150, 146, 150), DARKRED) end
			k.rack(k.At(s * 157, 22.6, -36) * rad(0, s * 90, 0)) for i = 0, 1 do k.dummy(k.At(s * (100 + i * 20), 22.6, -20)) end
		end
		k.stairs(0, 22.6, -30.2, 34, 18, 0.6, 1.4)

		-- 4. Les fidèles vivent ici : dortoir à étage, réfectoire
		k.terrace(-165, 165, -5, 79, 1, 33.4, ROCK, M.Sandstone)
		edge(164, 20, -4, 33.4) sides(164, -3, 77, 33.4)
		k.hall(-114, 33.4, 37, -90, 68, 32, { H = 13, Floors = 2, Rooms = { "Dortoir" }, Sign = "Dortoir des fidèles" })
		k.hall(114, 33.4, 37, 90, 68, 32, { H = 15, Sign = "Réfectoire" })
		for _, s in ipairs({ -1, 1 }) do k.lantern(s * 24, 33.4, 6) k.tree("Erable", s * 48, 33.4, 14, 1.5) k.tree("Erable", s * 52, 33.4, 64, 1.4) end
		k.stairs(0, 33.4, 53.8, 34, 18, 0.6, 1.4)

		-- 5. La cour de la Flamme : l'autel où l'on prie, matin et soir, le feu et celui qui le porte
		k.terrace(-165, 165, 79, 175, 1, 44.2, ROCK, M.Sandstone)
		edge(164, 20, 80, 44.2)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 164, 102, s * 164, 173, 44.2) end -- les ponts partent devant
		k.box(110, 0.12, 60, 0, 44.12, 112, rgb(196, 176, 150), M.Marble)
		k.disc(1, 15, 0, 44.2, 116, IVORY, M.Marble) k.disc(1, 12.4, 0, 45.2, 116, CRIMSON, M.Marble) k.disc(1, 9.8, 0, 46.2, 116, IVORY, M.Marble)
		k.col(4, 3.4, 0, 47.2, 116, GOLD, M.Metal) k.col(2.4, 7.6, 0, 51.2, 116, rgb(150, 104, 50), M.Metal) k.disc(0.5, 7, 0, 53.4, 116, rgb(255, 130, 50), M.Neon)
		do
			local heart = flame(k.At(0, 53, 116), 1.35)
			heart:AddTag("Encens") k.glow(heart, FIRE, 60, 1.3)
			local f = Instance.new("Fire")
			f.Size, f.Heat, f.Color, f.SecondaryColor, f.Parent = 24, 18, rgb(255, 170, 80), rgb(200, 50, 20), heart
			for i = 0, 7 do -- huit porteurs de lampes, agenouillés en cercle
				local a = i / 8 * math.pi * 2 + math.pi / 8
				local at = CFrame.lookAt((k.At(math.sin(a) * 21, 44.2, 116 + math.cos(a) * 21)).Position, (k.At(0, 44.2, 116)).Position)
				k.egg(3.6, 3, 4.6, at * CF(0, 1.5, 0.4), i % 2 == 0 and CRIMSON or DARKRED, M.Marble) k.egg(2.8, 4.4, 2.4, at * CF(0, 4, 0.3) * rad(-14, 0, 0), i % 2 == 0 and CRIMSON or DARKRED, M.Marble) k.egg(1.7, 2, 1.7, at * CF(0, 6.9, -0.4), IVORY, M.Marble)
				k.egg(1.1, 1.6, 1.1, at * CF(0, 4.6, -2.2), rgb(255, 180, 80), M.Neon, Q)
			end
		end
		k.hall(-116, 44.2, 132, -90, 56, 30, { H = 15, Sign = "Salle du serment", Inside = function(cf, w, dd)
			k.put(14, 2.4, 4, cf * CF(0, 1.2, dd * 0.34), IVORY, M.Marble) flame(cf * CF(0, 2.4, dd * 0.34), 0.5)
			k.put(18, 10, 0.4, cf * CF(0, 6.6, dd * 0.46), CRIMSON, M.Fabric)
			for i = 0, 9 do k.put(2.8, 0.4, 2.8, cf * CF((i % 5 - 2) * w * 0.16, 0.2, (math.floor(i / 5) - 0.7) * dd * 0.26), i % 2 == 0 and CRIMSON or GOLD, M.Fabric, Q) end
		end })
		k.hall(116, 44.2, 132, 90, 56, 30, { H = 15, Room = "Exercice", Sign = "Salle des lames" })
		for _, s in ipairs({ -1, 1 }) do k.lion(s * 30, 44.2, 164, 0, 1.4) k.lantern(s * 24, 44.2, 88) end
		k.stairs(0, 44.2, 149.8, 32, 18, 0.6, 1.4)

		-- 6. Les bâtiments utiles, puis la grotte
		k.terrace(-150, 150, 175, 271, 1, 55, ROCK, M.Sandstone)
		edge(149, 19, 176, 55) sides(149, 177, 263, 55)
		wing.library(k, d, "Écrits interdits") wing.alchemy(k, d, "Alchimie du feu") wing.forge(k, d, "Forge de la Flamme")
		wing.cave(k, d, 28.8, ROCK, { rgb(255, 120, 60), rgb(255, 190, 110) })
		for _, s in ipairs({ -1, 1 }) do k.tree("Erable", s * 36, 55, 191, 1.6) wing.incense(k, s * 30, 55, 217) end

		-- 7. Le palais du Démon céleste
		k.terrace(-20, 96, 263, 327, 1, 83.8, ROCK, M.Sandstone)
		k.box(194, 1.4, 66, 0, 82.35, 295, k.Pal.Stone, M.Slate) k.box(189, 0.12, 61, 0, 83.72, 295, rgb(196, 176, 150), M.Marble)
		k.stairs(0, 55, 215, 48, 48, 0.6, 1)
		edge(95, 27, 264, 83.8) sides(95, 265, 326, 83.8)
		k.hall(0, 83.8, 299, 0, 118, 42, { H = 22, Floors = 3, Base = 2.4, Lamp = FIRE, Top = true, Sign = "Palais du Démon céleste", Inside = function(cf, w, dd)
			local at = cf * CF(0, 0, dd * 0.24)
			k.put(26, 1.4, 8, at * CF(0, 0.7, 0), IVORY, M.Marble) k.put(20, 11, 0.6, at * CF(0, 7, 4), CRIMSON, M.Fabric)
			k.glow(flame(at * CF(0, 1.4, 1), 0.7), FIRE, 34, 0.8)
			for _, s in ipairs({ -1, 1 }) do for i = 0, 1 do local p = cf * CF(s * w * 0.2, 0, -dd * 0.26 + i * 10) k.put(1.2, 4, 1.2, p * CF(0, 2, 0), GOLD, M.Metal) flame(p * CF(0, 4, 0), 0.24) end end
		end })
		for _, s in ipairs({ -1, 1 }) do k.brazier(s * 33, 83.8, 266, FIRE, 1.6) k.lion(s * 32, 55, 211, 0, 1.6) k.banner(s * 74, 83.8, 267, 28, "火", CRIMSON, s < 0 and 180 or 0) end

		-- Deux pics : la tour des veilleurs et l'ermitage des anciens
		wing.peak(k, 240, 45, 62, 29, ROCK, "Erable") k.pagoda(240, 62.6, 45, 13, 4) wing.peak(k, -238, 45, 62, 26, ROCK, "Erable") k.pavilion(-238, 62.6, 45, 14, 30)
		wing.rope(k, V3(164, 44.4, 90), V3(212, 62.6, 57), 6) wing.rope(k, V3(-164, 44.4, 90), V3(-215, 62.6, 57), 6)

		-- Dans la falaise, le premier Démon céleste, un homme et non un monstre, porte la Flamme au-dessus de la vallée
		local at, S, S2 = k.At(0, 104, 366), rgb(186, 160, 134), rgb(162, 134, 112)
		k.put(150, 100, 40, at * CF(0, -34, 16), S2, M.Sandstone)
		k.put(62, 84, 30, at * CF(0, 56, 4), S, M.Sandstone) k.put(76, 40, 36, at * CF(0, 34, 4), S2, M.Sandstone) k.egg(92, 38, 42, at * CF(0, 100, 4), S, M.Sandstone)
		for i = -2, 2 do k.put(3, 78, 1.6, at * CF(i * 11, 54, -12) * rad(0, 0, i * -3), S2, M.Sandstone, Q) end
		k.put(64, 5, 33, at * CF(0, 58, 3), GOLD, M.Metal)
		for _, s in ipairs({ -1, 1 }) do
			k.put(20, 44, 22, at * CF(s * 38, 80, -4) * rad(-24, 0, s * 12), S, M.Sandstone) k.put(17, 17, 44, at * CF(s * 23, 72, -26) * rad(-14, s * 34, 0), S2, M.Sandstone) k.egg(16, 8, 16, at * CF(s * 7, 82, -44) * rad(0, 0, s * 16), S, M.Sandstone)
			k.put(8, 1.4, 1.4, at * CF(s * 6.6, 134, -13.4) * rad(0, 0, s * -8), DARKRED, M.Sandstone, Q) k.put(5, 46, 5, at * CF(s * 16, 118, 2) * rad(0, 0, s * 6), rgb(84, 62, 58), M.Slate)
		end
		k.egg(18, 20, 18, at * CF(0, 114, 2), S, M.Sandstone) k.egg(31, 38, 30, at * CF(0, 132, 2), S, M.Sandstone) k.egg(5, 10, 5, at * CF(0, 130, -12.6), S, M.Sandstone) k.put(8, 1.2, 1.4, at * CF(0, 122.6, -11.6), DARKRED, M.Sandstone, Q)
		k.egg(35, 25, 32, at * CF(0, 144, 5), rgb(84, 62, 58), M.Slate) k.put(24, 5, 24, at * CF(0, 154, 3), GOLD, M.Metal)
		for i = -1, 1 do k.put(4, 15 - math.abs(i) * 4, 4, at * CF(i * 8, 161 - math.abs(i) * 2, -5) * rad(0, 0, i * -10), GOLD, M.Metal) end
		k.glow(flame(at * CF(0, 82, -44), 1.5), FIRE, 60, 1.4)
		k.ring(at * CF(0, 134, 22), 36, 3, GOLD, M.Metal, 28)
	end


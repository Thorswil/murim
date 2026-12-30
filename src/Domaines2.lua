	--------------------------------------------------------------
	-- Les quinze autres maisons du murim
	--------------------------------------------------------------
	-- Dalle générale, enceinte percée d'une porte
	local function ground(k, w, d, z, color, material) k.box(w, 0.6, d, 0, 0, z or 0, color, material or M.Cobblestone) end
	local function fence(k, x, z0, z1, h, gap, thick, back)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * gap, z0, s * x, z0, h, 0.6, thick)
			k.wall(s * x, z0, s * x, z1, h, 0.6, thick)
		end
		-- Au fond, le mur s'arrête de chaque côté de la terrasse, s'il y en a une
		for _, s in ipairs({ -1, 1 }) do if (back or 0) < x then k.wall(s * (back or 0), z1, s * x, z1, h, 0.6, thick) end end
	end
	-- Statue debout ou assise, faite d'œufs et de blocs. s : échelle
	local function statue(k, at, s, robe, skin, o)
		o = o or {}
		local function e(w, h, d, x, y, z, c, m) return k.egg(w * s, h * s, d * s, at * CF(x * s, y * s, z * s), c, m or o.Mat or M.Marble) end
		if o.Sit then
			e(9, 3.4, 7, 0, 1.6, -0.6, robe)
		else
			k.put(5.4 * s, 9 * s, 4 * s, at * CF(0, 4.5 * s, 0), robe, o.Mat or M.Marble)
		end
		local up = o.Sit and 2 or 8
		e(6.4, 8, 4.6, 0, up + 3.4, 0, robe)
		e(3, 3.4, 3, 0, up + 9, -0.2, skin)
		e(1.4, 1.6, 1.4, 0, up + 11, 0.1, o.Hair or skin)
		for _, q in ipairs({ -1, 1 }) do
			k.put(1.7 * s, 5.6 * s, 1.8 * s, at * CF(q * 3.2 * s, (up + 4) * s, -0.6 * s) * rad(o.Arm or 34, 0, q * 12), robe:Lerp(WHITE, 0.08), o.Mat or M.Marble)
			e(1.5, 1.5, 1.5, q * 2.6, up + 2, -2.8, skin)
		end
	end
	local function row(n, f) for i = 0, n - 1 do f(i, n == 1 and 0 or i / (n - 1) - 0.5) end end
	local function smoke(target, size, rise, opacity, color)
		local s = Instance.new("Smoke")
		s.Opacity, s.RiseVelocity, s.Size, s.Color = opacity or 0.12, rise or 4, size, color or rgb(230, 230, 235)
		s.Parent = target
	end

	-- Wudang : trois terrasses taillées dans le sommet, la cour du Taiji, le palais d'or
	function build.Wudang(k, d)
		local INK, SNOW, GOLD = rgb(34, 40, 46), rgb(232, 234, 230), rgb(214, 170, 70)
		for _, q in ipairs({ { 0, 420, 250, 190 }, { -290, 250, 170, 110 }, { 290, 240, 190, 110 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Snow) end
		for i, q in ipairs({ { -262, 40, 60, 24 }, { 262, -30, 84, 26 }, { -258, -120, 44, 20 }, { 258, 130, 110, 24 } }) do k.spike(q[1], q[2], q[3], q[4]) k.tree("Pin", q[1], q[3] - 0.5, q[2], 1.6) end
		ground(k, 400, 250, -110, rgb(168, 170, 168))
		k.gate(0, 0, -226, 0, 24, 24, "Wudang", 2)
		fence(k, 198, -226, 41, 13, 40, nil, 150)
		-- Le Taiji géant de la cour
		duel(k, d, SNOW, INK)
		local a = d.Arena
		for i = 0, 12 do local t = math.pi * i / 12 k.disc(0.5, 4 + 9.5 * math.sin(t), a.X + (t / math.pi - 0.5) * 34, a.Y - 0.24, a.Z - 6 * math.sin(t * 2) , INK, M.Marble) end
		k.disc(0.5, 3, a.X - 12, a.Y - 0.2, a.Z - 2, SNOW, M.Marble) k.disc(0.5, 3, a.X + 13, a.Y - 0.2, a.Z + 5, INK, M.Marble)
		for _, s in ipairs({ -1, 1 }) do
			k.hall(s * 138, 0.6, -120, s * 90, 84, 32, { H = 13, Floors = 2, Sign = s < 0 and "Salle des mains souples" or "Salle des épées" })
			k.pagoda(s * 160, 0.6, -196, 16, 5)
			for i = 0, 3 do k.tree("Pin", s * (52 + i % 2 * 14), 0.6, -190 + i * 34, 1.5) k.lantern(s * 22, 0.6, -196 + i * 26) end
			-- Grues de bronze
			local c = k.At(s * 34, 0.6, -34)
			k.put(5, 3, 5, c * CF(0, 1.5, 0), INK, M.Slate) k.col(7, 0.24, s * 34, 3.6, -34, GOLD, M.Metal) k.egg(3, 3, 6, c * CF(0, 11, 0), GOLD, M.Metal) k.put(0.7, 6, 0.7, c * CF(0, 14, -2.6) * rad(20, 0, 0), GOLD, M.Metal) k.egg(1.3, 1.3, 2.6, c * CF(0, 17, -4), GOLD, M.Metal)
		end
		k.stairs(0, 0.6, -8, 44, 32, 0.6, 1.5)
		k.terrace(-150, 150, 40, 210, 0.6, 19.8, rgb(120, 122, 120))
		for _, s in ipairs({ -1, 1 }) do
			k.rail(s * 24, 42, s * 148, 42, 19.8)
			k.hall(s * 104, 19.8, 92, s * 90, 60, 28, { H = 12, Sign = s < 0 and "Encens" or "Herbes" })
			k.brazier(s * 20, 19.8, 60, nil, 1.4)
			for i = 0, 2 do k.tree("Pin", s * 60, 19.8, 60 + i * 40, 1.3) end
		end
		k.stairs(0, 19.8, 92, 40, 20, 0.6, 1.4)
		k.terrace(-70, 70, 120, 206, 19.8, 31.8, rgb(108, 110, 110))
		k.hall(0, 31.8, 164, 0, 84, 40, { H = 17, Floors = 3, Base = 3, Top = true, Sign = "Palais d'or", Inside = function(cf)
			statue(k, cf * CF(0, 0, 11), 1.1, GOLD, GOLD, { Mat = M.Metal })
			for i = 0, 2 do k.put(16 - i * 4, 1, 10 - i * 2, cf * CF(0, i - 0.4, 11), INK, M.Marble) end
		end })
	end

	-- Kunlun : citadelle blanche sous la neige, lame géante prise dans la glace
	function build.Kunlun(k, d)
		local ICE, BLUE = rgb(176, 214, 238), rgb(74, 112, 158)
		for _, q in ipairs({ { 0, 400, 330, 200 }, { -300, 200, 240, 130 }, { 300, 190, 260, 130 }, { -330, -60, 150, 90 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Snow) end
		ground(k, 420, 440, 0, rgb(236, 242, 248), M.Snow)
		k.gate(0, 0, -226, 0, 22, 26, "Kunlun", 2)
		fence(k, 206, -226, 214, 15, 38, 3)
		k.box(20, 0.2, 190, 0, 0.55, -130, rgb(196, 206, 216), M.Slate)
		duel(k, d, rgb(226, 236, 244), BLUE)
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 5 do
				local h = 10 + (i * 5 % 4) * 7
				for n = 0, 2 do k.put(4 - n, h - n * 3, 4 - n, k.At(s * (186 - n * 6), h / 2 - 1, -190 + i * 34 + n * 3) * rad(n * 8 - 6, n * 40, s * (6 + n * 5)), ICE, M.Glacier, { Transparency = 0.15 }) end
			end
			k.hall(s * 132, 0.6, -96, s * 90, 84, 32, { H = 14, Floors = 2, Sign = s < 0 and "Salle du vent" or "Salle des sabres" })
			k.pavilion(s * 74, 0.6, 10, 14)
			k.hall(s * 136, 0.6, 60, s * 90, 64, 30, { H = 12, Sign = s < 0 and "Dortoir" or "Réfectoire" })
			for i = 0, 4 do k.tree("Pin", s * (46 + i % 2 * 12), 0.6, -190 + i * 30, 1.3) k.lantern(s * 15, 0.6, -190 + i * 30) end
		end
		-- L'épée du fondateur, que personne n'a sortie de la glace
		k.egg(34, 22, 30, k.At(0, 4, 24), ICE, M.Glacier, { Transparency = 0.2 })
		k.sword(k.At(0, 3, 24) * rad(4, 0, 7), 64, rgb(214, 226, 236), BLUE, rgb(150, 215, 255))
		k.stairs(0, 0.6, 62, 46, 30, 0.6, 1.4)
		k.terrace(-110, 110, 104, 204, 0.6, 18.6, rgb(150, 160, 172))
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 25, 106, s * 108, 106, 18.6) k.pagoda(s * 82, 18.6, 160, 20, 6) end
		k.hall(0, 18.6, 160, 0, 88, 42, { H = 18, Floors = 3, Base = 3, Top = true, Sign = "Palais des Neuf Cieux" })
	end

	-- Emei : lotus, éléphant blanc et sommet d'or
	function build.Emei(k, d)
		local GOLD, PINK, JADE = rgb(222, 176, 74), rgb(240, 180, 200), rgb(150, 200, 176)
		for _, q in ipairs({ { 0, 400, 260, 180 }, { -290, 210, 200, 120 }, { 290, 200, 180, 120 } }) do k.mount(q[1], q[2], q[3], q[4], M.LeafyGrass, M.Rock) end
		ground(k, 380, 430, 0, rgb(214, 206, 196))
		k.gate(0, 0, -222, 0, 20, 20, "Emei", 2)
		fence(k, 186, -222, 212, 11, 34)
		duel(k, d, rgb(250, 240, 242), PINK)
		for _, s in ipairs({ -1, 1 }) do
			-- Bassins aux lotus et leur pont
			k.box(64, 0.9, 74, s * 78, 0, -176, rgb(200, 196, 188), M.Marble)
			k.box(60, 0.5, 70, s * 78, 0.55, -176, rgb(96, 170, 180), M.Glass)
			for i = 0, 8 do
				local x, z = s * (56 + i % 3 * 22), -200 + math.floor(i / 3) * 24
				k.disc(0.2, 3, x, 1, z, rgb(80, 146, 90), M.Grass).CanCollide = false
				for p = 0, 5 do k.egg(1, 2.6, 0.7, k.At(x, 2.2, z, p * 60) * CF(0, 0, -0.9) * rad(-34, 0, 0), PINK, M.SmoothPlastic, Q) end
			end
			k.hall(s * 124, 0.6, -76, s * 90, 76, 30, { H = 12, Floors = 2, Sign = s < 0 and "Salle des aiguilles" or "Salle des sutras" })
			k.hall(s * 124, 0.6, 30, s * 90, 60, 28, { H = 11, Sign = s < 0 and "Dortoir" or "Thé" })
			for i = 0, 6 do k.tree("Prunier", s * (42 + i % 2 * 12), 0.6, -130 + i * 26, 1.2) end
		end
		-- L'éléphant blanc à six défenses
		local at = k.At(0, 0.6, -6)
		k.put(26, 4, 36, at * CF(0, 2, 0), rgb(196, 190, 182), M.Marble)
		k.egg(18, 16, 28, at * CF(0, 18, 2), WHITE, M.Marble) k.egg(13, 13, 13, at * CF(0, 23, -14), WHITE, M.Marble)
		for _, s in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -7, 10 }) do cylinder(11, 2.7, at * CF(s * 5, 9, z), WHITE, M.Marble, k.Model) end
			k.egg(2, 10, 8, at * CF(s * 8, 23, -12) * rad(0, s * 24, 0), rgb(246, 226, 226), M.Marble)
			for i = 0, 2 do k.put(0.8, 0.8, 6, at * CF(s * (2.6 + i * 1.2), 18.6, -21) * rad(14 - i * 8, s * -8, 0), GOLD, M.Metal) end
			k.egg(1, 1, 1, at * CF(s * 4.4, 25, -19), DARK, M.Marble, Q)
		end
		for i = 0, 5 do cylinder(4, 1.9 - i * 0.2, at * CF(0, 20 - i * 3, -20.5 - math.sin(i * 0.6) * 2) * rad(-14 + i * 6, 0, 0), WHITE, M.Marble, k.Model) end
		k.put(12, 1, 14, at * CF(0, 26, 3), rgb(200, 60, 90), M.Fabric) statue(k, at * CF(0, 27, 3), 0.9, GOLD, GOLD, { Sit = true, Mat = M.Metal })
		k.stairs(0, 0.6, 48, 40, 26, 0.6, 1.4)
		k.terrace(-96, 96, 84, 206, 0.6, 16.2, rgb(178, 170, 160))
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 22, 86, s * 94, 86, 16.2) k.pavilion(s * 70, 16.2, 116, 12) k.brazier(s * 18, 16.2, 100, nil, 1.2) end
		local top = k.hall(0, 16.2, 150, 0, 80, 40, { H = 16, Floors = 2, Base = 3, Top = true, Sign = "Sommet d'or" })
		k.disc(1.4, 9, 0, top - 2, 150, GOLD, M.Metal) k.ring(k.At(0, top + 22, 150), 17, 1.4, GOLD, M.Metal)
		statue(k, k.At(0, top - 1, 150), 2, GOLD, GOLD, { Mat = M.Metal })
		local _ = JADE
	end

	-- Kongtong : falaises d'ocre, sept cercles de poteaux, le grand poing
	function build.Kongtong(k, d)
		local ROCK, OCHRE = rgb(150, 96, 66), rgb(186, 120, 74)
		for _, q in ipairs({ { 0, 390, 220, 170 }, { -280, 190, 200, 120 }, { 280, 180, 170, 110 }, { -270, -60, 120, 70 } }) do k.mount(q[1], q[2], q[3], q[4], M.Sandstone) end
		for i, q in ipairs({ { 236, -90, 70, 22 }, { 240, 20, 100, 24 } }) do k.spike(q[1], q[2], q[3], q[4], M.Sandstone) k.tree("Pin", q[1], q[3] - 0.5, q[2], 1.2) end
		ground(k, 360, 400, 0, rgb(168, 134, 100), M.Sandstone)
		k.arch(0, 0.6, -206, 0, 26, 28, "Kongtong")
		for _, s in ipairs({ -1, 1 }) do k.wall(s * 46, -204, s * 178, -204, 14, 0.6, 4) k.wall(s * 178, -204, s * 178, 190, 14, 0.6, 4) k.lion(s * 32, 0.6, -200, 0, 1.2) end
		duel(k, d, OCHRE, ROCK)
		-- Le poing de pierre qui sort de terre
		local at = k.At(0, 0.6, 26)
		k.put(26, 5, 26, at * CF(0, 2.5, 0), ROCK:Lerp(DARK, 0.3), M.Slate)
		k.put(15, 26, 15, at * CF(0, 17, 0), ROCK, M.Sandstone) k.put(18, 4, 18, at * CF(0, 26, 0), rgb(120, 40, 34), M.Fabric)
		k.put(24, 20, 20, at * CF(0, 40, 0), OCHRE, M.Sandstone)
		for i = 0, 3 do k.egg(6.6, 11, 8, at * CF(-9 + i * 6, 44, -10), OCHRE:Lerp(WHITE, 0.06), M.Sandstone) k.egg(6.2, 8, 7, at * CF(-9 + i * 6, 36, -10), OCHRE, M.Sandstone) end
		k.egg(17, 6.4, 7, at * CF(3, 32, -12) * rad(0, 0, 10), OCHRE, M.Sandstone)
		-- Sept cercles de poteaux
		for c = 0, 6 do
			local cx, cz = (c % 2 == 0 and -1 or 1) * (92 + c % 3 * 22), -160 + c * 34
			k.disc(0.3, 12, cx, 0.55, cz, rgb(120, 84, 60), M.Ground)
			for i = 0, 6 do local t = i / 7 * 6.28 k.col(4 + c * 0.7, 0.8, cx + math.cos(t) * 9, 0.6, cz + math.sin(t) * 9, WOOD) end
		end
		for _, s in ipairs({ -1, 1 }) do
			k.hall(s * 136, 0.6, 120, s * 90, 70, 30, { H = 12, Floors = 2, Sign = s < 0 and "Salle des os" or "Salle des tendons" })
			for i = 0, 3 do k.brazier(s * 26, 0.6, -186 + i * 26, nil, 1.1) end
		end
		k.stairs(0, 0.6, 66, 50, 20, 0.6, 1.5)
		k.terrace(-90, 90, 96, 190, 0.6, 12.6, ROCK, M.Sandstone)
		k.hall(0, 12.6, 146, 0, 86, 40, { H = 17, Floors = 2, Base = 2.4, Top = true, Sign = "Salle des Sept Blessures" })
	end

	-- Qingcheng : pavillons de bois sombre, ruisseau, cascade et pins
	function build.Qingcheng(k, d)
		local MOSS, WATER = rgb(110, 134, 96), rgb(110, 180, 186)
		for _, q in ipairs({ { 0, 380, 230, 170 }, { -280, 160, 160, 110 }, { 280, 170, 180, 110 } }) do k.mount(q[1], q[2], q[3], q[4], M.LeafyGrass) end
		ground(k, 350, 390, 0, MOSS, M.Grass)
		k.box(16, 0.2, 330, 0, 0.55, -30, rgb(150, 148, 138), M.Cobblestone)
		k.arch(0, 0.6, -198, 0, 20, 24, "Qingcheng")
		fence(k, 172, -198, 192, 8, 36)
		duel(k, d, rgb(206, 214, 200), rgb(70, 104, 80))
		-- Le ruisseau traverse la cour ; deux ponts de bois
		for _, s in ipairs({ -1, 1 }) do
			k.box(150, 0.3, 12, s * 86, 0.5, -16, WATER, M.Glass) k.box(12, 0.3, 150, s * 160, 0.52, 60, WATER, M.Glass)
			k.box(12, 0.8, 16, s * 60, 0.6, -16, WOOD, M.WoodPlanks)
			for i = 0, 8 do k.egg(4, 2.4, 4, k.At(s * (24 + i * 16), 0.7, i % 2 == 0 and -23 or -9), rgb(130, 134, 126), M.Rock) end
			k.hall(s * 116, 0.6, -110, s * 90, 64, 28, { H = 11, Sign = s < 0 and "Bois et vent" or "Lames fines" })
			k.hall(s * 104, 0.6, 60, s * 90, 58, 28, { H = 11, Floors = 2, Sign = s < 0 and "Dortoir" or "Remèdes" })
			for i = 0, 9 do k.tree(i % 3 == 0 and "Bambou" or "Pin", s * (30 + i * 7 % 40), 0.6, -180 + i * 34, 1.3) end
			for i = 0, 5 do k.lantern(s * 11, 0.6, -186 + i * 34) end
			k.pavilion(s * 58, 0.6, -62, 11)
		end
		-- La cascade derrière le palais
		for i = 0, 2 do k.put(46 - i * 8, 36, 14, k.At(0, 18 + i * 30, 176 + i * 9), rgb(118, 122, 112), M.Rock) end
		local fall = k.put(14, 92, 2, k.At(0, 46, 167) * rad(-7, 0, 0), rgb(200, 236, 240), M.Glass, { Transparency = 0.25, CanCollide = false })
		k.disc(0.5, 24, 0, 0.5, 150, WATER, M.Glass) smoke(fall, 10, 1, 0.08)
		k.hall(0, 0.6, 84, 0, 74, 34, { H = 14, Floors = 3, Base = 3, Top = true, Sign = "Palais de l'Aube claire" })
	end

	-- Zhongnan : tout est droit, tout est compté
	function build.Zhongnan(k, d)
		local GREY, NAVY = rgb(170, 174, 184), rgb(60, 74, 112)
		for _, q in ipairs({ { 0, 390, 240, 175 }, { -290, 180, 190, 120 }, { 290, 170, 200, 120 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock) end
		ground(k, 380, 410, 0, GREY)
		k.gate(0, 0, -208, 0, 22, 24, "Zhongnan", 1)
		fence(k, 188, -208, 202, 14, 36, 3)
		duel(k, d, rgb(224, 226, 232), NAVY)
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 2 do k.hall(s * 142, 0.6, -140 + i * 88, s * 90, 62, 30, { H = 12, Floors = i == 1 and 2 or 1, Sign = ({ "Premier rang", "Deuxième rang", "Troisième rang" })[i + 1] }) end
			for i = 0, 5 do k.lantern(s * 18, 0.6, -190 + i * 40) k.banner(s * 52, 0.6, -178 + i * 40, 20, "終", NAVY, s < 0 and 180 or 0) end
			k.lion(s * 30, 0.6, -186, 0, 1.2)
		end
		-- Trente-six épées de pierre, alignées au cordeau
		for i = 0, 35 do k.sword(k.At(-75 + i % 12 * 13.6, 0, -8 + math.floor(i / 12) * 16), 13, rgb(140, 146, 158), NAVY) end
		k.stairs(0, 0.6, 52, 60, 24, 0.6, 1.4)
		k.terrace(-100, 100, 86, 200, 0.6, 15, rgb(128, 132, 144))
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 32, 88, s * 98, 88, 15) k.pagoda(s * 76, 15, 146, 16, 5) end
		-- Le grand cadran où l'on compte les coups
		k.disc(1, 14, 0, 14.7, 104, rgb(206, 210, 220), M.Marble) k.put(1, 12, 1, k.At(0, 20, 104) * rad(38, 0, 0), rgb(196, 156, 74), M.Metal)
		k.hall(0, 15, 148, 0, 86, 42, { H = 18, Floors = 2, Base = 3, Top = true, Sign = "Salle de la Rectitude" })
	end

	-- Les Mendiants : un temple en ruine, des tentes, une marmite pour trois cents
	function build.Mendiants(k, d)
		local RAG, STRAWC, BRICK = { rgb(150, 120, 84), rgb(120, 104, 90), rgb(136, 78, 58), rgb(96, 110, 92) }, rgb(198, 168, 106), rgb(130, 118, 104)
		ground(k, 330, 340, 0, rgb(136, 116, 88), M.Ground)
		for _, s in ipairs({ -1, 1 }) do k.col(20, 1, s * 12, 0.6, -170, DARK) for i = 0, 4 do k.wall(s * (30 + i * 27), -168, s * (52 + i * 27), -168, 5 + i % 3 * 3, 0.6, 2) end end
		k.box(28, 4, 1, 0, 15, -170, WOOD, M.WoodPlanks, 0)
		Build.write(k.put(24, 3.4, 0.6, k.At(0, 17, -171) * rad(0, 0, -5), DARK, M.Wood), "Entrez, c'est ouvert", Enum.NormalId.Front, C.Gold)
		duel(k, d, rgb(170, 146, 110), rgb(104, 84, 62))
		-- Huttes de paille et tentes rapiécées, posées n'importe comment
		for i = 0, 27 do
			local s = i % 2 == 0 and 1 or -1
			local x, z = s * (62 + (i * 37 % 84)), -140 + math.floor(i / 2) * 21
			local at, w = k.At(x, 0.6, z, i * 53), 9 + i % 4 * 2
			if i % 3 == 0 then
				for _, q in ipairs({ -1, 1 }) do k.put(w + 2, 0.5, w * 0.86, at * CF(0, w * 0.32, q * w * 0.29) * rad(q * 46, 0, 0), RAG[i % 4 + 1], M.Fabric) end
				k.put(4, 0.2, 3, at * CF(2, w * 0.34, -w * 0.31) * rad(-46, 0, 0), RAG[(i + 2) % 4 + 1], M.Fabric, Q)
			else
				k.put(w, 5, w - 2, at * CF(0, 2.5, 0), i % 3 == 1 and rgb(150, 122, 86) or BRICK, i % 3 == 1 and M.WoodPlanks or M.Brick)
				k.put(3, 4, 0.4, at * CF(0, 2, -w / 2 + 0.8), DARK, M.Wood, Q)
				for _, q in ipairs({ -1, 1 }) do k.put(w + 3, 0.8, w * 0.72, at * CF(0, 7, q * w * 0.27) * rad(q * 32, 0, 0), STRAWC, M.Grass) end
			end
		end
		-- La marmite commune
		local pot = k.At(0, 0.6, 14)
		for i = 0, 2 do k.put(1, 8, 1, pot * CFrame.Angles(0, i * 2.09, 0) * CF(0, 3.6, 6) * rad(-14, 0, 0), DARK, M.Metal) end
		k.egg(15, 11, 15, pot * CF(0, 7, 0), rgb(54, 50, 54), M.Metal) local soup = cylinder(0.6, 6.6, pot * CF(0, 10.6, 0), rgb(176, 120, 60), M.SmoothPlastic, k.Model) smoke(soup, 7, 4, 0.14)
		k.brazier(0, -2.4, 14, nil, 1.6)
		for i = 0, 5 do local t = i / 6 * 6.28 k.box(7, 1.4, 2, math.cos(t) * 17, 0.6, 14 + math.sin(t) * 17, WOOD, M.WoodPlanks, math.deg(-t) + 90) end
		-- La gourde géante, enseigne de la maison
		local g = k.At(-34, 0.6, -120)
		k.egg(17, 16, 17, g * CF(0, 8, 0), rgb(176, 112, 52), M.Wood) k.egg(10, 11, 10, g * CF(0, 19, 0), rgb(186, 120, 58), M.Wood) k.col(4, 1.4, -34, 23.6, -120, DARK) k.put(11, 1.2, 11, g * CF(0, 15, 0), rgb(160, 40, 36), M.Fabric)
		-- Le vieux temple : la moitié du toit, tout le caractère
		k.hall(0, 0.6, 104, 0, 78, 38, { H = 14, Floors = 2, Top = true, Sign = "Rien à voler ici", Inside = function(cf, w, dd, h, keep) k.furnish("Dortoir", cf, w, dd, h, { keep[1], 8, keep[3], keep[4] }) for i = 0, 3 do k.put(12 - i * 2, 2, 8 - i, cf * CF(0, 1 + i * 2, 12), i % 2 == 0 and STRAWC or RAG[1], M.Grass) end end })
		for i = 0, 7 do k.put(5, 0.7, 7, k.At(-48 + i * 13, 0.9, 74 + i % 3 * 3, i * 40) * rad(i * 5, 0, 8), rgb(92, 88, 84), M.Slate) end
		for i = 0, 9 do local t = i * 0.63 k.tree(i % 3 == 0 and "Mort" or "Saule", math.cos(t) * 150, 0.6, math.sin(t) * 142, 1.3) end
	end

	-- Forteresse de la Forêt Verte : palissade, tours de guet, butin
	function build.ForetVerte(k, d)
		local LOG, LOG2 = rgb(104, 70, 46), rgb(82, 56, 40)
		k.disc(0.6, 176, 0, 0, 0, rgb(118, 100, 72), M.Ground)
		for i = 0, 71 do -- pieux
			local t = i / 72 * math.pi * 2
			local x, z = math.sin(t) * 172, -math.cos(t) * 172
			if math.abs(x) > 14 or z > 0 then
				local h = 17 + i % 3 * 1.6
				k.put(14.6, h, 2.4, k.At(x, h / 2, z, -math.deg(t)), i % 2 == 0 and LOG or LOG2, M.Wood)
				for q = -1, 1 do k.wedge(4.4, 3, 2.4, k.At(x, h + 1.5, z, -math.deg(t)) * CF(q * 4.8, 0, 0), LOG2, M.Wood) end
			end
		end
		local function tower(x, z, h)
			for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do k.put(1.4, h, 1.4, k.At(x + a * 5, h / 2, z + b * 5), LOG2, M.Wood) end end
			k.box(14, 0.8, 14, x, h, z, LOG, M.WoodPlanks) for q = 0, 3 do k.put(14, 2.6, 0.6, k.At(x, h + 2, z, q * 90) * CF(0, 0, 6.8), LOG2, M.Wood) end
			for _, a in ipairs({ -1, 1 }) do k.put(0.8, 9, 0.8, k.At(x + a * 6, h + 5, z), LOG2, M.Wood) end
			k.roof(k.At(x, h + 10, z), 19, 19)
		end
		for _, s in ipairs({ -1, 1 }) do tower(s * 22, -166, 30) tower(s * 130, -92, 26) tower(s * 124, 104, 26) k.banner(s * 34, 0.6, -150, 22, "綠", rgb(60, 96, 50), s < 0 and 180 or 0) end
		k.box(32, 4, 3, 0, 20, -170, LOG, M.Wood) Build.write(k.box(22, 4, 0.6, 0, 24, -171.6, DARK, M.Wood), "Forêt Verte", Enum.NormalId.Front, C.Gold)
		duel(k, d, rgb(150, 124, 86), LOG2)
		for i = 0, 11 do -- cabanes de rondins, dos à la palissade
			local t = (i + 1.4) / 13.8 * math.pi * 2
			local at = k.At(math.sin(t) * 136, 0.6, -math.cos(t) * 136, 180 - math.deg(t))
			if math.abs(math.sin(t) * 136) > 40 and not (i == 2 or i == 9) then
				for n = 0, 4 do for _, q in ipairs({ -1, 1 }) do k.put(20, 1.7, 1.7, at * CF(0, 0.9 + n * 1.7, q * 7), n % 2 == 0 and LOG or LOG2, M.Wood) k.put(1.7, 1.7, 14, at * CF(q * 9.4, 0.9 + n * 1.7, 0), n % 2 == 0 and LOG2 or LOG, M.Wood) end end
				k.put(4, 6.4, 0.6, at * CF(0, 3.2, -7.8), DARK, M.Wood, Q) k.roof(at * CF(0, 9.4, 0), 26, 20)
			end
		end
		-- Le tas de butin
		for i = 0, 20 do k.put(4, 3, 3, k.At(-64 + i * 5 % 19, 2 + math.floor(i / 9) * 3, 8 + i * 7 % 17, i * 31), i % 4 == 0 and rgb(214, 170, 70) or WOOD, i % 4 == 0 and M.Metal or M.WoodPlanks) end
		k.brazier(60, 0.6, 14, nil, 3)
		for i = 0, 6 do local t = i / 7 * 6.28 k.box(8, 1.5, 2.2, 60 + math.cos(t) * 17, 0.6, 14 + math.sin(t) * 17, LOG, M.Wood, math.deg(-t) + 90) end
		for i = 0, 2 do -- cages
			local at = k.At(-100 + i * 12, 0.6, -60) k.put(9, 0.5, 9, at * CF(0, 0.3, 0), LOG2, M.Wood) k.put(9, 0.5, 9, at * CF(0, 8, 0), LOG2, M.Wood)
			for n = 0, 11 do local a = math.floor(n / 4) k.put(0.4, 8, 0.4, at * CFrame.Angles(0, a * math.pi / 2, 0) * CF(-4 + n % 4 * 2.6, 4, 4), DARK, M.Metal) end
		end
		k.stairs(0, 0.6, 44, 34, 12, 0.6, 1.5)
		k.terrace(-58, 58, 62, 132, 0.6, 7.8, LOG2, M.Wood)
		k.hall(0, 7.8, 100, 0, 76, 38, { H = 15, Floors = 3, Rooms = { "Dortoir" }, Base = 1.6, Top = true, Sign = "Salle du Roi", Inside = function(cf)
			k.put(8, 3, 5, cf * CF(0, 1.5, 11), LOG, M.Wood) k.put(9, 9, 1.4, cf * CF(0, 6, 13.6), rgb(196, 122, 50), M.Fabric)
			for i = -2, 2 do k.put(1.2, 9, 0.8, cf * CF(i * 0.01, 12, 14) * rad(0, 0, i * 28) * CF(0, 5, 0), rgb(214, 200, 176), M.Marble) end
		end })
		for i = 0, 17 do local t = i / 18 * 6.28 + 0.1 if math.abs(math.sin(t)) > 0.2 or math.cos(t) < 0 then k.tree("Pin", math.sin(t) * 192, 0, -math.cos(t) * 192, 2) end end
	end

	-- Cours d'Eau : une ville sur pilotis et trois jonques
	function build.CoursDeau(k, d)
		local PLANK, HULL, SAIL = rgb(134, 98, 66), rgb(92, 58, 42), rgb(196, 84, 60)
		-- La forteresse est posée sur le lac : tout tient sur des pieux
		local function deck(x0, x1, z0, z1)
			k.box(x1 - x0, 1, z1 - z0, (x0 + x1) / 2, 2.1, (z0 + z1) / 2, PLANK, M.WoodPlanks)
			for x = x0 + 2, x1 - 1, math.max(6, (x1 - x0 - 4) / 3) do for z = z0 + 2, z1 - 1, math.max(6, (z1 - z0 - 4) / 3) do k.col(17, 0.8, x, -14.2, z, HULL) end end
		end
		deck(-9, 9, -203, -96) deck(-96, 96, -96, 116) deck(-150, -96, -24, 24) deck(96, 150, -24, 24)
		k.arch(0, 3, -186, 0, 15, 22, "Cours d'Eau")
		duel(k, d, rgb(176, 140, 100), HULL)
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 4 do k.lantern(s * 7.4, 3.1, -176 + i * 17) end
			k.hall(s * 72, 3.1, -56, s * 90, 40, 22, { H = 11, Base = 1.2, Floors = 2, Sign = s < 0 and "Péage" or "Cartes" })
			k.hall(s * 72, 3.1, 48, s * 90, 44, 22, { H = 11, Base = 1.2, Room = s < 0 and "Dortoir" or nil, Sign = s < 0 and "Filets" or "Rhum de riz" })
			for i = 0, 3 do k.box(4, 3.4, 4, s * (112 + i * 9), 3.1, i % 2 * 9 - 14, i % 2 == 0 and WOOD or rgb(150, 120, 80), M.WoodPlanks, i * 22) k.disc(3.4, 1.7, s * (112 + i * 9), 3.1, 14, HULL, M.Wood) end
		end
		-- Jonques aux voiles nervurées
		for n, q in ipairs({ { 180, -60, 20 }, { -178, 62, 200 }, { 176, 92, -10 } }) do
			local at = k.At(q[1], -2.4, q[2], q[3])
			for i = 0, 6 do local w = 15 - math.abs(i - 3) ^ 2 * 1.1 k.put(w, 6.4, 9.2, at * CF(0, 3 + math.abs(i - 3) ^ 2 * 0.34, -27 + i * 9), i % 2 == 0 and HULL or HULL:Lerp(WHITE, 0.08), M.WoodPlanks) end
			k.put(10, 5, 11, at * CF(0, 10, 24), PLANK, M.WoodPlanks) k.roof(at * CF(0, 13, 24), 14, 15)
			for m = -1, 1 do
				local h = m == 0 and 46 or 34
				k.put(1.2, h, 1.2, at * CF(0, h / 2 + 5, m * 16), DARK, M.Wood)
				for v = 0, 4 do k.put(0.5, h * 0.13, 17 - v * 1.7, at * CF(1, 13 + v * h * 0.15, m * 16 + 2) * rad(4, 14, 0), v % 2 == 0 and SAIL or SAIL:Lerp(DARK, 0.18), M.Fabric) k.put(0.7, 0.5, 18 - v * 1.7, at * CF(1, 13 + (v + 0.5) * h * 0.15, m * 16 + 2) * rad(4, 14, 0), HULL, M.Wood, Q) end
			end
			local _ = n
		end
		for i = 0, 8 do local t = i * 0.7 + 0.4 k.egg(9 + i % 3 * 4, 9, 8, k.At(math.cos(t) * 206, 0, math.sin(t) * 206), rgb(120, 124, 122), M.Rock) end
		k.hall(0, 3.1, 78, 0, 70, 34, { H = 15, Base = 2, Floors = 3, Top = true, Sign = "Trône du Fleuve" })
	end

	-- Hall de la Mort : une gorge noire, des tablettes, pas un bruit
	function build.HallMort(k, d)
		local COAL, PALE, GHOST = rgb(34, 34, 42), rgb(216, 216, 224), rgb(170, 206, 255)
		for i = 0, 13 do local s = i % 2 == 0 and 1 or -1 k.spike(s * rng:NextNumber(188, 212), -150 + i * 26, rng:NextNumber(60, 130), rng:NextNumber(12, 20), M.Slate) end
		ground(k, 330, 350, 0, rgb(66, 66, 76), M.Slate)
		k.arch(0, 0.6, -172, 0, 18, 26, "死")
		k.box(9, 0.2, 300, 0, 0.55, -10, rgb(98, 98, 110), M.Cobblestone)
		duel(k, d, rgb(96, 96, 108), COAL)
		for _, s in ipairs({ -1, 1 }) do
			-- Mille noms gravés : les rangées de tablettes
			for i = 0, 6 do for n = 0, 5 do
				local at = k.At(s * (50 + n * 15), 0.6, -148 + i * 17)
				k.put(3, 6 + (i + n) % 3, 0.8, at * CF(0, 3.4, 0), (i * 3 + n) % 7 == 0 and rgb(120, 30, 36) or rgb(84, 84, 96), M.Slate)
				if (i + n) % 5 == 0 then local c = k.put(0.5, 0.9, 0.5, at * CF(1.6, 0.6, -1.4), GHOST, M.Neon, Q) k.glow(c, GHOST, 12, 0.6) end
			end end
			for i = 0, 7 do -- lanternes blanches suspendues
				local at = k.At(s * 14, 0, -150 + i * 34) k.put(0.5, 13, 0.5, at * CF(0, 6.5, 0), COAL, M.Wood) k.put(5, 0.4, 0.4, at * CF(-s * 2, 12.6, 0), COAL, M.Wood)
				local l = k.put(1.8, 2.6, 1.8, at * CF(-s * 4, 10.6, 0), PALE, M.Neon, Q) k.glow(l, GHOST, 18, 0.7)
			end
			k.hall(s * 118, 0.6, 30, s * 90, 62, 28, { H = 12, Floors = 2, Lamp = GHOST, Sign = s < 0 and "Poisons" or "Contrats" })
			for i = 0, 3 do k.tree("Mort", s * (74 + i * 20), 0.6, 88 + i % 2 * 16, 1.7) end
		end
		-- La pagode renversée dans son puits d'ombre
		k.stairs(0, 0.6, 26, 36, 10, 0.6, 1.5)
		k.terrace(-52, 52, 41, 140, 0.6, 6.6, COAL, M.Slate)
		k.hall(0, 6.6, 90, 0, 66, 40, { H = 18, Floors = 4, Taper = 0.84, Base = 2, Lamp = GHOST, Top = true, Sign = "Hall de la Mort", Inside = function(cf)
			k.put(14, 16, 1, cf * CF(0, 9, 14), COAL, M.Slate) k.egg(8, 11, 3, cf * CF(0, 11, 13), PALE, M.Marble)
			for _, q in ipairs({ -1, 1 }) do k.egg(1.7, 0.9, 1, cf * CF(q * 1.7, 12, 11.6), COAL, M.SmoothPlastic, Q) end
		end })
	end

	-- Vallée de l'Enfer : ravin rouge, arche d'os, bassin de sang
	function build.Sang(k, d)
		local BLOOD, FLESH, BONE = rgb(140, 10, 20), rgb(84, 30, 34), rgb(222, 208, 184)
		for i = 0, 11 do local s = i % 2 == 0 and 1 or -1 k.spike(s * rng:NextNumber(200, 226), -170 + i * 32, rng:NextNumber(50, 110), rng:NextNumber(10, 18), M.Basalt) end
		ground(k, 370, 390, 0, rgb(74, 40, 42), M.Basalt)
		for i = 0, 5 do -- la gueule : côtes d'une bête morte
			for _, s in ipairs({ -1, 1 }) do for n = 0, 4 do local t = n / 4 * 1.45 k.put(3 - n * 0.4, 11, 3 - n * 0.4, k.At(s * (20 * math.cos(t) + 1), 3 + math.sin(t) * 32, -186 + i * 17) * rad(0, 0, s * (6 + math.deg(t) * 0.95)), BONE, M.Marble) end end
			k.egg(6, 5, 9, k.At(0, 37, -186 + i * 17), BONE, M.Marble)
		end
		duel(k, d, FLESH, BLOOD)
		for _, s in ipairs({ -1, 1 }) do
			k.disc(1.6, 34, s * 92, 0, -120, rgb(50, 28, 32), M.Basalt) local pool = k.disc(0.4, 31, s * 92, 1.4, -120, BLOOD, M.Glass) smoke(pool, 9, 2, 0.08, BLOOD) k.glow(pool, rgb(255, 40, 40), 46, 0.8)
			for i = 0, 9 do local t = i * 0.63 k.put(1.6, 9 + i % 3 * 4, 1.6, k.At(s * 92 + math.cos(t) * 36, 4, -120 + math.sin(t) * 36) * rad(math.sin(t) * 18, 0, -math.cos(t) * 18), rgb(46, 34, 40), M.Slate) end
			k.hall(s * 134, 0.6, 16, s * 90, 70, 30, { H = 13, Floors = 2, Lamp = rgb(230, 40, 40), Sign = s < 0 and "Salle des veines" or "Salle des chaînes" })
			for i = 0, 5 do k.tree("Mort", s * (46 + i % 2 * 16), 0.6, -90 + i * 34, 1.6) k.brazier(s * 20, 0.6, -86 + i * 24, rgb(255, 50, 40), 1) end
		end
		k.stairs(0, 0.6, 34, 40, 22, 0.6, 1.4)
		k.terrace(-84, 84, 64, 186, 0.6, 13.8, rgb(58, 34, 40), M.Basalt)
		-- La coupe
		k.disc(3, 10, 0, 13.8, 78, rgb(46, 34, 40), M.Slate) k.col(9, 2, 0, 16.8, 78, BONE, M.Marble) k.egg(17, 11, 17, k.At(0, 28, 78), BONE, M.Marble) k.disc(0.6, 7, 0, 33.2, 78, BLOOD, M.Neon)
		k.hall(0, 13.8, 134, 0, 78, 38, { H = 16, Floors = 3, Base = 3, Lamp = rgb(230, 40, 40), Top = true, Sign = "Palais écarlate" })
	end

	-- Palais de Glace, sur la mer gelée
	function build.Glace(k, d)
		local ICE, DEEP, SNOW = rgb(190, 226, 246), rgb(110, 168, 214), rgb(240, 247, 252)
		k.disc(0.6, 250, 0, 0, 0, rgb(206, 230, 244), M.Glacier)
		local function crystal(x, z, h, w, tilt, turn)
			local at = k.At(x, 0, z, turn) * rad(tilt, 0, tilt * 0.5)
			k.put(w, h, w, at * CF(0, h / 2, 0) * rad(0, 45, 0), ICE, M.Glass, { Transparency = 0.18 }) k.put(w * 0.7, h * 1.16, w * 0.7, at * CF(0, h * 0.58, 0), DEEP, M.Glass, { Transparency = 0.12 })
		end
		for i = 0, 41 do
			local t = i / 42 * math.pi * 2
			local x, z = math.sin(t) * 224, -math.cos(t) * 224
			if math.abs(x) > 26 or z > 0 then crystal(x, z, 18 + i * 7 % 5 * 9, 9 + i % 3 * 3, (i % 5 - 2) * 6, i * 33) end
		end
		for _, s in ipairs({ -1, 1 }) do for n = 0, 5 do k.put(5 - n * 0.5, 13, 5 - n * 0.5, k.At(s * (19 - n * n * 0.55), 6 + n * 9, -222) * rad(0, 0, s * n * 11), ICE, M.Glass, { Transparency = 0.1 }) end end
		duel(k, d, SNOW, DEEP)
		for _, s in ipairs({ -1, 1 }) do
			k.hall(s * 120, 0.6, -96, s * 90, 74, 30, { H = 14, Floors = 2, Lamp = rgb(170, 220, 255), Sign = s < 0 and "Salle des soupirs" or "Salle des flocons" })
			for i = 0, 5 do k.lantern(s * 17, 0.6, -196 + i * 30) crystal(s * (44 + i % 2 * 16), -190 + i * 34, 12 + i * 3 % 7, 4, s * 8, i * 20) end
			k.pagoda(s * 96, 0.6, 54, 20, 6)
			statue(k, k.At(s * 40, 4, 10) * rad(0, s * 20, 0), 1.6, ICE, SNOW, { Mat = M.Glacier, Hair = DEEP }) k.box(14, 4, 14, s * 40, 0, 10, DEEP, M.Glacier)
		end
		k.stairs(0, 0.6, 26, 44, 34, 0.6, 1.3, 0, rgb(220, 238, 250))
		k.terrace(-74, 74, 68, 190, 0.6, 21, rgb(150, 194, 224), M.Glacier)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 24, 70, s * 72, 70, 21, ICE) crystal(s * 62, 176, 118, 15, s * 3, 20) crystal(s * 44, 186, 150, 13, s * 2, 50) end
		k.hall(0, 21, 128, 0, 84, 44, { H = 20, Floors = 4, Base = 3, Lamp = rgb(170, 220, 255), Top = true, Sign = "Palais de Glace", Inside = function(cf)
			for i = 0, 2 do k.put(24 - i * 6, 1.2, 14 - i * 3, cf * CF(0, 0.6 + i * 1.2, 13), DEEP, M.Glacier) end
			for i = -3, 3 do k.put(1.8, 15 - math.abs(i) * 2.6, 1.8, cf * CF(i * 2, 9, 17) * rad(0, 45, i * -7), ICE, M.Glass, { Transparency = 0.1 }) end
			k.put(6, 2.6, 4, cf * CF(0, 4.8, 13), SNOW, M.Glacier)
		end })
	end

	-- Palais de la Bête : jungle, totems, fosse aux fauves
	function build.Bete(k, d)
		local LOG, LEAF, BONE, TIGER = rgb(120, 82, 50), rgb(70, 130, 60), rgb(226, 212, 186), rgb(222, 138, 48)
		k.disc(0.6, 226, 0, 0, 0, rgb(120, 134, 78), M.Grass) k.box(18, 0.2, 380, 0, 0.55, -20, rgb(176, 150, 108), M.Ground)
		for _, s in ipairs({ -1, 1 }) do -- défenses de l'entrée
			for n = 0, 5 do k.put(6 - n, 12, 6 - n, k.At(s * (24 - n * n * 0.5), 5 + n * 9.4, -214) * rad(0, 0, s * n * 11), BONE, M.Marble) end
			for i = 0, 4 do -- totems
				local at = k.At(s * 26, 0.6, -188 + i * 26)
				for n = 0, 3 do k.put(5, 5, 5, at * CF(0, 2.5 + n * 5, 0), ({ TIGER, LOG, rgb(170, 50, 40), rgb(60, 120, 120) })[(n + i) % 4 + 1], M.Wood) for _, q in ipairs({ -1, 1 }) do k.put(1.1, 0.9, 0.3, at * CF(q * 1.2, 3.4 + n * 5, -2.6), WHITE, M.SmoothPlastic, Q) end k.put(2.6, 0.8, 0.4, at * CF(0, 1.5 + n * 5, -2.6), DARK, M.SmoothPlastic, Q) end
				k.put(14, 2, 1, at * CF(0, 18, 0), rgb(170, 50, 40), M.Wood)
			end
		end
		duel(k, d, rgb(190, 160, 112), LOG)
		-- Le tigre géant, couché au-dessus de la cour
		local at = k.At(0, 0.6, 26)
		k.put(34, 7, 56, at * CF(0, 3.5, 6), rgb(120, 116, 104), M.Rock) k.egg(24, 20, 46, at * CF(0, 16, 8), TIGER, M.Rock) k.egg(20, 19, 18, at * CF(0, 25, -18), TIGER, M.Rock) k.egg(12, 8, 8, at * CF(0, 21, -27), BONE, M.Rock) k.egg(4, 2.6, 2, at * CF(0, 24, -30.6), DARK, M.Rock, Q)
		for i = 0, 5 do k.put(25, 2, 2.4, at * CF(0, 21 - math.abs(i - 2) , -4 + i * 6) * rad(0, i % 2 * 8 - 4, 0), DARK, M.Rock, Q) end
		for _, s in ipairs({ -1, 1 }) do k.put(6, 6, 20, at * CF(s * 9, 9, -20), TIGER, M.Rock) k.egg(6, 7, 3, at * CF(s * 7, 35, -16), TIGER, M.Rock) local e = k.egg(3, 2, 1.6, at * CF(s * 4.6, 28, -26.4), rgb(255, 214, 80), M.Neon, Q) k.glow(e, rgb(255, 200, 90), 26, 0.8) for n = 0, 2 do k.put(0.5, 0.5, 11, at * CF(s * 9, 20 + n * 1.4, -26) * rad(0, s * 70, 0), WHITE, M.SmoothPlastic, Q) end k.put(1.6, 6, 1.6, at * CF(s * 2.4, 16.6, -28.6), WHITE, M.Marble) end
		for i = 0, 11 do -- huttes haut perchées et leur échelle
			local s = i % 2 == 0 and 1 or -1
			local x, z, h = s * (92 + i % 3 * 34), -150 + math.floor(i / 2) * 54, 9 + i % 3 * 4
			k.col(h, 1.6, x, 0, z, LOG) k.disc(1, 10, x, h, z, rgb(150, 110, 70), M.WoodPlanks) k.disc(7, 6.6, x, h + 1, z, rgb(176, 140, 90), M.WoodPlanks)
			for n = 0, 3 do k.disc(1.9, 10.4 - n * 2.7, x, h + 7.6 + n * 1.9, z, n % 2 == 0 and rgb(150, 124, 66) or rgb(168, 140, 76), M.Grass) end
			for n = 0, 5 do k.box(3, 0.3, 0.5, x, h * n / 6 + 0.8, z - 9.6, LOG, M.Wood) end
		end
		for n, q in ipairs({ { -70, -70 }, { 74, -40 }, { -66, 20 } }) do -- enclos des bêtes
			for i = 0, 15 do local t = i / 16 * 6.28 k.put(1, 9, 1, k.At(q[1] + math.cos(t) * 15, 4.5, q[2] + math.sin(t) * 15), BONE, M.Marble) end
			local b = k.At(q[1], 0.6, q[2], n * 100) local c = ({ TIGER, rgb(70, 66, 70), rgb(236, 232, 226) })[n]
			k.egg(4.4, 4.2, 9, b * CF(0, 3.6, 0), c, M.Fabric) k.egg(3.6, 3.4, 3.6, b * CF(0, 5.2, -5), c, M.Fabric) k.put(0.7, 0.7, 6, b * CF(0, 4.6, 6.6) * rad(-24, 0, 0), c, M.Fabric)
			for _, x in ipairs({ -1.3, 1.3 }) do for _, z in ipairs({ -3, 3 }) do k.put(1.1, 3, 1.1, b * CF(x, 1.5, z), c, M.Fabric) end k.egg(1, 1.2, 0.6, b * CF(x, 7, -5), c, M.Fabric) k.egg(0.5, 0.5, 0.3, b * CF(x * 0.7, 5.6, -6.6), rgb(255, 220, 90), M.Neon, Q) end
		end
		for i = 0, 25 do local t = i / 26 * 6.28 + 0.12 if math.abs(math.sin(t)) > 0.18 or math.cos(t) < 0 then k.tree(i % 3 == 0 and "Bambou" or "Saule", math.sin(t) * (196 + i % 3 * 12), 0.4, -math.cos(t) * (196 + i % 3 * 12), 2.2) end end
		k.stairs(0, 0.6, 76, 34, 14, 0.6, 1.5)
		k.terrace(-62, 62, 97, 190, 0.6, 9, rgb(130, 120, 92), M.Rock)
		k.hall(0, 9, 144, 0, 80, 42, { H = 17, Floors = 3, Rooms = { "Dortoir" }, Base = 2, Top = true, Sign = "Palais des Mille Crocs" })
		local _ = LEAF
	end

	-- Palais du Soleil, au pied des monts en feu
	function build.Soleil(k, d)
		local SAND, GOLD, RUST, FIRE = rgb(222, 186, 124), rgb(236, 184, 60), rgb(176, 70, 42), rgb(255, 150, 50)
		ground(k, 390, 410, 0, SAND, M.Sandstone)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 24, -210, s * 192, -210, 20, 0.6, 7) k.wall(s * 192, -210, s * 192, 200, 20, 0.6, 7)
			for _, q in ipairs({ { 24, -210 }, { 192, -210 }, { 192, 200 } }) do k.box(20, 34, 20, s * q[1], 0, q[2], SAND:Lerp(RUST, 0.2), M.Sandstone) k.egg(22, 24, 22, k.At(s * q[1], 36, q[2]), GOLD, M.Metal) k.col(8, 0.5, s * q[1], 47, q[2], GOLD, M.Metal) end
		end
		k.wall(-192, 200, 192, 200, 20, 0.6, 7) k.box(30, 6, 12, 0, 24, -210, RUST, M.Sandstone) k.disc(2, 10, 0, 30, -210, GOLD, M.Metal)
		duel(k, d, rgb(240, 214, 160), RUST)
		for i = 0, 15 do local t = i / 16 * 6.28 k.box(2, 0.1, 13, math.sin(t) * 18, 0.7, -80 + math.cos(t) * 18, GOLD, M.Metal, math.deg(t), Q) end
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 5 do k.box(6, 26, 6, s * 40, 0.6, -186 + i * 26, SAND, M.Sandstone) k.wedge(6, 5, 6, k.At(s * 40, 29, -186 + i * 26), GOLD, M.Metal) k.brazier(s * 20, 0.6, -186 + i * 26, FIRE, 1.2) end
			k.hall(s * 134, 0.6, -110, s * 90, 72, 32, { H = 14, Lamp = FIRE, Sign = s < 0 and "Salle des cendres" or "Salle des miroirs" })
			k.hall(s * 134, 0.6, 10, s * 90, 72, 32, { H = 14, Floors = 2, Lamp = FIRE, Sign = s < 0 and "Caravanes" or "Bains" })
			for i = 0, 3 do local at = k.At(s * (74 + i % 2 * 14), 0.6, -170 + i * 50) cylinder(16, 0.8, at * CF(0, 8, 0) * rad(0, 0, 5), WOOD, M.Wood, k.Model) for n = 0, 6 do k.put(1.8, 0.3, 9, at * CF(-0.7, 16, 0) * rad(0, n * 51, 0) * CF(0, -1, -4.4) * rad(-24, 0, 0), rgb(110, 150, 70), M.Grass, Q) end end
		end
		-- La pyramide à degrés et son disque
		for i = 0, 4 do k.box(150 - i * 24, 9, 130 - i * 20, 0, 0.6 + i * 9, 120, i % 2 == 0 and SAND or SAND:Lerp(RUST, 0.18), M.Sandstone) end
		k.stairs(0, 0.6, 25, 26, 75, 0.6, 0.935)
		k.box(54, 0.4, 50, 0, 45.4, 120, rgb(240, 214, 160), M.Marble)
		for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do k.col(20, 1.8, a * 20, 45.6, 120 + b * 17, RUST, M.Sandstone) end end
		k.box(52, 3, 46, 0, 65.6, 120, GOLD, M.Metal) k.egg(38, 32, 38, k.At(0, 70, 120), GOLD, M.Metal)
		k.ring(k.At(0, 112, 120), 27, 3, GOLD, M.Metal, 30) local sun = k.put(2, 36, 36, k.At(0, 112, 120) * rad(0, 90, 0), rgb(255, 214, 110), M.Neon, { Shape = Enum.PartType.Cylinder, CanCollide = false }) k.glow(sun, rgb(255, 200, 110), 60, 1)
		for i = 0, 11 do local t = i / 12 * 6.28 k.put(3, 13, 1.6, k.At(0, 112, 120) * CFrame.Angles(0, 0, t) * CF(0, 36, 0), GOLD, M.Metal) end
		k.brazier(0, 45.6, 104, FIRE, 1.6)
	end

	-- Potala : la montagne-palais, blanche et rouge
	function build.Potala(k, d)
		local LIME, RED2, GOLD = rgb(242, 236, 224), rgb(140, 40, 38), rgb(226, 178, 66)
		for _, q in ipairs({ { 0, 420, 300, 190 }, { -300, 220, 240, 130 }, { 300, 210, 260, 130 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Snow) end
		ground(k, 400, 430, 0, rgb(196, 180, 154), M.Sandstone)
		k.arch(0, 0.6, -214, 0, 24, 28, "Potala")
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 44, -212, s * 196, -212, 9, 0.6) k.wall(s * 196, -212, s * 196, 20, 9, 0.6)
			for i = 0, 2 do -- stupas
				local x, z = s * (70 + i * 44), -176
				k.box(20, 5, 20, x, 0.6, z, LIME, M.Plaster) k.box(15, 4, 15, x, 5.6, z, LIME, M.Plaster) k.egg(14, 15, 14, k.At(x, 15, z), LIME, M.Plaster) k.box(5, 4, 5, x, 21, z, GOLD, M.Metal)
				for n = 0, 5 do k.disc(1.4, 2.4 - n * 0.36, x, 25 + n * 1.4, z, GOLD, M.Metal) end
			end
			for i = 0, 9 do -- moulins à prières
				k.col(5, 1.5, s * 30, 2.4, -190 + i * 6, GOLD, M.Metal) k.box(3.6, 0.8, 3.6, s * 30, 7.6, -190 + i * 6, RED2, M.Wood) k.box(3.6, 1.8, 3.6, s * 30, 0.6, -190 + i * 6, RED2, M.Wood)
			end
			-- Drapeaux de prière, du mât jusqu'aux murs
			k.col(46, 0.8, s * 58, 0.6, -60, WOOD)
			for r = 0, 3 do for n = 1, 13 do
				local f = n / 14 local a, b = V3(s * 58, 45, -60), V3(s * (58 + 60 * math.cos(r * 1.5 + 0.4)), 8, -60 + 70 * math.sin(r * 1.5 + 0.4))
				local p = a:Lerp(b, f) k.box(2.6, 2, 0.15, p.X, p.Y - 7 * math.sin(f * math.pi), p.Z, ({ rgb(60, 110, 190), WHITE, rgb(196, 50, 46), rgb(80, 150, 80), rgb(236, 190, 60) })[n % 5 + 1], M.Fabric, r * 90 + 40, Q)
			end end
		end
		duel(k, d, rgb(232, 214, 176), RED2)
		k.hall(-146, 0.6, -104, -90, 60, 28, { H = 12, Floors = 2, Sign = "Dortoir" })
		-- Quatre gradins de palais, percés de fenêtres noires
		local function block(w, h, dd, x, y, z, color)
			k.box(w, h, dd, x, y, z, color, M.Plaster) k.box(w + 2, 2, dd + 2, x, y + h - 2, z, color == LIME and RED2 or rgb(90, 28, 30), M.Wood) k.box(w + 2.4, 0.6, dd + 2.4, x, y + h, z, GOLD, M.Metal)
			for r = 0, math.floor(h / 9) - 1 do for i = 0, math.floor(w / 11) - 1 do
				k.box(3.2, 4.4, 0.6, x - w / 2 + 7 + i * 11, y + 3.4 + r * 9, z - dd / 2 - 0.1, rgb(40, 30, 34), M.SmoothPlastic, 0, Q) k.box(4.4, 0.7, 1.4, x - w / 2 + 7 + i * 11, y + 8 + r * 9, z - dd / 2 - 0.4, RED2, M.Wood, 0, Q)
			end end
		end
		k.stairs(0, 0.6, -46, 40, 40, 0.6, 1.5)
		k.terrace(-180, 180, 14, 206, 0.6, 24.6, LIME, M.Plaster)
		for _, s in ipairs({ -1, 1 }) do
			k.rail(s * 22, 16, s * 178, 16, 24.6, LIME) block(70, 38, 60, s * 134, 24.6, 120, LIME) block(52, 30, 46, s * 140, 62.6, 128, LIME) k.roof(k.At(s * 140, 93, 128), 40, 32, { Tile = GOLD })
			k.brazier(s * 26, 24.6, 34, nil, 1.6)
		end
		k.stairs(0, 24.6, 34, 30, 30, 0.6, 1.4)
		k.terrace(-92, 92, 76, 204, 24.6, 42.6, LIME, M.Plaster)
		k.hall(0, 42.6, 112, 0, 86, 36, { H = 20, Base = 1.4, Floors = 2, Top = true, Sign = "Grande prière", Inside = function(cf) statue(k, cf * CF(0, 1, 9), 1.2, GOLD, GOLD, { Sit = true, Mat = M.Metal }) end })
		block(120, 54, 54, 0, 42.6, 174, RED2) block(84, 30, 44, 0, 96.6, 178, RED2) k.roof(k.At(0, 127.6, 178), 78, 46, { Tile = GOLD }) for _, s in ipairs({ -1, 1 }) do k.roof(k.At(s * 48, 97.6, 172), 24, 24, { Tile = GOLD }) k.col(9, 1.4, s * 30, 97, 152, GOLD, M.Metal) end
	end

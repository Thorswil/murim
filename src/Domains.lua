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
		Build.write(slab, d.Glyph, Enum.NormalId.Front, C.Gold)
		Build.write(slab, d.Glyph, Enum.NormalId.Back, C.Gold)
		Build.prompt(slab, "Défier", d.Name, 0.4, 14)
	end

	--------------------------------------------------------------
	-- Shaolin : 108 marches, trois terrasses, un Bouddha taillé dans la montagne
	--------------------------------------------------------------
	function build.Shaolin(k, d)
		local OCHRE, GOLD = rgb(196, 96, 48), rgb(226, 172, 66)
		-- La montagne qui porte le monastère
		for _, q in ipairs({ { 0, 520, 330, 210 }, { -230, 420, 260, 150 }, { 235, 430, 280, 150 }, { -330, 230, 190, 110 }, { 335, 240, 200, 115 }, { -300, 20, 110, 80 }, { 305, 30, 120, 82 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Snow) end
		for _, s in ipairs({ -1, 1 }) do for z = -210, 300, 85 do k.mount(s * 196, z, 42 + (z + 210) * 0.12, 46, M.Grass) end end
		-- Le chemin des lions
		k.arch(0, 0, -338, 0, 26, 30, "Shaolin")
		k.box(30, 0.5, 50, 0, 0, -312, rgb(190, 184, 172), M.Cobblestone)
		for i = 0, 1 do for _, s in ipairs({ -1, 1 }) do k.lion(s * 21, 0, -328 + i * 30, 0, 1.3) k.tree("Pin", s * 34, 0, -322 + i * 26, 1.7) end end
		k.stairs(0, 0, -290, 34, 36, 0.6, 1.4)
		-- Première terrasse : la grande porte, les cloches, les pagodes des anciens
		k.terrace(-172, 172, -239.6, 330, 0, 21.6)
		k.gate(0, 21.6, -214, 0, 22, 26, "Temple Shaolin", 2)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 36, -214, s * 168, -214, 13, 21.6, 3)
			k.wall(s * 168, -214, s * 168, -44, 13, 21.6, 3)
			k.rail(s * 20, -238, s * 170, -238, 21.6)
			-- Tours de la cloche et du tambour
			local x = s * 70
			k.box(26, 14, 26, x, 21.6, -160, OCHRE, M.Plaster)
			k.box(28, 1.4, 28, x, 35.4, -160, k.Pal.Stone, M.Slate)
			for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do k.col(15, 1.1, x + a * 11, 36.8, -160 + b * 11, RED) end end
			k.roof(k.At(x, 52.6, -160), 38, 38, { Skirt = 0.28 })
			if s < 0 then
				k.col(8, 3.8, x, 40.5, -160, rgb(156, 124, 62), M.Metal)
				k.disc(0.8, 4.4, x, 40, -160, rgb(130, 100, 50), M.Metal)
				k.box(1, 4, 1, x, 48.5, -160, DARK, M.Wood)
			else
				cylinder(9, 4.6, k.At(x, 43, -160) * rad(0, 90, 0), RED, M.Wood, k.Model)
				cylinder(9.3, 4.1, k.At(x, 43, -160) * rad(0, 90, 0), rgb(236, 220, 186), M.Fabric, k.Model)
				k.box(6, 2.6, 8, x, 36.8, -160, DARK, M.Wood)
			end
		end
		-- Forêt des pagodes : une par ancien maître
		for i = 0, 29 do
			local x, z = -154 + i % 5 * 13 + rng:NextNumber(-2, 2), -138 + math.floor(i / 5) * 16
			if x < -96 or z > -125 then
				local h, w, y = rng:NextInteger(3, 6), rng:NextNumber(3.6, 5.4), 21.6
				k.box(w + 2, 1.4, w + 2, x, y, z, k.Pal.Stone, M.Slate)
				y += 1.4
				for f = 1, h do
					local fw = w * (1 - f * 0.09)
					k.box(fw, 3, fw, x, y, z, rgb(178, 168, 150), M.Brick)
					k.box(fw + 1.6, 0.6, fw + 1.6, x, y + 3, z, rgb(120, 112, 102), M.Slate)
					y += 3.6
				end
				k.box(0.8, 2.4, 0.8, x, y, z, rgb(150, 140, 122), M.Slate)
			end
		end
		-- Salle des hommes de bronze et cour des pieux
		k.hall(108, 21.6, -96, -90, 84, 34, { H = 15, Sign = "Hommes de bronze", Base = 2, Inside = function(cf, w)
			for i = 0, 4 do
				for _, s in ipairs({ -1, 1 }) do
					local at, BRONZE = cf * CF((i - 2) * w * 0.17, 0, s * 9) * rad(0, s > 0 and 0 or 180, 0), rgb(176, 122, 58)
					k.put(2.4, 3, 2.4, at * CF(0, 1.5, 0), DARK, M.Slate)
					k.put(2, 2.6, 1.2, at * CF(0, 6.6, 0), BRONZE, M.Metal)
					k.egg(1.5, 1.6, 1.5, at * CF(0, 8.8, 0), BRONZE, M.Metal)
					for _, q in ipairs({ -1, 1 }) do
						k.put(0.8, 2.4, 0.9, at * CF(q * 0.6, 4.2, q * -0.5) * rad(q * 14, 0, 0), BRONZE, M.Metal)
						k.put(0.7, 0.7, 2.6, at * CF(q * 1.3, 7 - q * 0.6, -1.3), BRONZE, M.Metal)
					end
				end
			end
		end })
		for i = 0, 23 do
			local h = 2.5 + (i * 7 % 5) * 1.1
			k.col(h, 0.9, -34 + i % 6 * 6.2, 21.6, -128 + math.floor(i / 6) * 6.4, WOOD)
		end
		for i = 0, 5 do k.tree(i % 2 == 0 and "Pin" or "Erable", 30 + i * 9, 21.6, -182 + i % 2 * 8, 1.3) k.tree("Pin", -30 - i * 9, 21.6, -186, 1.2) end
		k.stairs(0, 21.6, -90, 40, 36, 0.6, 1.4)
		-- Deuxième terrasse : la grande cour
		k.terrace(-150, 150, -39.6, 330, 21.6, 43.2)
		for _, s in ipairs({ -1, 1 }) do
			k.rail(s * 23, -38, s * 148, -38, 43.2)
			k.rail(s * 148, -38, s * 148, 108, 43.2)
			k.hall(s * 116, 43.2, 6, s * 90, 74, 30, { H = 13, Floors = 2, Sign = s < 0 and "Salle des arts" or "Salle du silence" })
			for i = 0, 2 do k.tree("Pin", s * 66, 43.2, -24 + i * 34, 1.5) k.banner(s * 47, 43.2, -26 + i * 30, 20, ({ "武", "禪", "力" })[i + 1], OCHRE) end
			k.lion(s * 27, 43.2, 88, 0, 1.6)
		end
		-- Grand brûle-encens de bronze
		local b = rgb(104, 88, 58)
		k.disc(1.6, 9, 0, 43.2, 62, k.Pal.Stone, M.Slate)
		k.col(5.4, 5.6, 0, 47, 62, b, M.Metal)
		k.col(1.1, 6.6, 0, 52, 62, GOLD, M.Metal)
		for i = 0, 2 do local a = i / 3 * math.pi * 2 k.col(3, 0.9, math.cos(a) * 4.4, 44.6, 62 + math.sin(a) * 4.4, b, M.Metal) end
		for i = -2, 2 do
			local ember = k.box(0.35, 3.4, 0.35, i * 1.5, 53, 62, rgb(214, 120, 70), M.Neon, 0, Q)
			if i % 2 == 0 then
				local s = Instance.new("Smoke")
				s.Opacity, s.RiseVelocity, s.Size = 0.14, 5, 2.4
				s.Parent = ember
			end
		end
		duel(k, d, rgb(216, 206, 186), rgb(150, 70, 40))
		k.stairs(0, 43.2, 110, 60, 36, 0.6, 1.4)
		-- Troisième terrasse : le grand hall du Bouddha
		k.terrace(-150, 150, 160.4, 330, 43.2, 64.8)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 33, 162, s * 148, 162, 64.8) end
		k.hall(0, 64.8, 232, 0, 118, 56, { H = 24, Floors = 3, Base = 5, Top = true, Sign = "Hall du Grand Héros", Inside = function(cf, w, dd)
			-- Statue dorée assise sur son lotus
			local at = cf * CF(0, 0, dd * 0.3)
			for i = 0, 11 do k.egg(4.4, 3, 6.4, at * rad(0, i * 30, 0) * CF(0, 1.6, -6), rgb(214, 130, 120), M.Marble) end
			k.egg(15, 5, 11, at * CF(0, 4.4, 0), GOLD, M.Metal)
			k.egg(9.4, 11, 6.6, at * CF(0, 9.4, 0.6), GOLD, M.Metal)
			k.egg(5.2, 6, 5.2, at * CF(0, 16.4, 0), GOLD, M.Metal)
			k.egg(2.6, 2, 2.6, at * CF(0, 19.6, 0.2), rgb(60, 50, 80), M.Metal, Q)
			k.ring(at * CF(0, 14, 3.4), 7.4, 0.6, GOLD, M.Neon, 22)
			for _, s in ipairs({ -1, 1 }) do
				k.egg(3, 8, 3, at * CF(s * 5, 9.4, -0.6) * rad(18, 0, s * 14), GOLD, M.Metal)
			end
			k.put(16, 2.6, 3, at * CF(0, 1.3, -10), WOOD, M.WoodPlanks)
		end })
		k.pagoda(-112, 64.8, 268, 24, 9)
		k.hall(108, 64.8, 262, 0, 52, 34, { H = 14, Floors = 2, Sign = "Bibliothèque" , Inside = function(cf, w, dd)
			for i = -1, 1 do
				for _, s in ipairs({ -1, 1 }) do
					local at = cf * CF(s * w * 0.3, 0, i * dd * 0.26)
					k.put(14, 9, 2, at * CF(0, 4.5, 0), DARK, M.Wood)
					for r = 0, 2 do for c = 0, 5 do k.put(1.6, 1.9, 2.3, at * CF(-5.4 + c * 2.15, 2 + r * 2.8, 0), ({ rgb(150, 50, 44), rgb(50, 80, 120), rgb(190, 160, 90) })[(r + c) % 3 + 1], M.Fabric, Q) end end
				end
			end
		end })
		-- Le Bouddha de la falaise, visible depuis la route
		do
			local at, S, S2 = k.At(0, 106, 352), rgb(172, 164, 150), rgb(150, 142, 130)
			local function e(w, h, dd, x, y, z, color, rx, rz) k.egg(w, h, dd, at * CF(x, y, z) * rad(rx, 0, rz), color or S, M.Rock) end
			k.put(150, 76, 40, at * CF(0, -12, 16), S2, M.Rock)
			for i = -4, 4 do e(18, 15, 20, i * 15, 27, -4 - (4 - math.abs(i)) * 1.6, i % 2 == 0 and S or S2) end
			e(112, 30, 50, 0, 41, 6) -- jambes croisées
			for _, s in ipairs({ -1, 1 }) do
				e(50, 22, 34, s * 30, 42, -4)
				e(22, 62, 26, s * 33, 77, 6, S, -8, s * 15) -- bras
				e(30, 15, 18, s * 13, 54, -14, S, 0, s * 12) -- mains
				e(6, 20, 9, s * 16.5, 127, 7) -- oreilles
				k.put(9, 1.6, 1.4, at * CF(s * 7, 131, -10.6) * rad(0, 0, s * -7), DARK, M.Rock, Q)
				k.put(8, 1, 1.2, at * CF(s * 7, 136, -11) * rad(0, 0, s * -12), S2, M.Rock, Q)
			end
			e(66, 72, 42, 0, 82, 8)
			e(20, 16, 18, 0, 113, 6)
			e(34, 40, 32, 0, 130, 5)
			e(5.6, 11, 6, 0, 127, -10.5)
			k.put(9, 1.6, 1.4, at * CF(0, 119, -9.6), DARK, M.Rock, Q)
			e(3, 3, 2, 0, 140, -10.6, rgb(214, 172, 80))
			e(35, 18, 33, 0, 145, 6, rgb(92, 88, 96))
			e(15, 14, 15, 0, 156, 7, rgb(92, 88, 96))
			for i = -2, 2 do k.put(3, 60, 1.4, at * CF(i * 9, 82 - math.abs(i) * 4, -13 + math.abs(i) * 2.6) * rad(0, 0, i * 8 + 12), S2, M.Rock, Q) end
			k.ring(at * CF(0, 128, 18), 34, 3, GOLD, M.Metal, 32)
		end
	end

@@DOMAINES2@@
	--------------------------------------------------------------
	-- Le culte : gouffre de lave, porte-démon, citadelle à cornes
	--------------------------------------------------------------
	function build.Culte(k, d)
		local BLACK, BLOOD, LAVA, BONE = rgb(30, 26, 32), rgb(150, 18, 26), rgb(255, 70, 24), rgb(214, 200, 176)
		for _, q in ipairs({ { 0, 500, 400, 170 }, { -190, 430, 340, 130 }, { 200, 440, 360, 135 }, { -330, 260, 280, 105 }, { 330, 250, 290, 105 }, { -345, 60, 210, 82 }, { 350, 40, 220, 82 }, { -330, -130, 150, 64 }, { 330, -140, 160, 64 } }) do k.mount(q[1], q[2], q[3], q[4], M.Basalt) end
		for i = 0, 15 do
			local s = i % 2 == 0 and 1 or -1
			k.spike(s * rng:NextNumber(228, 275), -290 + i * 34, rng:NextNumber(45, 120), rng:NextNumber(8, 15), M.Basalt)
		end
		k.box(500, 1, 74, 0, 0, -283, rgb(58, 50, 54), M.Basalt)
		k.box(500, 0.5, 44, 0, 0, -226, LAVA, M.CrackedLava, 0, { Name = "Lave" })
		for i = -2, 2 do local glow = k.box(1, 0.2, 1, i * 90, 0.5, -226, LAVA, M.Neon, 0, Q) k.glow(glow, rgb(255, 90, 40), 50, 1) end
		k.box(500, 1, 560, 0, 0, 76, rgb(52, 45, 50), M.Basalt)
		-- Le chemin des crânes
		k.arch(0, 1, -306, 0, 24, 30, "魔")
		for i = 0, 2 do
			for _, s in ipairs({ -1, 1 }) do
				k.brazier(s * 17, 1, -296 + i * 18, LAVA, 1.1)
				local at = k.At(s * 28, 1, -292 + i * 20)
				k.put(1, 15, 1, at * CF(0, 7.5, 0), BLACK, M.Wood)
				k.egg(3.4, 3.8, 3.8, at * CF(0, 16, 0), BONE, M.Marble)
				k.put(2.2, 1.4, 2, at * CF(0, 14.2, -0.8), BONE, M.Marble)
				for _, e in ipairs({ -1, 1 }) do k.egg(1, 1.1, 0.8, at * CF(e * 0.8, 16.1, -1.7), LAVA, M.Neon, Q) end
			end
		end
		-- Pont noir au-dessus de la lave
		k.box(24, 1.2, 52, 0, 1, -226, rgb(44, 38, 44), M.Slate)
		for _, s in ipairs({ -1, 1 }) do
			k.box(1.4, 3, 52, s * 12, 1, -226, BLACK, M.Slate)
			for i = 0, 4 do k.put(1.4, 11, 1.4, k.At(s * 12.6, 8, -248 + i * 11) * rad(0, 0, s * -14), BLACK, M.Metal) end
		end
		-- Rempart et porte en gueule de démon
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 48, -186, s * 214, -186, 38, 1, 9)
			k.wall(s * 214, -186, s * 214, 250, 32, 1, 8)
			for _, x in ipairs({ 100, 160, 214 }) do
				k.box(22, 52, 22, s * x, 1, -186, rgb(48, 42, 48), M.Brick)
				k.box(26, 2, 26, s * x, 53, -186, BLOOD, M.Wood)
				k.spire(k.At(s * x, 56, -186), 32, { Steep = 1.3, Tip = BLOOD })
				k.box(5, 9, 0.6, s * x, 34, -197.2, LAVA, M.Neon, 0, Q)
			end
		end
		do
			local at = k.At(0, 1, -186)
			for _, s in ipairs({ -1, 1 }) do
				k.put(36, 60, 20, at * CF(s * 32, 30, 0), rgb(44, 38, 44), M.Basalt)
				k.put(26, 5, 4, at * CF(s * 17, 55, -13) * rad(0, 0, s * 24), BLACK, M.Basalt) -- sourcils
				local eye = k.egg(13, 7, 5, at * CF(s * 17, 47, -12) * rad(0, 0, s * 16), LAVA, M.Neon, Q)
				k.glow(eye, rgb(255, 70, 40), 40, 1.2)
				k.egg(3, 6, 2, at * CF(s * 17, 47, -14.6), BLACK, M.SmoothPlastic, Q)
				for i = 0, 6 do -- cornes
					local t = i / 6
					k.put(9 - t * 7.4, 12, 9 - t * 7.4, at * CF(s * (34 + 28 * math.sin(t * 1.5)), 64 + i * 9, -4 - t * 10) * rad(0, 0, s * (-46 + t * 58)), i % 2 == 0 and BLACK or rgb(66, 54, 58), M.Slate)
				end
				for i = 0, 2 do k.put(3.4, 11 - i * 2.4, 3, at * CF(s * (4 + i * 4.4), 26 + i * 1.2, -11), BONE, M.Marble) end
				k.put(5, 18, 5, at * CF(s * 17.5, 9, -11) * rad(0, 0, s * 5), BONE, M.Marble) -- crocs du bas
			end
			k.put(28, 30, 20, at * CF(0, 45, 0), rgb(44, 38, 44), M.Basalt)
			k.egg(12, 11, 8, at * CF(0, 38, -11), rgb(62, 52, 56), M.Basalt)
			k.put(100, 5, 24, at * CF(0, 62, 0), BLOOD, M.Wood)
			k.roof(at * CF(0, 66, 0), 92, 34, { Tip = BLOOD })
		end
		-- Cour des supplices : colonnes de feu, bannières, épées plantées des vaincus
		duel(k, d, rgb(70, 58, 62), BLOOD)
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 4 do
				local z = -160 + i * 32
				k.col(34, 2.6, s * 62, 1, z, rgb(56, 48, 54), M.Slate)
				k.box(8, 2, 8, s * 62, 35, z, BLACK, M.Slate)
				k.brazier(s * 62, 37, z, LAVA, 1.4)
				k.banner(s * 82, 1, z, 30, ({ "魔", "血", "天", "殺", "尊" })[i + 1], BLOOD, s < 0 and 180 or 0)
			end
			for i = 0, 13 do
				k.sword(k.At(s * rng:NextNumber(100, 190), 0, rng:NextNumber(-165, -30)) * rad(rng:NextNumber(-16, 16), rng:NextNumber(0, 180), rng:NextNumber(-16, 16)), rng:NextNumber(8, 15), rgb(110, 106, 114), BLACK)
			end
			for i = 0, 5 do k.tree("Mort", s * (108 + i % 3 * 32), 1, -8 + i * 34, 1.7) end
			k.hall(s * 150, 1, 60, s * 90, 88, 34, { H = 15, Floors = 2, Lamp = LAVA, Sign = s < 0 and "Salle du sang" or "Salle des lames" })
			-- Le gardien de pierre, sabre au sol
			local at = k.At(s * 48, 1, -14)
			k.put(18, 5, 18, at * CF(0, 2.5, 0), BLACK, M.Slate)
			for _, q in ipairs({ -1, 1 }) do
				k.put(5, 16, 6, at * CF(q * 3.6, 13, 0), rgb(70, 60, 66), M.Basalt)
				k.put(4.6, 15, 5, at * CF(q * 8.6, 29, -2) * rad(-22, 0, q * 10), rgb(70, 60, 66), M.Basalt)
				k.put(2, 8, 2, at * CF(q * 3.4, 46, 0) * rad(0, 0, q * -24), BONE, M.Marble)
				k.egg(1.6, 1, 0.8, at * CF(q * 1.6, 41, -3.7), LAVA, M.Neon, Q)
			end
			k.put(14, 17, 9, at * CF(0, 28, 0), rgb(60, 50, 58), M.Basalt)
			k.put(15, 3, 10, at * CF(0, 20.5, 0), BLOOD, M.Fabric)
			k.egg(7.4, 8.6, 7.6, at * CF(0, 40.6, 0), rgb(78, 66, 72), M.Basalt)
			k.sword(at * CF(0, 4.6, -9), 24, rgb(130, 126, 136), BLOOD)
		end
		-- La citadelle
		k.stairs(0, 1, -24, 56, 48, 0.6, 1.35)
		k.terrace(-112, 112, 40.6, 260, 1, 29.8, rgb(46, 40, 46), M.Basalt)
		for _, s in ipairs({ -1, 1 }) do
			k.rail(s * 31, 42, s * 110, 42, 29.8, rgb(84, 70, 76))
			k.brazier(s * 36, 29.8, 50, LAVA, 2)
			local at = k.At(s * 92, 29.8, 190)
			for f = 0, 6 do
				local w = 26 - f * 1.6
				k.put(w, 16, w, at * CF(0, 8 + f * 18, 0), f % 2 == 0 and rgb(46, 40, 46) or rgb(56, 47, 53), M.Brick)
				k.roof(at * CF(0, 17 + f * 18, 0), w + 9, w + 9, { Flat = true, Tip = BLOOD })
				k.put(4, 8, w + 0.6, at * CF(0, 9 + f * 18, 0), LAVA, M.Neon, Q)
			end
			k.spire(at * CF(0, 128, 0), 26, { Steep = 2, Tip = BLOOD })
		end
		k.hall(0, 29.8, 142, 0, 122, 62, { H = 28, Floors = 5, Base = 4, Lamp = LAVA, Top = true, Sign = "Palais du Démon céleste", Inside = function(cf, w, dd)
			local at = cf * CF(0, 0, dd * 0.34)
			for i = 0, 3 do k.put(40 - i * 7, 1.3, 16 - i * 2.4, at * CF(0, 0.65 + i * 1.3, 0), i % 2 == 0 and BLACK or BLOOD, M.Marble) end
			k.put(9, 3, 6, at * CF(0, 6.6, 1), BLACK, M.Metal)
			k.put(11, 15, 1.6, at * CF(0, 13, 4), BLOOD, M.Fabric)
			for i = -4, 4 do k.put(1.3, 17 - math.abs(i) * 2, 1.3, at * CF(i * 1.7, 17, 5) * rad(0, 0, i * -11), rgb(150, 146, 158), M.Metal) end
			for _, s in ipairs({ -1, 1 }) do
				k.put(1.8, 3.4, 6, at * CF(s * 5.2, 8.6, 0.6), rgb(196, 146, 60), M.Metal)
				for i = 0, 3 do
					local p = cf * CF(s * 17, 0, -dd * 0.36 + i * 12)
					k.put(4, 1, 4, p * CF(0, 0.5, 0), BLACK, M.Slate)
					local fire = k.put(2, 1, 2, p * CF(0, 4.4, 0), LAVA, M.Neon, Q)
					k.put(1.2, 4, 1.2, p * CF(0, 2.4, 0), BLACK, M.Metal)
					if i % 2 == 0 then k.glow(fire, rgb(255, 80, 50), 34, 0.9) end
				end
			end
		end })
		-- Lune de sang suspendue derrière la citadelle
		k.ring(k.At(0, 196, 214), 44, 4.4, BLOOD, M.Neon, 40)
		k.ring(k.At(0, 196, 214), 38, 1.6, BLACK, M.Metal, 36)
	end

	--------------------------------------------------------------
	-- Namgung : palais d'azur et avenue des épées
	--------------------------------------------------------------
	function build.Namgung(k, d)
		local STEEL, AZURE = rgb(206, 216, 230), rgb(60, 110, 190)
		k.box(376, 0.6, 470, 0, 0, 0, rgb(206, 208, 212), M.Slate)
		k.gate(0, 0.6, -232, 0, 24, 28, "Namgung", 2)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 40, -232, s * 184, -232, 18, 0.6, 4)
			k.wall(s * 184, -232, s * 184, 232, 18, 0.6, 4)
			k.pagoda(s * 164, 0.6, -210, 15, 4)
			k.lion(s * 25, 0.6, -252, 0, 1.6)
			-- Bassins le long de l'avenue, une épée de pierre tous les vingt pas
			k.box(26, 0.7, 120, s * 30, 0.4, -146, rgb(96, 160, 196), M.Glass, 0, { Reflectance = 0.2 })
			for _, o in ipairs({ { 0, -60.6, 28, 1.4 }, { 0, 60.6, 28, 1.4 }, { -13.6, 0, 1.4, 122 }, { 13.6, 0, 1.4, 122 } }) do k.box(o[3], 1.4, o[4], s * 30 + o[1], 0.6, -146 + o[2], WHITE, M.Marble) end
			for i = 0, 3 do
				k.box(7, 4, 7, s * 30, 0.6, -192 + i * 30, WHITE, M.Marble)
				k.sword(k.At(s * 30, 4, -192 + i * 30), 26, STEEL, AZURE)
				k.tree("Saule", s * 54, 0.6, -190 + i * 32, 1.4)
			end
			k.hall(s * 128, 0.6, -120, s * 90, 72, 34, { H = 13, Floors = 2, Sign = s < 0 and "Pavillon du Ciel" or "Pavillon des Invités" })
			k.hall(s * 128, 0.6, 16, s * 90, 80, 36, { H = 14, Floors = 2, Sign = s < 0 and "Salle des lames" or "Salle des ancêtres" })
			k.pavilion(s * 76, 0.6, 50, 13)
			for i = 0, 4 do k.banner(s * 44, 0.6, -70 + i * 22, 22, "劍", AZURE, s < 0 and 180 or 0) end
			k.pagoda(s * 122, 0.6, 150, 20, 6)
			for i = 0, 5 do k.tree("Pin", s * (150 + i % 2 * 14), 0.6, 80 + i * 24, 1.5) end
		end
		k.box(74, 1.3, 74, d.Arena.X, 0.6, d.Arena.Z, WHITE, M.Marble)
		k.box(78, 0.7, 78, d.Arena.X, 0.6, d.Arena.Z, rgb(150, 170, 200), M.Marble)
		duel(k, d, rgb(236, 240, 246), AZURE)
		k.terrace(-86, 86, 60, 172, 0.6, 12.6, rgb(180, 188, 200), M.Marble)
		k.stairs(0, 0.6, 28, 44, 20, 0.6, 1.6)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 24, 61, s * 85, 61, 12.6) k.rail(s * 85, 61, s * 85, 171, 12.6) end
		k.hall(0, 12.6, 118, 0, 112, 54, { H = 22, Floors = 3, Base = 3, Top = true, Sign = "Palais de l'Azur", Inside = function(cf, w, dd)
			local at = cf * CF(0, 0, dd * 0.34)
			k.put(30, 1.6, 12, at * CF(0, 0.8, 0), WHITE, M.Marble)
			k.put(6, 2, 4, at * CF(0, 2.6, 1), rgb(120, 70, 45), M.Wood)
			k.put(7, 7, 0.8, at * CF(0, 6.4, 3), AZURE, M.Fabric)
			for i = -3, 3 do if i ~= 0 then k.sword(at * CF(i * 5, 1.4, 4), 12, STEEL, AZURE) end end
			for _, s in ipairs({ -1, 1 }) do for i = 0, 3 do k.put(5, 1, 3, cf * CF(s * 16, 1.4, -dd * 0.3 + i * 8), DARK, M.Wood) k.put(2.4, 0.5, 2.4, cf * CF(s * 20.4, 0.4, -dd * 0.3 + i * 8), AZURE, M.Fabric, Q) end end
		end })
		-- L'Épée du Ciel : on la voit depuis les remparts de Luoyang
		k.spike(0, 206, 26, 26, M.Limestone)
		k.sword(k.At(0, 16, 206) * rad(0, 0, 5), 150, rgb(190, 206, 226), AZURE, rgb(150, 205, 255))
	end

	--------------------------------------------------------------
	-- Tang : murs noirs, bambous, jardins de poison
	--------------------------------------------------------------
	function build.Tang(k, d)
		local JADE, VENOM = rgb(54, 130, 84), rgb(132, 226, 92)
		k.box(350, 0.6, 440, 0, 0, 0, rgb(92, 104, 88), M.Cobblestone)
		k.gate(0, 0.6, -218, 0, 18, 22, "Tang", 1)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 30, -218, s * 172, -218, 17, 0.6, 3)
			k.wall(s * 172, -218, s * 172, 216, 17, 0.6, 3)
			for i = 0, 25 do k.tree("Bambou", s * rng:NextNumber(182, 236), 0, -225 + i * 18, 1.25) end
			for i = 0, 7 do k.tree("Bambou", s * rng:NextNumber(40, 160), 0.6, -240 - i % 2 * 12, 1.2) end
			for i = 0, 6 do k.tree("Bambou", s * (30 + i % 2 * 6), 0.6, -190 + i * 13, 0.8) end
			for i = 0, 8 do k.tree(i % 3 == 0 and "Erable" or "Bambou", s * (72 + i % 3 * 15), 0.6, 118 + math.floor(i / 3) * 26, 1.2) end
			k.pavilion(s * 92, 0.6, -8, 12)
			k.hall(s * 146, 0.6, -72, s * 90, 40, 22, { H = 10, Lamp = VENOM })
			-- Ruelles : murs intérieurs qui coupent la vue
			k.wall(s * 60, -176, s * 60, -110, 13, 0.6)
			k.wall(s * 60, -110, s * 118, -110, 13, 0.6)
			k.wall(s * 60, -34, s * 172, -34, 13, 0.6)
			k.hall(s * 130, 0.6, 52, s * 90, 70, 32, { H = 12, Floors = 2, Lamp = VENOM, Sign = s < 0 and "Salle des remèdes" or "Salle des aiguilles" })
			for i = 0, 4 do k.tree("Bambou", s * 160, 0.6, 105 + i * 20, 1) k.lantern(s * 24, 0.6, -196 + i * 20) end
		end
		-- Jardin des poisons, à gauche
		for i = 0, 11 do
			local x, z = -156 + i % 3 * 28, -198 + math.floor(i / 3) * 21
			k.box(23, 1.4, 15, x, 0.6, z, rgb(70, 50, 40), M.Wood)
			k.box(21.6, 0.3, 13.6, x, 1.9, z, rgb(58, 44, 36), M.Ground)
			local color = ({ rgb(150, 60, 170), rgb(200, 40, 60), rgb(110, 200, 80), rgb(230, 190, 60) })[i % 4 + 1]
			for n = 0, 9 do
				local at = k.At(x - 8.6 + n % 5 * 4.3, 2.2, z - 3.4 + math.floor(n / 5) * 6.6)
				k.put(0.3, 2.4, 0.3, at * CF(0, 1.2, 0), JADE, M.Grass, Q)
				k.egg(2, 1.3, 2, at * CF(0, 2.8, 0), color, i % 3 == 0 and M.Neon or M.SmoothPlastic, Q)
				k.egg(2.6, 0.7, 1.6, at * CF(0.6, 1, 0), JADE, M.Grass, Q)
			end
		end
		-- Champ de tir aux aiguilles, à droite
		for i = 0, 5 do
			local at = k.At(82 + i * 15, 0.6, -182)
			k.put(1, 7, 1, at * CF(0, 3.5, 0), DARK, M.Wood)
			for r = 0, 2 do cylinder(0.8 + r * 0.14, 3.6 - r * 1.2, at * CF(0, 7, -0.6) * rad(0, 90, 0), r % 2 == 0 and WHITE or rgb(170, 40, 40), M.Fabric, k.Model) end
			for n = 0, 4 do k.put(0.12, 0.12, 2, at * CF(rng:NextNumber(-2, 2), 7 + rng:NextNumber(-2, 2), -1.8), rgb(200, 206, 214), M.Metal, Q) end
			k.box(12, 0.2, 40, 82 + i * 15, 0.5, -150, i % 2 == 0 and rgb(112, 124, 104) or rgb(98, 110, 92), M.Slate)
		end
		-- Chaudrons
		for i = 0, 3 do
			local x, z = (i % 2 == 0 and -1 or 1) * (78 + math.floor(i / 2) * 30), -66
			k.col(5, 4.6, x, 2, z, rgb(44, 46, 44), M.Metal)
			local brew = k.col(0.6, 4, x, 6.8, z, VENOM, M.Neon)
			k.glow(brew, VENOM, 20, 0.8)
			local s = Instance.new("Smoke")
			s.Color, s.Opacity, s.RiseVelocity, s.Size = VENOM, 0.12, 4, 2
			s.Parent = brew
		end
		duel(k, d, rgb(136, 148, 130), rgb(36, 70, 50))
		k.hall(0, 0.6, 46, 0, 96, 46, { H = 18, Floors = 2, Base = 5, Lamp = VENOM, Top = true, Sign = "Hall des Mille Aiguilles", Inside = function(cf, w, dd)
			for i = -4, 4 do
				k.put(5, 9, 1.4, cf * CF(i * 9, 4.5, dd * 0.43), DARK, M.Wood)
				for n = 0, 8 do k.put(1.1, 1.3, 1.8, cf * CF(i * 9 - 1.5 + n % 3 * 1.5, 2 + math.floor(n / 3) * 2.6, dd * 0.42), n % 2 == 0 and VENOM or rgb(150, 60, 170), M.Glass, Q) end
			end
			k.put(26, 1.4, 9, cf * CF(0, 0.7, dd * 0.24), rgb(60, 80, 62), M.Marble)
			k.put(6, 6, 1, cf * CF(0, 5, dd * 0.3), JADE, M.Fabric)
			k.put(5, 1.8, 3.4, cf * CF(0, 2.3, dd * 0.25), DARK, M.Wood)
		end })
		k.pagoda(0, 0.6, 150, 34, 7)
		-- Les Mille Mécanismes : roues autour de la tour
		for f = 0, 3 do
			local at = k.At(0, 26 + f * 16, 150) * rad(90, 0, 0)
			k.ring(at, 27 - f * 1.6, 1.2, f % 2 == 0 and rgb(170, 130, 60) or rgb(80, 84, 80), M.Metal, 26)
			for i = 0, 5 do k.put(0.6, 0.6, 6, at * rad(0, 0, i * 60 + f * 20) * CF(27 - f * 1.6, 0, 0), rgb(200, 206, 214), M.Metal, Q) end
		end
	end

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
			-- Sabres croisés au-dessus de la porte
			local saber = k.At(s * 38, 0.6, -232) * rad(0, 0, s * 33)
			k.put(9, 74, 2, saber * CF(0, 37, 0), IRON, M.Metal)
			k.put(4, 70, 2.4, saber * CF(s * 4.4, 40, 0), rgb(208, 210, 218), M.Metal, Q)
			k.put(13, 2.6, 13, saber * CF(0, 74, 0), C.Gold, M.Metal)
			k.put(3.6, 18, 3.6, saber * CF(0, 84, 0), FLAG, M.Fabric)
			k.ring(saber * CF(0, 96, 0), 3.6, 1.1, C.Gold, M.Metal, 12)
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

	--------------------------------------------------------------
	-- Mont Hua : terrasse dans la falaise, trois pics, ponts suspendus, pruniers partout
	--------------------------------------------------------------
	function build.MontHua(k, d)
		for _, q in ipairs({ { 0, 430, 380, 170 }, { -210, 330, 300, 125 }, { 215, 340, 320, 130 }, { -300, 120, 200, 90 }, { 305, 110, 210, 92 } }) do k.mount(q[1], q[2], q[3], q[4], M.Limestone, M.Snow) end
		for i = 0, 9 do k.spike((i % 2 == 0 and 1 or -1) * rng:NextNumber(205, 290), -230 + i * 26, rng:NextNumber(60, 170), rng:NextNumber(12, 22)) end
		k.arch(0, 0, -272, 0, 22, 26, "華山")
		for i = 0, 5 do for _, s in ipairs({ -1, 1 }) do k.tree("Prunier", s * (24 + i % 2 * 12), 0, -282 + i * 11, 1.5) end end
		k.stairs(0, 0, -250, 26, 36, 0.6, 1.4)
		k.terrace(-60, 60, -199.6, -160, 0, 21.6)
		for _, s in ipairs({ -1, 1 }) do k.pavilion(s * 40, 21.6, -180, 13) k.tree("Prunier", s * 24, 21.6, -186, 1.3) k.rail(s * 15, -198, s * 59, -198, 21.6) end
		k.stairs(0, 21.6, -160, 26, 36, 0.6, 1.4)
		-- Socle de falaise sous la terrasse
		k.terrace(-140, 140, -109.6, 190, 0, 43.2, rgb(158, 150, 138), M.Rock)
		for _, s in ipairs({ -1, 1 }) do
			for z = -90, 170, 65 do k.mount(s * 158, z, 38, 40, M.Limestone) end
			k.rail(s * 15, -108, s * 138, -108, 43.2)
			k.hall(s * 104, 43.2, -30, s * 90, 64, 30, { H = 13, Floors = 2, Sign = s < 0 and "Salle des vingt-quatre pétales" or "Salle du thé" })
			for i = 0, 8 do k.tree("Prunier", s * (44 + i % 3 * 13), 43.2, -92 + math.floor(i / 3) * 5 + i * 11, 1.5 + i % 3 * 0.25) end
			for i = 0, 2 do k.banner(s * 38, 43.2, -88 + i * 36, 20, "梅", rgb(196, 70, 110), s < 0 and 180 or 0) end
			for i = 0, 3 do k.tree("Prunier", s * (62 + i * 20), 43.2, 168, 1.8) end
		end
		duel(k, d, rgb(240, 226, 226), rgb(176, 84, 112))
		k.hall(0, 43.2, 92, 0, 106, 50, { H = 20, Floors = 3, Base = 5, Lamp = rgb(255, 170, 190), Top = true, Sign = "Hall de la Fleur de prunier", Inside = function(cf, w, dd)
			k.put(28, 1.6, 11, cf * CF(0, 0.8, dd * 0.32), WHITE, M.Marble)
			k.put(5, 1, 5, cf * CF(0, 2, dd * 0.32), rgb(196, 70, 110), M.Fabric)
			k.put(20, 12, 0.3, cf * CF(0, 9, dd * 0.47), rgb(244, 236, 220), M.Fabric, Q)
			for i = 0, 11 do k.egg(1.6, 1.6, 0.4, cf * CF(-7 + i * 1.3, 7 + (i * 5 % 7), dd * 0.46), rgb(236, 120, 160), M.SmoothPlastic, Q) end
		end })
		-- Pics reliés par des ponts suspendus
		local function rope(a, b, w)
			local n, last = math.floor((b - a).Magnitude / 4), nil
			for i = 0, n do
				local t = i / n
				local p = a:Lerp(b, t) - V3(0, math.sin(t * math.pi) * 5, 0)
				if last then
					k.beam(last, p, w, 0.5, i % 2 == 0 and rgb(140, 98, 66) or rgb(122, 84, 56), M.WoodPlanks)
					for _, s in ipairs({ -1, 1 }) do
						local side = (b - a).Unit
						local o = V3(-side.Z * s * w / 2, 3, side.X * s * w / 2)
						k.beam(last + o, p + o, 0.3, 0.3, rgb(196, 170, 120), M.Fabric)
						if i % 3 == 0 then k.box(0.4, 3.4, 0.4, p.X + o.X, p.Y - 0.2, p.Z + o.Z, DARK, M.Wood, 0, { CastShadow = false }) end
					end
				end
				last = p
			end
		end
		for i, q in ipairs({ { -236, -30, 60, 26 }, { 238, -10, 74, 28 }, { 232, -120, 92, 20 } }) do
			local x, z, h, r = q[1], q[2], q[3], q[4]
			k.spike(x, z, h - 4, r * 0.8)
			k.disc(6, r, x, h - 5.4, z, rgb(158, 150, 138), M.Rock)
			k.disc(0.4, r - 1, x, h + 0.3, z, rgb(120, 150, 92), M.Grass)
			if i == 3 then k.pagoda(x, h + 0.6, z, 12, 5) else k.pavilion(x, h + 0.6, z, 14, i * 30) end
			for n = 0, 3 do local a = n * 1.57 + 0.78 k.tree(n % 2 == 0 and "Prunier" or "Pin", x + math.cos(a) * (r - 5), h + 0.6, z + math.sin(a) * (r - 5), 1.2) end
		end
		rope(V3(-139, 43.4, -80), V3(-212, 60.6, -36), 6)
		rope(V3(139, 43.4, -80), V3(214, 74.6, -22), 6)
		rope(V3(238, 74.6, -36), V3(233, 92.6, -102), 6)
		-- La falaise aux mille coups d'épée
		for i = 0, 15 do k.put(rng:NextNumber(14, 34), 0.8, 1.4, k.At(rng:NextNumber(-60, 60), rng:NextNumber(60, 120), 189) * rad(0, 0, rng:NextNumber(-60, 60)), DARK, M.Slate, Q) end
		k.box(150, 92, 10, 0, 43.2, 196, rgb(170, 162, 150), M.Limestone)
	end

	local PAL = {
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
		Culte = { Wall = rgb(58, 48, 54), Post = rgb(110, 16, 22), Tile = rgb(34, 30, 38), Ridge = rgb(120, 16, 24), Trim = rgb(150, 20, 28), Stone = rgb(70, 62, 68), Floor = rgb(64, 55, 60), Flag = rgb(150, 18, 26), Flame = rgb(255, 80, 40), Rug = rgb(120, 12, 20) },
		Namgung = { Wall = rgb(240, 242, 246), Post = rgb(52, 74, 118), Tile = rgb(48, 98, 172), Ridge = rgb(34, 52, 92), Trim = rgb(96, 140, 200), Stone = rgb(198, 202, 210), Flag = rgb(60, 110, 190), Rug = rgb(50, 84, 150) },
		Tang = { Wall = rgb(74, 82, 74), Post = rgb(34, 40, 36), Tile = rgb(38, 66, 52), Ridge = rgb(24, 30, 28), Trim = rgb(54, 130, 84), Stone = rgb(112, 120, 108), Flag = rgb(54, 130, 84), Flame = rgb(160, 230, 110), Rug = rgb(40, 90, 60) },
		Peng = { Wall = rgb(196, 172, 142), Post = rgb(84, 44, 32), Tile = rgb(128, 50, 40), Ridge = rgb(70, 32, 28), Trim = rgb(180, 60, 45), Stone = rgb(134, 124, 114), Flag = rgb(170, 44, 36), Rug = rgb(140, 40, 32) },
		Zhuge = { Wall = rgb(228, 222, 234), Post = rgb(62, 46, 80), Tile = rgb(96, 68, 136), Ridge = rgb(50, 38, 68), Trim = rgb(150, 112, 190), Stone = rgb(160, 154, 168), Flag = rgb(130, 90, 170), Flame = rgb(214, 170, 255), Rug = rgb(90, 60, 130) },
		Murong = { Wall = rgb(236, 240, 236), Post = rgb(44, 84, 90), Tile = rgb(52, 130, 138), Ridge = rgb(32, 62, 70), Trim = rgb(110, 190, 190), Stone = rgb(178, 184, 182), Flag = rgb(70, 160, 170), Flame = rgb(170, 236, 236), Rug = rgb(50, 120, 128) },
		MontHua = { Wall = rgb(244, 236, 230), Post = rgb(96, 40, 52), Tile = rgb(72, 66, 84), Ridge = rgb(120, 48, 70), Trim = rgb(206, 100, 136), Stone = rgb(176, 170, 164), Flag = rgb(196, 70, 110), Flame = rgb(255, 190, 200), Rug = rgb(180, 70, 104) },
	}
	for _, d in ipairs(Config.Domains) do
		local k = Kit.new("Domaine" .. d.Id, Config.DomainFrame(d), PAL[d.Id])
		build[d.Id](k, d)
		task.wait() -- l'installation respire entre deux domaines
	end
end

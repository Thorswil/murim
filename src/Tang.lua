	--------------------------------------------------------------
	-- Clan Tang : derrière les bambous, un jardin où rien ne se touche, et des laboratoires qui fument jour et nuit
	--------------------------------------------------------------
	function build.Tang(k, d)
		local JADE, VENOM, PLUM, ROCK = rgb(54, 130, 84), rgb(132, 226, 92), rgb(150, 60, 170), rgb(98, 108, 96)
		local STEEL, BRASS = rgb(200, 206, 214), rgb(170, 130, 60)
		for _, q in ipairs({ { 0, 500, 330, 190 }, { -225, 360, 270, 125 }, { 232, 350, 240, 125 }, { 300, 140, 190, 84 }, { -305, 190, 170, 80 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Grass) end
		for i = 0, 11 do k.spike((i % 2 == 0 and 1 or -1) * rng:NextNumber(205, 280), -220 + i * 15, rng:NextNumber(40, 120), rng:NextNumber(10, 18)) end -- les pitons verts du Sichuan
		local function edge(...) wing.edge(k, ...) end
		local function sides(...) wing.sides(k, ...) end
		local function bamboo(x, y, z, size) k.tree("Bambou", x, y, z, size or 1) end
		local function brew(x, y, z, r, color) -- un liquide qui luit et qui fume
			local top = k.disc(0.4, r, x, y, z, color, M.Neon)
			k.glow(top, color, 18, 0.6)
			local s = Instance.new("Smoke")
			s.Color, s.Opacity, s.RiseVelocity, s.Size, s.Parent = color, 0.1, 3, 2, top
		end

		-- 1. La porte, presque avalée par les bambous
		k.gate(0, 0, -262, 0, 20, 23, "Tang", 1)
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 33, -262, s * 150, -250, 15, 0, 3)
			for i = 0, 7 do bamboo(s * (30 + i * 15), 0, -276 - i % 2 * 9, 1.2) end
			for i = 0, 3 do bamboo(s * (24 + i % 2 * 9), 0, -248 + i * 11, 1) end
		end
		k.stairs(0, 0, -238.6, 30, 24, 0.6, 1.4)

		-- 2. Le jardin des poisons, et la serre des fleurs qui ne supportent pas le vent
		k.terrace(-150, 150, -205, -110, 0, 14.4, ROCK, M.Rock)
		for _, s in ipairs({ -1, 1 }) do k.box(114, 0.12, 90, s * 91, 14.32, -157, rgb(82, 96, 64), M.Grass) end
		edge(149, 18, -204, 14.4) sides(149, -203, -112, 14.4)
		local petals = { PLUM, rgb(200, 40, 60), rgb(110, 200, 80), rgb(230, 190, 60) }
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, s < 0 and 8 or 3 do
				local x, z = s * (54 + i % 3 * 30), -188 + math.floor(i / 3) * 27
				if s > 0 then x, z = 40 + i % 2 * 26, -184 + math.floor(i / 2) * 40 end
				k.box(20, 1.4, 14, x, 14.4, z, rgb(70, 50, 40), M.Wood) k.box(18.6, 0.3, 12.6, x, 15.7, z, rgb(58, 44, 36), M.Ground)
				for n = 0, 5 do
					local at = k.At(x - 6 + n % 3 * 6, 16, z - 3 + math.floor(n / 3) * 6)
					k.put(0.3, 2.4, 0.3, at * CF(0, 1.2, 0), JADE, M.Grass, Q) k.egg(2, 1.3, 2, at * CF(0, 2.8, 0), petals[i % 4 + 1], i % 3 == 0 and M.Neon or M.SmoothPlastic, Q) k.egg(2.6, 0.7, 1.6, at * CF(0.6, 1, 0), JADE, M.Grass, Q)
				end
			end
			k.lantern(s * 22, 14.4, -196) k.lantern(s * 22, 14.4, -146)
			k.box(1.6, 0.14, 88, s * 32, 14.36, -157, VENOM, M.Neon, 0, Q) k.box(1.6, 0.14, 88, s * 32, 25.16, -60, VENOM, M.Neon, 0, Q) -- les rigoles : ce qui coule des chaudrons arrose le jardin
		end
		-- La serre : on y entre par devant, l'allée passe entre deux rangs de plantes carnivores
		for i = 0, 4 do for _, s in ipairs({ -1, 1 }) do k.col(12, 0.4, 114 + s * 17, 14.4, -190 + i * 15, DARK, M.Metal) k.beam((k.At(114 + s * 17, 26.4, -190 + i * 15)).Position, (k.At(114, 33, -190 + i * 15)).Position, 0.5, 0.5, DARK, M.Metal) end end
		for _, s in ipairs({ -1, 1 }) do
			k.put(0.3, 12, 60, k.At(114 + s * 17, 20.4, -160), rgb(170, 220, 180), M.Glass, { Transparency = 0.6 })
			k.put(18.4, 0.3, 60, k.At(114 + s * 8.5, 29.7, -160) * rad(0, 0, s * -21.2), rgb(170, 220, 180), M.Glass, { Transparency = 0.6 })
			k.box(9, 1.6, 54, 114 + s * 11.4, 14.4, -160, rgb(58, 44, 36), M.Ground)
			for i = 0, 4 do
				local at = k.At(114 + s * 11, 16, -182 + i * 11)
				k.put(0.7, 5, 0.7, at * CF(0, 2.5, 0) * rad(0, 0, s * 9), JADE, M.Grass) k.egg(4, 3, 4.4, at * CF(-s * 0.5, 5.8, 0) * rad(0, 0, s * 24), i % 2 == 0 and PLUM or rgb(176, 36, 60), M.SmoothPlastic) k.egg(2.8, 1, 3.2, at * CF(-s * 1.8, 6.4, 0) * rad(0, 0, s * 24), VENOM, M.Neon, Q)
			end
		end
		k.stairs(0, 14.4, -135.2, 30, 18, 0.6, 1.4)

		-- 3. La cour des aiguilles : le duel au centre, les cibles à droite, les chaudrons à gauche
		k.terrace(-150, 150, -110, -10, 0, 25.2, ROCK, M.Rock)
		edge(149, 18, -109, 25.2) sides(149, -108, -12, 25.2)
		duel(k, d, rgb(136, 148, 130), rgb(36, 70, 50))
		for i = 0, 4 do
			local at = k.At(66 + i * 17, 25.2, -98)
			k.put(1, 7, 1, at * CF(0, 3.5, 0), DARK, M.Wood)
			for r = 0, 2 do cylinder(0.8 + r * 0.14, 3.6 - r * 1.2, at * CF(0, 7, 0.6) * rad(0, 90, 0), r % 2 == 0 and WHITE or rgb(170, 40, 40), M.Fabric, k.Model) end
			for _ = 0, 3 do k.put(0.12, 0.12, 2, at * CF(rng:NextNumber(-2, 2), 7 + rng:NextNumber(-2, 2), 1.8), STEEL, M.Metal, Q) end
			k.box(12, 0.12, 56, 66 + i * 17, 25.12, -66, i % 2 == 0 and rgb(112, 124, 104) or rgb(90, 102, 86), M.Slate)
		end
		for i = 0, 3 do
			local x, z = -(68 + i % 2 * 38), -86 + math.floor(i / 2) * 44
			for n = 0, 2 do local a = n * 2.09 k.col(2, 0.6, x + math.cos(a) * 3.4, 25.2, z + math.sin(a) * 3.4, DARK, M.Metal) end
			k.disc(0.4, 3.4, x, 25.1, z, rgb(255, 130, 60), M.Neon) k.col(5, 4.6, x, 27, z, rgb(44, 46, 44), M.Metal)
			brew(x, 32, z, 4, i % 2 == 0 and VENOM or PLUM)
		end
		for _, s in ipairs({ -1, 1 }) do for i = 0, 2 do k.banner(s * 42, 25.2, -100 + i * 30, 19, ({ "毒", "唐", "針" })[i + 1], JADE, s < 0 and 180 or 0) end bamboo(s * 140, 25.2, -22, 1) bamboo(s * 52, 25.2, -20, 0.9) end
		k.stairs(0, 25.2, -35.2, 30, 18, 0.6, 1.4)

		-- 4. Le quartier du clan : dortoir à étage, réfectoire où chacun goûte le plat du voisin
		k.terrace(-150, 150, -10, 74, 0, 36, ROCK, M.Rock)
		edge(149, 18, -9, 36) sides(149, -8, 72, 36)
		k.hall(-106, 36, 32, -90, 64, 30, { H = 12, Floors = 2, Rooms = { "Dortoir" }, Sign = "Dortoir", Lamp = VENOM })
		k.hall(106, 36, 32, 90, 64, 30, { H = 14, Sign = "Réfectoire", Lamp = VENOM })
		for _, s in ipairs({ -1, 1 }) do for i = 0, 2 do bamboo(s * (44 + i % 2 * 8), 36, 4 + i * 27, 1) end bamboo(s * 142, 36, 32, 1) k.lantern(s * 22, 36, 0) end
		k.stairs(0, 36, 48.8, 28, 18, 0.6, 1.4)

		-- 5. La cour des alambics : à gauche les venins, à droite les mécanismes
		k.terrace(-150, 150, 74, 156, 0, 46.8, ROCK, M.Rock)
		edge(149, 17, 75, 46.8)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 149, 96, s * 149, 154, 46.8) end -- les ponts partent devant
		k.hall(-108, 46.8, 121, -90, 52, 30, { H = 14, Sign = "Laboratoire des venins", Lamp = VENOM, Inside = function(cf, w, dd)
			for i = 0, 2 do -- alambics : la cornue, le col, le flacon qui recueille
				local at, color = cf * CF((i - 1) * w * 0.27, 0, dd * 0.3), ({ VENOM, PLUM, rgb(230, 190, 60) })[i + 1]
				k.put(9, 3, 4, at * CF(0, 1.5, 0), DARK, M.Wood) k.egg(3.4, 3.4, 3.4, at * CF(-2, 4.8, 0), color, M.Glass, { Transparency = 0.25 }) k.put(0.5, 0.5, 4.6, at * CF(0.4, 6, 0) * rad(0, 90, 0) * rad(-24, 0, 0), BRASS, M.Metal, Q) k.egg(2, 2.2, 2, at * CF(2.8, 4.1, 0), color, M.Neon, Q)
			end
			for i = -1, 1, 2 do -- les cages : scorpions, serpents, crapauds
				local at = cf * CF(i * w * 0.27, 0, -dd * 0.1)
				k.put(8, 2.4, 4, at * CF(0, 1.2, 0), DARK, M.Wood) k.put(7.4, 3, 3.6, at * CF(0, 3.9, 0), rgb(170, 220, 180), M.Glass, { Transparency = 0.65 })
				for n = 0, 2 do k.egg(1.5, 0.9, 1.8, at * CF((n - 1) * 2.2, 2.9, 0), n == 1 and PLUM or JADE, M.SmoothPlastic, Q) end
			end
			for n = 0, 9 do k.put(1.2, 1.7, 1.2, cf * CF((n - 4.5) * w * 0.085, 7.4, dd * 0.44), petals[n % 4 + 1], M.Glass, Q) end
			k.put(w * 0.84, 0.4, 2, cf * CF(0, 6.4, dd * 0.44), DARK, M.Wood)
		end })
		k.hall(108, 46.8, 121, 90, 52, 30, { H = 14, Sign = "Salle des mécanismes", Lamp = VENOM, Inside = function(cf, w, dd)
			for i = 0, 2 do -- de grandes roues dentées contre le mur du fond
				local at = cf * CF((i - 1) * w * 0.25, 6, dd * 0.42)
				k.ring(at, 4.6 - i % 2, 0.8, i % 2 == 0 and BRASS or rgb(90, 94, 90), M.Metal, 14)
				for n = 0, 2 do k.put(0.5, 8.4 - i % 2 * 2, 0.5, at * rad(0, 0, n * 60), BRASS, M.Metal, Q) end
			end
			for _, s in ipairs({ -1, 1 }) do -- établis : boîtes à aiguilles ouvertes
				local at = cf * CF(s * w * 0.27, 0, 0)
				k.put(10, 3, 4, at * CF(0, 1.5, 0), WOOD, M.WoodPlanks)
				for n = 0, 2 do k.put(2.2, 0.9, 1.6, at * CF((n - 1) * 3, 3.4, 0), DARK, M.Metal) for q = 0, 2 do k.put(0.12, 1.4, 0.12, at * CF((n - 1) * 3 + (q - 1) * 0.6, 4.4, 0), STEEL, M.Metal, Q) end end
			end
			k.rack(cf * CF(0, 0, dd * 0.18))
		end })
		-- Le crapaud de jade, dans son bassin de venin
		local t = k.At(-46, 46.8, 124)
		k.disc(1.6, 13, -46, 46.8, 124, k.Pal.Stone, M.Slate) brew(-46, 48.3, 124, 11.6, VENOM)
		k.egg(11, 7, 12, t * CF(0, 5, 1), JADE, M.Marble) k.egg(9, 5, 7, t * CF(0, 7, -4.6), JADE, M.Marble) k.egg(7.4, 1, 3, t * CF(0, 6.2, -7.2), rgb(26, 60, 40), M.Marble, Q)
		for _, s in ipairs({ -1, 1 }) do k.egg(2.4, 2.4, 2.4, t * CF(s * 3, 9.8, -4.8), rgb(230, 190, 60), M.Neon, Q) k.egg(4, 3.4, 8, t * CF(s * 5.6, 3, 3), JADE, M.Marble) k.egg(2.6, 4, 3, t * CF(s * 4.4, 3, -5), JADE, M.Marble) end
		-- La pharmacie en plein air : cent tiroirs et des herbes qui sèchent
		k.pavilion(46, 46.8, 124, 16)
		for _, s in ipairs({ -1, 1 }) do for i = 0, 3 do k.box(5, 0.4, 5, 46 + s * 15, 49.4, 112 + i * 8, i % 2 == 0 and rgb(120, 140, 70) or rgb(160, 90, 70), M.Fabric) k.box(4.4, 2.6, 4.4, 46 + s * 15, 46.8, 112 + i * 8, WOOD, M.WoodPlanks) end bamboo(s * 26, 46.8, 86, 0.9) k.lantern(s * 20, 46.8, 82) end
		k.stairs(0, 46.8, 130.8, 28, 18, 0.6, 1.4)

		-- 6. Les bâtiments utiles, puis la grotte
		k.terrace(-140, 140, 156, 252, 0, 57.6, ROCK, M.Rock)
		edge(139, 17, 157, 57.6) sides(139, 158, 244, 57.6)
		wing.library(k, d, "Archives des cent poisons") wing.alchemy(k, d, "Apothicairerie") wing.forge(k, d, "Forge des aiguilles")
		wing.cave(k, d, 24, ROCK, { VENOM, rgb(170, 240, 150) })
		for _, s in ipairs({ -1, 1 }) do bamboo(s * 34, 57.6, 172, 1.1) wing.incense(k, s * 28, 57.6, 198) end

		-- 7. Le Hall des Mille Aiguilles
		k.terrace(-20, 88, 244, 308, 0, 81.6, ROCK, M.Rock)
		k.box(178, 1.4, 66, 0, 80.15, 276, k.Pal.Stone, M.Slate) k.box(173, 0.12, 61, 0, 81.52, 276, rgb(92, 104, 88), M.Cobblestone)
		k.stairs(0, 57.6, 196, 44, 40, 0.6, 1.2)
		edge(87, 25, 245, 81.6) sides(87, 246, 307, 81.6)
		k.hall(0, 81.6, 280, 0, 104, 40, { H = 19, Floors = 3, Base = 2.4, Lamp = VENOM, Top = true, Sign = "Hall des Mille Aiguilles", Inside = function(cf, _, dd)
			for i = -3, 3 do -- l'armoire aux flacons
				k.put(6, 9, 1.4, cf * CF(i * 8, 4.5, dd * 0.42), DARK, M.Wood)
				for n = 0, 5 do k.put(1.1, 1.3, 1.6, cf * CF(i * 8 - 1.7 + n % 3 * 1.7, 3 + math.floor(n / 3) * 3.4, dd * 0.4), petals[(n + i) % 4 + 1], M.Glass, Q) end
			end
			k.put(22, 1.2, 8, cf * CF(0, 0.6, dd * 0.2), rgb(60, 80, 62), M.Marble) k.put(5, 1.8, 3.4, cf * CF(0, 2.1, dd * 0.22), DARK, M.Wood)
		end })
		for _, s in ipairs({ -1, 1 }) do k.brazier(s * 31, 81.6, 247, VENOM, 1.3) k.lion(s * 30, 57.6, 192, 0, 1.5) for i = 0, 2 do bamboo(s * 78, 81.6, 254 + i * 20, 1.1) end end

		-- À droite, la tour des Mille Mécanismes et ses roues ; à gauche, l'autel des cinq venins
		wing.peak(k, 238, 40, 64, 30, ROCK, "Bambou") k.pagoda(238, 64.6, 40, 15, 6)
		for f = 0, 2 do
			local at = k.At(238, 84 + f * 15, 40) * rad(90, 0, 0)
			k.ring(at, 17 - f * 1.4, 0.9, f % 2 == 0 and BRASS or rgb(80, 84, 80), M.Metal, 20)
			for i = 0, 5 do k.put(0.6, 0.6, 5, at * rad(0, 0, i * 60 + f * 20) * CF(17 - f * 1.4, 0, 0), STEEL, M.Metal, Q) end
		end
		wing.peak(k, -234, 40, 58, 26, ROCK, "Bambou") k.pavilion(-234, 58.6, 40, 14, 30)
		for i = 0, 4 do local a = i / 5 * math.pi * 2 + 0.6 k.col(4, 1.2, -234 + math.cos(a) * 15, 58.6, 40 + math.sin(a) * 15, k.Pal.Stone, M.Slate) k.egg(2.2, 2.2, 2.2, k.At(-234 + math.cos(a) * 15, 63.4, 40 + math.sin(a) * 15), petals[i % 4 + 1], M.Neon, Q) end
		wing.rope(k, V3(149, 47, 85), V3(212, 64.6, 52), 6) wing.rope(k, V3(-149, 47, 85), V3(-211, 58.6, 51), 6)
	end


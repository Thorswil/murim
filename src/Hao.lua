	--------------------------------------------------------------
	-- Secte Hao : le Vallon des Lanternes. De la route, une rue de plaisirs ; derrière, tous les secrets du murim
	--------------------------------------------------------------
	function build.Hao(k, d)
		local ROSE, GOLD, PLUM, ROCK = rgb(190, 56, 100), rgb(214, 166, 84), rgb(88, 48, 88), rgb(130, 120, 126)
		for _, q in ipairs({ { 0, 330, 190, 82 }, { -190, 270, 150, 74 }, { 196, 266, 160, 74 } }) do k.mount(q[1], q[2], q[3], q[4], M.Rock, M.Grass) end
		local function edge(...) wing.edge(k, ...) end
		local function sides(...) wing.sides(k, ...) end
		local red, pink = rgb(255, 92, 60), rgb(255, 150, 150)
		-- Une guirlande de lanternes d'un poteau à l'autre
		local function garland(y, z, half, n)
			for _, s in ipairs({ -1, 1 }) do k.col(15, 0.5, s * half, y, z, DARK, M.Wood) end
			local a, b, last = V3(-half, y + 14.6, z), V3(half, y + 14.6, z), nil
			for i = 0, n do
				local p = a:Lerp(b, i / n) - V3(0, math.sin(i / n * math.pi) * 3, 0)
				if last then k.beam(last, p, 0.2, 0.2, DARK, M.Fabric) end
				if i > 0 and i < n then local l = k.egg(2.2, 2.6, 2.2, k.At(p.X, p.Y - 1.6, p.Z), i % 2 == 0 and red or pink, M.Neon, Q) if i == math.floor(n / 2) then k.glow(l, rgb(255, 150, 110), 30, 0.7) end end
				last = p
			end
		end

		-- 1. La rue des lanternes : thé d'un côté, dés de l'autre. Rien ne dit où l'on est
		k.box(300, 0.4, 112, 0, -0.28, -160, rgb(150, 134, 128), M.Cobblestone)
		k.arch(0, 0.12, -206, 0, 24, 24, "燈谷")
		for _, s in ipairs({ -1, 1 }) do
			k.wall(s * 17, -206, s * 148, -206, 11, 0) k.wall(s * 148, -206, s * 148, -106, 11, 0)
			for i = 0, 2 do -- étals : on y vend de tout, surtout ce qui n'est pas dessus
				local at = k.At(s * 40, 0.12, -184 + i * 25) * rad(0, s * 90, 0)
				k.put(11, 3, 4, at * CF(0, 1.5, 0), WOOD, M.WoodPlanks) k.put(12, 0.4, 7, at * CF(0, 8.4, -0.6) * rad(-12, 0, 0), ({ ROSE, PLUM, GOLD })[i + 1], M.Fabric)
				for _, x in ipairs({ -5, 5 }) do k.put(0.5, 8.4, 0.5, at * CF(x, 4.2, 1.6), DARK, M.Wood) end
				for n = 0, 3 do k.egg(1.6, 1.4, 1.6, at * CF(-3.6 + n * 2.4, 3.6, 0), ({ GOLD, pink, rgb(120, 170, 120), rgb(220, 206, 180) })[(n + i) % 4 + 1], M.SmoothPlastic, Q) end
			end
			k.tree(s < 0 and "Prunier" or "Saule", s * 66, 0.12, -192, 1.4) k.tree(s < 0 and "Saule" or "Prunier", s * 66, 0.12, -122, 1.4)
		end
		for i = 0, 2 do garland(0.12, -190 + i * 26, 27, 6) end
		k.hall(-110, 0.12, -156, -90, 60, 32, { H = 13, Floors = 2, Rooms = { "Repas" }, Sign = "Maison de thé" })
		k.hall(110, 0.12, -156, 90, 60, 32, { H = 14, Sign = "Maison de jeu", Inside = function(cf, w, dd)
			for i = 0, 3 do -- tables de dés, jetons, tabourets
				local at = cf * CF((i % 2 - 0.5) * w * 0.42, 0, (math.floor(i / 2) - 0.35) * dd * 0.36)
				k.put(7, 2.4, 4.4, at * CF(0, 1.2, 0), DARK, M.Wood) k.put(6.4, 0.2, 3.8, at * CF(0, 2.5, 0), rgb(40, 104, 74), M.Fabric)
				for n = 0, 2 do k.put(0.6, 0.6, 0.6, at * CF(n - 1, 2.9, n % 2 * 0.7) * rad(0, n * 34, 0), WHITE, M.Marble, Q) end
								k.put(1, 0.9, 1, at * CF(2.4, 3, -0.8), GOLD, M.Metal, Q)
				for _, s in ipairs({ -1, 1 }) do k.put(1.8, 1.4, 1.8, at * CF(s * 1.8, 0.7, 3.6), WOOD, M.WoodPlanks) end
			end
			k.put(16, 7, 0.4, cf * CF(0, 7, dd * 0.45), ROSE, M.Fabric)
		end })
		k.stairs(0, 0, -129.2, 32, 18, 0.6, 1.4)

		-- 2. La fosse aux paris : on se bat au milieu, on mise tout autour
		k.terrace(-140, 140, -104, 0, 0, 10.8, ROCK, M.Rock)
		edge(139, 19, -103, 10.8) sides(139, -102, -2, 10.8)
		duel(k, d, rgb(206, 184, 172), PLUM)
		for _, s in ipairs({ -1, 1 }) do
			for i = 0, 2 do k.box(6, 1.6 + i * 1.6, 52, s * (45 + i * 6), 10.8, -54, i % 2 == 0 and WOOD or WOOD:Lerp(DARK, 0.2), M.WoodPlanks) end -- gradins
			for i = 0, 1 do k.banner(s * 68, 10.8, -84 + i * 60, 20, ({ "耳", "利" })[i + 1], ROSE, s < 0 and 180 or 0) end
			for i = 0, 1 do k.dummy(k.At(s * (92 + i * 18), 10.8, -20)) end k.rack(k.At(s * 132, 10.8, -56) * rad(0, s * 90, 0))
			for i = 0, 2 do k.col(6 + i * 3, 1.1, s * (88 + i * 12), 10.8, -84, WOOD) end -- pieux où les voleurs apprennent à tomber
			k.tree("Prunier", s * 120, 10.8, -88, 1.3) k.lantern(s * 24, 10.8, -12)
		end
		-- L'ardoise des cotes
		k.box(14, 9, 0.8, 84, 11.8, -50, DARK, M.Slate, 90) for i = 0, 3 do k.box(0.2, 0.7, 9 - i, 83.4, 13.6 + i * 1.8, -50, i == 3 and GOLD or WHITE, M.SmoothPlastic, 0, Q) end
		k.stairs(0, 10.8, -25.2, 30, 18, 0.6, 1.4)

		-- 3. Le quartier : dortoir à étage, et la salle où l'on devient quelqu'un d'autre
		k.terrace(-140, 140, 0, 84, 0, 21.6, ROCK, M.Rock)
		edge(139, 18, 1, 21.6)
		for _, s in ipairs({ -1, 1 }) do k.rail(s * 139, 22, s * 139, 82, 21.6) end -- les ponts partent devant
		k.hall(-104, 21.6, 46, -90, 64, 30, { H = 12, Floors = 2, Rooms = { "Dortoir" }, Sign = "Dortoir" })
		k.hall(104, 21.6, 46, 90, 56, 30, { H = 14, Sign = "Salle des masques", Inside = function(cf, w, dd)
			for i = 0, 7 do -- un mur de visages
				local at = cf * CF((i - 3.5) * w * 0.1, 7.4, dd * 0.45)
				k.egg(2.4, 3.2, 1, at, ({ WHITE, ROSE, GOLD, rgb(70, 110, 120) })[i % 4 + 1], M.SmoothPlastic, Q) for _, q in ipairs({ -0.5, 0.5 }) do k.put(0.5, 0.3, 0.3, at * CF(q, 0.3, -0.5), DARK, M.SmoothPlastic, Q) end
			end
			for i = 0, 2 do -- coiffeuses et portants à costumes
				local at = cf * CF((i - 1) * w * 0.27, 0, dd * 0.14)
				k.put(6, 2.4, 2.6, at * CF(0, 1.2, 0), WOOD, M.WoodPlanks) k.put(3, 3.6, 0.3, at * CF(0, 4.4, 0.9), rgb(206, 226, 232), M.Glass)
				k.put(7, 0.3, 0.3, at * CF(0, 6, -7), DARK, M.Wood) for n = 0, 2 do k.put(1.8, 4.2, 0.6, at * CF(n * 2.2 - 2.2, 3.8, -7), ({ ROSE, rgb(70, 96, 130), rgb(120, 104, 70) })[(n + i) % 3 + 1], M.Fabric, Q) end
			end
		end })
		garland(21.6, 20, 30, 6) garland(21.6, 62, 30, 6)
		k.stairs(0, 21.6, 58.8, 28, 18, 0.6, 1.4)

		-- 4. Les bâtiments utiles, et la grotte où l'on apprend à se taire
		k.terrace(-138, 138, 84, 180, 0, 32.4, ROCK, M.Rock)
		edge(137, 17, 85, 32.4) sides(137, 86, 172, 32.4)
		wing.library(k, d, "Archives des rumeurs") wing.alchemy(k, d, "Parfums et somnifères") wing.forge(k, d, "Crochets et lames")
		wing.cave(k, d, 24, ROCK, { rgb(255, 130, 170), rgb(255, 180, 190) })
		for _, s in ipairs({ -1, 1 }) do k.tree("Prunier", s * 34, 32.4, 100, 1.5) wing.incense(k, s * 28, 32.4, 126) end

		-- 5. La maison des secrets
		k.terrace(-20, 88, 172, 236, 0, 56.4, ROCK, M.Rock)
		k.box(178, 1.4, 66, 0, 54.95, 204, k.Pal.Stone, M.Slate) k.box(173, 0.12, 61, 0, 56.32, 204, rgb(170, 150, 146), M.Marble)
		k.stairs(0, 32.4, 124, 44, 40, 0.6, 1.2)
		edge(87, 25, 173, 56.4) sides(87, 174, 235, 56.4)
		k.hall(0, 56.4, 208, 0, 100, 40, { H = 18, Floors = 3, Base = 2.4, Top = true, Sign = "Maison des secrets", Inside = function(cf, _, dd)
			for i = -3, 3 do -- dix mille tiroirs, un nom sur chacun
				k.put(7, 10, 1.6, cf * CF(i * 7.6, 5, dd * 0.42), PLUM, M.Wood)
				for n = 0, 5 do k.put(1.7, 1.2, 0.3, cf * CF(i * 7.6 - 2.1 + n % 3 * 2.1, 3 + math.floor(n / 3) * 3.6, dd * 0.42 - 0.9), GOLD, M.Metal, Q) end
			end
			for _, s in ipairs({ -1, 1 }) do k.put(9, 2.2, 3.4, cf * CF(s * 14, 1.1, dd * 0.14), WOOD, M.WoodPlanks) k.put(3, 0.2, 2, cf * CF(s * 14, 2.3, dd * 0.14), WHITE, M.Fabric, Q) end
		end })
		for _, s in ipairs({ -1, 1 }) do k.brazier(s * 31, 56.4, 175, pink, 1.2) k.lion(s * 30, 32.4, 120, 0, 1.4) k.tree("Prunier", s * 78, 56.4, 184, 1.5) k.tree("Prunier", s * 78, 56.4, 224, 1.6) end

		-- Les deux guetteurs : la tour aux lanternes et le belvédère
		wing.peak(k, 226, -32, 46, 24, ROCK, "Prunier") k.pagoda(226, 46.6, -32, 12, 4) wing.peak(k, -226, -32, 40, 24, ROCK, "Prunier") k.pavilion(-226, 40.6, -32, 14, 30)
		wing.rope(k, V3(139, 21.8, 11), V3(205, 46.6, -21), 6) wing.rope(k, V3(-139, 21.8, 11), V3(-205, 40.6, -21), 6)
	end


	--------------------------------------------------------------
	-- Ce que les grandes sectes ont en commun : bords de terrasse, bibliothèque, alchimie, forge, grotte, ponts et pics.
	-- Où chaque bâtiment utile se trouve : Config.Quarters, que le serveur lit aussi.
	--------------------------------------------------------------
	local wing = {}
	-- Bord d'une terrasse, ouvert au milieu pour l'escalier ; puis ses deux côtés
	function wing.edge(k, half, gap, z, y) for _, s in ipairs({ -1, 1 }) do k.rail(s * gap, z, s * half, z, y) end end
	function wing.sides(k, half, z0, z1, y) for _, s in ipairs({ -1, 1 }) do k.rail(s * half, z0, s * half, z1, y) end end
	function wing.incense(k, x, y, z)
		k.col(2.6, 1.7, x, y, z, rgb(92, 78, 52), M.Metal) k.col(0.5, 2.1, x, y + 2.6, z, rgb(150, 122, 62), M.Metal)
		k.put(0.6, 0.6, 0.6, k.At(x, y + 3.2, z), rgb(255, 150, 90), M.Neon, Q):AddTag("Encens")
	end
	-- La borne invisible sur laquelle on agit
	local function post(d, name, at, verb, what)
		local desk = Build.model(arena, name .. d.Id, true)
		part(V3(1, 1, 1), at, DARK, M.Wood, { Name = "Table", Transparency = 1, CanCollide = false, CanQuery = false }, desk)
		Build.prompt(desk:FindFirstChild("Table") or desk, verb, what, 0, 11)
	end
	-- Un lutrin à chaque étage : le manuel qu'il porte dépend du rang
	function wing.library(k, d, sign)
		local q, books = Config.Quarters[d.Id], Config.Grimoires[d.Id]
		k.hall(q.Library[1], q.Y, q.Library[2], -90, 66, 34, { H = 14, Floors = 3, Rooms = { "Etude", "Etude" }, Sign = sign, Room = "Etude", Each = function(floor, cf, _, depth)
			local at = cf * CF(0, 0, -depth * 0.12)
			local desk = Build.model(arena, "Manuel" .. floor .. d.Id, true)
			part(V3(3.4, 2.6, 1.8), at * CF(0, 1.3, 0), DARK, M.Wood, nil, desk)
			part(V3(3, 0.35, 2), at * CF(0, 2.9, 0) * CFrame.Angles(-0.4, 0, 0), floor == 3 and C.Gold or floor == 2 and rgb(190, 196, 206) or rgb(150, 110, 70), floor == 1 and M.Wood or M.Metal, { Name = "Table" }, desk)
			part(V3(2.4, 0.2, 1.5), at * CF(0, 3.16, 0) * CFrame.Angles(-0.4, 0, 0), rgb(244, 236, 214), M.Fabric, nil, desk)
			Build.prompt(desk:FindFirstChild("Table") or desk, "Étudier", books[floor].Name, 1.5, 9)
		end })
	end
	function wing.alchemy(k, d, sign)
		local q = Config.Quarters[d.Id]
		k.hall(q.Alchimie[1], q.Y, q.Alchimie[2], 90, 38, 26, { H = 12, Sign = sign, Inside = function(cf, w, dd, h)
			k.furnish("Remedes", cf, w, dd, h)
			-- Le grand chaudron tripode, au milieu
			for i = 0, 2 do k.put(0.7, 2.4, 0.7, cf * CFrame.Angles(0, i * 2.09, 0) * CF(0, 1.2, 1.7), rgb(70, 62, 52), M.Metal) end
			k.egg(6, 5, 6, cf * CF(0, 3.8, 0), rgb(112, 92, 56), M.Metal)
			k.put(4.6, 0.3, 4.6, cf * CF(0, 6.1, 0), rgb(120, 200, 150), M.Neon, Q):AddTag("Encens")
			k.put(3, 0.5, 3, cf * CF(0, 0.3, 0), rgb(255, 120, 50), M.Neon, Q)
			post(d, "Alchimie", cf * CF(0, 3, -3.4), "Préparer une pilule", "Chaudron")
		end })
	end
	function wing.forge(k, d, sign)
		local q = Config.Quarters[d.Id]
		k.hall(q.Forge[1], q.Y, q.Forge[2], 90, 30, 24, { H = 12, Sign = sign, Inside = function(cf)
			local IRON, WARM = rgb(78, 78, 90), rgb(255, 120, 40)
			k.put(9, 3.6, 4, cf * CF(0, 1.8, 9.4), rgb(96, 82, 78), M.Brick) k.put(9.4, 6, 3.4, cf * CF(0, 8.6, 9.8), rgb(96, 82, 78), M.Brick)
			k.glow(k.put(6, 0.8, 2.4, cf * CF(0, 3.9, 8.6), WARM, M.Neon, Q), rgb(255, 150, 80), 14, 0.6)
			for _, x in ipairs({ 7.4, -7.4 }) do -- mêmes places que Config.Anvils : brasero, enclume, seau de trempe
				k.put(1.8, 1.7, 1.8, cf * CF(x, 0.9, -3), DARK, M.Wood) k.put(2.8, 0.6, 1.1, cf * CF(x, 2.3, -3), IRON, M.Metal) k.put(0.9, 0.3, 0.6, cf * CF(x + 1.8, 2.4, -3), IRON, M.Metal)
				k.put(1.6, 1.6, 1.6, cf * CF(x - 2.7, 0.8, -3.6), WOOD, M.WoodPlanks) k.put(1.3, 0.1, 1.3, cf * CF(x - 2.7, 1.62, -3.6), rgb(70, 120, 150), M.Glass, Q)
				k.put(1.5, 1.5, 1.5, cf * CF(x + 3, 0.75, -5.4), rgb(84, 74, 74), M.Slate) k.put(1, 0.3, 1, cf * CF(x + 3, 1.62, -5.4), WARM, M.Neon, Q)
				k.rack(cf * CF(x + (x > 0 and 2 or -2), 0, 10.4))
			end
			post(d, "Forge", cf * CF(0, 3, 6.4), "Forger", "Forge de la secte")
		end })
	end
	-- La grotte de réclusion, creusée dans la falaise qui porte le palais. rise : du seuil au palais ; gem : couleurs des cristaux de Qi
	function wing.cave(k, d, rise, ROCK, gem)
		local q = Config.Quarters[d.Id]
		local x0, y, z0 = q.Cave[1], q.Y, q.Cave[2]
		k.box(68, y - 0.1, 64, x0, 0, z0, ROCK, M.Rock) -- son socle
		k.box(6, rise, 64, x0 - 31, y, z0, ROCK, M.Rock) k.box(68, rise, 9, x0, y, z0 + 27.5, ROCK, M.Rock)
		k.box(26, rise, 7, x0 - 21, y, z0 - 28.5, ROCK, M.Rock) k.box(24, rise, 7, x0 + 22, y, z0 - 28.5, ROCK, M.Rock) k.box(18, rise - 15, 7, x0 + 1, y + 15, z0 - 28.5, ROCK, M.Rock)
		k.box(68, rise - 19, 64, x0, y + 18.9, z0, ROCK, M.Rock)
		k.box(60, 0.2, 50, x0 + 3, y + 0.05, z0 - 1, rgb(110, 104, 104), M.Slate, 0, { Name = "Dedans" })
		for _, s in ipairs({ -1, 1 }) do k.egg(8, 19, 7, k.At(x0 + 1 + s * 11, y + 6.6, z0 - 32.4) * rad(0, 0, s * 8), ROCK, M.Rock) end
		k.egg(26, 6, 6, k.At(x0 + 1, y + 16, z0 - 32.6), ROCK, M.Rock, Q)
		k.sign(9, 2.6, x0 + 1, y + 17, z0 - 36, "Réclusion", C.Gold)
		for i = 0, 11 do -- roches des parois et stalactites
			local a = i / 12 * math.pi * 2 + 0.26
			local x, z = math.cos(a) * 28 + 3, math.sin(a) * 22 - 1
			if z > -20 or math.abs(x - 1) > 13 then k.egg(9 + i % 3 * 2, 12 + i % 4 * 3, 8, k.At(x0 + x, y + 3.6, z0 + z), ROCK:Lerp(DARK, 0.2), M.Slate) end
			k.egg(2.2, 6 + i % 4 * 2, 2.2, k.At(x0 + 3 + math.cos(a * 3) * 20, y + 18.1, z0 - 1 + math.sin(a * 2) * 17), ROCK:Lerp(DARK, 0.15), M.Slate, Q)
		end
		k.disc(1, 8.5, x0 + 3, y + 0.2, z0 + 2, rgb(150, 142, 140), M.Marble) k.disc(0.12, 7.6, x0 + 3, y + 1.16, z0 + 2, gem[2], M.Neon) k.disc(0.2, 6.9, x0 + 3, y + 1.16, z0 + 2, rgb(196, 186, 184), M.Marble)
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2 + 0.5
			local c = k.put(1.4, 5 + i % 3 * 2, 1.4, k.At(x0 + 3 + math.cos(a) * 19, y + 2.2, z0 + 1 + math.sin(a) * 16) * rad(i * 47 % 26 - 13, i * 40, i * 31 % 26 - 13), i % 2 == 0 and gem[1] or rgb(236, 226, 255), M.Neon, Q)
			if i % 4 == 0 then k.glow(c, gem[2], 34, 0.6) end
		end
	end
	-- Pic rocheux à sommet plat, et pont suspendu
	function wing.peak(k, x, z, h, r, ROCK, tree)
		k.spike(x, z, h - 4, r * 0.8)
		k.disc(6, r, x, h - 5.4, z, ROCK, M.Rock) k.disc(0.4, r - 1, x, h + 0.3, z, rgb(120, 150, 92), M.Grass)
		for n = 0, 1 do local a = n * 2.6 + 0.78 k.tree(n % 2 == 0 and tree or "Pin", x + math.cos(a) * (r - 5), h + 0.6, z + math.sin(a) * (r - 5), 1.2) end
	end
	function wing.rope(k, a, b, w)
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


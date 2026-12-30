------------------------------------------------------------------
-- Les Plaines centrales : Luoyang et ses environs
------------------------------------------------------------------
do
	local P = Config.Plains
	local plains = Instance.new("Model")
	plains.Name = "Plaines"
	plains.Parent = arena
	local function at(x, y, z, turn) return CFrame.new(P + Vector3.new(x, y, z)) * CFrame.Angles(0, math.rad(turn or 0), 0) end
	local function box(w, h, d, x, y, z, color, material, turn, props) return part(Vector3.new(w, h, d), at(x, y, z, turn), color, material, props, plains) end
	local function post(h, radius, x, z, color, y) return cylinder(h, radius, at(x, (y or 0) + h / 2, z), color, M.Wood, plains) end
	local function lamp(x, z) Build.lantern(plains, at(x, 0.3, z)) end
	local GRASS, PATH, BRICK = Color3.fromRGB(112, 134, 76), Color3.fromRGB(176, 152, 116), Color3.fromRGB(128, 122, 118)

	-- Dalle de la ville ; tout autour, le relief est dressé à la fin de l'installation
	local slab = cylinder(0.4, 327, at(0, 0, 0), GRASS, M.Grass, arena.Sol)
	slab.Name = "Plaine"
	for _, q in ipairs({ { 0, 296, 16, 74 }, { 296, 7, 74, 14 }, { -296, 4, 74, 12 } }) do box(q[3], 0.3, q[4], q[1], 0.16, q[2], PATH, M.Ground) end

	-- Maison à étages
	local function tower(cf, w, d, h, floors, accent, wallColor)
		Build.house(plains, cf, w, d, h, accent, wallColor)
		local y = 1 + h
		for f = 1, floors do
			local sw, sd = w - 3 - f * 3, d - 3 - f * 3
			part(Vector3.new(sw, 8, sd), cf * CFrame.new(0, y + 4, 0), wallColor or WHITE, M.Plaster, nil, plains)
			for k = -1, 1 do part(Vector3.new(3, 3.4, sd + 0.4), cf * CFrame.new(k * sw * 0.3, y + 5, 0), DARK, M.Wood, nil, plains) end
			Build.roof(plains, cf * CFrame.new(0, y + 8, 0), sw + 5, sd + 5, sd * 0.28, accent)
			y += 8
		end
	end

	-- Maisons d'habitation : toits, murs, cours et petites affaires changent d'une famille à l'autre
	local ROOFS = { Color3.fromRGB(52, 58, 74), Color3.fromRGB(96, 62, 48), Color3.fromRGB(70, 84, 76), Color3.fromRGB(82, 60, 78), Color3.fromRGB(150, 122, 78) }
	local WALLS = { WHITE, Color3.fromRGB(214, 190, 155), Color3.fromRGB(196, 170, 130), Color3.fromRGB(222, 206, 190), Color3.fromRGB(170, 130, 92) }
	local function home(cf, n)
		local style, tile, wall = n % 5, ROOFS[n * 3 % 5 + 1], WALLS[n * 2 % 5 + 1]
		local accent = n % 3 == 0 and RED or n % 3 == 1 and DARK or Color3.fromRGB(56, 88, 80)
		local function q(w, h, d, x, y, z, color, material, turn, props) return part(Vector3.new(w, h, d), cf * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0), color, material, props, plains) end
		local function pot(x, z, color)
			cylinder(1.4, 0.8, cf * CFrame.new(x, 1.6, z), Color3.fromRGB(150, 92, 62), M.Slate, plains)
			q(1.9, 1.9, 1.9, x, 3, z, color, M.Grass, 0, { Shape = Enum.PartType.Ball, CanCollide = false })
		end
		local w, d, h = 20, 15, 8 + n % 3
		if style == 1 then w = 15 elseif style == 3 then d = 12 end
		Build.house(plains, cf, w, d, h, accent, wall, tile)
		-- Nattes pour la nuit, coffre et lampe
		for k, x in ipairs({ -4.6, 4.6, 0 }) do
			q(3.4, 0.35, 6.4, x, 1.2, 1.6, k == 2 and Color3.fromRGB(120, 60, 58) or Color3.fromRGB(196, 172, 118), M.Fabric, 0, { CanCollide = false })
		end
		q(2.4, 1.6, 1.4, w / 2 - 2, 1.8, d / 2 - 1.6, WOOD, M.WoodPlanks)
		local lamp = q(0.6, 0.8, 0.6, w / 2 - 2, 3, d / 2 - 1.6, Color3.fromRGB(255, 178, 104), M.Neon)
		local shine = Instance.new("PointLight")
		shine.Color, shine.Range, shine.Brightness = Color3.fromRGB(255, 205, 155), 12, 0.45
		shine.Parent = lamp
		-- Fenêtres de papier
		for _, s in ipairs({ -1, 1 }) do
			q(0.2, 3, 5, s * (w / 2 + 0.45), 5.4, 0, Color3.fromRGB(255, 226, 168))
			q(0.35, 0.3, 5.4, s * (w / 2 + 0.5), 5.4, 0, DARK, M.Wood)
			q(0.35, 3, 0.3, s * (w / 2 + 0.5), 5.4, 0, DARK, M.Wood)
		end
		if style == 0 then -- étage à balcon et linge
			q(w - 4, 7, d - 4, 0, h + 4.5, 0, wall, M.Plaster)
			q(w - 2, 0.4, 3, 0, h + 1.8, -d / 2 - 1, WOOD, M.WoodPlanks)
			q(w - 2, 0.3, 0.3, 0, h + 4, -d / 2 - 2.3, accent, M.Wood)
			for k = -1, 1 do q(3, 3, 0.2, k * 5, h + 5, -d / 2 + 1.9, Color3.fromRGB(255, 226, 168)) end
			Build.roof(plains, cf * CFrame.new(0, h + 8, 0), w + 1, d + 2, 5, accent, tile)
		elseif style == 1 then -- cour murée et arbre
			q(0.7, 5, d + 1, 10.4, 3, -0.5, wall, M.Plaster)
			q(1.6, 0.4, d + 1, 10.4, 5.7, -0.5, tile, M.Slate)
			cylinder(7, 0.45, cf * CFrame.new(9, 4, -5), DARK, M.Wood, plains)
			for k = 0, 2 do q(3.6, 3, 3.6, 9 + k - 1, 7.4 + k, -5 + k % 2, k == 1 and Color3.fromRGB(230, 130, 70) or Color3.fromRGB(110, 146, 70), M.Grass, 0, { Shape = Enum.PartType.Ball, CanCollide = false }) end
		elseif style == 2 then -- atelier : auvent, jarres, bois coupé
			q(9, 0.35, 4, -5, 7.4, -d / 2 - 2.4, Color3.fromRGB(176, 72, 60), M.Fabric)
			for _, x in ipairs({ -9, -1 }) do cylinder(6.6, 0.22, cf * CFrame.new(x, 4, -d / 2 - 4), DARK, M.Wood, plains) end
			for k = 0, 2 do pot(6 + k * 1.8, -d / 2 - 1.6, k == 1 and Color3.fromRGB(220, 110, 120) or Color3.fromRGB(110, 150, 80)) end
			for k = 0, 3 do cylinder(4, 0.5, cf * CFrame.new(-7 + k % 2 * 1.1, 1.6 + math.floor(k / 2), d / 2 + 1.4) * CFrame.Angles(0, 0, math.pi / 2), WOOD, M.Wood, plains) end
		elseif style == 3 then -- longue maison basse à colonnade
			for k = -2, 2 do if k ~= 0 then cylinder(h - 0.6, 0.35, cf * CFrame.new(k * 4.6, h / 2 + 0.6, -d / 2 - 2.4), accent, M.Wood, plains) end end
			q(w + 2, 0.5, 4, 0, h + 0.7, -d / 2 - 1.6, tile, M.Slate)
			for _, x in ipairs({ -7, 7 }) do q(1.1, 1.4, 1.1, x, h - 1, -d / 2 - 2.6, Color3.fromRGB(255, 110, 60), M.Neon, 0, { CanCollide = false }) end
		else -- seconde aile et potager
			q(8, 6, 7, 6, 3.6, d / 2 + 2, wall, M.Plaster)
			Build.roof(plains, cf * CFrame.new(6, 6.6, d / 2 + 2), 10, 9, 2.6, accent, tile)
			for k = 0, 2 do q(6, 0.7, 0.9, -5.5, 0.9, d / 2 + 2 + k * 1.3, Color3.fromRGB(120 - k * 12, 150, 70), M.Grass, 0, { CanCollide = false }) end
			pot(-6.5, -d / 2 - 1.5, Color3.fromRGB(240, 200, 90))
		end
	end

	-- Remparts : trois portes, au sud, à l'est et à l'ouest
	local HALF = 262
	for side = 0, 3 do
		local edge = at(0, 0, 0, side * 90) * CFrame.new(0, 0, -HALF) -- 0 nord, 1 ouest, 2 sud, 3 est
		local open = side ~= 0
		for _, k in ipairs(open and { -1, 1 } or { 0 }) do
			local length = open and HALF - 14 or HALF * 2
			local mid = edge * CFrame.new(k * (14 + length / 2), 0, 0)
			part(Vector3.new(length, 22, 9), mid * CFrame.new(0, 11, 0), BRICK, M.Brick, nil, plains)
			part(Vector3.new(length, 1, 11), mid * CFrame.new(0, 22.3, 0), STONE, M.Slate, nil, plains)
			for x = -length / 2 + 5, length / 2 - 5, 15 do part(Vector3.new(7, 3, 1.5), mid * CFrame.new(x, 24, -4.6), BRICK, M.Brick, nil, plains) end
		end
		if open then
			part(Vector3.new(28, 8, 9), edge * CFrame.new(0, 19, 0), BRICK, M.Brick, nil, plains)
			part(Vector3.new(34, 9, 13), edge * CFrame.new(0, 27, 0), WHITE, M.Plaster, nil, plains)
			for _, x in ipairs({ -16, -8, 0, 8, 16 }) do part(Vector3.new(1.2, 9, 14), edge * CFrame.new(x, 27, 0), RED, M.Wood, nil, plains) end
			Build.roof(plains, edge * CFrame.new(0, 31.5, 0), 44, 22, 8, RED)
			-- Vantaux ouverts vers l'intérieur
			for _, x in ipairs({ -14, 14 }) do part(Vector3.new(1, 15, 12), edge * CFrame.new(x, 7.5, 10), Color3.fromRGB(110, 28, 28), M.Wood, nil, plains) end
			local plate = part(Vector3.new(15, 4, 0.6), edge * CFrame.new(0, 19, -4.8), DARK, M.Wood, nil, plains)
			Build.write(plate, "Luoyang", Enum.NormalId.Front, C.Gold)
		end
		-- Tours d'angle
		local corner = edge * CFrame.new(-HALF, 0, 0)
		part(Vector3.new(20, 28, 20), corner * CFrame.new(0, 14, 0), BRICK, M.Brick, nil, plains)
		part(Vector3.new(16, 8, 16), corner * CFrame.new(0, 32, 0), WHITE, M.Plaster, nil, plains)
		Build.roof(plains, corner * CFrame.new(0, 36, 0), 26, 26, 8, RED)
	end

	-- Avenues, place centrale, ruelles
	box(24, 0.5, 520, 0, 0.12, 0, STONE, M.Cobblestone)
	box(520, 0.5, 24, 0, 0.1, 0, STONE, M.Cobblestone)
	cylinder(0.6, 34, at(0, 0.15, 0), Color3.fromRGB(190, 184, 172), M.Slate, plains)
	for _, z in ipairs(Config.HouseRows) do box(480, 0.3, 9, 0, 0.1, z - 20, PATH, M.Ground) end
	-- Statue du fondateur, au centre
	cylinder(3, 5, at(0, 1.6, 0), STONE, M.Slate, plains)
	box(3.4, 8, 2.6, 0, 7, 0, Color3.fromRGB(110, 108, 112), M.Rock)
	box(2, 2, 2, 0, 12, 0, Color3.fromRGB(110, 108, 112), M.Rock, 0, { Shape = Enum.PartType.Ball })
	box(0.5, 9, 0.8, 0, 7.5, 2, Color3.fromRGB(90, 88, 95), M.Metal)
	for i = 0, 7 do lamp(math.cos(i * math.pi / 4 + 0.39) * 29, math.sin(i * math.pi / 4 + 0.39) * 29) end
	for z = 60, 240, 40 do
		for _, x in ipairs({ -13, 13 }) do
			lamp(x, z)
			if z < 220 then lamp(x, -z) end -- plus loin, c'est l'escalier du siège
		end
	end

	-- Les commerces et bureaux de l'avenue
	local function tint(i) return ({ Color3.fromRGB(140, 34, 36), Color3.fromRGB(34, 84, 78), Color3.fromRGB(112, 72, 32), Color3.fromRGB(46, 58, 110) })[i % 4 + 1] end
@@SHOPS@@
	for i, b in ipairs(Config.City) do shops(b, i) end
	-- Second mur des recherchés, au bord de la place centrale
	do
		local wanted = Build.model(arena, "Avis2", true)
		local cf = at(-30, 0, 34, -135)
		for _, x in ipairs({ -7.5, 7.5 }) do cylinder(10, 0.45, cf * CFrame.new(x, 5, 0), RED, M.Wood, wanted) end
		part(Vector3.new(15, 7, 0.5), cf * CFrame.new(0, 5, 0), WOOD, M.WoodPlanks, nil, wanted)
		Build.roof(wanted, cf * CFrame.new(0, 9.6, 0), 19, 5, 2, RED)
		local head = part(Vector3.new(10, 1.4, 0.4), cf * CFrame.new(0, 9.2, -0.6), DARK, M.Wood, nil, wanted)
		Build.write(head, "Recherchés", Enum.NormalId.Front, C.Gold)
		for k = 0, 7 do
			part(Vector3.new(2.7, 2.8, 0.1), cf * CFrame.new(-5.1 + k % 4 * 3.4, 6.6 - math.floor(k / 4) * 3.2, -0.35), Color3.fromRGB(232, 214, 172), M.SmoothPlastic, { Name = "Affiche" .. k + 1, CanCollide = false }, wanted)
		end
	end

	-- Étals du marché, le long de l'avenue est-ouest
	local cloth = { RED, Color3.fromRGB(60, 110, 160), Color3.fromRGB(200, 150, 50), Color3.fromRGB(70, 130, 80) }
	for i, x in ipairs(Config.StallColumns) do
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local cf = at(sx * x, 0, sz * 19, sz > 0 and 0 or 180)
				local color = cloth[(i + sx + sz) % 4 + 1]
				for _, o in ipairs({ { -7, -3 }, { 7, -3 }, { -7, 3 }, { 7, 3 } }) do cylinder(8, 0.25, cf * CFrame.new(o[1], 4, o[2]), DARK, M.Wood, plains) end
				part(Vector3.new(16, 0.4, 9), cf * CFrame.new(0, 8.2, -0.5) * CFrame.Angles(-0.16, 0, 0), color, M.Fabric, nil, plains)
				part(Vector3.new(13, 2.4, 2.4), cf * CFrame.new(0, 1.4, -2.4), WOOD, M.WoodPlanks, nil, plains)
				for k = -2, 2 do
					part(Vector3.new(1.6, 1, 1.6), cf * CFrame.new(k * 2.4, 3, -2.4), Color3.fromRGB(rng:NextInteger(120, 225), rng:NextInteger(80, 180), rng:NextInteger(50, 90)), M.Fabric, { Shape = Enum.PartType.Ball }, plains)
				end
			end
		end
	end

	-- Quartiers d'habitation
	for r, z in ipairs(Config.HouseRows) do
		for c, x in ipairs(Config.HouseColumns) do
			for _, s in ipairs({ -1, 1 }) do
				home(at(s * x, 0, z), r * 7 + c * 3 + s)
			end
		end
	end
	-- Pruniers le long des remparts et sur la place
	for _, q in ipairs({ { -30, 30 }, { 30, 30 }, { -30, -30 }, { 30, -30 }, { -240, 240 }, { 240, 240 }, { -240, -235 }, { 240, -235 } }) do
		post(11, 0.9, q[1], q[2], DARK)
		for _ = 1, 7 do
			local s = rng:NextNumber(5, 8)
			box(s, s, s, q[1] + rng:NextNumber(-5, 5), rng:NextNumber(10, 15), q[2] + rng:NextNumber(-5, 5), Color3.fromRGB(245, rng:NextInteger(130, 175), 180), M.Grass, 0,
				{ Shape = Enum.PartType.Ball, CanCollide = false })
		end
	end

	-- Grand siège de l'Alliance murim, au bout nord de l'avenue. Repère local : la ville est du côté -Z.
	do
		local seat = at(0, 0, -232, 180)
		local TILE, LACQUER, NAVY = Color3.fromRGB(44, 54, 92), Color3.fromRGB(150, 32, 32), Color3.fromRGB(46, 58, 110)
		local PAPER, BLACK, MARBLE = Color3.fromRGB(255, 226, 168), Color3.fromRGB(34, 30, 34), Color3.fromRGB(214, 210, 200)
		local function q(w, h, d, x, y, z, color, material, turn, props)
			return part(Vector3.new(w, h, d), seat * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0), color, material, props, plains)
		end
		local function deco(...) local p = q(...) p.CanCollide = false return p end
		local function col(h, r, x, y, z, color, material) return cylinder(h, r, seat * CFrame.new(x, y, z), color, material or M.Wood, plains) end
		local function light(p, range, power)
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 210, 160), range * 0.8, power * 0.5
			l.Parent = p
		end
		local function top(y, z, w, d, rise)
			Build.roof(plains, seat * CFrame.new(0, y, z), w, d, rise, C.Gold, TILE)
			for _, e in ipairs({ -1, 1 }) do
				for _, k in ipairs({ -1, 1 }) do
					q(0.8, rise * 0.96, d / 2 - 1.5, e * (w / 2 - 4), y + rise * 0.48, z + k * (d / 4 - 0.75), WHITE, M.Plaster, k > 0 and 180 or 0, { Shape = Enum.PartType.Wedge })
					part(Vector3.new(1, 0.9, 6), seat * CFrame.new(e * (w / 2 + 0.4), y + 1, z + k * (d / 2 + 1.6)) * CFrame.Angles(k * -0.5, 0, 0), C.Gold, M.Metal, { CanCollide = false }, plains)
				end
				q(1.6, 4, 2.4, e * (w / 2 - 0.6), y + rise + 2, z, C.Gold, M.Metal)
			end
		end
		-- Terrasse de marbre, escalier large, balustrade, lions gardiens
		q(98, 4, 39, 0, 2, 2.5, STONE, M.Slate)
		q(99, 0.6, 40, 0, 3.8, 2.5, MARBLE, M.Marble)
		for k = 0, 4 do q(34, 4 - k * 0.8, 1.6, 0, (4 - k * 0.8) / 2, -18.3 - k * 1.6, k % 2 == 0 and MARBLE or STONE, M.Marble) end
		for _, s in ipairs({ -1, 1 }) do
			q(31, 0.5, 0.8, s * 33, 7, -16.4, MARBLE, M.Marble)
			for k = 0, 6 do q(1, 3, 1, s * (18.4 + k * 4.9), 5.5, -16.4, MARBLE, M.Marble) end
			q(6, 5, 6, s * 21, 2.5, -21, STONE, M.Slate)
			q(3.4, 4, 4.6, s * 21, 7, -20.6, MARBLE, M.Marble)
			for _, x in ipairs({ -1.2, 1.2 }) do q(1.2, 3.6, 1.3, s * 21 + x, 6.6, -23, MARBLE, M.Marble) end
			q(4.6, 4.6, 4.6, s * 21, 10.4, -22, MARBLE, M.Marble, 0, { Shape = Enum.PartType.Ball })
			q(2, 1.4, 1.6, s * 21, 9.8, -24.2, MARBLE, M.Marble)
			-- Grandes bannières de l'Alliance
			col(24, 0.45, s * 41, 12, -21, DARK)
			local cloth = deco(5.4, 14, 0.3, s * 41, 16, -21.6, NAVY, M.Fabric)
			Build.write(cloth, "盟", Enum.NormalId.Front, C.Gold)
			Build.write(cloth, "盟", Enum.NormalId.Back, C.Gold)
		end
		-- Murs de la grande salle : trois portes en façade, fenêtres de papier
		local HALL = 16
		q(82, HALL, 1.2, 0, 4 + HALL / 2, 18, WHITE, M.Plaster)
		for _, s in ipairs({ -1, 1 }) do
			q(1.2, HALL, 28, s * 41, 4 + HALL / 2, 4, WHITE, M.Plaster)
			for _, z in ipairs({ -3, 4, 11 }) do
				q(1.5, 6, 4.4, s * 41, 12, z, PAPER)
				q(1.8, 6, 0.4, s * 41, 12, z, DARK, M.Wood)
				q(1.8, 0.4, 5, s * 41, 12, z, DARK, M.Wood)
			end
			-- De la grande porte (18) vers le bord : pan de mur, porte latérale (9), pan de mur
			q(9, HALL, 1.2, s * 13.5, 4 + HALL / 2, -10, WHITE, M.Plaster)
			q(14, HALL, 1.2, s * 34, 4 + HALL / 2, -10, WHITE, M.Plaster)
			q(9, HALL - 10, 1.2, s * 22.5, 14 + (HALL - 10) / 2, -10, LACQUER, M.Wood)
			for _, x in ipairs({ 13.5, 34 }) do
				q(x > 20 and 10 or 6, 6, 1.5, s * x, 12, -10, PAPER)
				for k = -1, 1 do q(0.4, 6, 1.8, s * x + k * (x > 20 and 2.5 or 1.5), 12, -10, DARK, M.Wood) end
				q(x > 20 and 10.6 or 6.6, 0.4, 1.8, s * x, 12, -10, DARK, M.Wood)
			end
			-- Battants ouverts de la grande porte
			q(0.7, 12, 8, s * 9.4, 10, -5.6, LACQUER, M.Wood)
			for y = 0, 3 do for z = 0, 2 do deco(0.5, 0.5, 0.5, s * 8.9, 6 + y * 2.6, -8 + z * 2.4, C.Gold, M.Metal, 0, { Shape = Enum.PartType.Ball }) end end
		end
		q(18, HALL - 12, 1.2, 0, 16 + (HALL - 12) / 2, -10, LACQUER, M.Wood)
		for _, x in ipairs({ -45, -36, -27.5, -17, -9.6, 9.6, 17, 27.5, 36, 45 }) do
			col(HALL, 1.15, x, 4 + HALL / 2, -14, LACQUER)
			col(1, 1.6, x, 4.5, -14, MARBLE, M.Marble)
		end
		q(94, 1.6, 1.8, 0, 19.6, -14, C.Gold, M.Wood)
		-- Plafond, étages et toits : voir Siege.lua

		-- La salle du conseil
		deco(80, 0.1, 27, 0, 4.16, 4, Color3.fromRGB(96, 58, 44), M.WoodPlanks)
		deco(10, 0.12, 23, 0, 4.22, 1.6, LACQUER, M.Fabric)
		for _, s in ipairs({ -1, 1 }) do
			deco(0.6, 0.14, 23, s * 4.6, 4.24, 1.6, C.Gold, M.Fabric)
			for _, x in ipairs({ 11, 22, 33 }) do
				for _, z in ipairs({ -3, 8.4 }) do
					col(HALL, 0.9, s * x, 4 + HALL / 2, z, LACQUER)
					col(0.8, 1.25, s * x, 4.6, z, MARBLE, M.Marble)
				end
				local lamp = deco(1.8, 2.4, 1.8, s * x, 16, 3, Color3.fromRGB(255, 120, 66), M.Neon)
				deco(2.4, 0.4, 2.4, s * x, 17.4, 3, C.Gold, M.Metal)
				deco(0.15, 2.8, 0.15, s * x, 19, 3, DARK, M.Wood)
				if x ~= 22 then light(lamp, 30, 1.3) end
			end
			-- Tables du conseil : cinq places de chaque côté
			q(20, 0.5, 3.6, s * 22, 7, 3, DARK, M.Wood)
			q(18, 2.6, 2.2, s * 22, 5.5, 3, WOOD, M.WoodPlanks)
			for k = -2, 2 do
				q(2, 1.6, 2, s * 22 + k * 3.8, 5, 6.4, WOOD, M.WoodPlanks)
				q(2, 3, 0.4, s * 22 + k * 3.8, 7, 7.4, DARK, M.Wood)
				deco(1.7, 0.3, 1.7, s * 22 + k * 3.8, 5.9, 6.4, k % 2 == 0 and LACQUER or NAVY, M.Fabric)
				deco(0.5, 0.45, 0.5, s * 22 + k * 3.8, 7.5, 3.6, MARBLE)
				if k % 2 == 0 then deco(1.8, 0.08, 1.2, s * 22 + k * 3.8, 7.3, 2.6, Color3.fromRGB(236, 222, 186)) end
			end
			-- Armes offertes par les sectes, contre les murs de côté
			q(1.2, 5, 9, s * 39.4, 7, 4, WOOD, M.WoodPlanks)
			for k = -2, 2 do deco(0.25, 7, 0.35, s * 38.6, 8.6, 4 + k * 1.7, Color3.fromRGB(205, 212, 222), M.Metal) end
		end
		-- Une bannière pour chacune des neuf grandes sectes ; celle du milieu est au-dessus du trône
		for k = -4, 4 do
			local cloth = deco(5, k == 0 and 8 or 11, 0.25, k * 8.6, k == 0 and 15.4 or 13.6, 17.1, Config.Colors[(k + 4) % 6 + 1].Color:Lerp(BLACK, 0.4), M.Fabric)
			Build.write(cloth, Config.Glyphs[k + 5], Enum.NormalId.Front, C.Gold)
			deco(5.8, 0.4, 0.5, k * 8.6, 19.3, 17.1, C.Gold, M.Metal)
		end
		-- Près de l'entrée : le tableau des missions et son pupitre
		q(7, 6, 0.4, -14, 10.6, -9, WOOD, M.WoodPlanks)
		for k = 0, 7 do deco(1.3, 1.7, 0.1, -16.5 + k % 4 * 1.7, 12 - math.floor(k / 4) * 2.4, -8.75, k % 3 == 0 and Color3.fromRGB(236, 206, 150) or MARBLE, M.SmoothPlastic, 0) end
		Build.write(deco(7, 1.2, 0.5, -14, 14.2, -9, BLACK, M.Wood), "Missions", Enum.NormalId.Back, C.Gold)
		q(5.6, 2.6, 1.6, -14, 5.4, -7, WOOD, M.WoodPlanks)
		local office = Build.model(arena, "LieuSiege", true)
		local desk = part(Vector3.new(6, 0.4, 2.2), seat * CFrame.new(-14, 6.9, -7), DARK, M.Wood, { Name = "Table" }, office)
		Build.prompt(desk, "Voir les missions", "Alliance murim", 0, 12)
		-- Estrade et trône
		q(24, 0.8, 8, 0, 4.5, 13.6, MARBLE, M.Marble)
		q(18, 0.8, 6, 0, 5.3, 14.6, MARBLE, M.Marble)
		q(5, 1.8, 3, 0, 6.6, 15.8, C.Gold, M.Metal)
		q(5.4, 5.4, 0.7, 0, 8.4, 17, LACQUER, M.Wood)
		deco(6, 0.7, 1, 0, 11.3, 17, C.Gold, M.Metal)
		for _, s in ipairs({ -1, 1 }) do
			q(0.8, 1.6, 3, s * 2.6, 8.2, 15.8, C.Gold, M.Metal)
			col(2.6, 1.1, s * 9.6, 6.2, 11.4, Color3.fromRGB(176, 130, 56), M.Metal)
			local ember = deco(1.2, 0.5, 1.2, s * 9.6, 7.7, 11.4, Color3.fromRGB(255, 130, 60), M.Neon)
			local smoke = Instance.new("Smoke")
			smoke.Opacity, smoke.RiseVelocity, smoke.Size = 0.1, 3, 1
			smoke.Parent = ember
			light(ember, 18, 1)
		end
	end

	-- Relais : un pilier et une enseigne à chaque arrêt
	for i, relay in ipairs(Config.Relays) do
		if i ~= 2 then
			local stop = Build.model(arena, "Relais" .. i, true)
			local cf = CFrame.new(relay.X, relay.Y or 0, relay.Z)
			part(Vector3.new(12, 0.6, 9), cf * CFrame.new(0, 0.3, 6), WOOD, M.WoodPlanks, nil, stop)
			for _, x in ipairs({ -5, 5 }) do cylinder(8, 0.4, cf * CFrame.new(x, 4, 8), DARK, M.Wood, stop) end
			Build.roof(stop, cf * CFrame.new(0, 8, 6), 15, 11, 3, RED)
			local desk = part(Vector3.new(6, 2.6, 1.6), cf * CFrame.new(0, 1.7, 5), DARK, M.Wood, { Name = "Table" }, stop)
			Build.prompt(desk, "Voyager", "Relais : " .. relay.Name, 0, 13)
			Build.write(part(Vector3.new(9, 1.6, 0.4), cf * CFrame.new(0, 7.4, 1.6), DARK, M.Wood, nil, stop), "Relais", Enum.NormalId.Front, C.Gold)
		end
	end

	-- Village des Saules et rizières
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2 + 0.4
		local x, z = -560 + math.cos(a) * 62, 330 + math.sin(a) * 50
		if math.abs(z - 280) > 14 or math.abs(x + 560) > 20 then
			local face = CFrame.lookAt(P + Vector3.new(x, 0, z), P + Vector3.new(-560, 0, 330))
			Build.house(plains, face, 18, 14, 8, DARK, Color3.fromRGB(196, 170, 130))
		end
	end
	cylinder(2.4, 3, at(-560, 1.2, 330), STONE, M.Slate, plains) -- puits
	cylinder(0.2, 2.5, at(-560, 2.5, 330), Color3.fromRGB(60, 120, 150), M.Glass, plains)
	for i = 0, 2 do
		for k = 0, 3 do
			local x, z = -700 + i * 42, 250 + k * 42
			box(38, 0.5, 38, x, 0.2, z, Color3.fromRGB(110, 150, 140), M.Glass)
			for _, o in ipairs({ { 0, 19.5, 41, 2 }, { 0, -19.5, 41, 2 }, { 19.5, 0, 2, 41 }, { -19.5, 0, 2, 41 } }) do box(o[3], 1, o[4], x + o[1], 0.5, z + o[2], Color3.fromRGB(120, 98, 66), M.Ground) end
			for row = -2, 2 do box(33, 1.6, 0.8, x, 1, z + row * 6.5, Color3.fromRGB(130, 175, 70), M.Grass, 0, { CanCollide = false }) end
		end
	end

	-- Arbres et rochers, hors des lieux et des chemins
	for i = 1, 230 do
		local a, d = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber(0.1, 1)) * 840
		local pos = P + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
		local free = not (pos.X < P.X - 670 and pos.Z > 215 and pos.Z < 410)
		pos += Vector3.new(0, Config.Ground(pos.X, pos.Z), 0)
		if free and pos.Y > 2 and d > 385 and isFree(Vector3.new(pos.X, 0, pos.Z)) then
			local m = plant("Nature", pos)
			if i % 6 == 0 then
				local s = rng:NextNumber(4, 11)
				part(Vector3.new(s * 1.3, s, s), CFrame.new(pos + Vector3.new(0, s * 0.25, 0)) * CFrame.Angles(0.2, rng:NextNumber(0, 3), 0), STONE, M.Rock, nil, m)
			else
				local h = rng:NextNumber(17, 30)
				cylinder(h, 0.8, CFrame.new(pos + Vector3.new(0, h / 2, 0)), DARK, M.Wood, m)
				for k = 0, 2 do
					local w = h * (0.52 - k * 0.12)
					part(Vector3.new(w, h * 0.2, w), CFrame.new(pos + Vector3.new(rng:NextNumber(-1.5, 1.5), h * (0.58 + k * 0.19), 0)), Color3.fromRGB(rng:NextInteger(70, 105), rng:NextInteger(115, 140), 62), M.Grass,
						{ Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = k == 0 }, m)
				end
			end
		end
	end
	-- Ressources : bois à l'ouest, pierre et fer à l'est
	for i = 1, 14 do
		local a = i / 14 * math.pi * 2
		Build.node(nodes, "Bois", CFrame.new(P.X - 520 + math.cos(a) * rng:NextNumber(50, 100), 0.2, -430 + math.sin(a) * rng:NextNumber(50, 100)), rng, "Bois dur")
	end
	for i = 1, 14 do
		local iron = i % 5 < 2
		Build.node(nodes, iron and "Fer" or "Pierre", CFrame.new(P.X + 320 + i % 4 * 18, 12.2, -412 + i * 9), rng, iron and "Filon de fer" or "Pierre")
	end
end

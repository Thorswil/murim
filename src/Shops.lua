	-- Un bâtiment par métier. Repère local : la rue est du côté -Z, le sol intérieur est à 1.
	local function shops(b, index)
		local cf = at(b.Side * 50, 0, b.Z, b.Side * 90)
		local model = Build.model(arena, "Batiment" .. b.Kind)
		local rgb, rad = Color3.fromRGB, math.rad
		local BALL, CYL, WEDGE = Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.PartType.Wedge
		local PAPER, STEEL, STRAW, CREAM, BLACK = rgb(255, 226, 168), rgb(150, 156, 168), rgb(205, 175, 95), rgb(214, 190, 155), rgb(34, 30, 34)
		local JADE, NAVY, PLUM, CLAY = rgb(40, 96, 84), rgb(48, 62, 104), rgb(104, 44, 70), rgb(150, 92, 62)
		local function B(w, h, d, x, y, z, color, material, turn, tilt, roll)
			return part(Vector3.new(w, h, d), cf * CFrame.new(x, y, z) * CFrame.Angles(rad(tilt or 0), rad(turn or 0), rad(roll or 0)), color, material, nil, model)
		end
		-- Petits objets : on ne bute pas dedans
		local function D(w, h, d, x, y, z, color, material, turn, tilt, roll)
			local p = B(w, h, d, x, y, z, color, material, turn, tilt, roll)
			p.CanCollide = false
			return p
		end
		local function O(s, x, y, z, color, material) local p = D(s, s, s, x, y, z, color, material) p.Shape = BALL return p end
		local function K(h, r, x, y, z, color, material, tilt, turn) -- colonne
			return part(Vector3.new(h, r * 2, r * 2), cf * CFrame.new(x, y, z) * CFrame.Angles(rad(tilt or 0), rad(turn or 0), 0) * CFrame.Angles(0, 0, math.pi / 2), color, material or M.Wood, { Shape = CYL }, model)
		end
		-- Toit aux bords relevés, pignons fermés et tuiles
		local function R(x, y, z, w, d, rise, color, ridge, turn)
			local c = cf * CFrame.new(x, y, z) * CFrame.Angles(0, rad(turn or 0), 0)
			local slope, len = math.atan2(rise, d / 2), math.sqrt(rise * rise + d * d / 4) + 0.6
			for _, s in ipairs({ -1, 1 }) do
				part(Vector3.new(w, 0.7, len), c * CFrame.new(0, rise / 2, s * d / 4) * CFrame.Angles(s * slope, 0, 0), color, M.Slate, nil, model)
				part(Vector3.new(w + 1.4, 0.6, 2.6), c * CFrame.new(0, 0.05, s * (d / 2 + 0.9)) * CFrame.Angles(s * slope * 0.25, 0, 0), color:Lerp(BLACK, 0.25), M.Slate, nil, model)
				for k = -2, 2 do part(Vector3.new(0.35, 0.3, len), c * CFrame.new(k * w / 5, rise / 2 + 0.45, s * d / 4) * CFrame.Angles(s * slope, 0, 0), color:Lerp(BLACK, 0.3), M.Slate, { CanCollide = false }, model) end
				for _, e in ipairs({ -1, 1 }) do
					part(Vector3.new(0.6, rise, d / 2), c * CFrame.new(e * (w / 2 - 1.8), rise / 2, s * d / 4) * CFrame.Angles(0, s > 0 and math.pi or 0, 0), WHITE, M.Plaster, { Shape = WEDGE }, model)
					part(Vector3.new(0.7, 0.6, 3), c * CFrame.new(e * (w / 2 + 0.5), 0.6, s * (d / 2 + 1.6)) * CFrame.Angles(s * -0.5, 0, 0), ridge or DARK, M.Wood, { CanCollide = false }, model)
				end
			end
			part(Vector3.new(w + 1, 1, 1.2), c * CFrame.new(0, rise + 0.3, 0), ridge or DARK, M.Wood, nil, model)
			for _, e in ipairs({ -1, 1 }) do part(Vector3.new(0.8, 1.8, 1.4), c * CFrame.new(e * (w / 2 + 0.2), rise + 1.1, 0) * CFrame.Angles(0, 0, e * -0.3), ridge or DARK, M.Wood, { CanCollide = false }, model) end
		end
		local function light(p, range, color, power)
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = color or rgb(255, 205, 155), (range or 18) * 0.75, (power or 1) * 0.45
			l.Parent = p
		end
		local function hang(x, y, z, color) -- lanterne suspendue
			O(1.7, x, y, z, (color or rgb(255, 92, 60)):Lerp(BLACK, 0.18), M.Neon)
			D(0.9, 0.25, 0.9, x, y + 0.85, z, C.Gold, M.Metal)
			D(0.12, 0.9, 0.12, x, y - 1.2, z, C.Gold, M.Fabric)
		end
		-- Mur avec, si demandé, une fenêtre de papier éclairée
		local function W(x, z, length, h, color, turn, window, material, y0)
			y0 = y0 or 1
			if not window then return B(length, h, 0.8, x, y0 + h / 2, z, color, material or M.Plaster, turn) end
			local wide = math.min(length - 3, window)
			local side = (length - wide) / 2
			local c = cf * CFrame.new(x, y0, z) * CFrame.Angles(0, rad(turn or 0), 0)
			local function q(w, hh, d, px, py, col, mat) return part(Vector3.new(w, hh, d), c * CFrame.new(px, py, 0), col, mat, nil, model) end
			q(length, 3, 0.8, 0, 1.5, color, material or M.Plaster)
			q(length, h - 7, 0.8, 0, 7 + (h - 7) / 2, color, material or M.Plaster)
			for _, s in ipairs({ -1, 1 }) do q(side, 4, 0.8, s * (wide + side) / 2, 5, color, material or M.Plaster) end
			q(wide, 4, 0.25, 0, 5, PAPER, M.SmoothPlastic)
			for k = -1, 1 do q(0.25, 4, 0.5, k * wide / 4, 5, DARK, M.Wood) end
			q(wide, 0.25, 0.5, 0, 5, DARK, M.Wood)
			q(wide + 0.6, 0.35, 1, 0, 3, DARK, M.Wood)
			return nil
		end
		-- Coque : dalle, murs, poteaux. door : largeur ouverte en façade (0 : façade pleine, nil : tout ouvert)
		local function shell(w, d, h, wall, post, door, window, material, back)
			B(w + 3, 1, d + 3, 0, 0.5, 0, STONE, M.Slate)
			D(w - 1, 0.1, d - 1, 0, 1.05, 0, WOOD, M.WoodPlanks)
			B(8, 0.5, 2.4, 0, 0.25, -d / 2 - 2.6, STONE, M.Slate)
			if back then -- passage vers l'arrière : back = { bord gauche, bord droit }
				W((back[1] - w / 2) / 2, d / 2, back[1] + w / 2, h, wall, 0, nil, material)
				W((back[2] + w / 2) / 2, d / 2, w / 2 - back[2], h, wall, 0, nil, material)
				B(back[2] - back[1], h - 8, 0.8, (back[1] + back[2]) / 2, 9 + (h - 8) / 2, d / 2, wall, material or M.Plaster)
			else
				W(0, d / 2, w, h, wall, 0, nil, material)
			end
			for _, s in ipairs({ -1, 1 }) do
				W(s * w / 2, 0, d, h, wall, 90, window, material)
				for _, z in ipairs({ -1, 1 }) do K(h, 0.75, s * w / 2, 1 + h / 2, z * d / 2, post) end
				if door then
					local side = (w - door) / 2
					W(s * (door + side) / 2, -d / 2, side, h, wall, 0, side > 5 and side - 3 or nil, material)
					K(h, 0.55, s * door / 2, 1 + h / 2, -d / 2, post)
				end
			end
			B(w, 1.1, 1.1, 0, 0.6 + h, -d / 2, post, M.Wood)
			if door then B(door, h - 8, 0.7, 0, 9 + (h - 8) / 2, -d / 2, post:Lerp(BLACK, 0.3), M.Wood) end
		end
		local function storey(y, w, d, h, wall, post, z) -- étage aux fenêtres éclairées
			z = z or 0
			B(w, h, d, 0, y + h / 2, z, wall, M.Plaster)
			for _, s in ipairs({ -1, 1 }) do
				for k = -1, 1 do
					local p = D(w / 4.4, h * 0.5, 0.2, k * w / 3.3, y + h * 0.52, z + s * (d / 2 + 0.1), PAPER, M.SmoothPlastic)
					p.CastShadow = false
					D(0.2, h * 0.5, 0.35, k * w / 3.3, y + h * 0.52, z + s * (d / 2 + 0.15), DARK, M.Wood)
					D(w / 4.4 + 0.5, 0.25, 0.4, k * w / 3.3, y + h * 0.52, z + s * (d / 2 + 0.15), DARK, M.Wood)
				end
				for _, e in ipairs({ -1, 1 }) do B(0.9, h, 0.9, s * w / 2, y + h / 2, z + e * d / 2, post, M.Wood) end
			end
		end
		local function balcony(y, w, d, post)
			B(w, 0.5, d, 0, y, 0, WOOD, M.WoodPlanks)
			for _, s in ipairs({ -1, 1 }) do
				D(w, 0.3, 0.3, 0, y + 2.3, s * d / 2, post, M.Wood)
				D(0.3, 0.3, d, s * w / 2, y + 2.3, 0, post, M.Wood)
				for k = -3, 3 do D(0.25, 2.1, 0.25, k * w / 6, y + 1.3, s * d / 2, post, M.Wood) end
				for k = -1, 1 do D(0.25, 2.1, 0.25, s * w / 2, y + 1.3, k * d / 3, post, M.Wood) end
			end
		end
		local function counter(x, z, w, turn, color)
			local top = B(w, 0.4, 2.4, x, 4, z, DARK, M.Wood, turn)
			B(w - 0.6, 2.8, 1.8, x, 2.4, z, color or WOOD, M.WoodPlanks, turn)
			return top
		end
		local function seat(x, z) K(1.5, 0.75, x, 1.75, z, WOOD) end
		local function tea(x, z, round) -- table et tabourets
			if round then K(0.35, 2, x, 3.4, z, WOOD) else B(3.6, 0.35, 3.6, x, 3.4, z, WOOD, M.WoodPlanks) end
			B(0.7, 2.2, 0.7, x, 2.1, z, DARK, M.Wood)
			for k = 0, 3 do seat(x + math.cos(k * math.pi / 2 + 0.78) * 2.9, z + math.sin(k * math.pi / 2 + 0.78) * 2.9) end
			O(0.8, x, 3.9, z, rgb(150, 190, 180))
			for k = 0, 2 do D(0.4, 0.35, 0.4, x + math.cos(k * 2.1) * 1.1, 3.75, z + math.sin(k * 2.1) * 1.1, WHITE) end
		end
		local function jar(x, y, z, s, color)
			O(s, x, y + s * 0.42, z, color or CLAY)
			D(s * 0.45, s * 0.3, s * 0.45, x, y + s * 0.92, z, RED, M.Fabric)
		end
		-- Étagère remplie : fill(px, py, pz) pose un objet sur chaque case
		local function rack(x, z, w, h, turn, rows, columns, fill)
			local c = CFrame.new(x, 1, z) * CFrame.Angles(0, rad(turn or 0), 0)
			local function q(sx, sy, sz, px, py, pz, color) return part(Vector3.new(sx, sy, sz), cf * c * CFrame.new(px, py, pz), color or DARK, M.Wood, nil, model) end
			q(w, h, 0.25, 0, h / 2, 0.6)
			for _, s in ipairs({ -1, 1 }) do q(0.3, h, 1.4, s * w / 2, h / 2, 0) end
			for r = 0, rows do q(w, 0.22, 1.4, 0, 0.3 + r * (h - 0.5) / rows, 0) end
			for r = 0, rows - 1 do
				for k = 1, columns do
					local spot = c * CFrame.new((k - (columns + 1) / 2) * (w - 0.5) / columns, 0.45 + r * (h - 0.5) / rows, -0.1)
					if fill then fill(spot, r, k, (w - 0.5) / columns, (h - 0.5) / rows) end
				end
			end
		end
		local function item(spot, w, h, d, color, material, shape, lift, props)
			props = props or {}
			props.CanCollide = false
			if shape then props.Shape = shape end
			return part(Vector3.new(w, h, d), cf * spot * CFrame.new(0, lift or h / 2, 0), color, material, props, model)
		end
		local function drawers(spot, r, k, w, h) -- tiroir à plantes
			item(spot, w * 0.9, h * 0.8, 0.9, (r + k) % 2 == 0 and WOOD or WOOD:Lerp(BLACK, 0.18), M.WoodPlanks)
			item(spot * CFrame.new(0, 0, -0.5), 0.25, 0.25, 0.2, C.Gold, M.Metal, nil, h * 0.4)
		end
		local BOOKS = { RED, NAVY, JADE, C.Gold, PLUM, CREAM }
		local function books(spot, r, k, w, h) item(spot, w * 0.85, h * (0.6 + (r * 3 + k) % 3 * 0.1), 0.8, BOOKS[(r * 2 + k) % 6 + 1], M.Fabric) end
		local function crate(x, y, z, s, turn)
			B(s, s, s, x, y + s / 2, z, WOOD, M.WoodPlanks, turn)
			D(s + 0.1, 0.3, s + 0.1, x, y + s * 0.8, z, DARK, M.Wood, turn)
			D(s + 0.1, 0.3, s + 0.1, x, y + s * 0.2, z, DARK, M.Wood, turn)
		end
		local function bed(x, z, color, turn)
			B(4, 1, 7.4, x, 1.8, z, DARK, M.Wood, turn)
			D(3.7, 0.6, 7, x, 2.5, z, color or WHITE, M.Fabric, turn)
			local pillow = cf * CFrame.new(x, 3, z) * CFrame.Angles(0, rad(turn or 0), 0) * CFrame.new(0, 0, 2.7)
			part(Vector3.new(2.6, 0.5, 1.1), pillow, CREAM, M.Fabric, { CanCollide = false }, model)
		end
		local function smoke(x, y, z, size)
			local top = D(0.4, 0.4, 0.4, x, y, z, BLACK)
			local s = Instance.new("Smoke")
			s.Opacity, s.RiseVelocity, s.Size = 0.16, 5, size or 3
			s.Parent = top
		end
		local function fire(p, size)
			local f = Instance.new("Fire")
			f.Size, f.Heat = size, 6
			f.Parent = p
			light(p, 13, rgb(255, 165, 105), 0.9)
		end
		local function chimney(x, z, h)
			B(3, h, 3, x, h / 2, z, rgb(120, 104, 98), M.Brick)
			B(3.8, 0.8, 3.8, x, h, z, STONE, M.Slate)
			smoke(x, h + 0.8, z, 4)
		end
		local function banner(x, y, z, w, h, color, glyph, turn)
			local cloth = D(w, h, 0.15, x, y, z, color, M.Fabric, turn)
			if glyph then
				Build.write(cloth, glyph, Enum.NormalId.Front, C.Gold)
				Build.write(cloth, glyph, Enum.NormalId.Back, C.Gold)
			end
			D(w + 0.8, 0.3, 0.3, x, y + h / 2, z, DARK, M.Wood, turn)
			return cloth
		end
		local function sword(x, y, z, roll, turn)
			local c = cf * CFrame.new(x, y, z) * CFrame.Angles(0, rad(turn or 0), rad(roll or 0))
			part(Vector3.new(0.35, 3.4, 0.1), c * CFrame.new(0, 0.6, 0), rgb(214, 222, 232), M.Metal, { CanCollide = false }, model)
			part(Vector3.new(1.1, 0.2, 0.25), c * CFrame.new(0, -1.15, 0), C.Gold, M.Metal, { CanCollide = false }, model)
			part(Vector3.new(0.25, 1, 0.25), c * CFrame.new(0, -1.7, 0), RED, M.Fabric, { CanCollide = false }, model)
		end

		-- Enseigne en façade et lanterne de métier au bord de la rue : le texte est peint sur le bois
		local function plaque(y, z, w)
			local board = D(w or 13, 2.4, 0.5, 0, y, z, BLACK, M.Wood)
			D((w or 13) + 0.7, 0.35, 0.7, 0, y + 1.3, z, C.Gold, M.Metal)
			D((w or 13) + 0.7, 0.35, 0.7, 0, y - 1.3, z, C.Gold, M.Metal)
			Build.write(board, b.Name, Enum.NormalId.Front, rgb(255, 226, 150))
		end
		local function flagpole(color)
			K(13, 0.3, 14.2, 6.5, -15, DARK)
			D(0.3, 0.3, 4, 14.2, 12.4, -16.6, DARK, M.Wood)
			local cloth = D(0.15, 6.5, 3, 14.2, 9, -16.9, color, M.Fabric)
			Build.write(cloth, b.Glyph, Enum.NormalId.Left, rgb(255, 236, 190))
			Build.write(cloth, b.Glyph, Enum.NormalId.Right, rgb(255, 236, 190))
		end

		local make = {}
		function make.Auberge()
			shell(26, 26, 11, CREAM, RED, 12, 8, nil, { 1, 6.6 })
			B(28, 0.8, 28, 0, 12.4, 0, DARK, M.Wood)
			balcony(12.8, 29, 29, RED)
			storey(13, 23, 21, 8.5, CREAM, RED)
			R(0, 21.6, 0, 30, 25, 3, rgb(60, 46, 62), RED)
			storey(23.6, 16, 13, 7.5, CREAM, RED)
			R(0, 31, 0, 24, 18, 6, rgb(60, 46, 62), C.Gold)
			for k = -2, 2 do hang(k * 5.6, 10.4, -15.4) hang(k * 5, 19.6, -13.2) end
			-- Salle : tables, bar, jarres de vin
			for _, q in ipairs({ { -8, -7 }, { 8.4, -7 } }) do tea(q[1], q[2]) end
			-- La petite scène : une cithare et une voix
			B(8, 0.7, 6, 8.6, 1.35, 2.8, WOOD, M.WoodPlanks)
			D(7.4, 0.08, 5.4, 8.6, 1.74, 2.8, RED, M.Fabric)
			D(7.6, 6, 0.2, 8.6, 5, 6, rgb(226, 206, 170), M.Fabric)
			for k = -1, 1 do D(0.25, 6.2, 0.35, 8.6 + k * 3.8, 5, 6, DARK, M.Wood) end
			for k = 0, 4 do O(0.9, 6.2 + k * 1.2, 4.6 + k % 3 * 0.9, 5.8, rgb(230, 120 + k * 10, 150), M.Grass) end
			light(D(0.9, 1.2, 0.9, 5, 3.4, 5.2, rgb(255, 180, 110), M.Neon), 16)
			rack(-6, 11.6, 12, 8, 0, 3, 6, function(spot, r, k) item(spot, 1.2, 1.3, 1, (r + k) % 2 == 0 and CLAY or rgb(110, 60, 48), nil, BALL) end)
			for k = 0, 3 do jar(-11 + k * 1.9, 1, 9.4, 1.9) end
			-- Cuisine, puis chambres derrière un paravent
			B(5, 3, 3, 9.6, 2.5, 11, rgb(120, 104, 98), M.Brick)
			fire(D(2.4, 0.4, 1, 9.6, 2, 9.6, rgb(255, 120, 40), M.Neon), 2)
			K(1.1, 1.3, 9.6, 4.4, 11, BLACK, M.Metal)
			chimney(11, 14.6, 30)
			W(0, 22, 26, 9, CREAM, 0, 9)
			for _, s in ipairs({ -1, 1 }) do W(s * 13, 17.5, 9, 9, CREAM, 90) end
			B(26, 1, 10, 0, 0.5, 18, STONE, M.Slate)
			W(-0.5, 19.8, 4.4, 9, WOOD, 90, nil, M.WoodPlanks)
			bed(-8.6, 19.6, RED, -90)
			bed(-8.6, 15.4, NAVY, -90)
			bed(8.4, 19.4, JADE, 90)
			light(D(0.7, 1, 0.7, 3, 3.6, 21, rgb(255, 170, 100), M.Neon), 20)
			B(1.4, 2, 1.4, 3, 2, 21, DARK, M.Wood)
			-- On dort dans un lit, pas au comptoir
			local beds = Build.model(arena, "Lits", true)
			for i, q in ipairs({ { -8.6, 19.6, -90 }, { -8.6, 15.4, -90 }, { 8.4, 19.4, 90 } }) do
				local mat = part(Vector3.new(1, 1, 1), cf * CFrame.new(q[1], 3.2, q[2]) * CFrame.Angles(0, rad(q[3]), 0), WHITE, M.Fabric, { Name = "Lit" .. i, Transparency = 1, CanCollide = false, CanQuery = false }, beds)
				Build.prompt(mat, "Dormir", "Un lit pour la nuit : " .. Config.RestCost .. " or", 0.6, 8)
			end
			R(0, 10, 17.8, 29, 12, 3.4, rgb(60, 46, 62), DARK)
			plaque(10.2, -14, 15)
			return counter(-6, 6.6, 12)
		end
		function make.Forge()
			shell(26, 22, 10, rgb(116, 104, 100), DARK, nil, nil, M.Brick)
			R(0, 11, 0, 31, 27, 7, rgb(48, 46, 52), DARK)
			chimney(8.5, 7.5, 27)
			-- Foyer, soufflet, enclume, trempe
			B(8, 3.4, 5, 7.5, 2.7, 7, rgb(96, 82, 78), M.Brick)
			fire(D(5, 0.8, 2.6, 7.5, 4.6, 6.4, rgb(178, 62, 24), M.Neon), 3)
			B(8.4, 3, 5.4, 7.5, 9.4, 7, rgb(96, 82, 78), M.Brick)
			B(3, 1.8, 3.6, 1.6, 2.4, 8, rgb(110, 70, 48), M.Fabric, 0, 14)
			K(2, 1.3, 7, 2, 0.6, DARK)
			B(3.6, 0.7, 1.4, 7, 3.6, 0.6, rgb(70, 70, 80), M.Metal)
			B(1.6, 0.8, 1.1, 7, 3, 0.6, rgb(70, 70, 80), M.Metal)
			D(2.8, 0.14, 0.3, 7, 4.05, 0.6, rgb(255, 140, 60), M.Neon)
			B(5, 1.8, 2.2, 10, 1.9, -5, WOOD, M.WoodPlanks)
			D(4.5, 0.1, 1.7, 10, 2.8, -5, rgb(60, 110, 140), M.Glass)
			for k = 0, 4 do D(3.4, 0.5, 0.8, -10 + k % 3, 1.3 + math.floor(k / 3) * 0.5, 8.6 - k % 3, rgb(120, 116, 122), M.Metal, k * 9) end
			-- Lames terminées au mur
			B(11, 5, 0.3, -6, 6.5, 10.4, WOOD, M.WoodPlanks)
			for k = 0, 4 do sword(-10 + k * 2, 6.4, 10.1, k % 2 * 180) end
			for k = 0, 2 do K(6.5, 0.12, -12, 4.2, -6 + k * 1.2, WOOD, M.Wood, 12) D(0.1, 1.2, 0.5, -12, 7.6, -5.2 + k * 1.2, STEEL, M.Metal, 0, 12) end
			for k = 0, 1 do K(1.6, 1.2, -10.8, 1.8, -8.6 + k * 2.8, WOOD) end
			-- Deux enclumes pour les joueurs : brasero d'un côté, seau de trempe de l'autre
			for _, x in ipairs({ 5, -5.4 }) do
				K(1.7, 0.95, x, 1.9, -5, DARK)
				B(2.8, 0.6, 1.1, x, 3.3, -5, rgb(78, 78, 90), M.Metal)
				B(1.2, 0.5, 0.9, x, 2.85, -5, rgb(66, 66, 76), M.Metal)
				B(0.9, 0.3, 0.6, x + 1.8, 3.4, -5, rgb(78, 78, 90), M.Metal)
				K(1.6, 0.85, x - 2.7, 1.8, -5.6, WOOD, M.WoodPlanks)
				K(0.1, 0.7, x - 2.7, 2.6, -5.6, rgb(70, 120, 150), M.Glass)
				K(1.5, 0.8, x + 3, 1.8, -7.4, rgb(84, 74, 74), M.Slate)
				fire(D(1, 0.3, 1, x + 3, 2.6, -7.4, rgb(176, 66, 24), M.Neon), 1.4)
			end
			hang(-6, 8.6, -11.6)
			hang(6, 8.6, -11.6)
			plaque(12, -16.1)
			return counter(-5, 2, 9)
		end
		function make.Relais()
			B(29, 0.5, 34, 0, 0.25, 4, rgb(150, 122, 88), M.Ground)
			-- Écurie : trois stalles et leurs chevaux
			W(0, 19, 27, 9, WOOD, 0, nil, M.WoodPlanks)
			for k = 0, 3 do
				local x = -13.2 + k * 8.8
				B(0.5, 4.4, 10, x, 2.6, 13.6, WOOD, M.WoodPlanks)
				K(9.4, 0.45, x, 5, 8.6, DARK)
			end
			R(0, 9.8, 13.6, 31, 15, 5, rgb(120, 92, 60), DARK)
			local coats = { rgb(110, 68, 44), rgb(205, 196, 184), rgb(56, 44, 44) }
			for k = 0, 2 do
				local x, coat = -8.8 + k * 8.8, coats[k + 1]
				D(2.2, 2.5, 5, x, 4.4, 13.6, coat, M.Fabric)
				for _, sx in ipairs({ -0.75, 0.75 }) do for _, sz in ipairs({ -1.9, 1.9 }) do D(0.6, 3, 0.7, x + sx, 1.9, 13.6 + sz, coat:Lerp(BLACK, 0.15), M.Fabric) end end
				D(1.2, 3.2, 1.5, x, 6.2, 10.9, coat, M.Fabric, 0, -28)
				D(1.1, 1.2, 2.5, x, 7.5, 9.6, coat, M.Fabric, 0, 18)
				D(0.35, 3, 0.8, x, 6.8, 11.7, BLACK, M.Fabric, 0, -28)
				D(0.4, 2.6, 0.5, x, 4.2, 16.4, BLACK, M.Fabric, 0, -14)
				for _, s in ipairs({ -1, 1 }) do O(0.25, x + s * 0.56, 7.8, 9.3, BLACK) end
				D(2.3, 0.4, 2, x, 5.8, 13.4, k == 1 and RED or NAVY, M.Fabric)
				B(5, 1.2, 1.5, x, 1.6, 9.4, WOOD, M.WoodPlanks)
				D(4.6, 0.4, 1.2, x, 2.3, 9.4, STRAW, M.Grass)
			end
			-- Bottes de foin, abreuvoir, carriole
			for k = 0, 4 do K(3, 1.4, -11.6 + k % 3 * 3.1, 1.9 + math.floor(k / 3) * 2.4, 4.6, STRAW, M.Grass, 90) end
			B(2.4, 1.6, 7, 12.4, 1.2, 1, STONE, M.Slate)
			D(1.8, 0.1, 6.4, 12.4, 2, 1, rgb(70, 130, 160), M.Glass)
			B(5, 0.5, 8, 8, 2.6, -8, WOOD, M.WoodPlanks)
			for _, s in ipairs({ -1, 1 }) do
				B(0.4, 1.8, 8, 8 + s * 2.4, 3.6, -8, WOOD, M.WoodPlanks)
				for _, z in ipairs({ -10.4, -5.6 }) do part(Vector3.new(0.4, 3.4, 3.4), cf * CFrame.new(8 + s * 2.9, 1.9, z), DARK, M.Wood, { Shape = CYL }, model) end
			end
			-- Guichet couvert
			for _, x in ipairs({ -11, -1 }) do for _, z in ipairs({ -11, -3 }) do K(8.6, 0.4, x, 4.6, z, RED) end end
			R(-6, 9, -7, 15, 11, 3.4, rgb(120, 92, 60), RED)
			hang(-9.6, 7.6, -11.4)
			hang(-2.4, 7.6, -11.4)
			local board = D(10, 2.2, 0.5, -6, 10, -15.1, BLACK, M.Wood)
			Build.write(board, b.Name, Enum.NormalId.Front, rgb(255, 226, 150))
			return counter(-6, -6, 8)
		end
		function make.Menuisier()
			B(29, 0.8, 27, 0, 0.4, 0, rgb(160, 126, 84), M.WoodPlanks)
			for _, x in ipairs({ -13, 0, 13 }) do for _, z in ipairs({ -11, 11 }) do B(1.2, 11, 1.2, x, 6.2, z, WOOD, M.Wood) end end
			for _, z in ipairs({ -11, 11 }) do
				B(27, 1, 1, 0, 11.4, z, WOOD, M.Wood)
				for _, x in ipairs({ -11, 11 }) do B(0.7, 5, 0.7, x * 0.9, 9.6, z, WOOD, M.Wood, 0, 0, x > 0 and -45 or 45) end
			end
			W(0, 12, 27, 10, rgb(176, 134, 92), 0, nil, M.WoodPlanks)
			R(0, 12, 0, 31, 27, 7, rgb(92, 70, 54), DARK)
			-- Troncs, planches, chevalet de sciage
			for k = 0, 5 do
				local row = k < 3 and 0 or k < 5 and 1 or 2
				local n = k < 3 and k or k < 5 and k - 3 or 0
				K(13, 1.1, -12 + row * 1.1 + n * 2.2, 1.9 + row * 1.9, 3.5, rgb(140, 98, 64), M.Wood, 90)
			end
			for k = 0, 4 do B(3, 0.35, 11, 11.5, 1.2 + k * 0.4, 4, rgb(206, 164, 112), M.WoodPlanks, k * 2) end
			for _, z in ipairs({ -1.6, 1.6 }) do for _, s in ipairs({ -1, 1 }) do D(0.4, 3.8, 0.4, 4 + s * 0.8, 2.6, 3 + z, DARK, M.Wood, 0, 0, s * 24) end end
			K(8, 0.6, 4, 4.4, 3, rgb(150, 105, 70), M.Wood, 90)
			D(0.1, 1.2, 4, 4, 5.2, 1.4, STEEL, M.Metal, 90, 0, 0)
			-- Outils au mur, sciure, maquette de pavillon
			for k = 0, 5 do D(0.25, 2.4, 0.2, -5 + k * 2, 7.4, 11.4, DARK, M.Wood) D(k % 2 == 0 and 1.2 or 0.5, 0.6, 0.3, -5 + k * 2, 8.6, 11.3, STEEL, M.Metal) end
			for k = 0, 4 do K(0.12, 1 + k % 3 * 0.4, -3 + k * 2.6, 0.9, -1 + k % 2 * 5, rgb(226, 196, 140), M.Sand).CanCollide = false end
			B(3, 2, 2.4, -9.6, 2, -7, WOOD, M.WoodPlanks)
			D(2, 1, 1.4, -9.6, 3.5, -7, WHITE, M.Plaster)
			D(2.8, 0.3, 1.3, -9.6, 4.3, -7.5, RED, M.Slate, 0, -30)
			D(2.8, 0.3, 1.3, -9.6, 4.3, -6.5, RED, M.Slate, 0, 30)
			hang(-7, 9.6, -11.4)
			hang(7, 9.6, -11.4)
			plaque(12.8, -16.1)
			local top = counter(1, -4, 10)
			D(2.4, 0.2, 0.8, 0, 4.35, -4, STEEL, M.Metal, 20)
			return top
		end
		function make.Clinique()
			shell(25, 22, 10, WHITE, JADE, 9, 8)
			R(0, 11, 0, 30, 27, 6.6, rgb(52, 92, 86), JADE)
			-- Mur de tiroirs, lits, balance
			rack(0, 10, 13, 8, 0, 5, 9, drawers)
			for _, x in ipairs({ -9.4, 9.4 }) do
				bed(x, 5.4, rgb(222, 236, 232))
				D(0.15, 5, 7.6, x * 0.75, 3.6, 5.4, rgb(196, 222, 214), M.Fabric)
			end
			K(1.2, 0.9, 6, 2.6, -8, BLACK, M.Metal)
			smoke(6, 3.6, -8, 1)
			-- Herbes qui sèchent sous l'avancée, jardin de simples devant
			for k = -4, 4 do if math.abs(k) > 1 then D(0.7, 1.5, 0.7, k * 2.6, 8.6, -12.4, rgb(100 + k * 8, 140, 66), M.Grass) end end
			for _, s in ipairs({ -1, 1 }) do
				B(8, 0.8, 4, s * 9.4, 0.5, -15.4, DARK, M.Wood)
				for k = 0, 5 do O(1.2, s * 9.4 - 3 + k % 3 * 3, 1.4, -16.3 + math.floor(k / 3) * 1.8, k % 2 == 0 and rgb(110, 160, 76) or rgb(176, 120, 190), M.Grass) end
			end
			for k = 0, 2 do D(3, 0.2, 2, -6 + k * 0.2, 2 + k * 1.2, -8.6, STRAW, M.WoodPlanks) end
			plaque(11.8, -16.1)
			return counter(0, 1, 8)
		end
		function make.Guilde()
			shell(27, 23, 11, CREAM, PLUM, 11, 8)
			B(29, 0.7, 26, 0, 12.3, 0, DARK, M.Wood)
			storey(12.6, 22, 17, 8, CREAM, PLUM)
			R(0, 12.6, 0, 31, 28, 2, rgb(74, 44, 58), C.Gold)
			R(0, 20.6, 0, 27, 21, 6, rgb(74, 44, 58), C.Gold)
			-- Marchandises : caisses, sacs, soies, épices
			for _, q in ipairs({ { -10, 1, 8, 3.4, 0 }, { -6.4, 1, 8.6, 2.8, 12 }, { -10, 4.4, 8, 2.4, 20 }, { 10.4, 1, 8.4, 3, -8 }, { 10.4, 1, 4.6, 2.6, 5 } }) do crate(q[1], q[2], q[3], q[4], q[5]) end
			for k = 0, 5 do O(2, -11 + k % 2 * 2, 1.9, -2 - math.floor(k / 2) * 2, CREAM, M.Fabric) D(0.5, 0.5, 0.5, -11 + k % 2 * 2, 2.9, -2 - math.floor(k / 2) * 2, CLAY, M.Fabric) end
			rack(3, 10.4, 10, 8, 0, 3, 5, function(spot, r, k, w) item(spot, w * 0.8, 0.9, 1, BOOKS[(r * 2 + k) % 6 + 1], M.Fabric) end)
			for k = 0, 2 do K(0.9, 0.9, 10.6, 2, -8 + k * 2.4, WOOD) O(1.3, 10.6, 2.5, -8 + k * 2.4, ({ rgb(200, 80, 40), rgb(222, 168, 50), rgb(120, 140, 60) })[k + 1], M.Sand) end
			local top = counter(0, 1, 9)
			-- Balance et boulier
			D(0.2, 2.2, 0.2, -2.6, 5.3, 1, C.Gold, M.Metal)
			D(2.4, 0.15, 0.15, -2.6, 6.4, 1, C.Gold, M.Metal)
			for _, s in ipairs({ -1, 1 }) do D(0.9, 0.12, 0.9, -2.6 + s * 1.1, 5.5, 1, C.Gold, M.Metal) end
			D(2.2, 0.2, 1.3, 1.6, 4.3, 1, DARK, M.Wood)
			for k = 0, 5 do D(0.2, 0.3, 0.9, 0.8 + k * 0.32, 4.5, 1, RED) end
			for k = -1, 1, 2 do hang(k * 8, 9.6, -13.4, rgb(255, 170, 70)) end
			crate(-9.5, 0, -15.4, 2.8, 10)
			K(2.6, 1.2, 10, 1.3, -15.6, WOOD)
			plaque(10.8, -14)
			return top
		end
		function make.Alliance()
			shell(27, 24, 12, WHITE, NAVY, 11, 8)
			B(30, 0.8, 27, 0, 13.4, 0, DARK, M.Wood)
			storey(13.8, 20, 16, 8, WHITE, NAVY)
			R(0, 13.8, 0, 32, 29, 2.2, rgb(40, 52, 88), C.Gold)
			R(0, 21.8, 0, 26, 21, 6.4, rgb(40, 52, 88), C.Gold)
			-- Une bannière par grande secte, puis la table du conseil
			for k = 0, 4 do banner(-9.6 + k * 4.8, 7.4, 11.3, 2.8, 7, Config.Colors[k % 6 + 1].Color:Lerp(BLACK, 0.35), Config.Glyphs[k + 1]) end
			B(9, 0.4, 5, 0, 3.6, 6, DARK, M.Wood)
			B(7, 2.4, 3, 0, 2.2, 6, DARK, M.Wood)
			D(7, 0.08, 3.6, 0, 3.85, 6, rgb(222, 202, 160), M.Fabric) -- carte des Plaines
			for k = 0, 5 do seat(-3.8 + k % 3 * 3.8, k < 3 and 2.6 or 9.4) end
			-- Tableau des missions
			B(8, 5.4, 0.4, -8.4, 5, -5, WOOD, M.WoodPlanks, 90)
			for k = 0, 7 do D(0.1, 1.5, 1.2, -8.1, 6.3 - math.floor(k / 4) * 2.2, -7.8 + k % 4 * 1.8, k % 3 == 0 and rgb(236, 206, 150) or WHITE, M.SmoothPlastic, 0, k * 5 - 12) end
			for _, s in ipairs({ -1, 1 }) do
				K(12, 0.9, s * 7.6, 7, -14.4, NAVY)
				B(3, 1.6, 3, s * 11, 1, -15, STONE, M.Slate) -- lions gardiens
				B(1.7, 2, 2.2, s * 11, 2.8, -14.8, STONE, M.Marble)
				O(2, s * 11, 4.4, -15.4, STONE, M.Marble)
			end
			plaque(11.6, -15.4, 16)
			return counter(3, -3.4, 8)
		end
		function make.The()
			B(29, 1, 28, 0, 0.5, 0, STONE, M.Slate)
			D(27, 0.1, 26, 0, 1.05, 0, rgb(170, 124, 80), M.WoodPlanks)
			-- Pavillon ouvert : fines colonnes, fenêtres rondes au fond
			for _, x in ipairs({ -13, -6.5, 6.5, 13 }) do for _, z in ipairs({ -12, 12 }) do K(10, 0.45, x, 6, z, JADE) end end
			W(0, 12, 26, 10, rgb(226, 214, 190), 0)
			for _, x in ipairs({ -8, 0, 8 }) do
				for i, r in ipairs({ 2.8, 2.3 }) do part(Vector3.new(0.5, r * 2, r * 2), cf * CFrame.new(x, 6.2, 11.6 - i * 0.12) * CFrame.Angles(0, math.pi / 2, 0), i == 1 and DARK or PAPER, M.SmoothPlastic, { Shape = CYL }, model) end
				D(0.2, 4.6, 0.3, x, 6.2, 11.1, DARK, M.Wood)
			end
			for _, s in ipairs({ -1, 1 }) do
				D(0.3, 0.3, 24, s * 13, 3.6, 0, JADE, M.Wood)
				for k = -4, 4 do D(0.25, 2.4, 0.25, s * 13, 2.3, k * 2.7, JADE, M.Wood) end
				for k = 0, 2 do D(0.1, 6, 2.6, s * 12.8, 7.6, 8 - k * 8, rgb(196, 222, 200), M.Fabric) end
			end
			R(0, 11, 0, 32, 29, 3, rgb(58, 96, 84), C.Gold)
			storey(13, 14, 12, 6, rgb(226, 214, 190), JADE)
			R(0, 19, 0, 21, 18, 6, rgb(58, 96, 84), C.Gold)
			for _, q in ipairs({ { -8.6, -7 }, { 8.6, -7 }, { -8.6, 2.6 }, { 8.6, 2.6 } }) do tea(q[1], q[2], true) end
			for k = 0, 3 do jar(-5 + k * 1.6, 1, 10.4, 1.4, rgb(110, 160, 140)) end
			for k = -2, 2 do hang(k * 5.4, 9.2, -13.6, k % 2 == 0 and rgb(255, 210, 120) or rgb(150, 230, 180)) end
			-- Bambous en pot
			for _, s in ipairs({ -1, 1 }) do
				K(1.6, 1.1, s * 11.6, 1, -15.6, CLAY, M.Slate)
				for k = 0, 2 do K(7 + k, 0.2, s * 11.6 + k * 0.5 - 0.5, 5, -15.6 + k % 2 * 0.5, rgb(110, 160, 80), M.SmoothPlastic).CanCollide = false O(1.8, s * 11.6 + k * 0.7 - 0.7, 7.6 + k, -15.6, rgb(90, 150, 70), M.Grass) end
			end
			plaque(11.6, -17.1, 17)
			return counter(0, 7.4, 8)
		end
		function make.Banque()
			B(29, 1.6, 27, 0, 0.8, 0, rgb(120, 122, 130), M.Granite)
			local wall = rgb(150, 152, 160)
			W(0, 12, 26, 12, wall, 0, nil, M.Granite)
			for _, s in ipairs({ -1, 1 }) do
				B(1.8, 12, 24, s * 12.6, 7, 0, wall, M.Granite)
				B(9, 12, 1.8, s * 8.6, 7, -11.4, wall, M.Granite)
				-- Fenêtres à barreaux
				D(4, 3, 2.1, s * 8.6, 8, -11.4, BLACK)
				for k = -2, 2 do D(0.25, 3, 2.3, s * 8.6 + k * 0.8, 8, -11.4, STEEL, M.Metal) end
				K(12, 1.2, s * 5, 7.4, -13, rgb(196, 198, 206), M.Marble)
				B(0.5, 8.6, 3.6, s * 3.9, 5.6, -9.2, rgb(70, 72, 82), M.Metal) -- battants d'acier
			end
			B(8.4, 3.2, 1.8, 0, 11.4, -11.4, wall, M.Granite)
			B(29, 1.6, 27, 0, 13.6, 0, rgb(110, 112, 122), M.Granite)
			R(0, 14.4, 0, 31, 28, 5, rgb(62, 66, 80), rgb(190, 196, 208))
			-- Grille, puis le coffre rempli de lingots
			for k = -9, 9 do if math.abs(k) > 1 then D(0.25, 9, 0.25, k * 1.25, 5.6, 4.6, STEEL, M.Metal) end end
			D(23, 0.3, 0.3, 0, 9.8, 4.6, STEEL, M.Metal)
			for _, s in ipairs({ -1, 1 }) do
				B(6, 3, 3, s * 7.6, 3.1, 9.4, rgb(70, 72, 82), M.Metal)
				for k = 0, 8 do D(1.4, 0.6, 0.8, s * 7.6 - 1.8 + k % 3 * 1.8, 4.9 + math.floor(k / 5) * 0.6, 8.7 + math.floor(k / 3) % 2 * 1.2, k % 2 == 0 and C.Gold or rgb(216, 222, 232), M.Metal) end
			end
			part(Vector3.new(1, 7, 7), cf * CFrame.new(0, 6, 11.4) * CFrame.Angles(0, math.pi / 2, 0), rgb(90, 94, 106), M.Metal, { Shape = CYL }, model)
			for k = 0, 3 do D(5, 0.4, 0.4, 0, 6, 10.7, C.Gold, M.Metal, 0, 0, k * 45) end
			plaque(12.9, -13.9)
			return counter(0, -1, 9, 0, rgb(104, 106, 116))
		end
		function make.Apothicaire()
			shell(23, 20, 10, rgb(224, 214, 184), rgb(84, 92, 48), 9, 7)
			storey(11, 15, 12, 6, rgb(224, 214, 184), rgb(84, 92, 48), 2)
			R(0, 10.8, 0, 28, 25, 2.4, rgb(78, 86, 60), rgb(84, 92, 48))
			R(0, 17, 2, 21, 17, 5, rgb(78, 86, 60), C.Gold)
			rack(-5.6, 9, 10, 8.4, 0, 6, 7, drawers)
			rack(5.6, 9, 10, 8.4, 0, 4, 6, function(spot, r, k) item(spot, 1.1, 1.3, 1, ({ rgb(120, 170, 150), rgb(236, 232, 220), rgb(176, 120, 70), rgb(90, 120, 170) })[(r + k) % 4 + 1], nil, BALL) end)
			-- Mortier, serpents en bocal, racines de ginseng
			local top = counter(0, 1.6, 10)
			K(0.9, 0.6, -2.8, 4.6, 1.6, STONE, M.Slate)
			D(0.2, 1.3, 0.2, -2.6, 5.4, 1.6, WOOD, M.Wood, 0, 0, 25)
			for k = 0, 2 do local g = K(1.4, 0.5, 0.6 + k * 1.4, 4.9, 1.6, rgb(190, 214, 180), M.Glass) g.Transparency = 0.45 O(0.6, 0.6 + k * 1.4, 4.7, 1.6, ({ rgb(120, 60, 40), rgb(200, 160, 90), rgb(70, 110, 60) })[k + 1]) end
			for k = 0, 6 do D(0.35, 1.6 + k % 3 * 0.4, 0.35, -9 + k * 0.9, 8.4, -8.6, k % 2 == 0 and rgb(206, 170, 110) or rgb(120, 150, 70), M.Grass) end
			for _, s in ipairs({ -1, 1 }) do
				B(6, 1.8, 2.4, s * 8, 0.9, -13.4, WOOD, M.WoodPlanks)
				for k = 0, 2 do O(1.5, s * 8 - 1.8 + k * 1.8, 2.2, -13.4, ({ rgb(200, 150, 60), rgb(150, 70, 50), rgb(120, 150, 80) })[k + 1], M.Sand) end
			end
			plaque(11.5, -15.1)
			return top
		end
		function make.Armurerie()
			shell(25, 21, 11, rgb(104, 96, 100), rgb(96, 28, 30), 10, nil, M.Brick)
			R(0, 12, 0, 30, 26, 7, rgb(52, 40, 46), rgb(150, 36, 36))
			-- Râteliers et mannequins d'armure
			for _, s in ipairs({ -1, 1 }) do
				B(0.4, 1, 14, s * 11.6, 3, 1, WOOD, M.Wood)
				B(0.4, 1, 14, s * 11.6, 6.6, 1, WOOD, M.Wood)
				for k = 0, 5 do if s < 0 then sword(-11.2, 5, -5 + k * 2.4, 0, 90) else K(9, 0.13, 11, 5.6, -5 + k * 2.4, WOOD) D(0.15, 1.4, 0.6, 11, 10.6, -5 + k * 2.4, STEEL, M.Metal) end end
			end
			for k = 0, 2 do
				local x, color = -6 + k * 6, ({ rgb(120, 34, 34), rgb(60, 66, 82), rgb(150, 116, 50) })[k + 1]
				K(4, 0.3, x, 2.8, 7.4, DARK)
				B(2.3, 2.6, 1.3, x, 5.2, 7.4, color, M.Metal)
				for r = 0, 2 do D(2.4, 0.2, 1.4, x, 4.4 + r * 0.8, 7.4, C.Gold, M.Metal) end
				for _, s in ipairs({ -1, 1 }) do D(1.2, 0.8, 1.5, x + s * 1.6, 6.2, 7.4, color:Lerp(BLACK, 0.2), M.Metal, 0, 0, s * -14) end
				D(2.4, 1.6, 1.4, x, 3.2, 7.4, color:Lerp(BLACK, 0.3), M.Fabric)
				O(1.5, x, 7.5, 7.4, STEEL, M.Metal)
				D(0.2, 0.9, 0.5, x, 8.6, 7.4, RED, M.Fabric)
			end
			for _, s in ipairs({ -1, 1 }) do -- boucliers en façade
				part(Vector3.new(0.4, 4, 4), cf * CFrame.new(s * 8.6, 6.4, -11.1) * CFrame.Angles(0, math.pi / 2, 0), rgb(140, 36, 36), M.Wood, { Shape = CYL }, model)
				O(1.2, s * 8.6, 6.4, -11.3, C.Gold, M.Metal)
				hang(s * 4.4, 9.4, -12.4)
			end
			plaque(12.7, -15.6)
			local top = counter(0, 0, 9)
			D(3.4, 0.12, 0.35, -1, 4.3, 0, STEEL, M.Metal, 10)
			return top
		end
		function make.Tailleur()
			shell(24, 21, 10, rgb(240, 222, 214), rgb(150, 70, 96), 10, 8)
			R(0, 11, 0, 29, 26, 6.4, rgb(112, 62, 84), C.Gold)
			local silks = { rgb(200, 64, 84), rgb(70, 120, 170), rgb(224, 172, 70), rgb(90, 150, 110), rgb(150, 96, 170), rgb(240, 226, 214) }
			rack(0, 9.4, 14, 8, 0, 4, 7, function(spot, r, k, w) item(spot, w * 0.85, 1, 1.1, silks[(r * 2 + k) % 6 + 1], M.Fabric) end)
			-- Tissus tendus dehors et robes présentées
			for k = 0, 3 do D(3, 5.4, 0.12, -9 + k * 6 + (k > 1 and 0 or 0), 8.4, -14.2, silks[k + 1], M.Fabric, 0, k % 2 * 6 - 3) end
			D(24, 0.25, 0.25, 0, 11.1, -14.2, DARK, M.Wood)
			for k = 0, 1 do
				local x = k == 0 and -8.8 or 8.8
				K(2.4, 0.2, x, 2.2, 3, DARK)
				D(2, 2.2, 1, x, 5.4, 3, silks[k + 1], M.Fabric)
				D(2.6, 2.4, 1.5, x, 3.4, 3, silks[k + 1], M.Fabric)
				D(2.1, 0.4, 1.1, x, 4.5, 3, C.Gold, M.Fabric)
				for _, s in ipairs({ -1, 1 }) do D(1.6, 0.9, 1, x + s * 1.6, 5.8, 3, silks[k + 1], M.Fabric, 0, 0, s * -20) end
				O(0.9, x, 7, 3, WOOD, M.Wood)
			end
			B(3.4, 0.4, 3.4, -8.4, 3, -5.6, WOOD, M.WoodPlanks) -- métier à tisser
			for _, s in ipairs({ -1, 1 }) do B(0.4, 5, 0.4, -8.4 + s * 1.6, 3.5, -4.2, DARK, M.Wood) end
			D(2.8, 3, 0.1, -8.4, 4.8, -4.2, silks[6], M.Fabric)
			plaque(12, -15.6, 10)
			local top = counter(0, 1, 9)
			D(3, 0.3, 1.6, 1.6, 4.3, 1, silks[1], M.Fabric)
			D(1, 0.1, 0.25, -2, 4.3, 1, STEEL, M.Metal, 30)
			return top
		end
		function make.Librairie()
			shell(24, 22, 14, CREAM, rgb(72, 46, 36), 9, 7)
			R(0, 15, 0, 29, 27, 7, rgb(56, 60, 72), rgb(120, 80, 50))
			-- Rayonnages en double hauteur et galerie
			rack(0, 10, 20, 12, 0, 6, 11, books)
			for _, s in ipairs({ -1, 1 }) do rack(s * 10.8, 3, 11, 12, s * 90, 6, 6, books) end
			for _, s in ipairs({ -1, 1 }) do rack(s * 6.6, -5.6, 6, 5, 0, 3, 4, books) end
			B(18, 0.4, 2.6, 0, 7.4, 7.6, WOOD, M.WoodPlanks)
			D(18, 0.25, 0.25, 0, 9.6, 6.4, DARK, M.Wood)
			for k = -4, 4 do D(0.2, 2, 0.2, k * 2.2, 8.6, 6.4, DARK, M.Wood) end
			for r = 0, 7 do D(1.8, 0.2, 0.5, 7, 1.6 + r * 0.8, 3.4 + r * 0.38, DARK, M.Wood) end -- échelle
			for _, s in ipairs({ -1, 1 }) do D(0.2, 7.4, 0.2, 7 + s * 0.9, 4.4, 4.8, DARK, M.Wood, 0, 25) end
			-- Bacs de rouleaux dehors
			for _, s in ipairs({ -1, 1 }) do
				B(6, 2, 2.4, s * 8, 1, -14, WOOD, M.WoodPlanks)
				for k = 0, 5 do K(1.9, 0.3, s * 8 - 2.2 + k * 0.9, 2.5, -14, k % 2 == 0 and CREAM or WHITE, M.SmoothPlastic, 90).CanCollide = false end
			end
			for _, s in ipairs({ -1, 1 }) do hang(s * 7, 11.6, -13) end
			plaque(12.4, -13.6, 10)
			local top = counter(0, 0.6, 7)
			D(1.6, 0.15, 1.2, -1, 4.3, 0.6, WHITE)
			D(0.12, 1, 0.12, 1.6, 4.7, 0.6, WOOD, M.Wood)
			return top
		end
		function make.Ecole()
			-- Cour fermée par une salle de classe ouverte
			B(29, 0.8, 33, 0, 0.4, 3, STONE, M.Cobblestone)
			B(27, 1, 17, 0, 0.8, 11, STONE, M.Slate)
			W(0, 19, 26, 10, WHITE, 0, 14, nil, 1.3)
			for _, s in ipairs({ -1, 1 }) do
				W(s * 13, 11.5, 15, 10, WHITE, 90, 8, nil, 1.3)
				K(10, 0.6, s * 13, 6.3, 4, NAVY)
				K(10, 0.6, s * 5, 6.3, 4, NAVY)
				-- Mur de la cour avec tuiles
				B(0.8, 5, 16, s * 13.8, 3, -4.6, WHITE, M.Plaster)
				B(1.8, 0.5, 16, s * 13.8, 5.7, -4.6, rgb(52, 60, 78), M.Slate)
				B(9, 5, 0.8, s * 9.6, 3, -12.4, WHITE, M.Plaster)
				B(9, 0.5, 1.8, s * 9.6, 5.7, -12.4, rgb(52, 60, 78), M.Slate)
				K(9, 0.6, s * 5, 4.8, -12.4, NAVY)
			end
			R(0, 11.4, 11.5, 31, 20, 6, rgb(52, 60, 78), NAVY)
			R(0, 9.4, -12.4, 15, 5, 2.4, rgb(52, 60, 78), NAVY)
			for k = 0, 5 do -- pupitres et coussins
				local x, z = -8 + k % 3 * 8, 7 + math.floor(k / 3) * 5
				B(4, 0.3, 1.8, x, 2.8, z + 1, WOOD, M.WoodPlanks)
				for _, s in ipairs({ -1, 1 }) do D(0.3, 1.4, 1.6, x + s * 1.7, 2, z + 1, DARK, M.Wood) end
				D(1.4, 0.06, 1, x, 3, z + 1, WHITE)
				D(1.8, 0.35, 1.8, x, 1.5, z - 1.2, k % 2 == 0 and RED or NAVY, M.Fabric)
			end
			banner(0, 7, 18.4, 6, 6.4, WHITE, nil)
			Build.write(D(5, 5, 0.1, 0, 7, 18.2, rgb(248, 244, 232), M.Fabric), "學", Enum.NormalId.Front, BLACK)
			-- Prunier et table de go
			K(7, 0.6, 9.6, 4, -6.6, DARK)
			for k = 0, 5 do O(4, 9.6 + math.cos(k * 1.2) * 2.2, 8 + k % 3, -6.6 + math.sin(k * 1.2) * 2.2, rgb(245, 150 + k * 6, 180), M.Grass) end
			B(2.6, 1.6, 2.6, -9.4, 1.6, -6.6, STONE, M.Slate)
			D(2.4, 0.1, 2.4, -9.4, 2.5, -6.6, rgb(216, 176, 110), M.Wood)
			for k = 0, 6 do O(0.3, -10.2 + k % 4 * 0.5, 2.6, -7.2 + k % 3 * 0.6, k % 2 == 0 and BLACK or WHITE) end
			seat(-12, -6.6)
			seat(-6.8, -6.6)
			local board = D(9, 2, 0.5, 0, 10.4, -17.6, BLACK, M.Wood)
			Build.write(board, b.Name, Enum.NormalId.Front, rgb(255, 226, 150))
			return nil
		end
		function make.Garde()
			local wall = rgb(128, 122, 118)
			B(30, 0.8, 47, 0, 0.4, 9, STONE, M.Cobblestone)
			-- Enceinte et tour de guet
			for _, s in ipairs({ -1, 1 }) do
				B(1.4, 8, 27, s * 14.4, 4.8, 0, wall, M.Brick)
				B(8, 8, 1.4, s * 10.4, 4.8, -13, wall, M.Brick)
				K(10, 0.8, s * 6.2, 5.8, -13, RED)
				for k = 0, 2 do B(1.6, 1.4, 1.6, s * 8 + s * k * 3, 9.4, -13, wall, M.Brick) end
			end
			R(0, 10.8, -13, 17, 6, 2.6, rgb(60, 44, 46), RED)
			for _, x in ipairs({ -13, -7 }) do for _, z in ipairs({ 5, 11 }) do B(0.9, 20, 0.9, x, 10.8, z, DARK, M.Wood) end end
			B(9, 0.6, 9, -10, 20.6, 8, WOOD, M.WoodPlanks)
			for _, s in ipairs({ -1, 1 }) do D(9, 0.3, 0.3, -10, 23, 8 + s * 4.3, RED, M.Wood) D(0.3, 0.3, 9, -10 + s * 4.3, 23, 8, RED, M.Wood) end
			for _, x in ipairs({ -13.6, -6.4 }) do for _, z in ipairs({ 4.4, 11.6 }) do B(0.5, 6, 0.5, x, 23.8, z, DARK, M.Wood) end end
			R(-10, 26.8, 8, 12, 11, 5, rgb(60, 44, 46), RED)
			part(Vector3.new(1.6, 2.6, 2.6), cf * CFrame.new(-10, 23.6, 8), rgb(176, 130, 56), M.Metal, { Shape = CYL }, model) -- gong d'alarme
			-- Bureau du capitaine
			W(6, 13, 17, 9, CREAM, 0, 8)
			W(14, 8, 10, 9, CREAM, 90)
			for _, x in ipairs({ -2, 13.6 }) do K(9, 0.6, x, 5.4, 3, RED) end
			R(6, 10, 8, 21, 14, 4.4, rgb(60, 44, 46), RED)
			for k = 0, 4 do K(7.4, 0.12, 11.8, 4.6, 4.6 + k * 1.4, WOOD) D(0.15, 1.1, 0.5, 11.8, 8.6, 4.6 + k * 1.4, STEEL, M.Metal) end
			-- Cour d'entraînement
			for k = 0, 1 do
				local x = -10.6 + k * 4
				K(4, 0.3, x, 2.8, -7, DARK)
				D(1.8, 2.4, 1.2, x, 4.4, -7, STRAW, M.Fabric)
				O(1.2, x, 6.2, -7, STRAW, M.Fabric)
				D(4, 0.35, 0.35, x, 5, -7, DARK, M.Wood)
			end
			for k = 0, 2 do K(5, 0.25, 12.6, 3.2, -9 + k * 1.4, WOOD, M.Wood, 16) end
			-- Prison : trois cellules voûtées, grilles vers l'allée
			B(30, 1, 13, 0, 0.6, 26, rgb(96, 92, 92), M.Slate)
			W(0, 32, 30, 10, wall, 0, nil, M.Brick)
			B(30, 1.2, 14, 0, 11.6, 26, wall, M.Brick)
			for k = 0, 3 do B(1.2, 10, 11, -14.4 + k * 9.6, 6, 26.6, wall, M.Brick) end
			for k = 0, 2 do
				local x = -9.6 + k * 9.6
				for i = -5, 5 do B(0.3, 10, 0.3, x + i * 0.8, 6, 21.4, STEEL, M.Metal) end
				for _, y in ipairs({ 3, 8 }) do B(8.6, 0.35, 0.45, x, y, 21.4, STEEL, M.Metal) end
				D(1.2, 1.2, 0.5, x + 2.4, 5, 21.1, C.Gold, M.Metal)
				B(3, 0.8, 7, x - 2.6, 1.6, 27, STRAW, M.Grass)
				O(1.1, x + 3, 1.7, 30, WOOD, M.Wood)
				for i = 0, 2 do D(0.15, 1, 0.1, x + 1 + i * 0.4, 6, 31.5, WHITE) end -- jours comptés au mur
				D(2.4, 1.2, 0.3, x, 9.4, 31.5, rgb(170, 200, 220), M.Neon)
			end
			light(D(0.6, 0.9, 0.6, 0, 9, 19.6, rgb(255, 150, 70), M.Neon), 26)
			B(30, 0.6, 3, 0, 11.4, 18, wall, M.Brick)
			-- Mur des recherchés, face à la rue
			local wanted = Build.model(arena, "Avis1", true)
			for _, s in ipairs({ -1, 1 }) do
				part(Vector3.new(7.4, 6.6, 0.4), cf * CFrame.new(s * 10.4, 5, -14), WOOD, M.WoodPlanks, nil, wanted)
				for k = 0, 3 do
					part(Vector3.new(2.7, 2.8, 0.1), cf * CFrame.new(s * 10.4 - 1.6 + k % 2 * 3.2, 6.4 - math.floor(k / 2) * 3, -14.3), rgb(232, 214, 172), M.SmoothPlastic, { Name = "Affiche" .. (s < 0 and 0 or 4) + k + 1, CanCollide = false }, wanted)
				end
			end
			plaque(11.6, -18.6, 10)
			return counter(6, 6.6, 8)
		end
		function make.Temple()
			B(29, 1.4, 30, 0, 0.7, 2, STONE, M.Slate)
			B(24, 1.4, 22, 0, 2.1, 5, STONE, M.Slate)
			for k = 0, 2 do B(10, 0.7 * (3 - k), 1.4, 0, 0.35 * (3 - k) + 0.7, -7 - k * 1.4, STONE, M.Marble) end
			-- Salle rouge et or, deux toits
			W(0, 15, 22, 11, rgb(150, 44, 38), 0, nil, nil, 2.8)
			for _, s in ipairs({ -1, 1 }) do
				W(s * 11, 5.5, 19, 11, rgb(150, 44, 38), 90, 9, nil, 2.8)
				for _, z in ipairs({ -4, 15 }) do K(11, 0.8, s * 11, 8.2, z, RED) end
				K(11, 0.8, s * 4.4, 8.2, -4, RED)
				K(1.4, 1.7, s * 10.6, 2, -10.6, rgb(176, 130, 56), M.Metal) -- brûle-parfums
				smoke(s * 10.6, 3.4, -10.6, 1.4)
				hang(s * 7.6, 11.2, -5)
			end
			B(23, 1.4, 1, 0, 13.4, -4, C.Gold, M.Wood)
			R(0, 14, 5.5, 31, 26, 3, rgb(166, 116, 46), RED)
			B(16, 5, 11, 0, 18.4, 5.5, rgb(150, 44, 38), M.Plaster)
			R(0, 20.6, 5.5, 24, 18, 7, rgb(166, 116, 46), C.Gold)
			-- Autel, statue de l'ancêtre et tablettes
			B(12, 1.6, 3, 0, 3.6, 12.6, DARK, M.Wood)
			for k = 0, 8 do B(0.9, 1.8 + k % 3 * 0.3, 0.3, -5 + k * 1.25, 5.4, 13.4, k == 4 and C.Gold or RED, M.Wood) end
			B(3.4, 3, 2.4, 0, 6.6, 13.6, C.Gold, M.Metal)
			B(2.4, 2.4, 1.8, 0, 9, 13.6, C.Gold, M.Metal)
			O(2, 0, 11, 13.4, C.Gold, M.Metal)
			for _, x in ipairs({ -4, 4 }) do light(D(0.3, 1.2, 0.3, x, 5, 11.6, rgb(255, 190, 110), M.Neon), 12) end
			K(1, 0.9, 0, 4.9, 11.7, C.Gold, M.Metal)
			for k = -1, 1 do D(0.08, 1.4, 0.08, k * 0.3, 5.8, 11.7, RED) end
			smoke(0, 6.6, 11.7, 0.6)
			for k = 0, 3 do K(0.4, 1, -6 + k * 4, 3, 4, k % 2 == 0 and RED or C.Gold, M.Fabric).CanCollide = false end
			plaque(14.8, -10.1, 13)
			return nil
		end

		local desk = make[b.Kind]()
		flagpole(tint(index))
		-- La table porte la bulle du lieu
		if desk then
			-- Seule la table reste toujours chargée : elle porte le service
			desk.Name, desk.Parent = "Table", Build.model(arena, "Lieu" .. b.Kind, true)
			light(desk, 24)
			if b.Id then Build.prompt(desk, b.Action, b.Name, 0, 12) end
		end
	end

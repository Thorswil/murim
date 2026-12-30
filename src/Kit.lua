------------------------------------------------------------------
-- Boîte à outils des grands domaines : toits courbes, halls où l'on entre, escaliers, arbres, reliefs.
-- Repère d'un domaine : l'entrée est vers -Z, x va vers la droite quand on sort. y se compte depuis le bas de la pièce.
------------------------------------------------------------------
local Kit = {}
local Relief = { List = {}, Grid = {} }
function Relief.add(m)
	table.insert(Relief.List, m)
	for i = math.floor((m.X - m.R) / 100), math.floor((m.X + m.R) / 100) do for j = math.floor((m.Z - m.R) / 100), math.floor((m.Z + m.R) / 100) do
		local key = i * 4096 + j
		Relief.Grid[key] = Relief.Grid[key] or {}
		table.insert(Relief.Grid[key], m)
	end end
end
-- Hauteur et matière du sol fini, x et z depuis Luoyang
function Relief.at(x, z)
	local h, stuff, road = Config.Height(x, z)
	local list = Relief.Grid[math.floor(x / 100) * 4096 + math.floor(z / 100)]
	if not list or stuff == "Route" then return h, stuff, road end
	for _, m in ipairs(list) do
		local d = math.sqrt((x - m.X) ^ 2 + (z - m.Z) ^ 2)
		if d < m.R then
			local top
			if m.Flat then
				top = d < m.Flat and m.H or m.H * (1 - ((d - m.Flat) / (m.R - m.Flat)) ^ 1.6 * 1.04) + math.noise(x / 9, z / 9, m.H) * 5
			else
				local f = 1 - d / m.R
				top = m.H * f ^ 1.12 * (1 + (0.36 * math.noise(x / 48, z / 48, m.H) + 0.16 * math.noise(x / 19, z / 19, m.R)) * math.min(1, f * 3))
			end
			top = m.Y + top
			if top > h then
				local k = Config.Shield(x, z, m.OX, m.OZ)
				if k < 1 then
					local new = h + (top - h) * (1 - k)
					if new > h + 0.5 then stuff = m.Cap and top - m.Y > m.H * 0.62 and m.Cap or m.M end
					h = new
				end
			end
		end
	end
	return h, stuff, road
end
do
	local terrain = Workspace.Terrain
	local HALF = math.pi / 2
	local TILE = M.ClayRoofTiles
	local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
	local PAPER = Color3.fromRGB(255, 228, 176)
	Kit.Paper = PAPER
	local function raw(parent, class, size, cf, color, material, props)
		local p = Instance.new(class)
		p.Anchored = true
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material or M.SmoothPlastic
		for k, v in pairs(props or {}) do (p :: any)[k] = v end
		p.Parent = parent
		return p
	end
	-- Une pièce d'angle a sa pointe d'un seul côté : on regarde lequel avant de poser les toits
	local spin = 0
	pcall(function()
		local probe = raw(Workspace, "CornerWedgePart", V3(8, 8, 8), CF(0, 900, 0), WHITE)
		local best = -1
		for i, o in ipairs({ V3(3, 0, -3), V3(-3, 0, -3), V3(-3, 0, 3), V3(3, 0, 3) }) do
			local hit = Workspace:Raycast(V3(0, 910, 0) + o, V3(0, -30, 0))
			if hit and hit.Instance == probe and hit.Position.Y > best then best, spin = hit.Position.Y, -(i - 1) * HALF end
		end
		probe:Destroy()
	end)

	function Kit.new(name, F, pal)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = arena
		local k = { Model = m, F = F, Pal = pal }
		local function at(x, y, z, turn) return F * CF(x, y, z) * ANG(0, math.rad(turn or 0), 0) end
		k.At = at
		function k.into(other) m = other or k.Model end -- où ranger les pièces suivantes
		local QUIET = { CanCollide = false, CanQuery = false, CastShadow = false }
		k.Quiet = QUIET
		-- w, h, d ; x, bas, z
		function k.box(w, h, d, x, y, z, color, material, turn, props) return raw(m, "Part", V3(w, h, d), at(x, y + h / 2, z, turn), color, material, props) end
		function k.put(w, h, d, cf, color, material, props) return raw(m, "Part", V3(w, h, d), cf, color, material, props) end
		function k.wedge(w, h, d, cf, color, material, props) return raw(m, "WedgePart", V3(w, h, d), cf, color, material, props) end
		function k.col(h, r, x, y, z, color, material) return cylinder(h, r, at(x, y + h / 2, z), color, material or M.Wood, m) end
		function k.disc(h, r, x, y, z, color, material) return cylinder(h, r, at(x, y + h / 2, z), color, material or M.Slate, m) end
		-- Forme d'œuf : arbres, statues, nuages
		function k.egg(w, h, d, cf, color, material, props)
			local p = raw(m, "Part", V3(w, h, d), cf, color, material, props)
			p.Name = "Oeuf"
			local s = Instance.new("SpecialMesh")
			s.MeshType = Enum.MeshType.Sphere
			s.Parent = p
			return p
		end
		-- Poutre d'un point à un autre
		function k.beam(a, b, w, h, color, material, props)
			local pa, pb = (F * CF(a)).Position, (F * CF(b)).Position
			return raw(m, "Part", V3(w, h, (pb - pa).Magnitude), CFrame.lookAt((pa + pb) / 2, pb), color, material, props)
		end
		function k.glow(target, color, range, power)
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = color, range, power
			l.Parent = target
		end
		function k.sign(w, h, x, y, z, text, color, back)
			local p = k.box(w, h, 0.6, x, y, z, pal.Post:Lerp(Color3.fromRGB(15, 12, 14), 0.6), M.Wood)
			Build.write(p, text, Enum.NormalId.Front, color or C.Gold)
			if back then Build.write(p, text, Enum.NormalId.Back, color or C.Gold) end
			k.box(w + 0.8, 0.5, 0.9, x, y + h, z, C.Gold, M.Metal)
			k.box(w + 0.8, 0.5, 0.9, x, y - 0.5, z, C.Gold, M.Metal)
			return p
		end

		-- La plaque ronde d'une porte : seulement quand la maison a sa vraie image
		function k.seal(cf, size)
			if not k.Seal then return end
			k.Shown = true
			cylinder(0.8, size * 0.56, cf * ANG(math.pi / 2, 0, 0), C.Gold, M.Metal, m)
			local plate = raw(m, "Part", V3(size * 0.74, size * 0.74, 1), cf, DARK, M.Wood, QUIET)
			plate.Transparency = 1 -- l'image est ronde : seul le disque d'or se voit derrière elle
			for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do Build.write(plate, "", face, nil, k.Seal) end
		end
		-- Une goutte plate et nette : un disque et sa pointe. cf : centre du disque, face vers -Z ; r : rayon ; h : du centre à la pointe
		function k.drop(cf, r, h, thick, color, material)
			local low, half = r * r / h, r * math.sqrt(1 - r * r / (h * h))
			cylinder(thick, r, cf * ANG(math.pi / 2, 0, 0), color, material, m)
			for _, s in ipairs({ -1, 1 }) do raw(m, "WedgePart", V3(thick, h - low, half), cf * CF(s * half / 2, (h + low) / 2, 0) * ANG(0, -s * math.pi / 2, 0), color, material, QUIET) end
		end
		-- Un feu vivant : flammes, braises dorées et lumière qui palpite (l'écran du joueur la fait bouger). high : hauteur des flammes
		local function ramp(...)
			local list, args = {}, { ... }
			for i = 1, #args, 2 do list[#list + 1] = NumberSequenceKeypoint.new(args[i], args[i + 1]) end
			return NumberSequence.new(list)
		end
		function k.fire(cf, wide, high, light)
			local rgb = Color3.fromRGB
			local bed = raw(m, "Part", V3(wide, math.max(0.3, wide * 0.12), wide), cf, rgb(255, 132, 48), M.Neon, QUIET)
			bed.Name = "Feu"
			local great = high > 18
			local function emit(name, texture, rate, props)
				local e = Instance.new("ParticleEmitter")
				e.Name, e.Texture, e.Rate, e.EmissionDirection, e.LightInfluence = name, "rbxasset://textures/particles/" .. texture, rate, Enum.NormalId.Top, 0
				for key, v in pairs(props) do e[key] = v end
				e.Parent = bed
			end
			emit("Flammes", "fire_main.dds", great and 48 or 14, {
				Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 244, 210)), ColorSequenceKeypoint.new(0.25, rgb(255, 196, 84)), ColorSequenceKeypoint.new(0.6, rgb(255, 104, 30)), ColorSequenceKeypoint.new(1, rgb(150, 24, 18)) }),
				LightEmission = 0.9, Lifetime = NumberRange.new(0.6, 1.05), Speed = NumberRange.new(high * 0.6, high), SpreadAngle = Vector2.new(9, 9), Drag = 0.6,
				Size = ramp(0, high * 0.2, 0.25, high * 0.32, 0.7, high * 0.16, 1, 0), Transparency = ramp(0, 0.6, 0.15, 0.1, 0.7, 0.35, 1, 1), Rotation = NumberRange.new(-25, 25), RotSpeed = NumberRange.new(-50, 50),
			})
			emit("Braises", "sparkles_main.dds", great and 26 or 4, {
				Color = ColorSequence.new(rgb(255, 226, 130), rgb(255, 120, 40)), LightEmission = 1, Lifetime = NumberRange.new(1.6, 3.4), Speed = NumberRange.new(high * 0.3, high * 0.75), SpreadAngle = Vector2.new(26, 26),
				Drag = 0.5, Acceleration = Vector3.new(0.8, 1.6, 0.4), Size = ramp(0, great and 0.5 or 0.24, 0.6, great and 0.34 or 0.16, 1, 0), Transparency = ramp(0, 0, 0.7, 0.15, 1, 1), RotSpeed = NumberRange.new(-180, 180),
			})
			if great then
				emit("Fumee", "smoke_main.dds", 5, {
					Color = ColorSequence.new(rgb(120, 84, 74), rgb(60, 50, 52)), LightEmission = 0.1, LightInfluence = 0.6, Lifetime = NumberRange.new(3, 4.5), Speed = NumberRange.new(high * 0.4, high * 0.55),
					Size = ramp(0, high * 0.16, 1, high * 0.5), Transparency = ramp(0, 1, 0.25, 0.86, 1, 1), SpreadAngle = Vector2.new(6, 6), RotSpeed = NumberRange.new(-15, 15),
				})
			end
			if light then
				local l = Instance.new("PointLight")
				l.Name, l.Color, l.Range, l.Brightness = "Lueur", rgb(255, 158, 78), light, great and 2 or 0.9
				l:SetAttribute("Force", l.Brightness)
				l.Parent = bed
				l:AddTag("Braise")
			end
			return bed
		end

		-- Plaque horizontale, percée d'une trémie si hole = { x0, x1, z0, z1 } (repère de cf)
		function k.slab(w, h, d, cf, color, material, hole, props)
			if not hole then return raw(m, "Part", V3(w, h, d), cf, color, material, props) end
			local x0, x1, z0, z1 = hole[1], hole[2], hole[3], hole[4]
			for _, q in ipairs({ { -w / 2, x0, -d / 2, d / 2 }, { x1, w / 2, -d / 2, d / 2 }, { x0, x1, -d / 2, z0 }, { x0, x1, z1, d / 2 } }) do
				if q[2] - q[1] > 0.05 and q[4] - q[3] > 0.05 then raw(m, "Part", V3(q[2] - q[1], h, q[4] - q[3]), cf * CF((q[1] + q[2]) / 2, 0, (q[3] + q[4]) / 2), color, material, props) end
			end
			return nil
		end
		-- Toit : quatre pans doux, puis un faîte plus raide. cf : milieu, à hauteur des avancées.
		function k.roof(cf, w, d, o)
			o = o or {}
			local tile, ridge, trim = o.Tile or pal.Tile, o.Ridge or pal.Ridge, o.Trim or pal.Trim
			local a = math.min(w, d) * (o.Skirt or 0.24)
			local h1 = a * (o.Low or 0.42)
			local iw, id = w - 2 * a, d - 2 * a
			local h2 = id / 2 * (o.Steep or 0.82)
			k.slab(w + 0.5, 0.55, d + 0.5, cf * CF(0, -0.27, 0), ridge, M.Wood, o.Hole)
			k.slab(w - 3, 0.9, d - 3, cf * CF(0, -0.95, 0), trim, M.Wood, o.Hole, { CastShadow = false })
			raw(m, "WedgePart", V3(iw, h1, a), cf * CF(0, h1 / 2, -d / 2 + a / 2), tile, TILE)
			raw(m, "WedgePart", V3(iw, h1, a), cf * CF(0, h1 / 2, d / 2 - a / 2) * ANG(0, math.pi, 0), tile, TILE)
			raw(m, "WedgePart", V3(id, h1, a), cf * CF(-w / 2 + a / 2, h1 / 2, 0) * ANG(0, HALF, 0), tile, TILE)
			raw(m, "WedgePart", V3(id, h1, a), cf * CF(w / 2 - a / 2, h1 / 2, 0) * ANG(0, -HALF, 0), tile, TILE)
			for _, c in ipairs({ { -1, -1, -HALF }, { 1, -1, math.pi }, { 1, 1, HALF }, { -1, 1, 0 } }) do
				local sx, sz = c[1], c[2]
				raw(m, "CornerWedgePart", V3(a, h1, a), cf * CF(sx * (w - a) / 2, h1 / 2, sz * (d - a) / 2) * ANG(0, c[3] + spin, 0), tile, TILE)
				-- Arêtier qui se relève au coin
				local low, high = (cf * CF(sx * w / 2, 0.25, sz * d / 2)).Position, (cf * CF(sx * iw / 2, h1 + 0.2, sz * id / 2)).Position
				raw(m, "Part", V3(0.8, 0.8, (high - low).Magnitude), CFrame.lookAt((low + high) / 2, high), ridge, M.Slate, { CastShadow = false })
				local reach = math.clamp(a * 0.34, 1.2, 4.5)
				local tip = (cf * CF(sx * (w / 2 + reach * 0.7), reach * 0.75, sz * (d / 2 + reach * 0.7))).Position
				raw(m, "Part", V3(0.7, 0.7, (tip - low).Magnitude + 0.5), CFrame.lookAt((low + tip) / 2, tip), o.Tip or C.Gold, M.Metal, { CastShadow = false })
			end
			if o.Flat then return cf * CF(0, h1, 0), iw, id end
			raw(m, "WedgePart", V3(iw, h2, id / 2), cf * CF(0, h1 + h2 / 2, -id / 4), tile, TILE)
			raw(m, "WedgePart", V3(iw, h2, id / 2), cf * CF(0, h1 + h2 / 2, id / 4) * ANG(0, math.pi, 0), tile, TILE)
			local top = cf * CF(0, h1 + h2, 0)
			raw(m, "Part", V3(iw + 1.2, 1.3, 1.3), top * CF(0, 0.3, 0), ridge, M.Slate)
			for _, s in ipairs({ -1, 1 }) do
				raw(m, "Part", V3(1, 1, 3.6), top * CF(s * (iw / 2 + 0.6), 1.4, 0) * ANG(0, s * HALF, 0) * ANG(math.rad(-42), 0, 0), o.Tip or C.Gold, M.Metal, { CastShadow = false })
				for _, z in ipairs({ -1, 1 }) do
					local p, q = (cf * CF(s * iw / 2, h1 + 0.2, z * id / 2)).Position, (top * CF(s * iw / 2, 0.2, 0)).Position
					raw(m, "Part", V3(0.9, 0.7, (q - p).Magnitude), CFrame.lookAt((p + q) / 2, q), trim, M.Wood, { CastShadow = false })
				end
			end
			return top, iw, id
		end
		-- Toit pointu carré, pour les pavillons et les tours
		function k.spire(cf, w, o)
			o = o or {}
			local top, iw = k.roof(cf, w, w, { Flat = true, Skirt = 0.26, Low = 0.4, Tile = o.Tile, Tip = o.Tip })
			local h = iw * (o.Steep or 0.62)
			for _, c in ipairs({ { -1, -1, -HALF }, { 1, -1, math.pi }, { 1, 1, HALF }, { -1, 1, 0 } }) do
				raw(m, "CornerWedgePart", V3(iw / 2, h, iw / 2), top * CF(c[1] * iw / 4, h / 2, c[2] * iw / 4) * ANG(0, c[3] + spin, 0), o.Tile or pal.Tile, TILE)
			end
			raw(m, "Part", V3(0.8, w * 0.16, 0.8), top * CF(0, h + w * 0.06, 0), o.Tip or C.Gold, M.Metal)
			k.egg(w * 0.09, w * 0.09, w * 0.09, top * CF(0, h + w * 0.03, 0), o.Tip or C.Gold, M.Metal, QUIET)
			return h
		end

		-- Étage : colonnes, fenêtres de papier, balcon. Sans room il est plein ; avec, on y entre et on sort sur le balcon.
		-- room : Hole (trémie de l'escalier qui arrive), Inside(cf du sol, w, d, h)
		function k.storey(cf, w, d, h, balcony, room)
			local n = math.max(2, math.floor(w / 12))
			local gap = 0
			if room then
				local tall = h + 1.7 -- jusqu'au toit
				raw(m, "Part", V3(w, 0.2, d), cf * CF(0, 0.4, 0), WOOD, M.Wood, { Name = "Dedans", Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }) -- le serveur y reconnaît une salle
				local high = math.min(h - 1.6, 8.6)
				gap = 3
				raw(m, "Part", V3(w, tall, 1), cf * CF(0, tall / 2, d / 2 - 0.5), pal.Wall, M.Plaster)
				raw(m, "Part", V3(gap * 2, tall - high, 1), cf * CF(0, high + (tall - high) / 2, -d / 2 + 0.5), pal.Wall, M.Plaster)
				for _, s in ipairs({ -1, 1 }) do
					raw(m, "Part", V3(1, tall, d - 2), cf * CF(s * (w / 2 - 0.5), tall / 2, 0), pal.Wall, M.Plaster)
					raw(m, "Part", V3(w / 2 - gap, tall, 1), cf * CF(s * (w / 2 + gap) / 2, tall / 2, -d / 2 + 0.5), pal.Wall, M.Plaster)
					raw(m, "Part", V3(0.7, high, 1.4), cf * CF(s * gap, high / 2, -d / 2 + 0.4), pal.Post, M.Wood)
				end
			else
				raw(m, "Part", V3(w, h, d), cf * CF(0, h / 2, 0), pal.Wall, M.Plaster)
			end
			for _, s in ipairs({ -1, 1 }) do
				for i = 0, n do
					local px = -w / 2 + i * w / n
					if s > 0 or math.abs(px) > gap + 0.3 or gap == 0 then raw(m, "Part", V3(1, h, 1), cf * CF(px, h / 2, s * d / 2), pal.Post, M.Wood, { CastShadow = false }) end
				end
				for _, q in ipairs(s < 0 and gap > 0 and { -1, 1 } or { 0 }) do -- la façade s'ouvre au milieu
					local pw = q == 0 and w - 3 or w / 2 - gap - 2
					local px = q * (w / 2 - 1.5 - pw / 2)
					raw(m, "Part", V3(pw, h * 0.5, 0.3), cf * CF(px, h * 0.52, s * (d / 2 + 0.08)), PAPER, M.SmoothPlastic, QUIET)
					raw(m, "Part", V3(pw + 0.6, 0.35, 0.6), cf * CF(px, h * 0.52, s * (d / 2 + 0.1)), pal.Post, M.Wood, QUIET)
				end
				for i = 0, n do -- les montants des fenêtres, entre les poteaux
					local px = -w / 2 + 1.5 + i * (w - 3) / n + (i < n and (w - 3) / n / 2 or 0)
					if s > 0 or math.abs(px) > gap + 0.3 or gap == 0 then raw(m, "Part", V3(0.28, h * 0.5, 0.5), cf * CF(px, h * 0.52, s * (d / 2 + 0.1)), pal.Post, M.Wood, QUIET) end
				end
				raw(m, "Part", V3(0.3, h * 0.5, d - 3), cf * CF(s * (w / 2 + 0.08), h * 0.52, 0), PAPER, M.SmoothPlastic, QUIET)
				raw(m, "Part", V3(0.6, 0.35, d - 2), cf * CF(s * (w / 2 + 0.1), h * 0.52, 0), pal.Post, M.Wood, QUIET)
			end
			if balcony then
				k.slab(w + 6, 0.6, d + 6, cf * CF(0, 0.1, 0), room and WOOD or pal.Post, M.WoodPlanks, room and room.Hole)
				for _, s in ipairs({ -1, 1 }) do
					raw(m, "Part", V3(w + 6, 0.35, 0.35), cf * CF(0, 3, s * (d / 2 + 2.8)), pal.Trim, M.Wood)
					raw(m, "Part", V3(0.35, 0.35, d + 6), cf * CF(s * (w / 2 + 2.8), 3, 0), pal.Trim, M.Wood)
					raw(m, "Part", V3(w + 6, 0.9, 0.2), cf * CF(0, 1.1, s * (d / 2 + 2.8)), pal.Trim, M.Wood, QUIET)
					for i = 0, n do raw(m, "Part", V3(0.4, 2.8, 0.4), cf * CF(-w / 2 - 2.8 + i * (w + 5.6) / n, 1.7, s * (d / 2 + 2.8)), pal.Trim, M.Wood, QUIET) end
				end
			end
			if room then
				local lamps = math.clamp(math.floor(w / 22), 1, 3)
				for i = 1, lamps do
					local lamp = raw(m, "Part", V3(1.5, 1.8, 1.5), cf * CF((i - (lamps + 1) / 2) * w / lamps, math.min(h - 2, 11), 0), Color3.fromRGB(255, 196, 130), M.Neon, QUIET)
					k.glow(lamp, Color3.fromRGB(255, 205, 155), 24, 0.5)
				end
				-- Dedans aussi : piliers, claustras de papier, poutres
				for i = 0, n do
					local px = -w / 2 + 1.4 + i * (w - 2.8) / n
					raw(m, "Part", V3(1, h + 1.6, 1), cf * CF(px, h / 2 + 0.8, d / 2 - 1.4), pal.Post, M.Wood, QUIET)
					if math.abs(px) > gap + 0.6 then raw(m, "Part", V3(1, h + 1.6, 1), cf * CF(px, h / 2 + 0.8, -d / 2 + 1.4), pal.Post, M.Wood, QUIET) end
					if i > 0 and i < n and i % 2 == 0 then raw(m, "Part", V3(0.9, 0.9, d - 2), cf * CF(px, h + 0.6, 0), pal.Post, M.Wood, QUIET) end
					if i < n then
						local mid = px + (w - 2.8) / n / 2
						for _, s in ipairs({ -1, 1 }) do
							if s > 0 or math.abs(mid) > gap + 2.5 then raw(m, "Part", V3((w - 2.8) / n - 1.6, h * 0.46, 0.15), cf * CF(mid, h * 0.54, s * (d / 2 - 1.08)), PAPER, M.SmoothPlastic, QUIET) end
						end
					end
				end
				if room.Inside then room.Inside(cf * CF(0, 0.4, 0), w, d, h) end
			end
		end

		-- Escalier intérieur, du sol a au sol b (repère de cf), vers sens (+1 : +x). On glisse sur une rampe, les marches ne font que l'habiller.
		function k.flight(cf, x0, x1, z, y0, y1, wide)
			local run, rise = math.abs(x1 - x0), y1 - y0
			local sens = x1 > x0 and 1 or -1
			local foot = cf * CF(x0, y0, z) * ANG(0, sens * HALF, 0) -- monte vers +Z
			raw(m, "WedgePart", V3(wide, rise, run), foot * CF(0, rise / 2, run / 2), pal.Post:Lerp(DARK, 0.3), M.Wood, { Name = "Rampe" })
			local n = math.floor(rise / 1.1 + 0.5)
			for i = 1, n do raw(m, "Part", V3(wide, 0.3, run / n + 0.25), foot * CF(0, i * rise / n - 0.1, (i - 0.5) * run / n), i % 2 == 0 and WOOD or WOOD:Lerp(DARK, 0.15), M.WoodPlanks, QUIET) end
			for _, s in ipairs({ -1, 1 }) do
				local a, b = (foot * CF(s * (wide / 2 - 0.1), 3, 0.4)).Position, (foot * CF(s * (wide / 2 - 0.1), rise + 3, run)).Position
				raw(m, "Part", V3(0.35, 0.4, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), pal.Trim, M.Wood, QUIET)
				for i = 0, 2 do raw(m, "Part", V3(0.4, 3, 0.4), foot * CF(s * (wide / 2 - 0.1), rise * i / 2 + 1.5, 0.4 + (run - 0.4) * i / 2), pal.Trim, M.Wood, QUIET) end
			end
		end
		-- Garde-corps autour de la trémie : on n'arrive que du côté sens
		function k.guard(cf, hole, sens)
			local x0, x1, z0, z1 = hole[1], hole[2], hole[3], hole[4]
			local back = sens > 0 and x0 or x1
			raw(m, "Part", V3(x1 - x0, 0.35, 0.35), cf * CF((x0 + x1) / 2, 3, z0 - 0.2), pal.Trim, M.Wood)
			raw(m, "Part", V3(x1 - x0, 1.6, 0.2), cf * CF((x0 + x1) / 2, 1.2, z0 - 0.2), pal.Trim, M.Wood)
			raw(m, "Part", V3(0.35, 0.35, z1 - z0), cf * CF(back - sens * 0.2, 3, (z0 + z1) / 2), pal.Trim, M.Wood)
			raw(m, "Part", V3(0.2, 1.6, z1 - z0), cf * CF(back - sens * 0.2, 1.2, (z0 + z1) / 2), pal.Trim, M.Wood)
			for i = 0, 3 do raw(m, "Part", V3(0.4, 3.2, 0.4), cf * CF(x0 + (x1 - x0) * i / 3, 1.6, z0 - 0.2), pal.Trim, M.Wood) end
		end

		-- Ce qu'on met dans une pièce. cf : milieu du sol ; hole : trémie à laisser libre ; sens : le côté d'où l'on arrive
		local function clear(hole, x, z, rx, rz) return not hole or x + rx < hole[1] - 0.6 or x - rx > hole[2] + 0.6 or z + rz < hole[3] - 0.6 or z - rz > hole[4] + 0.6 end
		local CLOTH = { RED, Color3.fromRGB(66, 92, 128), Color3.fromRGB(96, 116, 74), Color3.fromRGB(150, 122, 84) }
		local function vase(cf, color) k.egg(1.3, 1.8, 1.3, cf * CF(0, 0.9, 0), color, M.Marble, QUIET) end
		local function shelf(cf, w, h)
			raw(m, "Part", V3(w, h, 1.4), cf * CF(0, h / 2, 0), DARK, M.Wood)
			for r = 0, math.floor(h / 2.4) - 1 do
				local n = math.floor((w - 1) / 1.9)
				for c = 0, n - 1 do raw(m, "Part", V3(1.2 + (r + c) % 2 * 0.4, 1.4 + (c * 3 + r) % 3 * 0.2, 1.7), cf * CF(-w / 2 + 1.4 + c * (w - 1) / n, 1.4 + r * 2.4, 0), CLOTH[(r * 3 + c) % 4 + 1], M.Fabric, QUIET) end
			end
		end
		local function rack(cf)
			raw(m, "Part", V3(7, 0.4, 0.8), cf * CF(0, 1.4, 0), DARK, M.Wood) raw(m, "Part", V3(7, 0.4, 0.8), cf * CF(0, 4.6, 0), DARK, M.Wood)
			for _, s in ipairs({ -1, 1 }) do raw(m, "Part", V3(0.5, 5.4, 1), cf * CF(s * 3.4, 2.7, 0), DARK, M.Wood) end
			for i = -2, 2 do
				raw(m, "Part", V3(0.3, 7 - math.abs(i), 0.3), cf * CF(i * 1.2, 3.6, -0.5), i % 2 == 0 and WOOD or DARK, M.Wood, QUIET)
				raw(m, "Part", V3(0.6, 1.6, 0.2), cf * CF(i * 1.2, 7.4 - math.abs(i) * 0.5, -0.5), Color3.fromRGB(200, 206, 214), M.Metal, QUIET)
			end
		end
		k.rack = rack
		-- Mannequin de bois : un poteau, trois bras
		function k.dummy(cf)
			cylinder(6.4, 0.7, cf * CF(0, 3.2, 0), WOOD, M.Wood, m) cylinder(0.5, 1.8, cf * CF(0, 0.25, 0), DARK, M.Wood, m)
			for n = 0, 2 do raw(m, "Part", V3(0.4, 0.4, 3), cf * CF(0, 2.4 + n * 1.3, 0) * ANG(0, n * 1.1, 0), DARK, M.Wood, QUIET) end
		end
		local function table_(cf, w, d)
			raw(m, "Part", V3(w, 0.4, d), cf * CF(0, 1.9, 0), DARK, M.Wood)
			for _, s in ipairs({ -1, 1 }) do
				raw(m, "Part", V3(0.6, 1.7, d - 0.6), cf * CF(s * (w / 2 - 0.8), 0.85, 0), DARK, M.Wood)
				for i = 0, math.max(1, math.floor(w / 4)) - 1 do
					local n = math.max(1, math.floor(w / 4))
					local px = (i - (n - 1) / 2) * w / n
					raw(m, "Part", V3(2.2, 0.4, 2.2), cf * CF(px, 0.2, s * (d / 2 + 1.8)), CLOTH[(i + s) % 4 + 1], M.Fabric, QUIET)
					if (i + s) % 2 == 0 then raw(m, "Part", V3(0.6, 0.45, 0.6), cf * CF(px, 2.3, s * (d / 2 - 0.8)), WHITE, M.Marble, QUIET) end
				end
			end
		end
		local ROOM = {}
		-- Dortoir : une rangée de lits le long de chaque mur, un coffre au pied, une allée au milieu
		function ROOM.Dortoir(cf, w, d, _, hole)
			local n = math.floor((w - 3) / 5.4)
			for _, s in ipairs({ -1, 1 }) do
				for i = 0, n - 1 do
					local x, z = (i - (n - 1) / 2) * (w - 3) / n, s * (d / 2 - 5)
					if (s > 0 or math.abs(x) > 5.4) and clear(hole, x, z, 2, 4.2) then
						local at = cf * CF(x, 0, z) * ANG(0, s > 0 and math.pi or 0, 0) -- la tête contre le mur (-Z local)
						raw(m, "Part", V3(3.6, 1, 7.4), at * CF(0, 0.5, 0), WOOD, M.WoodPlanks)
						raw(m, "Part", V3(3.3, 0.35, 7), at * CF(0, 1.15, 0), Color3.fromRGB(214, 198, 158), M.Fabric, { Name = "Natte" })
						raw(m, "Part", V3(2.4, 0.5, 1.2), at * CF(0, 1.5, -2.8), WHITE, M.Fabric, QUIET)
						if i % 3 ~= 1 then raw(m, "Part", V3(3.4, 0.35, 1.6), at * CF(0, 1.4, 2.6), CLOTH[(i + s) % 4 + 1], M.Fabric, QUIET) end
						if i % 2 == 0 and d > 24 then raw(m, "Part", V3(2.6, 1.4, 1.5), at * CF(0, 0.7, 4.8), DARK, M.Wood) end
						raw(m, "Part", V3(2.4, 0.3, 0.3), at * CF(0, 5.6, -4.1), DARK, M.Wood, QUIET)
						raw(m, "Part", V3(1.4, 2.6, 0.3), at * CF(0, 4.3, -3.9), CLOTH[(i * 2 + s) % 4 + 1], M.Fabric, QUIET)
					end
				end
			end
		end
		-- Salle du conseil : longue table basse, coussins, rayons
		function ROOM.Conseil(cf, w, d, h, hole)
			table_(cf * CF(0, 0, -d * 0.12), math.min(24, w * 0.4), 4.4)
			raw(m, "Part", V3(math.min(30, w * 0.5), 0.1, d * 0.5), cf * CF(0, 0.05, -d * 0.12), pal.Rug or RED, M.Fabric, QUIET)
			for i = -2, 2 do
				local x = i * w * 0.19
				if clear(hole, x, d / 2 - 2, 4, 1.5) then shelf(cf * CF(x, 0, d / 2 - 1.8), math.min(8, w * 0.16), math.min(8, h - 1.5)) end
			end
			for _, s in ipairs({ -1, 1 }) do if clear(hole, s * (w / 2 - 2), 0, 1, 4) then rack(cf * CF(s * (w / 2 - 2), 0, -d * 0.12) * ANG(0, s * HALF, 0)) end end
		end
		function ROOM.Etude(cf, w, d, h, hole)
			for i = -2, 2 do
				local x = i * w * 0.18
				if i ~= 0 then table_(cf * CF(x, 0, -d * 0.16), 5, 3) end
				if clear(hole, x, d / 2 - 2, 4, 1.5) then shelf(cf * CF(x, 0, d / 2 - 1.8), math.min(8, w * 0.15), math.min(8.4, h - 1.5)) end
			end
		end
		function ROOM.Repas(cf, w, d, _, hole)
			local n = math.max(2, math.floor(w / 15))
			for i = 0, n - 1 do
				local x = (i - (n - 1) / 2) * (w - 6) / n
				for _, s in ipairs({ -1, 1 }) do if math.abs(x) > 6 and clear(hole, x, s * d * 0.2, 5, 4) then table_(cf * CF(x, 0, s * d * 0.2), 8, 3) end end
			end
		end
		-- Remèdes, poisons, encens : le grand meuble aux cent tiroirs, le comptoir, les bocaux
		function ROOM.Remedes(cf, w, d, h, hole)
			for i = -1, 1 do
				local at = cf * CF(i * w * 0.27, 0, d / 2 - 2)
				if clear(hole, i * w * 0.27, d / 2 - 2, 6, 1.5) then
					raw(m, "Part", V3(12, 8, 1.8), at * CF(0, 4, 0), DARK, M.Wood)
					for r = 0, 3 do raw(m, "Part", V3(11.2, 1.5, 0.3), at * CF(0, 1.3 + r * 1.85, -0.95), WOOD, M.Wood, QUIET) end -- quatre rangées de tiroirs, fendues par cinq montants
					for c = 0, 4 do raw(m, "Part", V3(0.3, 7.2, 0.4), at * CF(-3.76 + c * 1.88, 4, -0.97), DARK, M.Wood, QUIET) end
				end
				if i ~= 0 then
					raw(m, "Part", V3(9, 3, 2), cf * CF(i * w * 0.24, 1.5, -d * 0.1), WOOD, M.WoodPlanks)
					for c = 0, 3 do vase(cf * CF(i * w * 0.24 - 3 + c * 2, 3, -d * 0.1), CLOTH[c + 1]) end
				end
			end
		end
		-- Salle d'exercice : tatamis, mannequins de bois, râteliers
		function ROOM.Exercice(cf, w, d, _, hole)
			raw(m, "Part", V3(w * 0.34, 0.14, d * 0.46), cf * CF(0, 0.07, d * 0.06), Color3.fromRGB(196, 178, 124), M.Fabric, QUIET)
			for _, s in ipairs({ -1, 1 }) do
				for _, z in ipairs({ -0.18, 0.12 }) do
					local x = s * w * 0.36
					if clear(hole, x, d * z, 2, 2) then
						local at = cf * CF(x, 0, d * z)
						cylinder(6.4, 0.7, at * CF(0, 3.2, 0), WOOD, M.Wood, m)
						for n = 0, 2 do raw(m, "Part", V3(0.4, 0.4, 3), at * CF(0, 2.4 + n * 1.3, 0) * ANG(0, n * 1.1, 0), DARK, M.Wood, QUIET) end
					end
				end
				if clear(hole, s * w * 0.22, d / 2 - 2, 4, 1) then rack(cf * CF(s * w * 0.22, 0, d / 2 - 1.6)) end
			end
		end
		-- La salle du maître, tout en haut : le siège est au bout, face à qui monte l'escalier. side : côté du siège (-1 ou 1)
		function ROOM.Maitre(cf, w, d, h, hole, side)
			local at = cf * CF(side * (w / 2 - 1), 0, 0) * ANG(0, side * HALF, 0) -- -Z local : vers la salle... le mur est derrière
			local deep = math.min(9, w * 0.26)
			raw(m, "Part", V3(d - 3, 0.8, deep), at * CF(0, 0.4, -deep / 2), pal.Stone:Lerp(WHITE, 0.2), M.Marble)
			raw(m, "Part", V3(d - 6, 0.7, deep - 1.6), at * CF(0, 1.15, -(deep - 1.6) / 2), DARK, M.Wood)
			raw(m, "Part", V3(4.2, 1.2, 2.6), at * CF(0, 2.1, -1.9), pal.Post, M.Wood, { Name = "Siege" })
			raw(m, "Part", V3(3.8, 0.3, 2.3), at * CF(0, 2.85, -2), pal.Rug or RED, M.Fabric, QUIET)
			raw(m, "Part", V3(5, 6, 0.5), at * CF(0, 4.4, -0.6), pal.Post, M.Wood)
			raw(m, "Part", V3(5.8, 0.5, 0.8), at * CF(0, 7.4, -0.6), C.Gold, M.Metal, QUIET)
			raw(m, "Part", V3(d - 5, h * 0.62, 0.2), at * CF(0, h * 0.5, -0.1), pal.Flag or RED, M.Fabric, QUIET)
			for _, s in ipairs({ -1, 1 }) do
				raw(m, "Part", V3(0.6, 1.2, 2.6), at * CF(s * 2.3, 3.2, -1.9), C.Gold, M.Metal, QUIET)
				local off = s * math.min(d / 2 - 3.4, 7)
				cylinder(1.8, 0.8, at * CF(off, 2.3, -deep + 2.6), Color3.fromRGB(176, 130, 56), M.Metal, m)
				raw(m, "Part", V3(1, 0.3, 1), at * CF(off, 3.3, -deep + 2.6), Color3.fromRGB(255, 130, 60), M.Neon, QUIET)
				raw(m, "Part", V3(0.3, 5, 2.4), at * CF(s * (d / 2 - 1.3), 6, -deep - 3), Color3.fromRGB(236, 222, 186), M.Fabric, QUIET)
			end
			-- Tapis jusqu'à l'escalier, coussins des anciens de part et d'autre
			raw(m, "Part", V3(4.6, 0.1, w - deep - 4), at * CF(0, 0.06, -deep - (w - deep - 4) / 2), pal.Rug or RED, M.Fabric, QUIET)
			for i = 0, math.min(3, math.floor((w - deep - 16) / 5)) do
				for _, s in ipairs({ -1, 1 }) do
					local z = -deep - 4 - i * 5
					local wx, wz = side * (w / 2 - 1 + z), s * 4.2
					if clear(hole, wx, wz, 1.4, 1.4) then raw(m, "Part", V3(2.4, 0.45, 2.4), cf * CF(wx, 0.22, wz), CLOTH[i % 4 + 1], M.Fabric, QUIET) end
				end
			end
		end
		function k.furnish(kind, cf, w, d, h, hole, side) ROOM[kind](cf, w, d, h, hole, side) end
		-- Ce que dit l'enseigne, la pièce le montre
		local KINDS = { { "Dortoir", "Dortoir" }, { "Caserne", "Dortoir" }, { "enfants", "Dortoir" }, { "Réfectoire", "Repas" }, { "Thé", "Repas" }, { "thé", "Repas" }, { "banquets", "Repas" }, { "Rhum", "Repas" }, { "Bains", "Repas" }, { "Caravanes", "Repas" },
			{ "sutras", "Etude" }, { "Cartes", "Etude" }, { "Contrats", "Etude" }, { "silence", "Etude" }, { "ancêtres", "Etude" }, { "Bibliothèque", "Etude" }, { "Invités", "Etude" }, { "Péage", "Etude" }, { "Encens", "Remedes" }, { "Herbes", "Remedes" }, { "Poisons", "Remedes" }, { "Remèdes", "Remedes" }, { "remèdes", "Remedes" }, { "aiguilles", "Remedes" } }
		local function kindOf(sign)
			for _, q in ipairs(KINDS) do if sign and string.find(sign, q[1], 1, true) then return q[2] end end
			return "Exercice"
		end
		-- lid : dessous du plafond du rez-de-chaussée ; under : son sol. Rend la hauteur du dernier toit, la taille du dernier étage, la première trémie.
		function k.floors(cf, w, d, h, lid, under, o)
			-- Les étages. Dans les grands bâtiments on y monte ; o.Top : la salle du maître est tout en haut
			local floors, slim = o.Floors or 1, o.Slim or 0.74
			local climb = floors > 1 and w >= 56 and d >= 28
			local fy, fw, fd = lid + 1.6, w, d
			local sens = 1 -- sol d'où part l'escalier, et vers où il monte
			local first
			for f = 2, floors do
				local W, D = fw + 18, fd + 18
				local nw, nd = fw * (o.Taper or 0.76), fd * slim
				local a = (D - nd) / 2
				local h1 = a * 0.3
				local level = fy + h1 + 0.2 -- la galerie se pose sur le toit du dessous
				local fh = h * (0.86 - f * 0.05)
				local hole, arrive
				if climb then
					local rise = level + 0.4 - under
					local wide = nd >= 26 and 6 or 5 -- large partout où la salle le permet
					local z = nd / 2 - 1.3 - wide / 2
					local top = math.max(-(fw / 2 - 4) + rise, 16.5 - nw / 2) -- là où l'on arrive, compté depuis le côté de départ
					if wide > 5 then top = math.max(top, math.min(top + 2, nw / 2 - 6)) end -- de la place au pied de l'escalier, si le palier d'en haut en garde assez
					local open = level + 0.4 - (f == 2 and lid or fy - 1.4) + 7.2
					k.flight(cf, sens * (top - rise), sens * top, z, under, level + 0.4, wide)
					hole = sens > 0 and { top - open, top, z - wide / 2 - 0.2, z + wide / 2 + 0.2 } or { -top, -top + open, z - wide / 2 - 0.2, z + wide / 2 + 0.2 }
					arrive = sens
					if f == 2 then first = hole end
				end
				if f == 2 then k.slab(w + 4, 0.7, d + 4, cf * CF(0, lid + 0.35, 0), pal.Post, M.Wood, hole) end
				k.roof(cf * CF(0, fy, 0), W, D, { Flat = true, Skirt = a / math.min(W, D), Low = 0.3, Hole = hole })
				for _, s in ipairs({ -1, 1 }) do -- entre le toit et la galerie
					local gap = (W - 2 * a - nw) / 2
					if gap > 0.5 then raw(m, "Part", V3(gap, 0.4, nd), cf * CF(s * (nw + gap) / 2, fy + h1 - 0.1, 0), pal.Tile, TILE) end
				end
				local kind = f == floors and o.Top and "Maitre" or o.Rooms and o.Rooms[f - 1] or f == 2 and (o.Top and "Conseil" or "Dortoir") or f % 2 == 0 and "Exercice" or "Etude"
				k.storey(cf * CF(0, level, 0), nw, nd, fh, true, climb and { Hole = hole, Inside = function(at, sw, sd, sh)
					k.guard(at, hole, arrive)
					local keep = { hole[1] - 1, hole[2] + 5, hole[3] - 0.5, hole[4] } -- on garde le palier libre
					if arrive < 0 then keep[1], keep[2] = hole[1] - 5, hole[2] + 1 end
					if f < floors then keep[1], keep[2] = -sw / 2, sw / 2 end -- et le mur du fond, d'où repart l'escalier
					ROOM[kind](at, sw, sd, sh, keep, arrive)
					if o.Each then o.Each(f, at, sw, sd) end
				end } or nil)
				under, sens = level + 0.4, -sens
				fw, fd = nw, nd
				fy = level + fh + 3
			end
			return fy, fw, fd, first
		end

		-- Grand hall où l'on entre. o : Floors, H, Base, Sign, Lamps, Inside(cf, w, d, h)
		function k.hall(x, y, z, turn, w, d, o)
			o = o or {}
			local cf, h, base = at(x, y, z, turn), o.H or 14, o.Base or 2
			local function q(sw, sh, sd, px, py, pz, color, material, props) return raw(m, "Part", V3(sw, sh, sd), cf * CF(px, py + sh / 2, pz), color, material, props) end
			q(w + 14, base, d + 16, 0, 0, 0, pal.Stone, M.Slate)
			q(w + 15, 0.5, d + 17, 0, base - 0.5, 0, pal.Stone:Lerp(WHITE, 0.35), M.Marble)
			local n = math.max(1, math.ceil(base / 0.8))
			for i = 1, n - 1 do q(w * 0.36, base / n * (n - i), 1.5, 0, 0, -d / 2 - 8.5 - i * 1.5 + 0.75, pal.Stone:Lerp(WHITE, 0.2), M.Slate) end
			q(w, 0.2, d, 0, base, 0, WOOD, M.WoodPlanks, { Name = "Dedans" })
			local door = math.clamp(w * 0.24, 9, 20)
			q(w, h, 1, 0, base, d / 2, pal.Wall, M.Plaster)
			q(door, 2.4, 1.2, 0, base + h - 2.4, -d / 2, pal.Post, M.Wood)
			for _, s in ipairs({ -1, 1 }) do
				q(1, h, d, s * w / 2, base, 0, pal.Wall, M.Plaster)
				local side = (w - door) / 2
				q(side, h, 1, s * (door + side) / 2, base, -d / 2, pal.Wall, M.Plaster)
				local bays = math.max(1, math.floor(side / 10))
				for i = 1, bays do -- claustras de façade
					local bx = s * (door / 2 + (i - 0.5) * side / bays)
					q(side / bays - 1.6, h * 0.55, 1.2, bx, base + h * 0.26, -d / 2, PAPER, M.SmoothPlastic, QUIET)
					for j = -1, 1 do q(0.3, h * 0.55, 1.5, bx + j * (side / bays - 1.6) / 3.2, base + h * 0.26, -d / 2, pal.Post, M.Wood, QUIET) end
					q(side / bays - 1.4, 0.3, 1.5, bx, base + h * 0.44, -d / 2, pal.Post, M.Wood, QUIET)
					q(side / bays - 1.4, 0.3, 1.5, bx, base + h * 0.64, -d / 2, pal.Post, M.Wood, QUIET)
				end
				q(0.6, h - 2.6, door * 0.46, s * door / 2, base, -d / 2 - door * 0.23, pal.Post, M.Wood) -- battants ouverts
				q(1.2, h * 0.5, d * 0.6, s * w / 2, base + h * 0.28, 0, PAPER, M.SmoothPlastic, QUIET)
				q(1.5, 0.3, d * 0.62, s * w / 2, base + h * 0.52, 0, pal.Post, M.Wood, QUIET)
				for _, zz in ipairs({ -1, 1 }) do q(1.6, h, 1.6, s * w / 2, base, zz * d / 2, pal.Post, M.Wood) end
				local lamp = q(1.8, 2.4, 1.8, s * (door / 2 + 2.4), base + h - 4.6, -d / 2 - 4.4, o.Lamp or Color3.fromRGB(214, 92, 50), M.Neon, QUIET)
				k.glow(lamp, o.Lamp or Color3.fromRGB(255, 190, 135), 16, 0.6)
				if w > 60 then
					for i = 0, 2 do
						cylinder(h, 1.1, cf * CF(s * w * 0.24, base + h / 2, -d * 0.28 + i * d * 0.2), pal.Post, M.Wood, m)
						q(3, 0.8, 3, s * w * 0.24, base, -d * 0.28 + i * d * 0.2, pal.Stone, M.Marble)
					end
				end
				local inner = q(1.6, 1.8, 1.6, s * w * 0.3, base + h - 4, 0, Color3.fromRGB(255, 196, 130), M.Neon, QUIET)
				k.glow(inner, Color3.fromRGB(255, 205, 155), 30, 0.6)
			end
			-- Galerie : colonnes et poutre peinte
			local span = math.max(3, math.floor(w / 13))
			for i = 0, span do
				local px = -w / 2 - 3 + i * (w + 6) / span
				if math.abs(px) > door / 2 - 1 then
					cylinder(h, 0.95, cf * CF(px, base + h / 2, -d / 2 - 5.4), pal.Post, M.Wood, m)
					cylinder(0.9, 1.5, cf * CF(px, base + 0.45, -d / 2 - 5.4), pal.Stone:Lerp(WHITE, 0.4), M.Marble, m)
				end
			end
			q(w + 9, 1.6, 1.3, 0, base + h - 2, -d / 2 - 5.4, pal.Trim, M.Wood)
			q(w + 9, 0.4, 1.5, 0, base + h - 2.4, -d / 2 - 5.4, C.Gold, M.Metal, QUIET)
			if o.Sign then
				local board = q(math.min(w * 0.36, #o.Sign * 1.7 + 5), 3.6, 0.6, 0, base + h - 0.6, -d / 2 - 8.6, pal.Post:Lerp(Color3.fromRGB(15, 12, 14), 0.6), M.Wood)
				Build.write(board, o.Sign, Enum.NormalId.Front, C.Gold)
			end
			q(w * 0.1 + 5, 0.1, d * 0.8, 0, base + 0.2, -d * 0.06, pal.Rug or RED, M.Fabric, QUIET)
			local floors = o.Floors or 1
			local fy, fw, fd, first = k.floors(cf, w, d, h, base + h, base + 0.2, o)
			if floors == 1 then q(w + 4, 0.7, d + 4, 0, base + h, 0, pal.Post, M.Wood) end
			k.roof(cf * CF(0, fy, 0), fw + 18, fd + 18, { Skirt = 0.25 })
			local keep = first and { -w / 2, first[2] + 3, first[3] - 1, first[4] + 4 } or nil
			if not o.Inside and w > 30 then
				ROOM[o.Room or kindOf(o.Sign)](cf * CF(0, base + 0.2, 0), w, d, h, keep, 1)
			end
			if o.Inside then o.Inside(cf * CF(0, base + 0.2, 0), w, d, h, keep) end
			if o.Each then o.Each(1, cf * CF(0, base + 0.2, 0), w, d) end
			return fy
		end

		-- Pagode : étages carrés de plus en plus petits
		function k.pagoda(x, y, z, size, floors, turn)
			local cf = at(x, y, z, turn)
			raw(m, "Part", V3(size + 10, 3, size + 10), cf * CF(0, 1.5, 0), pal.Stone, M.Slate)
			raw(m, "Part", V3(size + 6, 1.4, size + 6), cf * CF(0, 3.7, 0), pal.Stone:Lerp(WHITE, 0.3), M.Marble)
			local h, w = 4.4, size
			for f = 1, floors do
				local fh = 6 + size * 0.24 - f * 0.25
				raw(m, "Part", V3(w, fh, w), cf * CF(0, h + fh / 2, 0), pal.Wall, M.Plaster)
				for _, s in ipairs({ -1, 1 }) do
					for _, t in ipairs({ -1, 1 }) do raw(m, "Part", V3(1.2, fh, 1.2), cf * CF(s * w / 2, h + fh / 2, t * w / 2), pal.Post, M.Wood, { CastShadow = false }) end
					raw(m, "Part", V3(w * 0.34, fh * 0.56, w + 0.4), cf * CF(0, h + fh * 0.46, 0), s == 1 and PAPER or pal.Post, M.SmoothPlastic, QUIET)
					raw(m, "Part", V3(w + 0.4, fh * 0.56, w * 0.34), cf * CF(0, h + fh * 0.46, 0), PAPER, M.SmoothPlastic, QUIET)
				end
				h += fh + 0.8
				if f == floors then k.spire(cf * CF(0, h, 0), w + 9) else k.roof(cf * CF(0, h, 0), w + 9, w + 9, { Flat = true, Skirt = 0.3, Low = 0.42 }) end
				h += (w + 9) * 0.3 * 0.3
				w *= 0.9
			end
			return h
		end
		function k.pavilion(x, y, z, size, turn)
			local cf = at(x, y, z, turn)
			raw(m, "Part", V3(size + 3, 1.2, size + 3), cf * CF(0, 0.6, 0), pal.Stone, M.Slate)
			for _, s in ipairs({ -1, 1 }) do
				for _, t in ipairs({ -1, 1 }) do cylinder(9, 0.6, cf * CF(s * size * 0.42, 5.7, t * size * 0.42), pal.Post, M.Wood, m) end
				raw(m, "Part", V3(0.5, 0.4, size * 0.84), cf * CF(s * size * 0.42, 3.6, 0), pal.Trim, M.Wood)
			end
			k.spire(cf * CF(0, 10.6, 0), size + 6)
			cylinder(2.4, 1.5, cf * CF(0, 2.4, 0), pal.Stone:Lerp(WHITE, 0.3), M.Marble, m)
		end

		-- Murs d'enceinte, coiffés de tuiles
		function k.wall(x1, z1, x2, z2, h, y, thick)
			y, thick = y or 0, thick or 2.4
			local a, b = (F * CF(x1, y, z1)).Position, (F * CF(x2, y, z2)).Position
			local len = (b - a).Magnitude
			local cf = CFrame.lookAt((a + b) / 2, b)
			raw(m, "Part", V3(thick, h, len), cf * CF(0, h / 2, 0), pal.Wall, M.Plaster)
			raw(m, "Part", V3(thick + 0.7, 2, len + 0.2), cf * CF(0, 1, 0), pal.Stone, M.Slate)
			for _, s in ipairs({ -1, 1 }) do
				raw(m, "WedgePart", V3(len + 1, thick * 0.55, thick * 0.9), cf * CF(s * thick * 0.45, h + thick * 0.27, 0) * ANG(0, -s * HALF, 0), pal.Tile, TILE)
			end
			raw(m, "Part", V3(0.7, 0.6, len + 1), cf * CF(0, h + thick * 0.58, 0), pal.Ridge, M.Slate, { CastShadow = false })
			for i = 0, math.max(1, math.floor(len / 26)) do
				local t = i / math.max(1, math.floor(len / 26))
				raw(m, "Part", V3(thick + 0.6, h, 1.2), cf * CF(0, h / 2, (t - 0.5) * (len - 1.2)), pal.Post, M.Wood, { CastShadow = false })
			end
		end
		-- Porte monumentale : deux massifs, un passage, un étage
		function k.gate(x, y, z, turn, wide, h, text, floors)
			local cf = at(x, y, z, turn)
			local block = wide * 0.62
			for _, s in ipairs({ -1, 1 }) do
				raw(m, "Part", V3(block, h, 16), cf * CF(s * (wide + block) / 2, h / 2, 0), pal.Stone, M.Brick)
				raw(m, "Part", V3(block + 1.6, 2.6, 17.6), cf * CF(s * (wide + block) / 2, 1.3, 0), pal.Stone:Lerp(DARK, 0.3), M.Slate)
				raw(m, "Part", V3(1, h - 3, wide * 0.44), cf * CF(s * wide / 2, (h - 3) / 2, -8 - wide * 0.16) * ANG(0, s * -0.25, 0), pal.Post, M.Wood)
				local lamp = raw(m, "Part", V3(2.4, 3, 2.4), cf * CF(s * (wide / 2 + 3), h - 5, -10), Color3.fromRGB(214, 92, 50), M.Neon, QUIET)
				k.glow(lamp, Color3.fromRGB(255, 180, 125), 22, 0.7)
			end
			local full = wide + block * 2
			raw(m, "Part", V3(wide + 1, 4, 16), cf * CF(0, h - 2, 0), pal.Stone, M.Brick)
			raw(m, "Part", V3(full + 3, 1.2, 19), cf * CF(0, h + 0.6, 0), pal.Trim, M.Wood)
			local top, fw = h + 1.2, full * 0.8
			for f = 1, floors or 1 do
				k.storey(cf * CF(0, top, 0), fw, 11 - f, 9, true)
				top += 10
				if f < (floors or 1) then k.roof(cf * CF(0, top, 0), fw + 14, 24, { Flat = true, Skirt = 0.3 }) top += 1.6 fw *= 0.8 end
			end
			k.roof(cf * CF(0, top, 0), fw + 14, 24)
			k.seal(cf * CF(0, h + 5.4, -9.4), 7.4)
			local board = raw(m, "Part", V3(math.min(full * 0.7, #text * 2 + 8), 5, 0.8), cf * CF(0, h - 2, -8.6), DARK, M.Wood)
			Build.write(board, text, Enum.NormalId.Front, C.Gold)
		end
		-- Arche de bois à trois toits
		function k.arch(x, y, z, turn, wide, h, text)
			local cf = at(x, y, z, turn)
			for _, s in ipairs({ -1, 1 }) do
				for i, px in ipairs({ wide / 2, wide / 2 + wide * 0.36 }) do
					local ph = i == 1 and h or h * 0.76
					raw(m, "Part", V3(2.4, ph, 2.4), cf * CF(s * px, ph / 2, 0), pal.Post, M.Wood)
					raw(m, "Part", V3(4.4, 3.4, 6), cf * CF(s * px, 1.7, 0), pal.Stone, M.Slate)
				end
				raw(m, "Part", V3(wide * 0.36, 2.4, 1.6), cf * CF(s * wide * 0.68, h * 0.66, 0), pal.Trim, M.Wood)
				k.roof(cf * CF(s * wide * 0.68, h * 0.78, 0), wide * 0.36 + 7, 9)
			end
			raw(m, "Part", V3(wide + 2, 1.6, 2), cf * CF(0, h * 0.68, 0), pal.Trim, M.Wood)
			raw(m, "Part", V3(wide + 3, 1.8, 2.2), cf * CF(0, h * 0.94, 0), pal.Trim, M.Wood)
			k.seal(cf * CF(0, h * 0.54, 0), h * 0.22)
			local board = raw(m, "Part", V3(wide * 0.84, h * 0.17, 0.8), cf * CF(0, h * 0.81, 0), DARK, M.Wood)
			Build.write(board, text, Enum.NormalId.Front, C.Gold)
			Build.write(board, text, Enum.NormalId.Back, C.Gold)
			k.roof(cf * CF(0, h + 0.8, 0), wide + 10, 12)
		end

		-- Escalier qui monte vers +Z (turn pour changer), n marches
		function k.stairs(x, y, z, wide, n, rise, deep, turn, color)
			local cf = at(x, y, z, turn)
			color = color or pal.Stone:Lerp(WHITE, 0.15)
			local H, D = n * rise, n * deep
			raw(m, "WedgePart", V3(wide, H, D), cf * CF(0, H / 2, D / 2), pal.Stone, M.Slate)
			for i = 0, n - 1 do raw(m, "Part", V3(wide, rise, deep), cf * CF(0, (i + 0.5) * rise, (i + 0.5) * deep), i % 2 == 0 and color or color:Lerp(DARK, 0.08), M.Slate, { CastShadow = false }) end
			for _, s in ipairs({ -1, 1 }) do
				local a, b = (cf * CF(s * (wide / 2 + 1.2), 1.4, 0)).Position, (cf * CF(s * (wide / 2 + 1.2), H + 1.4, D)).Position
				raw(m, "Part", V3(2.4, 3.4, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, M.Slate)
				for i = 0, 3, n > 40 and 1 or n > 20 and 1.5 or 3 do
					local p = cf * CF(s * (wide / 2 + 1.2), H * i / 3 + 3, D * i / 3)
					raw(m, "Part", V3(2.8, 4.4, 2.8), p, color:Lerp(WHITE, 0.2), M.Marble)
					k.egg(2.6, 2.6, 2.6, p * CF(0, 3.2, 0), color:Lerp(WHITE, 0.3), M.Marble, QUIET)
				end
			end
		end
		-- Terrasse de pierre de y0 à y1
		function k.terrace(x0, x1, z0, z1, y0, y1, color, material)
			local w, d = x1 - x0, z1 - z0
			k.box(w, y1 - y0, d, (x0 + x1) / 2, y0, (z0 + z1) / 2, color or pal.Stone:Lerp(DARK, 0.18), material or M.Brick)
			k.box(w + 2, 1.4, d + 2, (x0 + x1) / 2, y1 - 1.45, (z0 + z1) / 2, pal.Stone:Lerp(WHITE, 0.25), M.Slate)
			k.box(w - 3, 0.12, d - 3, (x0 + x1) / 2, y1 - 0.1, (z0 + z1) / 2, pal.Floor or pal.Stone, M.Cobblestone)
		end
		function k.rail(x1, z1, x2, z2, y, color)
			color = color or pal.Stone:Lerp(WHITE, 0.4)
			local a, b = V3(x1, y, z1), V3(x2, y, z2)
			local len = (b - a).Magnitude
			k.beam(a + V3(0, 1.3, 0), b + V3(0, 1.3, 0), 0.5, 1.6, color, M.Marble)
			k.beam(a + V3(0, 2.6, 0), b + V3(0, 2.6, 0), 0.9, 0.5, color, M.Marble)
			local n = math.max(1, math.floor(len / 24))
			for i = 0, n do
				local p = a:Lerp(b, i / n)
				k.box(1.2, 3.6, 1.2, p.X, y, p.Z, color, M.Marble, 0, { CastShadow = false })
			end
		end

		-- Décors
		function k.lantern(x, y, z) -- lanterne de pierre
			k.box(2.4, 0.8, 2.4, x, y, z, pal.Stone, M.Slate)
			k.box(0.9, 3.4, 0.9, x, y + 0.8, z, pal.Stone, M.Slate)
			local l = k.box(1.9, 1.8, 1.9, x, y + 4.2, z, pal.Flame or Color3.fromRGB(255, 176, 100), M.Neon)
			k.glow(l, pal.Flame or Color3.fromRGB(255, 190, 135), 17, 0.6)
			k.box(3.6, 0.7, 3.6, x, y + 6, z, pal.Stone:Lerp(DARK, 0.3), M.Slate)
			k.box(1.4, 0.7, 1.4, x, y + 6.7, z, pal.Stone:Lerp(DARK, 0.3), M.Slate)
		end
		function k.brazier(x, y, z, color, size)
			size = size or 1
			k.col(3.4 * size, 0.7 * size, x, y, z, DARK, M.Metal)
			k.col(1.5 * size, 2.2 * size, x, y + 3.2 * size, z, DARK, M.Metal)
			local e = k.box(2.4 * size, 0.6, 2.4 * size, x, y + 4.6 * size, z, color or Color3.fromRGB(255, 130, 60), M.Neon, 0, QUIET)
			local f = Instance.new("Fire")
			f.Size, f.Heat = 6 * size, 10
			f.Color, f.SecondaryColor = color or Color3.fromRGB(255, 150, 70), Color3.fromRGB(120, 30, 20)
			f.Parent = e
			k.glow(e, color or Color3.fromRGB(255, 160, 95), 26 * size, 0.9)
		end
		function k.banner(x, y, z, h, text, color, turn)
			local cf = at(x, y, z, turn)
			cylinder(h, 0.4, cf * CF(0, h / 2, 0), DARK, M.Wood, m)
			raw(m, "Part", V3(5.4, 0.4, 0.4), cf * CF(2.4, h - 1, 0), DARK, M.Wood, QUIET)
			local cloth = raw(m, "Part", V3(4.4, h * 0.6, 0.25), cf * CF(2.7, h * 0.68 - 1, 0), color or pal.Flag, M.Fabric, QUIET)
			cloth:AddTag("Vent") -- l'écran du joueur le fait bouger quand il est proche
			k.Shown = true
			Build.write(cloth, text, Enum.NormalId.Front, C.Gold, k.Seal)
			Build.write(cloth, text, Enum.NormalId.Back, C.Gold, k.Seal)
			raw(m, "Part", V3(4.4, 0.6, 0.35), cf * CF(2.7, h * 0.38 - 1, 0), C.Gold, M.Fabric, QUIET)
		end
		function k.lion(x, y, z, turn, size)
			local cf = at(x, y, z, turn) -- regarde vers -Z
			local s, stone = size or 1, pal.Stone:Lerp(WHITE, 0.35)
			raw(m, "Part", V3(6 * s, 3 * s, 8 * s), cf * CF(0, 1.5 * s, 0), pal.Stone:Lerp(DARK, 0.2), M.Slate)
			k.egg(4.6 * s, 5 * s, 6 * s, cf * CF(0, 5.4 * s, 0.8 * s) * ANG(-0.5, 0, 0), stone, M.Marble)
			k.egg(4.2 * s, 4.2 * s, 4 * s, cf * CF(0, 8.7 * s, -1.6 * s), stone, M.Marble)
			for i = 0, 8 do -- crinière bouclée
				local a = math.rad(-40 + i * 32.5)
				k.egg(2.2 * s, 2.2 * s, 2.2 * s, cf * CF(math.cos(a) * 2.5 * s, 8.8 * s + math.sin(a) * 2.5 * s, -0.4 * s), stone:Lerp(DARK, 0.16), M.Marble, QUIET)
			end
			raw(m, "Part", V3(2.4 * s, 0.9 * s, 1.4 * s), cf * CF(0, 6.7 * s, -3.1 * s), stone:Lerp(DARK, 0.5), M.Marble, QUIET)
			raw(m, "Part", V3(2.2 * s, 1.6 * s, 1.6 * s), cf * CF(0, 8 * s, -3.4 * s), stone, M.Marble)
			for _, q in ipairs({ -1, 1 }) do
				raw(m, "Part", V3(1.4 * s, 4 * s, 1.5 * s), cf * CF(q * 1.4 * s, 4.6 * s, -2.4 * s), stone, M.Marble)
				raw(m, "Part", V3(1.1 * s, 0.4 * s, 0.4 * s), cf * CF(q * 0.9 * s, 9.9 * s, -3.4 * s) * ANG(0, 0, q * 0.4), stone:Lerp(DARK, 0.4), M.Marble, QUIET)
				raw(m, "Part", V3(0.5 * s, 0.5 * s, 0.3 * s), cf * CF(q * 0.8 * s, 9.2 * s, -3.4 * s), DARK, M.Marble, QUIET)
			end
		end
		-- Épée géante plantée dans le sol, lame de h de haut
		function k.sword(cf, h, steel, grip, glowing)
			local w = h * 0.075
			raw(m, "Part", V3(w, h, w * 0.26), cf * CF(0, h / 2, 0), steel, M.Metal)
			raw(m, "Part", V3(w * 0.3, h * 0.98, w * 0.36), cf * CF(0, h / 2, 0), glowing or steel:Lerp(DARK, 0.35), glowing and M.Neon or M.Metal, QUIET)
			raw(m, "Part", V3(w * 3.4, h * 0.035, w * 0.8), cf * CF(0, h, 0), C.Gold, M.Metal)
			for _, s in ipairs({ -1, 1 }) do raw(m, "Part", V3(w * 0.9, h * 0.035, w * 0.7), cf * CF(s * w * 1.9, h * 1.012, 0) * ANG(0, 0, s * 0.5), C.Gold, M.Metal) end
			raw(m, "Part", V3(w * 0.5, h * 0.2, w * 0.5), cf * CF(0, h * 1.11, 0), grip, M.Fabric)
			if h >= 16 then for i = 0, 4 do raw(m, "Part", V3(w * 0.58, h * 0.008, w * 0.58), cf * CF(0, h * (1.04 + i * 0.036), 0), C.Gold, M.Metal, QUIET) end end -- le fil d'or ne se voit que sur les grandes
			k.egg(w * 0.95, w * 0.95, w * 0.95, cf * CF(0, h * 1.23, 0), C.Gold, M.Metal, QUIET)
		end
		-- Anneau vertical fait de segments
		function k.ring(cf, radius, thick, color, material, n)
			n = n or 28
			for i = 0, n - 1 do
				local a = (i + 0.5) / n * math.pi * 2
				raw(m, "Part", V3(thick, 2 * math.pi * radius / n + thick * 0.3, thick), cf * ANG(0, 0, a) * CF(radius, 0, 0), color, material)
			end
		end

		-- Arbres : pin en nuages, prunier, érable, saule, bambous, arbre mort
		function k.tree(kind, x, y, z, s)
			s = s or 1
			local cf = at(x, y, z, rng:NextNumber(0, 360))
			local bark = DARK:Lerp(WOOD, 0.4)
			local function leaf(w, h, d, px, py, pz, color) k.egg(w * s, h * s, d * s, cf * CF(px * s, py * s, pz * s), color, M.Grass, QUIET) end
			local function trunk(h, r, tilt, px, py) return cylinder(h * s, r * s, cf * CF((px or 0) * s, (py or 0) * s, 0) * ANG(0, 0, tilt) * CF(0, h * s / 2, 0), bark, M.Wood, m) end
			if kind == "Pin" then
				local g = Color3.fromRGB(44, rng:NextInteger(84, 104), 62)
				trunk(15, 0.8, 0.12) trunk(9, 0.5, -0.5, -1.4, 9)
				leaf(13, 3.4, 11, -4.6, 16.4, 0, g) leaf(11, 3.2, 10, 3, 13, 1, g:Lerp(WHITE, 0.06)) leaf(8, 2.8, 8, -1, 20, 0, g:Lerp(WHITE, 0.1))
			elseif kind == "Prunier" or kind == "Erable" then
				local plum = kind == "Prunier"
				trunk(9, 0.9, 0.16) trunk(7, 0.55, -0.55, -1, 6) trunk(7, 0.5, 0.75, -1.2, 7)
				for i, q in ipairs({ { 9, 6, 8, -4.6, 12.6, 0 }, { 8, 5.4, 8, 3.4, 12, 1.6 }, { 9, 6, 9, -1, 15.6, -1 }, { 6, 4, 6, -6.5, 10, 3 } }) do
					leaf(q[1], q[2], q[3], q[4], q[5], q[6], plum and Color3.fromRGB(246, 150 + i * 12, 182 + i * 6) or Color3.fromRGB(196 + i * 6, 66 + i * 12, 40))
				end
			elseif kind == "Saule" then
				trunk(12, 1, 0.1)
				for i = 0, 6 do
					local a = i / 7 * math.pi * 2
					leaf(4.6, 11, 4.6, math.cos(a) * 5 - 1, 9.6, math.sin(a) * 5, Color3.fromRGB(116 + i % 3 * 8, 156, 82))
				end
				leaf(12, 5, 12, -1, 14.6, 0, Color3.fromRGB(128, 166, 88))
			elseif kind == "Bambou" then
				for i = 1, 3 do
					local a, h = i * 2.1, rng:NextNumber(20, 32)
					local px, pz = math.cos(a) * 2.2, math.sin(a) * 2.2
					cylinder(h * s, 0.36 * s, cf * CF(px * s, h * s / 2, pz * s) * ANG(math.sin(a) * 0.05, 0, -math.cos(a) * 0.06), Color3.fromRGB(92, 140 + i * 9, 66), M.SmoothPlastic, m)
					leaf(6, 9, 6, px * 1.3, h * 0.82, pz * 1.3, Color3.fromRGB(70, 122 + i * 9, 56))
				end
			else -- mort
				local gray = Color3.fromRGB(46, 38, 40)
				for _, q in ipairs({ { 13, 0.8, 0.1, 0, 0 }, { 8, 0.4, -0.8, -0.8, 7 }, { 7, 0.36, 0.95, -0.9, 9 }, { 5, 0.3, -0.35, -1.2, 11.5 } }) do trunk(q[1], q[2], q[3], q[4], q[5]).Color = gray end
			end
		end
		-- Montagnes et pitons du domaine : notés ici, dressés avec le reste du relief à la fin
		local home = F.Position - Config.Plains
		function k.mount(x, z, h, r, stuff, cap, base)
			local p0 = (F * CF(x, 0, z)).Position - Config.Plains
			for s = 0, 3 do
				local a, off = s * 2.2 + x, s == 0 and 0 or r * 0.42
				local sr = s == 0 and r * 1.08 or r * 0.66
				Relief.add({ X = p0.X + math.cos(a) * off, Z = p0.Z + math.sin(a) * off, H = s == 0 and h or h * (0.72 - s * 0.12), R = sr, Y = home.Y + (base or 0), M = stuff, Cap = cap, OX = home.X, OZ = home.Z })
			end
		end
		-- Piton rocheux à sommet plat
		function k.spike(x, z, h, r, stuff)
			local p0 = (F * CF(x, 0, z)).Position - Config.Plains
			Relief.add({ X = p0.X, Z = p0.Z, H = h, R = r * 1.5, Flat = r * 0.95, Y = home.Y, M = stuff or M.Limestone, OX = home.X, OZ = home.Z })
		end
		return k
	end
end

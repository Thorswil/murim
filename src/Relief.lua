-- Relief : hauteur du sol des Plaines. La même formule sert à dresser le terrain et à faire marcher les habitants.
do
	local P, noise, sqrt, max, min = Config.Plains, math.noise, math.sqrt, math.max, math.min
	local function smooth(a, b, x)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local CELL = 200
	local function grid() return {} end
	local function cellsOf(g, x0, z0, x1, z1, item)
		for i = math.floor(x0 / CELL), math.floor(x1 / CELL) do for j = math.floor(z0 / CELL), math.floor(z1 / CELL) do
			local k = i * 4096 + j
			g[k] = g[k] or {}
			table.insert(g[k], item)
		end end
	end
	local NONE = {}
	local function look(g, x, z) return g[math.floor(x / CELL) * 4096 + math.floor(z / CELL)] or NONE end
	-- Plateaux : tout ce qui est bâti repose sur du plat. { x, z, rayon, altitude, pente douce autour }
	local flats, flatGrid = {}, grid()
	local function flatten(x, z, r, y, soft)
		local f = { x, z, r, y, soft }
		table.insert(flats, f)
		cellsOf(flatGrid, x - r - soft, z - r - soft, x + r + soft, z + r + soft, f)
	end
	flatten(0, 0, 330, 0, 130)
	flatten(-600, 330, 165, 0, 70)
	flatten(-520, -430, 120, 0, 70)
	flatten(350, -350, 80, 12, 50)
	for _, d in ipairs(Config.Domains) do flatten(d.X, d.Z, max(d.R + 6, d.Front + 44), d.Id == "CoursDeau" and -14 or d.Y, d.Hidden and 90 or 130) end
	for _, s in ipairs(Config.Spots) do flatten(s.X, s.Z, s.R + 8, s.Y, 80) end
	for i, camp in ipairs(Config.Camps) do if camp.X > 1500 then flatten(camp.X - P.X, camp.Z, 48, camp.Y or 0, 60) end end
	local mountGrid = grid()
	for _, m in ipairs(Config.Mounts) do cellsOf(mountGrid, m.X - m.R, m.Z - m.R, m.X + m.R, m.Z + m.R, m) end
	-- Ce qui se cache est cerné de murailles : un seul col, face à Luoyang
	local walls = {}
	for _, d in ipairs(Config.Domains) do
		if d.Hidden then
			local w = { X = d.X, Z = d.Z, R = d.R, H = d.Id == "Culte" and 330 or d.Id == "Hao" and 130 or 170, Thin = d.Id == "Hao" and 0.4 or 1, Dir = Vector3.new(-d.X, 0, -d.Z).Unit }
			table.insert(walls, w)
		end
	end
	local river, riverGrid = {}, grid()
	local function segments(line, first, g, reach, id)
		for i = first, #line - 1 do
			local a, b = line[i], line[i + 1]
			local s = { a[1], a[2], b[1] - a[1], b[2] - a[2], line[1], a[3], b[3] }
			s[8], s[9] = max(1, s[3] ^ 2 + s[4] ^ 2), id
			cellsOf(g, min(a[1], b[1]) - reach, min(a[2], b[2]) - reach, max(a[1], b[1]) + reach, max(a[2], b[2]) + reach, s)
		end
	end
	for _, r in ipairs(Config.Rivers) do
		-- Le lit serpente un peu entre deux points
		local fine = { r[1], r[2] }
		for i = 3, #r - 1 do
			local a, b = r[i], r[i + 1]
			for k = 0, 5 do
				local x, z = a[1] + (b[1] - a[1]) * k / 6, a[2] + (b[2] - a[2]) * k / 6
				local w = k == 0 and 0 or 26
				table.insert(fine, { x + noise(x / 90, z / 90, 3) * w, z + noise(x / 90, z / 90, 8) * w })
			end
		end
		table.insert(fine, r[#r])
		segments(fine, 3, riverGrid, 170)
		table.insert(river, fine)
	end
	Config.RiverLines = river
	-- Distance au segment le plus proche : distance, largeur, hauteur prévue
	local function nearest(g, x, z)
		local best, wide, y = 1e9, 0, 0
		for _, s in ipairs(look(g, x, z)) do
			local t = ((x - s[1]) * s[3] + (z - s[2]) * s[4]) / s[8]
			t = t < 0 and 0 or t > 1 and 1 or t
			local dx, dz = x - s[1] - s[3] * t, z - s[2] - s[4] * t
			local d = dx * dx + dz * dz
			if d < best then best, wide, y = d, s[5], s[6] and s[6] + (s[7] - s[6]) * t or 0 end
		end
		return sqrt(best), wide, y
	end
	-- Le chemin le plus proche. Là où deux chemins se frôlent, leurs hauteurs se fondent l'une dans l'autre.
	local function pathAt(g, x, z)
		local seen, best, wide = {}, 1e9, 0
		for _, s in ipairs(look(g, x, z)) do
			local t = ((x - s[1]) * s[3] + (z - s[2]) * s[4]) / s[8]
			t = t < 0 and 0 or t > 1 and 1 or t
			local dx, dz = x - s[1] - s[3] * t, z - s[2] - s[4] * t
			local d = dx * dx + dz * dz
			local r = seen[s[9]]
			if not r then
				seen[s[9]] = { d, s[6] + (s[7] - s[6]) * t }
			elseif d < r[1] then
				r[1], r[2] = d, s[6] + (s[7] - s[6]) * t
			end
			if d < best then best, wide = d, s[5] end
		end
		local sum, all = 0, 0
		for _, r in pairs(seen) do
			local w = 1 / (r[1] + 6) ^ 2
			sum, all = sum + r[2] * w, all + w
		end
		return sqrt(best), wide, all > 0 and sum / all or 0
	end
	local function coast(x, z)
		local wob = noise(x / 260, z / 260, 5) * 150 + noise(x / 90, z / 90, 6) * 40
		return min(2330 - x + wob, 2960 + max(0, -x) * 0.62 - max(0, x - 1300) * 0.3 - z + wob)
	end
	-- Terre nue, avant les chemins et les fleuves
	local function wild(x, z)
		local west = smooth(-1150, -2700, x)
		local h = 10 + 95 * west * (1 - 0.5 * smooth(-900, -1500, z)) + noise(x / 430, z / 430, 1) * 30 + noise(x / 150, z / 150, 2) * 11
		local wx, wz = x + noise(x / 170, z / 170, 20) * 130, z + noise(x / 170, z / 170, 21) * 130
		local ridge = 1 - math.abs(noise(wx / 560, wz / 560, 9)) * 3.1 - max(0, noise(x / 330, z / 330, 22)) * 0.8
		if ridge > 0.45 then
			local k = (ridge - 0.45) / 0.55
			local amp = 60 + 130 * west + 70 * smooth(1500, 2600, z) * smooth(500, -200, x) + 60 * smooth(-1300, -2100, z)
			h += k * k * amp * (1 + 0.75 * noise(x / 74, z / 74, 4) + 0.3 * noise(x / 27, z / 27, 23))
		end
		for _, m in ipairs(look(mountGrid, x, z)) do
			local d = sqrt((x - m.X) ^ 2 + (z - m.Z) ^ 2) / m.R
			if d < 1 then
				local crag = 1 + 0.34 * noise(x / 62, z / 62, m.H) + 0.14 * noise(x / 24, z / 24, m.R)
				h += m.H * (1 - d) ^ 1.35 * crag * (1 - smooth(0.8, 1, d) * 0.6)
			end
		end
		for _, w in ipairs(walls) do
			local dx, dz = x - w.X, z - w.Z
			local d = sqrt(dx * dx + dz * dz)
			local thin = w.Thin -- le vallon des Hao n'a qu'une mince couronne de collines
			if d > w.R - 30 and d < w.R + 330 * thin then
				local ring = smooth(w.R - 10, w.R + 110 * thin, d) * (1 - smooth(w.R + 170 * thin, w.R + 330 * thin, d))
				local along = dx * w.Dir.X + dz * w.Dir.Z
				local off = math.abs(dx * w.Dir.Z - dz * w.Dir.X + noise(d / 60, w.R) * 34)
				local pass = along > 0 and 1 - smooth(20, 74, off) or 0
				h += ring * (1 - pass) * w.H * (1 + 0.42 * noise(x / 66, z / 66, 11) + 0.16 * noise(x / 25, z / 25, 12))
			end
		end
		if h < 9 then h = 9 - (9 - h) * 0.22 end
		-- Bord du monde à l'ouest et au nord : de la haute montagne
		local edge = max(smooth(-2900, -3130, x), smooth(-2960, -3140, z) * smooth(-900, -1200, x), smooth(-2960, -3140, z) * smooth(700, 1000, x))
		h += edge * 230 * (1 + 0.4 * noise(x / 70, z / 70, 13))
		-- La mer du Nord est prise dans la glace
		local jag = noise(x / 110, z / 110, 24) * 130 + noise(x / 34, z / 34, 25) * 30
		local ice = smooth(-2290, -2400, z + jag) * smooth(-1010, -860, x + jag) * smooth(660, 500, x + jag)
		h = h * (1 - ice)
		local shore = coast(x, z)
		if shore < 160 then
			local k = smooth(-110, 160, shore)
			h = -34 + (max(h, 5) + 34) * k
		end
		for _, l in ipairs(Config.Lakes) do
			local d = sqrt((x - l.X) ^ 2 + (z - l.Z) ^ 2) + noise(x / 60, z / 60, l.R) * 26
			if d < l.R + 120 then h = -14 + (max(h, 2) + 14) * smooth(l.R - 40, l.R + 120, d) end
		end
		return h, ice
	end
	local function plateau(x, z, h)
		for _, f in ipairs(look(flatGrid, x, z)) do
			local dx, dz = x - f[1], z - f[2]
			local d2 = dx * dx + dz * dz
			local far = f[3] + f[5]
			if d2 < far * far then h += (f[4] - h) * (1 - smooth(f[3], far, sqrt(d2))) end
		end
		return h
	end
	local function carve(x, z, h)
		local d, wide = nearest(riverGrid, x, z)
		if d < 165 then
			local bed = smooth(wide * 0.45, wide * 0.5 + 125, d)
			local low = -15 + 17.5 * smooth(wide * 0.3, wide * 0.62, d)
			h = min(h, low + max(0, h - low) * bed ^ 1.2)
		end
		return h
	end
	-- Chemins : on les découpe, on lisse leur pente ; ils enjambent l'eau
	local roadGrid = grid()
	Config.Paths, Config.Bridges = {}, {}
	for _, road in ipairs(Config.Roads) do
		if road[2][1] > 1500 then
			local pts = {}
			for i = 2, #road - 1 do
				local a, b = road[i], road[i + 1]
				local len = sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
				local n = max(1, math.floor(len / 14 + 0.5))
				for k = i == 2 and 0 or 1, n do
					local f = k / n
					table.insert(pts, { a[1] - P.X + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f })
				end
			end
			for i, p in ipairs(pts) do
				local h = carve(p[1], p[2], plateau(p[1], p[2], (wild(p[1], p[2]))))
				p[3] = max(h, 3)
				p.Lock = i == 1 or i == #pts
				-- À un carrefour, la même hauteur que le chemin déjà tracé
				local d, _, y = pathAt(roadGrid, p[1], p[2])
				if d < 3 then p[3], p.Lock = y, true end
				-- Sur un plateau, le chemin est à plat
				for _, f in ipairs(look(flatGrid, p[1], p[2])) do
					if f[4] >= 0 and (p[1] - f[1]) ^ 2 + (p[2] - f[2]) ^ 2 < f[3] ^ 2 then p[3], p.Lock = f[4], true end
				end
			end
			for _ = 1, 260 do
				for i = 2, #pts - 1 do if not pts[i].Lock then pts[i][3] = pts[i][3] * 0.4 + (pts[i - 1][3] + pts[i + 1][3]) * 0.3 end end
			end
			-- Là où le fleuve a creusé sous le chemin, il faut un pont
			for _, p in ipairs(pts) do p.Wet = p[3] - carve(p[1], p[2], p[3]) > 0.7 end
			local line = { road[1] }
			for _, p in ipairs(pts) do table.insert(line, p) end
			segments(line, 2, roadGrid, 110, #Config.Paths + 1)
			table.insert(Config.Paths, line)
			for i = 1, #pts - 1 do if pts[i].Wet or pts[i + 1].Wet then table.insert(Config.Bridges, { A = pts[i], B = pts[i + 1], W = road[1] }) end end
		end
	end
	-- Hauteur du sol à (x, z) depuis Luoyang ; matière : "Route", "Glace" ou rien
	function Config.Height(x, z)
		local h, ice = wild(x, z)
		h = plateau(x, z, h)
		local d, wide, y = pathAt(roadGrid, x, z)
		if d < 105 then h = y + (h - y) * smooth(wide * 0.5 + 3, 105, d) end
		h = carve(x, z, h)
		if ice > 0.6 and h < 3 then return 0, "Glace" end
		return h, d < wide * 0.5 and "Route" or nil, d
	end
	-- Là où l'on pose le pied : le chemin passe sur les ponts
	function Config.Ground(X, Z)
		if X < 1000 then return 0.2 end
		local x, z = X - P.X, Z
		local d, wide, y = pathAt(roadGrid, x, z)
		local h = Config.Height(x, z)
		if d < wide * 0.5 and h < y - 0.6 then return y + 0.3 end
		return h
	end
	-- Ce que les monts d'un domaine n'ont pas le droit de recouvrir : les autres plateaux et les chemins
	function Config.Shield(x, z, ox, oz)
		local k = 1 - smooth(8, 70, (nearest(roadGrid, x, z)))
		for _, f in ipairs(look(flatGrid, x, z)) do
			if (f[1] - ox) ^ 2 + (f[2] - oz) ^ 2 > 400 then k = max(k, 1 - smooth(f[3], f[3] + 50, sqrt((x - f[1]) ^ 2 + (z - f[2]) ^ 2))) end
		end
		return k
	end
	function Config.PathDistance(x, z) return (nearest(roadGrid, x, z)) end
	function Config.InPlains(X, Z)
		local x, z, b = X - P.X, Z, Config.Bounds
		return X > 1010 and x > b.X0 + 160 and x < b.X1 and z > b.Z0 + 160 and z < b.Z1
	end
end

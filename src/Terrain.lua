------------------------------------------------------------------
-- Le relief : montagnes, vallées, fleuves et mers, dressés d'un bloc une fois tout le reste posé
------------------------------------------------------------------
do
	local terrain, P, B, W = Workspace.Terrain, Config.Plains, Config.Bounds, Config.WaterY
	local noise = math.noise
	pcall(function()
		local rgb = Color3.fromRGB
		for stuff, color in pairs({ [M.Grass] = rgb(104, 128, 72), [M.LeafyGrass] = rgb(84, 112, 62), [M.Ground] = rgb(150, 126, 96), [M.Sand] = rgb(214, 186, 134), [M.Sandstone] = rgb(168, 104, 74), [M.Rock] = rgb(122, 116, 110), [M.Basalt] = rgb(58, 50, 54), [M.Mud] = rgb(92, 74, 62), [M.Limestone] = rgb(172, 166, 152), [M.Glacier] = rgb(214, 232, 244), [M.Slate] = rgb(92, 94, 102) }) do terrain:SetMaterialColor(stuff, color) end
		terrain.WaterColor, terrain.WaterTransparency, terrain.WaterWaveSize, terrain.WaterReflectance = rgb(48, 112, 128), 0.45, 0.12, 0.4
	end)
	-- L'herbe animée reste rase, partout où il en reste
	pcall(function() (terrain :: any).GrassLength = 0.15 end)
	local place = {}
	for _, d in ipairs(Config.Domains) do place[d.Id] = d end
	local function near(id, x, z, r) local d = place[id] r *= 1 + 0.3 * noise(x / 210, z / 210, r) + 0.12 * noise(x / 50, z / 50, r) return (x - d.X) ^ 2 + (z - d.Z) ^ 2 < r * r end
	-- Matière du sol nu selon la région, la pente et l'altitude
	function Relief.stuff(x, z, h, slope)
		local n = noise(x / 90, z / 90, 40) + noise(x / 23, z / 23, 41) * 0.5
		if near("Culte", x, z, 860) then return slope > 0.8 and M.Basalt or n > 0.15 and M.Mud or M.Basalt end
		if near("Sang", x, z, 620) then return slope > 0.9 and M.Basalt or M.Sandstone end
		if near("HallMort", x, z, 540) then return slope > 0.8 and M.Slate or n > 0 and M.Mud or M.LeafyGrass end
		if h < 1.8 and x * x + z * z > 270000 and (x + 600) ^ 2 + (z - 330) ^ 2 > 70000 and (x + 520) ^ 2 + (z + 430) ^ 2 > 50000 and (x - 330) ^ 2 + (z - 690) ^ 2 > 45000 then return M.Sand end
		local snow = 205 + n * 40 - (z < -1900 and math.min(200, (-1900 - z) * 0.4) or 0) + (z > 900 and x > -2200 and 120 or 0)
		if (h > snow or near("Kunlun", x, z, 520)) and slope < 1.5 then return M.Snow end
		if x < -1700 and z < -1130 and z > -2200 then return slope > 1 and M.Sandstone or M.Sand end
		if slope > 0.95 + n * 0.2 then return near("Kongtong", x, z, 620) and M.Sandstone or M.Rock end
		if x < -2250 and h > 110 then return n > 0.1 and M.Ground or M.Grass end
		if z > 2250 or n > 0.42 then return M.LeafyGrass end
		return M.Grass
	end
	-- Ponts : partout où un chemin passe au-dessus de l'eau
	do
		local k = Kit.new("Ponts", CFrame.new(P.X, 0, 0), { Post = DARK })
		for i, b in ipairs(Config.Bridges) do
			local a, c = Vector3.new(b.A[1], b.A[3], b.A[2]), Vector3.new(b.B[1], b.B[3], b.B[2])
			local len = (c - a).Magnitude
			local cf = CFrame.lookAt((a + c) / 2, c) + Vector3.new(P.X, 0, 0)
			k.put(b.W + 1, 0.8, len + 0.7, cf * CFrame.new(0, -0.1, 0), WOOD, M.WoodPlanks)
			for _, s in ipairs({ -1, 1 }) do
				k.put(0.5, 0.5, len + 0.4, cf * CFrame.new(s * (b.W / 2 + 0.2), 3, 0), RED, M.Wood)
				k.put(0.35, 0.35, len, cf * CFrame.new(s * (b.W / 2 + 0.2), 1.7, 0), RED, M.Wood, k.Quiet)
				k.put(0.7, 3.6, 0.7, cf * CFrame.new(s * (b.W / 2 + 0.2), 1.7, len / 2), RED, M.Wood)
				if i % 2 == 0 then cylinder(24, 1.1, cf * CFrame.new(s * (b.W / 2 - 1), -12.4, 0), STONE, M.Slate, k.Model) end
			end
		end
	end
	-- Ce qui est bâti : sous un sol, une marche ou un mur, la terre n'a plus d'herbe et passe un peu plus bas.
	-- Une case fait 4 studs ; on y note le bas et le haut des pièces posées, et si la pièce couvre toute la case.
	local cover = {}
	local function key(i, j) return i * 8192 + j end
	function Relief.lay(p)
		if p.CanCollide == false or p.Name == "Oeuf" or p == arena:FindFirstChild("Sol") then return end
		local cf, size, axes = p.CFrame, p.Size, nil
		local X, Y, Z = cf.RightVector, cf.UpVector, cf.LookVector
		local round = false
		if math.abs(Y.Y) > 0.96 then axes = { X, size.X / 2, Z, size.Z / 2, size.Y / 2 }
		elseif math.abs(X.Y) > 0.96 then axes = { Y, size.Y / 2, Z, size.Z / 2, size.X / 2 } round = p:IsA("Part") and p.Shape == Enum.PartType.Cylinder
		elseif math.abs(Z.Y) > 0.96 then axes = { X, size.X / 2, Y, size.Y / 2, size.Z / 2 }
		else return end
		local a, ha, b, hb, up = axes[1], axes[2], axes[3], axes[4], axes[5]
		if math.max(ha, hb) < 1.4 then return end
		local pos = cf.Position
		local low, top = pos.Y - up, pos.Y + up
		local rx, rz = math.abs(a.X) * ha + math.abs(b.X) * hb + 2, math.abs(a.Z) * ha + math.abs(b.Z) * hb + 2
		local cx, cz = pos.X - P.X, pos.Z
		for i = math.floor((cx - rx) / 4), math.floor((cx + rx) / 4) do
			local dx = i * 4 + 2 - cx
			for j = math.floor((cz - rz) / 4), math.floor((cz + rz) / 4) do
				local dz = j * 4 + 2 - cz
				local u, v = math.abs(dx * a.X + dz * a.Z), math.abs(dx * b.X + dz * b.Z)
				local touch, full
				if round then
					local r = math.sqrt(dx * dx + dz * dz)
					touch, full = r < ha + 2.4, r < ha - 2.9
				else
					touch, full = u < ha + 2 and v < hb + 2, u < ha - 2.7 and v < hb - 2.7
				end
				if touch then
					local at = key(i, j)
					local list = cover[at]
					if not list then list = {} cover[at] = list end
					table.insert(list, low) table.insert(list, top) table.insert(list, full)
				end
			end
		end
	end
	for _, p in ipairs(arena:GetDescendants()) do if p:IsA("BasePart") and p.Position.X > 1012 then Relief.lay(p) end end
	-- Touché : une pièce part d'ici ou passe à ras. Plein : hauteur du sol bâti le plus bas qui couvre toute la case.
	function Relief.built(i, j, h)
		local list = cover[key(i, j)]
		if not list then return false, nil end
		local hit, floor = false, nil
		for n = 1, #list, 3 do
			local low, top = list[n], list[n + 1]
			if low < h + 2.2 and top > h - 0.4 then
				hit = true
				if list[n + 2] and low < h + 0.6 then floor = math.min(floor or 1e9, top) end
			end
		end
		return hit, floor
	end
	local AIR, WATER = M.Air, M.Water
	local N = 32
	-- Roblox dessine la surface solide (pas l'eau) une demi-case au-dessus de ce qu'on écrit : sans ce décalage, tout le relief est 2 studs trop haut
	local LIFT = 2
	local function chunk(x0, z0)
		-- Une colonne tous les 4 studs, avec une marge d'une colonne pour les pentes et les falaises
		local H, S, low, high = {}, {}, 1e9, -1e9
		for i = 0, N + 1 do
			local hs, ss, x = {}, {}, x0 + (i - 0.5) * 4
			for j = 0, N + 1 do
				local z = z0 + (j - 0.5) * 4
				local h, stuff = Relief.at(x, z)
				if x * x + z * z < 105600 then h = 0 end
				if x + P.X < 1012 then h = -40 end
				hs[j], ss[j] = h, stuff or false
				low, high = math.min(low, h), math.max(high, h)
			end
			H[i], S[i] = hs, ss
		end
		-- Sols bâtis : 1 sous une pièce, 2 juste à côté ; l'intérieur des dalles s'enfonce
		local ci, cj = x0 / 4 - 1, z0 / 4 - 1
		local T, L = {}, {}
		for i = 0, N + 1 do
			local ts, ls = {}, {}
			for j = 0, N + 1 do ts[j], ls[j] = Relief.built(ci + i, cj + j, H[i][j]) ts[j] = ts[j] or S[i][j] == "Route" end
			T[i], L[i] = ts, ls
		end
		if high < -30 and x0 + P.X < 1012 then return end
		local y0 = math.floor((low - 9) / 4) * 4
		local y1 = math.max(math.ceil(high / 4) * 4, low < W and 0 or -1e9)
		local ny = (y1 - y0) / 4
		local mats, occ = table.create(N), table.create(N)
		for i = 1, N do
			local mi, oi = table.create(ny), table.create(ny)
			for y = 1, ny do mi[y], oi[y] = table.create(N, AIR), table.create(N, 0) end
			local x = x0 + (i - 0.5) * 4
			for j = 1, N do
				local h, z = H[i][j], z0 + (j - 0.5) * 4
				local slope = math.max(math.abs(H[i + 1][j] - H[i - 1][j]), math.abs(H[i][j + 1] - H[i][j - 1])) / 8
				local stuff = S[i][j]
				if stuff == "Route" then stuff = M.Ground elseif stuff == "Glace" then stuff = M.Glacier elseif not stuff then stuff = Relief.stuff(x, z, h, slope) end
				if stuff == M.Grass or stuff == M.LeafyGrass then
					local side = false
					for a = i - 1, i + 1 do for b = j - 1, j + 1 do side = side or T[a][b] end end
					if T[i][j] then stuff = M.Ground elseif side then stuff = M.LeafyGrass end
				end
				local sink = L[i][j]
				if sink then
					for a = i - 1, i + 1 do for b = j - 1, j + 1 do if not L[a][b] then sink = nil break end end if not sink then break end end
					if sink then h = math.min(h, sink - 1.2) end
				end
				local full = (h - LIFT - y0) / 4
				local top = math.floor(full)
				for y = 1, top do mi[y][j], oi[y][j] = stuff, 1 end
				local rest = full - top
				if rest > 0.02 and top < ny then mi[top + 1][j], oi[top + 1][j] = stuff, rest top += 1 end
				if h < W then
					for y = top + 1, ny do
						local under = (W - (y0 + (y - 1) * 4)) / 4
						if under > 0 then mi[y][j], oi[y][j] = WATER, math.min(1, under) end
					end
				end
			end
			mats[i], occ[i] = mi, oi
		end
		local X = x0 + P.X
		terrain:WriteVoxels(Region3.new(Vector3.new(X, y0, z0), Vector3.new(X + N * 4, y1, z0 + N * 4)), 4, mats, occ)
	end
	Relief.chunk = chunk
	if not Relief.Skip then
		local step, clock, said = N * 4, os.clock(), 0
		local X0, Z0 = math.floor(B.X0 / step) * step, math.floor(B.Z0 / step) * step
		for x = X0, B.X1, step do
			for z = Z0, B.Z1, step do
				chunk(x, z)
				if os.clock() - clock > 0.4 then
					task.wait()
					clock = os.clock()
				end
			end
			local done = math.floor((x - X0) / (B.X1 - X0) * 10)
			if done > said then said = done print("Relief du murim : " .. done * 10 .. " %") end
		end
	end
end

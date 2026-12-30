-- Brouillard de guerre : une grille posée sur le monde, à l'est de la Porte. Une case parcourue se sauve sur un bit, six cases par lettre.
Config.Fog = { Step = 130, Sight = 200, High = 220 } -- rayon vu à pied ; en plus, au maximum, depuis les airs
do
	local F, B = Config.Fog, Config.Bounds
	F.Cols, F.Rows = math.ceil((B.X1 - B.X0) / F.Step), math.ceil((B.Z1 - B.Z0) / F.Step)
	F.Count = F.Cols * F.Rows
	F.Chars = math.ceil(F.Count / 6)
	-- Case d'un point du monde ; nil hors des Plaines
	function F.Cell(X, Z)
		local i, j = math.floor((X - Config.Plains.X - B.X0) / F.Step), math.floor((Z - B.Z0) / F.Step)
		if i < 0 or j < 0 or i >= F.Cols or j >= F.Rows then return nil end
		return j * F.Cols + i + 1
	end
	function F.Middle(cell)
		local i, j = (cell - 1) % F.Cols, (cell - 1) // F.Cols
		return Config.Plains.X + B.X0 + (i + 0.5) * F.Step, B.Z0 + (j + 0.5) * F.Step
	end
	-- Les cases dont le milieu tombe dans le rayon, et toujours celle où l'on est
	function F.Around(X, Z, reach)
		local out, here = {}, F.Cell(X, Z)
		if not here then return out end
		local n = math.ceil(reach / F.Step)
		local i0, j0 = (here - 1) % F.Cols, (here - 1) // F.Cols
		for j = math.max(0, j0 - n), math.min(F.Rows - 1, j0 + n) do
			for i = math.max(0, i0 - n), math.min(F.Cols - 1, i0 + n) do
				local cell = j * F.Cols + i + 1
				local x, z = F.Middle(cell)
				if cell == here or (x - X) ^ 2 + (z - Z) ^ 2 <= reach * reach then table.insert(out, cell) end
			end
		end
		return out
	end
	function F.Pack(seen)
		local out = table.create(F.Chars)
		for c = 1, F.Chars do
			local v = 0
			for b = 0, 5 do if seen[(c - 1) * 6 + b + 1] then v += 2 ^ b end end
			out[c] = string.char(48 + v)
		end
		return table.concat(out)
	end
	function F.Unpack(text)
		local seen = {}
		if type(text) ~= "string" or #text ~= F.Chars then return seen end
		for c = 1, F.Chars do
			local v = string.byte(text, c) - 48
			if v < 0 or v > 63 then return {} end
			for b = 0, 5 do
				local cell = (c - 1) * 6 + b + 1
				if cell <= F.Count and math.floor(v / 2 ^ b) % 2 == 1 then seen[cell] = true end
			end
		end
		return seen
	end
end

-- Ce que l'on subit : seul celui qui le subit le voit
Config.Ailments = {
	Poison = { Name = "Poison", Glyph = "毒", Color = Color3.fromRGB(120, 190, 80) },
	Brulure = { Name = "Brûlure", Glyph = "火", Color = Color3.fromRGB(240, 120, 60) },
	Gel = { Name = "Gel", Glyph = "冰", Color = Color3.fromRGB(150, 215, 240) },
	Ralenti = { Name = "Ralenti", Glyph = "慢", Color = Color3.fromRGB(190, 180, 170) },
}
Config.AilmentOrder = { "Poison", "Brulure", "Gel", "Ralenti" }

-- Escouade : à combien, le temps de répondre, et le délai avant que d'anciens alliés puissent se blesser
Config.Band = { Max = 4, Ask = 45, Truce = 10 }
Config.PlainRobe = "Voyage" -- ce que l'on montre quand on cache l'uniforme de sa maison
Config.QuickTechs = 4 -- techniques lancées d'un seul appui : les places 1 à 4

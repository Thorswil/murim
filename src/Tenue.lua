--!nocheck
-- Serveur : arme en main, tenue, armure, ceinture et blason du joueur.
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
return function(S)
	local Config, alive, folder, now, profiles, town = S.Config, S.alive, S.folder, S.now, S.profiles, S.town
	local Cultivation = S.Cultivation

	------------------------------------------------------------------
	-- Arme tenue en main
	------------------------------------------------------------------
	local function giveWeapon(e, weaponId)
		local old = e.model:FindFirstChild("ArmeMurim")
		if old then old:Destroy() end
		local hand = e.model:FindFirstChild("RightHand") or e.model:FindFirstChild("Right Arm")
		local held = e.player and profiles[e.player] and town.blade(profiles[e.player], weaponId)
		-- Le style de geste : une lame large ou courbe se manie comme un sabre
		local mine = e.player and profiles[e.player]
		local house = mine and (mine.faction and mine.faction.Id or Config.BirthHouse(mine.birth))
		local sabre, staff = e.sabre or house and Config.SabreHouses[house], e.staff or house and Config.StaffHouses[house]
		e.model:SetAttribute("Geste", weaponId == "Epee" and (sabre and not held or held and (held.Shape == 2 or held.Shape == 4)) and "Sabre" or weaponId)
		if not hand or weaponId == "Poing" or e.own then return end -- e.own : il tient déjà l'objet de sa maison
		-- Où va chaque pièce : dans la main, au fourreau contre la hanche, ou en travers du dos
		local owner = e.player and profiles[e.player]
		local own = owner and town.blade(owner, weaponId)
		local back = e.model:FindFirstChild("UpperTorso") or e.model:FindFirstChild("Torso")
		local hips = e.model:FindFirstChild("LowerTorso") or back
		local base, hip = CFrame.new(0, -0.15, 0), nil
		if back then hip = CFrame.new(-back.Size.X / 2 - 0.2, hips == back and -back.Size.Y * 0.4 or 0.1, -0.75) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-24), 0, 0) end
		local away = e.sheathed and weaponId ~= "Marteau" and back ~= nil
		if away and own then
			hand, base = hips, hip
		elseif away then
			hand, base = back, CFrame.new(0, 0, back.Size.Z / 2 + 0.36) * CFrame.Angles(0, 0, math.rad(weaponId == "Lance" and 145 or -35)) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.new(0, 0, weaponId == "Lance" and 1.7 or 1.9)
		end
		local m = Instance.new("Model")
		m.Name = "ArmeMurim"
		local function piece(size, offset, color, material, shape)
			local q = Instance.new(shape == "WedgePart" and shape or "Part")
			if shape == "Ball" then q.Shape = Enum.PartType.Ball elseif shape == "Cylinder" then q.Shape = Enum.PartType.Cylinder end
			q.Size, q.Color, q.Material = size, color, material
			q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
			q.CFrame = hand.CFrame * base * offset
			q.Parent = m
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = hand, q, q
			return q
		end
		local M = Enum.Material
		local steel, wood, gold = Color3.fromRGB(206, 214, 224), Color3.fromRGB(62, 32, 26), Color3.fromRGB(196, 150, 62)
		local dark = Color3.fromRGB(34, 28, 32)
		local function roll(z) return CFrame.new(0, 0, z) * CFrame.Angles(0, math.rad(90), 0) end
		-- Une pointe : deux biseaux qui se rejoignent, ou un seul pour un sabre
		local function tip(width, height, long, at, color, single)
			if single then return piece(Vector3.new(width, height, long), at * CFrame.new(0, 0, -long / 2), color, M.Metal, "WedgePart") end
			piece(Vector3.new(width, height / 2, long), at * CFrame.new(0, height / 4, -long / 2), color, M.Metal, "WedgePart")
			piece(Vector3.new(width, height / 2, long), at * CFrame.new(0, -height / 4, -long / 2) * CFrame.Angles(0, 0, math.pi), color, M.Metal, "WedgePart")
		end
		-- Poignée lacée, pommeau et gland de soie
		local function handle(cloth, metal, long)
			piece(Vector3.new(0.2, 0.27, long), CFrame.new(0, 0, 0.05), dark, M.Wood)
			for k = 0, 4 do piece(Vector3.new(0.23, 0.3, 0.07), CFrame.new(0, 0, 0.05 - long / 2 + (k + 0.5) * long / 5) * CFrame.Angles(math.rad(k % 2 == 0 and 14 or -14), 0, 0), cloth, M.Fabric) end
			piece(Vector3.new(0.27, 0.36, 0.14), CFrame.new(0, 0, 0.05 + long / 2), metal, M.Metal)
			piece(Vector3.new(0.26, 0.26, 0.26), CFrame.new(0, 0, 0.2 + long / 2), metal, M.Metal, "Ball")
			piece(Vector3.new(0.04, 0.42, 0.04), CFrame.new(0, -0.26, 0.24 + long / 2), cloth, M.Fabric)
			piece(Vector3.new(0.13, 0.12, 0.13), CFrame.new(0, -0.5, 0.24 + long / 2), metal, M.Metal, "Ball")
			piece(Vector3.new(0.11, 0.5, 0.11), CFrame.new(0, -0.8, 0.24 + long / 2), cloth, M.Fabric)
		end
		-- Lame droite à deux tranchants : trois tronçons qui s'affinent, arête centrale, pointe
		local function straight(width, height, long, color, ridge)
			local z = -0.62
			for k = 0, 2 do
				local h = height * (1 - k * 0.1)
				piece(Vector3.new(width, h, long / 3 + 0.01), CFrame.new(0, 0, z - long / 6), color, M.Metal)
				z -= long / 3
			end
			tip(width, height * 0.8, height * 1.7, CFrame.new(0, 0, z), color)
			piece(Vector3.new(width + 0.035, height * 0.13, long * 0.97), CFrame.new(0, 0, -0.62 - long / 2), ridge, M.Metal)
		end
		-- Lame courbe : le dos se relève peu à peu, le tranchant reste clair
		local function curved(width, h0, h1, long, bend, color, edge)
			local at, n = CFrame.new(0, 0, -0.6), 8
			for k = 0, n - 1 do
				local h = h0 + (h1 - h0) * k / (n - 1)
				at *= CFrame.Angles(math.rad(bend / n), 0, 0)
				piece(Vector3.new(width, h, long / n + 0.05), at * CFrame.new(0, 0, -long / n / 2), color, M.Metal)
				piece(Vector3.new(width * 0.55, h * 0.24, long / n + 0.05), at * CFrame.new(0, -h * 0.55, -long / n / 2), edge, M.Metal)
				at *= CFrame.new(0, 0, -long / n)
			end
			tip(width, h1, h1 * 1.5, at * CFrame.Angles(0, 0, math.pi), color, true)
		end
		if weaponId == "Epee" then
			local p = e.player and profiles[e.player]
			local blade = p and town.blade(p, weaponId)
			if blade then
				local metal, cloth = Config.Metals[blade.Metal].Color, Config.Colors[blade.Color].Color
				local light = metal:Lerp(Color3.new(1, 1, 1), 0.45)
				local fit = blade.Quality >= 65 and gold or Color3.fromRGB(112, 104, 104)
				handle(cloth, fit, blade.Shape == 2 and 1.25 or 1.05)
				if blade.Shape == 1 then -- jian : garde en ailes
					piece(Vector3.new(0.24, 0.46, 0.2), CFrame.new(0, 0, -0.55), fit, M.Metal)
					for _, s in ipairs({ -1, 1 }) do piece(Vector3.new(0.2, 0.3, 0.18), CFrame.new(0, s * 0.34, -0.62) * CFrame.Angles(math.rad(s * 28), 0, 0), fit, M.Metal) end
					if not away then -- lame large et franche, gouttière sombre au milieu
						straight(0.085, 0.5, 3.1, metal, light)
						piece(Vector3.new(0.13, 0.14, 2.2), CFrame.new(0, 0, -1.8), metal:Lerp(Color3.new(0, 0, 0), 0.4), M.Metal)
					end
				elseif blade.Shape == 2 then -- grand sabre qui s'élargit
					piece(Vector3.new(0.12, 0.72, 0.72), roll(-0.56), fit, M.Metal, "Cylinder")
					if not away then curved(0.11, 0.4, 0.68, 3.3, 9, metal, light) end
				elseif blade.Shape == 3 then -- rapière du murim : longue et mince
					piece(Vector3.new(0.18, 0.34, 0.12), CFrame.new(0, 0, -0.54), fit, M.Metal)
					piece(Vector3.new(0.14, 0.14, 0.34), CFrame.new(0, 0, -0.66), fit, M.Metal)
					-- Garde ronde en fleur, aiguille d'acier
					piece(Vector3.new(0.07, 0.5, 0.5), roll(-0.6), fit, M.Metal, "Cylinder")
					for k = 0, 4 do piece(Vector3.new(0.17, 0.17, 0.1), CFrame.new(0, 0, -0.62) * CFrame.Angles(0, 0, math.rad(k * 72)) * CFrame.new(0, 0.27, 0), fit, M.Metal, "Ball") end
					if not away then straight(0.05, 0.13, 4.5, metal:Lerp(Color3.new(1, 1, 1), 0.2), light) end
				else -- sabre courbe
					piece(Vector3.new(0.1, 0.56, 0.56), roll(-0.55), fit, M.Metal, "Cylinder")
					if not away then curved(0.085, 0.32, 0.26, 3.7, 26, metal, light) end
				end
				-- Une belle lame garde un reflet de couleur près de la garde
				if blade.Quality >= 82 and not away then piece(Vector3.new(0.13, 0.05, 1.1), CFrame.new(0, 0, -1.25), cloth, M.Neon) end
				-- Son nom : une petite gravure contre la garde, lisible de près seulement
				local plate = not away and piece(Vector3.new(0.14, 0.13, 0.95), CFrame.new(0, blade.Shape == 3 and 0 or 0.08, -1.2), metal, M.Metal)
				if plate then plate.Transparency, plate.Name = 1, "Gravure" end
				for _, face in ipairs(plate and { Enum.NormalId.Left, Enum.NormalId.Right } or {}) do
					local g = Instance.new("SurfaceGui")
					g.Face, g.SizingMode, g.PixelsPerStud, g.MaxDistance, g.LightInfluence, g.Parent = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 200, 9, 1, plate
					local l = Instance.new("TextLabel")
					l.BackgroundTransparency, l.Size, l.Text, l.TextScaled = 1, UDim2.new(1, 0, 1, 0), blade.Name, true
					l.TextColor3, l.Font, l.Parent = metal:Lerp(Color3.new(0, 0, 0), 0.62), Enum.Font.Garamond, g
				end
				-- Le fourreau laqué reste à la hanche, lame dedans ou non
				if hip then
					hand, base = hips, hip
					local lacquer = cloth:Lerp(Color3.fromRGB(20, 16, 20), 0.72)
					local function ring(at, h) piece(Vector3.new(0.23, h, 0.2), at, fit, M.Metal) end
					if blade.Shape == 1 or blade.Shape == 3 then
						local h, long = blade.Shape == 1 and 0.58 or 0.24, blade.Shape == 1 and 4 or 4.8
						piece(Vector3.new(0.18, h, long), CFrame.new(0, 0, -0.66 - long / 2), lacquer, M.SmoothPlastic)
						for _, z in ipairs({ -0.8, -1.9, -0.7 - long }) do ring(CFrame.new(0, 0, z), h + 0.06) end
						piece(Vector3.new(0.06, 0.6, 0.12), CFrame.new(0.13, -0.3, -1.9), cloth, M.Fabric)
					else
						local large = blade.Shape == 2
						local h0, h1, long, bend, at, n = large and 0.5 or 0.42, large and 0.8 or 0.36, large and 3.9 or 4.1, large and 9 or 26, CFrame.new(0, 0, -0.62), 8
						for k = 0, n - 1 do
							local h = h0 + (h1 - h0) * k / (n - 1)
							at *= CFrame.Angles(math.rad(bend / n), 0, 0)
							piece(Vector3.new(0.19, h, long / n + 0.06), at * CFrame.new(0, 0, -long / n / 2), lacquer, M.SmoothPlastic)
							if k == 0 or k == 2 or k == n - 1 then ring(at * CFrame.new(0, 0, -long / n / 2), h + 0.06) end
							at *= CFrame.new(0, 0, -long / n)
						end
						piece(Vector3.new(0.06, 0.6, 0.12), CFrame.new(0.13, -0.3, -1.6), cloth, M.Fabric)
					end
				end
			elseif p and p.relic then
				local night, moon = Color3.fromRGB(40, 38, 56), Color3.fromRGB(150, 215, 255)
				handle(Color3.fromRGB(70, 90, 130), Color3.fromRGB(150, 160, 180), 1.1)
				piece(Vector3.new(0.22, 0.62, 0.16), CFrame.new(0, 0, -0.55), Color3.fromRGB(150, 160, 180), M.Metal)
				straight(0.08, 0.38, 3.8, night, Color3.fromRGB(80, 84, 116))
				piece(Vector3.new(0.13, 0.04, 3.5), CFrame.new(0, 0, -2.45), moon, M.Neon)
			elseif sabre then
				handle(Color3.fromRGB(120, 30, 30), gold, 1.2)
				piece(Vector3.new(0.12, 0.66, 0.66), roll(-0.56), gold, M.Metal, "Cylinder")
				curved(0.11, 0.38, 0.6, 3.4, 12, steel, Color3.fromRGB(236, 242, 248))
			else
				handle(Color3.fromRGB(150, 34, 34), Color3.fromRGB(120, 108, 100), 1)
				piece(Vector3.new(0.22, 0.6, 0.14), CFrame.new(0, 0, -0.55), Color3.fromRGB(120, 108, 100), M.Metal)
				straight(0.08, 0.32, 3.2, steel, Color3.fromRGB(236, 242, 248))
			end
		elseif weaponId == "Marteau" then -- à la forge
			piece(Vector3.new(0.2, 0.2, 1.7), CFrame.new(0, 0, -0.5), wood, M.Wood)
			piece(Vector3.new(0.5, 0.95, 0.55), CFrame.new(0, 0, -1.4), Color3.fromRGB(78, 78, 88), M.Metal)
			piece(Vector3.new(0.54, 0.16, 0.6), CFrame.new(0, -0.42, -1.4), Color3.fromRGB(120, 120, 132), M.Metal)
		elseif staff then -- bâton long, cerclé aux deux bouts
			piece(Vector3.new(0.26, 0.26, 7.6), CFrame.new(0, 0, -1.2), Color3.fromRGB(122, 78, 44), M.Wood)
			for _, z in ipairs({ -4.8, -4.2, 1.8, 2.4 }) do piece(Vector3.new(0.32, 0.32, 0.22), CFrame.new(0, 0, z), gold, M.Metal) end
			piece(Vector3.new(0.3, 0.3, 1.1), CFrame.new(0, 0, -1.2), Color3.fromRGB(150, 34, 34), M.Fabric)
		else
			piece(Vector3.new(0.2, 0.2, 7), CFrame.new(0, 0, -1.2), wood, M.Wood)
			for k = 0, 2 do piece(Vector3.new(0.24, 0.24, 0.12), CFrame.new(0, 0, -3.9 + k * 2.7), gold, M.Metal) end
			piece(Vector3.new(0.3, 0.34, 0.3), CFrame.new(0, 0, -4.8), gold, M.Metal)
			piece(Vector3.new(0.09, 0.5, 0.8), CFrame.new(0, 0, -5.35), steel, M.Metal)
			tip(0.09, 0.5, 0.75, CFrame.new(0, 0, -5.75), steel)
			piece(Vector3.new(0.4, 0.4, 0.5), CFrame.new(0, 0, -4.45), Color3.fromRGB(170, 25, 30), M.Fabric)
			piece(Vector3.new(0.12, 0.7, 0.12), CFrame.new(0, -0.45, -4.4), Color3.fromRGB(170, 25, 30), M.Fabric)
		end
		m.Parent = e.model
	end

	-- Dégainer est immédiat ; ranger prend le temps du geste
	function town.wield(e)
		local p = profiles[e.player]
		e.sheathed, e.stowing, e.useAt = false, nil, now()
		e.model:SetAttribute("Range", nil)
		giveWeapon(e, p.weapon)
	end
	function town.draw(e)
		if not e.player or not profiles[e.player] or e.forging then return end
		e.useAt = now()
		if e.sheathed or e.stowing then town.wield(e) end
	end
	function town.stow(e)
		local p, token = profiles[e.player], {}
		e.stowing = token
		e.model:SetAttribute("Range", town.blade(p, p.weapon) and "Fourreau" or "Dos")
		task.delay(0.4, function()
			if e.stowing ~= token or not alive(e) or profiles[e.player] ~= p or e.forging then return end
			e.stowing, e.sheathed = nil, true
			giveWeapon(e, p.weapon)
		end)
	end

	------------------------------------------------------------------
	-- Joueurs
	------------------------------------------------------------------
	local function starterTech()
		local mastery = {}
		for id in pairs(Config.Weapons) do mastery[id] = { Stars = id == "Epee" and 1 or 0, Xp = 0 } end
		return {
			Name = "Premier Souffle", Weapon = "Epee", Principle = "Rapide", Flaw = "Aucune", Seq = "LLH",
			Shape = 1, Style = 1, Stats = { Puissance = 4, Portee = 2, Zone = 2, Vitesse = 2 }, Mastery = mastery, Ready = 0, CooldownTime = 1,
		}
	end

	-- La tenue du tailleur et l'armure, posées sur le corps du joueur ; l'usure se voit
	local BODY = { -- [nom R15] = { nom R6, couleur, épaisseur }
		{ "UpperTorso", "Torso", "A", 0.14 }, { "LowerTorso", "", "B", 0.13 },
		{ "LeftUpperArm", "Left Arm", "A", 0.12 }, { "RightUpperArm", "Right Arm", "A", 0.12 }, { "LeftLowerArm", "", "A", 0.18 }, { "RightLowerArm", "", "A", 0.18 },
		{ "LeftUpperLeg", "Left Leg", "B", 0.1 }, { "RightUpperLeg", "Right Leg", "B", 0.1 }, { "LeftLowerLeg", "", "C", 0.12 }, { "RightLowerLeg", "", "C", 0.12 },
	}
	function town.crest(part, glyph, image) pcall(function() require(folder:WaitForChild("Gens")).Crest(part, glyph, image) end) end
	-- Entrer dans une maison, par la naissance ou par son registre : sa tenue, son emblème, son arme et son souffle, une seule fois.
	-- Rien n'est refait au chargement ni à la réapparition : ensuite, le joueur s'habille et s'arme comme il veut.
	function town.house(player, p, id)
		local w, e = p.town, p.ent
		w.Owned[id], w.Outfit = 100, id
		if p.discret then p.discret.Tenue, p.discret.Embleme = nil, nil end
		local arm = Config.HouseTechs[id] and Config.HouseTechs[id].Weapon -- l'arme de sa technique de base
		if arm and not p.sect then -- le chef d'une secte garde l'arme de la sienne
			town.savoir.base(p, id) -- sa technique de base prend la place de Premier Souffle
			p.weapon = arm
			player:SetAttribute("Arme", arm)
			-- Au râtelier, la lame qui ressemble à celles de la maison ; sinon, celle qu'elle prête
			local function suits(b) return b ~= nil and (b.Shape == 2 or b.Shape == 4) == (Config.SabreHouses[id] == true) end
			if arm == "Epee" and not suits(w.Blades[w.Hold]) then
				w.Hold = 0
				for i, b in ipairs(w.Blades) do if suits(b) then w.Hold = i break end end
			end
			-- On lui montre le premier geste : sa première technique sert tout de suite avec cette arme
			local m = p.techs[1] and p.techs[1].Mastery[arm]
			if m and m.Stars == 0 then m.Stars, m.Xp = 1, 0 end
			if e then e.buffer, e.starts, e.pending = "", {}, nil end
		end
		-- Et son souffle, sauf si l'on en fait déjà circuler un meilleur, gagné ailleurs
		local breath = p.cultivation.Neigong
		if Cultivation.Neigong[id] and (not breath or breath == "Commun") then p.cultivation.Neigong = id end
		p.dirty = true
		if not e then return end
		town.wield(e)
		town.clothe(e)
		town.glow(e, p)
	end
	-- Partir : la tenue prêtée est rendue. Celle gagnée contre le maître reste.
	function town.unhouse(p, id)
		local w = p.town
		if not p.arts[id] then
			w.Owned[id] = nil
			if w.Outfit == id then w.Outfit = nil end
		end
		p.dirty = true
		if not p.ent then return end
		giveWeapon(p.ent, p.weapon)
		town.clothe(p.ent)
		town.glow(p.ent, p)
	end
	-- Un combattant garde le corps de l'habitant qu'il était : visage, cheveux, tenue, taille. look : { Job, Seed, Scale }
	function town.skin(e, look, weaponId, id)
		local ok, why = pcall(function()
			local People = require(folder:WaitForChild("Gens"))
			local body = People.Look(look.Seed or 1, look.Job)
			local own = body.Prop == "Maitre"
			if not own and weaponId ~= "Poing" then body.Prop = "Aucun" end -- l'arme de combat remplace l'objet qu'il portait
			People.Wear(e.model, body, look.Scale, look.Seed or 1)
			e.own = own
		end)
		e.sabre, e.staff = id and Config.SabreHouses[id] or nil, id and Config.StaffHouses[id] or nil
		if ok then return true end
		warn("[Murim] Apparence de " .. tostring(look.Job) .. " :", why)
		if id then town.dress(e, { town = { Look = Config.Outfits[id], Outfit = id, Owned = {}, Armour = 0 } }) end
		return false
	end
	function town.dress(e, p)
		local old = e.model:FindFirstChild("TenueMurim")
		if old then old:Destroy() end
		local w = p.town
		if e.forging then return end -- torse nu à la forge
		local hide = p.discret or {}
		local look, armour = p.costume or w.Look or w.Outfit and Config.Outfits[w.Outfit], Config.Armours[w.Armour]
		if hide.Tenue and not p.costume and look and look.House then look = Config.Outfits[Config.PlainRobe] end -- en voyage, comme n'importe qui
		if not look and not armour then return end
		local m = Instance.new("Model")
		m.Name = "TenueMurim"
		local function put(limb, size, offset, color, material)
			local q = Instance.new("Part")
			q.Size, q.Color, q.Material = size, color, material or Enum.Material.Fabric
			q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
			q.CFrame = limb.CFrame * offset
			q.Parent = m
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = limb, q, q
			return q
		end
		local chest = e.model:FindFirstChild("UpperTorso") or e.model:FindFirstChild("Torso")
		local hips = e.model:FindFirstChild("LowerTorso") or chest
		local head = e.model:FindFirstChild("Head")
		if not chest then return end
		local c = chest.Size
		if look then
			local wear = not p.costume and w.Owned[w.Outfit] or 100
			local dirt = wear >= 65 and 0 or wear >= 30 and 0.25 or 0.45
			local mud = Color3.fromRGB(74, 62, 52)
			local function tint(k) return look[k]:Lerp(mud, dirt) end
			local skin = Color3.fromRGB(52, 40, 36)
			for i, b in ipairs(BODY) do
				local limb = e.model:FindFirstChild(b[1]) or b[2] ~= "" and e.model:FindFirstChild(b[2])
				-- En lambeaux : une manche et une botte ont disparu
				if limb and not (wear < 30 and (i == 5 or i == 10)) then
					local s = limb.Size
					put(limb, Vector3.new(s.X + b[4], s.Y * 0.98, s.Z + b[4]), CFrame.new(), tint(b[3]))
					if i == 5 or i == 6 then put(limb, Vector3.new(s.X + b[4] + 0.06, 0.14, s.Z + b[4] + 0.06), CFrame.new(0, -s.Y * 0.4, 0), tint("C")) end
					if wear < 65 and i % 2 == 1 then
						put(limb, Vector3.new(s.X * 0.5, 0.12, 0.05), CFrame.new(s.X * 0.1, s.Y * 0.1, -(s.Z + b[4]) / 2 - 0.01) * CFrame.Angles(0, 0, math.rad(35)), skin)
						put(limb, Vector3.new(s.X * 0.35, 0.1, 0.05), CFrame.new(-s.X * 0.12, -s.Y * 0.2, (s.Z + b[4]) / 2 + 0.01) * CFrame.Angles(0, 0, math.rad(-40)), skin)
					end
				end
			end
			-- Col croisé et ceinture
			local front = -(c.Z + 0.14) / 2 - 0.03
			for _, s in ipairs({ -1, 1 }) do put(chest, Vector3.new(0.18, c.Y * 0.85, 0.06), CFrame.new(s * c.X * 0.12, c.Y * 0.08, front - (s > 0 and 0.02 or 0)) * CFrame.Angles(0, 0, math.rad(s * -24)), tint("C")) end
			put(hips, Vector3.new(c.X + 0.26, 0.3, c.Z + 0.26), CFrame.new(0, hips == chest and -c.Y * 0.42 or hips.Size.Y * 0.3, 0), tint("C"))
			if look.Skirt then
				local long = wear < 30 and 0.8 or 1.7
				for _, s in ipairs({ -1, 1 }) do
					put(hips, Vector3.new(c.X * 0.92, s > 0 and long or 1.7, 0.08), CFrame.new(0, -(s > 0 and long or 1.7) / 2 - hips.Size.Y * 0.2, s * (c.Z / 2 + 0.16)) * CFrame.Angles(math.rad(s * -7), 0, 0), tint("A"))
				end
			end
			if look.Cape then
				local long = wear < 30 and 1.5 or 3
				put(chest, Vector3.new(c.X * 1.05, long, 0.08), CFrame.new(0, c.Y / 2 - long / 2, c.Z / 2 + 0.24) * CFrame.Angles(math.rad(-7), 0, 0), tint("B"))
			end
			if look.Glyph and (p.costume or not hide.Embleme) then town.crest(put(chest, Vector3.new(1, 1, 0.05), CFrame.new(0, c.Y * 0.06, c.Z / 2 + (look.Cape and 0.42 or 0.14)) * CFrame.Angles(math.rad(look.Cape and -7 or 0), 0, 0), tint("C")), look.Glyph, Config.EmblemImage(look.House)) end
			if look.Mask and head then put(head, Vector3.new(head.Size.X * 1.05, head.Size.Y * 0.4, head.Size.Z * 1.05), CFrame.new(0, -head.Size.Y * 0.24, 0), tint("B")) end
		end
		if armour then
			local metal = w.Armour == 1 and Enum.Material.Leather or Enum.Material.Metal
			put(chest, Vector3.new(c.X + 0.24, c.Y * 0.78, c.Z + 0.26), CFrame.new(0, c.Y * 0.02, 0), armour.Color, metal)
			if w.Armour > 1 then
				for k = -1, 1 do put(chest, Vector3.new(c.X + 0.28, 0.06, c.Z + 0.3), CFrame.new(0, k * c.Y * 0.2, 0), armour.Color:Lerp(Color3.new(0, 0, 0), 0.4), metal) end
				for _, s in ipairs({ -1, 1 }) do put(chest, Vector3.new(0.9, 0.25, c.Z + 0.3), CFrame.new(s * (c.X / 2 + 0.4), c.Y * 0.46, 0) * CFrame.Angles(0, 0, math.rad(s * -14)), armour.Color, metal) end
			end
			if w.Armour == 3 then put(chest, Vector3.new(0.5, 0.5, 0.1), CFrame.new(0, c.Y * 0.12, -(c.Z + 0.26) / 2 - 0.04) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(190, 40, 40), Enum.Material.Metal) end
		end
		m.Parent = e.model
	end
	-- Chaque coup reçu use la tenue
	function town.wear(e, p, damage)
		local id = p.town.Outfit
		local wear = id and p.town.Owned[id]
		if not wear or wear <= 0 then return end
		local after = math.max(0, wear - math.max(1, math.floor(damage * 0.18 + 0.5)))
		p.town.Owned[id] = after
		p.dirty = true
		if Config.WearText(after) ~= Config.WearText(wear) then
			town.dress(e, p)
			town.said(e.player, "Ta tenue est " .. Config.WearText(after) .. " : le tailleur de Luoyang peut la réparer")
		end
	end

	-- Ceinture aux couleurs de la secte et blason au-dessus de la tête
	local function dress(e)
		local p = profiles[e.player]
		for _, n in ipairs({ "CeintureMurim", "BlasonMurim", "EcussonMurim" }) do
			local old = e.model:FindFirstChild(n, true)
			if old then old:Destroy() end
		end
		if p then town.dress(e, p) end
		if not p or not p.sect or p.discret and p.discret.Embleme then return end
		local color = Config.Colors[p.sect.Color].Color
		local waist = e.model:FindFirstChild("LowerTorso") or e.model:FindFirstChild("Torso")
		if waist then
			local belt = Instance.new("Part")
			belt.Name = "CeintureMurim"
			belt.Size = Vector3.new(waist.Size.X + 0.15, 0.35, waist.Size.Z + 0.15)
			belt.Color, belt.Material = color, Enum.Material.Fabric
			belt.CanCollide, belt.CanQuery, belt.CanTouch, belt.Massless = false, false, false, true
			belt.CFrame = waist.CFrame
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = waist, belt, belt
			belt.Parent = e.model
		end
		-- Son propre blason, brodé dans le dos quand la tenue n'en porte pas déjà un
		local back = e.model:FindFirstChild("UpperTorso") or e.model:FindFirstChild("Torso")
		local worn = p.costume or p.town.Outfit and Config.Outfits[p.town.Outfit]
		if worn and worn.House and not p.costume and p.discret and p.discret.Tenue then worn = Config.Outfits[Config.PlainRobe] end
		if back and not (worn and worn.Glyph) and not e.forging then
			local patch = Instance.new("Part")
			patch.Name, patch.Size, patch.Transparency = "EcussonMurim", Vector3.new(1.1, 1.1, 0.05), 1
			patch.CanCollide, patch.CanQuery, patch.CanTouch, patch.Massless = false, false, false, true
			patch.CFrame = back.CFrame * CFrame.new(0, 0.05, back.Size.Z / 2 + (worn and worn.Cape and 0.42 or 0.12)) * CFrame.Angles(math.rad(worn and worn.Cape and -7 or 0), 0, 0)
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = back, patch, patch
			local g = Instance.new("SurfaceGui")
			g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(100, 100), 1, 90
			Config.DrawEmblem(g, p.sect)
			g.Parent, patch.Parent = patch, e.model
		end
		local head = e.model:FindFirstChild("Head")
		if head then
			local bb = Instance.new("BillboardGui")
			bb.Name = "BlasonMurim"
			bb.Size, bb.StudsOffset, bb.MaxDistance = UDim2.new(0, 220, 0, 74), Vector3.new(0, 3, 0), 60
			local icon = Instance.new("Frame")
			icon.BackgroundTransparency = 1
			icon.AnchorPoint, icon.Position, icon.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 0), UDim2.new(0, 40, 0, 40)
			icon.Parent = bb
			Config.DrawEmblem(icon, p.sect)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Position, l.Size = UDim2.new(0, 0, 0, 42), UDim2.new(1, 0, 0, 32)
			l.Text = p.sect.Name .. "\n" .. p.sect.Ranks[#p.sect.Ranks]
			l.TextColor3, l.TextStrokeTransparency = Color3.fromRGB(245, 238, 226), 0.1
			l.Font, l.TextSize = Enum.Font.GothamBold, 13
			l.Parent = bb
			bb.Parent = head
		end
	end
	town.clothe = dress
	return { giveWeapon = giveWeapon, starterTech = starterTech, dress = dress }
end

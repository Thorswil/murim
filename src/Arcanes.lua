	------------------------------------------------------------------
	-- Lieux spirituels, cour du corps, techniques secrètes, marche dans l'air. Lu par l'installateur, le serveur et l'écran.
	------------------------------------------------------------------
	-- Où l'on s'assoit : At, rayon R, hauteur tolérée High. Pole : l'heure qui le nourrit (Yin la nuit, Yang le jour, Deux toujours)
	Config.Havens, Config.Yard = {}, { Lifts = {}, Baths = {} }
	local SEAT = {
		Cascade = { At = Vector3.new(0, 3, 27), R = 15, High = 9, Qi = 2.6, Pole = "Yin", Stele = CFrame.new(-27, 0, 4) * CFrame.Angles(0, math.rad(-35), 0) },
		Falaise = { At = Vector3.new(0, 66, 18), R = 17, High = 9, Qi = 2.6, Pole = "Yang", Stele = CFrame.new(-8, 62.7, 25) * CFrame.Angles(0, math.rad(-20), 0) },
		Grotte = { At = Vector3.new(0, 4, 8), R = 23, High = 11, Qi = 3, Pole = "Deux", Stele = CFrame.new(-12, 0.7, 20) * CFrame.Angles(0, math.rad(-30), 0) },
	}
	function Config.SpotFrame(s) return CFrame.new(Config.Plains.X + s.X, s.Y + 0.2, s.Z) * CFrame.Angles(0, math.rad(s.Turn or 0), 0) end
	for _, s in ipairs(Config.Spots) do
		local seat, F = SEAT[s.Kind], Config.SpotFrame(s)
		if seat then
			table.insert(Config.Havens, { Name = s.Name, Kind = s.Kind, At = (F * CFrame.new(seat.At.X, seat.At.Y, seat.At.Z)).Position, R = seat.R, High = seat.High, Qi = seat.Qi, Pole = seat.Pole, Stele = F * seat.Stele, Arcane = s.Arcane })
		elseif s.Kind == "Corps" then
			for i = 1, 3 do table.insert(Config.Yard.Lifts, { CF = F * CFrame.new(-34, 0.3, -26 + i * 13) * CFrame.Angles(0, math.rad(-90), 0), Weight = i }) end
			for i = 1, 3 do table.insert(Config.Yard.Baths, F * CFrame.new(-26 + i * 13, 1.2, 38)) end
		elseif s.Kind == "Sources" then
			for i = -1, 1, 2 do table.insert(Config.Yard.Baths, F * CFrame.new(i * 9, 0.9, 44)) end
		end
	end

	-- Le corps se forge aussi à l'entraînement. Top : au-delà de ce niveau, l'exercice n'apprend plus rien.
	Config.Dummy = { Light = 1, Heavy = 2, Top = 8 }
	Config.Weights = {
		{ Name = "Haltère de 100 livres", Level = 0, Top = 9, Xp = 30, Stamina = 35, Size = 1.5 },
		{ Name = "Haltère de 300 livres", Level = 5, Top = 15, Xp = 65, Stamina = 55, Size = 2 },
		{ Name = "Haltère de 1000 livres", Level = 11, Top = 20, Xp = 120, Stamina = 80, Size = 2.6 },
	}
	Config.Lift = { Beats = { 1.8, 3.3, 4.8, 6.3, 7.8 }, Window = 0.26 }
	Config.Bath = { Or = 40, Time = 12, Rest = 600, Soak = 300, Gain = 1.5, Part = 0.25, Purge = 30 } -- Part : ce que le bain donne du niveau en cours

	-- Marcher dans l'air, monter sur son épée. Qi par seconde.
	Config.Air = {
		Vide = { Name = "Pas du vide", Realm = 6, Qi = 6 },
		Epee = { Name = "Vol sur l'épée", Sword = 4, Qi = 8, Speed = 70, Step = 0.05 }, -- toujours plus vite que la course ; Step : par niveau de maîtrise de l'épée au-delà de Sword,
		Eau = { Name = "Marche sur l'eau", Realm = 5, Qi = 5, Start = 8 }, -- au pas léger, tant qu'il reste du Qi
		Start = 10, Fight = 2, Roof = 240, Calm = 5,
	}
	Config.MeditCrit = 1.8 -- coup reçu en pleine méditation

	-- Techniques secrètes, gravées sur les stèles des lieux spirituels. Tier 1 : du Qi ; 2 : du sang ; 3 : presque la vie.
	-- Life : part de la vie maximale perdue ; Left : ce qu'il en reste ; Cap : part maximale de la vie d'un joueur emportée
	Config.ArcaneTiers = { "Secrète", "Interdite", "Taboue" }
	Config.ArcaneOrder = { "Tonnerre", "Brumes", "Sang", "Ciel", "Meridiens", "Dernier" }
	Config.Arcanes = {
		Tonnerre = { Name = "Paume du Tonnerre Muet", Tier = 1, Realm = 3, Qi = 70, Damage = 34, Range = 15, Angle = 110, Hits = 1, Wind = 0.6, Cool = 45, Cap = 0.4, Shape = 2, Text = "On ne l'entend qu'après être tombé." },
		Brumes = { Name = "Danse des Neuf Brumes", Tier = 1, Realm = 4, Qi = 110, Damage = 42, Range = 17, Angle = 360, Hits = 3, Wind = 0.5, Cool = 60, Cap = 0.4, Shape = 4, Text = "Neuf silhouettes. Une seule respire." },
		Ciel = { Name = "Fendre le Ciel", Tier = 1, Realm = 5, Qi = 170, Damage = 60, Range = 34, Angle = 46, Hits = 1, Wind = 0.9, Cool = 90, Cap = 0.45, Shape = 1, Text = "Un trait. Ce qui était derrière aussi." },
		Sang = { Name = "Brûler son sang", Tier = 2, Realm = 4, Qi = 40, Life = 0.35, Injury = 15, Power = 1.35, Time = 15, Shape = 3, Wind = 0.5, Cool = 150, Text = "Quinze secondes de force. Le corps envoie la note." },
		Meridiens = { Name = "Rompre les Huit Méridiens", Tier = 2, Realm = 5, Qi = 120, Life = 0.6, Injury = 40, Seal = 20, Damage = 85, Range = 22, Angle = 360, Hits = 2, Wind = 0.9, Cool = 240, Cap = 0.5, Shape = 5, Text = "Le Qi sort par où il n'aurait jamais dû passer." },
		Dernier = { Name = "Le Dernier Souffle", Tier = 3, Realm = 6, Qi = 200, Left = 0.04, Injury = 80, Seal = 60, Damage = 150, Range = 32, Angle = 360, Hits = 3, Wind = 1.4, Cool = 900, Cap = 0.7, Shape = 6, Text = "Ceux qui l'ont vue n'ont pas pu la décrire. Ceux qui l'ont lancée non plus." },
	}

	-- Les grandes maisons dont l'emblème apparaît. La Secte Hao préfère qu'on ne la remarque pas.
	function Config.GreatHouse(id)
		for _, d in ipairs(Config.Domains) do if d.Id == id then return id ~= "Hao" and (d.Kind == "Secte" or d.Kind == "Clan" or d.Kind == "Culte") end end
		return false
	end
	Config.EmblemRealm = 5 -- « Maître » : à partir de là, chaque palier fait lever l'emblème
	function Config.Night(t) local h = Config.Hour(t) return h >= 21 or h < 5 end

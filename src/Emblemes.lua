	------------------------------------------------------------------
	-- EMBLÈMES DES SECTES : LA TABLE À REMPLIR
	-- EmblemId = le numéro de l'image envoyée sur Roblox (image ou décalque), entre guillemets : "1234567890".
	-- Laissé vide (""), la secte garde son signe peint d'aujourd'hui. Relancer build.py après un changement.
	-- L'image sert sur les bannières, les portes, la stèle du défi, le dos des membres, la plaque et la carte.
	------------------------------------------------------------------
	Config.Emblems = {
		Shaolin    = { EmblemId = "", Name = "Monastère Shaolin" },
		MontHua    = { EmblemId = "", Name = "Secte du Mont Hua" },
		Peng       = { EmblemId = "", Name = "Clan Peng" },
		Namgung    = { EmblemId = "", Name = "Clan Namgung" },
		Tang       = { EmblemId = "", Name = "Clan Tang" },
		Murong     = { EmblemId = "", Name = "Clan Moyong" },
		Zhuge      = { EmblemId = "", Name = "Clan Zhuge" },
		Culte      = { EmblemId = "", Name = "Culte du Démon céleste" },
		Wudang     = { EmblemId = "", Name = "Secte de Wudang" },
		Kunlun     = { EmblemId = "", Name = "Secte de Kunlun" },
		Emei       = { EmblemId = "", Name = "Secte d'Emei" },
		Kongtong   = { EmblemId = "", Name = "Secte de Kongtong" },
		Qingcheng  = { EmblemId = "", Name = "Secte de Qingcheng" },
		Zhongnan   = { EmblemId = "", Name = "Secte de Zhongnan" },
		Mendiants  = { EmblemId = "", Name = "Secte des Mendiants" },
		ForetVerte = { EmblemId = "", Name = "Forteresse de la Forêt Verte" },
		CoursDeau  = { EmblemId = "", Name = "Clan des Cours d'Eau" },
		HallMort   = { EmblemId = "", Name = "Hall de la Mort" },
		Sang       = { EmblemId = "", Name = "Vallée de l'Enfer" },
		Glace      = { EmblemId = "", Name = "Palais de Glace" },
		Bete       = { EmblemId = "", Name = "Palais de la Bête" },
		Soleil     = { EmblemId = "", Name = "Palais du Soleil" },
		Potala     = { EmblemId = "", Name = "Palais du Potala" },
		Hao        = { EmblemId = "", Name = "Secte Hao" },
	}
	for _, d in ipairs(Config.Domains) do
		d.EmblemId = Config.Emblems[d.Id].EmblemId
		Config.Outfits[d.Id].EmblemId = d.EmblemId
	end
	-- L'adresse de l'image d'une secte, ou nil si elle n'en a pas encore. La vignette marche avec un numéro d'image comme de décalque.
	function Config.EmblemImage(id)
		local e = id and Config.Emblems[id]
		local number = e and string.match(tostring(e.EmblemId or ""), "%d+")
		return number and "rbxthumb://type=Asset&id=" .. number .. "&w=420&h=420" or nil
	end

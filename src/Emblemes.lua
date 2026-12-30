	------------------------------------------------------------------
	-- EMBLÈMES DES SECTES : LA TABLE À REMPLIR
	-- EmblemId = le numéro de l'image envoyée sur Roblox (image ou décalque), entre guillemets : "1234567890".
	-- Laissé vide (""), la secte garde son signe peint d'aujourd'hui. Relancer build.py après un changement.
	-- L'image sert sur les bannières, les portes, la stèle du défi, le dos des membres, la plaque et la carte.
	------------------------------------------------------------------
	Config.Emblems = {
		Shaolin    = { EmblemId = "123904850697295", Name = "Monastère Shaolin" },
		MontHua    = { EmblemId = "112259336423263", Name = "Secte du Mont Hua" },
		Peng       = { EmblemId = "124869240658709", Name = "Clan Peng" },
		Namgung    = { EmblemId = "71184834910851", Name = "Clan Namgung" },
		Tang       = { EmblemId = "133302800831001", Name = "Clan Tang" },
		Murong     = { EmblemId = "85446157764271", Name = "Clan Moyong" },
		Zhuge      = { EmblemId = "98418791317991", Name = "Clan Zhuge" },
		Culte      = { EmblemId = "112536011451536", Name = "Culte du Démon céleste" },
		Wudang     = { EmblemId = "119471616243379", Name = "Secte de Wudang" },
		Kunlun     = { EmblemId = "94142815681279", Name = "Secte de Kunlun" },
		Emei       = { EmblemId = "92692089423548", Name = "Secte d'Emei" },
		Kongtong   = { EmblemId = "83288442158168", Name = "Secte de Kongtong" },
		Qingcheng  = { EmblemId = "81053256717843", Name = "Secte de Qingcheng" },
		Zhongnan   = { EmblemId = "115758165802312", Name = "Secte de Zhongnan" },
		Mendiants  = { EmblemId = "127044831984892", Name = "Secte des Mendiants" },
		ForetVerte = { EmblemId = "87396712762923", Name = "Forteresse de la Forêt Verte" },
		CoursDeau  = { EmblemId = "95815579017474", Name = "Clan des Cours d'Eau" },
		HallMort   = { EmblemId = "82133951666081", Name = "Hall de la Mort" },
		Sang       = { EmblemId = "128081787106592", Name = "Vallée de l'Enfer" },
		Glace      = { EmblemId = "90564470170810", Name = "Palais de Glace" },
		Bete       = { EmblemId = "136853333128041", Name = "Palais de la Bête" },
		Soleil     = { EmblemId = "71028349586711", Name = "Palais du Soleil" },
		Potala     = { EmblemId = "137802280822085", Name = "Palais du Potala" },
		Hao        = { EmblemId = "105685340259750", Name = "Secte Hao" },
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

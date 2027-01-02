	-- Tout ce que le joueur possède en ville, tel que le serveur l'a dit
	local NOTHING = { Owned = {}, Armours = {}, Armour = 0, Pills = {}, Bank = 0, Manuals = {}, Blades = {}, Hold = 0, Smith = 0, SearchAt = 0, PayDay = 0 }
	local function mine() return state.Town or NOTHING end
	local function serverNow() return (state.Now or 0) + os.clock() - (state.At or os.clock()) end
	local GREEN = Color3.fromRGB(62, 104, 74)

	local inn = panel("inn", "Auberge du Dragon Ivre")
	inn.note(44, function() return "« Assieds-toi. Et ne regarde pas trop le vagabond au chapeau, il n'aime pas ça. »" end)
	big(inn, function() return "Commander un repas   (" .. Config.MealCost .. " or)\nVie et endurance au maximum" end, RED, function() ask(inn, "eat") end)
	inn.title("Dormir")
	inn.note(62, function()
		local left = (state.Rested or 0) - serverNow()
		return "Les lits sont dans la pièce du fond, derrière la scène : va te coucher (" .. Config.RestCost .. " or). Vie, Qi et endurance au maximum, et tes techniques progressent 25 % plus vite pendant 10 min."
			.. (left > 0 and "\nEncore reposé pour " .. math.ceil(left / 60) .. " min." or "")
	end)
	inn.title("Tendre l'oreille")
	local rumour = 0
	inn.note(44, function() return Config.Rumours[rumour] or "La salle est pleine de gens qui parlent trop fort." end)
	big(inn, function() return "Écouter une rumeur" end, OFF, function()
		rumour = rumour % #Config.Rumours + 1
		inn.refresh()
	end)

	local tea = panel("tea", "Maison de thé des Mille Oreilles")
	tea.note(44, function() return "« Ici, on boit lentement et on parle bas. »" end)
	big(tea, function() return "Commander un thé   (" .. Config.TeaCost .. " or)\nQi au maximum" end, RED, function() ask(tea, "tea") end)

	-- Tailleur
	local tailor = panel("tailor", "Tailleur de Luoyang")
	tailor.note(44, function()
		local w = mine()
		local wear = w.Outfit and w.Owned[w.Outfit]
		return wear and "Tu portes : " .. Config.Outfits[w.Outfit].Name .. ", " .. Config.WearText(wear) .. " (" .. wear .. " / 100).\nPropre, elle rapporte +" .. Config.NeatRep .. " de réputation par mission."
			or "« Tu te promènes comme ça ? Choisis, c'est sur toi tout de suite. »"
	end)
	big(tailor, function()
		local w = mine()
		return w.Outfit and (w.Owned[w.Outfit] or 100) < 100 and "Faire réparer ma tenue   (" .. Config.MendCost .. " or)" or nil
	end, RED, function() ask(tailor, "outfit", "reparer") end)
	for _, id in ipairs(Config.OutfitOrder) do
		local outfit = Config.Outfits[id]
		local b = big(tailor, function()
			local w = mine()
			local wear = w.Owned[id]
			return outfit.Name .. (w.Outfit == id and "   ·   portée" or wear and "   ·   à toi, " .. Config.WearText(wear) .. " : la mettre" or "   (" .. Config.CostText(outfit.Cost) .. ")")
		end, OFF, function() ask(tailor, "outfit", id) end)
		for i, k in ipairs({ "A", "B", "C" }) do
			round(make("Frame", { Position = UDim2.new(0, 10 + (i - 1) * 20, 0.5, -10), Size = UDim2.new(0, 18, 0, 20), BackgroundColor3 = outfit[k], BorderSizePixel = 0 }, b), 4)
		end
		tailor.onRefresh(function() b.BackgroundColor3 = mine().Outfit == id and GREEN or OFF end)
	end
	big(tailor, function() return mine().Outfit and "Remettre mes propres vêtements" or nil end, OFF, function() ask(tailor, "outfit", "ranger") end)

	-- Armurerie
	local armoury = panel("armoury", "Armurerie de Luoyang")
	armoury.note(44, function() return "« Une armure, ça ne gagne pas un duel. Ça permet d'en perdre un et de rentrer chez soi. »" end)
	for i, armour in ipairs(Config.Armours) do
		local b = big(armoury, function()
			local w = mine()
			return armour.Name .. (w.Armour == i and "   ·   portée" or w.Armours[i] and "   ·   à toi : la mettre" or "   (" .. Config.CostText(armour.Cost) .. ")") .. "\n-" .. math.floor(armour.Guard * 100 + 0.5) .. " % de dégâts reçus"
		end, OFF, function() ask(armoury, "armour", i) end)
		armoury.onRefresh(function() b.BackgroundColor3 = mine().Armour == i and GREEN or OFF end)
	end
	big(armoury, function() return mine().Armour > 0 and "Retirer mon armure" or nil end, OFF, function() ask(armoury, "armour", 0) end)
	armoury.note(24, function() return "Pour une épée à toi, va à la forge : tu peux la forger toi-même." end)

	-- Apothicaire, et la bourse à pilules à l'écran
	local pharmacy = panel("pharmacy", "Apothicaire de Luoyang")
	pharmacy.note(44, function() return "« Une à la fois. Deux, et je décline toute responsabilité. »\nÀ avaler n'importe où : touches " .. keyName(keyOf("Pilule1")) .. ", " .. keyName(keyOf("Pilule2")) .. ", " .. keyName(keyOf("Pilule3")) .. " et " .. keyName(keyOf("Pilule4")) .. ". Une toutes les " .. Config.PillDelay .. " s." end)
	local pouch = make("Frame", { Size = UDim2.new(0, 440, 0, 30), Position = UDim2.new(0, 0, 0, 216), BackgroundTransparency = 1 }, hud)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pouch)
	local chips = {}
	local function swallow(id)
		if (mine().Pills[id] or 0) < 1 then return end
		local ok, success, text = pcall(function() return workshop:InvokeServer("swallow", id) end)
		tell(ok and (text or success and "Pilule avalée." or "") or "Le serveur n'a pas répondu.")
	end
	for i, id in ipairs(Config.PillOrder) do
		local pill = Config.Pills[id]
		big(pharmacy, function() return pill.Name .. "   (" .. Config.CostText(pill.Cost) .. ")   ·   tu en as " .. (mine().Pills[id] or 0) .. " / " .. Config.MaxPills .. "\n" .. pill.Text end, OFF, function() ask(pharmacy, "pill", id) end)
		local chip = button({ Size = UDim2.new(0, 104, 1, 0), BackgroundColor3 = pill.Color:Lerp(INK, 0.35), TextSize = 13, Text = "", LayoutOrder = i, Visible = false }, pouch)
		chip.Activated:Connect(function() swallow(id) end)
		chips[id] = chip
	end
	stateEvent.OnClientEvent:Connect(function(s)
		for i, id in ipairs(Config.PillOrder) do
			local n = s.Town and s.Town.Pills[id] or 0
			chips[id].Visible = n > 0
			chips[id].Text = (UserInputService.KeyboardEnabled and keyName(s.Keys and s.Keys["Pilule" .. i] or Config.KeyActions["Pilule" .. i][2]) .. " · " or "") .. Config.Pills[id].Short .. " x" .. n
		end
	end)
	for i, id in ipairs(Config.PillOrder) do ACTIONS["Pilule" .. i] = function() if not flag.panel and not flag.placing then swallow(id) end end end

	-- Banque
	local bank = panel("bank", "Banque des Quatre Mers")
	bank.note(62, function()
		return "Au coffre : " .. mine().Bank .. " or   ·   dans ta bourse : " .. (player:GetAttribute("Or") or 0) .. " or\nLes chasseurs de primes ne prennent que la bourse. Le coffre rapporte 2 % par jour où tu passes (" .. Config.BankDaily .. " or au plus)."
	end)
	local sum = ""
	bank.input("Montant", 6, function() return sum end, function(v) sum = v end)
	local function amount(sign)
		local n = tonumber(sum)
		if not n or n < 1 or n % 1 ~= 0 then return bank.say(false, "Écris un montant en chiffres.") end
		ask(bank, "bank", sign * n)
	end
	big(bank, function() return "Déposer ce montant" end, RED, function() amount(1) end)
	big(bank, function() return "Retirer ce montant" end, OFF, function() amount(-1) end)
	big(bank, function() return "Tout déposer" end, OFF, function() ask(bank, "bank", "tout") end)
	big(bank, function() return mine().Bank > 0 and "Tout retirer" or nil end, OFF, function() ask(bank, "bank", "retirer") end)
	big(bank, function() return mine().Bank > 0 and "Toucher mes intérêts" or nil end, OFF, function() ask(bank, "bank", 0) end)
	player:GetAttributeChangedSignal("Or"):Connect(function() if bank.Frame.Visible then bank.refresh() end end)

	-- Librairie
	local library = panel("library", "Librairie des Pages Perdues")
	library.note(62, function()
		local odds = Config.SearchOdds
		return "« Fouille, fouille. Je ne sais plus ce qu'il y a là-dedans. »\nChances : manuel d'arts martiaux " .. odds.Manuel .. " %, bon traité (ta meilleure technique progresse) " .. odds.Traite .. " %, livre ordinaire " .. 100 - odds.Manuel - odds.Traite .. " %."
	end)
	big(library, function()
		local left = math.ceil(mine().SearchAt - serverNow())
		return left > 0 and "Le libraire range : " .. string.format("%d:%02d", left // 60, left % 60) or "Fouiller les rayons   (" .. Config.CostText(Config.SearchCost) .. ")"
	end, RED, function() ask(library, "search") end)
	library.title("Manuels d'arts martiaux")
	for _, m in ipairs(Config.Manuals) do
		local l = library.note(34, function() return mine().Manuals[m.Id] and "« " .. m.Name .. " » : " .. Config.BookText(m) or "« ? ? ? »   pas encore trouvé" end)
		library.onRefresh(function() l.TextColor3 = mine().Manuals[m.Id] and Color3.fromRGB(255, 215, 110) or GREY:Lerp(PAPER, 0.35) end)
	end

	-- Audience du chef de l'Alliance
	local throne = panel("throne", "Audience du chef de l'Alliance")
	local standing = ""
	throne.note(44, function()
		local rep = state.Rep or 0
		return rep >= 150 and "« On parle de toi jusque dans mes couloirs. Approche. »" or rep >= 20 and "« J'ai lu ton nom dans un rapport. Continue. »" or "« Qui t'a laissé entrer ? … Bien. Montre-moi ce que tu vaux. »"
	end)
	throne.note(24, function() return "Réputation : " .. (state.Rep or 0) .. "   ·   " .. Config.FameName(state.Rep or 0) end)
	big(throne, function() return "Toucher ma solde du jour   (+" .. Config.PayOf(state.Rep or 0) .. " or)\nElle augmente avec ton rang" end, RED, function() ask(throne, "court", "solde") end)
	big(throne, function()
		local left = ((state.Passes or {}).Alliance or 0) - os.time()
		return left > 0 and "Laissez-passer de l'Alliance   (encore " .. math.ceil(left / 3600) .. " h)" or "Demander le laissez-passer de l'Alliance   (" .. require(folder:WaitForChild("Factions")).SealFame .. " de réputation)\nTrois jours, dans toutes les sectes honnêtes"
	end, OFF, function() ask(throne, "court", "sceau") end)
	big(throne, function() return "Parler bas aux Yeux de l'Alliance" end, OFF, function() fx.openNet("Alliance") end)
	big(throne, function() return "Voir les missions" end, OFF, function() setPanel("alliance") end)
	throne.title("Classement du murim")
	throne.note(210, function() return standing end)
	big(throne, function() return "Afficher le classement" end, OFF, function()
		local ok, success, text = pcall(function() return workshop:InvokeServer("court", "rang") end)
		standing = ok and success and text or "Le classement est illisible pour l'instant."
		throne.refresh()
	end)

	-- Forge : affûter, et forger sa propre épée
	local forge = panel("forge", "Forge de Luoyang")
	local plan = { Metal = 1, Shape = 1, Color = 1, Name = "" }
	forge.note(24, function() return "« Le marteau est là. Le talent, c'est toi qui l'apportes. »" end)
	big(forge, function()
		local job = mine().Anvil
		return job and "Reprendre « " .. job.Name .. " » à l'enclume   (" .. Config.ForgeStep(job.Hits + 1).Name .. ")" or nil
	end, RED, function() ask(forge, "anvil", true) end)
	-- Tout ce qui sert à préparer une lame se cache pendant qu'on frappe
	local before = forge.order
	forge.title("Forger ma propre épée")
	forge.note(40, function() return "Choisis ta lame, puis passe à l'enclume : chauffer, marteler, tremper, aiguiser. Tes gestes décident de la qualité. Épées déjà forgées : " .. mine().Smith .. "." end)
	local metals, shapes = {}, {}
	for i, m in ipairs(Config.Metals) do metals[i] = { Id = i, Text = m.Name .. "\n" .. Config.CostText(m.Cost), Size = 12 } end
	for i, name in ipairs(Config.Shapes) do shapes[i] = { Id = i, Text = name } end
	forge.choices(metals, function() return plan.Metal end, function(v) plan.Metal = v end)
	forge.choices(shapes, function() return plan.Shape end, function(v) plan.Shape = v end)
	forge.choices(colorOptions, function() return plan.Color end, function(v) plan.Color = v end, 4)
	forge.input("Nom de l'épée", 20, function() return plan.Name end, function(v) plan.Name = v end)
	big(forge, function() return "Allumer le feu   (" .. Config.CostText(Config.Metals[plan.Metal].Cost) .. ")\nLes métaux rares font de meilleures lames" end, RED, function()
		ask(forge, "smith", plan)
	end)
	local after = forge.order
	forge.onRefresh(function()
		local busy = mine().Anvil ~= nil
		for _, c in ipairs(forge.List:GetChildren()) do
			if c:IsA("GuiObject") and c.LayoutOrder > before and c.LayoutOrder <= after then c.Visible = not busy end
		end
	end)
	forge.title("Mes épées")
	forge.note(24, function() return #mine().Blades == 0 and "Aucune pour l'instant. Ton râtelier a " .. Config.MaxBlades .. " places." or "Une épée forgée compte aussi, un peu, dans tes techniques à l'épée." end)
	for i = 1, Config.MaxBlades do
		local b = big(forge, function()
			local blade = mine().Blades[i]
			return blade and "« " .. blade.Name .. " »   ·   " .. Config.Grade(blade.Quality) .. ", " .. blade.Quality .. " / 100\n" .. Config.Metals[blade.Metal].Name .. ", +" .. string.format("%.1f", Config.BladePower(blade) * 100):gsub("%.", ",") .. " % de dégâts" .. (mine().Hold == i and "   ·   en main" or "") or nil
		end, OFF, function() ask(forge, "hold", i) end)
		forge.onRefresh(function() b.BackgroundColor3 = mine().Hold == i and GREEN or OFF end)
		local sure = false
		big(forge, function() return mine().Blades[i] and (sure and "Sûr ? Elle sera perdue pour toujours. Clique encore." or "Faire fondre « " .. mine().Blades[i].Name .. " »") or nil end, OFF, function()
			if sure then
				sure = false
				ask(forge, "melt", i)
				return
			end
			sure = true
			forge.refresh()
			task.delay(3, function()
				sure = false
				if forge.Frame.Visible then forge.refresh() end
			end)
		end).Size = UDim2.new(1, -4, 0, 26)
	end
	big(forge, function() return mine().Hold > 0 and "Reprendre mon ancienne épée" .. (state.Relic and " (" .. Config.Relic.Name .. ")" or "") or nil end, OFF, function() ask(forge, "hold", 0) end)
	forge.title("Affûter")
	forge.note(40, function() return "Vaut pour toutes tes épées et ta lance, pour toujours. Affûtage : " .. (state.Forge or 0) .. " / " .. #Config.ForgeCost .. ", +" .. math.floor((state.Forge or 0) * Config.ForgePower * 100 + 0.5) .. " % de dégâts." end)
	big(forge, function()
		local cost = Config.ForgeCost[(state.Forge or 0) + 1]
		return cost and "Affûter   (" .. Config.CostText(cost) .. ")" or nil
	end, RED, function() ask(forge, "forge") end)

	-- Une nuit à l'auberge : noir, puis le matin
	function fx.sleep(d)
		setPanel(nil)
		local night = make("Frame", { Size = UDim2.new(1, 0, 1, 80), Position = UDim2.new(0, 0, 0, -80), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 40 }, gui)
		local words = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.8, 0, 0, 60), Text = "Une cithare, au loin…", TextSize = 22, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 41 }, night)
		TweenService:Create(night, TweenInfo.new(1.6), { BackgroundTransparency = 0 }):Play()
		TweenService:Create(words, TweenInfo.new(1.6), { TextTransparency = 0 }):Play()
		task.delay(d.Time - 0.6, function()
			TweenService:Create(night, TweenInfo.new(1.2), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(words, TweenInfo.new(0.8), { TextTransparency = 1 }):Play()
			Debris:AddItem(night, 1.3)
		end)
	end
@@SHEET@@

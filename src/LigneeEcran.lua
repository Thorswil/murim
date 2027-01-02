--!nocheck
-- Écran du joueur : ma lignée (maître, disciples directs, ma secte) et le tableau des avis de recherche. Il demande ; le serveur décide.
local Players = game:GetService("Players")
local Config = require(script.Parent:WaitForChild("Config"))
local F = require(script.Parent:WaitForChild("Factions"))
return function(ctx)
	local big, ask, fx, player, OFF, RED, GREEN = ctx.big, ctx.ask, ctx.fx, ctx.player, ctx.OFF, ctx.RED, ctx.GREEN
	local function S() return ctx.state() end
	local function L() return S().Line or { Heirs = {}, Prize = 0 } end
	local function house(id) return F.ById[id] and F.ById[id].Name or "?" end
	local function realm()
		local f = S().Faction
		if (S().Spy or {}).Mole then return nil end
		return f and f.Rank == 5 and f.Id or S().Sect and "" or nil
	end
	-- Deux clics pour ce qui ne se rattrape pas
	local function twice(ui, text, color, run)
		local sure = 0
		big(ui, function()
			local t = text()
			return t and (os.clock() < sure and "Sûr ? Clique encore." or t) or nil
		end, color, function()
			if os.clock() < sure then
				sure = 0
				run()
			else
				sure = os.clock() + 4
				ui.refresh()
			end
		end)
	end
	local function around(reach, n) -- les joueurs, du plus proche au plus lointain
		local list, me = {}, player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		for _, other in ipairs(Players:GetPlayers()) do
			local root = other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
			local d = root and me and (root.Position - me.Position).Magnitude or math.huge
			if other ~= player and (not reach or d < reach) then table.insert(list, { Who = other, D = d }) end
		end
		table.sort(list, function(a, b) return a.D < b.D end)
		return list[n] and list[n].Who
	end

	------------------------------------------------------------------
	-- Ma lignée
	------------------------------------------------------------------
	local viewed = nil -- le registre devant lequel on se tient
	local ui = ctx.panel("lignee", "Ma lignée")
	ui.note(64, function()
		local f, l, mine = S().Faction, L(), realm()
		local m = l.Master
		local art = F.Secret(f, l)
		local head = m and F.DirectName[m.Rank] .. " de " .. m.Name or mine and mine ~= "" and F.RankName(mine, 5) or mine and "Chef de « " .. S().Sect.Name .. " »" or "Personne ne t'a encore choisi."
		local name = art and art.Name or m and m.Tech and m.Tech.Name
		return head .. (name and "\nArt transmis : « " .. name .. " »   " .. ctx.keyed("[Transmis]") or "")
	end)
	big(ui, function()
		local f, m = S().Faction, L().Master
		if not f or viewed ~= f.Id or f.Rank == 5 or m and (m.By or m.Rank == "Heritier") then return nil end
		local rank = m and "Heritier" or "Elite"
		local need = F.Direct[rank]
		return "Demander à devenir " .. string.lower(F.DirectName[rank]) .. "\n" .. F.RankName(f.Id, need.Rank) .. ", " .. need.Merit .. " de mérite" .. (m and ", et avoir battu le chef" or "")
	end, RED, function() ask(ui, "disciple") end)
	twice(ui, function() local m = L().Master return m and "Quitter mon maître" or nil end, OFF, function() ask(ui, "partir") end)

	ui.title("Mes disciples directs")
	ui.note(24, function()
		if not realm() then return "Il faut être chef d'une maison, ou de ta propre secte." end
		return "1 héritier et 3 disciples d'élite, pas un de plus."
	end)
	for i = 1, 4 do
		twice(ui, function()
			local h = L().Heirs[i]
			return h and h.Name .. "   ·   " .. F.DirectName[h.Rank] .. "\nLe renvoyer" or nil
		end, OFF, function() ask(ui, "renvoyer", i) end)
	end
	local rank = "Heritier"
	big(ui, function() return realm() and "Place à donner : " .. F.DirectName[rank] .. "   (clique pour changer)" or nil end, GREEN, function()
		rank = rank == "Heritier" and "Elite" or "Heritier"
		ui.refresh()
	end)
	for i = 1, 4 do
		big(ui, function()
			local who = realm() and around(45, i)
			return who and "Choisir " .. who.DisplayName or nil
		end, OFF, function()
			local who = around(45, i)
			if who then ask(ui, "nommer", { Id = who.UserId, Rank = rank }) end
		end)
	end
	big(ui, function()
		local mine = realm()
		return mine and mine ~= "" and viewed == mine and "Choisir un élève de la maison" or nil
	end, OFF, function() ask(ui, "nommer", { Id = 0, Rank = rank }) end)
	-- Une secte fondée par un joueur transmet une technique de son chef
	local function teachable()
		local out = {}
		for _, t in ipairs(S().Techs or {}) do if not t.Book then table.insert(out, t) end end
		return out
	end
	big(ui, function()
		if realm() ~= "" then return nil end
		local list = teachable()
		if #list == 0 then return nil end
		local now
		for _, t in ipairs(list) do if t.Slot == L().Teach then now = t end end
		return "Technique transmise : " .. (now and "« " .. now.Name .. " »" or "aucune") .. "   (clique pour changer)"
	end, OFF, function()
		local list, at = teachable(), 0
		for i, t in ipairs(list) do if t.Slot == L().Teach then at = i end end
		if #list > 0 then ask(ui, "transmettre", list[at % #list + 1].Slot) end
	end)

	ui.title("Ma secte")
	ui.note(24, function()
		local v = L().Vassal
		return not S().Sect and "Tu n'en as pas encore fondé." or v and "Affiliée à " .. house(v.Id) or "Indépendante. Pour l'affilier, va au registre d'une grande maison."
	end)
	big(ui, function() return S().Sect and not L().Vassal and viewed and "Affilier ma secte à " .. house(viewed) .. "\nLeurs portes ouvertes, et " .. F.VassalPay .. " or par jour" or nil end, OFF, function() ask(ui, "affilier", viewed) end)
	big(ui, function() local v = L().Vassal return v and viewed == v.Id and "Toucher le subside du jour   (+" .. F.VassalPay .. " or)" or nil end, OFF, function() ask(ui, "subside") end)
	big(ui, function() return L().Vassal and "Reprendre mon indépendance" or nil end, OFF, function() ask(ui, "independance") end)
	twice(ui, function() return S().Sect and "Dissoudre ma secte\nLes bâtiments restent en réserve pour la prochaine" or nil end, RED, function() ask(ui, "dissoudre") end)

	function fx.lignee(id)
		viewed = id
		ctx.setPanel("lignee")
	end
	function ctx.ACTIONS.Lignee() if ui.Frame.Visible then ctx.setPanel(nil) elseif ctx.free() then fx.lignee(nil) end end
	function ctx.ACTIONS.Transmis() if ctx.free() then ctx.send("transmis") end end
	function fx.lien(d) fx.announce(d.Text, d.Name .. " t'a choisi.") end

	------------------------------------------------------------------
	-- Une main tendue
	------------------------------------------------------------------
	local offer
	local hand = ctx.panel("offre", "Une main tendue")
	hand.note(64, function() return offer and offer.Name .. ", chef de " .. offer.Of .. ", te veut comme " .. string.lower(offer.Rank) .. "." or "" end)
	local function answer(yes)
		ask(hand, "repondre", yes)
		task.wait(1)
		if hand.Frame.Visible then ctx.setPanel(nil) end
	end
	big(hand, function() return "M'agenouiller" end, RED, function() answer(true) end)
	big(hand, function() return "Refuser poliment" end, OFF, function() answer(false) end)
	function fx.offre(d)
		offer = d
		if ctx.free() then ctx.setPanel("offre") else
			-- Un autre écran est ouvert : on attend qu'il se ferme, tant que l'offre tient
			task.spawn(function()
				for _ = 1, 50 do
					task.wait(1)
					if offer ~= d then return end
					if ctx.free() then return ctx.setPanel("offre") end
				end
			end)
		end
	end

	------------------------------------------------------------------
	-- Le tableau des avis
	------------------------------------------------------------------
	local P, sum = F.Prize, 1
	local wall = ctx.panel("avis", "Avis de recherche")
	wall.note(44, function() return "« Un nom, de l'or, un peu de Qi pour le sceau. Le premier qui le bat est payé. La garde ne veut rien savoir. »" end)
	big(wall, function()
		local n = player:GetAttribute("Contrat") or 0
		return n > 0 and "Racheter l'avis sur ma tête   (" .. n .. " or)" or nil
	end, RED, function() ask(wall, "rachat") end)
	big(wall, function() return "Prime : " .. P.Sums[sum] .. " or   ·   coût " .. P.Cost(P.Sums[sum]) .. " or et " .. P.Qi .. " Qi\nClique pour changer la somme" end, GREEN, function()
		sum = sum % #P.Sums + 1
		wall.refresh()
	end)
	wall.note(24, function() return around(nil, 1) and "Sur la tête de qui ?" or "Personne d'autre dans le murim pour l'instant." end)
	for i = 1, 20 do
		big(wall, function()
			local who = around(nil, i)
			local n = who and who:GetAttribute("Contrat") or 0
			return who and who.DisplayName .. (n > 0 and "   ·   déjà " .. n .. " or" or "") or nil
		end, OFF, function()
			local who = around(nil, i)
			if who then ask(wall, "prime", { Id = who.UserId, Sum = P.Sums[sum] }) end
		end)
	end
	function fx.avis() if ctx.free() then ctx.setPanel("avis") end end
	player:GetAttributeChangedSignal("Contrat"):Connect(function() if wall.Frame.Visible then wall.refresh() end end)
end

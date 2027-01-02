--!nocheck
-- Serveur : la vie en ville : auberge, tailleur, pilules, banque, forge, touches.
-- S : ce que le script du serveur partage avec ses modules (voir « share » dans Server.lua)
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
return function(S)
	local Config, addRes, admin, alive, applyBody, arena, atPlace, dress, filterName, fxEvent, gainMastery, giveWeapon = S.Config, S.addRes, S.admin, S.alive, S.applyBody, S.arena, S.atPlace, S.dress, S.filterName, S.fxEvent, S.gainMastery, S.giveWeapon
	local maxQi, nearEnough, now, pay, portes, profiles, quarters, saveSoon, sendState, setQi, setStamina, site = S.maxQi, S.nearEnough, S.now, S.pay, S.portes, S.profiles, S.quarters, S.saveSoon, S.sendState, S.setQi, S.setStamina, S.site
	local stopClimbing, stopMeditating, tell, town, voie, whole = S.stopClimbing, S.stopMeditating, S.tell, S.town, S.voie, S.whole

	------------------------------------------------------------------
	-- La vie en ville : tenues, armures, pilules, banque, manuels, solde et forge
	------------------------------------------------------------------
	do
		local function today() return math.floor(os.time() / 86400) end
		local function done(player, p, text)
			saveSoon(p)
			sendState(player)
			return true, text
		end
		local function missing(cost) return false, "Il te faut " .. Config.CostText(cost) .. "." end

		-- Auberge : on mange au comptoir, on dort dans un lit
		function site.actions.eat(player, p)
			if not atPlace(player, "Auberge") then return false, "L'auberge est trop loin." end
			if not pay(player, { Or = Config.MealCost }) then return missing({ Or = Config.MealCost }) end
			local e = p.ent
			e.hum.Health = e.hum.MaxHealth
			setStamina(e, math.huge)
			return true, "Bouillon, nouilles, un peu de vin : vie et endurance au maximum."
		end
		local SLEEP = 5
		local taken = {} -- un dormeur par lit
		local function sleepIn(player, bed)
			local p = profiles[player]
			local e = p and p.ent
			if not p or not p.loaded or p.jail or p.dream or not nearEnough(player, bed.Position, 16) then return end
			local t = now()
			if e.asleep then return end
			if taken[bed] then return tell(player, "Quelqu'un dort déjà là. Prends un autre lit.") end
			if t < (e.fought or 0) + 8 then return tell(player, "Tu sors d'un combat : attends quelques secondes avant de dormir.") end
			if not pay(player, { Or = Config.RestCost }) then return tell(player, "Il te faut " .. Config.RestCost .. " or pour un lit.") end
			stopMeditating(e)
			e.blocking, e.asleep, taken[bed] = false, true, true
			e.model:SetAttribute("Garde", false)
			e.token += 1
			e.busy, e.invuln = t + SLEEP, t + SLEEP
			e.root.Anchored = true
			e.model:PivotTo(bed.CFrame * CFrame.new(0, 0.3, 0) * CFrame.Angles(math.rad(90), 0, 0))
			fxEvent:FireClient(player, "sleep", { Time = SLEEP })
			task.delay(SLEEP - 0.8, function()
				taken[bed], e.asleep = nil, nil
				if not e.root.Parent then return end
				e.root.Anchored = false
				if profiles[player] ~= p or p.ent ~= e or not alive(e) then return end
				e.model:PivotTo(bed.CFrame * CFrame.new(0, 1.3, -4.6))
				e.hum.Health = e.hum.MaxHealth
				setQi(e, maxQi(e))
				setStamina(e, math.huge)
				p.rested = os.time() + Config.RestTime
				saveSoon(p)
				sendState(player)
				tell(player, "Bien reposé : tes techniques progressent 25 % plus vite pendant 10 minutes")
			end)
		end
		for _, bed in ipairs(arena:WaitForChild("Lits"):GetChildren()) do
			bed:WaitForChild("ProximityPrompt").Triggered:Connect(function(player) sleepIn(player, bed) end)
		end
		function site.actions.tea(player, p)
			if not atPlace(player, "The") then return false, "La maison de thé est trop loin." end
			if not pay(player, { Or = Config.TeaCost }) then return missing({ Or = Config.TeaCost }) end
			setQi(p.ent, maxQi(p.ent))
			return true, "Le thé descend jusqu'au dantian : Qi au maximum."
		end

		-- Tailleur
		function site.actions.outfit(player, p, id)
			if not atPlace(player, "Tailleur") then return false, "Le tailleur est trop loin." end
			local w = p.town
			if id == "ranger" then
				w.Outfit = nil
				dress(p.ent)
				return done(player, p, "Tu remets tes propres vêtements.")
			elseif id == "reparer" then
				local wear = w.Outfit and w.Owned[w.Outfit]
				if not wear then return false, "Tu ne portes aucune tenue à moi." end
				if wear >= 100 then return false, "Ta tenue est comme neuve." end
				if not pay(player, { Or = Config.MendCost }) then return missing({ Or = Config.MendCost }) end
				w.Owned[w.Outfit] = 100
				dress(p.ent)
				return done(player, p, "Reprisée, lavée, repassée : on dirait une neuve.")
			end
			local outfit = type(id) == "string" and Config.Outfits[id]
			if outfit and not outfit.Cost then outfit = nil end -- les tenues des domaines se gagnent
			if not outfit then return false, "Tenue inconnue." end
			if not w.Owned[id] then
				if not pay(player, outfit.Cost) then return missing(outfit.Cost) end
				w.Owned[id] = 100
			end
			w.Outfit = id
			dress(p.ent)
			return done(player, p, outfit.Name .. " : elle est sur toi.")
		end

		-- Armurerie
		function site.actions.armour(player, p, i)
			if not atPlace(player, "Armurerie") then return false, "L'armurerie est trop loin." end
			local w = p.town
			if not whole(i, 0, #Config.Armours) then return false, "Armure inconnue." end
			if i > 0 and not w.Armours[i] then
				if not pay(player, Config.Armours[i].Cost) then return missing(Config.Armours[i].Cost) end
				w.Armours[i] = true
			end
			w.Armour = i
			dress(p.ent)
			return done(player, p, i == 0 and "Tu retires ton armure." or Config.Armours[i].Name .. " : -" .. math.floor(Config.Armours[i].Guard * 100 + 0.5) .. " % de dégâts reçus.")
		end

		-- Apothicaire. On avale une pilule n'importe où, pas plus d'une toutes les 15 secondes.
		function site.actions.pill(player, p, id)
			if not atPlace(player, "Apothicaire") then return false, "L'apothicaire est trop loin." end
			local pill = type(id) == "string" and Config.Pills[id]
			if not pill then return false, "Pilule inconnue." end
			if p.town.Pills[id] >= Config.MaxPills then return false, "Ta bourse à pilules est pleine." end
			if not pay(player, pill.Cost) then return missing(pill.Cost) end
			p.town.Pills[id] += 1
			return done(player, p, pill.Name .. " : tu en as " .. p.town.Pills[id] .. ".")
		end
		function site.actions.swallow(player, p, id)
			local e = p.ent
			local pill = type(id) == "string" and Config.Pills[id]
			if not pill or not e or not alive(e) or p.jail or e.asleep then return false, "Pas maintenant." end
			if p.town.Pills[id] < 1 then return false, "Tu n'as plus de " .. string.lower(pill.Name) .. ". L'apothicaire de Luoyang en vend." end
			local left = math.ceil((p.pillAt or 0) - now())
			if left > 0 then return false, "Ton corps digère encore : " .. left .. " s." end
			if id == "Sang" and e.hum.Health >= e.hum.MaxHealth then return false, "Tu es en pleine santé." end
			if id == "Qi" and e.qi >= maxQi(e) then return false, "Ton Qi est déjà plein." end
			if id == "Purge" and p.cultivation.Toxicity <= 0 then return false, "Ton corps est déjà pur." end
			-- Trop de pilules : elles perdent leur force, puis empoisonnent
			local pure = (p.town.Pure[id] or 0) > 0
			local power = voie.swallow(player, p, e, id, pure)
			if id == "Sang" then
				e.hum.Health = math.min(e.hum.MaxHealth, e.hum.Health + e.hum.MaxHealth / 2 * power)
			elseif id == "Qi" then
				setQi(e, e.qi + 60 * power)
			elseif id == "Tigre" and power > 0 then
				p.tiger = now() + Config.TigerTime * math.min(power, 1.25)
			end
			p.pillAt = now() + Config.PillDelay
			p.town.Pills[id] -= 1
			if pure then p.town.Pure[id] -= 1 end
			fxEvent:FireAllClients("ring", e.root.Position, pill.Color, 1, 7, 0.5)
			return done(player, p, pill.Name .. (power == 0 and " : ton corps la rejette, elle t'empoisonne ! Médite ou prends une pilule de purge." or power < 1 and " avalée, à moitié de sa force : ton corps est chargé de toxines." or " avalée."))
		end

		-- Banque : l'or du coffre ne se vole pas, et rapporte un peu chaque jour
		function site.actions.bank(player, p, amount)
			if not atPlace(player, "Banque") then return false, "La banque est trop loin." end
			local w = p.town
			local gift = 0
			if w.Bank > 0 and w.BankDay < today() then
				gift = math.min(Config.BankDaily, math.floor(w.Bank * Config.BankRate))
				w.Bank = math.min(Config.MaxBank, w.Bank + gift)
			end
			w.BankDay = math.max(w.BankDay, today())
			if amount == "tout" then amount = p.res.Or elseif amount == "retirer" then amount = -w.Bank end
			if not whole(amount, -Config.MaxBank, Config.MaxBank) then return false, "Montant illisible." end
			local extra = gift > 0 and "Intérêts du jour : +" .. gift .. " or. " or ""
			if amount > 0 then
				amount = math.min(amount, p.res.Or, Config.MaxBank - w.Bank)
				if amount <= 0 then return false, extra .. "Rien à déposer." end
			elseif amount < 0 then
				amount = -math.min(-amount, w.Bank, Config.MaxRes - p.res.Or)
				if amount == 0 then return false, extra .. "Rien à retirer." end
			else
				return done(player, p, extra == "" and "Les intérêts tombent une fois par jour." or extra)
			end
			w.Bank += amount
			addRes(player, "Or", -amount)
			return done(player, p, extra .. (amount > 0 and "Déposé : " or "Retiré : ") .. math.abs(amount) .. " or.")
		end

		-- Librairie. L'or du jeu ne se vend pas en Robux : si cela change un jour, ce tirage devient un objet aléatoire payant (PolicyService).
		local luck = Random.new()
		function site.actions.search(player, p)
			if not atPlace(player, "Librairie") then return false, "La librairie est trop loin." end
			local w = p.town
			local left = w.SearchAt - os.time()
			if left > 0 then return false, "Le libraire remet de l'ordre. Reviens dans " .. math.ceil(left / 60) .. " min." end
			if not pay(player, Config.SearchCost) then return missing(Config.SearchCost) end
			w.SearchAt = os.time() + Config.SearchDelay
			local roll, unread = luck:NextNumber(0, 100), {}
			for _, m in ipairs(Config.Manuals) do if not w.Manuals[m.Id] then table.insert(unread, m) end end
			if roll < Config.SearchOdds.Manuel and #unread > 0 then
				local m = unread[luck:NextInteger(1, #unread)]
				w.Manuals[m.Id] = true
				local more = town.savoir.learn(p, m)
				applyBody(p.ent, false)
				fxEvent:FireAllClients("ring", p.ent.root.Position, Color3.fromRGB(255, 205, 90), 1, 14, 1)
				tell(player, "Manuel trouvé : « " .. m.Name .. " »")
				return done(player, p, "Sous la poussière : « " .. m.Name .. " » ! Pour toujours, " .. m.Text .. "." .. more)
			elseif roll < Config.SearchOdds.Manuel + Config.SearchOdds.Traite then
				local best
				for i = 1, Config.Slots do
					local tech = p.techs[i]
					if tech and tech.Mastery[p.weapon].Stars < Config.MaxStars and (not best or tech.Mastery[p.weapon].Stars > best.Mastery[p.weapon].Stars) then best = tech end
				end
				if best then
					for _ = 1, 5 do gainMastery(player, best, p.weapon) end
					return done(player, p, "Un bon traité ! « " .. best.Name .. " » progresse comme après cinq combats.")
				end
			end
			return done(player, p, "Tu repars avec « " .. Config.Books[luck:NextInteger(1, #Config.Books)] .. " ». Pas de quoi trembler.")
		end

		-- Audience du chef de l'Alliance : solde du jour et classement
		local board, boardText, boardAt = nil, nil, -math.huge
		do
			local ok, result = pcall(function() return DataStoreService:GetOrderedDataStore("Murim_Renommee_v1") end)
			if ok then board = result end
		end
		local names = {}
		local function ranking(player, p)
			if board and p.canSave and p.ranked ~= p.rep then
				local rep = p.rep
				if pcall(function() board:SetAsync(tostring(player.UserId), rep) end) then p.ranked = rep end
			end
			if boardText and os.clock() - boardAt < 90 then return boardText end
			boardAt = os.clock()
			local lines = {}
			local ok, page = pcall(function() return board:GetSortedAsync(false, 10):GetCurrentPage() end)
			if ok then
				for i, row in ipairs(page) do
					local id = tonumber(row.key)
					if id and not names[id] then
						local found, name = pcall(function() return Players:GetNameFromUserIdAsync(id) end)
						names[id] = found and name or nil
					end
					table.insert(lines, i .. ".  " .. (id and names[id] or "Inconnu") .. "   " .. row.value .. "   " .. Config.FameName(row.value))
				end
			else -- sans sauvegarde en ligne : les joueurs présents
				local here = {}
				for pl, q in pairs(profiles) do table.insert(here, { pl.DisplayName, q.rep }) end
				table.sort(here, function(a, b) return a[2] > b[2] end)
				for i = 1, math.min(10, #here) do table.insert(lines, i .. ".  " .. here[i][1] .. "   " .. here[i][2] .. "   " .. Config.FameName(here[i][2])) end
			end
			boardText = #lines > 0 and table.concat(lines, "\n") or "Personne n'est encore classé."
			return boardText
		end
		function site.actions.court(player, p, what)
			if not nearEnough(player, Config.Trone, 22) then return false, "Approche-toi du trône." end
			if what == "rang" then return true, ranking(player, p) end
			if what == "sceau" then return portes.seal(player, p) end
			if what ~= "solde" then return false, "Le chef ne comprend pas ta demande." end
			if p.wanted > 0 then return false, "« Un homme recherché ose se montrer ici ? Règle d'abord ta prime. »" end
			if p.town.PayDay >= today() then return false, "« Tu as déjà touché ta solde. Reviens demain. »" end
			p.town.PayDay = today()
			local gold = Config.PayOf(p.rep)
			addRes(player, "Or", gold)
			return done(player, p, "« L'Alliance paie ses lames. » +" .. gold .. " or.")
		end

		-- Forger son épée, devant l'enclume : chauffer, marteler, tremper, aiguiser
		local function atForge(player)
			if atPlace(player, "Forge") then return true end
			local shop, right = quarters.shop(player, "Forge")
			return shop ~= nil and right
		end
		local spots = {} -- [numéro d'enclume] = forgeron
		local function leaveAnvil(e)
			local job = e.forging
			if not job then return end
			e.forging = nil
			if spots[job.Spot] == e then spots[job.Spot] = nil end
			for _, item in ipairs(job.Clothes) do pcall(function() item.Parent = e.model end) end
			if job.Apron then job.Apron:Destroy() end
			if not e.root.Parent then return end
			e.root.Anchored, e.invuln, e.busy = false, now() + 1, now()
			e.model:SetAttribute("Forge", nil)
			local p = e.player and profiles[e.player]
			if p and p.ent == e and alive(e) then
				town.wield(e)
				dress(e)
			end
		end
		town.leaveAnvil = leaveAnvil
		-- Le haut tombe, un tablier de cuir et des bandes aux poignets le remplacent
		local TOPS = { [Enum.AccessoryType.Shirt] = true, [Enum.AccessoryType.TShirt] = true, [Enum.AccessoryType.Jacket] = true, [Enum.AccessoryType.Sweater] = true }
		local function strip(e)
			local off = {}
			for _, item in ipairs(e.model:GetChildren()) do
				if item:IsA("Shirt") or item:IsA("ShirtGraphic") or item:IsA("Accessory") and TOPS[item.AccessoryType] then
					item.Parent = nil
					table.insert(off, item)
				end
			end
			local old = e.model:FindFirstChild("TenueMurim")
			if old then old:Destroy() end
			local m = Instance.new("Model")
			m.Name = "TablierMurim"
			local function put(limb, size, offset, color)
				if not limb then return end
				local q = Instance.new("Part")
				q.Size, q.Color, q.Material, q.CFrame = size, color, Enum.Material.Leather, limb.CFrame * offset
				q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1, weld.Parent = limb, q, q
				q.Parent = m
			end
			local chest = e.model:FindFirstChild("UpperTorso") or e.model:FindFirstChild("Torso")
			if chest then
				local c, hide, strap = chest.Size, Color3.fromRGB(96, 58, 36), Color3.fromRGB(58, 34, 24)
				put(chest, Vector3.new(c.X * 0.72, c.Y * 0.8, 0.1), CFrame.new(0, -c.Y * 0.08, -c.Z / 2 - 0.05), hide)
				put(chest, Vector3.new(c.X + 0.1, 0.16, c.Z + 0.14), CFrame.new(0, -c.Y * 0.42, 0), strap)
				for _, s in ipairs({ -1, 1 }) do put(chest, Vector3.new(0.16, 0.1, c.Z + 0.12), CFrame.new(s * c.X * 0.28, c.Y / 2 + 0.03, 0), strap) end
				put(e.model:FindFirstChild("LowerTorso") or chest, Vector3.new(c.X * 0.9, 1.5, 0.1), CFrame.new(0, -0.75, -c.Z / 2 - 0.12) * CFrame.Angles(math.rad(6), 0, 0), hide)
			end
			for _, n in ipairs({ "LeftLowerArm", "RightLowerArm" }) do
				local arm = e.model:FindFirstChild(n)
				if arm then put(arm, Vector3.new(arm.Size.X + 0.08, 0.45, arm.Size.Z + 0.08), CFrame.new(0, -arm.Size.Y * 0.22, 0), Color3.fromRGB(226, 214, 190)) end
			end
			m.Parent = e.model
			return off, m
		end
		local function toAnvil(player, p)
			local e, t = p.ent, now()
			if e.forging then return true end
			if t < (e.fought or -math.huge) + 8 then return false, "Tu sors d'un combat : reprends ton souffle d'abord." end
			local spot
			for i, a in ipairs(Config.Anvils) do if (a.Stand - e.root.Position).Magnitude < 60 and (not spots[i] or not alive(spots[i])) then spot = spot or i end end
			if not spot then return false, "Les deux enclumes sont prises. Attends ton tour." end
			stopMeditating(e)
			stopClimbing(e)
			town.light(e, false)
			e.guard, e.blocking, e.pending = false, false, nil
			e.model:SetAttribute("Garde", false)
			e.token += 1
			spots[spot] = e
			local place = Config.Anvils[spot]
			e.root.Anchored = true
			e.invuln = math.huge
			e.model:PivotTo(CFrame.lookAt(place.Stand, Vector3.new(place.Anvil.X, place.Stand.Y, place.Anvil.Z)))
			local job = { Spot = spot, Clothes = {} }
			e.forging = job
			e.stowing = nil
			e.model:SetAttribute("Range", nil)
			job.Clothes, job.Apron = strip(e)
			giveWeapon(e, "Marteau")
			p.struck = t
			e.model:SetAttribute("Forge", (Config.ForgeStep(p.town.Anvil.Hits + 1)).Id)
			fxEvent:FireClient(player, "anvil", { Spot = spot })
			-- Personne ne garde l'enclume sans rien faire
			task.spawn(function()
				while e.forging == job do
					task.wait(2)
					if e.forging == job and (not alive(e) or profiles[player] ~= p or now() - p.struck > 75) then
						leaveAnvil(e)
						if profiles[player] == p then fxEvent:FireClient(player, "anvil", nil) end
					end
				end
			end)
			return true
		end
		function site.actions.smith(player, p, a)
			local w = p.town
			if not atForge(player) then return false, "La forge est trop loin." end
			if w.Anvil then return false, "Une lame attend déjà sur l'enclume." end
			if #w.Blades >= Config.MaxBlades then return false, "Ton râtelier est plein : fais fondre une épée." end
			if type(a) ~= "table" or not whole(a.Metal, 1, #Config.Metals) or not whole(a.Shape, 1, #Config.Shapes) or not whole(a.Color, 1, #Config.Colors) then return false, "Je ne comprends pas ce que tu veux." end
			local raw = type(a.Name) == "string" and utf8.len(a.Name) and string.match(string.gsub(a.Name, "%c", ""), "^%s*(.-)%s*$") or ""
			local length = utf8.len(raw) or 0
			if length < 2 or length > 20 then return false, "Donne-lui un nom de 2 à 20 lettres." end
			local metal, shape, color, cost = a.Metal, a.Shape, a.Color, Config.Metals[a.Metal].Cost
			local name = filterName(player, raw)
			if not name then return false, "Le nom n'a pas pu être vérifié, réessaie." end
			if string.find(name, "#", 1, true) then return false, "Ce nom n'est pas accepté par Roblox." end
			if profiles[player] ~= p or not p.ent or not alive(p.ent) then return false, "Réessaie." end
			if w.Anvil or not pay(player, cost) then return missing(cost) end
			w.Anvil = { Metal = metal, Shape = shape, Color = color, Name = name, Hits = 0, Score = 0, Steps = 4 }
			done(player, p)
			local ok, why = toAnvil(player, p)
			return true, ok and "Le feu est prêt." or why
		end
		function site.actions.anvil(player, p, on)
			if on == false then
				if p.ent then leaveAnvil(p.ent) end
				return true, "Ta lame t'attend sur l'enclume."
			end
			if not p.town.Anvil then return false, "Rien sur l'enclume." end
			if not atForge(player) then return false, "La forge est trop loin." end
			local ok, why = toAnvil(player, p)
			return ok, ok and "Au travail." or why
		end
		function site.actions.work(player, p, t)
			local w, e = p.town, p.ent
			local job = w.Anvil
			if not job or not e or not e.forging then return false, "Rien sur l'enclume." end
			-- Le temps annoncé ne peut pas dépasser celui qui s'est vraiment écoulé
			if type(t) ~= "number" or t ~= t or t < 0.2 or t > 60 or t > now() - p.struck + 1 then return false, "Geste manqué, recommence." end
			p.struck = now()
			local score = Config.ForgeScore(t, job.Hits + 1)
			job.Hits += 1
			job.Score += score * (Config.ForgeStep(job.Hits)).Points
			for other in pairs(profiles) do if other ~= player then fxEvent:FireClient(other, "smite", { Model = e.model, Score = score }) end end
			if job.Hits < Config.ForgeHits then
				p.dirty = true
				e.model:SetAttribute("Forge", (Config.ForgeStep(job.Hits + 1)).Id)
				sendState(player)
				return true, score
			end
			local quality = math.clamp(math.floor(job.Score + math.min(10, w.Smith * 2) + 0.5), 1, 100)
			w.Anvil = nil
			w.Smith += 1
			table.insert(w.Blades, { Metal = job.Metal, Shape = job.Shape, Color = job.Color, Name = job.Name, Quality = quality })
			w.Hold = #w.Blades
			p.weapon = "Epee"
			player:SetAttribute("Arme", "Epee")
			leaveAnvil(e)
			if quality >= 93 then fxEvent:FireAllClients("tell", player.DisplayName .. " a forgé un chef-d'œuvre : « " .. job.Name .. " »") end
			done(player, p)
			tell(player, "« " .. job.Name .. " » est née : lame " .. Config.Grade(quality) .. ", qualité " .. quality .. " / 100")
			return true, score
		end
		-- On change d'épée n'importe où, sauf en plein combat
		function site.actions.hold(player, p, i)
			local e = p.ent
			if not whole(i, 0, #p.town.Blades) then return false, "Épée inconnue." end
			if not e or not alive(e) or e.forging or e.asleep or p.jail or now() < (e.fought or -math.huge) + 5 then return false, "Pas en plein combat." end
			p.town.Hold = i
			if p.weapon ~= "Epee" then
				p.weapon = "Epee"
				player:SetAttribute("Arme", "Epee")
			end
			town.wield(e)
			return done(player, p, i == 0 and "Tu reprends ton ancienne épée." or "« " .. p.town.Blades[i].Name .. " » est à ta main.")
		end
		function site.actions.melt(player, p, i)
			local w = p.town
			if not atForge(player) then return false, "La forge est trop loin." end
			if not whole(i, 1, #w.Blades) then return false, "Épée inconnue." end
			local blade = table.remove(w.Blades, i)
			if w.Hold == i then w.Hold = 0 elseif w.Hold > i then w.Hold -= 1 end
			local iron = math.floor((Config.Metals[blade.Metal].Cost.Fer or 0) / 2)
			addRes(player, "Fer", iron)
			giveWeapon(p.ent, p.weapon)
			return done(player, p, "« " .. blade.Name .. " » retourne au feu. Tu récupères " .. iron .. " fer.")
		end
		-- Touches du joueur
		function site.actions.keys(player, p, map)
			local clean = town.keys(map)
			-- Deux actions ne peuvent pas partager une touche
			local used = {}
			for _, id in ipairs(Config.KeyOrder) do
				local key = clean[id] or Config.KeyActions[id][2]
				if used[key] then return false, "Cette touche sert déjà à : " .. used[key] .. "." end
				used[key] = Config.KeyActions[id][1]
			end
			p.keys = clean
			return done(player, p, "Touches enregistrées.")
		end
		function admin.slots(p)
			p.slots = Config.Slots
			return "Tes " .. Config.Slots .. " emplacements de techniques sont ouverts."
		end
		function admin.shops(p)
			p.town.PayDay, p.town.SearchAt, p.pillAt, p.town.BankDay = 0, 0, 0, math.min(p.town.BankDay, today() - 1)
			for _, id in ipairs(Config.PillOrder) do p.town.Pills[id] = Config.MaxPills end
			return "Solde, intérêts et librairie de nouveau prêts, bourse à pilules pleine."
		end
	end
end

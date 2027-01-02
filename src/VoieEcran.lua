--!nocheck
-- Écran du joueur : souffle, percée, déviation de Qi, factions et villages. Il montre et demande ; le serveur décide.
local TweenService, RunService, Workspace, Lighting, Debris = game:GetService("TweenService"), game:GetService("RunService"), game:GetService("Workspace"), game:GetService("Lighting"), game:GetService("Debris")
local Config = require(script.Parent:WaitForChild("Config"))
local C, F = require(script.Parent:WaitForChild("Cultivation")), require(script.Parent:WaitForChild("Factions"))
return function(ctx)
	local make, label, button, round, stroke, fx, gui, player = ctx.make, ctx.label, ctx.button, ctx.round, ctx.stroke, ctx.fx, ctx.gui, ctx.player
	local INK, PAPER, RED, GOLD, OFF, GREEN = ctx.INK, ctx.PAPER, ctx.RED, Color3.fromRGB(255, 205, 80), ctx.OFF, ctx.GREEN
	local MID = Enum.TextXAlignment.Center
	local function serverNow() return Workspace:GetServerTimeNow() end
	local function num(v) return (string.gsub(string.format("%.1f", v), "%.", ",")) end

	------------------------------------------------------------------
	-- Le souffle : une petite jauge, seulement quand elle sert
	------------------------------------------------------------------
	local live = {}
	local box = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -58), Size = UDim2.new(0, 340, 0, 62), BackgroundColor3 = INK, BackgroundTransparency = 0.35, Visible = false }, gui)
	round(box, 8)
	local title = label({ Position = UDim2.new(0, 10, 0, 5), Size = UDim2.new(1, -20, 0, 18), Text = "", TextSize = 14, TextXAlignment = MID }, box)
	local back = make("Frame", { Position = UDim2.new(0, 12, 0, 27), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = OFF, BorderSizePixel = 0 }, box)
	round(back, 3)
	local fill = make("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, back)
	round(fill, 3)
	local under = label({ Position = UDim2.new(0, 10, 0, 37), Size = UDim2.new(1, -20, 0, 18), Text = "", TextSize = 12, Font = Enum.Font.Gotham, TextXAlignment = MID }, box)
	local go = button({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -128), Size = UDim2.new(0, 240, 0, 40), Text = "", BackgroundColor3 = Color3.fromRGB(170, 120, 30), Visible = false }, gui)
	-- Tout en bas, sous le personnage. Au doigt, un peu à gauche : les boutons gardent leur coin
	local function seat()
		local finger = ctx.touch()
		local x = finger and -80 or 0
		box.Position, go.Position = UDim2.new(0.5, x, 1, finger and -8 or -58), UDim2.new(0.5, x, 1, finger and -62 or -128)
	end
	local trial
	local function sickness()
		local out = {}
		if (live.Injury or 0) >= 1 then table.insert(out, "déviation " .. math.ceil(live.Injury)) end
		if (live.Toxicity or 0) >= 1 then table.insert(out, "toxicité " .. math.ceil(live.Toxicity)) end
		return table.concat(out, "   ·   ")
	end
	local red = make("ColorCorrectionEffect", { Name = "MurimDeviation", TintColor = Color3.new(1, 1, 1), Enabled = false }, Lighting)
	local blur = make("BlurEffect", { Name = "MurimTrouble", Size = 0, Enabled = false }, Lighting)
	local function draw()
		seat()
		local sitting = player:GetAttribute("Medite") and live.Realm ~= nil
		local sick = sickness()
		box.Visible = (sitting or sick ~= "") and not trial
		go.Visible = sitting and live.Peak and live.Realm < C.MaxRealm and not trial or false
		if live.Realm then
			local need = C.Realms[live.Realm].Xp[live.Stage]
			title.Text = C.Rank(live)
			fill.Size = UDim2.new(math.clamp(live.Xp / need, 0, 1), 0, 1, 0)
			fill.BackgroundColor3 = (live.Epiphany or 0) > serverNow() and GOLD or C.Realms[live.Realm].Color
			local parts = {}
			if live.Peak then table.insert(parts, "Au bord de la percée") elseif live.Rate then table.insert(parts, math.floor(live.Xp) .. " / " .. need .. "   (+" .. num(live.Rate) .. " par seconde)") end
			if live.Zone and sitting then table.insert(parts, live.Zone .. " ×" .. num(live.Mult)) end
			if sitting and (live.Tide or 1) > 1 then table.insert(parts, (live.Pole == "Yin" and "Yin de la nuit ×" or "Yang du jour ×") .. (string.gsub(string.format("%.2f", live.Tide), "%.", ","))) end
			if sick ~= "" then table.insert(parts, sick) end
			under.Text = table.concat(parts, "   ·   ")
		end
		go.Text = ctx.keyed("Tenter la percée   [Percee]")
		-- Le Qi dévie : la vue se trouble et rougit
		local bad = math.clamp(((live.Injury or 0) - C.InjuryBad + 10) / 60, 0, 1)
		red.Enabled, blur.Enabled = bad > 0, bad > 0
		red.TintColor, blur.Size = Color3.new(1, 1 - bad * 0.45, 1 - bad * 0.45), bad * 9
	end
	function fx.voie(d)
		live = d
		local cult = ctx.state().Cult
		if cult then for _, k in ipairs({ "Realm", "Stage", "Xp", "Injury", "Toxicity" }) do cult[k] = d[k] end end
		draw()
	end
	player:GetAttributeChangedSignal("Medite"):Connect(draw)

	------------------------------------------------------------------
	-- La percée : un cercle se referme, on respire quand il touche l'anneau
	------------------------------------------------------------------
	local stage = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.42, 0), Size = UDim2.new(0, 420, 0, 420), BackgroundTransparency = 1, Visible = false }, gui)
	local function circle(size, color, thick)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1 }, stage)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		return f, make("UIStroke", { Color = color, Thickness = thick }, f)
	end
	local ring, ringLine = circle(120, PAPER, 5)
	local wave, waveLine = circle(360, GOLD, 4)
	local press = button({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 104, 0, 104), Text = "", TextSize = 15, BackgroundColor3 = INK, BackgroundTransparency = 0.4 }, stage)
	press:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	local head = label({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0, 560, 0, 44), Text = "", TextSize = 17, TextXAlignment = MID, TextStrokeTransparency = 0.3 }, stage)
	local dots = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.new(0, 300, 0, 18), BackgroundTransparency = 1 }, stage)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8) }, dots)
	local function breathe()
		if not trial or os.clock() < (trial.Again or 0) then return end
		trial.Again = os.clock() + 0.25
		ctx.send("souffle", serverNow())
	end
	press.MouseButton1Down:Connect(breathe)
	function ctx.ACTIONS.Percee() if trial then breathe() elseif ctx.free() then ctx.send("percee") end end
	function ctx.ACTIONS.Jauger() if ctx.free() then ctx.send("jauger") end end
	go.Activated:Connect(function() ctx.send("percee") end)
	function fx.epreuve(d)
		trial = d
		stage.Visible = d ~= nil
		for _, c in ipairs(dots:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		if d then
			if d.Title then ctx.setPanel(nil) end
			d.Dots = {}
			for i = 1, #d.Beats do
				d.Dots[i] = make("Frame", { Size = UDim2.new(0, 16, 0, 16), BackgroundColor3 = OFF, LayoutOrder = i }, dots)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, d.Dots[i])
			end
			head.Text = ctx.keyed(d.Title or "Vers « " .. C.Realms[d.Realm].Name .. " » : respire ([Percee]) quand le cercle touche l'anneau\n" .. d.Need .. " souffles justes sur " .. #d.Beats .. ". Ne bouge pas.")
			press.Text = ctx.keyed("[Percee]")
		end
		draw()
	end
	function fx.souffle(d)
		if not trial then return end
		local dot = trial.Dots[d.I]
		if dot then dot.BackgroundColor3 = d.Good and GREEN or RED end
		ringLine.Color = d.Good and GREEN or RED
		task.delay(0.25, function() ringLine.Color = PAPER end)
	end
	RunService.RenderStepped:Connect(function()
		if not trial then return end
		local dt = serverNow() - trial.At
		local i = 1
		while trial.Beats[i] and dt > trial.Beats[i] + trial.Window do
			if trial.Dots[i].BackgroundColor3 == OFF then trial.Dots[i].BackgroundColor3 = RED end
			i += 1
		end
		local beat = trial.Beats[i]
		wave.Visible = beat ~= nil
		if beat then
			local left = beat - dt
			local size = 120 + math.clamp(left / 1.4, -0.25, 1) * 240
			wave.Size = UDim2.new(0, size, 0, size)
			waveLine.Color = math.abs(left) <= trial.Window and GREEN or GOLD
		end
	end)

	------------------------------------------------------------------
	-- Lumières : percée, épiphanie, déviation
	------------------------------------------------------------------
	local function rootOf(model) return model and model:FindFirstChild("HumanoidRootPart") end
	local function sparks(model, name, colors, seconds, rate, extra)
		local root = rootOf(model)
		if not root then return end
		local old = root:FindFirstChild(name)
		if old then old:Destroy() end
		local at = make("Attachment", { Name = name, Position = Vector3.new(0, -1, 0) }, root)
		local props = {
			Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(colors[1], colors[2]), LightEmission = 0.9, Rate = rate, Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(4, 9),
			SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) }), Acceleration = Vector3.new(0, 4, 0),
		}
		for k, v in pairs(extra or {}) do props[k] = v end
		local p = make("ParticleEmitter", props, at)
		task.delay(seconds, function() if p.Parent then p.Enabled = false end end)
		Debris:AddItem(at, seconds + 2)
		return at
	end
	function fx.epiphanie(model, seconds)
		local at = sparks(model, "Epiphanie", { GOLD, PAPER }, seconds, 26)
		if at then make("PointLight", { Color = GOLD, Range = 16, Brightness = 1.6 }, at) end
	end
	function fx.deviation(model)
		sparks(model, "Deviation", { Color3.fromRGB(150, 10, 20), INK }, 1.2, 70, { LightEmission = 0.1 })
		local root = rootOf(model)
		if root then fx.ring(root.Position, Color3.fromRGB(170, 20, 30), 12, 1, 0.6) end
		if model == player.Character then fx.shake(1.2) end
	end
	function fx.percee(model, marrow)
		local root = rootOf(model)
		if not root then return end
		if marrow then
			-- Purification de la moelle : ce qui était mauvais sort par la peau
			sparks(model, "Moelle", { Color3.fromRGB(20, 16, 18), Color3.fromRGB(50, 38, 34) }, 3, 60, { LightEmission = 0, Texture = "rbxasset://textures/particles/smoke_main.dds", Acceleration = Vector3.new(0, -9, 0), Speed = NumberRange.new(1, 3) })
			task.wait(2.2)
		end
		sparks(model, "Percee", { GOLD, PAPER }, 2, 90)
		for i = 0, 3 do
			if root.Parent then fx.ring(root.Position - Vector3.new(0, 2.6, 0), i % 2 == 0 and GOLD or PAPER, 2, 26 + i * 8, 0.9) end
			task.wait(0.22)
		end
		if not root.Parent then return end
		local pillar = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.55, Shape = Enum.PartType.Cylinder, Size = Vector3.new(90, 5, 5), CFrame = CFrame.new(root.Position + Vector3.new(0, 42, 0)) * CFrame.Angles(0, 0, math.pi / 2) }, Workspace)
		TweenService:Create(pillar, TweenInfo.new(1.6), { Transparency = 1, Size = Vector3.new(120, 0.4, 0.4) }):Play()
		Debris:AddItem(pillar, 1.7)
		if model == player.Character then fx.shake(1.4) end
	end
	function fx.royaume(realm) fx.announce(C.Realms[realm].Name, C.Realms[realm].Text) end
	function fx.jauge(d)
		local top = d.Model and d.Model:FindFirstChild("Head")
		if not top then return end
		local bb = make("BillboardGui", { Size = UDim2.new(0, 320, 0, 44), StudsOffset = Vector3.new(0, 3.4, 0), AlwaysOnTop = true }, top)
		label({ Size = UDim2.new(1, 0, 1, 0), Text = d.Text, TextSize = 15, TextXAlignment = MID, TextStrokeTransparency = 0.2, TextColor3 = d.Kind == "Insondable" and Color3.fromRGB(255, 90, 80) or d.Kind == "Exact" and GOLD or PAPER }, bb)
		Debris:AddItem(bb, 3.5)
	end

	------------------------------------------------------------------
	-- Raids
	------------------------------------------------------------------
	local raid
	local alarm = label({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 64), Size = UDim2.new(0, 460, 0, 28), Text = "", TextSize = 15, TextXAlignment = MID, BackgroundTransparency = 0.3, BackgroundColor3 = Color3.fromRGB(110, 26, 26), Visible = false }, gui)
	round(alarm, 6)
	function fx.raid(d)
		raid = d
		alarm.Visible = d ~= nil
		if d then fx.announce(d.Name, d.Mine and "Les tiens viennent chercher le tribut" or d.By .. " vient chercher le tribut") end
	end
	task.spawn(function()
		while true do
			task.wait(0.5)
			if raid then
				local left = math.ceil(raid.Until - serverNow())
				alarm.Text = raid.Name .. (raid.Mine and " : tiens la place " or " : repousse les pillards ") .. math.max(0, left) .. " s"
				if left < -8 then fx.raid(nil) end
			elseif go.Visible or box.Visible then
				draw()
			end
		end
	end)

	------------------------------------------------------------------
	-- Registre d'une faction, ancien d'un village
	------------------------------------------------------------------
	local big, ask = ctx.big, ctx.ask
	local viewed, village = "Shaolin", F.Fiefs[1].Id
	local reg = ctx.panel("faction", "Registre")
	local function mine() return ctx.state().Faction end
	reg.note(90, function()
		local d, f = F.ById[viewed], mine()
		if f and f.Id == viewed then
			local nextRank = f.Rank < 5 and f.Rank + 1 or nil
			return d.Name .. "\nTu es : " .. F.RankName(viewed, f.Rank) .. "   ·   " .. f.Merit .. " de mérite" .. (nextRank and "\nEnsuite : " .. F.RankName(viewed, nextRank) .. ", à " .. F.Merit[nextRank] .. " de mérite et « " .. C.Realms[F.Realm[nextRank]].Name .. " »" .. (nextRank == 5 and ", puis en battant " .. Config.Arts[viewed].Master or "") or "\nPlus personne n'est au-dessus de toi.")
		end
		return d.Name .. "\n" .. (F.Outlaw[viewed] and "On vit du tribut des villages, et on ne demande pas ton passé. Les autres sectes, si." or "On protège les villages alentour. Il faut " .. F.JoinFame .. " de réputation et un nom propre.")
	end)
	big(reg, function()
		if mine() then return nil end
		local s = ctx.state()
		local q = s.Quests
		if not q or not Config.Entries[viewed] or q.Passe[viewed] or (s.Arts or {})[viewed] then return "Écrire mon nom : " .. F.RankName(viewed, 1) end
		local e = q.Entree
		if not e or e.Id ~= viewed then return "Demander l'épreuve d'entrée" end
		local step = Config.Entries[viewed][e.Step]
		return step and step.Do == "Donner" and "Donner : " .. Config.CostText(step.Give) or step and "Épreuve en cours : " .. step.Text or "Écrire mon nom : " .. F.RankName(viewed, 1)
	end, RED, function() ask(reg, "join", viewed) end)
	big(reg, function() local f = mine() return f and f.Id == viewed and "Toucher ma solde du jour   (+" .. F.Wage[f.Rank] .. " or)" or nil end, OFF, function() ask(reg, "wage") end)
	big(reg, function() local f = mine() return f and f.Id == viewed and "Appeler mes hommes" .. (f.Rank < 4 and "   (au rang de " .. F.RankName(f.Id, 4) .. ")" or "") or nil end, OFF, function() ask(reg, "call") end)
	big(reg, function() return (mine() and mine().Id == viewed or ctx.state().Sect) and "Disciples directs et affiliation" or nil end, OFF, function() fx.lignee(viewed) end)
	big(reg, function() local f = mine() return viewed == "Culte" and f and (f.Id == "Culte" or (ctx.state().Spy or {}).Mole) and "Parler aux Ombres du Culte" or nil end, Color3.fromRGB(110, 40, 90), function() fx.openNet("Culte") end)
	local sure = 0
	big(reg, function() local f = mine() return f and (os.clock() < sure and "Sûr ? Ils te chercheront. Clique encore." or "Quitter " .. F.ById[f.Id].Name) or nil end, OFF, function()
		if os.clock() < sure then
			sure = 0
			ask(reg, "quit")
		else
			sure = os.clock() + 4
			reg.refresh()
		end
	end)
	reg.title("Ce qui rapporte du mérite")
	reg.note(76, function()
		if F.Outlaw[viewed] then return "·  Rançonner un village (+" .. F.Raise.Tribut .. ")\n·  Tenir pendant un raid des tiens (+" .. F.Raise.Raid .. ")\n·  Battre un autre maître en défi (+" .. F.Raise.Maitre .. ")" end
		return "·  Sauver un village d'un raid (+" .. F.Raise.Raid .. ", double si ta faction y veille)\n·  Battre bandits et fidèles du culte (+" .. F.Raise.Ennemi .. ")\n·  Battre un autre maître en défi (+" .. F.Raise.Maitre .. ")"
	end)

	local elder = ctx.panel("fief", "L'ancien du village")
	elder.note(74, function()
		local f, s = F.Fief[village], ctx.state()
		return f.Name .. "\nProtecteur : " .. F.ById[f.Guard].Name .. ((s.Fiefs or {})[f.Id] and ", et ta secte" or "") .. "\nMenace : " .. F.ById[f.Threat].Name
	end)
	elder.note(44, function() return "« Ils viennent quand ça leur chante. Trois hommes, une lance, et la moitié de la récolte. »" end)
	big(elder, function()
		if (ctx.state().Fiefs or {})[village] then return nil end
		return "Prendre ce village sous ma protection\nIl faut ta propre secte, un terrain, et avoir repoussé un raid ici"
	end, Color3.fromRGB(56, 96, 80), function() ask(elder, "protect", village) end)
	big(elder, function()
		local since = (ctx.state().Fiefs or {})[village]
		return since and "Percevoir le tribut   (" .. F.Tribute(since, os.time()) .. " / " .. F.TributeMax .. " or)" or nil
	end, Color3.fromRGB(56, 96, 80), function() ask(elder, "tribute", village) end)
	big(elder, function()
		local f = mine()
		return f and F.Outlaw[f.Id] and "Exiger un tribut   (+" .. F.RacketGold[f.Rank] .. " or)\nPrime sur ta tête, réputation perdue, et les protecteurs arrivent" or nil
	end, RED, function() ask(elder, "racket", village) end)
	function fx.panneau(which, id)
		if which == "faction" and F.ById[id] then viewed = id elseif which == "fief" and F.Fief[id] then village = id else return end
		if ctx.free() then ctx.setPanel(which) end
	end
	-- La plaque d'identité : une tablette de bois, montrée quelques secondes
	function fx.plaque(d)
		local house = F.ById[d.Id]
		if not house then return end
		local old = gui:FindFirstChild("Plaque")
		if old then old:Destroy() end
		local card = make("Frame", { Name = "Plaque", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 200, 0.42, 0), Size = UDim2.new(0, 150, 0, 236), BackgroundColor3 = Color3.fromRGB(74, 48, 32), BorderSizePixel = 0, ZIndex = 6 }, gui)
		round(card, 14)
		stroke(card, GOLD, 2)
		local band = make("Frame", { Position = UDim2.new(0, 10, 0, 10), Size = UDim2.new(1, -20, 1, -20), BackgroundColor3 = house.Color:Lerp(Color3.fromRGB(30, 20, 16), 0.6), BorderSizePixel = 0, ZIndex = 6 }, card)
		round(band, 10)
		label({ Position = UDim2.new(0, 0, 0, 12), Size = UDim2.new(1, 0, 0, 84), Text = Config.EmblemImage(d.Id) and "" or house.Glyph, TextSize = 70, TextColor3 = GOLD, TextXAlignment = MID, ZIndex = 7 }, band)
		if Config.EmblemImage(d.Id) then make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.new(0, 84, 0, 84), BackgroundTransparency = 1, Image = Config.EmblemImage(d.Id), ScaleType = Enum.ScaleType.Fit, ZIndex = 7 }, band)) end
		label({ Position = UDim2.new(0, 6, 0, 104), Size = UDim2.new(1, -12, 0, 36), Text = house.Name, TextSize = 14, TextWrapped = true, TextXAlignment = MID, ZIndex = 7 }, band)
		label({ Position = UDim2.new(0, 6, 0, 144), Size = UDim2.new(1, -12, 0, 24), Text = F.RankName(d.Id, d.Rank), TextSize = 16, TextColor3 = GOLD, TextXAlignment = MID, ZIndex = 7 }, band)
		label({ Position = UDim2.new(0, 6, 0, 176), Size = UDim2.new(1, -12, 0, 22), Text = player.DisplayName, TextSize = 14, Font = Enum.Font.Gotham, TextXAlignment = MID, ZIndex = 7 }, band)
		TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(1, -24, 0.42, 0) }):Play()
		task.delay(3.6, function()
			if not card.Parent then return end
			TweenService:Create(card, TweenInfo.new(0.3), { Position = UDim2.new(1, 200, 0.42, 0) }):Play()
			Debris:AddItem(card, 0.4)
		end)
	end
	function fx.serment(d) fx.announce(F.ById[d.Id].Name, "Te voilà " .. d.Rank) end
	function fx.chef(d) fx.announce(d.Name, "Ils s'agenouillent tous. Même ceux qui te détestent.") end
end

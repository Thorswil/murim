	-- Devant l'enclume : le personnage est torse nu sous son tablier, et chaque geste se joue
	local smiting = {} -- [Model] = heure du dernier coup
	local function smithPose(kind, u, t)
		local k = u < 0.08 and u / 0.08 or u < 0.2 and 1 or math.max(0, 1 - (u - 0.2) / 0.3) -- 1 : au bout du geste
		local function mix(a, b) return a + (b - a) * k end
		if kind == "Marteau" then
			return { RS = { mix(152, 46), 0, mix(8, -8) }, RE = { mix(42, 6) }, LS = { 44, 0, 14 }, LE = { 34 }, W = { mix(4, -16), mix(-10, 4) }, N = { -12 } }
		elseif kind == "Chauffe" then
			local pump = math.sin(t * 6)
			return { RS = { 58 + 24 * pump, 0, 10 }, RE = { 30 - 18 * pump }, LS = { 30, 0, -10 }, LE = { 40 }, W = { -8 - 5 * pump, -22 }, N = { -8, -14 } }
		elseif kind == "Trempe" then
			return { RS = { mix(72, 34), 0, -6 }, RE = { mix(30, 4) }, LS = { mix(66, 36), 0, 6 }, LE = { mix(34, 6) }, W = { mix(-4, -24), 28 }, N = { -10, 12 } }
		end
		local rub = math.sin(t * 7)
		return { RS = { 56 + 14 * rub, 0, -16 }, RE = { 34 - 16 * rub }, LS = { 54, 0, 16 }, LE = { 40 }, W = { -14 - 2 * rub }, N = { -16 } }
	end
	local wasForging = {}
	RunService.Stepped:Connect(function()
		for _, other in ipairs(Players:GetPlayers()) do
			local model = other.Character
			local kind = model and model:GetAttribute("Forge")
			if kind then
				wasForging[model] = true
				applyPose(model, smithPose(kind, os.clock() - (smiting[model] or 0), os.clock()), 1)
			elseif model and wasForging[model] then
				wasForging[model], smiting[model] = nil, nil
				relax(model)
			end
		end
	end)
	function fx.smite(d)
		if not d.Model or not d.Model.Parent then return end
		smiting[d.Model] = os.clock()
		local root = d.Model:FindFirstChild("HumanoidRootPart")
		if root and near(root.Position) then fx.spark({ Pos = root.Position + root.CFrame.LookVector * 2.6, Perfect = d.Score > 0.9 }) end
	end

	local work -- séance en cours
	local function sound(id, speed, volume)
		local s = make("Sound", { SoundId = "rbxasset://sounds/" .. id, PlaybackSpeed = speed, Volume = volume or 0.5 }, gui)
		s:Play()
		Debris:AddItem(s, 3)
	end
	local function endWork()
		local w = work
		if not w then return end
		work = nil
		RunService:UnbindFromRenderStep("MurimForge")
		for _, c in ipairs(w.Links) do c:Disconnect() end
		w.Box:Destroy()
		w.Bar:Destroy()
		player.CameraMinZoomDistance = w.Zoom
		camera.FieldOfView = w.View
		flag.placing = false
		game:GetService("ProximityPromptService").Enabled = true
		camera.CameraType = Enum.CameraType.Custom
	end
	function fx.anvil(d)
		endWork()
		local job = d and state.Town and state.Town.Anvil
		if not job then return end
		setPanel(nil)
		flag.placing = true
		game:GetService("ProximityPromptService").Enabled = false
		local place, metal = Config.Anvils[d.Spot], Config.Metals[job.Metal].Color
		local i, since, shown, holding, wait = job.Hits + 1, os.clock(), 0, false, false
		local EMBER, WHITE = Color3.fromRGB(255, 96, 30), Color3.fromRGB(255, 226, 150)

		local box = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.94, 0, 0, 118), BackgroundColor3 = INK, BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 15 }, gui)
		make("UISizeConstraint", { MaxSize = Vector2.new(520, 118) }, box)
		round(box, 10)
		local title = label({ Position = UDim2.new(0, 16, 0, 10), Size = UDim2.new(1, -130, 0, 22), Text = "", TextSize = 18, TextColor3 = Color3.fromRGB(255, 190, 120), ZIndex = 16 }, box)
		local quit = button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), Size = UDim2.new(0, 96, 0, 28), Text = "Arrêter", TextSize = 13, ZIndex = 16 }, box)
		local track = make("Frame", { Position = UDim2.new(0, 16, 0, 44), Size = UDim2.new(1, -32, 0, 24), BackgroundColor3 = Color3.fromRGB(74, 60, 62), BorderSizePixel = 0, ZIndex = 16 }, box)
		round(track, 6)
		local warm = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0.26, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(190, 92, 40), BorderSizePixel = 0, ZIndex = 17 }, track)
		local hot = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0.12, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 214, 110), BorderSizePixel = 0, ZIndex = 18 }, track)
		local cursor = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 5, 1, 14), BackgroundColor3 = PAPER, BorderSizePixel = 0, ZIndex = 19 }, track)
		round(cursor, 3)
		local tip = label({ Position = UDim2.new(0, 16, 0, 76), Size = UDim2.new(1, -32, 0, 36), Text = "", TextSize = 14, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 16 }, box)
		local bar = make("Part", { Name = "Ebauche", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Size = Vector3.new(1.4, 0.36, 0.5) }, fxFolder)
		work = { Links = {}, Box = box, Bar = bar, Zoom = player.CameraMinZoomDistance, View = camera.FieldOfView }
		-- On sort de la première personne pour voir tout son personnage
		player.CameraMinZoomDistance = math.min(12, player.CameraMaxZoomDistance)
		local mine = work

		local function setup()
			local step, k = Config.ForgeStep(i)
			title.Text = "« " .. job.Name .. " »  ·  " .. step.Name .. (step.Hits > 1 and "  " .. k .. " / " .. step.Hits or "")
			tip.Text, tip.TextColor3 = step.Text .. "\nClic, doigt ou Espace", PAPER
			warm.Position, hot.Position = UDim2.new(Config.ForgeZone(i), 0, 0, 0), UDim2.new(Config.ForgeZone(i), 0, 0, 0)
			since, shown, holding, wait = os.clock(), 0, false, false
		end
		-- La pièce de métal change de place, de forme et de couleur au fil du travail
		local function draw()
			local step, k = Config.ForgeStep(math.min(i, Config.ForgeHits))
			local at = Config.ForgeAt(shown, math.min(i, Config.ForgeHits))
			local f = step.Id == "Chauffe" and 0 or step.Id == "Marteau" and (k - 1) / 6 or 1
			bar.Size = Vector3.new(1.4 + 1.7 * f, 0.36 - 0.24 * f, 0.5 - 0.12 * f)
			local side = CFrame.lookAt(place.Stand, Vector3.new(place.Anvil.X, place.Stand.Y, place.Anvil.Z)).Rotation
			bar.CFrame = side + (step.Id == "Chauffe" and place.Fire or step.Id == "Trempe" and wait and place.Bucket or place.Anvil)
			local heat = step.Id == "Chauffe" and (holding and at or wait and at or 0) or step.Id == "Marteau" and 0.8 - 0.05 * k or step.Id == "Trempe" and at * 0.9 or 0
			bar.Material = heat > 0.25 and Enum.Material.Neon or Enum.Material.Metal
			bar.Color = heat > 0.6 and EMBER:Lerp(WHITE, (heat - 0.6) / 0.4) or metal:Lerp(EMBER, heat / 0.6)
		end
		local function act()
			if work ~= mine or wait or shown < 0.3 then return end
			wait = true
			-- On note exactement la position affichée au moment de l'appui
			local step, t = Config.ForgeStep(i), shown
			local score = Config.ForgeScore(t, i)
			cursor.Position = UDim2.new(Config.ForgeAt(t, i), 0, 0.5, 0)
			tip.Text = score > 0.9 and "Parfait !" or score > 0.6 and "Bon geste." or score > 0.25 and "Un peu à côté…" or "Raté. Le métal gémit."
			tip.TextColor3 = score > 0.9 and Color3.fromRGB(255, 220, 120) or score > 0.6 and Color3.fromRGB(150, 230, 165) or Color3.fromRGB(255, 150, 130)
			if player.Character then smiting[player.Character] = os.clock() end
			if step.Id == "Marteau" then
				sound("electronicpingshort.wav", 0.42 + 0.1 * score, 0.5)
				sound("snap.mp3", 0.7, 0.6)
				fx.spark({ Pos = place.Anvil + Vector3.new(0, 0.3, 0), Perfect = score > 0.9 })
			elseif step.Id == "Trempe" then
				sound("impact_water.mp3", 1.1, 0.7)
				local steam = make("Attachment", {}, bar)
				local cloud = make("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(PAPER), Rate = 0, Lifetime = NumberRange.new(1, 1.8), Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(25, 25), EmissionDirection = Enum.NormalId.Top,
					Size = NumberSequence.new(0.6, 3), Transparency = NumberSequence.new(0.5, 1) }, steam)
				task.defer(function() cloud:Emit(28) end)
			elseif step.Id == "Aiguise" then
				sound("unsheath.wav", 1.2, 0.5)
				fx.spark({ Pos = place.Anvil + Vector3.new(0, 0.3, 0), Perfect = score > 0.9 })
			end
			task.spawn(function()
				local began = os.clock()
				local ok, success, text = pcall(function() return workshop:InvokeServer("work", t) end)
				if work ~= mine then return end
				if ok and success then i += 1 else tip.Text = type(text) == "string" and text or "Le serveur n'a pas répondu, recommence." end
				task.wait(math.max(0, 0.6 - (os.clock() - began)))
				if work ~= mine then return end
				if i > Config.ForgeHits then endWork() else setup() end
			end)
		end
		local function isPress(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space end
		table.insert(mine.Links, UserInputService.InputBegan:Connect(function(input, processed)
			if not isPress(input) or processed and input.KeyCode ~= Enum.KeyCode.Space or wait then return end
			if Config.ForgeStep(i).Id == "Chauffe" then holding, since = true, os.clock() else act() end
		end))
		table.insert(mine.Links, UserInputService.InputEnded:Connect(function(input)
			if not isPress(input) or not holding or wait then return end
			if shown < 0.3 then holding = false else act() end
			holding = false
		end))
		quit.Activated:Connect(function()
			endWork()
			local ok, _, text = pcall(function() return workshop:InvokeServer("anvil", false) end)
			tell(ok and text or "Le serveur n'a pas répondu.")
		end)
		RunService:BindToRenderStep("MurimForge", Enum.RenderPriority.Camera.Value + 3, function()
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = CFrame.lookAt(place.Cam, place.Anvil + Vector3.new(0, -1.1, 0) + (place.Stand - place.Anvil) * 0.5)
			camera.Focus, camera.FieldOfView = CFrame.new(place.Stand), 62
			for _, q in ipairs(player.Character and player.Character:GetDescendants() or {}) do if q:IsA("BasePart") then q.LocalTransparencyModifier = 0 end end
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
			if not wait and i <= Config.ForgeHits then
				local step = Config.ForgeStep(i)
				shown = step.Id == "Chauffe" and not holding and 0 or os.clock() - since
				if step.Id == "Trempe" and shown > 4.6 then since = os.clock() end -- refroidie : on la remet au feu
				if shown > 50 then since = os.clock() end
				cursor.Position = UDim2.new(Config.ForgeAt(shown, i), 0, 0.5, 0)
			end
			draw()
		end)
		setup()
	end

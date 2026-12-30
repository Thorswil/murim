-- Écran du joueur : poser le terrain, les bâtiments, les décorations. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
return function(S)
local player, Config, workshop, arena, camera, INK, RED, GREY, KEYCOLOR = S.player, S.Config, S.workshop, S.arena, S.camera, S.INK, S.RED, S.GREY, S.KEYCOLOR
local state, flag, make, round, label, button, gui, myRoot, tell = S.state, S.flag, S.make, S.round, S.label, S.button, S.gui, S.myRoot, S.tell
local setPanel, plan = S.setPanel, S.plan

------------------------------------------------------------------
-- Placer : le terrain, les bâtiments, les décorations
------------------------------------------------------------------
do
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	-- « Sol » est la cour du dojo : loin d'elle, le téléphone ne l'a pas. Le terrain suffit, elle s'ajoute quand elle arrive.
	local function floor()
		local list = { Workspace.Terrain }
		for _, o in ipairs(arena:GetChildren()) do if o.Name == "Sol" then table.insert(list, o) end end
		params.FilterDescendantsInstances = list
	end
	floor()
	arena.ChildAdded:Connect(function(o) if o.Name == "Sol" then floor() end end)
	params.IgnoreWater = true
	local function ground(x, z)
		local hit = Workspace:Raycast(Vector3.new(x, 900, z), Vector3.new(0, -1000, 0), params)
		return hit and hit.Position.Y or nil
	end
	local GREEN, NO = Color3.fromRGB(90, 220, 130), Color3.fromRGB(235, 70, 60)
	local tool -- outil en cours : { Choices, Frame, Model, Info }

	local function finish()
		flag.placing = false
		game:GetService("ProximityPromptService").Enabled = true
		RunService:UnbindFromRenderStep("MurimTerrain")
		if tool then
			tool.Model:Destroy()
			tool.Frame:Destroy()
		end
		tool = nil
	end
	local busy = false
	local function send(kind, arg)
		if busy then return false end
		busy = true
		local ok, success, text = pcall(function() return workshop:InvokeServer(kind, arg) end)
		busy = false
		tell(ok and text or "Le serveur n'a pas répondu.")
		return ok and success
	end
	-- Ouvre un outil avec sa barre de boutons. choices : { texte, touche, couleur, action }
	local function open(choices, step)
		if tool then finish() end
		setPanel(nil)
		if not myRoot() then return end
		flag.placing = true
		game:GetService("ProximityPromptService").Enabled = false -- E sert à poser
		local frame = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -64), Size = UDim2.new(0, 470, 0, 78), BackgroundColor3 = INK, BackgroundTransparency = 0.15, BorderSizePixel = 0 }, gui)
		round(frame, 8)
		local info = label({ Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -20, 0, 26), Text = "", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center }, frame)
		local mine = { Choices = choices, Frame = frame, Info = info, Model = make("Model", { Name = "Placement" }, Workspace) }
		tool = mine
		for i, c in ipairs(choices) do
			local b = button({ Position = UDim2.new((i - 1) / #choices, 6, 0, 34), Size = UDim2.new(1 / #choices, -12, 0, 36), Text = c[1] .. " (" .. c[2].Name .. ")", BackgroundColor3 = c[3] }, frame)
			b.Activated:Connect(c[4])
		end
		RunService:BindToRenderStep("MurimTerrain", Enum.RenderPriority.Camera.Value + 2, function()
			local root = myRoot()
			if root then step(mine, root) else finish() end
		end)
	end
	local function shape(owner, size, offset)
		local p = make("Part", {
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Transparency = 0.6, Size = size,
		}, owner.Model)
		return { Part = p, Offset = offset }
	end
	local function show(owner, shapes, cf, fine, text)
		for _, p in ipairs(shapes) do
			p.Part.CFrame = cf * p.Offset
			p.Part.Color = fine and GREEN or NO
		end
		owner.Info.Text = text
		owner.Info.TextColor3 = fine and GREEN or Color3.fromRGB(255, 150, 130)
	end
	local function heading(root)
		local look = camera.CFrame.LookVector
		look = Vector3.new(look.X, 0, look.Z)
		return look.Magnitude > 0.05 and look.Unit or root.CFrame.LookVector
	end

	-- Le terrain de la secte
	function plan.land()
		local start = myRoot()
		if not start then return end
		local half = Config.LandHalf[state.Size or 1]
		local look = start.CFrame.LookVector
		local turn = math.floor(math.deg(math.atan2(-look.X, -look.Z)) / 15 + 0.5) * 15 + 180
		local spot, shapes
		local nextCheck, height, fine, text = 0, nil, false, ""
		open({
			{ "Installer", Enum.KeyCode.E, RED, function() if spot and send("settle", spot) then finish() end end },
			{ "Tourner", Enum.KeyCode.R, KEYCOLOR.L, function() turn += 15 end },
			{ "Annuler", Enum.KeyCode.X, GREY, finish },
		}, function(owner, root)
			if not shapes then
				shapes = { shape(owner, Vector3.new(half * 2, 1, half * 2), CFrame.new()), shape(owner, Vector3.new(16, 1.4, 14), CFrame.new(0, 0, -half - 7)) }
				-- Quatre murs de lumière et un grand poteau à chaque coin, visibles de loin
				for side = 0, 3 do
					local turnTo = CFrame.Angles(0, side * math.pi / 2, 0)
					table.insert(shapes, shape(owner, Vector3.new(half * 2, 9, 0.5), turnTo * CFrame.new(0, 1, -half)))
					table.insert(shapes, shape(owner, Vector3.new(1.8, 44, 1.8), turnTo * CFrame.new(-half, 12, -half)))
				end
			end
			local at = root.Position + heading(root) * (half + 30)
			spot = { X = math.floor(at.X), Z = math.floor(at.Z), Turn = turn % 360 }
			if os.clock() >= nextCheck then
				nextCheck = os.clock() + 0.15
				local others = {}
				local hqs = arena:FindFirstChild("Sieges")
				for _, hq in ipairs(hqs and hqs:GetChildren() or {}) do
					if hq.Name ~= "QG_" .. player.UserId and hq:GetAttribute("X") then
						table.insert(others, { X = hq:GetAttribute("X"), Z = hq:GetAttribute("Z"), Half = hq:GetAttribute("Half") })
					end
				end
				local y, reason = Config.CheckLand({ X = spot.X, Z = spot.Z, Turn = spot.Turn, Half = half }, ground, others)
				fine = y ~= nil
				height = y or (ground(spot.X, spot.Z) or root.Position.Y - 3) + 1
				text = fine and "Tu peux t'installer ici pour " .. Config.PlotCost .. " or." or tostring(reason)
			end
			show(owner, shapes, Config.LandCFrame({ X = spot.X, Y = height, Z = spot.Z, Turn = spot.Turn }), fine, text)
		end)
	end

	-- Pendant qu'on construit, un mur de lumière montre jusqu'où va le terrain
	local function border(owner)
		if owner.Border == state.Land.Half then return end
		owner.Border = state.Land.Half
		local color = Config.Colors[state.Color].Color
		local cf, half = Config.LandCFrame(state.Land), state.Land.Half
		for side = 0, 3 do
			local wall = shape(owner, Vector3.new(half * 2, 7, 0.3), CFrame.new())
			wall.Part.CFrame = cf * CFrame.Angles(0, side * math.pi / 2, 0) * CFrame.new(0, 3.5, -half)
			wall.Part.Color, wall.Part.Transparency = color, 0.82
			local line = shape(owner, Vector3.new(half * 2, 0.4, 0.5), CFrame.new())
			line.Part.CFrame = wall.Part.CFrame * CFrame.new(0, 3.5, 0)
			line.Part.Color, line.Part.Transparency = color, 0.1
		end
	end
	-- Point visé sur le terrain, en coordonnées du terrain
	local function aim(root)
		local land = state.Land
		local at = root.Position + heading(root) * 25
		if UserInputService.KeyboardEnabled then
			local m = UserInputService:GetMouseLocation()
			local ray = camera:ViewportPointToRay(m.X, m.Y)
			if ray.Direction.Y < -0.02 then
				local hit = ray.Origin + ray.Direction * ((land.Y - ray.Origin.Y) / ray.Direction.Y)
				local d = Vector3.new(hit.X - root.Position.X, 0, hit.Z - root.Position.Z)
				at = d.Magnitude < 90 and hit or root.Position + d.Unit * 90
			end
		end
		return Config.LandCFrame(land):PointToObjectSpace(Vector3.new(at.X, land.Y, at.Z))
	end
	local function near(root)
		local land = state.Land
		return land and Vector3.new(root.Position.X - land.X, 0, root.Position.Z - land.Z).Magnitude < land.Half * 1.42 + 40
	end

	function plan.place(kind, moved)
		local root0 = myRoot()
		if not root0 or not state.Land then return end
		if not near(root0) then
			tell("Rejoins d'abord ton terrain")
			return
		end
		local info = Config.Pieces[kind]
		local turn = moved and moved.Turn or 0
		local piece, shapes
		open({
			{ moved and "Déplacer" or "Poser", Enum.KeyCode.E, RED, function()
				if not piece then return end
				local done = send("piece", { Kind = kind, X = piece.X, Z = piece.Z, Turn = piece.Turn, Uid = moved and moved.Uid })
				if done and moved then plan.edit() elseif done and info.Building then finish() end -- une décoration peut se poser en série
			end },
			{ "Tourner", Enum.KeyCode.R, KEYCOLOR.L, function() turn = (turn + 15) % 360 end },
			{ "Fini", Enum.KeyCode.X, GREY, finish },
		}, function(owner, root)
			if not state.Land then
				finish()
				return
			end
			border(owner)
			shapes = shapes or {
				shape(owner, Vector3.new(info.W, info.Building and 12 or 3, info.D), CFrame.new(0, info.Building and 6 or 1.5, 0)),
				shape(owner, Vector3.new(math.min(9, info.W * 0.5), 1, 2), CFrame.new(0, 0.6, -info.D / 2 - 1)), -- côté de l'entrée
			}
			local p = aim(root)
			piece = { Kind = kind, X = math.floor(p.X + 0.5), Z = math.floor(p.Z + 0.5), Turn = turn }
			local ok, reason = Config.CheckPiece(piece, state.Pieces, state.Size, moved and moved.Uid)
			local price = moved and (info.Building and moved.Level > 0 and Config.CostText(Config.MoveCost) or "gratuit") or info.Building and "le plan est gratuit" or Config.CostText(info.Cost)
			show(owner, shapes, Config.LandCFrame(state.Land) * Config.PieceCFrame(piece), ok, ok and info.Name .. " : " .. price or tostring(reason))
		end)
	end

	function plan.edit()
		local root0 = myRoot()
		if not root0 or not state.Land then return end
		if not near(root0) then
			tell("Rejoins d'abord ton terrain")
			return
		end
		local target, shapes
		open({
			{ "Déplacer", Enum.KeyCode.E, KEYCOLOR.L, function() if target then plan.place(target.Kind, target) end end },
			{ "Retirer", Enum.KeyCode.R, RED, function() if target then send("unpiece", target.Uid) end end },
			{ "Fini", Enum.KeyCode.X, GREY, finish },
		}, function(owner, root)
			if not state.Land then
				finish()
				return
			end
			border(owner)
			shapes = shapes or { shape(owner, Vector3.new(1, 1, 1), CFrame.new()) }
			local p = aim(root)
			local best = 1
			target = nil
			for _, piece in ipairs(state.Pieces) do
				local info = Config.Pieces[piece.Kind]
				local v = Config.PieceCFrame(piece):PointToObjectSpace(Vector3.new(p.X, 0, p.Z))
				-- 0 au centre, 1 au bord ; les petites pièces sont plus faciles à viser
				local d = math.max(math.abs(v.X) / (info.W / 2 + 1), math.abs(v.Z) / (info.D / 2 + 1))
				if d < best then best, target = d, piece end
			end
			local box = shapes[1].Part
			box.Transparency = target and 0.6 or 1
			if target then
				local info = Config.Pieces[target.Kind]
				box.Size = Vector3.new(info.W, info.Building and 14 or 5, info.D)
				show(owner, shapes, Config.LandCFrame(state.Land) * Config.PieceCFrame(target) * CFrame.new(0, box.Size.Y / 2, 0), true, info.Name)
			else
				owner.Info.Text = "Vise une pièce de ta secte"
			end
		end)
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if not tool or processed then return end
		for _, c in ipairs(tool.Choices) do
			if input.KeyCode == c[2] then
				c[4]()
				return
			end
		end
	end)
end
end

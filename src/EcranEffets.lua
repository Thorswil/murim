-- Écran du joueur : tout ce qui se voit d'un coup, d'une technique ou d'un événement. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
return function(S)
local player, folder, Config, Style, actionEvent, workshop, fighters, camera, INK = S.player, S.folder, S.Config, S.Style, S.actionEvent, S.workshop, S.fighters, S.camera, S.INK
local PAPER, RED, KEYCOLOR, state, flag, duel, fx, make, round = S.PAPER, S.RED, S.KEYCOLOR, S.state, S.flag, S.duel, S.fx, S.make, S.round
local stroke, label, button, gui, myRoot, tell, ringed, faceNearest, slide = S.stroke, S.label, S.button, S.gui, S.myRoot, S.tell, S.ringed, S.faceNearest, S.slide
local setPanel, posing, sitting, holds, relax, applyPose, meditation = S.setPanel, S.posing, S.sitting, S.holds, S.relax, S.applyPose, S.meditation

------------------------------------------------------------------
-- Effets
------------------------------------------------------------------
local fxFolder = make("Folder", { Name = "MurimEffets" }, Workspace)
local function fxPart(props)
	local base = {
		Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		Material = Enum.Material.Neon, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
	}
	for k, v in pairs(props) do base[k] = v end
	return make("Part", base, fxFolder)
end
local function fade(p, seconds, goal)
	goal = goal or {}
	goal.Transparency = 1
	TweenService:Create(p, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	Debris:AddItem(p, seconds + 0.05)
end

-- Croissant de lumière devant l'attaquant
local function arc(cf, radius, angle, color, thickness, seconds, tilt)
	local base = cf * CFrame.Angles(0, 0, tilt or 0)
	local n = math.clamp(math.floor(angle / 12), 4, 30)
	for i = 0, n - 1 do
		local f = (i + 0.5) / n
		local a = math.rad(-angle / 2 + angle * f)
		local width = thickness * (angle >= 360 and 1 or math.sin(f * math.pi) + 0.15)
		local seg = 2 * radius * math.sin(math.rad(angle / n) / 2) + 0.15
		local at = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -radius)
		local p = fxPart({ Size = Vector3.new(seg, 0.12, width), CFrame = at, Color = color, Transparency = 0.1 })
		fade(p, seconds, { CFrame = at * CFrame.new(0, 0, -1.2) })
	end
end

local function shake(power)
	local _, hum = myRoot()
	if not hum then return end
	task.spawn(function()
		for i = 1, 6 do
			local k = power * (1 - i / 7)
			hum.CameraOffset = Vector3.new((math.random() - 0.5) * k, (math.random() - 0.5) * k, 0)
			RunService.RenderStepped:Wait()
		end
		hum.CameraOffset = Vector3.zero
	end)
end

local STYLES = {
	hit = { Color = PAPER, Size = 26 }, tech = { Color = Color3.fromRGB(255, 200, 70), Size = 38 },
	parry = { Color = Color3.fromRGB(120, 220, 255), Size = 26 }, ["break"] = { Color = Color3.fromRGB(255, 90, 60), Size = 26 },
	info = { Color = Color3.fromRGB(200, 200, 215), Size = 22 }, block = { Color = Color3.fromRGB(235, 200, 110), Size = 24 }, gain = { Color = Color3.fromRGB(255, 215, 90), Size = 28 },
}
local function near(pos) return (pos - camera.CFrame.Position).Magnitude < 160 end

-- Un cercle au sol qui passe d'une taille à l'autre
fx.shake = shake
function fx.ring(pos, color, from, to, seconds)
	if not near(pos) then return end
	local p = fxPart({
		Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, from, from), Color = color, Transparency = 0.65,
		CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2),
	})
	fade(p, seconds, { Size = Vector3.new(0.12, to, to) })
end
function fx.pop(d)
	if not near(d.Pos) then return end
	local s = STYLES[d.Style] or STYLES.hit
	local holder = fxPart({ Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Position = d.Pos + Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1) })
	local bb = make("BillboardGui", { Size = UDim2.new(0, 240, 0, 50), AlwaysOnTop = true, StudsOffset = Vector3.new(0, 0, 0) }, holder)
	local l = label({
		Size = UDim2.new(1, 0, 1, 0), Text = d.Text, TextColor3 = s.Color, TextSize = s.Size, Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0, TextStrokeColor3 = INK,
	}, bb)
	TweenService:Create(bb, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(holder, 1)
end
function fx.slash(d)
	if d.Model and posing[d.Model] and not posing[d.Model].Built.Swing then posing[d.Model].Start = math.min(posing[d.Model].Start, os.clock() - posing[d.Model].Built.Length) end -- un coup normal coupe la fin du geste
	if not near(d.CF.Position) then return end
	arc(d.CF, d.Range * 0.7, d.Angle, PAPER, d.Heavy and 1.6 or 0.9, d.Heavy and 0.28 or 0.18, d.Heavy and 0.7 or math.random() - 0.5)
end
function fx.spark(d)
	if not near(d.Pos) then return end
	local anchor = fxPart({ Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Position = d.Pos })
	make("Sound", { SoundId = "rbxasset://sounds/unsheath.wav", Volume = d.Perfect and 1 or 0.5, PlaybackSpeed = d.Perfect and 1.5 or 2.2, PlayOnRemove = true }, anchor)
	Debris:AddItem(anchor, 0.05)
	if d.Perfect then
		local flash = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.5, 1.5, 1.5), Position = d.Pos, Color = Color3.fromRGB(150, 225, 255), Transparency = 0.2 })
		fade(flash, 0.3, { Size = Vector3.new(11, 11, 11) })
	end
	for _ = 1, 8 do
		local dir = Vector3.new(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5) * 7
		local p = fxPart({ Size = Vector3.new(0.12, 0.12, 0.8), CFrame = CFrame.lookAt(d.Pos, d.Pos + dir), Color = Color3.fromRGB(255, 225, 140) })
		fade(p, 0.3, { Position = d.Pos + dir })
	end
end
function fx.impact(d)
	local color = d.Color or PAPER
	local p = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1), Position = d.Pos, Color = color, Transparency = 0.3 })
	fade(p, 0.22, { Size = Vector3.new(6, 6, 6) })
	local mine = player.Character ~= nil and (d.By == player.Character or d.On == player.Character)
	if mine then shake(d.Color and 0.9 or 0.35) end
	if mine and d.Final then
		-- Coup final : la caméra se resserre un instant
		camera.FieldOfView = 48
		TweenService:Create(camera, TweenInfo.new(0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { FieldOfView = 70 }):Play()
	end
end
function fx.warn(d)
	local head = d.Model and d.Model:FindFirstChild("Head")
	if not head then return end
	local bb = make("BillboardGui", { Size = UDim2.new(0, 60, 0, 60), StudsOffset = Vector3.new(0, 2.6, 0), AlwaysOnTop = true }, head)
	label({ Size = UDim2.new(1, 0, 1, 0), Text = "!", TextColor3 = d.Light and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(255, 60, 40), TextSize = d.Light and 30 or 50, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0 }, bb)
	Debris:AddItem(bb, d.Time)
end
function fx.cast(d)
	local root = d.Model and d.Model:FindFirstChild("HumanoidRootPart")
	if not root or not near(root.Position) then return end
	if d.Seed then posing[d.Model] = { Start = os.clock(), Built = Style.Build(d.Seed, d.Time, d.Hits or 1, d.Model:GetAttribute("Geste")) } end
	-- Nom de la technique, façon case de manhwa
	local bb = make("BillboardGui", { Size = UDim2.new(0, 460, 0, 60), StudsOffset = Vector3.new(0, 5.5, 0), AlwaysOnTop = true }, root)
	local l = label({
		Size = UDim2.new(1, 0, 1, 0), Text = d.Name, TextSize = d.Full and 42 or 34, Font = Enum.Font.GothamBlack, TextColor3 = d.Color,
		TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0, TextStrokeColor3 = INK,
	}, bb)
	l.Rotation = -4
	Debris:AddItem(bb, d.Time + 1.1)
	if d.Sober then return end
	for i = 1, d.Full and 3 or 1 do
		local ring = fxPart({
			Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.15, 11 + i * 4, 11 + i * 4), Color = d.Color, Transparency = 0.55,
			CFrame = CFrame.new(root.Position - Vector3.new(0, 2.7, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		})
		fade(ring, d.Time + 0.15, { Size = Vector3.new(0.15, 2, 2) })
	end
	local light = make("PointLight", { Color = d.Color, Brightness = 5, Range = 18 }, root)
	Debris:AddItem(light, d.Time + 0.3)
end
-- Formes d'aura. cf : position et direction, r : portée, a : ouverture, f : signature du style
local shapes = {}
shapes[1] = function(cf, r, a, c1, c2, f, full) -- croissants
	for i = 1, full and 4 or 2 do
		arc(cf * CFrame.new(0, (i - 1) * 0.35, 0), r * (0.5 + 0.22 * math.min(i, 3)), a, i % 2 == 0 and c2 or c1, (2.6 / i + 0.4) * f.Size, 0.3 + i * 0.05, f.Tilt * (i % 2 == 0 and -1 or 1))
	end
end
-- Envoie des morceaux en éventail devant le lanceur
local function fan(cf, a, n, build)
	for i = 0, n - 1 do
		local spread = n == 1 and 0 or (i / (n - 1) - 0.5) * math.min(a, 330)
		build(cf * CFrame.Angles(0, math.rad(spread), 0), i, n)
	end
end
shapes[2] = function(cf, r, a, c1, c2, f, full) -- pétales
	fan(cf, a, f.Count * (full and 3 or 2), function(dir, i)
		local start = dir * CFrame.new(0, f.Lift - 0.6 + (i % 3) * 0.7, -1.5)
		local p = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.7, 0.7, 0.7) * f.Size, CFrame = start, Color = i % 2 == 0 and c1 or c2 })
		fade(p, 0.45 + (i % 4) * 0.07, { CFrame = start * CFrame.new(f.Twist * 3, math.sin(i) * 1.5, -r * 0.85), Size = Vector3.new(0.15, 0.15, 0.15) })
	end)
end
shapes[3] = function(cf, r, a, c1, c2, f, full) -- lances
	fan(cf, a * 0.8, math.ceil(f.Count * (full and 0.9 or 0.6)), function(dir, i)
		local start = dir * CFrame.new(0, f.Lift * 0.5 + (i % 2) * 0.6, -2)
		local p = fxPart({ Size = Vector3.new(0.25, 0.25, 2.5 + 2 * f.Size), CFrame = start, Color = i % 2 == 0 and c1 or c2 })
		fade(p, 0.32, { CFrame = start * CFrame.new(0, 0, -r * 0.85), Size = Vector3.new(0.08, 0.08, 6 * f.Size) })
	end)
end
shapes[4] = function(cf, r, _, c1, c2, f, full) -- spirale
	local n = full and 34 or 22
	for i = 0, n - 1 do
		local k = i / n
		local turn = k * math.pi * (3 + f.Size * 2) * (f.Twist < 0 and -1 or 1)
		local w = 0.6 + k * 2.2 * f.Size
		local at = cf * CFrame.new(math.cos(turn) * w, math.sin(turn) * w, -1 - k * r)
		local p = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9) * f.Size, CFrame = at, Color = i % 3 == 0 and c2 or c1, Transparency = 0.1 })
		fade(p, 0.22 + k * 0.35, { Size = Vector3.new(0.1, 0.1, 0.1) })
	end
end
shapes[5] = function(cf, r, a, c1, c2, f, full) -- lotus qui s'ouvre
	local center = a >= 360 and cf * CFrame.new(0, -2.4, 0) or cf * CFrame.new(0, -2.4, -r * 0.6)
	for ring = 1, full and 3 or 2 do
		local n = f.Count + ring * 2
		for i = 0, n - 1 do
			local base = center * CFrame.Angles(0, i / n * math.pi * 2 + ring * 0.3, 0)
			local p = fxPart({ Size = Vector3.new(0.9 * f.Size, 0.12, 2.4), CFrame = base * CFrame.Angles(1.3, 0, 0) * CFrame.new(0, 0, -1), Color = ring % 2 == 0 and c2 or c1 })
			fade(p, 0.5 + ring * 0.08, { CFrame = base * CFrame.Angles(0.75 - ring * 0.22, 0, 0) * CFrame.new(0, 0, -r * 0.18 * ring - 1) })
		end
	end
end
shapes[6] = function(cf, r, a, c1, c2, f, full) -- griffes
	for i = -1, full and 2 or 1 do
		arc(cf * CFrame.new(0, 0, i * 0.9) * CFrame.Angles(0, 0, 0.6 + f.Tilt * 0.4), r * 0.7, math.min(a, 150), i == 0 and c2 or c1, 0.75 * f.Size, 0.32, i * 0.12)
	end
end
shapes[7] = function(cf, r, a, c1, c2, f, full) -- foudre
	fan(cf, a * 0.7, math.ceil(f.Count * (full and 0.7 or 0.45)), function(dir, i)
		local from = (dir * CFrame.new(0, f.Lift * 0.6, -1)).Position
		for k = 1, 5 do
			local to = (dir * CFrame.new((math.random() - 0.5) * 2.6 * f.Size, f.Lift * 0.6 + (math.random() - 0.5) * 2, -1 - r * 0.85 * k / 5)).Position
			local p = fxPart({ Size = Vector3.new(0.22, 0.22, (to - from).Magnitude + 0.1), CFrame = CFrame.lookAt((from + to) / 2, to), Color = (i + k) % 2 == 0 and c2 or c1 })
			fade(p, 0.16 + k * 0.05)
			from = to
		end
	end)
end
shapes[8] = function(cf, r, a, c1, c2, f, full) -- anneaux
	for i = 1, full and 5 or 3 do
		local at = a >= 360 and cf * CFrame.new(0, (i - 2) * 1.4, 0) or cf * CFrame.new(0, 0, -r * 0.24 * i) * CFrame.Angles(math.pi / 2 + f.Tilt * 0.4, 0, 0)
		arc(at, a >= 360 and r * 0.75 or 1.2 + i * 0.6 * f.Size, 360, i % 2 == 0 and c2 or c1, 0.35, 0.25 + i * 0.07, 0)
	end
end

function fx.tech(d)
	if not near(d.CF.Position) then return end
	local f = Style.Build(d.Seed, 0.4, 1).Fx
	local h, s, v = d.Color:ToHSV()
	local second = d.Second or d.Qi and Config.QiAttr[d.Qi].Second or Color3.fromHSV((h + f.Hue) % 1, s * 0.45, math.min(1, v + 0.15))
	-- Les coups d'une même technique alternent leur inclinaison
	local cf = d.Index % 2 == 0 and d.CF * CFrame.Angles(0, 0, -f.Twist * 0.7) or d.CF
	shapes[d.Shape](cf, d.Range, d.Angle, d.Color, second, f, d.Full)
	if d.Principle == "Lourd" then
		fx.ring((d.CF * CFrame.new(0, -2.6, -d.Range * 0.6)).Position, d.Color, 4, 20, 0.4)
	end
end
function fx.found(d)
	tell(d.Master .. " fonde la secte « " .. d.Sect.Name .. " »")
	for i = 1, 5 do
		task.delay(i * 0.25, fx.ring, Config.RingCenter + Vector3.new(0, 0.4, 0), Config.Colors[d.Sect.Color].Color, 6, 56, 1.1)
	end
end
-- Le film de la naissance. Le serveur nous garde à l'abri jusqu'à « woke ».
function fx.birth(d)
	setPanel(nil)
	task.spawn(function()
		local fine, why = pcall(function()
			require(folder:WaitForChild("Naissance")).Play({
				gui = gui, applyPose = applyPose, body = state.Town and state.Town.Constitution,
				busy = function(on)
					flag.placing = on
					game:GetService("ProximityPromptService").Enabled = not on
				end,
			}, d, function() actionEvent:FireServer("woke") end)
		end)
		if not fine then
			warn("[Murim]", why)
			gui.Enabled = true
			flag.placing = false
			game:GetService("ProximityPromptService").Enabled = true
			camera.CameraType = Enum.CameraType.Custom
			actionEvent:FireServer("woke")
		end
	end)
end
-- Un charpentier propose ses services
function fx.offer(d)
	local old = gui:FindFirstChild("Contrat")
	if old then old:Destroy() end
	local box = make("Frame", { Name = "Contrat", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.new(0, 300, 0, 170), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 20 }, gui)
	round(box, 8)
	stroke(box, KEYCOLOR.P, 3)
	label({ Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 22), Text = "Contrat de charpentier", TextSize = 17, TextColor3 = Color3.fromRGB(255, 190, 120), ZIndex = 21 }, box)
	label({ Position = UDim2.new(0, 14, 0, 36), Size = UDim2.new(1, -28, 0, 72), Text = d.Who .. " propose de construire : " .. d.What .. ".\nPrix total : " .. d.Cost .. ".", TextSize = 14, Font = Enum.Font.GothamMedium, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 21 }, box)
	local function answer(yes)
		box:Destroy()
		local ok, _, text = pcall(function() return workshop:InvokeServer("accept", yes) end)
		tell(ok and text or "Le serveur n'a pas répondu.")
	end
	local yes = button({ Position = UDim2.new(0, 14, 1, -46), Size = UDim2.new(0.5, -20, 0, 36), Text = "Signer (V)", BackgroundColor3 = RED, ZIndex = 21 }, box)
	local no = button({ Position = UDim2.new(0.5, 6, 1, -46), Size = UDim2.new(0.5, -20, 0, 36), Text = "Refuser (N)", ZIndex = 21 }, box)
	yes.Activated:Connect(function() answer(true) end)
	no.Activated:Connect(function() answer(false) end)
	local keys
	keys = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.V then answer(true) elseif input.KeyCode == Enum.KeyCode.N then answer(false) end
	end)
	box.Destroying:Once(function() keys:Disconnect() end)
	Debris:AddItem(box, 25)
end
function fx.built(d)
	for i = 1, 4 do task.delay(i * 0.18, fx.ring, d.Pos - Vector3.new(0, 2.7, 0), d.Color, 4, 45, 0.9) end
end
function fx.shield(d)
	if not d.Model or not d.Model.Parent then return end
	local h = make("Highlight", { FillColor = d.Color, FillTransparency = 0.6, OutlineColor = d.Color, Adornee = d.Model }, fxFolder)
	Debris:AddItem(h, d.Time)
end
function fx.push(v)
	slide(v, 0.18)
end
function fx.dash(d)
	local root = myRoot()
	if root then slide(root.CFrame.LookVector * d.Speed, d.Time) end
end
fx.tell = tell
function fx.folk(list)
	local folk = require(folder:WaitForChild("Habitants"))
	if folk.Tell then folk.Tell(list) else for _, d in ipairs(list) do folk.Status[d.I] = d end end
end
function fx.leap(d) -- pas léger d'un garde
	for _, pos in ipairs({ d.From, d.To }) do if near(pos) then fx.ring(pos - Vector3.new(0, 2.4, 0), PAPER, 1, 9, 0.35) end end
end
local inks = { fx = fx, make = make, near = near, fxPart = fxPart, fade = fade, arc = arc, fxFolder = fxFolder, player = player }
require(folder:WaitForChild("QiEcran")).Effects(inks)
require(folder:WaitForChild("VfxEcran")).Start(inks) -- par-dessus : les effets propres à chaque secte
require(folder:WaitForChild("Duel")).Start({
	fx = fx, make = make, near = near, fxPart = fxPart, fade = fade, player = player, posing = posing, relax = relax, applyPose = applyPose, gui = gui,
	fighters = fighters, myRoot = myRoot, ringed = ringed, tell = tell, face = faceNearest,
	busy = function(model) return holds[model] ~= nil or (sitting[model] or 0) > 0 end, closed = function() return flag.panel or flag.placing ~= nil and flag.placing ~= false end,
}, duel)
require(folder:WaitForChild("EveilEcran")).Effects({
	fx = fx, make = make, near = near, fxPart = fxPart, fade = fade, fxFolder = fxFolder, player = player, posing = posing, relax = relax, applyPose = applyPose, fighters = fighters, myRoot = myRoot,
	rising = function() return flag.jump end, state = function() return state end, send = function(...) actionEvent:FireServer(...) end, closed = function() return flag.panel or flag.placing ~= nil and flag.placing ~= false end,
})
require(folder:WaitForChild("SecretsEcran")).Effects({
	fx = fx, make = make, near = near, fxPart = fxPart, fade = fade, player = player, posing = posing, relax = relax, applyPose = applyPose, state = function() return state end,
})
-- Le Qi arrive en privé. Posé ici, l'attribut reste sur cet écran : ni le serveur ni les autres ne le voient.
function fx.qi(q, max)
	player:SetAttribute("Qi", q)
	player:SetAttribute("QiMax", max)
end

-- Contour noir des combattants, style manhwa
local function outline(model)
	if not model or model:FindFirstChild("ContourMurim") then return end
	local h = make("Highlight", {
		Name = "ContourMurim", FillTransparency = 1, OutlineColor = INK, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.Occluded,
	}, model)
	-- Doré : en garde. Rouge : étourdi.
	local function update()
		local dazed = (model:GetAttribute("Etourdi") or 0) - Workspace:GetServerTimeNow()
		if dazed > 0.2 then
			h.FillColor, h.FillTransparency, h.OutlineColor = Color3.fromRGB(255, 60, 50), 0.6, INK
			task.delay(dazed + 0.05, function() if h.Parent then update() end end)
		elseif model:GetAttribute("Garde") then
			h.FillColor, h.FillTransparency, h.OutlineColor = KEYCOLOR.P, 0.75, KEYCOLOR.P
		else
			h.FillTransparency, h.OutlineColor = 1, INK
		end
	end
	model:GetAttributeChangedSignal("Etourdi"):Connect(update)
	model:GetAttributeChangedSignal("Garde"):Connect(update)
	local function hold() holds[model] = holds[model] or { k = 0, y = 0 } end
	model:GetAttributeChangedSignal("Garde"):Connect(hold)
	model:GetAttributeChangedSignal("Grimpe"):Connect(hold)
	model:GetAttributeChangedSignal("Medite"):Connect(function() meditation(model) end)
	model:GetAttributeChangedSignal("Genou"):Connect(function() sitting[model] = sitting[model] or 0 end)
end
for _, m in ipairs(fighters:GetChildren()) do outline(m) end
fighters.ChildAdded:Connect(outline)
local function watch(p)
	p.CharacterAdded:Connect(outline)
	if p.Character then outline(p.Character) end
end
Players.PlayerAdded:Connect(watch)
for _, p in ipairs(Players:GetPlayers()) do watch(p) end

S.fxFolder, S.fxPart, S.near = fxFolder, fxPart, near
end

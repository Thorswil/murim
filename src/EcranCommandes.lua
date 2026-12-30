-- Écran du joueur : clavier, souris, boutons du téléphone. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
return function(S)
local player, Config, actionEvent, fighters, camera, INK, GREY, KEYCOLOR, state = S.player, S.Config, S.actionEvent, S.fighters, S.camera, S.INK, S.GREY, S.KEYCOLOR, S.state
local flag, duel, fx, ACTIONS, make, keyOf, stroke, button, gui = S.flag, S.duel, S.fx, S.ACTIONS, S.make, S.keyOf, S.stroke, S.button, S.gui
local myRoot, comboRow, showKey = S.myRoot, S.comboRow, S.showKey

------------------------------------------------------------------
-- Commandes
------------------------------------------------------------------
local function ringed(pos)
	local d = pos - Config.RingCenter
	return Vector3.new(d.X, 0, d.Z).Magnitude <= Config.RingRadius
end

local faceId = 0
local function faceNearest()
	local root, hum = myRoot()
	if not root then return end
	local best, dist = nil, 15
	local function look(model)
		local r, h = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health > 0 then
			local d = (r.Position - root.Position).Magnitude
			if d < dist then best, dist = r, d end
		end
	end
	for _, m in ipairs(fighters:GetChildren()) do look(m) end
	if ringed(root.Position) then
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and other.Character then
				local r = other.Character:FindFirstChild("HumanoidRootPart")
				if r and ringed(r.Position) then look(other.Character) end
			end
		end
	end
	best = duel.Target and duel.Target() or best
	if not best then return end
	local target = Vector3.new(best.Position.X, root.Position.Y, best.Position.Z)
	if (target - root.Position).Magnitude < 0.5 then return end
	faceId += 1
	local id = faceId
	hum.AutoRotate = false
	root.CFrame = CFrame.lookAt(root.Position, target)
	task.delay(0.35, function() if faceId == id and hum.Parent then hum.AutoRotate = true end end)
end

local function slide(velocity, seconds)
	local root = myRoot()
	if not root then return end
	local att = make("Attachment", {}, root)
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	lv.MaxAxesForce = Vector3.new(1e5, 0, 1e5)
	lv.VectorVelocity = Vector3.new(velocity.X, 0, velocity.Z)
	lv.Parent = root
	Debris:AddItem(lv, seconds)
	Debris:AddItem(att, seconds)
	return lv
end

local function stunned()
	local c = player.Character
	return c and (c:GetAttribute("Etourdi") or 0) > Workspace:GetServerTimeNow()
end

local function press(key)
	if flag.panel or flag.placing or not myRoot() then return end
	if key == "P" then flag.guard = true end
	if stunned() then
		-- La garde se lèvera dès la fin de l'étourdissement
		if key == "P" then actionEvent:FireServer("key", key) end
		return
	end
	-- Position à cet instant : elle choisit la variante de la suite
	local _, hum = myRoot()
	local start, dir, look = "Neutre", hum.MoveDirection, camera.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if hum.FloorMaterial == Enum.Material.Air then
		start = "Air"
	elseif dir.Magnitude > 0.1 and look.Magnitude > 0.01 then
		local f = dir.Unit:Dot(look.Unit)
		start = f > 0.6 and "Avant" or f < -0.6 and "Arriere" or "Cote"
	end
	faceNearest()
	showKey(key)
	actionEvent:FireServer("key", key, start)
end
local function release()
	flag.guard = false
	actionEvent:FireServer("release")
end
-- En garde, on reste tourné vers l'adversaire
task.spawn(function()
	while true do
		task.wait(0.12)
		if flag.guard and not stunned() then faceNearest() end
	end
end)

local nextDodge = 0
local function dodge()
	local root, hum = myRoot()
	if flag.panel or not root or stunned() or os.clock() < nextDodge then return end
	nextDodge = os.clock() + (state.Town and state.Town.Manuals.Nuage and 0.85 or 1) * Config.BodyFx({ town = state.Town }, "Dodge", 1)
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then dir = -root.CFrame.LookVector end
	actionEvent:FireServer("dodge")
	slide(dir * 60, 0.2)
end

local function setPanel(which) fx.panel(which) end -- rempli par Panneaux
ACTIONS.L, ACTIONS.H, ACTIONS.P = function() press("L") end, function() press("H") end, function() press("P") end
ACTIONS.Esquive = dodge
ACTIONS.Cible = function() if not flag.panel and not flag.placing and duel.Lock then duel.Lock() end end
ACTIONS.Leger = function() flag.light = true end
ACTIONS.Mediter = function() if not flag.panel and not flag.placing then actionEvent:FireServer("meditate") end end
for id, which in pairs({ Atelier = "lab", Secte = "sect", QG = "hq", Perso = "me" }) do ACTIONS[id] = function() if not flag.placing then setPanel(which) end end end
for _, id in ipairs(Config.WeaponOrder) do ACTIONS[id] = function() if not flag.placing then actionEvent:FireServer("weapon", id) end end end
local function pressed(input, id)
	local key = keyOf(id)
	return key == "Clic" and input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == key
end
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or flag.capturing or UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.K and player:GetAttribute("Admin") and not flag.placing then return setPanel("admin") end
	for id, run in pairs(ACTIONS) do if pressed(input, id) then return run() end end
end)
UserInputService.InputEnded:Connect(function(input)
	if pressed(input, "P") then release() end
	if pressed(input, "Leger") then flag.light = false end
end)
UserInputService.WindowFocusReleased:Connect(function() flag.light = false end)

-- Boutons pour téléphone
if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
	local function touch(text, x, y, size, color, down, up)
		local b = button({
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, x, 1, y), Size = UDim2.new(0, size, 0, size),
			Text = text, BackgroundColor3 = color, BackgroundTransparency = 0.15, TextSize = 13,
		}, gui)
		b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		stroke(b, INK, 3)
		b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then down() end end)
		if up then b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then up() end end) end
	end
	touch("Légère", -170, -60, 70, KEYCOLOR.L, function() press("L") end)
	touch("Lourde", -165, -140, 66, KEYCOLOR.H, function() press("H") end)
	touch("Parade", -90, -165, 66, KEYCOLOR.P, function() press("P") end, release)
	touch("Esquive", -245, -50, 58, GREY, dodge)
	touch("Cible", -245, -118, 50, GREY, function() ACTIONS.Cible() end)
	touch("Qi", -240, -118, 48, GREY, function() actionEvent:FireServer("meditate") end)
	touch("Secte", -92, -240, 48, GREY, function() setPanel("sect") end)
	touch("QG", -92, -300, 48, GREY, function() setPanel("hq") end)
	touch("Arme", -30, -215, 48, GREY, function()
		local i = table.find(Config.WeaponOrder, state.Weapon) or 1
		actionEvent:FireServer("weapon", Config.WeaponOrder[i % #Config.WeaponOrder + 1])
	end)
	touch("Léger", -300, -90, 52, GREY, function() flag.light = not flag.light end)
	touch("Moi", -30, -272, 48, GREY, function() setPanel("me") end)
	comboRow.Position = UDim2.new(0.5, -40, 1, -70)
else
	-- Deux petits boutons discrets, pour qui ne connaît pas les touches
	for i, b in ipairs({ { "?", "Aide" }, { "人", "Perso" } }) do
		local q = button({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12 - (i - 1) * 42, 1, -12), Size = UDim2.new(0, 36, 0, 36), Text = b[1], TextSize = 17, BackgroundColor3 = INK, BackgroundTransparency = 0.25 }, gui)
		q.Activated:Connect(function() ACTIONS[b[2]]() end)
	end
end

S.ringed, S.faceNearest, S.slide, S.stunned, S.release, S.setPanel = ringed, faceNearest, slide, stunned, release, setPanel
end

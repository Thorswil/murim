-- Écran du joueur, au doigt : toucher quelqu'un le prend pour cible, toucher son personnage propose les armes, pousser loin le joystick fait courir.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
-- open() : vrai si le jeu est à l'écran, sans menu par-dessus
return function(S, open)
local player, Config, state, flag, duel, make, button, gui, actionEvent, fighters, myRoot = S.player, S.Config, S.state, S.flag, S.duel, S.make, S.button, S.gui, S.actionEvent, S.fighters, S.myRoot
local REACH, FINGER = 58, 22 -- portée du toucher en studs ; marge autour du corps, en pixels

------------------------------------------------------------------
-- Choix de l'arme
------------------------------------------------------------------
local arms = make("Frame", { Name = "ChoixArme", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.68, 0), Size = UDim2.new(0, 98 * #Config.WeaponOrder, 0, 50), BackgroundTransparency = 1, Visible = false, ZIndex = 8 }, gui)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8) }, arms)
local choices, shownAt = {}, 0
for _, id in ipairs(Config.WeaponOrder) do
	choices[id] = button({ Name = id, Size = UDim2.new(0, 90, 0, 48), Text = Config.Weapons[id].Name, TextSize = 15, BackgroundTransparency = 0.1, ZIndex = 8 }, arms)
	choices[id].Activated:Connect(function()
		arms.Visible = false
		actionEvent:FireServer("weapon", id)
	end)
end
local function chooseWeapon()
	arms.Visible = not arms.Visible
	shownAt = os.clock()
	local mine = shownAt
	for id, b in pairs(choices) do b.BackgroundColor3 = id == state.Weapon and S.KEYCOLOR.L or S.GREY end
	task.delay(5, function() if shownAt == mine then arms.Visible = false end end)
end

------------------------------------------------------------------
-- Toucher quelqu'un
------------------------------------------------------------------
-- Le corps est-il sous le doigt ? up, down : de sa racine au sommet et aux pieds
local function under(at, pos, up, down)
	local camera = Workspace.CurrentCamera
	local a, b = camera:WorldToViewportPoint(pos + Vector3.new(0, up, 0)), camera:WorldToViewportPoint(pos - Vector3.new(0, down, 0))
	if a.Z <= 0 or b.Z <= 0 then return false end
	local wide = math.max(FINGER, math.abs(b.Y - a.Y) * 0.22)
	return math.abs(at.X - (a.X + b.X) / 2) <= wide and at.Y >= math.min(a.Y, b.Y) - 12 and at.Y <= math.max(a.Y, b.Y) + 12
end
local function touched(at)
	local root = myRoot()
	if not root then return nil end
	local eye, best, dist = Workspace.CurrentCamera.CFrame.Position, nil, math.huge
	local skip = { player.Character, fighters, Workspace:FindFirstChild("Habitants") }
	for _, other in ipairs(Players:GetPlayers()) do if other.Character then table.insert(skip, other.Character) end end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = skip
	local function try(part, up, down)
		if not part or (part.Position - root.Position).Magnitude > REACH or not under(at, part.Position, up, down) then return end
		local way = part.Position - eye
		if way.Magnitude >= dist or Workspace:Raycast(eye, way, params) then return end -- plus loin qu'un autre, ou derrière un mur
		best, dist = part, way.Magnitude
	end
	for _, m in ipairs(fighters:GetChildren()) do
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then try(m:FindFirstChild("HumanoidRootPart"), 2.6, 3) end
	end
	for _, other in ipairs(Players:GetPlayers()) do
		local hum = other ~= player and other.Character and other.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then try(other.Character:FindFirstChild("HumanoidRootPart"), 2.6, 3) end
	end
	for _, body in pairs(require(S.folder:WaitForChild("Habitants")).Shown or {}) do
		if body.Head and body.Head.Parent then
			body.Head:SetAttribute("Habitant", true)
			try(body.Head, 1, 4.6)
		end
	end
	return best, root
end
local function tap(at)
	local who, root = touched(at)
	if who then
		arms.Visible = false
		duel.LockOn(who)
	elseif root and under(at, root.Position, 2.6, 3) then
		chooseWeapon()
	end
end
UserInputService.TouchTapInWorld:Connect(function(at, processed) if not processed and open() then tap(at) end end)

------------------------------------------------------------------
-- Courir : le doigt du joystick part loin de là où il s'est posé. Il faut le ramener bien plus près pour marcher de nouveau.
------------------------------------------------------------------
local finger, from
local function stop()
	finger = nil
	flag.light = false
end
UserInputService.TouchStarted:Connect(function(input)
	local size, at = Workspace.CurrentCamera.ViewportSize, input.Position
	if finger or at.X > size.X * 0.42 or at.Y < size.Y / 3 then return end
	finger, from = input, Vector2.new(at.X, at.Y)
end)
UserInputService.TouchMoved:Connect(function(input)
	if input ~= finger then return end
	local far = math.sqrt((input.Position.X - from.X) ^ 2 + (input.Position.Y - from.Y) ^ 2)
	local need = math.clamp(math.min(Workspace.CurrentCamera.ViewportSize.X, Workspace.CurrentCamera.ViewportSize.Y) * 0.17, 56, 110)
	flag.light = far > (flag.light and need * 0.6 or need)
end)
UserInputService.TouchEnded:Connect(function(input) if input == finger then stop() end end)
UserInputService.WindowFocusReleased:Connect(stop)

return function() arms.Visible = false end
end

-- Écran du joueur : mode photo (caméra libre). Le serveur donne le droit (attribut Photo) : créateur du jeu, ou propriétaire d'un serveur privé.
local Players, RunService, Workspace = game:GetService("Players"), game:GetService("RunService"), game:GetService("Workspace")
local UserInputService, StarterGui = game:GetService("UserInputService"), game:GetService("StarterGui")
local Actions, Prompts = game:GetService("ContextActionService"), game:GetService("ProximityPromptService")
return function(S)
local Config, player, flag, myRoot = S.Config, S.player, S.flag, S.myRoot
local K, V3, R = Enum.KeyCode, Vector3.new, Config.Photo
-- Places des touches (clavier anglais) : Z Q S D, A et E sur un clavier français
local MOVE = { [K.W] = V3(0, 0, -1), [K.S] = V3(0, 0, 1), [K.A] = V3(-1, 0, 0), [K.D] = V3(1, 0, 0), [K.E] = V3(0, 1, 0), [K.Q] = V3(0, -1, 0) }
local photo = S.photo
photo.On, photo.Speed = false, R.Speed
local held, drift, yaw, pitch, life, help = {}, V3(0, 0, 0), 0, 0, 0, nil
local before -- ce qu'il faut remettre en sortant

-- L'interface : tout ce qui est écrit à l'écran ou au-dessus des têtes
local masked, core, late, heads = {}, {}, nil, {}
local CORE = { "PlayerList", "Chat", "EmotesMenu", "Backpack", "Health" }
local function mask(o)
	if (o:IsA("BillboardGui") or o:IsA("ScreenGui")) and o.Enabled then
		masked[o] = true
		o.Enabled = false
	elseif o:IsA("Humanoid") and not heads[o] then
		heads[o] = o.DisplayDistanceType
		o.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end
local function topbar(on) pcall(function() StarterGui:SetCore("TopbarEnabled", on) end) end
function photo.hide(on)
	if on == photo.Hidden then return end
	photo.Hidden = on
	if on then
		for _, home in ipairs({ player:FindFirstChild("PlayerGui"), Workspace }) do for _, o in ipairs(home:GetDescendants()) do mask(o) end end
		late = Workspace.DescendantAdded:Connect(mask) -- les chiffres de dégâts, les passants qui arrivent
		for _, id in ipairs(CORE) do
			local ok, was = pcall(function() return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType[id]) end)
			if ok and was then
				table.insert(core, id)
				pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[id], false) end)
			end
		end
		topbar(false)
		photo.Prompts = Prompts.Enabled
		Prompts.Enabled = false
	else
		if late then late:Disconnect() end
		late = nil
		for o in pairs(masked) do if o.Parent then o.Enabled = true end end
		for h, was in pairs(heads) do if h.Parent then h.DisplayDistanceType = was end end
		for _, id in ipairs(core) do pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[id], true) end) end
		masked, heads, core = {}, {}, {}
		topbar(true)
		Prompts.Enabled = photo.Prompts ~= false
	end
end

local function controls(on)
	pcall(function()
		local c = require(player:FindFirstChild("PlayerScripts"):FindFirstChild("PlayerModule")):GetControls()
		if on then c:Enable() else c:Disable() end
	end)
end
-- La lettre gravée sur le clavier du joueur
local function letter(key)
	local ok, text = pcall(function() return UserInputService:GetStringForKeyCode(key) end)
	return ok and type(text) == "string" and text ~= "" and string.upper(text) or key.Name
end

function photo.stop()
	if not photo.On then return end
	photo.On = false
	RunService:UnbindFromRenderStep("MurimPhoto")
	Actions:UnbindAction("MurimPhoto")
	photo.hide(false)
	if help then help:Destroy() end
	help = nil
	local camera = Workspace.CurrentCamera
	if camera.CameraType == Enum.CameraType.Scriptable then camera.CameraType = before.Type end -- une autre scène a pu prendre la caméra
	UserInputService.MouseBehavior, UserInputService.MouseIconEnabled = before.Mouse, before.Icon
	controls(true)
	if flag.placing == "photo" then flag.placing = false end
end

local function step(dt)
	local root, hum = myRoot()
	local camera = Workspace.CurrentCamera
	-- Mort, frappé, ou caméra prise par une autre scène : on rend la main tout de suite
	if not root or hum.Health < life - 0.5 or camera.CameraType ~= Enum.CameraType.Scriptable then return photo.stop() end
	life = hum.Health
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	local turn = UserInputService:GetMouseDelta()
	yaw -= turn.X * R.Turn
	pitch = math.clamp(pitch - turn.Y * R.Turn, -1.5, 1.5)
	local wish = V3(0, 0, 0)
	for key, dir in pairs(MOVE) do if held[key] then wish += dir end end
	local face = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
	local goal = wish.Magnitude > 0.1 and face:VectorToWorldSpace(V3(wish.X, 0, wish.Z)) + V3(0, wish.Y, 0) or V3(0, 0, 0)
	drift = drift:Lerp(goal * photo.Speed, math.min(1, dt * 7)) -- départs et arrêts doux, pour filmer
	local at = camera.CFrame.Position + drift * dt
	-- Au-delà, le décor n'est plus chargé autour du personnage
	local far = at - root.Position
	if far.Magnitude > R.Reach then at = root.Position + far.Unit * R.Reach end
	camera.CFrame = CFrame.new(at) * face
	camera.Focus = camera.CFrame
	if photo.Hidden then for o in pairs(masked) do if o.Enabled then o.Enabled = false end end end -- certains affichages se rallument seuls
end

local function onKey(_, phase, input)
	local began = phase == Enum.UserInputState.Begin
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		photo.Speed = math.clamp(photo.Speed * (input.Position.Z > 0 and 1.25 or 0.8), R.Min, R.Max)
	elseif MOVE[input.KeyCode] then
		held[input.KeyCode] = began or nil
	elseif began and input.KeyCode == K.F then
		photo.hide(not photo.Hidden)
	elseif began and input.KeyCode == K.K then
		photo.stop()
	end
	return Enum.ContextActionResult.Sink -- le personnage ne bouge pas, ne frappe pas
end

function photo.start()
	if photo.On or not player:GetAttribute("Photo") then return end
	if flag.panel then S.setPanel(nil) end
	local root, hum = myRoot()
	local camera = Workspace.CurrentCamera
	if not root or flag.placing or camera.CameraType ~= Enum.CameraType.Custom then return S.tell("Pas maintenant") end
	if not UserInputService.KeyboardEnabled then return S.tell("Le mode photo demande un clavier et une souris") end
	before = { Type = camera.CameraType, Mouse = UserInputService.MouseBehavior, Icon = UserInputService.MouseIconEnabled }
	photo.On, flag.placing, flag.light = true, "photo", false
	S.release()
	controls(false)
	table.clear(held)
	life, drift, photo.Speed = hum.Health, V3(0, 0, 0), R.Speed
	local look = camera.CFrame.LookVector
	yaw, pitch = math.atan2(-look.X, -look.Z), math.asin(math.clamp(look.Y, -1, 1))
	camera.CameraType = Enum.CameraType.Scriptable
	UserInputService.MouseIconEnabled = false
	Actions:BindActionAtPriority("MurimPhoto", onKey, false, 5000, K.W, K.A, K.S, K.D, K.Q, K.E, K.F, K.K, K.Space, K.Up, K.Down, K.Left, K.Right,
		Enum.UserInputType.MouseWheel, Enum.UserInputType.MouseButton1)
	RunService:BindToRenderStep("MurimPhoto", Enum.RenderPriority.Camera.Value + 5, step)
	help = S.label({
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.new(0, 620, 0, 26), TextSize = 16,
		Text = letter(K.W) .. letter(K.A) .. letter(K.S) .. letter(K.D) .. " bouger   ·   " .. letter(K.E) .. " monter, " .. letter(K.Q) .. " descendre   ·   molette : vitesse   ·   "
			.. letter(K.F) .. " interface   ·   " .. letter(K.K) .. " quitter",
	}, S.gui)
	local mine = help
	task.delay(7, function() if help == mine then help = nil mine:Destroy() end end)
end
player.CharacterRemoving:Connect(photo.stop)
end

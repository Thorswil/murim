-- Écran du joueur : fabriquer les éléments d'écran, noms des touches. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local UserInputService = game:GetService("UserInputService")
return function(S)
local player, Config, PAPER, GREY, state = S.player, S.Config, S.PAPER, S.GREY, S.state

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
-- Touches : celles du joueur, ou celles d'origine
-- Roblox nomme les touches d'après leur place sur un clavier anglais : la touche gravée M d'un clavier français s'y appelle Semicolon
local function keyOf(id)
	local own = state.Keys
	if own and own[id] then return own[id] end
	if id == "Carte" then
		local ok, text = pcall(function() return UserInputService:GetStringForKeyCode(Enum.KeyCode.Semicolon) end)
		if ok and type(text) == "string" and string.upper(text) == "M" then
			for _, key in pairs(own or {}) do if key == "Semicolon" then return "M" end end
			return "Semicolon"
		end
	end
	return Config.KeyActions[id][2]
end
local DIGITS = { Zero = "0", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9" }
local OTHERS = { Clic = "Clic", LeftShift = "Maj gauche", RightShift = "Maj droite", LeftControl = "Ctrl gauche", RightControl = "Ctrl droite", LeftAlt = "Alt", CapsLock = "Verr. maj" }
local function keyName(key)
	if DIGITS[key] or OTHERS[key] then return DIGITS[key] or OTHERS[key] end
	-- Le nom gravé sur le clavier du joueur : A sur un clavier français, Q sur un anglais
	local ok, text = pcall(function() return UserInputService:GetStringForKeyCode(Enum.KeyCode[key]) end)
	return ok and text ~= "" and string.upper(text) or key
end
local function keyed(text)
	return (string.gsub(text, "%[(%w+)%]", function(id) return Config.KeyActions[id] and keyName(keyOf(id)) or nil end))
end
local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o) end
local function stroke(o, color, t) make("UIStroke", { Color = color, Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function label(props, parent)
	local base = {
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextColor3 = PAPER, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
	}
	for k, v in pairs(props) do base[k] = v end
	return make("TextLabel", base, parent)
end
local function button(props, parent)
	local base = {
		BackgroundColor3 = GREY, Font = Enum.Font.GothamBold, TextColor3 = PAPER, TextSize = 15,
		AutoButtonColor = true, BorderSizePixel = 0, TextWrapped = true,
	}
	for k, v in pairs(props) do base[k] = v end
	local b = make("TextButton", base, parent)
	round(b)
	return b
end

local gui = make("ScreenGui", { Name = "MurimHUD", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
-- Au doigt ? Une tablette avec clavier et une manette comptent comme un ordinateur ; ça peut changer en cours de partie
local function onTouch()
	local ok, input = pcall(function() return UserInputService.PreferredInput end)
	if ok and input then return input == Enum.PreferredInput.Touch end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end
-- Petit écran : tout ce qui a une taille fixe rétrécit d'un même facteur ; les menus, eux, prennent presque toute la place
pcall(function() player.PlayerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor end)
local shrink, fitted, watchers = 1, {}, {}
local function measure()
	local size = S.camera.ViewportSize
	shrink = math.clamp(math.min(size.Y / 560, size.X / 900), 0.62, 1)
	for o, scale in pairs(fitted) do
		if o.Parent then scale.Scale = shrink else fitted[o] = nil end
	end
	for _, f in ipairs(watchers) do f(shrink < 0.9, shrink) end
end
local function fit(o)
	if fitted[o] or not o:IsA("GuiObject") or o.Size.X.Offset < 160 or o:FindFirstChildOfClass("UIScale") then return end
	fitted[o] = make("UIScale", { Scale = shrink }, o)
end
gui.ChildAdded:Connect(fit)
S.camera:GetPropertyChangedSignal("ViewportSize"):Connect(measure)
measure()
-- f(petit écran ?, facteur) : tout de suite, puis à chaque changement de taille
local function onSize(f)
	table.insert(watchers, f)
	f(shrink < 0.9, shrink)
end
-- Au doigt, les coins de l'écran : cette page va jusqu'au bord, à la hauteur des boutons de Roblox. Le reste garde sa marge.
local edge = make("ScreenGui", { Name = "MurimBord", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = -1 }, player:WaitForChild("PlayerGui"))
pcall(function() edge.ScreenInsets = Enum.ScreenInsets.None end)
edge.ChildAdded:Connect(fit)
gui:GetPropertyChangedSignal("Enabled"):Connect(function() edge.Enabled = gui.Enabled end) -- caché pendant les scènes
-- Où s'arrêtent les boutons de Roblox, en bas. Jamais moins que leur hauteur connue sur téléphone.
local function topbar()
	local ok, free = pcall(function() return game:GetService("GuiService").TopbarInset end)
	return math.max(58, ok and free and free.Max.Y or 0)
end
-- Le corps du joueur, s'il est en vie
local function myRoot()
	local c = player.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then return root, hum end
	return nil
end

S.make, S.keyOf, S.keyName, S.keyed, S.round, S.stroke, S.label, S.button, S.gui = make, keyOf, keyName, keyed, round, stroke, label, button, gui
-- Le monde arrive par morceaux (StreamingEnabled) : on n'attend jamais un de ses objets, on est prévenu quand il est là.
-- f est appelée tout de suite si `name` est présent, puis à chaque morceau qui arrive dedans.
local hooked = setmetatable({}, { __mode = "k" })
local function whenHere(name, f)
	local due = false
	local function soon()
		if due then return end
		due = true
		task.delay(0.3, function()
			due = false
			f()
		end)
	end
	local function hook(o)
		if o.Name ~= name then return end
		local seen = hooked[o] or {}
		hooked[o] = seen
		if not seen[f] then
			seen[f] = true
			o.ChildAdded:Connect(soon)
		end
		soon()
	end
	S.arena.ChildAdded:Connect(hook)
	local o = S.arena:FindFirstChild(name)
	if o then hook(o) end
end
S.whenHere = whenHere
S.myRoot, S.onTouch, S.onSize, S.edge, S.topbar = myRoot, onTouch, onSize, edge, topbar
end

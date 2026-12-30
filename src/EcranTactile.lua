-- Écran du joueur : les commandes au doigt. Les coups en arc autour du bouton Saut de Roblox, les techniques au-dessus, le reste dans « ≡ ».
-- Cibler, courir et changer d'arme se font sans bouton : module Gestes.
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
return function(S, hand)
local Config, INK, GREY, KEYCOLOR, state = S.Config, S.INK, S.GREY, S.KEYCOLOR, S.state
local flag, fx, ACTIONS, make, stroke, label, button, gui, comboRow = S.flag, S.fx, S.ACTIONS, S.make, S.stroke, S.label, S.button, S.gui, S.comboRow
local ON = Color3.fromRGB(70, 130, 90)

local listeners, touch = {}, S.onTouch()
-- f(au doigt ?) : tout de suite, puis quand le joueur passe du doigt au clavier ou l'inverse
local function onInput(f)
	table.insert(listeners, f)
	f(touch)
end
pcall(function()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		touch = S.onTouch()
		for _, f in ipairs(listeners) do f(touch) end
	end)
end)

-- Ce qui se range dans le coin en haut à droite : la mini-carte, et « ≡ » à sa gauche
local corners = {}
local MARGIN = 12
local function settle()
	for _, c in ipairs(corners) do
		c.O.Parent = touch and S.edge or gui
		c.O.Position = touch and UDim2.new(1, -MARGIN, 0, MARGIN) or c.At
	end
end
local function corner(o)
	table.insert(corners, { O = o, At = o.Position })
	settle()
end
local pad = make("Frame", { Name = "Tactile", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.new(0, 10, 0, 10), BackgroundTransparency = 1, Visible = false }, S.edge)
-- x, y : du coin en bas à droite au centre du bouton, sur un téléphone
local function touchKey(name, text, x, y, size, color, down, up)
	local b = button({
		Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, x, 1, y), Size = UDim2.new(0, size, 0, size), Text = text,
		BackgroundColor3 = color, BackgroundTransparency = 0.2, TextSize = size > 50 and 13 or 11,
	}, pad)
	b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	stroke(b, INK, 2)
	local finger
	b.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch or i.UserInputState ~= Enum.UserInputState.Begin then return end
		finger = i
		down()
	end)
	-- Le doigt peut glisser hors du bouton avant de se lever : on suit le doigt, pas le bouton
	if up then UserInputService.InputEnded:Connect(function(i) if i == finger then finger = nil up() end end) end
	return b
end
touchKey("L", "Légère", -136, -50, 64, KEYCOLOR.L, function() hand.press("L") end)
touchKey("H", "Lourde", -122, -122, 58, KEYCOLOR.H, function() hand.press("H") end)
touchKey("P", "Parade", -62, -134, 58, KEYCOLOR.P, function() hand.press("P") end, hand.release)
touchKey("Esquive", "Esquive", -206, -42, 50, GREY, hand.dodge)
-- Méditer se cache derrière une petite flèche ; il reste montré tant que l'on médite, pour pouvoir se relever
local sitting = false
local fold = touchKey("Fleche", "‹", -186, -90, 30, INK, function() sitting = not sitting end)
fold.TextSize, fold.BackgroundTransparency = 18, 0.45
local sit = touchKey("Mediter", "Méditer", -234, -92, 48, GREY, function() ACTIONS.Mediter() end)
-- Un emplacement vide ne montre rien
local techs = {}
for n, at in ipairs({ { -173, -139 }, { -153, -182 }, { -113, -207 }, { -66, -206 } }) do
	techs[n] = touchKey("Tech" .. n, tostring(n), at[1], at[2], 44, Color3.fromRGB(110, 70, 140), function() ACTIONS["Tech" .. n]() end)
	techs[n].TextSize = 18
end

-- « ≡ » : chaque action du clavier a sa case, avec son nom
local tray = make("Frame", { Name = "TactileMenu", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.94, 0, 0.94, 0), BackgroundColor3 = INK, BackgroundTransparency = 0.08, BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 9 }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(640, 460) }, tray)
S.round(tray, 8)
local list = make("ScrollingFrame", { Position = UDim2.new(0, 10, 0, 52), Size = UDim2.new(1, -20, 1, -60), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ZIndex = 9 }, tray)
make("UIGridLayout", { CellSize = UDim2.new(0.25, -6, 0, 46), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
local close = button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.new(0, 44, 0, 40), Text = "X", BackgroundColor3 = S.RED, ZIndex = 10 }, tray)
close.Activated:Connect(function() tray.Visible = false end)
label({ Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(1, -80, 0, 40), Text = "Menu", TextSize = 20, ZIndex = 10 }, tray)
local SKY = { Vide = "Vide", Vol = "Epee" } -- les deux façons de quitter le sol, en tête dès qu'elles sont acquises
local FIRST = { "Vide", "Vol", "Quetes", "Perso", "Carte", "Percee", "Secte", "QG", "Atelier", "Escouade" }
local OWN = { L = true, H = true, P = true, Leger = true, Esquive = true, Cible = true, Mediter = true, Epee = true, Poing = true, Lance = true, Tech1 = true, Tech2 = true, Tech3 = true, Tech4 = true }
local function tile(id, text)
	local b = button({ Name = id, LayoutOrder = #list:GetChildren(), Text = text, TextSize = 12, BackgroundColor3 = table.find(FIRST, id) and Color3.fromRGB(120, 60, 50) or GREY, ZIndex = 9 }, list)
	b.Activated:Connect(function()
		tray.Visible = false
		if ACTIONS[id] then ACTIONS[id]() end
	end)
end
for _, id in ipairs(FIRST) do tile(id, Config.KeyActions[id][1]) end
for _, id in ipairs(Config.KeyOrder) do if not OWN[id] and not table.find(FIRST, id) then tile(id, Config.KeyActions[id][1]) end end
tile("Qualite", "Qualité des effets")
if S.player:GetAttribute("Admin") then tile("Admin", "Menu admin") end
S.player:GetAttributeChangedSignal("Admin"):Connect(function() if S.player:GetAttribute("Admin") and not list:FindFirstChild("Admin") then tile("Admin", "Menu admin") end end)
ACTIONS.Admin = function() if S.player:GetAttribute("Admin") and not flag.placing then fx.panel("admin") end end
-- Acquis : doré, en premier. Pas encore : tout en bas, avec ce qu'il manque.
local function sky()
	local cult = state.Cult or {}
	for id, kind in pairs(SKY) do
		local spec, b = Config.Air[kind], list:FindFirstChild(id)
		local have = spec.Realm and (cult.Realm or 1) >= spec.Realm or spec.Sword and (cult.SwordMastery or 1) >= spec.Sword or false
		local model = S.player.Character
		local flying = model ~= nil and model:GetAttribute("Vol") == kind
		b.LayoutOrder = have and -1 or 1000
		b.BackgroundColor3 = flying and ON or have and Color3.fromRGB(176, 130, 40) or Color3.fromRGB(58, 54, 58)
		b.Text = spec.Name .. (flying and "\nRedescendre" or have and "" or "\nRoyaume « Transcendant »")
	end
end
local menu = button({ Name = "Menu", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -108, 0, MARGIN), Size = UDim2.new(0, 44, 0, 44), Text = "≡", TextSize = 24, BackgroundColor3 = INK, BackgroundTransparency = 0.25, Visible = false }, S.edge)
menu.Activated:Connect(function()
	if flag.panel or flag.placing then return end
	sky()
	tray.Visible = not tray.Visible
end)

------------------------------------------------------------------
-- En haut à gauche : les barres sous les boutons de Roblox, l'or et la quête dessous, derrière une petite flèche
------------------------------------------------------------------
local folded = false
local arrow = button({ Name = "Plier", Position = UDim2.new(0, 0, 0, -8), Size = UDim2.new(0, 52, 0, 40), Text = "▾", TextSize = 22, BackgroundColor3 = INK, BackgroundTransparency = 0.45, Visible = false }, S.side)
local function drawFold()
	S.loose.Visible = not (touch and folded)
	S.resRow.Position = UDim2.new(0, touch and 60 or 0, 0, 0)
	S.goalBox.Position = UDim2.new(0, 0, 0, touch and 36 or 28)
	S.below.Position = UDim2.new(0, 0, 0, touch and (folded and 38 or 90) or 80)
	arrow.Visible, arrow.Text = touch, folded and "▸" or "▾"
end
arrow.Activated:Connect(function()
	folded = not folded
	drawFold()
end)
local factor = 1
local function left()
	S.hud.Parent, S.side.Parent = touch and S.edge or gui, touch and S.edge or S.hud
	if touch then
		-- Hors de l'encoche, sous le menu, le chat et le micro : eux ne bougent pas
		local x, y = math.max(14, gui.AbsolutePosition.X - S.edge.AbsolutePosition.X + 4), S.topbar() + 6
		S.hud.Position, S.side.Position = UDim2.new(0, x, 0, y), UDim2.new(0, x, 0, y + 94 * factor)
	else
		S.hud.Position, S.side.Position = UDim2.new(0, 14, 0, 14), UDim2.new(0, 0, 0, 90)
	end
	drawFold()
end
S.onSize(function(_, k)
	factor = k
	left()
end)
pcall(function() game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(left) end)

-- Tablette : le bouton Saut est plus gros et plus haut, tout l'arc grandit avec lui
local grow = make("UIScale", { Scale = 1 }, pad)
local function place()
	local size = S.camera.ViewportSize
	local phone = math.min(size.X, size.Y) <= 500
	grow.Scale, pad.Position = phone and 1 or 1.6, phone and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -14, 1, -62)
	left()
end
S.camera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
place()
onInput(function(on)
	comboRow.Position = on and UDim2.new(0.5, -80, 1, -60) or UDim2.new(0.5, 0, 1, -120)
	if not on then tray.Visible = false end
	settle()
	left()
end)
-- Le bouton Saut de Roblox garde une grande marge à droite : sur téléphone, il suit le reste vers le bord
task.spawn(function()
	local screen = S.player:WaitForChild("PlayerGui"):WaitForChild("TouchGui", 30)
	local frame = screen and screen:WaitForChild("TouchControlFrame", 30)
	local jump = frame and frame:WaitForChild("JumpButton", 30)
	if not jump then return end
	pcall(function() screen.ClipToDeviceSafeArea = false end)
	local function move()
		if grow.Scale > 1 or S.edge.AbsoluteSize.X <= 0 then return end
		local size = jump.Size.X.Offset
		local right = S.edge.AbsoluteSize.X - frame.AbsoluteSize.X - (frame.AbsolutePosition.X - S.edge.AbsolutePosition.X)
		local low = S.edge.AbsoluteSize.Y - frame.AbsoluteSize.Y - (frame.AbsolutePosition.Y - S.edge.AbsolutePosition.Y)
		local want = UDim2.new(1, math.floor(right - 56 - size / 2 + 0.5), 1, math.floor(low - 56 - size / 2 + 0.5))
		if jump.Position ~= want then jump.Position = want end
	end
	jump:GetPropertyChangedSignal("Position"):Connect(move)
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(move)
	move()
end)
local function open() return touch and not flag.panel and not flag.placing and not tray.Visible and not flag.map and Workspace:FindFirstChild("SongeNaissance") == nil end
local closeArms = require(script.Parent:WaitForChild("Gestes"))(S, open)
local tick = 0
RunService.Heartbeat:Connect(function(dt)
	tick += dt
	if tick < 0.1 then return end
	tick = 0
	if flag.panel or flag.placing then tray.Visible = false end
	local on = open()
	if not on then closeArms() end
	if pad.Visible and not on and flag.guard then hand.release() end -- jamais de garde restée levée derrière un menu
	pad.Visible, menu.Visible = on, on
	if not on then return end
	local calm = S.player:GetAttribute("Medite")
	sit.BackgroundColor3, sit.Visible = calm and ON or GREY, sitting or calm ~= nil and calm ~= false
	fold.Text = sit.Visible and "›" or "‹"
	for _, c in ipairs(corners) do menu.Position = UDim2.new(1, c.O.Visible and -MARGIN * 2 - c.O.Size.X.Offset or -MARGIN, 0, MARGIN) end
	local t = Workspace:GetServerTimeNow()
	for n, b in ipairs(techs) do
		local tech
		for _, q in ipairs(state.Techs or {}) do if q.Slot == n then tech = q end end
		b.Visible = tech ~= nil
		local wait = tech and tech.Ready and tech.Ready - t or 0
		b.Text = wait > 0 and tostring(math.ceil(wait)) or tostring(n)
		b.BackgroundTransparency = wait > 0 and 0.6 or 0.2
	end
end)
return onInput, corner
end

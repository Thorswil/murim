-- Écran du joueur : les commandes au doigt. Les coups en arc autour du bouton Saut de Roblox, les techniques au-dessus, le reste dans « ≡ ».
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
return function(S, hand)
local Config, INK, GREY, KEYCOLOR, state = S.Config, S.INK, S.GREY, S.KEYCOLOR, S.state
local flag, fx, ACTIONS, make, stroke, label, button, gui, actionEvent, comboRow = S.flag, S.fx, S.ACTIONS, S.make, S.stroke, S.label, S.button, S.gui, S.actionEvent, S.comboRow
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

local pad = make("Frame", { Name = "Tactile", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.new(0, 10, 0, 10), BackgroundTransparency = 1, Visible = false }, gui)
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
touchKey("L", "Légère", -138, -48, 64, KEYCOLOR.L, function() hand.press("L") end)
touchKey("H", "Lourde", -126, -120, 58, KEYCOLOR.H, function() hand.press("H") end)
touchKey("P", "Parade", -56, -130, 58, KEYCOLOR.P, function() hand.press("P") end, hand.release)
touchKey("Esquive", "Esquive", -208, -40, 52, GREY, hand.dodge)
touchKey("Cible", "Cible", -198, -100, 44, GREY, function() ACTIONS.Cible() end)
local run = touchKey("Leger", "Course", -180, -158, 46, GREY, function() flag.light = not flag.light end)
local sit = touchKey("Mediter", "Méditer", -260, -40, 44, GREY, function() ACTIONS.Mediter() end)
touchKey("Arme", "Arme", -250, -94, 42, GREY, function()
	local i = table.find(Config.WeaponOrder, state.Weapon) or 1
	actionEvent:FireServer("weapon", Config.WeaponOrder[i % #Config.WeaponOrder + 1])
end)
-- Un emplacement vide ne montre rien
local techs = {}
for n, at in ipairs({ { -120, -184 }, { -72, -188 }, { -24, -184 } }) do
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
local FIRST = { "Quetes", "Perso", "Carte", "Percee", "Secte", "QG", "Atelier", "Escouade" }
local OWN = { L = true, H = true, P = true, Leger = true, Esquive = true, Cible = true, Mediter = true, Epee = true, Poing = true, Lance = true, Tech1 = true, Tech2 = true, Tech3 = true }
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
local menu = button({ Name = "Menu", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -108, 0, 14), Size = UDim2.new(0, 44, 0, 44), Text = "≡", TextSize = 24, BackgroundColor3 = INK, BackgroundTransparency = 0.25, Visible = false }, gui)
menu.Activated:Connect(function() if not flag.panel and not flag.placing then tray.Visible = not tray.Visible end end)

-- Tablette : le bouton Saut est plus gros et plus haut, tout l'arc grandit avec lui
local grow = make("UIScale", { Scale = 1 }, pad)
local function place()
	local size = S.camera.ViewportSize
	local phone = math.min(size.X, size.Y) <= 500
	grow.Scale, pad.Position = phone and 1 or 1.6, phone and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -14, 1, -62)
end
S.camera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
place()
onInput(function(on)
	comboRow.Position = on and UDim2.new(0.5, -80, 1, -60) or UDim2.new(0.5, 0, 1, -120)
	if not on then tray.Visible = false end
end)
local tick = 0
RunService.Heartbeat:Connect(function(dt)
	tick += dt
	if tick < 0.1 then return end
	tick = 0
	if flag.panel or flag.placing then tray.Visible = false end
	local on = touch and not flag.panel and not flag.placing and not tray.Visible and not flag.map and Workspace:FindFirstChild("SongeNaissance") == nil
	if pad.Visible and not on and flag.guard then hand.release() end -- jamais de garde restée levée derrière un menu
	pad.Visible, menu.Visible = on, on
	if not on then return end
	run.BackgroundColor3 = flag.light and ON or GREY
	sit.BackgroundColor3 = S.player:GetAttribute("Medite") and ON or GREY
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
return onInput
end

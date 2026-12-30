-- Écran du joueur : le cadre commun de tous les menus. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
return function(S)
local Config, workshop, INK, PAPER, RED, GREY, fx, make, keyed = S.Config, S.workshop, S.INK, S.PAPER, S.RED, S.GREY, S.fx, S.make, S.keyed
local round, stroke, label, button, gui, feuds = S.round, S.stroke, S.label, S.button, S.gui, S.feuds

------------------------------------------------------------------
-- Menus : atelier et secte
------------------------------------------------------------------
local OFF = Color3.fromRGB(60, 50, 56)
fx.feuds = feuds

-- Un menu = un cadre, une liste qui défile, et des fonctions pour y ajouter des lignes
local function newPanel(titleText, footer)
	local ui = { refreshers = {}, order = 0 }
	local frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.94, 0, 0.88, 0),
		BackgroundColor3 = INK, BorderSizePixel = 0, Visible = false, ZIndex = 10,
	}, gui)
	make("UISizeConstraint", { MaxSize = Vector2.new(620, 720) }, frame)
	S.onSize(function(small) frame.Size = small and UDim2.new(0.97, 0, 0.98, 0) or UDim2.new(0.94, 0, 0.88, 0) end)
	round(frame, 8)
	stroke(frame, RED, 3)
	label({ Position = UDim2.new(0, 18, 0, 10), Size = UDim2.new(1, -80, 0, 32), Text = titleText, TextSize = 24 }, frame)
	ui.Frame = frame
	ui.Close = button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.new(0, 40, 0, 36), Text = "X", BackgroundColor3 = RED, Modal = true }, frame) -- Modal : libère la souris en première personne
	ui.List = make("ScrollingFrame", {
		Position = UDim2.new(0, 14, 0, 52), Size = UDim2.new(1, -28, 1, -52 - footer), BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6,
	}, frame)
	make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, ui.List)
	make("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingLeft = UDim.new(0, 2) }, ui.List)
	ui.Message = label({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -52), Size = UDim2.new(1, -36, 0, 22), Text = "", TextSize = 14 }, frame)

	function ui.next()
		ui.order += 1
		return ui.order
	end
	function ui.refresh()
		for _, f in ipairs(ui.refreshers) do f() end
	end
	function ui.onRefresh(f) table.insert(ui.refreshers, f) end
	function ui.title(text)
		return label({ Size = UDim2.new(1, 0, 0, 22), Text = text, TextSize = 17, TextColor3 = Color3.fromRGB(255, 190, 120), LayoutOrder = ui.next() }, ui.List)
	end
	function ui.note(height, get)
		local l = label({ Size = UDim2.new(1, 0, 0, height), TextSize = 14, Font = Enum.Font.Gotham, Text = "", LayoutOrder = ui.next(), TextYAlignment = Enum.TextYAlignment.Top }, ui.List)
		ui.onRefresh(function() l.Text = get() end)
		return l
	end
	function ui.choices(options, get, set, perRow)
		perRow = perRow or #options
		local rows = math.ceil(#options / perRow)
		local box = make("Frame", { Size = UDim2.new(1, 0, 0, rows * 42 - 4), BackgroundTransparency = 1, LayoutOrder = ui.next() }, ui.List)
		for i, o in ipairs(options) do
			local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
			local b = button({
				Position = UDim2.new(col / perRow, 2, 0, row * 42), Size = UDim2.new(1 / perRow, -4, 0, 38), Text = o.Text, TextSize = o.Size or 13,
			}, box)
			b.Activated:Connect(function()
				set(o.Id)
				ui.refresh()
			end)
			ui.onRefresh(function() b.BackgroundColor3 = get() == o.Id and (o.Color or RED) or OFF end)
		end
	end
	function ui.input(placeholder, max, get, set)
		local box = make("TextBox", {
			Size = UDim2.new(1, -4, 0, 38), BackgroundColor3 = PAPER, TextColor3 = INK, PlaceholderText = placeholder, PlaceholderColor3 = GREY,
			Text = "", Font = Enum.Font.GothamBold, TextSize = 16, ClearTextOnFocus = false, BorderSizePixel = 0, LayoutOrder = ui.next(),
		}, ui.List)
		round(box)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local length = utf8.len(box.Text)
			if length and length > max then
				box.Text = string.sub(box.Text, 1, (utf8.offset(box.Text, max + 1) or max + 1) - 1)
			end
			set(box.Text)
		end)
		ui.onRefresh(function() if box.Text ~= get() then box.Text = get() end end)
	end
	function ui.say(ok, text)
		ui.Message.Text = keyed(text)
		ui.Message.TextColor3 = ok and Color3.fromRGB(140, 230, 160) or Color3.fromRGB(255, 150, 130)
	end
	return ui
end

local function optionsFrom(order, source)
	local out = {}
	for i, id in ipairs(order) do out[i] = { Id = id, Text = source[id].Name } end
	return out
end
local function optionsList(names, size)
	local out = {}
	for i, name in ipairs(names) do out[i] = { Id = i, Text = name, Size = size } end
	return out
end
local colorOptions = {}
for i, c in ipairs(Config.Colors) do colorOptions[i] = { Id = i, Text = c.Name, Color = c.Color } end

local sending = false
local function ask(ui, kind, slot, spec)
	if sending then return false end
	sending = true
	ui.say(true, "...")
	local ok, success, text = pcall(function() return workshop:InvokeServer(kind, slot, spec) end)
	sending = false
	ui.say(ok and success, ok and text or "Le serveur n'a pas répondu.")
	return ok and success
end

S.OFF, S.newPanel, S.optionsFrom, S.optionsList, S.colorOptions, S.ask = OFF, newPanel, optionsFrom, optionsList, colorOptions, ask
end

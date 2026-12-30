-- Écran du joueur : bulles d'action des PNJ et des objets. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
return function(S)
local player, PAPER, make, label = S.player, S.PAPER, S.make, S.label

-- Bulles d'action : un sceau rouge avec la touche, et une plaque d'encre
do
	local service = game:GetService("ProximityPromptService")
	local BRUSH, GILT = Color3.fromRGB(28, 20, 24), Color3.fromRGB(214, 172, 92)
	service.PromptShown:Connect(function(prompt, input)
		if prompt.Style ~= Enum.ProximityPromptStyle.Custom then return end
		local touch = input == Enum.ProximityPromptInputType.Touch
		local wide = math.clamp(math.max(utf8.len(prompt.ObjectText) or 0, (utf8.len(prompt.ActionText) or 0) * 1.25) * 8.6 + 84, 150, 330)
		local board = make("BillboardGui", {
			Name = "BulleMurim", Adornee = prompt.Parent, AlwaysOnTop = true, LightInfluence = 0, Active = true, ResetOnSpawn = false,
			Size = UDim2.new(0, wide, 0, 58), StudsOffsetWorldSpace = Vector3.new(0, prompt.Name == "ProximityPrompt" and prompt.Parent.Name == "Oreille" and 0 or 2.2, 0),
			SizeOffset = prompt.Parent.Name == "Oreille" and Vector2.new(0.62, 0) or Vector2.new(0, 0.3),
		}, player.PlayerGui)
		local plate = make("TextButton", {
			Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 10, 0.5, 0), Size = UDim2.new(1, -22, 0, 46),
			BackgroundColor3 = BRUSH, BackgroundTransparency = 0.08, BorderSizePixel = 0,
		}, board)
		make("UICorner", { CornerRadius = UDim.new(0, 7) }, plate)
		make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 130, 140)), Rotation = 90 }, plate)
		-- Un filet doré en haut et en bas, comme un rouleau
		for _, y in ipairs({ 0, 1 }) do
			make("Frame", { AnchorPoint = Vector2.new(0.5, y), Position = UDim2.new(0.5, 0, y, y == 0 and 3 or -3), Size = UDim2.new(1, -16, 0, 1), BackgroundColor3 = GILT, BorderSizePixel = 0, BackgroundTransparency = 0.3 }, plate)
		end
		local gauge = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -2), Size = UDim2.new(0, 0, 0, 3), BackgroundColor3 = GILT, BorderSizePixel = 0 }, plate)
		label({ Position = UDim2.new(0, 38, 0, 5), Size = UDim2.new(1, -46, 0, 15), Text = prompt.ObjectText, TextSize = 12, TextColor3 = GILT, Font = Enum.Font.GothamMedium, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }, plate)
		label({ Position = UDim2.new(0, 38, 0, 20), Size = UDim2.new(1, -46, 0, 21), Text = prompt.ActionText, TextSize = 17, TextColor3 = PAPER, Font = Enum.Font.GothamBold, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }, plate)
		-- Le sceau
		local seal = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(0, 42, 0, 42), BackgroundColor3 = Color3.fromRGB(178, 32, 30), BorderSizePixel = 0, Rotation = -5, ZIndex = 3 }, plate)
		make("UICorner", { CornerRadius = UDim.new(0, 5) }, seal)
		make("UIStroke", { Color = BRUSH, Thickness = 2 }, seal)
		local inner = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, -9, 1, -9), BackgroundTransparency = 1, ZIndex = 4 }, seal)
		make("UIStroke", { Color = Color3.fromRGB(255, 226, 200), Thickness = 1.5, Transparency = 0.25 }, inner)
		label({ Size = UDim2.new(1, 0, 1, 0), Text = touch and "話" or UserInputService:GetStringForKeyCode(input == Enum.ProximityPromptInputType.Gamepad and prompt.GamepadKeyCode or prompt.KeyboardKeyCode), TextSize = 21, Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(255, 240, 222), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5 }, seal)
		local scale = make("UIScale", { Scale = 0.6 }, plate)
		TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()

		local links = {}
		local tween
		table.insert(links, prompt.PromptButtonHoldBegan:Connect(function()
			tween = TweenService:Create(gauge, TweenInfo.new(prompt.HoldDuration, Enum.EasingStyle.Linear), { Size = UDim2.new(1, -16, 0, 3) })
			tween:Play()
		end))
		table.insert(links, prompt.PromptButtonHoldEnded:Connect(function()
			if tween then tween:Cancel() end
			gauge.Size = UDim2.new(0, 0, 0, 3)
		end))
		-- Au doigt ou à la souris, on appuie sur la plaque
		local held = false
		local function letGo()
			if held then
				held = false
				prompt:InputHoldEnd()
			end
		end
		plate.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				held = true
				prompt:InputHoldBegin()
			end
		end)
		table.insert(links, UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then letGo() end
		end))
		prompt.PromptHidden:Once(function()
			letGo()
			for _, link in ipairs(links) do link:Disconnect() end
			board:Destroy()
		end)
	end)
end
end

-- Écran du joueur : bannières du dojo et repère du QG. S : ce que les morceaux de l'écran se partagent (voir Client.lua)
local Workspace = game:GetService("Workspace")
return function(S)
local Config, arena, state, make, label = S.Config, S.arena, S.state, S.make, S.label

-- Bannières du dojo : chacun y voit le blason de sa propre secte
local function drawBanners()
	local banners = arena:FindFirstChild("Bannieres")
	if not banners then return end
	for _, b in ipairs(banners:GetChildren()) do
		local surface = b:FindFirstChildOfClass("SurfaceGui")
		if surface then
			surface:ClearAllChildren()
			if state.Sect then
				b.Color = Config.Colors[state.Sect.Color].Color
				local box = make("Frame", { Position = UDim2.new(0.1, 0, 0.2, 0), Size = UDim2.new(0.8, 0, 0.5, 0), BackgroundTransparency = 1 }, surface)
				Config.DrawEmblem(box, state.Sect)
			else
				label({ Size = UDim2.new(1, 0, 1, 0), Text = "武", TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center }, surface)
			end
		end
	end
end

-- Repère visible de loin au-dessus de son QG
local beacon = make("Part", { Name = "RepereQG", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(1, 1, 1) }, nil)
local beaconGui = make("BillboardGui", { Size = UDim2.new(0, 160, 0, 24), AlwaysOnTop = true, LightInfluence = 0 }, beacon)
local beaconText = label({ Size = UDim2.new(1, 0, 1, 0), Text = "", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2 }, beaconGui)
local function placeBeacon()
	local land = state.Land
	beacon.Parent = land and Workspace or nil
	if land then beacon.Position = Vector3.new(land.X, land.Y + 50, land.Z) end
end

S.drawBanners, S.beacon, S.beaconGui, S.beaconText, S.placeBeacon = drawBanners, beacon, beaconGui, beaconText, placeBeacon
end

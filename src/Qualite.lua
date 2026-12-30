-- Écran du joueur : qualité des effets. « Auto » prend les effets légers sur téléphone, ou quand les images par seconde s'écroulent.
-- Une seule passe sur les effets du monde, les siens et ceux que le serveur a posés : fumées, étincelles, traînées, lumières.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Q = { Low = false, Choice = "Auto" }
local PART = 0.4 -- ce qui reste des particules en qualité légère
local slow = false

-- La valeur d'origine reste écrite sur l'effet, de ce côté-ci seulement : on la rend telle quelle
local function swap(o, prop, light)
	local full = o:GetAttribute("Plein")
	if Q.Low then
		if full == nil then
			full = o[prop]
			o:SetAttribute("Plein", full)
		end
		o[prop] = light(full)
	elseif full ~= nil then
		o[prop] = full
		o:SetAttribute("Plein", nil)
	end
end
local function off() return false end
local function dress(o)
	if o:IsA("ParticleEmitter") then
		swap(o, "Rate", function(full) return full * PART end)
	elseif o:IsA("Beam") then
		swap(o, "Segments", function(full) return math.min(full, 4) end)
	elseif o:IsA("PointLight") or o:IsA("SpotLight") then
		swap(o, "Shadows", off)
	end
end
local pass = 0
local function apply()
	pass += 1
	local mine = pass
	for _, o in ipairs(Lighting:GetChildren()) do if o:IsA("BloomEffect") then swap(o, "Enabled", off) end end
	-- Le monde compte des dizaines de milliers de pièces : on le parcourt par morceaux, pour ne pas figer l'image
	task.spawn(function()
		for i, o in ipairs(Workspace:GetDescendants()) do
			if pass ~= mine then return end
			dress(o)
			if i % 4000 == 0 then task.wait() end
		end
	end)
end
local function decide()
	local low = Q.Choice == "Legere" or Q.Choice == "Auto" and (Q.Touch or slow)
	if low == Q.Low then return end
	Q.Low = low
	apply()
end
function Q.Set(choice)
	if choice ~= "Auto" and choice ~= "Legere" and choice ~= "Complete" or choice == Q.Choice then return end
	Q.Choice, slow = choice, false
	decide()
end
-- Le réglage gardé par le serveur : une seule fois, ensuite c'est cet écran qui décide
function Q.Load(saved)
	if Q.Loaded then return end
	Q.Loaded = true
	if saved then Q.Set(saved) end
end
function Q.Start(touch)
	Q.Touch = touch
	Workspace.DescendantAdded:Connect(function(o) if Q.Low then dress(o) end end)
	decide()
	-- Dix secondes sous 28 images par seconde : on allège, et on ne revient pas en arrière tout seul
	local frames, since, bad = 0, 0, 0
	RunService.Heartbeat:Connect(function(dt)
		frames, since = frames + 1, since + dt
		if since < 2 then return end
		bad = frames / since < 28 and bad + 1 or 0
		frames, since = 0, 0
		if bad >= 5 and Q.Choice == "Auto" and not slow then
			slow = true
			decide()
		end
	end)
end
return Q

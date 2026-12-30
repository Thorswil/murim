-- Les étages du grand siège de l'Alliance : même charpente que les grands domaines, le chef reçoit tout en haut
do
	local seat = CFrame.new(Config.Plains + Vector3.new(0, 0, -232)) * CFrame.Angles(0, math.pi, 0)
	local rgb = Color3.fromRGB
	local k = Kit.new("SiegeEtages", seat * CFrame.new(0, 0, 4), { Post = rgb(150, 32, 32), Wall = WHITE, Tile = rgb(44, 54, 92), Ridge = rgb(30, 34, 58), Trim = rgb(46, 58, 110), Stone = rgb(214, 210, 200), Rug = rgb(150, 32, 32), Flag = rgb(46, 58, 110) })
	local fy, fw, fd = k.floors(k.At(0, 0, 0), 82, 28, 17, 20, 4.2, { Floors = 3, Slim = 0.86, Top = true })
	local peak = k.roof(k.At(0, fy, 0), fw + 18, fd + 18, { Skirt = 0.25 })
	k.put(1.2, 5, 1.2, peak * CFrame.new(0, 3, 0), C.Gold, M.Metal)
	k.egg(3, 3, 3, peak * CFrame.new(0, 6.6, 0), C.Gold, M.Metal, k.Quiet)
	-- La grande enseigne, accrochée à la galerie du premier étage
	local board = k.box(26, 5, 0.7, 0, 25.6, -15.6, rgb(34, 30, 34), M.Wood)
	Build.write(board, "Alliance murim", Enum.NormalId.Front, C.Gold)
	k.box(27, 0.5, 1, 0, 30.6, -15.6, C.Gold, M.Metal)
	k.box(27, 0.5, 1, 0, 25.1, -15.6, C.Gold, M.Metal)
	-- L'audience du chef, devant son siège
	local t = Config.Trone
	local court = Build.model(arena, "LieuTrone", true)
	Build.prompt(part(Vector3.new(1, 1, 1), CFrame.new(t), DARK, M.Wood, { Name = "Table", Transparency = 1, CanCollide = false, CanQuery = false }, court), "Demander audience", "Chef de l'Alliance", 0, 11)
end

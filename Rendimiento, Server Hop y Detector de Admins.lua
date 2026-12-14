-- ==========================================
-- ⚡ MÓDULO DE RENDIMIENTO, SESIÓN, SERVER HOP Y DETECTOR DE ADMINS
-- ==========================================
local SERVERS_FILE = "xcs_servers.json"

local function optimizeSingleInstance(obj)
	if obj:IsA("BasePart") then
		if not Modules.gfxBackup[obj] then
			Modules.gfxBackup[obj] = { Material = obj.Material, Reflectance = obj.Reflectance, CastShadow = obj.CastShadow }
		end
		obj.Material = Enum.Material.SmoothPlastic
		obj.Reflectance = 0
		obj.CastShadow = false
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
		if not Modules.gfxBackup[obj] then
			Modules.gfxBackup[obj] = { Enabled = obj.Enabled }
		end
		obj.Enabled = false
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		if not Modules.gfxBackup[obj] then
			Modules.gfxBackup[obj] = { Transparency = obj.Transparency }
		end
		obj.Transparency = 1
	end
end

function Funcs.toggleFPSBooster(state)
	Config.FPSBooster = state
	saveStore()

	if state then
		Modules.savedGfxLighting = {
			GlobalShadows = Services.Lighting.GlobalShadows,
			FogEnd = Services.Lighting.FogEnd,
			EnvironmentDiffuseScale = Services.Lighting.EnvironmentDiffuseScale,
			EnvironmentSpecularScale = Services.Lighting.EnvironmentSpecularScale,
		}
		Services.Lighting.GlobalShadows = false
		Services.Lighting.FogEnd = 9e9
		pcall(function()
			Services.Lighting.EnvironmentDiffuseScale = 0
			Services.Lighting.EnvironmentSpecularScale = 0
		end)

		task.spawn(function()
			local descendants = Services.Workspace:GetDescendants()
			for i, obj in ipairs(descendants) do
				if not Config.FPSBooster or Runtime.hubUnloaded then break end
				optimizeSingleInstance(obj)
				if i % 250 == 0 then
					task.wait()
				end
			end
		end)

		Stealth.Disconnect(Modules.fpsDescendantConn)
		Modules.fpsDescendantConn = Services.Workspace.DescendantAdded:Connect(function(obj)
			if Config.FPSBooster and not Runtime.hubUnloaded then
				optimizeSingleInstance(obj)
			end
		end)
	else
		Stealth.Disconnect(Modules.fpsDescendantConn)
		Modules.fpsDescendantConn = nil

		if Modules.savedGfxLighting.GlobalShadows ~= nil and not State.Fullbright and not State.NoFog then
			Services.Lighting.GlobalShadows = Modules.savedGfxLighting.GlobalShadows
			Services.Lighting.FogEnd = Modules.savedGfxLighting.FogEnd
			pcall(function()
				Services.Lighting.EnvironmentDiffuseScale = Modules.savedGfxLighting.EnvironmentDiffuseScale
				Services.Lighting.EnvironmentSpecularScale = Modules.savedGfxLighting.EnvironmentSpecularScale
			end)
		end

		for obj, props in pairs(Modules.gfxBackup) do
			if obj and obj.Parent then
				for propName, origVal in pairs(props) do
					pcall(function() obj[propName] = origVal end)
				end
			end
		end
		Modules.gfxBackup = setmetatable({}, { __mode = "k" })
	end
end

HubMaid:GiveTask(LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK and not Runtime.hubUnloaded then
		pcall(function()
			Services.VirtualUser:CaptureController()
			Services.VirtualUser:ClickButton2(Vector2.zero)
		end)
	end
end))

function Funcs.performRejoin(btn)
	local origText = btn and btn.Text or ""
	if btn then btn.Text = "⏳ Reconectando..." end
	local ok = pcall(function()
		Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)
	if not ok and btn then
		btn.Text = "❌ No se pudo reconectar"
		task.wait(1.5)
		if btn and btn.Parent then btn.Text = origText end
	end
end

local function loadVisitedServers()
	pcall(function()
		if isfile and readfile and isfile(SERVERS_FILE) then
			local decoded = Services.HttpService:JSONDecode(readfile(SERVERS_FILE))
			if type(decoded) == "table" then
				Modules.visitedStore = decoded
			end
		end
	end)
	local placeKey = tostring(game.PlaceId)
	if type(Modules.visitedStore[placeKey]) ~= "table" then
		Modules.visitedStore[placeKey] = {}
	end
end

local function saveVisitedServers()
	pcall(function()
		if writefile then
			writefile(SERVERS_FILE, Services.HttpService:JSONEncode(Modules.visitedStore))
		end
	end)
end

local function markServerVisited(jobId)
	if not jobId or jobId == "" then return end
	local placeKey = tostring(game.PlaceId)
	if type(Modules.visitedStore[placeKey]) ~= "table" then
		Modules.visitedStore[placeKey] = {}
	end
	Modules.visitedStore[placeKey][jobId] = true
	saveVisitedServers()
end

loadVisitedServers()
markServerVisited(game.JobId)

HubMaid:GiveTask(Services.TeleportService.TeleportInitFailed:Connect(function(_, teleportResult)
	Runtime.isHopping = false
	if Runtime.activeTpBtn and Runtime.activeTpBtn.Parent then
		local msg = "⚠️ Error TP"
		if teleportResult == Enum.TeleportResult.GameFull then
			msg = "⚠️ Lleno (772)"
		elseif teleportResult == Enum.TeleportResult.Unauthorized then
			msg = "🔒 Privado"
		end
		Runtime.activeTpBtn.Text = msg
		local btnRef, origRef = Runtime.activeTpBtn, Runtime.activeTpOrigText
		Runtime.activeTpBtn = nil
		task.delay(1.8, function()
			if btnRef and btnRef.Parent and origRef then
				btnRef.Text = origRef
			end
		end)
	end
end))

function Funcs.performServerHop(btn, mode)
	if Runtime.isHopping then return end
	Runtime.isHopping = true
	local origText = btn and btn.Text or ""
	Runtime.activeTpBtn = btn
	Runtime.activeTpOrigText = origText
	local hopMode = mode or "BestPing"
	local apiOrder = (hopMode == "Asc") and "Asc" or "Desc"
	if btn then btn.Text = "🔍 Buscando mejor ping..." end

	task.spawn(function()
		local placeKey = tostring(game.PlaceId)
		local visited = Modules.visitedStore[placeKey] or {}
		local collected = {}
		local cursor = nil

		for _ = 1, 2 do
			local ok, res = pcall(function()
				local url = string.format(
					"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100%s",
					game.PlaceId,
					apiOrder,
					cursor and ("&cursor=" .. Services.HttpService:UrlEncode(cursor)) or ""
				)
				return Services.HttpService:JSONDecode(game:HttpGet(url))
			end)

			if ok and res and type(res.data) == "table" then
				for _, srv in ipairs(res.data) do
					table.insert(collected, srv)
				end
				cursor = res.nextPageCursor
				if not cursor or cursor == "" then break end
			else
				break
			end
		end

		if #collected > 0 then
			local validServers = {}
			for _, srv in ipairs(collected) do
				local playing = tonumber(srv.playing)
				local maxP = tonumber(srv.maxPlayers)
				if srv.id and srv.id ~= game.JobId and playing and maxP then
					local freeSlots = maxP - playing
					local minFree = (hopMode == "BestPing") and 2
						or ((maxP >= 15) and 6 or math.max(2, math.floor(maxP * 0.2)))

					if freeSlots >= minFree and playing >= 1 then
						local rawPing = tonumber(srv.ping)
						srv._cleanPing = (rawPing and rawPing > 0) and rawPing or 9999
						srv._cleanFps = tonumber(srv.fps) or 0
						table.insert(validServers, srv)
					end
				end
			end

			local unvisited = {}
			for _, srv in ipairs(validServers) do
				if not visited[srv.id] then
					table.insert(unvisited, srv)
				end
			end

			if #unvisited == 0 and #validServers > 0 then
				Modules.visitedStore[placeKey] = { [game.JobId] = true }
				saveVisitedServers()
				unvisited = validServers
				if btn then btn.Text = "🔄 Lista reiniciada..." end
				task.wait(0.35)
			end

			if #unvisited > 0 then
				table.sort(unvisited, function(a, b)
					if a._cleanPing ~= b._cleanPing then
						return a._cleanPing < b._cleanPing
					end
					return a._cleanFps > b._cleanFps
				end)

				local topPool = math.min(#unvisited, 3)
				local chosen = unvisited[math.random(1, topPool)]
				markServerVisited(chosen.id)

				local pingTag = (chosen._cleanPing < 9999)
					and (" • " .. math.floor(chosen._cleanPing) .. "ms")
					or ""
				if btn then
					btn.Text = string.format("✅ Entrando (%d/%d%s)...", chosen.playing, chosen.maxPlayers, pingTag)
				end

				local tpOk = pcall(function()
					Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.id, LocalPlayer)
				end)
				if tpOk then
					task.delay(6, function()
						if Runtime.isHopping then
							Runtime.isHopping = false
							if btn and btn.Parent then btn.Text = origText end
						end
					end)
					return
				end
			end
		end

		if btn then
			btn.Text = "⚠️ Sin servidores"
			task.wait(1.5)
			if btn and btn.Parent then btn.Text = origText end
		end
		Runtime.isHopping = false
	end)
end

-- ==========================================
-- 🚨 DETECTOR DE ADMINS / STAFF + AUTO-HOP
-- ==========================================
local STAFF_KEYWORDS = {
	"admin", "mod", "staff", "dev", "owner", "creador",
	"fundador", "helper", "support", "gm", "game master", "manager"
}
local STAFF_ATTRS = {
	"IsAdmin", "Admin", "Moderator", "IsMod", "Staff", "IsStaff", "Developer", "IsDev"
}

local function isStaffRoleString(roleStr)
	if not roleStr or roleStr == "" then return false end
	local low = string.lower(tostring(roleStr))
	for _, kw in ipairs(STAFF_KEYWORDS) do
		if string.find(low, kw, 1, true) then
			return true
		end
	end
	return false
end

local function showAdminAlertBanner(plr, reasonText, autoHopping)
	if not UI.ScreenGui or not UI.ScreenGui.Parent then return end
	if Modules.activeAdminBanner and Modules.activeAdminBanner.Parent then
		Modules.activeAdminBanner:Destroy()
		Modules.activeAdminBanner = nil
	end

	local banner = Stealth.New("Frame", UI.ScreenGui)
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 14)
	banner.Size = UDim2.new(0, 290, 0, 44)
	banner.BackgroundColor3 = THEME.BgMain
	banner.BackgroundTransparency = 0.08
	banner.ZIndex = 50
	Stealth.New("UICorner", banner).CornerRadius = UDim.new(0, 9)
	UI.applyNeonStroke(banner, THEME.AccentRed, 0.1, 1.6)
	Modules.activeAdminBanner = banner

	local titleLbl = Stealth.New("TextLabel", banner)
	titleLbl.Size = UDim2.new(1, -34, 0, 18)
	titleLbl.Position = UDim2.new(0, 10, 0, 4)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "🚨 ADMIN DETECTADO: " .. plr.DisplayName
	titleLbl.TextColor3 = THEME.AccentRed
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 10
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left

	local subLbl = Stealth.New("TextLabel", banner)
	subLbl.Size = UDim2.new(1, -34, 0, 16)
	subLbl.Position = UDim2.new(0, 10, 0, 22)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = autoHopping
		and (reasonText .. " • Cambiando de sala...")
		or (reasonText .. " (@" .. plr.Name .. ")")
	subLbl.TextColor3 = THEME.TextMain
	subLbl.Font = Enum.Font.GothamMedium
	subLbl.TextSize = 9
	subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	subLbl.TextXAlignment = Enum.TextXAlignment.Left

	local closeBtn = Stealth.New("TextButton", banner)
	closeBtn.Size = UDim2.new(0, 20, 0, 20)
	closeBtn.Position = UDim2.new(1, -26, 0.5, -10)
	closeBtn.BackgroundColor3 = THEME.AccentRed
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = THEME.TextMain
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 9
	Stealth.New("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
	closeBtn.MouseButton1Click:Connect(function()
		if banner and banner.Parent then banner:Destroy() end
	end)

	task.delay(9, function()
		if banner and banner.Parent then
			banner:Destroy()
		end
	end)
end

function Funcs.checkPlayerAdmin(plr)
	if not Config.AdminDetector or Runtime.hubUnloaded then return false end
	if not plr or plr == LocalPlayer then return false end

	task.spawn(function()
		local isAdmin = false
		local reason = ""

		if game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId then
			isAdmin = true
			reason = "Creador del Juego"
		elseif game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
			local okRank, rank = pcall(function()
				return plr:GetRankInGroup(game.CreatorId)
			end)
			local okRole, role = pcall(function()
				return plr:GetRoleInGroup(game.CreatorId)
			end)
			local numRank = (okRank and tonumber(rank)) or 0
			local strRole = (okRole and tostring(role)) or ""

			if numRank >= 200 or isStaffRoleString(strRole) then
				isAdmin = true
				reason = (strRole ~= "" and strRole ~= "Guest")
					and ("Rango: " .. strRole .. " (" .. numRank .. ")")
					or ("Rango Grupo: " .. numRank)
			end
		end

		if not isAdmin then
			for _, attrName in ipairs(STAFF_ATTRS) do
				local val = plr:GetAttribute(attrName)
				if val == true or (type(val) == "string" and isStaffRoleString(val)) then
					isAdmin = true
					reason = "Atributo: " .. attrName
					break
				end
			end
		end

		if isAdmin and Config.AdminDetector and not Runtime.hubUnloaded then
			local alreadyNotified = Modules.detectedAdmins[plr.UserId]
			Modules.detectedAdmins[plr.UserId] = reason

			local shouldHop = (Config.AdminAutoHop == true) and not Runtime.adminAutoHopTriggered
			if not alreadyNotified or shouldHop then
				showAdminAlertBanner(plr, reason, shouldHop)
			end

			if shouldHop then
				Runtime.adminAutoHopTriggered = true
				Funcs.performServerHop(nil, "BestPing")
			end
		end
	end)
end

function Funcs.scanAllAdmins()
	if not Config.AdminDetector then return end
	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			Funcs.checkPlayerAdmin(plr)
		end
	end
end

-- ==========================================
-- 💾 SISTEMA UNIFICADO DE CONFIGURACIÓN POR JUEGO (JSON)
-- ==========================================
local CONFIG_FILE = "xcs_config.json"

local function buildDefaultProfile(forTouch)
	local showQuickByDefault = (forTouch == true) or isTouchDevice
	return {
		Theme = "Neon Cyan",
		GlassTransparency = 0.12,
		UiScale = 1.0,
		FlySpeed = 50,
		FreeCamSpeed = 50,
		HitboxSize = 8,
		HitboxTransparency = 0.70,
		AntiAFK = true,
		FPSBooster = false,
		LockButtons = false,
		AdminDetector = true,
		AdminAutoHop = false,
		ESPEnemies = true,
		ESPTeammates = true,
		ESPIgnoreTeams = false,
		ESPNPCs = false,
		ESPInteractives = false,
		ESPInteractiveRange = 200,
		ESPMode = "Wallhack",
		ESPBodyMarker = false,
		ESPInfo = false,
		ESPName = false,
		ESPHealth = false,
		ESPDistance = false,
		Keybinds = {
			Invisicam  = "V",
			Noclip     = "X",
			Fly        = "Z",
			FreeCam    = "C",
			Fullbright = "B",
			NoFog      = "N",
			Teleport   = "G",
			XRay       = "K",
			Delete     = "L",
			Restore    = "R",
			ESP        = "H",
			InfJump    = "J",
			AntiVoid   = "U",
			AntiSeats  = "Y",
		},
		QuickVisible = {
			TPS             = showQuickByDefault,
			Invisicam       = showQuickByDefault,
			FPXRay          = showQuickByDefault,
			ESP             = showQuickByDefault,
			DeleteMode      = showQuickByDefault,
			Noclip          = showQuickByDefault,
			InfJump         = showQuickByDefault,
			Fly             = showQuickByDefault,
			FreeCam         = showQuickByDefault,
			Fullbright      = showQuickByDefault,
			NoFog           = showQuickByDefault,
			ThirdPerson     = showQuickByDefault,
			InstantInteract = showQuickByDefault,
			AntiVoid        = showQuickByDefault,
			AntiSeats       = false,
			Restore         = showQuickByDefault,
		},
		Positions = {
			MainFrame             = {x = 20,  y = 90},
			MiniBtn               = {x = 15,  y = 200},
			Quick_TPS             = {x = 60,  y = 100},
			Quick_Invisicam       = {x = 100, y = 100},
			Quick_FPXRay          = {x = 140, y = 100},
			Quick_ESP             = {x = 180, y = 100},
			Quick_DeleteMode      = {x = 220, y = 100},
			Quick_Noclip          = {x = 60,  y = 145},
			Quick_InfJump         = {x = 100, y = 145},
			Quick_Fly             = {x = 140, y = 145},
			Quick_FreeCam         = {x = 180, y = 145},
			Quick_Fullbright      = {x = 220, y = 145},
			Quick_ThirdPerson     = {x = 260, y = 145},
			Quick_Restore         = {x = 60,  y = 190},
			Quick_InstantInteract = {x = 100, y = 190},
			Quick_AntiVoid        = {x = 140, y = 190},
			Quick_NoFog           = {x = 180, y = 190},
			Quick_AntiSeats       = {x = 220, y = 190},
		}
	}
end

local function deepCopy(tbl)
	local copy = {}
	for k, v in pairs(tbl) do
		copy[k] = (type(v) == "table") and deepCopy(v) or v
	end
	return copy
end

local function mergeMissing(target, defaults)
	for k, v in pairs(defaults) do
		if target[k] == nil then
			target[k] = (type(v) == "table") and deepCopy(v) or v
		elseif type(v) == "table" and type(target[k]) == "table" then
			mergeMissing(target[k], v)
		end
	end
end

local Store = {
	ActiveProfile = CURRENT_PLACE_KEY,
	GameBindings = {},
	Profiles = {
		Default = buildDefaultProfile(false),
		PC      = buildDefaultProfile(false),
		Movil   = buildDefaultProfile(true),
		[CURRENT_PLACE_KEY] = buildDefaultProfile(isTouchDevice),
	}
}

local function saveStore()
	if Store.ActiveProfile then
		Store.GameBindings[tostring(game.PlaceId)] = Store.ActiveProfile
	end
	pcall(function()
		if writefile then
			writefile(CONFIG_FILE, Services.HttpService:JSONEncode(Store))
		end
	end)
end

local function loadStore()
	pcall(function()
		if isfile and readfile and isfile(CONFIG_FILE) then
			local decoded = Services.HttpService:JSONDecode(readfile(CONFIG_FILE))
			if type(decoded) == "table" and type(decoded.Profiles) == "table" then
				Store = decoded
			end
		end
	end)
	if type(Store.Profiles) ~= "table" then Store.Profiles = {} end
	if type(Store.GameBindings) ~= "table" then Store.GameBindings = {} end

	if not Store.Profiles.Default then Store.Profiles.Default = buildDefaultProfile(false) end
	if not Store.Profiles.PC then Store.Profiles.PC = buildDefaultProfile(false) end
	if not Store.Profiles.Movil then Store.Profiles.Movil = buildDefaultProfile(true) end
	if not Store.Profiles[CURRENT_PLACE_KEY] then
		local baseSource = Store.Profiles[Store.ActiveProfile] or Store.Profiles.Default
		Store.Profiles[CURRENT_PLACE_KEY] = deepCopy(baseSource)
	end

	local boundProfile = Store.GameBindings[tostring(game.PlaceId)]
	if boundProfile and Store.Profiles[boundProfile] then
		Store.ActiveProfile = boundProfile
	elseif not Store.ActiveProfile or not Store.Profiles[Store.ActiveProfile] then
		Store.ActiveProfile = CURRENT_PLACE_KEY
	end

	for _, profData in pairs(Store.Profiles) do
		if type(profData) == "table" then
			mergeMissing(profData, buildDefaultProfile(isTouchDevice))
		end
	end
end

loadStore()
local Config = Store.Profiles[Store.ActiveProfile]
if Config.ESPTeammates == nil then Config.ESPTeammates = true end
if Config.ESPEnemies == nil then Config.ESPEnemies = true end
local THEME = PRESET_THEMES[Config.Theme] or PRESET_THEMES["Neon Cyan"]

local function getSavedUDim2(key)
	local pos = Config.Positions and Config.Positions[key]
	if pos and type(pos.x) == "number" and type(pos.y) == "number" then
		return UDim2.new(0, pos.x, 0, pos.y)
	end
	return UDim2.new(0, 50, 0, 50)
end

local function setSavedUDim2(key, udim)
	if not Config.Positions then Config.Positions = {} end
	Config.Positions[key] = {x = math.floor(udim.X.Offset), y = math.floor(udim.Y.Offset)}
	saveStore()
end

-- ==========================================
-- ⚙️ ESTADOS, CONTENEDORES Y CACHÉS GLOBALES
-- ==========================================
local State = {
	TPS = false, Invisicam = false, FPXRay = false, ESP = false,
	DeleteMode = false, Noclip = false, InfJump = false, Fly = false,
	FreeCam = false, Fullbright = false, NoFog = false, ThirdPerson = false,
	InstantInteract = false, HitboxExpander = false, AntiVoid = false,
	AntiSeats = false,
}

local Runtime = {
	isReady = false,
	quickButtonsMaster = true,
	hubUnloaded = false,
	listeningFor = nil,
	spectatingPlayer = nil,
	attachedPlayer = nil,
	attachOrbitMode = false,
	headPoseEnabled = true,
	filterQuery = "",
	playersSubView = "Server",
	ActiveTabName = nil,
	isHopping = false,
	activeTpBtn = nil,
	activeTpOrigText = nil,
	isRefreshingFriends = false,
	muteAllActive = false,
	adminAutoHopTriggered = false,
}

local QuickButtons = {}
local QuickButtonStrokes = {}
local QuickVisibilityToggles = {}
local ToggleUpdaters = {}
local ThemeCallbacks = {}

local function registerThemeCallback(fn)
	table.insert(ThemeCallbacks, fn)
	pcall(fn, THEME)
end

local Modules = {
	noclipConn = nil,
	cachedCharParts = {},
	originalPartCollide = setmetatable({}, { __mode = "k" }),
	flyConn = nil,
	flyAttachment = nil,
	flyLinearVel = nil,
	flyAlignOri = nil,
	antiVoidConn = nil,
	lastSafeCFrame = nil,
	lastDeathCFrame = nil,
	deathTrackConn = nil,
	antiSeatsConn = nil,
	antiSeatsAddedConn = nil,
	savedSeats = setmetatable({}, { __mode = "k" }),
	fpXRayConn = nil,
	invisicamConn = nil,
	savedInvisicam = nil,
	thirdPersonConn = nil,
	transparentParts = {},
	deletedPartsMemory = {},
	espEntries = {},
	espCharConns = {},
	npcCache = {},
	npcScanInitialized = false,
	lastNPCFullScan = 0,
	interactiveCache = {},
	interactiveScanInitialized = false,
	freeCamConn = nil,
	freeCamRotateConn = nil,
	camYaw = 0,
	camPitch = 0,
	camPos = Vector3.zero,
	savedLighting = {},
	fullbrightConn = nil,
	noFogConn = nil,
	savedFogLighting = {},
	savedAtmospheres = setmetatable({}, { __mode = "k" }),
	xrayFilterList = {},
	xrayRayParams = RaycastParams.new(),
	gfxBackup = setmetatable({}, { __mode = "k" }),
	savedGfxLighting = {},
	fpsDescendantConn = nil,
	visitedStore = {},
	waypointsStore = {},
	originalPromptDurations = setmetatable({}, { __mode = "k" }),
	instantPromptShownConn = nil,
	instantPromptAddedConn = nil,
	mutedPlayers = {},
	originalSoundVolumes = setmetatable({}, { __mode = "k" }),
	muteCharConns = {},
	originalHitboxProps = setmetatable({}, { __mode = "k" }),
	attachSteppedConn = nil,
	attachHeartbeatConn = nil,
	attachRenderConn = nil,
	attachGravityForce = nil,
	attachGravityAtt = nil,
	attachOrigCollide = setmetatable({}, { __mode = "k" }),
	sitAnimInstance = nil,
	sitAnimTrack = nil,
	customAnimInstance = nil,
	customAnimTrack = nil,
	customAnimSpeed = 1.0,
	playerOrderCounter = 0,
	playerCards = {},
	friendCards = {},
	detectedAdmins = {},
	activeAdminBanner = nil,
}
Modules.xrayRayParams.FilterType = Enum.RaycastFilterType.Exclude

local Funcs = {}
local UI = {}
local Controls = { keybindRefreshers = {} }

-- ==========================================
-- 🛑 FUNCIÓN DE LIMPIEZA TOTAL (UNLOAD)
-- ==========================================
local function unloadHub()
	if Runtime.hubUnloaded then return end
	Runtime.hubUnloaded = true
	env[ENV_CLEANUP_KEY] = nil

	if Funcs.stopCustomAnimation then Funcs.stopCustomAnimation() end
	if Runtime.attachedPlayer and Funcs.detachPlayer then Funcs.detachPlayer(false) end
	if State.AntiVoid and Funcs.toggleAntiVoid then Funcs.toggleAntiVoid(false) end
	if State.AntiSeats and Funcs.toggleAntiSeats then Funcs.toggleAntiSeats(false) end
	if State.Invisicam and Funcs.toggleInvisicam then Funcs.toggleInvisicam(false) end
	if State.FPXRay and Funcs.toggleFPXRay then Funcs.toggleFPXRay(false) end
	if State.ESP and Funcs.toggleESP then Funcs.toggleESP(false) end
	if State.Noclip and Funcs.toggleNoclip then Funcs.toggleNoclip(false) end
	if State.Fly and Funcs.toggleFly then Funcs.toggleFly(false) end
	if State.FreeCam and Funcs.toggleFreeCam then Funcs.toggleFreeCam(false) end
	if State.NoFog and Funcs.toggleNoFog then Funcs.toggleNoFog(false) end
	if State.Fullbright and Funcs.toggleFullbright then Funcs.toggleFullbright(false) end
	if State.ThirdPerson and Funcs.toggleThirdPerson then Funcs.toggleThirdPerson(false) end
	if State.InstantInteract and Funcs.toggleInstantInteract then Funcs.toggleInstantInteract(false) end
	if State.HitboxExpander and Funcs.toggleHitboxExpander then Funcs.toggleHitboxExpander(false) end

	if Config.FPSBooster and Funcs.toggleFPSBooster then
		Funcs.toggleFPSBooster(false)
		Config.FPSBooster = true
		saveStore()
	end

	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer and Modules.mutedPlayers[plr.UserId] and Funcs.setPlayerMuted then
			Funcs.setPlayerMuted(plr, false)
		end
	end

	if Runtime.spectatingPlayer and Funcs.resetSpectate then
		Funcs.resetSpectate()
	end
	if Funcs.RestoreMap then
		Funcs.RestoreMap()
	end

	for _, conn in pairs(Modules.espCharConns) do Stealth.Disconnect(conn) end
	for _, conn in pairs(Modules.muteCharConns) do Stealth.Disconnect(conn) end
	HubMaid:DoCleaning()

	table.clear(Modules.espCharConns)
	table.clear(Modules.muteCharConns)
	table.clear(Modules.espEntries)
	table.clear(Modules.npcCache)
	table.clear(Modules.interactiveCache)
	table.clear(Modules.playerCards)
	table.clear(Modules.friendCards)
	table.clear(Modules.cachedCharParts)
	table.clear(Modules.transparentParts)
	table.clear(Modules.deletedPartsMemory)
	table.clear(Modules.detectedAdmins)
	table.clear(QuickButtons)
	table.clear(QuickButtonStrokes)
	table.clear(QuickVisibilityToggles)
	table.clear(ToggleUpdaters)
	table.clear(ThemeCallbacks)
end

env[ENV_CLEANUP_KEY] = unloadHub


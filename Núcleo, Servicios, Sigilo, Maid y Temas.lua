-- ==========================================
-- HUB: xcs (Neon Glass v3.9.2 - Full Modular & Delta Safe)
-- Blindaje Total + ESP Contornos + Hitbox + Waypoints + Anti-Void + Anti-Sillas + Admin Detector + Head Sit/Emotes + InfJump PC/Android + Perfiles por Juego + Mouse Side Buttons + Smart Roof/Edge TP
-- ==========================================

if not game:IsLoaded() then
	game.Loaded:Wait()
end
task.wait(0.35)

local env = (getgenv and getgenv()) or _G
local ENV_CLEANUP_KEY = "_xcs_rt_0x7f"
if type(env[ENV_CLEANUP_KEY]) == "function" then
	pcall(env[ENV_CLEANUP_KEY])
	task.wait(0.1)
end

local Services = {
	Players                = game:GetService("Players"),
	UserInputService       = game:GetService("UserInputService"),
	RunService             = game:GetService("RunService"),
	TweenService           = game:GetService("TweenService"),
	Workspace              = game:GetService("Workspace"),
	Lighting               = game:GetService("Lighting"),
	CoreGui                = game:GetService("CoreGui"),
	HttpService            = game:GetService("HttpService"),
	TeleportService        = game:GetService("TeleportService"),
	VirtualUser            = game:GetService("VirtualUser"),
	ProximityPromptService = game:GetService("ProximityPromptService"),
	GuiService             = game:GetService("GuiService"),
}

math.randomseed(math.floor((os.clock() * 10000) % 2147483647))

local LocalPlayer = Services.Players.LocalPlayer or Services.Players.PlayerAdded:Wait()
local Camera = Services.Workspace.CurrentCamera or Services.Workspace:FindFirstChildOfClass("Camera")
local isTouchDevice = Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled
local CURRENT_PLACE_KEY = "Game_" .. tostring(game.PlaceId)

-- ==========================================
-- 🛡️ MÓDULO DE SIGILO Y ANTI-DETECCIÓN GLOBAL
-- ==========================================
local Stealth = { _seed = tick() % 1000 }

local STEALTH_PREFIXES = {
	"UIContainer", "NodeMesh", "CacheBuffer", "RenderState",
	"StreamSlot", "PixelMatrix", "LayoutGroup", "ViewPort", "AssetStream"
}

function Stealth.Name()
	Stealth._seed += 1
	return STEALTH_PREFIXES[math.random(1, #STEALTH_PREFIXES)] .. "_" .. string.format("%08x", math.random(0, 0x7FFFFFFF))
end

function Stealth.RandomizeName(instance)
	if instance and typeof(instance) == "Instance" then
		pcall(function() instance.Name = Stealth.Name() end)
	end
end

function Stealth.New(className, parent)
	local inst = Instance.new(className)
	pcall(function() inst.Name = Stealth.Name() end)
	if parent then
		inst.Parent = parent
	end
	return inst
end

function Stealth.ProtectGui(gui)
	if not gui then return end
	Stealth.RandomizeName(gui)
	pcall(function()
		if syn and syn.protect_gui then
			syn.protect_gui(gui)
		elseif protectgui then
			protectgui(gui)
		end
	end)
	local ok = pcall(function()
		if gethui then
			local hui = gethui()
			if hui then gui.Parent = hui end
		end
	end)
	if not ok or not gui.Parent then
		pcall(function() gui.Parent = Services.CoreGui end)
	end
	if not gui.Parent then
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
		if pg then gui.Parent = pg end
	end
end

function Stealth.Disconnect(connection)
	if connection then
		pcall(function() connection:Disconnect() end)
	end
end

-- ==========================================
-- 🧹 GESTOR DE LIMPIEZA CENTRALIZADO (MAID)
-- ==========================================
local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ _tasks = {} }, Maid)
end

function Maid:GiveTask(taskObj)
	if not taskObj then return taskObj end
	table.insert(self._tasks, taskObj)
	return taskObj
end

function Maid:DoCleaning()
	for i = #self._tasks, 1, -1 do
		local taskObj = self._tasks[i]
		self._tasks[i] = nil
		local t = typeof(taskObj)
		if t == "RBXScriptConnection" then
			Stealth.Disconnect(taskObj)
		elseif t == "Instance" then
			pcall(function() taskObj:Destroy() end)
		elseif t == "function" then
			pcall(taskObj)
		elseif type(taskObj) == "table" and taskObj.Destroy then
			pcall(function() taskObj:Destroy() end)
		end
	end
end

local HubMaid = Maid.new()

-- ==========================================
-- 🎨 TEMAS NEON GLASS DINÁMICOS
-- ==========================================
local PRESET_THEMES = {
	["Neon Cyan"] = {
		BgMain      = Color3.fromRGB(13, 17, 26),
		BgHeader    = Color3.fromRGB(18, 24, 36),
		BgCard      = Color3.fromRGB(22, 29, 43),
		BgCardOn    = Color3.fromRGB(16, 48, 38),
		Accent      = Color3.fromRGB(0, 210, 255),
		AccentGreen = Color3.fromRGB(0, 220, 120),
		AccentRed   = Color3.fromRGB(235, 65, 85),
		AccentAmber = Color3.fromRGB(240, 150, 30),
		SwitchOff   = Color3.fromRGB(45, 55, 72),
		TextMain    = Color3.fromRGB(240, 245, 255),
		TextMuted   = Color3.fromRGB(145, 160, 185),
	},
	["Crimson"] = {
		BgMain      = Color3.fromRGB(22, 13, 18),
		BgHeader    = Color3.fromRGB(32, 18, 25),
		BgCard      = Color3.fromRGB(40, 22, 31),
		BgCardOn    = Color3.fromRGB(65, 22, 38),
		Accent      = Color3.fromRGB(255, 55, 95),
		AccentGreen = Color3.fromRGB(255, 75, 110),
		AccentRed   = Color3.fromRGB(235, 65, 85),
		AccentAmber = Color3.fromRGB(245, 165, 45),
		SwitchOff   = Color3.fromRGB(65, 42, 52),
		TextMain    = Color3.fromRGB(255, 240, 245),
		TextMuted   = Color3.fromRGB(185, 145, 160),
	},
	["Emerald"] = {
		BgMain      = Color3.fromRGB(12, 22, 18),
		BgHeader    = Color3.fromRGB(17, 32, 26),
		BgCard      = Color3.fromRGB(21, 40, 33),
		BgCardOn    = Color3.fromRGB(18, 65, 48),
		Accent      = Color3.fromRGB(0, 230, 140),
		AccentGreen = Color3.fromRGB(0, 230, 140),
		AccentRed   = Color3.fromRGB(235, 65, 85),
		AccentAmber = Color3.fromRGB(240, 175, 40),
		SwitchOff   = Color3.fromRGB(40, 62, 54),
		TextMain    = Color3.fromRGB(240, 255, 248),
		TextMuted   = Color3.fromRGB(145, 185, 168),
	},
	["Amethyst"] = {
		BgMain      = Color3.fromRGB(18, 14, 28),
		BgHeader    = Color3.fromRGB(26, 20, 40),
		BgCard      = Color3.fromRGB(33, 26, 50),
		BgCardOn    = Color3.fromRGB(52, 34, 82),
		Accent      = Color3.fromRGB(175, 95, 255),
		AccentGreen = Color3.fromRGB(155, 110, 255),
		AccentRed   = Color3.fromRGB(235, 65, 85),
		AccentAmber = Color3.fromRGB(240, 160, 45),
		SwitchOff   = Color3.fromRGB(55, 46, 76),
		TextMain    = Color3.fromRGB(245, 240, 255),
		TextMuted   = Color3.fromRGB(165, 150, 195),
	},
	["Minimal Dark"] = {
		BgMain      = Color3.fromRGB(16, 16, 18),
		BgHeader    = Color3.fromRGB(24, 24, 27),
		BgCard      = Color3.fromRGB(30, 30, 34),
		BgCardOn    = Color3.fromRGB(48, 48, 54),
		Accent      = Color3.fromRGB(220, 220, 230),
		AccentGreen = Color3.fromRGB(90, 210, 130),
		AccentRed   = Color3.fromRGB(235, 65, 85),
		AccentAmber = Color3.fromRGB(235, 160, 50),
		SwitchOff   = Color3.fromRGB(55, 55, 62),
		TextMain    = Color3.fromRGB(245, 245, 248),
		TextMuted   = Color3.fromRGB(150, 150, 160),
	}
}

local THEME_ORDER = {"Neon Cyan", "Crimson", "Emerald", "Amethyst", "Minimal Dark"}
local TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)



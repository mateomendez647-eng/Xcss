-- ==========================================
-- 🖼️ VENTANA Y LIBRERÍA DE COMPONENTES
-- ==========================================
local mainFrame = Stealth.New("Frame", UI.ScreenGui)
mainFrame.Size = UDim2.new(0, 275, 0, 355)
mainFrame.Position = getSavedUDim2("MainFrame")
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
Stealth.New("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)
local mainSt = UI.applyNeonStroke(mainFrame, THEME.Accent, 0.35, 1.3)

local scaler = Stealth.New("UIScale", mainFrame)
scaler.Scale = Config.UiScale

local header = Stealth.New("TextButton", mainFrame)
header.Size = UDim2.new(1, 0, 0, 32)
header.Text = "   ◈ xcs Hub  v3.9.2"
header.Font = Enum.Font.GothamBold
header.TextSize = 11
header.TextXAlignment = Enum.TextXAlignment.Left
header.AutoButtonColor = false
Stealth.New("UICorner", header).CornerRadius = UDim.new(0, 12)

local headerLine = Stealth.New("Frame", header)
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.BorderSizePixel = 0

local function createHeaderIcon(text, offsetX, customColor)
	local btn = Stealth.New("TextButton", header)
	btn.Size = UDim2.new(0, 22, 0, 22)
	btn.Position = UDim2.new(1, offsetX, 0.5, -11)
	btn.BackgroundTransparency = 0.2
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	Stealth.New("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local st = UI.applyNeonStroke(btn, customColor or THEME.Accent, 0.4, 1)
	return btn, st
end

local masterBtn, masterSt = createHeaderIcon("👁️", -54)
local minBtn, minSt       = createHeaderIcon("✕",  -28, THEME.AccentRed)

local tabBar = Stealth.New("Frame", mainFrame)
tabBar.Size = UDim2.new(1, -16, 0, 26)
tabBar.Position = UDim2.new(0, 8, 0, 38)
tabBar.BackgroundTransparency = 1

local tabLayout = Stealth.New("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder

local pagesFolder = Stealth.New("Frame", mainFrame)
pagesFolder.Size = UDim2.new(1, 0, 1, -70)
pagesFolder.Position = UDim2.new(0, 0, 0, 70)
pagesFolder.BackgroundTransparency = 1

UI.MainFrame = mainFrame
UI.mainStroke = mainSt
UI.UiScaler = scaler
UI.Header = header
UI.MasterQuickBtn = masterBtn
UI.masterQuickStroke = masterSt
UI.MinimizeBtn = minBtn
UI.TabBar = tabBar
UI.PagesFolder = pagesFolder
UI.Tabs = {}

registerThemeCallback(function(t)
	mainFrame.BackgroundColor3 = t.BgMain
	mainFrame.BackgroundTransparency = Config.GlassTransparency
	mainSt.Color = t.Accent
	header.BackgroundColor3 = t.BgHeader
	header.BackgroundTransparency = math.clamp(Config.GlassTransparency + 0.03, 0, 0.85)
	header.TextColor3 = t.TextMain
	headerLine.BackgroundColor3 = t.Accent
	headerLine.BackgroundTransparency = 0.65

	masterBtn.BackgroundColor3 = Runtime.quickButtonsMaster and t.AccentGreen or t.SwitchOff
	masterBtn.TextColor3 = t.TextMain
	masterSt.Color = Runtime.quickButtonsMaster and t.AccentGreen or t.Accent

	minBtn.BackgroundColor3 = t.AccentRed
	minBtn.TextColor3 = t.TextMain
	minSt.Color = t.AccentRed
end)

function UI.selectTab(name)
	Runtime.ActiveTabName = name
	for tabName, tabData in pairs(UI.Tabs) do
		local isSelected = (tabName == name)
		tabData.Page.Visible = isSelected
		Services.TweenService:Create(tabData.Button, TWEEN_FAST, {
			BackgroundColor3 = isSelected and THEME.Accent or THEME.BgCard,
			BackgroundTransparency = isSelected and 0.15 or 0.35,
			TextColor3 = isSelected and THEME.BgMain or THEME.TextMuted
		}):Play()
		tabData.Stroke.Color = THEME.Accent
		tabData.Stroke.Transparency = isSelected and 0.1 or 0.75
	end
end

function UI.CreateTab(name, icon)
	local tabBtn = Stealth.New("TextButton", tabBar)
	tabBtn.Size = UDim2.new(0.25, -3, 1, 0)
	tabBtn.Text = icon .. " " .. name
	tabBtn.Font = Enum.Font.GothamBold
	tabBtn.TextSize = 9
	tabBtn.AutoButtonColor = false
	Stealth.New("UICorner", tabBtn).CornerRadius = UDim.new(0, 7)
	local tabStroke = UI.applyNeonStroke(tabBtn, THEME.Accent, 0.75, 1)

	local page = Stealth.New("ScrollingFrame", pagesFolder)
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false

	local list = Stealth.New("UIListLayout", page)
	list.Padding = UDim.new(0, 5)
	list.SortOrder = Enum.SortOrder.LayoutOrder

	local pad = Stealth.New("UIPadding", page)
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)

	local TabObj = { Page = page, Button = tabBtn, Stroke = tabStroke }
	UI.Tabs[name] = TabObj

	tabBtn.MouseButton1Click:Connect(function()
		UI.selectTab(name)
	end)

	registerThemeCallback(function(t)
		page.ScrollBarImageColor3 = t.Accent
		if Runtime.ActiveTabName == name then
			tabBtn.BackgroundColor3 = t.Accent
			tabBtn.TextColor3 = t.BgMain
		else
			tabBtn.BackgroundColor3 = t.BgCard
			tabBtn.TextColor3 = t.TextMuted
		end
		tabStroke.Color = t.Accent
	end)

	function TabObj:AddSection(titleText)
		local lbl = Stealth.New("TextLabel", page)
		lbl.Size = UDim2.new(1, 0, 0, 18)
		lbl.BackgroundTransparency = 1
		lbl.Text = "  " .. string.upper(titleText)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 8
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		registerThemeCallback(function(t) lbl.TextColor3 = t.Accent end)
		return lbl
	end

	function TabObj:AddToggle(opts)
		local card = Stealth.New("Frame", opts.Parent or page)
		card.Size = UDim2.new(1, 0, 0, 28)
		card.BackgroundTransparency = 0.25
		card.BorderSizePixel = 0
		Stealth.New("UICorner", card).CornerRadius = UDim.new(0, 8)
		local stroke = UI.applyNeonStroke(card, THEME.Accent, 0.78, 1)

		local label = Stealth.New("TextLabel", card)
		label.Size = UDim2.new(1, -52, 1, 0)
		label.Position = UDim2.new(0, 9, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = (opts.Icon and (opts.Icon .. "  ") or "") .. opts.Title
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 10
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.TextXAlignment = Enum.TextXAlignment.Left

		local bg = Stealth.New("TextButton", card)
		bg.Size = UDim2.new(0, 32, 0, 16)
		bg.Position = UDim2.new(1, -40, 0.5, -8)
		bg.Text = ""
		bg.AutoButtonColor = false
		Stealth.New("UICorner", bg).CornerRadius = UDim.new(1, 0)

		local knob = Stealth.New("Frame", bg)
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.Position = UDim2.new(0, 2, 0.5, -6)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Stealth.New("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local current = opts.Default or false

		local function updateVisual(val, skipCb)
			current = val
			Services.TweenService:Create(bg, TWEEN_FAST, {
				BackgroundColor3 = val and THEME.AccentGreen or THEME.SwitchOff
			}):Play()
			Services.TweenService:Create(knob, TWEEN_FAST, {
				Position = val and UDim2.new(0, 18, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
			}):Play()
			Services.TweenService:Create(card, TWEEN_FAST, {
				BackgroundColor3 = val and THEME.BgCardOn or THEME.BgCard
			}):Play()
			Services.TweenService:Create(stroke, TWEEN_FAST, {
				Color = val and THEME.AccentGreen or THEME.Accent,
				Transparency = val and 0.35 or 0.78
			}):Play()

			if opts.Key then Funcs.syncQuickBtnVisual(opts.Key, val) end
			if not skipCb and opts.Callback then opts.Callback(val) end
		end

		if opts.Key then ToggleUpdaters[opts.Key] = updateVisual end

		registerThemeCallback(function(t)
			label.TextColor3 = t.TextMain
			bg.BackgroundColor3 = current and t.AccentGreen or t.SwitchOff
			card.BackgroundColor3 = current and t.BgCardOn or t.BgCard
			stroke.Color = current and t.AccentGreen or t.Accent
		end)

		bg.MouseButton1Click:Connect(function()
			local nextState = not current
			if opts.Key then State[opts.Key] = nextState end
			updateVisual(nextState, false)
		end)

		updateVisual(current, true)
		return { Set = updateVisual, Card = card, Label = label }
	end

	function TabObj:AddCollapsibleToggle(opts)
		local parentContainer = opts.Parent or page
		local mainToggle = TabObj:AddToggle(opts)
		local card = mainToggle.Card

		mainToggle.Label.Size = UDim2.new(1, -80, 1, 0)

		local arrowBtn = Stealth.New("TextButton", card)
		arrowBtn.Size = UDim2.new(0, 22, 0, 20)
		arrowBtn.Position = UDim2.new(1, -68, 0.5, -10)
		arrowBtn.BackgroundTransparency = 0.25
		arrowBtn.Text = "<"
		arrowBtn.Font = Enum.Font.GothamBold
		arrowBtn.TextSize = 11
		arrowBtn.AutoButtonColor = false
		Stealth.New("UICorner", arrowBtn).CornerRadius = UDim.new(0, 5)
		local arrowStroke = UI.applyNeonStroke(arrowBtn, THEME.Accent, 0.55, 1)

		local boxFrame = Stealth.New("Frame", parentContainer)
		boxFrame.Size = UDim2.new(1, 0, 0, 0)
		boxFrame.AutomaticSize = Enum.AutomaticSize.Y
		boxFrame.BackgroundTransparency = 0.18
		boxFrame.BorderSizePixel = 0
		boxFrame.Visible = false
		Stealth.New("UICorner", boxFrame).CornerRadius = UDim.new(0, 9)
		local boxStroke = UI.applyNeonStroke(boxFrame, THEME.Accent, 0.25, 1.3)

		local boxPad = Stealth.New("UIPadding", boxFrame)
		boxPad.PaddingTop = UDim.new(0, 6)
		boxPad.PaddingBottom = UDim.new(0, 6)
		boxPad.PaddingLeft = UDim.new(0, 6)
		boxPad.PaddingRight = UDim.new(0, 6)

		local boxLayout = Stealth.New("UIListLayout", boxFrame)
		boxLayout.Padding = UDim.new(0, 4)
		boxLayout.SortOrder = Enum.SortOrder.LayoutOrder

		local footerBtn = Stealth.New("TextButton", boxFrame)
		footerBtn.Size = UDim2.new(1, 0, 0, 18)
		footerBtn.LayoutOrder = 999
		footerBtn.BackgroundTransparency = 0.35
		footerBtn.Text = opts.CollapseText or "▲ Cerrar opciones"
		footerBtn.Font = Enum.Font.GothamBold
		footerBtn.TextSize = 8
		footerBtn.AutoButtonColor = false
		Stealth.New("UICorner", footerBtn).CornerRadius = UDim.new(0, 5)
		local footerStroke = UI.applyNeonStroke(footerBtn, THEME.Accent, 0.65, 1)

		local isExpanded = false

		local function setExpanded(state)
			isExpanded = state
			boxFrame.Visible = isExpanded and card.Visible
			Services.TweenService:Create(arrowBtn, TWEEN_FAST, {
				Rotation = isExpanded and -90 or 0,
				BackgroundColor3 = isExpanded and THEME.Accent or THEME.BgHeader,
				TextColor3 = isExpanded and THEME.BgMain or THEME.Accent
			}):Play()
			arrowStroke.Transparency = isExpanded and 0.15 or 0.55
		end

		arrowBtn.MouseButton1Click:Connect(function()
			setExpanded(not isExpanded)
		end)
		footerBtn.MouseButton1Click:Connect(function()
			setExpanded(false)
		end)

		registerThemeCallback(function(t)
			arrowBtn.BackgroundColor3 = isExpanded and t.Accent or t.BgHeader
			arrowBtn.TextColor3 = isExpanded and t.BgMain or t.Accent
			arrowStroke.Color = t.Accent
			boxFrame.BackgroundColor3 = t.BgHeader
			boxStroke.Color = t.Accent
			footerBtn.BackgroundColor3 = t.BgCard
			footerBtn.TextColor3 = t.TextMuted
			footerStroke.Color = t.Accent
		end)

		return {
			Toggle = mainToggle,
			Container = boxFrame,
			SetExpanded = setExpanded,
			IsExpanded = function() return isExpanded end,
			SetVisible = function(vis)
				card.Visible = vis
				boxFrame.Visible = vis and isExpanded
			end
		}
	end

	function TabObj:AddSlider(opts)
		local card = Stealth.New("Frame", opts.Parent or page)
		card.Size = UDim2.new(1, 0, 0, 38)
		card.BackgroundTransparency = 0.25
		card.BorderSizePixel = 0
		Stealth.New("UICorner", card).CornerRadius = UDim.new(0, 8)
		local stroke = UI.applyNeonStroke(card, THEME.Accent, 0.78, 1)

		local minVal, maxVal = opts.Min, opts.Max
		local decimals = opts.Decimals or 0
		local currentVal = math.clamp(opts.Default or minVal, minVal, maxVal)

		local function formatVal(v)
			if decimals > 0 then
				return string.format("%." .. decimals .. "f", v) .. (opts.Suffix or "")
			end
			return tostring(math.floor(v)) .. (opts.Suffix or "")
		end

		local label = Stealth.New("TextLabel", card)
		label.Size = UDim2.new(1, -18, 0, 14)
		label.Position = UDim2.new(0, 9, 0, 4)
		label.BackgroundTransparency = 1
		label.Text = opts.Title .. ": " .. formatVal(currentVal)
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 9
		label.TextXAlignment = Enum.TextXAlignment.Left

		local barBg = Stealth.New("TextButton", card)
		barBg.Size = UDim2.new(1, -18, 0, 7)
		barBg.Position = UDim2.new(0, 9, 0, 23)
		barBg.Text = ""
		barBg.AutoButtonColor = false
		Stealth.New("UICorner", barBg).CornerRadius = UDim.new(1, 0)

		local fill = Stealth.New("Frame", barBg)
		fill.Size = UDim2.new((currentVal - minVal) / (maxVal - minVal), 0, 1, 0)
		Stealth.New("UICorner", fill).CornerRadius = UDim.new(1, 0)

		registerThemeCallback(function(t)
			card.BackgroundColor3 = t.BgCard
			stroke.Color = t.Accent
			label.TextColor3 = t.TextMain
			barBg.BackgroundColor3 = t.SwitchOff
			fill.BackgroundColor3 = t.Accent
		end)

		local function setSliderValue(v, triggerRelease)
			currentVal = math.clamp(v, minVal, maxVal)
			local ratio = (currentVal - minVal) / (maxVal - minVal)
			fill.Size = UDim2.new(ratio, 0, 1, 0)
			label.Text = opts.Title .. ": " .. formatVal(currentVal)
			if opts.OnChange then opts.OnChange(currentVal) end
			if triggerRelease and opts.OnRelease then opts.OnRelease(currentVal) end
		end

		local sliding = false
		local function applyInputX(screenX)
			local ratio = math.clamp((screenX - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X), 0, 1)
			local raw = minVal + (maxVal - minVal) * ratio
			local val = decimals > 0 and (math.floor(raw * (10 ^ decimals) + 0.5) / (10 ^ decimals)) or math.floor(raw + 0.5)
			setSliderValue(val, false)
		end

		barBg.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				applyInputX(input.Position.X)
			end
		end)

		HubMaid:GiveTask(Services.UserInputService.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				applyInputX(input.Position.X)
			end
		end))

		HubMaid:GiveTask(Services.UserInputService.InputEnded:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				sliding = false
				if opts.OnRelease then opts.OnRelease(currentVal) end
			end
		end))

		return { Set = function(v) setSliderValue(v, false) end, Card = card }
	end

	function TabObj:AddKeybind(opts)
		local card = Stealth.New("Frame", page)
		card.Size = UDim2.new(1, 0, 0, 26)
		card.BackgroundTransparency = 0.25
		Stealth.New("UICorner", card).CornerRadius = UDim.new(0, 7)
		local stroke = UI.applyNeonStroke(card, THEME.Accent, 0.8, 1)

		local label = Stealth.New("TextLabel", card)
		label.Size = UDim2.new(0.52, 0, 1, 0)
		label.Position = UDim2.new(0, 9, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = opts.Title
		label.Font = Enum.Font.Gotham
		label.TextSize = 9
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.TextXAlignment = Enum.TextXAlignment.Left

		local box = Stealth.New("TextButton", card)
		box.Size = UDim2.new(0, 66, 0, 18)
		box.Position = UDim2.new(1, -96, 0.5, -9)
		box.Text = Config.Keybinds[opts.KeyName] or "None"
		box.Font = Enum.Font.GothamBold
		box.TextSize = 7
		box.TextTruncate = Enum.TextTruncate.AtEnd
		Stealth.New("UICorner", box).CornerRadius = UDim.new(0, 5)
		local boxStroke = UI.applyNeonStroke(box, THEME.Accent, 0.5, 1)

		local clearBtn = Stealth.New("TextButton", card)
		clearBtn.Size = UDim2.new(0, 20, 0, 18)
		clearBtn.Position = UDim2.new(1, -26, 0.5, -9)
		clearBtn.Text = "✕"
		clearBtn.Font = Enum.Font.GothamBold
		clearBtn.TextSize = 8
		Stealth.New("UICorner", clearBtn).CornerRadius = UDim.new(0, 5)
		local clearStroke = UI.applyNeonStroke(clearBtn, THEME.AccentRed, 0.55, 1)

		local function refreshKeyVisual()
			local val = Config.Keybinds[opts.KeyName] or "None"
			box.Text = val
			if Runtime.listeningFor ~= opts.KeyName then
				box.BackgroundColor3 = THEME.BgHeader
				box.TextColor3 = (val == "None") and THEME.TextMuted or THEME.Accent
				boxStroke.Color = THEME.Accent
				boxStroke.Transparency = (val == "None") and 0.75 or 0.5
			end
		end

		registerThemeCallback(function(t)
			card.BackgroundColor3 = t.BgCard
			stroke.Color = t.Accent
			label.TextColor3 = t.TextMain
			clearBtn.BackgroundColor3 = t.BgHeader
			clearBtn.TextColor3 = t.AccentRed
			clearStroke.Color = t.AccentRed
			refreshKeyVisual()
		end)

		local activeConn = nil

		local function finishKeybindCapture(newBind)
			if newBind ~= nil then
				Config.Keybinds[opts.KeyName] = newBind
				saveStore()
			end
			Runtime.listeningFor = nil
			if activeConn then activeConn:Disconnect(); activeConn = nil end
			refreshKeyVisual()
		end

		clearBtn.MouseButton1Click:Connect(function()
			finishKeybindCapture("None")
		end)

		box.MouseButton1Click:Connect(function()
			if Runtime.listeningFor then return end
			Runtime.listeningFor = opts.KeyName
			box.Text = "..."
			box.BackgroundColor3 = THEME.AccentAmber
			box.TextColor3 = THEME.TextMain

			task.wait(0.08)
			if Runtime.listeningFor ~= opts.KeyName then return end

			activeConn = Services.UserInputService.InputBegan:Connect(function(input, gp)
				if gp then return end
				if input.UserInputType == Enum.UserInputType.Keyboard then
					local kc = input.KeyCode
					if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete or kc == Enum.KeyCode.Escape then
						finishKeybindCapture("None")
					else
						finishKeybindCapture(kc.Name)
					end
				elseif input.UserInputType == Enum.UserInputType.MouseButton4
					or input.UserInputType == Enum.UserInputType.MouseButton5
					or input.UserInputType == Enum.UserInputType.MouseButton3 then
					finishKeybindCapture(input.UserInputType.Name)
				end
			end)
		end)

		return { Refresh = refreshKeyVisual }
	end

	function TabObj:AddButton(opts)
		local btn = Stealth.New("TextButton", opts.Parent or page)
		btn.Size = UDim2.new(1, 0, 0, 26)
		btn.BackgroundTransparency = 0.18
		btn.Text = opts.Title
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 9
		Stealth.New("UICorner", btn).CornerRadius = UDim.new(0, 7)
		local stroke = UI.applyNeonStroke(btn, opts.Danger and THEME.AccentRed or THEME.Accent, 0.35, 1)

		registerThemeCallback(function(t)
			btn.BackgroundColor3 = opts.Danger and t.AccentRed or t.BgCard
			btn.TextColor3 = opts.Danger and t.TextMain or t.Accent
			stroke.Color = opts.Danger and t.AccentRed or t.Accent
		end)

		btn.MouseButton1Click:Connect(function()
			if opts.Callback then opts.Callback(btn) end
		end)
		return btn
	end

	return TabObj
end

-- ==========================================
-- 📑 PESTAÑAS 1 Y 2 (MOV., WAYPOINTS Y VIS.)
-- ==========================================
local TabMove    = UI.CreateTab("Mov.", "🕊️")
local TabVisuals = UI.CreateTab("Vis.", "👁️")
local TabPlayers = UI.CreateTab("Jug.", "👥")
local TabConfig  = UI.CreateTab("Ajust.", "⚙️")

TabMove:AddSection("Desplazamiento")

local flyGroup = TabMove:AddCollapsibleToggle({
	Key = "Fly",
	Icon = "🕊️",
	Title = "Fly (Vuelo)",
	CollapseText = "▲ Cerrar opciones Fly",
	Callback = Funcs.toggleFly
})
Controls.flySlider = TabMove:AddSlider({
	Parent = flyGroup.Container,
	Title = "Velocidad Fly",
	Min = 10,
	Max = 300,
	Default = Config.FlySpeed,
	OnChange = function(v) Config.FlySpeed = v end,
	OnRelease = function() saveStore() end
})

TabMove:AddToggle({ Key = "Noclip",    Icon = "👻", Title = "Noclip (Atravesar)",       Callback = Funcs.toggleNoclip })
TabMove:AddToggle({ Key = "InfJump",   Icon = "⚡", Title = "Infinite Jump",            Callback = Funcs.toggleInfJump })
TabMove:AddToggle({ Key = "AntiVoid",  Icon = "🛡️", Title = "Anti-Void (Evitar Caída)", Callback = Funcs.toggleAntiVoid })
TabMove:AddToggle({ Key = "AntiSeats", Icon = "🚫", Title = "Anti-Sillas del Mapa",     Callback = Funcs.toggleAntiSeats })
if isTouchDevice then
	TabMove:AddToggle({ Key = "TPS", Icon = "📍", Title = "TPS (Toque en mapa)", Callback = function(v) State.TPS = v end })
end
TabMove:AddButton({ Title = "💀 Volver donde morí", Callback = Funcs.returnToDeathLocation })

TabMove:AddSection("Waypoints del Juego")

local WAYPOINTS_FILE = "xcs_waypoints.json"
local placeKey = tostring(game.PlaceId)

local function loadWaypoints()
	pcall(function()
		if isfile and readfile and isfile(WAYPOINTS_FILE) then
			local decoded = Services.HttpService:JSONDecode(readfile(WAYPOINTS_FILE))
			if type(decoded) == "table" then
				Modules.waypointsStore = decoded
			end
		end
	end)
	if type(Modules.waypointsStore[placeKey]) ~= "table" then
		Modules.waypointsStore[placeKey] = {}
	end
end

local function saveWaypoints()
	pcall(function()
		if writefile then
			writefile(WAYPOINTS_FILE, Services.HttpService:JSONEncode(Modules.waypointsStore))
		end
	end)
end

loadWaypoints()

local wpInputBar = Stealth.New("Frame", TabMove.Page)
wpInputBar.Size = UDim2.new(1, 0, 0, 26)
wpInputBar.BackgroundTransparency = 1

local wpNameBox = Stealth.New("TextBox", wpInputBar)
wpNameBox.Size = UDim2.new(1, -68, 1, 0)
wpNameBox.BackgroundTransparency = 0.15
wpNameBox.Text = ""
wpNameBox.PlaceholderText = "Nombre (ej. Tienda)..."
wpNameBox.Font = Enum.Font.Gotham
wpNameBox.TextSize = 9
wpNameBox.ClearTextOnFocus = false
Stealth.New("UICorner", wpNameBox).CornerRadius = UDim.new(0, 6)
local wpBoxStroke = UI.applyNeonStroke(wpNameBox, THEME.Accent, 0.65, 1)

local wpSaveBtn = Stealth.New("TextButton", wpInputBar)
wpSaveBtn.Size = UDim2.new(0, 64, 1, 0)
wpSaveBtn.Position = UDim2.new(1, -64, 0, 0)
wpSaveBtn.Text = "💾 Guardar"
wpSaveBtn.Font = Enum.Font.GothamBold
wpSaveBtn.TextSize = 8
Stealth.New("UICorner", wpSaveBtn).CornerRadius = UDim.new(0, 6)
local wpSaveStroke = UI.applyNeonStroke(wpSaveBtn, THEME.AccentGreen, 0.35, 1)

local WaypointsListContainer = Stealth.New("Frame", TabMove.Page)
WaypointsListContainer.Size = UDim2.new(1, 0, 0, 0)
WaypointsListContainer.AutomaticSize = Enum.AutomaticSize.Y
WaypointsListContainer.BackgroundTransparency = 1

local WaypointsListLayout = Stealth.New("UIListLayout", WaypointsListContainer)
WaypointsListLayout.Padding = UDim.new(0, 4)
WaypointsListLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function renderWaypointsList()
	for _, child in ipairs(WaypointsListContainer:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end

	local list = Modules.waypointsStore[placeKey] or {}
	if #list == 0 then
		local emptyLbl = Stealth.New("TextLabel", WaypointsListContainer)
		emptyLbl.Size = UDim2.new(1, 0, 0, 20)
		emptyLbl.BackgroundTransparency = 1
		emptyLbl.Text = "Sin waypoints guardados en este mapa."
		emptyLbl.TextColor3 = THEME.TextMuted
		emptyLbl.Font = Enum.Font.Gotham
		emptyLbl.TextSize = 8
		return
	end

	for idx, wp in ipairs(list) do
		local row = Stealth.New("Frame", WaypointsListContainer)
		row.Size = UDim2.new(1, 0, 0, 26)
		row.BackgroundColor3 = THEME.BgCard
		row.BackgroundTransparency = 0.25
		row.LayoutOrder = idx
		Stealth.New("UICorner", row).CornerRadius = UDim.new(0, 6)
		UI.applyNeonStroke(row, THEME.Accent, 0.78, 1)

		local titleLbl = Stealth.New("TextLabel", row)
		titleLbl.Size = UDim2.new(1, -66, 1, 0)
		titleLbl.Position = UDim2.new(0, 8, 0, 0)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Text = string.format("📍 %s (%d, %d, %d)", tostring(wp.name), math.floor(wp.x), math.floor(wp.y), math.floor(wp.z))
		titleLbl.TextColor3 = THEME.TextMain
		titleLbl.Font = Enum.Font.GothamMedium
		titleLbl.TextSize = 9
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left

		local tpBtn = Stealth.New("TextButton", row)
		tpBtn.Size = UDim2.new(0, 30, 0, 18)
		tpBtn.Position = UDim2.new(1, -56, 0.5, -9)
		tpBtn.BackgroundColor3 = THEME.Accent
		tpBtn.Text = "TP"
		tpBtn.TextColor3 = THEME.BgMain
		tpBtn.Font = Enum.Font.GothamBold
		tpBtn.TextSize = 8
		Stealth.New("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)
		tpBtn.MouseButton1Click:Connect(function()
			local cf = CFrame.new(wp.x, wp.y, wp.z)
			if wp.rx and wp.ry and wp.rz then
				cf = cf * CFrame.fromEulerAnglesYXZ(wp.rx, wp.ry, wp.rz)
			end
			Funcs.SafeTeleport(cf)
		end)

		local delBtn = Stealth.New("TextButton", row)
		delBtn.Size = UDim2.new(0, 20, 0, 18)
		delBtn.Position = UDim2.new(1, -23, 0.5, -9)
		delBtn.BackgroundColor3 = THEME.BgHeader
		delBtn.Text = "✕"
		delBtn.TextColor3 = THEME.AccentRed
		delBtn.Font = Enum.Font.GothamBold
		delBtn.TextSize = 8
		Stealth.New("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
		UI.applyNeonStroke(delBtn, THEME.AccentRed, 0.55, 1)
		delBtn.MouseButton1Click:Connect(function()
			table.remove(Modules.waypointsStore[placeKey], idx)
			saveWaypoints()
			renderWaypointsList()
		end)
	end
end

wpSaveBtn.MouseButton1Click:Connect(function()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local list = Modules.waypointsStore[placeKey]
	local rawName = string.match(wpNameBox.Text or "", "^%s*(.-)%s*$")
	local wpName = (rawName ~= "") and rawName or ("Punto #" .. (#list + 1))

	local cf = hrp.CFrame
	local rx, ry, rz = cf:ToEulerAnglesYXZ()
	table.insert(list, {
		name = wpName,
		x = math.floor(cf.X * 10 + 0.5) / 10,
		y = math.floor(cf.Y * 10 + 0.5) / 10,
		z = math.floor(cf.Z * 10 + 0.5) / 10,
		rx = rx, ry = ry, rz = rz
	})
	wpNameBox.Text = ""
	saveWaypoints()
	renderWaypointsList()
end)

registerThemeCallback(function(t)
	wpNameBox.BackgroundColor3 = t.BgCard
	wpNameBox.PlaceholderColor3 = t.TextMuted
	wpNameBox.TextColor3 = t.TextMain
	wpBoxStroke.Color = t.Accent
	wpSaveBtn.BackgroundColor3 = t.BgCardOn
	wpSaveBtn.TextColor3 = t.AccentGreen
	wpSaveStroke.Color = t.AccentGreen
	renderWaypointsList()
end)

TabVisuals:AddSection("Cámara y Visión")
local espGroup = TabVisuals:AddCollapsibleToggle({
	Key = "ESP",
	Icon = "🎯",
	Title = "ESP Contornos / Ítems",
	CollapseText = "▲ Cerrar opciones ESP",
	Callback = Funcs.toggleESP
})

Controls.espWallhackModeToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "🧱", Title = "ESP: A través de paredes", Default = (Config.ESPMode or "Wallhack") == "Wallhack",
	Callback = function(v)
		if v then
			Config.ESPMode = "Wallhack"
			saveStore()
			if Controls.espVisibleModeToggle then
				Controls.espVisibleModeToggle.Set(false, true)
			end
			if not State.ESP then
				Funcs.setFeatureState("ESP", true)
			else
				Funcs.refreshESPBillboards()
			end
		elseif Config.ESPMode == "Wallhack" and State.ESP then
			Funcs.setFeatureState("ESP", false)
		end
	end
})

Controls.espVisibleModeToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "👀", Title = "ESP: Solo visibles (Sin paredes)", Default = Config.ESPMode == "Visible",
	Callback = function(v)
		if v then
			Config.ESPMode = "Visible"
			saveStore()
			if Controls.espWallhackModeToggle then
				Controls.espWallhackModeToggle.Set(false, true)
			end
			if not State.ESP then
				Funcs.setFeatureState("ESP", true)
			else
				Funcs.refreshESPBillboards()
			end
		elseif Config.ESPMode == "Visible" and State.ESP then
			Funcs.setFeatureState("ESP", false)
		end
	end
})

Controls.espEnemiesToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "⚔️", Title = "ESP: Marcar Enemigos (Rojo)", Default = Config.ESPEnemies ~= false,
	Callback = function(v) Config.ESPEnemies = v; saveStore(); Funcs.refreshESPAll() end
})
Controls.espTeammatesToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "🛡️", Title = "ESP: Marcar Compañeros (Verde)", Default = Config.ESPTeammates ~= false,
	Callback = function(v) Config.ESPTeammates = v; saveStore(); Funcs.refreshESPAll() end
})
Controls.espIgnoreTeamsToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "🌐", Title = "ESP: Ignorar Equipos (Todos)", Default = Config.ESPIgnoreTeams == true,
	Callback = function(v) Config.ESPIgnoreTeams = v; saveStore(); Funcs.refreshESPAll() end
})
Controls.espNpcsToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "🤖", Title = "ESP: Incluir Bots / NPCs", Default = Config.ESPNPCs == true,
	Callback = function(v) Config.ESPNPCs = v; saveStore(); Funcs.refreshESPAll() end
})
Controls.espInteractivesToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "📦", Title = "ESP: Ítems / Interactivos (Solo contorno)", Default = Config.ESPInteractives == true,
	Callback = function(v) Config.ESPInteractives = v; saveStore(); Funcs.refreshESPAll() end
})
Controls.espInteractiveRangeSlider = TabVisuals:AddSlider({
	Parent = espGroup.Container,
	Title = "Rango Ítems ESP", Min = 30, Max = 500, Default = Config.ESPInteractiveRange or 200, Suffix = " st",
	OnChange = function(v) Config.ESPInteractiveRange = v end,
	OnRelease = function() saveStore(); Funcs.refreshESPBillboards() end
})
Controls.espBodyMarkerToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "💠", Title = "ESP: Marcador en Cuerpo", Default = Config.ESPBodyMarker == true,
	Callback = function(v) Config.ESPBodyMarker = v; saveStore(); Funcs.refreshESPBillboards() end
})
Controls.espInfoToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "🏷️", Title = "ESP: Etiqueta Flotante (Jugadores/NPC)", Default = Config.ESPInfo == true,
	Callback = function(v) Config.ESPInfo = v; saveStore(); Funcs.refreshESPBillboards() end
})
Controls.espNameToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "🪪", Title = "ESP: Mostrar Nombre", Default = Config.ESPName == true,
	Callback = function(v) Config.ESPName = v; saveStore(); Funcs.refreshESPBillboards() end
})
Controls.espHealthToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "❤️", Title = "ESP: Mostrar Vida (HP)", Default = Config.ESPHealth == true,
	Callback = function(v) Config.ESPHealth = v; saveStore(); Funcs.refreshESPBillboards() end
})
Controls.espDistToggle = TabVisuals:AddToggle({
	Parent = espGroup.Container,
	Icon = "📏", Title = "ESP: Mostrar Distancia (m)", Default = Config.ESPDistance == true,
	Callback = function(v) Config.ESPDistance = v; saveStore(); Funcs.refreshESPBillboards() end
})

TabVisuals:AddToggle({ Key = "Invisicam",   Icon = "👁️", Title = "Invisicam + Zoom",     Callback = Funcs.toggleInvisicam })
TabVisuals:AddToggle({ Key = "FPXRay",      Icon = "🧱", Title = "FP X-Ray (Paredes)",   Callback = Funcs.toggleFPXRay })
TabVisuals:AddToggle({ Key = "Fullbright",  Icon = "☀️", Title = "Fullbright",           Callback = Funcs.toggleFullbright })
TabVisuals:AddToggle({ Key = "NoFog",       Icon = "🌫️", Title = "Anti-Niebla (No Fog)", Callback = Funcs.toggleNoFog })
TabVisuals:AddToggle({ Key = "ThirdPerson", Icon = "🧍", Title = "Third Person Forzado", Callback = Funcs.toggleThirdPerson })

local freeCamGroup = TabVisuals:AddCollapsibleToggle({
	Key = "FreeCam",
	Icon = "🎥",
	Title = "Free Cam",
	CollapseText = "▲ Cerrar opciones Free Cam",
	Callback = Funcs.toggleFreeCam
})
Controls.freeCamSlider = TabVisuals:AddSlider({
	Parent = freeCamGroup.Container,
	Title = "Velocidad Free Cam",
	Min = 10,
	Max = 300,
	Default = Config.FreeCamSpeed,
	OnChange = function(v) Config.FreeCamSpeed = v end,
	OnRelease = function() saveStore() end
})

TabVisuals:AddSection("Interacción y Mapa")
TabVisuals:AddToggle({ Key = "InstantInteract", Icon = "⚡", Title = "Interactuar sin Espera", Callback = Funcs.toggleInstantInteract })

local deleteGroup = TabVisuals:AddCollapsibleToggle({
	Key = "DeleteMode",
	Icon = "🗑️",
	Title = "Borrador de Paredes",
	CollapseText = "▲ Cerrar opciones Borrador",
	Callback = Funcs.toggleDeleteMode
})
TabVisuals:AddButton({
	Parent = deleteGroup.Container,
	Title = "↩️ Deshacer último borrado",
	Callback = Funcs.UndoLastDelete
})
TabVisuals:AddButton({
	Parent = deleteGroup.Container,
	Title = "♻️ Restaurar Paredes Borradas",
	Callback = Funcs.RestoreMap
})

-- ==========================================
-- 👥 PESTAÑA 3 (JUGADORES, ANIMACIONES PROPIAS, HITBOX, MUTE, HEAD SIT Y AMIGOS)
-- ==========================================
local SubTabBar = Stealth.New("Frame", TabPlayers.Page)
SubTabBar.Size = UDim2.new(1, 0, 0, 22)
SubTabBar.BackgroundTransparency = 1

local function makeSubTabBtn(text, posX)
	local b = Stealth.New("TextButton", SubTabBar)
	b.Size = UDim2.new(0.5, -2, 1, 0)
	b.Position = posX
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 8
	b.AutoButtonColor = false
	Stealth.New("UICorner", b).CornerRadius = UDim.new(0, 6)
	local st = UI.applyNeonStroke(b, THEME.Accent, 0.5, 1)
	return b, st
end

local SubServerBtn, subServerStroke   = makeSubTabBtn("🌐 En Servidor", UDim2.new(0, 0, 0, 0))
local SubFriendsBtn, subFriendsStroke = makeSubTabBtn("⭐ Amigos",      UDim2.new(0.5, 2, 0, 0))

local searchBox = Stealth.New("TextBox", TabPlayers.Page)
searchBox.Size = UDim2.new(1, 0, 0, 24)
searchBox.BackgroundTransparency = 0.15
searchBox.Text = ""
searchBox.PlaceholderText = "🔍 Buscar jugador..."
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 10
searchBox.ClearTextOnFocus = false
Stealth.New("UICorner", searchBox).CornerRadius = UDim.new(0, 6)
local searchStroke = UI.applyNeonStroke(searchBox, THEME.Accent, 0.65, 1)

local SpectateBar = Stealth.New("Frame", TabPlayers.Page)
SpectateBar.Size = UDim2.new(1, 0, 0, 24)
SpectateBar.BackgroundTransparency = 1

local function makeSpecNavBtn(text, pos, size)
	local b = Stealth.New("TextButton", SpectateBar)
	b.Size = size
	b.Position = pos
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 9
	Stealth.New("UICorner", b).CornerRadius = UDim.new(0, 6)
	local st = UI.applyNeonStroke(b, THEME.Accent, 0.5, 1)
	return b, st
end

local PrevSpecBtn, prevSpecStroke = makeSpecNavBtn("◀", UDim2.new(0, 0, 0, 0),      UDim2.new(0, 28, 1, 0))
local SelfSpecBtn, selfSpecStroke = makeSpecNavBtn("🏠 Mi Cámara", UDim2.new(0, 32, 0, 0), UDim2.new(1, -64, 1, 0))
local NextSpecBtn, nextSpecStroke = makeSpecNavBtn("▶", UDim2.new(1, -28, 0, 0),    UDim2.new(0, 28, 1, 0))

local AttachBar = Stealth.New("Frame", TabPlayers.Page)
AttachBar.Size = UDim2.new(1, 0, 0, 24)
AttachBar.BackgroundTransparency = 1

local DetachBtn = Stealth.New("TextButton", AttachBar)
DetachBtn.Size = UDim2.new(0.40, -2, 1, 0)
DetachBtn.Position = UDim2.new(0, 0, 0, 0)
DetachBtn.Text = "🪑 Cabeza: Libre"
DetachBtn.Font = Enum.Font.GothamBold
DetachBtn.TextSize = 7
DetachBtn.TextTruncate = Enum.TextTruncate.AtEnd
Stealth.New("UICorner", DetachBtn).CornerRadius = UDim.new(0, 6)
local detachStroke = UI.applyNeonStroke(DetachBtn, THEME.Accent, 0.5, 1)

local AttachModeBtn = Stealth.New("TextButton", AttachBar)
AttachModeBtn.Size = UDim2.new(0.30, -2, 1, 0)
AttachModeBtn.Position = UDim2.new(0.40, 1, 0, 0)
AttachModeBtn.Text = "🪑 Sentado"
AttachModeBtn.Font = Enum.Font.GothamBold
AttachModeBtn.TextSize = 7
Stealth.New("UICorner", AttachModeBtn).CornerRadius = UDim.new(0, 6)
local attachModeStroke = UI.applyNeonStroke(AttachModeBtn, THEME.Accent, 0.5, 1)

local HeadPoseBtn = Stealth.New("TextButton", AttachBar)
HeadPoseBtn.Size = UDim2.new(0.30, -1, 1, 0)
HeadPoseBtn.Position = UDim2.new(0.70, 2, 0, 0)
HeadPoseBtn.Text = "🧘 Pose: ON"
HeadPoseBtn.Font = Enum.Font.GothamBold
HeadPoseBtn.TextSize = 7
Stealth.New("UICorner", HeadPoseBtn).CornerRadius = UDim.new(0, 6)
local headPoseStroke = UI.applyNeonStroke(HeadPoseBtn, THEME.AccentGreen, 0.5, 1)

local AnimBar = Stealth.New("Frame", TabPlayers.Page)
AnimBar.Size = UDim2.new(1, 0, 0, 24)
AnimBar.BackgroundTransparency = 1

local AnimIdBox = Stealth.New("TextBox", AnimBar)
AnimIdBox.Size = UDim2.new(1, -84, 1, 0)
AnimIdBox.Position = UDim2.new(0, 0, 0, 0)
AnimIdBox.BackgroundTransparency = 0.15
AnimIdBox.Text = ""
AnimIdBox.PlaceholderText = "🎭 ID Animación..."
AnimIdBox.Font = Enum.Font.Gotham
AnimIdBox.TextSize = 8
AnimIdBox.ClearTextOnFocus = false
Stealth.New("UICorner", AnimIdBox).CornerRadius = UDim.new(0, 6)
local animBoxStroke = UI.applyNeonStroke(AnimIdBox, THEME.Accent, 0.65, 1)

local AnimPlayBtn = Stealth.New("TextButton", AnimBar)
AnimPlayBtn.Size = UDim2.new(0, 24, 1, 0)
AnimPlayBtn.Position = UDim2.new(1, -81, 0, 0)
AnimPlayBtn.Text = "▶"
AnimPlayBtn.Font = Enum.Font.GothamBold
AnimPlayBtn.TextSize = 8
Stealth.New("UICorner", AnimPlayBtn).CornerRadius = UDim.new(0, 5)
local animPlayStroke = UI.applyNeonStroke(AnimPlayBtn, THEME.AccentGreen, 0.4, 1)

local AnimStopBtn = Stealth.New("TextButton", AnimBar)
AnimStopBtn.Size = UDim2.new(0, 24, 1, 0)
AnimStopBtn.Position = UDim2.new(1, -54, 0, 0)
AnimStopBtn.Text = "⏹"
AnimStopBtn.Font = Enum.Font.GothamBold
AnimStopBtn.TextSize = 8
Stealth.New("UICorner", AnimStopBtn).CornerRadius = UDim.new(0, 5)
local animStopStroke = UI.applyNeonStroke(AnimStopBtn, THEME.AccentRed, 0.45, 1)

local ANIM_SPEEDS = {1.0, 1.5, 2.0, 0.5}
local animSpeedIdx = 1
local AnimSpeedBtn = Stealth.New("TextButton", AnimBar)
AnimSpeedBtn.Size = UDim2.new(0, 27, 1, 0)
AnimSpeedBtn.Position = UDim2.new(1, -27, 0, 0)
AnimSpeedBtn.Text = "1x"
AnimSpeedBtn.Font = Enum.Font.GothamBold
AnimSpeedBtn.TextSize = 8
Stealth.New("UICorner", AnimSpeedBtn).CornerRadius = UDim.new(0, 5)
local animSpeedStroke = UI.applyNeonStroke(AnimSpeedBtn, THEME.Accent, 0.5, 1)

AnimPlayBtn.MouseButton1Click:Connect(function()
	local ok = Funcs.playCustomAnimation(AnimIdBox.Text, Modules.customAnimSpeed)
	if not ok then
		local orig = AnimIdBox.PlaceholderText
		AnimIdBox.Text = ""
		AnimIdBox.PlaceholderText = "⚠️ ID inválido"
		task.delay(1.3, function()
			if AnimIdBox and AnimIdBox.Parent then
				AnimIdBox.PlaceholderText = orig
			end
		end)
	end
end)

AnimStopBtn.MouseButton1Click:Connect(function()
	Funcs.stopCustomAnimation()
end)

AnimSpeedBtn.MouseButton1Click:Connect(function()
	animSpeedIdx = (animSpeedIdx % #ANIM_SPEEDS) + 1
	local spd = ANIM_SPEEDS[animSpeedIdx]
	Modules.customAnimSpeed = spd
	AnimSpeedBtn.Text = tostring(spd) .. "x"
	if Modules.customAnimTrack and Modules.customAnimTrack.IsPlaying then
		pcall(function() Modules.customAnimTrack:AdjustSpeed(spd) end)
	end
end)

local MuteAllBtn = Stealth.New("TextButton", TabPlayers.Page)
MuteAllBtn.Size = UDim2.new(1, 0, 0, 22)
MuteAllBtn.BackgroundTransparency = 0.15
MuteAllBtn.Text = "🔇 Silenciar a Todos"
MuteAllBtn.Font = Enum.Font.GothamBold
MuteAllBtn.TextSize = 8
Stealth.New("UICorner", MuteAllBtn).CornerRadius = UDim.new(0, 6)
local muteAllStroke = UI.applyNeonStroke(MuteAllBtn, THEME.Accent, 0.5, 1)

local hitboxGroup = TabPlayers:AddCollapsibleToggle({
	Key = "HitboxExpander",
	Icon = "📦",
	Title = "Hitbox Expander",
	CollapseText = "▲ Cerrar opciones Hitbox",
	Default = false,
	Callback = Funcs.toggleHitboxExpander
})

Controls.hitboxSizeSlider = TabPlayers:AddSlider({
	Parent = hitboxGroup.Container,
	Title = "Tamaño Hitbox",
	Min = 2,
	Max = 25,
	Default = Config.HitboxSize or 8,
	Suffix = " st",
	OnChange = function(v)
		Config.HitboxSize = v
		Funcs.refreshAllHitboxes()
	end,
	OnRelease = function()
		saveStore()
	end
})

Controls.hitboxTransSlider = TabPlayers:AddSlider({
	Parent = hitboxGroup.Container,
	Title = "Transparencia Hitbox",
	Min = 0.20,
	Max = 0.95,
	Decimals = 2,
	Default = Config.HitboxTransparency or 0.70,
	OnChange = function(v)
		Config.HitboxTransparency = v
		Funcs.refreshAllHitboxes()
	end,
	OnRelease = function()
		saveStore()
	end
})

local RefreshFriendsBtn = Stealth.New("TextButton", TabPlayers.Page)
RefreshFriendsBtn.Size = UDim2.new(1, 0, 0, 24)
RefreshFriendsBtn.BackgroundTransparency = 0.15
RefreshFriendsBtn.Text = "🔄 Actualizar Amigos Conectados"
RefreshFriendsBtn.Font = Enum.Font.GothamBold
RefreshFriendsBtn.TextSize = 9
RefreshFriendsBtn.Visible = false
Stealth.New("UICorner", RefreshFriendsBtn).CornerRadius = UDim.new(0, 6)
local refreshFriendsStroke = UI.applyNeonStroke(RefreshFriendsBtn, THEME.Accent, 0.4, 1)

local PlayerListContainer = Stealth.New("Frame", TabPlayers.Page)
PlayerListContainer.Size = UDim2.new(1, 0, 0, 0)
PlayerListContainer.AutomaticSize = Enum.AutomaticSize.Y
PlayerListContainer.BackgroundTransparency = 1

local PlayerListLayout = Stealth.New("UIListLayout", PlayerListContainer)
PlayerListLayout.Padding = UDim.new(0, 4)
PlayerListLayout.SortOrder = Enum.SortOrder.LayoutOrder

local FriendsListContainer = Stealth.New("Frame", TabPlayers.Page)
FriendsListContainer.Size = UDim2.new(1, 0, 0, 0)
FriendsListContainer.AutomaticSize = Enum.AutomaticSize.Y
FriendsListContainer.BackgroundTransparency = 1
FriendsListContainer.Visible = false

local FriendsListLayout = Stealth.New("UIListLayout", FriendsListContainer)
FriendsListLayout.Padding = UDim.new(0, 4)
FriendsListLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function applyAudioMuteState(plr, isMuted)
	if not plr or plr == LocalPlayer then return end
	for _, inst in ipairs(plr:GetDescendants()) do
		if inst:IsA("AudioDeviceInput") then
			pcall(function() inst.Muted = isMuted end)
		end
	end
	for _, inst in ipairs(Services.Workspace:GetDescendants()) do
		if inst:IsA("AudioDeviceInput") and inst.Player == plr then
			pcall(function() inst.Muted = isMuted end)
		end
	end
	pcall(function()
		local vci = game:GetService("VoiceChatInternal")
		if vci and vci.SubscribePause then
			vci:SubscribePause(plr.UserId, isMuted)
		end
	end)

	local function handleSound(snd)
		if snd:IsA("Sound") then
			if isMuted then
				if Modules.originalSoundVolumes[snd] == nil then
					Modules.originalSoundVolumes[snd] = snd.Volume
				end
				snd.Volume = 0
			elseif Modules.originalSoundVolumes[snd] ~= nil then
				snd.Volume = Modules.originalSoundVolumes[snd]
				Modules.originalSoundVolumes[snd] = nil
			end
		end
	end

	if plr.Character then
		for _, desc in ipairs(plr.Character:GetDescendants()) do
			handleSound(desc)
		end
	end
end

function Funcs.updateMuteVisuals()
	MuteAllBtn.BackgroundColor3 = Runtime.muteAllActive and THEME.AccentRed or THEME.BgCard
	MuteAllBtn.TextColor3 = Runtime.muteAllActive and THEME.TextMain or THEME.TextMuted
	MuteAllBtn.Text = Runtime.muteAllActive and "🔊 Quitar Silencio a Todos" or "🔇 Silenciar a Todos"
	muteAllStroke.Color = Runtime.muteAllActive and THEME.AccentRed or THEME.Accent

	for plr, data in pairs(Modules.playerCards) do
		local isMuted = Modules.mutedPlayers[plr.UserId] == true
		if data.MuteBtn then
			data.MuteBtn.BackgroundColor3 = isMuted and THEME.AccentRed or THEME.SwitchOff
			data.MuteBtn.Text = isMuted and "🔇" or "🔊"
		end
	end
end

function Funcs.setPlayerMuted(plr, isMuted)
	if not plr or plr == LocalPlayer then return end
	Modules.mutedPlayers[plr.UserId] = isMuted or nil

	if Modules.muteCharConns[plr] then
		Stealth.Disconnect(Modules.muteCharConns[plr])
		Modules.muteCharConns[plr] = nil
	end

	if isMuted then
		Modules.muteCharConns[plr] = plr.DescendantAdded:Connect(function(desc)
			if Modules.mutedPlayers[plr.UserId] then
				if desc:IsA("AudioDeviceInput") then
					pcall(function() desc.Muted = true end)
				elseif desc:IsA("Sound") then
					if Modules.originalSoundVolumes[desc] == nil then
						Modules.originalSoundVolumes[desc] = desc.Volume
					end
					desc.Volume = 0
				end
			end
		end)
	end

	applyAudioMuteState(plr, isMuted)
	Funcs.updateMuteVisuals()
end

HubMaid:GiveTask(Services.Workspace.DescendantAdded:Connect(function(desc)
	if Runtime.hubUnloaded then return end
	if desc:IsA("AudioDeviceInput") then
		task.defer(function()
			local owner = desc.Player
			if owner and (Modules.mutedPlayers[owner.UserId] or Runtime.muteAllActive) then
				pcall(function() desc.Muted = true end)
			end
		end)
	end
end))

MuteAllBtn.MouseButton1Click:Connect(function()
	Runtime.muteAllActive = not Runtime.muteAllActive
	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			Funcs.setPlayerMuted(plr, Runtime.muteAllActive)
		end
	end
	Funcs.updateMuteVisuals()
end)

function Funcs.updateAttachVisuals()
	local isAttached = (Runtime.attachedPlayer ~= nil)
	DetachBtn.BackgroundColor3 = isAttached and THEME.AccentRed or THEME.BgCard
	DetachBtn.TextColor3 = isAttached and THEME.TextMain or THEME.TextMuted
	DetachBtn.Text = isAttached and ("❌ Bajar (" .. Runtime.attachedPlayer.DisplayName .. ")") or "🪑 Cabeza: Libre"
	detachStroke.Color = isAttached and THEME.AccentRed or THEME.Accent

	AttachModeBtn.BackgroundColor3 = Runtime.attachOrbitMode and THEME.BgCardOn or THEME.BgCard
	AttachModeBtn.TextColor3 = Runtime.attachOrbitMode and THEME.AccentGreen or THEME.Accent
	AttachModeBtn.Text = Runtime.attachOrbitMode and "🪐 Orbitar" or "🪑 Sentado"
	attachModeStroke.Color = Runtime.attachOrbitMode and THEME.AccentGreen or THEME.Accent

	HeadPoseBtn.BackgroundColor3 = Runtime.headPoseEnabled and THEME.BgCardOn or THEME.BgCard
	HeadPoseBtn.TextColor3 = Runtime.headPoseEnabled and THEME.AccentGreen or THEME.AccentAmber
	HeadPoseBtn.Text = Runtime.headPoseEnabled and "🧘 Pose: ON" or "💃 Pose: OFF"
	headPoseStroke.Color = Runtime.headPoseEnabled and THEME.AccentGreen or THEME.AccentAmber

	for plr, data in pairs(Modules.playerCards) do
		local isTarget = (Runtime.attachedPlayer == plr)
		if data.HeadBtn then
			data.HeadBtn.BackgroundColor3 = isTarget and THEME.AccentGreen or THEME.SwitchOff
			data.HeadBtn.TextColor3 = isTarget and THEME.BgMain or THEME.TextMain
		end
	end
end

DetachBtn.MouseButton1Click:Connect(function()
	if Runtime.attachedPlayer then
		Funcs.detachPlayer(false)
	end
end)

AttachModeBtn.MouseButton1Click:Connect(function()
	Runtime.attachOrbitMode = not Runtime.attachOrbitMode
	Funcs.updateAttachVisuals()
end)

HeadPoseBtn.MouseButton1Click:Connect(function()
	Runtime.headPoseEnabled = not Runtime.headPoseEnabled
	if not Runtime.headPoseEnabled then
		cleanupSitAnimation()
	end
	Funcs.updateAttachVisuals()
end)

function Funcs.updatePlayersSubTabVisuals()
	local isServer = (Runtime.playersSubView == "Server")
	SubServerBtn.BackgroundColor3 = isServer and THEME.Accent or THEME.BgCard
	SubServerBtn.TextColor3 = isServer and THEME.BgMain or THEME.TextMuted
	subServerStroke.Transparency = isServer and 0.1 or 0.7

	SubFriendsBtn.BackgroundColor3 = (not isServer) and THEME.Accent or THEME.BgCard
	SubFriendsBtn.TextColor3 = (not isServer) and THEME.BgMain or THEME.TextMuted
	subFriendsStroke.Transparency = (not isServer) and 0.1 or 0.7

	SpectateBar.Visible = isServer
	AttachBar.Visible = isServer
	AnimBar.Visible = isServer
	MuteAllBtn.Visible = isServer
	hitboxGroup.SetVisible(isServer)
	PlayerListContainer.Visible = isServer
	RefreshFriendsBtn.Visible = not isServer
	FriendsListContainer.Visible = not isServer
	searchBox.PlaceholderText = isServer and "🔍 Buscar jugador en sala..." or "🔍 Buscar amigo conectado..."
end

function Funcs.updateSpectateVisuals()
	SelfSpecBtn.BackgroundColor3 = Runtime.spectatingPlayer and THEME.BgCardOn or THEME.BgCard
	SelfSpecBtn.TextColor3 = Runtime.spectatingPlayer and THEME.AccentGreen or THEME.TextMuted
	selfSpecStroke.Color = Runtime.spectatingPlayer and THEME.AccentGreen or THEME.Accent

	for plr, data in pairs(Modules.playerCards) do
		local isSpec = (Runtime.spectatingPlayer == plr)
		data.ViewBtn.BackgroundColor3 = isSpec and THEME.AccentGreen or THEME.SwitchOff
		data.Row.BackgroundColor3 = isSpec and THEME.BgCardOn or THEME.BgCard
		data.Stroke.Color = isSpec and THEME.AccentGreen or (data.IsFriend and Color3.fromRGB(255, 215, 0) or THEME.Accent)
		data.Stroke.Transparency = isSpec and 0.2 or 0.78
	end
end

function Funcs.resetSpectate()
	Runtime.spectatingPlayer = nil
	local cam = Services.Workspace.CurrentCamera
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum and cam then cam.CameraSubject = hum end
	Funcs.updateSpectateVisuals()
end

function Funcs.spectatePlayer(targetPlayer)
	if not targetPlayer or Runtime.spectatingPlayer == targetPlayer then
		Funcs.resetSpectate()
		return
	end
	Runtime.spectatingPlayer = targetPlayer
	local cam = Services.Workspace.CurrentCamera
	local rig = Funcs.getPlayerRig(targetPlayer)
	local hum = rig and rig:FindFirstChildOfClass("Humanoid")
	if hum and cam then cam.CameraSubject = hum end
	Funcs.updateSpectateVisuals()
end

local function cycleSpectate(step)
	local list = {}
	for _, p in ipairs(Services.Players:GetPlayers()) do
		if p ~= LocalPlayer and Modules.playerCards[p] and Modules.playerCards[p].Row.Visible then
			table.insert(list, p)
		end
	end
	if #list == 0 then return end
	table.sort(list, function(a, b)
		return Modules.playerCards[a].Row.LayoutOrder < Modules.playerCards[b].Row.LayoutOrder
	end)

	local idx = 1
	for i, p in ipairs(list) do
		if p == Runtime.spectatingPlayer then
			idx = ((i - 1 + step) % #list) + 1
			break
		end
	end
	Funcs.spectatePlayer(list[idx])
end

SelfSpecBtn.MouseButton1Click:Connect(Funcs.resetSpectate)
PrevSpecBtn.MouseButton1Click:Connect(function() cycleSpectate(-1) end)
NextSpecBtn.MouseButton1Click:Connect(function() cycleSpectate(1) end)

registerThemeCallback(function(t)
	searchBox.BackgroundColor3 = t.BgCard
	searchBox.PlaceholderColor3 = t.TextMuted
	searchBox.TextColor3 = t.TextMain
	searchStroke.Color = t.Accent

	AnimIdBox.BackgroundColor3 = t.BgCard
	AnimIdBox.PlaceholderColor3 = t.TextMuted
	AnimIdBox.TextColor3 = t.TextMain
	animBoxStroke.Color = t.Accent

	AnimPlayBtn.BackgroundColor3 = t.BgCardOn
	AnimPlayBtn.TextColor3 = t.AccentGreen
	animPlayStroke.Color = t.AccentGreen

	AnimStopBtn.BackgroundColor3 = t.BgCard
	AnimStopBtn.TextColor3 = t.AccentRed
	animStopStroke.Color = t.AccentRed

	AnimSpeedBtn.BackgroundColor3 = t.BgCard
	AnimSpeedBtn.TextColor3 = t.Accent
	animSpeedStroke.Color = t.Accent

	subServerStroke.Color = t.Accent
	subFriendsStroke.Color = t.Accent
	Funcs.updatePlayersSubTabVisuals()
	Funcs.updateMuteVisuals()
	Funcs.updateAttachVisuals()

	RefreshFriendsBtn.BackgroundColor3 = t.BgCard
	RefreshFriendsBtn.TextColor3 = t.Accent
	refreshFriendsStroke.Color = t.Accent

	for _, pair in ipairs({{PrevSpecBtn, prevSpecStroke}, {NextSpecBtn, nextSpecStroke}}) do
		pair[1].BackgroundColor3 = t.BgCard
		pair[1].TextColor3 = t.Accent
		pair[2].Color = t.Accent
	end
	Funcs.updateSpectateVisuals()
end)

local function applyPlayerFilter()
	local q = string.lower(Runtime.filterQuery)
	for plr, data in pairs(Modules.playerCards) do
		local match = (q == "")
			or string.find(string.lower(plr.DisplayName), q, 1, true)
			or string.find(string.lower(plr.Name), q, 1, true)
		data.Row.Visible = match ~= nil
	end
	for _, data in ipairs(Modules.friendCards) do
		local match = (q == "")
			or string.find(string.lower(data.DisplayName), q, 1, true)
			or string.find(string.lower(data.UserName), q, 1, true)
			or string.find(string.lower(data.Location), q, 1, true)
		data.Row.Visible = match ~= nil
	end
end

local function joinExperienceOrServer(btn, origLabel, placeId, gameId)
	if Runtime.isHopping then return end
	Runtime.isHopping = true
	Runtime.activeTpBtn = btn
	Runtime.activeTpOrigText = origLabel
	btn.Text = "⏳..."

	if placeId == game.PlaceId then
		task.delay(4.5, function()
			if Runtime.isHopping and Runtime.activeTpBtn == btn then
				Runtime.isHopping = false
				Runtime.activeTpBtn = nil
				if btn and btn.Parent then
					btn.Text = "⚠️ Falló"
					task.delay(1.2, function()
						if btn and btn.Parent then btn.Text = origLabel end
					end)
				end
			end
		end)

		local tpOk = pcall(function()
			if gameId and gameId ~= "" then
				Services.TeleportService:TeleportToPlaceInstance(placeId, gameId, LocalPlayer)
			else
				Services.TeleportService:Teleport(placeId, LocalPlayer)
			end
		end)
		if not tpOk then
			Runtime.isHopping = false
			Runtime.activeTpBtn = nil
			btn.Text = "Error"
			task.delay(1.2, function()
				if btn and btn.Parent then btn.Text = origLabel end
			end)
		end
		return
	end

	local deepLink = (gameId and gameId ~= "")
		and string.format("roblox://experiences/start?placeId=%d&gameInstanceId=%s", placeId, gameId)
		or string.format("roblox://experiences/start?placeId=%d", placeId)

	local opened = pcall(function()
		game:GetService("LinkingService"):OpenUrl(deepLink)
	end)
	if not opened then
		opened = pcall(function()
			game:GetService("GuiService"):OpenBrowserWindow(deepLink)
		end)
	end

	if opened then
		btn.Text = "✅ Abriendo"
		task.delay(2.5, function()
			Runtime.isHopping = false
			Runtime.activeTpBtn = nil
			if btn and btn.Parent then btn.Text = origLabel end
		end)
	else
		local webUrl = string.format("https://www.roblox.com/games/%d", placeId)
		pcall(function() if setclipboard then setclipboard(webUrl) end end)
		pcall(function()
			if gameId and gameId ~= "" then
				Services.TeleportService:TeleportToPlaceInstance(placeId, gameId, LocalPlayer)
			else
				Services.TeleportService:Teleport(placeId, LocalPlayer)
			end
		end)
		btn.Text = "📋 Link"
		task.delay(2.0, function()
			Runtime.isHopping = false
			Runtime.activeTpBtn = nil
			if btn and btn.Parent then btn.Text = origLabel end
		end)
	end
end

local function refreshOnlineFriends()
	if Runtime.isRefreshingFriends then return end
	Runtime.isRefreshingFriends = true
	RefreshFriendsBtn.Text = "⏳ Cargando amigos..."

	task.spawn(function()
		for _, child in ipairs(FriendsListContainer:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		table.clear(Modules.friendCards)

		local ok, onlineList = pcall(function()
			return LocalPlayer:GetFriendsOnline(200)
		end)

		if ok and type(onlineList) == "table" and #onlineList > 0 then
			table.sort(onlineList, function(a, b)
				local pA = tonumber(a.PlaceId) or 0
				local pB = tonumber(b.PlaceId) or 0
				local gA = tostring(a.GameId or "")
				local gB = tostring(b.GameId or "")
				local scoreA = (pA > 0 and gA ~= "") and 1 or ((pA > 0) and 2 or 3)
				local scoreB = (pB > 0 and gB ~= "") and 1 or ((pB > 0) and 2 or 3)
				if scoreA ~= scoreB then return scoreA < scoreB end
				return tostring(a.DisplayName or a.UserName) < tostring(b.DisplayName or b.UserName)
			end)

			for idx, f in ipairs(onlineList) do
				local userId = tonumber(f.VisitorId) or 0
				local dName = tostring(f.DisplayName or f.UserName or "Amigo")
				local uName = tostring(f.UserName or "")
				local placeId = tonumber(f.PlaceId) or 0
				local gameId = tostring(f.GameId or "")
				local inSameServer = (gameId ~= "" and gameId == game.JobId)
				local canJoinInstance = (placeId > 0 and gameId ~= "" and not inSameServer)
				local canJoinPlace = (placeId > 0 and not inSameServer)

				local locText = tostring(f.LastLocation or "")
				if locText == "" or locText == "Website" then
					locText = (placeId > 0) and "En experiencia" or "En línea"
				end

				local row = Stealth.New("Frame", FriendsListContainer)
				row.Size = UDim2.new(1, 0, 0, 32)
				row.BackgroundColor3 = THEME.BgCard
				row.BackgroundTransparency = 0.28
				row.LayoutOrder = idx
				Stealth.New("UICorner", row).CornerRadius = UDim.new(0, 6)
				UI.applyNeonStroke(row, canJoinInstance and THEME.AccentGreen or THEME.Accent, 0.72, 1)

				local thumbImg = Stealth.New("ImageLabel", row)
				thumbImg.Size = UDim2.new(0, 22, 0, 22)
				thumbImg.Position = UDim2.new(0, 4, 0.5, -11)
				thumbImg.BackgroundColor3 = THEME.BgHeader
				thumbImg.BorderSizePixel = 0
				thumbImg.Image = ""
				Stealth.New("UICorner", thumbImg).CornerRadius = UDim.new(1, 0)

				if userId > 0 then
					task.spawn(function()
						local tOk, url = pcall(function()
							return Services.Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
						end)
						if thumbImg and thumbImg.Parent then
							thumbImg.Image = (tOk and url and url ~= "") and url
								or ("https://www.roblox.com/headshot-thumbnail/image?userId=" .. userId .. "&width=150&height=150&format=png")
						end
					end)
				end

				local nameLbl = Stealth.New("TextLabel", row)
				nameLbl.Size = UDim2.new(0.46, 0, 0, 14)
				nameLbl.Position = UDim2.new(0, 30, 0, 3)
				nameLbl.BackgroundTransparency = 1
				nameLbl.Text = "⭐ " .. dName
				nameLbl.TextColor3 = Color3.fromRGB(255, 215, 0)
				nameLbl.Font = Enum.Font.GothamMedium
				nameLbl.TextSize = 9
				nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
				nameLbl.TextXAlignment = Enum.TextXAlignment.Left

				local gameLbl = Stealth.New("TextLabel", row)
				gameLbl.Size = UDim2.new(0.46, 0, 0, 11)
				gameLbl.Position = UDim2.new(0, 30, 0, 17)
				gameLbl.BackgroundTransparency = 1
				gameLbl.Text = inSameServer and "✅ En tu mismo servidor" or ("🎮 " .. locText)
				gameLbl.TextColor3 = inSameServer and THEME.AccentGreen or THEME.TextMuted
				gameLbl.Font = Enum.Font.Gotham
				gameLbl.TextSize = 8
				gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
				gameLbl.TextXAlignment = Enum.TextXAlignment.Left

				if canJoinInstance and placeId ~= game.PlaceId then
					local salaBtn = Stealth.New("TextButton", row)
					salaBtn.Size = UDim2.new(0, 34, 0, 18)
					salaBtn.Position = UDim2.new(1, -74, 0.5, -9)
					salaBtn.BackgroundColor3 = THEME.AccentGreen
					salaBtn.TextColor3 = THEME.BgMain
					salaBtn.Text = "SALA"
					salaBtn.Font = Enum.Font.GothamBold
					salaBtn.TextSize = 7
					Stealth.New("UICorner", salaBtn).CornerRadius = UDim.new(0, 4)
					salaBtn.MouseButton1Click:Connect(function()
						joinExperienceOrServer(salaBtn, "SALA", placeId, gameId)
					end)

					local juegoBtn = Stealth.New("TextButton", row)
					juegoBtn.Size = UDim2.new(0, 34, 0, 18)
					juegoBtn.Position = UDim2.new(1, -37, 0.5, -9)
					juegoBtn.BackgroundColor3 = THEME.Accent
					juegoBtn.TextColor3 = THEME.BgMain
					juegoBtn.Text = "JUEGO"
					juegoBtn.Font = Enum.Font.GothamBold
					juegoBtn.TextSize = 7
					Stealth.New("UICorner", juegoBtn).CornerRadius = UDim.new(0, 4)
					juegoBtn.MouseButton1Click:Connect(function()
						joinExperienceOrServer(juegoBtn, "JUEGO", placeId, nil)
					end)
				else
					local joinBtn = Stealth.New("TextButton", row)
					joinBtn.Size = UDim2.new(0, 52, 0, 18)
					joinBtn.Position = UDim2.new(1, -56, 0.5, -9)
					joinBtn.Font = Enum.Font.GothamBold
					joinBtn.TextSize = 7
					Stealth.New("UICorner", joinBtn).CornerRadius = UDim.new(0, 4)

					if canJoinInstance then
						joinBtn.BackgroundColor3 = THEME.AccentGreen
						joinBtn.TextColor3 = THEME.BgMain
						joinBtn.Text = "UNIRSE"
						joinBtn.MouseButton1Click:Connect(function()
							joinExperienceOrServer(joinBtn, "UNIRSE", placeId, gameId)
						end)
					elseif canJoinPlace then
						joinBtn.BackgroundColor3 = THEME.Accent
						joinBtn.TextColor3 = THEME.BgMain
						joinBtn.Text = "JUEGO"
						joinBtn.MouseButton1Click:Connect(function()
							joinExperienceOrServer(joinBtn, "JUEGO", placeId, nil)
						end)
					else
						joinBtn.BackgroundColor3 = THEME.SwitchOff
						joinBtn.TextColor3 = THEME.TextMuted
						joinBtn.AutoButtonColor = false
						joinBtn.Text = inSameServer and "AQUÍ" or "ONLINE"
					end
				end

				table.insert(Modules.friendCards, {
					Row = row, DisplayName = dName, UserName = uName, Location = locText
				})
			end
		else
			local emptyLbl = Stealth.New("TextLabel", FriendsListContainer)
			emptyLbl.Size = UDim2.new(1, 0, 0, 28)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Text = "No hay amigos conectados en este momento."
			emptyLbl.TextColor3 = THEME.TextMuted
			emptyLbl.Font = Enum.Font.Gotham
			emptyLbl.TextSize = 9
		end

		applyPlayerFilter()
		RefreshFriendsBtn.Text = "🔄 Actualizar Amigos Conectados"
		Runtime.isRefreshingFriends = false
	end)
end

SubServerBtn.MouseButton1Click:Connect(function()
	Runtime.playersSubView = "Server"
	Funcs.updatePlayersSubTabVisuals()
	applyPlayerFilter()
end)

SubFriendsBtn.MouseButton1Click:Connect(function()
	Runtime.playersSubView = "Friends"
	Funcs.updatePlayersSubTabVisuals()
	refreshOnlineFriends()
end)

RefreshFriendsBtn.MouseButton1Click:Connect(refreshOnlineFriends)

local function getRigTorso(rig)
	if not rig then return nil end
	return rig:FindFirstChild("UpperTorso")
		or rig:FindFirstChild("Torso")
		or rig:FindFirstChild("HumanoidRootPart")
		or rig.PrimaryPart
		or rig:FindFirstChildWhichIsA("BasePart", true)
end

function Funcs.createPlayerRow(p)
	if p == LocalPlayer or Modules.playerCards[p] then return end

	local isFriend = false
	pcall(function() isFriend = LocalPlayer:IsFriendsWith(p.UserId) end)

	Modules.playerOrderCounter += 1
	local fixedOrder = (isFriend and -100000 or 0) + Modules.playerOrderCounter

	local row = Stealth.New("Frame", PlayerListContainer)
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundColor3 = THEME.BgCard
	row.BackgroundTransparency = 0.28
	row.LayoutOrder = fixedOrder
	Stealth.New("UICorner", row).CornerRadius = UDim.new(0, 6)
	local stroke = UI.applyNeonStroke(row, isFriend and Color3.fromRGB(255, 215, 0) or THEME.Accent, 0.78, 1)

	local thumbImg = Stealth.New("ImageLabel", row)
	thumbImg.Size = UDim2.new(0, 22, 0, 22)
	thumbImg.Position = UDim2.new(0, 4, 0.5, -11)
	thumbImg.BackgroundColor3 = THEME.BgHeader
	thumbImg.BorderSizePixel = 0
	thumbImg.Image = ""
	Stealth.New("UICorner", thumbImg).CornerRadius = UDim.new(1, 0)

	task.spawn(function()
		local ok, url = pcall(function()
			return Services.Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if thumbImg and thumbImg.Parent then
			thumbImg.Image = (ok and url and url ~= "") and url
				or ("https://www.roblox.com/headshot-thumbnail/image?userId=" .. p.UserId .. "&width=150&height=150&format=png")
		end
	end)

	local nameLbl = Stealth.New("TextLabel", row)
	nameLbl.Size = UDim2.new(1, -148, 0, 14)
	nameLbl.Position = UDim2.new(0, 30, 0, 2)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = (isFriend and "⭐ " or "") .. p.DisplayName
	nameLbl.TextColor3 = isFriend and Color3.fromRGB(255, 215, 0) or THEME.TextMain
	nameLbl.Font = Enum.Font.GothamMedium
	nameLbl.TextSize = 9
	nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left

	local distLbl = Stealth.New("TextLabel", row)
	distLbl.Size = UDim2.new(1, -148, 0, 11)
	distLbl.Position = UDim2.new(0, 30, 0, 16)
	distLbl.BackgroundTransparency = 1
	distLbl.Text = "--- m"
	distLbl.TextColor3 = THEME.TextMuted
	distLbl.Font = Enum.Font.Gotham
	distLbl.TextSize = 8
	distLbl.TextXAlignment = Enum.TextXAlignment.Left

	local isMutedInit = (Modules.mutedPlayers[p.UserId] == true) or Runtime.muteAllActive
	local muteBtn = Stealth.New("TextButton", row)
	muteBtn.Size = UDim2.new(0, 20, 0, 18)
	muteBtn.Position = UDim2.new(1, -112, 0.5, -9)
	muteBtn.BackgroundColor3 = isMutedInit and THEME.AccentRed or THEME.SwitchOff
	muteBtn.Text = isMutedInit and "🔇" or "🔊"
	muteBtn.TextColor3 = THEME.TextMain
	muteBtn.Font = Enum.Font.GothamBold
	muteBtn.TextSize = 8
	Stealth.New("UICorner", muteBtn).CornerRadius = UDim.new(0, 4)
	muteBtn.MouseButton1Click:Connect(function()
		Funcs.setPlayerMuted(p, not (Modules.mutedPlayers[p.UserId] == true))
	end)

	local headBtn = Stealth.New("TextButton", row)
	headBtn.Size = UDim2.new(0, 26, 0, 18)
	headBtn.Position = UDim2.new(1, -89, 0.5, -9)
	headBtn.BackgroundColor3 = (Runtime.attachedPlayer == p) and THEME.AccentGreen or THEME.SwitchOff
	headBtn.Text = "HEAD"
	headBtn.TextColor3 = (Runtime.attachedPlayer == p) and THEME.BgMain or THEME.TextMain
	headBtn.Font = Enum.Font.GothamBold
	headBtn.TextSize = 7
	Stealth.New("UICorner", headBtn).CornerRadius = UDim.new(0, 4)
	headBtn.MouseButton1Click:Connect(function()
		Funcs.attachToPlayer(p)
	end)

	local tpBtn = Stealth.New("TextButton", row)
	tpBtn.Size = UDim2.new(0, 26, 0, 18)
	tpBtn.Position = UDim2.new(1, -60, 0.5, -9)
	tpBtn.BackgroundColor3 = THEME.Accent
	tpBtn.Text = "TP"
	tpBtn.TextColor3 = THEME.BgMain
	tpBtn.Font = Enum.Font.GothamBold
	tpBtn.TextSize = 8
	Stealth.New("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)
	tpBtn.MouseButton1Click:Connect(function()
		local rig = Funcs.getPlayerRig(p)
		local torso = getRigTorso(rig)
		if torso then Funcs.SafeTeleport(torso.CFrame + Vector3.new(0, 3.5, 0)) end
	end)

	local viewBtn = Stealth.New("TextButton", row)
	viewBtn.Size = UDim2.new(0, 30, 0, 18)
	viewBtn.Position = UDim2.new(1, -32, 0.5, -9)
	viewBtn.BackgroundColor3 = THEME.SwitchOff
	viewBtn.Text = "VIEW"
	viewBtn.TextColor3 = THEME.TextMain
	viewBtn.Font = Enum.Font.GothamBold
	viewBtn.TextSize = 7
	Stealth.New("UICorner", viewBtn).CornerRadius = UDim.new(0, 4)
	viewBtn.MouseButton1Click:Connect(function()
		Funcs.spectatePlayer(p)
	end)

	Modules.playerCards[p] = {
		Row = row, DistLabel = distLbl, MuteBtn = muteBtn, HeadBtn = headBtn,
		ViewBtn = viewBtn, Stroke = stroke, IsFriend = isFriend
	}
	if isMutedInit then Funcs.setPlayerMuted(p, true) end
	applyPlayerFilter()
end

for _, p in ipairs(Services.Players:GetPlayers()) do Funcs.createPlayerRow(p) end

HubMaid:GiveTask(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	Runtime.filterQuery = searchBox.Text
	applyPlayerFilter()
end))

task.spawn(function()
	while not Runtime.hubUnloaded do
		if UI.MainFrame.Visible and Runtime.ActiveTabName == "Jug." and Runtime.playersSubView == "Server" then
			local myRig = Funcs.getPlayerRig(LocalPlayer)
			local myTorso = getRigTorso(myRig)
			for plr, data in pairs(Modules.playerCards) do
				local rig = Funcs.getPlayerRig(plr)
				local tTorso = getRigTorso(rig)
				if myTorso and tTorso then
					local dist = math.floor((myTorso.Position - tTorso.Position).Magnitude)
					data.DistLabel.Text = dist .. " m"
				else
					data.DistLabel.Text = "Fuera de rango"
				end
			end
		end
		task.wait(0.3)
	end
end)

-- ==========================================
-- ⚙️ PESTAÑA 4 (AJUSTES, PERFILES POR JUEGO, ADMIN DETECTOR Y KEYBINDS)
-- ==========================================
TabConfig:AddSection("Perfiles por Juego y Dispositivo")

local function formatProfileLabel(profKey)
	if profKey == CURRENT_PLACE_KEY then
		return "Juego (" .. tostring(game.PlaceId) .. ")"
	end
	return profKey
end

local function refreshAllQuickButtonVisibility()
	for qName, qBtn in pairs(QuickButtons) do
		local isVisible = (Config.QuickVisible[qName] ~= false)
		if qName == "TPS" and not isTouchDevice then
			qBtn.Visible = false
		else
			qBtn.Visible = Runtime.quickButtonsMaster and isVisible
		end
		if QuickVisibilityToggles[qName] then
			QuickVisibilityToggles[qName].Set(isVisible, true)
		end
	end
end

function Controls.applyAllPositionsFromConfig()
	UI.MainFrame.Position = getSavedUDim2("MainFrame")
	UI.MiniBtn.Position = getSavedUDim2("MiniBtn")
	for qName, qBtn in pairs(QuickButtons) do
		qBtn.Position = getSavedUDim2("Quick_" .. qName)
	end
	refreshAllQuickButtonVisibility()
end

local function getOrderedProfileKeys()
	local keys = { CURRENT_PLACE_KEY, "PC", "Movil", "Default" }
	local seen = {}
	for _, k in ipairs(keys) do seen[k] = true end
	for k in pairs(Store.Profiles) do
		if not seen[k] then
			seen[k] = true
			table.insert(keys, k)
		end
	end
	return keys
end

local function applyProfileData(profileName)
	if not Store.Profiles[profileName] then
		Store.Profiles[profileName] = buildDefaultProfile(isTouchDevice)
	end
	mergeMissing(Store.Profiles[profileName], buildDefaultProfile(isTouchDevice))
	Store.ActiveProfile = profileName
	Config = Store.Profiles[profileName]
	Store.GameBindings[tostring(game.PlaceId)] = profileName
	saveStore()

	local themeToApply = PRESET_THEMES[Config.Theme] and Config.Theme or "Neon Cyan"
	Config.Theme = themeToApply
	THEME = PRESET_THEMES[themeToApply]
	for _, fn in ipairs(ThemeCallbacks) do pcall(fn, THEME) end
	for k, v in pairs(State) do Funcs.syncQuickBtnVisual(k, v) end
	if Funcs.updateSpectateVisuals then Funcs.updateSpectateVisuals() end
	if Funcs.updateMuteVisuals then Funcs.updateMuteVisuals() end
	if Funcs.updateAttachVisuals then Funcs.updateAttachVisuals() end
	if State.HitboxExpander then Funcs.refreshAllHitboxes() end

	if Controls.themeBtn then
		Controls.themeBtn.Text = "🎨 Tema: " .. Config.Theme .. " (Click para cambiar)"
	end
	if Controls.profileCycleBtn then
		Controls.profileCycleBtn.Text = "📁 Perfil: " .. formatProfileLabel(Store.ActiveProfile) .. " (Cambiar)"
	end
	if Controls.profileNameBox then
		Controls.profileNameBox.Text = ""
	end

	UI.UiScaler.Scale = Config.UiScale
	Controls.scaleSlider.Set(Config.UiScale)
	Controls.glassSlider.Set(Config.GlassTransparency)
	Controls.flySlider.Set(Config.FlySpeed)
	Controls.freeCamSlider.Set(Config.FreeCamSpeed)
	Controls.hitboxSizeSlider.Set(Config.HitboxSize or 8)
	Controls.hitboxTransSlider.Set(Config.HitboxTransparency or 0.70)
	Controls.antiAfkToggle.Set(Config.AntiAFK ~= false, true)
	Controls.adminDetectorToggle.Set(Config.AdminDetector ~= false, true)
	Controls.adminAutoHopToggle.Set(Config.AdminAutoHop == true, true)
	Controls.fpsBoosterToggle.Set(Config.FPSBooster == true, false)
	Controls.lockButtonsToggle.Set(Config.LockButtons == true, true)
	Controls.espWallhackModeToggle.Set((Config.ESPMode or "Wallhack") == "Wallhack", true)
	Controls.espVisibleModeToggle.Set(Config.ESPMode == "Visible", true)
	Controls.espEnemiesToggle.Set(Config.ESPEnemies ~= false, true)
	Controls.espTeammatesToggle.Set(Config.ESPTeammates ~= false, true)
	Controls.espIgnoreTeamsToggle.Set(Config.ESPIgnoreTeams == true, true)
	Controls.espNpcsToggle.Set(Config.ESPNPCs == true, true)
	Controls.espInteractivesToggle.Set(Config.ESPInteractives == true, true)
	Controls.espInteractiveRangeSlider.Set(Config.ESPInteractiveRange or 200)
	Controls.espBodyMarkerToggle.Set(Config.ESPBodyMarker == true, true)
	Controls.espInfoToggle.Set(Config.ESPInfo == true, true)
	Controls.espNameToggle.Set(Config.ESPName == true, true)
	Controls.espHealthToggle.Set(Config.ESPHealth == true, true)
	Controls.espDistToggle.Set(Config.ESPDistance == true, true)

	Funcs.refreshESPAll()
	Funcs.refreshAllHitboxes()
	Controls.applyAllPositionsFromConfig()
	for _, refreshFn in ipairs(Controls.keybindRefreshers) do refreshFn() end
end

Controls.profileCycleBtn = TabConfig:AddButton({
	Title = "📁 Perfil: " .. formatProfileLabel(Store.ActiveProfile) .. " (Cambiar)",
	Callback = function(btn)
		local keys = getOrderedProfileKeys()
		local idx = table.find(keys, Store.ActiveProfile) or 1
		local nextProf = keys[(idx % #keys) + 1]
		applyProfileData(nextProf)
		btn.Text = "📁 Perfil: " .. formatProfileLabel(nextProf) .. " (Cambiar)"
	end
})

local profileSaveRow = Stealth.New("Frame", TabConfig.Page)
profileSaveRow.Size = UDim2.new(1, 0, 0, 26)
profileSaveRow.BackgroundTransparency = 1

local profileNameBox = Stealth.New("TextBox", profileSaveRow)
profileNameBox.Size = UDim2.new(1, -78, 1, 0)
profileNameBox.BackgroundTransparency = 0.15
profileNameBox.Text = ""
profileNameBox.PlaceholderText = "Nombre perfil (ej. PvP)..."
profileNameBox.Font = Enum.Font.Gotham
profileNameBox.TextSize = 8
profileNameBox.ClearTextOnFocus = false
Stealth.New("UICorner", profileNameBox).CornerRadius = UDim.new(0, 6)
local profileBoxStroke = UI.applyNeonStroke(profileNameBox, THEME.Accent, 0.65, 1)
Controls.profileNameBox = profileNameBox

local profileSaveBtn = Stealth.New("TextButton", profileSaveRow)
profileSaveBtn.Size = UDim2.new(0, 74, 1, 0)
profileSaveBtn.Position = UDim2.new(1, -74, 0, 0)
profileSaveBtn.Text = "💾 Guardar"
profileSaveBtn.Font = Enum.Font.GothamBold
profileSaveBtn.TextSize = 8
Stealth.New("UICorner", profileSaveBtn).CornerRadius = UDim.new(0, 6)
local profileSaveStroke = UI.applyNeonStroke(profileSaveBtn, THEME.AccentGreen, 0.35, 1)

profileSaveBtn.MouseButton1Click:Connect(function()
	local rawName = string.match(profileNameBox.Text or "", "^%s*(.-)%s*$")
	local targetKey = (rawName ~= "") and rawName or Store.ActiveProfile
	Store.Profiles[targetKey] = deepCopy(Config)
	Store.ActiveProfile = targetKey
	Config = Store.Profiles[targetKey]
	Store.GameBindings[tostring(game.PlaceId)] = targetKey
	saveStore()
	profileNameBox.Text = ""
	if Controls.profileCycleBtn then
		Controls.profileCycleBtn.Text = "📁 Perfil: " .. formatProfileLabel(targetKey) .. " (Cambiar)"
	end
	local orig = profileSaveBtn.Text
	profileSaveBtn.Text = "✅ Guardado"
	task.delay(1.1, function()
		if profileSaveBtn and profileSaveBtn.Parent then profileSaveBtn.Text = orig end
	end)
end)

TabConfig:AddButton({
	Title = "🎮 Usar Perfil Dedicado para Este Juego",
	Callback = function(btn)
		if not Store.Profiles[CURRENT_PLACE_KEY] then
			Store.Profiles[CURRENT_PLACE_KEY] = deepCopy(Config)
		end
		applyProfileData(CURRENT_PLACE_KEY)
		local orig = btn.Text
		btn.Text = "✅ Vinculado al Juego " .. tostring(game.PlaceId)
		task.delay(1.3, function()
			if btn and btn.Parent then btn.Text = orig end
		end)
	end
})

TabConfig:AddButton({
	Title = "🔄 Resetear Posiciones del Perfil",
	Callback = function()
		Config.Positions = buildDefaultProfile(isTouchDevice).Positions
		saveStore()
		Controls.applyAllPositionsFromConfig()
	end
})

TabConfig:AddSection("Sesión y Seguridad")

Controls.antiAfkToggle = TabConfig:AddToggle({
	Icon = "🛡️", Title = "Anti-AFK (Evitar Kick)", Default = Config.AntiAFK ~= false,
	Callback = function(v) Config.AntiAFK = v; saveStore() end
})

local adminGroup = TabConfig:AddCollapsibleToggle({
	Icon = "🚨",
	Title = "Detector de Admins / Staff",
	CollapseText = "▲ Cerrar opciones Detector",
	Default = Config.AdminDetector ~= false,
	Callback = function(v)
		Config.AdminDetector = v
		saveStore()
		if v then
			Runtime.adminAutoHopTriggered = false
			Funcs.scanAllAdmins()
		end
	end
})
Controls.adminDetectorToggle = adminGroup.Toggle

Controls.adminAutoHopToggle = TabConfig:AddToggle({
	Parent = adminGroup.Container,
	Icon = "⚡",
	Title = "Auto-Hop si entra Admin",
	Default = Config.AdminAutoHop == true,
	Callback = function(v)
		Config.AdminAutoHop = v
		saveStore()
		if v and Config.AdminDetector then
			Runtime.adminAutoHopTriggered = false
			Funcs.scanAllAdmins()
		end
	end
})

Controls.fpsBoosterToggle = TabConfig:AddToggle({
	Icon = "🚀", Title = "FPS Booster (Optimizar Gráficos)", Default = Config.FPSBooster == true,
	Callback = Funcs.toggleFPSBooster
})

TabConfig:AddButton({ Title = "🔁 Rejoin (Reconectar Servidor)", Callback = Funcs.performRejoin })
TabConfig:AddButton({ Title = "⚡ Server Hop (Mejor Ping)", Callback = function(btn) Funcs.performServerHop(btn, "BestPing") end })
TabConfig:AddButton({ Title = "🔥 Server Hop (Con Gente + Buen Ping)", Callback = function(btn) Funcs.performServerHop(btn, "Desc") end })
TabConfig:AddButton({ Title = "🌐 Server Hop (Tranquilo + Buen Ping)", Callback = function(btn) Funcs.performServerHop(btn, "Asc") end })

TabConfig:AddSection("Apariencia y Escala")

local function applyThemeByName(themeName)
	if not PRESET_THEMES[themeName] then return end
	Config.Theme = themeName
	THEME = PRESET_THEMES[themeName]
	for _, fn in ipairs(ThemeCallbacks) do pcall(fn, THEME) end
	for k, v in pairs(State) do Funcs.syncQuickBtnVisual(k, v) end
	if Funcs.updateSpectateVisuals then Funcs.updateSpectateVisuals() end
	if Funcs.updateMuteVisuals then Funcs.updateMuteVisuals() end
	if Funcs.updateAttachVisuals then Funcs.updateAttachVisuals() end
	if State.HitboxExpander then Funcs.refreshAllHitboxes() end
	saveStore()
end

Controls.themeBtn = TabConfig:AddButton({
	Title = "🎨 Tema: " .. Config.Theme .. " (Click para cambiar)",
	Callback = function(btn)
		local idx = table.find(THEME_ORDER, Config.Theme) or 1
		local nextTheme = THEME_ORDER[(idx % #THEME_ORDER) + 1]
		applyThemeByName(nextTheme)
		btn.Text = "🎨 Tema: " .. nextTheme .. " (Click para cambiar)"
	end
})

Controls.scaleSlider = TabConfig:AddSlider({
	Title = "Escala de Interfaz", Min = 0.75, Max = 1.40, Decimals = 2, Suffix = "x", Default = Config.UiScale,
	OnChange = function(v) Config.UiScale = v; UI.UiScaler.Scale = v end,
	OnRelease = function() saveStore() end
})

Controls.glassSlider = TabConfig:AddSlider({
	Title = "Transparencia Cristal", Min = 0.0, Max = 0.55, Decimals = 2, Default = Config.GlassTransparency,
	OnChange = function(v)
		Config.GlassTransparency = v
		UI.MainFrame.BackgroundTransparency = v
		UI.MiniBtn.BackgroundTransparency = v
		UI.Header.BackgroundTransparency = math.clamp(v + 0.03, 0, 0.85)
	end,
	OnRelease = function() saveStore() end
})

registerThemeCallback(function(t)
	profileNameBox.BackgroundColor3 = t.BgCard
	profileNameBox.PlaceholderColor3 = t.TextMuted
	profileNameBox.TextColor3 = t.TextMain
	profileBoxStroke.Color = t.Accent
	profileSaveBtn.BackgroundColor3 = t.BgCardOn
	profileSaveBtn.TextColor3 = t.AccentGreen
	profileSaveStroke.Color = t.AccentGreen
end)

TabConfig:AddSection("Botones Flotantes Rápidos (Posición y Visibilidad)")

Controls.lockButtonsToggle = TabConfig:AddToggle({
	Icon = "🔒",
	Title = "Bloquear Posición de Botones",
	Default = Config.LockButtons == true,
	Callback = function(val)
		Config.LockButtons = val
		saveStore()
	end
})

local quickSpecs = {
	{Key = "TPS",             Label = "Botón TPS (Toque)",     TouchOnly = true},
	{Key = "Invisicam",       Label = "Botón Invisicam (INV)"},
	{Key = "FPXRay",          Label = "Botón FP X-Ray (XRY)"},
	{Key = "ESP",             Label = "Botón ESP (ESP)"},
	{Key = "InstantInteract", Label = "Botón Sin Espera (INT)"},
	{Key = "DeleteMode",      Label = "Botón Borrador (DEL)"},
	{Key = "Noclip",          Label = "Botón Noclip (NOC)"},
	{Key = "InfJump",         Label = "Botón Inf Jump (JMP)"},
	{Key = "AntiVoid",        Label = "Botón Anti-Void (AVD)"},
	{Key = "AntiSeats",       Label = "Botón Anti-Sillas (SIT)"},
	{Key = "Fly",             Label = "Botón Fly (FLY)"},
	{Key = "FreeCam",         Label = "Botón Free Cam (CAM)"},
	{Key = "Fullbright",      Label = "Botón Fullbright (LGT)"},
	{Key = "NoFog",           Label = "Botón Anti-Niebla (FOG)"},
	{Key = "ThirdPerson",     Label = "Botón Third Person (3PS)"},
	{Key = "Restore",         Label = "Botón Restaurar (RST)"},
}

for _, item in ipairs(quickSpecs) do
	if not item.TouchOnly or isTouchDevice then
		local qTog = TabConfig:AddToggle({
			Icon = "🔘", Title = item.Label, Default = Config.QuickVisible[item.Key] ~= false,
			Callback = function(val)
				Config.QuickVisible[item.Key] = val
				saveStore()
				if QuickButtons[item.Key] then
					QuickButtons[item.Key].Visible = val and Runtime.quickButtonsMaster
				end
			end
		})
		QuickVisibilityToggles[item.Key] = qTog
	end
end

TabConfig:AddSection("Atajos Teclado y Mouse (MB4/MB5) — ✕ quitar")
local keybindSpecs = {
	{Title = "Atajo TP (PC/Mouse)",   KeyName = "Teleport", DesktopOnly = true},
	{Title = "Atajo Invisicam",       KeyName = "Invisicam"},
	{Title = "Atajo Noclip",          KeyName = "Noclip"},
	{Title = "Atajo Anti-Void",       KeyName = "AntiVoid"},
	{Title = "Atajo Anti-Sillas",     KeyName = "AntiSeats"},
	{Title = "Atajo Fly",             KeyName = "Fly"},
	{Title = "Atajo Free Cam",        KeyName = "FreeCam"},
	{Title = "Atajo Fullbright",      KeyName = "Fullbright"},
	{Title = "Atajo Anti-Niebla",     KeyName = "NoFog"},
	{Title = "Atajo X-Ray",           KeyName = "XRay"},
	{Title = "Atajo ESP",             KeyName = "ESP"},
	{Title = "Atajo Inf Jump",        KeyName = "InfJump"},
	{Title = "Atajo Borrador",        KeyName = "Delete"},
	{Title = "Atajo Restaurar",       KeyName = "Restore"},
}

for _, kb in ipairs(keybindSpecs) do
	if not kb.DesktopOnly or not isTouchDevice then
		local created = TabConfig:AddKeybind(kb)
		table.insert(Controls.keybindRefreshers, created.Refresh)
	end
end

TabConfig:AddButton({
	Title = "⌨️ Restaurar Atajos PC por Defecto",
	Callback = function(btn)
		Config.Keybinds = deepCopy(buildDefaultProfile(false).Keybinds)
		saveStore()
		for _, refreshFn in ipairs(Controls.keybindRefreshers) do refreshFn() end
		local orig = btn.Text
		btn.Text = "✅ Atajos PC restaurados"
		task.delay(1.2, function()
			if btn and btn.Parent then btn.Text = orig end
		end)
	end
})

TabConfig:AddSection("Sistema")
TabConfig:AddButton({
	Title = "🛑 Cerrar y Limpiar Hub (Unload)",
	Danger = true,
	Callback = unloadHub
})


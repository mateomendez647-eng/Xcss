-- ==========================================
-- 🖼️ SCREENGUI PROTEGIDA Y BOTÓN FLOTANTE
-- ==========================================
local sg = Stealth.New("ScreenGui")
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
Stealth.ProtectGui(sg)
HubMaid:GiveTask(sg)
UI.ScreenGui = sg

function UI.applyNeonStroke(parent, color, transparency, thickness)
	local stroke = Stealth.New("UIStroke", parent)
	stroke.Color = color or THEME.Accent
	stroke.Transparency = transparency or 0.45
	stroke.Thickness = thickness or 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	return stroke
end

local mini = Stealth.New("TextButton", sg)
mini.Size = UDim2.new(0, 44, 0, 44)
mini.Position = getSavedUDim2("MiniBtn")
mini.BackgroundColor3 = THEME.BgMain
mini.BackgroundTransparency = Config.GlassTransparency
mini.Text = "..."
mini.TextColor3 = THEME.AccentAmber
mini.TextSize = 13
mini.Font = Enum.Font.GothamBold
mini.Visible = true
Stealth.New("UICorner", mini).CornerRadius = UDim.new(1, 0)
local miniSt = UI.applyNeonStroke(mini, THEME.AccentAmber, 0.2, 1.5)

UI.MiniBtn = mini
UI.miniStroke = miniSt

registerThemeCallback(function(t)
	mini.BackgroundColor3 = t.BgMain
	mini.BackgroundTransparency = Config.GlassTransparency
	if Runtime.isReady then
		mini.TextColor3 = t.Accent
		miniSt.Color = t.Accent
	end
end)


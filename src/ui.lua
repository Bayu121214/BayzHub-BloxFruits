--[[
    BAYZ HUB | BLOX FRUITS
    Read-only companion overlay for the Blox Fruits client.

    Included:
      - Responsive sidebar dashboard
      - 8 themes (Midnight, Dark, Light, Purple, Ocean, Sunset, Rose, Emerald)
      - Home / Player / Fruit Index / Update 31 / Sea Guide / Settings pages
      - Searchable fruit index
      - Live local player and character stats (read-only)
      - Mobile-friendly sizing and draggable window

    Safety / scope:
      - This build is an informational UI only.
      - It does not automate gameplay, fire game remotes, teleport, attack,
        bypass anti-cheat, inspect other players, or alter game state.
      - No external code fetching, key system, or credential collection.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
    warn("[Bayz Hub] LocalPlayer tidak ditemukan.")
    return
end

-- Remove an older copy without touching other interfaces.
local GUI_NAME = "BayzHub_BloxFruits"
local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, hiddenGui = pcall(gethui)
        if ok and hiddenGui then return hiddenGui end
    end
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then return playerGui end
    return game:GetService("CoreGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild(GUI_NAME)
if oldGui then oldGui:Destroy() end

local Themes = {
    Midnight = {bg=Color3.fromRGB(13,16,27), panel=Color3.fromRGB(20,25,40), panel2=Color3.fromRGB(27,33,52), sidebar=Color3.fromRGB(17,21,34), text=Color3.fromRGB(239,242,255), muted=Color3.fromRGB(145,155,181), accent=Color3.fromRGB(145,112,255), accent2=Color3.fromRGB(94,78,202), stroke=Color3.fromRGB(47,55,82), good=Color3.fromRGB(93,210,157)},
    Dark = {bg=Color3.fromRGB(19,19,22), panel=Color3.fromRGB(27,27,32), panel2=Color3.fromRGB(36,36,43), sidebar=Color3.fromRGB(23,23,27), text=Color3.fromRGB(245,245,247), muted=Color3.fromRGB(160,160,169), accent=Color3.fromRGB(235,235,245), accent2=Color3.fromRGB(190,190,205), stroke=Color3.fromRGB(58,58,67), good=Color3.fromRGB(90,205,145)},
    Light = {bg=Color3.fromRGB(237,240,248), panel=Color3.fromRGB(250,251,255), panel2=Color3.fromRGB(231,235,246), sidebar=Color3.fromRGB(243,245,251), text=Color3.fromRGB(34,39,56), muted=Color3.fromRGB(108,116,139), accent=Color3.fromRGB(104,82,220), accent2=Color3.fromRGB(82,65,184), stroke=Color3.fromRGB(212,218,234), good=Color3.fromRGB(35,153,103)},
    Purple = {bg=Color3.fromRGB(22,14,35), panel=Color3.fromRGB(34,21,53), panel2=Color3.fromRGB(47,29,72), sidebar=Color3.fromRGB(28,17,45), text=Color3.fromRGB(249,239,255), muted=Color3.fromRGB(185,156,207), accent=Color3.fromRGB(193,112,255), accent2=Color3.fromRGB(142,72,209), stroke=Color3.fromRGB(74,47,104), good=Color3.fromRGB(111,220,167)},
    Ocean = {bg=Color3.fromRGB(9,24,35), panel=Color3.fromRGB(14,37,53), panel2=Color3.fromRGB(20,50,69), sidebar=Color3.fromRGB(12,31,45), text=Color3.fromRGB(229,248,255), muted=Color3.fromRGB(135,176,194), accent=Color3.fromRGB(53,190,224), accent2=Color3.fromRGB(30,141,176), stroke=Color3.fromRGB(34,76,96), good=Color3.fromRGB(100,220,174)},
    Sunset = {bg=Color3.fromRGB(35,18,23), panel=Color3.fromRGB(49,26,33), panel2=Color3.fromRGB(65,34,42), sidebar=Color3.fromRGB(41,21,28), text=Color3.fromRGB(255,240,232), muted=Color3.fromRGB(196,151,142), accent=Color3.fromRGB(255,137,97), accent2=Color3.fromRGB(210,91,81), stroke=Color3.fromRGB(96,53,57), good=Color3.fromRGB(124,218,155)},
    Rose = {bg=Color3.fromRGB(35,17,29), panel=Color3.fromRGB(51,25,43), panel2=Color3.fromRGB(67,33,56), sidebar=Color3.fromRGB(42,20,36), text=Color3.fromRGB(255,239,248), muted=Color3.fromRGB(194,150,176), accent=Color3.fromRGB(244,112,178), accent2=Color3.fromRGB(202,78,144), stroke=Color3.fromRGB(97,49,79), good=Color3.fromRGB(109,218,164)},
    Emerald = {bg=Color3.fromRGB(12,27,23), panel=Color3.fromRGB(19,41,34), panel2=Color3.fromRGB(26,55,45), sidebar=Color3.fromRGB(15,34,28), text=Color3.fromRGB(232,250,240), muted=Color3.fromRGB(143,181,160), accent=Color3.fromRGB(69,202,142), accent2=Color3.fromRGB(41,151,106), stroke=Color3.fromRGB(43,83,66), good=Color3.fromRGB(105,224,157)},
}

local selectedTheme = "Midnight"
if typeof(getgenv) == "function" then
    local ok, env = pcall(getgenv)
    if ok and env and Themes[env.BayzHubTheme] then selectedTheme = env.BayzHubTheme end
end
local C = Themes[selectedTheme]

local function create(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props or {}) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    return create("UICorner", {CornerRadius=UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, transparency)
    return create("UIStroke", {Color=color or C.stroke, Transparency=transparency or 0, Thickness=1}, parent)
end

local function tween(object, properties, duration)
    local ok, result = pcall(function()
        return TweenService:Create(object, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), properties)
    end)
    if ok and result then result:Play() end
end

local ScreenGui = create("ScreenGui", {
    Name=GUI_NAME,
    ResetOnSpawn=false,
    IgnoreGuiInset=true,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
    DisplayOrder=999,
}, guiParent)

local scale = create("UIScale", {Scale=1}, nil)
local camera = workspace.CurrentCamera
local function updateScale()
    camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local widthScale = viewport.X / 790
    local heightScale = viewport.Y / 510
    scale.Scale = math.clamp(math.min(widthScale, heightScale), 0.45, 1)
end
updateScale()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale) end

local Main = create("Frame", {
    Name="Main", Size=UDim2.fromOffset(790, 510), Position=UDim2.new(0.5,-395,0.5,-255),
    BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true,
}, ScreenGui)
scale.Parent = Main
corner(Main, 16)
stroke(Main, C.stroke, 0.12)

local Sidebar = create("Frame", {
    Name="Sidebar", Size=UDim2.new(0,178,1,0), BackgroundColor3=C.sidebar, BorderSizePixel=0,
}, Main)

local Brand = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,-24,0,62), Position=UDim2.fromOffset(12,10)}, Sidebar)
local BrandMark = create("Frame", {Size=UDim2.fromOffset(36,36), Position=UDim2.fromOffset(0,7), BackgroundColor3=C.accent, BorderSizePixel=0}, Brand)
corner(BrandMark, 11)
create("TextLabel", {BackgroundTransparency=1, Size=UDim2.fromScale(1,1), Text="B", Font=Enum.Font.GothamBlack, TextSize=22, TextColor3=Color3.new(1,1,1)}, BrandMark)
create("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(45,5), Size=UDim2.new(1,-45,0,22), Text="BAYZ HUB", Font=Enum.Font.GothamBold, TextSize=15, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=C.text}, Brand)
create("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(45,27), Size=UDim2.new(1,-45,0,18), Text="BLOX FRUITS", Font=Enum.Font.GothamMedium, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=C.muted}, Brand)

local NavHolder = create("Frame", {BackgroundTransparency=1, Position=UDim2.fromOffset(10,84), Size=UDim2.new(1,-20,1,-145)}, Sidebar)
create("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, NavHolder)
local Footer = create("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,13,1,-48), Size=UDim2.new(1,-24,0,34), Text="BAYZ HUB  •  v1.0.0\nInformational build", Font=Enum.Font.Gotham, TextSize=9, TextColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Center}, Sidebar)

local Content = create("Frame", {Name="Content", Position=UDim2.fromOffset(178,0), Size=UDim2.new(1,-178,1,0), BackgroundColor3=C.bg, BorderSizePixel=0}, Main)
local Topbar = create("Frame", {BackgroundTransparency=1, Position=UDim2.fromOffset(22,13), Size=UDim2.new(1,-44,0,44)}, Content)
local PageTitle = create("TextLabel", {BackgroundTransparency=1, Size=UDim2.new(1,-150,1,0), Text="Dashboard", Font=Enum.Font.GothamBold, TextSize=20, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left}, Topbar)
local TopStatus = create("TextLabel", {BackgroundColor3=C.panel2, Position=UDim2.new(1,-125,0,7), Size=UDim2.fromOffset(125,28), Text="●  CLIENT READY", Font=Enum.Font.GothamBold, TextSize=9, TextColor3=C.good}, Topbar)
corner(TopStatus, 8)

local PageHost = create("Frame", {BackgroundTransparency=1, Position=UDim2.fromOffset(20,68), Size=UDim2.new(1,-40,1,-88), ClipsDescendants=true}, Content)

local pages = {}
local navButtons = {}
local activePage = nil
local function makePage(name)
    local page = create("ScrollingFrame", {
        Name=name, BackgroundTransparency=1, BorderSizePixel=0, Size=UDim2.fromScale(1,1),
        CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ScrollBarThickness=3, ScrollBarImageColor3=C.accent, Visible=false,
    }, PageHost)
    create("UIListLayout", {Padding=UDim.new(0,12), SortOrder=Enum.SortOrder.LayoutOrder}, page)
    create("UIPadding", {PaddingBottom=UDim.new(0,14), PaddingRight=UDim.new(0,5)}, page)
    pages[name] = page
    return page
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,size or 22), Text=text, Font=font or Enum.Font.Gotham, TextSize=12, TextColor3=color or C.text, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Center, TextWrapped=true}, parent)
end

local function card(parent, height)
    local f = create("Frame", {BackgroundColor3=C.panel, BorderSizePixel=0, Size=UDim2.new(1,-5,0,height or 100)}, parent)
    corner(f, 12); stroke(f, C.stroke, 0.2)
    create("UIPadding", {PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12), PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14)}, f)
    return f
end

local function sectionTitle(parent, title, subtitle)
    local f = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,-5,0,45)}, parent)
    label(f, title, 24, C.text, Enum.Font.GothamBold)
    if subtitle then
        local sub = create("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(0,25), Size=UDim2.new(1,0,0,18), Text=subtitle, Font=Enum.Font.Gotham, TextSize=10, TextColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left}, f)
    end
    return f
end

local function infoCard(parent, title, value, note)
    local f = card(parent, 86)
    label(f, title, 16, C.muted, Enum.Font.GothamMedium)
    local v = label(f, value, 29, C.text, Enum.Font.GothamBold)
    v.Position = UDim2.fromOffset(0,20); v.Size = UDim2.new(1,0,0,31)
    if note then
        local n = label(f, note, 14, C.muted)
        n.Position = UDim2.fromOffset(0,54); n.TextSize=9
    end
    return f, v
end

local function actionButton(parent, text, callback, width)
    local b = create("TextButton", {AutoButtonColor=false, BackgroundColor3=C.panel2, BorderSizePixel=0, Size=UDim2.fromOffset(width or 120,32), Text=text, Font=Enum.Font.GothamSemibold, TextSize=10, TextColor3=C.text}, parent)
    corner(b, 8); stroke(b, C.stroke, 0.3)
    b.MouseButton1Click:Connect(function() if callback then callback() end end)
    b.MouseEnter:Connect(function() tween(b,{BackgroundColor3=C.accent2},0.12) end)
    b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=C.panel2},0.12) end)
    return b
end

local function showPage(name)
    if not pages[name] then return end
    for pageName, page in pairs(pages) do page.Visible = (pageName == name) end
    for pageName, button in pairs(navButtons) do
        local active = (pageName == name)
        button.BackgroundColor3 = active and C.accent2 or C.sidebar
        button.TextColor3 = active and Color3.new(1,1,1) or C.muted
    end
    PageTitle.Text = name
    activePage = name
end

local navItems = {
    {name="Dashboard", icon="⌂"},
    {name="Player", icon="◉"},
    {name="Fruit Index", icon="✦"},
    {name="Update 31", icon="◆"},
    {name="Sea Guide", icon="⚓"},
    {name="Themes", icon="◈"},
    {name="Settings", icon="⚙"},
}
for index, item in ipairs(navItems) do
    local b = create("TextButton", {Name=item.name, LayoutOrder=index, AutoButtonColor=false, BackgroundColor3=C.sidebar, BorderSizePixel=0, Size=UDim2.new(1,0,0,37), Text="   "..item.icon.."     "..item.name, Font=Enum.Font.GothamSemibold, TextSize=11, TextColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left}, NavHolder)
    corner(b, 9)
    b.MouseButton1Click:Connect(function() showPage(item.name) end)
    navButtons[item.name] = b
end

-- Dashboard
local home = makePage("Dashboard")
sectionTitle(home, "Welcome to Bayz Hub", "A clean companion panel for your Blox Fruits session.")
local overview = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,-5,0,94)}, home)
create("UIGridLayout", {CellSize=UDim2.new(0.5,-7,0,86), CellPadding=UDim2.fromOffset(12,0), FillDirectionMaxCells=2, SortOrder=Enum.SortOrder.LayoutOrder}, overview)
local _, levelValue = infoCard(overview, "PLAYER LEVEL", "Loading...", "Read from local leaderstats")
local _, bountyValue = infoCard(overview, "BOUNTY / HONOR", "Loading...", "Read from local leaderstats")
local _, healthValue = infoCard(overview, "CHARACTER HEALTH", "Loading...", "Local character status")
local _, seaValue = infoCard(overview, "SESSION", "Connected", "This panel does not change gameplay")
local notes = card(home, 110)
label(notes, "QUICK NOTES", 16, C.text, Enum.Font.GothamBold)
local noteText = label(notes, "• Update 31 information is included in the guide pages.\n• Fruit Index focuses on the latest reworks and Dragon North Form.\n• Use Themes to change the full interface palette.", 58, C.muted)
noteText.Position = UDim2.fromOffset(0,24); noteText.TextSize=10

-- Player page (read-only)
local playerPage = makePage("Player")
sectionTitle(playerPage, "Player Overview", "Only your own locally visible character and leaderstats are displayed.")
local playerCard = card(playerPage, 142)
label(playerCard, "ACCOUNT", 16, C.muted, Enum.Font.GothamMedium)
local accountText = label(playerCard, LocalPlayer.DisplayName.."  (@"..LocalPlayer.Name..")", 24, C.text, Enum.Font.GothamBold)
accountText.Position = UDim2.fromOffset(0,20)
local userIdText = label(playerCard, "UserId: "..tostring(LocalPlayer.UserId), 16, C.muted)
userIdText.Position = UDim2.fromOffset(0,53); userIdText.TextSize=10
local charText = label(playerCard, "Character: waiting for character", 16, C.muted)
charText.Position = UDim2.fromOffset(0,76); charText.TextSize=10
local movementText = label(playerCard, "WalkSpeed: —    JumpPower: —", 16, C.muted)
movementText.Position = UDim2.fromOffset(0,99); movementText.TextSize=10
local statsCard = card(playerPage, 100)
label(statsCard, "LOCAL LEADERSTATS", 16, C.text, Enum.Font.GothamBold)
local statsText = label(statsCard, "Waiting for leaderstats...", 54, C.muted)
statsText.Position = UDim2.fromOffset(0,25); statsText.TextSize=10

-- Fruit index
local fruitPage = makePage("Fruit Index")
sectionTitle(fruitPage, "Fruit Index", "Search the Update 31 fruit changes covered in this Bayz Hub build.")
local searchBox = create("TextBox", {BackgroundColor3=C.panel2, BorderSizePixel=0, Size=UDim2.new(1,-5,0,38), PlaceholderText="Search fruit or change...", Text="", ClearTextOnFocus=false, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.text, PlaceholderColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left}, fruitPage)
corner(searchBox, 9); stroke(searchBox, C.stroke, 0.25)
create("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, searchBox)
local fruitList = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,-5,0,0), AutomaticSize=Enum.AutomaticSize.Y}, fruitPage)
local fruitLayout = create("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, fruitList)
local HubData = (typeof(getgenv) == "function" and getgenv().BayzHubData) or {}
local fruitData = HubData.Fruits or {
    {name="Venom", tag="FULL REWORK", desc="Hydra Form and Crawler Form are the headline changes in Update 31."},
    {name="Dragon (North)", tag="NEW VARIANT", desc="A Northern Dragon form was added; progression uses the new fruit-upgrade system."},
    {name="Flame", tag="VISUAL REWORK", desc="Updated ability presentation and effects."},
    {name="Ice", tag="VISUAL REWORK", desc="Updated ability presentation and effects."},
    {name="Dark", tag="VISUAL REWORK", desc="Updated ability presentation and effects."},
    {name="Light", tag="VISUAL REWORK", desc="Updated ability presentation and effects."},
}
local fruitCards = {}
local function renderFruitList(filter)
    for _, child in ipairs(fruitList:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
    local query = string.lower(filter or "")
    for _, data in ipairs(fruitData) do
        if query == "" or string.find(string.lower(data.name.." "..data.tag.." "..data.desc), query, 1, true) then
            local f = create("Frame", {BackgroundColor3=C.panel, BorderSizePixel=0, Size=UDim2.new(1,0,0,77)}, fruitList)
            corner(f, 10); stroke(f, C.stroke, 0.25)
            local nameLabel = label(f, data.name, 20, C.text, Enum.Font.GothamBold)
            nameLabel.Position=UDim2.fromOffset(12,7); nameLabel.Size=UDim2.new(0.65,0,0,22)
            local tagLabel = create("TextLabel", {BackgroundColor3=C.panel2, Position=UDim2.new(1,-132,0,9), Size=UDim2.fromOffset(120,21), Text=data.tag, Font=Enum.Font.GothamBold, TextSize=8, TextColor3=C.accent}, f)
            corner(tagLabel, 6)
            local descLabel = label(f, data.desc, 34, C.muted)
            descLabel.Position=UDim2.fromOffset(12,34); descLabel.TextSize=9
        end
    end
end
renderFruitList("")
searchBox:GetPropertyChangedSignal("Text"):Connect(function() renderFruitList(searchBox.Text) end)

-- Update 31 page
local updatePage = makePage("Update 31")
sectionTitle(updatePage, "Update 31 • Venom Rework", "Release reported: 24 December 2026  |  Snapshot requested: 25 December 2026")
local updateCard = card(updatePage, 220)
label(updateCard, "MAJOR CHANGES", 16, C.text, Enum.Font.GothamBold)
local updateText = label(updateCard,
    "• Venom received a major rework, including Hydra and Crawler forms.\n• Dragon gained the North variant.\n• Flame, Ice, Dark, and Light received ability / visual updates.\n• Fruit Shards support new fruit upgrades and forms.\n• Sea Events and Sea Lairs add new sea-based activities.\n• Relics add equipment bonuses.\n• Chef is a new subclass.\n• Winter / Christmas event returned with Candy rewards and scheduled hourly free-fruit activity.",
    176, C.muted)
updateText.Position = UDim2.fromOffset(0,28); updateText.TextSize=10
local caveat = card(updatePage, 86)
label(caveat, "VERSION NOTE", 15, C.text, Enum.Font.GothamBold)
local caveatText = label(caveat, "Public trackers recorded new Roblox publishes on 25 Dec, but those build records do not provide a complete official micro-patch changelog. This page summarizes Update 31 content, not undocumented build changes.", 48, C.muted)
caveatText.Position=UDim2.fromOffset(0,26); caveatText.TextSize=9

-- Sea Guide
local seaPage = makePage("Sea Guide")
sectionTitle(seaPage, "Sea & Systems Guide", "Quick reference for the new systems introduced in Update 31.")
local guideItems = {
    {title="Sea Events", desc="Sea-based encounters are part of the new progression loop. Check the in-game world and event indicators for live availability."},
    {title="Sea Lairs", desc="Timed PvE challenges with rooms and boss encounters. Prepare your build and coordinate with your crew."},
    {title="Fruit Shards", desc="New upgrade material associated with Sea Events; used to unlock fruit upgrades and forms."},
    {title="Relics", desc="A new equipment category with stat bonuses. Relic set combinations can provide additional bonuses."},
    {title="Chef Subclass", desc="A new subclass associated with cooking and food-related progression. Check its in-game NPC requirements."},
    {title="Winter Event", desc="Holiday content includes Candy rewards and seasonal NPC / gacha activities. Event availability can change over time."},
}
for _, item in ipairs(guideItems) do
    local f = card(seaPage, 82)
    label(f, item.title, 18, C.text, Enum.Font.GothamBold)
    local desc = label(f, item.desc, 42, C.muted)
    desc.Position=UDim2.fromOffset(0,26); desc.TextSize=9
end

-- Themes page
local themePage = makePage("Themes")
sectionTitle(themePage, "Theme Studio", "Choose one of eight complete color palettes.")
local themeGrid = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,-5,0,0), AutomaticSize=Enum.AutomaticSize.Y}, themePage)
create("UIGridLayout", {CellSize=UDim2.new(0.5,-6,0,66), CellPadding=UDim2.fromOffset(10,9), FillDirectionMaxCells=2, SortOrder=Enum.SortOrder.LayoutOrder}, themeGrid)

-- Settings page
local settingsPage = makePage("Settings")
sectionTitle(settingsPage, "Settings", "Interface preferences for this session.")
local settingsInfo = card(settingsPage, 100)
label(settingsInfo, "BAYZ HUB STATUS", 16, C.text, Enum.Font.GothamBold)
local settingsStatus = label(settingsInfo, "Read-only companion overlay • No game remotes are called.", 45, C.muted)
settingsStatus.Position=UDim2.fromOffset(0,28); settingsStatus.TextSize=10
local aboutCard = card(settingsPage, 96)
label(aboutCard, "ABOUT", 16, C.text, Enum.Font.GothamBold)
local aboutText = label(aboutCard, "Version 1.0.0\nBuilt as a local information panel. No external scripts, keys, or account credentials are requested.", 48, C.muted)
aboutText.Position=UDim2.fromOffset(0,27); aboutText.TextSize=9

local previousTheme = C
local function applyTheme(themeName)
    local nextTheme = Themes[themeName]
    if not nextTheme then return end
    local old = previousTheme
    selectedTheme = themeName
    C = nextTheme
    if typeof(getgenv) == "function" then
        pcall(function() getgenv().BayzHubTheme = themeName end)
    end
    local backgroundMap = {
        [old.bg] = C.bg, [old.panel] = C.panel, [old.panel2] = C.panel2,
        [old.sidebar] = C.sidebar, [old.accent] = C.accent, [old.accent2] = C.accent2,
    }
    local textMap = {[old.text]=C.text, [old.muted]=C.muted, [old.accent]=C.accent, [old.good]=C.good}
    for _, obj in ipairs(ScreenGui:GetDescendants()) do
        if obj:IsA("GuiObject") then
            local mappedBackground = backgroundMap[obj.BackgroundColor3]
            if mappedBackground then obj.BackgroundColor3 = mappedBackground end
        end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local mappedText = textMap[obj.TextColor3]
            if mappedText then obj.TextColor3 = mappedText end
            if obj:IsA("TextBox") and obj.PlaceholderColor3 == old.muted then obj.PlaceholderColor3 = C.muted end
        end
        if obj:IsA("UIStroke") then obj.Color = C.stroke end
    end
    for pageName, button in pairs(navButtons) do
        button.BackgroundColor3 = (pageName == activePage) and C.accent2 or C.sidebar
        button.TextColor3 = (pageName == activePage) and Color3.new(1,1,1) or C.muted
    end
    for _, page in pairs(pages) do page.ScrollBarImageColor3 = C.accent end
    TopStatus.Text = "●  CLIENT READY"
    previousTheme = C
end

for themeName, palette in pairs(Themes) do
    local b = create("TextButton", {AutoButtonColor=false, BackgroundColor3=C.panel2, BorderSizePixel=0, Text=themeName, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=C.text}, themeGrid)
    corner(b, 9); stroke(b, palette.accent, 0.35)
    local swatch = create("Frame", {BackgroundColor3=palette.accent, BorderSizePixel=0, Position=UDim2.fromOffset(10,10), Size=UDim2.fromOffset(28,28)}, b)
    corner(swatch, 8)
    b.Text = "      "..themeName
    b.MouseButton1Click:Connect(function() applyTheme(themeName) end)
end

-- Window controls
local dragBar = create("Frame", {BackgroundTransparency=1, Position=UDim2.fromOffset(178,0), Size=UDim2.new(1,-178,0,8)}, Main)
local closeButton = create("TextButton", {AutoButtonColor=false, BackgroundColor3=C.panel2, BorderSizePixel=0, Position=UDim2.new(1,-34,0,14), Size=UDim2.fromOffset(22,22), Text="×", Font=Enum.Font.GothamBold, TextSize=17, TextColor3=C.text}, Topbar)
corner(closeButton, 7)
local minimizeButton = create("TextButton", {AutoButtonColor=false, BackgroundColor3=C.panel2, BorderSizePixel=0, Position=UDim2.new(1,-62,0,14), Size=UDim2.fromOffset(22,22), Text="–", Font=Enum.Font.GothamBold, TextSize=16, TextColor3=C.text}, Topbar)
corner(minimizeButton, 7)
local minimized = false
minimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    Sidebar.Visible = not minimized
    PageHost.Visible = not minimized
    Main:TweenSize(minimized and UDim2.fromOffset(790,58) or UDim2.fromOffset(790,510), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
    minimizeButton.Text = minimized and "+" or "–"
end)
closeButton.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

local dragging, dragStart, startPosition
Topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPosition = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

-- Read-only local data refresh.
local function findStat(names)
    local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
    if not leaderstats then return nil end
    for _, name in ipairs(names) do
        local value = leaderstats:FindFirstChild(name)
        if value and (value:IsA("StringValue") or value:IsA("IntValue") or value:IsA("NumberValue")) then
            return value.Value
        end
    end
    return nil
end

local function refreshPlayerData()
    local level = findStat({"Level", "Lv", "lvl"})
    local bounty = findStat({"Bounty", "Honor", "Bounty/Honor"})
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if levelValue then levelValue.Text = level and tostring(level) or "N/A" end
    if bountyValue then bountyValue.Text = bounty and tostring(bounty) or "N/A" end
    if healthValue then
        healthValue.Text = humanoid and (math.floor(humanoid.Health).." / "..math.floor(humanoid.MaxHealth)) or "N/A"
    end
    if seaValue then seaValue.Text = "Connected" end
    if character then
        charText.Text = "Character: "..character.Name
        movementText.Text = humanoid and string.format("WalkSpeed: %.1f    JumpPower: %.1f", humanoid.WalkSpeed, humanoid.JumpPower) or "WalkSpeed: —    JumpPower: —"
    else
        charText.Text = "Character: waiting for character"
        movementText.Text = "WalkSpeed: —    JumpPower: —"
    end
    local lines = {}
    local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
    if leaderstats then
        for _, stat in ipairs(leaderstats:GetChildren()) do
            if stat:IsA("StringValue") or stat:IsA("IntValue") or stat:IsA("NumberValue") then
                table.insert(lines, stat.Name..": "..tostring(stat.Value))
            end
        end
    end
    statsText.Text = #lines > 0 and table.concat(lines, "\n") or "No readable leaderstats found. The game may load these later."
end

showPage("Dashboard")
refreshPlayerData()
task.spawn(function()
    while ScreenGui.Parent do
        refreshPlayerData()
        task.wait(1)
    end
end)

print("[Bayz Hub] Informational overlay loaded. Open the Bayz Hub GUI to navigate.")

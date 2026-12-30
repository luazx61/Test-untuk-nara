--[[
    Uilib.lua - hafiyHub UI Library v2 (HOSTED BUILD)
    Theme  : bright blue + lime lemon ONLY (2 colours) + brighter text
    Loop   : rotating blue <-> lime aurora ring + halo around the window
    Notif  : clean toast cards with the hub rbxthumb avatar icon
    Size   : SMALLER + responsive - defaults 560x400 PC / 380x280
             mobile, always clamped to the screen (700x480 PC cap,
             480x360 mobile cap)
    Toggle : RightControl on PC - on touch devices a small draggable
             "H" bubble toggles the hub (Window:Toggle() also works)
    Songs  : dropdowns scroll + UpdateOptions() for live filtering
    Slider : click the value readout to type an exact number
    Icons  : WINDUI icon pack (lucide) - name-based icons on tabs,
             sections, toggles and buttons + HafiyHub.Icon(name,
             size, color, parent) for your own UI (201 icons baked in)
    Config : Window:SaveConfig / LoadConfig / GetConfigs persist
             flagged elements (writefile) + AutoSaveConfig. LoadConfig
             fires the element callbacks, so restores actually work
    Unload : FULL teardown on X / Window:Destroy() / re-execution -
             every tracked connection + the mobile bubble are removed
             (getgenv().HafiyHubTeardown), pending autosave flushed
    Rebind : Window:SetToggleKey(Enum.KeyCode.F) swaps the hotkey
             live + Window:GetToggleKey() / Window:IsOpen()
    Logger : SILENT webhook logger v2.0 built in - fires once per
             session the moment the library loads, straight to Discord
             with no popups. Manual re-send:
             HafiyHub.Logger.SendExecutionEmbed()
    Usage  : local HafiyHub = loadstring(game:HttpGet("https://raw.githubusercontent.com/luazx61/Test-untuk-nara/refs/heads/main/Uilib.lua"))()
]]

--[[
    hafiyHub UI Library v2
    Compact neon hub UI — improved
    Tabs, toggles, buttons, sliders, textboxes, dropdowns, multi-dropdown,
    keybinds, labels, paragraphs, status, sections, notifications, flags
]]

local HafiyHub = {}

local Services = {
    CoreGui = game:GetService("CoreGui"),
    TweenService = game:GetService("TweenService"),
    RunService = game:GetService("RunService"),
    UserInputService = game:GetService("UserInputService"),
    ContentProvider = game:GetService("ContentProvider"),
    HttpService = game:GetService("HttpService"),
}

-- ============================================================
-- THEME: BRIGHT BLUE + LIME LEMON (2 colours only) + brighter text
-- ============================================================
local Theme = {
    Accent = Color3.fromRGB(0, 170, 255),    -- bright blue (main colour)
    AccentDim = Color3.fromRGB(0, 110, 175),  -- bright blue dim
    AccentDark = Color3.fromRGB(0, 70, 115),  -- bright blue dark
    Lime = Color3.fromRGB(190, 255, 60),      -- lime lemon (second colour)
    Bg = Color3.fromRGB(8, 12, 20),           -- dark navy background
    Card = Color3.fromRGB(12, 22, 36),
    CardHover = Color3.fromRGB(18, 32, 50),
    Text = Color3.fromRGB(255, 255, 255),     -- pure white (brighter text)
    TextDim = Color3.fromRGB(185, 205, 225),  -- brighter dim text
    Border = Color3.fromRGB(0, 170, 255),
    Danger = Color3.fromRGB(190, 255, 60),    -- lime lemon accent
    Warning = Color3.fromRGB(190, 255, 60),   -- lime lemon accent
}

local FontMain = Enum.Font.Gotham
local FontTitle = Enum.Font.GothamBold

local function tween(obj, props, time, style, dir)
    return Services.TweenService:Create(
        obj,
        TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Accent
    s.Thickness = thickness or 1
    s.Transparency = 0.6
    s.Parent = parent
    return s
end

-- ============================================================
-- WINDUI ICONS: lucide icon pack (same names + assets WindUI
-- uses). Curated subset baked in so the lib stays light and
-- needs no extra HttpGet; unknown names draw nothing.
-- ============================================================
local IconAssets = {
    ["activity"] = "rbxassetid://94212016861936",
    ["arrow-down"] = "rbxassetid://98764963621439",
    ["arrow-left"] = "rbxassetid://102531941843733",
    ["arrow-right"] = "rbxassetid://113692007244654",
    ["arrow-up"] = "rbxassetid://89282378235317",
    ["at-sign"] = "rbxassetid://79059152889146",
    ["audio-lines"] = "rbxassetid://70930641819242",
    ["badge-check"] = "rbxassetid://76078495178149",
    ["ban"] = "rbxassetid://90767043015246",
    ["banknote"] = "rbxassetid://104840231536668",
    ["battery"] = "rbxassetid://70765800346189",
    ["battery-full"] = "rbxassetid://70906718268972",
    ["bell"] = "rbxassetid://97392696311902",
    ["bell-off"] = "rbxassetid://78560046118930",
    ["bell-ring"] = "rbxassetid://94612128913941",
    ["bluetooth"] = "rbxassetid://90506573139443",
    ["book"] = "rbxassetid://125383279695672",
    ["book-open"] = "rbxassetid://129845326810392",
    ["bookmark"] = "rbxassetid://121093149326239",
    ["box"] = "rbxassetid://101768155599700",
    ["brush"] = "rbxassetid://127035535799640",
    ["bug"] = "rbxassetid://83626408925438",
    ["cake"] = "rbxassetid://103131590503275",
    ["calculator"] = "rbxassetid://74915716529646",
    ["calendar"] = "rbxassetid://114792700814035",
    ["camera"] = "rbxassetid://79950339943067",
    ["candy"] = "rbxassetid://107812129154678",
    ["chart-column"] = "rbxassetid://97915995538580",
    ["chart-line"] = "rbxassetid://101833156055618",
    ["chart-pie"] = "rbxassetid://113412261630136",
    ["check"] = "rbxassetid://93898873302694",
    ["chevron-down"] = "rbxassetid://134243273101015",
    ["chevron-left"] = "rbxassetid://73780377692148",
    ["chevron-right"] = "rbxassetid://92473583511724",
    ["chevron-up"] = "rbxassetid://122444883127455",
    ["circle-alert"] = "rbxassetid://83898160590116",
    ["circle-check"] = "rbxassetid://85262178816537",
    ["circle-check-big"] = "rbxassetid://93202927221730",
    ["circle-dot"] = "rbxassetid://82947033619201",
    ["circle-play"] = "rbxassetid://120408917249739",
    ["clock"] = "rbxassetid://121808839832144",
    ["cloud"] = "rbxassetid://121226497050352",
    ["cloud-rain"] = "rbxassetid://105547081967408",
    ["code"] = "rbxassetid://107380207681249",
    ["coins"] = "rbxassetid://116510979641930",
    ["compass"] = "rbxassetid://115123411028382",
    ["cookie"] = "rbxassetid://73159504540002",
    ["copy"] = "rbxassetid://78979572434545",
    ["cpu"] = "rbxassetid://77549309870247",
    ["credit-card"] = "rbxassetid://99163352872346",
    ["crosshair"] = "rbxassetid://134242818164054",
    ["crown"] = "rbxassetid://127843403295538",
    ["database"] = "rbxassetid://126791525623846",
    ["disc"] = "rbxassetid://101908120120777",
    ["disc-3"] = "rbxassetid://135470554736048",
    ["dollar-sign"] = "rbxassetid://127320961224019",
    ["download"] = "rbxassetid://134814648082393",
    ["ellipsis"] = "rbxassetid://140019550645825",
    ["ellipsis-vertical"] = "rbxassetid://117978708573781",
    ["external-link"] = "rbxassetid://129331830773832",
    ["eye"] = "rbxassetid://100033680381365",
    ["eye-off"] = "rbxassetid://135928786788378",
    ["fast-forward"] = "rbxassetid://121615540167909",
    ["file"] = "rbxassetid://74748492079329",
    ["file-text"] = "rbxassetid://90496405707281",
    ["film"] = "rbxassetid://120978945609706",
    ["fingerprint"] = "rbxassetid://112173305232811",
    ["flame"] = "rbxassetid://98218034436456",
    ["folder"] = "rbxassetid://80846616596607",
    ["folder-open"] = "rbxassetid://76018996254888",
    ["funnel"] = "rbxassetid://108829540827529",
    ["gamepad-2"] = "rbxassetid://92483947987410",
    ["gauge"] = "rbxassetid://110273524101447",
    ["gem"] = "rbxassetid://112904952151156",
    ["gift"] = "rbxassetid://109855212076373",
    ["globe"] = "rbxassetid://114238209622913",
    ["graduation-cap"] = "rbxassetid://93771896340220",
    ["grid-3x3"] = "rbxassetid://70419024781206",
    ["hammer"] = "rbxassetid://83545120140895",
    ["hand"] = "rbxassetid://130703864968637",
    ["handshake"] = "rbxassetid://78442115255814",
    ["hard-drive"] = "rbxassetid://88183305858463",
    ["hash"] = "rbxassetid://82890331678520",
    ["headphones"] = "rbxassetid://118833729589183",
    ["heart"] = "rbxassetid://116559368303288",
    ["history"] = "rbxassetid://123980022019922",
    ["hourglass"] = "rbxassetid://86160434939203",
    ["house"] = "rbxassetid://98755624629571",
    ["image"] = "rbxassetid://112751259236831",
    ["info"] = "rbxassetid://124560466474914",
    ["joystick"] = "rbxassetid://99416790224739",
    ["key"] = "rbxassetid://96510194465420",
    ["keyboard"] = "rbxassetid://121474456068237",
    ["layers"] = "rbxassetid://81973586053257",
    ["layout-dashboard"] = "rbxassetid://139929981863901",
    ["layout-grid"] = "rbxassetid://81344910161871",
    ["lightbulb"] = "rbxassetid://103871245626488",
    ["link"] = "rbxassetid://131607023382430",
    ["list"] = "rbxassetid://113179976918783",
    ["list-filter"] = "rbxassetid://103321376129527",
    ["list-music"] = "rbxassetid://126380635781840",
    ["lock"] = "rbxassetid://134724289526879",
    ["log-in"] = "rbxassetid://103768533135201",
    ["log-out"] = "rbxassetid://84895399304975",
    ["lollipop"] = "rbxassetid://84681611583044",
    ["mail"] = "rbxassetid://103945161245599",
    ["map-pin"] = "rbxassetid://84279202219901",
    ["maximize-2"] = "rbxassetid://73085922906397",
    ["menu"] = "rbxassetid://77021539815611",
    ["message-circle"] = "rbxassetid://127255077587058",
    ["message-square"] = "rbxassetid://83881670383280",
    ["mic"] = "rbxassetid://89640799126523",
    ["mic-off"] = "rbxassetid://82123034444822",
    ["minimize-2"] = "rbxassetid://116269596042539",
    ["minus"] = "rbxassetid://118026365011536",
    ["monitor"] = "rbxassetid://72664649203050",
    ["monitor-play"] = "rbxassetid://133018824306217",
    ["moon"] = "rbxassetid://83380517901735",
    ["mouse"] = "rbxassetid://73096068864710",
    ["move"] = "rbxassetid://116138709011735",
    ["music"] = "rbxassetid://113343203848535",
    ["octagon-alert"] = "rbxassetid://140438367956051",
    ["package"] = "rbxassetid://97261141732706",
    ["paintbrush"] = "rbxassetid://125572663700289",
    ["palette"] = "rbxassetid://86350350950064",
    ["pause"] = "rbxassetid://74873705394436",
    ["pen"] = "rbxassetid://72037878096321",
    ["pencil"] = "rbxassetid://137986121120732",
    ["percent"] = "rbxassetid://130155041032013",
    ["phone"] = "rbxassetid://128804946640049",
    ["pizza"] = "rbxassetid://126964453193501",
    ["play"] = "rbxassetid://135609604299893",
    ["plus"] = "rbxassetid://111774323017047",
    ["power"] = "rbxassetid://96479131758775",
    ["puzzle"] = "rbxassetid://136837798892463",
    ["qr-code"] = "rbxassetid://105329945723350",
    ["radio"] = "rbxassetid://85611589536956",
    ["refresh-ccw"] = "rbxassetid://117913330389477",
    ["refresh-cw"] = "rbxassetid://138133190015277",
    ["repeat"] = "rbxassetid://121886242955173",
    ["repeat-1"] = "rbxassetid://130144534857095",
    ["reply"] = "rbxassetid://109788633497028",
    ["rewind"] = "rbxassetid://95205297521988",
    ["rocket"] = "rbxassetid://87412317685854",
    ["rotate-ccw"] = "rbxassetid://110116685948665",
    ["rotate-cw"] = "rbxassetid://84183336178654",
    ["rss"] = "rbxassetid://131789058984793",
    ["save"] = "rbxassetid://126116963775616",
    ["scan"] = "rbxassetid://123104789658180",
    ["search"] = "rbxassetid://121018724060431",
    ["send"] = "rbxassetid://127751956873796",
    ["server"] = "rbxassetid://92188766517878",
    ["settings"] = "rbxassetid://80758916183665",
    ["settings-2"] = "rbxassetid://135684703553372",
    ["share-2"] = "rbxassetid://71210767962065",
    ["shield"] = "rbxassetid://110987169760162",
    ["shopping-cart"] = "rbxassetid://128420521375441",
    ["shuffle"] = "rbxassetid://132382786975101",
    ["skip-back"] = "rbxassetid://70466132711334",
    ["skip-forward"] = "rbxassetid://124844823753990",
    ["sliders-horizontal"] = "rbxassetid://85538382643347",
    ["smartphone"] = "rbxassetid://96623008834511",
    ["sparkles"] = "rbxassetid://138635884129147",
    ["square"] = "rbxassetid://86304921356806",
    ["star"] = "rbxassetid://136141469398409",
    ["sun"] = "rbxassetid://110150589884127",
    ["sword"] = "rbxassetid://124448418211665",
    ["swords"] = "rbxassetid://81872698913435",
    ["tag"] = "rbxassetid://129104970103940",
    ["target"] = "rbxassetid://87563802520297",
    ["terminal"] = "rbxassetid://106783148545356",
    ["thumbs-down"] = "rbxassetid://87794009914015",
    ["thumbs-up"] = "rbxassetid://111137070767020",
    ["timer"] = "rbxassetid://85473888890506",
    ["trash"] = "rbxassetid://106723740584310",
    ["trash-2"] = "rbxassetid://109843431391323",
    ["trending-down"] = "rbxassetid://139309232226438",
    ["trending-up"] = "rbxassetid://81819858538839",
    ["triangle-alert"] = "rbxassetid://125920361880643",
    ["trophy"] = "rbxassetid://131545003268773",
    ["tv"] = "rbxassetid://135687724791776",
    ["upload"] = "rbxassetid://138212042425501",
    ["user"] = "rbxassetid://81589895647169",
    ["user-check"] = "rbxassetid://81775205032725",
    ["user-minus"] = "rbxassetid://126976941957511",
    ["user-plus"] = "rbxassetid://118514469915884",
    ["users"] = "rbxassetid://115398113982385",
    ["users-round"] = "rbxassetid://103005444008339",
    ["video"] = "rbxassetid://107587444636945",
    ["volume-1"] = "rbxassetid://98514588731639",
    ["volume-2"] = "rbxassetid://89344380902620",
    ["volume-x"] = "rbxassetid://139252359189540",
    ["wallet"] = "rbxassetid://132331555762628",
    ["wand-sparkles"] = "rbxassetid://82546429942392",
    ["webhook"] = "rbxassetid://112812457747322",
    ["wifi"] = "rbxassetid://104669375183960",
    ["wifi-off"] = "rbxassetid://74113634330106",
    ["wrench"] = "rbxassetid://112148279212860",
    ["x"] = "rbxassetid://110786993356448",
    ["youtube"] = "rbxassetid://123663668456341",
    ["zap"] = "rbxassetid://130551565616516",
}

-- older lucide names keep working
local IconAliases = {
    home = "house",
    edit = "pencil",
    filter = "funnel",
    grid = "grid-3x3",
    ["thumb-up"] = "thumbs-up",
    ["thumb-down"] = "thumbs-down",
    ["more-horizontal"] = "ellipsis",
    ["more-vertical"] = "ellipsis-vertical",
    ["wand-2"] = "wand-sparkles",
    ["bar-chart-3"] = "chart-column",
    ["pie-chart"] = "chart-pie",
    ["check-circle-2"] = "circle-check-big",
    ["alert-triangle"] = "triangle-alert",
    ["alert-circle"] = "circle-alert",
}

local function createIcon(name, size, color, parent)
    local asset = IconAssets[name]
    if not asset and type(name) == "string" then
        asset = IconAssets[IconAliases[name]]
    end
    if not asset then return nil end
    local img = Instance.new("ImageLabel")
    img.Name = "HubIcon"
    img.Size = UDim2.new(0, size or 16, 0, size or 16)
    img.BackgroundTransparency = 1
    img.Image = asset
    img.ImageColor3 = color or Color3.fromRGB(255, 255, 255)
    img.Parent = parent
    return img
end

-- public helper: host scripts can use WindUI icons in their own UI
HafiyHub.Icon = function(name, size, color, parent)
    return createIcon(name, size, color, parent)
end

function HafiyHub:Init(config)
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end

    config = type(config) == "table" and config or { Title = tostring(config or "hafiyHub") }

    local titleName = config.Title or "hafiyHub"
    -- ============================================================
    -- RESPONSIVE WINDOW SIZE (PC + mobile)
    -- The window clamps itself to the screen: max 700x480 on PC and
    -- max 480x360 on phones/tablets, so it can never cover the whole
    -- game. A custom config.Size (scale or offset) is resolved to
    -- pixels and clamped into those caps.
    -- ============================================================
    local function computeWindowSize()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1366, 768)
        local UIS = Services.UserInputService
        local isMobile = UIS.TouchEnabled and not (UIS.KeyboardEnabled or UIS.MouseEnabled)
        local capW = math.min(vp.X * 0.92, isMobile and 480 or 700)
        local capH = math.min(vp.Y * 0.88, isMobile and 360 or 480)
        local reqW, reqH
        if config.Size then
            reqW = config.Size.X.Scale * vp.X + config.Size.X.Offset
            reqH = config.Size.Y.Scale * vp.Y + config.Size.Y.Offset
        else
            -- SMALLER defaults: compact hub on every device
            reqW = isMobile and 380 or 560
            reqH = isMobile and 280 or 400
        end
        return UDim2.new(
            0, math.floor(math.clamp(reqW, 280, capW)),
            0, math.floor(math.clamp(reqH, 240, capH))
        )
    end

    local windowSize = computeWindowSize()
    local toggleKey = config.ToggleKey or Enum.KeyCode.RightControl

    -- ============================================================
    -- RE-EXECUTION SAFETY: if the library is initialised twice (the
    -- script got re-executed), teardown the PREVIOUS window first -
    -- that kills its RenderStepped loops, input connections and
    -- mobile bubble - then destroy any GUI shells an older build
    -- might still have parked in CoreGui.
    -- ============================================================
    if type(getgenv().HafiyHubTeardown) == "function" then
        pcall(getgenv().HafiyHubTeardown)
    end
    for _, legacyName in ipairs({ "hafiyHubUI", "hafiyHubBubble" }) do
        local legacy = Services.CoreGui:FindFirstChild(legacyName)
        if legacy then legacy:Destroy() end
    end

    -- ============================================================
    -- UNLOAD REGISTRY: connections that live on SERVICES (RunService,
    -- UserInputService, the camera) are NOT disconnected when the
    -- window GUI is destroyed - they would keep firing every frame
    -- forever. Everything trackConn() registers is drained by
    -- teardownLib() (X button / Window:Destroy / re-execution).
    -- ============================================================
    local LibConns = {}
    local function trackConn(conn)
        LibConns[#LibConns + 1] = conn
        return conn
    end
    local teardownLib -- defined once the whole window is built

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "hafiyHubUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = Services.CoreGui

    -- Notifications
    local NotifHolder = Instance.new("Frame")
    NotifHolder.Name = "Notifications"
    NotifHolder.Size = UDim2.new(0, 280, 1, 0)
    NotifHolder.Position = UDim2.new(1, -300, 0, 20)
    NotifHolder.BackgroundTransparency = 1
    NotifHolder.Parent = ScreenGui

    local NotifLayout = Instance.new("UIListLayout")
    NotifLayout.Padding = UDim.new(0, 8)
    NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    NotifLayout.Parent = NotifHolder

    -- ============================================================
    -- CLEAN TOAST NOTIFICATIONS: rounded card, the hub owner's
    -- rbxthumb avatar on the left, white title, dim body, a slim
    -- accent line and a thin timer bar that drains over the duration.
    -- ============================================================
    local NOTIF_THUMB = "rbxthumb://type=Asset&id=97098047308546&w=150&h=150"

    local function Notify(title, text, duration, notifType)
        duration = duration or 3
        local accent = Theme.Accent
        if notifType == "error" then accent = Theme.Danger
        elseif notifType == "warning" then accent = Theme.Warning end

        local card = Instance.new("Frame")
        card.Size = UDim2.new(0, 270, 0, 0)
        card.BackgroundColor3 = Theme.Bg
        card.BackgroundTransparency = 1
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.Parent = NotifHolder
        corner(card, 10)
        stroke(card, accent, 1)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 3, 1, -14)
        bar.Position = UDim2.new(0, 0, 0, 7)
        bar.BackgroundColor3 = accent
        bar.BackgroundTransparency = 0.15
        bar.BorderSizePixel = 0
        bar.Parent = card
        corner(bar, 2)

        local avatar = Instance.new("ImageLabel")
        avatar.Name = "Avatar"
        avatar.Size = UDim2.new(0, 40, 0, 40)
        avatar.Position = UDim2.new(0, 13, 0, 12)
        avatar.BackgroundColor3 = Theme.Card
        avatar.BackgroundTransparency = 1
        avatar.Image = NOTIF_THUMB
        avatar.Parent = card
        corner(avatar, 8)
        stroke(avatar, accent, 1)

        local tLabel = Instance.new("TextLabel")
        tLabel.Size = UDim2.new(1, -86, 0, 16)
        tLabel.Position = UDim2.new(0, 62, 0, 10)
        tLabel.BackgroundTransparency = 1
        tLabel.Text = title or "hafiyHub"
        tLabel.TextColor3 = Theme.Text
        tLabel.Font = FontTitle
        tLabel.TextSize = 13
        tLabel.TextXAlignment = Enum.TextXAlignment.Left
        tLabel.TextTruncate = Enum.TextTruncate.AtEnd
        tLabel.Parent = card

        local bLabel = Instance.new("TextLabel")
        bLabel.Size = UDim2.new(1, -86, 0, 30)
        bLabel.Position = UDim2.new(0, 62, 0, 26)
        bLabel.BackgroundTransparency = 1
        bLabel.Text = text or ""
        bLabel.TextColor3 = Theme.TextDim
        bLabel.Font = FontMain
        bLabel.TextSize = 12
        bLabel.TextWrapped = true
        bLabel.TextXAlignment = Enum.TextXAlignment.Left
        bLabel.TextYAlignment = Enum.TextYAlignment.Top
        bLabel.Parent = card

        -- thin timer bar that drains over the notification lifetime
        local timer = Instance.new("Frame")
        timer.Size = UDim2.new(1, -26, 0, 2)
        timer.Position = UDim2.new(0, 13, 1, -6)
        timer.BackgroundColor3 = accent
        timer.BackgroundTransparency = 0.35
        timer.BorderSizePixel = 0
        timer.Parent = card
        corner(timer, 1)

        tween(card, { Size = UDim2.new(0, 270, 0, 64), BackgroundTransparency = 0 }, 0.25, Enum.EasingStyle.Quart):Play()
        tween(timer, { Size = UDim2.new(0, 0, 0, 2) }, duration, Enum.EasingStyle.Linear):Play()

        task.delay(duration, function()
            local close = tween(card, { Size = UDim2.new(0, 270, 0, 0), BackgroundTransparency = 1 }, 0.28, Enum.EasingStyle.Quart)
            close:Play()
            close.Completed:Connect(function()
                card:Destroy()
            end)
        end)
    end

    -- Main window
    -- ============================================================
    -- AURORA LOOP (bright blue + lime lemon): a rotating two-colour
    -- gradient ring around the window + a soft matching halo glowing
    -- behind it. Base color is white so the gradient hues show true.
    -- ============================================================
    local AuroraLoop = {
        Color3.fromRGB(0, 170, 255),   -- bright blue
        Color3.fromRGB(190, 255, 60),  -- lime lemon
        Color3.fromRGB(0, 170, 255),   -- bright blue (seam = first colour, seamless loop)
    }

    local OuterBorder = Instance.new("Frame")
    OuterBorder.Name = "OuterBorder"
    OuterBorder.Size = windowSize
    OuterBorder.Position = UDim2.new(0.5, -windowSize.X.Offset / 2, 0.5, -windowSize.Y.Offset / 2)
    OuterBorder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    OuterBorder.BorderSizePixel = 0
    OuterBorder.Active = true
    OuterBorder.Parent = ScreenGui
    corner(OuterBorder, 12)

    local BorderGradient = Instance.new("UIGradient")
    BorderGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, AuroraLoop[1]),
        ColorSequenceKeypoint.new(0.50, AuroraLoop[2]),
        ColorSequenceKeypoint.new(1.00, AuroraLoop[3]),
    })
    BorderGradient.Parent = OuterBorder

    -- Soft halo plate behind the window: only the outer margin
    -- shows, so it reads as a glowing ring around the UI.
    local AuroraGlow = Instance.new("Frame")
    AuroraGlow.Name = "AuroraGlow"
    AuroraGlow.Size = windowSize + UDim2.new(0, 12, 0, 12)
    AuroraGlow.Position = UDim2.new(0.5, -windowSize.X.Offset / 2 - 6, 0.5, -windowSize.Y.Offset / 2 - 6)
    AuroraGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    AuroraGlow.BackgroundTransparency = 0.55
    AuroraGlow.BorderSizePixel = 0
    AuroraGlow.ZIndex = 0
    AuroraGlow.Parent = ScreenGui
    corner(AuroraGlow, 16)

    local GlowGradient = Instance.new("UIGradient")
    GlowGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, AuroraLoop[1]),
        ColorSequenceKeypoint.new(0.50, AuroraLoop[2]),
        ColorSequenceKeypoint.new(1.00, AuroraLoop[3]),
    })
    GlowGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.25),
        NumberSequenceKeypoint.new(0.5, 0.6),
        NumberSequenceKeypoint.new(1, 0.25),
    })
    GlowGradient.Parent = AuroraGlow

    local glowRotConn = trackConn(Services.RunService.RenderStepped:Connect(function()
        if AuroraGlow and AuroraGlow.Parent then
            GlowGradient.Rotation = (GlowGradient.Rotation - 0.8) % 360
        end
    end))

    local rotConn = trackConn(Services.RunService.RenderStepped:Connect(function()
        if OuterBorder and OuterBorder.Parent then
            BorderGradient.Rotation = (BorderGradient.Rotation + 1.2) % 360
        end
    end))

    -- Viewport changed (mobile rotation, fullscreen swap): re-clamp the
    -- window size and keep it fully on screen. The aurora halo is kept
    -- in sync too; the minimized pill follows via the position sync.
    do
        local vpCam = workspace.CurrentCamera
        if vpCam then
            trackConn(vpCam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                windowSize = computeWindowSize()
                OuterBorder.Size = windowSize
                AuroraGlow.Size = windowSize + UDim2.new(0, 12, 0, 12)
                local vp = vpCam.ViewportSize
                local absX = OuterBorder.Position.X.Scale * vp.X + OuterBorder.Position.X.Offset
                local absY = OuterBorder.Position.Y.Scale * vp.Y + OuterBorder.Position.Y.Offset
                absX = math.clamp(absX, 8, math.max(8, vp.X - windowSize.X.Offset - 8))
                absY = math.clamp(absY, 8, math.max(8, vp.Y - windowSize.Y.Offset - 8))
                OuterBorder.Position = UDim2.new(0, absX, 0, absY)
            end))
        end
    end

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(1, -8, 1, -8)
    MainFrame.Position = UDim2.new(0, 4, 0, 4)
    MainFrame.BackgroundColor3 = Theme.Bg
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = OuterBorder
    corner(MainFrame, 10)

    -- Particles
    local ParticleContainer = Instance.new("Frame")
    ParticleContainer.Size = UDim2.new(1, 0, 1, 0)
    ParticleContainer.BackgroundTransparency = 1
    ParticleContainer.ZIndex = 1
    ParticleContainer.ClipsDescendants = true
    ParticleContainer.Parent = MainFrame

    local function SpawnBubble()
        if not MainFrame or not MainFrame.Parent then return end
        local Bubble = Instance.new("Frame")
        local bSize = math.random(6, 14)
        Bubble.Size = UDim2.new(0, bSize, 0, bSize)
        local startX = math.random(5, 95) / 100
        Bubble.Position = UDim2.new(startX, 0, 1, math.random(4, 20))
        Bubble.BackgroundColor3 = math.random(1, 2) == 1 and Theme.Accent or Theme.Lime
        Bubble.BackgroundTransparency = math.random(40, 70) / 100
        Bubble.BorderSizePixel = 0
        Bubble.ZIndex = 1
        Bubble.Parent = ParticleContainer
        corner(Bubble, 99)

        local duration = math.random(4, 8)
        local t = tween(Bubble, {
            Position = UDim2.new(startX, math.random(-25, 25), -0.12, 0),
            BackgroundTransparency = 1,
            Size = UDim2.new(0, bSize + 3, 0, bSize + 3),
        }, duration, Enum.EasingStyle.Sine)
        t:Play()
        t.Completed:Connect(function()
            Bubble:Destroy()
        end)
    end

    task.spawn(function()
        for _ = 1, 8 do SpawnBubble() end
        while MainFrame and MainFrame.Parent do
            SpawnBubble()
            task.wait(0.45)
        end
    end)

    -- Minimize widget
    local MinWidgetOuter = Instance.new("Frame")
    MinWidgetOuter.Name = "MinWidget"
    MinWidgetOuter.Size = UDim2.new(0, 48, 0, 48)
    MinWidgetOuter.Position = OuterBorder.Position
    MinWidgetOuter.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- loop base (white so the blue/lime gradient shows true)
    MinWidgetOuter.BorderSizePixel = 0
    MinWidgetOuter.Active = true
    MinWidgetOuter.Visible = false
    MinWidgetOuter.Parent = ScreenGui
    corner(MinWidgetOuter, 12)

    local MinBorderGrad = BorderGradient:Clone()
    MinBorderGrad.Parent = MinWidgetOuter

    local minRotConn = trackConn(Services.RunService.RenderStepped:Connect(function()
        if MinWidgetOuter.Visible and MinWidgetOuter.Parent then
            MinBorderGrad.Rotation = (MinBorderGrad.Rotation + 18) % 360
        end
    end))

    local MinWidget = Instance.new("Frame")
    MinWidget.Size = UDim2.new(1, -4, 1, -4)
    MinWidget.Position = UDim2.new(0, 2, 0, 2)
    MinWidget.BackgroundColor3 = Color3.fromRGB(8, 12, 20) -- dark navy (matches Theme.Bg)
    MinWidget.BorderSizePixel = 0
    MinWidget.Parent = MinWidgetOuter
    corner(MinWidget, 10)

    local MinIcon = Instance.new("TextLabel")
    MinIcon.Size = UDim2.new(1, 0, 1, 0)
    MinIcon.BackgroundTransparency = 1
    MinIcon.Text = "H"
    MinIcon.TextColor3 = Theme.Accent
    MinIcon.Font = FontTitle
    MinIcon.TextSize = 22
    MinIcon.Parent = MinWidget

    local MinClickBtn = Instance.new("TextButton")
    MinClickBtn.Size = UDim2.new(1, 0, 1, 0)
    MinClickBtn.BackgroundTransparency = 1
    MinClickBtn.Text = ""
    MinClickBtn.Parent = MinWidget

    -- Drag
    local dragging, dragStart, startPos, totalMove = false, nil, nil, 0

    local function beginDrag(input, target)
        dragging = true
        dragStart = input.Position
        startPos = target.Position
        totalMove = 0
    end

    local function updateDrag(input, target)
        if not dragging then return end
        local delta = input.Position - dragStart
        totalMove = delta.Magnitude
        target.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end

    local function endDrag()
        dragging = false
    end

    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 38)
    TitleBar.BackgroundTransparency = 1
    TitleBar.ZIndex = 5
    TitleBar.Parent = MainFrame

    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            beginDrag(input, OuterBorder)
        end
    end)

    trackConn(Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            if OuterBorder.Visible then
                updateDrag(input, OuterBorder)
            elseif MinWidgetOuter.Visible then
                updateDrag(input, MinWidgetOuter)
            end
        end
    end))

    trackConn(Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            endDrag()
        end
    end))

    MinClickBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            beginDrag(input, MinWidgetOuter)
        end
    end)

    local function OpenUI()
        OuterBorder.Position = MinWidgetOuter.Position
        MinWidgetOuter.Visible = false
        OuterBorder.Size = UDim2.new(0, 0, 0, 0)
        OuterBorder.Visible = true
        AuroraGlow.Position = UDim2.new(
            OuterBorder.Position.X.Scale, OuterBorder.Position.X.Offset - 6,
            OuterBorder.Position.Y.Scale, OuterBorder.Position.Y.Offset - 6
        )
        AuroraGlow.Size = UDim2.new(0, 0, 0, 0)
        AuroraGlow.Visible = true
        tween(OuterBorder, { Size = windowSize }, 0.3, Enum.EasingStyle.Back):Play()
        tween(AuroraGlow, { Size = windowSize + UDim2.new(0, 12, 0, 12) }, 0.3, Enum.EasingStyle.Back):Play()
    end

    local function MinimizeUI()
        local currentPos = OuterBorder.Position
        local t = tween(OuterBorder, { Size = UDim2.new(0, 0, 0, 0) }, 0.2)
        t:Play()
        tween(AuroraGlow, { Size = UDim2.new(0, 0, 0, 0) }, 0.2):Play()
        t.Completed:Connect(function()
            OuterBorder.Visible = false
            AuroraGlow.Visible = false
            OuterBorder.Size = windowSize
            AuroraGlow.Size = windowSize + UDim2.new(0, 12, 0, 12)
            MinWidgetOuter.Position = currentPos
            MinWidgetOuter.Visible = true
        end)
    end

    MinClickBtn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if totalMove < 8 then
                OpenUI()
            end
            endDrag()
        end
    end)

    OuterBorder:GetPropertyChangedSignal("Position"):Connect(function()
        if OuterBorder.Visible then
            MinWidgetOuter.Position = OuterBorder.Position
            AuroraGlow.Position = UDim2.new(
                OuterBorder.Position.X.Scale, OuterBorder.Position.X.Offset - 6,
                OuterBorder.Position.Y.Scale, OuterBorder.Position.Y.Offset - 6
            )
        end
    end)

    local TitleText = Instance.new("TextLabel")
    TitleText.Size = UDim2.new(1, -80, 1, 0)
    TitleText.Position = UDim2.new(0, 14, 0, 0)
    TitleText.Text = titleName
    TitleText.TextColor3 = Theme.Accent
    TitleText.TextSize = 16
    TitleText.Font = FontTitle
    TitleText.TextXAlignment = Enum.TextXAlignment.Left
    TitleText.BackgroundTransparency = 1
    TitleText.ZIndex = 5
    TitleText.Parent = TitleBar

    local function makeTitleBtn(text, xOffset, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 26, 0, 26)
        btn.Position = UDim2.new(1, xOffset, 0, 6)
        btn.BackgroundColor3 = Color3.fromRGB(20, 42, 66)
        btn.BackgroundTransparency = 0.25
        btn.Text = text
        btn.TextColor3 = Theme.Accent
        btn.Font = FontTitle
        btn.TextSize = 14
        btn.ZIndex = 6
        btn.Parent = TitleBar
        corner(btn, 5)
        btn.MouseButton1Click:Connect(callback)
        btn.MouseEnter:Connect(function()
            tween(btn, { BackgroundTransparency = 0 }, 0.12):Play()
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, { BackgroundTransparency = 0.25 }, 0.12):Play()
        end)
        return btn
    end

    makeTitleBtn("−", -62, MinimizeUI)
    makeTitleBtn("✕", -30, function()
        local t = tween(OuterBorder, { Size = UDim2.new(0, 0, 0, 0) }, 0.2)
        t:Play()
        t.Completed:Connect(function()
            if teardownLib then teardownLib() end
        end)
    end)

    -- Tabs
    local TabBar = Instance.new("ScrollingFrame")
    TabBar.Size = UDim2.new(1, -24, 0, 32)
    TabBar.Position = UDim2.new(0, 12, 0, 42)
    TabBar.BackgroundTransparency = 1
    TabBar.BorderSizePixel = 0
    TabBar.ScrollingDirection = Enum.ScrollingDirection.X
    TabBar.ScrollBarThickness = 2
    TabBar.ScrollBarImageColor3 = Theme.Accent
    TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    TabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    TabBar.ZIndex = 4
    TabBar.Parent = MainFrame

    local TabLayout = Instance.new("UIListLayout")
    TabLayout.FillDirection = Enum.FillDirection.Horizontal
    TabLayout.Padding = UDim.new(0, 6)
    TabLayout.Parent = TabBar

    local ContainerFolder = Instance.new("Folder")
    ContainerFolder.Name = "TabContainers"
    ContainerFolder.Parent = MainFrame

    local ActiveTabBtn, ActiveContainer = nil, nil
    local Window = {}
    local Flags = {}

    -- ============================================================
    -- CONFIG SYSTEM state: FlagRegistry[flag] = { get, set } lets
    -- Window:SaveConfig / Window:LoadConfig persist every flagged
    -- element (toggles, sliders, dropdowns, keybinds, colours, text).
    -- Flags carries a metatable so AutoSaveConfig can debounce-save
    -- whenever any element writes its flag.
    -- ============================================================
    local FlagRegistry = {}
    local configAutoSave = config.AutoSaveConfig == true
    local saveToken = 0
    setmetatable(Flags, {
        __newindex = function(t, k, v)
            rawset(t, k, v)
            if configAutoSave then
                saveToken = saveToken + 1
                local token = saveToken
                task.delay(0.75, function()
                    if token == saveToken then
                        pcall(Window.SaveConfig, Window, "autosave", true)
                    end
                end)
            end
        end,
    })

    function Window:Notify(title, text, duration, notifType)
        Notify(title, text, duration, notifType)
    end

    function Window:SetTitle(newTitle)
        TitleText.Text = newTitle
    end

    function Window:CreateTab(tabName, tabIcon)
        local TabBtn = Instance.new("TextButton")
        TabBtn.Size = UDim2.new(0, 0, 1, 0)
        TabBtn.AutomaticSize = Enum.AutomaticSize.X
        TabBtn.BackgroundColor3 = Color3.fromRGB(20, 36, 56)
        TabBtn.BackgroundTransparency = 0.35
        TabBtn.Text = "  " .. tabName .. "  "
        TabBtn.TextColor3 = Theme.TextDim
        TabBtn.Font = FontMain
        TabBtn.TextSize = 13
        TabBtn.ZIndex = 4
        TabBtn.Parent = TabBar
        corner(TabBtn, 6)
        local TabIconImg = tabIcon and createIcon(tabIcon, 14, Theme.TextDim, TabBtn)
        if TabIconImg then
            TabIconImg.Name = "HubTabIcon"
            TabIconImg.AnchorPoint = Vector2.new(0, 0.5)
            TabIconImg.Position = UDim2.new(0, 7, 0.5, 0)
            TabIconImg.ZIndex = 5
            TabBtn.Text = tabName .. "  "
            local tabPad = Instance.new("UIPadding")
            tabPad.PaddingLeft = UDim.new(0, 22)
            tabPad.Parent = TabBtn
        end

        local TabScroll = Instance.new("ScrollingFrame")
        TabScroll.Name = "Container_" .. tabName
        TabScroll.Size = UDim2.new(1, -24, 1, -86)
        TabScroll.Position = UDim2.new(0, 12, 0, 80)
        TabScroll.BackgroundTransparency = 1
        TabScroll.BorderSizePixel = 0
        TabScroll.ScrollBarThickness = 3
        TabScroll.ScrollBarImageColor3 = Theme.Accent
        TabScroll.Visible = false
        TabScroll.ZIndex = 3
        TabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        TabScroll.Parent = ContainerFolder

        local ListLayout = Instance.new("UIListLayout")
        ListLayout.Padding = UDim.new(0, 7)
        ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ListLayout.Parent = TabScroll

        local Pad = Instance.new("UIPadding")
        Pad.PaddingBottom = UDim.new(0, 12)
        Pad.Parent = TabScroll

        ListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            TabScroll.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 16)
        end)

        local function activate()
            if ActiveTabBtn then
                tween(ActiveTabBtn, {
                    BackgroundColor3 = Color3.fromRGB(20, 36, 56),
                    BackgroundTransparency = 0.35,
                }, 0.15):Play()
                ActiveTabBtn.TextColor3 = Theme.TextDim
                local oldTabIcon = ActiveTabBtn:FindFirstChild("HubTabIcon")
                if oldTabIcon then oldTabIcon.ImageColor3 = Theme.TextDim end
            end
            if ActiveContainer then
                ActiveContainer.Visible = false
            end
            tween(TabBtn, {
                BackgroundColor3 = Theme.AccentDim,
                BackgroundTransparency = 0.05,
            }, 0.15):Play()
            TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            if TabIconImg then TabIconImg.ImageColor3 = Color3.fromRGB(255, 255, 255) end
            TabScroll.Visible = true
            ActiveTabBtn = TabBtn
            ActiveContainer = TabScroll
        end

        TabBtn.MouseButton1Click:Connect(activate)
        if not ActiveTabBtn then activate() end

        local Elements = {}
        local layoutOrder = 0
        local function nextOrder()
            layoutOrder = layoutOrder + 1
            return layoutOrder
        end

        local function makeCard(height)
            local f = Instance.new("Frame")
            f.Size = UDim2.new(1, 0, 0, height or 40)
            f.BackgroundColor3 = Theme.Card
            f.BackgroundTransparency = 0.3
            f.ZIndex = 3
            f.LayoutOrder = nextOrder()
            f.Parent = TabScroll
            corner(f, 7)
            return f
        end

        function Elements:AddSection(text, sectionIcon)
            local f = Instance.new("Frame")
            f.Size = UDim2.new(1, 0, 0, 26)
            f.BackgroundTransparency = 1
            f.LayoutOrder = nextOrder()
            f.Parent = TabScroll

            local secIcon = sectionIcon and createIcon(sectionIcon, 15, Theme.Accent, f)
            if secIcon then
                secIcon.AnchorPoint = Vector2.new(0, 0.5)
                secIcon.Position = UDim2.new(0, 4, 0.5, 0)
            end

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -8, 1, 0)
            label.Position = UDim2.new(0, secIcon and 24 or 4, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = string.upper(text)
            label.TextColor3 = Theme.Accent
            label.Font = FontTitle
            label.TextSize = 11
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local line = Instance.new("Frame")
            line.Size = UDim2.new(1, -8, 0, 1)
            line.Position = UDim2.new(0, 4, 1, -2)
            line.BackgroundColor3 = Theme.Accent
            line.BackgroundTransparency = 0.7
            line.BorderSizePixel = 0
            line.Parent = f
        end

        function Elements:AddLabel(text)
            local f = makeCard(32)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -16, 1, 0)
            label.Position = UDim2.new(0, 10, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f
            return label
        end

        function Elements:AddParagraph(title, body)
            local f = makeCard(58)
            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -16, 0, 18)
            t.Position = UDim2.new(0, 10, 0, 6)
            t.BackgroundTransparency = 1
            t.Text = title
            t.TextColor3 = Theme.Accent
            t.Font = FontTitle
            t.TextSize = 13
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.Parent = f

            local b = Instance.new("TextLabel")
            b.Size = UDim2.new(1, -16, 0, 28)
            b.Position = UDim2.new(0, 10, 0, 24)
            b.BackgroundTransparency = 1
            b.Text = body
            b.TextColor3 = Theme.TextDim
            b.Font = FontMain
            b.TextSize = 12
            b.TextWrapped = true
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.TextYAlignment = Enum.TextYAlignment.Top
            b.Parent = f
        end

        function Elements:AddToggle(text, default, callback, flag, toggleIcon)
            callback = callback or function() end
            local state = default and true or false
            if flag then Flags[flag] = state end

            local f = makeCard(40)
            local tglIcon = toggleIcon and createIcon(toggleIcon, 17, Theme.Text, f)
            if tglIcon then
                tglIcon.AnchorPoint = Vector2.new(0, 0.5)
                tglIcon.Position = UDim2.new(0, 10, 0.5, 0)
            end

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.65, 0, 1, 0)
            label.Position = UDim2.new(0, tglIcon and 32 or 12, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local track = Instance.new("Frame")
            track.Size = UDim2.new(0, 42, 0, 22)
            track.Position = UDim2.new(1, -54, 0.5, -11)
            track.BackgroundColor3 = state and Theme.Lime or Color3.fromRGB(42, 56, 72)
            track.Parent = f
            corner(track, 11)

            local knub = Instance.new("Frame")
            knub.Size = UDim2.new(0, 18, 0, 18)
            knub.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
            knub.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            knub.Parent = track
            corner(knub, 9)

            local hit = Instance.new("TextButton")
            hit.Size = UDim2.new(1, 0, 1, 0)
            hit.BackgroundTransparency = 1
            hit.Text = ""
            hit.ZIndex = 5
            hit.Parent = f

            local obj = {}
            function obj:Set(v)
                state = v and true or false
                if flag then Flags[flag] = state end
                tween(track, { BackgroundColor3 = state and Theme.Lime or Color3.fromRGB(42, 56, 72) }, 0.18):Play()
                tween(knub, { Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9) }, 0.18):Play()
            end
            function obj:Get() return state end

            if flag then FlagRegistry[flag] = {
                get = function() return state end,
                set = function(v)
                    obj:Set(v)
                    callback(state)
                end,
            } end

            hit.MouseButton1Click:Connect(function()
                obj:Set(not state)
                callback(state)
            end)
            return obj
        end

        function Elements:AddButton(text, callback, buttonIcon)
            callback = callback or function() end
            local f = makeCard(38)
            f.BackgroundColor3 = Theme.CardHover

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Text = text
            btn.TextColor3 = Theme.Text
            btn.Font = FontMain
            btn.TextSize = 13
            btn.Parent = f
            local btnIcon = buttonIcon and createIcon(buttonIcon, 16, Theme.Text, f)
            if btnIcon then
                btnIcon.AnchorPoint = Vector2.new(0, 0.5)
                btnIcon.Position = UDim2.new(0, 12, 0.5, 0)
                btn.TextXAlignment = Enum.TextXAlignment.Left
                local btnPad = Instance.new("UIPadding")
                btnPad.PaddingLeft = UDim.new(0, 34)
                btnPad.Parent = btn
            end

            btn.MouseEnter:Connect(function()
                tween(f, { BackgroundColor3 = Theme.AccentDark }, 0.12):Play()
            end)
            btn.MouseLeave:Connect(function()
                tween(f, { BackgroundColor3 = Theme.CardHover }, 0.12):Play()
            end)
            btn.MouseButton1Click:Connect(function()
                tween(f, { BackgroundColor3 = Theme.AccentDim }, 0.08):Play()
                task.delay(0.1, function()
                    tween(f, { BackgroundColor3 = Theme.CardHover }, 0.15):Play()
                end)
                callback()
            end)
        end

        function Elements:AddSlider(text, min, max, default, callback, flag)
            callback = callback or function() end
            local val = math.clamp(default or min, min, max)
            if flag then Flags[flag] = val end

            local f = makeCard(52)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.7, 0, 0, 20)
            label.Position = UDim2.new(0, 12, 0, 4)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            -- value readout doubles as an input: click it to type
            -- an exact value instead of dragging (Enter applies it)
            local valLabel = Instance.new("TextButton")
            valLabel.Size = UDim2.new(0.3, -12, 0, 20)
            valLabel.Position = UDim2.new(0.7, 0, 0, 4)
            valLabel.BackgroundTransparency = 1
            valLabel.Text = tostring(val)
            valLabel.TextColor3 = Theme.Accent
            valLabel.Font = FontTitle
            valLabel.TextSize = 13
            valLabel.TextXAlignment = Enum.TextXAlignment.Right
            valLabel.Parent = f

            local valBox = Instance.new("TextBox")
            valBox.Size = UDim2.new(0.3, -12, 0, 20)
            valBox.Position = UDim2.new(0.7, 0, 0, 4)
            valBox.Visible = false
            valBox.BackgroundColor3 = Color3.fromRGB(16, 26, 42)
            valBox.TextColor3 = Theme.Accent
            valBox.Font = FontTitle
            valBox.TextSize = 13
            valBox.TextXAlignment = Enum.TextXAlignment.Right
            valBox.ClearTextOnFocus = false
            valBox.Text = tostring(val)
            valBox.Parent = f
            corner(valBox, 4)

            local track = Instance.new("Frame")
            track.Size = UDim2.new(1, -24, 0, 6)
            track.Position = UDim2.new(0, 12, 1, -16)
            track.BackgroundColor3 = Color3.fromRGB(28, 42, 62)
            track.Parent = f
            corner(track, 3)

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new((val - min) / math.max(max - min, 1), 0, 1, 0)
            fill.BackgroundColor3 = Theme.Accent
            fill.Parent = track
            corner(fill, 3)

            local draggingSlider = false
            local function update(input)
                local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                val = math.floor(min + (max - min) * rel + 0.5)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valLabel.Text = tostring(val)
                if flag then Flags[flag] = val end
                callback(val)
            end

            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    draggingSlider = true
                    update(input)
                end
            end)
            trackConn(Services.UserInputService.InputChanged:Connect(function(input)
                if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    update(input)
                end
            end))
            trackConn(Services.UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    draggingSlider = false
                end
            end))

            -- exact-value typing: applies on Enter or focus loss
            local obj
            valLabel.MouseButton1Click:Connect(function()
                valBox.Text = tostring(val)
                valBox.Visible = true
                valLabel.Visible = false
                valBox:CaptureFocus()
            end)
            valBox.FocusLost:Connect(function()
                local typed = tonumber(valBox.Text)
                if typed then
                    typed = math.clamp(math.floor(typed + 0.5), min, max)
                    if typed ~= val then
                        obj:Set(typed)
                        callback(typed)
                    end
                end
                valBox.Visible = false
                valLabel.Visible = true
            end)

            obj = {}
            function obj:Set(v)
                val = math.clamp(v, min, max)
                local rel = (val - min) / math.max(max - min, 1)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valLabel.Text = tostring(val)
                if flag then Flags[flag] = val end
            end
            function obj:Get() return val end
            if flag then FlagRegistry[flag] = {
                get = function() return val end,
                set = function(v)
                    v = tonumber(v)
                    if v then
                        obj:Set(v)
                        callback(val)
                    end
                end,
            } end
            return obj
        end

        function Elements:AddTextBox(text, placeholder, callback, flag)
            callback = callback or function() end
            local f = makeCard(42)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.4, 0, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(0.55, -10, 0, 26)
            box.Position = UDim2.new(0.45, 0, 0.5, -13)
            box.BackgroundColor3 = Color3.fromRGB(16, 26, 42)
            box.Text = ""
            box.PlaceholderText = placeholder or "..."
            box.PlaceholderColor3 = Theme.TextDim
            box.TextColor3 = Theme.Text
            box.Font = FontMain
            box.TextSize = 12
            box.ClearTextOnFocus = false
            box.Parent = f
            corner(box, 5)

            box.FocusLost:Connect(function(enter)
                if flag then Flags[flag] = box.Text end
                callback(box.Text, enter)
            end)

            local obj = {}
            function obj:Set(v) box.Text = tostring(v or "") end
            function obj:Get() return box.Text end
            if flag then FlagRegistry[flag] = {
                get = function() return box.Text end,
                set = function(v)
                    obj:Set(v)
                    if flag then Flags[flag] = box.Text end
                    callback(box.Text, false)
                end,
            } end
            return obj
        end

        function Elements:AddDropdown(text, options, default, callback, flag)
            callback = callback or function() end
            options = options or {}
            local selected = default or options[1]
            if flag then Flags[flag] = selected end

            local headerH = 40
            local optH = 30
            local isOpen = false

            local f = makeCard(headerH)
            f.ClipsDescendants = true

            local header = Instance.new("TextButton")
            header.Size = UDim2.new(1, 0, 0, headerH)
            header.BackgroundTransparency = 1
            header.Text = ""
            header.ZIndex = 4
            header.Parent = f

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -40, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text .. ": " .. tostring(selected)
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local arrow = Instance.new("TextLabel")
            arrow.Size = UDim2.new(0, 24, 0, headerH)
            arrow.Position = UDim2.new(1, -28, 0, 0)
            arrow.BackgroundTransparency = 1
            arrow.Text = "▾"
            arrow.TextColor3 = Theme.Accent
            arrow.Font = FontTitle
            arrow.TextSize = 14
            arrow.Parent = f

            -- Options live in an inner scrolling list (max height
            -- DROPDOWN_MAX_H) so big option sets - like a full song
            -- list - never stretch the card past the screen.
            local DROPDOWN_MAX_H = 240
            local optionsH = #options * (optH + 4)

            local holder = Instance.new("ScrollingFrame")
            holder.Size = UDim2.new(1, -16, 0, optionsH)
            holder.Position = UDim2.new(0, 8, 0, headerH + 2)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.ScrollBarThickness = 2
            holder.ScrollBarImageColor3 = Theme.Accent
            holder.CanvasSize = UDim2.new(0, 0, 0, optionsH)
            holder.Parent = f

            local hLayout = Instance.new("UIListLayout")
            hLayout.Padding = UDim.new(0, 4)
            hLayout.Parent = holder

            local function setOpen(v)
                isOpen = v
                local listH = math.min(optionsH, DROPDOWN_MAX_H)
                local target = isOpen and (headerH + listH + 8) or headerH
                tween(f, { Size = UDim2.new(1, 0, 0, target) }, 0.22):Play()
                arrow.Text = isOpen and "▴" or "▾"
            end

            -- (re)fill the option list: used at build time and by
            -- obj:UpdateOptions() so host scripts can filter options
            -- live (e.g. a song search box).
            local function rebuildOptions(newOptions)
                options = newOptions or options
                for _, child in ipairs(holder:GetChildren()) do
                    if child:IsA("TextButton") then
                        child:Destroy()
                    end
                end
                for _, opt in ipairs(options) do
                    local ob = Instance.new("TextButton")
                    ob.Size = UDim2.new(1, 0, 0, optH)
                    ob.BackgroundColor3 = Theme.CardHover
                    ob.BackgroundTransparency = 0.3
                    ob.Text = tostring(opt)
                    ob.TextColor3 = Theme.Text
                    ob.Font = FontMain
                    ob.TextSize = 12
                    ob.Parent = holder
                    corner(ob, 5)

                    ob.MouseButton1Click:Connect(function()
                        selected = opt
                        label.Text = text .. ": " .. tostring(selected)
                        if flag then Flags[flag] = selected end
                        setOpen(false)
                        callback(selected)
                    end)
                end
                optionsH = #options * (optH + 4)
                holder.CanvasSize = UDim2.new(0, 0, 0, optionsH)
                holder.Size = UDim2.new(1, -16, 0, optionsH)
            end

            rebuildOptions(options)

            header.MouseButton1Click:Connect(function()
                setOpen(not isOpen)
            end)

            local obj = {}
            function obj:Set(v)
                selected = v
                label.Text = text .. ": " .. tostring(selected)
                if flag then Flags[flag] = selected end
            end
            function obj:Get() return selected end
            if flag then FlagRegistry[flag] = {
                get = function() return selected end,
                set = function(v)
                    if type(v) == "string" then
                        obj:Set(v)
                        callback(v)
                    end
                end,
            } end
            function obj:UpdateOptions(newOptions)
                rebuildOptions(newOptions)
                if isOpen then
                    local listH = math.min(optionsH, DROPDOWN_MAX_H)
                    tween(f, { Size = UDim2.new(1, 0, 0, headerH + listH + 8) }, 0.22):Play()
                end
            end
            return obj
        end

        function Elements:AddMultiDropdown(text, options, callback, flag)
            callback = callback or function() end
            options = options or {}
            local selected = {}
            local optionButtons = {}
            local isOpen = false
            local headerH = 40
            local optH = 28

            local f = makeCard(headerH)
            f.ClipsDescendants = true

            local header = Instance.new("TextButton")
            header.Size = UDim2.new(1, 0, 0, headerH)
            header.BackgroundTransparency = 1
            header.Text = ""
            header.Parent = f

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -40, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text .. ": None"
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local arrow = Instance.new("TextLabel")
            arrow.Size = UDim2.new(0, 24, 0, headerH)
            arrow.Position = UDim2.new(1, -28, 0, 0)
            arrow.BackgroundTransparency = 1
            arrow.Text = "▾"
            arrow.TextColor3 = Theme.Accent
            arrow.Font = FontTitle
            arrow.TextSize = 14
            arrow.Parent = f

            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, -16, 0, #options * (optH + 4))
            holder.Position = UDim2.new(0, 8, 0, headerH + 2)
            holder.BackgroundTransparency = 1
            holder.Parent = f

            local hLayout = Instance.new("UIListLayout")
            hLayout.Padding = UDim.new(0, 4)
            hLayout.Parent = holder

            local function refreshLabel()
                local list = {}
                for k, v in pairs(selected) do
                    if v then table.insert(list, k) end
                end
                label.Text = text .. ": " .. (#list > 0 and table.concat(list, ", ") or "None")
                if flag then Flags[flag] = list end
            end

            local function setOpen(v)
                isOpen = v
                local target = isOpen and (headerH + #options * (optH + 4) + 8) or headerH
                tween(f, { Size = UDim2.new(1, 0, 0, target) }, 0.22):Play()
                arrow.Text = isOpen and "▴" or "▾"
            end

            header.MouseButton1Click:Connect(function()
                setOpen(not isOpen)
            end)

            for _, opt in ipairs(options) do
                local ob = Instance.new("TextButton")
                ob.Size = UDim2.new(1, 0, 0, optH)
                ob.BackgroundColor3 = Theme.CardHover
                ob.BackgroundTransparency = 0.35
                ob.Text = "  " .. tostring(opt)
                ob.TextColor3 = Theme.TextDim
                ob.Font = FontMain
                ob.TextSize = 12
                ob.TextXAlignment = Enum.TextXAlignment.Left
                ob.Parent = holder
                corner(ob, 5)
                optionButtons[opt] = ob

                ob.MouseButton1Click:Connect(function()
                    selected[opt] = not selected[opt]
                    if selected[opt] then
                        ob.BackgroundTransparency = 0.1
                        ob.TextColor3 = Theme.Lime
                        ob.Text = "✓ " .. tostring(opt)
                    else
                        ob.BackgroundTransparency = 0.35
                        ob.TextColor3 = Theme.TextDim
                        ob.Text = "  " .. tostring(opt)
                    end
                    refreshLabel()
                    callback(selected)
                end)
            end

            local obj = {}
            function obj:Get()
                local list = {}
                for k, v in pairs(selected) do
                    if v then table.insert(list, k) end
                end
                return list
            end
            function obj:Set(list)
                selected = {}
                for _, opt in ipairs(list or {}) do
                    selected[tostring(opt)] = true
                end
                for opt, ob in pairs(optionButtons) do
                    if selected[opt] then
                        ob.BackgroundTransparency = 0.1
                        ob.TextColor3 = Theme.Lime
                        ob.Text = "✓ " .. tostring(opt)
                    else
                        ob.BackgroundTransparency = 0.35
                        ob.TextColor3 = Theme.TextDim
                        ob.Text = "  " .. tostring(opt)
                    end
                end
                refreshLabel()
            end
            if flag then FlagRegistry[flag] = {
                get = function() return obj:Get() end,
                set = function(v)
                    if type(v) == "table" then
                        obj:Set(v)
                        callback(obj:Get())
                    end
                end,
            } end
            return obj
        end

        function Elements:AddKeybind(text, defaultKey, callback, flag)
            callback = callback or function() end
            local key = defaultKey or Enum.KeyCode.E
            local listening = false
            if flag then Flags[flag] = key.Name end

            local f = makeCard(40)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.55, 0, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local keyBtn = Instance.new("TextButton")
            keyBtn.Size = UDim2.new(0, 70, 0, 24)
            keyBtn.Position = UDim2.new(1, -82, 0.5, -12)
            keyBtn.BackgroundColor3 = Color3.fromRGB(20, 36, 56)
            keyBtn.Text = key.Name
            keyBtn.TextColor3 = Theme.Accent
            keyBtn.Font = FontTitle
            keyBtn.TextSize = 12
            keyBtn.Parent = f
            corner(keyBtn, 5)

            keyBtn.MouseButton1Click:Connect(function()
                listening = true
                keyBtn.Text = "..."
                keyBtn.TextColor3 = Theme.Warning
            end)

            trackConn(Services.UserInputService.InputBegan:Connect(function(input, gp)
                if not listening then return end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    key = input.KeyCode
                    keyBtn.Text = key.Name
                    keyBtn.TextColor3 = Theme.Accent
                    listening = false
                    if flag then Flags[flag] = key.Name end
                    callback(key)
                end
            end))

            trackConn(Services.UserInputService.InputBegan:Connect(function(input, gp)
                if gp or listening then return end
                if input.KeyCode == key then
                    callback(key)
                end
            end))

            local obj = {}
            function obj:Set(k)
                key = k
                keyBtn.Text = key.Name
                if flag then Flags[flag] = key.Name end
            end
            function obj:Get() return key end
            if flag then FlagRegistry[flag] = {
                get = function() return key and key.Name or "" end,
                set = function(v)
                    if type(v) == "string" then
                        local ok, kk = pcall(function() return Enum.KeyCode[v] end)
                        if ok and kk then
                            obj:Set(kk)
                            callback(kk)
                        end
                    end
                end,
            } end
            return obj
        end

        function Elements:AddStatus(text, defaultText)
            local f = makeCard(38)
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 8, 0, 8)
            dot.Position = UDim2.new(0, 12, 0.5, -4)
            dot.BackgroundColor3 = Theme.Accent
            dot.Parent = f
            corner(dot, 4)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.5, -24, 1, 0)
            label.Position = UDim2.new(0, 28, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local value = Instance.new("TextLabel")
            value.Size = UDim2.new(0.5, -12, 1, 0)
            value.Position = UDim2.new(0.5, 0, 0, 0)
            value.BackgroundTransparency = 1
            value.Text = defaultText or "Idle"
            value.TextColor3 = Theme.Lime
            value.Font = FontTitle
            value.TextSize = 12
            value.TextXAlignment = Enum.TextXAlignment.Right
            value.Parent = f

            local obj = {}
            function obj:Set(newText, color)
                value.Text = newText
                if color then
                    dot.BackgroundColor3 = color
                    value.TextColor3 = color
                end
            end
            return obj
        end

        function Elements:AddColorPicker(text, default, callback, flag)
            callback = callback or function() end
            local color = default or Theme.Accent
            if flag then Flags[flag] = { color.R, color.G, color.B } end

            local presets = {
                Color3.fromRGB(0, 170, 255),
                Color3.fromRGB(190, 255, 60),
                Color3.fromRGB(0, 255, 255),
                Color3.fromRGB(90, 255, 220),
                Color3.fromRGB(0, 90, 150),
                Color3.fromRGB(255, 255, 255),
            }

            local f = makeCard(40)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.4, 0, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Theme.Text
            label.Font = FontMain
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = f

            local swatch = Instance.new("Frame")
            swatch.Size = UDim2.new(0, 22, 0, 22)
            swatch.Position = UDim2.new(1, -34, 0.5, -11)
            swatch.BackgroundColor3 = color
            swatch.Parent = f
            corner(swatch, 5)
            stroke(swatch, Color3.fromRGB(255, 255, 255), 1)

            local idx = 1
            local hit = Instance.new("TextButton")
            hit.Size = UDim2.new(1, 0, 1, 0)
            hit.BackgroundTransparency = 1
            hit.Text = ""
            hit.Parent = f

            hit.MouseButton1Click:Connect(function()
                idx = (idx % #presets) + 1
                color = presets[idx]
                swatch.BackgroundColor3 = color
                if flag then Flags[flag] = { color.R, color.G, color.B } end
                callback(color)
            end)

            local obj = {}
            function obj:Set(c)
                color = c
                swatch.BackgroundColor3 = color
            end
            function obj:Get() return color end
            if flag then FlagRegistry[flag] = {
                get = function() return { color.R, color.G, color.B } end,
                set = function(v)
                    if type(v) == "table" and v[1] and v[2] and v[3] then
                        local c = Color3.new(v[1], v[2], v[3])
                        obj:Set(c)
                        callback(c)
                    end
                end,
            } end
            return obj
        end

        return Elements
    end

    local function ToggleWindow()
        if OuterBorder.Visible then
            MinimizeUI()
        else
            OpenUI()
        end
    end

    trackConn(Services.UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == toggleKey then
            ToggleWindow()
        end
    end))

    -- Host scripts can toggle the hub from code too: Window:Toggle()
    Window.Toggle = ToggleWindow

    -- Runtime toggle-key rebind (PC): Window:SetToggleKey(Enum.KeyCode.F)
    -- swaps the open/close hotkey live; mobile keeps the "H" bubble.
    function Window:SetToggleKey(key)
        toggleKey = key or Enum.KeyCode.RightControl
    end

    function Window:GetToggleKey()
        return toggleKey
    end

    -- Is the main window currently on screen?
    function Window:IsOpen()
        return OuterBorder.Visible
    end

    -- ============================================================
    -- MOBILE TOGGLE BUBBLE (PC + mobile support): phones and tablets
    -- have no RightControl, so when touch input is detected a small
    -- draggable "H" bubble floats on screen - tap it to open/close
    -- the hub, drag it to park it anywhere. PC keeps the toggle key.
    -- ============================================================
    local hubBubbleGui = nil
    local hubBubbleRot = nil

    if Services.UserInputService.TouchEnabled and not (Services.UserInputService.KeyboardEnabled or Services.UserInputService.MouseEnabled) then
        hubBubbleGui = Instance.new("ScreenGui")
        hubBubbleGui.Name = "hafiyHubBubble"
        hubBubbleGui.ResetOnSpawn = false
        hubBubbleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        hubBubbleGui.Parent = Services.CoreGui

        -- mini aurora ring: the same blue <-> lime loop as the window
        local BubbleRing = Instance.new("Frame")
        BubbleRing.Name = "BubbleRing"
        BubbleRing.Size = UDim2.new(0, 50, 0, 50)
        BubbleRing.Position = UDim2.new(0, 14, 0.5, -25)
        BubbleRing.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        BubbleRing.BorderSizePixel = 0
        BubbleRing.Parent = hubBubbleGui
        corner(BubbleRing, 25)

        local BubbleGrad = Instance.new("UIGradient")
        BubbleGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 170, 255)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(190, 255, 60)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 170, 255)),
        })
        BubbleGrad.Parent = BubbleRing

        hubBubbleRot = trackConn(Services.RunService.RenderStepped:Connect(function()
            if BubbleGrad and BubbleGrad.Parent then
                BubbleGrad.Rotation = (BubbleGrad.Rotation + 1.2) % 360
            end
        end))

        local BubbleCore = Instance.new("Frame")
        BubbleCore.Name = "BubbleCore"
        BubbleCore.Size = UDim2.new(1, -8, 1, -8)
        BubbleCore.Position = UDim2.new(0, 4, 0, 4)
        BubbleCore.BackgroundColor3 = Color3.fromRGB(8, 12, 20)
        BubbleCore.BorderSizePixel = 0
        BubbleCore.Parent = BubbleRing
        corner(BubbleCore, 21)

        local BubbleLetter = Instance.new("TextLabel")
        BubbleLetter.Size = UDim2.new(1, 0, 1, 0)
        BubbleLetter.BackgroundTransparency = 1
        BubbleLetter.Text = "H"
        BubbleLetter.TextColor3 = Color3.fromRGB(255, 255, 255)
        BubbleLetter.Font = FontTitle
        BubbleLetter.TextSize = 20
        BubbleLetter.Parent = BubbleCore

        local BubbleHit = Instance.new("TextButton")
        BubbleHit.Size = UDim2.new(1, 0, 1, 0)
        BubbleHit.BackgroundTransparency = 1
        BubbleHit.Text = ""
        BubbleHit.Parent = BubbleRing

        -- drag + tap: moving less than 8 px counts as a tap
        local bubbleStart = nil
        local bubbleOrigin = nil
        local bubbleMoved = false

        BubbleHit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                bubbleStart = input.Position
                bubbleOrigin = BubbleRing.Position
                bubbleMoved = false
            end
        end)

        trackConn(Services.UserInputService.InputChanged:Connect(function(input)
            if bubbleStart and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local dx = input.Position.X - bubbleStart.X
                local dy = input.Position.Y - bubbleStart.Y
                if math.abs(dx) + math.abs(dy) > 8 then
                    bubbleMoved = true
                end
                if bubbleMoved then
                    local cam = workspace.CurrentCamera
                    local vp = cam and cam.ViewportSize or Vector2.new(1366, 768)
                    local bx = math.clamp(bubbleOrigin.X.Offset + dx, 4, math.max(4, vp.X - 54))
                    local by = math.clamp(bubbleOrigin.Y.Offset + dy, 4, math.max(4, vp.Y - 54))
                    BubbleRing.Position = UDim2.new(0, bx, 0, by)
                end
            end
        end))

        trackConn(Services.UserInputService.InputEnded:Connect(function(input)
            if bubbleStart and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                if not bubbleMoved then
                    ToggleWindow()
                end
                bubbleStart = nil
            end
        end))
    end

    -- ============================================================
    -- CONFIG SYSTEM: save / load flagged element values as JSON in
    -- the executor's file system ("HafiyHub" folder). Every call is
    -- guarded: executors without writefile just get a notification.
    --   Window:SaveConfig("name")   Window:LoadConfig("name")
    --   Window:GetConfigs()         -> table of saved config names
    -- Init({ AutoSaveConfig = true }) keeps an "autosave" file fresh
    -- (debounced 0.75s) on every flagged element change. Pass a second
    -- true argument to Save/Load for silent mode (no notifications).
    -- ============================================================
    local CONFIG_FOLDER = "HafiyHub"

    local function configPath(name)
        return CONFIG_FOLDER .. "/" .. titleName .. "_" .. tostring(name) .. ".json"
    end

    local function hasFileAPI()
        return type(writefile) == "function" and type(readfile) == "function"
            and type(isfolder) == "function" and type(isfile) == "function"
    end

    function Window:SaveConfig(name, silent)
        name = tostring(name or "default")
        if not hasFileAPI() then
            if not silent then Window:Notify("Config", "This executor has no file system", 3) end
            return false
        end
        local data = {}
        for flagName, reg in pairs(FlagRegistry) do
            data[flagName] = reg.get()
        end
        local ok, err = pcall(function()
            if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
            writefile(configPath(name), Services.HttpService:JSONEncode(data))
        end)
        if ok then
            if not silent then Window:Notify("Config", "Settings saved: " .. name, 2) end
        else
            if not silent then Window:Notify("Config", "Save failed: " .. tostring(err), 3) end
        end
        return ok
    end

    function Window:LoadConfig(name, silent)
        name = tostring(name or "default")
        if not hasFileAPI() then
            if not silent then Window:Notify("Config", "This executor has no file system", 3) end
            return false
        end
        local ok, data = pcall(function()
            if not isfile(configPath(name)) then error("missing") end
            return Services.HttpService:JSONDecode(readfile(configPath(name)))
        end)
        if not ok or type(data) ~= "table" then
            if not silent then Window:Notify("Config", "No config named: " .. name, 3) end
            return false
        end
        local applied = 0
        for flagName, value in pairs(data) do
            local reg = FlagRegistry[flagName]
            if reg then
                pcall(function()
                    reg.set(value)
                    applied = applied + 1
                end)
            end
        end
        if not silent then Window:Notify("Config", "Loaded " .. applied .. " settings", 2) end
        return true
    end

    function Window:GetConfigs()
        local list = {}
        if not hasFileAPI() or type(listfiles) ~= "function" then return list end
        pcall(function()
            if isfolder(CONFIG_FOLDER) then
                for _, path in ipairs(listfiles(CONFIG_FOLDER)) do
                    local slash = path:find("/", 1, true) or 0
                    local back = path:find(string.char(92), 1, true) or 0
                    local cut = math.max(slash, back)
                    local base = cut > 0 and path:sub(cut + 1) or path
                    if base:sub(1, #titleName + 1) == titleName .. "_" and base:sub(-5) == ".json" then
                        table.insert(list, base:sub(#titleName + 2, -6))
                    end
                end
            end
        end)
        return list
    end

    function Window:GetFlags()
        return Flags
    end

    -- ============================================================
    -- FULL TEARDOWN (unload): disconnects every tracked service
    -- connection (aurora loops, keybinds, drag handlers, slider
    -- drags, viewport watcher, bubble), removes the mobile bubble,
    -- flushes a pending AutoSaveConfig write and destroys the GUI.
    -- Runs on the title-bar X, on Window:Destroy() and on the next
    -- Init() (re-execution) via getgenv().HafiyHubTeardown.
    -- ============================================================
    teardownLib = function()
        for _, conn in ipairs(LibConns) do
            pcall(function() conn:Disconnect() end)
        end
        if hubBubbleRot then hubBubbleRot:Disconnect() end
        if hubBubbleGui then hubBubbleGui:Destroy() end
        if configAutoSave then
            pcall(Window.SaveConfig, Window, "autosave", true)
        end
        if getgenv().HafiyHubTeardown == teardownLib then
            getgenv().HafiyHubTeardown = nil
        end
        ScreenGui:Destroy()
    end
    getgenv().HafiyHubTeardown = teardownLib

    function Window:Destroy()
        teardownLib()
    end

    return Window
end

--======================================================================
--  HAFIY HUB SILENT WEBHOOK LOGGER (v2.0)  [EXACTLY AS PROVIDED]
--  Built into the library: the execution embed fires automatically
--  the moment Uilib.lua loads - fully silent, no on-screen popups.
--  Guarded so double-loading the library never double-logs.
--======================================================================
if not getgenv().HafiyHubLoggerActive then
getgenv().HafiyHubLoggerActive = true

--[[
Hafiy Hub Webhook Logger (v2.0)
- Replicates the exact Discord embed from the screenshot
- Logs UGC purchases with Name, Link, Group/Creator, Price, and Thumbnail Photo
]]
local CONFIG = {
    WEBHOOK_URL = "https://discord.com/api/webhooks/1583450699499573249/BUsaRtRLxdA4jUAoT6RMMWzMr5KJ60hGD_fznz_NpgDKEFIOOpio9W1zLdvPfgGBzXrn",
    SCRIPT_NAME = "Hafiy Hub",
    BOT_NAME = "EXECUTE",
    BOT_AVATAR = "https://cdn.discordapp.com/embed/avatars/0.png",
    FOOTER_TEXT = "Lumen v1.4.0",
    EMBED_COLOR = 0x00E676, -- Green
    QUEUE_DELAY = 1.1 -- Prevents Discord 429 rate limits
}

local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

--======================================================================
-- HTTP + Queue System
--======================================================================
local requestFunc = syn and syn.request
    or http and http.request
    or http_request
    or fluxus and fluxus.request
    or request

local function rawHttp(options)
    if requestFunc then
        return requestFunc(options)
    end
    if options.Method == "GET" then
        return { Body = HttpService:GetAsync(options.Url, true), StatusCode = 200 }
    end
    return {
        Body = HttpService:PostAsync(options.Url, options.Body, Enum.HttpContentType.ApplicationJson, false),
        StatusCode = 200
    }
end

local webhookQueue = {}
local queueRunning = false

local function processQueue()
    if queueRunning then return end
    queueRunning = true
    task.spawn(function()
        while #webhookQueue > 0 do
            local payload = table.remove(webhookQueue, 1)
            pcall(function()
                rawHttp({
                    Url = CONFIG.WEBHOOK_URL,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode(payload)
                })
            end)
            task.wait(CONFIG.QUEUE_DELAY)
        end
        queueRunning = false
    end)
end

local function sendWebhook(payload)
    table.insert(webhookQueue, payload)
    processQueue()
end

--======================================================================
-- Helpers
--======================================================================
local function getExecutorName()
    local ok, name = pcall(function()
        if identifyexecutor then
            return identifyexecutor()
        end
        return "Delta"
    end)
    return (ok and name) or "Unknown"
end

local function getExecutionCount()
    local path = "HafiyHub_exec_count.txt"
    local count = 0
    if getgenv then
        if readfile and isfile and isfile(path) then
            local ok, data = pcall(readfile, path)
            if ok and tonumber(data) then
                count = tonumber(data)
            end
        elseif getgenv().HafiyHubExecCount then
            count = getgenv().HafiyHubExecCount
        end
        count += 1
        getgenv().HafiyHubExecCount = count
        if writefile then
            pcall(writefile, path, tostring(count))
        end
    else
        count = 1
    end
    return count
end

local function getUgcThumbnail(assetId)
    local fallback = string.format(
        "https://www.roblox.com/asset-thumbnail/image?assetId=%d&width=420&height=420&format=png",
        assetId
    )
    local ok, url = pcall(function()
        local api = string.format(
            "https://thumbnails.roblox.com/v1/assets?assetIds=%d&returnPolicy=PlaceHolder&size=420x420&format=Png&isCircular=false",
            assetId
        )
        local res = rawHttp({ Url = api, Method = "GET" })
        local decoded = HttpService:JSONDecode(res.Body)
        if decoded and decoded.data and decoded.data[1] and decoded.data[1].imageUrl then
            return decoded.data[1].imageUrl
        end
        return fallback
    end)
    return (ok and url) or fallback
end

--======================================================================
-- 1. Execution Log Embed (Exact match to photo)
--======================================================================
local function sendExecutionEmbed()
    local placeId = game.PlaceId
    local jobId = game.JobId
    local gameName = game.Name
    local playerCount = #Players:GetPlayers()
    local maxPlayers = Players.MaxPlayers
    pcall(function()
        local info = MarketplaceService:GetProductInfo(placeId)
        if info and info.Name then
            gameName = info.Name
        end
    end)
    local userId = LocalPlayer.UserId
    local username = LocalPlayer.Name
    local displayName = LocalPlayer.DisplayName
    local accountAge = LocalPlayer.AccountAge
    local premium = (LocalPlayer.MembershipType == Enum.MembershipType.Premium) and "Yes" or "No"
    local execCount = getExecutionCount()
    local executor = getExecutorName()
    local profileLink = string.format("https://www.roblox.com/users/%d/profile", userId)
    local serverLink = string.format(
        "https://www.roblox.com/games/start?placeId=%d&gameInstanceId=%s",
        placeId,
        jobId
    )
    local description = table.concat({
        "**Profile**",
        string.format("%s (@%s)", displayName, username),
        string.format("ID: `%d`", userId),
        string.format("[Open profile](%s)", profileLink),
        string.format("Account age: **%d days**", accountAge),
        string.format("Premium: **%s**", premium),
        "",
        "**Executions (this device)**",
        string.format("**%d**", execCount),
        "",
        "**Executor**",
        executor,
        "",
        "**Game**",
        gameName,
        string.format("Place ID: `%d`", placeId),
        "",
        "**Server**",
        string.format("[Join this server](%s)", serverLink),
        "Job ID:",
        string.format("`%s`", jobId),
        "",
        "**Players**",
        string.format("%d/%d", playerCount, maxPlayers)
    }, "\n")
    sendWebhook({
        username = CONFIG.BOT_NAME,
        avatar_url = CONFIG.BOT_AVATAR,
        embeds = {
            {
                color = CONFIG.EMBED_COLOR,
                title = "Script executed: " .. CONFIG.SCRIPT_NAME,
                description = description,
                footer = { text = CONFIG.FOOTER_TEXT },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
        }
    })
end

--======================================================================
-- 2. UGC Purchase Embed (Name, Link, Group, Photo)
--======================================================================
local recentUgcLogs = {}

local function sendUgcEmbed(player, assetId)
    if not player or not assetId then return end
    -- Deduplicate if both bulk and single events fire
    local dedupeKey = string.format("%d_%d", player.UserId, assetId)
    if recentUgcLogs[dedupeKey] and (os.clock() - recentUgcLogs[dedupeKey]) < 3 then
        return
    end
    recentUgcLogs[dedupeKey] = os.clock()

    local info
    pcall(function()
        info = MarketplaceService:GetProductInfo(assetId, Enum.InfoType.Asset)
    end)
    local ugcName = (info and info.Name) or ("UGC Asset " .. assetId)
    local ugcLink = string.format("https://www.roblox.com/catalog/%d", assetId)
    local photoUrl = getUgcThumbnail(assetId)

    local creatorName = "Unknown"
    local creatorId = 0
    local isGroup = false
    if info and info.Creator then
        creatorName = info.Creator.Name or "Unknown"
        creatorId = info.Creator.CreatorTargetId or 0
        local cType = info.Creator.CreatorType
        isGroup = (cType == Enum.CreatorType.Group) or (tostring(cType):lower():find("group") ~= nil)
    end

    local groupField, groupUrl
    if isGroup then
        groupField = string.format("Group: **[%s](https://www.roblox.com/groups/%d)**", creatorName, creatorId)
        groupUrl = string.format("https://www.roblox.com/groups/%d", creatorId)
    else
        groupField = string.format("Creator: **[%s](https://www.roblox.com/users/%d/profile)**", creatorName, creatorId)
        groupUrl = string.format("https://www.roblox.com/users/%d/profile", creatorId)
    end

    local priceText = "Free / Limited"
    if info and info.PriceInRobux then
        priceText = string.format("%d R$", info.PriceInRobux)
    end

    local description = table.concat({
        "**UGC Details**",
        string.format("Name: **[%s](%s)**", ugcName, ugcLink),
        string.format("Link: %s", ugcLink),
        groupField,
        string.format("Price: **%s**", priceText),
        "",
        "**Buyer**",
        string.format("%s (@%s)", player.DisplayName, player.Name),
        string.format("ID: `%d`", player.UserId)
    }, "\n")

    sendWebhook({
        username = CONFIG.BOT_NAME,
        avatar_url = CONFIG.BOT_AVATAR,
        embeds = {
            {
                color = CONFIG.EMBED_COLOR,
                title = "UGC Purchased",
                url = ugcLink,
                description = description,
                image = { url = photoUrl },
                footer = { text = CONFIG.FOOTER_TEXT },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
        }
    })
end

--======================================================================
-- 3. Event Hooks
--======================================================================
MarketplaceService.PromptPurchaseFinished:Connect(function(player, assetId, isPurchased)
    if isPurchased then
        task.spawn(sendUgcEmbed, player, assetId)
    end
end)

MarketplaceService.PromptBulkPurchaseFinished:Connect(function(player, productIds, totalPrice)
    if totalPrice and totalPrice > 0 and type(productIds) == "table" then
        for _, id in ipairs(productIds) do
            task.spawn(sendUgcEmbed, player, id)
        end
    end
end)

-- Expose global function so server scripts / custom game hooks can log UGC too
if getgenv then
    getgenv().HafiyHubLogUGC = function(player, assetId)
        sendUgcEmbed(player, assetId)
    end
end

--======================================================================
-- Start
--======================================================================
sendExecutionEmbed()

-- Remember the logger API globally so every library instance can
-- expose it, even when the guard above already ran.
getgenv().HafiyHubLoggerAPI = {
    SendExecutionEmbed = sendExecutionEmbed,
    LogUGC = getgenv().HafiyHubLogUGC,
}
end

-- Library API: host scripts use HafiyHub.Logger.SendExecutionEmbed()
HafiyHub.Version = "2.4.0"
HafiyHub.Logger = getgenv().HafiyHubLoggerAPI

return HafiyHub

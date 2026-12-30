
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local DEFAULT_ASSET_URL = "https://raw.githubusercontent.com/hielocked/bonehub/refs/heads/main/assets/"
local ASSET_DIR = "BoneHub/ui_assets"

local ICON_NAMES = {
    home = "home.png",
    combat = "combat.png",
    movement = "movement.png",
    teleport = "teleport.png",
    utils = "utils.png",
    visual = "visual.png",
    misc = "misc.png",
    tab = "tab.png",
    about = "about.png",
}

local Theme = {
    Bg = Color3.fromRGB(7, 7, 9),
    Card = Color3.fromRGB(11, 11, 15),
    Row = Color3.fromRGB(17, 17, 22),
    Red = Color3.fromRGB(232, 6, 26),
    RedBright = Color3.fromRGB(255, 20, 40),
    RedDark = Color3.fromRGB(125, 4, 16),
    Border = Color3.fromRGB(175, 8, 24),
    BorderDim = Color3.fromRGB(120, 10, 22),
    Text = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(202, 202, 210),
    TrackOff = Color3.fromRGB(7, 7, 9),
}

local function create(cls, props, parent)
    local inst = Instance.new(cls)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function corner(parent, r)
    return create("UICorner", { CornerRadius = UDim.new(0, r or 8) }, parent)
end

local function stroke(parent, color, thickness, transparency)
    return create("UIStroke", {
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function tween(obj, dur, goal)
    local t = TweenService:Create(obj, TweenInfo.new(dur or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
    t:Play()
    return t
end

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local okC, cg = pcall(function() return CoreGui end)
    if okC and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local customAssetFn = (type(getcustomasset) == "function" and getcustomasset)
    or (type(getsynasset) == "function" and getsynasset)

local hasFs = type(writefile) == "function" and type(isfile) == "function" and type(isfolder) == "function" and type(makefolder) == "function"

local function ensureDir(path)
    if not hasFs then return end
    local acc = ""
    for seg in path:gmatch("[^/]+") do
        acc = (acc == "") and seg or (acc .. "/" .. seg)
        if not isfolder(acc) then
            pcall(makefolder, acc)
        end
    end
end

local assetCache = {}
local function loadAsset(baseUrl, fileName)
    if assetCache[fileName] then return assetCache[fileName] end
    if not (customAssetFn and hasFs) then return nil end
    ensureDir(ASSET_DIR)
    local localPath = ASSET_DIR .. "/" .. fileName
    if not isfile(localPath) then
        local ok, data = pcall(game.HttpGet, game, baseUrl .. fileName)
        if ok and type(data) == "string" and #data > 64 then
            pcall(writefile, localPath, data)
        end
    end
    if isfile(localPath) then
        local okA, id = pcall(customAssetFn, localPath)
        if okA and type(id) == "string" and id ~= "" then
            assetCache[fileName] = id
            return id
        end
    end
    return nil
end

local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = target.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local delta = inp.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function resolveIcon(baseUrl, icon)
    if type(icon) ~= "string" or icon == "" then return nil, "•" end
    if icon:find("^rbxassetid://") or icon:find("^rbxthumb://") or icon:find("^rbxasset://") then
        return icon, nil
    end
    local mapped = ICON_NAMES[icon:lower()]
    if mapped then
        local id = loadAsset(baseUrl, mapped)
        if id then return id, nil end
    end
    return nil, icon
end

local function makeIcon(baseUrl, parent, icon, size, pos, color, z)
    local imgId, txtFallback = resolveIcon(baseUrl, icon)
    if imgId then
        local isAbout = type(icon) == "string" and icon:lower() == "about"
        return create("ImageLabel", {
            Size = UDim2.fromOffset(size, size),
            Position = pos,
            BackgroundTransparency = 1,
            Image = imgId,
            ImageColor3 = isAbout and Color3.new(1, 1, 1) or color,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = z,
        }, parent), true
    end
    return create("TextLabel", {
        Size = UDim2.fromOffset(size, size),
        Position = pos,
        BackgroundTransparency = 1,
        Text = tostring(txtFallback or "•"),
        TextColor3 = color,
        Font = Enum.Font.GothamBold,
        TextSize = size - 2,
        ZIndex = z,
    }, parent), false
end

local BoneUI = {}

function BoneUI:CreateWindow(opts)
    opts = opts or {}
    local baseUrl = opts.AssetBaseUrl or DEFAULT_ASSET_URL
    local guiParent = getGuiParent()
    local old = guiParent:FindFirstChild("BoneHubUI")
    if old then old:Destroy() end

    -- Preload core assets synchronously (fast, cached on disk after 1st run)
    local bgAsset = loadAsset(baseUrl, "bg.jpg")
    local logoAsset = loadAsset(baseUrl, "logo.png")
    local waveAsset = loadAsset(baseUrl, "banner_wave.png")

    local sg = create("ScreenGui", {
        Name = "BoneHubUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, guiParent)

    local winW, winH = opts.Width or 780, opts.Height or 445
    local main = create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(winW, winH),
        Position = UDim2.new(0.5, -winW / 2, 0.5, -winH / 2),
        BackgroundColor3 = Theme.Bg,
        ClipsDescendants = true,
    }, sg)
    corner(main, 14)

    if bgAsset then
        local bgImg = create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = bgAsset,
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = 0,
        }, main)
        corner(bgImg, 14)
    else
        stroke(main, Theme.RedBright, 1.8, 0)
    end

    -- Header
    local header = create("Frame", {
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, main)
    makeDraggable(header, main)

    if logoAsset then
        create("ImageLabel", {
            Size = UDim2.fromOffset(186, 36),
            Position = UDim2.fromOffset(22, 11),
            BackgroundTransparency = 1,
            Image = logoAsset,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 3,
        }, header)
    else
        local logoWrap = create("Frame", {
            Size = UDim2.new(0, 240, 1, 0),
            Position = UDim2.fromOffset(22, 0),
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, header)
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
        }, logoWrap)
        create("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 36),
            BackgroundTransparency = 1,
            Text = opts.Title or "Bone",
            TextColor3 = Theme.Text,
            Font = Enum.Font.FredokaOne,
            TextSize = 31,
            ZIndex = 3,
        }, logoWrap)
        create("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 36),
            BackgroundTransparency = 1,
            Text = opts.AccentTitle or "Hub",
            TextColor3 = Theme.RedBright,
            Font = Enum.Font.FredokaOne,
            TextSize = 31,
            ZIndex = 3,
        }, logoWrap)
    end

    local function headerBtn(txt, offsetX, cb)
        local b = create("TextButton", {
            Size = UDim2.fromOffset(28, 28),
            Position = UDim2.new(1, offsetX, 0.5, -14),
            BackgroundColor3 = Color3.fromRGB(25, 8, 11),
            Text = txt,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 16,
            AutoButtonColor = false,
            ZIndex = 4,
        }, header)
        corner(b, 8)
        stroke(b, Color3.fromRGB(130, 12, 24), 1.2, 0.1)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local minimized = false
    headerBtn("—", -74, function()
        minimized = not minimized
        tween(main, 0.16, { Size = UDim2.fromOffset(winW, minimized and 56 or winH) })
    end)
    headerBtn("×", -40, function()
        sg:Destroy()
    end)

    -- Left Sidebar
    local sidebar = create("ScrollingFrame", {
        Size = UDim2.new(0, 152, 1, -72),
        Position = UDim2.fromOffset(14, 58),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.fromScale(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, main)
    create("UIListLayout", { Padding = UDim.new(0, 4) }, sidebar)

    -- Content Container
    local pages = create("Frame", {
        Size = UDim2.new(1, -188, 1, -72),
        Position = UDim2.fromOffset(172, 58),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, main)

    local win = {
        ScreenGui = sg,
        Main = main,
        Tabs = {},
        ActiveTab = nil,
    }

    function win:AddTab(tabOpts)
        tabOpts = type(tabOpts) == "string" and { Title = tabOpts } or (tabOpts or {})
        local title = tabOpts.Title or "Tab"
        local icon = tabOpts.Icon or "•"

        local tabBtn = create("TextButton", {
            Size = UDim2.new(1, -4, 0, 34),
            BackgroundColor3 = Theme.RedBright,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 2,
        }, sidebar)
        corner(tabBtn, 8)
        local tabStroke = stroke(tabBtn, Theme.RedBright, 1.2, 1)

        local tabGrad = create("UIGradient", {
            Color = ColorSequence.new(Theme.RedBright, Theme.RedDark),
            Enabled = false,
        }, tabBtn)

        makeIcon(baseUrl, tabBtn, icon, 18, UDim2.fromOffset(12, 8), Theme.Text, 3)

        create("TextLabel", {
            Size = UDim2.new(1, -42, 1, 0),
            Position = UDim2.fromOffset(40, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.GothamSemibold,
            TextSize = 13,
            ZIndex = 3,
        }, tabBtn)

        local page = create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Visible = false,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Red,
            CanvasSize = UDim2.fromScale(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
        }, pages)
        create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, page)

        local colsWrap = create("Frame", {
            Size = UDim2.new(1, -4, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            ZIndex = 2,
        }, page)
        local leftCol = create("Frame", {
            Size = UDim2.new(0.5, -5, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 2,
        }, colsWrap)
        create("UIListLayout", { Padding = UDim.new(0, 10) }, leftCol)

        local rightCol = create("Frame", {
            Size = UDim2.new(0.5, -5, 0, 0),
            Position = UDim2.new(0.5, 5, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 2,
        }, colsWrap)
        create("UIListLayout", { Padding = UDim.new(0, 10) }, rightCol)

        local tab = { Page = page, Left = leftCol, Right = rightCol, Btn = tabBtn, Grad = tabGrad, Stroke = tabStroke }

        local function selectThis()
            for _, t in ipairs(win.Tabs) do
                t.Page.Visible = false
                t.Grad.Enabled = false
                t.Stroke.Transparency = 1
                tween(t.Btn, 0.12, { BackgroundTransparency = 1 })
            end
            page.Visible = true
            tabGrad.Enabled = true
            tabStroke.Transparency = 0.25
            tween(tabBtn, 0.12, { BackgroundTransparency = 0 })
            win.ActiveTab = tab
        end

        tabBtn.MouseButton1Click:Connect(selectThis)
        table.insert(win.Tabs, tab)
        if #win.Tabs == 1 then
            selectThis()
        end

        function tab:AddBanner(bOpts)
            bOpts = bOpts or {}
            local banner = create("Frame", {
                Size = UDim2.new(1, -4, 0, 62),
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 0.12,
                ClipsDescendants = true,
                LayoutOrder = 1,
                ZIndex = 2,
            }, page)
            corner(banner, 10)
            stroke(banner, Theme.BorderDim, 1.2, 0.15)

            if waveAsset then
                create("ImageLabel", {
                    Size = UDim2.fromOffset(170, 62),
                    Position = UDim2.new(1, -170, 0, 0),
                    BackgroundTransparency = 1,
                    Image = waveAsset,
                    ScaleType = Enum.ScaleType.Stretch,
                    ZIndex = 2,
                }, banner)
            end

            local titleRow = create("Frame", {
                Size = UDim2.new(1, -28, 0, 24),
                Position = UDim2.fromOffset(16, 10),
                BackgroundTransparency = 1,
                ZIndex = 4,
            }, banner)
            create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, titleRow)
            create("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 24),
                BackgroundTransparency = 1,
                Text = bOpts.Prefix or "Bem-vindo ao",
                TextColor3 = Theme.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 17,
                ZIndex = 4,
            }, titleRow)
            create("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 24),
                BackgroundTransparency = 1,
                Text = bOpts.Highlight or "BONE HUB!",
                TextColor3 = Theme.RedBright,
                Font = Enum.Font.FredokaOne,
                TextSize = 18,
                ZIndex = 4,
            }, titleRow)

            create("TextLabel", {
                Size = UDim2.new(1, -28, 0, 18),
                Position = UDim2.fromOffset(16, 36),
                BackgroundTransparency = 1,
                Text = bOpts.Subtitle or "Divirta-se com nossos recursos incríveis!",
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                ZIndex = 4,
            }, banner)
            return banner
        end

        function tab:AddSection(sOpts)
            sOpts = type(sOpts) == "string" and { Title = sOpts } or (sOpts or {})
            local col = (sOpts.Column == 2) and rightCol or leftCol

            local card = create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 0.12,
                ZIndex = 2,
            }, col)
            corner(card, 10)
            stroke(card, Theme.BorderDim, 1.2, 0.15)
            create("UIPadding", {
                PaddingTop = UDim.new(0, 10),
                PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
            }, card)
            create("UIListLayout", { Padding = UDim.new(0, 6) }, card)

            local head = create("Frame", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                ZIndex = 3,
            }, card)
            makeIcon(baseUrl, head, sOpts.Icon or "•", 18, UDim2.fromOffset(0, 3), Theme.RedBright, 3)
            create("TextLabel", {
                Size = UDim2.new(1, -28, 1, 0),
                Position = UDim2.fromOffset(26, 0),
                BackgroundTransparency = 1,
                Text = sOpts.Title or "Section",
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.GothamBold,
                TextSize = 15,
                ZIndex = 3,
            }, head)

            local sec = {}

            function sec:AddToggle(tOpts)
                tOpts = tOpts or {}
                local state = tOpts.Default == true
                local row = create("Frame", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = Theme.Row,
                    BackgroundTransparency = 0.4,
                    ZIndex = 3,
                }, card)
                corner(row, 6)

                create("TextLabel", {
                    Size = UDim2.new(1, -66, 1, 0),
                    Position = UDim2.fromOffset(8, 0),
                    BackgroundTransparency = 1,
                    Text = tOpts.Title or "Toggle",
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    ZIndex = 4,
                }, row)

                local track = create("TextButton", {
                    Size = UDim2.fromOffset(46, 22),
                    Position = UDim2.new(1, -52, 0.5, -11),
                    BackgroundColor3 = state and Theme.Red or Theme.TrackOff,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 4,
                }, row)
                corner(track, 11)
                local tStroke = stroke(track, state and Theme.RedBright or Color3.fromRGB(165, 165, 175), 1.3, 0.1)

                local knob = create("Frame", {
                    Size = UDim2.fromOffset(18, 18),
                    Position = UDim2.new(0, state and 26 or 2, 0.5, -9),
                    BackgroundColor3 = Theme.Text,
                    ZIndex = 5,
                }, track)
                corner(knob, 9)

                local api = {}
                function api:Set(val, silent)
                    state = val == true
                    tween(track, 0.12, { BackgroundColor3 = state and Theme.Red or Theme.TrackOff })
                    tween(knob, 0.12, { Position = UDim2.new(0, state and 26 or 2, 0.5, -9) })
                    tStroke.Color = state and Theme.RedBright or Color3.fromRGB(165, 165, 175)
                    if not silent and tOpts.Callback then
                        task.spawn(tOpts.Callback, state)
                    end
                end
                function api:Get() return state end
                track.MouseButton1Click:Connect(function() api:Set(not state) end)
                return api
            end

            function sec:AddSlider(slOpts)
                slOpts = slOpts or {}
                local minV = slOpts.Min or 0
                local maxV = slOpts.Max or 100
                local step = slOpts.Step or 1
                local val = math.clamp(slOpts.Default or minV, minV, maxV)

                local wrap = create("Frame", {
                    Size = UDim2.new(1, 0, 0, 44),
                    BackgroundTransparency = 1,
                    ZIndex = 3,
                }, card)

                create("TextLabel", {
                    Size = UDim2.new(1, -68, 0, 20),
                    Position = UDim2.fromOffset(4, 0),
                    BackgroundTransparency = 1,
                    Text = slOpts.Title or "Slider",
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    ZIndex = 4,
                }, wrap)

                local valBox = create("TextLabel", {
                    Size = UDim2.fromOffset(56, 22),
                    Position = UDim2.new(1, -56, 0, 0),
                    BackgroundColor3 = Theme.Row,
                    Text = tostring(val),
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    ZIndex = 4,
                }, wrap)
                corner(valBox, 5)
                stroke(valBox, Color3.fromRGB(70, 70, 82), 1, 0.25)

                local bar = create("TextButton", {
                    Size = UDim2.new(1, -8, 0, 6),
                    Position = UDim2.fromOffset(4, 30),
                    BackgroundColor3 = Color3.fromRGB(28, 28, 34),
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 4,
                }, wrap)
                corner(bar, 3)

                local pct = (maxV > minV) and ((val - minV) / (maxV - minV)) or 0
                local fill = create("Frame", {
                    Size = UDim2.fromScale(pct, 1),
                    BackgroundColor3 = Theme.RedBright,
                    ZIndex = 5,
                }, bar)
                corner(fill, 3)

                local thumb = create("Frame", {
                    Size = UDim2.fromOffset(14, 14),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(pct, 0, 0.5, 0),
                    BackgroundColor3 = Theme.RedBright,
                    ZIndex = 6,
                }, bar)
                corner(thumb, 7)

                local api = {}
                local function apply(v, silent)
                    v = math.clamp(math.floor((v - minV) / step + 0.5) * step + minV, minV, maxV)
                    val = v
                    local p = (maxV > minV) and ((v - minV) / (maxV - minV)) or 0
                    fill.Size = UDim2.fromScale(p, 1)
                    thumb.Position = UDim2.new(p, 0, 0.5, 0)
                    valBox.Text = tostring(v)
                    if not silent and slOpts.Callback then
                        task.spawn(slOpts.Callback, v)
                    end
                end
                function api:Set(v, silent) apply(v, silent) end
                function api:Get() return val end

                local sliding = false
                local function updateFromInput(x)
                    local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
                    apply(minV + (maxV - minV) * rel)
                end
                bar.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        updateFromInput(inp.Position.X)
                    end
                end)
                UserInputService.InputChanged:Connect(function(inp)
                    if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        updateFromInput(inp.Position.X)
                    end
                end)
                UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        sliding = false
                    end
                end)
                return api
            end

            function sec:AddButton(bOpts)
                bOpts = bOpts or {}
                local solid = bOpts.Style == "Solid"
                local row = create("Frame", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = Theme.Row,
                    BackgroundTransparency = 0.4,
                    ZIndex = 3,
                }, card)
                corner(row, 6)

                create("TextLabel", {
                    Size = UDim2.new(1, -104, 1, 0),
                    Position = UDim2.fromOffset(8, 0),
                    BackgroundTransparency = 1,
                    Text = bOpts.Title or "Button",
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    ZIndex = 4,
                }, row)

                local btnW = solid and 92 or 58
                local btn = create("TextButton", {
                    Size = UDim2.fromOffset(btnW, 22),
                    Position = UDim2.new(1, -btnW - 6, 0.5, -11),
                    BackgroundColor3 = solid and Theme.RedBright or Theme.Bg,
                    Text = bOpts.ActionText or bOpts.Title or "Run",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    AutoButtonColor = false,
                    ZIndex = 4,
                }, row)
                corner(btn, 9)
                if solid then
                    create("UIGradient", { Color = ColorSequence.new(Theme.RedBright, Theme.RedDark) }, btn)
                end
                stroke(btn, Theme.RedBright, 1.4, solid and 0.2 or 0)

                btn.MouseButton1Click:Connect(function()
                    if bOpts.Callback then task.spawn(bOpts.Callback) end
                end)
                return btn
            end

            function sec:AddDropdown(dOpts)
                dOpts = dOpts or {}
                local options = dOpts.Options or {}
                local selected = dOpts.Default or options[1]
                local open = false

                local wrap = create("Frame", {
                    Size = UDim2.new(1, 0, 0, 28),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    ZIndex = 3,
                }, card)
                create("UIListLayout", { Padding = UDim.new(0, 4) }, wrap)

                local headBtn = create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundColor3 = Theme.Row,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 3,
                }, wrap)
                corner(headBtn, 6)
                stroke(headBtn, Theme.BorderDim, 1, 0.25)

                local label = create("TextLabel", {
                    Size = UDim2.new(1, -24, 1, 0),
                    Position = UDim2.fromOffset(8, 0),
                    BackgroundTransparency = 1,
                    Text = (dOpts.Title or "Select") .. ": " .. tostring(selected or "-"),
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    ZIndex = 4,
                }, headBtn)

                local listFrame = create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Theme.Bg,
                    Visible = false,
                    ZIndex = 4,
                }, wrap)
                corner(listFrame, 6)
                stroke(listFrame, Theme.BorderDim, 1, 0.25)
                create("UIListLayout", { Padding = UDim.new(0, 2) }, listFrame)
                create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, listFrame)

                local api = {}
                local function rebuild()
                    for _, c in ipairs(listFrame:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    for _, opt in ipairs(options) do
                        local item = create("TextButton", {
                            Size = UDim2.new(1, -8, 0, 22),
                            BackgroundColor3 = opt == selected and Theme.Red or Theme.Row,
                            Text = "  " .. tostring(opt),
                            TextColor3 = Theme.Text,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            Font = Enum.Font.Gotham,
                            TextSize = 12,
                            AutoButtonColor = false,
                            ZIndex = 5,
                        }, listFrame)
                        corner(item, 4)
                        item.MouseButton1Click:Connect(function()
                            selected = opt
                            label.Text = (dOpts.Title or "Select") .. ": " .. tostring(selected)
                            open = false
                            listFrame.Visible = false
                            rebuild()
                            if dOpts.Callback then task.spawn(dOpts.Callback, selected) end
                        end)
                    end
                end
                function api:SetOptions(newOpts)
                    options = newOpts or {}
                    rebuild()
                end
                function api:Set(val)
                    selected = val
                    label.Text = (dOpts.Title or "Select") .. ": " .. tostring(selected or "-")
                    rebuild()
                end
                function api:Get() return selected end

                headBtn.MouseButton1Click:Connect(function()
                    open = not open
                    listFrame.Visible = open
                end)
                rebuild()
                return api
            end

            return sec
        end

        return tab
    end

    return win
end

return BoneUI

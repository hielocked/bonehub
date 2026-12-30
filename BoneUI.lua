
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local Theme = {
    Bg = Color3.fromRGB(6, 6, 8),
    Card = Color3.fromRGB(10, 10, 13),
    Row = Color3.fromRGB(16, 16, 21),
    Red = Color3.fromRGB(228, 8, 28),
    RedBright = Color3.fromRGB(255, 20, 42),
    RedDark = Color3.fromRGB(120, 4, 16),
    Border = Color3.fromRGB(165, 8, 24),
    BorderDim = Color3.fromRGB(125, 8, 20),
    Text = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(205, 205, 212),
    TrackOff = Color3.fromRGB(12, 12, 16),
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

local function addWaveAccent(parent, z)
    local w1 = create("Frame", {
        Size = UDim2.fromOffset(220, 72),
        Position = UDim2.new(1, -165, 0, -24),
        BackgroundColor3 = Theme.RedBright,
        BackgroundTransparency = 0.25,
        Rotation = -16,
        ZIndex = z or 1,
    }, parent)
    corner(w1, 36)
    create("UIGradient", {
        Color = ColorSequence.new(Theme.RedBright, Theme.RedDark),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.45, 0.2),
            NumberSequenceKeypoint.new(1, 0),
        }),
    }, w1)

    local w2 = create("Frame", {
        Size = UDim2.fromOffset(170, 56),
        Position = UDim2.new(1, -110, 1, -28),
        BackgroundColor3 = Theme.Red,
        BackgroundTransparency = 0.35,
        Rotation = -12,
        ZIndex = z or 1,
    }, parent)
    corner(w2, 28)
    create("UIGradient", {
        Color = ColorSequence.new(Theme.Red, Theme.Bg),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.9),
            NumberSequenceKeypoint.new(1, 0.15),
        }),
    }, w2)
end

local BoneUI = {}

function BoneUI:CreateWindow(opts)
    opts = opts or {}
    local guiParent = getGuiParent()
    local old = guiParent:FindFirstChild("BoneHubUI")
    if old then old:Destroy() end

    local sg = create("ScreenGui", {
        Name = "BoneHubUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, guiParent)

    local winW, winH = opts.Width or 760, opts.Height or 440
    local main = create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(winW, winH),
        Position = UDim2.new(0.5, -winW / 2, 0.5, -winH / 2),
        BackgroundColor3 = Theme.Bg,
        ClipsDescendants = true,
    }, sg)
    corner(main, 14)
    stroke(main, Theme.RedBright, 1.8, 0)

    -- Subtle red background waves matching the header glow
    local bgGlow = create("Frame", {
        Size = UDim2.new(1, 0, 0, 95),
        BackgroundColor3 = Theme.RedDark,
        BackgroundTransparency = 0.85,
        ZIndex = 0,
    }, main)
    create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.25),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, bgGlow)
    addWaveAccent(bgGlow, 0)

    -- Top Header
    local header = create("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, main)
    makeDraggable(header, main)

    local logoWrap = create("Frame", {
        Size = UDim2.new(0, 260, 1, 0),
        Position = UDim2.fromOffset(22, 0),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, header)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7),
    }, logoWrap)

    local logo1 = create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 36),
        BackgroundTransparency = 1,
        Text = opts.Title or "Bone",
        TextColor3 = Theme.Text,
        Font = Enum.Font.FredokaOne,
        TextSize = 31,
        ZIndex = 2,
    }, logoWrap)
    stroke(logo1, Color3.new(0, 0, 0), 1.5, 0.2)

    local logo2 = create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 36),
        BackgroundTransparency = 1,
        Text = opts.AccentTitle or "Hub",
        TextColor3 = Theme.RedBright,
        Font = Enum.Font.FredokaOne,
        TextSize = 31,
        ZIndex = 2,
    }, logoWrap)
    stroke(logo2, Color3.new(0, 0, 0), 1.5, 0.2)

    local function headerBtn(txt, offsetX, cb)
        local b = create("TextButton", {
            Size = UDim2.fromOffset(28, 28),
            Position = UDim2.new(1, offsetX, 0.5, -14),
            BackgroundColor3 = Theme.Row,
            Text = txt,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 16,
            AutoButtonColor = false,
            ZIndex = 3,
        }, header)
        corner(b, 6)
        stroke(b, Color3.fromRGB(95, 95, 108), 1, 0.25)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local minimized = false
    headerBtn("—", -72, function()
        minimized = not minimized
        tween(main, 0.16, { Size = UDim2.fromOffset(winW, minimized and 52 or winH) })
    end)
    headerBtn("×", -38, function()
        sg:Destroy()
    end)

    -- Left Sidebar
    local sidebar = create("ScrollingFrame", {
        Size = UDim2.new(0, 148, 1, -64),
        Position = UDim2.fromOffset(12, 54),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.fromScale(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, main)
    create("UIListLayout", { Padding = UDim.new(0, 4) }, sidebar)

    -- Right Content Area
    local pages = create("Frame", {
        Size = UDim2.new(1, -178, 1, -64),
        Position = UDim2.fromOffset(166, 54),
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
        local iconColor = tabOpts.IconColor or Theme.Text

        local tabBtn = create("TextButton", {
            Size = UDim2.new(1, -4, 0, 32),
            BackgroundColor3 = Theme.RedBright,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 2,
        }, sidebar)
        corner(tabBtn, 7)
        local tabStroke = stroke(tabBtn, Theme.RedBright, 1, 1)

        local tabGrad = create("UIGradient", {
            Color = ColorSequence.new(Theme.RedBright, Theme.RedDark),
            Enabled = false,
        }, tabBtn)

        local iconLbl = create("TextLabel", {
            Size = UDim2.fromOffset(22, 22),
            Position = UDim2.fromOffset(10, 5),
            BackgroundTransparency = 1,
            Text = icon,
            TextColor3 = iconColor,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            ZIndex = 3,
        }, tabBtn)

        local titleLbl = create("TextLabel", {
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.fromOffset(38, 0),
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
        create("UIListLayout", { Padding = UDim.new(0, 10) }, page)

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
            tabStroke.Transparency = 0.2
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
                ClipsDescendants = true,
                LayoutOrder = 1,
                ZIndex = 2,
            }, page)
            corner(banner, 10)
            stroke(banner, Theme.BorderDim, 1.2, 0.15)
            addWaveAccent(banner, 2)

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
                TextSize = 18,
                ZIndex = 4,
            }, titleRow)
            create("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 24),
                BackgroundTransparency = 1,
                Text = bOpts.Highlight or "BONE HUB!",
                TextColor3 = Theme.RedBright,
                Font = Enum.Font.FredokaOne,
                TextSize = 19,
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
            create("TextLabel", {
                Size = UDim2.fromOffset(22, 22),
                Position = UDim2.fromOffset(0, 1),
                BackgroundTransparency = 1,
                Text = sOpts.Icon or "•",
                TextColor3 = Theme.RedBright,
                Font = Enum.Font.GothamBold,
                TextSize = 16,
                ZIndex = 3,
            }, head)
            create("TextLabel", {
                Size = UDim2.new(1, -28, 1, 0),
                Position = UDim2.fromOffset(28, 0),
                BackgroundTransparency = 1,
                Text = sOpts.Title or "Section",
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.GothamBold,
                TextSize = 16,
                ZIndex = 3,
            }, head)

            local sec = {}

            function sec:AddToggle(tOpts)
                tOpts = tOpts or {}
                local state = tOpts.Default == true
                local row = create("Frame", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = Theme.Row,
                    BackgroundTransparency = 0.45,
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
                    BackgroundColor3 = state and Theme.RedBright or Theme.TrackOff,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 4,
                }, row)
                corner(track, 11)
                local tStroke = stroke(track, state and Theme.RedBright or Color3.fromRGB(220, 220, 225), 1.2, state and 0.1 or 0.15)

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
                    tween(track, 0.12, { BackgroundColor3 = state and Theme.RedBright or Theme.TrackOff })
                    tween(knob, 0.12, { Position = UDim2.new(0, state and 26 or 2, 0.5, -9) })
                    tStroke.Color = state and Theme.RedBright or Color3.fromRGB(220, 220, 225)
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
                    BackgroundColor3 = Color3.fromRGB(48, 48, 56),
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
                    BackgroundTransparency = 0.45,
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
                corner(btn, 10)
                if solid then
                    create("UIGradient", { Color = ColorSequence.new(Theme.RedBright, Theme.RedDark) }, btn)
                end
                stroke(btn, Theme.RedBright, 1.3, solid and 0.25 or 0.05)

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

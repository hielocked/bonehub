
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local Theme = {
    Bg = Color3.fromRGB(10, 10, 13),
    Sidebar = Color3.fromRGB(13, 13, 17),
    Card = Color3.fromRGB(14, 14, 19),
    Row = Color3.fromRGB(20, 20, 26),
    Red = Color3.fromRGB(230, 12, 34),
    RedBright = Color3.fromRGB(255, 28, 52),
    RedDark = Color3.fromRGB(115, 4, 18),
    Border = Color3.fromRGB(155, 10, 26),
    Text = Color3.fromRGB(248, 248, 250),
    Muted = Color3.fromRGB(175, 175, 185),
    TrackOff = Color3.fromRGB(24, 24, 30),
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
    local t = TweenService:Create(obj, TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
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

    local winW, winH = opts.Width or 740, opts.Height or 430
    local main = create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(winW, winH),
        Position = UDim2.new(0.5, -winW / 2, 0.5, -winH / 2),
        BackgroundColor3 = Theme.Bg,
        ClipsDescendants = true,
    }, sg)
    corner(main, 12)
    stroke(main, Theme.Red, 1.5, 0)

    -- Subtle red accent glow top-right & bottom-left
    local topGlow = create("Frame", {
        Size = UDim2.fromOffset(320, 120),
        Position = UDim2.new(1, -240, 0, -40),
        BackgroundColor3 = Theme.Red,
        BackgroundTransparency = 0.82,
        Rotation = -18,
        ZIndex = 0,
    }, main)
    corner(topGlow, 60)

    -- Top Header
    local header = create("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, main)
    makeDraggable(header, main)

    local logoWrap = create("Frame", {
        Size = UDim2.new(0, 220, 1, 0),
        Position = UDim2.fromOffset(18, 0),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, header)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
    }, logoWrap)
    create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 30),
        BackgroundTransparency = 1,
        Text = opts.Title or "Bone",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBlack,
        TextSize = 24,
        ZIndex = 2,
    }, logoWrap)
    create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 30),
        BackgroundTransparency = 1,
        Text = opts.AccentTitle or "Hub",
        TextColor3 = Theme.RedBright,
        Font = Enum.Font.GothamBlack,
        TextSize = 24,
        ZIndex = 2,
    }, logoWrap)

    local function headerBtn(txt, offsetX, cb)
        local b = create("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            Position = UDim2.new(1, offsetX, 0.5, -13),
            BackgroundColor3 = Theme.Row,
            Text = txt,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            AutoButtonColor = false,
            ZIndex = 3,
        }, header)
        corner(b, 6)
        stroke(b, Color3.fromRGB(60, 60, 70), 1, 0.3)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local minimized = false
    headerBtn("-", -68, function()
        minimized = not minimized
        tween(main, 0.18, { Size = UDim2.fromOffset(winW, minimized and 46 or winH) })
    end)
    headerBtn("×", -36, function()
        sg:Destroy()
    end)

    -- Left Sidebar
    local sidebar = create("ScrollingFrame", {
        Size = UDim2.new(0, 146, 1, -56),
        Position = UDim2.fromOffset(10, 50),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.fromScale(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, main)
    create("UIListLayout", { Padding = UDim.new(0, 4) }, sidebar)

    -- Right Content Area
    local pages = create("Frame", {
        Size = UDim2.new(1, -172, 1, -58),
        Position = UDim2.fromOffset(162, 50),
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
            Size = UDim2.new(1, -4, 0, 32),
            BackgroundColor3 = Theme.Red,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 2,
        }, sidebar)
        corner(tabBtn, 7)

        local tabGrad = create("UIGradient", {
            Color = ColorSequence.new(Theme.RedBright, Theme.RedDark),
            Enabled = false,
        }, tabBtn)

        local iconLbl = create("TextLabel", {
            Size = UDim2.fromOffset(22, 22),
            Position = UDim2.fromOffset(8, 5),
            BackgroundTransparency = 1,
            Text = icon,
            TextColor3 = Theme.Muted,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            ZIndex = 3,
        }, tabBtn)

        local titleLbl = create("TextLabel", {
            Size = UDim2.new(1, -36, 1, 0),
            Position = UDim2.fromOffset(34, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Muted,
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

        local tab = { Page = page, Left = leftCol, Right = rightCol, Btn = tabBtn, Grad = tabGrad, Icon = iconLbl, Label = titleLbl }

        local function selectThis()
            for _, t in ipairs(win.Tabs) do
                t.Page.Visible = false
                t.Grad.Enabled = false
                tween(t.Btn, 0.14, { BackgroundTransparency = 1 })
                t.Icon.TextColor3 = Theme.Muted
                t.Label.TextColor3 = Theme.Muted
            end
            page.Visible = true
            tabGrad.Enabled = true
            tween(tabBtn, 0.14, { BackgroundTransparency = 0 })
            iconLbl.TextColor3 = Theme.Text
            titleLbl.TextColor3 = Theme.Text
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
            corner(banner, 9)
            stroke(banner, Theme.Border, 1, 0.25)

            local accent = create("Frame", {
                Size = UDim2.fromOffset(160, 90),
                Position = UDim2.new(1, -110, 0, -15),
                BackgroundColor3 = Theme.Red,
                BackgroundTransparency = 0.2,
                Rotation = -22,
                ZIndex = 2,
            }, banner)
            corner(accent, 45)

            local titleRow = create("Frame", {
                Size = UDim2.new(1, -24, 0, 24),
                Position = UDim2.fromOffset(14, 10),
                BackgroundTransparency = 1,
                ZIndex = 3,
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
                ZIndex = 3,
            }, titleRow)
            create("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 24),
                BackgroundTransparency = 1,
                Text = bOpts.Highlight or "BONE HUB!",
                TextColor3 = Theme.RedBright,
                Font = Enum.Font.GothamBlack,
                TextSize = 17,
                ZIndex = 3,
            }, titleRow)

            create("TextLabel", {
                Size = UDim2.new(1, -24, 0, 18),
                Position = UDim2.fromOffset(14, 36),
                BackgroundTransparency = 1,
                Text = bOpts.Subtitle or "Divirta-se com nossos recursos incríveis!",
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                ZIndex = 3,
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
            corner(card, 9)
            stroke(card, Theme.Border, 1, 0.25)
            create("UIPadding", {
                PaddingTop = UDim.new(0, 10),
                PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
            }, card)
            create("UIListLayout", { Padding = UDim.new(0, 8) }, card)

            local head = create("Frame", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                ZIndex = 3,
            }, card)
            create("TextLabel", {
                Size = UDim2.fromOffset(20, 20),
                Position = UDim2.fromOffset(0, 1),
                BackgroundTransparency = 1,
                Text = sOpts.Icon or "•",
                TextColor3 = Theme.RedBright,
                Font = Enum.Font.GothamBold,
                TextSize = 15,
                ZIndex = 3,
            }, head)
            create("TextLabel", {
                Size = UDim2.new(1, -26, 1, 0),
                Position = UDim2.fromOffset(24, 0),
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
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    ZIndex = 3,
                }, card)
                create("TextLabel", {
                    Size = UDim2.new(1, -54, 1, 0),
                    BackgroundTransparency = 1,
                    Text = tOpts.Title or "Toggle",
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    ZIndex = 3,
                }, row)

                local track = create("TextButton", {
                    Size = UDim2.fromOffset(44, 22),
                    Position = UDim2.new(1, -44, 0.5, -11),
                    BackgroundColor3 = state and Theme.Red or Theme.TrackOff,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 3,
                }, row)
                corner(track, 11)
                local tStroke = stroke(track, state and Theme.RedBright or Color3.fromRGB(70, 70, 82), 1, 0.2)

                local knob = create("Frame", {
                    Size = UDim2.fromOffset(16, 16),
                    Position = UDim2.new(0, state and 25 or 3, 0.5, -8),
                    BackgroundColor3 = Theme.Text,
                    ZIndex = 4,
                }, track)
                corner(knob, 8)

                local api = {}
                function api:Set(val, silent)
                    state = val == true
                    tween(track, 0.14, { BackgroundColor3 = state and Theme.Red or Theme.TrackOff })
                    tween(knob, 0.14, { Position = UDim2.new(0, state and 25 or 3, 0.5, -8) })
                    tStroke.Color = state and Theme.RedBright or Color3.fromRGB(70, 70, 82)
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
                    Size = UDim2.new(1, 0, 0, 38),
                    BackgroundTransparency = 1,
                    ZIndex = 3,
                }, card)

                create("TextLabel", {
                    Size = UDim2.new(1, -60, 0, 18),
                    BackgroundTransparency = 1,
                    Text = slOpts.Title or "Slider",
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    ZIndex = 3,
                }, wrap)

                local valBox = create("TextLabel", {
                    Size = UDim2.fromOffset(48, 20),
                    Position = UDim2.new(1, -48, 0, 0),
                    BackgroundColor3 = Theme.Row,
                    Text = tostring(val),
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    ZIndex = 3,
                }, wrap)
                corner(valBox, 5)
                stroke(valBox, Color3.fromRGB(60, 60, 70), 1, 0.3)

                local bar = create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 5),
                    Position = UDim2.fromOffset(0, 27),
                    BackgroundColor3 = Theme.TrackOff,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 3,
                }, wrap)
                corner(bar, 3)

                local pct = (maxV > minV) and ((val - minV) / (maxV - minV)) or 0
                local fill = create("Frame", {
                    Size = UDim2.fromScale(pct, 1),
                    BackgroundColor3 = Theme.RedBright,
                    ZIndex = 4,
                }, bar)
                corner(fill, 3)

                local thumb = create("Frame", {
                    Size = UDim2.fromOffset(12, 12),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(pct, 0, 0.5, 0),
                    BackgroundColor3 = Theme.RedBright,
                    ZIndex = 5,
                }, bar)
                corner(thumb, 6)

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
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    ZIndex = 3,
                }, card)
                create("TextLabel", {
                    Size = UDim2.new(1, -96, 1, 0),
                    BackgroundTransparency = 1,
                    Text = bOpts.Title or "Button",
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    ZIndex = 3,
                }, row)

                local btnW = solid and 88 or 56
                local btn = create("TextButton", {
                    Size = UDim2.fromOffset(btnW, 22),
                    Position = UDim2.new(1, -btnW, 0.5, -11),
                    BackgroundColor3 = solid and Theme.Red or Theme.Row,
                    Text = bOpts.ActionText or bOpts.Title or "Run",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    AutoButtonColor = false,
                    ZIndex = 3,
                }, row)
                corner(btn, 8)
                stroke(btn, Theme.RedBright, 1, solid and 0.1 or 0.2)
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
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundColor3 = Theme.Row,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 3,
                }, wrap)
                corner(headBtn, 6)
                stroke(headBtn, Theme.Border, 1, 0.35)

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
                stroke(listFrame, Theme.Border, 1, 0.35)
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

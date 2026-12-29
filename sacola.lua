-- Sacola Menu | Anime Legends
local P=game:GetService("Players")
local C=game:GetService("CollectionService")
local LP=P.LocalPlayer

-- UI
local g=Instance.new("ScreenGui",LP:WaitForChild("PlayerGui"))
g.Name="SacolaMenu"; g.ResetOnSpawn=false
local f=Instance.new("Frame",g)
f.Size=UDim2.new(0,200,0,130); f.Position=UDim2.new(0,20,0,20)
f.BackgroundColor3=Color3.fromRGB(25,25,35); f.BorderSizePixel=0
local t=Instance.new("TextLabel",f)
t.Size=UDim2.new(1,0,0,28); t.Text="Sacola Menu"
t.TextColor3=Color3.new(1,1,1); t.BackgroundColor3=Color3.fromRGB(45,45,65)
t.BorderSizePixel=0
local b=Instance.new("TextButton",f)
b.Size=UDim2.new(1,-16,0,28); b.Position=UDim2.new(0,8,0,36)
b.Text="Auto Trial: OFF"; b.BackgroundColor3=Color3.fromRGB(55,55,75)
b.TextColor3=Color3.new(1,1,1)
local s=Instance.new("TextLabel",f)
s.Size=UDim2.new(1,-16,0,40); s.Position=UDim2.new(0,8,0,70)
s.Text="Parado"; s.TextColor3=Color3.fromRGB(180,180,180)
s.BackgroundTransparency=1

local on=false
b.MouseButton1Click:Connect(function()
    on=not on
    b.Text="Auto Trial: "..(on and "ON" or "OFF")
end)

-- helpers
local function char()
    local ch=LP.Character
    return ch, ch and ch:FindFirstChild("HumanoidRootPart")
end

local function inTrial()
    if LP:GetAttribute("Trial")==true then return true end
    local w=workspace:FindFirstChild("Wolrds") or workspace:FindFirstChild("Worlds")
    local tr=w and w:FindFirstChild("Trial")
    local runs=tr and tr:FindFirstChild("Runs")
    return runs and #runs:GetChildren()>0
end

local function joinTrial()
    local sh=game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
    local mods=sh and sh:FindFirstChild("Services")
    local ts=mods and mods:FindFirstChild("TrialService")
    if ts and ts:IsA("ModuleScript") then
        local ok,svc=pcall(require,ts)
        if ok and svc then
            if svc.Join then pcall(function() svc:Join() end) return true end
            if svc.Enter then pcall(function() svc:Enter() end) return true end
        end
    end
    return false
end

-- loop
task.spawn(function()
    while true do
        task.wait(0.3)
        if on then
            local ch,root=char()
            if not ch or not root then
                s.Text="Sem personagem"
            elseif inTrial() then
                s.Text="Trial ativo | farmando"
                local alvo=nil
                for _,m in ipairs(C:GetTagged("Attackable")) do
                    if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") then
                        alvo=m
                        break
                    end
                end
                if alvo then
                    root.CFrame=alvo.HumanoidRootPart.CFrame*CFrame.new(0,3,0)
                else
                    s.Text="Trial ativo | sem inimigos"
                end
            else
                s.Text="Fora | tentando entrar..."
                joinTrial()
            end
        else
            s.Text="Parado"
        end
    end
end)

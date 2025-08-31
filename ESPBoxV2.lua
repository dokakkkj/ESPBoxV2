--// ESP Interface Simplificado
--// Autor: Sistema ESP Avançado

--// Configurações Iniciais
local Settings = {
    BoxEnabled = true,
    BoxThickness = 1.4,
    Healthbar = true,
    ShowName = true,
    ESPEnabled = true,
    HighlightESP = false
}

--// Keybinds Padrão
local Keybinds = {
    ToggleESPEnabled = Enum.KeyCode.Insert,
    ToggleBoxEnabled = Enum.KeyCode.F1,
    ToggleHealthbar = Enum.KeyCode.F2,
    ToggleShowName = Enum.KeyCode.F3,
    ToggleHighlightESP = Enum.KeyCode.F4,
    ToggleInterface = Enum.KeyCode.RightShift
}

--// Configurações do Highlight ESP
local HighlightSettings = {
    FillColor = Color3.fromRGB(175, 25, 255),
    DepthMode = "AlwaysOnTop",
    FillTransparency = 0.5,
    OutlineColor = Color3.fromRGB(255, 255, 255),
    OutlineTransparency = 0
}

--// Serviços
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:FindService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Variáveis da Interface
local ScreenGui = nil
local MainFrame = nil
local ESPObjects = {}
local InterfaceVisible = false
local WaitingForKey = false
local CurrentKeybindSetting = nil
local KeybindButtons = {}
local ToggleButtons = {} -- Nova tabela para botões toggle

--// Variáveis do Highlight ESP
local HighlightConnections = {}
local HighlightStorage = Instance.new("Folder")
HighlightStorage.Parent = CoreGui
HighlightStorage.Name = "Highlight_Storage"

--// Atualizar Botão da Interface
local function UpdateInterfaceButton(setting)
    if ToggleButtons[setting] then
        local button = ToggleButtons[setting]
        button.BackgroundColor3 = Settings[setting] and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
        button.Text = Settings[setting] and "ON" or "OFF"
    end
end

--// Criar Interface
local function CreateInterface()
    -- ScreenGui Principal
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ESPInterface"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    -- Frame Principal
    MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 400, 0, 300)
    MainFrame.Position = UDim2.new(0.5, -200, 0.5, -150)
    MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = false
    MainFrame.Parent = ScreenGui
    
    -- Sombra do Frame
    local Shadow = Instance.new("Frame")
    Shadow.Name = "Shadow"
    Shadow.Size = UDim2.new(1, 10, 1, 10)
    Shadow.Position = UDim2.new(0, -5, 0, -5)
    Shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Shadow.BackgroundTransparency = 0.5
    Shadow.BorderSizePixel = 0
    Shadow.ZIndex = MainFrame.ZIndex - 1
    Shadow.Parent = MainFrame
    
    -- Cantos Arredondados
    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 8)
    MainCorner.Parent = MainFrame
    
    local ShadowCorner = Instance.new("UICorner")
    ShadowCorner.CornerRadius = UDim.new(0, 8)
    ShadowCorner.Parent = Shadow
    
    -- Título
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, 0, 0, 50)
    Title.Position = UDim2.new(0, 0, 0, 0)
    Title.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    Title.BorderSizePixel = 0
    Title.Text = "ESP Configuration"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextScaled = true
    Title.Font = Enum.Font.SourceSansBold
    Title.Parent = MainFrame
    
    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 8)
    TitleCorner.Parent = Title
    
    -- ScrollingFrame para Configurações
    local ScrollFrame = Instance.new("ScrollingFrame")
    ScrollFrame.Name = "ScrollFrame"
    ScrollFrame.Size = UDim2.new(1, -20, 1, -70)
    ScrollFrame.Position = UDim2.new(0, 10, 0, 60)
    ScrollFrame.BackgroundTransparency = 1
    ScrollFrame.BorderSizePixel = 0
    ScrollFrame.ScrollBarThickness = 6
    ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
    ScrollFrame.Parent = MainFrame
    
    local Layout = Instance.new("UIListLayout")
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Padding = UDim.new(0, 5)
    Layout.Parent = ScrollFrame
    
    return ScrollFrame
end

--// Criar Toggle
local function CreateToggle(parent, name, setting, layoutOrder)
    local Toggle = Instance.new("Frame")
    Toggle.Name = name .. "Toggle"
    Toggle.Size = UDim2.new(1, 0, 0, 35)
    Toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    Toggle.BorderSizePixel = 0
    Toggle.LayoutOrder = layoutOrder
    Toggle.Parent = parent
    
    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(0, 6)
    ToggleCorner.Parent = Toggle
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextScaled = true
    Label.Font = Enum.Font.SourceSans
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Toggle
    
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0, 60, 0, 25)
    Button.Position = UDim2.new(1, -70, 0.5, -12.5)
    Button.BackgroundColor3 = Settings[setting] and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    Button.BorderSizePixel = 0
    Button.Text = Settings[setting] and "ON" or "OFF"
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.TextScaled = true
    Button.Font = Enum.Font.SourceSansBold
    Button.Parent = Toggle
    
    local ButtonCorner = Instance.new("UICorner")
    ButtonCorner.CornerRadius = UDim.new(0, 4)
    ButtonCorner.Parent = Button
    
    local KeybindButton = Instance.new("TextButton")
    KeybindButton.Size = UDim2.new(0, 80, 0, 25)
    KeybindButton.Position = UDim2.new(1, -160, 0.5, -12.5)
    KeybindButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    KeybindButton.BorderSizePixel = 0
    KeybindButton.Text = tostring(Keybinds["Toggle" .. setting]):gsub("Enum.KeyCode.", "")
    KeybindButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    KeybindButton.TextScaled = true
    KeybindButton.Font = Enum.Font.SourceSans
    KeybindButton.Parent = Toggle
    
    local KeybindCorner = Instance.new("UICorner")
    KeybindCorner.CornerRadius = UDim.new(0, 4)
    KeybindCorner.Parent = KeybindButton
    
    -- Armazenar referências
    KeybindButtons["Toggle" .. setting] = KeybindButton
    ToggleButtons[setting] = Button
    
    -- Função do Toggle
    Button.MouseButton1Click:Connect(function()
        Settings[setting] = not Settings[setting]
        UpdateInterfaceButton(setting)
        
        -- Função especial para Highlight ESP
        if setting == "HighlightESP" then
            if Settings[setting] and Settings.ESPEnabled then
                for _, highlight in pairs(HighlightStorage:GetChildren()) do
                    highlight.Enabled = true
                end
            else
                for _, highlight in pairs(HighlightStorage:GetChildren()) do
                    highlight.Enabled = false
                end
            end
        end
        
        -- Animação
        local tween = TweenService:Create(Button, TweenInfo.new(0.2), {
            Size = UDim2.new(0, 65, 0, 25)
        })
        tween:Play()
        tween.Completed:Connect(function()
            TweenService:Create(Button, TweenInfo.new(0.1), {
                Size = UDim2.new(0, 60, 0, 25)
            }):Play()
        end)
    end)
    
    -- Função do Keybind
    KeybindButton.MouseButton1Click:Connect(function()
        if not WaitingForKey then
            WaitingForKey = true
            CurrentKeybindSetting = "Toggle" .. setting
            KeybindButton.Text = "Press Key..."
            KeybindButton.BackgroundColor3 = Color3.fromRGB(100, 100, 0)
        end
    end)
    
    return Toggle
end

--// Inicializar Interface
local function InitInterface()
    local scrollFrame = CreateInterface()
    
    -- Criar apenas os toggles essenciais
    CreateToggle(scrollFrame, "ESP Enabled", "ESPEnabled", 1)
    CreateToggle(scrollFrame, "Show Box", "BoxEnabled", 2)
    CreateToggle(scrollFrame, "Show Healthbar", "Healthbar", 3)
    CreateToggle(scrollFrame, "Show Names", "ShowName", 4)
    CreateToggle(scrollFrame, "Highlight ESP", "HighlightESP", 5)
    
    -- Configurar ScrollingFrame
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, scrollFrame.UIListLayout.AbsoluteContentSize.Y + 10)
    scrollFrame.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scrollFrame.CanvasSize = UDim2.new(0, 0, 0, scrollFrame.UIListLayout.AbsoluteContentSize.Y + 10)
    end)
end

--// Sistema de Keybinds CORRIGIDO
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if WaitingForKey and CurrentKeybindSetting then
        -- Atualizar o keybind
        Keybinds[CurrentKeybindSetting] = input.KeyCode
        
        -- Atualizar o botão usando a referência armazenada
        local keybindButton = KeybindButtons[CurrentKeybindSetting]
        if keybindButton then
            keybindButton.Text = tostring(input.KeyCode):gsub("Enum.KeyCode.", "")
            keybindButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        end
        
        WaitingForKey = false
        CurrentKeybindSetting = nil
        return
    end
    
    -- Verificar keybinds
    if input.KeyCode == Keybinds.ToggleInterface then
        InterfaceVisible = not InterfaceVisible
        MainFrame.Visible = InterfaceVisible
        
        if InterfaceVisible then
            MainFrame:TweenSize(UDim2.new(0, 400, 0, 300), "Out", "Quad", 0.3, true)
        end
        
    elseif input.KeyCode == Keybinds.ToggleESPEnabled then
        Settings.ESPEnabled = not Settings.ESPEnabled
        UpdateInterfaceButton("ESPEnabled")
        print("ESP " .. (Settings.ESPEnabled and "Ativado" or "Desativado"))
        
        -- Controlar highlights também
        if not Settings.ESPEnabled then
            for _, highlight in pairs(HighlightStorage:GetChildren()) do
                highlight.Enabled = false
            end
        elseif Settings.HighlightESP then
            for _, highlight in pairs(HighlightStorage:GetChildren()) do
                highlight.Enabled = true
            end
        end
        
    elseif input.KeyCode == Keybinds.ToggleBoxEnabled then
        Settings.BoxEnabled = not Settings.BoxEnabled
        UpdateInterfaceButton("BoxEnabled")
        print("Box " .. (Settings.BoxEnabled and "Ativado" or "Desativado"))
        
    elseif input.KeyCode == Keybinds.ToggleHealthbar then
        Settings.Healthbar = not Settings.Healthbar
        UpdateInterfaceButton("Healthbar")
        print("Healthbar " .. (Settings.Healthbar and "Ativado" or "Desativado"))
        
    elseif input.KeyCode == Keybinds.ToggleShowName then
        Settings.ShowName = not Settings.ShowName
        UpdateInterfaceButton("ShowName")
        print("Names " .. (Settings.ShowName and "Ativado" or "Desativado"))
        
    elseif input.KeyCode == Keybinds.ToggleHighlightESP then
        Settings.HighlightESP = not Settings.HighlightESP
        UpdateInterfaceButton("HighlightESP")
        print("Highlight ESP " .. (Settings.HighlightESP and "Ativado" or "Desativado"))
        
        -- Ativar/Desativar highlights
        if Settings.HighlightESP and Settings.ESPEnabled then
            for _, highlight in pairs(HighlightStorage:GetChildren()) do
                highlight.Enabled = true
            end
        else
            for _, highlight in pairs(HighlightStorage:GetChildren()) do
                highlight.Enabled = false
            end
        end
    end
end)

--// Funções do Highlight ESP
local function CreateHighlight(plr)
    if plr == LocalPlayer then return end
    
    local Highlight = Instance.new("Highlight")
    Highlight.Name = plr.Name
    Highlight.FillColor = HighlightSettings.FillColor
    Highlight.DepthMode = HighlightSettings.DepthMode
    Highlight.FillTransparency = HighlightSettings.FillTransparency
    Highlight.OutlineColor = HighlightSettings.OutlineColor
    Highlight.OutlineTransparency = HighlightSettings.OutlineTransparency
    Highlight.Enabled = Settings.HighlightESP and Settings.ESPEnabled
    Highlight.Parent = HighlightStorage
    
    local plrchar = plr.Character
    if plrchar then
        Highlight.Adornee = plrchar
    end
    
    HighlightConnections[plr] = plr.CharacterAdded:Connect(function(char)
        Highlight.Adornee = char
    end)
end

--// Funções ESP Box/Healthbar/Names
local function NewLine()
    local line = Drawing.new("Line")
    line.Visible = false
    line.From = Vector2.new(0, 0)
    line.To = Vector2.new(1, 1)
    line.Thickness = Settings.BoxThickness
    line.Transparency = 1
    return line
end

local function NewHealthbar()
    local healthbar = Drawing.new("Line")
    healthbar.Visible = false
    healthbar.From = Vector2.new(0, 0)
    healthbar.To = Vector2.new(0, 0)
    healthbar.Thickness = 4
    healthbar.Transparency = 1
    return healthbar
end

local function NewText()
    local text = Drawing.new("Text")
    text.Visible = false
    text.Text = ""
    text.Size = 13
    text.Center = true
    text.Outline = true
    text.Color = Color3.new(1, 1, 1)
    return text
end

local function ESP(player)
    if player == LocalPlayer then return end
    
    local lines = {}
    for i = 1, 12 do
        lines["line" .. i] = NewLine()
    end
    
    local healthbar = NewHealthbar()
    local nameText = NewText()
    
    ESPObjects[player] = {lines = lines, healthbar = healthbar, nameText = nameText}
    
    local function Update()
        local connection
        connection = RunService.RenderStepped:Connect(function()
            if not Settings.ESPEnabled then
                for _, line in pairs(lines) do
                    line.Visible = false
                end
                healthbar.Visible = false
                nameText.Visible = false
                return
            end
            
            if player.Character and player.Character:FindFirstChild("Humanoid") and 
               player.Character:FindFirstChild("HumanoidRootPart") and 
               player.Character.Humanoid.Health > 0 and 
               player.Character:FindFirstChild("Head") then
                
                local pos, vis = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
                if vis then
                    local Scale = player.Character.Head.Size.Y / 2
                    local Size = Vector3.new(2, 3, 1.5) * (Scale * 2)
                    
                    -- Pontos da caixa 3D
                    local Top1 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(-Size.X, Size.Y, -Size.Z)).p)
                    local Top2 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(-Size.X, Size.Y, Size.Z)).p)
                    local Top3 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(Size.X, Size.Y, Size.Z)).p)
                    local Top4 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(Size.X, Size.Y, -Size.Z)).p)
                    
                    local Bottom1 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(-Size.X, -Size.Y, -Size.Z)).p)
                    local Bottom2 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(-Size.X, -Size.Y, Size.Z)).p)
                    local Bottom3 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(Size.X, -Size.Y, Size.Z)).p)
                    local Bottom4 = Camera:WorldToViewportPoint((player.Character.HumanoidRootPart.CFrame * CFrame.new(Size.X, -Size.Y, -Size.Z)).p)
                    
                    -- Atualizar as linhas da caixa
                    if Settings.BoxEnabled then
                        -- Face superior
                        lines.line1.From = Vector2.new(Top1.X, Top1.Y)
                        lines.line1.To = Vector2.new(Top2.X, Top2.Y)
                        lines.line2.From = Vector2.new(Top2.X, Top2.Y)
                        lines.line2.To = Vector2.new(Top3.X, Top3.Y)
                        lines.line3.From = Vector2.new(Top3.X, Top3.Y)
                        lines.line3.To = Vector2.new(Top4.X, Top4.Y)
                        lines.line4.From = Vector2.new(Top4.X, Top4.Y)
                        lines.line4.To = Vector2.new(Top1.X, Top1.Y)
                        
                        -- Face inferior
                        lines.line5.From = Vector2.new(Bottom1.X, Bottom1.Y)
                        lines.line5.To = Vector2.new(Bottom2.X, Bottom2.Y)
                        lines.line6.From = Vector2.new(Bottom2.X, Bottom2.Y)
                        lines.line6.To = Vector2.new(Bottom3.X, Bottom3.Y)
                        lines.line7.From = Vector2.new(Bottom3.X, Bottom3.Y)
                        lines.line7.To = Vector2.new(Bottom4.X, Bottom4.Y)
                        lines.line8.From = Vector2.new(Bottom4.X, Bottom4.Y)
                        lines.line8.To = Vector2.new(Bottom1.X, Bottom1.Y)
                        
                        -- Linhas verticais
                        lines.line9.From = Vector2.new(Bottom1.X, Bottom1.Y)
                        lines.line9.To = Vector2.new(Top1.X, Top1.Y)
                        lines.line10.From = Vector2.new(Bottom2.X, Bottom2.Y)
                        lines.line10.To = Vector2.new(Top2.X, Top2.Y)
                        lines.line11.From = Vector2.new(Bottom3.X, Bottom3.Y)
                        lines.line11.To = Vector2.new(Top3.X, Top3.Y)
                        lines.line12.From = Vector2.new(Bottom4.X, Bottom4.Y)
                        lines.line12.To = Vector2.new(Top4.X, Top4.Y)
                        
                        -- Atualizar thickness e visibilidade
                        for _, line in pairs(lines) do
                            line.Thickness = Settings.BoxThickness
                            line.Visible = true
                            line.Color = Color3.new(1, 1, 1)
                        end
                    else
                        for _, line in pairs(lines) do
                            line.Visible = false
                        end
                    end
                    
                    -- Atualizar a Healthbar (ao lado direito da box, centralizada)
                    if Settings.Healthbar then
                        local health = player.Character.Humanoid.Health
                        local maxHealth = player.Character.Humanoid.MaxHealth
                        local healthRatio = health / maxHealth
                        
                        local boxHeight = Top1.Y - Bottom1.Y
                        local barLength = boxHeight * healthRatio
                        local centerY = (Top3.Y + Bottom3.Y) / 2
                        
                        healthbar.From = Vector2.new(Top3.X + 10, centerY + (barLength / 2))
                        healthbar.To = Vector2.new(Top3.X + 10, centerY - (barLength / 2))
                        healthbar.Color = Color3.new(1 - healthRatio, healthRatio, 0)
                        healthbar.Visible = true
                    else
                        healthbar.Visible = false
                    end
                    
                    -- Atualizar o nome do jogador
                    if Settings.ShowName then
                        nameText.Text = player.Name
                        nameText.Position = Vector2.new(pos.X, Top1.Y - 20)
                        nameText.Visible = true
                    else
                        nameText.Visible = false
                    end
                else
                    -- Tornar tudo invisível se o jogador não estiver na tela
                    for _, line in pairs(lines) do
                        line.Visible = false
                    end
                    healthbar.Visible = false
                    nameText.Visible = false
                end
            else
                -- Tornar tudo invisível se o jogador não for válido
                for _, line in pairs(lines) do
                    line.Visible = false
                end
                healthbar.Visible = false
                nameText.Visible = false
                if not Players:FindFirstChild(player.Name) then
                    connection:Disconnect()
                    ESPObjects[player] = nil
                end
            end
        end)
    end
    coroutine.wrap(Update)()
end

--// Inicializar tudo
InitInterface()

-- Criar highlights para jogadores existentes
for _, player in pairs(Players:GetPlayers()) do
    CreateHighlight(player)
end

-- Criar highlight para novos jogadores
Players.PlayerAdded:Connect(CreateHighlight)

-- Remover highlight quando jogador sair
Players.PlayerRemoving:Connect(function(plr)
    local plrname = plr.Name
    if HighlightStorage[plrname] then
        HighlightStorage[plrname]:Destroy()
    end
    if HighlightConnections[plr] then
        HighlightConnections[plr]:Disconnect()
    end
end)

-- ESP para jogadores existentes
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        coroutine.wrap(ESP)(player)
    end
end

-- ESP para novos jogadores
Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        coroutine.wrap(ESP)(player)
    end
end)

-- Remover ESP quando jogador sair
Players.PlayerRemoving:Connect(function(player)
    if ESPObjects[player] then
        for _, line in pairs(ESPObjects[player].lines) do
            line:Remove()
        end
        ESPObjects[player].healthbar:Remove()
        ESPObjects[player].nameText:Remove()
        ESPObjects[player] = nil
    end
end)

--// Notificação de inicialização
print("ESP Interface carregado!")
print("Pressione Right Shift para abrir/fechar a interface")
print("Keybinds padrão:")
print("Insert - Toggle ESP")
print("F1 - Toggle Box")
print("F2 - Toggle Healthbar")
print("F3 - Toggle Names") 
print("F4 - Toggle Highlight ESP")

-- 1. Carrega a Orion Library para a Interface Visual
local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()

local Window = OrionLib:MakeWindow({
    Name = "XVC Terror Universal Hub", 
    HidePremium = false, 
    SaveConfig = false
})

-- Abas
local TabModos = Window:MakeTab({Name = "Modos de Terror", Icon = "rbxassetid://4483345998"})
local TabMovimento = Window:MakeTab({Name = "Movimentação", Icon = "rbxassetid://4483345998"})

-- Variáveis de Controle
local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Girando = false
local Voando = false
local AlvoPerseguir = nil
local VelocidadeVoo = 50

-- Função para pegar o Personagem com segurança
local function getChar() return Player.Character end
local function getHRP() return getChar() and getChar():FindFirstChild("HumanoidRootPart") end

-- ====================================================================
-- ABA 1: MODOS DE TERROR
-- ====================================================================

-- BOTÃO: MODO ENTIDADE TOTAL (Ficar Preto, Girar e Som Sinistro)
TabModos:AddButton({
    Name = "Ativar Modo Entidade (Girar + Som + Preto)",
    Callback = function()
        local char = getChar()
        if not char then return end
        
        -- 1. Tenta deixar as partes pretas (Client-side)
        for _, part in pairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.Color = Color3.fromRGB(0, 0, 0)
                part.Material = Enum.Material.Neon
            elseif part:IsA("Accessory") and part:FindFirstChild("Handle") then
                part.Handle.Color = Color3.fromRGB(0, 0, 0)
            end
        end
        
        -- 2. Inicia o Giro no Ar
        if not Girando then
            Girando = true
            task.spawn(function()
                local hrp = getHRP()
                if hrp then
                    -- Levanta levemente o jogador
                    hrp.CFrame = hrp.CFrame * CFrame.new(0, 5, 0)
                    
                    -- Cria uma força para manter no ar enquanto gira
                    local bg = Instance.new("BodyGyro", hrp)
                    bg.maxTorque = Vector3.new(0, 9e9, 0)
                    bg.P = 5e4
                    
                    while Girando and task.wait() do
                        if getHRP() then
                            bg.CFrame = bg.CFrame * CFrame.Angles(0, math.rad(20), 0) -- Velocidade do giro
                        else
                            break
                        end
                    end
                    bg:Destroy()
                end
            end)
        end
        
        -- 3. Som Sinistro (Distante/Estourado)
        local som = Instance.new("Sound", getHRP() or workspace)
        som.SoundId = "rbxassetid://142240974" -- ID de som ambiente de vento/terror
        som.Volume = 3
        som.Looped = true
        som.Pitch = 0.5 -- Deixa o som mais grave e estranho
        som:Play()
        
        OrionLib:MakeNotification({Name = "Modo Entidade", Content = "Você se transformou!", Time = 3})
    end
})

-- BOTÃO: NÉVOA PRETA TOTAL (Cega o Mapa)
TabModos:AddButton({
    Name = "Invocar Névoa Escura (Map Blind)",
    Callback = function()
        local Lighting = game:GetService("Lighting")
        Lighting.Ambient = Color3.fromRGB(0, 0, 0)
        Lighting.OutdoorAmbient = Color3.fromRGB(0, 0, 0)
        Lighting.TimeOfDay = "00:00:00"
        Lighting.FogEnd = 15 -- Névoa extremamente perto (não dá para ver nada além disso)
        Lighting.FogColor = Color3.fromRGB(0, 0, 0)
        
        OrionLib:MakeNotification({Name = "Névoa Ativada", Content = "O mapa foi consumido pela escuridão.", Time = 3})
    end
})

-- CAIXA DE TEXTO: PERSEGUIR JOGADOR
TabModos:AddTextbox({
    Name = "Perseguir (Digite o Nick)",
    Default = "",
    TextDisappear = false,
    Callback = function(texto)
        if texto == "" then AlvoPerseguir = nil return end
        
        -- Procura o jogador pelo nome ou inicial do nick
        for _, p in pairs(game.Players:GetPlayers()) do
            if p.Name:lower():sub(1, #texto) == texto:lower() or p.DisplayName:lower():sub(1, #texto) == texto:lower() then
                AlvoPerseguir = p
                OrionLib:MakeNotification({Name = "Perseguição", Content = "Perseguindo: " .. p.DisplayName, Time = 3})
                break
            end
        end
        
        -- Loop de Teletransporte contínuo atrás do alvo
        task.spawn(function()
            while AlvoPerseguir and AlvoPerseguir.Character and task.wait(0.1) do
                local meuHRP = getHRP()
                local alvoHRP = AlvoPerseguir.Character:FindFirstChild("HumanoidRootPart")
                
                if meuHRP and alvoHRP then
                    -- Teletransporta você ligeiramente acima e atrás do jogador alvo
                    meuHRP.CFrame = alvoHRP.CFrame * CFrame.new(0, 3, 4)
                end
            end
        end)
    end
})

-- BOTÃO: PARAR PERSEGUIÇÃO / GIRO
TabModos:AddButton({
    Name = "Parar Tudo",
    Callback = function()
        AlvoPerseguir = nil
        Girando = false
        OrionLib:MakeNotification({Name = "Reset", Content = "Ações paradas.", Time = 2})
    end
})

-- ====================================================================
-- ABA 2: MOVIMENTAÇÃO (VOAR E TELETRANSPORTE)
-- ====================================================================

-- TOGGLE: ATIVAR/DESATIVAR VOO
TabMovimento:AddToggle({
    Name = "Ativar Modo Voo (Fly)",
    Default = false,
    Callback = function(Value)
        Voando = Value
        local char = getChar()
        local hrp = getHRP()
        if not char or not hrp then return end
        
        if Voando then
            local bv = Instance.new("BodyVelocity", hrp)
            bv.Name = "FlyVelocity"
            bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.velocity = Vector3.new(0, 0.1, 0)
            
            -- Loop do voo baseado para onde a câmera aponta
            task.spawn(function()
                while Voando and task.wait() do
                    local humanoid = char:FindFirstChildOfClass("Humanoid")
                    if humanoid and hrp and hrp:FindFirstChild("FlyVelocity") then
                        local flyVel = hrp.FlyVelocity
                        local direcao = Vector3.new(0, 0, 0)
                        
                        -- Controles básicos pelo MoveDirection do teclado/celular
                        if humanoid.MoveDirection.Magnitude > 0 then
                            direcao = Camera.CFrame:VectorToWorldSpace(Vector3.new(humanoid.MoveDirection.X, 0, humanoid.MoveDirection.Z * 1))
                        end
                        
                        -- Sobe/Desce sutil ou segue a inclinação da câmera
                        flyVel.velocity = direcao * VelocidadeVoo
                    else
                        break
                    end
                end
                if hrp:FindFirstChild("FlyVelocity") then hrp.FlyVelocity:Destroy() end
            end)
        else
            if hrp:FindFirstChild("FlyVelocity") then hrp.FlyVelocity:Destroy() end
        end
    end
})

-- SLIDER: VELOCIDADE DO VOO
TabMovimento:AddSlider({
    Name = "Velocidade do Voo",
    Min = 20,
    Max = 150,
    Default = 50,
    Color = Color3.fromRGB(255,255,255),
    Increment = 5,
    ValueName = "studs",
    Callback = function(Value)
        VelocidadeVoo = Value
    end
})

-- CAIXA DE TEXTO: TELETRANSPORTE RÁPIDO (Click Tp/Nick Tp)
TabMovimento:AddTextbox({
    Name = "Teleporte Instantâneo (Nick)",
    Default = "",
    TextDisappear = true,
    Callback = function(texto)
        for _, p in pairs(game.Players:GetPlayers()) do
            if p.Name:lower():sub(1, #texto) == texto:lower() then
                local meuHRP = getHRP()
                local alvoHRP = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if meuHRP and alvoHRP then
                    meuHRP.CFrame = alvoHRP.CFrame
                    OrionLib:MakeNotification({Name = "Teleporte", Content = "Teletransportado para " .. p.DisplayName, Time = 2})
                end
                break
            end
        end
    end
})

OrionLib:Init()

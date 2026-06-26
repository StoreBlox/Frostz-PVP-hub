local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "⚔️ Frostz PVP hub ⚔️",
   LoadingTitle = "Iniciando Frostz PVP...",
   LoadingSubtitle = "Preparando Arena",
   ConfigurationSaving = { Enabled = false },
   Discord = { Enabled = false },
   KeySystem = false,
   Theme = "Default"
})

-- ABAS
local TabAlvos = Window:CreateTab("Alvos (PVP)", 4483362458)
local TabAcoes = Window:CreateTab("Ações em Lote", 4483362458)
local TabConfig = Window:CreateTab("Configuração do Jogador", 4483362458)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- TABELA PARA GUARDAR OS JOGADORES SELECIONADOS
local Selecionados = {}
local ElementosLista = {} -- Guarda os toggles criados para poder limpar depois

--- ==================== ABA 1: LISTA DE ALVOS ==================== ---

local SectionLista = TabAlvos:CreateSection("Selecione os Jogadores Abaixo:")

-- Função para atualizar a lista na tela
local function AtualizarListaJogadores()
    -- Limpa os elementos visuais antigos se existirem
    for _, elemento in pairs(ElementosLista) do
        -- Nota: O Rayfield padrão não deleta componentes nativamente de forma simples via script,
        -- por isso, recarregar ou limpar requer desativar o estado deles.
    end
    
    Rayfield:Notify({Name = "Frostz PVP", Content = "Atualizando lista de jogadores...", Duration = 2})
    
    -- Recria a lista com os jogadores atuais do servidor
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            -- Garante que o jogador comece desmarcado na tabela
            Selecionados[player.Name] = false
            
            local PlayerToggle = TabAlvos:CreateToggle({
                Name = "🎯 " .. player.DisplayName .. " (@" .. player.Name .. ")",
                CurrentValue = false,
                Callback = function(Value)
                    Selecionados[player.Name] = Value
                end,
            })
            table.insert(ElementosLista, PlayerToggle)
        end
    end
end

-- Botão de Atualizar e Limpar Seleção
TabAlvos:CreateButton({
   Name = "🔄 Atualizar Lista de Jogadores",
   Callback = function()
       AtualizarListaJogadores()
   end,
})

TabAlvos:CreateButton({
   Name = "❌ Deselecionar Todos os Jogadores",
   Callback = function()
       for name, _ in pairs(Selecionados) do
           Selecionados[name] = false
       end
       Rayfield:Notify({Name = "Frostz PVP", Content = "Todos os alvos foram desmarcados!", Duration = 3})
       -- Nota: Para resetar o visual dos Toggles, o usuário pode clicar neles ou atualizar a lista.
   end,
})

-- Executa a lista pela primeira vez ao abrir
AtualizarListaJogadores()


--- ==================== ABA 2: AÇÕES EM LOTE ==================== ---
TabAcoes:CreateSection("Ações aplicadas aos jogadores selecionados:")

local HitboxToggle = TabAcoes:CreateToggle({
   Name = "Aumentar Hitbox dos Selecionados",
   CurrentValue = false,
   Callback = function(Value)
       _G.ExpandHB = Value
       while _G.ExpandHB do
           for name, ativo in pairs(Selecionados) do
               if ativo then
                   local p = Players:FindFirstChild(name)
                   if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                       p.Character.HumanoidRootPart.Size = Vector3.new(15, 15, 15)
                       p.Character.HumanoidRootPart.Transparency = 0.6
                       p.Character.HumanoidRootPart.BrickColor = BrickColor.new("Really red")
                       p.Character.HumanoidRootPart.CanCollide = false
                   end
               end
           end
           task.wait(1)
       end
       
       -- Se desligar, restaura o padrão de todos
       if not Value then
           for name, _ in pairs(Selecionados) do
               local p = Players:FindFirstChild(name)
               if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                   p.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1)
                   p.Character.HumanoidRootPart.Transparency = 1
               end
           end
       end
   end,
})

TabAcoes:CreateButton({
   Name = "Teleportar até os Selecionados (Em Sequência)",
   Callback = function()
       for name, ativo in pairs(Selecionados) do
           if ativo then
               local p = Players:FindFirstChild(name)
               if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                   LocalPlayer.Character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame
                   task.wait(0.5) -- Pequeno delay entre os tps
               end
           end
       end
   end,
})


--- ==================== ABA 3: CONFIGURAÇÃO DO JOGADOR ==================== ---
TabConfig:CreateSection("Suas Informações")

-- Informações fixas do Perfil
TabConfig:CreateParagraph({Title = "Seu Nome:", Content = LocalPlayer.Name})
TabConfig:CreateParagraph({Title = "Seu DisplayName:", Content = LocalPlayer.DisplayName})

-- Contador de Tempo de Jogo Inicial
local TempoInicial = os.time()
local ParagrafoTempo = TabConfig:CreateParagraph({Title = "Tempo de Jogo nesta Sessão:", Content = "0 segundos"})

spawn(function()
    while true do
        local segundos = os.time() - TempoInicial
        local minutos = math.floor(segundos / 60)
        local horas = math.floor(minutos / 60)
        
        local texto = string.format("%dh %dm %ds", horas, minutos % 60, segundos % 60)
        ParagrafoTempo:Set({Title = "Tempo de Jogo nesta Sessão:", Content = texto})
        task.wait(1)
    end
end)

-- Botão para ver a foto do Avatar no Console (F9)
TabConfig:CreateButton({
   Name = "📷 Logar ID da sua Foto no Console (F9)",
   Callback = function()
       local userId = LocalPlayer.UserId
       local thumbType = Enum.ThumbnailType.HeadShot
       local thumbSize = Enum.ThumbnailSize.Size420x420
       local content, isReady = Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)
       print("Link/ID da sua foto de perfil: ", content)
       Rayfield:Notify({Name = "Frostz PVP", Content = "ID da foto enviado para o Console (F9)!", Duration = 3})
   end,
})

TabConfig:CreateSection("Modificadores do seu Personagem")

local NoClipToggle = TabConfig:CreateToggle({
   Name = "Ativar NoClip",
   CurrentValue = false,
   Callback = function(Value)
       _G.LocalNoClip = Value
       game:GetService("RunService").Stepped:Connect(function()
           if _G.LocalNoClip and LocalPlayer.Character then
               for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                   if part:IsA("BasePart") then part.CanCollide = false end
               end
           end
       end)
   end,
})

local FOVSlider = TabConfig:CreateSlider({
   Name = "Aumentar / Ajustar FOV (Campo de Visão)",
   Min = 70,
   Max = 120,
   CurrentValue = 70,
   Callback = function(Value)
       workspace.CurrentCamera.FieldOfView = Value
   end,
})

local DesempenhoToggle = TabConfig:CreateToggle({
   Name = "Modo Desempenho (Boost FPS)",
   CurrentValue = false,
   Callback = function(Value)
       if Value then
           for _, v in pairs(workspace:GetDescendants()) do
               if v:IsA("BasePart") and v.Material ~= Enum.Material.SmoothPlastic then
                   v.Material = Enum.Material.SmoothPlastic
               end
           end
           Rayfield:Notify({Name = "Frostz PVP", Content = "Texturas simplificadas para melhor performance!", Duration = 3})
       end
   end,
})

Rayfield:Notify({
   Name = "⚔️ Frostz PVP hub Ativado ⚔️",
   Content = "Selecione seus alvos e domine a arena.",
   Duration = 5,
})

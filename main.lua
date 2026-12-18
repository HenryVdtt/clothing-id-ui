local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== GUI PRINCIPAL =====
local GUI_NAME = "ClothingIdUI"

local function getGuiParent()
    local ok, result = pcall(function()
        if gethui then return gethui() end
        return game:GetService("CoreGui")
    end)
    if ok and result then return result end
    return playerGui
end

local guiParent = getGuiParent()

-- remove cópias antigas (evita GUIs empilhadas ao executar de novo)
for _, p in ipairs({ guiParent, playerGui }) do
    local old = p:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local okParent = pcall(function() gui.Parent = guiParent end)
if not okParent or not gui.Parent then
    gui.Parent = playerGui
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 246)
frame.Position = UDim2.new(0.5, -150, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(70, 70, 110)
stroke.Thickness = 1
stroke.Parent = frame

-- Header
local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
header.BorderSizePixel = 0
header.Font = Enum.Font.GothamBold
header.TextSize = 13
header.TextColor3 = Color3.fromRGB(160, 160, 255)
header.Text = "  👕 CLOTHING ID"
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

-- ===== UTIL =====
local function extractId(template)
    if not template or template == "" then return nil end
    return template:match("id=(%d+)") or template:match("%d+")
end

local function flashCopy(btn)
    btn.Text = "✓ OK"
    btn.BackgroundColor3 = Color3.fromRGB(30, 100, 50)
    task.delay(1.2, function()
        btn.Text = "📋 COPY"
        btn.BackgroundColor3 = Color3.fromRGB(38, 38, 75)
    end)
end

-- ===== LINHA (Shirt / Pants) =====
local function makeRow(yPos, labelText, accent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -16, 0, 34)
    row.Position = UDim2.new(0, 8, 0, yPos)
    row.BackgroundColor3 = Color3.fromRGB(22, 22, 36)
    row.BorderSizePixel = 0
    row.Parent = frame
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.new(0, 52, 1, 0)
    tag.Position = UDim2.new(0, 8, 0, 0)
    tag.BackgroundTransparency = 1
    tag.Font = Enum.Font.GothamBold
    tag.TextSize = 11
    tag.TextColor3 = accent
    tag.TextXAlignment = Enum.TextXAlignment.Left
    tag.Text = labelText
    tag.Parent = row

    local idLbl = Instance.new("TextLabel")
    idLbl.Size = UDim2.new(1, -130, 1, 0)
    idLbl.Position = UDim2.new(0, 62, 0, 0)
    idLbl.BackgroundTransparency = 1
    idLbl.Font = Enum.Font.Code
    idLbl.TextSize = 12
    idLbl.TextColor3 = Color3.fromRGB(200, 200, 255)
    idLbl.TextXAlignment = Enum.TextXAlignment.Left
    idLbl.TextTruncate = Enum.TextTruncate.AtEnd
    idLbl.Text = "—"
    idLbl.Parent = row

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 60, 0, 22)
    copyBtn.Position = UDim2.new(1, -66, 0.5, -11)
    copyBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 75)
    copyBtn.BorderSizePixel = 0
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 10
    copyBtn.TextColor3 = Color3.fromRGB(160, 160, 255)
    copyBtn.Text = "📋 COPY"
    copyBtn.Parent = row
    Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 4)

    local currentId = nil

    copyBtn.MouseButton1Click:Connect(function()
        if not currentId then return end
        if setclipboard then setclipboard(currentId) end
        flashCopy(copyBtn)
    end)

    return function(id)
        currentId = id
        if id then
            idLbl.Text = id
            idLbl.TextColor3 = Color3.fromRGB(200, 255, 200)
        else
            idLbl.Text = "(não está usando)"
            idLbl.TextColor3 = Color3.fromRGB(110, 110, 130)
        end
    end
end

local setShirt = makeRow(44, "SHIRT", Color3.fromRGB(255, 200, 0))
local setPants = makeRow(84, "PANTS", Color3.fromRGB(0, 200, 255))

-- Botão atualizar
local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(1, -16, 0, 28)
refreshBtn.Position = UDim2.new(0, 8, 1, -36)
refreshBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 160)
refreshBtn.BorderSizePixel = 0
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.TextSize = 12
refreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
refreshBtn.Text = "⟳  ATUALIZAR"
refreshBtn.Parent = frame
Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 6)

-- ===== ALVO (nick / NPC) =====
local targetPlayer = nil
local targetNpc = nil

local nickBox = Instance.new("TextBox")
nickBox.Size = UDim2.new(1, -16, 0, 28)
nickBox.Position = UDim2.new(0, 8, 0, 126)
nickBox.BackgroundColor3 = Color3.fromRGB(22, 22, 38)
nickBox.BorderSizePixel = 0
nickBox.Font = Enum.Font.Code
nickBox.TextSize = 12
nickBox.TextColor3 = Color3.fromRGB(200, 200, 255)
nickBox.PlaceholderText = "👤 Nick do player (vazio = você)"
nickBox.PlaceholderColor3 = Color3.fromRGB(80, 80, 110)
nickBox.Text = ""
nickBox.ClearTextOnFocus = false
nickBox.Parent = frame
Instance.new("UICorner", nickBox).CornerRadius = UDim.new(0, 6)
local nickPad = Instance.new("UIPadding")
nickPad.PaddingLeft = UDim.new(0, 8)
nickPad.Parent = nickBox

-- aceita nome parcial, por Name ou DisplayName
local function findPlayer(query)
    query = query:lower()
    if query == "" then return nil end
    local partial
    for _, p in ipairs(Players:GetPlayers()) do
        local n, d = p.Name:lower(), p.DisplayName:lower()
        if n == query or d == query then return p end
        if not partial and (n:find(query, 1, true) or d:find(query, 1, true)) then
            partial = p
        end
    end
    return partial
end

-- personagem que está sendo lido (NPC, alvo ou você)
local function getTargetCharacter()
    if targetNpc and targetNpc.Parent then
        return targetNpc
    end
    targetNpc = nil
    if targetPlayer and targetPlayer.Parent then
        return targetPlayer.Character
    end
    return player.Character
end

-- se o alvo sair do jogo, volta pra você
Players.PlayerRemoving:Connect(function(p)
    if p == targetPlayer then
        targetPlayer = nil
        nickBox.Text = ""
    end
end)

-- ===== ACESSÓRIOS (painel extra) =====
local accOpen = false
local refreshAccessories = function() end -- definido abaixo

local accToggle = Instance.new("TextButton")
accToggle.Size = UDim2.new(0, 92, 0, 22)
accToggle.Position = UDim2.new(1, -98, 0, 7)
accToggle.BackgroundColor3 = Color3.fromRGB(38, 38, 75)
accToggle.BorderSizePixel = 0
accToggle.Font = Enum.Font.GothamBold
accToggle.TextSize = 10
accToggle.TextColor3 = Color3.fromRGB(160, 160, 255)
accToggle.Text = "🎩 ACESSÓRIOS"
accToggle.Parent = header
Instance.new("UICorner", accToggle).CornerRadius = UDim.new(0, 5)

local accPanel = Instance.new("Frame")
accPanel.Size = UDim2.new(1, 0, 0, 250)
accPanel.Position = UDim2.new(0, 0, 1, 6)
accPanel.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
accPanel.BorderSizePixel = 0
accPanel.Visible = false
accPanel.Parent = frame
Instance.new("UICorner", accPanel).CornerRadius = UDim.new(0, 10)

local accStroke = Instance.new("UIStroke")
accStroke.Color = Color3.fromRGB(70, 70, 110)
accStroke.Thickness = 1
accStroke.Parent = accPanel

local accScroll = Instance.new("ScrollingFrame")
accScroll.Size = UDim2.new(1, -12, 1, -12)
accScroll.Position = UDim2.new(0, 6, 0, 6)
accScroll.BackgroundTransparency = 1
accScroll.BorderSizePixel = 0
accScroll.ScrollBarThickness = 3
accScroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 180)
accScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
accScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
accScroll.Parent = accPanel

local accLayout = Instance.new("UIListLayout")
accLayout.SortOrder = Enum.SortOrder.LayoutOrder
accLayout.Padding = UDim.new(0, 4)
accLayout.Parent = accScroll

local function makeCopyLine(parent, y, tagText, id, accent)
    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.new(0, 54, 0, 22)
    tag.Position = UDim2.new(0, 8, 0, y)
    tag.BackgroundTransparency = 1
    tag.Font = Enum.Font.GothamBold
    tag.TextSize = 10
    tag.TextColor3 = accent
    tag.TextXAlignment = Enum.TextXAlignment.Left
    tag.Text = tagText
    tag.Parent = parent

    local idLbl = Instance.new("TextLabel")
    idLbl.Size = UDim2.new(1, -140, 0, 22)
    idLbl.Position = UDim2.new(0, 62, 0, y)
    idLbl.BackgroundTransparency = 1
    idLbl.Font = Enum.Font.Code
    idLbl.TextSize = 12
    idLbl.TextXAlignment = Enum.TextXAlignment.Left
    idLbl.TextTruncate = Enum.TextTruncate.AtEnd
    idLbl.Text = id or "(nenhuma)"
    idLbl.TextColor3 = id and Color3.fromRGB(200, 255, 200) or Color3.fromRGB(110, 110, 130)
    idLbl.Parent = parent

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 60, 0, 18)
    copyBtn.Position = UDim2.new(1, -66, 0, y + 2)
    copyBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 75)
    copyBtn.BorderSizePixel = 0
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 10
    copyBtn.TextColor3 = Color3.fromRGB(160, 160, 255)
    copyBtn.Text = "📋 COPY"
    copyBtn.Visible = id ~= nil
    copyBtn.Parent = parent
    Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 4)

    copyBtn.MouseButton1Click:Connect(function()
        if setclipboard then setclipboard(id) end
        flashCopy(copyBtn)
    end)
end

local function getMeshData(acc)
    local handle = acc:FindFirstChild("Handle")
    if not handle then return nil, nil end

    if handle:IsA("MeshPart") then
        local texId = extractId(handle.TextureID)
        if not texId then
            local sa = handle:FindFirstChildOfClass("SurfaceAppearance")
            if sa then texId = extractId(sa.ColorMap) end
        end
        return extractId(handle.MeshId), texId
    end

    local sm = handle:FindFirstChildOfClass("SpecialMesh")
    if sm then
        return extractId(sm.MeshId), extractId(sm.TextureId)
    end

    return nil, nil
end

refreshAccessories = function()
    for _, c in ipairs(accScroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end

    local character = getTargetCharacter()
    local found = 0

    if character then
        for _, acc in ipairs(character:GetChildren()) do
            if acc:IsA("Accessory") then
                found += 1
                local meshId, texId = getMeshData(acc)

                local card = Instance.new("Frame")
                card.Size = UDim2.new(1, -4, 0, 72)
                card.BackgroundColor3 = Color3.fromRGB(22, 22, 36)
                card.BorderSizePixel = 0
                card.LayoutOrder = found
                card.Parent = accScroll
                Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

                local nameLbl = Instance.new("TextLabel")
                nameLbl.Size = UDim2.new(1, -16, 0, 20)
                nameLbl.Position = UDim2.new(0, 8, 0, 2)
                nameLbl.BackgroundTransparency = 1
                nameLbl.Font = Enum.Font.GothamBold
                nameLbl.TextSize = 12
                nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                nameLbl.TextXAlignment = Enum.TextXAlignment.Left
                nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
                nameLbl.Text = acc.Name
                nameLbl.Parent = card

                makeCopyLine(card, 24, "MESH", meshId, Color3.fromRGB(255, 160, 60))
                makeCopyLine(card, 46, "TEXTURA", texId, Color3.fromRGB(80, 220, 255))
            end
        end
    end

    if found == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 28)
        empty.BackgroundTransparency = 1
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 12
        empty.TextColor3 = Color3.fromRGB(100, 100, 120)
        empty.Text = "(nenhum acessório no personagem)"
        empty.Parent = accScroll
    end
end

accToggle.MouseButton1Click:Connect(function()
    accOpen = not accOpen
    accPanel.Visible = accOpen
    accToggle.BackgroundColor3 = accOpen and Color3.fromRGB(55, 55, 160) or Color3.fromRGB(38, 38, 75)
    if accOpen then pcall(refreshAccessories) end
end)

-- ===== LÓGICA PRINCIPAL =====
-- pega Shirt/Pants do personagem; se não tiver os objetos (comum em NPC),
-- tenta pelo HumanoidDescription
local function getClothingIds(character)
    local shirt = character:FindFirstChildOfClass("Shirt")
    local pants = character:FindFirstChildOfClass("Pants")
    local shirtId = shirt and extractId(shirt.ShirtTemplate)
    local pantsId = pants and extractId(pants.PantsTemplate)

    if not (shirtId and pantsId) then
        local hum = character:FindFirstChildOfClass("Humanoid")
        if hum then
            local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
            if ok and desc then
                if not shirtId and desc.Shirt ~= 0 then shirtId = tostring(desc.Shirt) end
                if not pantsId and desc.Pants ~= 0 then pantsId = tostring(desc.Pants) end
            end
        end
    end

    return shirtId, pantsId
end

local function refresh()
    local character = getTargetCharacter()
    if not character then
        setShirt(nil)
        setPants(nil)
    else
        local shirtId, pantsId = getClothingIds(character)
        setShirt(shirtId)
        setPants(pantsId)
    end

    if accOpen then pcall(refreshAccessories) end

    refreshBtn.Text = "✓ ATUALIZADO"
    refreshBtn.BackgroundColor3 = Color3.fromRGB(30, 120, 70)
    task.delay(1, function()
        refreshBtn.Text = "⟳  ATUALIZAR"
        refreshBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 160)
    end)
end

refreshBtn.MouseButton1Click:Connect(refresh)
refresh()

-- ao confirmar o nick (Enter ou clicar fora), resolve o player e atualiza
nickBox.FocusLost:Connect(function()
    targetNpc = nil -- digitou um nick: sai do modo NPC

    local q = nickBox.Text:match("^%s*(.-)%s*$")

    if q == "" then
        targetPlayer = nil
        nickBox.PlaceholderText = "👤 Nick do player (vazio = você)"
    else
        local found = findPlayer(q)
        if found then
            targetPlayer = found
            nickBox.Text = found.Name -- mostra o nome completo encontrado
        else
            targetPlayer = nil
            nickBox.Text = ""
            nickBox.PlaceholderText = "❌ player não encontrado"
        end
    end

    refresh()
end)

-- ===== SELEÇÃO DE NPC =====
local selecting = false

local npcBtn = Instance.new("TextButton")
npcBtn.Size = UDim2.new(1, -52, 0, 28)
npcBtn.Position = UDim2.new(0, 8, 0, 158)
npcBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 75)
npcBtn.BorderSizePixel = 0
npcBtn.Font = Enum.Font.GothamBold
npcBtn.TextSize = 11
npcBtn.TextColor3 = Color3.fromRGB(160, 160, 255)
npcBtn.TextTruncate = Enum.TextTruncate.AtEnd
npcBtn.Text = "🎯 SELECIONAR NPC"
npcBtn.Parent = frame
Instance.new("UICorner", npcBtn).CornerRadius = UDim.new(0, 6)

local npcClear = Instance.new("TextButton")
npcClear.Size = UDim2.new(0, 28, 0, 28)
npcClear.Position = UDim2.new(1, -36, 0, 158)
npcClear.BackgroundColor3 = Color3.fromRGB(90, 35, 45)
npcClear.BorderSizePixel = 0
npcClear.Font = Enum.Font.GothamBold
npcClear.TextSize = 12
npcClear.TextColor3 = Color3.fromRGB(255, 255, 255)
npcClear.Text = "✕"
npcClear.Parent = frame
Instance.new("UICorner", npcClear).CornerRadius = UDim.new(0, 6)

local function updateNpcBtn()
    if selecting then
        npcBtn.Text = "👆 Clique no NPC... (clique aqui p/ cancelar)"
        npcBtn.BackgroundColor3 = Color3.fromRGB(150, 110, 20)
    elseif targetNpc then
        npcBtn.Text = "🎯 NPC: " .. targetNpc.Name
        npcBtn.BackgroundColor3 = Color3.fromRGB(30, 100, 50)
    else
        npcBtn.Text = "🎯 SELECIONAR NPC"
        npcBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 75)
    end
end

-- sobe da parte clicada até achar o Model que parece um personagem/NPC
local function findCharacterModel(inst)
    local m = inst:FindFirstAncestorOfClass("Model")
    while m and m ~= workspace do
        if m:FindFirstChildOfClass("Humanoid")
            or m:FindFirstChildOfClass("Shirt")
            or m:FindFirstChildOfClass("Pants") then
            return m
        end
        m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
    end
    return nil
end

npcBtn.MouseButton1Click:Connect(function()
    selecting = not selecting
    updateNpcBtn()
end)

npcClear.MouseButton1Click:Connect(function()
    selecting = false
    targetNpc = nil
    updateNpcBtn()
    refresh()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not selecting or gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then return end

    local ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character }

    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    if not result then return end

    local model = findCharacterModel(result.Instance)
    if not model then return end -- não é NPC; continua selecionando

    targetNpc = model
    targetPlayer = nil
    nickBox.Text = ""
    nickBox.PlaceholderText = "👤 Nick do player (vazio = você)"
    selecting = false
    updateNpcBtn()
    refresh()
end)

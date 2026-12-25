-- ===================== SAFE LOAD =====================
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local Player = Players.LocalPlayer

repeat task.wait() until Player

-- CONFIG --
local GUI_REFRESH_RATE = 5
local DISCORD_REFRESH_RATE = 120
local Team = "Marines" -- "Pirates" | "Marines"

-- Track_item --
local TRACK_ITEMS = {}
local WEBHOOK = getgenv().Webhook

-- SERVICES
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

-- REFERENCES
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local http = request or http_request or (syn and syn.request) or (http and http.request)
local StartTime = os.time()

-- Fruits Displayname --
local w = {
    ["Rocket-Rocket"] = "Rocket Fruit",
    ["Spin-Spin"] = "Spin Fruit",
    ["Blade-Blade"] = "Blade Fruit",
    ["Spring-Spring"] = "Spring Fruit",
    ["Bomb-Bomb"] = "Bomb Fruit",
    ["Smoke-Smoke"] = "Smoke Fruit",
    ["Spike-Spike"] = "Spike Fruit",
    ["Flame-Flame"] = "Flame Fruit",
    ["Ice-Ice"] = "Ice Fruit",
    ["Sand-Sand"] = "Sand Fruit",
    ["Dark-Dark"] = "Dark Fruit",
    ["Eagle-Eagle"] = "Eagle Fruit",
    ["Diamond-Diamond"] = "Diamond Fruit",
    ["Light-Light"] = "Light Fruit",
    ["Rubber-Rubber"] = "Rubber Fruit",
    ["Ghost-Ghost"] = "Ghost Fruit",
    ["Magma-Magma"] = "Magma Fruit",
    ["Quake-Quake"] = "Quake Fruit",
    ["Buddha-Buddha"] = "Buddha Fruit",
    ["Love-Love"] = "Love Fruit",
    ["Creation-Creation"] = "Creation Fruit",
    ["Spider-Spider"] = "Spider Fruit",
    ["Sound-Sound"] = "Sound Fruit",
    ["Phoenix-Phoenix"] = "Phoenix Fruit",
    ["Portal-Portal"] = "Portal Fruit",
    ["Lightning-Lightning"] = "Lightning Fruit",
    ["Pain-Pain"] = "Pain Fruit",
    ["Blizzard-Blizzard"] = "Blizzard Fruit",
    ["Gravity-Gravity"] = "Gravity Fruit",
    ["Mammoth-Mammoth"] = "Mammoth Fruit",
    ["T-Rex-T-Rex"] = "T-Rex Fruit",
    ["Dough-Dough"] = "Dough Fruit",
    ["Shadow-Shadow"] = "Shadow Fruit",
    ["Venom-Venom"] = "Venom Fruit",
    ["Gas-Gas"] = "Gas Fruit",
    ["Spirit-Spirit"] = "Spirit Fruit",
    ["Tiger-Tiger"] = "Tiger Fruit",
    ["Yeti-Yeti"] = "Yeti Fruit",
    ["Kitsune-Kitsune"] = "Kitsune Fruit",
    ["Control-Control"] = "Control Fruit",
    ["Dragon-Dragon"] = "Dragon Fruit"
}

local function GetFruitDisplayName(raw)
    return w[raw] or raw
end

-- ===================== INVENTORY MODULE =====================
local ItemConfig = require(RS:WaitForChild("ItemConfig"))

local function GetInventoryDataModule()
    if getgc then
        for _, fn in ipairs(getgc(true)) do
            if type(fn) == "function" and islclosure(fn) and not isexecutorclosure(fn) then
                local success, upvalues = pcall(debug.getupvalues, fn)
                if success and type(upvalues) == "table" then
                    for _, upv in pairs(upvalues) do
                        if type(upv) == "table" and rawget(upv, "KEYS") and rawget(upv, "GetItems") then
                            return upv
                        end
                    end
                end
            elseif type(fn) == "table" and rawget(fn, "KEYS") and rawget(fn, "GetItems") then
                return fn
            end
        end
    end
    return nil
end

-- ===================== FULL LOAD WAITER =====================
local function WaitUntilFullyLoaded()
    repeat task.wait(0.5) until Player:FindFirstChild("Data") and Player.Data:FindFirstChild("Level")
    repeat task.wait(0.5) until Player:FindFirstChild("Backpack") and Player:FindFirstChild("PlayerGui")
    repeat task.wait(0.5) until Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    
    local invModule = nil
    repeat
        invModule = GetInventoryDataModule()
        if not invModule then task.wait(0.5) end
    until invModule ~= nil

    repeat
        local items = invModule:GetItems(invModule.KEYS.QUANTITY) or {}
        if #items == 0 then task.wait(0.5) end
    until #items > 0

    task.wait(2)
end

-- ===================== SYSTEM ENGINE FUNCTIONS =====================

local function GetinfoRaceV4()
    local stats = Player:FindFirstChild("Data")
    local backpack = Player:FindFirstChild("Backpack")
    if not stats or not backpack then return "V1" end
    
    local baseRace = stats:FindFirstChild("Race") and stats.Race.Value or "Unknown"
    
    if backpack:FindFirstChild("Awakening") then 
        local tierStr = ""
        local raceFolder = stats:FindFirstChild("Race")
        if raceFolder and raceFolder:FindFirstChild("C") then
            tierStr = " Tier " .. tostring(raceFolder.C.Value)
        end
        return baseRace .. " (V4" .. tierStr .. ")"
    end
    
    local raceSkills = {
        ["Angel"]  = "Heavenly Blood",
        ["Rabbit"] = "Agility",
        ["Shark"]  = "Water Body",
        ["Human"]  = "Last Resort",
        ["Ghoul"]  = "Heightened Senses",
        ["Cyborg"] = "Energy Core",
        ["Draco"]  = "Primordial Reign"
    }
    local requiredSkill = raceSkills[baseRace]
    if requiredSkill and backpack:FindFirstChild(requiredSkill) then
        return baseRace .. " (V3)"
    end
    
    local raceFolder = stats:FindFirstChild("Race")
    if raceFolder and raceFolder:FindFirstChild("Evolved") and raceFolder.Evolved.Value then
        return baseRace .. " (V2)"
    end
    
    return baseRace .. " (V1)"
end

local function get_fruit_info()
    local rawFruit = Player.Data:FindFirstChild("DevilFruit") and Player.Data.DevilFruit.Value or ""
    if rawFruit == "" or rawFruit == "None" then
        return "None", 0
    end

    local displayName = w[rawFruit] or rawFruit
    local mastery = 0

    local possibleToolNames = {
        displayName,
        displayName:gsub(" Fruits$", " Fruit"),
        displayName:gsub(" Fruits$", ""),
        rawFruit
    }

    local attempts = 0
    repeat
        local char = Player.Character
        local backpack = Player:FindFirstChild("Backpack")
        local tool
        
        for _, name in ipairs(possibleToolNames) do
            tool = (backpack and backpack:FindFirstChild(name)) or (char and char:FindFirstChild(name))
            if tool then break end
        end

        if tool and tool:FindFirstChild("Level") then
            mastery = tonumber(tool.Level.Value) or 0
        end

        if mastery > 0 or attempts >= 10 then break end
        attempts = attempts + 1
        task.wait(0.5)
    until mastery > 0

    return displayName, mastery
end

local function GetPlayerInfo()
    local stats = Player:WaitForChild("Data")
    local fruitName, fruitMastery = get_fruit_info()

    return {
        Username          = Player.Name,
        UserId            = Player.UserId,
        Level             = stats.Level.Value,
        Beli              = stats.Beli.Value,
        Fragments         = stats.Fragments.Value,
        Race              = GetinfoRaceV4(),
        JobId             = game.JobId,
        WantedBeli        = Player.leaderstats["Bounty/Honor"].Value,
        PlaceId           = game.PlaceId,
        DevilFruit        = fruitName,
        MasteryDevilFruit = fruitMastery
    }
end

local function AutoBuso()
    local char = Player.Character
    if char and not char:FindFirstChild("HasBuso") then
        CommF:InvokeServer("Buso")
    end
end

local function ChooseTeam(selectedTeam)
    if Player.Team ~= nil then return end

    local RS = game:GetService("ReplicatedStorage")
    local Remotes = RS:WaitForChild("Remotes", 5)
    if not Remotes then return end
    
    local CommF = Remotes:WaitForChild("CommF_", 5)
    if not CommF then return end
    
    repeat
        pcall(function()
            CommF:InvokeServer("SetTeam", selectedTeam)
        end)
        task.wait(0.5)
    until Player.Team ~= nil

    pcall(function()
        local mainGui = Player:WaitForChild("PlayerGui"):FindFirstChild("Main")
        if mainGui and mainGui:FindFirstChild("ChooseTeam") then
            mainGui.ChooseTeam.Visible = false
        end
    end)
end

local function GetWantedBeli()
    local team = Player.Team
    if not team then return 0 end
    local ls = Player:FindFirstChild("leaderstats")
    local stat = ls and ls:FindFirstChild("Bounty/Honor")
    if not stat then return 0 end
    return stat.Value
end

-- ===================== INVENTORY SCANNER (SAFE SAFE) =====================
local function ScanInventory()
    local data = {
        Fruits = {},
        Swords = {},
        Guns = {},
        Accessories = {},
        Materials = {},
        Melee = {},
        Race = {},
        Misc = {}
    }

    local InventoryData = GetInventoryDataModule()
    if not InventoryData then return data end

    local KEYS = InventoryData.KEYS
    local items = {}
    pcall(function()
        items = InventoryData:GetItems(KEYS.QUANTITY) or {}
    end)

    for _, itemData in ipairs(items) do
        pcall(function()
            if itemData.Value and itemData.Value > 0 then
                local success, itemTemplate = pcall(function()
                    return ItemConfig.match(itemData.ItemId):unwrap()
                end)

                if success and itemTemplate and itemTemplate.Display then
                    local category = itemTemplate.Display.Category or ""
                    if category ~= "Title" then
                        local storageKey = itemTemplate.Index and itemTemplate.Index.StorageKey
                        local displayName
                        
                        if category == "Blox Fruit" then
                            local rawName = storageKey or itemTemplate.Display.Name or itemData.ItemId
                            displayName = GetFruitDisplayName(rawName)
                        else
                            displayName = itemTemplate.Display.Name or storageKey or ("ItemId_" .. tostring(itemData.ItemId))
                        end

                        local mastery = 0
                        pcall(function()
                            mastery = InventoryData:ReadItem(KEYS.MASTERY, itemData.ItemId, itemData.NetworkedUID) or 0
                        end)
                        local t = string.lower(category)

                        if t == "fruits" or t == "blox fruit" then
                            table.insert(data.Fruits, displayName .. (mastery > 0 and (" [Mas: " .. mastery .. "]") or ""))
                        elseif t == "sword" or t == "swords" then
                            table.insert(data.Swords, displayName .. (mastery > 0 and (" [Mas: " .. mastery .. "]") or ""))
                        elseif t == "gun" or t == "guns" then
                            table.insert(data.Guns, displayName .. (mastery > 0 and (" [Mas: " .. mastery .. "]") or ""))
                        elseif t == "material" or t == "materials" then
                            table.insert(data.Materials, displayName .. " x" .. itemData.Value)
                        elseif t == "accessory" or t == "wearable" or t == "wear" then
                            table.insert(data.Accessories, displayName)
                        elseif t == "melee" or t == "fighting style" or t == "style" then
                            table.insert(data.Melee, displayName .. (mastery > 0 and (" [Mas: " .. mastery .. "]") or ""))
                        elseif t == "race" or t == "races" then
                            table.insert(data.Race, displayName)
                        else
                            table.insert(data.Misc, displayName .. " x" .. itemData.Value)
                        end
                    end
                end
            end
        end)
    end

    return data
end

local function FormatNumber(n)
    n = tonumber(n) or 0
    local s
    if n >= 1e9 then s = string.format("%.2fB", n / 1e9)
    elseif n >= 1e6 then s = string.format("%.2fM", n / 1e6)
    elseif n >= 1e3 then s = string.format("%.2fK", n / 1e3)
    else return tostring(n) end
    return s:gsub("%.00", "")
end

local Statusmoon = {
    ["http://www.roblox.com/asset/?id=9709149431"] = "100%",
    ["http://www.roblox.com/asset/?id=9709149052"] = "75%",
    ["http://www.roblox.com/asset/?id=9709143733"] = "50%",
    ["http://www.roblox.com/asset/?id=9709150401"] = "25%",
    ["http://www.roblox.com/asset/?id=9709149680"] = "15%",
    ["rbxassetid://9709149431"] = "100%",
    ["rbxassetid://9709149052"] = "75%",
    ["rbxassetid://9709143733"] = "50%",
    ["rbxassetid://9709150401"] = "25%",
    ["rbxassetid://9709149680"] = "15%"
}

local function GetStatusMoon()
    local sky = Lighting:FindFirstChildOfClass("Sky") or Lighting:FindFirstChild("Sky")
    if not sky or not sky.MoonTextureId or sky.MoonTextureId == "" then 
        return "0%" 
    end
    return Statusmoon[sky.MoonTextureId] or "0%"
end

local function Normalize(str) return string.lower((str or ""):gsub("%s+", "")) end

local function BuildTracking(trackingList, inventory)
    local owned = {}
    local function index(list)
        if list then
            for _, v in ipairs(list) do owned[Normalize(v)] = true end 
        end
    end
    index(inventory.Accessories) index(inventory.Swords) index(inventory.Guns) index(inventory.Fruits) index(inventory.Melee)

    local result = {}
    for _, name in ipairs(trackingList) do
        table.insert(result, { Name = name, Status = owned[Normalize(name)] and "Done" or "Working" })
    end
    return result
end

local function GetUpTime()
    local diff = os.time() - StartTime
    local hours = math.floor(diff / 3600)
    local minutes = math.floor((diff % 3600) / 60)
    local seconds = diff % 60
    return string.format("%02d Hours %02d Mins %02d Secs", hours, minutes, seconds)
end

-- ===================== DISCORD WEBHOOK MOTOR =====================
local function addSection(desc, title, list)
    if list and #list > 0 then
        desc = desc .. "**" .. title .. " (" .. tostring(#list) .. ")**\n```\n"
        for _, v in ipairs(list) do 
            desc = desc .. v .. "\n" 
        end
        desc = desc .. "```\n\n"
    end
    return desc
end

local hasSentFirst = false

local function SafeSendDiscord()
    if not http or not Player.Team then return false end

    local playerInfo = GetPlayerInfo()
    if not playerInfo then return false end

    local inv = ScanInventory()
    
    -- Retry nếu chưa lấy được danh sách item
    local totalItems = #inv.Fruits + #inv.Swords + #inv.Guns + #inv.Accessories + #inv.Materials + #inv.Melee
    if totalItems == 0 then
        task.wait(2)
        inv = ScanInventory()
    end

    local moonStatus = GetStatusMoon()
    local tracking = BuildTracking(TRACK_ITEMS, inv)

    local desc = ""
    desc = desc .. "**PLAYER INFO**\n```\n"
    desc = desc .. "Username : " .. playerInfo.Username .. "\n"
    desc = desc .. "UserId : " .. playerInfo.UserId .. "\n"
    desc = desc .. "Level : " .. playerInfo.Level .. "\n"
    desc = desc .. "Beli : " .. FormatNumber(playerInfo.Beli) .. "\n"
    desc = desc .. "Fragment : " .. FormatNumber(playerInfo.Fragments) .. "\n"
    desc = desc .. "Race : " .. playerInfo.Race .. "\n"
    desc = desc .. "Devil : " .. (playerInfo.DevilFruit or "None") .. " [Mas: " .. tostring(playerInfo.MasteryDevilFruit or 0) .. "]\n"
    desc = desc .. "Moon : " .. moonStatus .. "\n"
    local team = Player.Team and Player.Team.Name
    desc = desc .. ((team == "Pirates") and "Bounty" or "Honor") .. " : " .. FormatNumber(GetWantedBeli()) .. "\n"
    desc = desc .. "```\n\n"
    
    desc = addSection(desc, "RACE", inv.Race)
    desc = addSection(desc, "MELEE", inv.Melee)
    desc = addSection(desc, "FRUITS", inv.Fruits)
    desc = addSection(desc, "SWORDS", inv.Swords)
    desc = addSection(desc, "GUNS", inv.Guns)
    desc = addSection(desc, "ACCESSORIES", inv.Accessories)
    desc = addSection(desc, "MATERIALS", inv.Materials)
    desc = addSection(desc, "MISC", inv.Misc)
    
    if tracking and #tracking > 0 then
        local trackStr = "**PROGRESS TRACKING**\n```\n"
        for _, t in ipairs(tracking) do 
            trackStr = trackStr .. t.Name .. " : " .. t.Status .. "\n" 
        end
        trackStr = trackStr .. "```\n"
        
        if #desc + #trackStr < 3900 then
            desc = desc .. trackStr
        end
    end

    local sendSuccess = false
    pcall(function()
        http({
            Url = WEBHOOK,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({
                username = "Window XP True V2",
                embeds = {{
                    title = "JobId: " .. playerInfo.JobId .. "\nPlaceId: " .. playerInfo.PlaceId,
                    description = desc,
                    color = math.random(0, 16777215),
                    footer = { text = "HoangLamx • " .. os.date("%H:%M %d/%m/%y") }
                }}
            })
        })
        sendSuccess = true
    end)

    return sendSuccess
end

-- ===================== GUI ENGINE =====================
local PlayerGui = Player:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("TrueV2_NewHub") then PlayerGui.TrueV2_NewHub:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TrueV2_NewHub"
ScreenGui.Parent = PlayerGui
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

local BlurBackground = Instance.new("Frame")
BlurBackground.Size = UDim2.new(1, 0, 1, 0)
BlurBackground.BackgroundColor3 = Color3.fromRGB(5, 10, 15)
BlurBackground.BackgroundTransparency = 0.45
BlurBackground.ZIndex = 1
BlurBackground.Parent = ScreenGui

local ClientBlur = Lighting:FindFirstChild("TrueV2_BlurEffect")
if not ClientBlur then
    ClientBlur = Instance.new("BlurEffect")
    ClientBlur.Name = "TrueV2_BlurEffect"
    ClientBlur.Size = 24
    ClientBlur.Parent = Lighting
end

local function SetBlurState(active)
    ClientBlur.Enabled = active
    BlurBackground.Visible = active
end

local MiniIcon = Instance.new("TextButton")
MiniIcon.Size = UDim2.new(0, 35, 0, 35)
MiniIcon.Position = UDim2.new(0, 15, 0, 70)
MiniIcon.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
MiniIcon.Text = "XP"
MiniIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
MiniIcon.Font = Enum.Font.GothamBold
MiniIcon.TextSize = 13
MiniIcon.Visible = false
MiniIcon.ZIndex = 999
MiniIcon.Parent = ScreenGui
Instance.new("UICorner", MiniIcon).CornerRadius = UDim.new(1, 0)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 480)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 23, 30)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ZIndex = 2
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 24)
MainCorner.Parent = MainFrame

local Shadow = Instance.new("Frame")
Shadow.Name = "IntegratedShadow"
Shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Shadow.BackgroundTransparency = 0.55
Shadow.BorderSizePixel = 0
Shadow.Size = UDim2.new(1, 12, 1, 12)
Shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
Shadow.ZIndex = 1
Shadow.Parent = MainFrame

local ShadowCorner = Instance.new("UICorner")
ShadowCorner.CornerRadius = UDim.new(0, 28)
ShadowCorner.Parent = Shadow

local ResizeGrip = Instance.new("TextButton")
ResizeGrip.Name = "ResizeGrip"
ResizeGrip.Size = UDim2.new(0, 20, 0, 20)
ResizeGrip.Position = UDim2.new(1, -20, 1, -20)
ResizeGrip.BackgroundTransparency = 1
ResizeGrip.Text = "◢"
ResizeGrip.TextColor3 = Color3.fromRGB(0, 180, 160)
ResizeGrip.Font = Enum.Font.GothamBold
ResizeGrip.TextSize = 14
ResizeGrip.ZIndex = 10
ResizeGrip.Parent = MainFrame

local UserInputService = game:GetService("UserInputService")
local resizing = false
local dragStart, startSize

ResizeGrip.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        dragStart = input.Position
        startSize = MainFrame.Size
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                resizing = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local newWidth = math.clamp(startSize.X.Offset + delta.X, 320, 700)
        local newHeight = math.clamp(startSize.Y.Offset + delta.Y, 360, 800)
        MainFrame.Size = UDim2.new(0, newWidth, 0, newHeight)
    end
end)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 260, 0, 25)
Title.Position = UDim2.new(0, 20, 0, 16)
Title.BackgroundTransparency = 1
Title.Text = "HoangLamx"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextColor3 = Color3.fromRGB(240, 240, 240)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 3
Title.Parent = MainFrame

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(0, 260, 0, 15)
Subtitle.Position = UDim2.new(0, 20, 0, 36)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "CONCHOHAI"
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextSize = 11
Subtitle.TextColor3 = Color3.fromRGB(0, 180, 160)
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.ZIndex = 3
Subtitle.Parent = MainFrame

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -75, 0, 18)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 140)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.ZIndex = 3
MinimizeBtn.Parent = MainFrame
Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -40, 0, 18)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.ZIndex = 3
CloseBtn.Parent = MainFrame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    SetBlurState(false)
    MiniIcon.Visible = true
end)

MiniIcon.MouseButton1Click:Connect(function()
    MiniIcon.Visible = false
    MainFrame.Visible = true
    SetBlurState(true)
end)

CloseBtn.MouseButton1Click:Connect(function()
    SetBlurState(false)
    if ClientBlur then ClientBlur:Destroy() end
    ScreenGui:Destroy()
end)

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, -30, 1, -80)
ContentScroll.Position = UDim2.new(0, 15, 0, 68)
ContentScroll.BackgroundTransparency = 1
ContentScroll.BorderSizePixel = 0
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 160)
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.ZIndex = 3
ContentScroll.Parent = MainFrame

local MainLayout = Instance.new("UIListLayout")
MainLayout.SortOrder = Enum.SortOrder.LayoutOrder
MainLayout.Padding = UDim.new(0, 12)
MainLayout.Parent = ContentScroll

local ScrollPadding = Instance.new("UIPadding")
ScrollPadding.PaddingBottom = UDim.new(0, 25)
ScrollPadding.Parent = ContentScroll

MainLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ContentScroll.CanvasSize = UDim2.new(0, 0, 0, MainLayout.AbsoluteContentSize.Y + 30)
end)

local function createSectionHeader(titleText, order)
    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 20)
    header.BackgroundTransparency = 1
    header.Text = titleText
    header.Font = Enum.Font.GothamBold
    header.TextSize = 11
    header.TextColor3 = Color3.fromRGB(0, 180, 160)
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.LayoutOrder = order
    header.ZIndex = 3
    header.Parent = ContentScroll
    return header
end

createSectionHeader("LIVE OVERVIEW", 1)

local GridOverview = Instance.new("Frame")
GridOverview.Size = UDim2.new(1, 0, 0, 100)
GridOverview.BackgroundTransparency = 1
GridOverview.LayoutOrder = 2
GridOverview.ZIndex = 3
GridOverview.Parent = ContentScroll

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.31, 0, 0, 44)
GridLayout.CellPadding = UDim2.new(0.02, 0, 0, 8)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = GridOverview

local function createLiveBox(labelName, order)
    local box = Instance.new("Frame")
    box.BackgroundColor3 = Color3.fromRGB(20, 30, 38)
    box.BackgroundTransparency = 0.2
    box.LayoutOrder = order
    box.ZIndex = 3
    box.Parent = GridOverview
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)
    pad.Parent = box

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 0, 12)
    t.BackgroundTransparency = 1
    t.Text = string.upper(labelName)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 8
    t.TextColor3 = Color3.fromRGB(110, 125, 135)
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.ZIndex = 4
    t.Parent = box

    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(1, 0, 1, -12)
    v.Position = UDim2.new(0, 0, 0, 12)
    v.BackgroundTransparency = 1
    v.Text = "Loading..."
    v.Font = Enum.Font.GothamBold
    v.TextSize = 12
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Left
    v.ZIndex = 4
    v.Parent = box
    return v
end

local GuiBeli      = createLiveBox("Beli", 1)
local GuiFragments = createLiveBox("Fragments", 2)
local GuiBounty    = createLiveBox("Bounty / Honor", 3)
local GuiLevel     = createLiveBox("Level", 4)
local GuiRace      = createLiveBox("Race Status", 5)
local GuiMoon      = createLiveBox("Moon Texture", 6)

local TrackContainer = Instance.new("Frame")
TrackContainer.Size = UDim2.new(1, 0, 0, 44)
TrackContainer.BackgroundColor3 = Color3.fromRGB(20, 30, 38)
TrackContainer.BackgroundTransparency = 0.2
TrackContainer.LayoutOrder = 3
TrackContainer.ZIndex = 3
TrackContainer.Parent = ContentScroll
Instance.new("UICorner", TrackContainer).CornerRadius = UDim.new(0, 12)

local trackPad = Instance.new("UIPadding")
trackPad.PaddingLeft = UDim.new(0, 10)
trackPad.PaddingRight = UDim.new(0, 10)
trackPad.PaddingTop = UDim.new(0, 6)
trackPad.PaddingBottom = UDim.new(0, 6)
trackPad.Parent = TrackContainer

local trackTitle = Instance.new("TextLabel")
trackTitle.Size = UDim2.new(1, 0, 0, 12)
trackTitle.BackgroundTransparency = 1
trackTitle.Text = "TRACK ITEM"
trackTitle.Font = Enum.Font.GothamBold
trackTitle.TextSize = 8
trackTitle.TextColor3 = Color3.fromRGB(110, 125, 135)
trackTitle.TextXAlignment = Enum.TextXAlignment.Left
trackTitle.ZIndex = 4
trackTitle.Parent = TrackContainer

local GuiTrackItem = Instance.new("TextLabel")
GuiTrackItem.Size = UDim2.new(1, 0, 1, -12)
GuiTrackItem.Position = UDim2.new(0, 0, 0, 12)
GuiTrackItem.BackgroundTransparency = 1
GuiTrackItem.Text = "None"
GuiTrackItem.Font = Enum.Font.GothamBold
GuiTrackItem.TextSize = 12
GuiTrackItem.TextColor3 = Color3.fromRGB(255, 255, 255)
GuiTrackItem.TextXAlignment = Enum.TextXAlignment.Left
GuiTrackItem.ZIndex = 4
GuiTrackItem.Parent = TrackContainer

createSectionHeader("AUTOMATION MATRIX", 4)

local GridMatrix = Instance.new("Frame")
GridMatrix.Size = UDim2.new(1, 0, 0, 60)
GridMatrix.BackgroundTransparency = 0.2
GridMatrix.BackgroundColor3 = Color3.fromRGB(20, 30, 38)
GridMatrix.LayoutOrder = 5
GridMatrix.ZIndex = 3
GridMatrix.Parent = ContentScroll
Instance.new("UICorner", GridMatrix).CornerRadius = UDim.new(0, 14)

local pad2 = Instance.new("UIPadding")
pad2.PaddingLeft = UDim.new(0, 12)
pad2.PaddingRight = UDim.new(0, 12)
pad2.PaddingTop = UDim.new(0, 10)
pad2.PaddingBottom = UDim.new(0, 10)
pad2.Parent = GridMatrix

local MatrixLayout = Instance.new("UIGridLayout")
MatrixLayout.CellSize = UDim2.new(0.48, 0, 0, 18)
MatrixLayout.CellPadding = UDim2.new(0.02, 0, 0, 6)
MatrixLayout.SortOrder = Enum.SortOrder.LayoutOrder
MatrixLayout.Parent = GridMatrix

local function createMatrixDot(dotName, order)
    local dot = Instance.new("TextLabel")
    dot.BackgroundTransparency = 1
    dot.Text = "●  " .. dotName
    dot.Font = Enum.Font.GothamBold
    dot.TextSize = 11
    dot.TextColor3 = Color3.fromRGB(120, 130, 140)
    dot.TextXAlignment = Enum.TextXAlignment.Left
    dot.LayoutOrder = order
    dot.ZIndex = 4
    dot.Parent = GridMatrix
    return dot
end

local MatrixBuso = createMatrixDot("AUTO BUSO [ON]", 1)
local MatrixTeam = createMatrixDot("TEAM: MARINES", 2)
local MatrixAFK  = createMatrixDot("ANTI-AFK ACTIVE [ON]", 3)

createSectionHeader("SESSION TELEMETRY", 7)

local function createTelemetryCard(order)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 32)
    card.BackgroundColor3 = Color3.fromRGB(20, 30, 38)
    card.BackgroundTransparency = 0.2
    card.LayoutOrder = order
    card.ZIndex = 3
    card.Parent = ContentScroll
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = card

    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1, 0, 1, 0)
    line.BackgroundTransparency = 1
    line.Font = Enum.Font.Code
    line.TextSize = 11
    line.TextColor3 = Color3.fromRGB(200, 210, 220)
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.ZIndex = 4
    line.Parent = card
    return line
end

local TelemetryUpTime = createTelemetryCard(8)
local TelemetryFruit  = createTelemetryCard(9)

local Footer = Instance.new("TextLabel")
Footer.Size = UDim2.new(1, 0, 0, 20)
Footer.BackgroundTransparency = 1
Footer.Text = "True V2 UI System Engine • Stable Run"
Footer.Font = Enum.Font.Gotham
Footer.TextSize = 10
Footer.TextColor3 = Color3.fromRGB(60, 75, 85)
Footer.TextXAlignment = Enum.TextXAlignment.Center
Footer.LayoutOrder = 10
Footer.ZIndex = 3
Footer.Parent = ContentScroll

SetBlurState(true)

-- ===================== REAL-TIME DATA SYNCHRONIZATION =====================

local function DynamicSynchronizeUI()
    local ok, p = pcall(GetPlayerInfo)
    if not ok or not p then return end

    local m = GetStatusMoon()
    local inv = ScanInventory()
    local trackData = BuildTracking(TRACK_ITEMS, inv)

    GuiBeli.Text      = "$" .. FormatNumber(p.Beli)
    GuiFragments.Text = FormatNumber(p.Fragments)
    GuiBounty.Text    = FormatNumber(GetWantedBeli())
    GuiLevel.Text     = tostring(p.Level) .. (p.Level >= 2800 and " (MAX)" or "")
    GuiRace.Text      = p.Race
    GuiMoon.Text      = m

    if #trackData > 0 then
        local trackString = ""
        for i, t in ipairs(trackData) do
            trackString = trackString .. t.Name .. " (" .. t.Status .. ")"
            if i < #trackData then trackString = trackString .. ", " end
        end
        GuiTrackItem.Text = trackString
    else
        GuiTrackItem.Text = "None"
    end

    local char = Player.Character
    if char then
        if char:FindFirstChild("HasBuso") then
            MatrixBuso.Text = "●  AUTO BUSO [ON]"
            MatrixBuso.TextColor3 = Color3.fromRGB(0, 220, 150)
        else
            MatrixBuso.Text = "○  AUTO BUSO [OFF]"
            MatrixBuso.TextColor3 = Color3.fromRGB(120, 130, 140)
        end
    end

    if Player.Team ~= nil then
        MatrixTeam.Text = "●  TEAM: " .. string.upper(Player.Team.Name)
        MatrixTeam.TextColor3 = Color3.fromRGB(0, 220, 150)
    else
        MatrixTeam.Text = "○  TEAM: JOINING..."
        MatrixTeam.TextColor3 = Color3.fromRGB(240, 150, 40)
    end

    MatrixAFK.Text = "●  ANTI-AFK ACTIVE [ON]"
    MatrixAFK.TextColor3 = Color3.fromRGB(0, 220, 150)

    TelemetryUpTime.Text = "UP TIME: " .. GetUpTime()
    TelemetryFruit.Text  = "CURRENT DEVIL FRUIT: " .. tostring(p.DevilFruit) .. " [Mas: " .. tostring(p.MasteryDevilFruit or 0) .. "]"
end

-- ===================== INITIALIZATION & LOOPS =====================

task.spawn(function()
    ChooseTeam(Team)
    WaitUntilFullyLoaded()

    local lastGUI = 0
    local lastDiscord = 0

    RunService.Heartbeat:Connect(function()
        local now = os.time()

        if now - lastGUI >= GUI_REFRESH_RATE then
            lastGUI = now
            pcall(DynamicSynchronizeUI)
        end

        if Player.Team ~= nil then
            if not hasSentFirst then
                hasSentFirst = true
                lastDiscord = os.time()
                task.spawn(SafeSendDiscord)
            elseif now - lastDiscord >= DISCORD_REFRESH_RATE then
                lastDiscord = now
                task.spawn(SafeSendDiscord)
            end
        end
    end)
end)

-- ===================== CHARACTER FLOW =====================
local function OnCharacterAdded(char)
    task.spawn(function()
        repeat task.wait(0.5) until Player.Team ~= nil
        task.wait(1)
        AutoBuso()
    end)
end

if Player.Character then
    OnCharacterAdded(Player.Character)
end
Player.CharacterAdded:Connect(OnCharacterAdded)

-- ANTI AFK CORES
pcall(function()
    for _, v in pairs(getconnections(Player.Idled)) do
        v:Disable()
    end
end)
Player.Idled:Connect(function()
    game:GetService("VirtualUser"):Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    game:GetService("VirtualUser"):Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)
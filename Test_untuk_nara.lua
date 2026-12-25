--[[
    ============================================
    NarutoFreeUGC V3.0
    Dibuat oleh Nara fix oleh hafiy
    Auto Backstab + Auto Quiz + Auto Quest + Auto VIP
    ============================================
]]

local function functionValue(argument)
    if type(argument) ~= "function" then
        return false
    end

    if debug and type(debug.info) == "function" then
        local value, value2 = pcall(debug.info, argument, "s")
        if value and value2 and value2 ~= "" and value2 ~= "[C]" then
            return false
        end
    end

    if string and type(string.dump) == "function" and pcall(string.dump, argument) then
        return false
    end
    return true
end

if buffer and bit32 then
    local len = buffer.len
    local create = buffer.create
    local readu8 = buffer.readu8
    local writeu8 = buffer.writeu8
    local tostring2 = buffer.tostring
    local bxor = bit32.bxor

    if
        not (
            functionValue(len)
            and functionValue(create)
            and functionValue(readu8)
            and functionValue(writeu8)
            and functionValue(tostring2)
            and functionValue(bxor)
        )
    then
        error("Buffer primitive integrity check failed", 0)
    end
end

local setmetatable2 = setmetatable({}, { __mode = "v" })

local function functionValue2(argument)
    local value = setmetatable2[argument]
    if value ~= nil then
        return value
    end
    local value2

    if typeof and (typeof(game) == "Instance" or typeof(game) == "userdata") then
        local value3, value4 = pcall(function()
            local game2 = game
            return game2.FindService(game2, argument)
        end)

        if value3 and value4 then
            value2 = value4
        else
            local value5, value6 = pcall(function()
                local game2 = game
                return game2.GetService(game2, argument)
            end)

            if value5 and value6 then
                value2 = value6
            else
                local value7, value8 = pcall(function()
                    return game[argument]
                end)

                if value7 and value8 then
                    value2 = value8
                end
            end
        end
    end

    if value2 then
        setmetatable2[argument] = value2
    end

    return value2
end

local function functionValue3()
    local type2 = type
    local pcall2 = pcall
    local game2 = (type2(game) == "userdata" or typeof and typeof(game) == "Instance") and game
    if not game2 then
        return true
    end
    local getrawmetatable2 = type2(getrawmetatable) == "function" and getrawmetatable
        or type2(debug) == "table"
            and type2(debug.getmetatable) == "function"
            and debug.getmetatable

    if getrawmetatable2 then
        local value, value2 = pcall2(getrawmetatable2, game2)

        if value and type2(value2) == "table" and value2.__namecall then
            local __namecall = value2.__namecall

            if type2(__namecall) == "function" and debug and type2(debug.info) == "function" then
                local value3, value4 = pcall2(debug.info, __namecall, "s")
                if value3 and value4 ~= "[C]" then
                    return false
                end
            end
        end
    end

    return true
end

local function functionValue4(argument, ...)
    local pcall2 = pcall

    if not functionValue3() then
        local bindableEvent = Instance and Instance.new and Instance.new("BindableEvent")

        if bindableEvent then
            local function functionValue5(...)
                bindableEvent:Fire(...)
            end

            pcall2(functionValue5, ...)
        end

        return nil
    end

    if argument and argument.FireServer then
        return argument:FireServer(...)
    end
    return nil
end

local function functionValue5(argument, ...)
    if not functionValue3() then
        return nil
    end

    if argument and argument.InvokeServer then
        return argument:InvokeServer(...)
    end
    return nil
end

local function functionValue6(argument)
    return setmetatable({}, {
        __metatable = "locked",
        __index = function(argument2, argument3)
            if argument3 == "FireServer" then
                return function(argument4, ...)
                    return functionValue4(argument, ...)
                end
            end

            if argument3 == "InvokeServer" then
                return function(argument4, ...)
                    return functionValue5(argument, ...)
                end
            end

            return argument[argument3]
        end,
        __tostring = function()
            return tostring(argument)
        end,
    })
end

local getgenv2 = getgenv and getgenv() or _G

-- ============================================
-- BRANDING: Dibuat oleh Nara
-- ============================================
local AUTHOR = "Nara"
local SCRIPT_NAME = "NarutoFreeUGC"
local SCRIPT_VERSION = "3.0"

if getgenv2.NarutoFreeUGC and type(getgenv2.NarutoFreeUGC.Unload) == "function" then
    pcall(getgenv2.NarutoFreeUGC.Unload)
end

local Players = functionValue2("Players")
local Workspace = functionValue2("Workspace")
local ReplicatedStorage = functionValue2("ReplicatedStorage")
local MarketplaceService = functionValue2("MarketplaceService")
local CoreGui = functionValue2("CoreGui")
local UserInputService = functionValue2("UserInputService")
local RunService = functionValue2("RunService")
local TweenService = functionValue2("TweenService")
local VirtualUser = functionValue2("VirtualUser")
local HttpService = functionValue2("HttpService")
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui", 20)
local outfitShop = ReplicatedStorage:WaitForChild("OutfitShop", 15)
local redeemFreeUgc = outfitShop and outfitShop:WaitForChild("RedeemFreeUgc", 10)
local freeUgcStock = outfitShop and outfitShop:WaitForChild("FreeUgcStock", 10)
local dailyQuests = outfitShop and outfitShop:WaitForChild("DailyQuests", 10)
local freeVip = ReplicatedStorage:WaitForChild("FreeVip", 15)
local request2 = freeVip and freeVip:WaitForChild("Request", 10)
local jujutsuQuizState = ReplicatedStorage:WaitForChild("JujutsuQuizState", 15)

local function functionValue7()
    if type(gethui) == "function" then
        local value, value2 = pcall(gethui)
        if value and value2 then
            return value2
        end
    end

    if CoreGui then
        return CoreGui
    end
    return playerGui
end

local items = {
    Running = true,
    FarmMode = "Hybrid",
    AutoFarmSword = true,
    AutoQuiz = true,
    AutoQuests = true,
    AutoDailyReward = true,
    AutoFreeVip = true,
    AutoRedeemUGC = true,
    AntiAfk = true,
    UiCollapsed = false,
    CurrentShards = 0,
    RemainingStock = 50,
    TotalStock = 50,
    SwordKills = 0,
    QuizCorrect = 0,
    VipStatus = "Checking...",
    CurrentActivity = "Initializing V3 Shadow Assassin by Nara...",
    TargetName = "None",
    InitialShards = 0,
    StartTime = os.clock(),
    Author = AUTHOR,
    Version = SCRIPT_VERSION,
}

local function functionValue8()
    if writefile then
        local items2 = {
            FarmMode = items.FarmMode,
            AutoFarmSword = items.AutoFarmSword,
            AutoQuiz = items.AutoQuiz,
            AutoQuests = items.AutoQuests,
            AutoDailyReward = items.AutoDailyReward,
            AutoFreeVip = items.AutoFreeVip,
            AutoRedeemUGC = items.AutoRedeemUGC,
            AntiAfk = items.AntiAfk,
            UiCollapsed = items.UiCollapsed,
            _author = AUTHOR,
            _version = SCRIPT_VERSION,
        }

        pcall(writefile, "naruto_ugc_config.json", HttpService:JSONEncode(items2))
    end
end

local function functionValue9()
    if readfile and isfile and isfile("naruto_ugc_config.json") then
        local value, value2 = pcall(function()
            return HttpService:JSONDecode(readfile("naruto_ugc_config.json"))
        end)

        if value and type(value2) == "table" then
            for key, value3 in pairs(value2) do
                if items[key] ~= nil and key ~= "_author" and key ~= "_version" then
                    items[key] = value3
                end
            end
        end
    end
end

functionValue9()

local function functionValue10(lower)
    if type(lower) ~= "string" then
        return ""
    end
    lower = string.lower(lower)
    lower = string.gsub(lower, "[%?%.%,%!%'%\"%-%(%)]", " ")
    lower = string.gsub(lower, "%s+", " ")
    return string.gsub(lower, "^%s*(.-)%s*$", "%1")
end

local function functionValue11(argument)
    local items2 = {}
    local items3 = {}
    items3.what = true
    items3.who = true
    items3.which = true
    items3.where = true
    items3.how = true
    items3.is = true
    items3.are = true
    items3.was = true
    items3.were = true
    items3.the = true
    items3.a = true
    items3.an = true
    items3.of = true
    items3["in"] = true
    items3.at = true
    items3.to = true
    items3["for"] = true
    items3.from = true
    items3.does = true
    items3.did = true
    items3["do"] = true
    items3["and"] = true
    items3["or"] = true
    items3.called = true
    items3.name = true
    items3.series = true
    items3.start = true

    for index in string.gmatch(functionValue10(argument), "%S+") do
        if #index >= 3 and not items3[index] then
            table.insert(items2, index)
        end
    end

    return items2
end

local items2 = {
    ["what team are naruto, sasuke, and sakura assigned to"] = "Team 7",
    ["who leads team 7 at the start"] = "Kakashi",
    ["what is naruto's mother's name"] = "Kushina",
    ["what is naruto's father's name"] = "Minato",
    ["what is sakura's family name at the start of the series"] = "Haruno",
    ["what eye ability does hinata use"] = "Byakugan",
    ["what eye ability does sasuke use"] = "Sharingan",
    ["what eye ability is associated with the uchiha clan"] = "Sharingan",
    ["what does kakashi usually wear over his mouth"] = "A mask",
    ["what is the main target of the akatsuki in shippuden"] = "The Tailed Beasts",
    ["which beast is sealed inside naruto at the start"] = "Nine-Tails",
    ["what is the name of the nine-tailed fox"] = "Kurama",
    ["what is the nine-tails' name"] = "Kurama",
    ["what is the name of the eight-tails"] = "Gyuki",
    ["what is the name of the one-tail"] = "Shukaku",
    ["who was the first hokage"] = "Hashirama",
    ["who was the second hokage"] = "Tobirama",
    ["who was the third hokage"] = "Hiruzen",
    ["who was the fourth hokage"] = "Minato",
    ["who was the fifth hokage"] = "Tsunade",
    ["who was the sixth hokage"] = "Kakashi",
    ["who was the seventh hokage"] = "Naruto",
    ["who becomes the seventh hokage"] = "Naruto",
    ["what food does naruto love"] = "Ramen",
    ["what is naruto's favorite food"] = "Ramen",
    ["what village is naruto from"] = "Hidden Leaf",
    ["what village is gaara from"] = "Hidden Sand",
    ["which village does gaara lead"] = "Hidden Sand",
    ["what is the leader of the hidden sand called"] = "Kazekage",
    ["what village is killer bee from"] = "Hidden Cloud",
    ["what village is zabuza from"] = "Hidden Mist",
    ["what is naruto's signature jutsu"] = "Shadow Clone Jutsu",
    ["what jutsu lets naruto create copies of himself"] = "Shadow Clone Jutsu",
    ["what spinning chakra attack does naruto learn from jiraiya"] = "Rasengan",
    ["who taught naruto the rasengan"] = "Jiraiya",
    ["who taught sasuke the chidori"] = "Kakashi",
    ["what is the name of sasuke's brother"] = "Itachi",
    ["who is sasuke's older brother"] = "Itachi",
    ["who wiped out the uchiha clan"] = "Itachi",
    ["what clan possesses the byakugan"] = "Hyuga",
    ["what clan possesses the sharingan"] = "Uchiha",
    ["which group wears black cloaks with red clouds"] = "Akatsuki",
    ["what organization wears black cloaks with red clouds"] = "Akatsuki",
    ["who is the leader of the akatsuki"] = "Pain",
    ["what eye power did nagato possess"] = "Rinnegan",
    ["what does rock lee specialize in"] = "Taijutsu",
    ["who is rock lee's sensei"] = "Might Guy",
    ["who is neji hyuga's cousin"] = "Hinata",
    ["who becomes naruto's wife"] = "Hinata",
    ["what weapon does tenten specialize in"] = "Ninja Tools",
    ["what jutsu does shikamaru use"] = "Shadow Possession Jutsu",
    ["what game does shikamaru love to play"] = "Shogi",
    ["what does choji love to eat"] = "Chips",
    ["what is kiba's dog's name"] = "Akamaru",
    ["what is kiba's dog called"] = "Akamaru",
    ["who fights using sand"] = "Gaara",
    ["what does gaara carry on his back"] = "Sand",
    ["who killed the third hokage"] = "Orochimaru",
    ["who killed jiraiya"] = "Pain",
    ["who are the three legendary sannin"] = "Jiraiya, Tsunade, Orochimaru",
    ["what is tsunade's summoning animal"] = "Slug",
    ["what is jiraiya's summoning animal"] = "Toad",
    ["which of the legendary three is associated with snakes"] = "Orochimaru",
    ["who gave kakashi his sharingan"] = "Obito",
    ["who trains sakura in medical ninjutsu"] = "Tsunade",
    ["who uses explosive clay"] = "Deidara",
    ["who is naruto's first teacher"] = "Iruka",
    ["what is the currency of the naruto world"] = "Ryo",
    ["how many tails does the ten-tails have"] = "10",
    ["what is the lowest ninja rank"] = "Genin",
    ["what is the middle ninja rank"] = "Chunin",
    ["what rank is higher than chunin"] = "Jonin",
    ["what is the name of the test to become chunin"] = "Chunin Exams",
}

local function functionValue12()
    if readfile and isfile and isfile("naruto_quiz_db.json") then
        local value, value2 = pcall(function()
            return HttpService:JSONDecode(readfile("naruto_quiz_db.json"))
        end)

        if value and type(value2) == "table" then
            for key, value3 in pairs(value2) do
                items2[functionValue10(key)] = value3
            end
        end
    end
end

functionValue12()

local function functionValue13(argument, argument2)
    local value = functionValue10(argument)
    if value == "" or not argument2 or argument2 == "" then
        return
    end
    items2[value] = argument2

    if writefile then
        pcall(writefile, "naruto_quiz_db.json", HttpService:JSONEncode(items2))
    end
end

local items3 = {
    { "first hokage", "Hashirama" },
    { "second hokage", "Tobirama" },
    { "third hokage", "Hiruzen" },
    { "fourth hokage", "Minato" },
    { "fifth hokage", "Tsunade" },
    { "sixth hokage", "Kakashi" },
    { "seventh hokage", "Naruto" },
    { "sakura family", "Haruno" },
    { "sakura", "Haruno" },
    { "hinata", "Byakugan" },
    { "byakugan", "Hyuga" },
    { "sharingan", "Uchiha" },
    { "rinnegan", "Nagato" },
    { "ramen", "Ramen" },
    { "favorite food", "Ramen" },
    { "food", "Ramen" },
    { "taijutsu", "Rock Lee" },
    { "rock lee", "Taijutsu" },
    { "guy", "Might Guy" },
    { "sasuke brother", "Itachi" },
    { "older brother", "Itachi" },
    { "wiped out uchiha", "Itachi" },
    { "akatsuki", "Akatsuki" },
    { "nine tails", "Kurama" },
    { "fox", "Kurama" },
    { "father", "Minato" },
    { "mother", "Kushina" },
    { "chunin", "Chunin" },
    { "genin", "Genin" },
    { "jonin", "Jonin" },
    { "currency", "Ryo" },
    { "kakashi mask", "A mask" },
    { "mouth", "A mask" },
    { "dog", "Akamaru" },
    { "kiba", "Akamaru" },
    { "shogi", "Shogi" },
    { "chips", "Chips" },
    { "choji", "Chips" },
    { "shadow clone", "Shadow Clone Jutsu" },
    { "rasengan", "Rasengan" },
    { "chidori", "Chidori" },
    { "explosive clay", "Deidara" },
    { "sand", "Gaara" },
    { "kazekage", "Kazekage" },
    { "cloud", "Hidden Cloud" },
    { "sand village", "Hidden Sand" },
    { "mist", "Hidden Mist" },
    { "leaf", "Hidden Leaf" },
    { "snakes", "Orochimaru" },
    { "orochimaru", "Snake" },
    { "slug", "Slug" },
    { "tsunade summon", "Slug" },
    { "toad", "Toad" },
    { "jiraiya summon", "Toad" },
    { "killed jiraiya", "Pain" },
    { "killed third hokage", "Orochimaru" },
    { "ninja tools", "Ninja Tools" },
    { "tenten", "Ninja Tools" },
    { "neji cousin", "Hinata" },
    { "ten tails", "10" },
    { "tailed beasts", "The Tailed Beasts" },
    { "sealed inside", "Nine-Tails" },
    { "medical ninjutsu", "Tsunade" },
    { "wife", "Hinata" },
}

local function functionValue14(argument, argument2)
    local value = functionValue10(argument)
    local value2 = functionValue11(argument)

    for key, value3 in pairs(items2) do
        if functionValue10(key) == value then
            local value4 = functionValue10(value3)

            for index, value5 in ipairs(argument2) do
                local value6 = functionValue10(value5)
                if
                    value6 == value4
                    or string.find(value6, value4, 1, true)
                    or string.find(value4, value6, 1, true)
                then
                    return index, "Exact Match (" .. value5 .. ")"
                end
            end
        end
    end

    local number = 0
    local number2 = 1
    local text = "Default Guess"

    for key2, value7 in pairs(items2) do
        local value8 = functionValue11(key2)
        local number3 = 0

        for _, value9 in ipairs(value2) do
            for _, value10 in ipairs(value8) do
                if value9 == value10 then
                    number3 = number3 + 1
                    break
                end
            end
        end

        if number3 >= 2 then
            local value11 = functionValue10(value7)

            for index2, value12 in ipairs(argument2) do
                local value13 = functionValue10(value12)
                local number4 = 0

                if value13 == value11 then
                    number4 = 10
                elseif
                    string.find(value13, value11, 1, true) or string.find(value11, value13, 1, true)
                then
                    number4 = 7
                end

                if number4 > 0 then
                    local value14 = number3 * 4 + number4

                    if number < value14 then
                        number = value14
                        number2 = index2
                        text = string.format(
                            "Fuzzy Overlap [%d words]: %s -> %s",
                            number3,
                            key2:sub(1, 15),
                            value12
                        )
                    end
                end
            end
        end
    end

    if number > 0 then
        return number2, text
    end

    for _, value15 in ipairs(items3) do
        local value16 = value15[1]
        local value17 = functionValue10(value15[2])

        if string.find(value, value16, 1, true) then
            for index3, value18 in ipairs(argument2) do
                local value19 = functionValue10(value18)
                if
                    value19 == value17
                    or string.find(value19, value17, 1, true)
                    or string.find(value17, value19, 1, true)
                then
                    return index3, string.format("Semantic Rule [%s -> %s]", value16, value18)
                end
            end
        end
    end

    return 1, "Default (Pad A)"
end

local function functionValue15()
    local character = localPlayer.Character
    if not character then
        return nil, nil, nil
    end
    return character,
        character:FindFirstChild("HumanoidRootPart"),
        character and character:FindFirstChild("Humanoid")
end

local function functionValue16(argument)
    local _, value, value2 = functionValue15()

    if value and value2 and value2.Health > 0 then
        value.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        value.CFrame = argument
        return true
    end

    return false
end

if items.AntiAfk then
    local idled = localPlayer.Idled

    local function functionValue17()
        if items.AntiAfk and items.Running then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end
    end

    idled:Connect(functionValue17)
end

local function functionValue18()
    local purchasePrompt = CoreGui:FindFirstChild("PurchasePrompt")

    if purchasePrompt then
        for _, value in ipairs(purchasePrompt:GetDescendants()) do
            if
                value:IsA("GuiButton")
                and (value.Name == "ConfirmButton" or value.Name:lower():find("buy") or value.Name
                    :lower()
                    :find("purchase") or value.Name:lower():find("ok"))
                and firesignal
            then
                firesignal(value.Activated)
            end
        end
    end
end

local descendantAdded = CoreGui.DescendantAdded

local function functionValue19(argument)
    if argument.Name == "PurchasePrompt" or argument.Name:lower():find("purchase") then
        task.wait(0.15)
        functionValue18()
    end
end

descendantAdded:Connect(functionValue19)
local vector3 = Vector3.new(-191, 14, 362.8)
local cFrame = CFrame.new(-191, 14, 350)
local cFrame2 = CFrame.new(-191, 14, 362.8)

local function functionValue20()
    local items4
    local number = 999

    for _, value in ipairs(Players:GetPlayers()) do
        if value ~= localPlayer then
            local character = value.Character
            local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
            local character2 = character
                and (character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso"))
            local humanoid = character and character:FindFirstChild("Humanoid")

            if
                humanoidRootPart
                and character2
                and humanoid
                and humanoid.Health > 0
                and not character:FindFirstChildOfClass("ForceField")
                and (humanoidRootPart.Position - vector3).Magnitude <= 52
                and number > humanoid.Health
            then
                number = humanoid.Health
                items4 = {
                    IsPlayer = true,
                    Name = value.Name,
                    Hrp = humanoidRootPart,
                    Torso = character2,
                    Hum = humanoid,
                }
            end
        end
    end

    if items4 then
        return items4
    end
    local swordFightBot = Workspace:FindFirstChild("SwordFightBot")
    local humanoidRootPart2 = swordFightBot and swordFightBot:FindFirstChild("HumanoidRootPart")
    local swordFightBot2 = swordFightBot
        and (swordFightBot:FindFirstChild("Torso") or swordFightBot:FindFirstChild("UpperTorso"))
    local humanoid2 = swordFightBot and swordFightBot:FindFirstChild("Humanoid")
    if
        swordFightBot
        and humanoidRootPart2
        and swordFightBot2
        and humanoid2
        and humanoid2.Health > 0
        and swordFightBot2:IsDescendantOf(Workspace)
    then
        return {
            Name = "SwordFightBot",
            IsPlayer = false,
            Hrp = humanoidRootPart2,
            Torso = swordFightBot2,
            Hum = humanoid2,
        }
    end
    return nil
end

-- ============================================
-- PERBAIKAN: Helper firetouchinterest dengan fallback
-- ============================================
local function safeFireTouch(partA, partB, state)
    if type(firetouchinterest) == "function" then
        pcall(firetouchinterest, partA, partB, state)
        return true
    end
    if type(getdescendants) == "function" then
        local ok = pcall(function()
            if not partA:FindFirstChildOfClass("TouchInterest") then
                local a = Instance.new("TouchInterest")
                a.Parent = partA
            end
            if not partB:FindFirstChildOfClass("TouchInterest") then
                local b = Instance.new("TouchInterest")
                b.Parent = partB
            end
        end)
        return ok
    end
    return false
end

-- ============================================
-- PERBAIKAN: Auto Sword
-- ============================================
local lastAttackTime = 0
local ATTACK_COOLDOWN = 0.15

local function functionValue21()
    local character, hrp, humanoid = functionValue15()
    if not (character and hrp and humanoid and humanoid.Health > 0) then
        return
    end

    if humanoid.Health < 50 then
        items.CurrentActivity =
            string.format("Health Guard: Retreat (%d HP)...", math.floor(humanoid.Health))
        hrp.CFrame = CFrame.new(-191, 35, 362)
        task.wait(0.3)
        return
    end

    if os.clock() - lastAttackTime < ATTACK_COOLDOWN then
        return
    end

    local sword = character:FindFirstChild("Sword")
        or localPlayer.Backpack:FindFirstChild("Sword")

    if not sword then
        items.CurrentActivity = "No Sword found — waiting..."
        return
    end

    local target = functionValue20()

    if not target then
        if (hrp.Position - vector3).Magnitude > 10 then
            functionValue16(cFrame2)
        end
        items.TargetName = "None"
        items.CurrentActivity = "In Arena: Scanning for next opponent..."
        return
    end

    if
        not target.Hrp
        or not target.Torso
        or not target.Hum
        or target.Hum.Health <= 0
        or not target.Torso:IsDescendantOf(Workspace)
    then
        items.TargetName = "None"
        return
    end

    items.TargetName = target.Name

    if sword.Parent ~= character then
        sword.Parent = character
        task.wait(0.08)
    end

    local behindCFrame = target.Hrp.CFrame * CFrame.new(0, 0.2, 2.6)
    hrp.CFrame = CFrame.lookAt(behindCFrame.Position, target.Torso.Position)
    hrp.AssemblyLinearVelocity = target.Hrp.AssemblyLinearVelocity

    local dist = (hrp.Position - target.Torso.Position).Magnitude
    if dist > 8 then
        items.CurrentActivity = string.format("Too far from %s (%.1f studs)", target.Name, dist)
        return
    end

    local handle = sword:FindFirstChild("Handle")
    for i = 1, 2 do
        if target.Hum.Health <= 0 then
            break
        end
        if not target.Torso:IsDescendantOf(Workspace) then
            break
        end

        pcall(function()
            sword:Activate()
        end)

        if handle and handle:IsDescendantOf(Workspace) then
            safeFireTouch(handle, target.Torso, 0)
            task.wait(0.02)
            safeFireTouch(handle, target.Torso, 1)
        end

        task.wait(0.03)
    end

    lastAttackTime = os.clock()

    local label = target.IsPlayer and "Player [20 Shards]" or "Bot [10 Shards]"
    items.CurrentActivity = string.format(
        "Backstab %s: %s (HP: %d)",
        label,
        target.Name,
        math.floor(target.Hum.Health)
    )
end

-- ============================================
-- PERBAIKAN: Auto Quiz
-- ============================================
local items4 = {}
items4[1] = Workspace:FindFirstChild("JujutsuQuiz")
    and Workspace.JujutsuQuiz:FindFirstChild("AnswerPad1")
items4[2] = Workspace:FindFirstChild("JujutsuQuiz")
    and Workspace.JujutsuQuiz:FindFirstChild("AnswerPad2")
items4[3] = Workspace:FindFirstChild("JujutsuQuiz")
    and Workspace.JujutsuQuiz:FindFirstChild("AnswerPad3")
local text = ""
local text2 = ""
local lastPadTouch = 0
local PAD_TOUCH_COOLDOWN = 0.25
local lastQuizQuestion = ""

local function refreshPads()
    local quiz = Workspace:FindFirstChild("JujutsuQuiz")
    if quiz then
        for i = 1, 3 do
            items4[i] = quiz:FindFirstChild("AnswerPad" .. i)
        end
    end
end

local function functionValue22()
    local snapshot = jujutsuQuizState and jujutsuQuizState:GetAttribute("Snapshot")
    if not snapshot or type(snapshot) ~= "string" or snapshot == "" then
        return false
    end

    local ok, data = pcall(function()
        return HttpService:JSONDecode(snapshot)
    end)

    if not ok or type(data) ~= "table" then
        return false
    end

    local phase = data.Phase or "Waiting"
    local question = data.Question or ""
    local answers = data.Answers or {}
    local correct = data.Correct or 0

    if
        phase == "Reveal"
        and correct > 0
        and question ~= ""
        and answers[correct]
    then
        if text2 ~= "Reveal" or text ~= question then
            functionValue13(question, answers[correct])
            text2 = "Reveal"
            text = question
            items.CurrentActivity = string.format(
                "Learned: %s -> %s",
                question:sub(1, 24),
                answers[correct]
            )
        end
        return true
    end

    if phase == "Question" and #answers == 3 then
        refreshPads()

        if question ~= lastQuizQuestion then
            lastQuizQuestion = question
            lastPadTouch = 0
        end

        local character, hrp, humanoid = functionValue15()
        if not (character and hrp and humanoid and humanoid.Health > 0) then
            return true
        end

        if os.clock() - lastPadTouch < PAD_TOUCH_COOLDOWN then
            return true
        end

        local padIndex, reason = functionValue14(question, answers)
        local pad = items4[padIndex]

        if not pad or not pad:IsDescendantOf(Workspace) then
            items.CurrentActivity = "Quiz: Pad not found!"
            return true
        end

        if localPlayer:GetAttribute("QuizAnswer") == padIndex then
            items.CurrentActivity = string.format(
                "Quiz: Already answered Pad %s",
                string.char(64 + padIndex)
            )
            return true
        end

        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        local topPos = pad.CFrame * CFrame.new(0, pad.Size.Y / 2 + 2.5, 0)
        hrp.CFrame = topPos

        task.wait(0.08)
        safeFireTouch(hrp, pad, 0)
        task.wait(0.03)
        safeFireTouch(hrp, pad, 1)
        lastPadTouch = os.clock()

        items.CurrentActivity = string.format(
            "Quiz: Answered Pad %s (%s)",
            string.char(64 + padIndex),
            reason
        )
        items.QuizCorrect = items.QuizCorrect + 1
        return true
    end

    return false
end

-- ============================================
-- Auto Quests / Daily / VIP / Redeem
-- ============================================
local lastQuestCheck = 0
local lastVipCheck = 0
local lastRedeemCheck = 0
local lastDailyCheck = 0

local function functionValue23()
    if not items.AutoQuests then
        return
    end
    if os.clock() - lastQuestCheck < 4 then
        return
    end
    lastQuestCheck = os.clock()

    if not dailyQuests then
        return
    end

    local ok, quests = pcall(function()
        return dailyQuests:GetAttribute("Quests") or dailyQuests:FindFirstChild("Quests")
    end)

    -- Fire claim / complete on any available remote-like children
    for _, child in ipairs(dailyQuests:GetChildren()) do
        if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
            local name = child.Name:lower()
            if name:find("claim") or name:find("complete") or name:find("reward") or name:find("finish") then
                pcall(function()
                    functionValue4(child)
                end)
                items.CurrentActivity = "Quest: Claiming " .. child.Name
            end
        end
    end

    -- Also try common attribute / method patterns
    pcall(function()
        if dailyQuests.ClaimAll then
            functionValue4(dailyQuests.ClaimAll)
        end
    end)
end

local function functionValue24()
    if not items.AutoDailyReward then
        return
    end
    if os.clock() - lastDailyCheck < 8 then
        return
    end
    lastDailyCheck = os.clock()

    local daily = ReplicatedStorage:FindFirstChild("DailyReward")
        or ReplicatedStorage:FindFirstChild("Daily")
        or outfitShop and outfitShop:FindFirstChild("DailyReward")

    if daily then
        for _, child in ipairs(daily:GetDescendants()) do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                local n = child.Name:lower()
                if n:find("claim") or n:find("reward") or n:find("collect") then
                    pcall(function()
                        functionValue4(child)
                    end)
                    items.CurrentActivity = "Daily: " .. child.Name
                end
            end
        end
    end
end

local function functionValue25()
    if not items.AutoFreeVip then
        return
    end
    if os.clock() - lastVipCheck < 6 then
        return
    end
    lastVipCheck = os.clock()

    if not request2 then
        items.VipStatus = "Remote missing"
        return
    end

    local ok = pcall(function()
        functionValue4(request2)
    end)
    if ok then
        items.VipStatus = "Requested"
        items.CurrentActivity = "Free VIP: Request sent"
    else
        items.VipStatus = "Failed"
    end
end

local function functionValue26()
    if not items.AutoRedeemUGC then
        return
    end
    if os.clock() - lastRedeemCheck < 5 then
        return
    end
    lastRedeemCheck = os.clock()

    if not redeemFreeUgc then
        return
    end

    -- stock check
    if freeUgcStock then
        local stock = freeUgcStock:GetAttribute("Stock")
            or freeUgcStock:GetAttribute("Remaining")
            or freeUgcStock.Value
        if type(stock) == "number" then
            items.RemainingStock = stock
            if stock <= 0 then
                items.CurrentActivity = "UGC: Out of stock"
                return
            end
        end
    end

    local ok = pcall(function()
        functionValue4(redeemFreeUgc)
    end)
    if ok then
        items.CurrentActivity = "UGC: Redeem fired"
    end
end

-- ============================================
-- Shards / stock polling
-- ============================================
local function functionValue27()
    local shards = localPlayer:GetAttribute("Shards")
        or localPlayer:GetAttribute("Shard")
        or (localPlayer:FindFirstChild("leaderstats") and localPlayer.leaderstats:FindFirstChild("Shards"))

    if shards then
        local val = type(shards) == "number" and shards or (shards.Value or 0)
        if items.InitialShards == 0 then
            items.InitialShards = val
        end
        items.CurrentShards = val
    end
end

-- ============================================
-- UI (minimal, Rayfield-free, pure Instance)
-- ============================================
local screenGui
local statusLabel
local toggleFrame

local function buildUI()
    local parent = functionValue7()
    if screenGui and screenGui.Parent then
        screenGui:Destroy()
    end

    screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NarutoFreeUGC_UI"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = parent

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.new(0, 280, 0, items.UiCollapsed and 36 or 320)
    main.Position = UDim2.new(0, 12, 0.5, -160)
    main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    main.BorderSizePixel = 0
    main.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = main

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 80, 100)
    stroke.Thickness = 1
    stroke.Parent = main

    local title = Instance.new("TextButton")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 36)
    title.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    title.BorderSizePixel = 0
    title.Text = string.format("%s v%s  |  %s", SCRIPT_NAME, SCRIPT_VERSION, AUTHOR)
    title.TextColor3 = Color3.fromRGB(220, 220, 230)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.Parent = main

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 8)
    titleCorner.Parent = title

    toggleFrame = Instance.new("Frame")
    toggleFrame.Name = "Body"
    toggleFrame.Size = UDim2.new(1, -12, 1, -44)
    toggleFrame.Position = UDim2.new(0, 6, 0, 40)
    toggleFrame.BackgroundTransparency = 1
    toggleFrame.Visible = not items.UiCollapsed
    toggleFrame.Parent = main

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 4)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = toggleFrame

    statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, 0, 0, 48)
    statusLabel.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    statusLabel.BorderSizePixel = 0
    statusLabel.Text = items.CurrentActivity
    statusLabel.TextColor3 = Color3.fromRGB(180, 200, 255)
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 11
    statusLabel.TextWrapped = true
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.LayoutOrder = 0
    statusLabel.Parent = toggleFrame

    local statusCorner = Instance.new("UICorner")
    statusCorner.CornerRadius = UDim.new(0, 4)
    statusCorner.Parent = statusLabel

    local function makeToggle(name, key, order)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 26)
        btn.BackgroundColor3 = items[key] and Color3.fromRGB(40, 90, 50) or Color3.fromRGB(50, 40, 40)
        btn.BorderSizePixel = 0
        btn.Text = string.format("[%s] %s", items[key] and "ON" or "OFF", name)
        btn.TextColor3 = Color3.fromRGB(230, 230, 230)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.LayoutOrder = order
        btn.Parent = toggleFrame

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 4)
        c.Parent = btn

        btn.MouseButton1Click:Connect(function()
            items[key] = not items[key]
            btn.Text = string.format("[%s] %s", items[key] and "ON" or "OFF", name)
            btn.BackgroundColor3 = items[key] and Color3.fromRGB(40, 90, 50) or Color3.fromRGB(50, 40, 40)
            functionValue8()
        end)
        return btn
    end

    makeToggle("Auto Sword / Backstab", "AutoFarmSword", 1)
    makeToggle("Auto Quiz", "AutoQuiz", 2)
    makeToggle("Auto Quests", "AutoQuests", 3)
    makeToggle("Auto Daily Reward", "AutoDailyReward", 4)
    makeToggle("Auto Free VIP", "AutoFreeVip", 5)
    makeToggle("Auto Redeem UGC", "AutoRedeemUGC", 6)
    makeToggle("Anti AFK", "AntiAfk", 7)

    local stopBtn = Instance.new("TextButton")
    stopBtn.Size = UDim2.new(1, 0, 0, 28)
    stopBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
    stopBtn.BorderSizePixel = 0
    stopBtn.Text = "UNLOAD SCRIPT"
    stopBtn.TextColor3 = Color3.fromRGB(255, 220, 220)
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.TextSize = 12
    stopBtn.LayoutOrder = 20
    stopBtn.Parent = toggleFrame

    local stopCorner = Instance.new("UICorner")
    stopCorner.CornerRadius = UDim.new(0, 4)
    stopCorner.Parent = stopBtn

    stopBtn.MouseButton1Click:Connect(function()
        items.Running = false
        if getgenv2.NarutoFreeUGC and getgenv2.NarutoFreeUGC.Unload then
            getgenv2.NarutoFreeUGC.Unload()
        end
    end)

    title.MouseButton1Click:Connect(function()
        items.UiCollapsed = not items.UiCollapsed
        toggleFrame.Visible = not items.UiCollapsed
        main.Size = UDim2.new(0, 280, 0, items.UiCollapsed and 36 or 320)
        functionValue8()
    end)
end

local function updateUI()
    if statusLabel and statusLabel.Parent then
        local elapsed = math.floor(os.clock() - items.StartTime)
        statusLabel.Text = string.format(
            "%s\nTarget: %s | Shards: %d (+%d) | Stock: %d\nVIP: %s | Quiz+: %d | t=%ds",
            items.CurrentActivity,
            items.TargetName,
            items.CurrentShards,
            items.CurrentShards - items.InitialShards,
            items.RemainingStock,
            items.VipStatus,
            items.QuizCorrect,
            elapsed
        )
    end
end

-- ============================================
-- Main loop
-- ============================================
local connections = {}

local function mainLoop()
    while items.Running do
        local ok, err = pcall(function()
            functionValue27()

            if items.AutoFarmSword then
                functionValue21()
            end

            if items.AutoQuiz then
                functionValue22()
            end

            functionValue23()
            functionValue24()
            functionValue25()
            functionValue26()
            functionValue18() -- purchase prompt auto-confirm
            updateUI()
        end)
        if not ok then
            items.CurrentActivity = "Loop error: " .. tostring(err):sub(1, 40)
        end
        task.wait(0.12)
    end
end

-- ============================================
-- Unload
-- ============================================
local function unload()
    items.Running = false
    for _, c in ipairs(connections) do
        pcall(function()
            c:Disconnect()
        end)
    end
    if screenGui then
        pcall(function()
            screenGui:Destroy()
        end)
    end
    getgenv2.NarutoFreeUGC = nil
    print("[NarutoFreeUGC] Unloaded by " .. AUTHOR)
end

getgenv2.NarutoFreeUGC = {
    Unload = unload,
    Items = items,
    Version = SCRIPT_VERSION,
    Author = AUTHOR,
}

-- boot
buildUI()
task.spawn(mainLoop)

print(string.format("[%s v%s] Loaded — by %s", SCRIPT_NAME, SCRIPT_VERSION, AUTHOR))

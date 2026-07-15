-- [[ V10 ALL SEAS FARM SCRIPT ]]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("BloxFruitsOfficialMasterV10") then
    PlayerGui:FindFirstChild("BloxFruitsOfficialMasterV10"):Destroy()
end

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = PlayerGui
ScreenGui.Name = "BloxFruitsOfficialMasterV10"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30,30,35)
MainFrame.Position = UDim2.new(0.5,-125,0.4,-60)
MainFrame.Size = UDim2.new(0,250,0,130)
MainFrame.Active = true
MainFrame.BorderSizePixel = 0

local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.Size = UDim2.new(0,250,0,40)
Title.BackgroundColor3 = Color3.fromRGB(20,20,25)
Title.Text = "MENU MASTER V10 ALL SEAS"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 14

local ToggleFarmBtn = Instance.new("TextButton")
ToggleFarmBtn.Parent = MainFrame
ToggleFarmBtn.Position = UDim2.new(0,25,0,65)
ToggleFarmBtn.Size = UDim2.new(0,200,0,45)
ToggleFarmBtn.BackgroundColor3 = Color3.fromRGB(230,50,50)
ToggleFarmBtn.Text = "BẬT CHẠY FARM TỰ ĐỘNG"
ToggleFarmBtn.TextColor3 = Color3.fromRGB(255,255,255)
ToggleFarmBtn.Font = Enum.Font.SourceSansBold
ToggleFarmBtn.TextSize = 13

-- Kéo thả menu
local dragging, dragInput, dragStart, startPos
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
RunService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)

-- Cấu hình
_G.LegitFarm = false
local TARGET_WEAPON = "Combat" -- ⚠️ Đổi đúng tên tool trong Backpack
local DEBUG_MODE = false
local lastAttack = 0

-- Quest logic Sea 1–3
local function getQuestInfo()
    local dataFolder = LocalPlayer:FindFirstChild("Data")
    if not dataFolder then return "BanditQuest1",1 end
    local levelObj = dataFolder:FindFirstChild("Level")
    local myLevel = levelObj and levelObj.Value or 0

    -- Sea 1 → Sea 3 (đã rút gọn, bạn copy đầy đủ phần 2 mình gửi trước)
    if myLevel < 10 then return "BanditQuest1",1
    elseif myLevel < 15 then return "JungleQuest",1
    -- ... (các mốc Sea 1–2 như phần 2)
    elseif myLevel >= 2475 and myLevel < 2550 then return "CookieQuest",2
    else return "BanditQuest1",1 end
end

-- Force equip weapon
local function forceEquipWeapon()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        if not char:FindFirstChild(TARGET_WEAPON) then
            char.Humanoid:UnequipTools()
            local serverPing = Stats.Network.ServerStatsItem["Ping"]:GetValue()/1000
            local currentPing = math.max(serverPing,0.05)
            local delayTime = math.clamp(currentPing,0.1,0.3)
            task.wait(delayTime)
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            if backpack then
                local tool = backpack:FindFirstChild(TARGET_WEAPON)
                if tool then char.Humanoid:EquipTool(tool) end
            end
        end
    end
end

-- Quest check
local function checkQuestTextDeep(instance)
    if instance:IsA("TextLabel") then
        if instance.Text == "" or instance.Text:find("Completed") then return true end
    end
    for _,child in pairs(instance:GetChildren()) do
        if checkQuestTextDeep(child) then return true end
    end
    return false
end

-- Auto stats
local function autoAddStats()
    local pointsObj = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Points")
    local points = pointsObj and pointsObj.Value or 0
    if points > 0 then
        ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint","Melee",math.floor(points/2))
        ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint","Defense",math.ceil(points/2))
    end
end

-- Auto chest
local function autoCollectChests()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    for _,chest in pairs(workspace:GetChildren()) do
        if chest:IsA("Part") and chest.Name:find("Chest") then
            if (char.HumanoidRootPart.Position - chest.Position).Magnitude < 150 then
                firetouchinterest(char.HumanoidRootPart,chest,0)
                firetouchinterest(char.HumanoidRootPart,chest,1)
            end
        end
    end
end

-- Vòng lặp farm
ToggleFarmBtn.MouseButton1Click:Connect(function()
    _G.LegitFarm = not _G.LegitFarm
    if _G.LegitFarm then
        ToggleFarmBtn.Text = "ĐANG CHẠY... (BẤM ĐỂ DỪNG)"
        ToggleFarmBtn.BackgroundColor3 = Color3.fromRGB(40,180,40)
        task.spawn(function()
            pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso") end)
            while _G.LegitFarm do
                task.wait(0.3)
                pcall(function()
                    local mainGui = LocalPlayer.PlayerGui:FindFirstChild("Main")
                    if not mainGui then return end
                    local questName,questId = getQuestInfo()
                    local questGui = mainGui:FindFirstChild("Quest")
                    local shouldStartQuest = not questGui or questGui.Visible==false
                    if questGui then shouldStartQuest = shouldStartQuest or checkQuestTextDeep(questGui) end
                    if shouldStartQuest then
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest",questName,questId)
                    end
                    forceEquipWeapon()
                    autoAddStats()
                    autoCollectChests()
                    local char = LocalPlayer.Character
                    local tool = char and char:FindFirstChildOfClass("Tool")
                    if tool and tool.Name==TARGET_WEAPON then
                        tool:Activate()
                        local currentTime = tick()
                        if currentTime - lastAttack >= 0.3 then
                            local remote = tool:FindFirstChild("RemoteEvent") or tool:FindFirstChild("Remote")
                            if remote then
                                pcall(function() remote:FireServer("Attack",1) end)
                            elseif DEBUG_MODE then
                                print("[System Log] Vũ khí thiếu RemoteEvent:",tool.Name)
                            end
                            lastAttack = currentTime
                        end
                    end
                end)
            end
        end)
    else
        ToggleFarmBtn.Text = "BẬT CHẠY FARM TỰ ĐỘNG"
        ToggleFarmBtn.BackgroundColor3 = Color3.fromRGB(230,50,50)
    end
end)

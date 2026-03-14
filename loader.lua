local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

-- SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- [[ REMOVE MOBILE TOGGLE BUTTON IF EXISTS ]]
task.spawn(function()
    local targetParent = gethui and gethui() or CoreGui
    if targetParent:FindFirstChild("PabloMobileToggle") then
        targetParent.PabloMobileToggle:Destroy()
    end
end)

-- [[ VARIABLES ]]
_G.SpeedWalk = false
_G.SpeedValue = 100
_G.Fly = false
_G.FlySpeed = 1
_G.InfiniteJump = false
_G.JumpPower = 50 
_G.Noclip = false
_G.InfiniteZoom = false
_G.FullBright = false
_G.PetESP = false
_G.AntiAFK = true 
_G.AntiDrown = false

_G.TargetTradePlayer = ""
_G.AutoSendTrade = false
_G.AutoAcceptTrade = false
_G.AutoPutItems = false
_G.AutoReadyTrade = false
_G.LastTradeItemCount = 0

_G.PetUUIDFeed = "PASTE_UUID_HERE"

-- [[ ANTI-AFK SYSTEM ]]
LocalPlayer.Idled:Connect(function()
    if _G.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- [[ HELPER FUNCTIONS ]]
local function StrongTP(pos)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.Velocity = Vector3.zero
        char.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
        char:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 0)))
    end
end

-- [[ WINDOW SETTINGS ]]
local Window = Fluent:CreateWindow({
    Title = "Pablo Script",
    SubTitle = "Catch and Tame",
    TabWidth = 110, 
    Size = UDim2.fromOffset(380, 260), 
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tabs = {
    CatchAndTame = Window:AddTab({ Title = "Catch and Tame", Icon = "map-pin" }), 
    AutoBuy = Window:AddTab({ Title = "Auto Buy", Icon = "shopping-cart" }), 
    AutoCollect = Window:AddTab({ Title = "Auto Collect", Icon = "coins" }), 
    AutoTrade = Window:AddTab({ Title = "Auto Trade", Icon = "arrow-right-left" }), 
    Movement = Window:AddTab({ Title = "Movement", Icon = "plane" }),
    Visuals = Window:AddTab({ Title = "Visuals", Icon = "eye" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

--------------------------------------------------------------------------------
-- TAB: CATCH AND TAME (TELEPORTS)
--------------------------------------------------------------------------------
Tabs.CatchAndTame:AddSection("Fast Teleports")

Tabs.CatchAndTame:AddButton({
    Title = "🚀 Teleport: Base",
    Description = "-56, 15, -2837",
    Callback = function()
        StrongTP(Vector3.new(-56, 15, -2837))
        Fluent:Notify({Title="Teleported", Content="Nasa Base ka na!", Duration=1.5})
    end
})

Tabs.CatchAndTame:AddButton({
    Title = "🌊 Teleport: Sea",
    Description = "11, -1174, -4975",
    Callback = function()
        StrongTP(Vector3.new(11, -1174, -4975))
        Fluent:Notify({Title="Teleported", Content="Nasa Sea ka na!", Duration=1.5})
    end
})

Tabs.CatchAndTame:AddButton({
    Title = "🐉 Teleport: Dragon",
    Description = "-3, 821, -3101",
    Callback = function()
        StrongTP(Vector3.new(-3, 821, -3101))
        Fluent:Notify({Title="Teleported", Content="Nasa Dragon ka na!", Duration=1.5})
    end
})

--------------------------------------------------------------------------------
-- TAB: AUTO BUY
--------------------------------------------------------------------------------
Tabs.AutoBuy:AddSection("Auto Buy Food & Items")

local buyItems = {
    {"Farmers Feed", 12},
    {"Enriched Feed", 19},
    {"Hay", 19},
    {"Bone", 4},
    {"Prime Feed", 3},
    {"Steak", 4},
    {"Nametag", 1}
}

for _, item in ipairs(buyItems) do
    local itemName = item[1]
    local amount = item[2]
    
    Tabs.AutoBuy:AddToggle("Buy_"..itemName, {Title = "🛒 Auto Buy: " .. itemName .. " (x" .. amount .. ")", Default = false}):OnChanged(function(v)
        _G["AutoBuy_"..itemName] = v
        if v then
            task.spawn(function()
                while _G["AutoBuy_"..itemName] do
                    pcall(function()
                        game:GetService("ReplicatedStorage").Packages._Index["sleitnick_knit@1.7.0"].knit.Services.FoodService.RE.BuyFood:FireServer(itemName, amount)
                    end)
                    task.wait(1)
                end
            end)
        end
    end)
end

--------------------------------------------------------------------------------
-- TAB: AUTO COLLECT & FEED
--------------------------------------------------------------------------------
Tabs.AutoCollect:AddSection("Auto Collect Cash")

Tabs.AutoCollect:AddToggle("AutoCollectCashRemotes", {Title = "💰 Auto Collect (Pad/Offline Cash)", Default = false}):OnChanged(function(v)
    _G.AutoCollectCashRemotes = v
    if v then
        task.spawn(function()
            while _G.AutoCollectCashRemotes do
                pcall(function()
                    game:GetService("ReplicatedStorage").Remotes.getOfflineCash:FireServer()
                    game:GetService("ReplicatedStorage").Remotes.collectAllPetCash:FireServer()
                end)
                task.wait(1) 
            end
        end)
    end
end)

Tabs.AutoCollect:AddToggle("AutoTouchPetCash", {Title = "🏃‍♂️ Auto Touch Pets (For Body Drops)", Default = false}):OnChanged(function(v)
    _G.AutoTouchPetCash = v
    if v then
        task.spawn(function()
            while _G.AutoTouchPetCash do
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local root = char.HumanoidRootPart
                    local pens = workspace:FindFirstChild("PlayerPens")
                    if pens then
                        for _, pen in pairs(pens:GetChildren()) do
                            local petsFolder = pen:FindFirstChild("Pets")
                            if petsFolder then
                                for _, pet in pairs(petsFolder:GetChildren()) do
                                    if pet:IsA("Model") then
                                        local touchPart = pet.PrimaryPart or pet:FindFirstChildWhichIsA("BasePart")
                                        if touchPart and firetouchinterest then
                                            firetouchinterest(root, touchPart, 0)
                                            task.wait()
                                            firetouchinterest(root, touchPart, 1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

Tabs.AutoCollect:AddSection("Pet Feeding")

Tabs.AutoCollect:AddInput("FeedUUIDInput", {
    Title = "Pet UUID (For Feeding)",
    Default = _G.PetUUIDFeed,
    Placeholder = "Paste UUID here...",
    Numeric = false,
    Finished = false,
    Callback = function(Value)
        _G.PetUUIDFeed = Value
    end
})

Tabs.AutoCollect:AddToggle("AutoFeedPet", {Title = "🍖 Auto Feed (Farmers Feed)", Default = false}):OnChanged(function(v)
    _G.AutoFeedPet = v
    if v then
        task.spawn(function()
            while _G.AutoFeedPet do
                pcall(function()
                    game:GetService("ReplicatedStorage").Packages._Index["sleitnick_knit@1.7.0"].knit.Services.FoodService.RF.FeedPet:InvokeServer("Farmers Feed", _G.PetUUIDFeed, 1)
                end)
                task.wait(2) 
            end
        end)
    end
end)

--------------------------------------------------------------------------------
-- TAB: AUTO TRADE
--------------------------------------------------------------------------------
Tabs.AutoTrade:AddSection("Target Settings")

Tabs.AutoTrade:AddInput("TradeTargetInput", {
    Title = "Target Player Username",
    Default = "",
    Placeholder = "Enter exact username...",
    Numeric = false,
    Finished = false,
    Callback = function(Value)
        _G.TargetTradePlayer = Value
    end
})

Tabs.AutoTrade:AddSection("Automations")

Tabs.AutoTrade:AddToggle("AutoSendTrade", {Title = "📤 Auto Send Trade", Default = false}):OnChanged(function(v)
    _G.AutoSendTrade = v
    if v then task.spawn(function() while _G.AutoSendTrade do if _G.TargetTradePlayer ~= "" then local target = Players:FindFirstChild(_G.TargetTradePlayer); if target then pcall(function() ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"):WaitForChild("Networking"):WaitForChild("RF/TradeSendTrade"):InvokeServer(target) end) end end; task.wait(2) end end) end
end)

Tabs.AutoTrade:AddToggle("AutoAcceptTrade", {Title = "📥 Auto Accept Incoming Trade", Default = false}):OnChanged(function(v)
    _G.AutoAcceptTrade = v
    if v then task.spawn(function() while _G.AutoAcceptTrade do if _G.TargetTradePlayer ~= "" then local target = Players:FindFirstChild(_G.TargetTradePlayer); if target then pcall(function() local userIdStr = tostring(target.UserId); ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"):WaitForChild("Networking"):WaitForChild("RF/TradeRespondToOffer"):InvokeServer(userIdStr, true) end) end end; task.wait(1) end end) end
end)

Tabs.AutoTrade:AddToggle("AutoPutItems", {Title = "🎒 Auto Put 9 Items (Any)", Default = false}):OnChanged(function(v)
    _G.AutoPutItems = v
    if v then task.spawn(function() while _G.AutoPutItems do pcall(function() local tools = LocalPlayer.Backpack:GetChildren(); local slot = 1; for _, tool in pairs(tools) do if tool:IsA("Tool") and slot <= 9 then local uuid = tool.Name; if tool:GetAttribute("UUID") then uuid = tool:GetAttribute("UUID") elseif tool:GetAttribute("id") then uuid = tool:GetAttribute("id") end; for _, val in pairs(tool:GetChildren()) do if val:IsA("StringValue") and string.len(val.Value) > 10 then uuid = val.Value end end; ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"):WaitForChild("Networking"):WaitForChild("RF/TradeSetSlotOffer"):InvokeServer(tostring(slot), uuid); slot = slot + 1; task.wait(0.1) end end; _G.LastTradeItemCount = slot - 1 end); task.wait(2) end end) end
end)

Tabs.AutoTrade:AddToggle("AutoReadyTrade", {Title = "✅ Auto Ready Trade", Default = false}):OnChanged(function(v)
    _G.AutoReadyTrade = v
    if v then task.spawn(function() while _G.AutoReadyTrade do pcall(function() local count = _G.LastTradeItemCount or 0; if count > 0 then ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"):WaitForChild("Networking"):WaitForChild("RE/Trading/TradeReadyTrade"):FireServer(true, count) end end); task.wait(1) end end) end
end)

Tabs.AutoTrade:AddButton({
    Title = "❌ Decline Current Trade",
    Callback = function()
        pcall(function() ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"):WaitForChild("Networking"):WaitForChild("RE/Trading/TradeDeclineTrade"):FireServer() end)
        Fluent:Notify({Title="Trade", Content="Trade Declined!", Duration=1})
    end
})

--------------------------------------------------------------------------------
-- TAB: MOVEMENT
--------------------------------------------------------------------------------
-- INFINITE OXYGEN (ANTI-DROWN BYPASS)
Tabs.Movement:AddToggle("AntiDrown", {Title="🤿 Infinite Oxygen (Anti-Drown)", Default=false}):OnChanged(function(v)
    _G.AntiDrown = v
    if v then
        task.spawn(function()
            while _G.AntiDrown do
                pcall(function()
                    -- Bypass sa SwimmingController para hindi mabawasan ang Oxygen
                    local swimController = LocalPlayer.PlayerScripts:FindFirstChild("Controllers") and LocalPlayer.PlayerScripts.Controllers:FindFirstChild("SwimmingHandler")
                    if swimController then
                        swimController.Disabled = true
                    end
                    
                    -- I-force ang Oxygen GUI na maging Puno (Visual)
                    local oxygenGui = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Torso") and LocalPlayer.Character.Torso:FindFirstChild("OxygenGui")
                    if oxygenGui and oxygenGui:FindFirstChild("Oxygen") and oxygenGui.Oxygen:FindFirstChild("Bar") then
                        oxygenGui.Oxygen.Bar.Size = UDim2.new(1, 0, 1, 0)
                    end
                end)
                task.wait(1)
            end
            
            -- Ibalik kung in-off
            pcall(function()
                local swimController = LocalPlayer.PlayerScripts:FindFirstChild("Controllers") and LocalPlayer.PlayerScripts.Controllers:FindFirstChild("SwimmingHandler")
                if swimController then swimController.Disabled = false end
            end)
        end)
    end
end)


-- NOCLIP
local NoclipToggle = Tabs.Movement:AddToggle("Noclip", {Title="👻 Noclip (Toggle)", Default=false})
NoclipToggle:OnChanged(function(v) _G.Noclip = v end)
Tabs.Movement:AddKeybind("NoclipKey", {Title="Noclip Key", Mode="Toggle", Default="T", Callback=function(v) if NoclipToggle then NoclipToggle:SetValue(v) end end})

RunService.Stepped:Connect(function()
    if _G.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

-- INFINITE JUMP
local InfJumpToggle = Tabs.Movement:AddToggle("InfJump", {Title="🐰 Infinite Jump (Toggle)", Default=false})
InfJumpToggle:OnChanged(function(v) _G.InfiniteJump = v end)
Tabs.Movement:AddKeybind("InfJumpKey", {Title="Infinite Jump Key", Mode="Toggle", Default="J", Callback=function(v) if InfJumpToggle then InfJumpToggle:SetValue(v) end end})
Tabs.Movement:AddSlider("JumpPower", {Title = "Jump Power Strength", Default = 50, Min = 10, Max = 300, Rounding = 1, Callback = function(v) _G.JumpPower = v end})

UserInputService.JumpRequest:Connect(function()
    if _G.InfiniteJump then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChild("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if hum and root then
                hum:ChangeState("Jumping")
                local vel = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(vel.X, _G.JumpPower, vel.Z)
            end
        end
    end
end)

-- SPEED WALK
local SpeedToggle = Tabs.Movement:AddToggle("SpeedToggle", {Title="🏃 Speed Walk (Toggle)", Default=false})
SpeedToggle:OnChanged(function(v) _G.SpeedWalk=v end)
Tabs.Movement:AddKeybind("SpeedKey", {Title="Speed Key", Mode="Toggle", Default="R", Callback=function(v) if SpeedToggle then SpeedToggle:SetValue(v) end end})
Tabs.Movement:AddSlider("SpeedSlider", {Title="Speed Amount", Default=100, Min=16, Max=2000, Rounding=1, Callback=function(v) _G.SpeedValue=v end})

RunService.RenderStepped:Connect(function(dt) 
    if _G.SpeedWalk and LocalPlayer.Character then 
        local h=LocalPlayer.Character:FindFirstChild("Humanoid")
        local r=LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if h and r and h.MoveDirection.Magnitude>0 then 
            r.CFrame=r.CFrame+(h.MoveDirection*(_G.SpeedValue*dt)) 
        end 
    end 
end)

-- FLY MODE (FIXED WITH INVISIBLE PLATFORM)
local flyPlatform = Instance.new("Part")
flyPlatform.Size = Vector3.new(10, 1, 10)
flyPlatform.Transparency = 1
flyPlatform.Anchored = true
flyPlatform.CanCollide = true

local FlyToggle = Tabs.Movement:AddToggle("FlyToggle", {Title="✈️ Fly Mode (Toggle)", Default=false})
FlyToggle:OnChanged(function(v) 
    _G.Fly=v
    local char=LocalPlayer.Character
    if char then 
        local root=char:FindFirstChild("HumanoidRootPart")
        if root and not v then 
            root.AssemblyLinearVelocity=Vector3.zero 
            flyPlatform.Parent = nil
        end 
    end 
end)
Tabs.Movement:AddKeybind("FlyKey", {Title="Fly Key", Mode="Toggle", Default="F", Callback=function(v) if FlyToggle then FlyToggle:SetValue(v) end end})
Tabs.Movement:AddSlider("FlySpeedSlider", {Title="Fly Speed", Default=1, Min=0.1, Max=5, Rounding=1, Callback=function(v) _G.FlySpeed=v end})

RunService.RenderStepped:Connect(function() 
    if _G.Fly and LocalPlayer.Character then 
        local root=LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hum=LocalPlayer.Character:FindFirstChild("Humanoid")
        if root and hum then 
            flyPlatform.Parent = Workspace
            flyPlatform.CFrame = root.CFrame * CFrame.new(0, -3.5, 0)
            
            root.AssemblyLinearVelocity=Vector3.zero
            root.AssemblyAngularVelocity=Vector3.zero
            local speed=_G.FlySpeed*50
            local moveVector=Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector=moveVector+Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector=moveVector-Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector=moveVector-Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector=moveVector+Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVector=moveVector+Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveVector=moveVector-Vector3.new(0,1,0) end
            if moveVector.Magnitude>0 then moveVector=moveVector.Unit*speed end
            root.CFrame=root.CFrame+(moveVector*RunService.RenderStepped:Wait())
            hum:ChangeState(Enum.HumanoidStateType.Physics) 
        end 
    elseif LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and not _G.Fly and LocalPlayer.Character.Humanoid:GetState()==Enum.HumanoidStateType.Physics then 
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        flyPlatform.Parent = nil
    end 
end)

--------------------------------------------------------------------------------
-- TAB: VISUALS (ESP & DUPE)
--------------------------------------------------------------------------------
Tabs.Visuals:AddSection("Target Pet ESP")

Tabs.Visuals:AddToggle("PetESP", {Title="✨ ESP: Target Pets (UUIDs)", Default=false}):OnChanged(function(v)
    _G.PetESP = v
    if v then
        task.spawn(function()
            local targetUUIDs = {
                "74b6d47e-99bf-4dfd-8dde-5ee9073cebc0",
                "bf4b8c39-5ebc-4bf1-ab03-33d20efb4aff"
            }
            
            local function CreateESP(obj, textName)
                if not obj:FindFirstChild("PabloTargetESP") then
                    -- Highlight
                    local hl = Instance.new("Highlight")
                    hl.Name = "PabloTargetESP"
                    hl.FillColor = Color3.fromRGB(255, 50, 50) -- Red para kitang-kita
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.Parent = obj
                    
                    -- Text Label (Para makita kahit malayo)
                    local bg = Instance.new("BillboardGui")
                    bg.Name = "PabloTargetText"
                    bg.AlwaysOnTop = true
                    bg.Size = UDim2.new(0, 100, 0, 50)
                    bg.StudsOffset = Vector3.new(0, 3, 0)
                    bg.Parent = obj
                    
                    local txt = Instance.new("TextLabel")
                    txt.Size = UDim2.new(1, 0, 1, 0)
                    txt.BackgroundTransparency = 1
                    txt.Text = textName
                    txt.TextColor3 = Color3.fromRGB(255, 50, 50)
                    txt.TextStrokeTransparency = 0
                    txt.TextScaled = true
                    txt.Font = Enum.Font.GothamBold
                    txt.Parent = bg
                end
            end

            while _G.PetESP do
                local waterPets = workspace:FindFirstChild("WaterIslandPets")
                if waterPets then
                    for _, obj in pairs(waterPets:GetChildren()) do
                        if obj:IsA("Model") then
                            for _, uuid in pairs(targetUUIDs) do
                                if obj.Name == uuid then
                                    CreateESP(obj, "TARGET PET!")
                                end
                            end
                        end
                    end
                end
                task.wait(1)
            end
            
            -- Linisin ang ESP kapag in-OFF
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:FindFirstChild("PabloTargetESP") then obj.PabloTargetESP:Destroy() end
                if obj:FindFirstChild("PabloTargetText") then obj.PabloTargetText:Destroy() end
            end
        end)
    else
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:FindFirstChild("PabloTargetESP") then obj.PabloTargetESP:Destroy() end
            if obj:FindFirstChild("PabloTargetText") then obj.PabloTargetText:Destroy() end
        end
    end
end)

Tabs.Visuals:AddSection("Visual Dupe (Client-Side Only)")

Tabs.Visuals:AddButton({
    Title = "🎒 Visual Dupe to Inventory",
    Description = "Hold an item, then click to add a fake copy to your bag",
    Callback = function()
        local char = LocalPlayer.Character
        if not char then return end
        
        local tool = char:FindFirstChildWhichIsA("Tool")
        if not tool then
            Fluent:Notify({Title="Error", Content="Humawak ka muna ng item!", Duration=2})
            return
        end
        
        local fakeTool = tool:Clone()
        fakeTool.Name = tool.Name
        
        for _, v in pairs(fakeTool:GetDescendants()) do
            if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
                v:Destroy()
            end
        end
        
        fakeTool.Parent = LocalPlayer.Backpack
        Fluent:Notify({Title="Duplicated!", Content="Naglagay ng 1 fake copy sa inventory mo!", Duration=1})
    end
})

Tabs.Visuals:AddSection("Vision Hacks")

Tabs.Visuals:AddToggle("Zoom", {Title="🔍 Infinite Zoom", Default=false}):OnChanged(function(v) _G.InfiniteZoom=v; if not v then LocalPlayer.CameraMaxZoomDistance=128 end end)
RunService.RenderStepped:Connect(function() if _G.InfiniteZoom then LocalPlayer.CameraMaxZoomDistance=100000 end end)

Tabs.Visuals:AddToggle("FullBright", {Title="💡 Fullbright", Default=false}):OnChanged(function(v) _G.FullBright=v; if not v then Lighting.Brightness=1; Lighting.ClockTime=12; Lighting.GlobalShadows=true end end)
task.spawn(function() while task.wait(1) do if _G.FullBright then Lighting.Brightness=2; Lighting.ClockTime=14; Lighting.GlobalShadows=false; Lighting.FogEnd=10e9; for _,v in pairs(Lighting:GetChildren()) do if v:IsA("BlurEffect") or v:IsA("Atmosphere") then v:Destroy() end end end end end)

--------------------------------------------------------------------------------
-- SETTINGS & ANTI-LAG
--------------------------------------------------------------------------------
SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetFolder("CatchAndTameOpt")

Tabs.Settings:AddToggle("AntiAFK", {Title = "🛡️ Anti-AFK (20 Mins Bypass)", Default = true}):OnChanged(function(v)
    _G.AntiAFK = v
end)

Tabs.Settings:AddButton({Title = "⚠️ ANTI-LAG (FPS BOOST)", Description = "Removes Textures/Effects", Callback = function()
    local t = Workspace.Terrain
    t.WaterWaveSize = 0; t.WaterWaveSpeed = 0; t.WaterReflectance = 0; t.WaterTransparency = 0
    Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v:IsA("MeshPart") then v.Material = Enum.Material.SmoothPlastic; v.Reflectance = 0
        elseif v:IsA("Decal") or v:IsA("Texture") then v:Destroy()
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false end
    end
    Fluent:Notify({Title="Anti-Lag", Content="Graphics Reduced!", Duration=3})
end})

InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

Window:SelectTab(1)
Fluent:Notify({Title = "Antonio Script", Content = "Catch and Tame Loaded!", Duration = 5})


--	Functions.Notify({Title = "Used For Notifications."})
-- 	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
-- 	Risky = Floor ~= "Mines" (Means it only works on mines)

local LoadStart = tick()


if shared.Hastelepasta then
    return
end

local BaseUrl = "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/b7ea9ed571c73b45340c7ee35bccf213d415dbff/"
local function LoadRemote(URL, ...)
    local Success, Source = pcall(game.HttpGet, game, URL)
    assert(Success and type(Source) == "string", tostring(Source))
    local Chunk, CompileError = loadstring(Source)
    assert(type(Chunk) == "function", tostring(CompileError))
    local Ran, Result = pcall(Chunk, ...)
    assert(Ran, tostring(Result))
    return Result
end

getgenv().Abysall = {
    Legit = true,
    LoadRemote = LoadRemote
}

LoadRemote(BaseUrl .. "Components/Status.luau", BaseUrl .. "Games/Doors/Main.luau")

if shared.Runningnofine then
    return 
end

getgenv().Abysall = {
    Environment = LoadRemote(BaseUrl .. "Components/Environment.luau"),
    ESPLibrary = LoadRemote(BaseUrl .. "Components/ESP.luau"),
    ["16Notice"] = LoadRemote(BaseUrl .. "Components/16Notice.luau"),
    Legit = true,
    LoadRemote = LoadRemote
}

shared.Hastelepasta = true

local Abysall = getgenv().Abysall
local function CloneReference(Object)
    if Abysall and Abysall.Environment.cloneref then
        return Abysall.Environment.cloneref(Object)
    end
    return Object
end

local Services = setmetatable({}, {
    __index = function(Self, Name)
        return CloneReference(game:GetService(Name))
    end
})

if Abysall.Environment.writefile and Abysall.Environment.readfile and Abysall.Environment.isfile then
    if not Abysall.Environment.isfile("Abysall/UserData.json") then
        local Data = {
            TotalExecutions = 0,
            UILibrary = "Obsidian"
        }

        Abysall.Environment.writefile(
            "Abysall/UserData.json",
            Services.HttpService:JSONEncode(Data)
        )
    end

    local UserData = Abysall.Environment.readfile("Abysall/UserData.json")
    local Decoded = Services.HttpService:JSONDecode(UserData)

    if not Decoded.TotalExecutions then
        Decoded.TotalExecutions = 0
    end

    Decoded.TotalExecutions = Decoded.TotalExecutions + 1

    if not Decoded.UILibrary then
        Decoded.UILibrary = "Obsidian"
    end

    Abysall.TotalExecutions = Decoded.TotalExecutions
    Abysall.UILibrary = Decoded.UILibrary

    Abysall.Environment.writefile(
        "Abysall/UserData.json",
        Services.HttpService:JSONEncode(Decoded)
    )
end

Abysall.Interface = LoadRemote(BaseUrl .. "Components/Interface.luau")

Abysall.Analytics = LoadRemote(BaseUrl .. "Components/Analytics.luau")


Abysall.SavePath = "Doors/Game"

local Library = Abysall.Interface.Library
local SaveManager = Abysall.Interface.SaveManager
local ThemeManager = Abysall.Interface.ThemeManager

local Toggles = Library.Toggles
local Options = Library.Options

local function CancelOwnedWorker(Worker)
	if Worker then pcall(task.cancel, Worker) end
end

local AutoLibraryConnection
local AutoLibraryRoomConnection
local AutoBreakerRoomConnection
local SkipSeekHotelWorker
local DisableStairwellCrusherWorker
local DeleteStairwellCrusherWorker
local MeldRemoverWorker
local RemoveScreechWorker
local SkipCutscenesHalloweenWorker
local RemoveFogHalloweenWorker
local DroppedItemValueWorker
local SkipSeekMinesWorker
local SkipSeekMinesGeneration = 0
local DamSeekWorker
local DamSeekCutsceneConnection
local DamSeekGeneration = 0

-- archives and stairwell locals
local TimeShowerSourceLabel
local TimeShowerToken = 0
local TimeShowerConnection
local BypassDronesStampedeConnection
local HonchoCorrectBoxConnection
local HonchoAutoDepositConnection
local HonchoWorkspaceAddedConnection
local HonchoWorkspaceRemovedConnection
local HonchoESPObjects = {}
local HonchoProcessedRooms = {}
local HonchoDepositCache = {}
local HonchoGeneration = 0
local AntiClosetTrash_Connection
local AntiRansom_Connection
local ForgetMeNotConnection
local ForgetMeNotRunning = false
local ForgetMeNotProcessing = {}
local ForgetMeNotNotified = {}
local WaterBypassConnection
local WaterParts = {}
local AlmaConnection
local AntiScribbles_Connection
local DroneConnection
local DroneWalkedIntoParents = {}
local OrbitDroppedItemsConnection
local OrbitDroppedItemsAngle = 0
local OrbitDroppedItemsLastTeleport = 0
local OrbitDroppedItemsPauseUntil = 0
local Connections = {}
local Unloading = false

do
	local PromptService = Services.ProximityPromptService
	PromptService.PromptButtonHoldBegan:Connect(function(Prompt)
		if typeof(Prompt) == "Instance" and Prompt:IsA("ProximityPrompt") then
			Globals.HeldInteractionPrompt = Prompt
		end
	end)
	PromptService.PromptButtonHoldEnded:Connect(function(Prompt)
		if Prompt == Globals.HeldInteractionPrompt then Globals.HeldInteractionPrompt = nil end
	end)
	PromptService.PromptTriggered:Connect(function(Prompt)
		if Prompt == Globals.HeldInteractionPrompt then Globals.HeldInteractionPrompt = nil end
	end)
end



local Globals = {}
local ESPBlacklist = setmetatable({}, { __mode = "k" })
local LastESPColor = setmetatable({}, { __mode = "k" })
local ESPConnections = {}
local Groupboxes = {}
local FakePrompts = {}
local FakePromptParents = {}
local Functions = {}
Globals.HeldInteractionPrompt = nil
Functions.IsPromptInteracting = function()
	local Prompt = Globals.HeldInteractionPrompt
	if not Prompt then return false end
	if not Prompt.Parent or not Prompt.Enabled then
		Globals.HeldInteractionPrompt = nil
		return false
	end
	return true
end
local PartProperties = setmetatable({}, { __mode = "k" })

local Objects = {
  Prompts = {},
  Objectives = {},
  Doors = {},
  HidingSpots = {},
  Entities = {},
  SeekObstructions = {},
  Items = {},
  Chests = {},
  Currency = {},
  Ladders = {},
  Misc = {},
  Obstructions = {},
  EventTriggers = {},
  JumpscareModules = {},
  SeekHighlights = {},
  EyestalkHighlights = {},
  SeekNodes = {},
  SeekDuckBoards = {},
  SeekBridges = {},
  PathLights = {}
}
local ObjectArrays = {}
for _, Array in Objects do
  table.insert(ObjectArrays, Array)
end

local ObjectLifecycleConnections = setmetatable({}, { __mode = "k" })

local function IsObjectTracked(Object)
  for _, Array in ipairs(ObjectArrays) do
    if table.find(Array, Object)
      and (Object:IsDescendantOf(Services.Workspace)
        or (Globals.PromptContainer and Object:IsDescendantOf(Globals.PromptContainer))
        or (FloorReplicated and Object:IsDescendantOf(FloorReplicated)))
    then return true end
  end
  return false
end

local function UntrackObject(Object)
  for _, Array in ipairs(ObjectArrays) do
    for Index = #Array, 1, -1 do
      if Array[Index] == Object then table.remove(Array, Index) end
    end
  end
  LastESPColor[Object] = nil
  local ESPConnection = ESPConnections[Object]
  if ESPConnection then
    ESPConnection:Disconnect()
    ESPConnections[Object] = nil
    local Position = table.find(Connections, ESPConnection)
    if Position then table.remove(Connections, Position) end
  end
  local ESPLibrary = Abysall and Abysall.ESPLibrary
  if ESPLibrary then pcall(function() ESPLibrary:RemoveESP(Object) end) end
  local Lifecycle = ObjectLifecycleConnections[Object]
  ObjectLifecycleConnections[Object] = nil
  if Lifecycle then
    for _, Connection in ipairs(Lifecycle) do Connection:Disconnect() end
  end
end

local function TrackObject(Array, Object)
  if typeof(Object) ~= "Instance" then return end
  if not table.find(Array, Object) then table.insert(Array, Object) end
  if ObjectLifecycleConnections[Object] then return end
  local Lifecycle = {}
  ObjectLifecycleConnections[Object] = Lifecycle
  Lifecycle[1] = Object.Destroying:Connect(function()
    UntrackObject(Object)
  end)
  Lifecycle[2] = Object.AncestryChanged:Connect(function()
    if not IsObjectTracked(Object) then UntrackObject(Object) end
  end)
  if not IsObjectTracked(Object) then UntrackObject(Object) end
end

Globals.IncompatibleMessage = "Your executor doesn't support this feature."

Functions.CheckCompatability = function(Array)
	for _, Name in Array do
		if not Abysall.Environment[Name] then
			return false
		end
	end
	return true
end


-- DontGroup
local LocalPlayer = Services.Players.LocalPlayer


local PortraitName = "MirrorRig_Portrait_" .. LocalPlayer.Name


local Entities = {
	["Weaveling"] = {
		Alias = "Weaveling",
		NotifyMessage = { Title = "Weaveling has spawned", Body = "Try to grab it" }
	},
	["Creak-HALLOWEEN26"] = {
		Alias = "CreakHalloween",
		NotifyMessage = { Title = "Sir Abraham Creakstopher II spawned", Body = "He scary"}
	},
	["TV_Stand"] = {
		Alias = "Noise_TV",
		NotifyMessage = { Title = "Noise tv spawned.", Body = "Dont get near it" }
	},
	[PortraitName] = {
		Alias = "Portrait",
		NotifyMessage = { Title = "Portrait' has spawned.", Body = "Use him to duplicate items." }
	},
	["StemsEntity"] = {
	    Alias = 'Balls',
		NotifyMessage = { Title = "Balls", Body = "Balls."}
	},
	["NoiseModel"] = {
		Alias = 'Noise',
		NotifyMessage = { Title = "Entity 'Noise' has spawned.", Body = "Dont let it touch you." }
	},
	["Creak"] = {
		Alias = "Creak",
		NotifyMessage = { Title = "Entity 'Creak' has spawned.", Body = "Dont touch him." }
	},
	["DronesStampede"] = {
		Alias = "DronesStampede",
		NotifyMessage = { Title = "Entity 'Drones Stampede' has spawned.", Body = "Find a hiding spot." }
	},
	["TellerRig"] = {
		Alias = "Teller",
		NotifyMessage = { Title = "Entity 'Teller' has spawned.", Body = "Dont worry, hes only annoying." }
	},
	["Scribbles"] = {
		Alias = "Scribbles",
		NotifyMessage = { Title = "Entity 'Scribbles' has spawned.", Body = "Find a hiding spot." }
	},
	["BashMoving"] = {
		Alias = "Bash",
		NotifyMessage = { Title = "Entity 'Bash' has spawned.", Body = "Find a hiding spot."}
	},
	["RushMoving"] = {
		Alias = "Rush",
		NotifyMessage = { Title = "Entity 'Rush' has spawned.", Body = "Find a hiding spot." }
	},
	["AmbushMoving"] = {
		Alias = "Ambush",
		NotifyMessage = { Title = "Entity 'Ambush' has spawned.", Body = "Find a hiding spot." }
	},
	["Eyes"] = {
		Alias = "Eyes",
		NotifyMessage = { Title = "Entity 'Eyes' has spawned.", Body = "Avoid looking at it." }
	},
	["Lookman"] = {
		Alias = "Eyes",
		NotifyMessage = { Title = "Entity 'Eyes' has spawned.", Body = "Avoid looking at it." }
	},
	["BackdoorRush"] = {
		Alias = "Blitz",
		NotifyMessage = { Title = "Entity 'Blitz' has spawned.", Body = "Find a hiding spot." }
	},
	["BackdoorLookman"] = {
		Alias = "Lookman",
		NotifyMessage = { Title = "Entity 'Lookman' has spawned.", Body = "Avoid looking at its eyes." }
	},
	["Groundskeeper"] = {
		Alias = "Groundskeeper",
		NotifyMessage = { Title = "Entity 'Groundskeeper' has spawned.", Body = "Avoid stepping on the grass." }
	},
	["A60"] = {
		Alias = "A-60",
		NotifyMessage = { Title = "Entity 'A-60' has spawned.", Body = "Find a hiding spot." }
	},
	["A120"] = {
		Alias = "A-120",
		NotifyMessage = { Title = "Entity 'A-120' has spawned.", Body = "Find a hiding spot." }
	},
	["GloombatSwarm"] = {
		Alias = "Gloombat Swarm",
		NotifyMessage = { Title = "Entity 'Gloombat Swarm' has spawned.", Body = "Keep all light sources turned off." }
	},
	["GlitchRush"] = {
		Alias = "RNIUSHCG==",
		NotifyMessage = { Title = "Entity 'RNIUSHCG==' has spawned.", Body = "Find a hiding spot." }
	},
	["GlitchAmbush"] = {
		Alias = "AR0xMBUSH",
		NotifyMessage = { Title = "Entity 'AR0xMBUSH' has spawned.", Body = "Find a hiding spot." }
	},
	["MonumentEntity"] = {
		Alias = "Monument",
		NotifyMessage = { Title = "Entity 'Monument' has spawned.", Body = "It can't move while you are looking at it." }
	},
	["JeffTheKiller"] = {
		Alias = "Jeff the Killer",
		NotifyMessage = { Title = "Entity 'Jeff the Killer' has spawned.", Body = "Avoid touching him." }
	},
	["CustomEntity"] = {
		Alias = "Custom Entity",
		NotifyMessage = { Title = "Entity 'Custom Entity' has spawned.", Body = "Find a hiding spot." }
	},
	["FrozenAmbush"] = {
		Alias = "Frozen Ambush",
		NotifyMessage = { Title = "Entity 'Frozen Ambush' has spawned.", Body = "Find a hiding spot." }
	},
	["SallyMoving"] = {
		Alias = "Sally",
		NotifyMessage = { Title = "Entity 'Sally' has spawned.", Body = "Find her horse and rop it." }
	}
}

local EntityIcons = {
	["RushMoving"]      = "rbxassetid://10716032262",
	["AmbushMoving"]    = "rbxassetid://10110576663",
	["A60"]             = "rbxassetid://12571092295",
	["A120"]            = "rbxassetid://12711591665",
	["BackdoorRush"]    = "rbxassetid://16602023490",
	["Eyes"]            = "rbxassetid://10183704772",
	["Lookman"]         = "rbxassetid://10183704772",
	["BackdoorLookman"] = "rbxassetid://16764872677",
	["GloombatSwarm"]   = "rbxassetid://79221203116470",
	["Halt"]            = "rbxassetid://11331795398",
	["JeffTheKiller"]   = "rbxassetid://94479432156278",
	["GlitchRush"]      = "rbxassetid://73859273102919",
	["GlitchAmbush"]    = "rbxassetid://88369678433359",
	["SallyMoving"]     = "rbxassetid://10840888070",
	["MonumentEntity"]  = "rbxassetid://88933556873017",
	["Groundskeeper"]   = "rbxassetid://114991380115557"
}

local ItemNames = {
    ["AbrahamHat"]       = "Hat",
    ["LargeScrew"]       = "Screw",
    ["KeyJewelry"]       = "Jewerly Key",
    ["Leftovers"]        = "Lunch Box",
    ["Haybale"]          = "Haybale",
    ["WizardHat"]        = "Wizard Hat",
    ["CandyBasket"]      = "Candy Basket",
    ["BrokenHeadstone"]  = "Broken Headstone",
    ["GiantGummyworm"]   = "Giant Gummyworm",
    ["ChocolateCrate"]   = "Crate of Chocolate",
    ["CandyBucket"]      = "Candy Bucket",
    ["LargeCandyBag"]    = "Large Candy Bag",
    ["SmallCauldron"]    = "Small Cauldron",
    ["ObjectScanner"]    = "Scanner",
    ["Drive"]            = "Drive",
	["DinkyLamp"]         = "Lamp",
	["BottleCrate"]       = "18+ Bottles",
	["GweenSodaPack"]     = "Gween Soda Pack",
	["BrokenMonitor"]     = "Broken Monitor",
	["JerryCan"]          = "Jerry Can",
 	["SallyToyObtain"]    = "Sally Toy",
	["Leftovers"]         = "Lunch Box",
	["HoneyPot"]          = "Honey Pot",
	["FihFlakes"]         = "Fih Food",
	["SecretCD"]          = "CD Disc",
	["Pizza"]             = "Pizza",
	["PaperPlanePickup"]  = "Paper Plane",
	["Lighter"]           = "Lighter",
	["Flashlight"]        = "Flashlight",
	["Lockpick"]          = "Lockpicks",
	["Vitamins"]          = "Vitamins",
	["Bandage"]           = "Bandage",
	["StarVial"]          = "Starlight Vial",
	["StarBottle"]        = "Starlight Bottle",
	["StarJug"]           = "Starlight Barrel",
	["Shakelight"]        = "Gummy Flashlight",
	["Straplight"]        = "Straplight",
	["Bulklight"]         = "Spotlight",
	["Battery"]           = "Battery",
	["Candle"]            = "Candle",
	["Crucifix"]          = "Crucifix",
	["CrucifixWall"]      = "Crucifix",
	["Glowsticks"]        = "Glowstick",
	["SkeletonKey"]       = "Skeleton Key",
	["Candy"]             = "Candy",
	["ShieldMini"]        = "Mini Shield Potion",
	["ShieldBig"]         = "Big Shield Potion",
	["BandagePack"]       = "Bandage Pack",
	["BatteryPack"]       = "Battery Pack",
	["RiftCandle"]        = "Moonlight Candle",
	["LaserPointer"]      = "Laser Pointer",
	["HolyGrenade"]       = "Holy Hand Grenade",
	["Shears"]            = "Shears",
	["Smoothie"]          = "Smoothie",
	["Cheese"]            = "Cheese",
	["Bread"]             = "Bread",
	["AlarmClock"]        = "Alarm Clock",
	["RiftSmoothie"]      = "Moonlight Smoothie",
	["GweenSoda"]         = "Gween Soda",
	["GlitchCube"]        = "Glitch Fragment",
	["Scanner"]           = "Tablet",
	["Bomb"]              = "Bomb",
	["Knockbomb"]         = "Knockbomb",
	["Nanner"]            = "Nanner",
	["BigBomb"]           = "Big Bomb",
	["SnakeBox"]          = "Hiding Box",
	["GoldGun"]           = "Golden Gun",
	["StopSign"]          = "Stop Sign",
	["TipJar"]            = "Tip Jar",
	["Lantern"]           = "Lantern",
	["IronKey"]           = "Iron Key",
	["LotusPetal"]        = "Lotus Petal",
	["Compass"]           = "Compass",
	["LotusPetalPickup"]  = "Lotus Petal",
	["LanternLitItem"]    = "Lantern",
	["KeyIron"]           = "Iron Key",
	["IronKeyForCrypt"]   = "Iron Key",
	["LotusHolder"]       = "Lotus Petal",
	["Multitool"]         = "Multitool",
	["RiftJar"]           = "Rift Jar",
	["AloeVera"]          = "Aloe Vera",
	["Donut"]             = "Donut",
	["Lotus"]             = "Lotus",
	["BoxingGloves"]      = "Boxing Gloves"
}

local CutsceneNames = {
    "Figure",
    "FigureEnd",
    "FigureHotelEnd",
    "FigureHotelFire",
    "SeekIntroFools",
    "SeekIntroHotel",
    "SeekIntroMines",
    "SeekIntroMines2",
    "SerewSeekDrain",
    "SewerSeekLower",
    "GrumbleNestEnd",
    "EyestalkIntro",
}

local Character
local Humanoid
local RootPart

local Collision
local CollisionClone
local CollisionPart
local CollisionPartClone

local Camera = workspace:FindFirstChild("Camera")

local RemotesFolder   = Services.ReplicatedStorage:FindFirstChild("RemotesFolder")
local LiveModifiers   = Services.ReplicatedStorage:FindFirstChild("LiveModifiers")
local FloorReplicated = Services.ReplicatedStorage:FindFirstChild("FloorReplicated")

local CurrentRooms
local Drops = Services.Workspace:FindFirstChild("Drops")
local GameData
local Floor
local FloorValue
local LatestRoom
local FinishedLoadingRoom
local RunService = game:GetService("RunService")

local function GetHiddenContainer()
	if Functions.CheckCompatability({"gethui"}) then
		return Abysall.Environment.gethui()
	end
	return Services.CoreGui
end

local NotificationLibrary = {
	LiveNotifications = 0,
	Notifications = 1
}

local Container = Instance.new("ScreenGui")
Container.Name = Abysall.ESPLibrary:GenerateRandomString()
Container.Parent = GetHiddenContainer()
Container.DisplayOrder = 32767
Container.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if not Library.Scheme then
	Library.Scheme = setmetatable({}, {
		__index = function(Self, Name)
			return Library[Name]
		end
	})
end

function NotificationLibrary:Notify(TitleText, Desc, Delay)
	task.spawn(function()
		local Notification = Instance.new("Frame")
		local Line = Instance.new("Frame")
		local Warning = Instance.new("ImageLabel")
		local UICorner = Instance.new("UICorner")
		local UICorner2 = Instance.new("UICorner")
		local Title = Instance.new("TextLabel")
		local Description = Instance.new("TextLabel")

		Notification.Name = "Notification"
		Notification.Parent = Container
		Notification.BackgroundColor3 = Library.Scheme.BackgroundColor
		Notification.BackgroundTransparency = 0.4
		Notification.BorderSizePixel = 0
		Notification.Position = UDim2.new(1, 5, 0, 60 + (60 * NotificationLibrary.LiveNotifications))
		Notification.Size = UDim2.new(0, 420, 0, 50)
		Notification:SetAttribute("ID", NotificationLibrary.Notifications)
		Notification:SetAttribute("CurrentPosition", Notification.Position)

		Line.Name = "Line"
		Line.Parent = Notification
		Line.BackgroundColor3 = Library.Scheme.AccentColor
		Line.BorderSizePixel = 0
		Line.Position = UDim2.new(0, 0, 1, -3)
		Line.Size = UDim2.new(0, 0, 0, 3)

		Warning.Name = "Warning"
		Warning.Parent = Notification
		Warning.BackgroundTransparency = 1
		Warning.Position = UDim2.new(0, 10, 0, 5)
		Warning.Size = UDim2.new(0, 40, 0, 40)
		Warning.Image = "rbxassetid://3944668821"
		Warning.ImageColor3 = Library.Scheme.AccentColor
		Warning.ScaleType = Enum.ScaleType.Fit

		UICorner.CornerRadius = UDim.new(0, 20)
		UICorner.Parent = Warning

		UICorner2.CornerRadius = UDim.new(0, 4)
		UICorner2.Parent = Notification

		Title.Name = "Title"
		Title.Parent = Notification
		Title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Title.BackgroundTransparency = 1
		Title.Position = UDim2.new(0, 60, 0.155, 0)
		Title.Size = UDim2.new(0, 205, 0, 15)
		Title.Text = TitleText or "..."
		Title.TextColor3 = Library.Scheme.FontColor
		Title.TextSize = 10
		Title.TextStrokeTransparency = 0.75
		Title.TextXAlignment = Enum.TextXAlignment.Left

		Description.Name = "Description"
		Description.Parent = Notification
		Description.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Description.BackgroundTransparency = 1
		Description.Position = UDim2.new(0, 60, 0.483, 0)
		Description.Size = UDim2.new(0, 205, 0, 18)
		Description.Text = Desc or "..."
		Description.TextColor3 = Library.Scheme.FontColor
		Description.TextTransparency = 0.1
		Description.TextSize = 10
		Description.TextStrokeTransparency = 0.75
		Description.TextXAlignment = Enum.TextXAlignment.Left

		NotificationLibrary.LiveNotifications += 1
		NotificationLibrary.Notifications += 1

		Services.TweenService:Create(
			Notification,
			TweenInfo.new(1, Enum.EasingStyle.Exponential),
			{ Position = UDim2.new(1, -370, 0, Notification.Position.Y.Offset) }
		):Play()

		task.wait(0.25)
		if typeof(Delay) == "Instance" then
			Delay.Destroying:Wait()
		else
			Services.TweenService:Create(
				Line,
				TweenInfo.new(Delay - 0.25, Enum.EasingStyle.Linear),
				{ Size = UDim2.new(0, 400, 0, 3) }
			):Play()
			task.wait(Delay - 0.25)
		end

		Notification:SetAttribute("Destroying", true)

		Services.TweenService:Create(
			Notification,
			TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
			{ Position = UDim2.new(1, 5, 0, Notification.Position.Y.Offset) }
		):Play()

		NotificationLibrary.LiveNotifications -= 1

		local NotifId = Notification:GetAttribute("ID")
		local NotifY = Notification:GetAttribute("CurrentPosition").Y.Offset

		for _, Object in Container:GetChildren() do
			if Object.Name == "Notification"
				and Object:GetAttribute("ID")
				and Object:GetAttribute("ID") > NotifId
				and Object:GetAttribute("Destroying") ~= true
				and Object.Position.Y.Offset ~= 60
			then
				local NewY = Object:GetAttribute("CurrentPosition").Y.Offset - 60
				Object:SetAttribute("CurrentPosition", UDim2.new(1, -450, 0, NewY))
				Services.TweenService:Create(
					Object,
					TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
					{ Position = UDim2.new(1, -370, 0, NewY) }
				):Play()
			end
		end

		task.wait(0.75)
		Notification:Destroy()
	end)
end

Globals.DoorsNotify = function(NotifyOptions)
	local function PlaySound(Parent, SoundId, Volume)
		local Sound = Instance.new("Sound")
		Sound.SoundId = SoundId
		Sound.Volume = Volume or 1
		Sound.Parent = Parent
		task.spawn(function()
			task.wait(0.1)
			Sound:Play()
			Sound.Ended:Wait()
			Sound:Destroy()
		end)
	end

	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
	local UIContainer = PlayerGui:FindFirstChild("GlobalUI") or PlayerGui:FindFirstChild("MainUI")
	if not UIContainer then return end

	local AchievementsHolder = UIContainer:FindFirstChild("AchievementsHolder")
	if not AchievementsHolder then return end

	local Achievement = AchievementsHolder.Achievement:Clone()
	Achievement.Size = UDim2.new(0, 0, 0, 0)
	Achievement.Frame.Position = UDim2.new(1.1, 0, 0, 0)
	Achievement.Name = "LiveAchievement"
	Achievement.Visible = true

	Achievement.Frame.TextLabel.Text = NotifyOptions.Style or "NOTIFICATION"
	Achievement.Frame.Details.Title.Text = NotifyOptions.Title or "Sem Título"
	Achievement.Frame.Details.Desc.Text = NotifyOptions.Description or "Sem Descrição"
	Achievement.Frame.Details.Reason.Text = NotifyOptions.Reason or ""
	Achievement.Frame.ImageLabel.Image = (NotifyOptions.Image ~= "" and NotifyOptions.Image) or "rbxassetid://6023426923"

	local Color = NotifyOptions.Color or Color3.new(1, 1, 1)
	Achievement.Frame.TextLabel.TextColor3 = Color
	Achievement.Frame.UIStroke.Color = Color
	Achievement.Frame.Glow.ImageColor3 = Color
	Achievement.Parent = AchievementsHolder

	PlaySound(AchievementsHolder, "rbxassetid://10469938989", 1)

	task.spawn(function()
		Achievement:TweenSize(UDim2.new(1, 0, 0.2, 0), "In", "Quad", 0.8, true)
		task.wait(0.8)
		Achievement.Frame:TweenPosition(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.5, true)
		Services.TweenService:Create(
			Achievement.Frame.Glow,
			TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ ImageTransparency = 1 }
		):Play()

		if typeof(NotifyOptions.Time) == "Instance" then
			NotifyOptions.Time.Destroying:Wait()
		else
			task.wait(NotifyOptions.Time or 5)
		end

		Achievement.Frame:TweenPosition(UDim2.new(1.1, 0, 0, 0), "In", "Quad", 0.5, true)
		task.wait(0.5)
		Achievement:TweenSize(UDim2.new(1, 0, -0.1, 0), "InOut", "Quad", 0.5, true)
		task.wait(0.5)
		Achievement:Destroy()
	end)
end

Globals.STX = LoadRemote(BaseUrl .. "Components/STX.luau")
Functions.Notify = function(Settings)
	local HiddenContainer = GetHiddenContainer()

	if not Settings.Body then
		Settings.Body = "..."
	end

	if not Options.NotifyStyle or Options.NotifyStyle.Value == "Abysall" then
		local Sound = Instance.new("Sound", HiddenContainer)
		Sound.SoundId = "rbxassetid://8784885431"
		Sound.Volume = (Toggles.NotifyPlaySound and Toggles.NotifyPlaySound.Value and Options.NotifySoundVolume.Value) or (Toggles.NotifyPlaySound and 0 or 3)
		Sound.PlayOnRemove = true
		Sound:Destroy()
		NotificationLibrary:Notify(Settings.Title, Settings.Body, Settings.Time or 5)
	elseif Options.NotifyStyle.Value == "Doors" then
		local IsEntity = false
		local EntityName = ""
		for Index, Object in pairs(Entities) do
			if Object.NotifyMessage.Title == Settings.Title or Object.NotifyMessage.Body == Settings.Body then
				IsEntity = true
				EntityName = Index
			end
		end
		Globals.DoorsNotify({
			Title = "Abysall Hub",
			Description = Settings.Title,
			Reason = Settings.Body,
			Style = IsEntity and "WARNING" or "NOTIFICATION",
			Color = IsEntity and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 222, 189),
			Image = Settings.Image,
			Time = Settings.Time
		})
	elseif Options.NotifyStyle.Value == "STX" then
		local Sound = Instance.new("Sound", HiddenContainer)
		Sound.SoundId = "rbxassetid://4590657391"
		Sound.Volume = (Toggles.NotifyPlaySound and Toggles.NotifyPlaySound.Value and Options.NotifySoundVolume.Value) or (Toggles.NotifyPlaySound and 0 or 3)
		Sound.PlayOnRemove = true
		Sound:Destroy()

		if Settings.Image then
			Globals.STX:Notify(
				{Title = "Abysall Hub", Description = Settings.Title .. "\n" .. Settings.Body},
				{OutlineColor = Library.Scheme.AccentColor,Time = Settings.Time or 5, Type = "image"},
				{Image = Settings.Image, ImageColor = Color3.fromRGB(255, 255, 255)}
			)
		else
			Globals.STX:Notify(
				{Title = "Abysall Hub", Description = Settings.Title .. "\n" .. Settings.Body},
				{OutlineColor = Library.Scheme.AccentColor,Time = Settings.Time or 5, Type = "default"}
			)
		end
	else
		local Sound = Instance.new("Sound", HiddenContainer)
		Sound.SoundId = "rbxassetid://4590662766"
		Sound.Volume = (Toggles.NotifyPlaySound and Toggles.NotifyPlaySound.Value and Options.NotifySoundVolume.Value) or (Toggles.NotifyPlaySound and 0 or 3)
		Sound.PlayOnRemove = true
		Sound:Destroy()
		Library:OldNotify({ Title = Settings.Title, Description = Settings.Body, Time = Settings.Time })
	end
end

Functions.Caption = function(Text, PlaySound)
	if typeof(PlaySound) ~= "boolean" then
		PlaySound = true
	end
	local CaptionValue = Instance.new("NumberValue")
	local Caption = Globals.MainUI:WaitForChild("MainFrame"):WaitForChild("Caption"):Clone()
	local CaptionSound = Globals.MainUI:WaitForChild("Initiator"):WaitForChild("Main_Game"):WaitForChild("Reminder"):WaitForChild("Caption")
	local CaptionSoundClone = CaptionSound:Clone()
	CaptionSoundClone.Parent = CaptionSound.Parent
	CaptionSoundClone.Volume = 0.1

	Caption.Destroying:Connect(function()
		CaptionValue:Destroy()
	end)

	for _, Child in Globals.MainUI:GetChildren() do
		if Child.Name == "LiveCaption" then
			Child:Destroy()
		end
	end

	Caption.Parent = Globals.MainUI
	Caption.Visible = true
	Caption.Name = "LiveCaption"
	Caption.Text = Text

	if PlaySound then
		CaptionSoundClone:Play()
	end

	Services.Debris:AddItem(CaptionSoundClone, 5)

	local HolderTween = Services.TweenService:Create(CaptionValue, TweenInfo.new(3), { Value = 100 })
	HolderTween:Play()
	HolderTween.Completed:Connect(function()
		CaptionValue:Destroy()
		Services.TweenService:Create(Caption, TweenInfo.new(4, Enum.EasingStyle.Linear), { TextTransparency = 1 }):Play()
		Services.TweenService:Create(Caption, TweenInfo.new(4, Enum.EasingStyle.Linear), { TextStrokeTransparency = 1 }):Play()
	end)
end

Functions.GetHasteTime = function()
	local TimeRemaining = FloorReplicated.DigitalTimer.Value
	local Minutes = math.floor(TimeRemaining / 60)
	local Seconds = TimeRemaining - (Minutes * 60)
	local MinutesText = Minutes < 10 and ("0" .. tostring(Minutes)) or tostring(Minutes)
	local SecondsText = Seconds < 10 and ("0" .. tostring(Seconds)) or tostring(Seconds)
	return MinutesText .. ":" .. SecondsText
end

Library.OldNotify = Library.Notify
Library.Notify = function(Data, Body, Time)
	Functions.Notify({ Title = Body, Time = Time or 5 })
end

local function SafeUnloadStep(Callback)
	local Success, ErrorMessage = pcall(Callback)
	if not Success then warn("[Abysall] Unload cleanup step failed:", ErrorMessage) end
end

local function ResolveStartupState()
	local ReplicatedStorage = Services.ReplicatedStorage
	local Workspace = Services.Workspace
	local StartupDeadline = os.clock() + 120
	local LastMissingState = nil

	while not Unloading and os.clock() < StartupDeadline do
		local CandidateGameData = ReplicatedStorage:FindFirstChild("GameData")
		local CandidateFloor = CandidateGameData and CandidateGameData:FindFirstChild("Floor")
		local CandidateLatestRoom = CandidateGameData and CandidateGameData:FindFirstChild("LatestRoom")
		local CandidateCurrentRooms = Workspace:FindFirstChild("CurrentRooms")
		local CandidateRemotesFolder = ReplicatedStorage:FindFirstChild("RemotesFolder")
			or ReplicatedStorage:FindFirstChild("EntityInfo")
			or ReplicatedStorage:FindFirstChild("Bricks")
		local CandidateScreechRemote = CandidateRemotesFolder and CandidateRemotesFolder:FindFirstChild("Screech")
		local CandidateShadeRemote = CandidateRemotesFolder and CandidateRemotesFolder:FindFirstChild("ShadeResult")
		local CandidateCharacter = LocalPlayer.Character
		local CandidateHumanoid = CandidateCharacter and CandidateCharacter:FindFirstChildOfClass("Humanoid")
		local CandidateRootPart = CandidateCharacter and CandidateCharacter:FindFirstChild("HumanoidRootPart")

		local Ready = CandidateGameData ~= nil
			and CandidateFloor ~= nil
			and CandidateFloor.Value ~= nil
			and tostring(CandidateFloor.Value) ~= ""
			and CandidateLatestRoom ~= nil
			and CandidateCurrentRooms ~= nil
			and CandidateCurrentRooms:FindFirstChildOfClass("Model") ~= nil
			and CandidateRemotesFolder ~= nil
			and CandidateScreechRemote ~= nil
			and CandidateShadeRemote ~= nil
			and CandidateCharacter ~= nil
			and CandidateCharacter == LocalPlayer.Character
			and CandidateHumanoid ~= nil
			and CandidateRootPart ~= nil

		if Ready then
			GameData = CandidateGameData
			FloorValue = CandidateFloor
			Floor = CandidateFloor.Value
			LatestRoom = CandidateLatestRoom
			CurrentRooms = CandidateCurrentRooms
			RemotesFolder = CandidateRemotesFolder
			FinishedLoadingRoom = GameData:FindFirstChild("FinishedLoadingRoom")
			Drops = Workspace:FindFirstChild("Drops")
			return true
		end

		local MissingState = table.concat({
			CandidateGameData and "" or "ReplicatedStorage.GameData",
			CandidateFloor and "" or "GameData.Floor",
			CandidateLatestRoom and "" or "GameData.LatestRoom",
			CandidateCurrentRooms and CandidateCurrentRooms:FindFirstChildOfClass("Model") and "" or "Workspace.CurrentRooms model",
			CandidateRemotesFolder and CandidateScreechRemote and CandidateShadeRemote and "" or "required remotes",
			CandidateCharacter and CandidateHumanoid and CandidateRootPart and "" or "complete character"
		}, ", ")
		if MissingState ~= LastMissingState then
			LastMissingState = MissingState
		end
		task.wait(0.2)
	end

	return false, Unloading and "startup cancelled" or ("timed out waiting for: " .. tostring(LastMissingState))
end

local StartupReady, StartupFailure = ResolveStartupState()
if not StartupReady then
	Functions.Notify({ Title = "Doors startup did not complete", Body = StartupFailure, Time = 8 })
	shared.Hastelepasta = false
	SafeUnloadStep(function()
		table.clear(PartProperties)
		table.clear(ESPBlacklist)
		table.clear(HonchoESPObjects)
		table.clear(WaterParts)
		table.clear(DroneWalkedIntoParents)
		if type(Globals.UsedRandomCodes) == "table" then table.clear(Globals.UsedRandomCodes) end
		for _, ObjectArray in ObjectArrays do table.clear(ObjectArray) end
	end)

	SafeUnloadStep(function()
		if Library and type(Library.Unload) == "function" then
			Library:Unload()
		end
	end)
	SafeUnloadStep(function()
		local ESPLibrary = Abysall and Abysall.ESPLibrary
		if ESPLibrary and type(ESPLibrary.Unload) == "function" then
			ESPLibrary:Unload()
		end
	end)
	if getgenv().Abysall == Abysall then
		getgenv().Abysall = nil
	end
	return
end

if FinishedLoadingRoom then
	FinishedLoadingRoom:Destroy()
end



if Floor == "Hotel" and RemotesFolder.Name == "Bricks" then
	Floor = "OldHotel"
end

Globals.GetPositionSpoofParts = function()
	local Parts = {}
	local Seen = {}
	local function Add(Part)
		if Part and Part:IsA("BasePart") and not Seen[Part] then
			Seen[Part] = true
			table.insert(Parts, Part)
		end
	end
	Add(Collision)
	Add(CollisionPart)
	if Collision then Add(Collision:FindFirstChild("CollisionCrouch")) end
	if CollisionPart and CollisionPart ~= Collision then
		Add(CollisionPart:FindFirstChild("CollisionCrouch"))
	end
	if Character then
		local HitboxPart = Character:FindFirstChild("HitboxPart", true)
		Add(HitboxPart)
		if HitboxPart then Add(HitboxPart:FindFirstChild("CollisionCrouch")) end
	end
	return Parts
end

Globals.UpdatePositionSpoofParts = function(Data)
	local RootPosition = RootPart.Position
	local TopY = RootPosition.Y + Data.HitboxTopOffset
	for _, Entry in ipairs(Data.Parts) do
		local Part = Entry.Part
		if Part.Parent then
			local TargetPosition = Vector3.new(RootPosition.X, TopY - Part.Size.Y * 0.5, RootPosition.Z)
			if Part.Position ~= TargetPosition then Part.Position = TargetPosition end
		end
	end
end

Globals.RestorePositionSpoof = function()
	local Data = Globals.PositionSpoofData
	Globals.PositionSpoofData = nil
	if not Data or Data.Root ~= RootPart or not RootPart.Parent then return end
	RootPart.CFrame = RootPart.CFrame * CFrame.new(0, Data.Drop, 0)
	if Humanoid then
		Humanoid.HipHeight = Data.HipHeight
		Humanoid.CameraOffset = Data.CameraOffset
	end
	if Character and Character:FindFirstChild("LowerTorso") and Character.LowerTorso:FindFirstChild("Root") and Globals.OriginalC1 then
		Character.LowerTorso.Root.C1 = Globals.OriginalC1
	end
	for _, Entry in ipairs(Data.Parts) do
		local Part = Entry.Part
		if Part.Parent then
			local TargetPosition = RootPart.Position + Entry.Offset
			if Part.Position ~= TargetPosition then Part.Position = TargetPosition end
		end
	end
end

Globals.RestoreFoolsSpoof = function()
	local Data = Globals.FoolsSpoof
	Globals.FoolsSpoof = nil
	if not Data or Data.Root ~= RootPart or not RootPart.Parent then return end
	for _, Part in ipairs(Data.Parts) do
		if Part.Parent then
			local Offset = Data.Offsets[Part]
			if Offset then
				local TargetPosition = RootPart.Position + Offset
				if Part.Position ~= TargetPosition then Part.Position = TargetPosition end
			end
		end
	end
end

Globals.ApplyPositionSpoof = function()
	if Globals.FoolsSpoof then Globals.RestoreFoolsSpoof() end
	local Parts = Globals.GetPositionSpoofParts()
	local FloorPart = CollisionPart or Collision
	if not FloorPart then return false end
	local RootToFloor = FloorPart.Position.Y - FloorPart.Size.Y * 0.5 - RootPart.Position.Y
	local Drop = math.max(Humanoid.HipHeight - 0.05, 0.05)
	local Entries = {}
	for _, Part in ipairs(Parts) do
		Entries[#Entries + 1] = { Part = Part, Offset = Part.Position - RootPart.Position }
	end
	local CameraOffset = Humanoid.CameraOffset
	local Data = {
		Root = RootPart,
		HipHeight = Humanoid.HipHeight,
		CameraOffset = CameraOffset,
		Drop = Drop,
		HitboxTopOffset = Drop + RootToFloor - 4,
		Parts = Entries,
	}
	Globals.PositionSpoofData = Data
	RootPart.CFrame = RootPart.CFrame * CFrame.new(0, -Drop, 0)
	Humanoid.HipHeight = 0.05
	Humanoid.CameraOffset = CameraOffset + Vector3.new(0, Drop * 2, 0)
	Globals.UpdatePositionSpoofParts(Data)
	return true
end

local function SetPositionSpoof(Value)
	if not RootPart or not Humanoid then return end
	if Floor == "Fools" or Floor == "OldHotel" then
		if Globals.PositionSpoofData then Globals.RestorePositionSpoof() end
		return
	end
	if Value then
		local Data = Globals.PositionSpoofData
		if not Data or Data.Root ~= RootPart then
			if not Globals.ApplyPositionSpoof() then return end
		end
		local CrouchRemote = RemotesFolder and RemotesFolder:FindFirstChild("Crouch")
		if CrouchRemote then CrouchRemote:FireServer(true, true) end
	elseif Globals.PositionSpoofData then
		Globals.RestorePositionSpoof()
	end
end

Services.RunService:BindToRenderStep("AbysallPositionSpoofCamera", Enum.RenderPriority.Camera.Value - 1, function()
	local Data = Globals.PositionSpoofData
	if not Data or Data.Root ~= RootPart or not Humanoid then return end
	local TargetOffset = Data.CameraOffset + Vector3.new(0, Data.Drop * 2, 0)
	if Humanoid.CameraOffset ~= TargetOffset then Humanoid.CameraOffset = TargetOffset end
end)

if not LiveModifiers then
	LiveModifiers = Instance.new("Folder")
end

if not FloorReplicated then
	FloorReplicated = Instance.new("Folder")
end

Connections.FloorChanged = FloorValue:GetPropertyChangedSignal("Value"):Connect(function()
	if Unloading then return end
	Floor = FloorValue.Value
	if Floor == "Hotel" and RemotesFolder.Name == "Bricks" then Floor = "OldHotel" end
	if Toggles.PositionSpoof then SetPositionSpoof(Toggles.PositionSpoof.Value) end
end)

local FakeEvents = {
	Screech = Instance.new("RemoteEvent"),
	Shade   = Instance.new("RemoteEvent"),
	A90     = Instance.new("RemoteEvent"),
	Surge   = Instance.new("RemoteEvent"),
}

FakeEvents.Screech.Name  = "Screech"
FakeEvents.Shade.Name    = "ShadeResult"
FakeEvents.A90.Name      = "A90"
FakeEvents.Surge.Name    = "SurgeRemote"

FakeEvents.Screech_Real = RemotesFolder:FindFirstChild("Screech")
FakeEvents.Shade_Real   = RemotesFolder:FindFirstChild("ShadeResult")

if not FakeEvents.Screech_Real or not FakeEvents.Shade_Real then
	Functions.Notify({ Title = "Doors startup failed", Body = "Required remotes disappeared during initialization.", Time = 8 })
	shared.Hastelepasta = false
	SafeUnloadStep(function()
		if Library and type(Library.Unload) == "function" then Library:Unload() end
	end)
	SafeUnloadStep(function()
		local ESPLibrary = Abysall and Abysall.ESPLibrary
		if ESPLibrary and type(ESPLibrary.Unload) == "function" then ESPLibrary:Unload() end
	end)
	if getgenv().Abysall == Abysall then getgenv().Abysall = nil end
	return
end
FakeEvents.A90_Real     = RemotesFolder:FindFirstChild("A90")
FakeEvents.Surge_Real   = RemotesFolder:FindFirstChild("SurgeRemote")

if RemotesFolder:FindFirstChild("FootstepRemoteThatWeNeed") then
    local RealRemote = RemotesFolder:FindFirstChild("FootstepRemoteThatWeNeed")
    RealRemote:Destroy()

    local FakeRemote = Instance.new("RemoteEvent", RemotesFolder)
    FakeRemote.Name = "FootstepRemoteThatWeNeed"
end

Globals.FogInstances = {}
Globals.OldFog = Services.Lighting.FogEnd

for _, Object in Services.Lighting:GetChildren() do
	if Object:IsA("Atmosphere") then
		Object:SetAttribute("Density_Old", Object.Density)

		local AtmoConnection = Object:GetPropertyChangedSignal("Density"):Connect(function()
			if Object.Density ~= 0 then
				Object:SetAttribute("Density_Old", Object.Density)
			end
			if Toggles.RemoveCameraFog.Value then
				Object.Density = 0
			end
		end)

		Object.Destroying:Once(function()
			AtmoConnection:Disconnect()
		end)

		table.insert(Connections, AtmoConnection)
		table.insert(Globals.FogInstances, Object)
	end
end

Globals.SeekNodesFolder = Instance.new("Folder", Services.Workspace)
Globals.SeekNodesFolder.Name = Abysall.ESPLibrary:GenerateRandomString()

Globals.RoomsNodesFolder = Instance.new("Folder", Services.Workspace)
Globals.RoomsNodesFolder.Name = Abysall.ESPLibrary:GenerateRandomString()

Functions.SendChat = function(Message)
	local Folder = Services.ReplicatedStorage:FindFirstChild("DefaultChatSystemEvents") or Instance.new("Folder")
	local Event = Folder:FindFirstChild("SayMessageRequest") or Instance.new("RemoteEvent")
	Event:FireServer(Message, "All")
	local Channel = (Services.TextChatService:FindFirstChild("TextChannels") and Services.TextChatService.TextChannels:FindFirstChild("RBXGeneral")) or Instance.new("TextChannel")
	Channel:SendAsync(Message)
end

Functions.IsCrouching = function()
	if Floor == "Fools" or Floor == "OldHotel" then
		return Character:GetAttribute("Crouching")
	end
	return CollisionPart.CollisionGroup == "PlayerCrouching"
end

Functions.GetInjuriesSpeed = function()
	return 0.075 * (Humanoid.MaxHealth - Humanoid.Health)
end

Functions.GetCurrentSpeed = function()
	local Speed = 15
	Speed += Character:GetAttribute("SpeedBoost") or 0
	Speed += Character:GetAttribute("SpeedBoostBehind") or 0
	Speed += Character:GetAttribute("SpeedBoostExtra") or 0
	Speed += (Floor == "Party" and 10 or 0)
	Speed += (LiveModifiers:FindFirstChild("PlayerFast") and 3 or 0)
	Speed += (LiveModifiers:FindFirstChild("PlayerFaster") and 6 or 0)
	Speed += (LiveModifiers:FindFirstChild("PlayerFastest") and 20 or 0)
	Speed -= (LiveModifiers:FindFirstChild("PlayerSlow") and 3 or 0)
	Speed -= (LiveModifiers:FindFirstChild("PlayerSlowHealth") and Functions.GetInjuriesSpeed() or 0)
	if Functions.IsCrouching() then
		if LiveModifiers:FindFirstChild("PlayerCrouchSlow") then
			Speed -= 8
		elseif LiveModifiers:FindFirstChild("PlayerSlow") then
			Speed -= 8
		else
			Speed -= 5
		end
	end
	return Speed
end

Functions.GetMousePosition = function()
	if Library.IsMobile then
		return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
	end
	local MouseLocation = Services.UserInputService:GetMouseLocation()
	return Vector2.new(MouseLocation.X, MouseLocation.Y)
end

Functions.FormatOxygen = function(Oxygen)
	return "Oxygen: " .. (math.floor(Oxygen * 10) / 10) .. "%"
end

Functions.IsHidePersistent = function()
	return Floor == "Mines"
		or Floor == "Ripple"
		or Floor == "Party"
		or LiveModifiers:FindFirstChild("HideLevel2") ~= nil
end

Functions.GetPlayerFromMouse = function(TargetPart, MaxDistance)
	local Closest
	local ClosestDistance = math.huge

	for _, Player in Services.Players:GetPlayers() do
		local Char = Player.Character
		if Char then
			local Target = Char:FindFirstChild(TargetPart)
			if Target then
				local Result = Camera:WorldToViewportPoint(Target.Position)
				local ScreenPos = Vector2.new(Result.X, Result.Y)
				local Distance = (Functions.GetMousePosition() - ScreenPos).Magnitude
				if Player.Name ~= LocalPlayer.Name and Distance < ClosestDistance and Distance < MaxDistance then
					Closest = Target
					ClosestDistance = Distance
				end
			end
		end
	end
	return Closest
end

local EntityDistances = {
	["RushMoving"]    = 85,
	["Scribbles"]	  = 100,
	["BashMoving"]    = 150,
	["DronesStampede"] = 100,
	["AmbushMoving"]  = 150,
	["A60"]           = 125,
	["A120"]          = 85,
	["GlitchRush"]    = 90,
	["GlitchAmbush"]  = 175,
	["BackdoorRush"]  = 85,
	["CustomEntity"]  = 85,
}

Functions.GetNearestEntity = function(CheckDisabled, List, UseRaycasting)
	local Nearest = { Distance = math.huge, Object = nil }

	for _, Entity in Objects.Entities do
		if not Entity or not Entity:IsA("Model") or not Entity:IsDescendantOf(Services.Workspace) then continue end
		if not EntityDistances[Entity.Name] or not Entity.PrimaryPart then continue end

		local EntityData = Entities[Entity.Name]
		if not EntityData then continue end
		if List and List[EntityData.Alias] then continue end

		local Distance = LocalPlayer:DistanceFromCharacter(Entity.PrimaryPart.Position)
		if Distance < EntityDistances[Entity.Name] and Distance < Nearest.Distance then
			if not CheckDisabled or Entity:GetAttribute("Inactive") ~= true then
				Nearest.Distance = Distance
				Nearest.Object = Entity
			end
		end
	end
	return Nearest.Object
end

Functions.GetNearestFigure = function()
	local Nearest = { Distance = math.huge, Object = nil }
	local FigureNames = { FigureRig = true, FigureRagdoll = true, Figure = true }

	for _, Object in Objects.Entities do
		if Object:IsA("Model") and Object.PrimaryPart and FigureNames[Object.Name] then
			local Distance = LocalPlayer:DistanceFromCharacter(Object.PrimaryPart.Position)
			if Distance < Nearest.Distance and Distance < 25 then
				Nearest.Distance = Distance
				Nearest.Object = Object
			end
		end
	end
	return Nearest.Object
end

Functions.GetNearestHidingSpot = function()
	local Nearest = { Distance = math.huge, Object = nil }
	local LastHideSpot = Character:FindFirstChild("LastHideSpot")

	local function IsHidingSpotName(Name)
		if typeof(Name) ~= "string" then return false end
		return string.find(string.lower(Name), "hidingspot") or string.find(string.lower(Name), "hiding_spot")
	end

	local function GetHidePrompt(Object)
	if not Object then return nil end

	local Prompt = Object:FindFirstChild("HidePrompt") or Object:FindFirstChild("HidingPrompt")
	if Prompt then return Prompt end

	for _, Child in Object:GetDescendants() do
		if (Child:IsA("ProximityPrompt") or Child:IsA("InteractPrompt"))
			and (Child.Name == "HidePrompt" or Child.Name == "HidingPrompt" or IsHidingSpotName(Child.Name))
		then
			return Child
		end
	end

	if IsHidingSpotName(Object.Name) or IsHidingSpotName(Object.Parent and Object.Parent.Name) then
		return Object:FindFirstChild("HidePrompt") or Object:FindFirstChild("HidingPrompt")
	end

	return nil
	end

	local function TryObject(Object)
		if not Object or not Object:IsDescendantOf(Services.Workspace) then return end
		if not Object.PrimaryPart and not Object:FindFirstChildOfClass("BasePart") then return end
		local Prompt = GetHidePrompt(Object)
		if not Prompt then return end
		local PrimaryPart = Object.PrimaryPart or Object:FindFirstChildOfClass("BasePart")
		if not PrimaryPart then return end
		local Distance = LocalPlayer:DistanceFromCharacter(PrimaryPart.Position)
		if Distance < Prompt.MaxActivationDistance and Distance < Nearest.Distance then
			local Persistent = Functions.IsHidePersistent()
			if not Persistent or (LastHideSpot and LastHideSpot.Value ~= Object) or not LastHideSpot then
				Nearest.Distance = Distance
				Nearest.Object = Object
			end
		end
	end

	for _, Object in Objects.HidingSpots do
		TryObject(Object)
	end

	return Nearest.Object
end

Functions.GetNearestTurnNode = function()
	local Nearest = { Distance = math.huge, Object = nil }

	for _, Node in Objects.SeekNodes do
		local Distance = LocalPlayer:DistanceFromCharacter(Node.Position)
		if Distance < Options.AutoSteerMinecartTurnDistance.Value and Distance < Nearest.Distance then
			Nearest.Distance = Distance
			Nearest.Object = Node
		end
	end
	return Nearest.Object
end

Functions.GetNearestDuckBoard = function()
	local Nearest = { Distance = math.huge, Object = nil }

	for _, Board in Objects.SeekDuckBoards do
		if Board.PrimaryPart then
			local Distance = LocalPlayer:DistanceFromCharacter(Board.PrimaryPart.Position)
			if Distance < Options.AutoSteerMinecartDuckDistance.Value and Distance < Nearest.Distance then
				Nearest.Distance = Distance
				Nearest.Object = Board
			end
		end
	end
	return Nearest.Object
end

Functions.GetCurrentAnchor = function()
	local AnchorCode = Globals.MainUI.AnchorHintFrame.AnchorCode.Text
	for _, Anchor in Objects.Objectives do
		if Anchor.Name == "MinesAnchor" and Anchor:FindFirstChild("Sign") then
			if Anchor.Sign.TextLabel.Text == AnchorCode then
				return Anchor
			end
		end
	end
end

Functions.GetMinecart = function()
	return Camera:FindFirstChild("MinecartRig") ~= nil
end

Functions.HasItem = function(Name, OnlyCharacter)
	if not OnlyCharacter and LocalPlayer.Backpack:FindFirstChild(Name) then
		return LocalPlayer.Backpack:FindFirstChild(Name)
	elseif Character:FindFirstChild(Name) then
		return Character:FindFirstChild(Name)
	end
end

Functions.GetFlyVelocity = function()
	if Humanoid.MoveDirection == Vector3.zero then
		return Humanoid.MoveDirection
	end
	local LookFlat = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z)
	local FlatFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + LookFlat)
	local Velocity = (Camera.CFrame * CFrame.new(FlatFrame:VectorToObjectSpace(Humanoid.MoveDirection))).Position - Camera.CFrame.Position
	if Velocity == Vector3.zero then
		return Velocity
	end
	return Velocity.Unit
end

Globals.PromptContainer = Instance.new("Folder")
Globals.PromptContainer.Name = "PromptContainer"
Globals.PromptContainer.Parent = GetHiddenContainer()

local function IsPromptInWorkspaceOrContainer(Prompt)
	return Prompt:IsDescendantOf(Services.Workspace)
		or Globals.PromptContainer and Prompt:IsDescendantOf(Globals.PromptContainer) or false
end

local function UpdateESPColor(Object, Color)
  if LastESPColor[Object] == Color then return end
  LastESPColor[Object] = Color
  Abysall.ESPLibrary:UpdateObjectColor(Object, Color)
end

Functions.AddESP = function(ESPOptions, RoomBased)
	local Object = ESPOptions.Object

	if ESPBlacklist[Object] then
		return
	end

	if RoomBased then
		local ExistingConnection = ESPConnections[Object]
		if ExistingConnection then
			ExistingConnection:Disconnect()
			ESPConnections[Object] = nil
			local ExistingPosition = table.find(Connections, ExistingConnection)
			if ExistingPosition then table.remove(Connections, ExistingPosition) end
		end
		local CurrentRoom = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
		local ObjectRoom = tonumber(Object:GetAttribute("ParentRoom"))

		if ObjectRoom == CurrentRoom or (table.find(Objects.Doors, Object) and ObjectRoom == CurrentRoom + 1) then
        LastESPColor[Object] = nil
        Abysall.ESPLibrary:AddESP(ESPOptions)
      end

		local RoomConnection = LocalPlayer:GetAttributeChangedSignal("CurrentRoom"):Connect(function()
			if Abysall.ESPLibrary.ColorTable[Object] then
				ESPOptions.Color = Abysall.ESPLibrary.ColorTable[Object]
			end

			local NewCurrentRoom = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
			local ObjRoom = tonumber(Object:GetAttribute("ParentRoom"))

			if ObjRoom == NewCurrentRoom or (table.find(Objects.Doors, Object) and ObjRoom == NewCurrentRoom + 1) then
          LastESPColor[Object] = nil
          Abysall.ESPLibrary:AddESP(ESPOptions)
        else
          LastESPColor[Object] = nil
          Abysall.ESPLibrary:RemoveESP(Object)
        end
		end)

		table.insert(Connections, RoomConnection)
		ESPConnections[Object] = RoomConnection

		Object.Destroying:Once(function()
        RoomConnection:Disconnect()
        if ESPConnections[Object] == RoomConnection then ESPConnections[Object] = nil end
        LastESPColor[Object] = nil
        if Abysall then
				Abysall.ESPLibrary:RemoveESP(Object)
			end
			local Pos = table.find(Connections, RoomConnection)
			if Pos then table.remove(Connections, Pos) end
		end)
  else
    LastESPColor[Object] = nil
    Abysall.ESPLibrary:AddESP(ESPOptions)
  end
end

Functions.RemoveESP = function(Object)
  LastESPColor[Object] = nil
  local Conn = ESPConnections[Object]
	if Conn then
		Conn:Disconnect()
		ESPConnections[Object] = nil
		local Pos = table.find(Connections, Conn)
		if Pos then table.remove(Connections, Pos) end
	end
	local Library = Abysall and Abysall.ESPLibrary
	if Library then pcall(function() Library:RemoveESP(Object) end) end
end

Functions.BlacklistESP = function(Object)
	ESPBlacklist[Object] = true
end

local function GetMainHealthbar(MainFrame)
	if typeof(MainFrame) ~= "Instance" then return nil end
	local Bar = MainFrame:FindFirstChild("Healthbar")
	return Bar and Bar:IsA("GuiObject") and Bar or nil
end

local function GetHerbEffects()
	local UI = Globals and Globals.MainUI
	if typeof(UI) ~= "Instance" then return nil end
	local MainFrame = UI:FindFirstChild("MainFrame")
	local Bar = GetMainHealthbar(MainFrame)
	if not Bar then return nil end
	local Effects = Bar:FindFirstChild("Effects")
	return typeof(Effects) == "Instance" and Effects or nil
end

local function IsHerbEffectActive()
	local Effects = GetHerbEffects()
	local Herb = Effects and Effects:FindFirstChild("HerbGreenEffect")
	return Herb ~= nil and Herb:IsA("GuiObject") and Herb.Visible == true
end

local function GetEffectsFromFrame(MainFrame)
	local Bar = GetMainHealthbar(MainFrame)
	if not Bar then return nil end
	local Effects = Bar:FindFirstChild("Effects")
	return typeof(Effects) == "Instance" and Effects or nil
end

local function ResolveDoorNumber(obj, floor)
	if typeof(obj) ~= "Instance" then return nil end
	local parent = obj.Parent
	local grandparent = parent and parent.Parent
	local number = (parent and tonumber(parent.Name)) or (grandparent and tonumber(grandparent.Name))
	if not number or number ~= number or number == math.huge or number == -math.huge then return nil end
	local resolved = number + 1
	if floor == "Mines" then
		resolved += 100
	elseif floor == "Backdoor" then
		resolved -= 50
	end
	if resolved ~= resolved or resolved == math.huge or resolved == -math.huge then return nil end
	return resolved
end

local function FormatDoorEspLabel(obj, floor)
	local number = ResolveDoorNumber(obj, floor)
	if not number then return nil end
	return "Door " .. tostring(number)
end

local function ApplyDoorEsp(obj, numObj, floor, color, addFn, removeFn)
	if typeof(obj) ~= "Instance" then return end
	if not obj:IsDescendantOf(Services.Workspace) then
		if removeFn then removeFn(obj) end
		return
	end
	local label = FormatDoorEspLabel(numObj or obj, floor)
	if not label then
		if removeFn then removeFn(obj) end
		return
	end
	if addFn then
		addFn({ Object = obj, Text = label, Color = color }, true)
	end
end

local function SyncDoorEspList(list, enabled, floor, color, addFn, removeFn)
	if type(list) ~= "table" then return end
	for _, obj in list do
		if typeof(obj) == "Instance" then
			if enabled then
				ApplyDoorEsp(obj, obj, floor, color, addFn, removeFn)
			elseif removeFn then
				removeFn(obj)
			end
		end
	end
end

Functions.GetDoorNumber = function(obj)
	local number = ResolveDoorNumber(obj, Floor)
	return number and tostring(number) or nil
end

Functions.GetLibraryCode = function()
	local Paper = Character:FindFirstChild("LibraryHintPaper")
		or Character:FindFirstChild("LibraryHintPaperHard")
		or LocalPlayer.Backpack:FindFirstChild("LibraryHintPaper")
		or LocalPlayer.Backpack:FindFirstChild("LibraryHintPaperHard")

	if Paper and Paper:FindFirstChild("UI") then
		local Code = {}
		local CodeLength = Floor == "Fools" and 10 or 5
		for I = 1, CodeLength do Code[I] = "_" end

		local HintChildren = LocalPlayer.PlayerGui.PermUI.Hints:GetChildren()
		local UIChildren = Paper.UI:GetChildren()

		for _, Hint in HintChildren do
			for _, UIChild in UIChildren do
				if Hint:IsA("ImageLabel") and UIChild:IsA("ImageLabel")
					and Hint.ImageRectOffset == UIChild.ImageRectOffset
					and Code[tonumber(UIChild.Name)]
				then
					Code[tonumber(UIChild.Name)] = Hint.TextLabel.Text
				end
			end
		end
		return table.concat(Code)
	end
	return Floor == "Fools" and "__________" or "_____"
end

Globals.UsedRandomCodes = {}
Functions.GetRandomCode = function()
    local CodeTemplate = Functions.GetLibraryCode()
    if not CodeTemplate then
        return nil
    end

    local NewCode
    local Tries = 0
    repeat
        NewCode = CodeTemplate:gsub("_", function()
            return tostring(math.random(0, 9))
        end)
        Tries = Tries + 1
    until not Globals.UsedRandomCodes[NewCode] or Tries >= 10

    Globals.UsedRandomCodes[NewCode] = true
    return NewCode
end

local Window = Library:CreateWindow({
	Title = "Abysall Hub Continued",
	Footer = "dsc.gg/abysallhubcontinued",
	NotifySide = "Right",
	ShowCustomCursor = false,
	AutoShow = true,
	Center = true,
	TabPadding = 3,
	MenuFadeTime = 0,
	CornerRadius = 6,
})



Abysall.Interface.ApplyInfoTab(Window)

local Tabs = {
	General = Window:AddTab("General", "house"),
	Exploits = Window:AddTab("Exploits", "shield"),
	Visuals = Window:AddTab("Visuals", "eye"),
	Floors = Window:AddTab("Floors", "earth"),
	Archives = Window:AddTab("Archives", "rbxassetid://104508835882225"),
	Stairwell = Window:AddTab("Stairwell", "rbxassetid://80017304328364"),
	Halloween = Window:AddTab("New - Halloween", "rbxassetid://101034055693026"),
}

Groupboxes.General_Character = Tabs.General:AddLeftGroupbox("Character")
Groupboxes.General_Character:AddSlider("SpeedBoostSlider", {
	Text = "Speed Boost", Min = 0, Max = 100, Default = 0, Rounding = 0, Compact = true
})
Groupboxes.General_Character:AddToggle("SpeedBoostToggle", {
	Text = "Enable Speed Boost", Default = false, Tooltip = "Increases your walkspeed by the specified amount."
})
Groupboxes.General_Character:AddToggle("FlyToggle", {
	Text = "Fly", Default = false, Tooltip = "Allows you to freely fly around the map."
})
Toggles.FlyToggle:AddKeyPicker("FlyKeybind", {
	Text = "Fly", Default = "F", Mode = "Toggle", SyncToggleState = true
})
Groupboxes.General_Character:AddSlider("FlySpeed", {
	Text = "Fly Speed", Min = 0, Max = 115, Default = 20, Rounding = 0, Compact = true
})
Groupboxes.General_Character:AddDivider()
Groupboxes.General_Character:AddToggle("NoclipToggle", {
	Text = "Noclip", Default = false, Tooltip = "Allows your character to pass through solid objects."
})
Groupboxes.General_Character:AddToggle("RemoveClosetDelay", {
	Text = "Remove Closet Delay", Default = false,
	Tooltip = "Removes the short window where you can't exit out of a closet after the animation finishes."
})
Groupboxes.General_Character:AddToggle("RemoveAcceleration", {
	Text = "Remove Acceleration", Default = false, Tooltip = "Prevents your character from sliding while moving."
})

local CustomPhysics

Options.SpeedBoostSlider:OnChanged(function(Value)
	if RemotesFolder:FindFirstChild("Crouch") then
		RemotesFolder.Crouch:FireServer(Value and true or Functions.IsCrouching(), true)
	end
end)

Toggles.NoclipToggle:AddKeyPicker("NoclipKeybind", {
	Text = "Noclip", Default = "N", Mode = "Toggle", SyncToggleState = true
})
Toggles.RemoveAcceleration:OnChanged(function(Value)
	for Index, Old in PartProperties do
		Index.CustomPhysicalProperties = Value and CustomPhysics or Old
	end
end)

Groupboxes.General_Character:AddDivider()
Groupboxes.General_Character:AddToggle("EnableCharacterJump", {
	Text = "Enable Jumping", Default = false, Tooltip = "Allows your character to jump."
})
Groupboxes.General_Character:AddToggle("EnableCharacterSlide", {
	Text = "Enable Sliding", Default = false, Tooltip = "Allows your character to slide."
})
Groupboxes.General_Character:AddToggle("InfiniteJumps", {
	Text = "Infinite Jumps", Default = false, Tooltip = "Allows you to jump while in the air."
})

local OldJump = false
local OldSlide = false

Toggles.SpeedBoostToggle:OnChanged(function(Value)
	if Humanoid then
		Humanoid.WalkSpeed = Functions.GetCurrentSpeed() + (Value and Options.SpeedBoostSlider.Value or 0)
	end
end)
Toggles.EnableCharacterJump:OnChanged(function(Value)
	if Character then
		Character:SetAttribute("CanJump", Value and true or OldJump)
	end
end)
Toggles.EnableCharacterSlide:OnChanged(function(Value)
	if Character then
		Character:SetAttribute("CanSlide", Value and true or OldSlide)
	end
end)

Groupboxes.General_Self = Tabs.General:AddLeftGroupbox("Self")
Groupboxes.General_Self:AddToggle("DoorReachToggle", {
	Text = "Door Reach", Default = false, Tooltip = "Allows you to open doors from further away."
})
Groupboxes.General_Self:AddToggle("DisableIdleKick", {
	Text = "Disable Idle Kick", Default = false, Tooltip = "Prevents the kick from being idle for 20 minutes."
})
Toggles.DisableIdleKick:OnChanged(function(Value)
	if Functions.CheckCompatability({"getconnections"}) then
		for _, Conn in Abysall.Environment.getconnections(LocalPlayer.Idled) do
			if Value then Conn:Disable() else Conn:Enable() end
		end
	end
end)
Connections.Idled = LocalPlayer.Idled:Connect(function()
	if Toggles.DisableIdleKick.Value then
		Services.VirtualUser:CaptureController()
		Services.VirtualUser:ClickButton2(Vector2.new())
	end
end)

Groupboxes.General_Self:AddDivider()
Groupboxes.General_Self:AddSlider("PromptReachSlider", {
	Text = "Prompt Reach Multiplier", Min = 1, Max = 2, Default = 1, Rounding = 1, Compact = true
})
Groupboxes.General_Self:AddToggle("InstantPrompts", {
	Text = "Instant Prompts", Default = false, Tooltip = "Allows you to trigger all prompts instantly."
})
Groupboxes.General_Self:AddToggle("PromptClip", {
	Text = "Prompt Clip", Default = false, Tooltip = "Allows you to interact with prompts through walls."
})

Options.PromptReachSlider:OnChanged(function(Value)
	for _, Prompt in Objects.Prompts do
		Prompt.MaxActivationDistance = Prompt:GetAttribute("MaxActivationDistance_Old") * Value
	end
end)
Toggles.InstantPrompts:OnChanged(function(Value)
	for _, Prompt in Objects.Prompts do
		Prompt.HoldDuration = Value and 0 or Prompt:GetAttribute("HoldDuration_Old")
	end
end)
Toggles.PromptClip:OnChanged(function(Value)
	for _, Prompt in Objects.Prompts do
		Prompt.RequiresLineOfSight = Value and false or Prompt:GetAttribute("RequiresLineOfSight_Old")
	end
end)

Groupboxes.Self_Automation = Tabs.General:AddRightGroupbox("Automation")
Groupboxes.Self_Automation:AddToggle("AutoBreakerBox", {
	Text = "Auto Breaker Box", Default = false, Tooltip = "Automatically solves the breaker box."
})
Groupboxes.Self_Automation:AddToggle("AutoSolveAnchors", {
	Text = "Auto Solve Anchors", Default = false,
	Tooltip = "Automatically enters the correct code into anchors when you are near them."
})
Toggles.AutoBreakerBox:OnChanged(function(Value)
	if Value and CurrentRooms:FindFirstChild("ElevatorBreaker", true) then
		if not Globals.BreakerBoxInteracted then
			if not Globals.BreakerBoxNotified then
				Functions.Notify({ Title = "Interact with the breaker box.", Body = "It will be automatically solved." })
				Globals.BreakerBoxInteracted = true
			end
		else
			RemotesFolder.EBF:FireServer()
		end
	end
end)

Groupboxes.Self_Automation:AddToggle("AutoHeartbeatMinigame", { Text = "Auto Heartbeat Minigame", Default = false, Tooltip = "Prevents the 'Figure' minigame from ever failing.", Disabled = not Functions.CheckCompatability({"hookmetamethod", "newcclosure", "getnamecallmethod"}), DisabledTooltip = Globals.IncompatibleMessage })
Groupboxes.Self_Automation:AddDivider()
Groupboxes.Self_Automation:AddToggle("AutoUnlockPadlockToggle", {
	Text = "Auto Unlock Padlock", Default = false, Tooltip = "Automatically enters the code into the library padlock."
})
Groupboxes.Self_Automation:AddSlider("AutoUnlockPadlockSlider", {
	Text = "Unlock Distance", Min = 1, Max = 50, Default = 10, Rounding = 0, Compact = true
})
Groupboxes.Self_Automation:AddToggle("AutoLibraryGuessCode", {
	Text = "Guess Library Code", Default = false,
	Tooltip = "Attempts to guess the library code, but collecting some books is also necessary."
})
Groupboxes.Self_Automation:AddDivider()
Groupboxes.Self_Automation:AddToggle("AutoLibrary", {
	Text = "Auto Library", Default = false,
	Tooltip = "Automatically gets books and paper."
})
Groupboxes.Self_Automation:AddToggle("SkipSeekHotel", {
	Text = "Skip Seek (Hotel)",
	Default = false,
	Tooltip = "Skips the entire Seek sections.",
})
Groupboxes.Self_Automation:AddToggle("AutoBreakerRoom", {
	Text = "Auto Breaker Room",
	Default = false,
	Tooltip = "Automatically completes the breaker sequence in Hotel Room 100.",
})
Groupboxes.Self_Automation:AddDivider()
Toggles.AutoHotel = Groupboxes.Self_Automation:AddToggle("AutoHotel", {
	Text = "Auto Hotel",
	Tooltip = "Automatically progresses through the hotel floor.",
	Risky = Floor ~= "Ballz",
	Default = false
})
Toggles.AutoHotelIgnoreEntities = Groupboxes.Self_Automation:AddToggle("AutoHotelIgnoreEntities", {
	Text = "Ignore Entities",
	Tooltip = "Skip all entity waits and pauses.",
	Default = false
})
Groupboxes.Self_Automation:AddDivider()
Groupboxes.Self_Automation:AddToggle("AutoInteractToggle", {
	Text = "Auto Interact", Default = false, Tooltip = "Automatically triggers nearby prompts."
})
Toggles.AutoInteractToggle:AddKeyPicker("AutoInteractKeybind", {
    Text = "Auto Interact",
    Default = "R",
    Mode = "Toggle",
    SyncToggleState = true
})
Groupboxes.Self_Automation:AddDropdown("AutoInteractIgnoreList", {
	Text = "Ignore List",
	Values = { "Glitch Fragments", "Jeff Items", "Dropped Items", "Currency", "Minecarts", "Locks" },
	Default = { "Glitch Fragments", "Jeff Items", "Dropped Items" },
	Multi = true, AllowNull = true
})
Groupboxes.Self_Automation:AddDivider()
Groupboxes.Self_Automation:AddToggle("AutoClosetToggle", {
	Text = "Auto Closet", Default = false,
	Tooltip = "Automatically hides in a nearby closet when an entity is near."
})
Toggles.AutoClosetToggle:AddKeyPicker("AutoClosetKeybind", {
	Text = "Auto Closet", Default = "Q", Mode = "Toggle", SyncToggleState = true
})
Groupboxes.Self_Automation:AddDropdown("AutoClosetEntityList", {
	Text = "Ignore List",
	Values = { "Rush", "Ambush", "Blitz", "DronesStampede", "Scribbles", "A-60", "A-120", "AR0xMBUSH", "RNIUSHCG==" },
	Multi = true, AllowNull = true
})
Groupboxes.Self_Automation:AddToggle("SpectateEntityToggle", {
	Text = "Spectate Entity",
	Default = false,
	Tooltip = "Spectates the entity while auto hiding."
})
Groupboxes.Self_Automation:AddDropdown("SpecateEntityMode", {
	Values = {"Player to Entity", "Entity to Player"},
	Default = 1,
	AllowNull = true
})

Groupboxes.Self_Misc = Tabs.General:AddRightGroupbox("Miscellaneous")
Groupboxes.Self_Misc:AddButton({
	Text = "Play Again", Tooltip = "Makes you join a new run, click again to cancel.", DoubleClick = true,
	Func = function() RemotesFolder.PlayAgain:FireServer() end
})
Groupboxes.Self_Misc:AddButton({
	Text = "Return to Lobby", Tooltip = "Makes you teleport back to the lobby.", DoubleClick = true,
	Func = function() RemotesFolder.Lobby:FireServer() end
})
Groupboxes.Self_Misc:AddButton({
	Text = "Revive",
	Tooltip = "Makes you revive, if you have a revive and haven't already revived in this run.",
	DoubleClick = true,
	Func = function() RemotesFolder.Revive:FireServer() end
})
Groupboxes.Self_Misc:AddButton({
	Text = "Reset Character",
	Tooltip = "Kills your character on the server. (takes around 20 seconds if replicatesignal isn't supported)",
	DoubleClick = true,
	Func = function()
		Globals.SelfKilled = true
		if Functions.CheckCompatability({"replicatesignal"}) then
			Abysall.Environment.replicatesignal(LocalPlayer.Kill)
		else
			if RemotesFolder:FindFirstChild("Underwater") then
				RemotesFolder.Underwater:FireServer(true)
			else
				Humanoid.Health = 0
			end
		end
	end
})


Tabs.General:UpdateWarningBox({
	Visible = true,
	Title = "Risk Warning",
	Text = "Features highlighted in red are risky.",
})


Toggles.SkipSeekHotel:OnChanged(function(Value)
	CancelOwnedWorker(SkipSeekHotelWorker)
	SkipSeekHotelWorker = nil
	if not Value or Floor ~= "Hotel" or Unloading then return end

	SkipSeekHotelWorker = task.spawn(function()

		local currentRooms

		repeat
			if not Toggles.SkipSeekHotel.Value or Floor ~= "Hotel" then
				return
			end
			currentRooms = workspace:FindFirstChild("CurrentRooms")
			task.wait()
		until currentRooms

		local lastTriggerRoom = nil

		while Toggles.SkipSeekHotel.Value and Floor == "Hotel" and not Unloading do
			local triggerRoom = nil

			repeat
				if not Toggles.SkipSeekHotel.Value or Floor ~= "Hotel" then
					return
				end

				currentRooms = workspace:FindFirstChild("CurrentRooms")
				local currentRoomNum = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))

				if currentRoomNum and currentRoomNum ~= lastTriggerRoom then
					local room = currentRooms and currentRooms:FindFirstChild(tostring(currentRoomNum))
					if room then
						local trigger = room:WaitForChild("TriggerEventCollision", 0.5)
						if trigger then
							triggerRoom = currentRoomNum
						end
					end
				end

				task.wait()
			until triggerRoom

			lastTriggerRoom = triggerRoom

			local roomNum = triggerRoom

			while Toggles.SkipSeekHotel.Value and Floor == "Hotel" and not Unloading do
				roomNum += 1

				local room
				repeat
					if not Toggles.SkipSeekHotel.Value or Floor ~= "Hotel" then
						return
					end
					currentRooms = workspace:FindFirstChild("CurrentRooms")
					room = currentRooms and currentRooms:FindFirstChild(tostring(roomNum))
					task.wait()
				until room

				local hasSeekArm = false
				local assets = room:FindFirstChild("Assets")
				if assets then
					for _, child in ipairs(assets:GetChildren()) do
						if child.Name == "Seek_Arm" then
							hasSeekArm = true
							break
						end
					end
				end

				local door
				repeat
					if not Toggles.SkipSeekHotel.Value or Floor ~= "Hotel" then
						return
					end
					door = room:FindFirstChild("Door", true)
					task.wait()
				until door

				repeat
					if not Toggles.SkipSeekHotel.Value or Floor ~= "Hotel" then
						return
					end
					if Character then
						Character:PivotTo(door:GetPivot())
					end
					task.wait()
				until door:GetAttribute("Opened") == true

				if hasSeekArm then
					if not Character then
						return
					end

					local voidCFrame = Character:GetPivot() + Vector3.new(0, -2500, 0)

					task.wait(0.25)

					for _ = 1, 20 do
						Character:PivotTo(voidCFrame)
						task.wait()
					end

					task.wait(0.3)

					for _ = 1, 15 do
						Character:PivotTo(voidCFrame)
						task.wait()
					end

					task.wait(0.2)

					for _ = 1, 10 do
						Character:PivotTo(voidCFrame)
						task.wait()
					end
					break
				end
			end
		end
	end)
end)

Toggles.AutoLibrary:OnChanged(function(AutoLibraryEnabled)
	if AutoLibraryConnection then
		task.cancel(AutoLibraryConnection)
		AutoLibraryConnection = nil
	end

	if AutoLibraryRoomConnection then
		AutoLibraryRoomConnection:Disconnect()
		AutoLibraryRoomConnection = nil
	end

	if not AutoLibraryEnabled then
		return
	end

	AutoLibraryConnection = task.spawn(function()
		local AutoLibraryPlayers = game:GetService("Players")
		local AutoLibraryLocalPlayer = AutoLibraryPlayers.LocalPlayer
		local AutoLibraryCharacter = AutoLibraryLocalPlayer.Character or AutoLibraryLocalPlayer.CharacterAdded:Wait()
		local AutoLibraryHumanoidRootPart = AutoLibraryCharacter:WaitForChild("HumanoidRootPart")

		local AutoLibraryCurrentRooms = workspace:WaitForChild("CurrentRooms")
		local AutoLibraryRoom50 = AutoLibraryCurrentRooms:WaitForChild("50")
		local AutoLibraryLiveHintBooks = {}
		local AutoLibraryHintPaperObtained = false

		local function AutoLibraryIsInRoom50(AutoLibraryObject)
			return AutoLibraryCurrentRooms == workspace:FindFirstChild("CurrentRooms")
				and AutoLibraryRoom50.Parent == AutoLibraryCurrentRooms
				and AutoLibraryObject
				and AutoLibraryObject:IsDescendantOf(AutoLibraryRoom50)
				and AutoLibraryObject:IsDescendantOf(AutoLibraryCurrentRooms)
				and AutoLibraryObject:IsDescendantOf(workspace)
		end

		local function AutoLibraryIsActuallyInRoom50()
			return tonumber(AutoLibraryLocalPlayer:GetAttribute("CurrentRoom")) == 50
		end

		while AutoLibraryEnabled and not AutoLibraryIsActuallyInRoom50() and not Unloading do
			task.wait(0.05)
		end

		if not AutoLibraryEnabled or Unloading then
			return
		end

		local function AutoLibraryHasHintPaper()
			AutoLibraryCharacter = AutoLibraryLocalPlayer.Character

			if not AutoLibraryCharacter then
				return false
			end

			local AutoLibraryBackpackPaper = AutoLibraryLocalPlayer.Backpack:FindFirstChild("LibraryHintPaper", true)
			local AutoLibraryCharacterPaper = AutoLibraryCharacter:FindFirstChild("LibraryHintPaper", true)

			return AutoLibraryBackpackPaper ~= nil or AutoLibraryCharacterPaper ~= nil
		end

		local function AutoLibraryGetObjectCFrame(AutoLibraryObject)
			if not AutoLibraryIsActuallyInRoom50() then
				return nil
			end

			if not AutoLibraryIsInRoom50(AutoLibraryObject) then
				return nil
			end

			if AutoLibraryObject:IsA("Model") then
				return AutoLibraryObject:GetPivot()
			elseif AutoLibraryObject:IsA("BasePart") then
				return AutoLibraryObject.CFrame
			end

			local AutoLibraryObjectPart = AutoLibraryObject:FindFirstChildWhichIsA("BasePart", true)

			if AutoLibraryObjectPart then
				return AutoLibraryObjectPart.CFrame
			end

			return nil
		end

		local function AutoLibraryFindBooks(AutoLibraryObject)
			if not AutoLibraryIsActuallyInRoom50() then
				return
			end

			if not AutoLibraryIsInRoom50(AutoLibraryObject) then
				return
			end

			if AutoLibraryObject.Name == "LiveHintBook" then
				if not table.find(AutoLibraryLiveHintBooks, AutoLibraryObject) then
					table.insert(AutoLibraryLiveHintBooks, AutoLibraryObject)
				end
			end

			for _, AutoLibraryDescendant in ipairs(AutoLibraryObject:GetDescendants()) do
				if AutoLibraryDescendant.Name == "LiveHintBook"
					and AutoLibraryIsInRoom50(AutoLibraryDescendant) then

					if not table.find(AutoLibraryLiveHintBooks, AutoLibraryDescendant) then
						table.insert(AutoLibraryLiveHintBooks, AutoLibraryDescendant)
					end
				end
			end
		end

		for _, AutoLibraryDescendant in ipairs(AutoLibraryRoom50:GetDescendants()) do
			if not AutoLibraryEnabled or not AutoLibraryIsActuallyInRoom50() then
				return
			end

			if AutoLibraryDescendant.Name == "LiveHintBook"
				and AutoLibraryIsInRoom50(AutoLibraryDescendant) then

				if not table.find(AutoLibraryLiveHintBooks, AutoLibraryDescendant) then
					table.insert(AutoLibraryLiveHintBooks, AutoLibraryDescendant)
				end
			end
		end

		AutoLibraryRoomConnection = AutoLibraryRoom50.DescendantAdded:Connect(function(AutoLibraryAddedObject)
			if Unloading or not AutoLibraryEnabled then
				return
			end

			if not AutoLibraryIsActuallyInRoom50() then
				return
			end

			if not AutoLibraryIsInRoom50(AutoLibraryAddedObject) then
				return
			end

			AutoLibraryFindBooks(AutoLibraryAddedObject)
		end)

		while AutoLibraryEnabled and not Unloading
			and AutoLibraryIsActuallyInRoom50()
			and #AutoLibraryLiveHintBooks < 3 do

			for _, AutoLibraryDescendant in ipairs(AutoLibraryRoom50:GetDescendants()) do
				if not AutoLibraryEnabled or not AutoLibraryIsActuallyInRoom50() then
					return
				end

				if AutoLibraryDescendant.Name == "LiveHintBook"
					and AutoLibraryIsInRoom50(AutoLibraryDescendant)
					and not table.find(AutoLibraryLiveHintBooks, AutoLibraryDescendant) then

					table.insert(AutoLibraryLiveHintBooks, AutoLibraryDescendant)
				end
			end

			if #AutoLibraryLiveHintBooks >= 3 then
				break
			end

			task.wait(0.05)
		end

		while AutoLibraryEnabled and not Unloading
			and AutoLibraryIsActuallyInRoom50()
			and not AutoLibraryHintPaperObtained do

			if AutoLibraryHasHintPaper() then
				AutoLibraryHintPaperObtained = true
				break
			end

			for AutoLibraryIndex = #AutoLibraryLiveHintBooks, 1, -1 do
				if not AutoLibraryIsActuallyInRoom50() then
					return
				end

				local AutoLibraryLiveHintBook = AutoLibraryLiveHintBooks[AutoLibraryIndex]

				if not AutoLibraryIsInRoom50(AutoLibraryLiveHintBook) then
					table.remove(AutoLibraryLiveHintBooks, AutoLibraryIndex)
					continue
				end

				while AutoLibraryEnabled and not Unloading
					and AutoLibraryIsActuallyInRoom50()
					and not AutoLibraryHintPaperObtained
					and AutoLibraryLiveHintBook.Parent
					and AutoLibraryIsInRoom50(AutoLibraryLiveHintBook) do

					if AutoLibraryHasHintPaper() then
						AutoLibraryHintPaperObtained = true
						break
					end

					AutoLibraryCharacter = AutoLibraryLocalPlayer.Character or AutoLibraryLocalPlayer.CharacterAdded:Wait()
					AutoLibraryHumanoidRootPart = AutoLibraryCharacter:FindFirstChild("HumanoidRootPart")

					if not AutoLibraryHumanoidRootPart then
						task.wait()
						continue
					end

					local AutoLibraryBookCFrame = AutoLibraryGetObjectCFrame(AutoLibraryLiveHintBook)

					if AutoLibraryBookCFrame
						and AutoLibraryIsActuallyInRoom50()
						and AutoLibraryIsInRoom50(AutoLibraryLiveHintBook) then

						AutoLibraryHumanoidRootPart.CFrame = AutoLibraryBookCFrame
					end

					for _, AutoLibraryPromptDescendant in ipairs(AutoLibraryLiveHintBook:GetDescendants()) do
						if AutoLibraryPromptDescendant:IsA("ProximityPrompt")
							and AutoLibraryIsInRoom50(AutoLibraryPromptDescendant)
							and AutoLibraryIsActuallyInRoom50() then

							fireproximityprompt(AutoLibraryPromptDescendant)
						end
					end

					task.wait(0.05)
				end

				if AutoLibraryHintPaperObtained then
					break
				end
			end

			if AutoLibraryHasHintPaper() then
				AutoLibraryHintPaperObtained = true
				break
			end

			local AutoLibraryHintPaper = AutoLibraryRoom50:FindFirstChild("LibraryHintPaper", true)

			if AutoLibraryHintPaper
				and AutoLibraryIsInRoom50(AutoLibraryHintPaper)
				and AutoLibraryIsActuallyInRoom50() then

				while AutoLibraryEnabled and not Unloading
					and AutoLibraryIsActuallyInRoom50()
					and not AutoLibraryHintPaperObtained
					and AutoLibraryHintPaper.Parent
					and AutoLibraryIsInRoom50(AutoLibraryHintPaper) do

					if AutoLibraryHasHintPaper() then
						AutoLibraryHintPaperObtained = true
						break
					end

					AutoLibraryCharacter = AutoLibraryLocalPlayer.Character or AutoLibraryLocalPlayer.CharacterAdded:Wait()
					AutoLibraryHumanoidRootPart = AutoLibraryCharacter:FindFirstChild("HumanoidRootPart")

					if not AutoLibraryHumanoidRootPart then
						task.wait()
						continue
					end

					local AutoLibraryPaperCFrame = AutoLibraryGetObjectCFrame(AutoLibraryHintPaper)

					if AutoLibraryPaperCFrame
						and AutoLibraryIsActuallyInRoom50()
						and AutoLibraryIsInRoom50(AutoLibraryHintPaper) then

						AutoLibraryHumanoidRootPart.CFrame = AutoLibraryPaperCFrame * CFrame.new(0, 5, 0)
					end

					for _, AutoLibraryPromptDescendant in ipairs(AutoLibraryHintPaper:GetDescendants()) do
						if AutoLibraryPromptDescendant:IsA("ProximityPrompt")
							and AutoLibraryIsInRoom50(AutoLibraryPromptDescendant)
							and AutoLibraryIsActuallyInRoom50() then

							fireproximityprompt(AutoLibraryPromptDescendant)
						end
					end

					task.wait(0.05)
				end
			end

			task.wait(0.05)
		end
	end)
end)

Toggles.AutoBreakerRoom:OnChanged(function(AutoBreakerRoomEnabled)
	if AutoBreakerRoomConnection then
		task.cancel(AutoBreakerRoomConnection)
		AutoBreakerRoomConnection = nil
	end

	if not AutoBreakerRoomEnabled then
		return
	end

	local AutoBreakerRoomGateFireTime = 5
	local AutoBreakerRoomWaitAfterLever = 5
	local AutoBreakerRoomBreakerSecondTime = 10
	local AutoBreakerRoomWaitBeforeWeb = 4
	local AutoBreakerRoomWebDuration = 20

	AutoBreakerRoomConnection = task.spawn(function()
		local AutoBreakerRoomPlayers = game:GetService("Players")
		local AutoBreakerRoomCurrentRooms = workspace:WaitForChild("CurrentRooms")
		local AutoBreakerRoom100 = AutoBreakerRoomCurrentRooms:WaitForChild("100")

		local function AutoBreakerRoomIsActuallyInRoom100()
			return tonumber(AutoBreakerRoomPlayers.LocalPlayer:GetAttribute("CurrentRoom")) == 100
		end

		local function AutoBreakerRoomIsInRoom100(AutoBreakerRoomObject)
			return AutoBreakerRoomCurrentRooms == workspace:FindFirstChild("CurrentRooms")
				and AutoBreakerRoom100.Parent == AutoBreakerRoomCurrentRooms
				and AutoBreakerRoomObject
				and AutoBreakerRoomObject.Parent
				and AutoBreakerRoomObject:IsDescendantOf(AutoBreakerRoom100)
				and AutoBreakerRoomObject:IsDescendantOf(AutoBreakerRoomCurrentRooms)
		end

		local function AutoBreakerRoomGetObjectCFrame(AutoBreakerRoomObject)
			if not AutoBreakerRoomIsActuallyInRoom100() or not AutoBreakerRoomIsInRoom100(AutoBreakerRoomObject) then
				return nil
			end

			if AutoBreakerRoomObject:IsA("Model") then
				return AutoBreakerRoomObject:GetPivot()
			elseif AutoBreakerRoomObject:IsA("BasePart") then
				return AutoBreakerRoomObject.CFrame
			end

			local AutoBreakerRoomPart = AutoBreakerRoomObject:FindFirstChildWhichIsA("BasePart", true)
			return AutoBreakerRoomPart and AutoBreakerRoomPart.CFrame
		end

		local function AutoBreakerRoomGetHRP()
			local AutoBreakerRoomCharacter = AutoBreakerRoomPlayers.LocalPlayer.Character
			return AutoBreakerRoomCharacter and AutoBreakerRoomCharacter:FindFirstChild("HumanoidRootPart")
		end

		local function AutoBreakerRoomActivate(AutoBreakerRoomObject)
			if not AutoBreakerRoomObject then
				return
			end

			if AutoBreakerRoomObject:IsA("ProximityPrompt") then
				fireproximityprompt(AutoBreakerRoomObject)
				return
			end

			for _, AutoBreakerRoomDescendant in ipairs(AutoBreakerRoomObject:GetDescendants()) do
				if AutoBreakerRoomDescendant:IsA("ProximityPrompt") then
					fireproximityprompt(AutoBreakerRoomDescendant)
				end
			end
		end

		local function AutoBreakerRoomConstantTPAndActivate(AutoBreakerRoomTarget, AutoBreakerRoomDuration, AutoBreakerRoomInterval, AutoBreakerRoomOffset)
			AutoBreakerRoomInterval = AutoBreakerRoomInterval or 0.04
			AutoBreakerRoomOffset = AutoBreakerRoomOffset or CFrame.new()
			local AutoBreakerRoomEndTime = os.clock() + (AutoBreakerRoomDuration or 3)

			while AutoBreakerRoomEnabled and not Unloading
				and AutoBreakerRoomIsActuallyInRoom100()
				and AutoBreakerRoomIsInRoom100(AutoBreakerRoomTarget)
				and os.clock() < AutoBreakerRoomEndTime do

				local AutoBreakerRoomHRP = AutoBreakerRoomGetHRP()
				local AutoBreakerRoomCF = AutoBreakerRoomGetObjectCFrame(AutoBreakerRoomTarget)

				if AutoBreakerRoomHRP and AutoBreakerRoomCF then
					AutoBreakerRoomHRP.CFrame = AutoBreakerRoomCF * AutoBreakerRoomOffset
				end

				AutoBreakerRoomActivate(AutoBreakerRoomTarget)
				task.wait(AutoBreakerRoomInterval)
			end
		end

		while AutoBreakerRoomEnabled and not Unloading do
			while AutoBreakerRoomEnabled and not AutoBreakerRoomIsActuallyInRoom100() and not Unloading do
				task.wait(0.1)
			end

			if not AutoBreakerRoomEnabled then
				return
			end

			local AutoBreakerRoomPoles = {}

			while AutoBreakerRoomEnabled and AutoBreakerRoomIsActuallyInRoom100() and not Unloading do
				AutoBreakerRoomPoles = {}

				for _, AutoBreakerRoomDescendant in ipairs(AutoBreakerRoom100:GetDescendants()) do
					if AutoBreakerRoomDescendant.Name == "LiveBreakerPolePickup" and AutoBreakerRoomIsInRoom100(AutoBreakerRoomDescendant) then
						if not table.find(AutoBreakerRoomPoles, AutoBreakerRoomDescendant) then
							table.insert(AutoBreakerRoomPoles, AutoBreakerRoomDescendant)
						end
					end
				end

				if #AutoBreakerRoomPoles == 0 then
					break
				end

				for _, AutoBreakerRoomPole in ipairs(AutoBreakerRoomPoles) do
					if not AutoBreakerRoomEnabled or not AutoBreakerRoomIsActuallyInRoom100() then
						break
					end

					if AutoBreakerRoomIsInRoom100(AutoBreakerRoomPole) then
						AutoBreakerRoomConstantTPAndActivate(AutoBreakerRoomPole, 2.8, 0.03)
						task.wait(0.12)
					end
				end

				task.wait(0.05)
			end

			if not AutoBreakerRoomEnabled or not AutoBreakerRoomIsActuallyInRoom100() then
				continue
			end

			local AutoBreakerRoomIndustrialGate = AutoBreakerRoom100:FindFirstChild("IndustrialGate")
			local AutoBreakerRoomBox = AutoBreakerRoomIndustrialGate and AutoBreakerRoomIndustrialGate:FindFirstChild("Box")
			local AutoBreakerRoomLever = AutoBreakerRoomBox and AutoBreakerRoomBox:FindFirstChild("Lever")
			local AutoBreakerRoomActivateEventPrompt = AutoBreakerRoomBox and AutoBreakerRoomBox:FindFirstChild("ActivateEventPrompt")

			if AutoBreakerRoomActivateEventPrompt and AutoBreakerRoomLever then
				local function AutoBreakerRoomGetLeverCFrame()
					if AutoBreakerRoomLever:IsA("Model") then
						return AutoBreakerRoomLever:GetPivot()
					elseif AutoBreakerRoomLever:IsA("BasePart") then
						return AutoBreakerRoomLever.CFrame
					end
					local AutoBreakerRoomPart = AutoBreakerRoomLever:FindFirstChildWhichIsA("BasePart", true)
					return AutoBreakerRoomPart and AutoBreakerRoomPart.CFrame
				end

				local AutoBreakerRoomInitialLeverCFrame = AutoBreakerRoomGetLeverCFrame()
				local AutoBreakerRoomLeverEndTime = os.clock() + 10

				while AutoBreakerRoomEnabled and not Unloading
					and AutoBreakerRoomIsActuallyInRoom100()
					and AutoBreakerRoomIsInRoom100(AutoBreakerRoomLever)
					and os.clock() < AutoBreakerRoomLeverEndTime do

					local AutoBreakerRoomCurrentLeverCFrame = AutoBreakerRoomGetLeverCFrame()

					if AutoBreakerRoomCurrentLeverCFrame and AutoBreakerRoomInitialLeverCFrame
						and AutoBreakerRoomCurrentLeverCFrame ~= AutoBreakerRoomInitialLeverCFrame then
						break
					end

					local AutoBreakerRoomHRP = AutoBreakerRoomGetHRP()
					local AutoBreakerRoomCF = AutoBreakerRoomGetObjectCFrame(AutoBreakerRoomBox)

					if AutoBreakerRoomHRP and AutoBreakerRoomCF then
						AutoBreakerRoomHRP.CFrame = AutoBreakerRoomCF
					end

					AutoBreakerRoomActivate(AutoBreakerRoomActivateEventPrompt)
					task.wait(0.04)
				end
			end

			if not AutoBreakerRoomEnabled or not AutoBreakerRoomIsActuallyInRoom100() then
				continue
			end

			task.wait(AutoBreakerRoomWaitAfterLever)

			if not AutoBreakerRoomEnabled or not AutoBreakerRoomIsActuallyInRoom100() then
				continue
			end

			local AutoBreakerRoomElevatorBreakerEmpty = AutoBreakerRoom100:FindFirstChild("ElevatorBreakerEmpty")
			if not AutoBreakerRoomElevatorBreakerEmpty then
				continue
			end

			local AutoBreakerRoomBreakerPrompt = AutoBreakerRoomElevatorBreakerEmpty:FindFirstChild("Prompt")
			if not AutoBreakerRoomBreakerPrompt then
				continue
			end

			local AutoBreakerRoomBreakerOffset = CFrame.new(0, -1.8, 0)

			while AutoBreakerRoomEnabled and AutoBreakerRoomIsActuallyInRoom100() and not Unloading do
				if AutoBreakerRoomElevatorBreakerEmpty:FindFirstChild("BreakerSwitchInBox") then
					break
				end

				local AutoBreakerRoomHRP = AutoBreakerRoomGetHRP()
				local AutoBreakerRoomCF = AutoBreakerRoomGetObjectCFrame(AutoBreakerRoomElevatorBreakerEmpty)

				if AutoBreakerRoomHRP and AutoBreakerRoomCF then
					AutoBreakerRoomHRP.CFrame = AutoBreakerRoomCF * AutoBreakerRoomBreakerOffset
				end

				AutoBreakerRoomActivate(AutoBreakerRoomBreakerPrompt)
				task.wait(0.04)
			end

			if not AutoBreakerRoomEnabled or not AutoBreakerRoomIsActuallyInRoom100() then
				continue
			end

			task.wait(10)

			AutoBreakerRoomConstantTPAndActivate(
				AutoBreakerRoomElevatorBreakerEmpty,
				AutoBreakerRoomBreakerSecondTime,
				0.04,
				AutoBreakerRoomBreakerOffset
			)

			task.wait(AutoBreakerRoomWaitBeforeWeb)

			if not AutoBreakerRoomEnabled or not AutoBreakerRoomIsActuallyInRoom100() then
				continue
			end

			local AutoBreakerRoomElevatorCar = AutoBreakerRoom100:FindFirstChild("ElevatorCar")
			local AutoBreakerRoomWeb = AutoBreakerRoomElevatorCar and AutoBreakerRoomElevatorCar:FindFirstChild("Web", true)

			if AutoBreakerRoomWeb then
				local AutoBreakerRoomEndTime = os.clock() + AutoBreakerRoomWebDuration

				while AutoBreakerRoomEnabled and AutoBreakerRoomIsActuallyInRoom100() and os.clock() < AutoBreakerRoomEndTime and not Unloading do
					local AutoBreakerRoomHRP = AutoBreakerRoomGetHRP()
					local AutoBreakerRoomCF = AutoBreakerRoomGetObjectCFrame(AutoBreakerRoomWeb)

					if AutoBreakerRoomHRP and AutoBreakerRoomCF then
						AutoBreakerRoomHRP.CFrame = AutoBreakerRoomCF
					end

					task.wait(0.04)
				end
			end

			while AutoBreakerRoomEnabled and AutoBreakerRoomIsActuallyInRoom100() and not Unloading do
				task.wait(0.5)
			end
		end
	end)
end)



local AutoHotelConnection
local AutoHotelLibraryConnection
local AutoHotelLibraryRoomConnection
local AutoHotelSeekConnection
local AutoHotelEntityPause = false
local AutoHotelSeekPause = false
local AutoHotelEntityPauseWorker
local AutoHotelRoomProcessTime = 0.5
local autoHotelProcessConn
local AutoHotelProcessedRooms = {}
local AutoHotelProcessingRooms = {}
local AutoHotelGeneration = 0
local AutoHotelRoomsConnection
local AutoHotelWorkspaceConnection
local AutoHotelWorkspaceRemovedConnection

local AutoHotelEntityNames = {
	["RushMoving"] = true,
	["Scribbles"] = true,
	["BashMoving"] = true,
	["DronesStampede"] = true,
	["AmbushMoving"] = true,
	["A60"] = true,
	["A120"] = true,
	["GlitchRush"] = true,
	["GlitchAmbush"] = true,
	["BackdoorRush"] = true,
	["CustomEntity"] = true,
}

local function AutoHotelIsEntityPresent()
	if Toggles.AutoHotelIgnoreEntities and Toggles.AutoHotelIgnoreEntities.Value then
		return false
	end
	for _, AutoHotelChild in ipairs(workspace:GetChildren()) do
		if AutoHotelEntityNames[AutoHotelChild.Name] then
			return true
		end
	end
	return false
end

local function AutoHotelWaitForEntities(AutoHotelSeconds)
	if Toggles.AutoHotelIgnoreEntities and Toggles.AutoHotelIgnoreEntities.Value then
		return
	end

	task.wait(AutoHotelSeconds or 5)

	while AutoHotelIsEntityPresent() and not Unloading do
		task.wait(0.15)
	end
end

local function AutoHotelGetNextClosedDoor()
	if not Character then return nil, nil end

	local AutoHotelGameData = game:GetService("ReplicatedStorage"):FindFirstChild("GameData")
	if not AutoHotelGameData then return nil, nil end

	local AutoHotelLatestRoom = AutoHotelGameData:FindFirstChild("LatestRoom")
	if not AutoHotelLatestRoom then return nil, nil end

	local AutoHotelStartRoom = AutoHotelLatestRoom.Value
	local AutoHotelBestDoor, AutoHotelBestNumber = nil, math.huge
	local AutoHotelCurrentRooms = workspace:FindFirstChild("CurrentRooms")

	if AutoHotelCurrentRooms then
		for _, AutoHotelRoom in ipairs(AutoHotelCurrentRooms:GetChildren()) do
			local AutoHotelRoomNum = tonumber(AutoHotelRoom.Name)
			if AutoHotelRoomNum and AutoHotelRoomNum ~= 100 and AutoHotelRoomNum >= AutoHotelStartRoom and AutoHotelRoomNum < AutoHotelBestNumber then
				local AutoHotelDoor = AutoHotelRoom:FindFirstChild("Door")
				if AutoHotelDoor and AutoHotelDoor:IsA("Model") then
					local AutoHotelOpenAttr = AutoHotelDoor:GetAttribute("Open")
					if AutoHotelOpenAttr == false or AutoHotelOpenAttr == nil then
						AutoHotelBestNumber = AutoHotelRoomNum
						AutoHotelBestDoor = AutoHotelDoor
					end
				end
			end
		end
	end

	return AutoHotelBestDoor, AutoHotelBestNumber
end

local function AutoHotelFindKeyObtain(AutoHotelRoom)
	local AutoHotelFound = nil
	local function AutoHotelScan(AutoHotelParent)
		if AutoHotelFound then return end
		for _, AutoHotelChild in ipairs(AutoHotelParent:GetChildren()) do
			if AutoHotelChild.Name == "KeyObtain" then
				AutoHotelFound = AutoHotelChild
				return
			end
			AutoHotelScan(AutoHotelChild)
			if AutoHotelFound then return end
		end
	end
	AutoHotelScan(AutoHotelRoom)
	return AutoHotelFound
end

local function AutoHotelHandleKey(AutoHotelRoomNum)
	local AutoHotelCurrentRooms = workspace:FindFirstChild("CurrentRooms")
	local AutoHotelRoom = AutoHotelCurrentRooms and AutoHotelCurrentRooms:FindFirstChild(tostring(AutoHotelRoomNum))
	if not AutoHotelRoom then return false end

	local AutoHotelDoor = AutoHotelRoom:FindFirstChild("Door")
	if not AutoHotelDoor or not AutoHotelDoor:IsA("Model") then return false end
	local AutoHotelLock = AutoHotelDoor:FindFirstChild("Lock")
	if not AutoHotelLock then return true end

	local AutoHotelKeyObtain = AutoHotelFindKeyObtain(AutoHotelRoom)
	if not AutoHotelKeyObtain then return false end

	local AutoHotelDeadline = os.clock() + 12
	while Toggles.AutoHotel.Value and os.clock() < AutoHotelDeadline and not Unloading do
		if AutoHotelCurrentRooms:FindFirstChild(tostring(AutoHotelRoomNum)) ~= AutoHotelRoom
			or AutoHotelRoom.Parent ~= AutoHotelCurrentRooms
			or AutoHotelRoom:FindFirstChild("Door") ~= AutoHotelDoor
			or not AutoHotelKeyObtain:IsDescendantOf(AutoHotelRoom) then
			return false
		end
		if not AutoHotelLock:IsDescendantOf(AutoHotelDoor) then return true end

		local AutoHotelBackpack = LocalPlayer:FindFirstChildOfClass("Backpack")
		local AutoHotelCharacter = LocalPlayer.Character
		if (AutoHotelBackpack and AutoHotelBackpack:FindFirstChild("Key"))
			or (AutoHotelCharacter and AutoHotelCharacter:FindFirstChild("Key")) then
			return true
		end

		if AutoHotelCharacter and AutoHotelCharacter.Parent then
			AutoHotelCharacter:PivotTo(AutoHotelKeyObtain:GetPivot())
		end

		for _, AutoHotelDesc in ipairs(AutoHotelKeyObtain:GetDescendants()) do
			if AutoHotelDesc:IsA("ProximityPrompt")
				and AutoHotelDesc:IsDescendantOf(AutoHotelKeyObtain)
				and AutoHotelDesc.Enabled then
				fireproximityprompt(AutoHotelDesc)
			end
		end

		task.wait(0.12)
	end
	return false
end

local function AutoHotelProcessRoom(AutoHotelRoomNum)
	local AutoHotelToken = AutoHotelGeneration
	if AutoHotelProcessedRooms[AutoHotelRoomNum] or AutoHotelProcessingRooms[AutoHotelRoomNum] == AutoHotelToken then return end
	AutoHotelProcessingRooms[AutoHotelRoomNum] = AutoHotelToken
	task.wait(AutoHotelRoomProcessTime)
	local AutoHotelCurrentRooms = workspace:FindFirstChild("CurrentRooms")
	local AutoHotelRoom = AutoHotelCurrentRooms and AutoHotelCurrentRooms:FindFirstChild(tostring(AutoHotelRoomNum))
	if AutoHotelToken == AutoHotelGeneration and Toggles.AutoHotel.Value and AutoHotelRoom and AutoHotelRoom.Parent == AutoHotelCurrentRooms then
		AutoHotelProcessedRooms[AutoHotelRoomNum] = true
	end
	if AutoHotelProcessingRooms[AutoHotelRoomNum] == AutoHotelToken then
		AutoHotelProcessingRooms[AutoHotelRoomNum] = nil
	end
end

local function AutoHotelRunLibrary()
	local AutoHotelGenerationToken = AutoHotelGeneration
	local AutoHotelCurrentRooms = workspace:WaitForChild("CurrentRooms")
	local AutoHotelRoom50 = AutoHotelCurrentRooms:WaitForChild("50")
	local AutoHotelLiveHintBooks = {}
	local AutoHotelHintPaperObtained = false

	local function AutoHotelIsInRoom50(AutoHotelObj)
		return AutoHotelGenerationToken == AutoHotelGeneration
			and AutoHotelCurrentRooms == workspace:FindFirstChild("CurrentRooms")
			and AutoHotelRoom50.Parent == AutoHotelCurrentRooms
			and AutoHotelObj and AutoHotelObj:IsDescendantOf(AutoHotelRoom50)
	end

	local function AutoHotelIsActuallyInRoom50()
		return tonumber(LocalPlayer:GetAttribute("CurrentRoom")) == 50
	end

	while Toggles.AutoHotel.Value and AutoHotelGenerationToken == AutoHotelGeneration and not AutoHotelIsActuallyInRoom50() and not Unloading do
		task.wait(0.1)
	end
	if not Toggles.AutoHotel.Value or AutoHotelGenerationToken ~= AutoHotelGeneration then return end

	AutoHotelWaitForEntities(5)
	if not Toggles.AutoHotel.Value or AutoHotelGenerationToken ~= AutoHotelGeneration or not AutoHotelIsInRoom50(AutoHotelRoom50) then return end

	local function AutoHotelHasHintPaper()
		local AutoHotelChar = LocalPlayer.Character
		if not AutoHotelChar then return false end
		return LocalPlayer.Backpack:FindFirstChild("LibraryHintPaper", true) or AutoHotelChar:FindFirstChild("LibraryHintPaper", true)
	end

	local function AutoHotelGetCFrame(AutoHotelObj)
		if not AutoHotelIsActuallyInRoom50() or not AutoHotelIsInRoom50(AutoHotelObj) then return nil end
		if AutoHotelObj:IsA("Model") then return AutoHotelObj:GetPivot() end
		if AutoHotelObj:IsA("BasePart") then return AutoHotelObj.CFrame end
		local AutoHotelPart = AutoHotelObj:FindFirstChildWhichIsA("BasePart", true)
		return AutoHotelPart and AutoHotelPart.CFrame
	end

	local function AutoHotelCollectBooks()
		for _, AutoHotelDesc in ipairs(AutoHotelRoom50:GetDescendants()) do
			if AutoHotelDesc.Name == "LiveHintBook" and AutoHotelIsInRoom50(AutoHotelDesc) and not table.find(AutoHotelLiveHintBooks, AutoHotelDesc) then
				table.insert(AutoHotelLiveHintBooks, AutoHotelDesc)
			end
		end
	end

	AutoHotelCollectBooks()

	AutoHotelLibraryRoomConnection = AutoHotelRoom50.DescendantAdded:Connect(function(AutoHotelAdded)
		if Toggles.AutoHotel.Value and AutoHotelIsActuallyInRoom50() and AutoHotelIsInRoom50(AutoHotelAdded) then
			if AutoHotelAdded.Name == "LiveHintBook" and not table.find(AutoHotelLiveHintBooks, AutoHotelAdded) then
				table.insert(AutoHotelLiveHintBooks, AutoHotelAdded)
			end
		end
	end)

	while Toggles.AutoHotel.Value and AutoHotelGenerationToken == AutoHotelGeneration and AutoHotelIsActuallyInRoom50() and AutoHotelIsInRoom50(AutoHotelRoom50) and #AutoHotelLiveHintBooks < 3 and not Unloading do
		AutoHotelCollectBooks()
		if #AutoHotelLiveHintBooks >= 3 then break end
		task.wait(0.1)
	end

	while Toggles.AutoHotel.Value and AutoHotelGenerationToken == AutoHotelGeneration and AutoHotelIsActuallyInRoom50() and AutoHotelIsInRoom50(AutoHotelRoom50) and not AutoHotelHintPaperObtained and not Unloading do
		if AutoHotelHasHintPaper() then
			AutoHotelHintPaperObtained = true
			break
		end

		for AutoHotelIndex = #AutoHotelLiveHintBooks, 1, -1 do
			local AutoHotelBook = AutoHotelLiveHintBooks[AutoHotelIndex]
			if not AutoHotelIsInRoom50(AutoHotelBook) then
				table.remove(AutoHotelLiveHintBooks, AutoHotelIndex)
				continue
			end

			while Toggles.AutoHotel.Value and AutoHotelGenerationToken == AutoHotelGeneration and AutoHotelIsActuallyInRoom50() and not AutoHotelHintPaperObtained and AutoHotelIsInRoom50(AutoHotelBook) and not Unloading do
				if AutoHotelHasHintPaper() then
					AutoHotelHintPaperObtained = true
					break
				end

				local AutoHotelChar = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
				local AutoHotelHRP = AutoHotelChar:FindFirstChild("HumanoidRootPart")
				if not AutoHotelHRP then
					task.wait()
					continue
				end

				local AutoHotelCF = AutoHotelGetCFrame(AutoHotelBook)
				if AutoHotelCF then
					AutoHotelHRP.CFrame = AutoHotelCF
				end

				for _, AutoHotelPrompt in ipairs(AutoHotelBook:GetDescendants()) do
					if AutoHotelPrompt:IsA("ProximityPrompt") and AutoHotelPrompt:IsDescendantOf(AutoHotelBook) and AutoHotelPrompt.Enabled then
						fireproximityprompt(AutoHotelPrompt)
					end
				end
				task.wait(0.08)
			end
			if AutoHotelHintPaperObtained then break end
		end

		if AutoHotelHasHintPaper() then
			AutoHotelHintPaperObtained = true
			break
		end

		local AutoHotelPaper = AutoHotelRoom50:FindFirstChild("LibraryHintPaper", true)
		if AutoHotelPaper and AutoHotelIsInRoom50(AutoHotelPaper) then
			while Toggles.AutoHotel.Value and AutoHotelGenerationToken == AutoHotelGeneration and AutoHotelIsActuallyInRoom50() and not AutoHotelHintPaperObtained and AutoHotelIsInRoom50(AutoHotelPaper) and not Unloading do
				if AutoHotelHasHintPaper() then
					AutoHotelHintPaperObtained = true
					break
				end

				local AutoHotelChar = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
				local AutoHotelHRP = AutoHotelChar:FindFirstChild("HumanoidRootPart")
				if AutoHotelHRP then
					local AutoHotelCF = AutoHotelGetCFrame(AutoHotelPaper)
					if AutoHotelCF then
						AutoHotelHRP.CFrame = AutoHotelCF * CFrame.new(0, 5, 0)
					end
				end

				for _, AutoHotelPrompt in ipairs(AutoHotelPaper:GetDescendants()) do
					if AutoHotelPrompt:IsA("ProximityPrompt") and AutoHotelPrompt:IsDescendantOf(AutoHotelPaper) and AutoHotelPrompt.Enabled then
						fireproximityprompt(AutoHotelPrompt)
					end
				end
				task.wait(0.08)
			end
		end
		task.wait(0.1)
	end
end

local function AutoHotelHandleSeek()
	local AutoHotelLastTriggerRoom = nil
	local Generation = AutoHotelGeneration

	while Toggles.AutoHotel.Value and Generation == AutoHotelGeneration and not Unloading do
		local AutoHotelCurrentRooms = workspace:FindFirstChild("CurrentRooms")
		if not AutoHotelCurrentRooms then
			task.wait(0.2)
			continue
		end

		local TriggerRoomNum = nil

		for _, Room in ipairs(AutoHotelCurrentRooms:GetChildren()) do
			local Num = tonumber(Room.Name)
			if Num and Num ~= AutoHotelLastTriggerRoom then
				local Trigger = Room:FindFirstChild("TriggerEventCollision")
					or Room:FindFirstChild("TriggerEventCollision", true)

				if Trigger then
					TriggerRoomNum = Num
					break
				end
			end
		end

		if not TriggerRoomNum then
			task.wait(0.15)
			continue
		end

		AutoHotelLastTriggerRoom = TriggerRoomNum

		AutoHotelSeekPause = true
		AutoHotelWaitForEntities(10)
		if Generation == AutoHotelGeneration then AutoHotelSeekPause = false end
	end
end

Toggles.AutoHotel:OnChanged(function(AutoHotelEnabled)
	if AutoHotelEntityPauseWorker then
		task.cancel(AutoHotelEntityPauseWorker)
		AutoHotelEntityPauseWorker = nil
	end
	if AutoHotelConnection then
		task.cancel(AutoHotelConnection)
		AutoHotelConnection = nil
	end
	if AutoHotelLibraryConnection then
		task.cancel(AutoHotelLibraryConnection)
		AutoHotelLibraryConnection = nil
	end
	if AutoHotelLibraryRoomConnection then
		AutoHotelLibraryRoomConnection:Disconnect()
		AutoHotelLibraryRoomConnection = nil
	end
	AutoHotelGeneration += 1
	if AutoHotelSeekConnection then
		task.cancel(AutoHotelSeekConnection)
		AutoHotelSeekConnection = nil
	end
	if AutoHotelRoomsConnection then
		AutoHotelRoomsConnection:Disconnect()
		AutoHotelRoomsConnection = nil
	end
	if AutoHotelWorkspaceConnection then
		AutoHotelWorkspaceConnection:Disconnect()
		AutoHotelWorkspaceConnection = nil
	end
	if AutoHotelWorkspaceRemovedConnection then
		AutoHotelWorkspaceRemovedConnection:Disconnect()
		AutoHotelWorkspaceRemovedConnection = nil
	end

	AutoHotelEntityPause = false
	AutoHotelSeekPause = false
	table.clear(AutoHotelProcessedRooms)
	table.clear(AutoHotelProcessingRooms)

	if not AutoHotelEnabled then return end

	if Options.AutoHotelRoomProcess then
		AutoHotelRoomProcessTime = Options.AutoHotelRoomProcess.Value
		if not autoHotelProcessConn then
			autoHotelProcessConn = Options.AutoHotelRoomProcess:OnChanged(function(val)
				AutoHotelRoomProcessTime = val
			end)
		end
	end

	local AutoHotelBoundCurrentRooms
	local function AutoHotelBindCurrentRooms(AutoHotelCurrentRooms)
		if AutoHotelBoundCurrentRooms == AutoHotelCurrentRooms then return end
		if AutoHotelRoomsConnection then
			AutoHotelRoomsConnection:Disconnect()
			AutoHotelRoomsConnection = nil
		end
		AutoHotelBoundCurrentRooms = AutoHotelCurrentRooms
		if not AutoHotelCurrentRooms then return end
		AutoHotelRoomsConnection = AutoHotelCurrentRooms.ChildAdded:Connect(function(AutoHotelChild)
			if AutoHotelBoundCurrentRooms ~= AutoHotelCurrentRooms
				or AutoHotelCurrentRooms ~= workspace:FindFirstChild("CurrentRooms") then return end
			local AutoHotelNum = tonumber(AutoHotelChild.Name)
			if AutoHotelNum then AutoHotelProcessRoom(AutoHotelNum) end
		end)
		for _, AutoHotelChild in ipairs(AutoHotelCurrentRooms:GetChildren()) do
			local AutoHotelNum = tonumber(AutoHotelChild.Name)
			if AutoHotelNum then AutoHotelProcessRoom(AutoHotelNum) end
		end
	end
	AutoHotelBindCurrentRooms(workspace:FindFirstChild("CurrentRooms"))
	AutoHotelWorkspaceConnection = workspace.ChildAdded:Connect(function(AutoHotelChild)
		if AutoHotelChild.Name == "CurrentRooms" and AutoHotelChild == workspace:FindFirstChild("CurrentRooms") then
			AutoHotelBindCurrentRooms(AutoHotelChild)
		end
	end)
	AutoHotelWorkspaceRemovedConnection = workspace.ChildRemoved:Connect(function(AutoHotelChild)
		if AutoHotelChild == AutoHotelBoundCurrentRooms then
			AutoHotelBindCurrentRooms(workspace:FindFirstChild("CurrentRooms"))
		end
	end)

	AutoHotelSeekConnection = task.spawn(AutoHotelHandleSeek)

	AutoHotelEntityPauseWorker = task.spawn(function()
		local Generation = AutoHotelGeneration
		while Toggles.AutoHotel.Value and Generation == AutoHotelGeneration and not Unloading do
			if AutoHotelIsEntityPresent() then
				AutoHotelEntityPause = true
				while AutoHotelIsEntityPresent() and Toggles.AutoHotel.Value and Generation == AutoHotelGeneration and not Unloading do
					task.wait(0.15)
				end
				if Generation == AutoHotelGeneration then AutoHotelEntityPause = false end
			end
			task.wait(0.2)
		end
		if Generation == AutoHotelGeneration then AutoHotelEntityPause = false end
	end)

	AutoHotelConnection = task.spawn(function()
		while Toggles.AutoHotel.Value and not Unloading do
			if AutoHotelEntityPause or AutoHotelSeekPause then
				task.wait(0.1)
				continue
			end

			local AutoHotelDoor, AutoHotelRoomNum = AutoHotelGetNextClosedDoor()

			if AutoHotelDoor and AutoHotelRoomNum and Character then
				if AutoHotelRoomNum == 50 then
					if not AutoHotelLibraryConnection then
						AutoHotelLibraryConnection = task.spawn(function()
							AutoHotelRunLibrary()
							AutoHotelLibraryConnection = nil
						end)
					end
					task.wait(0.4)
				else
					AutoHotelProcessRoom(AutoHotelRoomNum)
					local AutoHotelKeyReady = AutoHotelHandleKey(AutoHotelRoomNum)
					local AutoHotelCurrentRoomsNow = workspace:FindFirstChild("CurrentRooms")
					local AutoHotelRoomNow = AutoHotelCurrentRoomsNow and AutoHotelCurrentRoomsNow:FindFirstChild(tostring(AutoHotelRoomNum))
					local AutoHotelDoorNow = AutoHotelRoomNow and AutoHotelRoomNow:FindFirstChild("Door")
					if AutoHotelKeyReady and Toggles.AutoHotel.Value and not AutoHotelEntityPause and not AutoHotelSeekPause
						and AutoHotelDoorNow == AutoHotelDoor and AutoHotelDoorNow.Parent == AutoHotelRoomNow then
						local AutoHotelCharacterNow = LocalPlayer.Character
						if AutoHotelCharacterNow and AutoHotelCharacterNow.Parent then
							AutoHotelCharacterNow:PivotTo(AutoHotelDoorNow:GetPivot() * CFrame.new(0, -1, 0))
						end
					end
				end
			end
			task.wait(0.15)
		end
	end)
end)


Groupboxes.Debug = Tabs.General:AddRightGroupbox("Debug")
Groupboxes.Debug:AddButton({
	Text = "Ladder Softlock Fix",
	Tooltip = "Ladder Softlock Fix.",
	Func = function()
   		LocalPlayer:SetAttribute("Climbing", false)
	end
})
Groupboxes.Debug:AddButton({
	Text = "Get Current Floor",
	Tooltip = "Prints the current floor to the console.",
	Func = function()
		print("Current Floor:", GameData:WaitForChild("Floor").Value)
	end
})
Groupboxes.Debug:AddButton({
	Text = "Get Current Room",
	Tooltip = "Prints the current room number to the console.",
	Func = function()
		print("Current Room:", LocalPlayer:GetAttribute("CurrentRoom"))
	end
})
Groupboxes.Debug:AddButton({
	Text = "Void",
	Tooltip = "Teleports your character to Y -120.",
	Func = function()
		if not Character then return end
		local Pivot = Character:GetPivot()
		-- Too lazy to loop this
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
		Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
	end
})
Groupboxes.Debug:AddButton({
	Text = "Death",
	Tooltip = "Death",
	Func = function()
		Globals.Deathing = true
		LocalPlayer.Character.Humanoid.Health = 0
	end
})
Groupboxes.Debug:AddButton({
	Text = "Exit Closet",
	Tooltip = "Exits the current closet.",
	Func = function()
		if RemotesFolder and RemotesFolder:FindFirstChild("CamLock") then
			RemotesFolder.CamLock:FireServer()
		end
	end
})
local TpNextDoorConnection

local function getNextClosedDoor()
	if not Character then return nil end

	local GameData = game:GetService("ReplicatedStorage"):FindFirstChild("GameData")
	if not GameData then return nil end

	local LatestRoom = GameData:FindFirstChild("LatestRoom")
	if not LatestRoom then return nil end

	local startRoom = LatestRoom.Value
	local bestDoor = nil
	local bestNumber = math.huge

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj.Name == "Door" and obj:IsA("Model") then
			local openAttr = obj:GetAttribute("Open")
			if openAttr == false or openAttr == nil then
				local roomModel = obj.Parent
				local roomNum = tonumber(roomModel and roomModel.Name)

				if roomNum and roomNum >= startRoom and roomNum < bestNumber then
					bestNumber = roomNum
					bestDoor = obj
				end
			end
		end
	end

	return bestDoor
end

Groupboxes.Debug:AddButton({
	Text = "Tp Next Door",
	Tooltip = "Teleports you to the next sequential unopened door.",
	Func = function()
		local door = getNextClosedDoor()
		if door then
			Character:PivotTo(door:GetPivot() * CFrame.new(0, -1, 0))
		end
	end
})

Toggles.TpNextDoor = Groupboxes.Debug:AddToggle("TpNextDoor", {
	Text = "Auto Tp Next Door",
	Tooltip = "Continuously teleports you to the next sequential unopened door.",
	Default = false
})

Toggles.TpNextDoor:OnChanged(function(TpNextDoorEnabled)
	if TpNextDoorConnection then
		task.cancel(TpNextDoorConnection)
		TpNextDoorConnection = nil
	end

	if not TpNextDoorEnabled then
		return
	end

	TpNextDoorConnection = task.spawn(function()
		while Toggles.TpNextDoor.Value and not Unloading do
			local door = getNextClosedDoor()
			if door and Character then
				Character:PivotTo(door:GetPivot() * CFrame.new(0, -1, 0))
			end
			task.wait(0.15)
		end
		TpNextDoorConnection = nil
	end)
end)


Groupboxes.Exploits_Bypass = Tabs.Exploits:AddLeftGroupbox("Bypass / Solve")

Groupboxes.Exploits_Bypass:AddToggle("BypassGiggle",         { Text = "Bypass Giggle",           Default = false, Tooltip = "Prevents 'Giggle' from attacking you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassDupe",           { Text = "Bypass Dupe",             Default = false, Tooltip = "Prevents you from open 'Dupe' fake doors." })
Groupboxes.Exploits_Bypass:AddToggle("BypassEyes",           { Text = "Bypass Eyes",             Default = false, Tooltip = "Prevents 'Eyes' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassLookman",        { Text = "Bypass Lookman",          Default = false, Tooltip = "Prevents 'Lookman' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassGloombatEggs",   { Text = "Bypass Gloombat Eggs",    Default = false, Tooltip = "Prevents taking damage from stepping on 'Gloombat' eggs." })
Groupboxes.Exploits_Bypass:AddToggle("BypassSeekObstructions", { Text = "Bypass Seek Obstructions", Default = false, Tooltip = "Prevents obstacles in the 'Seek' chase from harming you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassVacuum",         { Text = "Bypass Vacuum",           Default = false, Tooltip = "Prevents you from falling into 'Vacuum' fake doors." })
Groupboxes.Exploits_Bypass:AddToggle("BypassKillbricks",     { Text = "Bypass Killbricks",       Default = false, Tooltip = "Prevents 'Lava' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassSeekingWall",    { Text = "Bypass Seeking Wall",     Default = false, Tooltip = "Prevents 'ScaryWall' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassSnare",          { Text = "Bypass Snare",            Default = false, Tooltip = "Prevents 'Snare' from trapping you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassBanana",         { Text = "Bypass Banana",           Default = false, Tooltip = "Prevents 'Banana Peel' from slipping you up (sometimes doesn't work)." })
Groupboxes.Exploits_Bypass:AddToggle("BypassJeff",           { Text = "Bypass Jeff",             Default = false, Tooltip = "Prevents 'Jeff the Killer' from stabbing you (sometimes doesn't work)." })


Toggles.BypassGiggle:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Object.Name == "GiggleCeiling" then
			Object:WaitForChild("Hitbox").CanTouch = not Value
		end
	end
end)
Toggles.BypassDupe:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Object.Name == "DoorFake" or Object.Name == "FakeDoor" then
			Object:WaitForChild("Hidden").CanTouch = not Value
			if Object:FindFirstChild("Lock") then
				Object.Lock.UnlockPrompt.Enabled = not Value
			end
		end
	end
end)
Toggles.BypassEyes:OnChanged(function(Value)
	if Value and Globals.IsEyes then
		if Floor == "Fools" or Floor == "OldHotel" then
			RemotesFolder.MotorReplication:FireServer(0, (Globals.SpoofOffset == 200 and 65 or -65), 0, false)
		else
			RemotesFolder.MotorReplication:FireServer(-650)
		end
	end
end)
Toggles.BypassLookman:OnChanged(function(Value)
	if Value and Globals.IsLookman then
		if Floor == "Fools" or Floor == "OldHotel" then
			RemotesFolder.MotorReplication:FireServer(0, (Globals.SpoofOffset == 200 and 65 or -65), 0, false)
		else
			RemotesFolder.MotorReplication:FireServer(-650)
		end
	end
end)
Toggles.BypassGloombatEggs:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		for _, Part in Object:GetDescendants() do
			if Part:IsA("BasePart") then
				Part.CanTouch = not Value
			end
		end
	end
end)
Toggles.BypassSeekObstructions:OnChanged(function(Value)
	for _, Object in Objects.SeekObstructions do
		Object.CanTouch = not Value
		if Object.Name == "SeekFloodline" then
			Object.CanCollide = Value
		end
	end
	for _, Object in Objects.SeekBridges do
		Object.CanCollide = Value
		Object.Transparency = Value and 0 or 1
	end
end)
Toggles.BypassVacuum:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Object.Name == "SideroomSpace" then
			Object:WaitForChild("Collision").CanCollide = Value
			Object:WaitForChild("Collision").CanTouch = not Value
		end
	end
end)
Toggles.BypassKillbricks:OnChanged(function(Value)
	for _, Object in Objects.Obstructions do
		if Object.Name == "Lava" then Object.CanTouch = not Value end
	end
end)
Toggles.BypassSeekingWall:OnChanged(function(Value)
	for _, Object in Objects.Obstructions do
		if Object.Name == "ScaryWall" then
			for _, Part in Object:GetDescendants() do
				if Part:IsA("BasePart") then
					Part.CanTouch = not Value
					Part.CanCollide = not Value
				end
			end
		end
	end
end)
Toggles.BypassSnare:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Object.Name == "Snare" then
			for _, Part in Object:GetDescendants() do
				if Part:IsA("BasePart") then Part.CanTouch = not Value end
			end
		end
	end
end)
Toggles.BypassBanana:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Object.Name == "BananaPeel" then Object.CanTouch = not Value end
	end
end)
Toggles.BypassJeff:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Object.Name == "JeffTheKiller" then
			for _, Part in Object:GetDescendants() do
				if Part:IsA("BasePart") then
					Part.CanCollide = not Value
					Part.CanTouch = not Value
				end
			end
			Object:WaitForChild("Humanoid").Health = 0
		end
	end
end)







-- Archives

Groupboxes.Archives_Misc = Tabs.Archives:AddRightGroupbox("Exploits / Anti")
Groupboxes.Archives_Misc:AddToggle("AntiRansom", { Text = "Anti Ransom", Default = false, Tooltip = "Prevents 'Ransom' from attacking you." })
Groupboxes.Archives_Misc:AddToggle("AntiClosetTrash", { Text = "Anti Closet Trash", Default = false, Tooltip = "Prevents 'Closet Trash' from spawning." })
Groupboxes.Archives_Misc:AddToggle("ForgetMeNotSolver", { Text = "Forget Me Not Skipper", Default = false, Tooltip = "Automatically Skippes Forget Me Not doors." })
Groupboxes.Archives_Misc:AddToggle("TimeShower", { Text = "Time Shower", Default = false, Tooltip = "Shows the Archives clock time." })
Groupboxes.Archives_Misc:AddToggle("BypassDronesStampede", { Text = "Stop Time/Anti Stampede", Default = false, Tooltip = "Prevents 'The Drones Stampede' from attacking you." })
Groupboxes.Archives_Misc:AddToggle("HonchoCorrectBoxESP", { Text = "Correct Box ESP/Auto Interact", Default = false, Tooltip = "ESP correct Archives boxes in the Honcho sequence and automatically interact with the correct deposit." })

TimeShowerLabel = Instance.new("TextLabel")
TimeShowerLabel.Name = "TimeShower"
TimeShowerLabel.AnchorPoint = Vector2.new(0, 1)
TimeShowerLabel.Position = UDim2.new(0, 12, 1, -12)
TimeShowerLabel.Size = UDim2.new(0, 180, 0, 32)
TimeShowerLabel.BackgroundTransparency = 1
TimeShowerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TimeShowerLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
TimeShowerLabel.TextStrokeTransparency = 0.35
TimeShowerLabel.Font = Enum.Font.GothamBold
TimeShowerLabel.TextSize = 18
TimeShowerLabel.TextXAlignment = Enum.TextXAlignment.Left
TimeShowerLabel.Text = "Time: --:--"
TimeShowerLabel.Visible = false
TimeShowerLabel.Parent = Container



local function GetArchivesClockLabel(Room)
	local Assets = Room and Room:FindFirstChild("Assets", true)
	local Clock = Assets and Assets:FindFirstChild("ArchivesClock", true)
	local Time = Clock and Clock:FindFirstChild("Time", true)
	local TextLabel = Time and Time:FindFirstChild("TextLabel")
	return (TextLabel and TextLabel:IsA("TextLabel")) and TextLabel or nil
end

local function ResolveClockLabel()
	if TimeShowerSourceLabel and TimeShowerSourceLabel.Parent and TimeShowerSourceLabel:IsDescendantOf(game) then
		return TimeShowerSourceLabel
	end
	local currentRooms = workspace:FindFirstChild("CurrentRooms")
	if not currentRooms then return nil end
	local rooms = {}
	for _, room in ipairs(currentRooms:GetChildren()) do
		local num = tonumber(room.Name)
		if num then
			rooms[#rooms + 1] = { room = room, num = num }
		end
	end
	table.sort(rooms, function(a, b) return a.num > b.num end)
	for i = 1, math.min(6, #rooms) do
		local label = GetArchivesClockLabel(rooms[i].room)
		if label then
			TimeShowerSourceLabel = label
			return label
		end
	end
	return nil
end

local function ResolveClockRemote()
	local label = ResolveClockLabel()
	if not label then return nil end
	local clock = label:FindFirstAncestor("ArchivesClock")
	if not clock then return nil end
	local remote = clock:FindFirstChild("LookedAtRemote", true)
	return (remote and remote:IsA("RemoteEvent")) and remote or nil
end

task.spawn(function()
	local lastCheckedRoomCount = 0
	while game:IsLoaded() and not Unloading do
		if Toggles.TimeShower.Value or Toggles.BypassDronesStampede.Value then
			local currentRooms = workspace:FindFirstChild("CurrentRooms")
			if currentRooms then
				local roomCount = 0
				for _, child in ipairs(currentRooms:GetChildren()) do
					if tonumber(child.Name) then
						roomCount += 1
					end
				end
				if roomCount > 0 and (lastCheckedRoomCount == 0 or roomCount - lastCheckedRoomCount >= 10) then
					ResolveClockLabel()
					lastCheckedRoomCount = roomCount
				end
			end
		end
		task.wait(1)
	end
end)

local function StopTimeShower()
	TimeShowerToken += 1
	if TimeShowerConnection then
		TimeShowerConnection:Disconnect()
		TimeShowerConnection = nil
	end
	if TimeShowerLabel then
		TimeShowerLabel.Visible = false
		TimeShowerLabel.Text = "Time: --:--"
	end
end

Toggles.TimeShower:OnChanged(function(Value)
	StopTimeShower()
	if not Value then return end
	local Token = TimeShowerToken
	local LastUpdate = 0
	TimeShowerLabel.Visible = true
	TimeShowerConnection = Services.RunService.Heartbeat:Connect(function()
		if Token ~= TimeShowerToken then return end
		local Now = os.clock()
		if Now - LastUpdate < 0.25 then return end
		LastUpdate = Now
		local TextLabel = ResolveClockLabel()
		TimeShowerLabel.Text = TextLabel and ("Time: " .. TextLabel.Text) or "Time: --:--"
	end)
end)

Toggles.BypassDronesStampede:OnChanged(function(enabled)
	if BypassDronesStampedeConnection then
		task.cancel(BypassDronesStampedeConnection)
		BypassDronesStampedeConnection = nil
	end
	if not enabled then return end
	BypassDronesStampedeConnection = task.spawn(function()
		while Toggles.BypassDronesStampede.Value and not Unloading do
			local remote = ResolveClockRemote()
			if remote then
				remote:FireServer()
				task.wait(0.5)
			else
				task.wait(0.25)
			end
		end
	end)
end)

local function ClearHonchoESP()
	HonchoGeneration += 1
	if HonchoCorrectBoxConnection then
		HonchoCorrectBoxConnection:Disconnect()
		HonchoCorrectBoxConnection = nil
	end
	if HonchoAutoDepositConnection then
		HonchoAutoDepositConnection:Disconnect()
		HonchoAutoDepositConnection = nil
	end
	if HonchoWorkspaceAddedConnection then
		HonchoWorkspaceAddedConnection:Disconnect()
		HonchoWorkspaceAddedConnection = nil
	end
	if HonchoWorkspaceRemovedConnection then
		HonchoWorkspaceRemovedConnection:Disconnect()
		HonchoWorkspaceRemovedConnection = nil
	end
	for _, Object in pairs(HonchoESPObjects) do
		if Object and Object.Parent then
			Functions.RemoveESP(Object)
		end
	end
	table.clear(HonchoESPObjects)
	table.clear(HonchoProcessedRooms)
	table.clear(HonchoDepositCache)
end

Toggles.HonchoCorrectBoxESP:OnChanged(function(Value)
	ClearHonchoESP()
	if not Value then return end
	-- DontGroup
	local CurrentRooms

	local function GetESPColor()
		return (Options.ObjectiveESPColor and Options.ObjectiveESPColor.Value) or Color3.fromRGB(0, 255, 0)
	end

	local function AddHonchoESP(Object, Text)
		Functions.AddESP({ Object = Object, Text = Text, Color = GetESPColor() }, true)
		if not table.find(HonchoESPObjects, Object) then
			HonchoESPObjects[#HonchoESPObjects + 1] = Object
			Object.Destroying:Once(function()
				Functions.RemoveESP(Object)
				local pos = table.find(HonchoESPObjects, Object)
				if pos then table.remove(HonchoESPObjects, pos) end
			end)
		end
	end

	local function ProcessHonchoRoom(Room, RoomSet, Token)
		local RoomNumber = tonumber(Room.Name)
		if not RoomNumber or Room.Parent ~= RoomSet or RoomSet ~= CurrentRooms then return end
		if HonchoProcessedRooms[Room] == Token then return end
		HonchoProcessedRooms[Room] = Token
		task.wait(3)
		if Unloading or Token ~= HonchoGeneration or not Toggles.HonchoCorrectBoxESP.Value
			or RoomSet ~= CurrentRooms or RoomSet ~= workspace:FindFirstChild("CurrentRooms") or Room.Parent ~= RoomSet then
			if HonchoProcessedRooms[Room] == Token then HonchoProcessedRooms[Room] = nil end
			return
		end
		local HonchoRoom = Room:FindFirstChild("ArchivesHonchoRoom", true)
		if not HonchoRoom then
			if HonchoProcessedRooms[Room] == Token then HonchoProcessedRooms[Room] = nil end
			return
		end
		local BoxIDs = {}
		local RoomKey = tostring(RoomNumber)
		for _, Desc in ipairs(Room:GetDescendants()) do
			local name = Desc.Name
			if name == "ArchivesPackageDeposit" or name:match("^ArchivesPackageDeposit") then
				local id = Desc:GetAttribute("BoxID")
				if id ~= nil then
					local idStr = tostring(id)
					BoxIDs[idStr] = true
					HonchoDepositCache[idStr] = HonchoDepositCache[idStr] or {}
					HonchoDepositCache[idStr][RoomKey] = { Room = Room, Deposit = Desc }
					AddHonchoESP(Desc, "Deposit (" .. idStr .. ")")
					Desc.Destroying:Once(function()
						local Entries = HonchoDepositCache[idStr]
						if Entries and Entries[RoomKey] and Entries[RoomKey].Deposit == Desc then
							Entries[RoomKey] = nil
							if not next(Entries) then HonchoDepositCache[idStr] = nil end
						end
					end)
				end
			end
		end
		if not next(BoxIDs) then
			if HonchoProcessedRooms[Room] == Token then HonchoProcessedRooms[Room] = nil end
			return
		end
		for _, Child in ipairs(HonchoRoom:GetDescendants()) do
			if Child.Name == "ArchivesStorageBox" then
				local ToolBoxID = Child:GetAttribute("Tool_BoxID")
				if ToolBoxID ~= nil and BoxIDs[tostring(ToolBoxID)] then
					if Child:GetAttribute("ParentRoom") == nil then
						Child:SetAttribute("ParentRoom", RoomNumber)
					end
					Child.Name = "ArchivesStorageBoxCorrect"
					AddHonchoESP(Child, "Correct Box (" .. tostring(ToolBoxID) .. ")")
				end
			end
		end
	end

	local function BindHonchoRooms(RoomSet)
		if RoomSet == CurrentRooms and RoomSet == workspace:FindFirstChild("CurrentRooms") then return end
		HonchoGeneration += 1
		local Token = HonchoGeneration
		if HonchoCorrectBoxConnection then
			HonchoCorrectBoxConnection:Disconnect()
			HonchoCorrectBoxConnection = nil
		end
		for _, Object in pairs(HonchoESPObjects) do
			if Object and Object.Parent then Functions.RemoveESP(Object) end
		end
		table.clear(HonchoESPObjects)
		table.clear(HonchoProcessedRooms)
		table.clear(HonchoDepositCache)
		CurrentRooms = RoomSet
		if not RoomSet or RoomSet ~= workspace:FindFirstChild("CurrentRooms") then return end
		for _, Room in ipairs(RoomSet:GetChildren()) do
			task.spawn(ProcessHonchoRoom, Room, RoomSet, Token)
		end
		HonchoCorrectBoxConnection = RoomSet.ChildAdded:Connect(function(Room)
			if CurrentRooms == RoomSet and RoomSet == workspace:FindFirstChild("CurrentRooms") then
				task.spawn(ProcessHonchoRoom, Room, RoomSet, Token)
			end
		end)
	end

	HonchoWorkspaceAddedConnection = workspace.ChildAdded:Connect(function(Object)
		if Object.Name == "CurrentRooms" and Object == workspace:FindFirstChild("CurrentRooms") then
			BindHonchoRooms(Object)
		end
	end)
	HonchoWorkspaceRemovedConnection = workspace.ChildRemoved:Connect(function(Object)
		if Object == CurrentRooms then
			BindHonchoRooms(workspace:FindFirstChild("CurrentRooms"))
		end
	end)
	BindHonchoRooms(workspace:FindFirstChild("CurrentRooms"))

	local lastCheck = 0
	HonchoAutoDepositConnection = game:GetService("RunService").Heartbeat:Connect(function()
		if not Toggles.HonchoCorrectBoxESP.Value or not CurrentRooms
			or CurrentRooms ~= workspace:FindFirstChild("CurrentRooms") then return end
		local now = os.clock()
		if now - lastCheck < 0.1 then return end
		lastCheck = now
		local Character = LocalPlayer and LocalPlayer.Character
		local HumanoidRootPart = Character and Character:FindFirstChild("HumanoidRootPart")
		if not Character or not HumanoidRootPart then return end
		local BoxCandidates = {}
		for _, Object in ipairs(Character:GetChildren()) do
			if (Object:IsA("Tool") or Object:IsA("Model")) and (Object.Name == "ArchivesStorageBox" or Object.Name == "ArchivesStorageBoxCorrect") then
				BoxCandidates[#BoxCandidates + 1] = Object
			end
		end
		local Drops = workspace:FindFirstChild("Drops")
		if Drops then
			for _, Object in ipairs(Drops:GetChildren()) do
				if Object.Name == "ArchivesStorageBox" or Object.Name == "ArchivesStorageBoxCorrect" then
					BoxCandidates[#BoxCandidates + 1] = Object
				end
			end
		end
		for _, Box in ipairs(BoxCandidates) do
			if not (Box and Box.Parent) then continue end
			local BoxID = Box:GetAttribute("Tool_BoxID") or Box:GetAttribute("BoxID")
			if BoxID == nil then continue end
			local Entries = HonchoDepositCache[tostring(BoxID)]
			local ParentRoom = Box:GetAttribute("ParentRoom")
			local Entry = Entries and Entries[tostring(ParentRoom)]
			if not Entry and ParentRoom == nil and Entries then
				local Candidate
				for _, PossibleEntry in pairs(Entries) do
					if Candidate then Candidate = nil break end
					Candidate = PossibleEntry
				end
				Entry = Candidate
			end
			local DepositRoom = Entry and Entry.Room
			local Deposit = Entry and Entry.Deposit
			if not DepositRoom or not Deposit or DepositRoom.Parent ~= CurrentRooms
				or not Deposit:IsDescendantOf(DepositRoom) then continue end
			if Box.Parent == Drops and not Box:GetAttribute("HonchoCorrectESP") then
				Box:SetAttribute("HonchoCorrectESP", true)
				AddHonchoESP(Box, "Correct Box (" .. tostring(BoxID) .. ")")
			end
			if Box.Parent == Character and LocalPlayer.Character == Character then
				local DepositPart = Deposit:IsA("BasePart") and Deposit or Deposit:FindFirstChildWhichIsA("BasePart", true)
				if DepositPart and DepositPart:IsDescendantOf(Deposit)
					and (HumanoidRootPart.Position - DepositPart.Position).Magnitude <= 10 then
					local Prompt = Deposit:FindFirstChildWhichIsA("ProximityPrompt", true)
					if Prompt and Prompt.Enabled and Prompt:IsDescendantOf(Deposit)
						and DepositRoom.Parent == CurrentRooms and Deposit:IsDescendantOf(DepositRoom) then
						fireproximityprompt(Prompt)
					end
				end
			end
		end
	end)
end)


Groupboxes.Archives_Bypasses = Tabs.Archives:AddLeftGroupbox("Bypasses")
Groupboxes.Archives_Bypasses:AddToggle("BypassWater", { Text = "Bypass Electric Water", Default = false, Tooltip = "Prevents electric water from hurting you." })
Groupboxes.Archives_Bypasses:AddToggle("BypassAlma", { Text = "Bypass Alma", Default = false, Tooltip = "Prevents 'Alma' from spawning." })
Groupboxes.Archives_Bypasses:AddToggle("BypassDrones", { Text = "Bypass Drones", Default = false, Tooltip = "Prevents 'Drones' from attacking you." })
Groupboxes.Archives_Bypasses:AddToggle("AntiScribbles", { Text = "Bypass Scribbles", Default = false, Tooltip = "Prevents 'Scribbles' from attacking you." })

Groupboxes.Archives_Experimental = Tabs.Archives:AddLeftGroupbox("Experimental")

Toggles.AntiClosetTrash:OnChanged(function(Value)
	if AntiClosetTrash_Connection then
		AntiClosetTrash_Connection:Disconnect()
		AntiClosetTrash_Connection = nil
	end
	if not Value then return end
	AntiClosetTrash_Connection = workspace.ChildAdded:Connect(function(Child)
		if not Toggles.AntiClosetTrash.Value then return end
		local Name = Child.Name
		if Name:sub(1, 6) == "Binder" or Name:sub(1, 4) == "Shoe" or Name:sub(1, 5) == "Shelf" then
			Child:Destroy()
		end
	end)
end)

Toggles.AntiRansom:OnChanged(function(Value)
	if AntiRansom_Connection then
		AntiRansom_Connection:Disconnect()
		AntiRansom_Connection = nil
	end
	if not Value then return end
	AntiRansom_Connection = workspace.ChildAdded:Connect(function(Child)
		if Child.Name == "Ransom" and Toggles.AntiRansom.Value then
			Child:Destroy()
			
		end
	end)
end)

Toggles.ForgetMeNotSolver:OnChanged(function(Value)
	if ForgetMeNotConnection then
		ForgetMeNotConnection:Disconnect()
		ForgetMeNotConnection = nil
	end
	ForgetMeNotRunning = false
	table.clear(ForgetMeNotProcessing)
	table.clear(ForgetMeNotNotified)
	if not Value then return end
	ForgetMeNotRunning = true

	local function GetCharacter()
		return game.Players.LocalPlayer.Character or game.Players.LocalPlayer.CharacterAdded:Wait()
	end

	local function GetNextRoom(Number)
		while ForgetMeNotRunning and not Unloading do
			for RoomNumber = Number + 1, Number + 5 do
				local NextRoom = workspace.CurrentRooms:FindFirstChild(tostring(RoomNumber))
				if NextRoom then return NextRoom end
			end
			task.wait(0.1)
		end
		return nil
	end

	local function FireLookAts(Room)
		for i = 1, 6 do
			local Obj = Room:FindFirstChild(tostring(i))
			if Obj then
				local LookAt = Obj:FindFirstChild("LookAt")
				if LookAt then
					pcall(function() LookAt:FireServer() end)
				end
			end
		end
	end

	local function VoidCharacter()
		local Character = GetCharacter()
		if not Character then return end

		local voidCF = CFrame.new(0, -120, 0)
		local start = tick()
		while ForgetMeNotRunning and tick() - start < 2 and not Unloading do
			Character:PivotTo(voidCF)
			task.wait(0.1)
		end
	end

	local function Run(Room)
		local RoomNumber = tonumber(Room.Name)
		if not RoomNumber or not ForgetMeNotRunning or ForgetMeNotProcessing[RoomNumber] then return end

		if not Room:FindFirstChild("ForgetMeNotVineDoors", true) then
			return
		end

		ForgetMeNotProcessing[RoomNumber] = true

		while ForgetMeNotRunning and Room.Parent and not Unloading do
			FireLookAts(Room)

			local NextRoom = GetNextRoom(RoomNumber)
			if not NextRoom then
				task.wait(0.4)
				continue
			end

			local Door = NextRoom:FindFirstChild("Door")

			if not Door then
				local Character = GetCharacter()
				if Character then
					local Target = NextRoom:FindFirstChildWhichIsA("BasePart") or NextRoom
					if Target:IsA("BasePart") then
						Character:PivotTo(Target.CFrame + Vector3.new(0, 3, 0))
					elseif Target:IsA("Model") then
						Character:PivotTo(Target:GetPivot() + Vector3.new(0, 3, 0))
					else
						Character:PivotTo(CFrame.new(NextRoom:GetPivot().Position + Vector3.new(0, 5, 0)))
					end
				end
				break
			end

			if Door:GetAttribute("Opened") == true then
				VoidCharacter()
				break
			end

			local Hidden = Door:FindFirstChild("Hidden") or Door:WaitForChild("Hidden", 2)
			if not Hidden then
				task.wait(0.3)
				continue
			end

			while ForgetMeNotRunning and Room.Parent and NextRoom.Parent and Door.Parent and Door:GetAttribute("Opened") ~= true and not Unloading do
				local Character = GetCharacter()
				if Character then
					if Hidden:IsA("BasePart") then
						Character:PivotTo(Hidden.CFrame)
					elseif Hidden:IsA("Model") then
						Character:PivotTo(Hidden:GetPivot())
					end
				end
				pcall(function() Door.ClientOpen:Fire() end)
				pcall(function() Door.ClientOpen:FireServer() end)
				task.wait()
			end

			if ForgetMeNotRunning and Door.Parent and Door:GetAttribute("Opened") == true then
				VoidCharacter()
			end

			break
		end

		ForgetMeNotProcessing[RoomNumber] = nil
	end

	local function CheckRooms()
		local LatestRoomNumber = tonumber(LatestRoom.Value) or 0
		local FirstRoomNumber = math.max(0, LatestRoomNumber - 3)
		for RoomNumber = FirstRoomNumber, LatestRoomNumber do
			if not ForgetMeNotRunning then return end
			local Room = workspace.CurrentRooms:FindFirstChild(tostring(RoomNumber))
			if Room and not ForgetMeNotProcessing[RoomNumber] then
				task.spawn(Run, Room)
			end
		end
	end

	ForgetMeNotConnection = workspace.CurrentRooms.ChildAdded:Connect(function(Room)
		if not tonumber(Room.Name) then return end
		task.spawn(function()
			task.wait(1)
			if ForgetMeNotRunning and Room.Parent then
				task.spawn(Run, Room)
			end
		end)
	end)

	task.spawn(function()
		while ForgetMeNotRunning and not Unloading do
			CheckRooms()
			task.wait(1)
		end
	end)

	CheckRooms()
end)

Toggles.BypassWater:OnChanged(function(Value)
	Functions.Notify({ Title = "PositionSpoof Will Break This!." })

	if WaterBypassConnection then
		WaterBypassConnection:Disconnect()
		WaterBypassConnection = nil
	end

	if not Value then
		for _, WaterBypassPart in pairs(WaterParts) do
			if WaterBypassPart then
				WaterBypassPart:Destroy()
			end
		end
		table.clear(WaterParts)
		return
	end
	-- DontGroup
	local CurrentRooms = workspace.CurrentRooms

	local function ProcessWaterBypassRoom(WaterBypassRoom)
		if not tonumber(WaterBypassRoom.Name) then return end

		task.wait(3)

		local WaterBypassWater = WaterBypassRoom:FindFirstChild("Water")
		if not WaterBypassWater or WaterParts[WaterBypassWater] then return end

		local WaterBypassPart = Instance.new("Part")
		WaterBypassPart.Name = "WaterBypass"
		WaterBypassPart.Anchored = true
		WaterBypassPart.CanCollide = true
		WaterBypassPart.CanTouch = false
		WaterBypassPart.CanQuery = false
		WaterBypassPart.Transparency = 0.25
		WaterBypassPart.Color = Color3.fromRGB(0, 150, 255)
		WaterBypassPart.Material = Enum.Material.ForceField

		local WaterBypassSize, WaterBypassCFrame
		if WaterBypassWater:IsA("BasePart") then
			WaterBypassSize = WaterBypassWater.Size
			WaterBypassCFrame = WaterBypassWater.CFrame
		elseif WaterBypassWater:IsA("Model") then
			WaterBypassCFrame, WaterBypassSize = WaterBypassWater:GetBoundingBox()
		else
			WaterBypassSize = Vector3.new(10, 1.5, 10)
			WaterBypassCFrame = WaterBypassWater:GetPivot()
		end

		WaterBypassPart.Size = WaterBypassSize + Vector3.new(0, 0.5, 0)
		WaterBypassPart.CFrame = WaterBypassCFrame * CFrame.new(0, 0.25, 0)

		if WaterBypassPart.Size.Y > 3 then
			WaterBypassPart:Destroy()
			Functions.Notify({ Title = "Water Bypass removed: Softlock." })
			return
		end

		WaterBypassPart.Parent = WaterBypassRoom
		WaterParts[WaterBypassWater] = WaterBypassPart
	end

	local WaterBypassLatestRoomNumber = tonumber(LatestRoom.Value) or 0
	for WaterBypassRoomNumber = math.max(0, WaterBypassLatestRoomNumber - 4), WaterBypassLatestRoomNumber do
		local WaterBypassRoom = CurrentRooms:FindFirstChild(tostring(WaterBypassRoomNumber))
		if WaterBypassRoom then
			task.spawn(ProcessWaterBypassRoom, WaterBypassRoom)
		end
	end

	WaterBypassConnection = CurrentRooms.ChildAdded:Connect(function(WaterBypassRoom)
		task.spawn(ProcessWaterBypassRoom, WaterBypassRoom)
	end)
end)

Toggles.BypassAlma:OnChanged(function(Value)
	if AlmaConnection then
		AlmaConnection:Disconnect()
		AlmaConnection = nil
	end
	if Value then
		for _, child in ipairs(workspace:GetChildren()) do
			if child.Name == "Alma" then child:Destroy() end
		end
		AlmaConnection = workspace.ChildAdded:Connect(function(child)
			if child.Name == "Alma" then child:Destroy() end
		end)
	end
end)

Toggles.AntiScribbles:OnChanged(function(Value)
	if AntiScribbles_Connection then
		AntiScribbles_Connection:Disconnect()
		AntiScribbles_Connection = nil
	end
	if not Value then return end
	AntiScribbles_Connection = workspace.ChildAdded:Connect(function(Child)
		if Child.Name == "Scribbles" and Toggles.AntiScribbles.Value then
			local ExploitSribbleWarning = Child:FindFirstChild("IfYoureExploitingDeleteThis")
			if ExploitSribbleWarning then ExploitSribbleWarning:Destroy() end
		end
	end)
end)

Toggles.BypassDrones:OnChanged(function(Value)
	local RS = game:GetService("ReplicatedStorage")
	local function ProcessDrones(drones)
		local WalkedInto = drones:FindFirstChild("WalkedInto") or drones:WaitForChild("WalkedInto", 3)
		if WalkedInto and not DroneWalkedIntoParents[WalkedInto] then
			DroneWalkedIntoParents[WalkedInto] = drones
			WalkedInto.Parent = RS
		end
	end
	if Value then
		for _, child in ipairs(workspace:GetChildren()) do
			if child.Name == "Drones" then ProcessDrones(child) end
		end
		if DroneConnection then DroneConnection:Disconnect() end
		DroneConnection = workspace.ChildAdded:Connect(function(child)
			if child.Name == "Drones" then ProcessDrones(child) end
		end)
	else
		for WalkedInto, originalParent in pairs(DroneWalkedIntoParents) do
			if WalkedInto and WalkedInto.Parent and originalParent and originalParent.Parent then
				WalkedInto.Parent = originalParent
			end
		end
		table.clear(DroneWalkedIntoParents)
		if DroneConnection then
			DroneConnection:Disconnect()
			DroneConnection = nil
		end
	end
end)

Groupboxes.Stairwell_Misc = Tabs.Stairwell:AddLeftGroupbox("Exploits / Anti / Misc")



Groupboxes.Stairwell_Misc:AddDivider()
Groupboxes.Stairwell_Misc:AddToggle("BypassNoise", { Text = "Noise Tv Breaker", Default = false, Tooltip = "Breaks the tv of noise while holding it." })
Groupboxes.Stairwell_Misc:AddToggle("AntiNoise", { Text = "Anti Noise", Default = false, Tooltip = "Prevents the game from making noise when moving (Visual studio auto ai lmfao ✌)." })


Groupboxes.Stairwell_Misc:AddToggle("DroppedItemValue", { Text = "Item Number", Default = false, Tooltip = "Shows the number of dropped items." })

Groupboxes.Stairwell_Misc:AddToggle("KillAllWithCart", {
	Text = "Kill All (Requires ≥1 Cart)",
	Default = false,
})
Groupboxes.Stairwell_Misc:AddToggle("FlingCreak", {
	Text = "Bug Out Creak (Requires ≥5 Cart)",
	Default = false,
	ToolTip = "DONT TOUCH THE CARTS URSELF, U WILL DIE"
})
Groupboxes.Stairwell_Misc:AddToggle("CreakAggressionMeter", {
    Text = "Creak Aggression Meter",
    Default = false,
    Tooltip = "Shows Creak's aggression above its head."
})

do
local CreakAggressionMetersTable = {}
local CreakAggressionCamera = Workspace.CurrentCamera
local CreakAggressionChildAddedConnection = nil

local function CleanupCreakAggressionMeter(CreakModel)
    local CreakMeterData = CreakAggressionMetersTable[CreakModel]
    if not CreakMeterData then return end

    CreakAggressionMetersTable[CreakModel] = nil

    if CreakMeterData.RenderConnection then
        pcall(function() CreakMeterData.RenderConnection:Disconnect() end)
        CreakMeterData.RenderConnection = nil
    end
    if CreakMeterData.DestroyConnection then
        pcall(function() CreakMeterData.DestroyConnection:Disconnect() end)
        CreakMeterData.DestroyConnection = nil
    end

    for _, CreakDrawingObject in ipairs(CreakMeterData.Drawings or {}) do
        pcall(function() CreakDrawingObject:Remove() end)
    end
    table.clear(CreakMeterData.Drawings or {})
end

local function GetCreakAggressionValue(CreakAnimator)
    if not CreakAnimator then return nil end

    for _, CreakAnimationTrack in ipairs(CreakAnimator:GetPlayingAnimationTracks()) do
        if CreakAnimationTrack.Name == "CreakGraph" or (CreakAnimationTrack.Animation and CreakAnimationTrack.Animation.Name == "CreakGraph") then
            local CreakSuccess, CreakAggressionValue = pcall(CreakAnimationTrack.GetParameter, CreakAnimationTrack, "Aggression")
            if CreakSuccess and typeof(CreakAggressionValue) == "number" then
                return math.clamp(CreakAggressionValue, 0, 1)
            end
        end
    end
    return nil
end

local function CreateCreakAggressionDrawings()
    local CreakDrawingList = {}

    local function CreateCreakDrawing(CreakDrawingType)
        local CreakNewDrawing = Drawing.new(CreakDrawingType)
        table.insert(CreakDrawingList, CreakNewDrawing)
        return CreakNewDrawing
    end

    local CreakTitleText = CreateCreakDrawing("Text")
    CreakTitleText.Text = "Aggression --%"
    CreakTitleText.Size = 16
    CreakTitleText.Font = Drawing.Fonts.Plex
    CreakTitleText.Color = Color3.fromRGB(255, 255, 255)
    CreakTitleText.Center = true
    CreakTitleText.Outline = true
    CreakTitleText.Visible = false

    local CreakBarBackground = CreateCreakDrawing("Square")
    CreakBarBackground.Size = Vector2.new(112, 6)
    CreakBarBackground.Filled = true
    CreakBarBackground.Color = Color3.fromRGB(58, 58, 64)
    CreakBarBackground.Transparency = 0.15
    CreakBarBackground.Visible = false

    local CreakBarFill = CreateCreakDrawing("Square")
    CreakBarFill.Size = Vector2.new(0, 6)
    CreakBarFill.Filled = true
    CreakBarFill.Visible = false

    return {
        Drawings = CreakDrawingList,
        TitleText = CreakTitleText,
        BarBackground = CreakBarBackground,
        BarFill = CreakBarFill
    }
end

local function AddCreakAggressionMeter(CreakModel)
    if not Toggles.CreakAggressionMeter.Value or CreakModel.Name ~= "Creak" or CreakAggressionMetersTable[CreakModel] then
        return
    end

    local CreakHeadPart = CreakModel:FindFirstChild("Head")
    if not CreakHeadPart or not CreakHeadPart:IsA("BasePart") then return end

    local CreakAnimationController = CreakModel:FindFirstChild("AnimationController")
    local CreakAnimator = CreakModel:FindFirstChildOfClass("Animator")
        or (CreakAnimationController and CreakAnimationController:FindFirstChildOfClass("Animator"))
        or CreakModel:FindFirstChildOfClass("AnimationController")

    local CreakMeterData = CreateCreakAggressionDrawings()
    CreakMeterData.Animator = CreakAnimator
    CreakAggressionMetersTable[CreakModel] = CreakMeterData

    CreakMeterData.RenderConnection = RunService.RenderStepped:Connect(function()
        if not Toggles.CreakAggressionMeter.Value or not CreakModel.Parent or not CreakHeadPart.Parent then
            CleanupCreakAggressionMeter(CreakModel)
            return
        end

        if not CreakAggressionCamera or not CreakAggressionCamera.Parent then
            CreakAggressionCamera = Workspace.CurrentCamera
            if not CreakAggressionCamera then return end
        end

        local CreakScreenPosition, CreakIsOnScreen = CreakAggressionCamera:WorldToViewportPoint(CreakHeadPart.Position + Vector3.new(0, 1.85, 0))
        if not (CreakIsOnScreen and CreakScreenPosition.Z > 0) then
            CreakMeterData.TitleText.Visible = false
            CreakMeterData.BarBackground.Visible = false
            CreakMeterData.BarFill.Visible = false
            return
        end

        CreakMeterData.TitleText.Position = Vector2.new(CreakScreenPosition.X, CreakScreenPosition.Y - 28)
        CreakMeterData.BarBackground.Position = Vector2.new(CreakScreenPosition.X - 56, CreakScreenPosition.Y - 6)
        CreakMeterData.BarFill.Position = CreakMeterData.BarBackground.Position

        local CreakAggressionValue = GetCreakAggressionValue(CreakMeterData.Animator)

        if not CreakAggressionValue then
            CreakMeterData.TitleText.Text = "Aggression --%"
            CreakMeterData.TitleText.Color = Color3.fromRGB(200, 200, 200)
            CreakMeterData.BarFill.Size = Vector2.new(0, 6)
            CreakMeterData.TitleText.Visible = true
            CreakMeterData.BarBackground.Visible = true
            CreakMeterData.BarFill.Visible = false
            return
        end

        CreakMeterData.TitleText.Text = "Aggression " .. math.floor(CreakAggressionValue * 100 + 0.5) .. "%"
        CreakMeterData.TitleText.Color = Color3.fromRGB(255, 255, 255)
        CreakMeterData.BarFill.Size = Vector2.new(112 * CreakAggressionValue, 6)
        CreakMeterData.BarFill.Color = Color3.fromRGB(70, 220, 100):Lerp(Color3.fromRGB(255, 55, 55), CreakAggressionValue)
        CreakMeterData.TitleText.Visible = true
        CreakMeterData.BarBackground.Visible = true
        CreakMeterData.BarFill.Visible = true
    end)

    CreakMeterData.DestroyConnection = CreakModel.Destroying:Connect(function()
        CleanupCreakAggressionMeter(CreakModel)
    end)
end

local function StartCreakAggressionListener()
    if CreakAggressionChildAddedConnection then return end

    local CreakLiveEntitiesFolder = Workspace:FindFirstChild("LiveEntities")
    if not CreakLiveEntitiesFolder then return end

    CreakAggressionChildAddedConnection = CreakLiveEntitiesFolder.ChildAdded:Connect(function(CreakNewChild)
        if CreakNewChild.Name == "Creak" then
            AddCreakAggressionMeter(CreakNewChild)
        end
    end)
end

local function StopCreakAggressionListener()
    if CreakAggressionChildAddedConnection then
        pcall(function() CreakAggressionChildAddedConnection:Disconnect() end)
        CreakAggressionChildAddedConnection = nil
    end
end

local function CleanupCreakAggression()
    StopCreakAggressionListener()
    for CreakEntityModel in pairs(CreakAggressionMetersTable) do
        pcall(CleanupCreakAggressionMeter, CreakEntityModel)
    end
end

Functions.CleanupCreakAggression = CleanupCreakAggression

Toggles.CreakAggressionMeter:OnChanged(function(CreakToggleEnabled)
    if CreakToggleEnabled then
        for _, CreakEntityModel in ipairs(Objects.Entities or {}) do
            AddCreakAggressionMeter(CreakEntityModel)
        end

        local CreakLiveEntitiesFolder = Workspace:FindFirstChild("LiveEntities")
        local CreakExistingModel = CreakLiveEntitiesFolder and CreakLiveEntitiesFolder:FindFirstChild("Creak")
        if CreakExistingModel then
            AddCreakAggressionMeter(CreakExistingModel)
        end

        StartCreakAggressionListener()
    else
        CleanupCreakAggression()
    end
end)
end

Toggles.KillAllWithCart:OnChanged(function(KillAllWithCartState)
	if not KillAllWithCartState then return end

	local KillAllWithCartIndex = 1

	task.spawn(function()
		while Toggles.KillAllWithCart.Value and not Unloading do
			local KillAllWithCartCarts = {}
			for _, KillAllWithCartModel in ipairs(workspace.Misc:GetChildren()) do
				if KillAllWithCartModel.Name == "ShoppingCart" and KillAllWithCartModel:IsA("Model") then
					KillAllWithCartCarts[#KillAllWithCartCarts + 1] = KillAllWithCartModel
				end
			end

			local KillAllWithCartAlivePlayers = {}
			for _, KillAllWithCartPlayer in ipairs(game.Players:GetPlayers()) do
				if KillAllWithCartPlayer ~= game.Players.LocalPlayer and KillAllWithCartPlayer.Character then
					local KillAllWithCartHumanoid = KillAllWithCartPlayer.Character:FindFirstChildOfClass("Humanoid")
					if KillAllWithCartHumanoid and KillAllWithCartHumanoid.Health > 0 then
						KillAllWithCartAlivePlayers[#KillAllWithCartAlivePlayers + 1] = KillAllWithCartPlayer
					end
				end
			end

			if #KillAllWithCartCarts > 0 and #KillAllWithCartAlivePlayers > 0 then
				if KillAllWithCartIndex > #KillAllWithCartAlivePlayers then
					KillAllWithCartIndex = 1
				end
				local KillAllWithCartTarget = KillAllWithCartAlivePlayers[KillAllWithCartIndex]
				local KillAllWithCartTargetCFrame = KillAllWithCartTarget.Character:GetPivot()
				for KillAllWithCartCartIndex = 1, #KillAllWithCartCarts do
					KillAllWithCartCarts[KillAllWithCartCartIndex]:PivotTo(KillAllWithCartTargetCFrame)
				end
				KillAllWithCartIndex = KillAllWithCartIndex + 1
			end
			task.wait(0)
		end
	end)
end)

Toggles.FlingCreak:OnChanged(function(FlingCreakState)
	if not FlingCreakState then return end

	task.spawn(function()
		while Toggles.FlingCreak.Value and not Unloading do
			local creak = workspace:FindFirstChild("LiveEntities") and workspace.LiveEntities:FindFirstChild("Creak")
			if creak then
				local targetCFrame = creak:GetPivot()
				for _, model in ipairs(workspace.Misc:GetChildren()) do
					if model.Name == "ShoppingCart" and model:IsA("Model") then
						model:PivotTo(targetCFrame)
					end
				end
			end
			task.wait(0.10)
		end
	end)
end)




Groupboxes.Stairwell_Misc:AddDivider()


Groupboxes.Stairwell_Misc:AddToggle("DisableStairwellCrusherCollision", {
	Text = "Disable Crushers",
	Default = false,
})
Groupboxes.Stairwell_Misc:AddToggle("DeleteStairwellCrusherExceptBasicWall", {
	Text = "Delete Crushers",
	Default = false,
})
Groupboxes.Stairwell_Misc:AddToggle("MeldRemover", {
	Text = "Remove Meld",
	Default = false,
})

Groupboxes.Stairwell_Misc:AddToggle("StairwellLandingSpam", {
	Text = "TP to trash and drop trash.",
	Tooltip = "Combine with orbit, or bring all dropped items.",
	Default = false,
})

Toggles.DisableStairwellCrusherCollision:OnChanged(function(DisableStairwellCrusherCollisionState)
	CancelOwnedWorker(DisableStairwellCrusherWorker)
	DisableStairwellCrusherWorker = nil
	if not DisableStairwellCrusherCollisionState or Unloading then return end

	DisableStairwellCrusherWorker = task.spawn(function()
		while Toggles.DisableStairwellCrusherCollision.Value and not Unloading do
			for _, DisableStairwellCrusherRoom in ipairs(workspace.CurrentRooms:GetChildren()) do
				local DisableStairwellCrusherAssets = DisableStairwellCrusherRoom:FindFirstChild("Assets")
				if DisableStairwellCrusherAssets then
					for _, DisableStairwellCrusherContainer in ipairs(DisableStairwellCrusherAssets:GetChildren()) do
						if DisableStairwellCrusherContainer.Name == "StairwellCrusherContainer1" then
							for _, DisableStairwellCrusherDescendant in ipairs(DisableStairwellCrusherContainer:GetDescendants()) do
								if DisableStairwellCrusherDescendant:IsA("BasePart") and DisableStairwellCrusherDescendant.CanCollide then
									local DisableStairwellCrusherUnderBasicWall = false
									local DisableStairwellCrusherParent = DisableStairwellCrusherDescendant.Parent
									while DisableStairwellCrusherParent and DisableStairwellCrusherParent ~= DisableStairwellCrusherContainer and not Unloading do
										if DisableStairwellCrusherParent.Name == "BasicWall" then
											DisableStairwellCrusherUnderBasicWall = true
											break
										end
										DisableStairwellCrusherParent = DisableStairwellCrusherParent.Parent
									end
									if not DisableStairwellCrusherUnderBasicWall then
										DisableStairwellCrusherDescendant.CanCollide = false
									end
								end
							end
						end

						local DisableStairwellCrusher = DisableStairwellCrusherContainer:FindFirstChild("StairwellCrusher")
						if DisableStairwellCrusher then
							local DisableStairwellCrusherOuterTrigger = DisableStairwellCrusher:FindFirstChild("OuterTrigger")
							local DisableStairwellCrusherCoreTrigger = DisableStairwellCrusher:FindFirstChild("CoreTrigger")
							if DisableStairwellCrusherOuterTrigger then
								DisableStairwellCrusherOuterTrigger:Destroy()
							end
							if DisableStairwellCrusherCoreTrigger then
								DisableStairwellCrusherCoreTrigger:Destroy()
							end
						end
					end
				end
			end
			task.wait(0.5)
		end
	end)
end)
Toggles.DeleteStairwellCrusherExceptBasicWall:OnChanged(function(DeleteStairwellCrusherExceptBasicWallState)
	CancelOwnedWorker(DeleteStairwellCrusherWorker)
	DeleteStairwellCrusherWorker = nil
	if not DeleteStairwellCrusherExceptBasicWallState or Unloading then return end

	DeleteStairwellCrusherWorker = task.spawn(function()
		while Toggles.DeleteStairwellCrusherExceptBasicWall.Value and not Unloading do
			for _, DeleteStairwellCrusherRoom in ipairs(workspace.CurrentRooms:GetChildren()) do
				local DeleteStairwellCrusherAssets = DeleteStairwellCrusherRoom:FindFirstChild("Assets")
				if DeleteStairwellCrusherAssets then
					for _, DeleteStairwellCrusherContainer in ipairs(DeleteStairwellCrusherAssets:GetChildren()) do
						if DeleteStairwellCrusherContainer.Name == "StairwellCrusherContainer1" then
							local DeleteStairwellCrusherToDestroy = {}
							for _, DeleteStairwellCrusherDescendant in ipairs(DeleteStairwellCrusherContainer:GetDescendants()) do
								local DeleteStairwellCrusherUnderBasicWall = false
								local DeleteStairwellCrusherParent = DeleteStairwellCrusherDescendant.Parent
								while DeleteStairwellCrusherParent and DeleteStairwellCrusherParent ~= DeleteStairwellCrusherContainer and not Unloading do
									if DeleteStairwellCrusherParent.Name == "BasicWall" then
										DeleteStairwellCrusherUnderBasicWall = true
										break
									end
									DeleteStairwellCrusherParent = DeleteStairwellCrusherParent.Parent
								end
								if not DeleteStairwellCrusherUnderBasicWall and DeleteStairwellCrusherDescendant.Name ~= "BasicWall" then
									DeleteStairwellCrusherToDestroy[#DeleteStairwellCrusherToDestroy + 1] = DeleteStairwellCrusherDescendant
								end
							end
							for _, DeleteStairwellCrusherInstance in ipairs(DeleteStairwellCrusherToDestroy) do
								if DeleteStairwellCrusherInstance and DeleteStairwellCrusherInstance.Parent then
									DeleteStairwellCrusherInstance:Destroy()
								end
							end
						end
					end
				end
			end
			task.wait(0.5)
		end
	end)
end)

Toggles.MeldRemover:OnChanged(function(State)
	CancelOwnedWorker(MeldRemoverWorker)
	MeldRemoverWorker = nil
	if not State or Unloading then return end
	MeldRemoverWorker = task.spawn(function()
		while Toggles.MeldRemover.Value and not Unloading do
			for _, room in pairs(workspace.CurrentRooms:GetChildren()) do
				for _, folderName in ipairs({"Assets", "Parts"}) do
					local folder = room:FindFirstChild(folderName)
					if folder then
						for _, child in ipairs(folder:GetChildren()) do
							if child.Name == "MeldWall"
								or child.Name == "Boleahghth29tdgfhy2thuy2htuu259uhh3u" -- no qeustions asked
							then
								child:Destroy()
							end
						end
					end
				end
				for _, name in ipairs({"MeldData", "MeldPads", "Meldview", "Meld"}) do
					local obj = room:FindFirstChild(name)
					if obj and obj:IsA("Folder") then
						obj:Destroy()
					end
				end
			end
			task.wait(0.5)
		end
	end)
end)




local StairwellLandingToken = 0

Toggles.StairwellLandingSpam:OnChanged(function(Value)
	StairwellLandingToken += 1

	if not Value then
		return
	end

	local CurrentToken = StairwellLandingToken

	task.spawn(function()
		-- DontGroup
		local CurrentRooms
		local LocalPlayer = Services.Players.LocalPlayer

		while Toggles.StairwellLandingSpam.Value and CurrentToken == StairwellLandingToken and not Unloading do
			local LatestCurrentRooms = workspace:FindFirstChild("CurrentRooms")
			if LatestCurrentRooms ~= CurrentRooms then
				CurrentRooms = LatestCurrentRooms
			end
			if not CurrentRooms then
				task.wait(0.2)
				continue
			end

			local StairwellModels = {}

			for _, Room in ipairs(CurrentRooms:GetChildren()) do
				local StairwellLandingLogic = Room:FindFirstChild("StairwellLandingLogic")

				if StairwellLandingLogic then
					for _, Model in ipairs(StairwellLandingLogic:GetChildren()) do
						if Model:IsA("Model") then
							local Prompts = {}

							for _, Object in ipairs(Model:GetDescendants()) do
								if Object:IsA("ProximityPrompt") then
									Prompts[#Prompts + 1] = Object
								end
							end

							if #Prompts > 0 then
								StairwellModels[#StairwellModels + 1] = {
									Model = Model,
									Room = Room,
									Logic = StairwellLandingLogic,
									Prompts = Prompts,
								}
							end
						end
					end
				end
			end

			table.sort(StairwellModels, function(First, Second)
				local FirstRoom = First.Model.Parent and First.Model.Parent.Parent
				local SecondRoom = Second.Model.Parent and Second.Model.Parent.Parent

				return (tonumber(FirstRoom and FirstRoom.Name) or math.huge) <
					(tonumber(SecondRoom and SecondRoom.Name) or math.huge)
			end)

			for _, Data in ipairs(StairwellModels) do
				if not Toggles.StairwellLandingSpam.Value or CurrentToken ~= StairwellLandingToken then
					break
				end

				local Model = Data.Model
				local Room = Data.Room
				local Logic = Data.Logic

				while not Unloading and Model:IsDescendantOf(Logic)
					and Logic.Parent == Room
					and Room.Parent == CurrentRooms
					and CurrentRooms == workspace:FindFirstChild("CurrentRooms")
					and Toggles.StairwellLandingSpam.Value
					and CurrentToken == StairwellLandingToken do

					local Character = LocalPlayer.Character
					local HumanoidRootPart = Character and Character:FindFirstChild("HumanoidRootPart")

					if HumanoidRootPart then
						HumanoidRootPart.CFrame = Model:GetPivot() + Vector3.new(0, 5, 0)

						for Index = 1, #Data.Prompts do
							local Prompt = Data.Prompts[Index]

							if Prompt:IsDescendantOf(Model) and Prompt.Enabled and fireproximityprompt then
								fireproximityprompt(Prompt)
							end
						end

						if keypress and keyrelease then
							keypress(0x58)
							task.wait(0.03)
							keyrelease(0x58)
						elseif Abysall
							and Abysall.Environment
							and Abysall.Environment.keypress
							and Abysall.Environment.keyrelease then

							Abysall.Environment.keypress(0x58)
							task.wait(0.03)
							Abysall.Environment.keyrelease(0x58)
						end
					end

					Services.RunService.Heartbeat:Wait()
				end
			end

			Services.RunService.Heartbeat:Wait()
		end
	end)
end)


Groupboxes.Stairwell_Misc:AddDivider()

Groupboxes.Stairwell_Misc:AddButton("TP Shopping Carts To Player", function()
	local ShoppingCartTargetName = Options.ShoppingCartTarget.Value
	local ShoppingCartTargetPlayer = game.Players:FindFirstChild(ShoppingCartTargetName)
	if not ShoppingCartTargetPlayer or not ShoppingCartTargetPlayer.Character then return end
	local ShoppingCartTargetCFrame = ShoppingCartTargetPlayer.Character:GetPivot()
	for _, ShoppingCartModel in ipairs(workspace.Misc:GetChildren()) do
		if ShoppingCartModel.Name == "ShoppingCart" and ShoppingCartModel:IsA("Model") then
			ShoppingCartModel:PivotTo(ShoppingCartTargetCFrame)
		end
	end
end)

Groupboxes.Stairwell_Misc:AddDropdown("ShoppingCartTarget", {
	Text = "Shopping Cart Target",
	Values = (function()
		local ShoppingCartPlayerNames = {}
		for _, ShoppingCartPlayer in ipairs(game.Players:GetPlayers()) do
			ShoppingCartPlayerNames[#ShoppingCartPlayerNames + 1] = ShoppingCartPlayer.Name
		end
		return ShoppingCartPlayerNames
	end)(),
	Default = game.Players.LocalPlayer.Name,
})

Groupboxes.Stairwell_Misc:AddButton("Refresh Players", function()
	local ShoppingCartPlayerNames = {}
	for _, ShoppingCartPlayer in ipairs(game.Players:GetPlayers()) do
		ShoppingCartPlayerNames[#ShoppingCartPlayerNames + 1] = ShoppingCartPlayer.Name
	end
	Options.ShoppingCartTarget:SetValues(ShoppingCartPlayerNames)
end)

Groupboxes.Stairwell_Experimental = Tabs.Stairwell:AddRightGroupbox("Experimental")


local function TPDropsToNearestGrinder()
    local TPDropsToNearestGrinderDropsFolder =
        workspace:FindFirstChild("Drops")

    local TPDropsToNearestGrinderRootPart =
        Character and Character:FindFirstChild("HumanoidRootPart")

    if not TPDropsToNearestGrinderDropsFolder
        or not TPDropsToNearestGrinderRootPart
        or not CurrentRooms then
        return
    end

    local TPDropsToNearestGrinderPlayerPosition =
        TPDropsToNearestGrinderRootPart.Position

    local TPDropsToNearestGrinderNearestGrinder = nil
    local TPDropsToNearestGrinderNearestDistance = math.huge

    for _, TPDropsToNearestGrinderRoom in
        ipairs(CurrentRooms:GetChildren()) do

        local TPDropsToNearestGrinderScrapper =
            TPDropsToNearestGrinderRoom:FindFirstChild(
                "StairwellScrapper",
                true
            )

        if TPDropsToNearestGrinderScrapper then
            for _, TPDropsToNearestGrinderObject in
                ipairs(TPDropsToNearestGrinderScrapper:GetDescendants()) do

                if TPDropsToNearestGrinderObject.Name == "Grinder1"
                    and (
                        TPDropsToNearestGrinderObject:IsA("Model")
                        or TPDropsToNearestGrinderObject:IsA("BasePart")
                    ) then

                    local TPDropsToNearestGrinderPosition =
                        TPDropsToNearestGrinderObject:GetPivot().Position

                    local TPDropsToNearestGrinderDistance =
                        (
                            TPDropsToNearestGrinderPlayerPosition
                            - TPDropsToNearestGrinderPosition
                        ).Magnitude

                    if TPDropsToNearestGrinderDistance
                        < TPDropsToNearestGrinderNearestDistance then

                        TPDropsToNearestGrinderNearestDistance =
                            TPDropsToNearestGrinderDistance

                        TPDropsToNearestGrinderNearestGrinder =
                            TPDropsToNearestGrinderObject
                    end
                end
            end
        end
    end

    if not TPDropsToNearestGrinderNearestGrinder then
        return
    end

    local TPDropsToNearestGrinderCFrame =
        TPDropsToNearestGrinderNearestGrinder:GetPivot()

    for _, TPDropsToNearestGrinderDropItem in
        ipairs(TPDropsToNearestGrinderDropsFolder:GetChildren()) do

        if TPDropsToNearestGrinderDropItem:IsA("Model")
            or TPDropsToNearestGrinderDropItem:IsA("BasePart") then

            TPDropsToNearestGrinderDropItem:PivotTo(
                TPDropsToNearestGrinderCFrame
            )
        end
    end
end

Groupboxes.Stairwell_Experimental:AddButton({
    Text = "TP All Drops to Nearest Grinder",
    Func = TPDropsToNearestGrinder,
    DoubleClick = false,
    Tooltip = "Teleports every dropped item to the grinder closest to you",
})

local function BringDroppedItems()
	local workspaceDropsFolder = workspace:FindFirstChild("Drops")
	if LocalPlayer and LocalPlayer.Character then
		local playerHumanoidRootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if playerHumanoidRootPart and workspaceDropsFolder then
			for _, itemToBring in ipairs(workspaceDropsFolder:GetChildren()) do
				if itemToBring:IsA("Model") then
					itemToBring:PivotTo(playerHumanoidRootPart.CFrame)
				elseif itemToBring:IsA("BasePart") then
					itemToBring.CFrame = playerHumanoidRootPart.CFrame
				end
			end
		end
	end
end

Groupboxes.Stairwell_Experimental:AddButton({
	Text = "Bring Dropped Items",
	Func = function() BringDroppedItems() end,
	DoubleClick = false,
	Tooltip = "Brings all dropped items."
})

Groupboxes.Stairwell_Experimental:AddToggle("EnableDroppedItemsInterval", {
	Text = "Enable Interval",
	Default = false,
	Tooltip = "Automatically brings dropped items at the selected interval."
})

Groupboxes.Stairwell_Experimental:AddSlider("DroppedItemsInterval", {
	Text = "Interval",
	Default = 1,
	Min = 0,
	Max = 60,
	Rounding = 1,
	Compact = false,
	Tooltip = "How often dropped items are brought."
})

do
local IntervalWorkers = {
	Normal = { Generation = 0, Active = false },
	Halloween = { Generation = 0, Active = false }
}

local function IsIntervalWorkerCancelled(Mode, Generation, Toggle)
	local Worker = IntervalWorkers[Mode]
	return Unloading or not Worker or Worker.Generation ~= Generation or not Toggle.Value
end

local function InvalidateIntervalWorker(Mode)
	local Worker = IntervalWorkers[Mode]
	if not Worker then return end
	Worker.Generation += 1
	Worker.Active = false
end

local function InvalidateAllIntervalWorkers()
	InvalidateIntervalWorker("Normal")
	InvalidateIntervalWorker("Halloween")
end

local function ClampInterval(Slider)
	local Value = Slider and Slider.Value
	if type(Value) ~= "number" or Value ~= Value or Value == math.huge or Value == -math.huge or Value < 0 then
		return 1
	end
	return math.clamp(Value, 0, 60)
end

local function BringDroppedItemsSafe(Mode, Generation, Toggle)
	local DropsFolder = workspace:FindFirstChild("Drops")
	if not DropsFolder or IsIntervalWorkerCancelled(Mode, Generation, Toggle) then return end

	for _, Item in ipairs(DropsFolder:GetChildren()) do
		if IsIntervalWorkerCancelled(Mode, Generation, Toggle) then return end
		local CharacterModel = LocalPlayer and LocalPlayer.Character
		local Root = CharacterModel and CharacterModel:FindFirstChild("HumanoidRootPart")
		if not Root then return end

		if Item:IsA("Model") then
			Item:PivotTo(Root.CFrame)
		elseif Item:IsA("BasePart") then
			Item.CFrame = Root.CFrame
		end
	end
end

local function RunIntervalWorker(Mode, Toggle, Slider, Generation)
	local Worker = IntervalWorkers[Mode]
	local Success, ErrorMessage = pcall(function()
		while not IsIntervalWorkerCancelled(Mode, Generation, Toggle) do
			local ItemSuccess, ItemError = pcall(BringDroppedItemsSafe, Mode, Generation, Toggle)
			if not ItemSuccess then warn(tostring(ItemError)) end
			if IsIntervalWorkerCancelled(Mode, Generation, Toggle) then break end

			local Interval = ClampInterval(Slider)
			if Interval <= 0 then
				task.wait()
			else
				task.wait(Interval)
			end
		end
	end)

	if Worker and Worker.Generation == Generation then
		Worker.Active = false
	end
	if not Success then warn(tostring(ErrorMessage)) end
end

local function StartIntervalWorker(Mode, Toggle, Slider, Enabled)
	InvalidateIntervalWorker(Mode)
	if not Enabled or Unloading then return end

	local Worker = IntervalWorkers[Mode]
	local Generation = Worker.Generation
	Worker.Active = true
	task.spawn(RunIntervalWorker, Mode, Toggle, Slider, Generation)
end

Functions.StartIntervalWorker = StartIntervalWorker
Functions.InvalidateIntervalWorker = InvalidateIntervalWorker
Functions.InvalidateAllIntervalWorkers = InvalidateAllIntervalWorkers

Toggles.EnableDroppedItemsInterval:OnChanged(function(Value)
	local Enabled = Value == nil and Toggles.EnableDroppedItemsInterval.Value or Value
	if Enabled then
		StartIntervalWorker("Normal", Toggles.EnableDroppedItemsInterval, Options.DroppedItemsInterval, true)
	else
		InvalidateIntervalWorker("Normal")
	end
end)

end

Groupboxes.Stairwell_Experimental:AddDivider()

Groupboxes.Stairwell_Experimental:AddToggle("OrbitDroppedItems", {
	Text = "Orbit Dropped Items",
	Default = false,
	Tooltip = "Orbits dropped items around you. Teleports them to you every 10s to prevent despawn."
})

Groupboxes.Stairwell_Experimental:AddSlider("OrbitDroppedItemsHeight", {
	Text = "Height",
	Default = 2,
	Min = -20,
	Max = 20,
	Rounding = 1,
	Compact = false,
	Tooltip = "The height of the orbit."
})

Groupboxes.Stairwell_Experimental:AddSlider("OrbitDroppedItemsDistance", {
	Text = "Distance",
	Default = 5,
	Min = 0,
	Max = 50,
	Rounding = 1,
	Compact = false,
	Tooltip = "The distance of the orbit."
})

Groupboxes.Stairwell_Experimental:AddSlider("OrbitDroppedItemsSpeed", {
	Text = "Speed",
	Default = 2,
	Min = 0,
	Max = 20,
	Rounding = 1,
	Compact = false,
	Tooltip = "The speed of the orbit."
})

Toggles.OrbitDroppedItems:OnChanged(function(OrbitDroppedItemsEnabled)
	if OrbitDroppedItemsConnection then
		OrbitDroppedItemsConnection:Disconnect()
		OrbitDroppedItemsConnection = nil
	end
	if not OrbitDroppedItemsEnabled then return end
	OrbitDroppedItemsAngle = 0
	OrbitDroppedItemsLastTeleport = tick()
	OrbitDroppedItemsPauseUntil = 0
	local OrbitDroppedItemsLastUpdate = 0
	OrbitDroppedItemsConnection = RunService.Heartbeat:Connect(function(OrbitDroppedItemsDeltaTime)
		if not LocalPlayer or not LocalPlayer.Character then return end
		local OrbitDroppedItemsCurrentTime = tick()
		if OrbitDroppedItemsCurrentTime - OrbitDroppedItemsLastUpdate < 1 / 30 then return end
		OrbitDroppedItemsLastUpdate = OrbitDroppedItemsCurrentTime
		local OrbitDroppedItemsHumanoidRootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local OrbitDroppedItemsDropsFolder = workspace:FindFirstChild("Drops")
		if not OrbitDroppedItemsHumanoidRootPart or not OrbitDroppedItemsDropsFolder then return end
		local OrbitDroppedItemsHeightValue = Options.OrbitDroppedItemsHeight.Value
		local OrbitDroppedItemsDistanceValue = Options.OrbitDroppedItemsDistance.Value
		local OrbitDroppedItemsSpeedValue = Options.OrbitDroppedItemsSpeed.Value
		local OrbitDroppedItemsList = OrbitDroppedItemsDropsFolder:GetChildren()
		local OrbitDroppedItemsCount = 0
		for _, OrbitDroppedItemsObject in ipairs(OrbitDroppedItemsList) do
			if OrbitDroppedItemsObject:IsA("Model") or OrbitDroppedItemsObject:IsA("BasePart") then
				OrbitDroppedItemsCount += 1
				OrbitDroppedItemsList[OrbitDroppedItemsCount] = OrbitDroppedItemsObject
			end
		end
		for OrbitDroppedItemsIndex = #OrbitDroppedItemsList, OrbitDroppedItemsCount + 1, -1 do
			OrbitDroppedItemsList[OrbitDroppedItemsIndex] = nil
		end
		if OrbitDroppedItemsCount == 0 then return end
		if OrbitDroppedItemsCurrentTime - OrbitDroppedItemsLastTeleport >= 10 then
			OrbitDroppedItemsLastTeleport = OrbitDroppedItemsCurrentTime
			OrbitDroppedItemsPauseUntil = OrbitDroppedItemsCurrentTime + 2
			local OrbitDroppedItemsCenterPosition = OrbitDroppedItemsHumanoidRootPart.Position
			for _, OrbitDroppedItemsObject in ipairs(OrbitDroppedItemsList) do
				if OrbitDroppedItemsObject:IsA("Model") then
					OrbitDroppedItemsObject:PivotTo(CFrame.new(OrbitDroppedItemsCenterPosition))
				else
					OrbitDroppedItemsObject.CFrame = CFrame.new(OrbitDroppedItemsCenterPosition)
				end
			end
		end
		if OrbitDroppedItemsCurrentTime < OrbitDroppedItemsPauseUntil then return end
		OrbitDroppedItemsAngle += OrbitDroppedItemsDeltaTime * OrbitDroppedItemsSpeedValue
		for OrbitDroppedItemsIndex, OrbitDroppedItemsObject in ipairs(OrbitDroppedItemsList) do
			local OrbitDroppedItemsObjectAngle = OrbitDroppedItemsAngle + ((OrbitDroppedItemsIndex - 1) / OrbitDroppedItemsCount) * math.pi * 2
			local OrbitDroppedItemsOffset = Vector3.new(
				math.cos(OrbitDroppedItemsObjectAngle) * OrbitDroppedItemsDistanceValue,
				OrbitDroppedItemsHeightValue,
				math.sin(OrbitDroppedItemsObjectAngle) * OrbitDroppedItemsDistanceValue
			)
			local OrbitDroppedItemsPosition = OrbitDroppedItemsHumanoidRootPart.Position + OrbitDroppedItemsOffset
			if OrbitDroppedItemsObject:IsA("Model") then
				OrbitDroppedItemsObject:PivotTo(CFrame.new(OrbitDroppedItemsPosition))
			else
				OrbitDroppedItemsObject.CFrame = CFrame.new(OrbitDroppedItemsPosition)
			end
		end
	end)
end)

-- AntiNoise
local antiNoiseConn
local noiseControls
Toggles.AntiNoise:OnChanged(function(value)
	if antiNoiseConn then antiNoiseConn:Disconnect(); antiNoiseConn = nil end
	if not value then return end
	if not noiseControls then
		local playerModule = Services.Players.LocalPlayer:WaitForChild("PlayerScripts"):FindFirstChild("PlayerModule")
		if playerModule then
			local ok, mod = pcall(require, playerModule)
			if ok and mod and mod.GetControls then noiseControls = mod:GetControls() end
		end
	end
	antiNoiseConn = RunService.PreSimulation:Connect(function(dt)
		if not Toggles.AntiNoise.Value then return end
		if not Services.Players.LocalPlayer:GetAttribute("Alive") then return end
		local char = Services.Players.LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local cam = workspace.CurrentCamera
		if not (root and hum and cam and root:IsA("BasePart")) then return end
		if hum.Health <= 0 or root.Anchored then return end
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.Dead or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming then return end
		hum.AutoRotate = false
		hum:Move(Vector3.zero, false)
		local moveVec = noiseControls and noiseControls:GetMoveVector() or Vector3.zero
		if moveVec.Magnitude <= 0 then root.AssemblyLinearVelocity = Vector3.zero; return end
		local cf = cam.CFrame
		local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
		if fwd.Magnitude < 0.001 or right.Magnitude < 0.001 then return end
		local dir = (right.Unit * moveVec.X) + (fwd.Unit * -moveVec.Z)
		if dir.Magnitude <= 0 then return end
		dir = dir.Unit
		local speed = hum.WalkSpeed * math.clamp(moveVec.Magnitude, 0, 1)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(root.Position + dir * speed * math.clamp(dt, 0, 1 / 30), root.Position + dir)
	end)
end)

-- BypassNoise
local bypassNoiseConn
Toggles.BypassNoise:OnChanged(function(value)
	if bypassNoiseConn then bypassNoiseConn:Disconnect(); bypassNoiseConn = nil end
	if not value then return end
	local misc = workspace:FindFirstChild("Misc")
	if not misc then return end
	local function lowerStand(inst)
		if inst:IsA("Model") and inst.Name == "TV_Stand" then
			local pos = inst:GetPivot().Position
			if pos.Y > -119 then inst:PivotTo(CFrame.new(pos.X, -120, pos.Z)) end
		end
	end
	for _, child in ipairs(misc:GetChildren()) do lowerStand(child) end
	bypassNoiseConn = misc.DescendantAdded:Connect(lowerStand)
end)

Toggles.DroppedItemValue:OnChanged(function(DroppedItemValue)
	CancelOwnedWorker(DroppedItemValueWorker)
	DroppedItemValueWorker = nil
	local DroppedItemValueScreenGui = game:GetService("CoreGui"):FindFirstChild("DropsCoinCounter")
	if not DroppedItemValue then
		if DroppedItemValueScreenGui then DroppedItemValueScreenGui:Destroy() end
		return
	end
	local DroppedItemValueWorkspaceDrops = workspace:WaitForChild("Drops")
	if DroppedItemValueScreenGui then DroppedItemValueScreenGui:Destroy() end
	if Unloading then return end
	DroppedItemValueScreenGui = Instance.new("ScreenGui")
	DroppedItemValueScreenGui.Name = "DropsCoinCounter"
	DroppedItemValueScreenGui.ResetOnSpawn = false
	DroppedItemValueScreenGui.Parent = game:GetService("CoreGui")
	local DroppedItemValueCoinText = Instance.new("TextLabel")
	DroppedItemValueCoinText.Name = "CoinText"
	DroppedItemValueCoinText.AnchorPoint = Vector2.new(0.5, 0)
	DroppedItemValueCoinText.Position = UDim2.new(0.5, 0, 0.02, 0)
	DroppedItemValueCoinText.Size = UDim2.new(0, 250, 0, 40)
	DroppedItemValueCoinText.BackgroundTransparency = 1
	DroppedItemValueCoinText.Text = "Items: 0"
	DroppedItemValueCoinText.TextSize = 24
	DroppedItemValueCoinText.Font = Enum.Font.GothamBold
	DroppedItemValueCoinText.TextColor3 = Color3.fromRGB(255, 255, 255)
	DroppedItemValueCoinText.TextStrokeTransparency = 0.5
	DroppedItemValueCoinText.Parent = DroppedItemValueScreenGui
	local DroppedItemValueCountedDrops = {}
	DroppedItemValueWorker = task.spawn(function()
		while Toggles.DroppedItemValue.Value and not Unloading do
			for _, DroppedItemValueDrop in ipairs(DroppedItemValueWorkspaceDrops:GetChildren()) do
				if DroppedItemValueDrop:IsA("Model") and not DroppedItemValueCountedDrops[DroppedItemValueDrop] then
					DroppedItemValueDrop:SetAttribute("CoinsChecked", true)
					DroppedItemValueCountedDrops[DroppedItemValueDrop] = true
				end
			end
			for DroppedItemValueDrop in pairs(DroppedItemValueCountedDrops) do
				if not DroppedItemValueDrop.Parent or DroppedItemValueDrop.Parent ~= DroppedItemValueWorkspaceDrops then
					DroppedItemValueCountedDrops[DroppedItemValueDrop] = nil
				end
			end
			local DroppedItemValueTotalItems = 0
			for DroppedItemValueDrop in pairs(DroppedItemValueCountedDrops) do
				if DroppedItemValueDrop.Parent == DroppedItemValueWorkspaceDrops then
					DroppedItemValueTotalItems += 1
				end
			end
			DroppedItemValueCoinText.Text = "Items: " .. DroppedItemValueTotalItems
			task.wait(1)
		end
		if DroppedItemValueScreenGui and DroppedItemValueScreenGui.Parent then
			DroppedItemValueScreenGui:Destroy()
		end
	end)
end)

-- Halloween
Groupboxes.Halloween_Misc = Tabs.Halloween:AddLeftGroupbox("Exploits / Anti")
--[[
 Groupboxes.Halloween_Misc:AddButton({
	Text = "Candy Farm",
	Func = function() LoadRemote(BaseUrl .. "Games/Doors/verity%27s%20auto%20farm.txt") end,
	DoubleClick = false,
	Tooltip = "By Indexell."
}) 
--]]
Groupboxes.Halloween_Misc:AddToggle("SkipCutscenesHalloween", { Text = "Skip Cutscenes", Default = false, Tooltip = "Skip cutscenes." })
Groupboxes.Halloween_Misc:AddToggle("RemoveFogHalloween", {
    Text = "Remove Extra Fog",
    Default = false,
    Tooltip = "Removes The extra fog."
})
Groupboxes.Halloween_Misc:AddButton({
	Text = "Bring Dropped Candy",
	Func = function() BringDroppedItems() end,
	DoubleClick = false,
	Tooltip = "Brings all dropped Candy (use for the depot)."
})

Groupboxes.Halloween_Misc:AddToggle("EnableDroppedItemsIntervalHalloween", {
	Text = "Enable Interval",
	Default = false,
	Tooltip = "Automatically brings candy items at the selected interval."
})

Groupboxes.Halloween_Misc:AddSlider("DroppedItemsIntervalHalloween", {
	Text = "Interval",
	Default = 1,
	Min = 0,
	Max = 60,
	Rounding = 1,
	Compact = false,
	Tooltip = "How often dropped items are brought."
})

Toggles.EnableDroppedItemsIntervalHalloween:OnChanged(function(Value)
	local Enabled = Value == nil and Toggles.EnableDroppedItemsIntervalHalloween.Value or Value
	if Enabled then
		Functions.StartIntervalWorker("Halloween", Toggles.EnableDroppedItemsIntervalHalloween, Options.DroppedItemsIntervalHalloween, true)
	else
		Functions.InvalidateIntervalWorker("Halloween")
	end
end)

Toggles.SkipCutscenesHalloween:OnChanged(function(val)
	CancelOwnedWorker(SkipCutscenesHalloweenWorker)
	SkipCutscenesHalloweenWorker = nil
	if not val or Unloading then return end
	SkipCutscenesHalloweenWorker = task.spawn(function()
		local remote = Services.ReplicatedStorage.FloorReplicated.ClientRemote.SkipCutscene.Remote
		while Toggles.SkipCutscenesHalloween.Value and not Unloading do
			remote:FireServer(1, true)
			remote:FireServer(2, true)
			task.wait(0.5)
		end
	end)
end)
Toggles.RemoveFogHalloween:OnChanged(function(Value)
	CancelOwnedWorker(RemoveFogHalloweenWorker)
	RemoveFogHalloweenWorker = nil
    if Value and not Unloading then
        RemoveFogHalloweenWorker = task.spawn(function()
            while Toggles.RemoveFogHalloween.Value and not Unloading do
                for _, v in ipairs(workspace:GetDescendants()) do
                    if v.Name == "FogScout" or v.Name == "FogHolder" then
                        v:Destroy()
                    end
                end

                task.wait(0.5)
            end
        end)
    end
end)
-- hi

Groupboxes.Exploits_BypassRight = Tabs.Exploits:AddRightGroupbox("Bypass")
Groupboxes.Exploits_BypassRight:AddToggle("DisableAnticheat", {
	Text = "Anticheat Bypass", Default = false,
	Tooltip = "Completely disables the anticheat, after interacting with a ladder."
})
Groupboxes.Exploits_BypassRight:AddToggle("VelocityManipulationToggle", {
	Text = "Velocity Manipulation", Default = false,
	Tooltip = "Moves your character forward slowly, mitigating the game's anti-noclip."
})
Toggles.DisableAnticheat:OnChanged(function(Value)
	if Globals.AnticheatDisabled == true and not Value then
		RemotesFolder.ClimbLadder:FireServer()
		Globals.AnticheatDisabled = false
	end
end)
Toggles.VelocityManipulationToggle:AddKeyPicker("VelocityManipulationKeybind", {
	Text = "Velocity Manipulation", Default = "V",
	Mode = Library.IsMobile and "Toggle" or "Hold", SyncToggleState = true
})
Groupboxes.Exploits_BypassRight:AddDropdown("VelocityManipulationMode", {
	Values = {"Velocity", "Pivot"}, Text = "Manipulation Method",
	Default = 1,
})

Groupboxes.Exploits_BypassRight:AddDivider()
Groupboxes.Exploits_BypassRight:AddToggle("InfiniteItemsToggle", {
	Text = "Infinite Items", Default = false,
	Tooltip = "Allows certain items to be used without draining their uses.",
	Disabled = not Functions.CheckCompatability({"fireproximityprompt"}),
	DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Exploits_BypassRight:AddDropdown("InfiniteItemsList", {
	Text = "Item List",
	Values = { "Lockpicks", "Skeleton Key", "Shears", "Multitool" },
	Multi = true, AllowNull = true,
	Disabled = not Functions.CheckCompatability({"fireproximityprompt"}),
	DisabledTooltip = Globals.IncompatibleMessage
})

Groupboxes.Exploits_BypassRight:AddToggle("InfCrucifix", {
	Text = "Infinite Crucifix",
	Default = false,
	Tooltip = "Risky! You can die or lose the Crucifix. Recommended to have low ping and stable fps.",
	Risky = Floor ~= "Ballz",
})


local InfCrucifixDropTable = {
	RushMoving   = 54,
	AmbushMoving = 67,
	A60          = 70,
	GlitchRush   = 120,
	GlitchAmbush = 155,
	A120         = 75,

}



-- InfCrucifix
local infConn
Toggles.InfCrucifix:OnChanged(function(value)
	if infConn then infConn:Disconnect(); infConn = nil end
	if not value then return end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local lastDrop = 0
	local lastScan = 0

	infConn = RunService.RenderStepped:Connect(function()
		if not Toggles.InfCrucifix.Value then
			if infConn then infConn:Disconnect(); infConn = nil end
			return
		end
		local now = os.clock()
		if now - lastScan < 0.1 then return end
		lastScan = now
		local char = Services.Players.LocalPlayer.Character
		local collision = char and char:FindFirstChild("CollisionPart")
		if not (collision and collision:IsA("BasePart")) then return end
		rayParams.FilterDescendantsInstances = { char }

		for _, entity in ipairs(workspace:GetChildren()) do
			local maxDist = InfCrucifixDropTable[entity.Name]
			if not (maxDist and entity:IsA("Model") and entity.PrimaryPart) then continue end
			local origin = collision.Position
			local hit = workspace:Raycast(origin, entity.PrimaryPart.Position - origin, rayParams)
			if not (hit and hit.Instance:IsDescendantOf(entity)) then continue end
			if (origin - entity.PrimaryPart.Position).Magnitude >= maxDist then continue end
			local tool = char:FindFirstChildOfClass("Tool")
			if not (tool and tool.Name == "Crucifix") then continue end
			if now - lastDrop < 0.6 then break end
			lastDrop = now

			task.spawn(function()
				local remotes = Services.ReplicatedStorage:FindFirstChild("RemotesFolder")
				local drop = remotes and remotes:FindFirstChild("DropItem")
				if drop and drop:IsA("RemoteEvent") then drop:FireServer(tool) end
				task.wait(0.54)
				if Unloading then return end
				local drops = workspace:FindFirstChild("Drops")
				local item = drops and drops:FindFirstChild("Crucifix")
				local prompt = item and (item:FindFirstChild("ModulePrompt", true) or item:FindFirstChildWhichIsA("ProximityPrompt", true))
				if prompt and Functions.FirePrompt then Functions.FirePrompt(prompt) end
			end)
			break
		end
	end)
end)


Groupboxes.Exploits_BypassRight:AddDivider()
Groupboxes.Exploits_BypassRight:AddToggle("PositionSpoof", {
	Text = "Position Spoof", Default = false,
	Tooltip = "Makes your character appear underground on the server, protecting you from rush-like entities."
})
Groupboxes.Exploits_BypassRight:AddToggle("CrouchSpoof", {
	Text = "Crouch Spoof", Default = false, Tooltip = "Makes the game think you are always crouching."
})
Toggles.PositionSpoof:OnChanged(SetPositionSpoof)
Toggles.PositionSpoof:AddKeyPicker("PositionSpoof", {
	Text = "Position Spoof", Default = "B", Mode = "Toggle", SyncToggleState = true
})
Toggles.CrouchSpoof:OnChanged(function(Value)
	if RemotesFolder:FindFirstChild("Crouch") then
		RemotesFolder.Crouch:FireServer(Value and true or Functions.IsCrouching(), true)
	end
end)

Groupboxes.Exploits_Remove = Tabs.Exploits:AddRightGroupbox("Remove")
Groupboxes.Exploits_Remove:AddToggle("RemoveScreech", { Text = "Remove Screech",  Default = false, Tooltip = "Prevents 'Screech' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveHalt",    { Text = "Remove Halt",     Default = false, Tooltip = "Prevents 'Halt' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveA90",     { Text = "Remove A-90",     Default = false, Tooltip = "Prevents 'A-90' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveDread",   { Text = "Remove Dread",    Default = false, Tooltip = "Prevents 'Dread' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveSurge", { Text = "Remove Surge", Default = false, Tooltip = "Prevents 'Surge' from spawning."})
Groupboxes.Exploits_Remove:AddDivider()
Groupboxes.Exploits_Remove:AddToggle("NoScreechDamage", { Text = "No Screech Damage", Default = false, Tooltip = "Prevents 'Screech' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoHaltDamage",    { Text = "No Halt Damage",    Default = false, Tooltip = "Prevents 'Halt' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoA90Damage",     { Text = "No A-90 Damage",    Default = false, Tooltip = "Prevents 'A-90' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoSurgeDamage",   { Text = "No Surge Damage",   Default = false, Tooltip = "Prevents 'Surge' from hurting you." })

Toggles.NoScreechDamage:OnChanged(function(Value)
	if Value then
		FakeEvents.Screech.Parent = RemotesFolder
		FakeEvents.Screech_Real.Parent = nil
	else
		FakeEvents.Screech_Real.Parent = RemotesFolder
		FakeEvents.Screech.Parent = nil
	end
end)
Toggles.NoHaltDamage:OnChanged(function(Value)
	if Value then
		FakeEvents.Shade.Parent = RemotesFolder
		FakeEvents.Shade_Real.Parent = nil
	else
		FakeEvents.Shade_Real.Parent = RemotesFolder
		FakeEvents.Shade.Parent = nil
	end
end)
Toggles.NoA90Damage:OnChanged(function(Value)
	if FakeEvents.A90_Real and RemotesFolder:FindFirstChild("A90") then
		if Value then
			FakeEvents.A90.Parent = RemotesFolder
			FakeEvents.A90_Real.Parent = nil
		else
			FakeEvents.A90_Real.Parent = RemotesFolder
			FakeEvents.A90.Parent = nil
		end
	end
end)
Toggles.NoSurgeDamage:OnChanged(function(Value)
	if FakeEvents.Surge_Real and RemotesFolder:FindFirstChild("SurgeRemote") then
		if Value then
			FakeEvents.Surge.Parent = RemotesFolder
			FakeEvents.Surge_Real.Parent = nil
		else
			FakeEvents.Surge_Real.Parent = RemotesFolder
			FakeEvents.Surge.Parent = nil
		end
	end
end)

local Modules = {}

Toggles.RemoveScreech:OnChanged(function(Value)
	CancelOwnedWorker(RemoveScreechWorker)
	RemoveScreechWorker = nil
	if Value and not Unloading then
		RemoveScreechWorker = task.spawn(function()
			while Toggles.RemoveScreech.Value and not Unloading do
				local Camera = workspace:FindFirstChild("Camera")

				if Camera then
					local Screech = Camera:FindFirstChild("Screech")

					if Screech then
						Screech:Destroy()
					end
				end

				task.wait()
			end
		end)
	end
end)
Toggles.RemoveHalt:OnChanged(function(Value)
	if Modules.Shade then Modules.Shade.Name = Value and "Shade_Disabled" or "Shade" end
end)
Toggles.RemoveA90:OnChanged(function(Value)
	if Modules.A90 then
		Modules.A90.Name = Value and "A90_Disabled" or "A90"
	end
end)
Toggles.RemoveDread:OnChanged(function(Value)
	if Modules.Dread then
		Modules.Dread.Name = Value and "Dread_Disabled" or "Dread"
	end
end)
Toggles.RemoveSurge:OnChanged(function(Value)
	if Globals.SurgeFrame then
		Globals.SurgeFrame.Name = (Value and "SurgeVignette_Disabled" or "SurgeVignette")
	end
end)

Groupboxes.Exploits_Audio = Tabs.Exploits:AddLeftGroupbox("Audio")
Globals.JamMuffle = Services.SoundService:WaitForChild("Main"):FindFirstChild("Jamming") or Instance.new("EqualizerSoundEffect")

Groupboxes.Exploits_Audio:AddToggle("RemoveFootstepSounds",    { Text = "Remove Footstep Sounds",    Default = false, Tooltip = "Removes the sounds when walking." })
Groupboxes.Exploits_Audio:AddToggle("RemoveJamminMusic",       { Text = "Remove Jammin Music",       Default = false, Tooltip = "Removes the music and muffle effect from the 'Jammin' modifier." })
Groupboxes.Exploits_Audio:AddToggle("RemoveInteractingSounds", { Text = "Remove Interacting Sounds", Default = false, Tooltip = "Removes the sounds when interacting with proximity prompts." })

Toggles.RemoveJamminMusic:OnChanged(function(Value)
	local Jam = Globals.MainUI.Initiator.Main_Game.Health:FindFirstChild("Jam")
	if Jam then
		Jam.Volume = Value and 0 or 0.45
		Globals.JamMuffle.Enabled = LiveModifiers:FindFirstChild("Jammin") and not Value or false
	end
end)
Toggles.RemoveInteractingSounds:OnChanged(function(Value)
	local PS = Globals.MainUI.Initiator.Main_Game.PromptService
	PS.Triggered.Volume   = Value and 0 or 0.04
	PS.Holding.Volume     = Value and 0 or 0.1
	PS.Notification.Volume = Value and 0 or 0.03
	Globals.MainUI.Initiator.Main_Game.Reminder.Caption.Volume = Value and 0 or 0.1
end)

Groupboxes.Visuals_LeftTab = Tabs.Visuals:AddLeftTabbox("Camera / Effects")
Groupboxes.Visuals_Camera = Groupboxes.Visuals_LeftTab:AddTab("Camera")
Groupboxes.Visuals_Camera:AddToggle("AmbientToggle", { Text = "Ambient", Default = false, Tooltip = "Changes the lighting color to the specified value." })
Groupboxes.Visuals_Camera:AddSlider("FieldOfView", { Text = "Field of View", Min = 1, Max = 120, Default = 70, Rounding = 0 })
Groupboxes.Visuals_Camera:AddToggle("FOVToggle", {    Text = "Custom FOV",    Default = false,    Tooltip = "Only applies the Field of View slider when enabled." })
Toggles.FOVToggle:AddKeyPicker("FovToggle", {Text = "Custom Fov", Default = "O", Mode = "Toggle", SyncToggleState = true})
Groupboxes.Visuals_Camera:AddDivider()
Groupboxes.Visuals_Camera:AddToggle("RemoveCameraShake", {
	Text = "Remove Camera Shake", Default = false, Tooltip = "Prevents the camera from shaking.",
	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Visuals_Camera:AddToggle("RemoveCameraBobbing", {
	Text = "Remove Camera Bobbing", Default = false, Tooltip = "Prevents the camera from bobbing when moving.",
	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Visuals_Camera:AddToggle("RemoveCutscenes", { Text = "Remove Cutscenes", Default = false, Tooltip = "Removes all non-necessary cutscenes." })
Groupboxes.Visuals_Camera:AddToggle("RemoveCameraFog", { Text = "Remove Fog", Default = false, Tooltip = "Removes all fog effects from the camera." })
Groupboxes.Visuals_Camera:AddDivider()
Groupboxes.Visuals_Camera:AddToggle("ThirdPersonToggle", { Text = "Third Person", Default = false, Tooltip = "Zooms out your camera, allowing you to see your character from behind." })
Toggles.ThirdPersonToggle:AddKeyPicker("ThirdPersonKeybind", { Text = "Third Person", Default = "T", Mode = "Toggle", SyncToggleState = true })
Groupboxes.Visuals_Camera:AddSlider("ThirdPersonOffsetX", { Text = "X Offset", Min = -10, Max = 10, Default = 1.5, Rounding = 1, Compact = true })
Groupboxes.Visuals_Camera:AddSlider("ThirdPersonOffsetY", { Text = "Y Offset", Min = -10, Max = 10, Default = 1,   Rounding = 1, Compact = true })
Groupboxes.Visuals_Camera:AddSlider("ThirdPersonOffsetZ", { Text = "Z Offset", Min = -10, Max = 10, Default = 5,   Rounding = 1, Compact = true })
Groupboxes.Visuals_Camera:AddToggle("ThirdPersonWallCheck", { Text = "Wall Check", Default = false, Tooltip = "Prevents third person from going through walls." })
Groupboxes.Visuals_Camera:AddDivider()
Groupboxes.Visuals_Camera:AddToggle("ViewmodelOffsetToggle", {
	Text = "Viewmodel Offset", Default = false, Tooltip = "Changes the offset of your viewmodel while holding an item.",
	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Visuals_Camera:AddSlider("ViewmodelOffsetX", { Text = "X Offset", Min = -10, Max = 10, Default = 0, Rounding = 1, Compact = true, Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage })
Groupboxes.Visuals_Camera:AddSlider("ViewmodelOffsetY", { Text = "Y Offset", Min = -10, Max = 10, Default = 0, Rounding = 1, Compact = true, Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage })
Groupboxes.Visuals_Camera:AddSlider("ViewmodelOffsetZ", { Text = "Z Offset", Min = -10, Max = 10, Default = 0, Rounding = 1, Compact = true, Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage })

Toggles.AmbientToggle:AddColorPicker("AmbientColor", { Text = "Ambient", Default = Color3.fromRGB(255, 255, 255), Transparency = 0 })
Toggles.AmbientToggle:OnChanged(function(Value)
	if Value then return end
	local RoomSet = Services.Workspace:FindFirstChild("CurrentRooms")
	local CurrentRoom = RoomSet and RoomSet:FindFirstChild(tostring(LocalPlayer:GetAttribute("CurrentRoom")))
	local OldAmbient = CurrentRoom and CurrentRoom:GetAttribute("Ambient")
	if not OldAmbient then return end
	Services.TweenService:Create(Services.Lighting, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {
		Ambient = OldAmbient
	}):Play()
end)

local Main_Game
local ClientModules

Toggles.RemoveCameraBobbing:OnChanged(function(Value)
	if Main_Game then Main_Game.spring.Speed = Value and 9e9 or 8 end
end)
Toggles.RemoveCameraFog:OnChanged(function(Value)
	Services.Lighting.FogEnd = Value and 10000000 or Globals.OldFog
	for _, Object in Globals.FogInstances do
		Object.Density = Value and 0 or Object:GetAttribute("Density_Old")
	end
end)
Toggles.RemoveCutscenes:OnChanged(function(Value)
    local Cutscenes = Globals.MainUI.Initiator.Main_Game.RemoteListener.Cutscenes
    for _, Object in pairs(Cutscenes:GetChildren()) do
        if Object:IsA("ModuleScript") then
            local OriginalName = Object:GetAttribute("OriginalName")
            local CutsceneName = OriginalName or (table.find(CutsceneNames, Object.Name) and Object.Name)
            if Value and CutsceneName then
                Object:SetAttribute("OriginalName", CutsceneName)
                Object.Name = CutsceneName .. "_Disabled"
            elseif not Value and OriginalName then
                Object.Name = OriginalName
            end
        end
    end
    for _, Object in pairs(FloorReplicated:GetChildren()) do
        if Object:IsA("ModuleScript") then
            local OriginalName = Object:GetAttribute("OriginalName")
            local CutsceneName = OriginalName or (table.find(CutsceneNames, Object.Name) and Object.Name)
            if Value and CutsceneName then
                Object:SetAttribute("OriginalName", CutsceneName)
                Object.Name = CutsceneName .. "_Disabled"
            elseif not Value and OriginalName then
                Object.Name = OriginalName
            end
        end
    end
end)

Groupboxes.Visuals_Effects = Groupboxes.Visuals_LeftTab:AddTab("Effects")
Groupboxes.Visuals_Effects:AddToggle("TransparentHidingSpotsToggle", { Text = "Transparent Hiding Spots", Default = false, Tooltip = "Makes a hiding spot transparent when you enter it." })
Groupboxes.Visuals_Effects:AddSlider("TransparentHidingSpotsSlider", { Text = "Transparency", Min = 0, Max = 1, Default = 0.5, Rounding = 2, Compact = true })

local function ApplyHidingTransparency(Value, SliderValue)
	for _, Object in Objects.HidingSpots do
		local IsHiding = false
		for _, Child in Object:GetDescendants() do
			if Child.Name == "HiddenPlayer" and Child.Value == Character then
				IsHiding = true
				break
			end
		end
		for _, Part in Object:GetDescendants() do
			if Part:IsA("BasePart") and Part:GetAttribute("Transparency_Old") then
				Services.TweenService:Create(Part, TweenInfo.new(0.25, Enum.EasingStyle.Linear), {
					Transparency = (Value and IsHiding) and SliderValue or Part:GetAttribute("Transparency_Old")
				}):Play()
			end
		end
	end
end

Toggles.TransparentHidingSpotsToggle:OnChanged(function(Value)
	ApplyHidingTransparency(Value, Options.TransparentHidingSpotsSlider.Value)
end)
Options.TransparentHidingSpotsSlider:OnChanged(function(Value)
	ApplyHidingTransparency(Toggles.TransparentHidingSpotsToggle.Value, Value)
end)

Groupboxes.Visuals_Effects:AddDivider()
Groupboxes.Visuals_Effects:AddToggle("DisableGlitchJumpscare",   { Text = "Disable Glitch Jumpscare",   Default = false, Tooltip = "Disables the jumpscare from 'Glitch'" })
Groupboxes.Visuals_Effects:AddToggle("DisableTimothyJumpscare",  { Text = "Disable Timothy Jumpscare",  Default = false, Tooltip = "Disables the jumpscare from 'Timothy'" })
Groupboxes.Visuals_Effects:AddToggle("DisableVoidJumpscare",     { Text = "Disable Void Jumpscare",     Default = false, Tooltip = "Disables the jumpscare from 'Void'" })
Groupboxes.Visuals_Effects:AddDivider()
Groupboxes.Visuals_Effects:AddToggle("DisableHideVignette",      { Text = "Disable Hide Vignette",      Default = false, Tooltip = "Disables the hiding screen effect." })
Groupboxes.Visuals_Effects:AddToggle("DisableFiredampEffect",    { Text = "Disable Firedamp Effect",    Default = false, Tooltip = "Disables the firedamp screen effect." })
Groupboxes.Visuals_Effects:AddToggle("DisableEntityJumpscares",  { Text = "Disable Entity Jumpscares",  Default = false, Tooltip = "Disables jumpscares from entities like Rush and Ambush." })

Toggles.DisableGlitchJumpscare:OnChanged(function(Value)
	if Modules.Glitch then Modules.Glitch.Name = Value and "Glitch_Disabled" or "Glitch" end
end)
Toggles.DisableTimothyJumpscare:OnChanged(function(Value)
	if Modules.SpiderJumpscare then Modules.SpiderJumpscare.Name = Value and "SpiderJumpscare_Disabled" or "SpiderJumpscare" end
end)
Toggles.DisableVoidJumpscare:OnChanged(function(Value)
	if Modules.Void then Modules.Void.Name = Value and "Void_Disabled" or "Void" end
end)
Toggles.DisableHideVignette:OnChanged(function(Value)
	local Vignette = Globals.MainUI:FindFirstChild("HideVignette") or Globals.MainUI.MainFrame:FindFirstChild("HideVignette")
	if Vignette then Vignette.Image = Value and "Disabled" or "rbxassetid://6100076320" end
end)
Toggles.DisableFiredampEffect:OnChanged(function(Value)
	for _, Object in CurrentRooms:GetChildren() do
		if Value then
			Object:SetAttribute("Firedamp", false)
			for _, FiredampObj in Camera:GetChildren() do
				if FiredampObj.Name == "LiveFiredamp" then FiredampObj:Destroy() end
			end
		else
			Object:SetAttribute("Firedamp", Object:GetAttribute("Firedamp_Old"))
		end
	end
	local Old = LocalPlayer:GetAttribute("CurrentRoom")
	LocalPlayer:SetAttribute("CurrentRoom", 0)
	task.wait()
	LocalPlayer:SetAttribute("CurrentRoom", Old)
end)
Toggles.DisableEntityJumpscares:OnChanged(function(Value)
	local Jumpscares = Globals.MainUI.Initiator.Main_Game.RemoteListener:FindFirstChild("Jumpscares")
		or Globals.MainUI.Initiator.Main_Game.RemoteListener:FindFirstChild("Jumpscares_Disabled")
	if Jumpscares then
		Jumpscares.Name = Value and "Jumpscares_Disabled" or "Jumpscares"
		for _, Object in Objects.JumpscareModules do
			Object.Name = Value and (Object:GetAttribute("OriginalName") .. "_Disabled") or Object:GetAttribute("OriginalName")
		end
	end
end)

Groupboxes.Visuals_RightTab     = Tabs.Visuals:AddRightTabbox("Entities / Settings / Entity Nodes")
Groupboxes.Visuals_Entities     = Groupboxes.Visuals_RightTab:AddTab("Entities")
Groupboxes.Visuals_EntitySettings = Groupboxes.Visuals_RightTab:AddTab("Settings")

Groupboxes.Visuals_Entities:AddDropdown("EntityList", {
	Text = "Entity List",
	Values = { "Rush","Bash","Scribbles","Teller","DronesStampede","Creak","Noise","Noise_TV","Balls","Portrait","CreakHalloween","Weaveling","Ambush","Eyes","Halt","Blitz","Lookman","Gloombat Swarm","A-60","A-120","Sally","Jeff the Killer","Groundskeeper","Monument","AR0xMBUSH","RNIUSHCG==" },
	Multi = true, AllowNull = true
})
Groupboxes.Visuals_Entities:AddToggle("NotifyEntities",    { Text = "Notify Entities",    Default = false, Tooltip = "Sends a notification when an entity spawns." })
Groupboxes.Visuals_Entities:AddDivider()
Groupboxes.Visuals_Entities:AddToggle("ShowEntityPath", {
    Text = "Show Entity Path",
    Default = false,
    Tooltip = "Shows the path of entitys."
})


Groupboxes.Visuals_Entities:AddSlider("ShowEntityPathNodeTransparency", {
    Text = "Node Transparency",
    Default = 0,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Compact = false,
    Tooltip = "Transparency of the path nodes when shown"
})

Groupboxes.Visuals_Entities:AddSlider("ShowEntityPathLineTransparency", {
    Text = "Line Transparency",
    Default = 0.15,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Compact = false,
    Tooltip = "Transparency of the path lines"
})

Groupboxes.Visuals_Entities:AddSlider("ShowEntityPathLineThickness", {
    Text = "Line Thickness",
    Default = 0.3,
    Min = 0.08,
    Max = 1.2,
    Rounding = 2
})

do
local ShowEntityPathLines = {}

local function ShowEntityPathClearAllLines()
    for _, ShowEntityPathRoomLines in pairs(ShowEntityPathLines) do
        for _, ShowEntityPathLine in ipairs(ShowEntityPathRoomLines) do
            if ShowEntityPathLine and ShowEntityPathLine.Parent then
                ShowEntityPathLine:Destroy()
            end
        end
    end
    table.clear(ShowEntityPathLines)
end

local function ShowEntityPathCreateLine(ShowEntityPathPoint1, ShowEntityPathPoint2, ShowEntityPathTransparency, ShowEntityPathThickness, ShowEntityPathParent)
    local ShowEntityPathDistance = (ShowEntityPathPoint1 - ShowEntityPathPoint2).Magnitude
    if ShowEntityPathDistance < 0.05 then
        return nil
    end

    local ShowEntityPathLinePart = Instance.new("Part")
    ShowEntityPathLinePart.Name = "PathLine"
    ShowEntityPathLinePart.Anchored = true
    ShowEntityPathLinePart.CanCollide = false
    ShowEntityPathLinePart.CanQuery = false
    ShowEntityPathLinePart.CanTouch = false
    ShowEntityPathLinePart.CastShadow = false
    ShowEntityPathLinePart.Material = Enum.Material.ForceField
    ShowEntityPathLinePart.Color = Color3.fromRGB(0, 255, 210)
    ShowEntityPathLinePart.Transparency = ShowEntityPathTransparency
    ShowEntityPathLinePart.Size = Vector3.new(ShowEntityPathThickness, ShowEntityPathThickness, ShowEntityPathDistance)
    ShowEntityPathLinePart.CFrame = CFrame.lookAt(ShowEntityPathPoint1, ShowEntityPathPoint2) * CFrame.new(0, 0, -ShowEntityPathDistance / 2)
    ShowEntityPathLinePart.Parent = ShowEntityPathParent
    return ShowEntityPathLinePart
end

local function ShowEntityPathGetSortedNodes(ShowEntityPathNodes)
    local ShowEntityPathSortedNodes = {}
    for _, ShowEntityPathNode in ipairs(ShowEntityPathNodes:GetChildren()) do
        if ShowEntityPathNode:IsA("BasePart") then
            local ShowEntityPathNodeNumber = tonumber(ShowEntityPathNode.Name)
            if ShowEntityPathNodeNumber then
                table.insert(ShowEntityPathSortedNodes, {
                    Part = ShowEntityPathNode,
                    Number = ShowEntityPathNodeNumber
                })
            end
        end
    end
    table.sort(ShowEntityPathSortedNodes, function(a, b)
        return a.Number < b.Number
    end)
    return ShowEntityPathSortedNodes
end

local function ShowEntityPathSetNodeTransparency(ShowEntityPathTransparency)
    for _, ShowEntityPathRoom in ipairs(workspace.CurrentRooms:GetChildren()) do
        local ShowEntityPathNodes = ShowEntityPathRoom:FindFirstChild("PathfindNodes")
        if ShowEntityPathNodes then
            for _, ShowEntityPathNode in ipairs(ShowEntityPathNodes:GetChildren()) do
                if ShowEntityPathNode:IsA("BasePart") then
                    ShowEntityPathNode.Transparency = ShowEntityPathTransparency
                end
            end
        end
    end
end

local function ShowEntityPathSetLineTransparency(ShowEntityPathTransparency)
    for _, ShowEntityPathRoomLines in pairs(ShowEntityPathLines) do
        for _, ShowEntityPathLine in ipairs(ShowEntityPathRoomLines) do
            if ShowEntityPathLine and ShowEntityPathLine.Parent then
                ShowEntityPathLine.Transparency = ShowEntityPathTransparency
            end
        end
    end
end

local function ShowEntityPathUpdateAll()
    local ShowEntityPathShow = Toggles.ShowEntityPath.Value
    local ShowEntityPathNodeTransparency = ShowEntityPathShow and Options.ShowEntityPathNodeTransparency.Value or 1
    local ShowEntityPathLineTransparency = Options.ShowEntityPathLineTransparency.Value
    local ShowEntityPathLineThickness = Options.ShowEntityPathLineThickness.Value

    ShowEntityPathClearAllLines()

    if not ShowEntityPathShow then
        ShowEntityPathSetNodeTransparency(1)
        return
    end

    ShowEntityPathSetNodeTransparency(ShowEntityPathNodeTransparency)

    local ShowEntityPathValidRooms = {}
    for _, ShowEntityPathRoom in ipairs(workspace.CurrentRooms:GetChildren()) do
        if ShowEntityPathRoom:FindFirstChild("PathfindNodes") then
            table.insert(ShowEntityPathValidRooms, ShowEntityPathRoom)
        end
    end

    table.sort(ShowEntityPathValidRooms, function(a, b)
        return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
    end)

    for _, ShowEntityPathRoom in ipairs(ShowEntityPathValidRooms) do
        local ShowEntityPathNodes = ShowEntityPathRoom.PathfindNodes
        local ShowEntityPathSortedNodes = ShowEntityPathGetSortedNodes(ShowEntityPathNodes)

        if #ShowEntityPathSortedNodes > 0 then
            local ShowEntityPathRoomLines = {}

            for i = 1, #ShowEntityPathSortedNodes - 1 do
                local ShowEntityPathFrom = ShowEntityPathSortedNodes[i].Part
                local ShowEntityPathTo = ShowEntityPathSortedNodes[i + 1].Part

                local ShowEntityPathLine = ShowEntityPathCreateLine(
                    ShowEntityPathFrom.Position,
                    ShowEntityPathTo.Position,
                    ShowEntityPathLineTransparency,
                    ShowEntityPathLineThickness,
                    ShowEntityPathRoom
                )
                if ShowEntityPathLine then
                    table.insert(ShowEntityPathRoomLines, ShowEntityPathLine)
                end
            end

            if #ShowEntityPathRoomLines > 0 then
                ShowEntityPathLines[ShowEntityPathRoom] = ShowEntityPathRoomLines
            end
        end
    end
end

Toggles.ShowEntityPath:OnChanged(function()
    if ShowEntityPathChildAddedConnection then
        ShowEntityPathChildAddedConnection:Disconnect()
        ShowEntityPathChildAddedConnection = nil
    end

    ShowEntityPathUpdateAll()

    if Toggles.ShowEntityPath.Value then
        ShowEntityPathChildAddedConnection = workspace.CurrentRooms.ChildAdded:Connect(function(ShowEntityPathRoom)
            if ShowEntityPathRoom:WaitForChild("PathfindNodes", 5) then
                task.wait(0.1)
                ShowEntityPathUpdateAll()
            end
        end)
    end
end)

Options.ShowEntityPathNodeTransparency:OnChanged(function()
    if Toggles.ShowEntityPath.Value then
        ShowEntityPathSetNodeTransparency(Options.ShowEntityPathNodeTransparency.Value)
    end
end)

Options.ShowEntityPathLineTransparency:OnChanged(function()
    if Toggles.ShowEntityPath.Value then
        ShowEntityPathSetLineTransparency(Options.ShowEntityPathLineTransparency.Value)
    end
end)

Options.ShowEntityPathLineThickness:OnChanged(function()
    if Toggles.ShowEntityPath.Value then
        ShowEntityPathUpdateAll()
    end
end)
end

Groupboxes.Visuals_Entities:AddDivider()

do
local ItemsToNotify = {}
for Index, Name in pairs(ItemNames) do
	if not table.find(ItemsToNotify, Name) then
		table.insert(ItemsToNotify, Name)
	end
end
table.sort(ItemsToNotify)

Groupboxes.Visuals_Entities:AddDropdown("NotifyItemList", {
	Text = "Item List",
	Values = ItemsToNotify,
	Multi = true, AllowNull = true
})
end
Groupboxes.Visuals_Entities:AddToggle("NotifyItemsToggle",    { Text = "Notify Items",    Default = false, Tooltip = "Sends a notification when an item spawns." })
Groupboxes.Visuals_Entities:AddToggle("NotifyItemsShowDistance",    { Text = "Show Distance",    Default = false, Tooltip = "Shows how far away the item is in the notification." })
Groupboxes.Visuals_Entities:AddDivider()
Groupboxes.Visuals_Entities:AddToggle("NotifyLibraryCode", { Text = "Notify Library Code", Default = false, Tooltip = "Automatically solves the code for the library padlock." })
Groupboxes.Visuals_Entities:AddToggle("NotifyOxygen",      { Text = "Notify Oxygen Level", Default = false, Tooltip = "Shows how much oxygen you have remaining." })
Groupboxes.Visuals_Entities:AddToggle("NotifyHasteTime",   { Text = "Notify Haste Time",   Default = false, Tooltip = "Shows how much time you have remaining before 'Haste' spawns." })

Globals.LibraryCodeFound = false
Toggles.NotifyLibraryCode:OnChanged(function(Value)
	if Value then
		local Code = Functions.GetLibraryCode()
		if Code and not Code:find("_") and not Globals.LibraryCodeFound and CurrentRooms:FindFirstChild("50") then
			local Lock = Services.Workspace:FindFirstChild("Padlock", true)
			Functions.Notify({ Title = "Padlock code found!", Body = "The code is: '" .. Code .. "'", Time = Toggles.NotifyKeepNotifications.Value and Lock or 15 })
			Globals.LibraryCodeFound = true
		end
	end
end)

Groupboxes.Visuals_EntitySettings:AddToggle("EntityChatToggle", { Text = "Notify Chat", Default = false, Tooltip = "Sends a message in the chat when an entity spawns." })
Groupboxes.Visuals_EntitySettings:AddInput("EntityChatMessage", { Text = "Message", Default = "spawned!", Numeric = false, Placeholder = "Message" })
Groupboxes.Visuals_EntitySettings:AddDivider()
Groupboxes.Visuals_EntitySettings:AddDropdown("NotifyStyle", { Text = "Notify Style", Values = { "Abysall", "Doors", "STX", "Library" }, Default = 1 })
Groupboxes.Visuals_EntitySettings:AddSlider("NotifySoundVolume", { Text = "Sound Volume", Min = 0, Max = 10, Default = 3, Rounding = 1 })
Groupboxes.Visuals_EntitySettings:AddToggle("NotifyPlaySound", { Text = "Play Sound", Default = true, Tooltip = "Makes notifications play an alert sound." })
Groupboxes.Visuals_EntitySettings:AddToggle("NotifyKeepNotifications", { Text = "Keep Notifications", Default = false, Tooltip = "Certain notifications will stay on screen until they are no longer needed." })
Groupboxes.Visuals_EntitySettings:AddButton({ Text = "Test Notification", DoubleClick = false, Tooltip = "Sends a test notifcation, so you can see how your settings look.", Func = function()
	Functions.Notify({Title = "This is a test."})
end})

Groupboxes.Visuals_ESP          = Tabs.Visuals:AddRightTabbox("ESP/Settings")
Groupboxes.Visuals_ESP_Toggles  = Groupboxes.Visuals_ESP:AddTab("ESP")
Groupboxes.Visuals_ESP_Settings = Groupboxes.Visuals_ESP:AddTab("Settings")

local function MakeESPToggle(ToggleKey, ColorKey, Text, Tooltip, ObjectsTable, LabelFunc, RoomBased)
	Groupboxes.Visuals_ESP_Toggles:AddToggle(ToggleKey, { Text = Text, Default = false, Tooltip = Tooltip })
	Toggles[ToggleKey]:AddColorPicker(ColorKey, { Text = Text, Default = Options[ColorKey] and Options[ColorKey].Value or Color3.new(1,1,1), Transparency = 0 })
	Toggles[ToggleKey]:OnChanged(function(Value)
		for _, Object in ObjectsTable do
			if Value then
				local Label, UseRoom = LabelFunc(Object)
				if Label then
					Functions.AddESP({ Object = Object, Text = Label, Color = Options[ColorKey].Value }, UseRoom ~= nil and UseRoom or RoomBased)
				end
			else
				Functions.RemoveESP(Object)
			end
		end
	end)
	Options[ColorKey]:OnChanged(function(Value)
		for _, Object in ObjectsTable do
			UpdateESPColor(Object, Value)
		end
	end)
end

Groupboxes.Visuals_ESP_Toggles:AddToggle("ObjectiveESPToggle", { Text = "Objectives", Default = false, Tooltip = "Highlights all objects required to progress." })
Toggles.ObjectiveESPToggle:AddColorPicker("ObjectiveESPColor", { Text = "Objectives", Default = Color3.fromRGB(0, 255, 0), Transparency = 0 })

local ObjectiveLabels = {
	["DepotHalloween"] 		   = "Candy Magic",
	["StairwellLockpickDoor"]  = "Garage Door",
	["Mirror"]				   = "Mirror",
	["ShoppingCart"]		   = "Shopping Cart",
	["StairwellFireAlarm"]     = "Fire Alarm",
	["StairwellScrapper"]	   = "Scrapper",
	["ArchivesPackageDeposit"] = "BoxDeposit",
	["Cellar"] 				   = "Cellar",
	["ArchivesFihTank"]        = "Fih Tank",
	["KeyObtain"]              = "Door Key",
	["ElectricalKeyObtain"]    = "Electrical Key",
	["MinesGenerator"]         = "Generator",
	["FuseObtain"]             = "Generator Fuse",
	["LiveHintBook"]           = "Hint Book",
	["LiveBreakerPolePickup"]  = "Fuse Breaker",
	["LibraryHintPaper"]       = "Hint Paper",
	["PickupItem"]             = "Hint Paper",
	["CringlePresent"]         = "Present",
	["LeverForGate"]           = "Gate Lever",
	["MinesGateButton"]        = "Gate Button",
	["GardenGateButton"]       = "Gate Button",
}

Toggles.ObjectiveESPToggle:OnChanged(function(Value)
	for _, Object in Objects.Objectives do
		local Target = Object
		if Object.Name == "WaterPump" then
			Target = Object:FindFirstChild("Wheel")
		elseif Object.Name == "VineGuillotine" then
			Target = Object:FindFirstChild("Lever")
		end
		if Value then
			local Label = ObjectiveLabels[Object.Name]
			if Object.Name == "TimerLever" then
				Label = "Time Lever [+" .. Object:GetAttribute("AddTime") .. "s]"
			elseif Object.Name == "MinesAnchor" then
				Label = "Anchor [" .. Object:WaitForChild("Sign").TextLabel.Text .. "]"
			elseif Object.Name == "WaterPump" then
				Functions.AddESP({ Object = Object.Wheel, Text = "Water Pump", Color = Options.ObjectiveESPColor.Value }, true)
			elseif Object.Name == "VineGuillotine" then
				Functions.AddESP({ Object = Object.Lever, Text = "Vine Lever", Color = Options.ObjectiveESPColor.Value }, true)
			end
			if Label then
				Functions.AddESP({ Object = Object, Text = Label, Color = Options.ObjectiveESPColor.Value }, true)
			end
		elseif Target then
			Functions.RemoveESP(Target)
		end
	end
end)
Options.ObjectiveESPColor:OnChanged(function(Value)
  for _, Object in Objects.Objectives do
    local Target = Object
    if Object.Name == "WaterPump" then
      Target = Object:FindFirstChild("Wheel")
    elseif Object.Name == "VineGuillotine" then
      Target = Object:FindFirstChild("Lever")
    end
    if Target then UpdateESPColor(Target, Value) end
  end
end)

Groupboxes.Visuals_ESP_Toggles:AddToggle("DoorESPToggle",       { Text = "Doors",        Default = false, Tooltip = "Highlights the next door." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("HidingSpotESPToggle", { Text = "Hiding Spots", Default = false, Tooltip = "Highlights places where you can hide from entities" })
Groupboxes.Visuals_ESP_Toggles:AddToggle("PlayerESPToggle",     { Text = "Players",      Default = false, Tooltip = "Highlights other players." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("ChestESPToggle",      { Text = "Chests",       Default = false, Tooltip = "Highlights objects that can contain loot." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("ItemESPToggle",       { Text = "Items",        Default = false, Tooltip = "Highlights all collectable items/consumables." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("CurrencyESPToggle",   { Text = "Currency",     Default = false, Tooltip = "Highlights all currency that spawns." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("LadderESPToggle",     { Text = "Ladders",      Default = false, Tooltip = "Highlights ladders that can be used to disable the anticheat." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("MiscESPToggle",       { Text = "Misc",         Default = false, Tooltip = "Highlights miscellaneous objects that can be used to disable the anticheat." })
Groupboxes.Visuals_ESP_Toggles:AddDivider()
Groupboxes.Visuals_ESP_Toggles:AddDropdown("EntityESPOptions",     { 
	Text = "Entity List",
	Values = { "Rush","Bash","Scribbles","Teller","DronesStampede","Creak","Noise","Noise_TV","Balls","Portrait","CreakHalloween","Weaveling","Ambush","Eyes","Dupe","Figure","Blitz","Lookman","Snare","Giggle","Gloombat Eggs","Grumble","A-60","A-120","Sally","Jeff the Killer","Groundskeeper","Mandrake Hole","Monument","Bramble","AR0xMBUSH","RNIUSHCG==" },
	Multi = true,
	AllowNull = true
})
Groupboxes.Visuals_ESP_Toggles:AddToggle("EntityESPToggle",     { Text = "Entities",      Default = false, Tooltip = "Highlights all entities that spawn." })

Toggles.DoorESPToggle:AddColorPicker("DoorESPColor",           { Text = "Doors",        Default = Color3.fromRGB(0, 200, 255),  Transparency = 0 })
Toggles.HidingSpotESPToggle:AddColorPicker("HidingSpotESPColor", { Text = "Hiding Spots", Default = Color3.fromRGB(255, 170, 0),  Transparency = 0 })
Toggles.PlayerESPToggle:AddColorPicker("PlayerESPColor",       { Text = "Players",      Default = Color3.fromRGB(255, 255, 255), Transparency = 0 })
Toggles.ChestESPToggle:AddColorPicker("ChestESPColor",         { Text = "Chests",       Default = Color3.fromRGB(255, 255, 0),   Transparency = 0 })
Toggles.ItemESPToggle:AddColorPicker("ItemESPColor",           { Text = "Items",        Default = Color3.fromRGB(170, 0, 255),   Transparency = 0 })
Toggles.CurrencyESPToggle:AddColorPicker("CurrencyESPColor",   { Text = "Currency",     Default = Color3.fromRGB(255, 255, 0),   Transparency = 0 })
Toggles.LadderESPToggle:AddColorPicker("LadderESPColor",       { Text = "Ladders",      Default = Color3.fromRGB(3, 67, 71), Transparency = 0 })
Toggles.MiscESPToggle:AddColorPicker("MiscESPColor",           { Text = "Misc",         Default = Color3.fromRGB(255, 255, 255), Transparency = 0 })
Toggles.EntityESPToggle:AddColorPicker("EntityESPColor",       { Text = "Entities",     Default = Color3.fromRGB(255, 0, 0),     Transparency = 0 })

local HidingSpotLabels = {
	Wardrobe = "Closet", ["Backdoor_Wardrobe"] = "Closet", Toolshed = "Closet",
	RetroWardrobe = "Closet", ["Wardrobe-FOOLS26"] = "Closet",
	Locker_Large = "Locker", Rooms_Locker = "Hiding_Spot", Rooms_Locker_Fridge = "Locker",
	Bed = "Bed", Double_Bed = "Double Bed", CircularVent = "Vent", Dumpster = "Dumpster"
}
local ChestLabels = {
	ChestBox = true, ChestBoxLocked = true, Toolbox = true, Toolbox_Locked = true,
	Chest_Vine = "Vine Chest", Toolshed_Small = "Toolshed", Locker_Small_Locked = "Locked Item Locker", MouseHole = "Mouse"
}
local EntityESPLabels = {
	JeffTheKiller = "Jeff the Killer", GiggleCeiling = "Giggle",
	Snare = "Snare", GrumbleRig = "Grumble",
	Drakobloxxer = "Drakobloxxer", Hole = "Mandrake Hole", Groundskeeper = "Groundskeeper",
	LiveEntityBramble = "Bramble", Figure = "Figure", FigureRig = "Figure", FigureRagdoll = "Figure",
	FakeDoor = "Dupe", DoorFake = "Dupe"
}

local NodeEntities = {
	Rush = true, Bash = true, Scribbles = true, DronesStampede = true, Ambush = true, Eyes = true, Blitz = true, Lookman = true, ["A-60"] = true, ["A-120"] = true, Sally = true, ["Jeff The Killer"] = true, Monument = true, ["AR0xMBUSH"] = true, ["RNIUSHCG=="] = true
}

Toggles.DoorESPToggle:OnChanged(function(Value)
	SyncDoorEspList(Objects.Doors, Value, Floor, Options.DoorESPColor.Value, Functions.AddESP, Functions.RemoveESP)
end)
Options.DoorESPColor:OnChanged(function(Value)
	for _, Object in Objects.Doors do UpdateESPColor(Object, Value) end
end)

Toggles.HidingSpotESPToggle:OnChanged(function(Value)
	for _, Object in Objects.HidingSpots do
		local Label = HidingSpotLabels[Object.Name]
		if Value and Label then Functions.AddESP({ Object = Object, Text = Label, Color = Options.HidingSpotESPColor.Value }, true)
		elseif not Value then Functions.RemoveESP(Object) end
	end
end)
Options.HidingSpotESPColor:OnChanged(function(Value)
	for _, Object in Objects.HidingSpots do UpdateESPColor(Object, Value) end
end)

Toggles.PlayerESPToggle:OnChanged(function(Value)
	task.wait()
	for _, Player in Services.Players:GetPlayers() do
		if Player.Character and Player ~= LocalPlayer then
			if Value and Player:GetAttribute("Alive") == true then
				Functions.AddESP({ Object = Player.Character, Text = Player.Name, Color = Options.PlayerESPColor.Value })
			else
				Functions.RemoveESP(Player.Character)
			end
		end
	end
end)
Options.PlayerESPColor:OnChanged(function(Value)
	for _, Player in Services.Players:GetPlayers() do
		if Player.Character and Player ~= LocalPlayer then
			UpdateESPColor(Player.Character, Value)
		end
	end
end)

Toggles.ChestESPToggle:OnChanged(function(Value)
	for _, Object in Objects.Chests do
		if Value then
			local Label
			if Object.Name == "ChestBox" or Object.Name == "ChestBoxLocked" then
				Label = Object:GetAttribute("Locked") and "Locked Chest" or "Chest"
			elseif Object.Name == "Toolbox" or Object.Name == "Toolbox_Locked" then
				Label = Object:GetAttribute("Locked") and "Locked Toolbox" or "Toolbox"
			elseif ChestLabels[Object.Name] and ChestLabels[Object.Name] ~= true then
				Label = ChestLabels[Object.Name]
			end
			if Label then Functions.AddESP({ Object = Object, Text = Label, Color = Options.ChestESPColor.Value }, true) end
		else
			Functions.RemoveESP(Object)
		end
	end
end)

Options.ChestESPColor:OnChanged(function(Value)
	for _, Object in Objects.Chests do UpdateESPColor(Object, Value) end
end)

Toggles.ItemESPToggle:OnChanged(function(Value)
	for _, Object in Objects.Items do
		if Value then
			local Label = ItemNames[Object.Name] or (Object.Name == "Green_Herb" and "Green Herb")
			if Label then
				Functions.AddESP({ Object = Object, Text = Label, Color = Options.ItemESPColor.Value }, Object:GetAttribute("ParentRoom") ~= nil)
			end
		else
			Functions.RemoveESP(Object)
		end
	end
end)
Options.ItemESPColor:OnChanged(function(Value)
	for _, Object in Objects.Items do UpdateESPColor(Object, Value) end
end)

Toggles.CurrencyESPToggle:OnChanged(function(Value)
	for _, Object in Objects.Currency do
		if Value then
			local Label
			if Object.Name == "GoldPile" and Object:GetAttribute("GoldValue") then
				Label = "Gold Pile [" .. Object:GetAttribute("GoldValue") .. "]"
			elseif Object.Name == "StardustPickup" then
				Label = "Stardust Pile"
			end
			if Label then Functions.AddESP({ Object = Object, Text = Label, Color = Options.CurrencyESPColor.Value }, true) end
		else
			Functions.RemoveESP(Object)
		end
	end
end)
Options.CurrencyESPColor:OnChanged(function(Value)
	for _, Object in Objects.Currency do UpdateESPColor(Object, Value) end
end)

Toggles.EntityESPToggle:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Value then
			local Label = EntityESPLabels[Object.Name]
			if not Label and Entities[Object.Name] then Label = Entities[Object.Name].Alias end
			if Label and Options.EntityESPOptions.Value[Label] then
				Functions.AddESP({ Object = Object, Text = Label, Color = Options.EntityESPColor.Value }, NodeEntities[Label] ~= true)
			else
				Functions.RemoveESP(Object)
			end
		else
			Functions.RemoveESP(Object)
		end
	end
end)

Options.EntityESPOptions:OnChanged(function(Value)
	for _, Object in Objects.Entities do
		if Toggles.EntityESPToggle.Value then
			local Label = EntityESPLabels[Object.Name]
			if not Label and Entities[Object.Name] then Label = Entities[Object.Name].Alias end
			if Label and Options.EntityESPOptions.Value[Label] then
				Functions.AddESP({ Object = Object, Text = Label, Color = Options.EntityESPColor.Value }, NodeEntities[Label] ~= true)
			else
				Functions.RemoveESP(Object)
			end
		else
			Functions.RemoveESP(Object)
		end
	end
end)

Options.EntityESPColor:OnChanged(function(Value)
	for _, Object in Objects.Entities do UpdateESPColor(Object, Value) end
end)

Toggles.LadderESPToggle:OnChanged(function(Value)
	for _, Object in Objects.Ladders do
		if Value then Functions.AddESP({ Object = Object, Text = "Ladder", Color = Options.LadderESPColor.Value }, true)
		else Functions.RemoveESP(Object) end
	end
end)
Options.LadderESPColor:OnChanged(function(Value)
	for _, Object in Objects.Ladders do UpdateESPColor(Object, Value) end
end)

Toggles.MiscESPToggle:OnChanged(function(Value)
	for _, Object in Objects.Misc do
		if Value then
			local Label = Object.Name
			if Object.Name == "StairwellLockpickDoor" then
				Label = "Garage Door"
			elseif Object.Name == "StairwellFireAlarm" then
				Label = "Fire Alarm"
			elseif Object.Name == "ShoppingCart" then
				Label = "Shopping Cart"
			elseif Object.Name == "ArchivesFihTank" or Object.Name == "ArchivesFishTank" then
				Label = "Fish Tank"
			end
			Functions.AddESP({ Object = Object, Text = Label, Color = Options.MiscESPColor.Value }, true)
		else
			Functions.RemoveESP(Object)
		end
	end
end)
Options.MiscESPColor:OnChanged(function(Value)
	for _, Object in Objects.Misc do UpdateESPColor(Object, Value) end
end)

Groupboxes.Visuals_ESP_Settings:AddToggle("ESPRainbow",     { Text = "Rainbow Effect", Default = false, Tooltip = "Makes the esp objects change colour like a rainbow." })
Groupboxes.Visuals_ESP_Settings:AddToggle("ESPShowDistance",{ Text = "Show Distance",  Default = true,  Tooltip = "Shows how far away your character is from the object." })
Groupboxes.Visuals_ESP_Settings:AddDivider()
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPFillTransparency",        { Text = "Fill Transparency",         Min = 0, Max = 1, Default = 0.75, Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPOutlineTransparency",     { Text = "Outline Transparency",      Min = 0, Max = 1, Default = 0,    Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTextTransparency",        { Text = "Text Transparency",         Min = 0, Max = 1, Default = 0,    Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTextOutlineTransparency", { Text = "Text Outline Transparency", Min = 0, Max = 1, Default = 0,    Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPFadeTime",                { Text = "Fade Time",                 Min = 0, Max = 1, Default = 0.25, Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPRenderLimit",             { Text = "Render Limit",              Min = 30, Max = 240, Default = 240, Rounding = 0, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTextSize",                { Text = "Text Size",                 Min = 12, Max = 24, Default = 20, Rounding = 0, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddDropdown("ESPTextFont", {
	Text = "Text Font",
	Values = { "Legacy","Arial","ArialBold","SourceSans","SourceSansBold","SourceSansLight","SourceSansItalic","Bodoni","Garamond","Cartoon","Code","Highway","SciFi","Arcade","Fantasy","Antique","SourceSansSemibold","Gotham","GothamMedium","GothamBold","GothamBlack","AmaticSC","Bangers","Creepster","DenkOne","Fondamento","FredokaOne","GrenzeGotisch","IndieFlower","JosefinSans","Jura","Kalam","LuckiestGuy","Merriweather","Michroma","Nunito","Oswald","PatrickHand","PermanentMarker","Roboto","RobotoCondensed","RobotoMono","Sarpanch","SpecialElite","TitilliumWeb","Ubuntu","BuilderSans","BuilderSansMedium","BuilderSansBold","BuilderSansExtraBold","Arimo","ArimoBold" },
	Default = 12
})
Groupboxes.Visuals_ESP_Settings:AddDivider()
Groupboxes.Visuals_ESP_Settings:AddDropdown("ESPTracersOrigin",  { Text = "Tracer Origin", Values = { "Bottom","Center","Top","Mouse" }, Default = 1 })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTracerThickness",  { Text = "Tracer Thickness", Min = 0.5, Max = 2, Default = 0.75, Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddToggle("ESPTracersToggle",    { Text = "Enable Tracers", Default = false, Tooltip = "Draws a line to highlighted objects." })
Groupboxes.Visuals_ESP_Settings:AddDivider()
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPArrowsRadius",     { Text = "Arrow Radius", Min = 100, Max = 500, Default = 250, Rounding = 0, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddToggle("ESPArrowsToggle",     { Text = "Enable Arrows", Default = false, Tooltip = "Shows arrow that point to off-screen objects." })

Abysall.ESPLibrary:SetRainbow(false)
Abysall.ESPLibrary:SetShowDistance(true)
Abysall.ESPLibrary:SetFillTransparency(0.75)
Abysall.ESPLibrary:SetOutlineTransparency(0)
Abysall.ESPLibrary:SetTextTransparency(0)
Abysall.ESPLibrary:SetTextOutlineTransparency(0)
Abysall.ESPLibrary:SetRenderLimit(240)
Abysall.ESPLibrary:SetFadeTime(0.25)
Abysall.ESPLibrary:SetTextSize(20)
Abysall.ESPLibrary:SetFont(Enum.Font.Highway)
Abysall.ESPLibrary:SetTracers(false)
Abysall.ESPLibrary:SetTracerSize(0.75)
Abysall.ESPLibrary:SetTracerOrigin("Bottom")
Abysall.ESPLibrary:SetArrows(false)
Abysall.ESPLibrary:SetArrowRadius(250)
Abysall.ESPLibrary:SetDistanceSizeRatio(0.8)

Toggles.ESPRainbow:OnChanged(function(V)
  Abysall.ESPLibrary:SetRainbow(V)
  table.clear(LastESPColor)
end)
Toggles.ESPShowDistance:OnChanged(function(V)   Abysall.ESPLibrary:SetShowDistance(V) end)
Options.ESPFillTransparency:OnChanged(function(V)        Abysall.ESPLibrary:SetFillTransparency(V) end)
Options.ESPOutlineTransparency:OnChanged(function(V)     Abysall.ESPLibrary:SetOutlineTransparency(V) end)
Options.ESPTextTransparency:OnChanged(function(V)        Abysall.ESPLibrary:SetTextTransparency(V) end)
Options.ESPTextOutlineTransparency:OnChanged(function(V) Abysall.ESPLibrary:SetTextOutlineTransparency(V) end)
Options.ESPFadeTime:OnChanged(function(V)        Abysall.ESPLibrary:SetFadeTime(V) end)
Options.ESPRenderLimit:OnChanged(function(V)     Abysall.ESPLibrary:SetRenderLimit(V) end)
Options.ESPTextSize:OnChanged(function(V)        Abysall.ESPLibrary:SetTextSize(V) end)
Options.ESPTextFont:OnChanged(function(V)        Abysall.ESPLibrary:SetFont(Enum.Font[V]) end)
Toggles.ESPTracersToggle:OnChanged(function(V)   Abysall.ESPLibrary:SetTracers(V) end)
Options.ESPTracersOrigin:OnChanged(function(V)   Abysall.ESPLibrary:SetTracerOrigin(V) end)
Options.ESPTracerThickness:OnChanged(function(V) Abysall.ESPLibrary:SetTracerSize(V) end)
Toggles.ESPArrowsToggle:OnChanged(function(V)    Abysall.ESPLibrary:SetArrows(V) end)
Options.ESPArrowsRadius:OnChanged(function(V)    Abysall.ESPLibrary:SetArrowRadius(V) end)

Tabs.Floors:UpdateWarningBox({
	Visible = true,
	Title = "Compatability/Risk Warning",
	Text = "Features highlighted in red are risky / dont work in the current floor.",
})
Groupboxes.Floors_Automation = Tabs.Floors:AddRightGroupbox("Automation")

Groupboxes.Floors_Automation:AddToggle("SkipSeekMines", {
	Text = "Skip Seek (Mines)",
	Default = false,
	Tooltip = "Skips the entire Seek sections.",
	Risky = Floor ~= "Mines"
})

Toggles.SkipSeekMines:OnChanged(function(Value)
	SkipSeekMinesGeneration += 1
	CancelOwnedWorker(SkipSeekMinesWorker)
	SkipSeekMinesWorker = nil
	if not Value or Floor ~= "Mines" or Unloading then return end
	local Generation = SkipSeekMinesGeneration
	SkipSeekMinesWorker = task.spawn(function()
			local MinesSkipSeekCurrentRooms

			repeat
				if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
					return
				end

				MinesSkipSeekCurrentRooms = workspace:FindFirstChild("CurrentRooms")
				task.wait()
			until MinesSkipSeekCurrentRooms

			local MinesSkipSeekStartRoom

			repeat
				if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
					return
				end

				MinesSkipSeekCurrentRooms = workspace:FindFirstChild("CurrentRooms")

				if MinesSkipSeekCurrentRooms then
					MinesSkipSeekStartRoom = MinesSkipSeekCurrentRooms:FindFirstChild("42")
				end

				task.wait()
			until MinesSkipSeekStartRoom

			local MinesSkipSeekStartDoor

			repeat
				if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
					return
				end

				MinesSkipSeekStartDoor = MinesSkipSeekStartRoom:FindFirstChild("Door", true)
				task.wait()
			until MinesSkipSeekStartDoor

			repeat
				if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
					return
				end

				task.wait()
			until MinesSkipSeekStartDoor:GetAttribute("Opened") == true

			if Character and Character:GetAttribute("Minecarting") == true then
				Character:SetAttribute("Minecarting", false)
			end

			for _, MinesSkipSeekRoomNumber in ipairs({
				43, 44, 45, 46, 47, 48, 49,
				78, 79, 80, 81, 82, 83
			}) do
				if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
					return
				end

				local MinesSkipSeekRoom

				repeat
					if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
						return
					end

					MinesSkipSeekCurrentRooms = workspace:FindFirstChild("CurrentRooms")

					if MinesSkipSeekCurrentRooms then
						MinesSkipSeekRoom = MinesSkipSeekCurrentRooms:FindFirstChild(
							tostring(MinesSkipSeekRoomNumber)
						)
					end

					task.wait()
				until MinesSkipSeekRoom

				local MinesSkipSeekDoor

				repeat
					if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
						return
					end

					MinesSkipSeekDoor = MinesSkipSeekRoom:FindFirstChild("Door", true)
					task.wait()
				until MinesSkipSeekDoor

				repeat
					if not Toggles.SkipSeekMines.Value or Generation ~= SkipSeekMinesGeneration or Unloading then
						return
					end

					if Character then
						Character:PivotTo(MinesSkipSeekDoor:GetPivot())
					end

					task.wait()
				until MinesSkipSeekDoor:GetAttribute("Opened") == true

				if MinesSkipSeekRoomNumber == 49 or MinesSkipSeekRoomNumber == 83 then
					if not Character then
						return
					end

					local MinesSkipSeekVoidPivot = Character:GetPivot()
					MinesSkipSeekVoidPivot = MinesSkipSeekVoidPivot + Vector3.new(0, -1000, 0)

					task.wait(0.3)

					for MinesSkipSeekVoidCount = 1, 12 do
						Character:PivotTo(MinesSkipSeekVoidPivot)
					end

					task.wait(0.3)

					for MinesSkipSeekVoidCount = 1, 6 do
						Character:PivotTo(MinesSkipSeekVoidPivot)
					end
				end

				if MinesSkipSeekRoomNumber == 83 then
					return
				end
			end
		end)
end)

Groupboxes.Floors_Automation:AddToggle("AutoSteerMinecart", {
	Text = "Auto Steer Minecart", Default = false, Tooltip = "Automatically completes the minecart chase.",
	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Automation:AddSlider("AutoSteerMinecartTurnDistance", {
	Text = "Turn Distance", Min = 20, Max = 40, Default = 30, Rounding = 0,
	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Automation:AddSlider("AutoSteerMinecartDuckDistance", {
	Text = "Crouch Distance", Min = 20, Max = 40, Default = 30, Rounding = 0,
	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Automation:AddDivider()
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalk",             { Text = "Auto Rooms",       Default = false, Tooltip = "Automatically moves and hides from entities in The Rooms." })
Groupboxes.Floors_Automation:AddSlider("RoomsAutoWalkPathfindTimeout", { Text = "Pathfind Timeout", Min = 0.5, Max = 3, Default = 1, Rounding = 1 })
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalkIgnoreA60",    { Text = "Ignore A-60",      Default = false, Tooltip = "Continues to walk if entity 'A-60' is present, enables position spoof automatically." })
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalkShowPathToggle", { Text = "Show Path",       Default = false, Tooltip = "Shows the current path of rooms auto-walk." })
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalkSpoofFootsteps", {
    Text = "Spoof Footsteps", Default = false, Tooltip = "Makes it appear as if your character is walking normally.",
    Disabled = not Functions.CheckCompatability({"hookmetamethod", "newcclosure", "getnamecallmethod"}), DisabledTooltip = Globals.IncompatibleMessage
})

Toggles.RoomsAutoWalk:OnChanged(function()
	for _, Object in Globals.RoomsNodesFolder:GetChildren() do
		if Object.Name == "PathNode" then Object:Destroy() end
	end
end)
Toggles.RoomsAutoWalkShowPathToggle:AddColorPicker("RoomsAutoWalkShowPathColor", { Text = "Path", Default = Color3.fromRGB(0, 255, 0), Transparency = 0 })
Toggles.RoomsAutoWalkShowPathToggle:OnChanged(function(Value)
	for _, Object in Globals.RoomsNodesFolder:GetChildren() do
		if Object.Name == "PathNode" then Object.Transparency = Value and 0.5 or 1 end
	end
end)
Options.RoomsAutoWalkShowPathColor:OnChanged(function(Value)
	for _, Object in Globals.RoomsNodesFolder:GetChildren() do
		if Object.Name == "PathNode" then Object.Color = Value end
	end
end)

Functions.RoomsAutoWalk = {}
Functions.RoomsAutoWalk.GetNearestHidingSpot = function()
	local Nearest = { Distance = math.huge, Object = nil }
	for _, Object in Objects.HidingSpots do
		if Object and Object:IsDescendantOf(Services.Workspace) and Object.PrimaryPart and Object:FindFirstChild("HidePrompt") then
			local PrimaryPart = Object.PrimaryPart
			local Position = PrimaryPart.Position
			local Distance = LocalPlayer:DistanceFromCharacter(Position)
			if Distance < Nearest.Distance and Position.Y > -10 then
				local HiddenPlayer = Object:FindFirstChild("HiddenPlayer", true)
				if HiddenPlayer and not HiddenPlayer.Value then
					Nearest.Distance = Distance
					Nearest.Object = Object
				end
			end
		end
	end
	return Nearest.Object
end

local RoomsEntityList = { "RushMoving","AmbushMoving","BackdoorRush","A60","A120","CustomEntity","GlitchRush","GlitchAmbush" }
Functions.RoomsAutoWalk.GetPathfindTarget = function()
	for _, Object in Services.Workspace:GetChildren() do
		if table.find(RoomsEntityList, Object.Name) and Object.PrimaryPart then
			local Y = Object.PrimaryPart.Position.Y
			if Y > -10 and Y < 150 then
				if (Object.Name == "A60" and not Toggles.RoomsAutoWalkIgnoreA60.Value) or Object.Name ~= "A60" then
					local HidingSpot = Functions.RoomsAutoWalk.GetNearestHidingSpot()
					if HidingSpot then return HidingSpot end
					break
				end
			end
		end
	end
	local CurrentRoom = CurrentRooms[tostring(LatestRoom.Value)]
	return CurrentRoom and CurrentRoom:FindFirstChild("RoomExit") or nil
end

Connections.RoomsAutoWalkHandler = Services.RunService.Heartbeat:Connect(function()
	if Floor ~= "Rooms" or not Toggles.RoomsAutoWalk.Value or Globals.RoomsAutoWalkActive or not CollisionPart or LatestRoom.Value >= 1000 then return end
	Globals.RoomsAutoWalkActive = true
	local WalkCharacter, WalkHumanoid, WalkRootPart = Character, Humanoid, RootPart
	local WalkCollisionPart = CollisionPart
	local Success, ErrorMessage = xpcall(function()

	local Path = Services.PathfindingService:CreatePath({
		AgentCanJump = true, AgentCanClimb = false, WaypointSpacing = 4,
		AgentRadius = 1.5, AgentHeight = 1.5, Costs = { StuckPart = 8 }
	})

	if Toggles.RoomsAutoWalkIgnoreA60.Value and not Toggles.PositionSpoof.Value then
		Toggles.PositionSpoof:SetValue(true)
	end

	local TargetPart = Functions.RoomsAutoWalk.GetPathfindTarget()
	if not TargetPart then
		Globals.RoomsAutoWalkActive = false
		return
	end

	local TargetPosition
	if TargetPart.Name == "RoomExit" then
		TargetPosition = TargetPart.Position
	elseif TargetPart:FindFirstChild("HidePrompt") then
		for _, Part in TargetPart:GetDescendants() do
			if Part:IsA("BasePart") then Part.CanCollide = false end
		end
		TargetPosition = TargetPart.PrimaryPart.Position
	end

	if CollisionPart.Anchored and not TargetPart:FindFirstChild("HidePrompt") then
		Character:SetAttribute("Hiding", true)
		RemotesFolder.CamLock:FireServer()
		Character:SetAttribute("Hiding", false)
	end
	-- DontGroup
	local CurrentRoom = CurrentRooms[tostring(LatestRoom.Value)]
	if not CurrentRoom then return end
	if CurrentRoom:FindFirstChild("Door") then
		CurrentRoom.Door.Door.CanCollide = false
	end

	if not TargetPosition or LocalPlayer:DistanceFromCharacter(TargetPosition) >= 750 then
		Globals.RoomsAutoWalkActive = false
		return
	end

	if not Toggles.RoomsAutoWalk.Value or Character ~= WalkCharacter or Humanoid ~= WalkHumanoid or RootPart ~= WalkRootPart or CollisionPart ~= WalkCollisionPart then return end
	Path:ComputeAsync(WalkCollisionPart.Position, TargetPosition)
	if not Toggles.RoomsAutoWalk.Value or Character ~= WalkCharacter or Humanoid ~= WalkHumanoid or RootPart ~= WalkRootPart or CollisionPart ~= WalkCollisionPart then return end
	if not TargetPart:IsDescendantOf(Services.Workspace) then return end
	local Waypoints = Path:GetWaypoints()

	if #Waypoints == 0 then
		local RoomExit = CurrentRoom:FindFirstChild("RoomExit")
		if RoomExit then Humanoid:MoveTo(RoomExit.Position) end
		Globals.RoomsAutoWalkActive = false
		return
	end

	for _, Node in Globals.RoomsNodesFolder:GetChildren() do
		if Node.Name == "PathNode" then Node:Destroy() end
	end

	for _, Waypoint in Waypoints do
		local Block = Instance.new("Part", Globals.RoomsNodesFolder)
		Block.Transparency = Toggles.RoomsAutoWalkShowPathToggle.Value and 0.5 or 1
		Block.Size = Vector3.one
		Block.Position = Waypoint.Position
		Block.Shape = Enum.PartType.Ball
		Block.CanCollide = false
		Block.Anchored = true
		Block.Name = "PathNode"
		Block.Color = Options.RoomsAutoWalkShowPathColor.Value
		Block.Material = Enum.Material.Neon
	end

	local Stuck = false
	for _, Waypoint in Waypoints do
		if Stuck or not Toggles.RoomsAutoWalk.Value then break end

		local Finished = false
		local Start = tick()
		local LastTargetCheck = 0

		while not Finished and not Unloading do
			if Stuck or not Toggles.RoomsAutoWalk.Value or Character ~= WalkCharacter or Humanoid ~= WalkHumanoid or RootPart ~= WalkRootPart or CollisionPart ~= WalkCollisionPart then
				Finished = true
				break
			end

			if tick() - Start > Options.RoomsAutoWalkPathfindTimeout.Value then
				local StuckBlock = Instance.new("Part", Globals.RoomsNodesFolder)
				StuckBlock.Transparency = 1
				StuckBlock.Size = Vector3.one
				StuckBlock.CFrame = Collision.CFrame
				StuckBlock.Shape = Enum.PartType.Ball
				StuckBlock.CanCollide = false
				StuckBlock.Anchored = true
				StuckBlock.Name = "StuckPart"
				local Modifier = Instance.new("PathfindingModifier", StuckBlock)
				Modifier.Label = "StuckPart"
				Stuck = true
				break
			end

			local NewTarget = Functions.RoomsAutoWalk.GetPathfindTarget()
			if NewTarget and NewTarget:FindFirstChild("HidePrompt") and not TargetPart:FindFirstChild("HidePrompt") then
				Finished = true
				break
			end

			if TargetPart:FindFirstChild("HidePrompt") then
				local HidePrompt = TargetPart:FindFirstChild("HidePrompt")
				if LocalPlayer:DistanceFromCharacter(TargetPosition) < HidePrompt.MaxActivationDistance
					and Character:GetAttribute("Hiding") ~= true
				then
					Functions.ForceFirePrompt(HidePrompt)
				end
			end

			local FlatPos = Vector3.new(Waypoint.Position.X, RootPart.Position.Y, Waypoint.Position.Z)
			if LocalPlayer:DistanceFromCharacter(FlatPos) < 5 then
				Finished = true
				break
			end

			if tick() - LastTargetCheck >= 0.1 then
				Humanoid:MoveTo(Waypoint.Position)
				LastTargetCheck = tick()
			end
			task.wait(0.1)
		end
		Humanoid:MoveTo(RootPart.Position)
	end

	end, debug.traceback)

	if not Success then
		pcall(function()
			if WalkHumanoid and WalkRootPart and WalkRootPart.Parent then
				WalkHumanoid:MoveTo(WalkRootPart.Position)
			end
		end)
		warn("[Rooms AutoWalk] Worker stopped after an error: " .. tostring(ErrorMessage))
	end
	Globals.RoomsAutoWalkActive = false
end)

Connections.RoomsHandler = CurrentRooms.ChildAdded:Connect(function(Room)
	for _, Object in Globals.RoomsNodesFolder:GetChildren() do
		if Object.Name == "StuckPart" then Object:Destroy() end
	end

	if Room:GetAttribute("RawName") and string.find(Room:GetAttribute("RawName"), "Eyestalk") then
        local PreviousNode = nil

		local function CreateEyestalkNode(WaypointPos)
			local NewNode = Instance.new("Part")
			NewNode.Size = Vector3.one
			NewNode.Transparency = 1
			NewNode.Parent = Globals.SeekNodesFolder
			NewNode.Anchored = true
			NewNode.Position = WaypointPos
			NewNode.CanCollide = false
			NewNode.Name = "SeekLightNode"

			local PrevNode = PreviousNode or NewNode
			PreviousNode = NewNode

			local NewBeam = Instance.new("Beam")
			NewBeam.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Options.ShowEyestalkPathColor.Value), ColorSequenceKeypoint.new(1, Options.ShowEyestalkPathColor.Value) })
			NewBeam.FaceCamera = true
			NewBeam.Width0 = 0.2
			NewBeam.Width1 = 0.2
			NewBeam.Brightness = 10
			NewBeam.LightInfluence = 0
			NewBeam.LightEmission = 0
			NewBeam.Enabled = true

			local Vis = Toggles.ShowEyestalkPathToggle.Value and 0 or 1
			NewBeam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, Vis), NumberSequenceKeypoint.new(1, Vis) })
			NewBeam.Parent = Globals.SeekNodesFolder

			local A0 = Instance.new("Attachment", NewNode)
			local A1 = Instance.new("Attachment", PrevNode)
			NewBeam.Attachment0 = A0
			NewBeam.Attachment1 = A1

			TrackObject(Objects.EyestalkHighlights, NewBeam)
		end

		Room:WaitForChild("RoomEntrance", 9e9)
		Room:WaitForChild("RoomExit", 9e9)

		while not Room:GetAttribute("PathFound") and not Unloading do
			if Toggles.ShowEyestalkPathToggle.Value then
				local EyePath = game:GetService("PathfindingService"):CreatePath({
					AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 2, AgentRadius = 1, AgentHeight = 1
				})
				EyePath:ComputeAsync(RootPart.Position, Room.RoomExit.Position)
				if EyePath.Status == Enum.PathStatus.Success then
					Room:SetAttribute("PathFound", true)
					for _, Waypoint in EyePath:GetWaypoints() do
						CreateEyestalkNode(Waypoint.Position)
						task.wait()
					end
                    break
				end
			end
			task.wait(0.25)
		end
	end
end)

Groupboxes.Floors_Completion = Tabs.Floors:AddRightGroupbox("Completion")
Groupboxes.Floors_Completion:AddButton({
	Text = "Auto Complete Dam Seek",
	Tooltip = "Automatically teleports to and interacts with each water pump.",
	Func = function()
		if LatestRoom.Value < 100 or Floor ~= "Mines" or Unloading then
			Functions.Notify({Title = "You must be in Room 200 to do this."})
			return
		end

		DamSeekGeneration += 1
		local Generation = DamSeekGeneration
		CancelOwnedWorker(DamSeekWorker)
		if DamSeekCutsceneConnection then
			DamSeekCutsceneConnection:Disconnect()
			DamSeekCutsceneConnection = nil
		end

		DamSeekWorker = task.spawn(function()
			local IsCutscene = false
			DamSeekCutsceneConnection = RemotesFolder.Cutscene.OnClientEvent:Connect(function()
				IsCutscene = true
				task.delay(7, function()
					if Generation == DamSeekGeneration and not Unloading then IsCutscene = false end
				end)
			end)

			local function GetNextPump()
				local Highest = { Height = -69420, Object = nil }
				for _, Object in pairs(Objects.Objectives) do
					if Object.Name == "WaterPump" and Object:GetAttribute("Abysall_Completed") ~= true
						and Object.PrimaryPart and Object.PrimaryPart.Position.Y > Highest.Height then
						Highest.Object = Object
						Highest.Height = Object.PrimaryPart.Position.Y
					end
				end
				return Highest.Object
			end

			local function HandlePump(Pump)
				while task.wait(0.1) and Generation == DamSeekGeneration and not Unloading do
					if IsCutscene then continue end
					if not Pump.Parent or Pump:GetAttribute("Abysall_Completed") then break end
					local CurrentCharacter = LocalPlayer.Character
					if CurrentCharacter then CurrentCharacter:PivotTo(Pump:GetPivot()) end
					local Prompt = Pump:FindFirstChild("ValvePrompt", true)
					if Prompt then Functions.ForceFirePrompt(Prompt) end
				end
			end

			Functions.Notify({Title = "Attempting to complete the valves.", Body = "Please wait."})
			while task.wait(0.1) and Generation == DamSeekGeneration and not Unloading do
				local Pump = GetNextPump()
				if Pump then HandlePump(Pump) else break end
			end

			if Generation == DamSeekGeneration then
				if DamSeekCutsceneConnection then
					DamSeekCutsceneConnection:Disconnect()
					DamSeekCutsceneConnection = nil
				end
				DamSeekWorker = nil
				if not Unloading then Functions.Notify({Title = "Successfully completed the valves."}) end
			end
		end)
	end
})

Groupboxes.Floors_Completion:AddButton({
    Text = "Auto Complete Cringle",
    Tooltip = "Instantly completes the quest.",
    Func = function()
        local TouchPart = CurrentRooms:FindFirstChild("RippleExitDoor", true)
        if TouchPart then
            Character:PivotTo(TouchPart:GetPivot())
        end
    end
})

Groupboxes.Floors_Visuals = Tabs.Floors:AddLeftGroupbox("Visuals")
Groupboxes.Floors_Visuals:AddToggle("ShowSeekPathToggle", {
	Text = "Show Seek Path", Default = false, Tooltip = "Shows you the correct path in seek chases.",
	Risky = Floor ~= "Mines"
})
Toggles.ShowSeekPathToggle:AddColorPicker("ShowSeekPathColor", { Text = "Seek Path", Default = Color3.fromRGB(0, 255, 0), Transparency = 0 })

local function UpdateBeamVisibility(BeamTable, ColorKey, Visible)
	local Vis = Visible and 0 or 1
	local Seq = NumberSequence.new({ NumberSequenceKeypoint.new(0, Vis), NumberSequenceKeypoint.new(1, Vis) })
	for _, Beam in BeamTable do Beam.Transparency = Seq end
end
local function UpdateBeamColor(BeamTable, Value)
	local Seq = ColorSequence.new({ ColorSequenceKeypoint.new(0, Value), ColorSequenceKeypoint.new(1, Value) })
	for _, Beam in BeamTable do Beam.Color = Seq end
end

Toggles.ShowSeekPathToggle:OnChanged(function(V)  UpdateBeamVisibility(Objects.SeekHighlights, "ShowSeekPathColor", V) end)
Options.ShowSeekPathColor:OnChanged(function(V)   UpdateBeamColor(Objects.SeekHighlights, V) end)

Groupboxes.Floors_Visuals:AddToggle("ShowEyestalkPathToggle", {
	Text = "Show Eyestalk Path", Default = false, Tooltip = "Shows you the correct path in the eyestalk chase.",
	Risky = Floor ~= "Garden"
})
Toggles.ShowEyestalkPathToggle:AddColorPicker("ShowEyestalkPathColor", { Text = "Eyestalk Path", Default = Color3.fromRGB(0, 255, 0), Transparency = 0 })
Toggles.ShowEyestalkPathToggle:OnChanged(function(V) UpdateBeamVisibility(Objects.EyestalkHighlights, "ShowEyestalkPathColor", V) end)
Options.ShowEyestalkPathColor:OnChanged(function(V)  UpdateBeamColor(Objects.EyestalkHighlights, V) end)

Groupboxes.Floors_Bypass = Tabs.Floors:AddLeftGroupbox("Bypass")
Groupboxes.Floors_Bypass:AddToggle("RemoveSeekTrigger", {
	Text = "Delete Seek Trigger", Default = false, Tooltip = "Diables the 'Seek' chase trigger.",
	Risky = not (Floor == "Fools" or Floor == "OldHotel"),
	Disabled = not Functions.CheckCompatability({"firetouchinterest"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Bypass:AddToggle("RemoveFigure", {
	Text = "Delete Figure", Default = false, Tooltip = "Completely removes the entity 'Figure' (doesn't always work).",
	Risky = not (Floor == "Fools" or Floor == "OldHotel" or Floor == "Mines"),
	Disabled = not Functions.CheckCompatability({"isnetworkowner"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Bypass:AddToggle("AutoRevive", {
	Text = "Infinite Revives", Default = false, Tooltip = "Automatically revives after dying, with unlimited respawns.",
	Risky = not (Floor == "Fools" or Floor == "OldHotel")
})
Groupboxes.Floors_Bypass:AddToggle("FigureGodmode", {
	Text = "Figure Godmode", Default = false, Tooltip = "Prevents 'Figure' from hurting you.",
	Risky = not (Floor == "Fools" or Floor == "OldHotel")
})
Groupboxes.Floors_Bypass:AddDivider()
Groupboxes.Floors_Bypass:AddToggle("RemoveBasementGate",  { Text = "Remove Basement Gate",   Default = false, Tooltip = "Removes the gate from basement rooms.",            Risky = not (Floor == "Fools" or Floor == "OldHotel") })
Groupboxes.Floors_Bypass:AddToggle("RemovePaintingsDoor", { Text = "Remove Paintings Door",  Default = false, Tooltip = "Removes the fireplace doors from painting rooms.", Risky = not (Floor == "Fools" or Floor == "OldHotel") })
Groupboxes.Floors_Bypass:AddToggle("RemoveSkeletonDoor",  { Text = "Remove Skeleton Door",   Default = false, Tooltip = "Removes the skeleton door from the infirmary.",    Risky = Floor ~= "Fools" })

local ObstructionNames = { ThingToOpen = "RemoveBasementGate", MovingDoor = "RemovePaintingsDoor", Wax_Door = "RemoveSkeletonDoor" }
for ObjName, ToggleName in ObstructionNames do
	Toggles[ToggleName]:OnChanged(function(Value)
		for _, Object in Objects.Obstructions do
			if Object.Name == ObjName then
				Object:PivotTo(Value and CFrame.new(-10000, -10000, -10000) or Object:GetAttribute("OriginalPosition"))
			end
		end
	end)
end

Groupboxes.Floors_Farming = Tabs.Floors:AddLeftGroupbox("Farming")
Groupboxes.Floors_Farming:AddToggle("KnobFarm", {
    Text = "Knob Farm",
    Default = false,
    Tooltip = "Automatically gains knobs for you, dies and revives repeatedly.",
	Risky = Floor ~= "Ballz",
})

Groupboxes.Floors_Farming:AddButton({
    Text = "Start Knob Farm",
    Tooltip = "Starts farming knobs, click this when you have enough gold.",
    Func = function()
		if LatestRoom.Value ~= 0 then
			Functions.Notify({Title = "You must be in Room 0 to use this."})
			return
		end

		if LocalPlayer.PlayerGui:FindFirstChild("TopbarUI") then 
			local GoldCount = LocalPlayer.PlayerGui.TopbarUI.Topbar.StatsTopbarHandler.StatModules.Gold.GoldVal
			if GoldCount.Value <= 0 then
				Functions.Notify({Title = "You must have gold to do this."})
				return
			end
		end

        Globals.KnobFarmStarted = true
    end
})

Groupboxes.Floors_Farming:AddDivider()
Groupboxes.Floors_Farming:AddButton({
	Text = "Start Death Farm",
	DoubleClick = true,
	Tooltip = "Automatically farms deaths, joining new runs.",
	Func = function()
		LoadRemote(BaseUrl .. "Scripts/DeathFarm.luau")
	end,

	Disabled = not Functions.CheckCompatability({"fireproximityprompt", "firesignal"}),
	DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Farming:AddButton({
	Text = "Copy Death Farm Loadstring",
	DoubleClick = false,
	Tooltip = "Copies the death farm loadstring to your clipboard.",
	Func = function()
		toclipboard([==[
local Success, Source = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/eb72f0bc0b1b45d4589af5b426c0d032a7dcbfa2/Scripts/DeathFarm.luau")
if Success and type(Source) == "string" then
  local Chunk = loadstring(Source)
  if type(Chunk) == "function" then Chunk() end
end
	]==])
		Library:Notify("Loadstring has been copied to your clipboard.")
	end,

	Disabled = not Functions.CheckCompatability({"fireproximityprompt", "firesignal"}),
	DisabledTooltip = Globals.IncompatibleMessage
})

do
Globals.KnobFarmActive = false
Globals.KnobFarmStarted = false
local KnobFarmGeneration = 0
local KnobFarmRespawnTimeout = 60

local function IsKnobFarmCancelled(Generation)
	return Unloading
		or Generation ~= KnobFarmGeneration
		or not Toggles.KnobFarm.Value
		or not Globals.KnobFarmStarted
end

local function CancelKnobFarmWorker()
	KnobFarmGeneration += 1
	Globals.KnobFarmStarted = false
	Globals.KnobFarmActive = false
end

local function RunKnobFarmWorker(Generation)
	local AliveChangedConnection
	local Success, ErrorMessage = pcall(function()
		if IsKnobFarmCancelled(Generation) then return end
		local StartingCharacter = LocalPlayer.Character
		local StartingHumanoid = StartingCharacter and StartingCharacter:FindFirstChildOfClass("Humanoid")
		if not StartingCharacter or not StartingHumanoid or StartingHumanoid.Health <= 0 then return end
		if LocalPlayer:GetAttribute("Alive") ~= true then return end

		local SawDeath = false
		AliveChangedConnection = LocalPlayer:GetAttributeChangedSignal("Alive"):Connect(function()
			if LocalPlayer:GetAttribute("Alive") ~= true then
				SawDeath = true
			end
		end)

		if IsKnobFarmCancelled(Generation) then return end

		local KillRequested = false
		if Functions.CheckCompatability({"replicatesignal"}) then
			local SignalSuccess, KillSignal = pcall(function() return LocalPlayer.Kill end)
			if SignalSuccess and KillSignal then
				local KillSuccess = pcall(Abysall.Environment.replicatesignal, KillSignal)
				KillRequested = KillSuccess
			end
		end

		if not KillRequested and StartingHumanoid.Parent and StartingHumanoid.Health > 0 then
			StartingHumanoid.Health = 0
		end

		local Deadline = os.clock() + KnobFarmRespawnTimeout
		local Respawned = false
		while not IsKnobFarmCancelled(Generation) and os.clock() < Deadline do
			local Alive = LocalPlayer:GetAttribute("Alive")
			if Alive ~= true then SawDeath = true end

			if SawDeath and Alive == true then
				local CurrentCharacter = LocalPlayer.Character
				local CurrentHumanoid = CurrentCharacter and CurrentCharacter:FindFirstChildOfClass("Humanoid")
				if CurrentHumanoid and CurrentHumanoid.Health > 0 then
					Respawned = true
					break
				end
			end
			task.wait(0.1)
		end

		if IsKnobFarmCancelled(Generation) or not Respawned then return end

		local StatisticsRemote = RemotesFolder and RemotesFolder:FindFirstChild("Statistics")
		if not StatisticsRemote or not StatisticsRemote:IsA("RemoteEvent") then return end
		if IsKnobFarmCancelled(Generation) then return end
		StatisticsRemote:FireServer()
		if not IsKnobFarmCancelled(Generation) then task.wait(0.25) end
	end)

	if AliveChangedConnection then
		pcall(function() AliveChangedConnection:Disconnect() end)
	end
	if Generation == KnobFarmGeneration then
		Globals.KnobFarmActive = false
	end
	if not Success then warn(tostring(ErrorMessage)) end
end

Toggles.KnobFarm:OnChanged(function(Value)
	if Value then
		Functions.Notify({Title = "Please collect some gold to earn knobs.", Body = "Click 'Start Knob Farm' when you're ready."})
	else
		CancelKnobFarmWorker()
	end
end)

Connections.KnobFarm = Services.RunService.Heartbeat:Connect(function()
	if Unloading or not Toggles.KnobFarm.Value or not Globals.KnobFarmStarted or Globals.KnobFarmActive then return end
	Globals.KnobFarmActive = true
	KnobFarmGeneration += 1
	local Generation = KnobFarmGeneration
	task.spawn(RunKnobFarmWorker, Generation)
end)

Functions.CancelKnobFarmWorker = CancelKnobFarmWorker
end

local MainHook
local OtherHook
if Functions.CheckCompatability({"hookmetamethod", "newcclosure", "getnamecallmethod"}) then
	MainHook = Abysall.Environment.hookmetamethod(game, "__namecall", Abysall.Environment.newcclosure(function(Self, ...)
		if Unloading then return MainHook(Self, ...) end
		local Args = { ... }
		if Abysall and Abysall.Environment then
			local Method = Abysall.Environment.getnamecallmethod()

			if Self.Name == "Crouch" and Method == "FireServer" then
				if Toggles.CrouchSpoof.Value or Toggles.PositionSpoof.Value then
					Args[1] = true
					Args[2] = true
				end
			end

			if Self.Name == "ClutchHeartbeat" and Method == "FireServer" and Toggles.AutoHeartbeatMinigame.Value or Self.Name == "HideMonster" and Method == "FireServer" and Toggles.AutoHeartbeatMinigame.Value then
				return
			end

			if Self.Name == "MotorReplication" and Method == "FireServer" then
				local DoBypass = (Toggles.BypassEyes.Value and Globals.IsEyes) or (Toggles.BypassLookman.Value and Globals.IsLookman)
				if DoBypass then
					if Floor == "Fools" or Floor == "OldHotel" then
						Args[1] = 0 Args[2] = (Globals.SpoofOffset == 200 and 65 or -65) Args[3] = 0 Args[4] = false
					else
						Args[1] = -650
					end
				end
			end
		end
		return MainHook(Self, table.unpack(Args))
	end))

    OtherHook = Abysall.Environment.hookmetamethod(game, "__index", Abysall.Environment.newcclosure(function(Self, Property)
        local Real = OtherHook(Self, Property)
        if Unloading then return Real end

        if Property == "MoveDirection" and Self == Humanoid and Globals.RoomsAutoWalkActive and Toggles.RoomsAutoWalkSpoofFootsteps.Value and Floor == "Rooms" and not Character:GetAttribute("Hiding") then
            return RootPart.CFrame.LookVector
        end
        
        return Real
    end))
end

ClientModules = Services.ReplicatedStorage:FindFirstChild("ModulesClient") or Services.ReplicatedStorage:FindFirstChild("ClientModules")

local EntityModules = ClientModules and ClientModules:FindFirstChild("EntityModules")
Modules = {
	Glitch         = EntityModules and EntityModules:FindFirstChild("Glitch"),
	Shade          = EntityModules and EntityModules:FindFirstChild("Shade"),
	Void           = EntityModules and EntityModules:FindFirstChild("Void"),
	SpiderJumpscare = nil,
	A90            = nil,
	Screech        = nil,
	Dread          = nil,
	GlitchScreech  = nil,
}

local CharacterOldConnectionKeys = {
	"MainHandler", "JumpHandler", "SlideHandler", "LibraryCodeHandler1", "LibraryCodeHandler2",
	"OxygenConnection", "AnimationHandler", "AutoHideConnection", "AutoReviveHandler",
	"SHMFixer", "AnticheatDisabler", "AnticheatEnableDetector1", "AnticheatEnableDetector2",
	"AutoSteerMinecartDuckHandler", "AutoSolveAnchorsConnection", "InfiniteJumpsConnection1", "InfiniteJumpsConnection2",
	"FootstepHandler"
}

local CharacterHandleGeneration = 0
local function DisconnectOldCharacterConnections()
	for _, Key in CharacterOldConnectionKeys do
		local Connection = Connections[Key]
		if Connection then
			pcall(function() Connection:Disconnect() end)
			Connections[Key] = nil
		end
	end
end

Globals.IsTyping = false
Connections.TextBoxConnection1 = Services.UserInputService.TextBoxFocused:Connect(function()
	Globals.IsTyping = true
end)
Connections.TextBoxConnection2 = Services.UserInputService.TextBoxFocusReleased:Connect(function()
	Globals.IsTyping = false
end)

Functions.HandleCharacter = function(NewCharacter)
	if Unloading or not NewCharacter or NewCharacter ~= LocalPlayer.Character then return end
	CharacterHandleGeneration += 1
	local Generation = CharacterHandleGeneration
	DisconnectOldCharacterConnections()

	while not Unloading and Generation == CharacterHandleGeneration and NewCharacter == LocalPlayer.Character and NewCharacter.Parent and not LocalPlayer.PlayerGui:FindFirstChild("MainUI") do
		task.wait()
	end
	if Unloading or Generation ~= CharacterHandleGeneration or NewCharacter ~= LocalPlayer.Character or not NewCharacter.Parent then return end

	Character = NewCharacter
	Humanoid = NewCharacter:FindFirstChildOfClass("Humanoid")
	while not Unloading and Generation == CharacterHandleGeneration and NewCharacter == LocalPlayer.Character and NewCharacter.Parent and not Humanoid do
		task.wait()
		Humanoid = NewCharacter:FindFirstChildOfClass("Humanoid")
	end
	if Unloading or Generation ~= CharacterHandleGeneration or NewCharacter ~= LocalPlayer.Character or not NewCharacter.Parent or not Humanoid then return end

	RootPart = NewCharacter:FindFirstChild("HumanoidRootPart")
	while not Unloading and Generation == CharacterHandleGeneration and NewCharacter == LocalPlayer.Character and NewCharacter.Parent and not RootPart do
		task.wait()
		RootPart = NewCharacter:FindFirstChild("HumanoidRootPart")
	end
	if Unloading or Generation ~= CharacterHandleGeneration or NewCharacter ~= LocalPlayer.Character or not NewCharacter.Parent or not RootPart then return end
	Camera = Services.Workspace.CurrentCamera
	if Globals.PositionSpoofData and Globals.PositionSpoofData.Root ~= RootPart then
		Globals.PositionSpoofData = nil
	end
	if Globals.FoolsSpoof and Globals.FoolsSpoof.Root ~= RootPart then
		Globals.FoolsSpoof = nil
	end

	Globals.OldCamera = Camera
	Globals.MainUI = LocalPlayer.PlayerGui.MainUI

	Collision = NewCharacter:FindFirstChild("Collision")
	while not Unloading and Generation == CharacterHandleGeneration and NewCharacter == LocalPlayer.Character and NewCharacter.Parent and not Collision do
		task.wait()
		Collision = NewCharacter:FindFirstChild("Collision")
	end
	if Unloading or Generation ~= CharacterHandleGeneration or NewCharacter ~= LocalPlayer.Character or not NewCharacter.Parent or not Collision then return end
	CollisionPart = NewCharacter:FindFirstChild("CollisionPart") or Collision
	CollisionClone = Collision:Clone()
	CollisionClone.Parent = NewCharacter
	CollisionClone.Name = "CollisionClone"
	CollisionClone.Massless = true

	CollisionPartClone = CollisionPart:Clone()
	CollisionPartClone.Parent = NewCharacter
	CollisionPartClone.Name = "CollisionPartClone"
	CollisionPartClone.CanCollide = false
	CollisionPartClone.Massless = true

	if CollisionPartClone:FindFirstChild("CollisionCrouch") then
		CollisionPartClone.CollisionCrouch:Destroy()
	end

	Character:SetAttribute("SpeedBoost", 0)
	Character:SetAttribute("SpeedBoostBehind", 0)
	Character:SetAttribute("SpeedBoostExtra", 0)

	OldJump  = NewCharacter:GetAttribute("CanJump")
	OldSlide = NewCharacter:GetAttribute("CanSlide")

	if Toggles.EnableCharacterJump.Value  then Character:SetAttribute("CanJump",  true) end
	if Toggles.EnableCharacterSlide.Value then Character:SetAttribute("CanSlide", true) end

	if Functions.CheckCompatability({"require"}) then
		Main_Game = Abysall.Environment.require(Globals.MainUI.Initiator.Main_Game)
	end

	if Main_Game and Toggles.RemoveCameraBobbing.Value then
		Main_Game.spring.Speed = 9e9
	end

	if Main_Game and Functions.CheckCompatability({"require"}) then
		local Controls = require(LocalPlayer.PlayerScripts.PlayerModule):GetControls()
		local OriginalGetMoveVector = Controls.GetMoveVector
		if not Globals.OriginalGetMoveVector then Globals.OriginalGetMoveVector = OriginalGetMoveVector end
		Controls.GetMoveVector = function(...)
			if Toggles.AutoSteerMinecart.Value and Floor == "Mines" then
				local Node = Globals.NearestTurnNode
				if Node and Functions.GetMinecart() then
					local Turn = Node:GetAttribute("Turn")
					return Turn == "Left" and Vector3.new(-1, 0, 0) or Turn == "Right" and Vector3.new(1, 0, 0) or Vector3.zero
				end
			end
			return Globals.OriginalGetMoveVector(...)
		end
	end

	Globals.AutoMinecartDucked = false
	Globals.LastDuck = tick()
	Connections.AutoSteerMinecartDuckHandler = Services.RunService.Heartbeat:Connect(function()
		if not Toggles.AutoSteerMinecart.Value or tick() - Globals.LastDuck < 0.1 then return end
		if not Functions.GetMinecart() then return end
		Globals.NearestTurnNode = Functions.GetNearestTurnNode()

		if not Globals.AutoMinecartDucked and Functions.GetNearestDuckBoard() then
			Main_Game.crouch(true)
			Globals.AutoMinecartDucked = true
		elseif not Functions.GetNearestDuckBoard() and Globals.AutoMinecartDucked then
			Main_Game.crouch(false)
			Globals.AutoMinecartDucked = false
		end
		Globals.LastDuck = tick()
	end)

	Globals.AnticheatDisabled = false

	local UIModules = Globals.MainUI.Initiator.Main_Game.RemoteListener.Modules
	Modules.A90             = UIModules:FindFirstChild("A90")
	Modules.Screech         = UIModules:FindFirstChild("Screech")
	Modules.Dread           = UIModules:FindFirstChild("Dread")
	Modules.SpiderJumpscare = UIModules:FindFirstChild("SpiderJumpscare")

	if Toggles.RemoveScreech.Value and Modules.Screech then Modules.Screech.Name = "Screech_Disabled" end
	if Toggles.RemoveA90.Value and Modules.A90   then Modules.A90.Name = "A90_Disabled" end
	if Toggles.RemoveDread.Value and Modules.Dread then Modules.Dread.Name = "Dread_Disabled" end
	if Toggles.DisableTimothyJumpscare.Value and Modules.SpiderJumpscare then Modules.SpiderJumpscare.Name = "SpiderJumpscare_Disabled" end

	if Toggles.DisableHideVignette.Value then
		local Vignette = Globals.MainUI:FindFirstChild("HideVignette") or Globals.MainUI.MainFrame:FindFirstChild("HideVignette")
		if Vignette then Vignette.Image = "Disabled" end
	end
	if Toggles.RemoveInteractingSounds.Value then
		local PS = Globals.MainUI.Initiator.Main_Game.PromptService
		PS.Triggered.Volume = 0
		PS.Holding.Volume   = 0
		PS.Notification.Volume = 0
		Globals.MainUI.Initiator.Main_Game.Reminder.Caption.Volume = 0
	end
	if Toggles.DisableEntityJumpscares.Value then
		local JS = Globals.MainUI.Initiator.Main_Game.RemoteListener:FindFirstChild("Jumpscares")
		if JS then JS.Name = "Jumpscares_Disabled" end
	end
    local Cutscenes = Globals.MainUI.Initiator.Main_Game.RemoteListener.Cutscenes
    for _, Object in pairs(Cutscenes:GetChildren()) do
        if table.find(CutsceneNames, Object.Name) and Object:IsA("ModuleScript") then
            Object:SetAttribute("OriginalName", Object.Name)
            if Toggles.RemoveCutscenes.Value then
                Object.Name = Object.Name .. "_Disabled"
            end
        end
    end
    for _, Object in pairs(FloorReplicated:GetChildren()) do
        if table.find(CutsceneNames, Object.Name) and Object:IsA("ModuleScript") then
            Object:SetAttribute("OriginalName", Object.Name)
            if Toggles.RemoveCutscenes.Value then
                Object.Name = Object.Name .. "_Disabled"
            end
        end
    end

	CustomPhysics = PhysicalProperties.new(
		100,
		RootPart.CustomPhysicalProperties.Friction,
		RootPart.CustomPhysicalProperties.Elasticity,
		RootPart.CustomPhysicalProperties.FrictionWeight,
		RootPart.CustomPhysicalProperties.ElasticityWeight
	)
	for _, Part in NewCharacter:GetDescendants() do
		if Part:IsA("BasePart") then
			PartProperties[Part] = Part.CustomPhysicalProperties
			if Toggles.RemoveAcceleration.Value then
				Part.CustomPhysicalProperties = CustomPhysics
			end
		end
	end

	Connections.LibraryCodeHandler1 = LocalPlayer.PlayerGui.PermUI.Hints.ChildAdded:Connect(function()
		if Toggles.NotifyLibraryCode.Value then
			local Code = Functions.GetLibraryCode()
			if Code and not Code:find("_") and not Globals.LibraryCodeFound then
				local Lock = Services.Workspace:FindFirstChild("Padlock", true)
				Functions.Notify({ Title = "Padlock code found!", Body = "The code is: '" .. Code .. "'", Time = Toggles.NotifyKeepNotifications.Value and Lock or 15 })
				Globals.LibraryCodeFound = true
			end
		end
	end)

	Connections.LibraryCodeHandler2 = Character.ChildAdded:Connect(function(Child)
		if (Child.Name == "LibraryHintPaper" or Child.Name == "LibraryHintPaperHard") and Toggles.NotifyLibraryCode.Value then
			local Code = Functions.GetLibraryCode()
			if Code and not Code:find("_") and not Globals.LibraryCodeFound then
				local Lock = Services.Workspace:FindFirstChild("Padlock", true)
				Functions.Notify({ Title = "Padlock code found!", Body = "The code is: '" .. Code .. "'", Time = Toggles.NotifyKeepNotifications.Value and Lock or 15 })
				Globals.LibraryCodeFound = true
			end
		end
	end)

	Connections.FootstepHandler = Character.ChildAdded:Connect(function(Object)
		if Object:IsA("Sound") and Object.Name == "Sound" and Toggles.RemoveFootstepSounds.Value then
			Object.Volume = 0
		end
	end)

	Globals.OldOxygen = Character:GetAttribute("Oxygen")
	Connections.OxygenConnection = Character:GetAttributeChangedSignal("Oxygen"):Connect(function()
		local NewOxy = Character:GetAttribute("Oxygen")
		if NewOxy < Globals.OldOxygen and Toggles.NotifyOxygen.Value then
			Functions.Caption(Functions.FormatOxygen(NewOxy), true)
		end
		Globals.OldOxygen = NewOxy
	end)

	local AutoReviveGeneration = (Globals.AutoReviveGeneration or 0) + 1
	Globals.AutoReviveGeneration = AutoReviveGeneration
	Connections.AutoReviveHandler = LocalPlayer:GetAttributeChangedSignal("Alive"):Connect(function()
		if Unloading or Globals.AutoReviveGeneration ~= AutoReviveGeneration then return end
		if LocalPlayer:GetAttribute("Alive") == false and Toggles.AutoRevive.Value then
			if Floor == "Fools" or Floor == "OldHotel" then
				task.spawn(function()
					while not Unloading and Globals.AutoReviveGeneration == AutoReviveGeneration
						and LocalPlayer:GetAttribute("Alive") ~= true and Toggles.AutoRevive.Value do
						RemotesFolder.Revive:FireServer()
						task.wait(0.5)
					end
				end)
			end
		end
	end)

	Connections.SHMFixer = RootPart:GetPropertyChangedSignal("Anchored"):Connect(function()
		task.wait()
		if Floor == "Fools" and RootPart.Anchored and Character:GetAttribute("Hiding") ~= true then
			RootPart.Anchored = false
		end
	end)

	Connections.AnticheatDisabler = Character:GetAttributeChangedSignal("Climbing"):Connect(function()
		if Character:GetAttribute("Climbing") == true and Toggles.DisableAnticheat.Value and not Globals.AnticheatDisabled then
			task.wait(0.25)
			Character:SetAttribute("Climbing", false)
			Functions.Notify({ Title = "Successfully disabled the anticheat.", Body = "It will be re-enabled after a cutscene or halt room." })
			Globals.AnticheatDisabled = true
		end
	end)

	Connections.AnticheatEnableDetector1 = RemotesFolder:WaitForChild("Cutscene").OnClientEvent:Connect(function(CutsceneName)
		if Globals.AnticheatDisabled and not CutsceneName:find("SewerSeek") then
			Globals.AnticheatDisabled = false
			Functions.Notify({ Title = "The anticheat has been re-enabled.", Body = "Interact with a ladder to disable it again." })
		end
	end)

	Connections.AnticheatEnableDetector2 = RemotesFolder:WaitForChild("UseEnemyModule").OnClientEvent:Connect(function(ModuleName)
		if ModuleName == "Void" or ModuleName == "Glitch" then
			if Globals.AnticheatDisabled then
				Globals.AnticheatDisabled = false
				Functions.Notify({ Title = "The anticheat has been re-enabled.", Body = "Interact with a ladder to disable it again." })
			end
			LocalPlayer:SetAttribute("CurrentRoom", LatestRoom.Value)
		end
	end)

	Connections.AnimationHandler = Character.ChildAdded:Connect(function()
		local ToolNames = { "Lockpick","Shears","SkeletonKey","Key","GeneratorFuse","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
		local Tool
		for _, Name in ToolNames do
			Tool = Character:FindFirstChild(Name)
			if Tool then break end
		end
		if not Tool then return end

		local UseAnim = Tool:FindFirstChild("use", true) or Tool:FindFirstChild("promptanim", true)
		if UseAnim then
			UseAnim = Humanoid:LoadAnimation(UseAnim)
			UseAnim.Priority = Enum.AnimationPriority.Action4
			Globals.UseAnimation = UseAnim
		end
		local UseAnimBreak = Tool:FindFirstChild("usefinish", true) or Tool:FindFirstChild("promptanimend", true) or Tool:FindFirstChild("lockpickuse", true)
		if UseAnimBreak then
			UseAnimBreak = Humanoid:LoadAnimation(UseAnimBreak)
			UseAnimBreak.Priority = Enum.AnimationPriority.Action4
			Globals.UseAnimationBreak = UseAnimBreak
		end
	end)

	Connections.JumpHandler = Character:GetAttributeChangedSignal("CanJump"):Connect(function()
		local Val = Character:GetAttribute("CanJump")
		if Toggles.EnableCharacterJump.Value and Val ~= true or not Toggles.EnableCharacterJump.Value then
			OldJump = Val
		end
		if Toggles.EnableCharacterJump.Value then Character:SetAttribute("CanJump", true) end
	end)

	Connections.SlideHandler = Character:GetAttributeChangedSignal("CanSlide"):Connect(function()
		local Val = Character:GetAttribute("CanSlide")
		if Toggles.EnableCharacterSlide.Value and Val ~= true or not Toggles.EnableCharacterSlide.Value then
			OldSlide = Val
		end
		if Toggles.EnableCharacterSlide.Value then Character:SetAttribute("CanSlide", true) end
	end)

	Connections.InfiniteJumpsConnection1 = Services.UserInputService.InputBegan:Connect(function(Input)
		if Input.KeyCode == Enum.KeyCode.Space and Toggles.InfiniteJumps.Value and not Globals.IsTyping then
			Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end)

	local JumpButton = Globals.MainUI.MainFrame.MobileButtons:FindFirstChild("JumpButton")
	if JumpButton then
		Connections.InfiniteJumpsConnection2 = JumpButton.MouseButton1Down:Connect(function()
			if Toggles.InfiniteJumps.Value then
				Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end)
	end

	Globals.SpoofOffset = 0
	Globals.LastAutoHide = tick()
	Connections.AutoHideConnection = Services.RunService.Heartbeat:Connect(function()
		if not Toggles.AutoClosetToggle.Value or tick() - Globals.LastAutoHide <= 0.1 then
			Globals.AutoClosetActive = false
			return
		end
		local Entity = Functions.GetNearestEntity(true, Options.AutoClosetEntityList.Value)
		local EntityNearby = Entity and LocalPlayer:DistanceFromCharacter(Entity.PrimaryPart.Position) <= (EntityDistances[Entity.Name] or 150)
		if Character:GetAttribute("Hiding") == true then
			Globals.AutoClosetActive = false
			Globals.SpectateEntity = nil
			if not EntityNearby then
				RemotesFolder.CamLock:FireServer()
			end
			Globals.LastAutoHide = tick()
			return
		end
		if not Entity then
			Globals.SpectateEntity = nil
			Globals.AutoClosetActive = false
			Globals.LastAutoHide = tick()
			return
		end
		if not EntityNearby then
			Globals.SpectateEntity = nil
			Globals.AutoClosetActive = false
			Globals.LastAutoHide = tick()
			return
		end
		local Closet = Functions.GetNearestHidingSpot()
		if Character:GetAttribute("Hiding") ~= true and Closet then
			local Prompt = Closet:FindFirstChild("HidePrompt")
				or Closet:FindFirstChild("HidingPrompt")
				or Closet:FindFirstChild("HidePrompt", true)
				or Closet:FindFirstChild("HidingPrompt", true)

			if not Prompt then
				for _, Child in Closet:GetDescendants() do
					if (Child:IsA("ProximityPrompt") or Child:IsA("InteractPrompt"))
						and (Child.Name == "HidePrompt" or Child.Name == "HidingPrompt")
					then
						Prompt = Child
						break
					end
				end
			end

			if Prompt then
				Globals.AutoClosetActive = true
				Functions.ForceFirePrompt(Prompt)
			end
		end
		if Character:GetAttribute("Hiding") then
			if Toggles.SpectateEntityToggle.Value and Entity.PrimaryPart then
				Globals.SpectateEntity = Entity
			end
		end
		Globals.LastAutoHide = tick()
	end)

	Globals.LastAutoAnchor = tick()
	Connections.AutoSolveAnchorsConnection = Services.RunService.Heartbeat:Connect(function()
		if not Toggles.AutoSolveAnchors.Value then return end
		if not Globals.MainUI:FindFirstChild("AnchorHintFrame") then return end
		if tick() - Globals.LastAutoAnchor <= 0.1 then return end
		local Anchor = Functions.GetCurrentAnchor()
		if Anchor and LocalPlayer:DistanceFromCharacter(Anchor.PrimaryPart.Position) < Anchor.ActivateEventPrompt.MaxActivationDistance and not Anchor:GetAttribute("Activated") then
			Anchor:WaitForChild("AnchorRemote"):InvokeServer(Globals.MainUI.AnchorHintFrame.Code.Text)
		end
		Globals.LastAutoAnchor = tick()
	end)

	Globals.ManipulateBody = Instance.new("BodyVelocity")
	Globals.ManipulateBody.MaxForce = Vector3.new(9e9, 9e9, 9e9)

	Globals.FlyBody = Instance.new("BodyVelocity")
	Globals.FlyBody.MaxForce = Vector3.new(9e9, 9e9, 9e9)

	Globals.SelfKilled = false
	Globals.ThirdPersonParts = {}
	for _, Object in Character:GetDescendants() do
		if Object:IsA("Accessory") and Object:FindFirstChild("Handle") then
			table.insert(Globals.ThirdPersonParts, Object.Handle)
		end
	end
	table.insert(Globals.ThirdPersonParts, Character:WaitForChild("Head"))

	Globals.LastAnimationCheck = tick()
	Globals.LastCrouchFire = tick()
	Globals.OriginalC1 = Character.LowerTorso.Root.C1

	local RayParams = RaycastParams.new()
	RayParams.FilterType = Enum.RaycastFilterType.Exclude

	local MainFrame = Globals.MainUI:FindFirstChild("MainFrame")
	if MainFrame and MainFrame:FindFirstChild("SurgeVignette") then
		Globals.SurgeFrame = MainFrame.SurgeVignette
		if Toggles.RemoveSurge.Value then
			Globals.SurgeFrame.Name = "SurgeVignette_Disabled"
		end
	end

	local LastAmbientColor = nil
	local AmbientBeforeOverride = nil
	local AmbientTween = nil
	local FOVWasApplied = false
	local CachedDeathLabel = nil
	local CachedCrouchingEffect = nil
	local CachedSoundMain = nil
	local LastSlowUpdate = 0
	local LastCharacterScan = 0
	local LastDeadScan = 0
	local LastThirdPersonVisible = nil
	local CrouchRemote = RemotesFolder:FindFirstChild("Crouch")

	Connections.MainHandler = Services.RunService.RenderStepped:Connect(function()
		local CurrentCamera = Services.Workspace.CurrentCamera
		if CurrentCamera then
			Camera = CurrentCamera
		end

		local Now = os.clock()
		if Now - LastSlowUpdate >= 0.1 then
			LastSlowUpdate = Now
			Globals.IsEyes    = Services.Workspace:FindFirstChild("Eyes") ~= nil or Services.Workspace:FindFirstChild("Lookman") ~= nil
			Globals.IsLookman = Services.Workspace:FindFirstChild("BackdoorLookman") ~= nil
			CachedSoundMain = Services.SoundService:FindFirstChild("Main")
			if not CrouchRemote or not CrouchRemote.Parent then
				CrouchRemote = RemotesFolder:FindFirstChild("Crouch")
			end
			CachedDeathLabel = nil
			CachedCrouchingEffect = nil
			local UI = Globals and Globals.MainUI
			if typeof(UI) == "Instance" then
				local Statistics = UI:FindFirstChild("Statistics")
				CachedDeathLabel = Statistics and Statistics:FindFirstChild("Death")
				local UIMainFrame = UI:FindFirstChild("MainFrame")
				local Effects = GetEffectsFromFrame(UIMainFrame)
				CachedCrouchingEffect = Effects and Effects:FindFirstChild("Crouching")
			end
		end

		if Toggles.SpeedBoostToggle.Value then
			Humanoid.WalkSpeed = Functions.GetCurrentSpeed() + Options.SpeedBoostSlider.Value
		end

		if (Globals.Lagging or (Options.SpeedBoostSlider.Value <= 6 and Options.FlySpeed.Value <= 21)) and not CollisionPartClone.Massless then
			CollisionPartClone.Massless = true
		end

		if Toggles.AmbientToggle.Value then
			local AmbientColor = Options.AmbientColor.Value
			if AmbientColor ~= LastAmbientColor then
				if LastAmbientColor == nil then AmbientBeforeOverride = Services.Lighting.Ambient end
				if AmbientTween then AmbientTween:Cancel() end
				AmbientTween = Services.TweenService:Create(Services.Lighting, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), { Ambient = AmbientColor })
				AmbientTween:Play()
				LastAmbientColor = AmbientColor
			elseif Services.Lighting.Ambient ~= AmbientColor and (not AmbientTween or AmbientTween.PlaybackState ~= Enum.PlaybackState.Playing) then
				AmbientTween = nil
				Services.Lighting.Ambient = AmbientColor
			end
		elseif LastAmbientColor ~= nil then
			if AmbientTween then AmbientTween:Cancel() end
			AmbientTween = nil
			LastAmbientColor = nil
			local RoomSet = Services.Workspace:FindFirstChild("CurrentRooms")
			local CurrentRoom = RoomSet and RoomSet:FindFirstChild(tostring(LocalPlayer:GetAttribute("CurrentRoom")))
			local OldAmbient = CurrentRoom and CurrentRoom:GetAttribute("Ambient")
			if OldAmbient then
				Services.Lighting.Ambient = OldAmbient
			elseif AmbientBeforeOverride then
				Services.Lighting.Ambient = AmbientBeforeOverride
			end
			AmbientBeforeOverride = nil
		end

		if Main_Game then
			if Toggles.RemoveCameraShake.Value and Main_Game.csgo ~= CFrame.new() then Main_Game.csgo = CFrame.new() end
			local ToolOffset = Toggles.ViewmodelOffsetToggle.Value
				and Vector3.new(Options.ViewmodelOffsetX.Value, Options.ViewmodelOffsetY.Value, Options.ViewmodelOffsetZ.Value)
				or Vector3.zero
			if Main_Game.tooloffset ~= ToolOffset then Main_Game.tooloffset = ToolOffset end
		end

		if CachedDeathLabel and CachedDeathLabel.Parent and (CachedDeathLabel:IsA("TextLabel") or CachedDeathLabel:IsA("TextButton")) then
			if Globals.SelfKilled then
				if CachedDeathLabel.Text ~= "Died to Abysall Hub" then CachedDeathLabel.Text = "Died to Abysall Hub" end
			elseif Globals.Deathing then
				if CachedDeathLabel.Text ~= "Died to Verity" then CachedDeathLabel.Text = "Died to Verity" end
			end
		end
		if CachedCrouchingEffect and CachedCrouchingEffect.Parent and CachedCrouchingEffect:IsA("GuiObject") then
			local Crouching = Functions.IsCrouching()
			if CachedCrouchingEffect.Visible ~= Crouching then CachedCrouchingEffect.Visible = Crouching end
		end

		if Floor ~= "Fools" and Floor ~= "OldHotel" and not Camera:FindFirstChild("MinecartRig") and RootPart.CanCollide then
			RootPart.CanCollide = false
		end

		if Now - LastCharacterScan >= 0.1 then
			LastCharacterScan = Now
			for _, Part in Character:GetChildren() do
				if Part:IsA("BasePart") and Part.CanCollide then Part.CanCollide = false end
			end
		end

		if LocalPlayer:GetAttribute("Alive") == true and CachedSoundMain and CachedSoundMain.Volume ~= 1 then
			CachedSoundMain.Volume = 1
		end

		local SpoofData = Toggles.PositionSpoof.Value and Globals.PositionSpoofData
		if Floor == "OldHotel" or Floor == "Fools" then
			local SpoofOffset = Toggles.PositionSpoof.Value and Functions.GetNearestEntity() and 200 or Toggles.FigureGodmode.Value and Functions.GetNearestFigure() and 200 or 0
			Globals.SpoofOffset = SpoofOffset
			if SpoofOffset ~= 0 then
				local Data = Globals.FoolsSpoof
				if not Data or Data.Root ~= RootPart then
					local Parts = Globals.GetPositionSpoofParts()
					local Offsets = {}
					for _, Part in ipairs(Parts) do
						Offsets[Part] = Part.Position - RootPart.Position
					end
					Data = { Root = RootPart, Parts = Parts, Offsets = Offsets }
					Globals.FoolsSpoof = Data
				end
				local CollisionPos = RootPart.Position + Vector3.new(0, SpoofOffset, 0)
				for _, Part in ipairs(Data.Parts) do
					if Part.Parent and Part.Position ~= CollisionPos then Part.Position = CollisionPos end
				end
			else
				if Globals.FoolsSpoof then Globals.RestoreFoolsSpoof() end
				local CollisionPos = RootPart.Position
				if Collision.Position ~= CollisionPos then Collision.Position = CollisionPos end
			end
			if Collision.CanCollide then Collision.CanCollide = false end
			if Floor == "Fools" then
				if Collision.CollisionCrouch.CanCollide then Collision.CollisionCrouch.CanCollide = false end
				if CollisionClone.CollisionCrouch.CanCollide then CollisionClone.CollisionCrouch.CanCollide = false end
			end
			local RootCollide = not (Toggles.NoclipToggle.Value or Toggles.VelocityManipulationToggle.Value)
			if RootPart.CanCollide ~= RootCollide then RootPart.CanCollide = RootCollide end
		else
			if Globals.FoolsSpoof then Globals.RestoreFoolsSpoof() end
			if Collision.CanCollide then Collision.CanCollide = false end
			local CollisionCrouch = Collision:FindFirstChild("CollisionCrouch")
			local CloneCrouch = CollisionClone:FindFirstChild("CollisionCrouch")
			if CollisionCrouch and CollisionCrouch.CanCollide then CollisionCrouch.CanCollide = false end

			if CloneCrouch then
				local IsCrouch = Functions.IsCrouching()
				local NoCollide = Toggles.NoclipToggle.Value or Toggles.VelocityManipulationToggle.Value
				local CloneCollide = not (NoCollide or IsCrouch)
				local CrouchCollide = not (NoCollide or not IsCrouch)
				if CollisionClone.CanCollide ~= CloneCollide then CollisionClone.CanCollide = CloneCollide end
				if CloneCrouch.CanCollide ~= CrouchCollide then CloneCrouch.CanCollide = CrouchCollide end
			else
				local RootCollide = not (Toggles.NoclipToggle.Value or Toggles.VelocityManipulationToggle.Value)
				if RootPart.CanCollide ~= RootCollide then RootPart.CanCollide = RootCollide end
			end

			if SpoofData and SpoofData.Root == RootPart then
				Globals.UpdatePositionSpoofParts(SpoofData)
				if CollisionCrouch and CloneCrouch and CloneCrouch.CollisionGroup ~= CollisionCrouch.CollisionGroup then
					CloneCrouch.CollisionGroup = CollisionCrouch.CollisionGroup
				end
				if CloneCrouch then
					local CloneCrouchPos = RootPart.Position + Vector3.new(0, SpoofData.Drop - 1.596, 0)
					if CloneCrouch.Position ~= CloneCrouchPos then CloneCrouch.Position = CloneCrouchPos end
				end
			else
				local CollisionPos = RootPart.Position + Vector3.new(0, 0.18, 0)
				if Collision.Position ~= CollisionPos then Collision.Position = CollisionPos end
				if CollisionPart.Position ~= CollisionPos then CollisionPart.Position = CollisionPos end

				if CollisionCrouch and CloneCrouch then
					local CrouchPos = RootPart.Position + Vector3.new(0, -0.982, 0)
					if CollisionCrouch.Position ~= CrouchPos then CollisionCrouch.Position = CrouchPos end
					if CloneCrouch.CollisionGroup ~= CollisionCrouch.CollisionGroup then CloneCrouch.CollisionGroup = CollisionCrouch.CollisionGroup end
				end
				if CloneCrouch then
					local CloneCrouchPos = RootPart.Position + Vector3.new(0, -0.982, 0)
					if CloneCrouch.Position ~= CloneCrouchPos then CloneCrouch.Position = CloneCrouchPos end
				end
			end
		end

		local LowerTorsoRoot = Character:FindFirstChild("LowerTorso") and Character.LowerTorso:FindFirstChild("Root")
		if LowerTorsoRoot and Globals.OriginalC1 then
			if SpoofData and SpoofData.Root == RootPart then
				LowerTorsoRoot.C1 = Globals.OriginalC1 * CFrame.new(0, -SpoofData.Drop, 0)
			else
				LowerTorsoRoot.C1 = Globals.OriginalC1
			end
		end

		if CollisionClone.CollisionGroup ~= Collision.CollisionGroup then CollisionClone.CollisionGroup = Collision.CollisionGroup end
		local CollisionCloneY
		if Floor == "OldHotel" or Floor == "Fools" then
			CollisionCloneY = Globals.SpoofOffset or 0
		elseif SpoofData and SpoofData.Root == RootPart then
			CollisionCloneY = SpoofData.Drop - 0.596
		else
			CollisionCloneY = 0.18
		end
		local CollisionClonePos = RootPart.Position + Vector3.new(0, CollisionCloneY, 0)
		if CollisionClone.Position ~= CollisionClonePos then CollisionClone.Position = CollisionClonePos end

		local VelocityManipulation = Toggles.VelocityManipulationToggle.Value
		local ManipulationMode = Options.VelocityManipulationMode.Value
		if VelocityManipulation and ManipulationMode == "Velocity" then
			if Globals.ManipulateBody.Parent ~= RootPart then Globals.ManipulateBody.Parent = RootPart end
			Globals.ManipulateBody.Velocity = RootPart.CFrame.LookVector * 2.25
		elseif Globals.ManipulateBody.Parent ~= nil then
			Globals.ManipulateBody.Parent = nil
		end

		if VelocityManipulation and ManipulationMode == "Pivot" and Floor ~= "Fools" and Floor ~= "OldHotel" then
			Character:PivotTo(Camera:GetPivot() * CFrame.new(0, 0, 2560))
		end

		if Toggles.FlyToggle.Value then
			if Globals.FlyBody.Parent ~= RootPart then Globals.FlyBody.Parent = RootPart end
			Globals.FlyBody.Velocity = Functions.GetFlyVelocity() * Options.FlySpeed.Value
		elseif Globals.FlyBody.Parent ~= nil then
			Globals.FlyBody.Parent = nil
		end

		local DoEyesBypass = (Toggles.BypassEyes.Value and Globals.IsEyes) or (Toggles.BypassLookman.Value and Globals.IsLookman)
		if DoEyesBypass then
			if Floor == "Fools" or Floor == "OldHotel" then
				RemotesFolder.MotorReplication:FireServer(0, (Globals.SpoofOffset == 200 and 65 or -65), 0, false)
			else
				RemotesFolder.MotorReplication:FireServer(-650)
			end
		end

		if CrouchRemote and CrouchRemote.Parent and tick() - Globals.LastCrouchFire > 0.1 then
			local IsCrouch = Functions.IsCrouching()
			if Toggles.CrouchSpoof.Value or Toggles.PositionSpoof.Value then IsCrouch = true end
			CrouchRemote:FireServer(IsCrouch, true)
			Globals.LastCrouchFire = tick()
		end

		if tick() - Globals.LastAnimationCheck > 0.1 then
			local Sliding = false
			for _, Anim in Humanoid:GetPlayingAnimationTracks() do
				if Anim.Name == "Slide" then Sliding = true break end
			end
			Globals.Sliding = Sliding
			Globals.LastAnimationCheck = tick()
		end

		if Character:GetAttribute("Sliding") ~= Globals.Sliding then Character:SetAttribute("Sliding", Globals.Sliding) end
		local Crouching = Functions.IsCrouching()
		if Character:GetAttribute("Crouching") ~= Crouching then
			Character:SetAttribute("Crouching", Crouching)
		end

		if Toggles.ThirdPersonToggle.Value then
			local TPOffset = CFrame.new(Options.ThirdPersonOffsetX.Value, Options.ThirdPersonOffsetY.Value, Options.ThirdPersonOffsetZ.Value)
			if Toggles.ThirdPersonWallCheck.Value then
				RayParams.FilterDescendantsInstances = { Character }
				local Direction = (Camera.CFrame * TPOffset).Position - Camera.CFrame.Position
				local WallResult = Services.Workspace:Spherecast(Camera.CFrame.Position, 0.2, Direction, RayParams)
				if WallResult and WallResult.Instance.CanCollide then
					local NewPos = Camera.CFrame.Position + Direction.Unit * WallResult.Distance
					Camera.CFrame = CFrame.new(NewPos, NewPos + Camera.CFrame.LookVector)
				else
					Camera.CFrame = Camera.CFrame * TPOffset
				end
			else
				Camera.CFrame = Camera.CFrame * TPOffset
			end
		end

		local ThirdPersonVisible = Toggles.ThirdPersonToggle.Value
		if ThirdPersonVisible ~= LastThirdPersonVisible then
			LastThirdPersonVisible = ThirdPersonVisible
			local Alpha = ThirdPersonVisible and 0 or 1
			for _, Part in Globals.ThirdPersonParts do
				if Part.Transparency ~= Alpha then Part.Transparency = Alpha end
				if Part.LocalTransparencyModifier ~= Alpha then Part.LocalTransparencyModifier = Alpha end
			end
		end

		if Globals.SpectateEntity and Toggles.AutoClosetToggle.Value and Toggles.SpectateEntityToggle.Value then
			local Entity = Globals.SpectateEntity

			local CamPosition
			if Options.SpecateEntityMode.Value == "Player to Entity" then
				CamPosition = CFrame.lookAt(Character.Head.Position, Entity.PrimaryPart.Position)
			else
				CamPosition = CFrame.lookAt(Entity.PrimaryPart.Position, Character.Head.Position)
			end

			Camera.CFrame = CamPosition
		end

		if Toggles.FOVToggle.Value then
			local TargetFOV = Functions.IsPromptInteracting() and 70 or Options.FieldOfView.Value
			if Main_Game then
				if Main_Game.fovtarget ~= TargetFOV then Main_Game.fovtarget = TargetFOV end
			elseif Camera.FieldOfView ~= TargetFOV then
				Camera.FieldOfView = TargetFOV
			end
			FOVWasApplied = true
		elseif FOVWasApplied then
			FOVWasApplied = false
			if Main_Game then
				if Main_Game.fovtarget ~= 70 then Main_Game.fovtarget = 70 end
			elseif Camera.FieldOfView ~= 70 then
				Camera.FieldOfView = 70
			end
		end

		if Toggles.RemoveClosetDelay.Value
			and Humanoid.MoveDirection ~= Vector3.zero
			and (CollisionPart.Anchored or RootPart.Anchored)
			and Character:GetAttribute("AnimatingClient") ~= true
			and Character:GetAttribute("Hiding") == true
		then
			RemotesFolder.CamLock:FireServer()
		end

		if LocalPlayer:GetAttribute("Alive") ~= true and Now - LastDeadScan >= 0.1 then
			LastDeadScan = Now
			local ClosestPlayer = { Distance = math.huge, Object = nil }
			for _, Player in Services.Players:GetPlayers() do
				if Player.Character and Player ~= LocalPlayer then
					local Root = Player.Character:FindFirstChild("HumanoidRootPart")
					if Root then
						local D = (Camera.CFrame.Position - Root.Position).Magnitude
						if D < ClosestPlayer.Distance then
							ClosestPlayer.Distance = D
							ClosestPlayer.Object = Player
						end
					end
				end
			end
			if ClosestPlayer.Object then
				LocalPlayer:SetAttribute("CurrentRoom", ClosestPlayer.Object:GetAttribute("CurrentRoom"))
			end
		end
	end)

	task.wait(1)
	if Unloading or Generation ~= CharacterHandleGeneration or NewCharacter ~= LocalPlayer.Character or not NewCharacter.Parent then return end
	if Toggles.PositionSpoof.Value then SetPositionSpoof(true) end

	local Jam = Globals.MainUI.Initiator.Main_Game.Health:FindFirstChild("Jam")
	if Jam and Toggles.RemoveJamminMusic.Value then
		Jam.Volume = 0
		Globals.JamMuffle.Enabled = false
	end
end

Functions.HandleHidingTransparency = function(Model)
	local Parts = {}
	for _, Part in Model:GetDescendants() do
		if Part:IsA("BasePart") then
			Part:SetAttribute("Transparency_Old", Part.Transparency)
			table.insert(Parts, Part)
		end
		if Part.Name == "HiddenPlayer" then
			local HideConn = Part:GetPropertyChangedSignal("Value"):Connect(function()
				for _, P in Parts do
					if P:GetAttribute("Transparency_Old") then
						Services.TweenService:Create(P, TweenInfo.new(0.25, Enum.EasingStyle.Linear), {
							Transparency = (Part.Value == Character and Toggles.TransparentHidingSpotsToggle.Value)
								and Options.TransparentHidingSpotsSlider.Value
								or P:GetAttribute("Transparency_Old")
						}):Play()
					end
				end
			end)
			table.insert(Connections, HideConn)
			Model.Destroying:Once(function()
				HideConn:Disconnect()
				local Pos = table.find(Connections, HideConn)
				if Pos then table.remove(Connections, Pos) end
			end)
		end
	end
end

local ObjectQueueGeneration = 0

Functions.HandleObject = function(Object)
	local Generation = ObjectQueueGeneration
	local function IsCurrentObjectWork()
		return not Unloading and Generation == ObjectQueueGeneration
			and typeof(Object) == "Instance" and Object:IsDescendantOf(Services.Workspace)
	end
	local function WaitForObjectChild(Parent, ChildName, Timeout)
		local Deadline = os.clock() + (Timeout or 5)
		while Parent and IsCurrentObjectWork() and (Parent == Object or Parent:IsDescendantOf(Object) or Object:IsDescendantOf(Parent)) and os.clock() < Deadline do
			local Child = Parent:FindFirstChild(ChildName)
			if Child then return Child end
			task.wait(0.1)
		end
	end
	if not IsCurrentObjectWork() then return end
	local Room = Object
	while Room and Room.Parent ~= CurrentRooms do
		Room = Room.Parent
	end
	if Room and Room.Parent == CurrentRooms then
		Object:SetAttribute("ParentRoom", tonumber(Room.Name))
	end

	if Object.Parent == CurrentRooms then
		local FiredampVal = Object:GetAttribute("Firedamp")
		Object:SetAttribute("Firedamp_Old", FiredampVal ~= nil and FiredampVal or false)
		if Toggles.DisableFiredampEffect.Value then
			Object:SetAttribute("Firedamp", false)
		end
	end

	local Name = Object.Name

	if Name == "KeyObtain" then
		task.spawn(function()
			task.wait(0.5)
			if IsCurrentObjectWork() and Object.Parent then
				if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Door Key", Color = Options.ObjectiveESPColor.Value }, true) end
				TrackObject(Objects.Objectives, Object)
			end
		end)
	elseif Name == "ElectricalKeyObtain" then
		task.spawn(function()
			task.wait(0.5)
			if IsCurrentObjectWork() and Object.Parent then
				if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Electrical Key", Color = Options.ObjectiveESPColor.Value }, true) end
				TrackObject(Objects.Objectives, Object)
			end
		end)
	elseif Name == "TimerLever" then
		task.spawn(function()
			task.wait(0.5)
			if IsCurrentObjectWork() and Object.Parent then
				Object:SetAttribute("AddTime", Object.TakeTimer.TextLabel.Text == "01:00" and 60 or 30)
				if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Time Lever [+" .. Object:GetAttribute("AddTime") .. "s]", Color = Options.ObjectiveESPColor.Value }, true) end
				local Main = Object:WaitForChild("Main", 5)
				if not IsCurrentObjectWork() or not Main then return end
				Main.SoundToPlay.Played:Once(function()
					Functions.RemoveESP(Object)
					Functions.BlacklistESP(Object)
				end)
				TrackObject(Objects.Objectives, Object)
			end
		end)
	elseif Name == "DepotHalloween" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Candy Magic", Color = Options.ObjectiveESPColor.Value }, true) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "StairwellLockpickDoor" then
		if Toggles.MiscESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Garage Door", Color = Options.MiscESPColor.Value }, true) end
		TrackObject(Objects.Misc, Object)
	elseif Name == "Mirror" then
		if Toggles.MiscESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Mirror", Color = Options.MiscESPColor.Value }, true) end
		TrackObject(Objects.Misc, Object)
	elseif Name == "StairwellFireAlarm" then
		if Toggles.MiscESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Fire Alarm", Color = Options.MiscESPColor.Value }, true) end
		TrackObject(Objects.Misc, Object)
	elseif Name == "ShoppingCart" then
		if Toggles.MiscESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Shopping Cart", Color = Options.MiscESPColor.Value }, true) end
		TrackObject(Objects.Misc, Object)
	elseif Name == "StairwellScrapper" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Scrapper", Color = Options.ObjectiveESPColor.Value }, true) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "ArchivesPackageDeposit" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Package Deposit", Color = Options.ObjectiveESPColor.Value }, true) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "Cellar" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Cellar", Color = Options.ObjectiveESPColor.Value }, true) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "ArchivesFihTank" then
		if Toggles.MiscESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Fih Tank", Color = Options.MiscESPColor.Value }, true) end
		TrackObject(Objects.Misc, Object)
	elseif Name == "LiveHintBook" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Hint Book", Color = Options.ObjectiveESPColor.Value }, true) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "LiveBreakerPolePickup" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Fuse Breaker", Color = Options.ObjectiveESPColor.Value }, true) end
		for _, Child in Object:GetChildren() do
			if Child.Name == "ActivateEventPrompt" and (Child.MaxActivationDistance == 5 or Child:GetAttribute("MaxActivationDistance_Old") == 5) then
				Child:Destroy()
			end
		end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "LibraryHintPaper" or Name == "PickupItem" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Hint Paper", Color = Options.ObjectiveESPColor.Value }, true) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "MinesAnchor" then
		local Sign = WaitForObjectChild(Object, "Sign")
		local SignLabel = Sign and Sign:FindFirstChild("TextLabel")
		if Toggles.ObjectiveESPToggle.Value and SignLabel then Functions.AddESP({ Object = Object, Text = "Anchor [" .. SignLabel.Text .. "]", Color = Options.ObjectiveESPColor.Value }, true) end
		Object:GetAttributeChangedSignal("Activated"):Once(function()
			Functions.RemoveESP(Object)
			Functions.BlacklistESP(Object)
		end)
		TrackObject(Objects.Objectives, Object)
	elseif Name == "WaterPump" then
		local Wheel = WaitForObjectChild(Object, "Wheel")
		if not Wheel then return false end
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Wheel, Text = "Water Pump", Color = Options.ObjectiveESPColor.Value }, true) end
		Wheel.Sound.Played:Once(function()
			Object:SetAttribute("Abysall_Completed", true)

			Functions.RemoveESP(Wheel)
			Functions.BlacklistESP(Wheel)
		end)
		TrackObject(Objects.Objectives, Object)
	elseif Name == "CringlePresent" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Present", Color = Options.ObjectiveESPColor.Value }, true) end
		local ToolProp = WaitForObjectChild(Object, "ToolProp")
		local Highlight = ToolProp and ToolProp:FindFirstChild("Highlight")
		if Highlight then Highlight:Destroy() end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "LeverForGate" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gate Lever", Color = Options.ObjectiveESPColor.Value }, true) end
		local Main = WaitForObjectChild(Object, "Main")
		local Sound = Main and Main:FindFirstChild("SoundToPlay")
		if Sound then Sound.Played:Once(function()
			Functions.RemoveESP(Object)
			Functions.BlacklistESP(Object)
		end) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "VineGuillotine" then
		local Lever = Object:FindFirstChild("Lever")
		if Toggles.ObjectiveESPToggle.Value and Lever then Functions.AddESP({ Object = Lever, Text = "Vine Lever", Color = Options.ObjectiveESPColor.Value }, true) end
		local ActivatePrompt = Lever and WaitForObjectChild(Lever, "ActivateEventPrompt")
		if ActivatePrompt then ActivatePrompt:GetAttributeChangedSignal("Interactions"):Once(function()
			Functions.RemoveESP(Object)
			Functions.BlacklistESP(Object)
		end) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "MandrakeLive" then
		if Toggles.ObjectiveESPToggle.Value and Options.EntityESPOptions.Value["Mandrake Hole"] then Functions.AddESP({ Object = Object.Hole, Text = "Mandrake Hole", Color = Options.EntityESPColor.Value }, true) end
		TrackObject(Objects.Entities, Object.Hole)
	elseif Name == "MinesGenerator" then
		task.spawn(function()
			task.wait(0.75)
			if IsCurrentObjectWork() and Object.Parent then
				if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Generator", Color = Options.ObjectiveESPColor.Value }, true) end
				local Lever = Object:WaitForChild("Lever", 5)
				if not IsCurrentObjectWork() or not Lever then return end
				Lever.Sound.Played:Once(function()
					Functions.RemoveESP(Object)
					Functions.BlacklistESP(Object)
				end)
				TrackObject(Objects.Objectives, Object)
			end
		end)
	elseif Name == "FuseObtain" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Generator Fuse", Color = Options.ObjectiveESPColor.Value }, true) end
		local Hitbox = WaitForObjectChild(Object, "Hitbox")
		local FuseModel = Hitbox and Hitbox:FindFirstChild("FuseModel")
		if FuseModel then FuseModel:GetPropertyChangedSignal("LocalTransparencyModifier"):Once(function()
			Functions.RemoveESP(Object)
			Functions.BlacklistESP(Object)
		end) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "MinesGateButton" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gate Button", Color = Options.ObjectiveESPColor.Value }, true) end
		local MinesGate = Object.Parent and WaitForObjectChild(Object.Parent, "MinesGate")
		local GateMain = MinesGate and MinesGate:FindFirstChild("Main")
		local SoundOpen = GateMain and GateMain:FindFirstChild("SoundOpen")
		if SoundOpen then SoundOpen.Played:Once(function()
			Functions.RemoveESP(Object)
			Functions.BlacklistESP(Object)
		end) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "GardenGateButton" then
		if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gate Button", Color = Options.ObjectiveESPColor.Value }, true) end
		local GardenGate = Object.Parent and WaitForObjectChild(Object.Parent, "GardenGate")
		local Collision = GardenGate and GardenGate:FindFirstChild("Collision")
		local Sound = Collision and Collision:FindFirstChild("Sound")
		if Sound then Sound.Played:Once(function()
			Functions.RemoveESP(Object)
			Functions.BlacklistESP(Object)
		end) end
		TrackObject(Objects.Objectives, Object)
	elseif Name == "Ladder" then
		if Toggles.LadderESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Ladder", Color = Options.LadderESPColor.Value }, true) end
		TrackObject(Objects.Ladders, Object)
	elseif Name == "Door" and Object.Parent and tonumber(Object.Parent.Name) then
		local DoorParts = {}
		for _, Child in Object:GetChildren() do
			if Child.Name == "Door" and Child:IsA("BasePart") then
				table.insert(DoorParts, Child)
			end
		end

		if #DoorParts == 2 then
			local HighlightModel = Instance.new("Model", Object)
			HighlightModel.Name = "HighlightModel"
			Instance.new("Humanoid", HighlightModel).Name = "HighlightHumanoid"
			HighlightModel:SetAttribute("ParentRoom", tonumber(Object.Parent.Name))

			for _, DoorPart in DoorParts do
				local HP = Instance.new("Part", HighlightModel)
				HP.Transparency = 0.999
				HP.Size = DoorPart.Size
				HP.CanCollide = false
				HP.CFrame = DoorPart.CFrame
				HP.Name = "HighlightPart"
				HP.Material = Enum.Material.Plastic
				HP:SetAttribute("ParentRoom", tonumber(Object.Parent.Name))
				local W = Instance.new("WeldConstraint", HP)
				W.Part0 = HP W.Part1 = DoorPart W.Enabled = true
			end
			TrackObject(Objects.Doors, HighlightModel)
			if Toggles.DoorESPToggle.Value then ApplyDoorEsp(HighlightModel, Object, Floor, Options.DoorESPColor.Value, Functions.AddESP, Functions.RemoveESP) end
		else
			local Root = WaitForObjectChild(Object, "Door")
			if not Root then return false end
			local HP = Instance.new("Part", Object)
			HP.Transparency = 0.999
			HP.Size = Root.Size
			HP.CanCollide = false
			HP.CFrame = Root.CFrame
			HP.Name = "HighlightPart"
			HP.Material = Enum.Material.Plastic
			HP:SetAttribute("ParentRoom", tonumber(Object.Parent.Name))
			local W = Instance.new("WeldConstraint", HP)
			W.Part0 = HP W.Part1 = Root W.Enabled = true
			Instance.new("Humanoid", Object).Name = "HighlightHumanoid"
			TrackObject(Objects.Doors, HP)
			if Toggles.DoorESPToggle.Value then ApplyDoorEsp(HP, Object, Floor, Options.DoorESPColor.Value, Functions.AddESP, Functions.RemoveESP) end
		end

		local LastDoorFire = tick()
		local DoorConn = Services.RunService.Heartbeat:Connect(function()
			if not Toggles.DoorReachToggle.Value and not Functions.GetMinecart() then return end
			if tick() - LastDoorFire <= 0.1 then return end
			local Door = Object:FindFirstChild("Door")
			local ClientOpen = Object:FindFirstChild("ClientOpen")
			if Door and ClientOpen and LocalPlayer:DistanceFromCharacter(Door.Position) < 75 then
				ClientOpen:FireServer()
				LastDoorFire = tick()
			end
		end)
		Object.Destroying:Once(function()
			DoorConn:Disconnect()
		end)
		local Door = WaitForObjectChild(Object, "Door")
		local Open = Door and WaitForObjectChild(Door, "Open")
		if not Open then
			DoorConn:Disconnect()
			return
		end
		Open.Played:Once(function()
			DoorConn:Disconnect()
		end)
		table.insert(Connections, DoorConn)

	elseif Name == "PathLights" then
		local PreviousNode = nil
		local ObjectsToHighlight = {}
		local PLConn = Object.ChildAdded:Connect(function(Child)
			table.insert(ObjectsToHighlight, Child)
		end)
		for _, Child in Object:GetChildren() do
			table.insert(ObjectsToHighlight, Child)
		end

		local function CreateSeekNode(Light)
			if Light.Name ~= "SeekGuidingLight" or Light:GetAttribute("Highlighted") then return end
			Light:SetAttribute("Highlighted", true)

			local NewNode = Instance.new("Part")
			NewNode.Size = Vector3.one
			NewNode.Transparency = 1
			NewNode.Parent = Globals.SeekNodesFolder
			NewNode.Anchored = true
			NewNode.CFrame = Light.CFrame
			NewNode.CanCollide = false
			NewNode.Name = "SeekLightNode"

			local PrevNode2 = PreviousNode or NewNode
			PreviousNode = NewNode

			local Beam = Instance.new("Beam")
			Beam.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Options.ShowSeekPathColor.Value), ColorSequenceKeypoint.new(1, Options.ShowSeekPathColor.Value) })
			Beam.FaceCamera = true
			Beam.Width0 = 0.2
			Beam.Width1 = 0.2
			Beam.Brightness = 10
			Beam.LightInfluence = 0
			Beam.LightEmission = 0
			Beam.Enabled = true
			local Vis = Toggles.ShowSeekPathToggle.Value and 0 or 1
			Beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, Vis), NumberSequenceKeypoint.new(1, Vis) })
			Beam.Parent = Globals.SeekNodesFolder
			local A0 = Instance.new("Attachment", NewNode)
			local A1 = Instance.new("Attachment", PrevNode2)
			Beam.Attachment0 = A0
			Beam.Attachment1 = A1
			TrackObject(Objects.SeekHighlights, Beam)
			Light:Destroy()
		end

		task.spawn(function()
			while IsCurrentObjectWork() do
				task.wait()
				if not IsCurrentObjectWork() then break end
				local Light = table.remove(ObjectsToHighlight, 1)
				if Light then CreateSeekNode(Light) end
			end
		end)

		table.insert(Connections, PLConn)
		TrackObject(Objects.PathLights, Object)
		Object.Destroying:Once(function() PLConn:Disconnect() end)
	elseif Name == "SeekMovingNewClone" then
		local Connection = Object.Destroying:Connect(function()
			for _, Folder in pairs(Objects.PathLights) do
				Folder:ClearAllChildren()
			end
			Globals.SeekNodesFolder:ClearAllChildren()
		end)
		table.insert(Connections, Connection)
	elseif Name == "Bridge" then
		for _, Child in Object:GetChildren() do
			if Child.Name == "PlayerBarrier" and Child.Size.Y == 2.75 and (Child.Rotation.X == 0 or Child.Rotation.X == 180) then
				local NewBridge = Child:Clone()
				NewBridge.CFrame = NewBridge.CFrame * CFrame.new(0, 0, -5)
				NewBridge.Name = Abysall.ESPLibrary:GenerateRandomString()
				NewBridge.Size = Vector3.new(NewBridge.Size.X, NewBridge.Size.Y, 11)
				NewBridge.Parent = Object
				NewBridge.CanCollide = Toggles.BypassSeekObstructions.Value
				NewBridge.Color = Color3.fromRGB(0, 255, 255)
				NewBridge.Transparency = Toggles.BypassSeekObstructions.Value and 0 or 1
				NewBridge.Material = Enum.Material.ForceField
				TrackObject(Objects.SeekBridges, NewBridge)
			end
			task.wait()
			if not IsCurrentObjectWork() then break end
		end
    elseif Name == "MinecartRig" then
        Globals.Minecart = Object
	elseif Name == "RunnerNodes" then
		local function IsBehind(Part1, Part2)
			local P1 = (Part1.CFrame + Part1.CFrame.LookVector).Position
			local P2 = (Part1.CFrame + Part1.CFrame.LookVector * -1).Position
			return (P1 - Part2.Position).Magnitude > (P2 - Part2.Position).Magnitude
		end
		local function GetDirection(Part1, Part2)
			local RightDist = Part1.CFrame.RightVector:Dot(Part1.Position - Part2.Position)
			if RightDist > 0.5    then return IsBehind(Part1, Part2) and "Right" or "Left" end
			if RightDist < -0.5   then return IsBehind(Part1, Part2) and "Left" or "Right" end
			return "Straight"
		end
		local function GetClosestNode(Node)
			local Best, BestDist = nil, math.huge
			local NodeID2 = tonumber(Node.Name:split("MinecartNode")[2])
			for _, OtherNode in Object:GetChildren() do
				local OtherID = tonumber(OtherNode.Name:split("MinecartNode")[2])
				if OtherNode ~= Node and OtherID and NodeID2 and OtherID > NodeID2 then
					local D = (Node.Position - OtherNode.Position).Magnitude
					if D < BestDist and OtherNode:GetAttribute("DistanceBlacklist") ~= true then
						BestDist = D Best = OtherNode
					end
				end
			end
			return Best
		end

		for _, Node in Object:GetChildren() do
			local NodeID = tonumber(Node.Name:split("MinecartNode")[2])
			if Node:GetAttribute("DeathType") then Node:SetAttribute("DistanceBlacklist", true) end
			for I = 1, 20 do
				local NextNode = NodeID and Object:FindFirstChild("MinecartNode" .. NodeID + I)
				if NextNode and NextNode:GetAttribute("DeathType") ~= nil then
					Node:SetAttribute("DistanceBlacklist", true)
				end
			end
			local PrevNode3 = NodeID and Object:FindFirstChild("MinecartNode" .. NodeID - 1)
			if PrevNode3 and PrevNode3:GetAttribute("ForceConnect") then
				Node:SetAttribute("DistanceBlacklist", nil)
			end
			task.wait()
		end

		for _, Node in Object:GetChildren() do
			if Node:GetAttribute("ForceConnect") then
				local NextNode = GetClosestNode(Node)
				if NextNode then
					Node:SetAttribute("Turn", GetDirection(Node, NextNode))
					TrackObject(Objects.SeekNodes, Node)
				end
			end
			task.wait()
		end

	elseif Name == "EyestalkEndCutscene" then
		Object.Name = "_EyestalkEndCutscene"
	elseif Name == "DuckBoard" then
		TrackObject(Objects.SeekDuckBoards, Object)
	elseif HidingSpotLabels[Name] or string.find(string.lower(Name), "hidingspot") then
		local Label = HidingSpotLabels[Name] or (string.find(string.lower(Name), "hidingspot") and "Hiding Spot" or nil)
		if Label and Toggles.HidingSpotESPToggle.Value then Functions.AddESP({ Object = Object, Text = Label, Color = Options.HidingSpotESPColor.Value }, true) end
		Functions.HandleHidingTransparency(Object)
		TrackObject(Objects.HidingSpots, Object)
	elseif Object:FindFirstChild("HidingPrompt") or Object:FindFirstChild("HidePrompt") then
		Functions.HandleHidingTransparency(Object)
		TrackObject(Objects.HidingSpots, Object)
	elseif Name == "Lava" then
		if Toggles.BypassKillbricks.Value then Object.CanTouch = false end
		TrackObject(Objects.Obstructions, Object)
	elseif Name == "ScaryWall" then
		for _, Part in Object:GetDescendants() do
			if Part:IsA("BasePart") then
				Part.CanTouch = not Toggles.BypassSeekingWall.Value
				Part.CanCollide = not Toggles.BypassSeekingWall.Value

                local Connection1 = Part:GetPropertyChangedSignal("CanTouch"):Connect(function()
                    if Part.CanTouch == Toggles.BypassSeekingWall.Value then
                        Part.CanTouch = not Toggles.BypassSeekingWall.Value
                    end
                end)
                local Connection2 = Part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                    if Part.CanCollide == Toggles.BypassSeekingWall.Value then
                        Part.CanCollide = not Toggles.BypassSeekingWall.Value
                    end
                end)

                table.insert(Connections, Connection1)
                table.insert(Connections, Connection2)
            end
		end
		TrackObject(Objects.Obstructions, Object)
	elseif Name == "ChestBox" or Name == "ChestBoxLocked" then
		if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = Object:GetAttribute("Locked") and "Locked Chest" or "Chest", Color = Options.ChestESPColor.Value }, true) end
		TrackObject(Objects.Chests, Object)
	elseif Name == "Toolbox" or Name == "Toolbox_Locked" then
		if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = Object:GetAttribute("Locked") and "Locked Toolbox" or "Toolbox", Color = Options.ChestESPColor.Value }, true) end
		TrackObject(Objects.Chests, Object)
	elseif Name == "Chest_Vine" then
		if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Vine Chest", Color = Options.ChestESPColor.Value }, true) end
		TrackObject(Objects.Chests, Object)
	elseif Name == "Toolshed_Small" then
		if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Toolshed", Color = Options.ChestESPColor.Value }, true) end
		TrackObject(Objects.Chests, Object)
	elseif Name == "Locker_Small_Locked" then
		if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Locked Item Locker", Color = Options.ChestESPColor.Value }, true) end
		TrackObject(Objects.Chests, Object)
	elseif Name == "MouseHole" then
		if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Mouse", Color = Options.ChestESPColor.Value }, true) end
		TrackObject(Objects.Chests, Object)
	elseif ItemNames[Name] and Object:FindFirstChild("ModulePrompt") then
		if Toggles.ItemESPToggle.Value then Functions.AddESP({ Object = Object, Text = ItemNames[Name], Color = Options.ItemESPColor.Value }, Object:GetAttribute("ParentRoom") ~= nil) end
		if Name == "LotusHolder" or Name == "LotusPetalPickup" then
			local LotusTransparencyConnection = Object.Handle:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
				Abysall.ESPLibrary:RemoveESP(Object)
				Functions.BlacklistESP(Object)
			end)
			table.insert(Connections, LotusTransparencyConnection)
		end

		if Toggles.NotifyItemsToggle.Value and Options.NotifyItemList.Value[ItemNames[Name]] and Object.Parent.Name ~= "Drops" then
			if Toggles.NotifyItemsShowDistance.Value then
				Functions.Notify({ Title = "Item '" .. ItemNames[Name] .. "' has spawned.", Body = "It is '" .. math.round(LocalPlayer:DistanceFromCharacter(Object.PrimaryPart.Position)) .. "' studs away from you." })
			else
				Functions.Notify({ Title = "Item '" .. ItemNames[Name] .. "' has spawned."})
			end
		end

		TrackObject(Objects.Items, Object)
	elseif Name == "Green_Herb" then
		if Toggles.ItemESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Green Herb", Color = Options.ItemESPColor.Value }, true) end
		TrackObject(Objects.Items, Object)
	elseif Name == "GoldPile" and Object:GetAttribute("GoldValue") then
		if Toggles.CurrencyESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gold Pile [" .. Object:GetAttribute("GoldValue") .. "]", Color = Options.CurrencyESPColor.Value }, true) end
		TrackObject(Objects.Currency, Object)
	elseif Name == "StardustPickup" then
		if Toggles.CurrencyESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Stardust Pile", Color = Options.CurrencyESPColor.Value }, true) end
		TrackObject(Objects.Currency, Object)
	elseif Name == "GiggleCeiling" then
		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Giggle"] then Functions.AddESP({ Object = Object, Text = "Giggle", Color = Options.EntityESPColor.Value }, true) end
		if Toggles.BypassGiggle.Value then
			local Hitbox = WaitForObjectChild(Object, "Hitbox")
			if Hitbox then Hitbox.CanTouch = false end
		end
		TrackObject(Objects.Entities, Object)
	elseif Name == "GloomPile" then
		if Toggles.BypassGloombatEggs.Value then
			for _, Part in Object:GetDescendants() do
				if Part:IsA("BasePart") then Part.CanTouch = false
				end
			end
		end
		local Connection = Object.DescendantAdded:Connect(function(Part)
			if Part:IsA("BasePart") then Part.CanTouch = false end
		end)

		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Gloombat Eggs"] then
			Functions.AddESP({ Object = Object, Text = "Gloombat Eggs", Color = Options.EntityESPColor.Value })
		end

		table.insert(Connections, Connection)
		TrackObject(Objects.Entities, Object)
	elseif Name == "TriggerEventCollision" and Functions.CheckCompatability({"firetouchinterest"}) then
		if (Floor == "Fools" or Floor == "OldHotel") and Toggles.RemoveSeekTrigger.Value then
			task.spawn(function()
				while IsCurrentObjectWork() and Object:IsDescendantOf(game) do
					for _, Part in Object:GetChildren() do
						if not IsCurrentObjectWork() then return end
						if Part:IsA("BasePart") then
							Abysall.Environment.firetouchinterest(RootPart, Part, 0)
							task.wait()
							if not IsCurrentObjectWork() or not Part.Parent then return end
							Abysall.Environment.firetouchinterest(RootPart, Part, 1)
						end
					end
					task.wait()
				end
			end)
		end
		TrackObject(Objects.EventTriggers, Object)
	elseif Name == "DoorFake" or Name == "FakeDoor" then
		if Object.Parent and Object:FindFirstChild("Hidden") then
			if Toggles.BypassDupe.Value then
				local Hidden = WaitForObjectChild(Object, "Hidden")
				if Hidden then Hidden.CanTouch = false end
				local Lock = Object:FindFirstChild("Lock")
				if Lock and Lock:FindFirstChild("UnlockPrompt") then Lock.UnlockPrompt.Enabled = false end
			end
			if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Dupe"] then
				Functions.AddESP({ Object = Object, Text = "Dupe", Color = Options.EntityESPColor.Value }, true)
			end
			TrackObject(Objects.Entities, Object)
		end
	elseif Name == "SideroomSpace" then
		if Toggles.BypassVacuum.Value then
			local Collision = WaitForObjectChild(Object, "Collision")
			if Collision then Collision.CanCollide = true Collision.CanTouch = false end
		end
		TrackObject(Objects.Entities, Object)
	elseif Name == "Snare" then
		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Snare"] then Functions.AddESP({ Object = Object, Text = "Snare", Color = Options.EntityESPColor.Value }, true) end
		for _, Part in Object:GetDescendants() do
			if Part:IsA("BasePart") then Part.CanTouch = not Toggles.BypassSnare.Value end
		end
		local Connection = Object.DescendantAdded:Connect(function(Part)
			if Part:IsA("BasePart") then Part.CanTouch = not Toggles.BypassSnare.Value end
		end)
		table.insert(Connections, Connection)
		TrackObject(Objects.Entities, Object)

		local SnareModel = Object:FindFirstChild("Snare")
		if SnareModel then
			local Roots = WaitForObjectChild(SnareModel, "Roots")
			local SnareBase = WaitForObjectChild(SnareModel, "SnareBase")
			if Roots then Roots.Transparency = 1 end
			if SnareBase then SnareBase.Transparency = 1 end
		end
		if Object:FindFirstChild("Void") then
			Object.Void.Transparency = 0
			Object.Void.Color = Color3.fromRGB(76, 67, 55)
		end
	elseif Name == "Seek_Arm" or Name == "ChandelierObstruction" then
		for _, Part in Object:GetDescendants() do
			if Part:IsA("BasePart") then
				Part.CanTouch = not Toggles.BypassSeekObstructions.Value
				TrackObject(Objects.SeekObstructions, Part)
			end
		end
	elseif Name == "SeekFloodline" then
		Object.CanCollide = Toggles.BypassSeekObstructions.Value
		local FloodConn = Object:GetPropertyChangedSignal("CanCollide"):Connect(function()
			if Object.CanCollide ~= Toggles.BypassSeekObstructions.Value then
				Object.CanCollide = Toggles.BypassSeekObstructions.Value
			end
		end)
		Object.Destroying:Once(function() FloodConn:Disconnect() end)
		TrackObject(Objects.SeekObstructions, Object)
	elseif Object:GetAttribute("RawName") and Object:GetAttribute("RawName"):find("Halt") or Object:GetAttribute("Shade") == true then
		if Toggles.NotifyEntities.Value and Options.EntityList.Value["Halt"] then
			Functions.Notify({ Title = "Entity 'Halt' will spawn in the next room.", Image = EntityIcons["Halt"] })
			if Toggles.EntityChatToggle.Value then Functions.SendChat("Halt next room!") end
		end
		local HaltLogConn
		HaltLogConn = Services.LogService.MessageOut:Connect(function(Message)
			if Message == "client teleporting" then
				if Globals.AnticheatDisabled then
					Globals.AnticheatDisabled = false
					Functions.Notify({ Title = "The anticheat has been re-enabled.", Body = "Interact with a ladder to disable it again." })
				end
				HaltLogConn:Disconnect()
			end
		end)
		table.insert(Connections, HaltLogConn)
	elseif Name == "BananaPeel" then
		if Toggles.BypassBanana.Value then Object.CanTouch = false end
		TrackObject(Objects.Entities, Object)
	elseif Name == "JeffTheKiller" then
		if Toggles.BypassJeff.Value then
			for _, Part in Object:GetDescendants() do
				if Part:IsA("BasePart") then Part.CanCollide = false Part.CanTouch = false end
			end
			local EntityHumanoid = WaitForObjectChild(Object, "Humanoid")
			if EntityHumanoid then EntityHumanoid.Health = 0 end
		end
	elseif Name == "GrumbleRig" then
		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Grumble"] then Functions.AddESP({ Object = Object, Text = "Grumble", Color = Options.EntityESPColor.Value }, true) end
		TrackObject(Objects.Entities, Object)
	elseif Name == "LiveEntityBramble" then
		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Bramble"] then Functions.AddESP({ Object = Object, Text = "Bramble", Color = Options.EntityESPColor.Value }, true) end
		TrackObject(Objects.Entities, Object)
	elseif Name == "Groundskeeper" then
		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Groundskeeper"] then Functions.AddESP({ Object = Object, Text = "Groundskeeper", Color = Options.EntityESPColor.Value }, true) end
		if Toggles.NotifyEntities.Value and Options.EntityList.Value["Groundskeeper"] then
			local ED = Entities["Groundskeeper"]
			Functions.Notify({ Title = ED.NotifyMessage.Title, Body = ED.NotifyMessage.Body, Image = EntityIcons["Groundskeeper"] })
		end
		TrackObject(Objects.Entities, Object)
	elseif Name == "Figure" or Name == "FigureRig" or Name == "FigureRagdoll" then
		for _, Part in Object:GetDescendants() do
			if Part:IsA("BasePart") then
				Part.CanTouch = false
			end
		end
		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Figure"] then Functions.AddESP({ Object = Object, Text = "Figure", Color = Options.EntityESPColor.Value }, true) end
		TrackObject(Objects.Entities, Object)
		if Toggles.RemoveFigure.Value and Functions.CheckCompatability({"isnetworkowner"}) then
			if Floor == "Mines" then
				for _, Part in Object:GetDescendants() do
					if Part:IsA("BasePart") then
						task.spawn(function()
							if IsCurrentObjectWork() and Abysall.Environment.isnetworkowner(Part) then
								Part.Position = Vector3.new(-49999, -49999, -49999)
							end
						end)
					end
				end
			elseif Floor == "OldHotel" or Floor == "Fools" then
				local InitialRoomCount = #CurrentRooms:GetChildren()
				while IsCurrentObjectWork() and #CurrentRooms:GetChildren() <= InitialRoomCount do task.wait(0.1) end
				if not IsCurrentObjectWork() then return end
				for _, Part in Object:GetDescendants() do
					if Part:IsA("BasePart") then
						Part.CanCollide = false
						task.spawn(function()
							while IsCurrentObjectWork() and Part.Parent and Abysall.Environment.isnetworkowner(Part) do
								Part.Position = Vector3.new(math.random(-29999,29999), math.random(-29999,29999), math.random(-29999,29999))
								task.wait()
							end
						end)
					end
				end
			end
		end
	elseif (Name == "ThingToOpen" or Name == "MovingDoor") and (Floor == "Fools" or Floor == "OldHotel")
		or Name == "Wax_Door" and Floor == "Fools"
	then
		Object:SetAttribute("OriginalPosition", Object:GetPivot())
		local ToggleMap = { ThingToOpen = "RemoveBasementGate", MovingDoor = "RemovePaintingsDoor", Wax_Door = "RemoveSkeletonDoor" }
		if ToggleMap[Name] and Toggles[ToggleMap[Name]].Value then
			Object:PivotTo(CFrame.new(-10000, -10000, -10000))
		end
		TrackObject(Objects.Obstructions, Object)
	elseif Name == "ElevatorBreaker" then
		if Toggles.AutoBreakerBox.Value and not Globals.BreakerBoxNotified then
			Functions.Notify({ Title = "Interact with the breaker box.", Body = "It will be automatically solved." })
			Globals.BreakerBoxNotified = true
		end
		local SurfaceGui = WaitForObjectChild(Object, "SurfaceGui")
		local Frame = SurfaceGui and SurfaceGui:FindFirstChild("Frame")
		local Code = Frame and Frame:FindFirstChild("Code")
		if not Code then return end
		Connections.BreakerConnection = Code:GetPropertyChangedSignal("Text"):Connect(function()
			if Toggles.AutoBreakerBox.Value then
				if not Globals.BreakerBoxStartNotified and (Floor == "Fools" or Floor == "OldHotel") then
					Functions.Notify({ Title = "Attempting to solve the breaker box.", Body = "Please wait." })
					Globals.BreakerBoxStartNotified = true
				end
				RemotesFolder.EBF:FireServer()
			end
			Globals.BreakerBoxInteracted = true
		end)
	elseif Name == "ElevatorCar" then
		local ElevConn = Object.DescendantAdded:Connect(function(Desc)
			if Toggles.AutoBreakerBox.Value and Desc.Name == "TouchInterest" and not Globals.BreakerBoxFinishedNotified then
				Functions.Notify({ Title = "Successfully solved the breaker box.", Body = "Try going to the elevator!" })
				Globals.BreakerBoxFinishedNotified = true
			end
		end)
		Object.Destroying:Once(function() ElevConn:Disconnect() end)
	elseif Object.ClassName == "ProximityPrompt" and not Object:GetAttribute("FakePrompt") then
		if Object:HasTag("DisableWhenEnabledOnClient") then Object:RemoveTag("DisableWhenEnabledOnClient") end

		Object:SetAttribute("HoldDuration_Old", Object.HoldDuration)
		Object:SetAttribute("RequiresLineOfSight_Old", Object.RequiresLineOfSight)
		Object:SetAttribute("MaxActivationDistance_Old", Object.MaxActivationDistance)

		if Toggles.InstantPrompts.Value    then Object.HoldDuration = 0 end
		if Toggles.PromptClip.Value        then Object.RequiresLineOfSight = false end
		Object.MaxActivationDistance = Object:GetAttribute("MaxActivationDistance_Old") * Options.PromptReachSlider.Value

		local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }

		if Functions.CheckCompatability({"fireproximityprompt"}) and Floor ~= "OldHotel" and Floor ~= "Fools" then
			local OriginalParent = Object.Parent
			local IsLockPrompt = OriginalParent and (
				(LockPromptNames[Object.Name] and OriginalParent.Name ~= "Handle" and OriginalParent.Name ~= "LockHolder")
				or OriginalParent:GetAttribute("Locked") == true
				or (OriginalParent.Parent and OriginalParent.Parent.Name == "Locker_Small_Locked" and Object.Name == "ActivateEventPrompt")
			)

			if IsLockPrompt then
				local FakePrompt = Object:Clone()
				FakePrompt:SetAttribute("FakePrompt", true)
				task.wait()
				if not Object.Parent or Object.Parent ~= OriginalParent or not OriginalParent:IsDescendantOf(Services.Workspace) then
					FakePrompt:Destroy()
				else
					FakePrompt.Parent = OriginalParent
					FakePrompt:SetAttribute("HoldDuration_Old", Object:GetAttribute("HoldDuration_Old"))
					FakePrompt:SetAttribute("RequiresLineOfSight_Old", Object:GetAttribute("RequiresLineOfSight_Old"))
					FakePrompt:SetAttribute("MaxActivationDistance_Old", Object:GetAttribute("MaxActivationDistance_Old"))
					FakePrompt.HoldDuration = Object.HoldDuration
					FakePrompt.RequiresLineOfSight = Object.RequiresLineOfSight
					FakePrompt.MaxActivationDistance = Object.MaxActivationDistance
					if Toggles.InstantPrompts.Value then FakePrompt.HoldDuration = 0 end
					if Toggles.PromptClip.Value then FakePrompt.RequiresLineOfSight = false end
					FakePrompt.MaxActivationDistance = (FakePrompt:GetAttribute("MaxActivationDistance_Old") or FakePrompt.MaxActivationDistance) * Options.PromptReachSlider.Value

					FakePrompts[FakePrompt] = Object
					FakePromptParents[FakePrompt] = OriginalParent
					local Moved = pcall(function() Object.Parent = Globals.PromptContainer end)
					if not Moved then
						FakePrompts[FakePrompt] = nil
						FakePromptParents[FakePrompt] = nil
						FakePrompt:Destroy()
					else
						local FPEnabledConn
						local function CleanupFake(Restore)
							if FPEnabledConn then FPEnabledConn:Disconnect() FPEnabledConn = nil end
							if Restore and Object.Parent and FakePrompt.Parent then
								pcall(function() Object.Parent = FakePrompt.Parent end)
							end
							FakePrompts[FakePrompt] = nil
							FakePromptParents[FakePrompt] = nil
							if FakePrompt.Parent then FakePrompt:Destroy() end
						end
						FPEnabledConn = Object:GetPropertyChangedSignal("Enabled"):Connect(function()
							if FakePrompt.Parent then FakePrompt.Enabled = Object.Enabled end
						end)
						Object:GetPropertyChangedSignal("ActionText"):Once(function() CleanupFake(true) end)
						Object.Destroying:Once(function() CleanupFake(false) end)
						table.insert(Connections, FPEnabledConn)
						TrackObject(Objects.Prompts, FakePrompt)
						FakePrompt.Enabled = false
						task.wait()
						if FakePrompt.Parent and Object.Parent then FakePrompt.Enabled = Object.Enabled end
					end
				end
			end
		end
		TrackObject(Objects.Prompts, Object)
	elseif Name == "Padlock" then
		local LastPadlockFire = 0
		local PadlockConn = Services.RunService.Heartbeat:Connect(function()
			if Unloading then return end
			if not Toggles.AutoUnlockPadlockToggle.Value and not Toggles.AutoLibraryGuessCode.Value then return end
			local Now = os.clock()
			if Now - LastPadlockFire < 0.1 then return end
			if not Object.PrimaryPart then return end
			if Toggles.AutoUnlockPadlockToggle.Value then
				local Distance = LocalPlayer:DistanceFromCharacter(Object.PrimaryPart.Position)
				local Code = Functions.GetLibraryCode()
				if Code and tonumber(Code) and Distance < Options.AutoUnlockPadlockSlider.Value then
					RemotesFolder.PL:FireServer(Code)
					LastPadlockFire = Now
				end
			end
			if Toggles.AutoLibraryGuessCode.Value and LatestRoom.Value == 50 then
				local Code = Functions.GetRandomCode()
				if Code then
					RemotesFolder.PL:FireServer(Code)
					LastPadlockFire = Now
				end
			end
		end)
		table.insert(Connections, PadlockConn)
		Object.Destroying:Once(function()
			PadlockConn:Disconnect()
			local Position = table.find(Connections, PadlockConn)
			if Position then table.remove(Connections, Position) end
		end)
	end
end

Connections.PromptAnimationFixer1 = Services.ProximityPromptService.PromptButtonHoldBegan:Connect(function(Object)
	if typeof(Object) ~= "Instance" or not Object:IsA("ProximityPrompt") or not Object.Parent or not Object:GetAttribute("FakePrompt") then return end
	local Prompt = Object
	local OriginalParent = Prompt.Parent
	local ParentName = OriginalParent.Name
	local Grandparent = OriginalParent.Parent
	local function IsAttached()
		return Prompt.Parent == OriginalParent and Prompt:IsDescendantOf(Services.Workspace)
	end
	local ToolNames = { "Lockpick","Shears","SkeletonKey","Key","GeneratorFuse","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
	local AnimateToolNames = { "Lockpick","Shears","SkeletonKey","Key","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
	local Tool
	for _, N in ToolNames do Tool = Character:FindFirstChild(N) if Tool then break end end

	local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }
	local IsLockPrompt = LockPromptNames[Prompt.Name]
		or OriginalParent:GetAttribute("Locked") == true
		or (Grandparent and Grandparent.Name == "Locker_Small_Locked" and Prompt.Name == "ActivateEventPrompt")
	if IsLockPrompt then
		if Options.AutoInteractIgnoreList.Value["Locks"] then return end
		local KeyItems = { "Key","GeneratorFuse","KeyBackdoor","KeyElectrical","KeyIron","Lockpick","SkeletonKey","Shears","Multitool" }
		local OffhandKeyItems = { "Key","GeneratorFuse","KeyElectrical","KeyIron" }
		local HasKey = false
		for _, K in KeyItems do if Functions.HasItem(K, true) then HasKey = true break end end
		if not IsAttached() then return end
		for _, K in OffhandKeyItems do if Functions.HasItem(K) then HasKey = true break end end
		if not HasKey or not IsAttached() then return end
	end

	if (ParentName == "CuttableVines" or ParentName == "Chest_Vine" or ParentName == "Cellar") and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) then return end
	if not IsAttached() then return end
	if ParentName == "SkullLock" and not Functions.HasItem("SkeletonKey", true) then return end
	if not IsAttached() then return end
	if (ParentName == "Lock1" or ParentName == "Lock2") and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) then return end
	if not IsAttached() then return end
	if Functions.HasItem("Shears", true) and IsLockPrompt and ParentName ~= "CuttableVines" and ParentName ~= "Chest_Vine" and ParentName ~= "Cellar" then return end
	if not IsAttached() then return end

	if Tool and table.find(AnimateToolNames, Tool.Name) and Globals.UseAnimation and Globals.UseAnimationBreak then
		Globals.UseAnimationBreak:Stop()
		Globals.UseAnimation:Stop()
		Globals.UseAnimation:Play()
		if Tool.Name == "Shears" then
			local Handle = Tool:FindFirstChild("Handle")
			local Sound = Handle and Handle:FindFirstChild("sound_prompt")
			if Sound and Sound:IsA("Sound") then Sound:Play() end
		end
	end
end)

do
local PreviousObjectQueue = Globals.ObjectQueue
Globals.ObjectQueue = {}
local ObjectQueueHead = 1
local ObjectQueueTail = 0
local ObjectQueueWorkers = 0
local ObjectQueueWorkerLimit = 2
local QueuedObjects = setmetatable({}, { __mode = "k" })
local ProcessedObjects = setmetatable({}, { __mode = "k" })
local ObjectRetryCounts = setmetatable({}, { __mode = "k" })

local AllowedInstances = {
	Lava=true, GoldPile=true, KeyObtain=true, Drakobloxxer=true, FuseObtain=true,
	MinesGenerator=true, JeffTheKiller=true, Snare=true, FakeDoor=true, DoorFake=true, SideroomSpace=true,
	ChestBox=true, ChestBoxLocked=true, Chest_Vine=true, Locker_Small_Locked=true, Toolbox=true,
	Toolbox_Locked=true, Wardrobe=true, ["Wardrobe-FOOLS26"]=true, Toolshed=true, Toolshed_Small=true,
	Bed=true, MinesAnchor=true, Double_Bed=true, RetroWardrobe=true, Backdoor_Wardrobe=true,
	Rooms_Locker=true, Rooms_Locker_Fridge=true, Locker_Large=true, FigureRig=true, FigureRagdoll=true,
	TimerLever=true, Lever=true, Seek_Arm=true, ChandelierObstruction=true, ScaryWall=true, Ladder=true,
	CircularVent=true, Dumpster=true, SquareGrate=true, TriggerEventCollision=true, GrumbleRig=true,
	GiggleCeiling=true, MinesGateButton=true, ElectricalKeyObtain=true, LibraryHintPaper=true,
	WaterPump=true, CringlePresent=true, Wheel=true, PickupItem=true, LiveHintBook=true,
	LiveBreakerPolePickup=true, LeverForGate=true, GloomPile=true, SeekFloodline=true, Door=true,
	Green_Herb=true, Bridge=true, MouseHole=true, BananaPeel=true, NannerPeel=true, PowerupPad=true,
	IndustrialGate=true, CollisionFloor=true, ElevatorCar=true, Wax_Door=true, ThingToOpen=true,
	MovingDoor=true, StardustPickup=true, Hole=true, Groundskeeper=true, MandrakeLive=true,
	GardenGateButton=true, LotusPetalPickup=true, VineGuillotine=true, LiveEntityBramble=true, ArchivesFihTank=true,
	RiftSpawn=true, ElevatorBreaker=true, RunnerNodes=true, PathLights=true, DuckBoard=true,
	Padlock=true, EyestalkEndCutscene=true, MinecartRig=true, SeekMovingNewClone=true, Cellar=true, ArchivesPackageDeposit=true, StairwellScrapper=true,
	StairwellFireAlarm=true, ShoppingCart=true, Mirror=true, StairwellLockpickDoor=true, DepotHalloween=true
}

local function IsQueueObjectEligible(Object)
	if typeof(Object) ~= "Instance" or not Object.Parent then return false end
	local Name = Object.Name
	local Eligible = AllowedInstances[Name] == true
		or Object.ClassName == "ProximityPrompt"
		or Object.Parent == CurrentRooms
		or ItemNames[Name] ~= nil
	if not Eligible and typeof(Name) == "string" then
		Eligible = string.find(string.lower(Name), "hidingspot") ~= nil
	end
	if not Eligible then return false end
	if not Object:IsDescendantOf(Services.Workspace) then return false end
	if TimeShowerClone and Object:IsDescendantOf(TimeShowerClone) then return false end
	return true
end

local function EnqueueObject(Object)
	if Unloading or not IsQueueObjectEligible(Object) or QueuedObjects[Object] or ProcessedObjects[Object] then return end
	ObjectQueueTail += 1
	Globals.ObjectQueue[ObjectQueueTail] = Object
	QueuedObjects[Object] = true
end

Functions.QueueObject = EnqueueObject

if type(PreviousObjectQueue) == "table" then
	local PreviousIndices = {}
	for Index, Object in pairs(PreviousObjectQueue) do
		if type(Index) == "number" and Index > 0 and Index % 1 == 0 and Object ~= nil then
			table.insert(PreviousIndices, Index)
		end
	end
	table.sort(PreviousIndices)
	for _, Index in ipairs(PreviousIndices) do
		EnqueueObject(PreviousObjectQueue[Index])
	end
end

local function DequeueObject()
	if ObjectQueueHead > ObjectQueueTail then
		ObjectQueueHead = 1
		ObjectQueueTail = 0
		return nil
	end

	local Object = Globals.ObjectQueue[ObjectQueueHead]
	Globals.ObjectQueue[ObjectQueueHead] = nil
	ObjectQueueHead += 1

	if ObjectQueueHead > ObjectQueueTail then
		ObjectQueueHead = 1
		ObjectQueueTail = 0
	end
	return Object
end

Globals.QueueDone = true
Connections.QueueConnection = Services.RunService.Heartbeat:Connect(function()
  if Unloading or ObjectQueueWorkers >= ObjectQueueWorkerLimit then return end
  local Object = DequeueObject()
  if not Object then return end
  if not IsQueueObjectEligible(Object) then
    QueuedObjects[Object] = nil
    return
  end
  ObjectQueueWorkers += 1
  local Generation = ObjectQueueGeneration
  task.spawn(function()
    local Success, Result = pcall(Functions.HandleObject, Object)
    if Generation == ObjectQueueGeneration and not Unloading then
      QueuedObjects[Object] = nil
      if Success and Result ~= false then
        ProcessedObjects[Object] = true
        ObjectRetryCounts[Object] = nil
      elseif Success then
        local Attempts = (ObjectRetryCounts[Object] or 0) + 1
        ObjectRetryCounts[Object] = Attempts
        if Attempts <= 3 then
          task.delay(1, function()
            if not Unloading and Generation == ObjectQueueGeneration and IsQueueObjectEligible(Object) then
              EnqueueObject(Object)
            else
              ObjectRetryCounts[Object] = nil
            end
          end)
        else
          warn("[Abysall Hub] Object processing abandoned after retries: " .. Object:GetFullName())
          ObjectRetryCounts[Object] = nil
          ProcessedObjects[Object] = true
        end
      else
        warn("[Abysall Hub] Object processing failed: " .. tostring(Result))
        ProcessedObjects[Object] = true
        ObjectRetryCounts[Object] = nil
      end
    end
    ObjectQueueWorkers = math.max(0, ObjectQueueWorkers - 1)
  end)
end)

Connections.InstanceHandler = Services.Workspace.DescendantAdded:Connect(function(Object)
  if not Unloading then Functions.QueueObject(Object) end
end)

for _, Object in Services.Workspace:GetDescendants() do
  Functions.QueueObject(Object)
end

Functions.CleanupObjectQueue = function()
	ObjectQueueGeneration += 1
	table.clear(ObjectRetryCounts)
	table.clear(Globals.ObjectQueue)
	ObjectQueueHead, ObjectQueueTail = 1, 0
end
end

for _, Player in Services.Players:GetPlayers() do
	if Player ~= LocalPlayer then
		if Player.Character and Toggles.PlayerESPToggle.Value then
			Functions.AddESP({ Object = Player.Character, Text = Player.Name, Color = Options.PlayerESPColor.Value })
		end
		local CharConn = Player.CharacterAdded:Connect(function(NewCharacter)
			if Toggles.PlayerESPToggle.Value then
				Functions.AddESP({ Object = NewCharacter, Text = Player.Name, Color = Options.PlayerESPColor.Value })
			end
		end)
		local DeadConn = Player:GetAttributeChangedSignal("Alive"):Connect(function()
			if Player:GetAttribute("Alive") ~= true and Player.Character then
				Functions.RemoveESP(Player.Character)
			end
		end)
		table.insert(Connections, CharConn)
		table.insert(Connections, DeadConn)
		Player.Destroying:Once(function()
			CharConn:Disconnect()
			DeadConn:Disconnect()
		end)
	end
end

Connections.PlayerHandler = Services.Players.PlayerAdded:Connect(function(Player)
	if Player == LocalPlayer then return end
	if Player.Character and Toggles.PlayerESPToggle.Value then
		Functions.AddESP({ Object = Player.Character, Text = Player.Name, Color = Options.PlayerESPColor.Value })
	end
	local CharConn = Player.CharacterAdded:Connect(function(NewCharacter)
		if Toggles.PlayerESPToggle.Value then
			Functions.AddESP({ Object = NewCharacter, Text = Player.Name, Color = Options.PlayerESPColor.Value })
		end
	end)
	local DeadConn = Player:GetAttributeChangedSignal("Alive"):Connect(function()
		if Player:GetAttribute("Alive") ~= true and Player.Character then
			Functions.RemoveESP(Player.Character)
		end
	end)
	table.insert(Connections, CharConn)
	table.insert(Connections, DeadConn)
	Player.Destroying:Once(function()
		CharConn:Disconnect()
		DeadConn:Disconnect()
	end)
end)

do
local PromptsToFire = {}
local PromptQueueHead, PromptQueueTail = 1, 0
local PromptQueued = setmetatable({}, { __mode = "k" })
local PromptCooldown = {}

-- Prompts
local envFire = Abysall and Abysall.Environment and Abysall.Environment.fireproximityprompt
Functions.FirePrompt = envFire
Functions.ForceFirePrompt = envFire
if not Functions.FirePrompt then
	Functions.FirePrompt = function(Prompt)
		if Unloading or typeof(Prompt) ~= "Instance" or not Prompt:IsA("ProximityPrompt") or not Prompt.Parent
			or not IsPromptInWorkspaceOrContainer(Prompt)
			or PromptCooldown[Prompt] or PromptQueued[Prompt] or not Camera
		then return end
		PromptQueueTail += 1
		PromptsToFire[PromptQueueTail] = Prompt
		PromptQueued[Prompt] = true
	end
	Functions.ForceFirePrompt = Functions.FirePrompt

	task.spawn(function()
		while not Unloading do
			task.wait()
			if Unloading then break end
			if PromptQueueHead > PromptQueueTail then
				PromptsToFire = {}
				PromptQueueHead, PromptQueueTail = 1, 0
				continue
			end
			local Prompt = PromptsToFire[PromptQueueHead]
			PromptsToFire[PromptQueueHead] = nil
			PromptQueueHead += 1
			PromptQueued[Prompt] = nil
			if typeof(Prompt) ~= "Instance" or not Prompt:IsA("ProximityPrompt") or not Prompt.Parent
				or not IsPromptInWorkspaceOrContainer(Prompt)
			then continue end
			PromptCooldown[Prompt] = true

			local OldDist, OldEnable, OldParent, OldHold, OldLOS
			local TempPart, ShownConn, FiredConn
			local Mutated = false
			local ok, err = xpcall(function()
				OldDist = Prompt.MaxActivationDistance
				OldEnable = Prompt.Enabled
				OldParent = Prompt.Parent
				OldHold = Prompt.HoldDuration
				OldLOS = Prompt.RequiresLineOfSight
				if not OldParent then return end

				TempPart = Instance.new("Part")
				TempPart.CanCollide = false
				TempPart.CanQuery = false
				TempPart.CanTouch = false
				TempPart.Anchored = true
				TempPart.Transparency = 1
				TempPart.Size = Vector3.new(0.001, 0.001, 0.001)
				local CurrentCamera = Camera
				if not CurrentCamera then return end
				TempPart.Position = CurrentCamera.CFrame:ToWorldSpace(CFrame.new(0, 0, -0.1)).Position
				TempPart.Parent = Services.Workspace

				Mutated = true
				Prompt.MaxActivationDistance = 99999
				Prompt.Enabled = true
				Prompt.HoldDuration = 0
				Prompt.RequiresLineOfSight = false
				Prompt.Parent = TempPart

				local Shown, Fired = false, false
				ShownConn = Services.ProximityPromptService.PromptShown:Connect(function(P)
					if P == Prompt then Shown = true end
				end)
				FiredConn = Prompt.Triggered:Connect(function() Fired = true end)

				local T1 = 0
				while not Shown and T1 < 5 and Prompt.Parent and not Unloading do T1 += 1 task.wait() end
				local T2 = 0
				while not Fired and T2 < 5 and Prompt.Parent and not Unloading do
					if Unloading then break end
					Prompt:InputHoldBegin()
					Prompt:InputHoldEnd()
					T2 += 1
					task.wait()
				end
			end, debug.traceback)

			if ShownConn then ShownConn:Disconnect() end
			if FiredConn then FiredConn:Disconnect() end
			if Mutated and typeof(Prompt) == "Instance" then
				pcall(function()
					Prompt.MaxActivationDistance = OldDist
					Prompt.Enabled = OldEnable
					Prompt.HoldDuration = OldHold
					Prompt.RequiresLineOfSight = OldLOS
				end)
				if OldParent and OldParent.Parent then
					pcall(function() if Prompt.Parent then Prompt.Parent = OldParent end end)
				end
			end
			if TempPart and TempPart.Parent then TempPart:Destroy() end
			PromptCooldown[Prompt] = nil
			if not ok then warn("[Abysall] Prompt fallback failed: "..tostring(err)) end
		end
	end)
end


Functions.CleanupPromptQueue = function()
	table.clear(PromptsToFire)
	table.clear(PromptQueued)
	table.clear(PromptCooldown)
	PromptQueueHead, PromptQueueTail = 1, 0
end
end

local AutoInteractBlacklist = {
	HidePrompt=true, RiftPrompt=true, StarRiftPrompt=true, InteractPrompt=true, ClimbPrompt=true,
	DonatePrompt=true, DialoguePrompt=true, RevivePrompt=true, EnterPrompt=true, AnimatePrompt=true,
	ToolEventPrompt=true, Prompt=true, PropPrompt=true
}

local function GetHidingSpotModel(Prompt)
	if not Prompt or not Prompt.Parent then return false end
	local Model = Prompt.Parent
	while Model and not Model:IsA("Model") do
		Model = Model.Parent
	end
	if not Model then return nil end

	local Name = string.lower(Model.Name)
	if not string.find(Name, "hidingspot") and not string.find(Name, "hiding_spot") then
		return nil
	end
	return Model
end

local function HasHidePrompt(Model)
	return Model and (Model:FindFirstChild("HidePrompt") or Model:FindFirstChild("HidingPrompt")) ~= nil
end

local function IsHidingSpotPrompt(Prompt)
	if not Prompt or not Prompt.Parent then return false end
	if Prompt.Name ~= "HidePrompt" and Prompt.Name ~= "HidingPrompt" then return false end
	return HasHidePrompt(GetHidingSpotModel(Prompt))
end

local PROMPT_NAMES = {
	TrashcanPrompt = true, VendorPrompt = true, SeatPrompt = true, PortraitDupePrompt = true,
	LaptopPrompt = true, CartPrompt = true, ManualOpenPrompt = true, EntryPrompt = true, SinkPrompt = true
}
local PARENT_NAMES = {
	ArchivesStorageBox = true, Briefcase = true, SeatPart = true, MirrorTool = true, SecretLaptop = true,
	StairwellTerminal = true, CobblerFriendly = true, StairwellFireAlarm = true, ArchivesTerminal = true,
	StairwellScrapper = true, Keyboard = true, Faucet = true
}
local GRANDPARENT_NAMES = {
	ArchivesOfficeChair = true, ArchivesLargePrinter = true, StairwellFireAlarm = true, MeldChord = true
}

local function GetAncestor(InstanceObject, Depth)
	local Current = InstanceObject
	for _ = 1, Depth do
		if not Current then return nil end
		Current = Current.Parent
	end
	return Current
end

local function IsValidPrompt(Prompt)
	return typeof(Prompt) == "Instance"
		and Prompt:IsA("ProximityPrompt")
		and Prompt.Parent ~= nil
		and IsPromptInWorkspaceOrContainer(Prompt)
end

local function GetPromptParent(Prompt)
	if typeof(Prompt) ~= "Instance" or not Prompt:IsA("ProximityPrompt") then return nil end
	local Parent = Prompt.Parent
	if not Parent or not IsPromptInWorkspaceOrContainer(Prompt) then return nil end
	return Parent
end

local function GetPromptParentName(Prompt)
	local Parent = GetPromptParent(Prompt)
	return Parent and Parent.Name or nil
end

local function GetPromptAncestorName(Prompt, Depth)
	local Ancestor = Prompt
	for _ = 1, Depth do
		if not Ancestor then return nil end
		Ancestor = Ancestor.Parent
	end
	return Ancestor and Ancestor.Name or nil
end

local function IsExcludedPrompt(Prompt)
	if not IsValidPrompt(Prompt) then return true end
	if PROMPT_NAMES[Prompt.Name] then return true end
	local Parent = Prompt.Parent
	if not Parent or PARENT_NAMES[Parent.Name] then return true end
	local Grandparent = Parent.Parent
	if Grandparent and GRANDPARENT_NAMES[Grandparent.Name] then return true end
	local FourthAncestor = GetAncestor(Prompt, 4)
	return FourthAncestor ~= nil and FourthAncestor.Name == "CandyVault"
end

local function TriggerPromptInternal(Prompt)
	if IsExcludedPrompt(Prompt) then return end
	if Character:GetAttribute("Hiding") == true then return end
	local HidingSpot = GetHidingSpotModel(Prompt)
	if HidingSpot and Prompt.Name ~= "InteractPrompt" then return end
	local IsHidingSpotInteractPrompt = HidingSpot and Prompt.Name == "InteractPrompt"
	if AutoInteractBlacklist[Prompt.Name] and not IsHidingSpotPrompt(Prompt) and not IsHidingSpotInteractPrompt then return end
	if (Prompt.Name == "HidePrompt" or Prompt.Name == "HidingPrompt") and not IsHidingSpotPrompt(Prompt) then return end
	if (Prompt.Name == "HidePrompt" or Prompt.Name == "HidingPrompt" or IsHidingSpotPrompt(Prompt)) then
		if not Toggles.AutoClosetToggle.Value then return end
		local Entity = Functions.GetNearestEntity(true, Options.AutoClosetEntityList.Value)
		if not Entity then return end
		local EntityDistance = LocalPlayer:DistanceFromCharacter(Entity.PrimaryPart.Position)
		if EntityDistance > (EntityDistances[Entity.Name] or 150) then return end
	end
	local ParentName = GetPromptParentName(Prompt)
	if not ParentName then return end
	local ParentItem = Functions.HasItem(ParentName)
	if not IsValidPrompt(Prompt) then return end
	if ParentItem and ParentItem:GetAttribute("Durability") and ParentItem:GetAttribute("DurabilityMax")
		and ParentItem:GetAttribute("Durability") >= ParentItem:GetAttribute("DurabilityMax")
	then return end

	local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }
	local IsLockPrompt = LockPromptNames[Prompt.Name]
		or (GetPromptParent(Prompt) and GetPromptParent(Prompt):GetAttribute("Locked") == true)
		or (GetPromptAncestorName(Prompt, 2) == "Locker_Small_Locked" and Prompt.Name == "ActivateEventPrompt")

	if IsLockPrompt then
		if Options.AutoInteractIgnoreList.Value["Locks"] then return end
		local KeyItems = { "Key","GeneratorFuse","KeyBackdoor","KeyElectrical","KeyIron","Lockpick","SkeletonKey","Shears","Multitool" }
		local OffhandKeyItems = { "Key","GeneratorFuse","KeyElectrical","KeyIron" }
		local HasKey = false
		for _, K in KeyItems do if Functions.HasItem(K, true) then HasKey = true break end end
		for _, K in OffhandKeyItems do if Functions.HasItem(K) then HasKey = true break end end
		if not HasKey or not IsValidPrompt(Prompt) then return end
	end

	if not IsValidPrompt(Prompt) then return end
	if GetPromptParentName(Prompt) == "CuttableVines" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) or GetPromptParentName(Prompt) == "Chest_Vine" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) or GetPromptParentName(Prompt) == "Cellar" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) then return end
	if GetPromptParentName(Prompt) == "SkullLock" and not Functions.HasItem("SkeletonKey", true) then return end
	if GetPromptParentName(Prompt) == "Lock1" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) or GetPromptParentName(Prompt) == "Lock2" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) then return end
	if Functions.HasItem("Shears", true) and IsLockPrompt and GetPromptParentName(Prompt) ~= "CuttableVines" and GetPromptParentName(Prompt) ~= "Chest_Vine" and GetPromptParentName(Prompt) ~= "Cellar" then return end

	if GetPromptParentName(Prompt) == "GlitchCube" and Options.AutoInteractIgnoreList.Value["Glitch Fragments"] then return end

	if (GetPromptParentName(Prompt) == "KeyObtain" and (Functions.HasItem("Key") or Functions.HasItem("KeyBackdoor")))
		or (GetPromptParentName(Prompt) == "ElectricalKeyObtain" and Functions.HasItem("KeyElectrical"))
	then return end

	if Prompt:IsDescendantOf(Drops) and Options.AutoInteractIgnoreList.Value["Dropped Items"] then return end
	if GetPromptParentName(Prompt) == "TrackLever" then return end
	if Prompt.Name == "ActivateEventPrompt" and (Prompt.ActionText == "Close"
		or GetPromptParentName(Prompt) == "ElevatorBreaker"
		or GetPromptAncestorName(Prompt, 2) == "IndustrialGate")
	then return end
	if Prompt.Name == "ActivateEventPrompt" and (GetPromptParentName(Prompt) == "Padlock" or GetPromptParentName(Prompt) == "MinesAnchor") then return end
	if GetPromptParentName(Prompt) == "LeverForGate" and Prompt:GetAttribute("Interactions") then return end
	if GetPromptAncestorName(Prompt, 2) == "DoorFake" or GetPromptAncestorName(Prompt, 2) == "FakeDoor" then return end
	local PromptParent = GetPromptParent(Prompt)
	if not PromptParent then return end
	if PromptParent:GetAttribute("JeffShop") and Options.AutoInteractIgnoreList.Value["Jeff Items"] then return end
	if Prompt:GetAttribute("AutoInteractIgnore") then return end
	if Prompt.Name == "PushPrompt" and Options.AutoInteractIgnoreList.Value["Minecarts"] then return end
	if (GetPromptParentName(Prompt) == "GoldPile" or GetPromptParentName(Prompt) == "StardustPickup") and Options.AutoInteractIgnoreList.Value["Currency"] then return end

	if GetPromptParentName(Prompt) == "Bandage" then
		local BPack = Functions.HasItem("BandagePack")
		if Humanoid.Health >= Humanoid.MaxHealth and not BPack then return end
		if BPack and BPack:GetAttribute("Durability") >= BPack:GetAttribute("DurabilityMax") then return end
	end

	if GetPromptParentName(Prompt) == "Battery" then
		local Tool = Character:FindFirstChildOfClass("Tool")
		local BPack = Functions.HasItem("BatteryPack")
		if not Tool and not BPack then return end
		if Tool and Tool:GetAttribute("LightSource") then
			if Tool:GetAttribute("Durability") and Tool:GetAttribute("DurabilityMax")
				and Tool:GetAttribute("Durability") > Tool:GetAttribute("DurabilityMax")
			then return end
		elseif not BPack then
			return
		end
		if BPack and BPack:GetAttribute("Durability") >= BPack:GetAttribute("DurabilityMax") then return end
	end

	if Prompt.Name == "HerbPrompt" and IsHerbEffectActive() then return end

	if (GetPromptParentName(Prompt) == "LibraryHintPaper" or GetPromptParentName(Prompt) == "PickupItem") and (Functions.HasItem("LibraryHintPaper") or Functions.HasItem("LibraryHintPaperHard")) then return end
	if GetPromptParentName(Prompt) == "AlarmClock" and Functions.HasItem("AlarmClock") then return end
	if GetPromptParentName(Prompt) == "KeyObtainFake" or GetPromptParentName(Prompt) == "TithingPlate" then return end
	if GetPromptParentName(Prompt) == "StarBottle" then return end
	if GetPromptParentName(Prompt) == "PaperPlanePickup" or GetPromptParentName(Prompt) == "PaperPlane" then return end

	-- Prompt may have been removed while earlier checks yielded.
	if Unloading or not IsValidPrompt(Prompt) then return end
	Functions.FirePrompt(Prompt)
	if Floor == "OldHotel" then task.wait() end
end
do
local TriggeringPrompts = setmetatable({}, { __mode = "k" })
Functions.TriggerPrompt = function(Prompt)
	if Unloading or not IsValidPrompt(Prompt) or TriggeringPrompts[Prompt] then return end
	TriggeringPrompts[Prompt] = true
	local Ok, Err = xpcall(function() TriggerPromptInternal(Prompt) end, debug.traceback)
	TriggeringPrompts[Prompt] = nil
	if not Ok then warn("[Abysall] AutoInteract prompt failed: " .. tostring(Err)) end
end

local PromptDispatching = setmetatable({}, { __mode = "k" })
Globals.LastAutoInteractFire = os.clock()
Connections.AutoInteract = Services.RunService.Heartbeat:Connect(function()
  if Unloading then return end
  local Active = Toggles.AutoInteractToggle.Value or Options.AutoInteractKeybind:GetState()
  if not Active then return end
  local Now = os.clock()
  if Now - Globals.LastAutoInteractFire < 0.1 then return end
  Globals.LastAutoInteractFire = Now
  for _, Prompt in Objects.Prompts do
    if not IsValidPrompt(Prompt) then continue end
    local PromptParent = Prompt.Parent
    if PromptParent and (PromptParent:IsA("BasePart") or PromptParent:IsA("Model")) then
      local Position = PromptParent:IsA("BasePart") and PromptParent.Position or PromptParent:GetPivot().Position
      local Distance = LocalPlayer:DistanceFromCharacter(Position)
      local InRange = Distance <= Prompt.MaxActivationDistance
      if InRange and (Prompt.Enabled or Prompt.Name == "LongPushPrompt" or Prompt.Name == "BigPropPrompt") and not PromptDispatching[Prompt] then
        PromptDispatching[Prompt] = true
        task.spawn(function()
          pcall(Functions.TriggerPrompt, Prompt)
          PromptDispatching[Prompt] = nil
        end)
      end
    end
  end
end)


end

Connections.InfiniteItemsHandler = Services.ProximityPromptService.PromptTriggered:Connect(function(Object)
	if not IsValidPrompt(Object) or not Object:GetAttribute("FakePrompt") then return end
	local HandlerCharacter = Character
	local RealPrompt = FakePrompts[Object]
	if not HandlerCharacter or HandlerCharacter ~= LocalPlayer.Character or not IsValidPrompt(RealPrompt) then return end

	local ToolNames = { "Lockpick","Shears","SkeletonKey","Key","GeneratorFuse","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
	local AnimateToolNames = { "Lockpick","Shears","SkeletonKey","Key","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
	local Tool
	for _, N in ToolNames do Tool = HandlerCharacter:FindFirstChild(N) if Tool then break end end

	local Prompt = Object
	local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }
	local IsLockPrompt = LockPromptNames[Object.Name]
		or (Object.Parent and Object.Parent:GetAttribute("Locked") == true)
		or (Object.Parent and Object.Parent.Parent and Object.Parent.Parent.Name == "Locker_Small_Locked" and Object.Name == "ActivateEventPrompt")
	if IsLockPrompt then
		if Options.AutoInteractIgnoreList.Value["Locks"] then return end
		local KeyItems = { "Key","GeneratorFuse","KeyBackdoor","KeyElectrical","KeyIron","Lockpick","SkeletonKey","Shears","Multitool" }
		local OffhandKeyItems = { "Key","GeneratorFuse","KeyElectrical","KeyIron" }
		local HasKey = false
		for _, K in KeyItems do if Functions.HasItem(K, true) then HasKey = true break end end
		for _, K in OffhandKeyItems do if Functions.HasItem(K) then HasKey = true break end end
		if not HasKey or not IsValidPrompt(Prompt) then return end
	end

	if GetPromptParentName(Prompt) == "CuttableVines" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) or GetPromptParentName(Prompt) == "Chest_Vine" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) or GetPromptParentName(Prompt) == "Cellar" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) then return end
	if GetPromptParentName(Prompt) == "SkullLock" and not Functions.HasItem("SkeletonKey", true) then return end
	if GetPromptParentName(Prompt) == "Lock1" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) or GetPromptParentName(Prompt) == "Lock2" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) then return end
	if Functions.HasItem("Shears", true) and IsLockPrompt and GetPromptParentName(Prompt) ~= "CuttableVines" and GetPromptParentName(Prompt) ~= "Chest_Vine" and GetPromptParentName(Prompt) ~= "Cellar" then return end

	if not IsValidPrompt(Prompt) or FakePrompts[Object] ~= RealPrompt or HandlerCharacter ~= LocalPlayer.Character then return end
	if Tool and Tool.Parent == HandlerCharacter and table.find(AnimateToolNames, Tool.Name) and Globals.UseAnimation and Globals.UseAnimationBreak then
		Globals.UseAnimation:Stop()
		Globals.UseAnimationBreak:Stop()
		Globals.UseAnimationBreak:Play()
		if Tool.Name == "Shears" then
			local Handle = Tool:FindFirstChild("Handle")
			local Sound = Handle and Handle:FindFirstChild("sound_prompt")
			if Sound and Sound:IsA("Sound") then Sound:Play() end
		end
	end

	local AnyTool = HandlerCharacter:FindFirstChildOfClass("Tool")
	local ToolData = AnyTool and ItemNames[AnyTool.Name]
	if AnyTool and AnyTool.Parent == HandlerCharacter and ToolData and Toggles.InfiniteItemsToggle.Value and Options.InfiniteItemsList.Value[ToolData] then
		local HandlerDrops = Drops
		local DropRemote = RemotesFolder and RemotesFolder:FindFirstChild("DropItem")
		if not HandlerDrops or not DropRemote or not DropRemote:IsA("RemoteEvent") then return end
		HandlerDrops.ChildAdded:Once(function(NewTool)
			if not NewTool or not NewTool.Parent or HandlerCharacter ~= LocalPlayer.Character or HandlerDrops ~= Drops then return end
			local DroppedPrompt = NewTool:FindFirstChild("ModulePrompt")
			if IsValidPrompt(DroppedPrompt) then Functions.FirePrompt(DroppedPrompt) end
			if FakePrompts[Object] == RealPrompt and IsValidPrompt(RealPrompt) then Functions.FirePrompt(RealPrompt) end
		end)
		HandlerCharacter.ChildAdded:Once(function(NewTool)
			if HandlerCharacter ~= LocalPlayer.Character or NewTool.Parent ~= HandlerCharacter then return end
			if NewTool.Name == "Shears" then
				local Handle = NewTool:FindFirstChild("Handle")
				local Sound = Handle and Handle:FindFirstChild("sound_promptend")
				if Sound and Sound:IsA("Sound") then Sound:Play() end
			end
		end)
		if AnyTool.Parent == HandlerCharacter and HandlerCharacter == LocalPlayer.Character and FakePrompts[Object] == RealPrompt then
			DropRemote:FireServer(AnyTool)
		end
	else
		if FakePrompts[Object] == RealPrompt and IsValidPrompt(RealPrompt) then Functions.FirePrompt(RealPrompt) end
	end
end)

Connections.FloorReplicatedHandler = FloorReplicated.DescendantAdded:Connect(function(Object)
	if Object.Name == "GlitchScreech" then
		Modules.GlitchScreech = Object
		if Toggles.RemoveScreech.Value then Object.Name = "GlitchScreech_Disabled" end
	end
	if Object.Name:find("Jumpscare") and Object:IsA("ModuleScript")
		and not Object.Name:find("Eyestalk") and not Object.Name:find("Groundskeeper") and not Object.Name:find("Monument")
	then
		Object:SetAttribute("OriginalName", Object.Name)
		if Toggles.DisableEntityJumpscares.Value then Object.Name = Object.Name .. "_Disabled" end
		TrackObject(Objects.JumpscareModules, Object)
	end
end)

if FloorReplicated:FindFirstChild("DigitalTimer") then
	Connections.HasteTimerConnection = FloorReplicated.DigitalTimer:GetPropertyChangedSignal("Value"):Connect(function()
		if Toggles.NotifyHasteTime.Value then Functions.Caption(Functions.GetHasteTime(), true) end
	end)
end

Connections.FogHandler = Services.Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
	if Services.Lighting.FogEnd ~= 10000000 then
		Globals.OldFog = Services.Lighting.FogEnd
	end
	if Toggles.RemoveCameraFog.Value then
		Services.Lighting.FogEnd = 10000000
	end
end)

Connections.FogHandler2 = Services.Lighting.DescendantAdded:Connect(function(Object)
	if not Object:IsA("Atmosphere") then return end
	Object:SetAttribute("Density_Old", Object.Density)
	if Toggles.RemoveCameraFog.Value then Object.Density = 0 end

	local AtmoConn2 = Object:GetPropertyChangedSignal("Density"):Connect(function()
		if Object.Density ~= 0 then Object:SetAttribute("Density_Old", Object.Density) end
		if Toggles.RemoveCameraFog.Value then Object.Density = 0 end
	end)
	Object.Destroying:Once(function() AtmoConn2:Disconnect() end)
	table.insert(Connections, AtmoConn2)
	table.insert(Globals.FogInstances, Object)
end)

do
local RusherAliases = { Rush=true, Bash=true, Scribbles=true, DronesStampede=true, Ambush=true, Eyes=true, Lookman=true, Blitz=true, ["A-60"]=true, ["A-120"]=true, AR0xMBUSH=true, ["RNIUSHCG=="]=true, ["Custom Entity"]=true }

local function HandleEntitySpawnUnsafe(Entity)
	if not Entity or typeof(Entity) ~= "Instance" then return end

	local Model = Entity
	if Entity:IsA("Humanoid") then
		Model = Entity.Parent
	end
	if not Model or not Model:IsA("Model") then return end

	local EntityData = Entities[Model.Name]
	if not EntityData or Unloading then return end
	if Model:GetAttribute("Abysall_EntityHandled") then return end
	Model:SetAttribute("Abysall_EntityHandled", true)

	local PrimaryPartDeadline = os.clock() + 10
	while not Model.PrimaryPart and os.clock() < PrimaryPartDeadline do
		if Unloading or not Model:IsDescendantOf(Services.Workspace) then
			Model:SetAttribute("Abysall_EntityHandled", nil)
			return
		end
		for _, Child in Model:GetChildren() do
			if Child:IsA("BasePart") then
				Model.PrimaryPart = Child
				break
			end
		end
		if not Model.PrimaryPart then task.wait() end
	end
	if Unloading or not Model:IsDescendantOf(Services.Workspace) or not Model.PrimaryPart then
		Model:SetAttribute("Abysall_EntityHandled", nil)
		return
	end
	task.wait(0.1)
	if Unloading or not Model:IsDescendantOf(Services.Workspace) or not Model.PrimaryPart then
		Model:SetAttribute("Abysall_EntityHandled", nil)
		return
	end
	if LocalPlayer:DistanceFromCharacter(Model.PrimaryPart.Position) >= 10000 then return end

	local Alias = EntityData.Alias
	local RealAlias = Alias
	if Options.EntityList.Value[Alias] and Toggles.NotifyEntities.Value then
		local NotifyTitle = EntityData.NotifyMessage.Title
		local NotifyBody  = EntityData.NotifyMessage.Body
		local NotifyImage = EntityIcons[Model.Name]

		if Model.Name == "RushMoving" and Model.PrimaryPart.Name ~= "RushNew" then
			NotifyTitle = NotifyTitle:gsub("Rush", Model.PrimaryPart.Name)
			local Attachment = Model.PrimaryPart:FindFirstChild("Attachment")
			local ParticleEmitter = Attachment and Attachment:FindFirstChildOfClass("ParticleEmitter")
			NotifyImage = ParticleEmitter and ParticleEmitter.Texture or NotifyImage
			Alias = Model.PrimaryPart.Name
		end

		Functions.Notify({ Title = NotifyTitle, Body = NotifyBody, Image = NotifyImage, Time = Toggles.NotifyKeepNotifications.Value and Model or nil })

		if Toggles.EntityChatToggle.Value then
			Functions.SendChat(Alias .. " " .. Options.EntityChatMessage.Value)
		end
	end

	if Model.Name ~= "GloombatSwarm" then
		if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value[RealAlias] then
			if Model.Name == "MonumentEntity" then
				Functions.AddESP({ Object = Model.Top, Text = Alias, Color = Options.EntityESPColor.Value })
			else
				Functions.AddESP({ Object = Model, Text = Alias, Color = Options.EntityESPColor.Value })
			end
		end
		TrackObject(Objects.Entities, Model)
	end

	if RusherAliases[EntityData.Alias] then
		Instance.new("Humanoid", Model).Name = "HighlightHumanoid"
		local Root = Model.PrimaryPart
		if Root then Root.Transparency = 0.999 Root.Material = Enum.Material.Plastic end
	end

	if Model.Name == "Lookman" then
		local RoomSet = Services.Workspace:FindFirstChild("CurrentRooms")
		local InitialChildCount = RoomSet and #RoomSet:GetChildren() or 0
		local RoomWaitDeadline = os.clock() + 30
		while not Unloading and Model:IsDescendantOf(Services.Workspace)
			and RoomSet and RoomSet == Services.Workspace:FindFirstChild("CurrentRooms")
			and #RoomSet:GetChildren() <= InitialChildCount and os.clock() < RoomWaitDeadline do
			task.wait(0.1)
		end
		if not Unloading and Model:IsDescendantOf(Services.Workspace) then
			task.wait(10)
			if not Unloading and Model:IsDescendantOf(Services.Workspace) then Model:Destroy() end
		end
	end
end

local function HandleEntitySpawn(Entity)
	local Model = Entity
	if typeof(Entity) == "Instance" and Entity:IsA("Humanoid") then
		Model = Entity.Parent
	end
	local Success, ErrorMessage = pcall(HandleEntitySpawnUnsafe, Entity)
	if not Success then
		if Model and typeof(Model) == "Instance" and Model:IsA("Model")
			and Model:IsDescendantOf(Services.Workspace) then
			Model:SetAttribute("Abysall_EntityHandled", nil)
		end
		warn("[Abysall] Entity initialization failed:", ErrorMessage)
	end
end

Connections.EntityHandler = Services.Workspace.ChildAdded:Connect(HandleEntitySpawn)
Connections.EntityDescendantHandler = Services.Workspace.DescendantAdded:Connect(function(Descendant)
	if not Descendant:IsA("Humanoid") and not Descendant:IsA("Model") then return end
	local EntityModel = Descendant:IsA("Humanoid") and Descendant.Parent or Descendant
	if EntityModel and EntityModel:IsA("Model") and Entities[EntityModel.Name] then
		task.defer(function()
			HandleEntitySpawn(Descendant)
		end)
	end
end)


end


local LastPromptFix = tick()
Connections.PromptFixer = Services.RunService.Heartbeat:Connect(function()
	if tick() - LastPromptFix <= 1 then return end
	LastPromptFix = tick()
	for _, Prompt in Objects.Prompts do
		if Prompt:HasTag("DisableWhenEnabledOnClient") then
			Prompt:RemoveTag("DisableWhenEnabledOnClient")
		end
	end
end)

if LocalPlayer.Character then
	task.spawn(function()
		if not Unloading and LocalPlayer.Character then
			Functions.HandleCharacter(LocalPlayer.Character)
		end
	end)
end

Connections.LocalCharacterAdded = LocalPlayer.CharacterAdded:Connect(function(NewCharacter)
	if Unloading then return end
	CharacterHandleGeneration += 1
	DisconnectOldCharacterConnections()
	task.wait(0.5)
	if Unloading or NewCharacter ~= LocalPlayer.Character or not NewCharacter.Parent then return end
	Functions.HandleCharacter(NewCharacter)
end)

Library:OnUnload(function()
	if Unloading then return end
	Unloading = true
	AutoHotelGeneration += 1
	CharacterHandleGeneration += 1
	HonchoGeneration += 1
	SafeUnloadStep(Functions.CleanupObjectQueue)
	Globals.AutoReviveGeneration = (Globals.AutoReviveGeneration or 0) + 1
	SafeUnloadStep(Functions.CleanupPromptQueue)
	SafeUnloadStep(Functions.InvalidateAllIntervalWorkers)
	DamSeekGeneration += 1
	SkipSeekMinesGeneration += 1
	if DamSeekCutsceneConnection then
		SafeUnloadStep(function() DamSeekCutsceneConnection:Disconnect() end)
		DamSeekCutsceneConnection = nil
	end
	SafeUnloadStep(Functions.CancelKnobFarmWorker)
	SafeUnloadStep(Functions.CleanupCreakAggression)
	SafeUnloadStep(StopTimeShower)

	local function DisconnectFeatureConnection(Connection)
		if Connection then pcall(function() Connection:Disconnect() end) end
	end
	local function CancelFeatureWorker(Worker)
		if Worker then pcall(task.cancel, Worker) end
	end
	for _, Connection in { OrbitDroppedItemsConnection, antiNoiseConn, bypassNoiseConn, infConn, HonchoCorrectBoxConnection, HonchoAutoDepositConnection, HonchoWorkspaceAddedConnection, HonchoWorkspaceRemovedConnection, autoHotelProcessConn, ForgetMeNotConnection, WaterBypassConnection, AlmaConnection, AntiScribbles_Connection, DroneConnection, AntiClosetTrash_Connection, AntiRansom_Connection, AutoHotelLibraryRoomConnection, AutoHotelRoomsConnection, AutoHotelWorkspaceConnection, AutoHotelWorkspaceRemovedConnection, ShowEntityPathChildAddedConnection, AutoLibraryRoomConnection } do
		DisconnectFeatureConnection(Connection)
	end
	for _, Worker in { BypassDronesStampedeConnection, TpNextDoorConnection, AutoHotelConnection, AutoHotelLibraryConnection, AutoHotelSeekConnection, AutoHotelEntityPauseWorker, SkipSeekHotelWorker, DisableStairwellCrusherWorker, DeleteStairwellCrusherWorker, MeldRemoverWorker, RemoveScreechWorker, SkipCutscenesHalloweenWorker, RemoveFogHalloweenWorker, DroppedItemValueWorker, SkipSeekMinesWorker, DamSeekWorker, AutoLibraryConnection, AutoBreakerRoomConnection } do
		CancelFeatureWorker(Worker)
	end
	SafeUnloadStep(function()
		local Counter = game:GetService("CoreGui"):FindFirstChild("DropsCoinCounter")
		if Counter then Counter:Destroy() end
	end)

	for Key, Connection in Connections do
		if type(Key) == "string" then
			pcall(function() Connection:Disconnect() end)
		else
			pcall(function() Key:Disconnect() end)
			pcall(function() Connection:Disconnect() end)
		end
	end
	table.clear(Connections)

	SafeUnloadStep(function()
		for _, Object in Objects.Entities do
			if Object.Name == "Snare" or Object.Name == "GiggleCeiling" then
				local Hitbox = Object:FindFirstChild("Hitbox")
				if Hitbox then Hitbox.CanTouch = true end
			end
			if Object.Name == "GloomPile" then
				for _, Part in Object:GetDescendants() do
					if Part:IsA("BasePart") then Part.CanTouch = true end
				end
			end
			if Object.Name == "FakeDoor" or Object.Name == "DoorFake" then
				local Hidden = Object:FindFirstChild("Hidden")
				if Hidden then Hidden.CanTouch = true end
				local Lock = Object:FindFirstChild("Lock")
				if Lock and Lock:FindFirstChild("UnlockPrompt") then Lock.UnlockPrompt.Enabled = true end
			end
			if Object.Name == "SideroomSpace" then
				local Coll = Object:FindFirstChild("Collision")
				if Coll then Coll.CanCollide = false Coll.CanTouch = true end
			end
		end
	end)

	SafeUnloadStep(function()
		for _, Object in Objects.SeekBridges do Object:Destroy() end
	end)

	SafeUnloadStep(function()
		for _, Fog in Globals.FogInstances do
			Fog.Density = Fog:GetAttribute("Density_Old")
		end
		Services.Lighting.FogEnd = Globals.OldFog
	end)

	SafeUnloadStep(function()
		local Vignette = Globals.MainUI:FindFirstChild("HideVignette") or Globals.MainUI.MainFrame:FindFirstChild("HideVignette")
		if Vignette then Vignette.Image = "rbxassetid://6100076320" end
	end)

	SafeUnloadStep(function()
		local ModuleRestores = { Screech = "Screech", Glitch = "Glitch", GlitchScreech = "GlitchScreech", Shade = "Shade", SpiderJumpscare = "SpiderJumpscare", A90 = "A90", Dread = "Dread", Void = "Void" }
		for Key, OriginalName in ModuleRestores do
			if Modules[Key] then Modules[Key].Name = OriginalName end
		end
	end)

	SafeUnloadStep(function()
		FakeEvents.Screech:Destroy()
		FakeEvents.Screech_Real.Parent = RemotesFolder
		FakeEvents.Shade:Destroy()
		FakeEvents.Shade_Real.Parent = RemotesFolder

		if FakeEvents.A90_Real then
			FakeEvents.A90:Destroy()
			FakeEvents.A90_Real.Parent = RemotesFolder
		end
		if FakeEvents.Surge_Real then
			FakeEvents.Surge:Destroy()
			FakeEvents.Surge_Real.Parent = RemotesFolder
		end
	end)

	SafeUnloadStep(function()
		Globals.SeekNodesFolder:Destroy()
		Globals.RoomsNodesFolder:Destroy()
		Globals.ManipulateBody:Destroy()
	end)

	SafeUnloadStep(function()
		local RoomSet = Services.Workspace:FindFirstChild("CurrentRooms")
		local CurrentRoom = RoomSet and RoomSet:FindFirstChild(tostring(LocalPlayer:GetAttribute("CurrentRoom")))
		local OldAmbient = CurrentRoom and CurrentRoom:GetAttribute("Ambient")
		if OldAmbient then
			Services.TweenService:Create(Services.Lighting, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), { Ambient = OldAmbient }):Play()
		end
	end)

	SafeUnloadStep(function()
		for FakePrompt, OriginalPrompt in pairs(FakePrompts) do
			local RestoreParent = FakePrompt.Parent or FakePromptParents[FakePrompt]
			if RestoreParent and RestoreParent.Parent and OriginalPrompt.Parent then
				pcall(function() OriginalPrompt.Parent = RestoreParent end)
			end
			pcall(function() FakePrompt:Destroy() end)
		end
		table.clear(FakePrompts)
		table.clear(FakePromptParents)
		for _, Prompt in Objects.Prompts do
			pcall(function()
				if not Prompt.Parent then return end
				local OldHold = Prompt:GetAttribute("HoldDuration_Old")
				local OldLOS = Prompt:GetAttribute("RequiresLineOfSight_Old")
				local OldDistance = Prompt:GetAttribute("MaxActivationDistance_Old")
				if OldHold ~= nil then Prompt.HoldDuration = OldHold end
				if OldLOS ~= nil then Prompt.RequiresLineOfSight = OldLOS end
				if OldDistance ~= nil then Prompt.MaxActivationDistance = OldDistance end
			end)
		end
	end)

	SafeUnloadStep(function()
		if Character then
			Character:SetAttribute("CanJump", OldJump)
			Character:SetAttribute("CanSlide", OldSlide)
		end
	end)

	SafeUnloadStep(function()
		for _, Object in Services.Workspace:GetDescendants() do
			Functions.RemoveESP(Object)
		end
	end)

	SafeUnloadStep(function()
		for Part, OriginalProperties in pairs(PartProperties) do
			if Part and Part.Parent then Part.CustomPhysicalProperties = OriginalProperties end
		end
		table.clear(PartProperties)
	end)

	SafeUnloadStep(function()
		pcall(function() Services.RunService:UnbindFromRenderStep("AbysallPositionSpoofCamera") end)
	end)

	SafeUnloadStep(function()
		SetPositionSpoof(false)
		if Humanoid then
			Humanoid.WalkSpeed = Functions.GetCurrentSpeed()
			Humanoid.JumpPower = 5
		end
	end)

	SafeUnloadStep(function()
		if not RootPart then return end
		local BaseY = 0.18
		local Position = RootPart.Position + Vector3.new(0, BaseY, 0)
		if Collision then Collision.Position = Position end
		if CollisionPart then CollisionPart.Position = Position end
		if CollisionPartClone then CollisionPartClone.Position = Position end
		local CollisionCrouch = Collision and Collision:FindFirstChild("CollisionCrouch")
		if CollisionCrouch then CollisionCrouch.Position = RootPart.Position + Vector3.new(0, -0.982, 0) end
	end)

	SafeUnloadStep(function()
		if CollisionClone then CollisionClone:Destroy() end
		if CollisionPartClone then CollisionPartClone:Destroy() end
		local Library = Abysall and Abysall.ESPLibrary
		if Library then Library:Unload() end
	end)

	SafeUnloadStep(function()
		if Main_Game then
			Main_Game.fovtarget = 70
			Main_Game.spring.Speed = 8
			Main_Game.tooloffset = Vector3.zero
		end
	end)

	SafeUnloadStep(function()
		if Globals.OriginalGetMoveVector then
			local PlayerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
			local PlayerModule = PlayerScripts and PlayerScripts:FindFirstChild("PlayerModule")
			if PlayerModule then
				local Controls = require(PlayerModule):GetControls()
				Controls.GetMoveVector = Globals.OriginalGetMoveVector
			end
		end
	end)

	SafeUnloadStep(function()
		if not Abysall or not Abysall.Environment or not Abysall.Environment.hookmetamethod then return end
		if MainHook then Abysall.Environment.hookmetamethod(game, "__namecall", MainHook) end
		if OtherHook then Abysall.Environment.hookmetamethod(game, "__index", OtherHook) end
	end)

	getgenv().Abysall = nil
	shared.Hastelepasta = false
end)



do
	local XmasOk, XmasError = pcall(function()
	local XmasUnloaded = false
	local OriginalNotify = Functions.Notify
	local NotifyWrapper
	local CleanupChristmas
	Library:OnUnload(function()
		if CleanupChristmas then
			CleanupChristmas()
		elseif NotifyWrapper and Functions.Notify == NotifyWrapper then
			Functions.Notify = OriginalNotify
		end
	end)
	local function RuntimeSpawn(Callback, ...)
		return task.spawn(Callback, ...)
	end
	local function RuntimeDelay(Seconds, Callback, ...)
		return task.delay(Seconds, Callback, ...)
	end
	local UserInputService = Services.UserInputService
	local GuiService = Services.GuiService
	local SoundService = Services.SoundService

	local Palette = {
		Pine = Color3.fromRGB(18, 64, 34),
		Leaf = Color3.fromRGB(38, 140, 60),
		Red = Color3.fromRGB(200, 30, 40),
		White = Color3.fromRGB(245, 247, 255),
		Gold = Color3.fromRGB(255, 205, 70),
		Ice = Color3.fromRGB(196, 228, 255),
		Brown = Color3.fromRGB(110, 70, 40),
		Blue = Color3.fromRGB(60, 120, 230),
	}
	local BulbColors = { Palette.Red, Palette.Leaf, Palette.Gold, Palette.Blue, Palette.White }
	local RecolorColors = { Palette.Pine, Palette.Red, Palette.White, Palette.Gold }
	local OrnamentColors = { Palette.Red, Palette.Gold, Palette.Blue, Palette.White }
	local PresentColors = { Palette.Red, Palette.Leaf, Palette.Blue, Palette.White }

	local SpriteColors = {
		G = Palette.Pine,
		g = Palette.Leaf,
		R = Palette.Red,
		W = Palette.White,
		Y = Palette.Gold,
		B = Palette.Brown,
	}
	local SpriteMaps = {
		Tree = { "....Y....", "...GgG...", "..GgGRG..", "...GGGg..", "..GRGGGg.", ".GGgGGRGG", "....B....", "....B...." },
		Cane = { "..WRW.", ".R...R", ".W....", ".R....", ".W....", ".R....", ".W....", ".R...." },
		Present = { "..YYY..", "..Y.Y..", "RRRYRRR", "RRRYRRR", "YYYYYYY", "RRRYRRR", "RRRYRRR" },
		Star = { "...Y...", "..YYY..", "YYYYYYY", ".YYYYY.", "..YYY..", ".YY.YY.", "Y.....Y" },
		Flake = { "...W...", ".W.W.W.", "..WWW..", "WWWWWWW", "..WWW..", ".W.W.W.", "...W..." },
	}
	local SpriteKeys = { "Star", "Flake", "Cane", "Tree", "Present" }

	local ThemeValues = {
		BackgroundColor = Color3.fromRGB(12, 28, 18),
		MainColor = Color3.fromRGB(20, 42, 28),
		AccentColor = Color3.fromRGB(205, 40, 52),
		OutlineColor = Color3.fromRGB(66, 120, 78),
		FontColor = Color3.fromRGB(250, 246, 236),
		YellowColor = Color3.fromRGB(255, 205, 70),
	}

	local SoundDefs = {
		Button = { Id = "rbxassetid://5852470908", Speeds = { 1.0, 1.122, 1.26, 1.498, 1.682 }, Cycle = true, Length = 1.5 },
		ToggleOn = { Id = "rbxassetid://100156067670983", Speeds = { 1.498 }, Length = 1.5 },
		ToggleOff = { Id = "rbxassetid://139726388352120", Speeds = { 1.0 }, Length = 1.5 },
		Dropdown = { Id = "rbxassetid://136357088509992", Speeds = { 1.26, 1.682 }, Cycle = true, Length = 1.5 },
		Tab = { Id = "rbxassetid://121686921210426", Speeds = { 1.122, 1.26, 1.498 }, Cycle = true, Length = 1.5 },
		Notify = { Id = "rbxassetid://123134993170328", Speeds = { 1.0 }, Chord = true, Length = 2 },
	}

	local PileCell = 4

	local XmasState = {
		ReadyAt = os.clock() + 3,
		LastSpecific = 0,
		Silent = false,
		Heights = {},
		Fall = {},
		Edge = {},
		Bulbs = {},
		NextBlink = 0,
		BlinkPhase = 0,
		Accumulator = 0,
		SizeToken = 0,
		SoundToken = 0,
		SoundsActive = false,
		Warned = false,
		Counters = {},
		LastKind = {},
		LastAny = 0,
		ActiveSounds = 0,
	}
	local XmasConns = {}
	local Hooked = setmetatable({}, { __mode = "k" })
	local TabButtons = setmetatable({}, { __mode = "k" })

	local Overlay, PileHolder, FlakeHolder, DecorHolder, SizeConn, LoopConn, SoundConn, MainFrame
	local PlaySound, Refresh, ScheduleRebuild

	local function On(Name)
		local Toggle = Toggles[Name]
		return Toggle ~= nil and Toggle.Value == true
	end
	local function MasterOn()
		return On("XmasMaster")
	end
	local function Feature(Name)
		return MasterOn() and On(Name)
	end
	local function RandomName()
		return Abysall.ESPLibrary:GenerateRandomString()
	end
	local function Shuffle(List)
		for Index = #List, 2, -1 do
			local Other = math.random(Index)
			List[Index], List[Other] = List[Other], List[Index]
		end
		return List
	end
	local function Truncate(List, Limit)
		for Index = #List, Limit + 1, -1 do
			List[Index] = nil
		end
	end

	local function BuildSprite(Parent, Rows, Px, Position, Anchor)
		local Holder = Instance.new("Frame")
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.Active = false
		Holder.Size = UDim2.fromOffset(#Rows[1] * Px, #Rows * Px)
		Holder.Position = Position
		if Anchor then
			Holder.AnchorPoint = Anchor
		end
		for RowIndex, Row in ipairs(Rows) do
			local Column = 1
			while Column <= #Row do
				local Char = Row:sub(Column, Column)
				if Char == "." then
					Column += 1
				else
					local Finish = Column
					while Finish < #Row and Row:sub(Finish + 1, Finish + 1) == Char do
						Finish += 1
					end
					local Pixel = Instance.new("Frame")
					Pixel.BorderSizePixel = 0
					Pixel.Active = false
					Pixel.BackgroundColor3 = SpriteColors[Char]
					Pixel.Position = UDim2.fromOffset((Column - 1) * Px, (RowIndex - 1) * Px)
					Pixel.Size = UDim2.fromOffset((Finish - Column + 1) * Px, Px)
					Pixel.Parent = Holder
					Column = Finish + 1
				end
			end
		end
		Holder.Parent = Parent
		return Holder
	end

	local function ApplyTheme()
		local Scheme = Library.Scheme
		if type(Scheme) ~= "table" then
			return
		end
		local Wanted = MasterOn() and On("XmasTheme")
		local WantFont = MasterOn() and On("XmasPixelFont")
		local Changed = false
		if Wanted then
			if not XmasState.SavedScheme then
				XmasState.SavedScheme = {}
				for Key in pairs(ThemeValues) do XmasState.SavedScheme[Key] = Scheme[Key] end
			end
			for Key, Value in pairs(ThemeValues) do
				if Scheme[Key] ~= Value then Scheme[Key] = Value; Changed = true end
			end
		elseif XmasState.SavedScheme then
			for Key, Value in pairs(XmasState.SavedScheme) do
				if Scheme[Key] == ThemeValues[Key] then Scheme[Key] = Value; Changed = true end
			end
			XmasState.SavedScheme = nil
		end
		local ArcadeFont = Font.fromEnum(Enum.Font.Arcade)
		if WantFont then
			if not XmasState.SavedFont then XmasState.SavedFont = { Value = Scheme.Font } end
			if Scheme.Font ~= ArcadeFont then Scheme.Font = ArcadeFont; Changed = true end
		elseif XmasState.SavedFont then
			if Scheme.Font == ArcadeFont then Scheme.Font = XmasState.SavedFont.Value; Changed = true end
			XmasState.SavedFont = nil
		end
		if Changed then
			pcall(function()
				if Scheme.Font ~= false and Scheme.Font ~= nil then Library:SetFont(Scheme.Font)
				else Library:UpdateColorsUsingRegistry() end
			end)
		end
	end

	local function GetMain()
		if MainFrame and MainFrame.Parent then
			return MainFrame
		end
		MainFrame = nil
		local Screen = Library.ScreenGui
		if not Screen then
			return nil
		end
		local Best, Area = nil, 0
		local ScreenSize = Screen.AbsoluteSize
		for _, Child in ipairs(Screen:GetChildren()) do
			if Child:IsA("GuiObject") then
				if Child.Name == "Main" then
					MainFrame = Child
					return MainFrame
				end
				local Size = Child.AbsoluteSize
				local Covers = Size.X >= ScreenSize.X * 0.95 and Size.Y >= ScreenSize.Y * 0.95
				if not Covers and Size.X * Size.Y > Area then
					Area = Size.X * Size.Y
					Best = Child
				end
			end
		end
		MainFrame = Best
		return MainFrame
	end

	local function UiScale()
		local Found = MainFrame and MainFrame:FindFirstChildOfClass("UIScale")
		if not Found and Library.ScreenGui then
			Found = Library.ScreenGui:FindFirstChildOfClass("UIScale")
		end
		if Found and Found.Scale > 0 then
			return Found.Scale
		end
		return 1
	end

	local function OverlaySize()
		if not Overlay then
			return 600, 400
		end
		local Scale = UiScale()
		local Size = Overlay.AbsoluteSize
		if Size.X < 20 or Size.Y < 20 then
			return 600, 400
		end
		return Size.X / Scale, Size.Y / Scale
	end

	local function RespawnFlake(Flake, Edge, Initial)
		local Width, Height = OverlaySize()
		Flake.X = math.random() * Width
		Flake.Resting = nil
		Flake.Frame.Visible = true
		if Edge then
			Flake.Y = -12 - math.random() * 30
			Flake.Speed = 30 + math.random() * 30
		else
			Flake.Y = Initial and math.random() * Height or (-6 - math.random() * 20)
			Flake.Speed = 24 + math.random() * 40
		end
		Flake.Frame.Position = UDim2.fromOffset(math.floor(Flake.X / 2) * 2, math.floor(Flake.Y / 2) * 2)
	end

	local function CreateFlake()
		local Frame = Instance.new("Frame")
		Frame.BorderSizePixel = 0
		Frame.Active = false
		Frame.BackgroundColor3 = Palette.White
		if math.random() < 0.35 then
			Frame.Size = UDim2.fromOffset(6, 2)
			local Arm = Instance.new("Frame")
			Arm.BorderSizePixel = 0
			Arm.Active = false
			Arm.BackgroundColor3 = Palette.White
			Arm.Size = UDim2.fromOffset(2, 6)
			Arm.Position = UDim2.fromOffset(2, -2)
			Arm.Parent = Frame
		else
			Frame.Size = UDim2.fromOffset(2, 2)
		end
		Frame.Parent = FlakeHolder
		return { Frame = Frame, X = 0, Y = 0, Speed = 30, Drift = 6 + math.random() * 10, Phase = math.random() * 6.28, Wob = 1 + math.random() * 2 }
	end

	local function SetFlakes(List, Count, Edge)
		while #List > Count do
			local Flake = table.remove(List)
			Flake.Frame:Destroy()
		end
		while #List < Count do
			local Flake = CreateFlake()
			RespawnFlake(Flake, Edge, true)
			List[#List + 1] = Flake
		end
	end

	local function BuildPile()
		if not PileHolder or not Overlay then
			return
		end
		PileHolder:ClearAllChildren()
		local Width = math.floor(OverlaySize())
		if Width < 40 then
			return
		end
		local Columns = math.ceil(Width / PileCell)
		local Heights = {}
		local Current = 6
		for Index = 1, Columns do
			Current = math.clamp(Current + math.random(-1, 1) * 2, 4, 12)
			Heights[Index] = Current
		end
		XmasState.Heights = Heights
		local Start = 1
		for Index = 2, Columns + 1 do
			if Index > Columns or Heights[Index] ~= Heights[Start] then
				local Block = Instance.new("Frame")
				Block.BorderSizePixel = 0
				Block.Active = false
				Block.BackgroundColor3 = Palette.White
				Block.Position = UDim2.fromOffset((Start - 1) * PileCell, 0)
				Block.Size = UDim2.fromOffset((Index - Start) * PileCell, Heights[Start])
				Block.Parent = PileHolder
				local Shade = Instance.new("Frame")
				Shade.BorderSizePixel = 0
				Shade.Active = false
				Shade.BackgroundColor3 = Palette.Ice
				Shade.Position = UDim2.new(0, 0, 1, -2)
				Shade.Size = UDim2.new(1, 0, 0, 2)
				Shade.Parent = Block
				Start = Index
			end
		end
		local X = 12
		while X < Width - 12 do
			local Column = math.clamp(math.floor(X / PileCell) + 1, 1, Columns)
			local Top = Heights[Column]
			for Segment = 1, math.random(2, 4) do
				local PieceWidth = Segment <= 2 and 4 or 2
				local Piece = Instance.new("Frame")
				Piece.BorderSizePixel = 0
				Piece.Active = false
				Piece.BackgroundColor3 = Palette.Ice
				Piece.BackgroundTransparency = 0.12
				Piece.Position = UDim2.fromOffset(X + (4 - PieceWidth) / 2, Top + (Segment - 1) * 4)
				Piece.Size = UDim2.fromOffset(PieceWidth, 4)
				Piece.Parent = PileHolder
			end
			X += math.random(26, 64)
		end
	end

	local function BuildDecor()
		DecorHolder:ClearAllChildren()
		table.clear(XmasState.Bulbs)
		local Wire = Instance.new("Frame")
		Wire.BorderSizePixel = 0
		Wire.Active = false
		Wire.BackgroundColor3 = Palette.Pine
		Wire.AnchorPoint = Vector2.new(0, 1)
		Wire.Position = UDim2.new(0, 0, 1, -5)
		Wire.Size = UDim2.new(1, 0, 0, 1)
		Wire.Parent = DecorHolder
		local Count = 26
		for Index = 1, Count do
			local Bulb = Instance.new("Frame")
			Bulb.BorderSizePixel = 0
			Bulb.Active = false
			Bulb.AnchorPoint = Vector2.new(0.5, 1)
			Bulb.Position = UDim2.new((Index - 0.5) / Count, 0, 1, -1)
			Bulb.Size = UDim2.fromOffset(4, 4)
			Bulb.BackgroundColor3 = BulbColors[(Index % #BulbColors) + 1]
			Bulb.Parent = DecorHolder
			XmasState.Bulbs[#XmasState.Bulbs + 1] = { Frame = Bulb, Index = Index }
		end
		BuildSprite(DecorHolder, SpriteMaps.Tree, 2, UDim2.new(0, 8, 1, -24))
		BuildSprite(DecorHolder, SpriteMaps.Present, 2, UDim2.new(0, 30, 1, -20))
		BuildSprite(DecorHolder, SpriteMaps.Cane, 2, UDim2.new(0, 48, 1, -24))
		BuildSprite(DecorHolder, SpriteMaps.Tree, 2, UDim2.new(1, -8, 1, -24), Vector2.new(1, 0))
		BuildSprite(DecorHolder, SpriteMaps.Present, 2, UDim2.new(1, -30, 1, -20), Vector2.new(1, 0))
		BuildSprite(DecorHolder, SpriteMaps.Cane, 2, UDim2.new(1, -48, 1, -24), Vector2.new(1, 0))
	end

	local function Step(Delta)
		if XmasUnloaded or not Overlay or not Overlay.Parent then
			return
		end
		XmasState.Accumulator += Delta
		if XmasState.Accumulator < 1 / 30 then
			return
		end
		local Elapsed = XmasState.Accumulator
		XmasState.Accumulator = 0
		if not MainFrame or not MainFrame.Visible then
			return
		end
		local Width, Height = OverlaySize()
		local Clock = os.clock()
		for _, Flake in ipairs(XmasState.Edge) do
			if Flake.Resting then
				if Clock >= Flake.Resting then
					RespawnFlake(Flake, true)
				end
			else
				Flake.Y += Flake.Speed * Elapsed
				local Heights = XmasState.Heights
				local Column = math.clamp(math.floor(Flake.X / PileCell) + 1, 1, math.max(1, #Heights))
				local Land = (Heights[Column] or 6) - 3
				if Flake.Y >= Land then
					Flake.Frame.Visible = false
					Flake.Resting = Clock + 0.2 + math.random() * 1.2
				else
					Flake.Frame.Position = UDim2.fromOffset(math.floor(Flake.X / 2) * 2, math.floor(Flake.Y / 2) * 2)
				end
			end
		end
		for _, Flake in ipairs(XmasState.Fall) do
			Flake.Y += Flake.Speed * Elapsed
			Flake.X += math.sin(Clock * Flake.Wob + Flake.Phase) * Flake.Drift * Elapsed
			if Flake.Y > Height + 4 or Flake.X < -6 or Flake.X > Width + 6 then
				RespawnFlake(Flake, false)
			else
				Flake.Frame.Position = UDim2.fromOffset(math.floor(Flake.X / 2) * 2, math.floor(Flake.Y / 2) * 2)
			end
		end
		if DecorHolder and DecorHolder.Visible and Clock >= XmasState.NextBlink then
			XmasState.NextBlink = Clock + 0.7
			XmasState.BlinkPhase += 1
			for _, Bulb in ipairs(XmasState.Bulbs) do
				Bulb.Frame.BackgroundColor3 = BulbColors[((Bulb.Index + XmasState.BlinkPhase) % #BulbColors) + 1]
			end
		end
	end

	local function DestroyOverlay()
		XmasState.SizeToken += 1
		if LoopConn then
			LoopConn:Disconnect()
			LoopConn = nil
		end
		if SizeConn then
			SizeConn:Disconnect()
			SizeConn = nil
		end
		if Overlay then
			Overlay:Destroy()
		end
		Overlay, PileHolder, FlakeHolder, DecorHolder = nil, nil, nil, nil
		table.clear(XmasState.Fall)
		table.clear(XmasState.Edge)
		table.clear(XmasState.Bulbs)
		table.clear(XmasState.Heights)
	end

	local function MakeHolder(Name)
		local Holder = Instance.new("Frame")
		Holder.Name = Name
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.Active = false
		Holder.Size = UDim2.fromScale(1, 1)
		Holder.Parent = Overlay
		return Holder
	end

	local function EnsureOverlay()
		local Frame = GetMain()
		if not Frame then
			if not XmasState.Warned then
				XmasState.Warned = true
				Functions.Notify({ Title = "Christmas window effects unavailable.", Body = "The Obsidian window frame could not be located." })
			end
			return false
		end
		if Overlay and Overlay.Parent == Frame then
			return true
		end
		DestroyOverlay()
		Overlay = Instance.new("Frame")
		Overlay.Name = RandomName()
		Overlay.BackgroundTransparency = 1
		Overlay.BorderSizePixel = 0
		Overlay.Active = false
		Overlay.ClipsDescendants = false
		Overlay.Size = UDim2.fromScale(1, 1)
		Overlay.ZIndex = 100
		Overlay.Parent = Frame
		PileHolder = MakeHolder("Pile")
		DecorHolder = MakeHolder("Decor")
		FlakeHolder = MakeHolder("Flakes")
		SizeConn = Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if XmasUnloaded then
				return
			end
			XmasState.SizeToken += 1
			local Token = XmasState.SizeToken
			RuntimeDelay(0.25, function()
				if Token == XmasState.SizeToken and Overlay then
					BuildPile()
				end
			end)
		end)
		BuildPile()
		BuildDecor()
		return true
	end

	local function UpdateOverlay()
		local Accumulation = Feature("XmasSnowAccum")
		local Snowfall = Feature("XmasSnowfall")
		local Decorations = Feature("XmasDecorations")
		if not (Accumulation or Snowfall or Decorations) then
			DestroyOverlay()
			return
		end
		if not EnsureOverlay() then
			DestroyOverlay()
			return
		end
		PileHolder.Visible = Accumulation
		DecorHolder.Visible = Decorations
		SetFlakes(XmasState.Edge, Accumulation and 14 or 0, true)
		local Amount = Options.XmasSnowAmount and math.floor(Options.XmasSnowAmount.Value) or 30
		SetFlakes(XmasState.Fall, Snowfall and Amount or 0, false)
		if Accumulation or Snowfall or Decorations then
			if not LoopConn then
				LoopConn = RunService.RenderStepped:Connect(Step)
			end
		end
	end

	local Pool = {}
	local PoolIndex = 0
	local ContentProvider = game:GetService("ContentProvider")

	local function BuildPool()
		if #Pool > 0 then
			return
		end
		local Loading = {}
		local Seen = {}
		for _, Definition in pairs(SoundDefs) do
			if not Seen[Definition.Id] then
				Seen[Definition.Id] = true
				Loading[#Loading + 1] = Definition.Id
			end
		end
		for Index = 1, 8 do
			local Sound = Instance.new("Sound")
			Sound.Name = RandomName()
			Sound.SoundId = SoundDefs.Button.Id
			Sound.Volume = 0
			Sound.Parent = SoundService
			Pool[Index] = { Sound = Sound, Token = 0 }
		end
		RuntimeSpawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(Loading)
			end)
		end)
	end

	local function DestroyPool()
		for _, Slot in ipairs(Pool) do
			Slot.Token += 1
			Slot.Sound:Destroy()
		end
		table.clear(Pool)
	end

	local function Emit(Id, Speed, Volume, Length)
		if #Pool == 0 then
			return
		end
		PoolIndex = PoolIndex % #Pool + 1
		local Slot = Pool[PoolIndex]
		local Sound = Slot.Sound
		Slot.Token += 1
		local Token = Slot.Token
		Sound:Stop()
		if Sound.SoundId ~= Id then
			Sound.SoundId = Id
		end
		Sound.Volume = Volume
		Sound.PlaybackSpeed = Speed
		Sound.TimePosition = 0
		Sound:Play()
		RuntimeDelay(Length, function()
			if Slot.Token == Token and Sound.Parent then
				Sound:Stop()
			end
		end)
	end

	PlaySound = function(Kind, Force)
		if not Force then
			if not Feature("XmasSounds") or os.clock() < XmasState.ReadyAt then
				return
			end
		end
		local Definition = SoundDefs[Kind]
		if not Definition then
			return
		end
		local Now = os.clock()
		if Now - (XmasState.LastKind[Kind] or 0) < 0.05 then
			return
		end
		XmasState.LastKind[Kind] = Now
		BuildPool()
		local Volume = (Options.XmasSoundVolume and Options.XmasSoundVolume.Value or 50) / 100
		local Id = Definition.Id
		local Custom = Options.XmasSoundId and Options.XmasSoundId.Value
		if type(Custom) == "string" and Custom:match("^%d+$") then
			Id = "rbxassetid://" .. Custom
		end
		local Speed = Definition.Speeds[1]
		if Definition.Cycle then
			XmasState.Counters[Kind] = (XmasState.Counters[Kind] or 0) % #Definition.Speeds + 1
			Speed = Definition.Speeds[XmasState.Counters[Kind]]
		end
		Emit(Id, Speed, Volume, Definition.Length)
		if Definition.Chord then
			local Token = XmasState.SoundToken
			RuntimeDelay(0.12, function()
				if Token == XmasState.SoundToken and Feature("XmasSounds") then
					Emit(Id, Definition.Speeds[2] or Definition.Speeds[1] * 1.5, Volume, Definition.Length)
				end
			end)
		end
	end

	local function Specific()
		XmasState.LastSpecific = os.clock()
	end

	local Wrapped = {}

	local function WrapSetValue(Object, Kind)
		if Hooked[Object] or type(Object.SetValue) ~= "function" then
			return
		end
		Hooked[Object] = true
		local Original = Object.SetValue
		Wrapped[#Wrapped + 1] = { Object = Object, Own = rawget(Object, "SetValue") }
		Object.SetValue = function(Self, ...)
			local Before = Self.Value
			local Results = table.pack(Original(Self, ...))
			if not (XmasUnloaded or XmasState.Silent) then
				local After = Self.Value
				if Kind == "Toggle" then
					if After ~= Before then
						Specific()
						PlaySound(After and "ToggleOn" or "ToggleOff")
					end
				elseif type(After) == "table" or After ~= Before then
					Specific()
					PlaySound("Dropdown")
				end
			end
			return table.unpack(Results, 1, Results.n)
		end
	end

	local function HookElements()
		for _, Toggle in pairs(Toggles) do
			if type(Toggle) == "table" then
				WrapSetValue(Toggle, "Toggle")
			end
		end
		for _, Option in pairs(Options) do
			if type(Option) == "table" and Option.Type == "Dropdown" then
				WrapSetValue(Option, "Dropdown")
			end
		end
	end

	local function HookTabs()
		local TabList = Library.Tabs
		if type(TabList) ~= "table" then
			return
		end
		for _, Tab in pairs(TabList) do
			if type(Tab) == "table" and not Hooked[Tab] and typeof(Tab.Button) == "Instance" and Tab.Button:IsA("GuiButton") then
				Hooked[Tab] = true
				TabButtons[Tab.Button] = true
				XmasConns[#XmasConns + 1] = Tab.Button.MouseButton1Click:Connect(function()
					if XmasUnloaded then
						return
					end
					Specific()
					PlaySound("Tab")
				end)
			end
		end
	end

	local GenericButtons = setmetatable({}, { __mode = "k" })

	local function HookGenericButton(Object)
		if not Object:IsA("GuiButton") or GenericButtons[Object] or TabButtons[Object] then return end
		GenericButtons[Object] = true
		XmasConns[#XmasConns + 1] = Object.MouseButton1Click:Connect(function()
			if XmasUnloaded or not Object.Parent or not Object.Active or not Feature("XmasSounds") then return end
			local Main = GetMain()
			if not Library.Toggled or not Main or not Main.Visible then return end
			local ClickedAt = os.clock()
			local Token = XmasState.SoundToken
			RuntimeDelay(0.08, function()
				if Token == XmasState.SoundToken and Feature("XmasSounds") and XmasState.LastSpecific < ClickedAt then
					PlaySound("Button")
				end
			end)
		end)
	end

	local function HookGenericButtons()
		local Screen = Library.ScreenGui
		if not Screen then return end
		for _, Object in ipairs(Screen:GetDescendants()) do HookGenericButton(Object) end
		if not XmasState.GenericDescendantConn then
			XmasState.GenericDescendantConn = Screen.DescendantAdded:Connect(HookGenericButton)
			XmasConns[#XmasConns + 1] = XmasState.GenericDescendantConn
		end
	end

	local function VisibleChain(Object, Screen)
		local Parent = Object.Parent
		while Parent and Parent ~= Screen do
			if Parent:IsA("GuiObject") and not Parent.Visible then
				return false
			end
			Parent = Parent.Parent
		end
		return true
	end


	local function UpdateSounds()
		if Feature("XmasSounds") then
			if not XmasState.SoundsActive then
				XmasState.SoundToken += 1
				XmasState.SoundsActive = true
			end
			HookElements()
			HookTabs()
			HookGenericButtons()
			BuildPool()
		else
			if XmasState.SoundsActive then
				XmasState.SoundToken += 1
				XmasState.SoundsActive = false
			end
			if SoundConn then
				SoundConn:Disconnect()
				SoundConn = nil
			end
			DestroyPool()
		end
	end
	local NotifyGui, NotifyHolder
	local NotifyList = {}
	local NotifyOrder = 0
	local CandyColors

	local function DestroyNotifications()
		for _, Item in ipairs(NotifyList) do
			Item.Dead = true
			if Item.DurationConn then
				Item.DurationConn:Disconnect()
				Item.DurationConn = nil
			end
		end
		table.clear(NotifyList)
		if NotifyGui then
			NotifyGui:Destroy()
		end
		NotifyGui, NotifyHolder = nil, nil
	end

	local function EnsureNotifyGui()
		if NotifyGui and NotifyGui.Parent then
			return true
		end
		local Parent = Library.ScreenGui and Library.ScreenGui.Parent
		if not Parent then
			return false
		end
		NotifyGui = Instance.new("ScreenGui")
		NotifyGui.Name = RandomName()
		NotifyGui.ResetOnSpawn = false
		NotifyGui.IgnoreGuiInset = true
		NotifyGui.DisplayOrder = 32767
		NotifyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		NotifyGui.Parent = Parent
		NotifyHolder = Instance.new("Frame")
		NotifyHolder.BackgroundTransparency = 1
		NotifyHolder.BorderSizePixel = 0
		NotifyHolder.AnchorPoint = Vector2.new(1, 0)
		NotifyHolder.Position = UDim2.new(1, -16, 0, 60)
		NotifyHolder.Size = UDim2.new(0, 320, 1, -80)
		NotifyHolder.Parent = NotifyGui
		local Layout = Instance.new("UIListLayout")
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Padding = UDim.new(0, 12)
		Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		Layout.VerticalAlignment = Enum.VerticalAlignment.Top
		Layout.Parent = NotifyHolder
		return true
	end

	local function Dismiss(Item)
		if Item.Dead then
			return
		end
		Item.Dead = true
		if Item.DurationConn then
			Item.DurationConn:Disconnect()
			Item.DurationConn = nil
		end
		local Index = table.find(NotifyList, Item)
		if Index then
			table.remove(NotifyList, Index)
		end
		if Item.Inner and Item.Inner.Parent then
			Services.TweenService:Create(Item.Inner, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(340, 0) }):Play()
		end
		RuntimeDelay(0.4, function()
			if Item.Wrap then
				Item.Wrap:Destroy()
			end
			if #NotifyList == 0 and NotifyGui then
				DestroyNotifications()
			end
		end)
	end

	local function MakeLabel(Parent, Position, Size, Text, TextSize, Color)
		local Label = Instance.new("TextLabel")
		Label.BackgroundTransparency = 1
		Label.BorderSizePixel = 0
		Label.Position = Position
		Label.Size = Size
		Label.Font = Enum.Font.Arcade
		Label.Text = Text
		Label.TextSize = TextSize
		Label.TextColor3 = Color
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextYAlignment = Enum.TextYAlignment.Top
		Label.TextTruncate = Enum.TextTruncate.AtEnd
		Label.Parent = Parent
		return Label
	end

	local function ShowNotification(Settings)
		local Duration = Settings.Time
		local Seconds
		if typeof(Duration) ~= "Instance" then
			Seconds = tonumber(Duration) or 5
			if Seconds ~= Seconds or Seconds == math.huge or Seconds == -math.huge then Seconds = 5 end
			Seconds = math.max(0, Seconds)
		end
		if not EnsureNotifyGui() then
			error("notification container unavailable")
		end
		if #NotifyList >= 6 then
			Dismiss(NotifyList[1])
		end
		if not CandyColors then
			local Points = {}
			for Band = 0, 9 do
				local Color = Band % 2 == 0 and Palette.Red or Palette.White
				Points[#Points + 1] = ColorSequenceKeypoint.new(Band == 0 and 0 or Band / 10 + 0.0001, Color)
				Points[#Points + 1] = ColorSequenceKeypoint.new(Band == 9 and 1 or (Band + 1) / 10, Color)
			end
			CandyColors = ColorSequence.new(Points)
		end
		NotifyOrder += 1
		local Item = { Dead = false }
		local Wrap = Instance.new("Frame")
		Wrap.BackgroundTransparency = 1
		Wrap.BorderSizePixel = 0
		Wrap.Size = UDim2.fromOffset(300, 78)
		Wrap.LayoutOrder = NotifyOrder
		Wrap.Parent = NotifyHolder
		local Inner = Instance.new("Frame")
		Inner.BackgroundColor3 = Palette.Pine
		Inner.BorderSizePixel = 0
		Inner.Size = UDim2.fromScale(1, 1)
		Inner.Position = UDim2.fromOffset(340, 0)
		Inner.Parent = Wrap
		local Stroke = Instance.new("UIStroke")
		Stroke.Color = Palette.Gold
		Stroke.Thickness = 2
		Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Stroke.Parent = Inner
		local Strip = Instance.new("Frame")
		Strip.BorderSizePixel = 0
		Strip.BackgroundColor3 = Palette.White
		Strip.Size = UDim2.new(1, 0, 0, 6)
		Strip.Parent = Inner
		local Gradient = Instance.new("UIGradient")
		Gradient.Color = CandyColors
		Gradient.Parent = Strip
		local X = 6
		while X < 280 do
			local Width = math.random(3, 7) * 6
			local Height = math.random(2, 4) * 2
			local Block = Instance.new("Frame")
			Block.BorderSizePixel = 0
			Block.BackgroundColor3 = Palette.White
			Block.ZIndex = 2
			Block.Position = UDim2.fromOffset(X, 4 - Height)
			Block.Size = UDim2.fromOffset(Width, Height)
			Block.Parent = Inner
			X += Width - 4 + math.random(0, 10)
		end
		BuildSprite(Inner, SpriteMaps.Tree, 4, UDim2.fromOffset(12, 20))
		BuildSprite(Inner, SpriteMaps.Star, 2, UDim2.fromOffset(278, 14))
		MakeLabel(Inner, UDim2.fromOffset(60, 14), UDim2.fromOffset(212, 18), tostring(Settings.Title or ""), 16, Palette.Gold)
		local Body = MakeLabel(Inner, UDim2.fromOffset(60, 36), UDim2.fromOffset(222, 30), tostring(Settings.Body or ""), 14, Palette.White)
		Body.TextWrapped = true
		local Bar = Instance.new("Frame")
		Bar.BorderSizePixel = 0
		Bar.BackgroundColor3 = Palette.Gold
		Bar.Position = UDim2.new(0, 4, 1, -8)
		Bar.Size = UDim2.new(1, -8, 0, 4)
		Bar.Parent = Inner
		Item.Wrap, Item.Inner = Wrap, Inner
		NotifyList[#NotifyList + 1] = Item
		Services.TweenService:Create(Inner, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) }):Play()
		if typeof(Duration) == "Instance" then
			Bar.Visible = false
			if Duration.Parent == nil then
				Dismiss(Item)
			else
				Item.DurationConn = Duration.Destroying:Once(function()
					Item.DurationConn = nil
					Dismiss(Item)
				end)
			end
		else
			if Seconds <= 0 then Dismiss(Item)
			else
				Services.TweenService:Create(Bar, TweenInfo.new(Seconds, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 4) }):Play()
				RuntimeDelay(Seconds, function() Dismiss(Item) end)
			end
		end
	end

	NotifyWrapper = function(Settings)
		if type(Settings) == "table" and Feature("XmasRetroNotify") then
			if pcall(ShowNotification, Settings) then
				PlaySound("Notify")
				return
			end
		end
		return OriginalNotify(Settings)
	end
	Functions.Notify = NotifyWrapper

	local World = {
		Folder = nil,
		Rooms = {},
		Queue = {},
		Pumping = false,
		Active = false,
		Token = 0,
		RebuildToken = 0,
		RoomConn = nil,
		RoomsFolder = nil,
		WorkspaceConn = nil,
		WorkspaceRemovedConn = nil,
		Originals = setmetatable({}, { __mode = "k" }),
		Bulbs = {},
		BlinkRunning = false,
		Total = 0,
	}

	local CriticalWords = {
		"door", "lock", "elevator", "trigger", "collision", "barrier", "hid", "lever", "button", "gate", "pump",
		"generator", "ladder", "entity", "seek", "figure", "node", "path", "prompt", "key", "fuse", "breaker",
		"vent", "chest", "toolbox", "locker", "drawer", "hole", "anchor", "cart", "scrapper", "alarm", "mirror",
		"deposit", "tank", "cellar", "vine", "guillotine", "bridge", "kill", "lava", "scarywall", "obstruct",
		"padlock", "terminal", "switch", "portal", "teleport", "spawn", "camera", "rush", "ambush", "screech",
		"valve", "colorcode", "colourcode", "clue", "puzzle", "dial", "meter", "gauge", "pipe", "faucet",
		"fusebox", "battery", "socket", "wire", "control", "console", "display", "indicator", "switchboard",
	}
	local function IsCritical(Inst)
		local Lower = Inst.Name:lower()
		for Attribute in pairs(Inst:GetAttributes()) do
			local Key = tostring(Attribute):lower()
			if Key:find("critical", 1, true) or Key:find("functional", 1, true) or Key:find("puzzle", 1, true) then return true end
		end
		for _, Tag in ipairs(Services.CollectionService:GetTags(Inst)) do
			local LowerTag = Tag:lower()
			if LowerTag:find("critical", 1, true) or LowerTag:find("functional", 1, true) or LowerTag:find("puzzle", 1, true) then return true end
		end
		for _, Word in ipairs(CriticalWords) do
			if Lower:find(Word, 1, true) then
				return true
			end
		end
		if Inst:FindFirstChildWhichIsA("ProximityPrompt") or Inst:FindFirstChildWhichIsA("ClickDetector")
			or Inst:FindFirstChildWhichIsA("Humanoid") or Inst:FindFirstChildWhichIsA("TouchTransmitter") then
			return true
		end
		return false
	end

	local function Blocked(Inst, Room, Cache)
		local Chain = {}
		local Current = Inst
		local Result = false
		while Current and Current ~= Room do
			local Known = Cache[Current]
			if Known ~= nil then
				Result = Known
				break
			end
			Chain[#Chain + 1] = Current
			if IsCritical(Current) then
				Result = true
				break
			end
			Current = Current.Parent
		end
		for _, Link in ipairs(Chain) do
			Cache[Link] = Result
		end
		return Result
	end

	local function IsTreeName(Name)
		local Lower = Name:lower()
		return Lower:match("^tree") ~= nil or Lower:match("[^s]tree") ~= nil or Lower:find("spruce", 1, true) ~= nil or Lower:find("pinetree", 1, true) ~= nil
	end

	local function Alive(Token)
		return World.Active and World.Token == Token and not XmasUnloaded
	end

	local function NewPart(RS, Props)
		if World.Total >= 2500 or RS.Count >= RS.Limit then
			return nil
		end
		local Part = Instance.new("Part")
		Part.Anchored = true
		Part.CanCollide = false
		Part.CanQuery = false
		Part.CanTouch = false
		Part.CastShadow = false
		Part.TopSurface = Enum.SurfaceType.Smooth
		Part.BottomSurface = Enum.SurfaceType.Smooth
		if Props.Shape then
			Part.Shape = Props.Shape
		end
		Part.Material = Props.Material or Enum.Material.SmoothPlastic
		Part.Color = Props.Color
		Part.Size = Props.Size
		Part.CFrame = Props.CFrame
		Part.Name = Props.Name or "Part"
		Part.Parent = RS.Current or RS.Folder
		World.Total += 1
		RS.Count += 1
		if RS.Counting == "Snow" then
			RS.CountSnow += 1
		end
		return Part
	end

	local function Make(RS, Category, Name, Builder, ...)
		local Group = RS.Groups[Category]
		if not Group or not Group.Parent then
			Group = Instance.new("Folder")
			Group.Name = Category
			Group.Parent = RS.Folder
			RS.Groups[Category] = Group
		end
		local Item = Instance.new("Folder")
		Item.Name = Name
		Item.Parent = Group
		RS.Current = Item
		local Success, Failure = pcall(Builder, RS, ...)
		RS.Current = nil
		if #Item:GetChildren() == 0 then
			Item:Destroy()
		end
		if not Success then
			warn("[Abysall] Christmas decoration failed: " .. tostring(Failure))
		end
	end

	local function StartBlink()
		if World.BlinkRunning then
			return
		end
		World.BlinkRunning = true
		RuntimeSpawn(function()
			local Phase = 0
			while not XmasUnloaded and World.Active and #World.Bulbs > 0 do
				Phase += 1
				for Index = #World.Bulbs, 1, -1 do
					local Bulb = World.Bulbs[Index]
					if Bulb.Part.Parent then
						Bulb.Part.Color = BulbColors[((Bulb.Index + Phase) % #BulbColors) + 1]
					else
						table.remove(World.Bulbs, Index)
					end
				end
				task.wait(0.8)
			end
			World.BlinkRunning = false
		end)
	end

	local function AddBulb(RS, Position, Index, Size)
		local Part = NewPart(RS, {
			Size = Vector3.new(Size, Size, Size),
			CFrame = CFrame.new(Position),
			Color = BulbColors[(Index % #BulbColors) + 1],
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Ball,
		})
		if Part then
			World.Bulbs[#World.Bulbs + 1] = { Part = Part, Index = Index }
		end
	end

	local function Free(RS, Point, Distance)
		for _, Spot in ipairs(RS.Spots) do
			if (Spot - Point).Magnitude < Distance then
				return false
			end
		end
		RS.Spots[#RS.Spots + 1] = Point
		return true
	end

	local function Open(RS, Frame, Size)
		return #workspace:GetPartBoundsInBox(Frame, Size, RS.Params) == 0
	end

	local function FlatGround(RS, Point, Radius)
		for _, Offset in ipairs({ Vector3.new(Radius, 0, 0), Vector3.new(-Radius, 0, 0), Vector3.new(0, 0, Radius), Vector3.new(0, 0, -Radius) }) do
			local Hit = workspace:Raycast(Point + Offset + Vector3.new(0, 1, 0), Vector3.new(0, -2, 0), RS.RayParams)
			if not Hit or math.abs(Hit.Position.Y - Point.Y) > 0.25 then
				return false
			end
		end
		return true
	end

	local function FloorPoint(RS, Radius, Height)
		local Size, Frame = RS.BoxSize, RS.BoxCF
		if not Frame then
			return nil
		end
		for _ = 1, 14 do
			local Spot = Frame:PointToWorldSpace(Vector3.new((math.random() - 0.5) * Size.X * 0.8, 0, (math.random() - 0.5) * Size.Z * 0.8))
			local Hit = workspace:Raycast(Vector3.new(Spot.X, RS.LowY + 9, Spot.Z), Vector3.new(0, -14, 0), RS.RayParams)
			if Hit and Hit.Normal.Y > 0.95 and Hit.Position.Y < RS.LowY + 4 and not Blocked(Hit.Instance, RS.Room, RS.Cache) then
				local Box = Vector3.new(Radius * 2 + 0.4, Height, Radius * 2 + 0.4)
				if Open(RS, CFrame.new(Hit.Position + Vector3.new(0, 0.25 + Height / 2, 0)), Box) and FlatGround(RS, Hit.Position, Radius) and Free(RS, Hit.Position, Radius * 2 + 1.5) then
					return Hit.Position
				end
			end
		end
		return nil
	end

	local function CeilingPoint(RS, Point, MinGap)
		local Hit = workspace:Raycast(Point + Vector3.new(0, 1, 0), Vector3.new(0, 16, 0), RS.RayParams)
		if Hit and Hit.Normal.Y < -0.9 and Hit.Position.Y - Point.Y > MinGap then
			return Hit.Position
		end
		return nil
	end

	local function WallSpot(RS, HalfW, HalfH, Depth)
		local Size, Frame = RS.BoxSize, RS.BoxCF
		if not Frame then
			return nil
		end
		local Reach = math.max(Size.X, Size.Z)
		for _ = 1, 16 do
			local Angle = math.random() * math.pi * 2
			local Spot = Frame:PointToWorldSpace(Vector3.new((math.random() - 0.5) * Size.X * 0.5, 0, (math.random() - 0.5) * Size.Z * 0.5))
			local Origin = Vector3.new(Spot.X, RS.LowY + 4.5 + math.random() * 2.5, Spot.Z)
			local Hit = workspace:Raycast(Origin, Vector3.new(math.cos(Angle), 0, math.sin(Angle)) * Reach, RS.RayParams)
			if Hit and math.abs(Hit.Normal.Y) < 0.2 and Hit.Instance.Size.Y >= 5 and Hit.Instance.Transparency < 0.9 and not Blocked(Hit.Instance, RS.Room, RS.Cache) then
				local Normal = Vector3.new(Hit.Normal.X, 0, Hit.Normal.Z).Unit
				local Right = Normal:Cross(Vector3.yAxis).Unit
				local Flat = true
				for _, Corner in ipairs({ Vector2.new(-1, -1), Vector2.new(1, -1), Vector2.new(-1, 1), Vector2.new(1, 1), Vector2.new(0, 0) }) do
					local From = Hit.Position + Normal * 0.4 + Right * (Corner.X * HalfW) + Vector3.yAxis * (Corner.Y * HalfH)
					local Probe = workspace:Raycast(From, -Normal * 0.8, RS.RayParams)
					if not Probe or Probe.Normal:Dot(Normal) < 0.95 or math.abs((Probe.Position - Hit.Position):Dot(Normal)) > 0.2 then
						Flat = false
						break
					end
				end
				if Flat then
					local Center = Hit.Position + Normal * (0.35 + Depth / 2)
					if Open(RS, CFrame.lookAt(Center, Center + Normal), Vector3.new(HalfW * 2, HalfH * 2, Depth)) then
						local Point = Hit.Position + Normal * 0.35
						if Free(RS, Point, math.max(4, HalfW * 1.6)) then
							return Point, Normal
						end
					end
				end
			end
		end
		return nil
	end

	local function BuildCane(RS, Point, S)
		local Base = CFrame.new(Point) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		for Index = 1, 6 do
			NewPart(RS, {
				Name = "Stripe",
				Size = Vector3.new(0.7 * S, 0.42 * S, 0.42 * S),
				CFrame = Base * CFrame.new(0, (0.35 + (Index - 1) * 0.7) * S, 0) * CFrame.Angles(0, 0, math.pi / 2),
				Color = Index % 2 == 1 and Palette.Red or Palette.White,
				Shape = Enum.PartType.Cylinder,
			})
		end
		local X, Y = 0, 4.2
		for Index, Theta in ipairs({ math.rad(25), math.rad(60), math.rad(95) }) do
			local DirX, DirY = math.sin(Theta), math.cos(Theta)
			NewPart(RS, {
				Name = "Hook",
				Size = Vector3.new(0.7 * S, 0.42 * S, 0.42 * S),
				CFrame = Base * CFrame.new((X + DirX * 0.35) * S, (Y + DirY * 0.35) * S, 0) * CFrame.Angles(0, 0, math.pi / 2 - Theta),
				Color = Index % 2 == 1 and Palette.White or Palette.Red,
				Shape = Enum.PartType.Cylinder,
			})
			X += DirX * 0.7
			Y += DirY * 0.7
		end
	end

	local function Gift(RS, Base, Lift, S, Color)
		local Center = Base * CFrame.new(0, Lift + 0.6 * S, 0)
		NewPart(RS, { Name = "Box", Size = Vector3.new(1.6 * S, 1.2 * S, 1.6 * S), CFrame = Center, Color = Color })
		NewPart(RS, { Name = "RibbonA", Size = Vector3.new(0.36 * S, 1.24 * S, 1.64 * S), CFrame = Center, Color = Palette.Gold })
		NewPart(RS, { Name = "RibbonB", Size = Vector3.new(1.64 * S, 1.24 * S, 0.36 * S), CFrame = Center, Color = Palette.Gold })
		NewPart(RS, { Name = "BowLeft", Size = Vector3.new(0.7 * S, 0.35 * S, 0.3 * S), CFrame = Center * CFrame.new(0.3 * S, 0.75 * S, 0) * CFrame.Angles(0, 0, 0.6), Color = Palette.Gold })
		NewPart(RS, { Name = "BowRight", Size = Vector3.new(0.7 * S, 0.35 * S, 0.3 * S), CFrame = Center * CFrame.new(-0.3 * S, 0.75 * S, 0) * CFrame.Angles(0, 0, -0.6), Color = Palette.Gold })
	end

	local function BuildPresent(RS, Point, S, Stack)
		local Base = CFrame.new(Point) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		Gift(RS, Base, 0, S, PresentColors[math.random(#PresentColors)])
		if Stack then
			Gift(RS, Base * CFrame.Angles(0, 0.5, 0), 1.2 * S, S * 0.55, PresentColors[math.random(#PresentColors)])
		end
	end

	local function BuildSnowman(RS, Point, S)
		local Base = CFrame.new(Point) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		local function Ball(Name, Diameter, Height, Color, X, Z)
			NewPart(RS, { Name = Name, Size = Vector3.one * Diameter * S, CFrame = Base * CFrame.new((X or 0) * S, Height * S, (Z or 0) * S), Color = Color, Shape = Enum.PartType.Ball })
		end
		Ball("Base", 1.6, 0.8, Palette.White)
		Ball("Middle", 1.2, 2.1, Palette.White)
		Ball("Head", 0.9, 3.05, Palette.White)
		Ball("EyeLeft", 0.14, 3.2, Color3.new(0, 0, 0), -0.17, -0.4)
		Ball("EyeRight", 0.14, 3.2, Color3.new(0, 0, 0), 0.17, -0.4)
		Ball("ButtonTop", 0.14, 2.4, Color3.new(0, 0, 0), 0, -0.58)
		Ball("ButtonMiddle", 0.14, 2.1, Color3.new(0, 0, 0), 0, -0.6)
		Ball("ButtonBottom", 0.14, 1.8, Color3.new(0, 0, 0), 0, -0.58)
		NewPart(RS, { Name = "Nose", Size = Vector3.new(0.14, 0.14, 0.5) * S, CFrame = Base * CFrame.new(0, 3.05 * S, -0.6 * S), Color = Color3.fromRGB(255, 130, 30) })
		NewPart(RS, { Name = "Scarf", Size = Vector3.new(0.25, 1, 1) * S, CFrame = Base * CFrame.new(0, 2.62 * S, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Palette.Red, Shape = Enum.PartType.Cylinder })
		NewPart(RS, { Name = "HatBrim", Size = Vector3.new(0.1, 1.1, 1.1) * S, CFrame = Base * CFrame.new(0, 3.5 * S, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(25, 25, 25), Shape = Enum.PartType.Cylinder })
		NewPart(RS, { Name = "HatTop", Size = Vector3.new(0.6, 0.65, 0.65) * S, CFrame = Base * CFrame.new(0, 3.85 * S, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(25, 25, 25), Shape = Enum.PartType.Cylinder })
	end

	local function BuildLollipop(RS, Point, S)
		local Base = CFrame.new(Point) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		NewPart(RS, { Name = "Stick", Size = Vector3.new(2.2, 0.15, 0.15) * S, CFrame = Base * CFrame.new(0, 1.1 * S, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Palette.White, Shape = Enum.PartType.Cylinder })
		local Candy = Palette.Red
		NewPart(RS, { Name = "Candy", Size = Vector3.new(0.25, 1.3, 1.3) * S, CFrame = Base * CFrame.new(0, 2.5 * S, 0), Color = Candy, Shape = Enum.PartType.Cylinder })
		NewPart(RS, { Name = "SwirlOuter", Size = Vector3.new(0.12, 0.9, 0.9) * S, CFrame = Base * CFrame.new(0.15 * S, 2.5 * S, 0), Color = Palette.White, Shape = Enum.PartType.Cylinder })
		NewPart(RS, { Name = "SwirlInner", Size = Vector3.new(0.14, 0.45, 0.45) * S, CFrame = Base * CFrame.new(0.17 * S, 2.5 * S, 0), Color = Candy, Shape = Enum.PartType.Cylinder })
		NewPart(RS, { Name = "SwirlBack", Size = Vector3.new(0.12, 0.9, 0.9) * S, CFrame = Base * CFrame.new(-0.15 * S, 2.5 * S, 0), Color = Palette.White, Shape = Enum.PartType.Cylinder })
	end

	local function BuildBaubles(RS, Ceiling)
		local Colors = Shuffle({ table.unpack(OrnamentColors) })
		local Count = math.random(2, 3)
		for Index = 1, Count do
			local Offset = Vector3.new((Index - (Count + 1) / 2) * 0.9, 0, (math.random() - 0.5) * 0.6)
			local Length = 1 + math.random() * 1.6
			local Top = Ceiling + Offset
			local Center = Top - Vector3.new(0, Length + 0.45, 0)
			if Open(RS, CFrame.new(Center), Vector3.new(1, 1, 1)) then
				NewPart(RS, { Name = "String", Size = Vector3.new(0.06, Length, 0.06), CFrame = CFrame.new(Top - Vector3.new(0, Length / 2, 0)), Color = Palette.Gold })
				NewPart(RS, { Name = "Cap", Size = Vector3.new(0.3, 0.2, 0.3), CFrame = CFrame.new(Top - Vector3.new(0, Length + 0.05, 0)), Color = Palette.Gold })
				NewPart(RS, { Name = "Bauble", Size = Vector3.new(0.9, 0.9, 0.9), CFrame = CFrame.new(Center), Color = Colors[(Index - 1) % #Colors + 1], Material = Enum.Material.Glass, Shape = Enum.PartType.Ball })
			end
		end
	end

	local function BuildStocking(RS, Point, Normal)
		local Base = CFrame.lookAt(Point, Point + Normal)
		NewPart(RS, { Name = "Cuff", Size = Vector3.new(0.95, 0.35, 0.3), CFrame = Base * CFrame.new(0, 0, 0.1), Color = Palette.White })
		NewPart(RS, { Name = "Leg", Size = Vector3.new(0.7, 1.1, 0.25), CFrame = Base * CFrame.new(0, -0.7, 0.1), Color = Palette.Red })
		NewPart(RS, { Name = "Foot", Size = Vector3.new(1.1, 0.5, 0.25), CFrame = Base * CFrame.new(-0.2, -1.4, 0.1), Color = Palette.Red })
		NewPart(RS, { Name = "Toe", Size = Vector3.new(0.4, 0.5, 0.27), CFrame = Base * CFrame.new(-0.6, -1.4, 0.1), Color = Palette.White })
		NewPart(RS, { Name = "Heel", Size = Vector3.new(0.35, 0.5, 0.27), CFrame = Base * CFrame.new(0.3, -1.4, 0.1), Color = Palette.White })
		NewPart(RS, { Name = "Hook", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = Base * CFrame.new(0.2, 0.25, 0.05), Color = Palette.Gold })
	end

	local function BuildWreath(RS, Point, Normal)
		local Base = CFrame.lookAt(Point, Point + Normal)
		for Index = 1, 12 do
			local Angle = (Index / 12) * math.pi * 2
			NewPart(RS, {
				Name = "Leaf",
				Size = Vector3.new(0.95, 0.95, 0.7),
				CFrame = Base * CFrame.new(math.cos(Angle) * 1.5, math.sin(Angle) * 1.5, 0.1),
				Color = Index % 2 == 0 and Palette.Pine or Palette.Leaf,
				Shape = Enum.PartType.Ball,
			})
		end
		for Index = 1, 4 do
			local Angle = (Index / 4) * math.pi * 2 + 0.4
			NewPart(RS, {
				Name = "Berry",
				Size = Vector3.new(0.35, 0.35, 0.35),
				CFrame = Base * CFrame.new(math.cos(Angle) * 1.5, math.sin(Angle) * 1.5, 0.5),
				Color = Palette.Red,
				Shape = Enum.PartType.Ball,
			})
		end
		NewPart(RS, { Name = "BowLeft", Size = Vector3.new(0.9, 0.45, 0.3), CFrame = Base * CFrame.new(0.4, -1.6, 0.5) * CFrame.Angles(0, 0, 0.5), Color = Palette.Red })
		NewPart(RS, { Name = "BowRight", Size = Vector3.new(0.9, 0.45, 0.3), CFrame = Base * CFrame.new(-0.4, -1.6, 0.5) * CFrame.Angles(0, 0, -0.5), Color = Palette.Red })
	end

	local function BuildLights(RS, Point, Normal)
		local Tangent = Normal:Cross(Vector3.yAxis).Unit
		local Plane = Point - Normal * 0.35
		local Placed = 0
		for Index = 1, 8 do
			local T = (Index - 1) / 7
			local Spot = Point + Tangent * ((T - 0.5) * 9) + Vector3.new(0, -math.sin(T * math.pi) * 0.9, 0)
			local Hit = workspace:Raycast(Spot, -Normal * 1.2, RS.RayParams)
			if Hit and Hit.Normal:Dot(Normal) > 0.95 and math.abs((Hit.Position - Plane):Dot(Normal)) < 0.25 then
				AddBulb(RS, Hit.Position + Hit.Normal * 0.3, Index, 0.55)
				Placed += 1
			end
		end
		if Placed > 0 then
			StartBlink()
		end
	end

	local function BuildWorldSprite(RS, Point)
		if World.Total >= 2500 or RS.Count >= RS.Limit then
			return
		end
		local Rows = SpriteMaps[SpriteKeys[math.random(#SpriteKeys)]]
		if World.Total + 14 > 2500 or RS.Count + 14 > RS.Limit then return end
		local Anchor = Instance.new("Part")
		Anchor.Name = "Anchor"
		Anchor.Anchored = true
		Anchor.CanCollide = false
		Anchor.CanQuery = false
		Anchor.CanTouch = false
		Anchor.CastShadow = false
		Anchor.Transparency = 1
		Anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		Anchor.CFrame = CFrame.new(Point)
		local Board = Instance.new("BillboardGui")
		Board.Size = UDim2.fromOffset(#Rows[1] * 3, #Rows * 3)
		Board.AlwaysOnTop = false
		Board.LightInfluence = 0
		Board.MaxDistance = 80
		Board.Active = false
		Board.Adornee = Anchor
		BuildSprite(Board, Rows, 3, UDim2.fromOffset(0, 0))
		Board.Parent = Anchor
		Anchor.Parent = RS.Current or RS.Folder
		World.Total += 14
		RS.Count += 14
	end

	local function DecorateTree(RS, Tree)
		local Frame, Size
		if Tree:IsA("Model") then
			Frame, Size = Tree:GetBoundingBox()
		else
			Frame, Size = Tree.CFrame, Tree.Size
		end
		if Size.Y < 4 then
			return
		end
		local Params = OverlapParams.new()
		Params.FilterType = Enum.RaycastFilterType.Exclude
		Params.FilterDescendantsInstances = { World.Folder, Tree }
		Params.RespectCanCollide = true
		Params.MaxParts = 2
		local function Clear(Position, Extent)
			return #workspace:GetPartBoundsInBox(CFrame.new(Position), Vector3.one * Extent, Params) == 0
		end
		local Center = Frame.Position
		local Bottom = Center.Y - Size.Y / 2
		local Spread = (Size.X + Size.Z) / 4
		local Top = Vector3.new(Center.X, Bottom + Size.Y + 0.6, Center.Z)
		if Clear(Top, 1.4) then
			local StarFrame = CFrame.new(Top) * CFrame.Angles(0, math.random() * math.pi, 0)
			NewPart(RS, { Name = "StarA", Size = Vector3.new(1.1, 1.1, 0.25), CFrame = StarFrame, Color = Palette.Gold, Material = Enum.Material.Neon })
			NewPart(RS, { Name = "StarB", Size = Vector3.new(1.1, 1.1, 0.25), CFrame = StarFrame * CFrame.Angles(0, 0, math.pi / 4), Color = Palette.Gold, Material = Enum.Material.Neon })
		end
		for _ = 1, 12 do
			local Height = 0.1 + math.random() * 0.75
			local Radius = Spread * (1 - Height) * 0.85 + 0.2
			local Angle = math.random() * math.pi * 2
			local Position = Vector3.new(Center.X + math.cos(Angle) * Radius, Bottom + Height * Size.Y, Center.Z + math.sin(Angle) * Radius)
			if Clear(Position, 0.8) then
				NewPart(RS, { Name = "Ornament", Size = Vector3.new(0.7, 0.7, 0.7), CFrame = CFrame.new(Position), Color = OrnamentColors[math.random(#OrnamentColors)], Material = Enum.Material.Glass, Shape = Enum.PartType.Ball })
			end
		end
		for Index = 1, 14 do
			local Height = 0.1 + (Index / 14) * 0.8
			local Radius = Spread * (1 - Height) * 0.9 + 0.25
			local Angle = Index * 0.9
			local Position = Vector3.new(Center.X + math.cos(Angle) * Radius, Bottom + Height * Size.Y, Center.Z + math.sin(Angle) * Radius)
			if Clear(Position, 0.5) then
				AddBulb(RS, Position, Index, 0.35)
			end
		end
		StartBlink()
	end

	local function BuildSnowCap(RS, Part)
		if not Part.Parent then
			return
		end
		local Size = Part.Size
		if not Open(RS, Part.CFrame * CFrame.new(0, Size.Y / 2 + 0.3, 0), Vector3.new(Size.X * 0.92, 0.2, Size.Z * 0.92)) then
			return
		end
		NewPart(RS, {
			Name = "Snow",
			Size = Vector3.new(Size.X * 0.92, 0.18, Size.Z * 0.92),
			CFrame = Part.CFrame * CFrame.new(0, Size.Y / 2 + 0.09, 0),
			Color = Palette.White,
			Material = Enum.Material.Snow,
		})
	end

	local function RestoreRoomColors(RS)
		for _, Part in ipairs(RS.Recolored) do
			local Original = World.Originals[Part]
			if Original and Part.Parent then
				for _, XmasColor in ipairs(RecolorColors) do
					if Part.Color == XmasColor then
						Part.Color = Original.Color
						break
					end
				end
			end
			World.Originals[Part] = nil
		end
		table.clear(RS.Recolored)
	end

	local function ClearDecor(RS)
		local Keep = RS.Groups.SnowCaps
		for _, Child in ipairs(RS.Folder:GetChildren()) do
			if Child ~= Keep then
				Child:Destroy()
			end
		end
		table.clear(RS.Groups)
		RS.Groups.SnowCaps = Keep
		World.Total = math.max(0, World.Total - (RS.Count - RS.CountSnow))
		RS.Count = RS.CountSnow
		table.clear(RS.Spots)
	end

	local function ClearSnow(RS)
		local Group = RS.Groups.SnowCaps
		if Group then
			Group:Destroy()
			RS.Groups.SnowCaps = nil
		end
		World.Total = math.max(0, World.Total - RS.CountSnow)
		RS.Count = math.max(0, RS.Count - RS.CountSnow)
		RS.CountSnow = 0
	end

	local function Pause(RS, Version, Counter)
		if os.clock() - Counter.T > 0.004 then
			task.wait()
			Counter.T = os.clock()
		end
		return World.Active and RS.Version == Version and RS.Room.Parent ~= nil
	end

	local function DoRecolor(RS, Density)
		local Candidates = {}
		for _, Part in ipairs(RS.Recolor) do
			if Part.Parent then
				Candidates[#Candidates + 1] = Part
			end
		end
		Shuffle(Candidates)
		local Amount = math.floor(#Candidates * Density * 0.05)
		for Index = 1, Amount do
			local Part = Candidates[Index]
			if not World.Originals[Part] then
				World.Originals[Part] = { Color = Part.Color }
			end
			RS.Recolored[#RS.Recolored + 1] = Part
			Part.Color = RecolorColors[math.random(#RecolorColors)]
		end
	end

	local function BuildDecor(RS, Version, Density)
		if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
		local Counter = { T = os.clock() }
		local Trees = Shuffle({ table.unpack(RS.Trees) })
		for Index = 1, math.min(#Trees, 6) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			if Trees[Index].Parent then
				Make(RS, "Trees", "Tree", DecorateTree, Trees[Index])
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, math.max(2, math.ceil(Density * 0.6)) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Point, Normal = WallSpot(RS, 4.6, 1.3, 0.8)
			if Point then
				Make(RS, "Lights", "LightString", BuildLights, Point, Normal)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, math.max(2, math.ceil(Density * 0.5)) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Point, Normal = WallSpot(RS, 1.9, 2.3, 0.9)
			if Point then
				Make(RS, "Wreaths", "Wreath", BuildWreath, Point, Normal)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, math.ceil(Density * 0.4) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Point, Normal = WallSpot(RS, 0.8, 1.6, 0.7)
			if Point then
				Make(RS, "Stockings", "Stocking", BuildStocking, Point, Normal)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, math.ceil(Density * 0.7) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Point = WallSpot(RS, 0.9, 0.9, 0.4)
			if Point then
				Make(RS, "Sprites", "Sprite", BuildWorldSprite, Point)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, Density do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Scale = 0.7 + math.random() * 0.5
			local Point = FloorPoint(RS, 0.9 * Scale + 0.1, 5 * Scale)
			if Point then
				Make(RS, "CandyCanes", "CandyCane", BuildCane, Point, Scale)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, Density + 1 do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Scale = 0.8 + math.random() * 0.6
			local Stack = math.random() < 0.4
			local Point = FloorPoint(RS, 1.1 * Scale, (Stack and 2.5 or 1.6) * Scale)
			if Point then
				Make(RS, "Presents", Stack and "PresentStack" or "Present", BuildPresent, Point, Scale, Stack)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, math.ceil(Density * 0.3) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Scale = 0.85 + math.random() * 0.4
			local Point = FloorPoint(RS, 1 * Scale, 4.4 * Scale)
			if Point then
				Make(RS, "Snowmen", "Snowman", BuildSnowman, Point, Scale)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, math.ceil(Density * 0.5) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
			local Scale = 0.8 + math.random() * 0.5
			local Point = FloorPoint(RS, 0.8 * Scale, 3.3 * Scale)
			if Point then
				Make(RS, "Lollipops", "Lollipop", BuildLollipop, Point, Scale)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		for _ = 1, math.ceil(Density * 0.5) do
			local Point = FloorPoint(RS, 0.6, 0.3)
			local Ceiling = Point and CeilingPoint(RS, Point, 4)
			if Ceiling then
				Make(RS, "Baubles", "BaubleCluster", BuildBaubles, Ceiling)
			end
			if not Pause(RS, Version, Counter) then
				return false
			end
		end
		return true
	end

	local function BuildSnow(RS, Version, Density)
		if World.Total >= 2500 or RS.Count >= RS.Limit then return true end
		local Counter = { T = os.clock() }
		RS.Counting = "Snow"
		local Candidates = Shuffle({ table.unpack(RS.Snow) })
		local Finished = true
		for Index = 1, math.min(#Candidates, Density * 4) do
			if World.Total >= 2500 or RS.Count >= RS.Limit then break end
			Make(RS, "SnowCaps", "SnowCap", BuildSnowCap, Candidates[Index])
			if not Pause(RS, Version, Counter) then
				Finished = false
				break
			end
		end
		RS.Counting = nil
		return Finished
	end

	local function Sync(RS, Force)
		if not World.Active or not RS.Scanned or not RS.Room.Parent then
			return
		end
		RS.Version += 1
		local Version = RS.Version
		local Density = Options.XmasWorldDensity and math.floor(Options.XmasWorldDensity.Value) or 4
		RS.Limit = 260 + Density * 60
		local WantRecolor = Feature("XmasWorldRecolor")
		local WantDecor = Feature("XmasDecorations")
		local WantSnow = Feature("XmasSnowAccum")
		if RS.Built.Recolor and (not WantRecolor or Force) then
			RestoreRoomColors(RS)
			RS.Built.Recolor = false
		end
		if WantRecolor and not RS.Built.Recolor then
			DoRecolor(RS, Density)
			RS.Built.Recolor = true
		end
		if not WantDecor or Force then
			ClearDecor(RS)
			RS.Built.Decor = false
		end
		if WantDecor and (not RS.Built.Decor or Force) then
			ClearDecor(RS)
			local Built = BuildDecor(RS, Version, Density)
			if Version ~= RS.Version then return end
			if not Built then
				ClearDecor(RS)
				RS.Built.Decor = false
				return
			end
			RS.Built.Decor = true
		end
		if not WantSnow or Force then
			ClearSnow(RS)
			RS.Built.Snow = false
		end
		if WantSnow and (not RS.Built.Snow or Force) then
			ClearSnow(RS)
			local Built = BuildSnow(RS, Version, Density)
			if Version ~= RS.Version then return end
			if not Built then
				ClearSnow(RS)
				RS.Built.Snow = false
				return
			end
			RS.Built.Snow = true
		end
	end

	local function ScanRoom(RS, Token)
		local Room = RS.Room
		local Cache = {}
		local InTree = {}
		local TreeModels = {}
		local Floors, Trees, Recolor, Snow = {}, {}, {}, {}
		local Last = os.clock()
		for _, Inst in ipairs(Room:GetDescendants()) do
			if os.clock() - Last > 0.005 then
				task.wait()
				Last = os.clock()
				if not Alive(Token) or not Room.Parent then
					return false
				end
			end
			local ParentInTree = InTree[Inst.Parent]
			if not ParentInTree then
				if Inst:IsA("Model") and IsTreeName(Inst.Name) and not Blocked(Inst, Room, Cache) then
					TreeModels[Inst] = true
					Trees[#Trees + 1] = Inst
				elseif Inst:IsA("BasePart") and IsTreeName(Inst.Name) and Inst.Size.Y >= 6 and not Blocked(Inst, Room, Cache) then
					TreeModels[Inst] = true
					Trees[#Trees + 1] = Inst
				end
			end
			InTree[Inst] = TreeModels[Inst] or ParentInTree or false
			if Inst:IsA("BasePart") and not InTree[Inst] and Inst.Transparency <= 0.9 and not Blocked(Inst, Room, Cache) then
				local Size = Inst.Size
				local Up = Inst.CFrame.UpVector.Y
				local Largest = math.max(Size.X, Size.Y, Size.Z)
				if Inst.CanCollide and Up > 0.95 and Size.X >= 6 and Size.Z >= 6 and Size.Y <= 3 then
					Floors[#Floors + 1] = Inst
				elseif Largest <= 14 and Inst.Transparency < 0.5 and Inst.Material ~= Enum.Material.Glass
					and Inst.Material ~= Enum.Material.ForceField and Inst.Material ~= Enum.Material.Neon then
					Recolor[#Recolor + 1] = Inst
					if Inst.CanCollide and Up > 0.95 and Size.X >= 2 and Size.Z >= 2 and Size.Y <= 10 then
						Snow[#Snow + 1] = Inst
					end
				end
			end
		end
		if not Alive(Token) or not Room.Parent then
			return false
		end
		if #Floors > 0 then
			local LowY = math.huge
			for _, Floor in ipairs(Floors) do
				LowY = math.min(LowY, Floor.Position.Y)
			end
			local Kept, Sum = {}, Vector3.zero
			for _, Floor in ipairs(Floors) do
				if Floor.Position.Y < LowY + 3 then
					Kept[#Kept + 1] = Floor
					Sum += Floor.Position
				end
			end
			Floors = Kept
			RS.Center = Sum / #Kept
			RS.LowY = LowY
		else
			RS.Center = Room:GetPivot().Position
		end
		local Boxed, BoxCF, BoxSize = pcall(function()
			return Room:GetBoundingBox()
		end)
		if not Boxed then
			BoxCF, BoxSize = CFrame.new(RS.Center), Vector3.new(40, 20, 40)
		end
		RS.BoxCF, RS.BoxSize = BoxCF, BoxSize
		RS.LowY = RS.LowY or (BoxCF.Position.Y - BoxSize.Y / 2)
		RS.Cache = Cache
		Truncate(Shuffle(Floors), 80)
		Truncate(Shuffle(Trees), 8)
		Truncate(Shuffle(Recolor), 400)
		Truncate(Shuffle(Snow), 200)
		RS.Floors, RS.Trees, RS.Recolor, RS.Snow = Floors, Trees, Recolor, Snow
		return true
	end

	local function CleanupRoom(Room, RS)
		if RS.DestroyConn then
			RS.DestroyConn:Disconnect()
			RS.DestroyConn = nil
		end
		if World.Rooms[Room] == RS then
			RS.Version += 1
			RestoreRoomColors(RS)
			World.Total = math.max(0, World.Total - RS.Count)
			RS.Count, RS.CountSnow = 0, 0
			World.Rooms[Room] = nil
		end
		if RS.Folder then
			RS.Folder:Destroy()
		end
	end

	local function ProcessRoom(Room, Token)
		if World.Rooms[Room] or not Room.Parent then
			return
		end
		local RS = {
			Room = Room,
			Folder = Instance.new("Folder"),
			Floors = {}, Trees = {}, Recolor = {}, Snow = {}, Recolored = {}, Spots = {}, Groups = {},
			Built = { Decor = false, Recolor = false, Snow = false },
			Count = 0, CountSnow = 0, Limit = 400, Version = 0, Scanned = false, Center = Vector3.zero,
		}
		local Success, Completed = pcall(function()
			RS.Folder.Name = RandomName()
			RS.Folder.Parent = World.Folder
			RS.Params = OverlapParams.new()
			RS.Params.FilterType = Enum.RaycastFilterType.Exclude
			RS.Params.FilterDescendantsInstances = { World.Folder }
			RS.Params.RespectCanCollide = true
			RS.Params.MaxParts = 4
			RS.RayParams = RaycastParams.new()
			RS.RayParams.FilterType = Enum.RaycastFilterType.Include
			RS.RayParams.FilterDescendantsInstances = { Room }
			RS.RayParams.RespectCanCollide = true
			RS.RayParams.IgnoreWater = true
			World.Rooms[Room] = RS
			RS.DestroyConn = Room.Destroying:Once(function()
				RS.DestroyConn = nil
				CleanupRoom(Room, RS)
			end)
			if not ScanRoom(RS, Token) then
				return false
			end
			RS.Scanned = true
			Sync(RS)
			return true
		end)
		if not Success then
			CleanupRoom(Room, RS)
			error(Completed, 0)
		end
		if not Completed then
			CleanupRoom(Room, RS)
		end
	end

	local function Pump(Token)
		if World.Pumping then
			return
		end
		World.Pumping = true
		RuntimeSpawn(function()
			while Alive(Token) and #World.Queue > 0 do
				local Room = table.remove(World.Queue, 1)
				local Success, Failure = pcall(ProcessRoom, Room, Token)
				if not Success then
					warn("[Abysall] Christmas world failed: " .. tostring(Failure))
				end
			end
			World.Pumping = false
			if World.Active and not XmasUnloaded and #World.Queue > 0 then
				Pump(World.Token)
			end
		end)
	end

	local function Push(Room)
		if not World.Active or World.Rooms[Room] or not Room.Parent or table.find(World.Queue, Room) then
			return
		end
		World.Queue[#World.Queue + 1] = Room
		Pump(World.Token)
	end

	local function Enqueue(Room, Delay)
		if not tonumber(Room.Name) or World.Rooms[Room] then
			return
		end
		if Delay > 0 then
			local Token = World.Token
			RuntimeDelay(Delay, function()
				if Alive(Token) then
					Push(Room)
				end
			end)
		else
			Push(Room)
		end
	end

	local function BindRooms(Rooms)
		if Rooms == World.RoomsFolder then return end
		World.Token += 1
		table.clear(World.Queue)
		if World.RoomConn then
			World.RoomConn:Disconnect()
			World.RoomConn = nil
		end
		World.RoomsFolder = Rooms
		for Room, RS in pairs(World.Rooms) do
			if not Rooms or Room.Parent ~= Rooms then CleanupRoom(Room, RS) end
		end
		if not Rooms then return end
		World.RoomConn = Rooms.ChildAdded:Connect(function(Room)
			if not XmasUnloaded and World.Active then Enqueue(Room, 0.8) end
		end)
		local List = Rooms:GetChildren()
		table.sort(List, function(A, B)
			return (tonumber(A.Name) or 0) > (tonumber(B.Name) or 0)
		end)
		for _, Room in ipairs(List) do Enqueue(Room, 0) end
	end

	local function WorldStart()
		if not World.Active then
			World.Active = true
			World.Token += 1
		end
		if not World.Folder or not World.Folder.Parent then
			World.Folder = Instance.new("Folder")
			World.Folder.Name = RandomName()
			World.Folder.Parent = workspace
		end
		if not World.WorkspaceConn then
			World.WorkspaceConn = workspace.ChildAdded:Connect(function(Child)
				if Child.Name == "CurrentRooms" and Child:IsA("Folder") then
					BindRooms(Child)
				end
			end)
			World.WorkspaceRemovedConn = workspace.ChildRemoved:Connect(function(Child)
				if Child == World.RoomsFolder then
					BindRooms(workspace:FindFirstChild("CurrentRooms"))
				elseif Child == World.Folder then
					World.Folder = nil
					if World.Active and not XmasUnloaded then
						BindRooms(nil)
						WorldStart()
					end
				end
			end)
		end
		BindRooms(workspace:FindFirstChild("CurrentRooms"))
	end
	local function WorldStop()
		World.Token += 1
		World.RebuildToken += 1
		World.Active = false
		if World.RoomConn then
			World.RoomConn:Disconnect()
			World.RoomConn = nil
		end
		if World.WorkspaceConn then
			World.WorkspaceConn:Disconnect()
			World.WorkspaceConn = nil
		end
		if World.WorkspaceRemovedConn then
			World.WorkspaceRemovedConn:Disconnect()
			World.WorkspaceRemovedConn = nil
		end
		World.RoomsFolder = nil
		for _, RS in pairs(World.Rooms) do
			RS.Version += 1
			if RS.DestroyConn then
				RS.DestroyConn:Disconnect()
				RS.DestroyConn = nil
			end
			RestoreRoomColors(RS)
		end
		for Part, Original in pairs(World.Originals) do
			if Part.Parent then
				for _, XmasColor in ipairs(RecolorColors) do
					if Part.Color == XmasColor then
						Part.Color = Original.Color
						break
					end
				end
			end
		end
		table.clear(World.Originals)
		if World.Folder then
			World.Folder:Destroy()
			World.Folder = nil
		end
		table.clear(World.Rooms)
		table.clear(World.Queue)
		table.clear(World.Bulbs)
		World.Total = 0
	end

	ScheduleRebuild = function(Latest)
		if not World.Active then
			return
		end
		World.RebuildToken += 1
		local Token = World.RebuildToken
		RuntimeDelay(0.4, function()
			if Token ~= World.RebuildToken or not World.Active then
				return
			end
			local Snapshot = {}
			local Newest, NewestRS = -1, nil
			for Room, RS in pairs(World.Rooms) do
				if RS.Scanned and Room.Parent then
					Snapshot[#Snapshot + 1] = RS
					local Number = tonumber(Room.Name) or 0
					if Number > Newest then
						Newest, NewestRS = Number, RS
					end
				end
			end
			if Latest == true then
				Snapshot = NewestRS and { NewestRS } or {}
			end
			for _, RS in ipairs(Snapshot) do
				if Token ~= World.RebuildToken or not World.Active then
					return
				end
				local Success, Failure = pcall(Sync, RS, Latest == true)
				if not Success then
					warn("[Abysall] Christmas world rebuild failed: " .. tostring(Failure))
				end
			end
		end)
	end

	local Hat = { Active = false, Generation = 0, Folder = nil, Conns = {}, HeadConn = nil, HeadWaitConn = nil }
	local Flurry = { Part = nil, Conn = nil }
	local Tint = { Effect = nil }

	local function HatClear()
		if Hat.HeadConn then Hat.HeadConn:Disconnect(); Hat.HeadConn = nil end
		if Hat.HeadWaitConn then Hat.HeadWaitConn:Disconnect(); Hat.HeadWaitConn = nil end
		if Hat.Folder then
			Hat.Folder:Destroy()
			Hat.Folder = nil
		end
	end

	local function HatAttach(Character)
		if Character ~= LocalPlayer.Character then
			return
		end
		Hat.Generation += 1
		local Generation = Hat.Generation
		HatClear()
		local Head = Character:FindFirstChild("Head")
		if not Head then
			Hat.HeadWaitConn = Character.ChildAdded:Connect(function(Child)
				if Child.Name == "Head" and Child:IsA("BasePart") then
					if Hat.HeadWaitConn then Hat.HeadWaitConn:Disconnect(); Hat.HeadWaitConn = nil end
					if Generation == Hat.Generation and Hat.Active and Character == LocalPlayer.Character then RuntimeSpawn(HatAttach, Character) end
				end
			end)
			return
		end
		if Generation ~= Hat.Generation or not Hat.Active or Character ~= LocalPlayer.Character or not Head:IsA("BasePart") or Character.Parent == nil then return end
		local K = Head.Size.Z
		local Top = Head.Size.Y / 2
		local Folder = Instance.new("Folder")
		Folder.Name = RandomName()
		local Parts = {}
		local function Piece(Size, Offset, Color, Shape)
			local Part = Instance.new("Part")
			Part.Name = "Hat"
			Part.Massless = true
			Part.CanCollide = false
			Part.CanQuery = false
			Part.CanTouch = false
			Part.CastShadow = false
			Part.Material = Enum.Material.SmoothPlastic
			Part.Color = Color
			Part.Size = Size * K
			if Shape then
				Part.Shape = Shape
			end
			Part.CFrame = Head.CFrame * CFrame.new(Offset.X * K, Top + Offset.Y * K, Offset.Z * K)
			local Weld = Instance.new("WeldConstraint")
			Weld.Part0 = Head
			Weld.Part1 = Part
			Weld.Parent = Part
			Part.Parent = Folder
			Parts[#Parts + 1] = Part
		end
		Piece(Vector3.new(1.3, 0.3, 1.3), Vector3.new(0, 0.1, 0), Palette.White)
		Piece(Vector3.new(1.05, 0.4, 1.05), Vector3.new(0, 0.45, 0.02), Palette.Red)
		Piece(Vector3.new(0.8, 0.4, 0.8), Vector3.new(0, 0.82, 0.12), Palette.Red)
		Piece(Vector3.new(0.55, 0.4, 0.55), Vector3.new(0, 1.12, 0.3), Palette.Red)
		Piece(Vector3.new(0.38, 0.38, 0.38), Vector3.new(0, 1.0, 0.55), Palette.Red)
		Piece(Vector3.new(0.4, 0.4, 0.4), Vector3.new(0, 0.78, 0.75), Palette.White, Enum.PartType.Ball)
		Folder.Parent = workspace
		Hat.Folder = Folder
		local function Mirror()
			for _, Part in ipairs(Parts) do
				Part.LocalTransparencyModifier = Head.LocalTransparencyModifier
			end
		end
		Mirror()
		Hat.HeadConn = Head:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(Mirror)
	end

	local function HatStart()
		if Hat.Active then
			return
		end
		Hat.Active = true
		Hat.Conns[#Hat.Conns + 1] = LocalPlayer.CharacterAdded:Connect(function(Character)
			RuntimeSpawn(HatAttach, Character)
		end)
		Hat.Conns[#Hat.Conns + 1] = LocalPlayer.CharacterRemoving:Connect(function()
			Hat.Generation += 1
			HatClear()
		end)
		if LocalPlayer.Character then
			RuntimeSpawn(HatAttach, LocalPlayer.Character)
		end
	end

	local function HatStop()
		Hat.Generation += 1
		Hat.Active = false
		for _, Connection in ipairs(Hat.Conns) do
			Connection:Disconnect()
		end
		table.clear(Hat.Conns)
		HatClear()
	end

	local function FlurryStop()
		if Flurry.Conn then
			Flurry.Conn:Disconnect()
			Flurry.Conn = nil
		end
		if Flurry.Part then
			Flurry.Part:Destroy()
			Flurry.Part = nil
		end
	end

	local function FlurryStart()
		if Flurry.Part and Flurry.Part.Parent then return end
		FlurryStop()
		local Part = Instance.new("Part")
		Part.Name = RandomName()
		Part.Anchored = true
		Part.CanCollide = false
		Part.CanQuery = false
		Part.CanTouch = false
		Part.CastShadow = false
		Part.Transparency = 1
		Part.Size = Vector3.new(60, 1, 60)
		local Emitter = Instance.new("ParticleEmitter")
		Emitter.Rate = 45
		Emitter.Lifetime = NumberRange.new(4, 6)
		Emitter.Speed = NumberRange.new(4, 7)
		Emitter.EmissionDirection = Enum.NormalId.Bottom
		Emitter.SpreadAngle = Vector2.new(25, 25)
		Emitter.Size = NumberSequence.new(0.2)
		Emitter.Color = ColorSequence.new(Palette.White)
		Emitter.LightEmission = 0.4
		Emitter.LightInfluence = 0
		Emitter.Transparency = NumberSequence.new(0.1)
		Emitter.Parent = Part
		local Camera = workspace.CurrentCamera
		if Camera then
			Part.CFrame = CFrame.new(Camera.CFrame.Position + Vector3.new(0, 12, 0))
		end
		Part.Parent = workspace
		Flurry.Part = Part
		Flurry.Conn = RunService.Heartbeat:Connect(function()
			local Current = workspace.CurrentCamera
			if Current and Part.Parent then
				Part.CFrame = CFrame.new(Current.CFrame.Position + Vector3.new(0, 12, 0))
			end
		end)
	end

	local function TintStop()
		if Tint.Effect then
			Tint.Effect:Destroy()
			Tint.Effect = nil
		end
	end

	local function TintStart()
		if Tint.Effect and Tint.Effect.Parent then return end
		Tint.Effect = nil
		local Effect = Instance.new("ColorCorrectionEffect")
		Effect.Name = RandomName()
		Effect.TintColor = Color3.fromRGB(255, 236, 226)
		Effect.Saturation = 0.12
		Effect.Contrast = 0.05
		Effect.Parent = game:GetService("Lighting")
		Tint.Effect = Effect
	end

	Refresh = function()
		if XmasUnloaded then
			return
		end
		ApplyTheme()
		UpdateOverlay()
		UpdateSounds()
		if Feature("XmasWorld") then
			WorldStart()
		else
			WorldStop()
		end
		if Feature("XmasHat") then
			HatStart()
		else
			HatStop()
		end
		if Feature("XmasWorldSnow") then
			FlurryStart()
		else
			FlurryStop()
		end
		if Feature("XmasWorldTint") then TintStart() else TintStop() end
		if not Feature("XmasRetroNotify") then DestroyNotifications() end
	end

	Tabs.Christmas = Window:AddTab("Christmas", "snowflake")

	Groupboxes.Xmas_Master = Tabs.Christmas:AddLeftGroupbox("Master")
	Groupboxes.Xmas_Master:AddToggle("XmasMaster", { Text = "Christmas Mode", Default = false, Tooltip = "Master switch for every Christmas feature." })
	Groupboxes.Xmas_Master:AddToggle("XmasTheme", { Text = "8-bit Theme", Default = true, Tooltip = "Applies the dark green, red, white and gold palette to the interface." })
	Groupboxes.Xmas_Master:AddToggle("XmasPixelFont", { Text = "Pixel Font", Default = false, Tooltip = "Uses the Arcade pixel font for interface text." })
	Groupboxes.Xmas_Master:AddToggle("XmasRetroNotify", { Text = "Retro Notifications", Default = true, Tooltip = "Adds a pixel marker to notification titles." })
	Groupboxes.Xmas_Master:AddButton({
		Text = "Test Notification",
		Func = function()
			Functions.Notify({ Title = "Merry Christmas!", Body = "Ho ho ho." })
		end,
	})

	Groupboxes.Xmas_Snow = Tabs.Christmas:AddLeftGroupbox("Window Effects")
	Groupboxes.Xmas_Snow:AddToggle("XmasSnowfall", { Text = "Snowfall", Default = true, Tooltip = "Pixel snowflakes fall across the window." })
	Groupboxes.Xmas_Snow:AddSlider("XmasSnowAmount", { Text = "Snowflake Amount", Min = 5, Max = 80, Default = 30, Rounding = 0, Compact = true })
	Groupboxes.Xmas_Snow:AddToggle("XmasSnowAccum", { Text = "Snow Accumulation", Default = true, Tooltip = "Snow pile and icicles on the window, and snow caps in the world." })
	Groupboxes.Xmas_Snow:AddToggle("XmasDecorations", { Text = "Christmas Decorations", Default = true, Tooltip = "Pixel-art decorations and blinking lights on the window, and decorations in the world." })

	Groupboxes.Xmas_Extras = Tabs.Christmas:AddLeftGroupbox("Extras")
	Groupboxes.Xmas_Extras:AddToggle("XmasHat", { Text = "Santa Hat", Default = true, Tooltip = "Puts a pixel Santa hat on your head. Only you can see it." })
	Groupboxes.Xmas_Extras:AddToggle("XmasWorldSnow", { Text = "Falling Snow Around You", Default = false, Tooltip = "Snow particles that follow your camera." })
	Groupboxes.Xmas_Extras:AddToggle("XmasWorldTint", { Text = "Warm Christmas Lighting", Default = false, Tooltip = "Adds a warm color tint to the whole screen." })

	Groupboxes.Xmas_Sound = Tabs.Christmas:AddRightGroupbox("Sounds")
	Groupboxes.Xmas_Sound:AddToggle("XmasSounds", { Text = "Christmas Sounds", Default = true, Tooltip = "Plays jingle-pitched sounds for buttons, toggles, dropdowns, tabs and notifications." })
	Groupboxes.Xmas_Sound:AddSlider("XmasSoundVolume", { Text = "Volume", Min = 0, Max = 100, Default = 50, Rounding = 0, Compact = true })
	Groupboxes.Xmas_Sound:AddInput("XmasSoundId", { Text = "Custom Sound ID", Default = "", Numeric = true, Finished = true, Placeholder = "Optional asset ID" })
	Groupboxes.Xmas_Sound:AddButton({
		Text = "Test Sound",
		Func = function()
			if not Feature("XmasSounds") then
				Functions.Notify({ Title = "Enable Christmas Mode and Christmas Sounds first." })
				return
			end
			PlaySound("Notify", true)
		end,
	})

	Groupboxes.Xmas_World = Tabs.Christmas:AddRightGroupbox("World")
	Groupboxes.Xmas_World:AddToggle("XmasWorld", { Text = "Christmas-ify World", Default = false, Tooltip = "Client-side decoration of the rooms around you." })
	Groupboxes.Xmas_World:AddToggle("XmasWorldRecolor", { Text = "Recolor Objects", Default = true, Tooltip = "Randomly recolors suitable props in Christmas colors." })
	Groupboxes.Xmas_World:AddSlider("XmasWorldDensity", { Text = "Decoration Density", Min = 1, Max = 10, Default = 4, Rounding = 0, Compact = true, Tooltip = "Applies to the current room right away and to every new room." })
	Groupboxes.Xmas_World:AddButton({
		Text = "Restore Original World",
		DoubleClick = true,
		Tooltip = "Removes every decoration and restores every recolored object.",
		Func = function()
			WorldStop()
			if Toggles.XmasWorld.Value then
				Toggles.XmasWorld:SetValue(false)
			end
			Functions.Notify({ Title = "World restored.", Body = "Christmas-ify World has been turned off." })
		end,
	})

	for _, Name in ipairs({ "XmasMaster", "XmasTheme", "XmasPixelFont", "XmasRetroNotify", "XmasSnowfall", "XmasSounds", "XmasWorld", "XmasHat", "XmasWorldSnow", "XmasWorldTint" }) do
		Toggles[Name]:OnChanged(Refresh)
	end
	for _, Name in ipairs({ "XmasSnowAccum", "XmasDecorations", "XmasWorldRecolor" }) do
		Toggles[Name]:OnChanged(function()
			Refresh()
			ScheduleRebuild()
		end)
	end
	Options.XmasSnowAmount:OnChanged(function()
		if Feature("XmasSnowfall") then
			Refresh()
		end
	end)
	Options.XmasWorldDensity:OnChanged(function()
		ScheduleRebuild(true)
	end)

	CleanupChristmas = function()
		if XmasUnloaded then
			if NotifyWrapper and Functions.Notify == NotifyWrapper then
				Functions.Notify = OriginalNotify
			end
			return
		end
		if Toggles.XmasMaster then
			pcall(function()
				Toggles.XmasMaster:SetValue(false)
			end)
		end
		XmasUnloaded = true
		XmasState.SoundToken += 1
		XmasState.SoundsActive = false
		local function CleanupStep(Callback)
			local Success, Failure = pcall(Callback)
			if not Success then
				warn("[Abysall] Christmas cleanup failed: " .. tostring(Failure))
			end
		end
		for _, Connection in ipairs(XmasConns) do
			CleanupStep(function()
				Connection:Disconnect()
			end)
		end
		table.clear(XmasConns)
		if SoundConn then
			CleanupStep(function()
				SoundConn:Disconnect()
			end)
			SoundConn = nil
		end
		CleanupStep(WorldStop)
		CleanupStep(DestroyOverlay)
		CleanupStep(ApplyTheme)
		CleanupStep(DestroyPool)
		CleanupStep(DestroyNotifications)
		CleanupStep(HatStop)
		CleanupStep(FlurryStop)
		CleanupStep(TintStop)
		for _, Entry in ipairs(Wrapped) do
			CleanupStep(function()
				Entry.Object.SetValue = Entry.Own
			end)
		end
		table.clear(Wrapped)
		if NotifyWrapper and Functions.Notify == NotifyWrapper then
			Functions.Notify = OriginalNotify
		end
	end

	Refresh()
	end)
	if not XmasOk then
		warn("[Abysall] Christmas module failed to load: " .. tostring(XmasError))
	end
end


while not Globals.MainUI and not Unloading do task.wait() end
if Unloading then return end
Abysall.Interface.ApplySettingsTab(Window)
Functions.Notify({ Title = "Successfully loaded in " .. math.floor((tick() - LoadStart) * 1000) / 1000 .. " seconds." , Body = "Press '" .. tostring(Options.MenuKeybind.Value) .. "' to toggle the UI."})

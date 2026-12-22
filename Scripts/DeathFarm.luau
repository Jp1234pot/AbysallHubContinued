while not game:IsLoaded() do
	task.wait(1)
end

print("Abysall Hub death farm for DOORS, created by FireBacon (bocaj111004)")
print("dsc.gg/abysallhub")

local Services = setmetatable({}, {
	__index = function(self, Key)
		return game:GetService(Key)
	end
})

local QueueTeleport = queue_on_teleport or queueonteleport
local TeleportCode = [==[local Success, Source = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/fix/doors-lifecycle-audit-2026-12-21/Scripts/DeathFarm.luau")
if Success and type(Source) == "string" then
  local Compiled, Chunk = pcall(loadstring, Source)
  if Compiled and type(Chunk) == "function" then pcall(Chunk) end
end]==]

local function QueueRun()
	if type(QueueTeleport) ~= "function" then
		return false
	end
	return pcall(QueueTeleport, TeleportCode)
end

local LocalPlayer = Services.Players.LocalPlayer
local RemotesFolder = Services.ReplicatedStorage:FindFirstChild("RemotesFolder")
local GameData = Services.ReplicatedStorage:FindFirstChild("GameData")

local function SendCaption(Text)
	if not RemotesFolder then
		return false
	end

	local Caption = RemotesFolder:FindFirstChild("Caption")
	if firesignal and Caption and Caption.OnClientEvent then
		local Success = pcall(firesignal, Caption.OnClientEvent, "[Abysall Hub] " .. Text)
		if Success then return true end
	end

	local CaptionClient = RemotesFolder:FindFirstChild("CaptionClient")
	if CaptionClient then
		return pcall(function()
			CaptionClient:Fire("[Abysall Hub] " .. Text)
		end)
	end

	return false
end

if not RemotesFolder then
	warn("[Abysall Hub] DeathFarm stopped: RemotesFolder is unavailable.")
	return
end

if game.PlaceId == 6516141723 then
	SendCaption("Joining a run...")
	QueueRun()
	RemotesFolder.CreateElevator:FireServer({
		Mods = {},
		Settings = {},
		Destination = "Hotel",
		FriendsOnly = false,
		MaxPlayers = "1"
	})
	return
end

local Floor = GameData and GameData:FindFirstChild("Floor")
if Floor and Floor.Value ~= "Hotel" then
	if QueueTeleport then QueueTeleport([==[
		local RemotesFolder = game:GetService("ReplicatedStorage").RemotesFolder
		local function SendCaption(Text)
			if firesignal then
				firesignal(RemotesFolder.Caption.OnClientEvent, "[Abysall Hub] " .. Text)
			else
				RemotesFolder.CaptionClient:Fire("[Abysall Hub] " .. Text)
			end
		end

		local QueueTeleport = queue_on_teleport or queueonteleport
		if QueueTeleport then QueueTeleport([=[local Success, Source = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/fix/doors-lifecycle-audit-2026-12-21/Scripts/DeathFarm.luau")
if Success and type(Source) == "string" then
  local Chunk = loadstring(Source)
  if type(Chunk) == "function" then Chunk() end
end]=]) end

		SendCaption("Joining a run...")
		RemotesFolder.CreateElevator:FireServer({
			Mods = {},
			Settings = {},
			Destination = "Hotel",
			FriendsOnly = false,
			MaxPlayers = "1"
		})
		
	]==]) end
	RemotesFolder.Lobby:FireServer()
	return
end

if game.PlaceId ~= 6839171747 then
	if QueueTeleport then QueueTeleport([==[
		local RemotesFolder = game:GetService("ReplicatedStorage").RemotesFolder
		local function SendCaption(Text)
			if firesignal then
				firesignal(RemotesFolder.Caption.OnClientEvent, "[Abysall Hub] " .. Text)
			else
				RemotesFolder.CaptionClient:Fire("[Abysall Hub] " .. Text)
			end
		end

		local QueueTeleport = queue_on_teleport or queueonteleport
		if QueueTeleport then QueueTeleport([=[local Success, Source = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/fix/doors-lifecycle-audit-2026-12-21/Scripts/DeathFarm.luau")
if Success and type(Source) == "string" then
  local Chunk = loadstring(Source)
  if type(Chunk) == "function" then Chunk() end
end]=]) end

		SendCaption("Joining a run...")
		RemotesFolder.CreateElevator:FireServer({
			Mods = {},
			Settings = {},
			Destination = "Hotel",
			FriendsOnly = false,
			MaxPlayers = "1"
		})
		
	]==]) end
	Services.TeleportService:Teleport(6516141723)
	return
end

local CurrentRooms = Services.Workspace:WaitForChild("CurrentRooms", 30)
if not CurrentRooms then
	warn("[Abysall Hub] DeathFarm stopped: CurrentRooms did not load.")
	return
end

if #CurrentRooms:GetChildren() > 1 or LocalPlayer.Character then
	SendCaption("Run has already started, joining a new run for best experience...")
	if QueueTeleport then QueueTeleport(TeleportCode) end
	RemotesFolder.PlayAgain:FireServer()
	return
end

while #CurrentRooms:GetChildren() < 1 or not LocalPlayer.Character do
	task.wait(1)
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 30)
local MainUI = PlayerGui and PlayerGui:WaitForChild("MainUI", 30)
if not MainUI then
	warn("[Abysall Hub] DeathFarm stopped: MainUI did not load.")
	return
end

if MainUI:FindFirstChild("ItemShop") then
	MainUI.ItemShop.Visible = false
	RemotesFolder.PreRunShop:FireServer({}, true)
end

task.wait(1)

local SkipPrompt = Services.Workspace:FindFirstChild("SkipPrompt", true)
if SkipPrompt and type(fireproximityprompt) == "function" then
	pcall(fireproximityprompt, SkipPrompt)
end

local LuggageCart = Services.Workspace:FindFirstChild("Luggage_Cart_Crouch", true)
if LuggageCart then
	LuggageCart:Destroy()
end

local function WalkPosition(TargetPosition)
	if typeof(TargetPosition) ~= "Vector3" then
		return false
	end

	local Character = LocalPlayer.Character
	if not Character then
		return false
	end

	local RootPart = Character:WaitForChild("HumanoidRootPart", 10)
	local Humanoid = Character:WaitForChild("Humanoid", 10)
	if not RootPart or not Humanoid or Humanoid.Health <= 0 then
		return false
	end

	local Finished = false
	local StartedAt = os.clock()
	local Connection
	Connection = Services.RunService.RenderStepped:Connect(function()
		if LocalPlayer.Character ~= Character or not RootPart.Parent or Humanoid.Health <= 0 then
			Finished = true
			return
		end

		Humanoid:MoveTo(TargetPosition)
		if (RootPart.Position - TargetPosition).Magnitude < 6 then
			Finished = true
		end
	end)

	while not Finished and os.clock() - StartedAt < 30 do
		task.wait()
	end

	if Connection then
		Connection:Disconnect()
	end
	task.wait()

	return Finished
end
task.wait(1)

local StartRoom = CurrentRooms:WaitForChild("0", 30)
if not StartRoom then
	warn("[Abysall Hub] DeathFarm stopped: starting room did not load.")
	return
end

local Assets = StartRoom:FindFirstChild("Assets")
if Assets then
	for _, Object in ipairs(Assets:GetChildren()) do
		local Collision = Object:FindFirstChild("Collision")
		if Object.Name == "Potted_Plant" and Collision then
			Collision.CanCollide = false
		end
	end
end

local function FirePrompt(Prompt)
	if not Prompt or type(fireproximityprompt) ~= "function" then
		return false
	end
	return pcall(fireproximityprompt, Prompt)
end

SendCaption("Getting the key...")
local Door = StartRoom:FindFirstChild("Door")
local DoorLock = Door and Door:FindFirstChild("Lock")
if not DoorLock or not WalkPosition(DoorLock.Position) then
	warn("[Abysall Hub] DeathFarm stopped: starting door is unavailable.")
	return
end
DoorLock.CanCollide = false

local Key = StartRoom:FindFirstChild("KeyObtain", true)
local KeyHitbox = Key and Key:FindFirstChild("Hitbox")
if not KeyHitbox or not WalkPosition(KeyHitbox.Position) then
	warn("[Abysall Hub] DeathFarm stopped: key is unavailable.")
	return
end
FirePrompt(Key:FindFirstChild("ModulePrompt", true))

SendCaption("Got the key, opening the door...")
Door = StartRoom:FindFirstChild("Door")
DoorLock = Door and Door:FindFirstChild("Lock")
if not DoorLock or not WalkPosition(DoorLock.Position) then
	warn("[Abysall Hub] DeathFarm stopped: door could not be reached.")
	return
end
DoorLock.CanCollide = false
FirePrompt(Door:FindFirstChild("UnlockPrompt", true))

local RoomDeadline = os.clock() + 90
while not CurrentRooms:FindFirstChild("2") and os.clock() < RoomDeadline do
	task.wait(0.25)
end
if not CurrentRooms:FindFirstChild("2") then
	warn("[Abysall Hub] DeathFarm stopped: room 2 did not load.")
	return
end

local Died = false
if type(replicatesignal) == "function" and LocalPlayer.Kill then
	Died = pcall(replicatesignal, LocalPlayer.Kill)
end
if not Died then
	SendCaption("Please wait around 20 seconds to die")
	local Underwater = RemotesFolder:FindFirstChild("Underwater")
	if not Underwater then
		warn("[Abysall Hub] DeathFarm stopped: death remote is unavailable.")
		return
	end
	Underwater:FireServer(true)
end

local DeathDeadline = os.clock() + 120
while LocalPlayer:GetAttribute("Alive") ~= false and os.clock() < DeathDeadline do
	task.wait(0.25)
end
if LocalPlayer:GetAttribute("Alive") ~= false then
	warn("[Abysall Hub] DeathFarm stopped: death was not detected.")
	return
end

SendCaption("Player has died, joining a new run...")
RemotesFolder.PlayAgain:FireServer()
QueueRun()

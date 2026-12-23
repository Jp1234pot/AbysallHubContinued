if type(Abysall) == "table" and type(Abysall.Interface) == "table"
    and Abysall.Interface.Library and Abysall.Environment and Abysall.ESPLibrary then
    return
end
local GameList = {
  [2440500124] = "Doors"
}

local BaseUrl = "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/9eb228014be6d998bd93c0b11565b75d7167fa98/"
local function LoadRemote(URL, ...)
  local Success, Source = pcall(game.HttpGet, game, URL)
  assert(Success and type(Source) == "string", tostring(Source))
  local Chunk, CompileError = loadstring(Source)
  assert(type(Chunk) == "function", tostring(CompileError))
  local Ran, Result = pcall(Chunk, ...)
  assert(Ran, tostring(Result))
  return Result
end

local CurrentGame = GameList[game.GameId]
if CurrentGame then
    LoadRemote(BaseUrl .. "Games/" .. CurrentGame .. "/Loader.luau")
    return
end

getgenv().Abysall = {
  Legit = true,
  LoadRemote = LoadRemote,
  Environment = LoadRemote(BaseUrl .. "Components/Environment.luau"),
  ESPLibrary = LoadRemote(BaseUrl .. "Components/ESP.luau")
}

local function CloneReference(Object)
    if Abysall and Abysall.Environment.cloneref then
        return Abysall.Environment.cloneref(Object)
    else
        return Object
    end
end

local Services = setmetatable({}, {
    __index = function(self, Name)
        return CloneReference(game:GetService(Name))
    end
})

if Abysall.Environment.writefile and Abysall.Environment.readfile and Abysall.Environment.isfile then
    if not Abysall.Environment.isfile("Abysall/UserData.json") then
        local Data = {
            TotalExecutions = 0,
            UILibrary = "Obsidian"
        }
        Abysall.Environment.writefile("Abysall/UserData.json", Services.HttpService:JSONEncode(Data))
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

    Abysall.Environment.writefile("Abysall/UserData.json", Services.HttpService:JSONEncode(Decoded))
end

Abysall.Interface = LoadRemote(BaseUrl .. "Components/Interface.luau")
Abysall.Analytics = LoadRemote(BaseUrl .. "Components/Analytics.luau")

LoadRemote(BaseUrl .. "Games/Universal/Loader.luau")

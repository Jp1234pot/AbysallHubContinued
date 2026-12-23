local BaseUrl = "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/4faca1827135a0b7aa34fdc5cc225dfbc1905110/"

local Success, Source = pcall(game.HttpGet, game, BaseUrl .. (game.PlaceId == 6516141723 and "Games/Doors/Lobby.luau" or "Games/Doors/Main.luau"))
assert(Success and type(Source) == "string", tostring(Source))
local Chunk, CompileError = loadstring(Source)
assert(type(Chunk) == "function", tostring(CompileError))
local Ran, Result = pcall(Chunk)
assert(Ran, tostring(Result))

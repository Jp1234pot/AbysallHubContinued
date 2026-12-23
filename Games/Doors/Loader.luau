local BaseUrl = "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/ea080b82f26cf70e31069bd71786c9d6e751c9db/"

local Success, Source = pcall(game.HttpGet, game, BaseUrl .. (game.PlaceId == 6516141723 and "Games/Doors/Lobby.luau" or "Games/Doors/Main.luau"))
assert(Success and type(Source) == "string", tostring(Source))
local Chunk, CompileError = loadstring(Source)
assert(type(Chunk) == "function", tostring(CompileError))
local Ran, Result = pcall(Chunk)
assert(Ran, tostring(Result))

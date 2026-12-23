local BaseUrl = "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/3505b7cede0dd42d991aebff2278a6fa3f996629/"

local Success, Source = pcall(game.HttpGet, game, BaseUrl .. (game.PlaceId == 6516141723 and "Games/Doors/Lobby.luau" or "Games/Doors/Main.luau"))
assert(Success and type(Source) == "string", tostring(Source))
local Chunk, CompileError = loadstring(Source)
assert(type(Chunk) == "function", tostring(CompileError))
local Ran, Result = pcall(Chunk)
assert(Ran, tostring(Result))

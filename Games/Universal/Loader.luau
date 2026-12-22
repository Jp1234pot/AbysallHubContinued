local BaseUrl = "https://raw.githubusercontent.com/Jp1234pot/AbysallHubContinued/fix/doors-lifecycle-audit-2026-12-21/"
local Success, Source = pcall(game.HttpGet, game, BaseUrl .. "Games/Universal/Main.luau")
assert(Success and type(Source) == "string", tostring(Source))
local Chunk, CompileError = loadstring(Source)
assert(type(Chunk) == "function", tostring(CompileError))
local Ran, Result = pcall(Chunk)
assert(Ran, tostring(Result))

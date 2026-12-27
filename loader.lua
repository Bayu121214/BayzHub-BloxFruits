-- BAYZ HUB | BLOX FRUITS
-- Delta-compatible entry point for the informational GUI.
-- Replace USERNAME with your GitHub username after uploading the repository.
local BASE = "https://raw.githubusercontent.com/USERNAME/BayzHub-BloxFruits/main/"

local function fetch(path)
    local url = BASE .. path
    local ok, response = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok then
        error("[Bayz Hub] Failed to download " .. path .. ": " .. tostring(response))
    end
    return response
end

local function executeModule(path)
    local source = fetch(path)
    local compiler = loadstring or load
    if type(compiler) ~= "function" then
        error("[Bayz Hub] This executor does not expose a Lua compiler.")
    end
    local chunk, compileError = compiler(source, "@BayzHub/" .. path)
    if not chunk then error("[Bayz Hub] Compile error in " .. path .. ": " .. tostring(compileError)) end
    return chunk()
end

local env = (type(getgenv) == "function" and getgenv()) or _G
env.BayzHubData = executeModule("src/data.lua")
executeModule("src/ui.lua")

# Bayz Hub | Blox Fruits

Modular informational GUI package intended for a Roblox client-side Lua executor. It is not a Roblox Studio project.

## Files
- `loader.lua` — entry point. Downloads the data module and UI from GitHub Raw.
- `src/data.lua` — fruit index, update notes, and guide data.
- `src/ui.lua` — GUI, sidebar, themes, player-local read-only stats, and navigation.

## GitHub setup
1. Create a repository named `BayzHub-BloxFruits`.
2. Upload `loader.lua`, `README.md`, and the `src` folder while preserving the folder structure.
3. Edit `loader.lua`: replace `USERNAME` with your GitHub username.
4. Commit the change and wait until the files are visible on GitHub.
5. Use this entry point in Delta:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/USERNAME/BayzHub-BloxFruits/main/loader.lua"))()
```

Replace `USERNAME` in the URL with your GitHub username.

## Scope
This package is an informational GUI: dashboard, local player readouts, searchable fruit notes, guide pages, and themes. It does not include auto-farm, auto-attack, remote-event abuse, anti-cheat bypass, or other gameplay automation. Use at your own risk; executor compatibility and Roblox client changes can affect GUI behavior.

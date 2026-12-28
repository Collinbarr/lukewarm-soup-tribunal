# lukewarm soup tribunal

a small roblox ui library. it lives in `getgenv().library`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local window = getgenv().library:window()
local section = window:tab("combat"):section("main", "left")

section:toggle({ name = "option", default = true, callback = print })
```

- `library:window({ title = "spectral", accenttitle = "scripts", size = Vector2.new(500, 440) })` makes a draggable window
- `window:tab("combat")` adds a tab to the sidebar, `tab:subtab("general")` adds a subtab under it
- `tab:section("main", "left")` adds a titled box to a tab or subtab, on the left or right
- `section:toggle({ name, default, callback })` adds an on/off box, `toggle:set(true)` changes it and `toggle.value` reads it
- right control shows or hides the ui, change it with `library.togglekey`
- `library:toggle()` does the same from a script
- `library:unload()` removes everything
- `library.theme` holds the colors, change them before making a window

assets live in `SpectralScripts/assets` in your executor's workspace folder.

the font is verdana, which can't be shared here. copy `verdana.ttf` and `verdanab.ttf` from `C:/Windows/Fonts` into that folder, or the library uses roblox's built-in arimo.

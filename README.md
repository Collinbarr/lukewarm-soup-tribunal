# lukewarm soup tribunal

a small roblox ui library. it lives in `getgenv().library`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local window = getgenv().library:window()
local section = window:tab("combat"):section("main", "left")

section:toggle({ name = "option", default = true, callback = print })
```

- `library:window({ title = "spectral", accenttitle = "scripts", build = "developer", size = Vector2.new(560, 480) })` makes a draggable window
- `window:tab("combat")` adds a tab to the sidebar, `window:tab("configs", "bottom")` pins one to the bottom, `tab:subtab("general")` adds a subtab under it
- `tab:section("main", "left")` adds a titled box to a tab or subtab, on the left or right
- `section:toggle({ name, default, callback })` adds an on/off box, `toggle:set(true)` changes it and `toggle.value` reads it
- `section:slider({ name, min, max, default, step, suffix, callback })` adds a slider, `slider:set(50)` changes it and `slider.value` reads it
- `section:button({ name, callback })` adds a button, give it 2 or 3 tables to put that many in one row: `section:button({ name = "save" }, { name = "load" })`
- `section:colorpicker({ name, default, alpha, callback })` adds a color swatch that opens a picker, `picker:set(color, alpha)` changes it, `picker.color` and `picker.alpha` read it. alpha goes from 0, invisible, to 1, solid
- `section:dropdown({ name, items, default, callback })` adds a dropdown and `section:list({ name, items, default, rows, callback })` a scrolling list. both have `:set(item)`, `:setitems(items)` and `.value`
- add `multi = true` to a dropdown or list to pick any number of items, then `default`, `:set`, `.value` and the callback use a list: `dropdown:set({ "head", "torso" })`
- `section:textfield({ name, default, placeholder, callback })` adds a box to type in, the callback runs when typing ends. `field:set("text")` changes it and `field.value` reads it
- `toggle:settings()` puts a cog on the right of a toggle, it opens a popup you add options to like a section: `toggle:settings():toggle({ name = "setting" })`
- right control shows or hides the ui, change it with `library.togglekey`
- `library:toggle()` does the same from a script
- `library:setshine(false)` turns off the moving shine, `library:setshineparts({ "accent bar", "title", "groupboxes" })` chooses what has it
- `library:unload()` removes everything
- `library.theme` holds the colors, change them before making a window

assets are saved to `SpectralScripts/assets` in your executor's workspace folder the first time the library runs.

the font is verdana by microsoft, downloaded from the [allsky](https://github.com/AllskyTeam/allsky) repo. if that fails, the library uses roblox's built-in arimo.

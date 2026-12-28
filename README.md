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
- `section:colorpicker({ name, default, alpha, callback })` adds a color swatch that opens a picker, `picker:set(color, alpha)` changes it, `picker.color` and `picker.alpha` read it. alpha goes from 0, invisible, to 1, solid, and `alpha = false` leaves it out. right click it to copy or paste the color
- `toggle:colorpicker({ name, default, alpha, callback })` adds a color picker to the right of a toggle, in the same row. a toggle can have more than one
- `section:dropdown({ name, items, default, callback })` adds a dropdown and `section:list({ name, items, default, rows, callback })` a scrolling list, `fill = true` makes the list and its section as tall as the page. both have `:set(item)`, `:setitems(items)` and `.value`
- add `multi = true` to a dropdown or list to pick any number of items, then `default`, `:set`, `.value` and the callback use a list: `dropdown:set({ "head", "torso" })`
- `section:textfield({ name, default, placeholder, callback })` adds a box to type in, the callback runs when typing ends. `field:set("text")` changes it and `field.value` reads it
- `section:hotkey({ name, default, mode, callback })` adds a key that turns something on and off, `default` is a key like `Enum.KeyCode.E`. the callback gets if it's active, and so does `hotkey.active`. press it to pick another key, backspace removes the key and escape keeps the old one. right click it to pick the mode: `"hold"`, `"toggle"` or `"always"`. `hotkey:set(key, mode)` changes both
- `toggle:hotkey({ default, mode })` adds a key to the right of a toggle that turns the toggle on and off
- `section:label("text")` adds a line of text, `label:set("text")` changes it
- `toggle:settings()` puts three dots on the right of a toggle, they open a popup you add options to like a section: `toggle:settings():toggle({ name = "setting" })`
- `toggle:children()` returns a section for options that belong to a toggle: `toggle:children():slider({ name = "amount" })`. they're under it, joined by lines, and fold away while it's off. `toggle:children({ always = true })` keeps them visible, and children can have their own children
- `tab:preview({ title, draw })` shows your avatar in a panel next to the window while that tab or subtab is open. `draw(preview, delta)` can draw on it, `preview.layer` is a frame over the model. drag the model to turn it and the panel's edge to move it
- `label:colorpicker({ name, default, alpha, callback })` adds swatches to a label's row, like on a toggle
- `toggle:settings({ width })` can hold every option except hotkeys, also more settings, and scrolls when it's too tall
- `option:setvisible(false)` hides an option without changing its value
- `library:onunload(callback)` runs a function when the library is unloaded
- right control shows or hides the ui, change it with `library.togglekey`
- `library:toggle()` does the same from a script
- `library:setshine(false)` turns off the moving shine, `library:setshineparts({ "accent bar", "title", "groupboxes", "overlays", "notifications" })` chooses what has it
- `library:watermark({ title, accenttitle, build })` shows the title, build, fps, ping and time, `library:hotkeylist()` shows the hotkeys that are active. both stay on the screen when the ui is closed and can be dragged while it's open, configs save where they are
- both overlays have `:setvisible(false)`, `:setopacity(50)` and `:setparts({ "title", "fps" })`. the parts are `title`, `build`, `fps`, `ping` and `time` for the watermark, and `key`, `mode` and `inactive` for the hotkeys, which also shows the ones that are off
- `library:notify({ title, text, duration })` shows a message in the bottom right corner, also while the ui is closed. the newest is at the bottom and pushes the others up, the bar on top shrinks back as time runs out. `duration` is 5 seconds by default and `math.huge` keeps it until it's closed. `notification:close()` closes it, and so does a click while the ui is open. `notification:set("text")` changes the text
- fps is limited to the maximum frame rate in roblox's settings, executors usually ignore it
- everything hides while roblox's escape menu is open
- `library:unload()` removes everything
- `library:settheme({ accent = Color3.fromRGB(255, 120, 40) })` recolors everything right away, `library.themecolors` lists the colors you can change

## configs and themes

- the themes `default`, `light` and `chudvision` are built in, `library:loadtheme("light")` switches to one
- `subtab:configmenu()` fills a tab or subtab with everything for saving and loading configs, `subtab:thememenu()` does the same for themes, with a color picker for every color
- `library:saveconfig(name)`, `library:loadconfig(name)`, `library:deleteconfig(name)` and `library:getconfigs()` do it from a script, and so do `savetheme`, `loadtheme`, `deletetheme` and `getthemes`
- configs save every option by where it is, like `combat/general/main/option one`, so renaming or moving an option forgets its saved value. give an option `save = false` to leave it out
- `library.games` in library.lua has the folder name of each game by place id, configs only work in games listed there

```
SpectralScripts
  assets
  themes
  games
    just a baseplate
      configs
      extensions
```

these folders are in your executor's workspace folder, assets are downloaded the first time the library runs. nothing uses the extensions folder yet.

the font is verdana by microsoft, downloaded from the [allsky](https://github.com/AllskyTeam/allsky) repo. if that fails, the library uses roblox's built-in arimo.

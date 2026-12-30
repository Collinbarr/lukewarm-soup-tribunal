# lukewarm soup tribunal

a small roblox ui library. it lives in `getgenv().library`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()
local library = getgenv().library

local window = library:window({ title = "my", accenttitle = "script" })
local combat = window:tab("combat")
local main = combat:section("main", "left")

local enabled = main:toggle({ name = "enabled", default = true })
local distance = main:rangeslider({ name = "distance", min = 0, max = 500, default = { 20, 300 } })
local targets = main:dropdown({ name = "targets", items = { "head", "torso", "legs" }, default = { "head" }, multi = true })
main:button({
	name = "print",
	callback = function()
		print(enabled.value, distance.low, distance.high, table.concat(targets.value, ", "))
	end,
})
```

[example.lua](example.lua) has everything in it.

## how options work

every option is made with a table that has a `name`, and most take a `default` and a `callback`. they all work the same way:

| | |
| --- | --- |
| `option.value` | what it's set to right now, color pickers have `.color` and `.alpha`, hotkeys `.active` and range sliders also `.low` and `.high` |
| `option:set(value)` | changes it and runs the callback |
| `option:onchange(callback)` | runs another function when it changes, next to the callback |
| `option:setvisible(false)` | hides it without changing its value |
| `library:getoption("combat/main/enabled")` | finds an option by its tab, subtab, section and name |

every option and button also takes these:

- `tooltip = "what it does"` shows a short text when the mouse rests on it. names that are too long for their place show in full the same way. the search looks through it too
- `risky = true` gives it a warning color, and its tooltip says it can get you banned

the default doesn't run the callback. give an option `save = false` to leave it out of configs.

## everything there is

- `library:window({ title = "spectral", accenttitle = "scripts", build = "developer", minsize, maxsize })` makes a draggable window. it always starts at 588x506. the bottom right corner resizes it between `minsize` and `maxsize`, `resizable = false` turns that off and `window:setsize(600, 500)` does it from a script. `horizontal = true` puts the tabs beside the title instead of in a sidebar
- `build` is `"developer"`, `"free"` or `"premium"`, anything else is ignored. `library:setbuild("premium")` changes it later, in the menu and the watermark, and `library.build` reads it
- `library:setuid(uid)` is the number after `uid :` in the watermark. it's 0 until it's set. `library:setuid(LVP_DSUSERID)` shows who a script made with luavmp is for, that's the discord id luavmp fills in, and it stays 0 when the script runs without it
- `window:tab("combat")` adds a tab to the sidebar, `window:tab("configs", "bottom")` pins one to the bottom, `tab:subtab("general")` adds a subtab under it
- `tab:section("main", "left")` adds a titled box to a tab or subtab, on the left or right. each side scrolls by itself when it's too long. narrow pages put the right side under the left and scroll as one
- `section:toggle({ name, default, callback })` adds an on/off box, `toggle:set(true)` changes it and `toggle.value` reads it
- `section:slider({ name, min, max, default, step, suffix, callback })` adds a slider, `slider:set(50)` changes it and `slider.value` reads it
- `section:rangeslider({ name, min, max, default = { 20, 80 }, step, suffix, callback })` adds a slider with two ends. the callback gets `low, high`, `slider:set(20, 80)` changes them and `slider.low` and `slider.high` read them
- `section:button({ name, callback })` adds a button, give it 2 or 3 tables to put that many in one row: `local save, load = section:button({ name = "save" }, { name = "load" })`. `save:set("text")` changes the text and `save:press()` presses it
- `section:colorpicker({ name, default, alpha, callback })` adds a color swatch that opens a picker, `picker:set(color, alpha)` changes it, `picker.color` and `picker.alpha` read it. alpha goes from 0, invisible, to 1, solid, and `alpha = false` leaves it out. right click it to copy or paste the color
- `toggle:colorpicker({ name, default, alpha, callback })` adds a color picker to the right of a toggle, in the same row. a toggle can have more than one
- `section:dropdown({ name, items, default, callback })` adds a dropdown and `section:list({ name, items, default, rows, callback })` a scrolling list, `fill = true` makes the list and its section as tall as the page. both have `:set(item)`, `:setitems(items)` and `.value`
- add `multi = true` to a dropdown or list to pick any number of items, then `default`, `:set`, `.value` and the callback use a list: `dropdown:set({ "head", "torso" })`
- `section:textfield({ name, default, placeholder, callback })` adds a box to type in, the callback runs when typing ends. `field:set("text")` changes it and `field.value` reads it
- `section:hotkey({ name, default, mode, callback })` adds a key that turns something on and off, `default` is a key like `Enum.KeyCode.E`. the callback gets if it's active, and so does `hotkey.active`. press it to pick another key, backspace removes the key and escape keeps the old one. right click it to pick the mode: `"hold"`, `"toggle"` or `"always"`. `hotkey:set(key, mode)` changes both
- `toggle:hotkey({ default, mode })` adds a key to the right of a toggle that turns the toggle on and off
- `section:label("text")` adds a line of text, `label:set("text")` changes it
- `section:image({ name, image, height, fit })` shows a picture. `image` is an asset id, a link to a png or jpg, the name of a picture in the images folder or a path in the workspace folder, `fit` is `"fit"`, `"crop"` or `"stretch"`. `image:set(source)` shows another one. links are downloaded once and kept in `assets/images`
- `section:graph({ name, values, points, min, max, height, suffix, decimals })` adds a smooth line graph. `graph:add(60)` adds a value on the right and `graph:set(values)` replaces them all. `points` is how many it shows, 60 by default and 250 at most, and without `min` or `max` it fits itself to the values
- `section:curve({ name, points, minx, maxx, min, max, height, decimals, callback })` adds a smooth curve with points you can drag. press an empty spot to add a point and right click one to remove it, the first and last only move up and down. `points` is a list like `{ { 0, 0 }, { 0.5, 1 }, { 1, 0 } }` and both axes go from 0 to 1 by default. `curve:get(0.25)` returns how high the curve is there, `curve:set(points)` replaces the points and `curve:getpoints()` returns them. the callback gets the curve
- `window:setshader("aurora", 0.35)` puts a moving shader behind the tabs, pages and preview, the number is how strong it is. `"aurora"`, `"smoke"`, `"plasma"` and `"ripples"` are built in and `"none"` turns it off
- `window:setbackground("pattern")` shows the pattern, `"none"` is the default and it takes the name of a shader too
- `window:setimage("cat.png", { opacity = 0.25, blur = 0.3, fit = "crop", parts = { "pages", "groupboxes" } })` puts a picture behind the window, and `library.editor:setimage(...)` behind the script editor. it takes the name of a picture in `SpectralScripts/images`, an asset id or a link to a png or jpg. `window:setimage()` takes it away
- `opacity` and `blur` go from 0 to 1, `fit` is `"crop"`, `"stretch"` or `"fit"`. `parts` is where it shows, any of `window`, `tabs`, `subtabs`, `pages`, `groupboxes` and `preview`, or `window`, `buttons` and `code` for the editor. the picture is centered on the parts that are picked
- `library:addimage(source)` downloads an asset id or link to the images folder and returns its name, or false and a reason. it's only downloaded once. `library:getimages()` lists the folder. roblox doesn't give every asset away, for those it saves the 700 by 700 thumbnail
- the ui settings have all of that too, with lists of the pictures in the folder. configs save which one is picked but not the picture itself
- `section:shader({ name, shader, height, strength, detail })` shows a shader in a box, `shader:set("smoke")` changes it and `shader:setstrength(0.5)` how strong it is. `detail` is how many pixels wide it's drawn, 56 by default
- a shader can also be a function: `function(x, y, time) return math.sin(x * 9 + time) end`. it runs for every pixel and returns how much of the accent color shows, from 0 to 1, or a red, green and blue. add it to `library.shaders` to use it by name. they run on the cpu, so keep them short
- `toggle:settings()` puts three dots on the right of a toggle, they open a popup you add options to like a section: `toggle:settings():toggle({ name = "setting" })`
- `toggle:children()` returns a section for options that belong to a toggle: `toggle:children():slider({ name = "amount" })`. they're under it, joined by lines, and fold away while it's off. `toggle:children({ always = true })` keeps them visible, and children can have their own children
- `tab:preview({ title, draw })` shows your avatar in a panel next to the window while that tab or subtab is open. `draw(preview, delta)` can draw on it, `preview.layer` is a frame over the model. drag the model to turn it, the panel's edge to move it and its bottom right corner to resize it. `preview:setconnection("attached")` puts the panel right against the window as one shape, `"gap"` leaves them apart
- `label:colorpicker({ name, default, alpha, callback })` adds swatches to a label's row, like on a toggle
- `toggle:settings({ width })` can hold every option except hotkeys, also more settings, and scrolls when it's too tall, labels can have it too
- `library:onunload(callback)` runs a function when the library is unloaded
- control and f opens a search over the page that finds every option, on phones there's a button for it. pressing them again or anywhere else closes it. picking a result opens its page, scrolls to it and lights it up. `library:window({ search = false })` leaves it out
- right control shows or hides the ui, change it with `library.togglekey` before making the window. people can pick their own key in the ui settings
- `section:hotkey({ name, default, keyonly = true, callback })` only picks a key, the callback gets it
- the first time someone uses the library a message shows the menu key and where configs are. `library:window({ welcome = "text" })` changes it and `welcome = false` turns it off
- `library:toggle()` does the same from a script
- `library:setlocked(true)` locks everything in place, so nothing can be moved or resized by accident
- on phones and tablets the window is horizontal and its size is a part of the screen instead of 588x506, so it fits any display and changes when the phone is turned. the tabs beside the title can be swiped. resizing it there is saved apart from the size on a computer. `minsize` and `maxsize` still count
- phones and tablets get a small box with a button to hide the ui and one to lock it. `library:mobilebuttons()` shows it on a computer too and returns it, it has the same functions as the overlays below with the parts `hide` and `lock`. `library:window({ mobile = false })` leaves it out, and `library.ismobile` tells if it's a phone or tablet
- `library:setshine(true)` turns on the moving shine, it's off by default, `library:setshineparts({ "accent bar", "title", "groupboxes", "overlays", "notifications" })` chooses what has it
- `library:watermark({ title, accenttitle, build })` shows the title, uid, build, fps, ping and time, `library:hotkeylist()` shows the hotkeys that are active. both stay on the screen when the ui is closed and can be dragged while it's open, configs save where they are
- `library:indicator({ title, accenttitle })` shows the script's name under the crosshair in a small pixel font, with light running through it that leaves sparks behind. its colors aren't part of the theme, `color` and `light` set them, `:setcolors(color, light)` changes them later and its toggle has a swatch for both. `:setstatus("manipulated")` puts a line under the name and `:setstatus(nil)` takes it away, for a script to say what it's doing. a list like `:setstatus({ { name = "view", text = "third person" }, { name = "damage", text = "md 90" } })` shows more lines, and one that keeps its name slides when others come and go. `overlay.lines` is how they come in, `up`, `down`, `left`, `right`, `sides` or `fade`, and its toggle has a dropdown for it
- `library:panel({ name = "stats", width = 200, height = 100 })` is an empty overlay for your own list or stats. put instances in `panel.content`, and `:setsize(200, 140)` slides it to another size
- `library:radar({ size = 200, range = 150 })` shows the real map from above with you in the middle. up is always north, marked with an N, and only your arrow turns. `size` is in pixels and `range` is how many studs it shows from you to its side, `:setsize(300)` and `:setrange(250)` change them later
- the radar copies the parts around you, so it looks the same as the map, and parts that move, change or disappear do the same on it. characters aren't part of the map, players are dots: teammates have the accent color and the others the risky one. inside a building you see its roof
- games with their own characters can pass `getself`, a function that returns your cframe, and `getplayers`, a function that returns a list of `{ position = vector3, isteammate = false, color = color3 }`, where `color` is optional
- the watermark, the hotkey list, the indicator and the radar are off until someone turns on their toggle. `enabled = true` in their options starts one on, `library:hotkeylist({ enabled = true })`
- all overlays have `:setvisible(false)`, `:setopacity(50)` and `:setparts({ "title", "fps" })`. the parts are `title`, `uid`, `build`, `fps`, `ping` and `time` for the watermark, `key`, `mode` and `inactive` for the hotkeys, which also shows the ones that are off, `sparks` and `status` for the indicator, and `map` and `players` for the radar
- the `ui settings` subtab has a toggle for the watermark, the hotkey list, the radar and the notifications, with their options behind the dots, so a script only has to make them. a section named `watermark`, `hotkey list` or `radar` there leaves that toggle out, and panels are left to the script. `overlay:addtoggle(section, name)` puts an overlay's toggle in a section of your own instead
- `library:setnotifications(false)` hides every message
- `library:notify({ title, text, duration })` shows a message, also while the ui is closed. `library:setnotificationspot("top left")` picks the corner, `library.notificationspots` lists them. the newest is in the corner and pushes the others away, the bar on top shrinks back as time runs out. `duration` is `library.notificationtime` by default, 5 seconds, and `math.huge` keeps it until it's closed. `notification:close()` closes it, and so does a click while the ui is open. `notification:set("text")` changes the text
- `library:setnotificationstyle("compact")` changes how the next messages look, `library.notificationstyles` lists them: `bar` has the time on top, `side` on the left and `line` on the bottom, `compact` is one row that's as wide as its text, `timer` counts the seconds down and `log` is only text. `library:notify({ style = "log" })` picks one for a single message. the `ui settings` subtab has them too
- fps is limited to the maximum frame rate in roblox's settings, executors usually ignore it
- everything hides while roblox's escape menu is open
- `library:unload()` removes everything
- `library:settheme({ accent = Color3.fromRGB(255, 120, 40) })` recolors everything right away, `library.themecolors` lists the colors you can change

text in text fields and code boxes can be selected by holding and dragging, pressing twice selects a word and three times the line. on phones holding selects a word.

## extensions

extensions are lua files that add a subtab of their own. every window has an `extensions` tab for them. its `loading/saving` subtab runs, saves, unloads, deletes and styles them, and `edit` there opens the editor, a window of its own that can be dragged and resized.

```lua
-- title = "my extension"
-- effect = "wave"
-- color = "8e94eb"
-- color2 = "ff7ac8"

local main = extension:section("main", "left")
main:toggle({ name = "option", callback = function(value) print(value) end })
extension:section("other", "right"):slider({ name = "amount", min = 0, max = 10 })
```

- scripts get `extension`, which is their subtab, `library` and `window`. `extension:section(name, side)` works like on any tab and takes every option. other globals a script sets stay in that script
- the lines on top are how it looks, the controls on the loading/saving subtab change them. `effect` is `none`, `gradient`, `wave`, `rainbow`, `pulse` or `shine` and moves over the subtab's title and the lines of its groupboxes. `color` replaces the accent color inside the extension, `color2` is the second color of the effect. `-- autoload = true` loads it by itself. without a title the subtab says `example`
- `extension:seteffect("pulse")`, `extension:setcolors(first, second)` and `extension:settitle("text")` do it from the script. an effect can also be a function: `function(x, time, first, second) return first:Lerp(second, x) end`, `x` goes from 0 to 1 over the text. add it to `library.effects` to use it by name
- unloading removes the subtab with its options and stops the script's loops. use `extension:connect(signal, callback)` instead of `signal:Connect(callback)` so connections stop too, and `extension:onunload(callback)` to undo anything else
- loading or unloading one shows a message with what changed and every script that's running, the ones that load by themselves share one. `script notifications` behind the dots of `notifications` in the `ui settings` subtab or `library.scriptnotifications = false` turns it off
- configs save the options of loaded extensions, and an extension that's loaded after the config gets its values too
- `library:runextension(name, source)`, `loadextension(name)`, `unloadextension(name)`, `saveextension(name, source)`, `readextension(name)`, `deleteextension(name)` and `getextensions()` do it from a script. `library.extensions` has the loaded ones by name
- they're in the `extensions` folder of the game, so like configs they only work in games listed in `library.games`. they can do everything a script can, so only load ones you trust
- `section:code({ name, default, placeholder, height, fill, numbers, callback })` is the editor's box, with line numbers and colors, `numbers = false` hides the numbers. `code:selectall()` selects everything. `code:get()` returns what's in it, `code:set(text)` replaces it and `code:markline(5)` lights up a line. tabs turn into 4 spaces
- the title of a tab or subtab scrolls when it's too long, and the subtabs scroll sideways when there are too many

## configs and themes

- the themes `default`, `light`, `chudvision`, `nixware`, `fatality`, `neverlose`, `onetap`, `aimware`, `primordial`, `havoc`, `evolve`, `pandora`, `interwebz`, `legendware`, `rifk7`, `iniuria`, `spirthack`, `airflow`, `interium`, `monolith`, `plaguecheat`, `rawetrip`, `memesense`, `midnight`, `weave`, `osiris` and `sensum` are built in, `library:loadtheme("havoc")` switches to one
- `library:setbar({ Color3.new(1, 0, 0), Color3.new(0, 0, 1) })` makes the line on top of windows fade between colors, like the fatality and pandora themes do. it's saved with themes, and `library:setbar()` goes back to the accent color
- the first window always has an `extensions` and a `configs` tab at the bottom, scripts don't have to add them. `window:tab("configs")` returns it, and `:subtab("ui settings")` on that is the place for a script's own settings. a section called `menu`, `overlays`, `background`, `editor background` or `images` there replaces the built in one
- `subtab:configmenu()` and `subtab:thememenu()` fill another tab with the same menus
- the share boxes copy a config or theme as text and import one. codes start with `discord.gg/spectralscripts` and an empty line. the rest is packed into random looking letters, options at their default are left out and importing puts them back to it. older codes still work. `library:addoption(flag, { getsaved = , setsaved = })` makes configs save something of your own `library:exportconfig()`, `importconfig(code)`, `exporttheme()` and `importtheme(code)` do it from a script
- `library:movedoptions("old tab/subtab/section/", "new tab/subtab/section/")` lets options you moved in the menu keep what older configs saved for them
- `section:codemenu({ name, placeholder, hint, copyname, pastename, height, copy, paste })` is that same box for a script's own codes, like one to join a server. `copy()` returns the text to copy, or nil and a reason. `paste(text)` returns if it worked and what to say under the box. pasting with an empty box uses the clipboard. it returns the box and `say(text)`, to change the line under it later. `library.invite` is the first line of our codes
- configs have the theme in them too, and the places of the windows
- `library:saveconfig(name)`, `library:loadconfig(name)`, `library:deleteconfig(name)` and `library:getconfigs()` do it from a script, and so do `savetheme`, `loadtheme`, `deletetheme` and `getthemes`
- configs save every option by where it is, like `combat/general/main/option one`, so renaming or moving an option forgets its saved value. give an option `save = false` to leave it out
- `library.games` in library.lua has the folder name of each game by place id, or by game id for games with many places. configs only work in games listed there

```
SpectralScripts
  assets
  images
  themes
  games
    just a baseplate
      configs
      extensions
```

these folders are in your executor's workspace folder, assets are downloaded the first time the library runs.

the font is verdana by microsoft, downloaded from the [allsky](https://github.com/AllskyTeam/allsky) repo. if that fails, the library uses roblox's built-in arimo. the indicator's font is [minecraftia](https://www.dafont.com/minecraftia.font) by andrew tyler, under creative commons attribution share alike, with only the characters of a normal keyboard.

# lukewarm soup tribunal

a small roblox ui library. it lives in `getgenv().library`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local window = getgenv().library:window()
```

- `library:window({ title = "test window", size = Vector2.new(450, 580) })` makes a draggable window and returns `gui`, `frame`, `title` and `content`
- right control shows or hides the ui, change it with `library.togglekey`
- `library:toggle()` does the same from a script
- `library:unload()` removes everything
- `library.theme` holds the colors, change them before making a window

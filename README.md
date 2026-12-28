# lukewarm soup tribunal

a small roblox ui library. it lives in `getgenv().library`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/library.lua"))()

local window = getgenv().library:window()
```

- `library:window({ size = Vector2.new(500, 430) })` makes a draggable window and returns `gui`, `frame` and `content`
- `library:unload()` removes everything
- `library.theme` holds the colors, change them before making a window

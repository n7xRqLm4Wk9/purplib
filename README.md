# Purp

A modern, Rayfield-style Roblox/Luau UI library with a dark purple identity.

Purp gives you a premium dashboard feel: a large rounded window, wide icon
sidebar, spacious dark cards, subtle borders, smooth animations, and a clean
Rayfield-style API. It runs on PC and mobile, supports configuration saving,
themes, and Lucide-style line icons rendered entirely in code (no image assets
required).

---

## Features

- 🌙 **Dark, purple-accented design system** with a centralized theme
- 🧭 **Wide icon sidebar** with a vertical purple active indicator
- 📑 **Tabs & sections** that scroll independently
- 🧩 **Components**: Button, Toggle, Slider, Dropdown, Input, Label,
  Paragraph, Keybind, Divider
- 🔔 **Notifications** with slide/fade animations and configurable position
- 💾 **Configuration persistence** (save/restore control values)
- 🎨 **Live theming** — `Purp:SetTheme({...})` updates every component
- 📱 **Mobile & PC** — adaptive sidebar (icon rail on narrow screens)
- ⚡ **Lucide-style line icons** rendered as frames (40+ built-in)
- 🧹 **Clean teardown** — every connection, tween and instance is cleaned up
- 📦 **Single-file loadstring build** plus a modular source tree

---

## Quick start

1. Build the single-file bundle:

   ```bash
   python3 build/build.py
   ```

   This writes `build/purplib.lua`.

2. Load it straight from GitHub with `HttpGet` (the common Rayfield-style pattern):

   ```lua
   -- Latest from main (after the PR is merged):
   local Purp = loadstring(game:HttpGet("https://raw.githubusercontent.com/n7xRqLm4Wk9/purplib/main/build/purplib.lua"))()

   -- Or pin to a specific branch/commit during development:
   local Purp = loadstring(game:HttpGet("https://raw.githubusercontent.com/n7xRqLm4Wk9/purplib/arena/01a03983-purplib/build/purplib.lua"))()
   ```

   > Executors with `HttpGet` support can use the URL directly. If your loader
   > is file-based, build locally and use `loadstring(readfile("purplib.lua"))()`.

3. Create a window and build your UI:

   ```lua
   local Window = Purp:CreateWindow({
       Name = "Purp",
       LoadingSubtitle = "Modern UI Library",
       ConfigurationSaving = {
           Enabled = true,
           FileName = "MyConfig",
           Folder = "Purp",
       },
       Keybind = "RightShift",
   })

   local Home = Window:CreateTab("Home", "home", "Welcome back.")
   local General = Home:CreateSection("General")

   General:CreateToggle({
       Name = "Enabled",
       CurrentValue = false,
       Callback = function(value)
           print("Enabled:", value)
       end,
   })

   General:CreateButton({
       Name = "Execute",
       Callback = function()
           Purp:Notify({
               Title = "Done",
               Content = "Action completed.",
               Type = "Success",
           })
       end,
   })
   ```

A full example exercising every component lives in
[`example/example.lua`](example/example.lua).

---

## API

### `Purp:CreateWindow(options)`

Creates and returns the main window.

| Option                 | Type      | Default                | Description                                   |
| ---------------------- | --------- | ---------------------- | --------------------------------------------- |
| `Name`                 | string    | `"Purp"`               | Window title                                  |
| `LoadingTitle`         | string    |                        | Alias for `Name`                              |
| `LoadingSubtitle`      | string    | `"Modern UI Library"`  | Subtitle under the title                      |
| `ConfigurationSaving`  | table     | disabled               | `{ Enabled = true, FileName, Folder }`        |
| `Keybind`              | string    |                        | KeyCode name that toggles the window          |

#### Window methods

- `Window:CreateTab(name, icon, subtitle)` → Tab
- `Window:SelectTab(tabOrName)`
- `Window:Notify(options)`
- `Window:Toggle()` / `Window:SetVisible(visible)`
- `Window:Minimize()`
- `Window:SetKeybind(key, mode)`
- `Window:Destroy()`

### `Tab:CreateSection(title)` → Section

### `Section` component methods

- `Section:CreateButton(options)`
- `Section:CreateToggle(options)`
- `Section:CreateSlider(options)`
- `Section:CreateDropdown(options)`
- `Section:CreateInput(options)`
- `Section:CreateLabel(text)`
- `Section:CreateParagraph({ Title, Content })`
- `Section:CreateKeybind(options)`
- `Section:CreateDivider()`
- `Section:AddGap(height)`

Every interactive component returns an object with `:Set(value)` and
`:Get()` methods and a `:Destroy()` method.

#### Toggle

```lua
local toggle = section:CreateToggle({
    Name = "Enabled",
    CurrentValue = false,
    SaveKey = "enabled",
    Callback = function(value) end,
})
toggle:Set(true)
```

#### Slider

```lua
section:CreateSlider({
    Name = "Volume",
    Range = { 0, 100 },
    Increment = 1,
    CurrentValue = 50,
    Suffix = "%",
    Callback = function(value) end,
})
```

#### Dropdown

```lua
section:CreateDropdown({
    Name = "Mode",
    Options = { "Default", "Option 2", "Option 3" },
    CurrentValue = "Default",
    Callback = function(option) end,
})
```

#### Input

```lua
section:CreateInput({
    Name = "Username",
    PlaceholderText = "Enter username...",
    Callback = function(text, enterPressed) end,
})
```

#### Keybind

```lua
section:CreateKeybind({
    Name = "Toggle UI",
    DefaultKey = "RightShift",
    Mode = "Toggle", -- "Toggle" | "Hold"
})
```

### Notifications

```lua
Purp:Notify({
    Title = "Success",
    Content = "Operation completed.",
    Type = "Success", -- Success | Error | Warning | Info
    Duration = 4,     -- seconds; 0 = sticky
    Position = "TopRight",
})
```

### Theming

```lua
Purp:SetTheme("Dark")

Purp:SetTheme({
    Accent = Color3.fromRGB(150, 80, 255),
    AccentHover = Color3.fromRGB(170, 105, 255),
    Background = Color3.fromRGB(15, 18, 17),
    -- Any theme key from src/Core/Theme.lua can be overridden.
})
```

---

## Icons

Purp ships with Lucide-style line icons rendered as frames. Pass the icon name
to `CreateTab`, buttons, or use the `Icon` module directly. Run
`Purp:Icons()` to list all available names.

Available icons include: `home`, `sprout`, `trending-up`, `shield-check`,
`swords`, `zap`, `eye`, `server`, `git-branch`, `line-chart`, `cloud`,
`calendar`, `link`, `chevron-down`, `x`, `minus`, `check`, `search`,
`settings`, `info`, `alert`, `key`, `user`, `lock`, `globe`, `bell`,
`refresh`, `activity`, `droplet`, `flame`, `star`, and more.

---

## Project structure

```
src/
├── init.lua               # Public API entry point
├── Core/
│   ├── Utilities.lua      # Instance creation, math, layout helpers
│   ├── Signal.lua         # Tiny synchronous event
│   ├── Theme.lua          # Centralized theme + change subscriptions
│   ├── Animation.lua      # Tween helper with overlap cancellation
│   ├── Icon.lua           # Lucide-style line icon renderer
│   ├── Notification.lua   # Floating notification cards
│   └── Configuration.lua  # Optional JSON config persistence
├── Window/
│   ├── Window.lua         # Main window, top bar, dragging, keybind
│   └── Sidebar.lua        # Icon tab navigation
├── Tabs/
│   ├── Tab.lua            # Scrollable content page
│   └── Section.lua        # Rounded card container
└── Components/
    ├── Common.lua         # Hover, scrollbar, row, cleanup helpers
    ├── Button.lua
    ├── Toggle.lua
    ├── Slider.lua
    ├── Dropdown.lua
    ├── Input.lua
    ├── Label.lua
    ├── Paragraph.lua
    └── Keybind.lua

build/build.py             # Bundles src/ into build/purplib.lua
example/example.lua        # Full-featured test/demo script
```

---

## Building

The pre-built, single-file bundle is committed at
[`build/purplib.lua`](build/purplib.lua) and is what the raw `HttpGet` URL
loads. Rebuild it whenever you edit anything under `src/`:

```bash
python3 build/build.py                 # outputs build/purplib.lua
python3 build/build.py -o out.lua      # custom output path
```

The build resolves every `require("Core/...")` / relative require in `src/`
and rewrites them to an internal module registry. The result is a single file
that returns the Purp table when loaded via `loadstring(game:HttpGet(url))()`
or `loadstring(readfile("purplib.lua"))()`.

---

## License

MIT

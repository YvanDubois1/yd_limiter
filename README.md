# 🚗 Speed Limiter for FiveM


A simple, lightweight speed limiter for FiveM. Toggle it with one key, adjust the limit with the arrow keys, and your vehicle won't exceed the speed you set.

## ✨ Features

- Toggle the limiter on and off with a single key
- Raise or lower the limit (hold the key to scroll continuously)
- Minimum speed required to activate the limiter (configurable)
- On-screen display of the current limit
- Automatically disabled when leaving the vehicle
- Works with all vehicles, including police and ambulance
- Keys can be rebound by each player in the FiveM settings
- No dependencies (no ESX, QBCore or other framework required)
- Supports both km/h and mph

## 🎮 Usage

| Action | Default key | Command |
|---|---|---|
| Toggle the limiter on / off | `=` | `limiter_toggle` |
| Increase the limit | `Up arrow` | `+limiter_up` |
| Decrease the limit | `Down arrow` | `+limiter_down` |

1. Get in a vehicle as the **driver**.
2. Drive faster than the minimum speed (50 km/h by default).
3. Press `=`: the limiter activates at your current speed, rounded to the adjustment step.
4. Use the arrow keys to adjust the limit.
5. Press `=` again to turn the limiter off.

## 📦 Installation

1. Download the repository or clone it:
   ```bash
   git clone https://github.com/YvanDubois1/yd_limiter.git
   ```
2. Place the `yd_limiter` folder in your server's `resources` directory.
3. Add this line to your `server.cfg`:
   ```
   ensure yd_limiter
   ```
4. Restart your server, or run `refresh` then `ensure yd_limiter` in the console.

The folder structure should look like this:

```
resources/
└── yd_limiter/
    ├── fxmanifest.lua
    ├── config.lua
    ├── client.lua
    └── readme.md
```

## ⚙️ Configuration

Everything is configured in `config.lua`:

```lua
yd = {}

yd.minimumspeed = 50    -- minimum speed to activate the limiter (km/h)
yd.tolerance    = 3     -- margin below the minimum accepted on activation
yd.step         = 5     -- km/h added / removed per key press
yd.maxspeed     = 300   -- maximum adjustable speed (km/h)
yd.useMph       = false -- true = mph instead of km/h
yd.debug        = false -- true = print debug info in the F8 console

-- Default keys
yd.key     = 'EQUALS'   -- ON / OFF
yd.keyup   = 'UP'       -- increase the limit
yd.keydown = 'DOWN'     -- decrease the limit
```

Valid key names include: `F1` to `F12`, `A` to `Z`, `UP`, `DOWN`, `LEFT`, `RIGHT`, `PAGEUP`, `PAGEDOWN`, `EQUALS`, `MINUS`, and more.

> Legacy numeric control codes (`83`, `172`, `173`) are also accepted for `=`, up arrow and down arrow.

## ⌨️ Changing the keys

FiveM registers key bindings **the first time** a resource runs. Editing `config.lua` afterwards will not change bindings that are already registered.

Each player can change them in:
**Settings → Key Bindings → FiveM → "Limiteur de vitesse"**

## 🛠️ Troubleshooting

**The key does nothing**
- Check the bindings in *Settings → Key Bindings → FiveM*.
- Another script may be using the same key (cruise control, emote menu, sirens). Assign a different key.
- Try the command in the F8 console: `limiter_toggle`. If it works, the problem is the key binding.

**The limiter won't activate**
- You must be the driver of the vehicle.
- Your speed must be above `yd.minimumspeed` (minus the tolerance).

**It doesn't work in police or ambulance vehicles**
- Siren, lights or emergency-vehicle scripts often capture certain keys (`=`, arrow keys). Choose different keys in the settings.

**`Invalid key name` error**
- Keys in `config.lua` must be valid names (`'EQUALS'`) or known control codes. Check the spelling.

**Enabling debug mode**
Set `yd.debug = true` in `config.lua` to print diagnostic info in the F8 console.

## 🔧 How it works

The script uses the `SetEntityMaxSpeed` native to cap the vehicle's speed. The limit is reapplied every tick so other scripts can't reset it, and the vehicle's original top speed is restored when the limiter is turned off.

## 📄 License

This project is released under the MIT License. You are free to use, modify and share it.

## 🤝 Contributing

Suggestions and pull requests are welcome. Open an issue to report a bug or propose an improvement.

# REAPER-Vault

Custom Lua scripts for REAPER Digital Audio Workstation.

## About

This repository contains ReaScript (Lua) scripts for REAPER. ReaScript allows custom scripting to automate workflows, create new tools, and extend REAPER's functionality.

## Requirements

- REAPER v5.0+ (Lua support)
- REAPER v6.0+ recommended for latest API features

## Installation

1. Open REAPER
2. Go to **Actions** → **Show action list**
3. Click **New action** → **Load ReaScript**
4. Navigate to the desired `.lua` file and load it
5. Assign a keyboard shortcut if desired

## Script Categories

| Category | Description |
|----------|-------------|
| `midi/` | MIDI editing and processing tools |
| `tracks/` | Track management and routing |
| `items/` | Media item operations |
| `export/` | Bounce and export automation |
| `utils/` | Utility scripts |

## Development

Scripts are written in Lua and use the REAPER API. Key resources:

- [ReaScript Documentation](https://www.reaper.fm/sdk/reascript/reascripthelp.html)
- [REAPER API Reference](https://www.reaper.fm/sdk/reascript/reascripthelp.html#api_index)
- [ReaPack](https://reapack.com/) - Community script manager

## Best Practices

1. Always use `reaper.defer()` for main execution
2. Check for valid selections before processing
3. Use `reaper.Undo_BeginBlock()` and `reaper.Undo_EndBlock()` for undo support
4. Provide user feedback via `reaper.ShowMessageBox()` or console messages

## License

MIT License - Free for personal and commercial use.

## Author

Developed with Claudette (PicoClaw AI Assistant)
# Turbo Disco

A World of Warcraft (retail) addon that summons a random mount with one keybind.

- **Underwater:** picks a swimming mount, if you have one.
- **Where you can fly:** picks a flying mount (set `/td fly` to turn this off).
- **Anywhere else:** picks from every mount you can use there.
- **Already mounted:** dismounts you. It won't drop you mid-air unless you turn that off with `/td safe`.
- It never picks the same mount twice in a row.

## Install

Copy the `TurboDisco` folder into `World of Warcraft\_retail_\Interface\AddOns\`.

To develop, link the folder instead so your edits show up after a `/reload`:

```powershell
./install.ps1                                   # default install location
./install.ps1 -WowPath "D:\Games\World of Warcraft\_retail_"
```

Then set the key under **Options → Keybindings → AddOns → Turbo Disco → Summon random mount**.

## Commands

| Command | Effect |
| --- | --- |
| `/td` | Summon a random mount, or dismount |
| `/td fav` | Toggle favorites-only (uses your Mount Journal favorites) |
| `/td fly` | Toggle preferring flying mounts in flyable zones |
| `/td safe` | Toggle refusing to dismount while flying |
| `/td status` | Show current settings |

Settings are saved per account in `TurboDiscoDB`.

## Notes

- If the addon shows as "out of date", update `## Interface:` in `TurboDisco.toc`. To get the current value, run this in game: `/dump select(4, GetBuildInfo())`.
- Flying and swimming mounts are recognised by `mountTypeID` (`FLYING_TYPES` and `AQUATIC_TYPES` in `TurboDisco.lua`). If Blizzard adds new mount types, add them there.

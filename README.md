# NEX Item Whitelist

Drag-and-drop item whitelist for **ox_inventory**. Lock items down by **player**, by **job**, or **soulbound for everyone** — admins manage the list live from a clean in-game menu.

## Features

- **Three scopes per entry**:
  - **Global** — soulbound; nobody can drop, trade, stash or vehicle-store this item.
  - **Job** — only members of a specific job can have / trade / use the item.
  - **Player** — locks the item to a specific identifier (citizenid for QBox/QBCore, identifier for ESX). Type a **server ID** and the script resolves the identifier automatically, or paste the identifier directly.
- Multiple scopes can stack on the same item (e.g. *both* `job=police` and `job=sheriff`).
- Blocks drops, trades, vehicle/stash/container storage, shop purchases, and item use for unauthorized players.
- Clean React/Tailwind admin menu — add, remove, search.
- Optional Discord webhook logging for every blocked attempt.
- QBox · QBCore · ESX. Notification systems: ox_lib, ESX, QBCore, okok, wasabi, mythic, native.

## Requirements

- [ox_inventory](https://github.com/overextended/ox_inventory)
- [ox_lib](https://github.com/overextended/ox_lib)
- [oxmysql](https://github.com/overextended/oxmysql)

## Installation

1. Drop the `nex_itemwhitelist` folder into your `resources/` directory.
2. Import `install.sql` into your database (or just start the resource — the table auto-creates / auto-migrates on first launch).
3. Add to your `server.cfg`, **after** ox_inventory / ox_lib / oxmysql:
   ```
   ensure nex_itemwhitelist
   ```
4. (Optional) Edit `config.lua` — notifications, Discord webhook, admin group, menu command, update checker.
5. Restart your server.

## Permission

Grant yourself the admin group from `config.lua` (default `group.admin`):
```
add_ace identifier.steam:XXXXXXXXX group.admin
```

## Usage

```
/whitelistmenu
```

| Tab | What it does |
| --- | --- |
| **Items** | Manage whitelisted item names (e.g. `radio`). |
| **Weapons** | Manage whitelisted weapon names (e.g. `WEAPON_PISTOL`). Auto-uppercased. |

For each entry pick a **scope**:

| Scope | Picker input | Result |
| --- | --- | --- |
| **Global** | — | Soulbound. The item can never be dropped, traded, stored. |
| **Job** | Job name | Only members of that job can have / trade / use it. |
| **Player** | Server ID *or* identifier | Only that player can have / trade / use it. Server IDs are resolved to citizenid/identifier automatically. |

You can also bind `/whitelistmenu` to a key from **FiveM Settings → Key Bindings → FiveM**.

## Chat commands

| Command | Description |
| --- | --- |
| `/addwhitelist <item\|weapon> <name> [scope] [value]` | Add an entry. `scope` is `global` (default), `job` or `identifier`. `value` is the job name or the player server ID / identifier. |
| `/removewhitelist <item\|weapon> <name>` | Remove **all** entries for that item/weapon. (Use the UI to remove one specific scope.) |
| `/listwhitelist` | List everything with its scope. |
| `/whitelistmenu` | Open the admin UI. |

All commands are restricted to the admin group from `config.lua`.

## Discord logging

Open `config.lua` → `Config.Discord.webhook` → paste your webhook → set `Config.LogAttempts = true`. Color / title / footer are configurable in the same block.

## Support

Contact the seller / shop you purchased this from.

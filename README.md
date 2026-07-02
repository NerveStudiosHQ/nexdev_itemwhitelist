# NEX Item Whitelist

Drag-and-drop item whitelist for **ox_inventory**. Lock items down by **player**, by **job**, or by **Discord role** — admins manage the list live from a clean in-game menu.

## Features

- **Three scopes per entry**:
  - **Job** — only members of a specific job can have / trade / use the item.
  - **Player** — locks the item to a specific identifier (citizenid for QBox/QBCore, identifier for ESX). Type a **server ID** and the script resolves the identifier automatically, or paste the identifier directly.
  - **Discord role** — only players holding a specific role in your Discord server can have / trade / use the item (needs a bot token, see [Discord role whitelisting](#discord-role-whitelisting)).
- Multiple scopes can stack on the same item (e.g. *both* `job=police` and `job=sheriff`, or `job=police` + `identifier=ABC123` so the chief always keeps theirs, or `discord=Donator` for VIP items).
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
4. (Optional) Edit `config.lua` (notifications, admin group, menu command, update checker) and `config_server.lua` (Discord bot + webhook logging — server-only, never sent to clients).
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
| **Job** | Job name | Only members of that job can have / trade / use it. Others can't pick it up, buy it, or be traded it. |
| **Player** | Server ID *or* identifier | Only that player can have / trade / use it. Server IDs are resolved to citizenid/identifier automatically. |
| **Discord** | Role ID *or* exact role name | Only players holding that role in your Discord server can have / trade / use it. Role names are resolved to the role ID when you add the entry, so renaming the role later doesn't break it. |

You can also bind `/whitelistmenu` to a key from **FiveM Settings → Key Bindings → FiveM**.

## Chat commands

| Command | Description |
| --- | --- |
| `/addwhitelist <item\|weapon> <name> <scope> <value>` | Add an entry. `scope` is `job`, `identifier` or `discord`. `value` is the job name, the player server ID / identifier, or the Discord role ID (use the role **ID** in chat — role names with spaces don't survive command parsing; the UI accepts names). |
| `/removewhitelist <item\|weapon> <name>` | Remove **all** entries for that item/weapon. (Use the UI to remove one specific scope.) |
| `/listwhitelist` | List everything with its scope. |
| `/whitelistmenu` | Open the admin UI. |

All commands are restricted to the admin group from `config.lua`.

## Discord role whitelisting

Whitelist items to a **Discord role** — anyone holding the role in your Discord server is authorized. Great for donator/VIP items.

1. Go to the [Discord Developer Portal](https://discord.com/developers/applications) → **New Application** → **Bot** → **Reset Token** → copy the token.
2. Invite the bot to your Discord server: **OAuth2 → URL Generator** → tick the `bot` scope → open the generated URL. The bot needs **no permissions and no privileged intents** — it only reads member roles.
3. In Discord, enable **Developer Mode** (Settings → Advanced), right-click your server icon → **Copy Server ID**.
4. Open `config_server.lua` (server-only — secrets in this file are never sent to clients):
   ```lua
   Config.DiscordRoles = {
       botToken     = 'YOUR_BOT_TOKEN',
       guildId      = 'YOUR_SERVER_ID',
       cacheSeconds = 300
   }
   ```
5. Restart the resource, open `/whitelistmenu`, pick the **Discord** scope and type the role ID or its exact name.

Notes:

- Players are matched through the Discord account linked to their FiveM (the `discord:` identifier), so Discord must be running when they connect.
- Roles are cached for `cacheSeconds` (default 5 minutes) — granting or removing a Discord role applies in-game within that window, or immediately on reconnect.
- If a player has no linked Discord or isn't in your guild, they simply count as unauthorized for discord-scoped entries.

## Discord logging

Open `config_server.lua` → `Config.Discord.webhook` → paste your webhook → set `Config.LogAttempts = true`. Color / title / footer are configurable in the same block. (Moved out of `config.lua` in v1.0.4 so the webhook URL stays server-side.)

## Support

Contact the seller / shop you purchased this from.

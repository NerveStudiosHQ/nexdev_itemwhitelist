# Changelog

All notable changes to **nexdev_itemwhitelist** are documented here. The top entry is
what gets published to the GitHub release and the Discord announcement, so keep it
curated. Format follows [Keep a Changelog](https://keepachangelog.com/) and this
project adheres to [Semantic Versioning](https://semver.org/).

> How releases work: bump `version` in `fxmanifest.lua`, add a matching
> `## vX.Y.Z` section at the top of this file, then push to `main`. The release
> workflow tags the version, pulls these notes via `detect-version-bump.mjs`
> (`curatedNotes()`), and posts them to Discord. With no matching section it falls
> back to auto-generated notes parsed from commit messages.

## v1.0.5

Job-scope enforcement overhaul — closes every path that let job-whitelisted
items reach (or stay blocked for) the wrong players.

### Fixed
- **Job members no longer get locked out after start-order hiccups** — if
  qb-core / es_extended started (or restarted) after this resource, the core
  object was never acquired, every job lookup returned nothing, and job-scoped
  players were treated as unauthorized everywhere. The framework now re-binds
  on `onResourceStart` and the accessors lazily acquire the core object.
- **Job names now match case-insensitively** — an entry saved as `Police`
  never matched the actual job `police`. Job values are normalized to
  lowercase on add and compared case-insensitively (existing rows keep
  working without a DB fix).
- **Taking items out of stashes / trunks / drops is now authorization-checked**
  — previously only *storing* was blocked, so anyone could grab job items that
  were already in a stash before the entry was added (new `cannotTake`
  notification).
- **Swap moves check both directions** — swapping slots between a player and a
  storage inventory only validated one of the two items involved.
- **Script-created items are enforced again** — ox_inventory ignores a `false`
  return from its `createItem` hook (verified against v2.47), so the old
  "block unauthorized creation" logic silently did nothing. Whitelisted items
  created for unauthorized players by other resources (job loadouts, admin
  menus, quest scripts) are now confiscated immediately and logged. Toggle
  with `Config.EnforceCreations`.
- **Glovebox / custom-stash misclassification** — gloveboxes (`glove<PLATE>`)
  and stashes with custom ids showed the generic container message; inventory
  classification now uses the type ox_inventory provides in hook payloads.
- **Migration:** legacy rows with a NULL scope (pre-scope installs) broke the
  `NOT NULL` migration and authorized nobody; they are now dropped like the
  other legacy `global` rows.

### Added
- **JSON locales** — every player- and admin-facing string (menu UI,
  notifications, chat-command feedback, Discord log embeds) now comes from
  `locales/<lang>.json` via ox_lib's locale module. Ships with **en, de, es,
  fr, it, nl, pl, pt-br**; pick the language with `Config.Locale` in
  `config.lua`, or leave it `''` to follow `setr ox:locale <lang>`. Missing
  keys fall back to English. Locale files are escrow-ignored.
  `Config.Notifications` moved out of `config.lua` into the locale files —
  the table still works as an optional per-event override, so customized
  configs keep their texts.
- **ox_lib logger support** — blocked attempts are also sent through
  `lib.logger` (datadog / fivemanage / loki, per your `ox:logger` convars).
  Toggle with `Config.OxLibLogger` in `config_server.lua`; free when no
  logging service is configured.

### Changed
- **Discord webhook URL moved to a server.cfg convar** —
  `set nexdev_itemwhitelist:webhook "https://discord.com/api/webhooks/..."` —
  so the secret no longer lives in a script file (use `set`, not `setr`).
  Old configs that still set `Config.Discord.webhook` keep working; the
  convar wins when both are set. Embed color/title/footer stay in
  `config_server.lua`.
- **Crafting enforcement** — `craftItem` hook: unauthorized players can no
  longer craft whitelisted items (new `cannotCraft` notification).
- **QB/Qbox gang support** — a `job` scope entry now also matches the player's
  gang name, so gang-locked items work as expected.

## v1.0.4

### Added
- **Discord role scope** — whitelist items/weapons to a Discord role, alongside the
  existing job and player scopes. Anyone holding the role in your Discord server is
  authorized to have / trade / use the entry. Configure a bot token + guild ID in
  the new `config_server.lua` (`Config.DiscordRoles`); no bot permissions or
  privileged intents needed. Roles are cached per player (default 5 min) so
  inventory checks stay instant, and role *names* typed in the menu are resolved to
  role IDs so renames on Discord don't break entries. The menu shows a Discord badge
  with the live role name, and `/addwhitelist <type> <name> discord <roleId>` works
  from chat/console.
- **`config_server.lua`** — server-only config file (never sent to clients) for
  everything Discord-related.

### Changed
- Database: `scope` column now allows `'discord'` (auto-migrated on start;
  `install.sql` updated to match).
- **Migration note:** Discord webhook logging (`Config.Discord` /
  `Config.LogAttempts`) moved from `config.lua` to `config_server.lua` so the
  webhook URL is no longer streamed to clients — re-apply your webhook there
  after updating.

## v1.0.3

Baseline changelog entry for the current shipped release.
Item whitelist for ox_inventory — per-player / per-job / soulbound scopes, managed
in-game.

_Curated, per-version notes are tracked here from this release onward — add a new
`## vX.Y.Z` section above this one on each version bump._

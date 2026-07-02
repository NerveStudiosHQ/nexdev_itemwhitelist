# Changelog

All notable changes to **nex_itemwhitelist** are documented here. The top entry is
what gets published to the GitHub release and the Discord announcement, so keep it
curated. Format follows [Keep a Changelog](https://keepachangelog.com/) and this
project adheres to [Semantic Versioning](https://semver.org/).

> How releases work: bump `version` in `fxmanifest.lua`, add a matching
> `## vX.Y.Z` section at the top of this file, then push to `main`. The release
> workflow tags the version, pulls these notes via `detect-version-bump.mjs`
> (`curatedNotes()`), and posts them to Discord. With no matching section it falls
> back to auto-generated notes parsed from commit messages.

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

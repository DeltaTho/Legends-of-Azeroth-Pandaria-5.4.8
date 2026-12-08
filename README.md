# Mists of Pandaria 5.4.8 with playerbots: Cataclysm-era quest repairs

This fork predominantly tracks
[1LineAtaTime's LoA-Pandaria-Playerbots](https://github.com/1LineAtaTime/LoA-Pandaria-Playerbots)
(branch `playerbot-beta`), a Mists of Pandaria 5.4.8 (build 18414) server core with a full
playerbots module, itself built on the
[Legends of Azeroth Pandaria 5.4.8](https://github.com/Legends-of-Azeroth/Legends-of-Azeroth-Pandaria-5.4.8)
core. For what the core and the playerbots do, and for how to build, install and configure the
server, see that repository's README. See [THANKS](THANKS.md) for the authors and contributors
of the core.

## Goal of this fork

The goal of this fork is to implement the Cataclysm-era quests of the old world one region at
a time. Many of the commits include references that were used to validate, such as online data
sniffs, other cores, video evidence, or retail references.

The first pass is being developed and tested from the Horde's perspective, and later follow-up
passes will be required to test and validate the Alliance's perspective.

The final implementation of these quests is being ported forward to Legion (7.3.5):
[DeltaTho/LegionCore-Reforged](https://github.com/DeltaTho/LegionCore-Reforged).
Most testing and final polish is being applied there.  A backport log exists,
 but is not being implemented at this time.

## Regions worked so far

A region is listed once a whole pass over its quests is in this repository. **Tested** means
the pass was played through in game for that faction. **Not tested** means the pass is
implemented and still waits for its play test. **Partial** means individual fixes only, with
no whole-region pass and no play test. A dash means that faction's side has not been started
(or the faction has no quests there).

| Region | Horde | Alliance |
|---|---|---|
| Durotar, with the Valley of Trials and the Echo Isles | Tested | - |
| Northern Barrens | Tested | - |
| Camp Narache | Not tested | - |
| Mulgore | Not tested | - |
| Kezan | Not tested | - |
| The Lost Isles | Not tested | - |
| Azshara | Not tested | - |
| Ashenvale | Not tested | - |
| Stonetalon Mountains | Not tested | - |
| Tirisfal Glades, with Deathknell | Partial | - |
| Silverpine Forest | Partial | - |
| Ruins of Gilneas | Partial | - |
| Hillsbrad Foothills | Tested | Partial |
| Arathi Highlands | Tested | Not tested |
| Northern Stranglethorn | Not tested | Not tested |
| The Cape of Stranglethorn | Not tested | Not tested |
| The Hinterlands | Tested | Partial |
| Western Plaguelands | Tested | Tested |
| Eastern Plaguelands | Tested | Tested |
| Badlands | Tested | Tested |
| Searing Gorge | Tested | Tested |
| Burning Steppes | Tested | Tested |
| Swamp of Sorrows | Tested | Tested |
| Blasted Lands | Tested | Tested |

## Other changes

- `modules/mod_original_leveling_curve`: with `OriginalLevelingCurve = 1` in `worldserver.conf`,
  the experience needed per level is the one from before the Cataclysm and Mists of Pandaria
  reductions. Off by default; see `config/original_leveling_curve.conf.dist` in the module.
- A character that logs out in combat is no longer killed.
- General core fixes the quests above need (SmartAI, game objects, spells, quest handling).

## Branches

There is one branch, `main`: `playerbot-beta` plus everything of this fork. It contains the
fork's `playerbot` branch up to its commit of 2026-12-03. Where that branch uses the name of
one of our SQL updates, ours is `NAME_world_local.sql`; a database that applied ours under the
old name needs `contrib/sync/2026_12_07_rename_applied_updates.sql` once before its next start.

On 2026-12-08 the history of `main` was rewritten once; the files are the same except for comments. A
clone made before that date needs `git fetch` and `git reset --hard origin/main`. A database that applied
our updates before that date needs `contrib/sync/2026_12_08_rehash_changed_comments.sql` once before its
next start, otherwise the updater applies eight of them again.

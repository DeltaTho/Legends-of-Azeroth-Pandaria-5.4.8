-- Northern Stranglethorn: Nesingwary's Hunting, Stalking and Prowess quests are handed in from the quest log.
--
-- Sourced: both TDBs (4.4.2, 12.1.0) set QUEST_FLAGS_AUTO_COMPLETE 0x10000 on Tiger / Panther / Raptor Hunting, Stalking and
-- Prowess (185-187, 190-192, 194-196) and not on the Masteries (188, 193, 197); "you dont have to automatically run back ... The
-- game will prompt to next part" (208 2013-11-15 [+2]); "auto-complete text" (195 2011-02-02 [+4]). mop lacked the flag, so the
-- player walked back to the camp after every step. Mastery stays a hand-in at the trainer. (Plan Q11: sourced, ships.)
UPDATE `quest_template` SET `Flags` = `Flags` | 0x10000 WHERE `ID` IN (185,186,187,190,191,192,194,195,196);
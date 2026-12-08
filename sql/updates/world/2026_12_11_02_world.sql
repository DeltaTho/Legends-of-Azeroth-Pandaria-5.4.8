-- Kezan: the football chain - one giver each, Necessary Roughness handed in from the log (dossier KA, F-03 / F-04 / F-05,
-- KA-03 / KA-04 / KA-05).
--
-- Mop: Coach Crosscheck 37106 offers 24567 Report for Tryouts (which he also takes: offered and handed in in one window) and
-- both Fourth and Goal quests 24503 and 28414 side by side. 24502 Necessary Roughness (Flags 0x180000) has to be walked back to
-- the Coach from the shredder after the 8th shark.
-- Sourced: TDB 4.4.2 / 12.1.0: 24567 started by 34874 Megs only; 24503 has no starter in 12.1.0 (its ender stays, for anyone
-- who holds it); 24502 Flags 0x10000 (QUEST_FLAGS_AUTO_COMPLETE = handed in from the quest log) in both, Wowhead 2010-12-07
-- [+10] (complete button in the tracker), wiki Notes "Fourth and Goal starts automatically".
-- With the flag, the log turn-in offers RewardNextQuest 28414 (Player::GetNextQuest, questGiver == player needs the flag) and
-- 28414's auto-accept flag 0x80000 takes it at once; quest_fourth_and_goal then moves the player to the goal shredder.
-- Ours (kept): RewardNextQuest 28414 instead of TDB's 24503 (plan R4) - 28414 is the one with the auto-accept flag.
DELETE FROM `creature_queststarter` WHERE `id`=37106 AND `quest` IN (24567,24503);
UPDATE `quest_template` SET `Flags`=`Flags`|0x10000 WHERE `ID`=24502;

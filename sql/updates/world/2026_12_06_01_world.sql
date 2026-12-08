-- Cape of Stranglethorn, Zanzil chain: Eliminate the Outcast -> Through the Troll Hole -> High Priestess Jeklik -> Plunging Into
-- Zul'Gurub -> High Priest Venoxis (Horde 26551-26555, Alliance 26810-26814) hand in from the quest log and push the next part.
--
-- Sourced:
-- * Flags: both TDBs (4.4.2 and 12.1.0) have AUTO_COMPLETE 0x10000 on 26551-26554 and 26810-26813; mop lacks it, so the client
--   shows no log hand-in, QuestHandler refuses one, and 26552 (no giver, no ender) can never be had. Comment 26551 2011-03-02 [+3]:
--   "click to complete quest box ... it will then also automagically give you the next quest in this chain"; wiki "End: Automatic".
--   With the flag Player::RewardQuest pushes RewardNextQuest (Player::GetNextQuest, questGiver == player) and auto-accepts it.
-- * AllowableRaces: both TDBs carry the faction masks; mop has 0 on 26552-26554 / 26811-26813 (values = mop's own 26551 / 26810).
-- * Enders: neither TDB has Chabal / Maywiki as ender of Eliminate the Outcast; handed in there it would offer no follow-up
--   (GetNextQuest asks the NPC whether it starts 26552) and the chain would stop. Chabal is the ender of 26495, not a second
--   starter (both TDBs: Sassy Hardwrench only).
-- * Map: the Aboraz area of Eliminate the Outcast (H) is objective 0 in TDB 12.1.0 (mop: old-format index 16); the turn-in point
--   at (-13676,-311) is not in retail (log hand-in).
DELETE FROM `creature_questender` WHERE (`id` = 43098 AND `quest` = 26551) OR (`id` = 44084 AND `quest` = 26810);
DELETE FROM `creature_queststarter` WHERE `id` = 43098 AND `quest` = 26495;
UPDATE `quest_template` SET `Flags` = 134283272 WHERE `ID` IN (26551,26810);           -- 0x8000008 | 0x10000
UPDATE `quest_template` SET `Flags` = 851968 WHERE `ID` IN (26552,26554,26811,26813);   -- 0xC0000 | 0x10000
UPDATE `quest_template` SET `Flags` = 134807552 WHERE `ID` IN (26553,26812);           -- 0x8080000 | 0x10000
UPDATE `quest_template` SET `AllowableRaces` = 33555378 WHERE `ID` IN (26552,26553,26554);
UPDATE `quest_template` SET `AllowableRaces` = 18875469 WHERE `ID` IN (26811,26812,26813);

UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 265400 WHERE `QuestID` = 26551 AND `Idx1` = 0;
DELETE FROM `quest_poi_points` WHERE `QuestID` = 26551 AND `Idx1` = 1;
DELETE FROM `quest_poi` WHERE `QuestID` = 26551 AND `Idx1` = 1;

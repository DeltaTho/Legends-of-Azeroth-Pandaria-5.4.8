-- Stranglethorn Vale (Cape), Bloodsail arc II in the sourced order; the old Avast Ye quest from "Good-Boy" Bruce
-- (internal notes F2.md M1, F2-A, F2-B, F2-M, F2-J, F2-K; F1.md hand-off H3; plan S2).
-- Sourced:
-- [F2-A] Call of Booty needs all three of The Brashtide Crew / Sinking From Within / Making Mutiny, and Bloodsail's End all three of The
--   Final Voyage / Turning the Brashtide / The Damsel's (Bad) Luck (wiki progression, Bloodsail's End infobox, Call of Booty text).
--   Today one turn-in suffices (NextQuestID, group 0); the charts then push Call of Booty, its reward ends Piracy and strands the other
--   two with hostile crews. NEGATIVE groups: the TDBs' positive 26662 / 26697 would make the quests mutually exclusive in this core.
-- [F2-B] "After you turn this [26679] in Revilgaz will offer you 26695 and 26698" (2011-09-05 [+5]); "after turning in [26698] Seahorn
--   will offer you 26700 and 26699" (2011-09-05 [+3]); "the pre-quest for [26697] is Prepare for Takeoff" (2012-01-24 [+1]). Today any
--   level-31 player is offered them (Revilgaz and Seahorn stand in phase 1).
-- [F2-M] 26662-26664 only after The Damsel's Luck is handed in at Captain Stillwater's Charts ("you have to complete 26650 first",
--   2012-07-25 [+3]); the charts are a GO giver with no faction check, so today anyone clicking them gets the three.
-- [F2-J] "Good-Boy" Bruce gives Avast Ye, Scallywag since 4.0.3 (2010-12-09 [+94], 2012-01-10 [+28], 2012-04-15 [+15]; Wowhead Start
--   lists Bruce and Duncan; both TDBs give Bruce QUESTGIVER). Duncan stays a giver.
-- [F2-K] Doublerum is offered by Revilgaz only (both TDBs; the barrel stays its ender); Booty Bay Corsairs 43726 have no gossip (both TDBs).
-- Kept (pending Q11, default keep mop): 26662-26664 are handed in at the charts, not from the log.

UPDATE `quest_template_addon` SET `ExclusiveGroup`=-26662 WHERE `ID` IN (26662,26663,26664);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-26697 WHERE `ID` IN (26697,26699,26700);

INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (26695,26679),(26698,26679) ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`);
UPDATE `quest_template_addon` SET `PrevQuestID`=26695 WHERE `ID`=26697;
UPDATE `quest_template_addon` SET `PrevQuestID`=26698 WHERE `ID` IN (26699,26700);

UPDATE `quest_template_addon` SET `PrevQuestID`=26650 WHERE `ID` IN (26662,26663,26664);

UPDATE `creature_template` SET `npcflag`=`npcflag`|2 WHERE `entry`=43454;
DELETE FROM `creature_queststarter` WHERE `id`=43454 AND `quest`=1036;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (43454,1036);

DELETE FROM `gameobject_queststarter` WHERE `id`=204578 AND `quest`=26678;
UPDATE `creature_template` SET `npcflag`=0 WHERE `entry`=43726;

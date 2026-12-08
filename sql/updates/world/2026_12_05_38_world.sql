-- Stranglethorn Vale (Cape), 26662 / 26663 / 26664 on the Wild Shore fleet: map areas on the right ships, the Brashtide crew back in
-- 30 s, an accused corsair that evades turns friendly again (internal notes F2.md 26662-26664, F2-C, F2-D,
-- 26662 finding 2; plan S2 ruling "26662 crew respawn").
-- Sourced: the retail objective order of the map areas (tdb-diff section 6; mop's rows sit one objective off, e.g. Idx1 1 at Long John's
-- spot was objective 1 = Shawn). [F2-D] Making Mutiny: the accused corsair is set to faction 14 by his SmartAI and an evade does not
-- restore it (only JustRespawned does, SmartAI.cpp ~648), so he stayed a hostile monster for every Piracy player on that deck until he
-- died; on evade he goes back to his template faction (Bloodsail 119, friendly through Piracy).
-- Ours: Long John Copper / Enormous Shawn Stooker / Wailing Mary Smitts (184050-184052) respawn in 30 s instead of 300 s - after the talk
-- each turns worgen and despawns 30 s later, so a second player waited up to 5.5 minutes per crew member (the turn and the despawn stay).

UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=258271 WHERE `QuestID`=26662 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=258272 WHERE `QuestID`=26662 AND `Idx1`=2;
UPDATE `quest_poi` SET `ObjectiveIndex`=2, `QuestObjectiveId`=258273 WHERE `QuestID`=26662 AND `Idx1`=3;
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=267452 WHERE `QuestID`=26663 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=267453 WHERE `QuestID`=26663 AND `Idx1`=2;
UPDATE `quest_poi` SET `ObjectiveIndex`=2, `QuestObjectiveId`=267454 WHERE `QuestID`=26663 AND `Idx1`=3;

UPDATE `creature` SET `spawntimesecs`=30 WHERE `guid` IN (184050,184051,184052) AND `id` IN (43659,43660,43661);

DELETE FROM `smart_scripts` WHERE `entryorguid`=43636 AND `source_type`=0 AND `id`=7;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43636,0,7,0,7,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodsail Corsair - On Evade - Restore Template Faction');

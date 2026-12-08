-- Azshara, Beating the Market (26337): Bilgewater Foreman 42777, the data half of npc_azshara_bilgewater_foreman
-- (zone_azshara_d1.cpp, same commit).
--
-- Sourced: comment 2011-01-06 ("talk to him, this will trigger the event ... once the Foreman's HP is low enough, he
-- will ask you for mercy and promise to work extra hours"); both TDBs: gossip option 11659/0 (broadcast 42722, no reply
-- page), creature_text groups 0-6 (42724, 42738-42743), Strike 11976 and Cleave 15284.
-- Ours: which of the two menu texts shows when (neither TDB has conditions on menu 11659).

-- 1. Gossip text. 16297 (42720, "Got any leads on some lucrative contracts?") is the greeting, 16298 (42721, "Word on
--    the docks is that you've been poking around my construction sites...") the one for a player with the quest. With
--    no conditions Player::GetGossipTextId kept whichever row came last. The two conditions exclude each other, so the
--    row order does not matter.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11659 AND `SourceEntry` IN (16297, 16298);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14, 11659, 16297, 0, 0, 9, 0, 26337, 0, 0, 1, 0, 0, '', 'Bilgewater Foreman: greeting unless Beating the Market is in the log'),
(14, 11659, 16298, 0, 0, 9, 0, 26337, 0, 0, 0, 0, 0, '', 'Bilgewater Foreman: construction-site text while Beating the Market is in the log');

-- 2. The encounter moves to C++. The SmartAI rows went: 0 "on gossip hello set faction 14" (anybody who opened his
--    gossip turned him hostile to everyone, and a faction set by SmartAI survives evade and respawn), 1 credit on death
--    to the loot recipient, 2 respawn on death, 3-4 Strike and Cleave (now cast by the script). The option's own
--    condition (15/11659/0: quest taken) stays.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 42777 AND `source_type` = 0;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_bilgewater_foreman' WHERE `entry` = 42777;

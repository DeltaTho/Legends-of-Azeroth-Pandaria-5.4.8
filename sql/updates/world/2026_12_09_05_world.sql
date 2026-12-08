-- Last Rites, First Rites 24861: Chief Hawkwind's eulogy says its four lines once each, in order.
--
-- The accept script (actionlist 298100, = both TDBs) says groups 0, 1, 2, 3. Mop's creature_text 2981 has group 1 as a copy of
-- group 0 (broadcast 38303), so the first line comes twice, and the last line (38306 "For we are all born of you, and shall
-- all return to you.") sits in group 4, which nothing says.
-- Sourced: TDB 4.4.2 and TDB 12.1.0 creature_text 2981 groups 0-3 = the four lines in this order (38303 38304 38305 38306);
-- warcraft.wiki.gg and the Wowhead comment of 2010-11-25 quote the eulogy. Renumbered by broadcast text (absolute values).
DELETE FROM `creature_text` WHERE `CreatureID` = 2981 AND `GroupID` = 1 AND `BroadcastTextId` = 38303;
UPDATE `creature_text` SET `GroupID` = 1 WHERE `CreatureID` = 2981 AND `BroadcastTextId` = 38304;
UPDATE `creature_text` SET `GroupID` = 2 WHERE `CreatureID` = 2981 AND `BroadcastTextId` = 38305;
UPDATE `creature_text` SET `GroupID` = 3 WHERE `CreatureID` = 2981 AND `BroadcastTextId` = 38306;

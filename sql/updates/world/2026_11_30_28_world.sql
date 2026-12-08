-- Ashenvale (Horde) S3: Vorsha the Lasher 6641 (dossier D: D-1, D-3; D-4 is the C++ in zone_ashenvale.cpp).
-- D-1: Vorsha is a summon of npc_muglash; the static copy beside the brazier is in neither TDB (killing it completed the quest
-- with no escort through her death-credit row, and wave 3 brought a second one).
DELETE FROM `creature_addon` WHERE `guid`=372289;
DELETE FROM `creature` WHERE `guid`=372289 AND `id`=12940;
-- D-3: the two Muglash lines of the wiki sequence that creature_text lacks (BT 8567 / 8568); said by npc_muglash before and at
-- Vorsha's summon.
DELETE FROM `creature_text` WHERE `CreatureID`=12717 AND `GroupID` IN (10,11);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(12717,10,0,'I sense that the great beast draws near...',12,0,100,0,0,0,0,8567,0,'Muglash SAY_MUG_BEAST'),
(12717,11,0,'Look, just at the water''s surface!',12,0,100,0,0,0,0,8568,0,'Muglash SAY_MUG_SURFACE');

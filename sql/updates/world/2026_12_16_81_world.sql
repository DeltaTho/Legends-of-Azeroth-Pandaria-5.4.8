-- Azshara, Push the Button! (14477): the Goblin Detonator credits the player who pressed it; Gorek's two lines.
--
-- Code: 196870 is a button (type 1). GameObject::Use -> UseDoorOrButton(0, false, user) -> SetLootState(GO_ACTIVATED,
-- user) -> SmartGameObjectAI::OnStateChanged: SAI event 70 param 2 has the presser as invoker. Until now the button only
-- sent SetData to Gorek 36662 (no invoker travels with it), and Gorek credited the player closest to himself within
-- 10 yd: he stands 2.9 yd from the button, so a bystander nearer to him took the credit and the presser got none.
-- Sourced: the presser's credit (quest objective); Gorek's lines "For the Horde!" then "Don't shoot! Let 'em burn!"
-- (wiki Push the Button! notes; Wowhead 14477 2010-11-25 [+17]); broadcast_text 36612 is the second line. "For the
-- Horde!" has 30+ identical broadcast rows, none bound to Gorek by a sniff: text only, BroadcastTextId 0.
-- Ours: the gate on the presser having 14477 incomplete (data9 11721 is not a PlayerCondition row of 5.4.8, so
-- Blizzard's own gate cannot be read): a bystander's press, or a second press after the credit, does nothing. The 3 s
-- between the two lines. The camera shake was already there (now cast by the presser, triggered).
-- Ours as well: the button comes back 3 s after every press (ids 4 and 19687000). Both TDBs (4.4.2 and 12.1.0) carry
-- the same data2 = 3 as mop_world, so the template is left as sniffed; but GameObjectTemplate::GetAutoCloseTime()
-- divides it by 1000 -> 0, GameObject::Update resets an activated button only for a non-zero auto-close time, and
-- UseDoorOrButton returns unless the object is GO_READY: the first press, by anybody, left the detonator pressed until
-- its grid was unloaded, so a second player, a retake, or the holder of the quest after a bystander found a dead
-- button. The reset is unconditional (the condition above is on id 0 only), so a press without the quest costs
-- nobody more than those 3 s. A button never despawns (data4 0 -> no respawn delay), so the reset ends in GO_READY.

-- 1. Goblin Detonator: tower bunnies (id 0, unchanged) -> Gorek (id 1) -> credit and camera shake for the presser;
--    id 4, for any presser: the button is ready again 3 s later.
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 196870;
UPDATE `smart_scripts` SET `link` = 2 WHERE `entryorguid` = 196870 AND `source_type` = 1 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 196870 AND `source_type` = 1 AND `id` IN (2, 3, 4);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 19687000 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(196870,1,2,3,61,0,100,0,0,0,0,0,0,15,14477,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Detonator - Linked To Id 1 - Quest Credit Push the Button! (presser)'),
(196870,1,3,0,61,0,100,0,0,0,0,0,0,86,44762,2,7,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Detonator - Linked To Id 2 - Presser Casts Camera Shake - Med'),
(196870,1,4,0,70,0,100,0,2,0,0,0,0,80,19687000,0,2,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Detonator - On GO State Change (any presser) - Run Script'),
(19687000,9,0,0,0,0,100,0,3000,3000,0,0,0,32,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Detonator - Script - Reset Gameobject after 3 s');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 196870 AND `SourceId` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,196870,1,0,9,0,14477,0,0,0,0,0,'','Goblin Detonator - detonates only for a presser with Push the Button! incomplete');

-- 2. Gorek: no credit and no closest-player shake any more; he speaks.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36662;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36662 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36662,0,0,0,38,0,100,0,0,1,0,0,0,1,0,3000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gorek - On Data Set 0 1 - Say Line 0'),
(36662,0,1,0,52,0,100,0,0,36662,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gorek - On Text 0 Over - Say Line 1');

DELETE FROM `creature_text` WHERE `CreatureID` = 36662;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,
  `SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36662,0,0,'For the Horde!',12,0,100,0,0,0,0,0,0,'Gorek - after the Goblin Detonator (wiki Push the Button!)'),
(36662,1,0,'Don''t shoot! Let ''em burn!',12,0,100,0,0,0,0,36612,0,'Gorek - after the Goblin Detonator');

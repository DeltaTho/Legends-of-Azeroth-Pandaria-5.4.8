-- Kezan KB-B2 (14126 Life Savings): Sassy drives the player to the yacht in the Hot Rod instead of a teleport.
-- Sourced: the spells (5.4.8 DBC: 70319 Force Cast Summon the Hot Rod -> 70321 Summon the Hot Rod = 37676 + ride 66724
-- "Sassy's Driving" seat 1; 70325 Hot Rod Skid; 70330 Hot Rod - Knockback; 70389 Rope Ladder - Cover -> 70390 Rope Ladder;
-- 92629 Last Chance Yacht Boarding Mortar - Cover), vehicle_template_accessory 37676 seat 0 = 37680 Sassy (mop), the lines
-- (wiki "Life Savings" On the trip; Chip BT 49307, Candy BT 49306), "Villa Mook bowling at the docks" (comment 2010-12-30 [+12]).
-- Ours: the route and timings (npc_life_savings_hot_rod), the text of Sassy's three lines (no broadcast text exists), 70321's
-- destination (Sassy's own spot), the knockback targets, the mortar using the ladder's jump, private (TextRange 5) lines.
-- Idempotent.

-- Gossip "Okay, Sassy, I'm ready to go." (menu 12493 option 0): was a teleport onto the deck; now Sassy casts 70319 on the player.
DELETE FROM `smart_scripts` WHERE `entryorguid`=34668 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34668,0,0,1,62,0,100,0,12493,0,0,0,0,11,70319,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Gossip Option 0 Selected - Cast Life Savings: Force Cast Summon the Hot Rod on Invoker');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34668;

-- 70321 summons the Hot Rod at a nearby entry: Sassy (the gossip copy the player is talking to).
-- 70330 knocks over only the crowd on the route: Kezan Citizens and the Villa Mooks on the dock.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (70321,70330);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,70321,0,0,31,0,3,34668,0,0,0,0,'','Life Savings: Summon the Hot Rod - at Sassy Hardwrench'),
(13,1,70330,0,0,31,0,3,35063,0,0,0,0,'','Life Savings: Hot Rod - Knockback - Kezan Citizen'),
(13,1,70330,0,1,31,0,3,35075,0,0,0,0,'','Life Savings: Hot Rod - Knockback - Kezan Citizen'),
(13,1,70330,0,2,31,0,3,49218,0,0,0,0,'','Life Savings: Hot Rod - Knockback - Villa Mook (dock)');

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_life_savings_hot_rod' WHERE `entry`=37676;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (70330,70389,92629);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70330,'spell_life_savings_hot_rod_knockback'),
(70389,'spell_life_savings_yacht_boarding'),
(92629,'spell_life_savings_yacht_boarding');

-- Sassy at the wheel (37680, the accessory): texts from the wiki, no broadcast text; personal to the rider.
DELETE FROM `creature_text` WHERE `CreatureID`=37680 AND `GroupID` IN (0,1,2);
-- Chip (to a female) / Candy (to a male) on the deck: next free group 3 (kz-q uses 0-2).
DELETE FROM `creature_text` WHERE `CreatureID` IN (35053,35054) AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37680,0,0,'We''ll have to go around.',12,0,100,0,0,0,0,0,5,'Sassy Hardwrench (Hot Rod) - Life Savings ride, the Kaja''Cola balloon (wiki)'),
(37680,1,0,'OUT OF THE WAY!',14,0,100,0,0,0,0,0,5,'Sassy Hardwrench (Hot Rod) - Life Savings ride (wiki)'),
(37680,2,0,'Here we are, safe and... OH NO! We''ve been double-crossed!',12,0,100,0,0,0,0,0,5,'Sassy Hardwrench (Hot Rod) - Life Savings ride, on the deck (wiki)'),
(35053,3,0,'We''re through, $n! I''m with Chip now.',12,0,100,0,0,0,0,49306,5,'Candy Cane - Life Savings, to a male player on the yacht'),
(35054,3,0,'We''re through, $n! I''m with Candy now.',12,0,100,0,0,0,0,49307,5,'Chip Endale - Life Savings, to a female player on the yacht');

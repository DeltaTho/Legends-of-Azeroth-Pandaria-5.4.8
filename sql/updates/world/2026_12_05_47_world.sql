-- Booty Bay: Bruisers net close targets and shoot the ones out of reach (F2-N; pending Q14, default keep).
--
-- Sourced: "stay out of their Net range"; a gun with a knock-back used when the target is out of melee reach or leaves the anchor;
-- shots interrupt casting; they dual wield (Wowhead 2011-05-30 [+8], 2006-12-14, 2009-02-28 reply [+5], 2007-03-07). Both TDBs give
-- 4624 SmartAI Shoot 23337 (damage + knock-back 100/100) and Net 12024 (0-20 yd, 15-25 s).
-- npc_guard_generic casts neither: its picker (ScriptedAI::SelectSpell) wants a min range >= 5 yd for ranged casts and a max range
-- <= 5 yd for melee casts (Net is 0-20, Shoot 0-45), and mop's template has no 23337. A ScriptName wins over AIName
-- (CreatureAISelector), so the ScriptName goes.
-- Changed from the TDB rows (SP-4): Shoot as a range event 5-45 yd without cast flag 64 (the TDBs' in-combat timer with 64 makes
-- them stand and shoot); the comments say they melee and shoot only when the target is out of reach (as K3 Bruiser 29910 /
-- Earthen Stoneguard 29960 do in TDB).
-- Lost with npc_guard_generic (accepted, core lead in internal notes _core-issues.md): GuardAI::CanSeeAlways (an engaged player stays
-- visible: "ignore Vanish / Feign Death", 2011-10-22 [+5]) and GuardAI's zone-under-attack message on death. flags_extra GUARD
-- (0x8000) stays. The eight aggro lines of creature_text 4624 g0 stay unsaid, as today (no TDB row says them).
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=4624;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4624 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4624,0,0,0,9,0,100,0,5,45,2300,3900,0,11,23337,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Booty Bay Bruiser - Within 5-45 yd - Cast Shoot (knock-back)'),
(4624,0,1,0,9,0,100,0,0,20,15000,25000,0,11,12024,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Booty Bay Bruiser - Within 0-20 yd - Cast Net');

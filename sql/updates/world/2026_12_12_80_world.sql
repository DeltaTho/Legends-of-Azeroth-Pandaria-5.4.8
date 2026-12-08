-- Lost Isles 14019 Monkey Business: the Bomb-Throwing Monkey is launched into the air by the bananas (LI-C1, dossier L1 B1).
--
-- Sourced: completion text "They launched up into the air when they ate the bananas?!"; comments 2010-07-20 ("explodes into the
-- sky as soon as you throw the banana ... They fall back down after awhile"), 2010-12-07, 2010-12-13 ("quick enough ... credit
-- for 2 or 3 monkeys per actual monkey"), 2011-01-19. Retail spell 67919 Exploding Bananas (KNOCK_BACK 750 straight up + dummy
-- aura), unreferenced until now.
-- The launch itself is C++ (spell_loi_nitro_potassium_bananas on 67917, zone_lost_isles.cpp): this core ignores a straight-up
-- knock-back on creatures (MotionMaster::MoveKnockbackFrom, #972), so the monkey casts 67919 for its aura and is thrown up
-- with a jump (id 67919).
-- SAI 34699: id 0 keeps the credit 35760 on every banana hit, no longer linked to the instant despawn (old id 1); new id 1
-- kills the monkey when that jump lands. Ours: dying on landing (no source says what happened after the fall).
DELETE FROM `spell_script_names` WHERE `spell_id`=67917 AND `ScriptName`='spell_loi_nitro_potassium_bananas';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(67917,'spell_loi_nitro_potassium_bananas');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34699;
UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid`=34699 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34699 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34699,0,1,0,34,0,100,0,16,67919,0,0,0,51,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bomb-Throwing Monkey - On Banana Launch Landed (effect motion 67919) - Kill Self');

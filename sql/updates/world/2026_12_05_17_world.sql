-- Northern Stranglethorn: Nesingwary's tigers and panthers and the Skullsplitters use their abilities, as both TDBs.
--
-- D-14 Template flags as both TDBs: Young Stranglethorn Tiger 681 (Tiger Hunting 185) carried STUNNED|PREVENT_EMOTES, Young
--   Panther 683 (Panther Hunting 190) and Skullsplitter Witch Doctor 670 (Zul'Mamwe Mambo) carried FLEEING. With either bit every
--   spell of theirs fails (Spell::CheckCasterAuras: SPELL_FAILED_STUNNED / FLEEING) and the tiger was drawn stunned while it roamed.
--   681 -> 0, 683 -> 0, 670 -> 32768 (TDB values).
-- D-15 Skullsplitter Hunter 669: Thrash as both TDBs (3417 on itself at reset); mop cast 12787 at a victim it has no reset.
-- D-16 Skullsplitter Hunter 669 / Beastmaster 784 call their panther: both TDBs cast 3621 Skullsplitter Pet (summon 756,
--   SummonProperties 67 = pet category) every 10 s (event 60), not on reset; mop had 669 on reset (no repeat) and 784 not at all.
--   This core keeps every older summon of the same entry (Unit::SetMinion), so a reset or a bare 10 s cast stacks panthers.
--   Ours: the TDB timer, guarded by a negated NEAR_CREATURE 756 within 30 yd from the troll itself, so he calls one only while
--   no panther is near (a fresh one after his panther dies).
-- D-17 Tiger Mastery 188: Sin'Dall 729 respawns in 2 minutes (both TDBs 120; 2011-02-01 [+3] "respawns instantly"); mop 300.
UPDATE `creature_template` SET `unit_flags`=0 WHERE `entry`=681;
UPDATE `creature_template` SET `unit_flags`=32768 WHERE `entry`=670;
UPDATE `creature_template` SET `unit_flags`=0 WHERE `entry`=683;
UPDATE `smart_scripts` SET `action_param1`=3417, `target_type`=1, `comment`='Skullsplitter Hunter - On Reset - Cast Thrash'
  WHERE `entryorguid`=669 AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `event_type`=60, `event_flags`=0, `event_param1`=1000, `event_param2`=4000, `event_param3`=10000, `event_param4`=10000,
  `comment`='Skullsplitter Hunter - Update (no panther near) - Cast Skullsplitter Pet' WHERE `entryorguid`=669 AND `source_type`=0 AND `id`=0 AND `action_param1`=3621;
DELETE FROM `smart_scripts` WHERE `entryorguid`=784 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(784,0,1,0,60,0,100,0,1000,4000,10000,10000,0,11,3621,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Skullsplitter Beastmaster - Update (no panther near) - Cast Skullsplitter Pet');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND ((`SourceGroup`=1 AND `SourceEntry`=669) OR (`SourceGroup`=2 AND `SourceEntry`=784)) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,669,0,0,29,1,756,30,0,1,0,0,'','Skullsplitter Hunter: call a panther only while none is within 30 yd'),
(22,2,784,0,0,29,1,756,30,0,1,0,0,'','Skullsplitter Beastmaster: call a panther only while none is within 30 yd');
UPDATE `creature` SET `spawntimesecs`=120 WHERE `id`=729;
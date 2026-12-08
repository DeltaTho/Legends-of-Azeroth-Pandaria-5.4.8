-- Stranglethorn Vale (Cape), 26647 Ol' Blasty: the cannon's buttons load / aim / fire; Smilin' Timmy Sticks cannot be killed
-- (internal notes F1.md 26647 F1-47a / F1-47c; plan S2: 43560 SAI id 1, existing id 0).
-- Sourced: buttons 1 load, 2 lock, 3 fire (2010-11-26 reply [+9]; the Legion DB has 81513, 81514, 81506 in that order); the DBC chain
-- enforces it (81514 Aim needs aura 81513 Ready, 81506 Fire! needs 81514 and removes both); mop had Aim, Fire, Ready.
-- Timmy is brought down to 1 hp, not lower (2010-11-26 [+10], 2011-08-14 [+5]): Health_mod 100 without a floor, so enough hits from
-- several players killed him and the rowboat sailed empty until his respawn. Invincibility at 1 hp, set on every reset (spawn,
-- respawn, after combat); his credit row (id 0, SPELLHIT 81507 -> credit the cannon's driver) is untouched. Health back to full at
-- the evade, not on a timer (ours: the sources say "then back to full" without a pace).

UPDATE `creature_template` SET `spell1`=81513, `spell2`=81514, `spell3`=81506 WHERE `entry`=43562;

DELETE FROM `smart_scripts` WHERE `entryorguid`=43560 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43560,0,1,0,25,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smilin'' Timmy Sticks - On Reset - Set Invincibility 1 HP');

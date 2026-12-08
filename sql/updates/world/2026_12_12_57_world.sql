-- Lost Isles (LI-Q2): 24929 Send a Message - Yngwie's yells and illusion, and the gendered reward text (dossier L4 F2, B1).
-- What the player sees: Yngwie yells "Echuta, gobin!" once as the fight starts; at half health he says "GOBIN!!!" and
-- vanishes, leaving a Voodoo Illusion (75942: summon 40722 + 72343 Hallucination). Females get "Nice work, girlfriend!".
-- Sourced: comments 2010-08-11, 2010-12-25 [+7] (the aggro yell), wiki note "spawns a Voodoo Illusion at 50% health",
-- comment 2012-04-02 ("GOBIN!!!"); creature_text 38696 groups 0/1 = TDB both; reward text TDB both
-- "$g bud : girlfriend;" (comment 2010-12-16 [+8]). Today the yell repeats every 5-15 s in combat and the illusion
-- comes at 20-40 %.
UPDATE `smart_scripts` SET `event_type` = 4, `event_flags` = 1, `event_param1` = 0, `event_param2` = 0, `event_param3` = 0,
  `event_param4` = 0, `comment` = 'Yngwie - On Aggro - Yell Line 0' WHERE `entryorguid` = 38696 AND `source_type` = 0 AND `id` = 201;
UPDATE `smart_scripts` SET `link` = 204, `event_flags` = 1, `event_param1` = 0, `event_param2` = 50,
  `comment` = 'Yngwie - Between 0-50% Health - Cast Voodoo Illusion (No Repeat)' WHERE `entryorguid` = 38696 AND `source_type` = 0 AND `id` = 203;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38696 AND `source_type` = 0 AND `id` = 204;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38696,0,204,0,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yngwie - Linked - Say Line 1');
UPDATE `quest_offer_reward` SET `RewardText` = 'Nice work, $g bud : girlfriend;! Hope he wasn''t too tough.' WHERE `ID` = 24929;

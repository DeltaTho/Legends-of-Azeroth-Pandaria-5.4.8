-- Stranglethorn Vale (Cape), 26617 An Old Sea Dog: the coin from every "Good-Boy" Bruce and Seahorn throws it into the sea; Dizzy's Eye
-- from Brutus (internal notes F1.md 26617 F1-17a / F1-17b, 26614 F1-14a; plan S2: 2487 SAI ids 8-10, list 248701).
-- What the player should see on the 26617 turn-in: Fleet Master Seahorn (Salty Sailor balcony) loses his "?" / "!" for about 14 s,
-- walks ~4.5 yd to the balcony rail, faces the bay, makes a throwing motion, salutes, stands looking out over the water for 5 s, walks
-- back to his spot, turns to his usual facing and is a quest giver again.
-- Sourced: "he walks to the balcony edge, throws the coin into the sea, salutes and stares out over the water" (2010-12-31 [+21],
-- 2011-03-19 reply [+4]); the coin drops 100 % from Bruce (2011-11-07 [+4]; mop 77 %); Brutus drops Dizzy's Eye on the first kill
-- (2011-05-29 [+27] and three confirmations; mop 10 %) - not certain it is 100 %, so the less grindy value.
-- Ours: the rail point (-14440.0, 488.0, 28.7: the balcony floor at z 28.7 reaches ~6 yd east of his spot, vmaps), the throw emote
-- (EMOTE_ONESHOT_ATTACK_THROWN 61: F1 U4, unknown which), the timings, and the npcflag removal during the walk (as his 26630 kick list
-- 248700 does, so no 26630 scene can overwrite this list half-way and leave him at the rail).
-- Walk: event 20 on 26617 only (his other reward row, id 7, keys on 26630); the list runs out of combat; a second turn-in cannot happen
-- while his flags are off. Death or respawn: template npcflag 3 and spawn point. An at-war player attacking him mid-list: evade sends
-- him home, the list resumes after combat and ends with the flags back.

UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=100 WHERE `entry`=43454 AND `item`=59143;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `entry`=2551 AND `item`=3897;

DELETE FROM `smart_scripts` WHERE (`entryorguid`=2487 AND `source_type`=0 AND `id` BETWEEN 8 AND 10) OR (`entryorguid`=248701 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2487,0,8,0,20,0,100,0,26617,0,0,0,0,80,248701,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Seahorn - On Quest ''An Old Sea Dog'' Rewarded - Run Actionlist'),
(248701,9,0,0,0,0,100,0,0,0,0,0,0,83,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Seahorn - Actionlist - Remove Gossip and Questgiver Flags'),
(248701,9,1,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,-14440,488,28.7,0,'Fleet Master Seahorn - Actionlist - Move To the Balcony Rail'),
(248701,9,2,0,0,0,100,0,3000,3000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,0.07,'Fleet Master Seahorn - Actionlist - Face the Bay'),
(248701,9,3,0,0,0,100,0,500,500,0,0,0,5,61,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Seahorn - Actionlist - Emote Throw (the coin)'),
(248701,9,4,0,0,0,100,0,2000,2000,0,0,0,5,66,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Seahorn - Actionlist - Emote Salute'),
(248701,9,5,0,0,0,100,0,5000,5000,0,0,0,69,2,0,0,0,0,0,8,0,0,0,0,-14444.7,486.817,28.6708,0,'Fleet Master Seahorn - Actionlist - Move Home'),
(248701,9,6,0,0,0,100,0,3000,3000,0,0,0,66,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Seahorn - Actionlist - Home Orientation'),
(248701,9,7,0,0,0,100,0,0,0,0,0,0,82,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Seahorn - Actionlist - Gossip and Questgiver Flags Back');

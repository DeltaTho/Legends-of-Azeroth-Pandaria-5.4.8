-- Stonetalon Mountains (Horde), scope B: Alliance mobs of 26009 Seek and Destroy / 26028 Mr. D's Wild Ride.
-- Stonetalon Warder 35151 and Draenei Paladin 35153 carry UNIT_FLAG_STUNNED (0x40000) on the template; neither TDB has it.
-- With it they cannot cast (the Warders' Glaive 36500) and the client draws them stunned.
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~0x40000 WHERE `entry` IN (35151,35153);
-- They stand 0.8-4 yd from Krom'gar Berserkers / Warriors / Witch Doctors / Loggers at the Battlescar (factions hostile both
-- ways, hostile.py) and wander 3 yd, so without the stun they fight them: cap NPC damage on them as on the gnomes below, so
-- a Warder or Paladin the Horde NPCs wore down still gives 26009 credit (Creature::IsDamageEnoughForLootingAndReward). Ours.
-- Gnomebot Pounder 35203 has VehicleId 462 and no AI, so it gets VehicleAI and never fights back (CreatureAISelector).
-- SmartAI without rows gives it plain melee. (Nobody boards it: no spellclick, no accessory, in mop or either TDB.)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35203 AND `AIName`='' AND `ScriptName`='';
-- Gnome Engineers fight Goblin Technicians 35333 (factions 23 / 2162, hostile both ways; comment 2013-06-07 [+4] "the
-- goblins help you kill the gnomes"). A creature that NPCs brought below half health gives no kill credit: cap NPC damage on
-- the two objectives of 26028 so the goblins' help never costs credit. Player-controlled damage (Large Daddy) is not capped
-- (Unit::DealDamage: IsCharmedOwnedByPlayerOrPlayer). The 55% value is ours.
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (35334,35203,35151,35153);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(35334,55,'Gnome Engineer - NPC damage stops at 55% (credit for 26009/26028)'),
(35203,55,'Gnomebot Pounder - NPC damage stops at 55% (credit for 26009/26028)'),
(35151,55,'Stonetalon Warder - NPC damage stops at 55% (credit for 26009)'),
(35153,55,'Draenei Paladin - NPC damage stops at 55% (credit for 26009)');
-- Marshal Paltrow 41937 stands in his camp as in both TDBs (mop: random movement 3 yd).
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid`=271957 AND `id`=41937;

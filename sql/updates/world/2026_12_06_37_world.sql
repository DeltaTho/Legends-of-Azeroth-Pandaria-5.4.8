-- DB/Stranglethorn Vale: The Damsel's (Bad) Luck 26700 - the ropes swing across, and only during the attack (plan S8: F2-L, EB3; Zone: stranglethorn-vale)
--
-- Sourced: the rope behind Seahorn swings you onto the Damsel's Luck and the deck rope swings you back (quest text; comments
--   2010-11-25 [+30], 2010-11-27 [+17] "swing over like Tarzan"); the DBC chain 81785 / 81786 (the ropes' spells) -> 81783 / 81784
--   (Rope 43721 / 43722, vehicle summons) + 81787 (rope visual, 6 s stun). The Damsel's Luck (GO 204565) and the deck rope exist only
--   in the attack layer (phaseMask 2).
-- Ours: the Blackwater Rope 204585 in the attack layer only (mop had it for everyone: a click outside the attack seated the player
--   in a rope that never moved for 40 s); the swing (C++ npc_booty_bay_damsel_rope: a jump of the rope with the player on it) and
--   its landing points; 43722 given 43721's vehicle 985 (mop's has none, so 81784 seated nobody); 81784's summon spot at the deck rope.

-- F2-L: the Blackwater Rope on Seahorn's ledge only in the attack, where the Damsel's Luck is
UPDATE `gameobject` SET `phaseMask`=2 WHERE `guid`=184187 AND `id`=204585;

-- The two ropes
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_booty_bay_damsel_rope' WHERE `entry` IN (43721,43722);
UPDATE `creature_template` SET `VehicleId`=985 WHERE `entry`=43722;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43721,43722) AND `source_type`=0;

DELETE FROM `spell_target_position` WHERE `id`=81784;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(81784,0,0,-14382.1,487.885,12.9786,2.30383);

-- The rope's 6 s stun is not saved (a relog mid-swing would stun the player again at login)
DELETE FROM `spell_custom_attribute` WHERE `spell`=81787 AND `attribute`='SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(81787,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Damsel''s Bad Luck: Rope Visual (6 s stun)');

-- Seahorn by the rope during the attack (walk W4 W2; sources: Seeking Seahorn "jumped off the ledge here ... You'll find him down
-- below", The Damsel's (Bad) Luck "Grab this rope behind me", comments 2010-11-25 [+30] "the ropes on the ground next to Fleet Master
-- Seahorn", 2010-11-27 [+17] "the rope just to the left of Fleet Master Seahorn"). Ours: the spot, 2 yd from the Blackwater Rope on
-- the ledge, facing inland. The balcony Seahorn 184150 goes to the calm layer (phaseMask 4: phase_definitions 5287/2, S3's F2-F,
-- same build G4) and the copy 3157201 is in the attack layer: one Seahorn in each state, same entry, so every quest he gives or ends
-- (26630 26699 26700 / 26617 26630 26698) and 4621's kill credit stay with whichever one the player sees.
UPDATE `creature` SET `phaseMask`=4 WHERE `guid`=184150 AND `id`=2487;
DELETE FROM `creature` WHERE `guid`=3157201;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3157201,2487,0,5287,35,1,2,0,0,1667,0,-14438.2,474.2,15.34,0.66,60,0,0,0,3052,0,0,0,0,0,0,0,'',0,0);

-- Brashtide Raiders and Booty Bay Corsairs fight the level-35 Booty Bay Bruisers 43760 of the attack (walk W4 M3): NPC damage
-- stops at 85 % (Unit::DealDamage), so one the bruisers wore down still gives its kill credit and loot to a player (ours)
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (43716,43726);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(43716,85,'Brashtide Raider - endless fight with the attack''s Booty Bay Bruisers 43760 (credit stays with players)'),
(43726,85,'Bloodsail Corsair (Booty Bay) - endless fight with the attack''s Booty Bay Bruisers 43760 (credit stays with players)');
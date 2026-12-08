-- Stonetalon Mountains (Horde), S2 fix round 1: 26058 In Defense of Krom'gar Fortress - the guns can hit the planes.
-- Goblin Heavy Gun 41895 had unit_flags 768 (IMMUNE_TO_PC | IMMUNE_TO_NPC); both TDBs have 0. A charmed gun with
-- IMMUNE_TO_NPC finds no valid enemy for Rocket Blast's impact 78294 (Unit::IsValidAttackTarget), so no plane ever took
-- damage (walk B1). Sourced: the TDB value.
UPDATE `creature_template` SET `unit_flags`=0 WHERE `entry`=41895;
-- The bombers' Machine Gun 78299 (aura 78298 from 2026_12_01_15) has three type-31 target conditions in one ElseGroup
-- (The Bomb TARGET 41550, Krom'gar Grunt 41677, Goblin Heavy Gun 41895). Conditions in one ElseGroup are ANDed
-- (ConditionMgr::IsObjectMeetToConditionList), so no unit matches and the Machine Gun hits nothing today: the guns are
-- not shot down (walk B2 does not happen in this core). The gun row is removed anyway, so the guns stay out of it if the
-- rows are ever split into ElseGroups (ours: a manned gun shot dead in seconds throws the player out mid-quest).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=78299 AND `ConditionTypeOrReference`=31 AND `ConditionValue2`=41895;

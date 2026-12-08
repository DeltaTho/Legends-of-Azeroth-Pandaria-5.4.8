-- Stonetalon Mountains (Horde), S6: Overlord Krom'gar 41023 leaves Krom'gar Fortress for players done with the chain
-- Sourced: Krom'gar stayed in the fortress after his death in 2010 and was later phased out for characters that completed the
-- chain (41023 comments 2010-12-27 and replies); both TDBs give him 89304 Generic Quest Invisibility 29. Held item (dossier E
-- H-3, plan "Held"): hiding him must not strand a player who still carries one of his quests (26016 Orders from Base Camp,
-- comment 168688; 26028 Mr. D's Wild Ride).
-- Ours: a phase id (243, a free id of a finished zone) instead of the invisibility aura, granted in the zone to every player
-- who has not been rewarded for 26115 To Be Horde... OR has any quest Krom'gar ends in the log (26004 26009 26010 26016 26028
-- 26058 26073 26100). Consequence: quests he gives that a player has not taken by then (26009, 26010, 26020 Report to
-- Bombgutz, 26059 Eyes and Ears: Malaka'jin) are not offered after the chain, as on retail once the invisibility came in;
-- a player who still holds 26010 / 26058 loses him at that turn-in, before he can offer 26020 / 26059.
-- Alliance players keep seeing him as before (they never have 26115).

DELETE FROM `phase_area` WHERE `AreaId` = 406 AND `PhaseId` = 243;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(406,243,'Stonetalon Mountains - Overlord Krom''gar at the fortress (until 26115 is rewarded, or while one of his quests is held)');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceEntry` = 406 AND `SourceGroup` = 243;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,243,406,0,0,47,0,26115,43,0,0,0,0,'','Krom''gar at the fortress: To Be Horde... not rewarded'),
(26,243,406,0,1,47,0,26004,10,0,0,0,0,'','Krom''gar at the fortress: or Krom''gar Fortress in the log'),
(26,243,406,0,2,47,0,26009,10,0,0,0,0,'','Krom''gar at the fortress: or Seek and Destroy in the log'),
(26,243,406,0,3,47,0,26010,10,0,0,0,0,'','Krom''gar at the fortress: or Ashes to Ashes in the log'),
(26,243,406,0,4,47,0,26016,10,0,0,0,0,'','Krom''gar at the fortress: or Orders from Base Camp in the log'),
(26,243,406,0,5,47,0,26028,10,0,0,0,0,'','Krom''gar at the fortress: or Mr. D''s Wild Ride in the log'),
(26,243,406,0,6,47,0,26058,10,0,0,0,0,'','Krom''gar at the fortress: or In Defense of Krom''gar Fortress in the log'),
(26,243,406,0,7,47,0,26073,10,0,0,0,0,'','Krom''gar at the fortress: or All''s Quiet on the Southern Front in the log'),
(26,243,406,0,8,47,0,26100,10,0,0,0,0,'','Krom''gar at the fortress: or The General is Dead in the log');

UPDATE `creature` SET `phaseId` = 243 WHERE `guid` = 271510 AND `id` = 41023;

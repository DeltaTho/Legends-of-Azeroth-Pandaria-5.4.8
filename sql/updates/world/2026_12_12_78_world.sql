-- Lost Isles (LI-Q2, walk LW7 M3 / M7): Final Confrontation waits for Escape Velocity; Chip comes back sooner.
-- M3: 25214 Escape Velocity left open across the 25251 hand-in was stranded (its cages are phase 184 only, as in TDB
-- 12.1.0). Sourced: wiki Final Confrontation "previous = Escape Velocity, She Loves Me, She Loves Me NOT! / What Kind of
-- Name is Candy, Anyway?". Built as a quest-accept condition (25251's own dependents 25243 / 25244 stay "any of").
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25251;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,25251,0,0,8,0,25214,0,0,0,0,0,'','Final Confrontation - after Escape Velocity');
-- M7: Chip Endale (one spawn, the only source of 25202's heart and 25203's kill) respawns in 120 s as both TDBs (was 300).
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `guid` = 372087 AND `id` = 39363;

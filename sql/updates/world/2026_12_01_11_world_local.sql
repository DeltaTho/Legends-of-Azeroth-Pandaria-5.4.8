-- Stonetalon Mountains (Horde), scope B: 26010 Ashes to Ashes.
-- The Flamethrower's Incinerate (78140, ACTIVATE_OBJECT, GAMEOBJECT_SRC_AREA 10 yd) uses every object within 10 yd
-- (GameObject::Use(player)): restricted to the Northwatch Tent 203431 so it cannot open chests, doors or other goobers beside a
-- tent (WorldObjectSpellTargetCheck applies the type-13 conditions to gameobjects as well). Ours: the restriction (the 2010
-- comments only ever describe tents). The tent credit bunny 41936 stands idle as in both TDBs (mop: random movement 3 yd).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=78140;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,78140,0,0,31,0,5,203431,0,0,0,0,'','Incinerate (Krom''gar Flame Thrower) - only Northwatch Tent');
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid`=271236 AND `id`=41936;

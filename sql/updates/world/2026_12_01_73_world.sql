-- Stonetalon Mountains (Horde), S2 fix round 1: 26010 Ashes to Ashes - only the flame thrower burns a tent.
-- Northwatch Tent 203431 is a goober for 26010 (data1), so right-clicking it ran the credit at once, without the Krom'gar
-- Flame Thrower, eight times on one tent (walk W1). The credit (SmartAI 203431 id 0, GO state change) now needs the user to
-- hold the Flamethrower aura 78141 (effect 1, its 8 s periodic trigger), which is still on him when its last tick casts
-- Incinerate 78140 on the tent (AuraEffect::Update ticks before Unit::_UpdateSpells removes the expired aura). A plain click
-- still opens the tent for a moment but gives nothing. Sourced: the flame thrower burns the tents; the check is ours.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=203431 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,203431,1,0,1,0,78141,1,0,0,0,0,'','Northwatch Tent - credit only from the Krom''gar Flame Thrower (user has Flamethrower 78141)');

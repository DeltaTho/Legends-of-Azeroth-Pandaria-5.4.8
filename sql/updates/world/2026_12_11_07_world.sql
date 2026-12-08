-- Kezan: the Hot Rod's knockback cone hits only Kezan Citizens and Hired Looters (dossier KA, F-11, KA-11; event brief E3).
--
-- Mop: 66301 "Rolling with my Homies: Hot Rod - Knockback" (TARGET_UNIT_CONE_ENTRY, 12 yd) has no target conditions, so it
-- would push every unit in front of the car - Megs, the homies, other players. That is why npc_hot_rod_rolling_my_homies only
-- fires it during 14121 Robbing Hoods; K-C1 (E3) lifts that gate so citizens are knocked aside whenever you drive into them
-- (Wowhead 2010-12-11 [+44] + reply, 2011-01-04 [+9]).
-- Ours: the entry list (35063 / 35075 Kezan Citizen, 35234 Hired Looter - the three entries npc_citoyen_gob runs, which walk
-- home after the push or drop the loot). Harmless on its own: today the cone fires during 14121 only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=66301;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,66301,0,0,31,0,3,35063,0,0,0,0,'','Hot Rod - Knockback: Kezan Citizen'),
(13,1,66301,0,1,31,0,3,35075,0,0,0,0,'','Hot Rod - Knockback: Kezan Citizen'),
(13,1,66301,0,2,31,0,3,35234,0,0,0,0,'','Hot Rod - Knockback: Hired Looter');

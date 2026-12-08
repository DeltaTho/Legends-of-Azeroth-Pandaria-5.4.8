-- Kezan: Ace, Gobber and Izzy are there only for a player on 14071 Rolling with my Homies (dossier KA, F-09, KA-09).
--
-- Mop: the three glowing homies 34892 Ace / 34954 Gobber / 34890 Izzy stand visible to everyone in phase 1 before, during and
-- after the quest, and after a pickup the static homie stays next to the copy riding in the Hot Rod. quest_rolling_with_my_homies
-- casts the detections 49416/49417/60922 on accept, but SpellInfo::CheckLocation strips them at once (those spells have
-- spell_area rows for other areas and none for these).
-- Sourced: TDB 4.4.2 and 12.1.0: template auras 66403 (Ace, invisibility type 7) / 66404 (Gobber, 8) / 66405 (Izzy, 9);
-- spell_area 49416 area 4767 / 49417 zone 4737 / 60922 area 4765 for 14071, start status 8 (in progress), end status 11,
-- autocast. Detection strength 1000/100/100 against invisibility 1. 70571 Holy Zone Visual (the glow, Wowhead 2010-12-26 [+3])
-- is kept.
-- What the player sees: before 14071 and after it is complete no homie at their spots; while on it, each glowing homie at his
-- spot until picked up, never again after that (also not after re-entering his area, a zone change or a relog), so the static
-- homie and the riding / following copy are never seen together.
-- Ours: npc_homies::PickUp removes that homie's detection, but spell_area would cast it again on the next area / zone update
-- while 14071 is in progress. Spell conditions (checked in Spell::CheckCast, also for spell_area's triggered autocast) keep each
-- detection off in zone 4737 once its homie's objective is done (265517 Ace, 265518 Gobber, 265516 Izzy); outside 4737 the
-- three generic detections are untouched (ElseGroup 0: not in zone 4737). Lead from K-C1. Note for other zones: a condition
-- added later on these generic spells must use another ElseGroup (0 and 1 are these rows) or it ANDs with them.
UPDATE `creature_template_addon` SET `auras`='70571 66403' WHERE `entry`=34892;
UPDATE `creature_template_addon` SET `auras`='70571 66404' WHERE `entry`=34954;
UPDATE `creature_template_addon` SET `auras`='70571 66405' WHERE `entry`=34890;
DELETE FROM `spell_area` WHERE `spell` IN (49416,49417,60922) AND `area` IN (4767,4737,4765) AND `quest_start`=14071;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(49416,4767,14071,0,0,0,2,1,8,11),
(49417,4737,14071,0,0,0,2,1,8,11),
(60922,4765,14071,0,0,0,2,1,8,11);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceId`=0 AND (
  (`SourceEntry` IN (49416,49417,60922) AND `ElseGroup`=0 AND `ConditionTypeOrReference`=4 AND `ConditionValue1`=4737) OR
  (`SourceEntry`=49416 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=48 AND `ConditionValue1`=265517) OR
  (`SourceEntry`=49417 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=48 AND `ConditionValue1`=265518) OR
  (`SourceEntry`=60922 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=48 AND `ConditionValue1`=265516));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,49416,0,0,4,0,4737,0,0,1,0,0,'','Generic Quest Invisibility Detection 1: anywhere outside Kezan'),
(17,0,49416,0,1,48,0,265517,0,0,1,0,0,'','Generic Quest Invisibility Detection 1: in Kezan only until Ace is picked up (14071)'),
(17,0,49417,0,0,4,0,4737,0,0,1,0,0,'','Generic Quest Invisibility Detection 2: anywhere outside Kezan'),
(17,0,49417,0,1,48,0,265518,0,0,1,0,0,'','Generic Quest Invisibility Detection 2: in Kezan only until Gobber is picked up (14071)'),
(17,0,60922,0,0,4,0,4737,0,0,1,0,0,'','Generic Quest Invisibility Detection 3: anywhere outside Kezan'),
(17,0,60922,0,1,48,0,265516,0,0,1,0,0,'','Generic Quest Invisibility Detection 3: in Kezan only until Izzy is picked up (14071)');

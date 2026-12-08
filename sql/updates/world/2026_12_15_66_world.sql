-- Azshara, Shattered Strand: Halo Drops (24436). The Airborne Priest drops in at the soldier, raises him and credits
-- the player who fired the flare.
-- Section B4, dossier C3-fishgut-strand (24436 claims 3-6). Ships with src/server/scripts/Kalimdor/zone_azshara_b4.cpp
-- (npc_azshara_airborne_priest, spell_azshara_summon_airborne_priest; the descent is the one the Dozercism priest uses).
-- Sanctified Flaregun 49679 -> 69624 Summon Airborne Priest 36937 -> 69640 Resurrection on a Wounded Soldier 36922.
--
-- 1. Where he lands. 69624 effect 0 is "in front of a nearby entry" and effect 1 a dummy on a nearby entry, both with
--    no condition, so the core took the nearest object of any kind. Now, for both effects (SourceGroup 3): a Wounded
--    Soldier that is still down (114371 Permanent Feign Death). The SpellScript refuses the cast when there is none
--    within range (the core would summon at the caster) and lifts the summon point; the priest lands that much lower,
--    on the soldier's floor.
-- 2. Whom he raises. 69640 (already limited to 36922) gets the same "still down" test, so a second priest does not
--    raise a soldier again during the 5 s it stands before it despawns.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69624;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 69640 AND `ConditionTypeOrReference` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,69624,0,0,31,0,3,36922,0,0,0,0,'','Summon Airborne Priest lands at a Wounded Soldier'),
(13,3,69624,0,0,1,0,114371,0,0,0,0,0,'','Summon Airborne Priest: the soldier is still down (Permanent Feign Death)'),
(13,1,69640,0,0,1,0,114371,0,0,0,0,0,'','Resurrection: the soldier is still down (Permanent Feign Death)');
DELETE FROM `spell_script_names` WHERE `spell_id` = 69624;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (69624,'spell_azshara_summon_airborne_priest');

-- 3. Credit. The soldier credited every player within 30 yd, grouped or not; the sources describe one player calling
--    priests for his own eight soldiers and say nothing about groups. Now the soldier tells the priest that raised it
--    (the spell's caster) and the priest credits its summoner and, as for any event credit, his group in reward
--    distance (ours).
--    The raised soldier runs off (wiki: "The Wounded Soldier then runs off"): the priest's script sends him, 1 s after
--    he stands, 20 yd toward Sergeant Hort's camp on a pathfound move along the ground; the despawn that was already
--    there hides him 5 s after the raise. Ours: the 1 s, the direction and the distance. No SmartAI row for it.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36922;
UPDATE `smart_scripts` SET `action_type` = 45, `action_param1` = 1, `action_param2` = 1, `action_param3` = 0,
  `target_type` = 7, `target_param1` = 0, `target_param2` = 0,
  `comment` = 'Wounded Soldier - Linked To Id 0 - Set Data 1 1 on the priest that raised it (credits its summoner and his group)'
WHERE `entryorguid` = 36922 AND `source_type` = 0 AND `id` = 1;

-- 4. The priest is scripted in C++: he comes down under a parachute (56093, wiki: "parachutes to the wounded
--    soldier"), says a landing line (group 0), casts Resurrection, says an after
--    line (group 1) once the soldier is up - every time, it was a 20 % chance - and leaves 8 s after landing.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_airborne_priest' WHERE `entry` = 36937;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36937 AND `source_type` = 0;

-- 5. Four lines sat in the wrong group. Sourced: the two era lists (Wowhead 2010-12-12 replies [+9] "Upon landing" /
--    "After rezzing" and [+3] "Landing" / "After") have "Light is money, friend." and "Rez incoming!" on landing and
--    "Back to work!" and "You didn't even make it 20 more feet that time." after the revive.
UPDATE `creature_text` SET `Text` = 'Light is money, friend.', `BroadcastTextId` = 36801 WHERE `CreatureID` = 36937 AND `GroupID` = 0 AND `ID` = 6;
UPDATE `creature_text` SET `Text` = 'Rez incoming!', `BroadcastTextId` = 36802 WHERE `CreatureID` = 36937 AND `GroupID` = 0 AND `ID` = 7;
UPDATE `creature_text` SET `Text` = 'Back to work!', `BroadcastTextId` = 36805 WHERE `CreatureID` = 36937 AND `GroupID` = 1 AND `ID` = 1;
UPDATE `creature_text` SET `Text` = 'You didn''t even make it 20 more feet that time.', `BroadcastTextId` = 36809 WHERE `CreatureID` = 36937 AND `GroupID` = 1 AND `ID` = 2;

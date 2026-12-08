-- Azshara, Hand-me-downs (14469): the land mines of the Forlorn Ridge minefield throw you away from the mine.
-- Before: a player within 5 yd of Land Mine 195360 (trap: radius 5, spell 66789 Detonation, single use, respawn 300 s before this file)
-- made it cast Detonation through a faction-14 trigger at the mine: 9-11 damage and Safe Fall to every unit within
-- 7 yd, and the 5 s explosion bunny 35134. Nothing was knocked anywhere, so the minefield was a plain walk.
-- Sourced: warcraft.wiki.gg Hand-me-downs ("They only knock back and don't inflict any damage ... the knockback happens
-- along a line from the land mine to the player"); Wowhead 14469 2010-11-25 [+17] and replies, 2014-02-26 [+5],
-- 2013-05-09 [+1]. The spell is in the DBC: 69725 Land Mine Knockback = effect 0 KNOCK_BACK (speed 15 / height 22) on the
-- enemies within 7 yd of the caster, effect 1 298-402 damage on the same. Neither TDB names its caster.
-- Ours: how the two spells are joined, and the damage effect being switched off.
--
-- 1. The trigger that casts Detonation casts Land Mine Knockback right after it (linked spell on cast, Spell.cpp
--    Spell::cast), from the mine's spot: players and their pets within 7 yd (hostile to faction 14) fly away from the
--    mine. Naga and giants (faction 74, not hostile to faction 14) are not thrown. 66789 is cast by nothing else.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 66789 AND `spell_effect` = 69725;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(66789, 69725, 0, 'Azshara Land Mine: Detonation also casts Land Mine Knockback (14469)');

-- 2. Knockback only. Effect 1 (298-402 fire damage) would kill a level 10-12 player on the second mine, against the
--    sources (no damage; a pet bouncing "from one mine to another like a pinball"). It gets a target filter nothing
--    meets: only the explosion bunny 35134, which is not selectable and so never an enemy of the trigger.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69725;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 69725, 0, 0, 31, 0, 3, 35134, 0, 0, 0, 0, '', 'Land Mine Knockback: the damage effect selects nobody (knockback only, 14469)');

-- 3. The knockback starts no fight. Detonation never did (its damage is dealt in the name of the player who set the mine
--    off); the knockback is the trigger's own hostile spell and would put everyone it throws in combat with a trigger
--    that is gone 100 ms later, and send pets after it.
DELETE FROM `spell_custom_attribute` WHERE `spell` = 69725;
INSERT INTO `spell_custom_attribute` (`spell`, `attribute`, `comment`) VALUES
(69725, 'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE', 'Land Mine Knockback (Azshara, 14469)');

-- 4. A mine set off is back after two minutes, not five (ours: no source gives the timer; both TDBs have 120 s, their
--    import default). A path one player or one pet cleared stayed clear for five minutes for everyone behind him.
UPDATE `gameobject` SET `spawntimesecs` = 120 WHERE `id` = 195360;

-- 5. Detonation leaves the Dead Soldiers alone. Its 9-11 damage (effect 0) and Safe Fall (effect 1) take every unit
--    within 7 yd of the mine, in the name of the player who set it off, and 5 of the 23 Dead Soldiers 36756 lie that
--    close to a mine: the body was "attacked" by the player it should give its pack to (ours).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 66789;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 66789, 0, 0, 31, 0, 3, 36756, 0, 1, 0, 0, '', 'Land Mine Detonation: not the Dead Soldiers (14469)');

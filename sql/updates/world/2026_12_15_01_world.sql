-- Azshara, quest 14323 Absorbent: Vile Splashes dissolve toward the sponge and pay out when tagged; hand-in from the log.
-- Sourced: 2011-01-08 [+7] (+2 reply): Vile Splashes damaged before they are absorbed give XP and loot;
--          wiki Absorbent: they "dissolve toward you". DBC: 68419 Absorb Water Elemental Channel = eff0 aura 4 on
--          TARGET_UNIT_TARGET_ANY (the player, 2 s beam) + eff1 INSTAKILL on the caster (the splash). Nothing in mop uses it.
--          68419 is not channelled (AttributesEx 0x10000000 only, neither CHANNELED bit): the aura on the player
--          runs its 2 s although its caster dies in the same cast. 68413 Spongy! is not death persistent
--          (AttributesEx3 0) and the sponge 49168 applies it only when obtained (spelltrigger 5).
-- Ours: using 68419 for the dissolve (DBC id block 68411-68419 is the design); 68412 cast triggered so a splash busy
--       casting Water Bolt still pays out; NO_PLAYER_DAMAGE_REQ so one tagging hit is enough (core needs 50 % player
--       damage otherwise, Creature.h:548; the comments say one Moonfire/auto-shot sufficed); an absorbed splash nobody
--       damaged leaves no corpse (npc_azshara_vile_splash, zone_azshara_b1.cpp: gone 2.5 s after it dies; a tagged one
--       stays to be looted); with 20 droplets in the bags the pulse takes no more splashes; Spongy! comes back after a
--       death (spell_area).
-- 1) 68411 (Spongy! pulse, UNIT_DEST_AREA_ENTRY r20) hits only Vile Splashes, and none once the player (the caster)
--    carries 20 droplets (item 49172 maxcount 20): each further pulse would kill every splash in 20 yd for nothing and
--    show a "cannot carry more" error.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=68411;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
 `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`)
VALUES (13,1,68411,0,0,31,0,3,36131,0,0,0,0,'','Absorb Water Elemental - target Vile Splash only'),
(13,1,68411,0,0,2,1,49172,20,0,1,0,0,'','Absorb Water Elemental - caster carries fewer than 20 Simmering Water Droplets');
-- 2) Vile Splash: credit triggered, then dissolve (self-instakill via 68419) instead of a silent despawn.
DELETE FROM `smart_scripts` WHERE `entryorguid`=36131 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36131,0,0,1,8,0,100,0,68411,0,0,0,0,11,68412,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Vile Splash - On Spellhit Absorb Water Elemental - Cast Absorb Water Elemental Credit on Invoker (triggered)'),
(36131,0,1,0,61,0,100,0,0,0,0,0,0,11,68419,3,0,0,0,0,7,0,0,0,0,0,0,0,0,'Vile Splash - Linked - Cast Absorb Water Elemental Channel on Invoker (dissolve + self-kill)');
-- 3) one tagging hit earns the kill reward (comments 2011-01-08). flags_extra was 0; 0x00400000 = NO_PLAYER_DAMAGE_REQ.
UPDATE `creature_template` SET `flags_extra`=4194304, `AIName`='SmartAI', `ScriptName`='npc_azshara_vile_splash' WHERE `entry`=36131;
-- 4) Handed in from the quest log at 20 droplets, Full of Hot Water 14324 offered in place.
-- Sourced: both TDBs Flags 65536 (mop 0); wiki Absorbent / Full_of_Hot_Water Notes. Ergll keeps both relations.
UPDATE `quest_template` SET `Flags`=65536 WHERE `ID`=14323;
-- 5) Spongy! 68413 (the 4 s pulse) is lost on death and nothing gives it back short of abandoning the quest. While
--    Absorbent is in the log (incomplete or complete: 1<<3 | 1<<1 = 10) it is cast again whenever the player's zone is
--    updated in Azshara (zone 16): on resurrection (Player::ResurrectPlayer -> UpdateZone), login, entering the zone.
--    The row also limits the aura to those states (SpellInfo::CheckLocation): it ends on leaving Azshara and returns
--    on coming back. Ours.
DELETE FROM `spell_area` WHERE `spell`=68413;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(68413,16,14323,0,0,0,2,1,10,0);

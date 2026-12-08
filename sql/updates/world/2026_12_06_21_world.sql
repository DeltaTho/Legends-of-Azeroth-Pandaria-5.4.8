-- Stranglethorn Vale (Cape), 26648 Our Mortal Enemies: the ninjas hidden until Dead-Eye's sight shows them (internal notes stranglethorn-vale
-- \dossiers\F1.md 26648 and brief E2; plan S7 F1-48a / F1-48c, ship-together group G5 with the npc_dead_eye_mcgumm script).
-- Today 28 of the 44 Bloodsail Ninjas (those without a creature_addon row) are visible to everyone and the other 16 to nobody, and
-- the summoned Dead-Eye stands silent.
-- Sourced: the ninjas are invisible without Dead-Eye and seen once his flare is fired (comments 2010-11-25 [+42], 2013-08-25 [+20]);
-- Generic Quest Invisibility 1 81464 (type 7 / 100) and Dead-Eye's Intuition 81471 (area aura to his owner, detect type 7 / 1000,
-- 60 yd) from the DBC; his two lines (broadcast 43635 / 43634).
-- Ours: Dead-Eye does not fight; he leaves quietly on the player's death, at 100 yd, off the map or when the quest is abandoned.
-- The 16 ninja spawns with their own creature_addon rows already carry '91194 81464' (checked); the template addon covers the rest.

UPDATE `creature_template_addon` SET `auras`='91194 81464' WHERE `entry`=43553;

UPDATE `creature_template` SET `ScriptName`='npc_dead_eye_mcgumm', `AIName`='' WHERE `entry`=43557;
DELETE FROM `creature_text` WHERE `CreatureID`=43557;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43557,0,0,'Let''s take these ninjas out, boss.  I already see some of ''em up ahead.',12,0,100,0,0,0,0,43635,5,'"Dead-Eye" Drederick McGumm - summoned by the flare'),
(43557,1,0,'I should get going back to the Crimson Veil.  See you there.',12,0,100,0,0,0,0,43634,5,'"Dead-Eye" Drederick McGumm - 15 ninjas down');

-- [F1-48c] Dead-Eye's Intuition is never saved: a saved copy would block the flare gun (81490 excludes caster aura 81471) after a relog
-- that removed Dead-Eye. (Cast by Dead-Eye it is not the player's own aura and is not saved anyway; this covers the fallback where
-- the script gives it to the player.)
DELETE FROM `spell_custom_attribute` WHERE `spell`=81471 AND `attribute`='SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(81471,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Dead-Eye''s Intuition - Dead-Eye does not survive a relog');

-- [F1-48b] 26648 is handed in from the log in both TDBs - HELD for the user (gate\questions.md Q11, default keep): no comment mentions
-- a remote hand-in and the quest text says "Return to Dead-Eye on the Crimson Veil". Uncomment only if Q11 = remote.
-- UPDATE `quest_template` SET `Flags`=`Flags`|0x10000 WHERE `ID`=26648;

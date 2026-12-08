-- Stranglethorn Vale (Cape), 26633 Swabbing Duty: the swabbing round on the Riptide's deck (internal notes F1.md
-- 26633 and brief E1, with its [pass 2] pace; plan S7 F1-33a). Today the Swabbie's Mop casts a server-side spell with no script and
-- nothing happens; Duncan's paid option was the only way through.
-- Sourced: the mop -> controller -> stains -> credit skeleton (DBC 81358 / 81347 / 81349 / 81346 / 81353 / 81357, SummonProperties
-- 492 personal), the texts (broadcast 43603-43610 in the quest's block, Duncan's 50832), stains that grow and get red arrows and
-- vanish a few seconds after the click (comments 2010-11-28, 2010-12-03, 2010-12-31, 2011-01-05, 2011-01-17, 2014-01-04), the mops'
-- 120 s respawn (both TDBs; 300 here).
-- Ours (plan question Q8, the gentler pace): one stain at 3 s, one every 8 s to 30 s, two every 10 s to 75 s, one every 5 s after;
-- at most 6; arrow (81355, inferred from its id and visual) at 10 s, warning at 20 s, ruined at 25 s; stain scale 1 -> 2; 16 stain
-- spots on the main deck; off the deck (30 yd / below z 9.5) = ruined; no carry-over between mops; Duncan's line on each failure
-- (TextRange personal). The C++ is zone_cape_of_stranglethorn.cpp. Duncan's option stays (its quest gate is S2's F1-33b).

-- The mop: GameObjectAI gate (quest in progress, no round running), its server-side spell starts the round; respawn as both TDBs
UPDATE `gameobject_template` SET `AIName`='', `ScriptName`='go_swabbies_mop' WHERE `entry`=204422;
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id`=204422;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (81358,81353);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(81358,'spell_swabbing_duty_mop'),
(81353,'spell_swabbing_duty_mop_stain');

-- Swabbing Duty Controller: invisible (trigger flag picks the invisible stalker model, not the rocket chicken), not selectable
UPDATE `creature_template` SET `ScriptName`='npc_swabbing_duty_controller', `AIName`='', `flags_extra`=128, `unit_flags`=33554434 WHERE `entry`=43512;
-- Deck Stain: click to swab (the clicker casts 81353 on the stain)
UPDATE `creature_template` SET `ScriptName`='npc_swabbing_duty_stain', `AIName`='', `npcflag`=16777216 WHERE `entry`=43511;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=43511;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(43511,81353,1,0);

-- Swabbing the Decks is the round's clock: a relog ends the round (the personal controller and stains leave with the player)
DELETE FROM `spell_custom_attribute` WHERE `spell`=81349 AND `attribute`='SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(81349,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Swabbing the Decks - the controller does not survive a relog');

-- The controller's lines, as boss whispers to the swabber (type 42), and Duncan's offer after a failure (personal say)
DELETE FROM `creature_text` WHERE `CreatureID`=43512;
DELETE FROM `creature_text` WHERE `CreatureID`=2545 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43512,0,0,'You have your mop, now look for stains to swab!',42,0,100,0,0,0,0,43610,0,'Swabbing Duty Controller - round starts'),
(43512,1,0,'You spot a stain on the deck!',42,0,100,0,0,0,0,43605,0,'Swabbing Duty Controller - first stain'),
(43512,2,0,'Two more stains appear!  Keep cleaning!',42,0,100,0,0,0,0,43606,0,'Swabbing Duty Controller - two at a time'),
(43512,3,0,'The stains are appearing more quickly now!',42,0,100,0,0,0,0,43607,0,'Swabbing Duty Controller - faster'),
(43512,4,0,'Don''t let stains sit for too long!',42,0,100,0,0,0,0,43603,0,'Swabbing Duty Controller - first red arrow'),
(43512,5,0,'A stain is about to ruin the deck!',42,0,100,0,0,0,0,43604,0,'Swabbing Duty Controller - a stain at 20 s'),
(43512,6,0,'The deck is ruined.  Pick up another mop and try again.',42,0,100,0,0,0,0,43608,0,'Swabbing Duty Controller - round failed'),
(2545,5,0,'Having some trouble there, sailor?  Need some help?',12,0,100,0,0,0,0,50832,5,'"Pretty Boy" Duncan - to a swabber who ruined the deck');

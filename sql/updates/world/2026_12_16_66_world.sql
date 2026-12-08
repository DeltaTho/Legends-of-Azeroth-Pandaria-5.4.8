-- Azshara, The Conquest of Azshara (24439): Commander Jarrodenus announces his Hadouken as he casts it.
-- Section C3, dossier C7-valormok-offensive (24439 claim 3).
-- Wowhead: "Commander Jarrodenus says: Haaadoouuu.... / Commander Jarrodenus yells: ...KEN!" (2010-11-29, 2010-11-26),
-- "the guy yells 'Hadou...' as he casts it, then 'KEN!' once it actually goes off" (2010-11-10), 2010-12-02.
-- Before (as both TDBs): both lines together on aggro, once per fight; Hadouken 81005 itself was cast in silence.
-- Now: line 0 (say) as the 3.5 s cast starts, line 1 (yell) when it goes off. 81005's effect 0 is a dummy aura on the
-- caster, so SMART_EVENT_SPELLHIT_TARGET fires for Jarrodenus himself when the cast completes and again when the missile
-- (20 yd/s) reaches the victim; the 5 s cooldown keeps it to one "KEN!" per cast. Hadouken interrupts a Flaming Dragon
-- Kick in progress (cast flag 1). He can still say the first half without casting when the cast fails for another reason
-- (the victim knocked out of line of sight but within 40 yd, Jarrodenus silenced or stunned): SmartAI has no event for
-- "cast started".
-- Timers (first cast when the victim is within 40 yd, then every 25-26 s) and the Flaming Dragon Kick row are unchanged.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36884;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36884 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36884,0,0,1,9,0,100,0,0,40,25000,26000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Commander Jarrodenus - Within 0-40 Range - Say Line 0 (Haaadoouuuu....)'),
(36884,0,1,0,61,0,100,0,0,0,0,0,0,11,81005,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Commander Jarrodenus - Linked - Cast ''Hadouken'''),
(36884,0,2,0,31,0,100,0,81005,0,5000,5000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Commander Jarrodenus - On Spellhit Target ''Hadouken'' - Say Line 1 (... KEN!!)'),
(36884,0,3,0,0,0,100,0,6000,7000,14000,21000,0,11,81014,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Commander Jarrodenus - In Combat - Cast ''Flaming Dragon Kick''');

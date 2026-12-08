-- Ashenvale (Horde) S3: R3 - a second Secret Signal Powder use while the player's Krokk is out summons no second Krokk.
-- OURS (orchestrator ruling R3; one comment says a second use despawned him - not built).
DELETE FROM `spell_script_names` WHERE `spell_id`=63942 AND `ScriptName`='spell_ashenvale_summon_krokk';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (63942,'spell_ashenvale_summon_krokk');

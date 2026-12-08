-- Supervisor Fizsprocket 3051 (quest 26180): no level-19 Deviate Viper on pull (dossier B F4).
-- Sourced: SmartAI id 0 casts 7973 'Summon Deviate Viper' (a Wailing Caverns snake, creature 5755 level 19) on aggro; both TDBs
-- carry that typo for 79733 'Commanding Shout', which the wiki's Abilities list and Wowhead's MoP abilities tab give
-- (Commanding Shout, Lantern Blaze, Motivate, Throw Lantern); 79733 in the 5.4.8 DBC = aura 230 max health +20 on allies in range.
-- Respawn 120 s as both TDBs (Wowhead 2011-12-30 [+2] "respawns under a minute").
-- Ours: nothing.
UPDATE `smart_scripts` SET `action_param1`=79733, `comment`='Supervisor Fizsprocket - On Aggro - Cast ''Commanding Shout'' (No Repeat)'
  WHERE `entryorguid`=3051 AND `source_type`=0 AND `id`=0 AND `action_type`=11;
UPDATE `creature` SET `spawntimesecs`=120 WHERE `guid`=262004 AND `id`=3051;

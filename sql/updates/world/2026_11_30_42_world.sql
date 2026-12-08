-- Ashenvale: quest enders as both TDBs and the quest log texts (dossier F, F-5 / F-6).
-- 25 Simmer Down Now: SpecialFlags 0 as both TDBs (mop's 2 left a group member without Tideress' killing blow looking for the
-- old gazebo trigger); Captain Tarkan is its only ender (Mastok Wrilehiss was the giver before 4.0.3).
-- 23 Ursangous's Paw ends at Tarkan only, 24 Shadumbra's Head at Captain Goggath only: Senani's rows are pre-Cataclysm leftovers.
UPDATE `quest_template_addon` SET `SpecialFlags`=`SpecialFlags`&~2 WHERE `ID`=25;
DELETE FROM `creature_questender` WHERE `id`=12737 AND `quest`=25;
DELETE FROM `creature_questender` WHERE `id`=12696 AND `quest` IN (23,24);

-- Ashenvale: 13880 Hot Lava - the Gift of the Earth fills the fissures (dossier F, F-3). Ships with zone_ashenvale_vehicles.cpp
-- (spell_hot_lava_gift_of_the_earth); never ship the lock without that script, or the quest cannot be done.
-- Until now the item did nothing (65115 is a bare DUMMY) and the fissures were clicked instead (mop had dropped the lock).
-- Sourced: the quest text ("Use the Gift of the Earth to fill 8 Lava Fissures"); TDB 4.4.2's lock 1835 on 195002 (no item opens
-- it: the fissure is not clickable) and its template addon flags 4 (mop's 36 adds GO_FLAG_NODESPAWN, which would keep a filled
-- fissure in place). Ours (in the script): one fissure per use, a filled fissure and its lava vanish until their respawn.
UPDATE `gameobject_template` SET `data0`=1835 WHERE `entry`=195002;
UPDATE `gameobject_template_addon` SET `flags`=4 WHERE `entry`=195002;
DELETE FROM `spell_script_names` WHERE `spell_id`=65115;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(65115,'spell_hot_lava_gift_of_the_earth');

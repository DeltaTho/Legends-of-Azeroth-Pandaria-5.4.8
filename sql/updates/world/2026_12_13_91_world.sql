-- Lost Isles, 25066 The Pride of Kezan: the Parachute 73429 (feather fall, no duration) goes once the player stands on the
-- ground or swims, and a player who logs in high in the air on map 648 gets it (walk LW6; ours). The C++ is
-- spell_lovolc_parachute and the PlayerScript lovolc_player_lost_isles_login in zone_lost_isles_volcano.cpp.
DELETE FROM `spell_script_names` WHERE `spell_id` = 73429;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73429, 'spell_lovolc_parachute');

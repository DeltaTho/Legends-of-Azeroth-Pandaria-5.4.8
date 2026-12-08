-- Goggle Boggle (26050): Professor Phizzlethorpe idles as Booty Bay (FactionTemplate 120, as the doctor, the captain and the first mate) instead of
-- 35 (friendly to all, never attackable). Sourced: faction 120 in TDB 4.4.2 and 12.1.0; Wowhead 2010-11-26 reply ("Professor Phizzlethorpe is allied
-- with Booty Bay"), 2011-07-02 (after his respawn "he was, indeed, yellow and not green"), 2012-06-21 (let him die, then "he will be killable for
-- Bloodsail rep"). What the player sees: a yellow (neutral) professor who still offers the quest; only a player at war with Booty Bay can attack him.
-- The escort is unchanged: npc_professor_phizzlethorpe sets faction 42 on accept (green, "Booty Bay" gone from the tooltip, as the 2008 replies
-- describe), keeps it through fights and evades (npc_escortAI::EnterEvadeMode does not restore it), and every end of the escort (done, failed by
-- distance or death) despawns him; npc_escortAI::JustAppeared restores the template faction, now 120, at his respawn.
UPDATE `creature_template` SET `faction` = 120 WHERE `entry` = 2768;

-- Kezan: Sister Goldskimmer buffs Power Word: Fortitude on players who pass in front of her (dossier KA, F-17, KA-17).
--
-- Mop: 34692 has neither AIName nor ScriptName; npc_sister_goldskimmer (zone_kezan.cpp) is registered but bound to nothing.
-- Sourced: Wowhead 2011-07-19 [+11]; TDB 4.4.2 / 12.1.0 SmartAI (OOC LoS 1-8 yd: cast 74973 Power Word: Fortitude + say 0).
-- The script does the same: a friendly player in front of her within 7 yd without 74973 -> Talk 0 (her eight lines,
-- BroadcastText 36722-36728) + cast 74973 (instant, so Spell::CheckRange returns early; range index 4). A new ScriptName in the DB needs a
-- worldserver restart.
UPDATE `creature_template` SET `ScriptName`='npc_sister_goldskimmer' WHERE `entry`=34692 AND `AIName`='';

-- Azshara: the Reprogrammed Shredder tells its pilot what the next quest switched on. Section A1, walk A1-gate B1.
-- Script player_azshara_shredder_bar in src/server/scripts/Kalimdor/zone_azshara_a1.cpp: it sends the shredder's
-- action bar again when 14129 / 14134 / 14135 / 14146 / 14155 is accepted, rewarded or abandoned in the seat (the bar's
-- conditions were read on boarding only, so Buzzsaw, the Grenade Launcher and Recharge never appeared for a pilot who
-- stayed seated, which is how the chain is played), and it sets the pilot down when Arborcide is handed in.
-- What the player sees: accepting Up a Tree in the seat puts Buzzsaw (1) and Fling Blade (2) on the bar with
-- "Shredder Blades Activated."; Defend the Gates! adds the Grenade Launcher with "Grenade Launcher Armed."; Arborcide
-- adds Recharge with "Emergency Power Reserves Online.". Handing in Arborcide ends the ride.
-- Sourced: the three broadcast texts (35398, 35416, 35443); the buttons per quest (quest texts, the source-21 rows);
-- Wowhead 14155 2011-11-18 [+3] (the shredder goes with the hand-in). Ours: the texts as a raid whisper from the
-- shredder to its pilot (no source shows their chat type).
-- Idempotent: DELETE + INSERT.
DELETE FROM `creature_text` WHERE `CreatureID` = 35129 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35129,0,0,'Shredder Blades Activated.',42,0,100,0,0,0,0,35398,0,'Reprogrammed Shredder - to its pilot on accepting 14135 Up a Tree'),
(35129,1,0,'Grenade Launcher Armed.',42,0,100,0,0,0,0,35416,0,'Reprogrammed Shredder - to its pilot on accepting 14146 Defend the Gates!'),
(35129,2,0,'Emergency Power Reserves Online.',42,0,100,0,0,0,0,35443,0,'Reprogrammed Shredder - to its pilot on accepting 14155 Arborcide');

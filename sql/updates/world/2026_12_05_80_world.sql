-- Stranglethorn Vale (S5, C-H / E-C2): Emerine Junis 43885 greets the player who summons her with Emerine's Telling-Sphere.
-- Sourced: Wowhead quotes "Hello again." / "You rang?" / "Need something?" = broadcast 44309-44311 (female text, Text1), right after
-- her rescue lines 44278-44283 (internal notes C.md M4). Ours: say, one of the three at random, heard by the
-- summoner only (TextRange 5). The C++ (npc_stranglethorn_emerine) says group 0 once she is visible.
DELETE FROM `creature_text` WHERE `CreatureID`=43885;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 43885,0,b.`ID`-44309,COALESCE(NULLIF(b.`Text`,''),b.`Text1`),12,0,100,0,0,0,0,b.`ID`,5,'Emerine Junis - greeting on summon'
FROM `broadcast_text` b WHERE b.`ID` IN (44309,44310,44311);
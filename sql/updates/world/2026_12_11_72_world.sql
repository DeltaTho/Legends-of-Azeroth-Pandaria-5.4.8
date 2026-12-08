-- Kezan KB-B3 (14122 The Great Bank Heist): a missed tool prompt says "Timed out!" (wiki The Great Bank Heist, Notes:
-- bossemote "Timed out!" (fail)). No broadcast text exists for it in mop_world: text sourced, row ours. Boss whisper to the
-- rider like the vault's other prompt lines (groups 5-11). Used by npc_first_bank_of_kezan_vault. Idempotent.
DELETE FROM `creature_text` WHERE `CreatureID`=35486 AND `GroupID`=12;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35486,12,0,'Timed out!',42,0,100,0,0,0,0,0,0,'First Bank of Kezan Vault - missed prompt (wiki)');

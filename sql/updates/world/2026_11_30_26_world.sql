-- Ashenvale (Horde) S3: Torek's Assault 6544 (dossier C 6544, R2).
-- Sourced (both TDBs): Torek groups 5 (aggro) and 6 (ambient), Duriel's yell, raiders idle while kneeling. The raiders join
-- through a small C++ AI (npc_splintertree_raider: follow Torek, fight with him, enrage at 30 % as their old SmartAI rows).
-- Torek's Assault 6544: data any rebuild needs (both TDBs): Torek groups 5 (aggro) and 6 (ambient before the raid),
-- Duriel's yell on arrival; raiders idle (both TDBs mt 0; mop wanders them while kneeling).
DELETE FROM `creature_text` WHERE (`CreatureID`=12858 AND `GroupID` IN (5,6)) OR `CreatureID`=12860;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(12858,5,0,'For the Horde!',12,0,100,0,0,0,0,8283,0,'Torek - aggro'),
(12858,6,0,'Steady, people.  We''ll raid soon enough.',12,0,100,0,0,0,0,8420,0,'Torek - ambient'),
(12858,6,1,'With luck, we''ll gain some good scars today.',12,0,100,0,0,0,0,8421,0,'Torek - ambient'),
(12858,6,2,'These woods make my tusks itch...',12,0,100,0,0,0,0,8422,0,'Torek - ambient'),
(12858,6,3,'They say Duriel is a fierce night elf.  It''ll be a good fight!',12,0,100,0,0,0,0,8423,0,'Torek - ambient'),
(12858,6,4,'We''ll be notching our axes after this.',12,0,100,0,0,0,0,8424,0,'Torek - ambient'),
(12858,6,5,'Stay calm, people.  We don''t want to give away our position.',12,0,100,0,0,0,0,8425,0,'Torek - ambient'),
(12860,0,0,'Who dares attack the Silverwing Outpost?!?',14,0,100,15,0,0,0,8279,0,'Duriel Moonfire - summoned');
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `id`=12859 AND `guid` IN (238706,238707,238708);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_splintertree_raider' WHERE `entry`=12859;
DELETE FROM `smart_scripts` WHERE `entryorguid`=12859 AND `source_type`=0;

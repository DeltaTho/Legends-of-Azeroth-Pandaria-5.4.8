-- Kezan KB-B2 review round 1 (14126 Life Savings).
-- W1: "Okay, Sassy, I'm ready to go." (menu 12493 option 0) is shared by both 34668 copies visible during 14126: HQ 375608 and
-- the yacht 230565. Since world 2026_12_11_71 the option starts the drive, which must start only from HQ: the option shows only
-- on the HQ copy (ConditionTarget 1 = the gossip creature). The yacht Sassy keeps her text, without the option (the player is
-- already on the deck). npc_life_savings_hot_rod also refuses a car summoned more than 60 yd from the HQ Sassy.
-- W2: Sassy's ride lines have broadcast texts (BroadcastText 37256-37259, Text1 = female; TDB 12.1 broadcast_text_duration
-- rows): sourced, not ours. 37256 "Hang on! I'm putting the pedal to the metal!!!" is added (group 3, said as the car sets off).
-- Idempotent.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12493 AND `SourceEntry`=0 AND `ConditionTypeOrReference`=31;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12493,0,0,0,31,1,3,34668,375608,0,0,0,'','Sassy Hardwrench: the Life Savings drive starts only from her copy outside KTC Headquarters');

DELETE FROM `creature_text` WHERE `CreatureID`=37680 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37680,0,0,'We''ll have to go around.',12,0,100,0,0,0,0,37257,5,'Sassy Hardwrench (Hot Rod) - Life Savings ride, the Kaja''Cola balloon'),
(37680,1,0,'OUT OF THE WAY!',14,0,100,0,0,0,0,37258,5,'Sassy Hardwrench (Hot Rod) - Life Savings ride'),
(37680,2,0,'Here we are, safe and... OH NO! We''ve been double-crossed!',12,0,100,0,0,0,0,37259,5,'Sassy Hardwrench (Hot Rod) - Life Savings ride, on the deck'),
(37680,3,0,'Hang on! I''m putting the pedal to the metal!!!',12,0,100,0,0,0,0,37256,5,'Sassy Hardwrench (Hot Rod) - Life Savings ride, setting off');

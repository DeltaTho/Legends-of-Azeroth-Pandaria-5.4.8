-- 26016 Orders from Base Camp: removed in patch 5.0.4 (the starter item 56474 stopped dropping from Marshal Paltrow 41937;
-- Wowhead comments 2012-09 .. 2013-08, GM answer "the quest is no longer available in the game"). House rule: removed patch
-- content goes behind a disabled game_event, never deleted. The drop is conditioned on new event 122 (never active).
-- Turning the event on restores the Cataclysm behaviour (quest kept intact; Krom'gar 41023 still ends it).
-- Event id 122 is free on every local branch (2026-11-22). Test sheet: 26016 is no longer offered (Paltrow drops no Orders).
DELETE FROM `game_event` WHERE `eventEntry`=122;
INSERT INTO `game_event` (`eventEntry`,`start_time`,`end_time`,`occurence`,`length`,`holiday`,`holidayStage`,`description`,`world_event`,`ScriptName`,`announce`,`world_state`) VALUES
(122,'2010-12-07 00:00:00','2012-08-28 00:00:00',5184000,2592000,0,0,'Retired (patch 5.0.4): Orders from Base Camp drop (Stonetalon)',0,'',2,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceGroup`=41937 AND `SourceEntry`=56474;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(1,41937,56474,0,0,12,0,122,0,0,0,0,0,'','Orders from Base Camp drops only while retired event 122 is active');

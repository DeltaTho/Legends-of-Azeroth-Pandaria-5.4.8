-- Azshara, In The Face! (14472) and Profitability Scouting (24452): quest data. The gates of both quests are section
-- E's (PrevQuestID and the source-19 conditions).

-- 1. 24452: accepting puts the player in stealth. warcraft.wiki.gg Profitability Scouting, Notes: "Accepting the quest
--    puts the player in stealth. Should something happen to break stealth, use the Stealth Field Generator". The
--    quest handler casts SourceSpellID on the player at accept (triggered). 69744 can only be cast in Forlorn Ridge
--    and the Ruins of Eldarath (its area group), so accepting from the Bilgewater Harbor copy of Molotov gives no
--    stealth and no error. Ours: taking the wiki note as the mechanism (both TDBs have 0 here).
UPDATE `quest_template_addon` SET `SourceSpellID` = 69744 WHERE `ID` = 24452;

-- 2. Progress texts (wiki Progress sections; 24452 also Wowhead 2013-05-06 [+3]). Neither TDB has the rows.
DELETE FROM `quest_request_items` WHERE `ID` IN (14472, 24452);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(14472,0,0,'Sweet little piece of goblin technology, that thing is.',0),
(24452,0,0,'Our stealth field generator has the same acronym as our rocket launcher. Probably poor planning on our part.',0);

-- 3. The SFG 69743 fires only at an Enslaved Son of Arkkoroc 36868 (item 49700 tooltip: "Propels a rocket into the
--    face of an Enslaved Son of Arkkoroc"; Wowhead 14472 2011-05-28 [+4] "Invalid Target"). The rocket is one shot, so
--    without this it could be spent on a naga. A failed explicit-target condition gives "Invalid target" and keeps
--    the item.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 69743;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,
  `ScriptName`,`Comment`) VALUES
(17,0,69743,0,0,31,1,3,36868,0,0,0,0,'','SFG - the target must be an Enslaved Son of Arkkoroc');

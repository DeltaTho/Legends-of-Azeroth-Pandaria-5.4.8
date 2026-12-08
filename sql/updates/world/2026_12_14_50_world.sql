-- Azshara, Lake Mennar: A Thousand Stories in the Sand (14201) and Survey the Lakeshore (14202) open only after
-- Private Chat (24453) is rewarded.
-- Sourced: Wowhead quest 14201 2010-11-26 [+4] and its [+5] reply ("It only requires Private Chat"); quest 14202
-- 2010-12-31 [+7] and [+1] (both pop up when Private Chat is turned in to Worcester, Clubnik beside him); quest 24453
-- 2011-11-06 [+6]; the Wowhead guide on 24453 ("Completing this quest opens up Survey the Lakeshore and A Thousand
-- Stories in the Sand"). Both TDBs leave PrevQuestID 0: a server-side gate nobody sniffed.
-- 24453, 14201 and 14202 share AllowableRaces 33555378 (Horde), so a plain PrevQuestID is enough.
UPDATE `quest_template_addon` SET `PrevQuestID` = 24453 WHERE `ID` IN (14201, 14202);

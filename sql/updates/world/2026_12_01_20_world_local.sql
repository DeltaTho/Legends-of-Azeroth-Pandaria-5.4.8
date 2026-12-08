-- Stonetalon Mountains (Horde), scope C: the Deep Reaches quests come as a set of three, 26048 needs all three.
-- Sourced: comment 2010-11-26 [+8] (three quests picked up at once in the mine), 26046's completion text ("Get the parts,
-- kill the elementals and rescue the peons..."), 26048 comments 2011-01-14 [+7] (GM: 26046 and 26047 are its prerequisites)
-- and 2011-11-06 [+5]; Wowhead MoP Classic lists 26046 / 26047 in no series. Both TDBs: 26046 / 26047 have no addon row,
-- 26048 PrevQuestID 0 (no gate at all). Ours: the all-of gate through NextQuestID + negative ExclusiveGroup.
UPDATE `quest_template_addon` SET `PrevQuestID`=26044, `NextQuestID`=26048, `ExclusiveGroup`=-26045 WHERE `ID` IN (26045,26046,26047);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=26048;

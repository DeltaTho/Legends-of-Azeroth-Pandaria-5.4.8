-- Azshara, southern coast and Northern Rocketway: quest order.
-- 1. Investigating the Sea Shrine (14267) and To Gut a Fish (14262) follow Mortar the Point (14258); the two are
--    parallel (neither gates the other). Sourced: wiki Investigating_the_Sea_Shrine and To_Gut_a_Fish
--    "previous = Mortar the Point", wiki Mortar_the_Point "next = To Gut a Fish, Investigating the Sea Shrine", Wowhead
--    quest 14267 2013-02-03 [+11], 14258's completion text ("With my mortars re-supplied, I can help you as you assault
--    the naga").
-- 2. Ice Cold (14261) follows Turning the Tables (14391). Sourced: wiki Ice_Cold "previous = Turning the Tables", wiki
--    Turning_the_Tables "next = Fade to Black / Ice Cold / Pro-liberation", Wowhead quest 14261 2011-01-20 reply [+3],
--    quest 14297 2011-05-21 [+12]. Feno 37064 has no phase (here and in both TDBs), so the quest gate is the only gate.
--    Farewell, Minnow (14392) has a condition on 14261 that relies on this row.
INSERT INTO `quest_template_addon` (`ID`, `PrevQuestID`) VALUES
(14267, 14258),
(14262, 14258),
(14261, 14391)
ON DUPLICATE KEY UPDATE `PrevQuestID` = VALUES(`PrevQuestID`);

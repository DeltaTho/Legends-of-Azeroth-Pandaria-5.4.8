-- Cape of Stranglethorn: Chabal (26495) is offered only after There's Somebody Out There Who Wants It (26493).
--
-- Sourced (pending user question Q12, default yes): comment 26495 2014-09-05 [+10] - Sassy offers Chabal only after 26487 and
-- 26450, then 26493. Neither TDB has the prerequisite. Pairs with S2's E2-F10 (26494 after 26493, same comment), so Jasper and
-- Chabal open together. The Alliance mirror 26808 already needs 26819 (mop and both TDBs).
UPDATE `quest_template_addon` SET `PrevQuestID` = 26493 WHERE `ID` = 26495;

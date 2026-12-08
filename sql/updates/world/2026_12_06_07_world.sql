-- Cape of Stranglethorn, Zanzil's Secret (26533 H / 26815 A): the hand-in texts as both TDBs.
--
-- Sourced (TDB 4.4.2 and 12.1.0 quest_offer_reward / quest_request_items): mop's reward texts lost the opening stage direction
-- "<Jasper / Dask carefully analyzes the strange compound.>" and 26533's request text its paragraph break. The turn-in line
-- "Excellent... you're not a zombie yet." (comment 2011-04-25 [+5]) is the request text, present in both.
UPDATE `quest_offer_reward` SET `RewardText` = '<Jasper carefully analyzes the strange compound.>$b$bThis mixture is... I don''t understand it.  Perhaps we need to run some clinical trials.' WHERE `ID` = 26533;
UPDATE `quest_offer_reward` SET `RewardText` = '<Dask carefully analyzes the strange compound.>$b$bThis mixture is... PERFECT!  Let''s see what it does to your potentially-titan artifact here!' WHERE `ID` = 26815;
UPDATE `quest_request_items` SET `CompletionText` = 'Excellent... you''re not a zombie yet.  That''s good.$b$bOh, umm... nothing.  It''s just that... that was a potential risk.  Did I forget to warn you?' WHERE `ID` = 26533;

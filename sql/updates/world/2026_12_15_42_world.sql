-- Azshara, Easy is Boring (14390): the conversation with the Spirit of Azuregos, and Anara's greeting.
-- npc_text 15085-15097 (gossip menus 10862-10874 of Spirit of Azuregos 36436 and Anara 37040) were "Missing npc_text"
-- placeholders with BroadcastTextID0 0; QueryHandler then sends broadcast text 1, so every page of the dialogue showed
-- a generic line. The option texts (broadcast 36857..36877, odd ids) were already wired and chained.
-- Sourced: his replies are the even ids 36858..36878 of the same block and 36892 is the opening page; wording checked
-- against Wowhead 14390 2010-11-26 [+53] and its reply (the intro "You seek Azuregos? Bane of the Bitter Reaches? ...").
-- 36895 is Anara's "Do not worry, young one. ... This one is on me" (same thread).
-- OURS: 36895 as her one, unconditional greeting (it is the only Azshara line of hers; only a ghost can see her).
UPDATE `npc_text` SET `Probability0` = 1, `BroadcastTextID0` = CASE `ID`
  WHEN 15085 THEN 36892 WHEN 15086 THEN 36858 WHEN 15087 THEN 36860 WHEN 15088 THEN 36862 WHEN 15089 THEN 36864
  WHEN 15090 THEN 36866 WHEN 15091 THEN 36868 WHEN 15092 THEN 36870 WHEN 15093 THEN 36872 WHEN 15094 THEN 36874
  WHEN 15095 THEN 36876 WHEN 15096 THEN 36878 WHEN 15097 THEN 36895 END
WHERE `ID` BETWEEN 15085 AND 15097;

-- Anara's line exists in broadcast text 36895 in the female slot only (Text1; the male Text is empty). The client is sent
-- the broadcast id alone (QueryHandler) and picks the slot by the sex of her model, so nothing here can fill the other
-- slot for it; the row's own two texts are set to the line so that the server's copy says what she says.
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID` = 36895
SET n.`text0_0` = b.`Text1`, n.`text0_1` = b.`Text1`
WHERE n.`ID` = 15097;

-- Sergeant Zelks 36895 (menu 10881, npc_text 15113) and Ace 49875 (menu 12671, npc_text 17817) greeted with the
-- placeholder "Missing npc_text" (BroadcastTextID0 0).
-- INFERRED, NOT SOURCED: no source states either greeting (Wowhead NPC pages and comments, TCPP and both TDBs have no
-- gossip text for them). Both are picked from the order of the broadcast_text ids around their neighbours:
--   Zelks: npc_text 15110 -> 36938, 15111 -> 36939, 15112 -> 36941, 15117 -> 36967; 36942 / 36943 are Xylem's portal
--          option and reply, so the one unused greeting between is 36944 (goblin sergeant talk). Confidence medium.
--   Ace:   17815 -> 50690, 17816 -> 50695, 17818 -> 50707; the unused greeting in 50696..50706 is 50704, and 50705 is
--          the player's reply "Heya, Ace. Remember ... Lost Isles". Confidence medium-high.
-- To revert: text 'Missing npc_text', BroadcastTextID0 0, Probability0 0.
UPDATE `npc_text` SET
  `text0_0` = 'With the price they''re getting on this operation, I''m hoping for a nice hefty profit sharing check. They better not shortchange us again.',
  `text0_1` = 'With the price they''re getting on this operation, I''m hoping for a nice hefty profit sharing check. They better not shortchange us again.',
  `BroadcastTextID0` = 36944, `Probability0` = 1
WHERE `ID` = 15113;
UPDATE `npc_text` SET
  `text0_0` = 'Heya, $g champ : lady;. What''s shakin''?',
  `text0_1` = 'Heya, $g champ : lady;. What''s shakin''?',
  `BroadcastTextID0` = 50704, `Probability0` = 1
WHERE `ID` = 17817;

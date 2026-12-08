-- Twilight Highlands mobilization (26294, 26324, 26337): quest givers neither TDB has.
--
-- Sourced (creature_queststarter of TDB 4.4.2 and 12.1.0, Wowhead MoP Classic "Start:" lines):
--   26294 Weapons of Mass Dysfunction: Foreman Glibbs 42672 only. mop also had Garrosh 39605, who ends it.
--   26324 Where Is My Warfleet?: Garrosh 39605 (12.1.0 also his successor 86832). mop also had Warlord Krogg 42641, who
--     ends it: the quest could be taken and handed in at Krogg without ever hearing Garrosh's order.
--   26337 Beating the Market: no creature starter; "Start: Foebreaker Blueprints" (gameobject 204050, guid 163184, kept).
--     mop also had Krogg, so the errand could be taken without going to the Foebreaker at all.
-- Each quest keeps a giver in every state: Glibbs offers 26294 at 26293's turn-in (RewardNextQuest) and from his own
-- starter row, Garrosh 26324 at 26294's turn-in, the blueprints 26337 at 26335's turn-in.

DELETE FROM `creature_queststarter`
WHERE (`id` = 39605 AND `quest` = 26294)
   OR (`id` = 42641 AND `quest` IN (26324, 26337));

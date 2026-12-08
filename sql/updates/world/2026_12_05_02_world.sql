-- Northern Stranglethorn (Horde): quest givers and order of the Grom'gol breadcrumbs and Nezzliok.
--
-- Sourced:
-- - Northern Stranglethorn: The Fallen Empire 26417 is given by Bort in Orgrimmar and ends at Commander Aggro'gosh 2464; both
--   TDBs have Aggro'gosh as its ender only. mop also let him offer it, so a player at Grom'gol took the breadcrumb from its own
--   ender and handed it in on the spot.
-- - Saving Yenniku 26305 is offered by Kin'weelay 2519 at Bambala (both TDBs); mop also had Nimboya 2497, its ender.
-- - Warchief's Command: Northern Stranglethorn Vale! 28688 and 26417 are alternative breadcrumbs: both TDBs ExclusiveGroup 26417;
--   comment on 28688 2011-04-23 [+3] "if you completed 26417 ... unable to complete this one". A positive group = only one of
--   them (taken or done). Raptor Risk 26278 still needs either one rewarded (NextQuestID on both).
-- - Speaking with Nezzliok 26301 follows Nezzliok Will Know 26300 (wiki "Previous"; its text "You have bested me and bound my
--   spirit"). Neither TDB has the link, so the Bubbling Cauldron offered it to every Horde player.
-- Ours: nothing. (Both TDBs also give 28688 PrevQuestID 26416, which would hide the board quest from anyone who never met
-- Cromula; not adopted: Wowhead lists the board as an independent start.)
DELETE FROM `creature_queststarter` WHERE (`id`=2464 AND `quest`=26417) OR (`id`=2497 AND `quest`=26305);
INSERT INTO `quest_template_addon` (`ID`,`ExclusiveGroup`) VALUES (28688,26417),(26417,26417)
  ON DUPLICATE KEY UPDATE `ExclusiveGroup`=26417;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (26301,26300)
  ON DUPLICATE KEY UPDATE `PrevQuestID`=26300;

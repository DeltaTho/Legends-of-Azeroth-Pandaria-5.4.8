-- Lost Isles: Gyrochoppa Keys only from the mobs by the gyrochoppa (dossier L2 F16, 14241 Get to the Gyrochoppa!).
--
-- Seven mobs of the second island carried a 0.002-0.019 % key row (38187 38360 38644 38696 39193 39354 39376); 14241 can no
-- longer be in the log there. The SI:7 Operative 36103 and the Gyrochoppa Pilot 36129 keep theirs. Hygiene, no visible effect.
DELETE FROM `creature_loot_template` WHERE `item` = 49424 AND `entry` IN (38187, 38360, 38644, 38696, 39193, 39354, 39376);

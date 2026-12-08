-- Stranglethorn Vale (Cape), 26822 / 26493: fourteen doubled basilisks in and below the Ironjaw mine
-- (internal notes E2.md F13; plan S2).
-- 14 same-entry pairs within 3 yd (12 Ironjaw 1551, 2 Thrashtail 1550); the copy farther from a TDB spawn goes, incl. 184637, the only
-- moving one, with its addon row and path. Leaves 1550 x16, 1551 x20 (both TDBs 13 / 13): the quests keep more targets than retail.
-- Checked: each deleted spawn keeps a twin of the same entry 0.1-2.9 yd away; none is in a pool, formation or per-guid SmartAI.

DELETE FROM `creature_addon` WHERE `guid` IN (183401,184500,183398,184633,183615,183649,183663,183664,183672,183929,184071,183679,184637,183901);
DELETE FROM `waypoint_data` WHERE `id`=184637;
DELETE FROM `creature` WHERE `guid` IN (183401,184500,183398,184633,183615,183649,183663,183664,183672,183929,184071,183679,184637,183901) AND `id` IN (1550,1551);

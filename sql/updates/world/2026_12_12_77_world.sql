-- Lost Isles (LI-Q2, walk LW5): only a shaman's own captive is freed.
-- The 13 wandering Oomlot Shamans 38574 hold no captive (the 25 static pairs are 38644 + 38643, one captive within 10 yd
-- of each 38644); 4 of them pass within 10 yd of a pair, and one dying there freed a captive whose own shaman still stood.
-- 38574 no longer frees anyone (its kill credit, SAI 0, stays). Ours, as in 56 / 73.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38574 AND `source_type` = 0 AND `id` IN (202, 205);

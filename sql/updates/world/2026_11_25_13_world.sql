-- Single quest targets of Arathi Highlands (Alliance) respawn in 2 minutes: Marez Cowl 2783 (Wanted! Marez Cowl), Otto 2599 and
-- Lord Falconcrest 2597 (Wanted! Otto and Falconcrest), Kor'gresh Coldrage 2793 (Wand over Fist), Apothecary Jorell 2733 (Kinelory
-- Strikes). Sourced: TDB 4.4.2 and 12.1.0, spawntimesecs 120 on each; mop 300. Same evidence as section B used for Fozruk.
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `guid` IN (161147, 161155, 161156, 161269, 161328) AND `id` IN (2783, 2599, 2597, 2793, 2733);

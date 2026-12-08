-- Stranglethorn Vale: the level-85 Zul'Gurub prelude actors only for players on the prelude (H-P; pending Q16, default ship).
--
-- 224 spawns of 41 prelude entries (QuestSortID -380, Rise of the Zandalari, level 83-90) stand in phase 1 (or 65535) across the
-- levelling zone: Grom'gol (a second Aggro'gosh 52996, a second Thysta 53008, 17 grunts 53000/51917, Bloodfury 52406, and 20
-- War-Seekers 53165 in game_event 29 every evening, hostile to both factions), the Rebel Camp (a second Doren 52410, a second
-- Stillair 52753, 8 level-85 watchmen 52404, Generic Bunny 52426), Bambala (poisoned doubles 53440-53445 with a vehicle-stun
-- spellclick, headhunters 52978/52982/52980/51521, 53569), outdoor Zul'Gurub (52406/53165/53166), Lake Nazferiti (56 Jungle
-- Serpents 52224), Fort Livingston (52223/51533/52281), the Kurzen ridge (Mauti 52349/52372, 52371, 52374, Grent 52346),
-- Hardwrench / the Digsite (51823/51534/52763/52870/53010/53011/53078) and Vol'jin 52767 in Booty Bay.
-- Sourced: wiki "Bwemba's Spirit" (4.1.0, live in 5.4.8: "Most of Stranglethorn Vale ... will be phased" during the series);
-- Wowhead comments on 674 / 677 / Pogeyan / 871 (2011): retail phased the prelude layer for prelude players only.
--
-- Rule (ours, the least change): phaseMask 8 for those spawns; phase_definitions with mask 9 (1|8) for a player who has turned in
-- Bwemba's Spirit (29100 A / 29219 H) and not yet Making Contact (29152 A / 29250 H). Conditions source 25, type 8 only (the
-- phase manager re-checks only quest condition types on a quest change). Each faction's pair is one ElseGroup; the core's
-- CONDITION_QUESTREWARDED fails both rows of the other faction's group (AllowableRaces check, ConditionMgr.cpp:239-245).
-- Three zones, because the phase manager keys definitions by the player's ZONE (Map::GetZoneAndAreaId: the area's parent):
-- subzones of Northern Stranglethorn give 33, subzones of the Cape give 5287, and the open areas 33 and 5287 themselves give
-- their parent 5339 (AreaTable). Grent 52346, 52371, 52372, 52374, 20 Jungle Serpents and 3 headhunters stand in such open areas (28 spawns, zoneId 5339),
-- so without the 5339 row a prelude player would lose the enders of 29114 / 29213 / 29231 / 29267 / 29268 there. (The plan named
-- only 33 and 5287; the 5339 row is our correction.)
--
-- Prelude players: mask 9 = what they see today (phase 1 + the actors) from the 29100/29219 turn-in to Making Contact; Vol'jin
-- (ender of Making Contact) stays visible until it is rewarded.
-- In practice nobody reaches the layer today: Bwemba's Spirit 29100 / 29219 needs credit 52930, whose only source (spell 97856)
-- nothing casts, and Follow That Cat 29118 / 29229 (no prerequisite; its branch Mauti -> Rebel Camp / Grom'gol -> Digsite ->
-- Making Contact ends at layer NPCs 52371 52374 52410 52753 52996 53008 53078 52767) has credit 52911 with no source either, so
-- that branch already stops at its first quest. When the prelude is repaired (Zul'Gurub pass), the definitions need ElseGroups for
-- 29118 / 29229 taken, complete or rewarded (each AND Making Contact not rewarded): internal notes _held.md.
-- With 29100 in the log: spell_area 59073 gives mask 2 in areas 100 / 5320 (zone 33) as today; in its Cape areas 1577 / 1741 /
-- 5408 the outside-the-attack definition (5287,2) adds 1|4 (mask 7: the levelling NPCs beside the mask-2 prelude copies, e.g. two
-- Colin Swifthammers; cosmetic, level-85 Alliance holding the uncompletable 29100 only); elsewhere the levelling world.
-- Levelling players: one Aggro'gosh / Doren / Thysta / Stillair, the levelling Bambala NPCs without the vehicle stun, no level-83/85
-- mobs at Grom'gol, the Rebel Camp, Fort Livingston, Lake Nazferiti or Hardwrench. Bwemba 52234 (starter) stays in phase 1.
DELETE FROM `phase_definitions` WHERE (`zoneId`=33 AND `entry`=1) OR (`zoneId`=5287 AND `entry`=3) OR (`zoneId`=5339 AND `entry`=1);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`terrainswapmap`,`worldMapArea`,`flags`,`comment`) VALUES
(33,1,9,0,0,0,0,'Northern Stranglethorn (subzones) - ZG prelude (29100/29219 rewarded, 29152/29250 not): phase 1+8'),
(5287,3,9,0,0,0,0,'Cape of Stranglethorn (subzones) - ZG prelude (29100/29219 rewarded, 29152/29250 not): phase 1+8'),
(5339,1,9,0,0,0,0,'Stranglethorn Vale (open jungle / coast: areas 33 and 5287 themselves) - ZG prelude (29100/29219 rewarded, 29152/29250 not): phase 1+8');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND ((`SourceGroup`=33 AND `SourceEntry`=1) OR (`SourceGroup`=5287 AND `SourceEntry`=3) OR (`SourceGroup`=5339 AND `SourceEntry`=1));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,33,1,0,0,8,0,29100,0,0,0,0,0,'','ZG prelude phase (A): Bwemba''s Spirit rewarded'),
(25,33,1,0,0,8,0,29152,0,0,1,0,0,'','ZG prelude phase (A): Making Contact not rewarded'),
(25,33,1,0,1,8,0,29219,0,0,0,0,0,'','ZG prelude phase (H): Bwemba''s Spirit rewarded'),
(25,33,1,0,1,8,0,29250,0,0,1,0,0,'','ZG prelude phase (H): Making Contact not rewarded'),
(25,5287,3,0,0,8,0,29100,0,0,0,0,0,'','ZG prelude phase (A): Bwemba''s Spirit rewarded'),
(25,5287,3,0,0,8,0,29152,0,0,1,0,0,'','ZG prelude phase (A): Making Contact not rewarded'),
(25,5287,3,0,1,8,0,29219,0,0,0,0,0,'','ZG prelude phase (H): Bwemba''s Spirit rewarded'),
(25,5287,3,0,1,8,0,29250,0,0,1,0,0,'','ZG prelude phase (H): Making Contact not rewarded'),
(25,5339,1,0,0,8,0,29100,0,0,0,0,0,'','ZG prelude phase (A): Bwemba''s Spirit rewarded'),
(25,5339,1,0,0,8,0,29152,0,0,1,0,0,'','ZG prelude phase (A): Making Contact not rewarded'),
(25,5339,1,0,1,8,0,29219,0,0,0,0,0,'','ZG prelude phase (H): Bwemba''s Spirit rewarded'),
(25,5339,1,0,1,8,0,29250,0,0,1,0,0,'','ZG prelude phase (H): Making Contact not rewarded');
-- The 224 spawns (guids read from mop_world 2026-11-23; all phaseMask 1 except the 20 War-Seekers 53165 at 65535).
UPDATE `creature` SET `phaseMask`=8 WHERE `id` IN (51521,51533,51534,51823,51917,52174,52223,52224,52225,52281,52291,52346,52349,52371,52372,52374,52404,52406,52410,52426,52753,52763,52767,52870,52978,52980,52982,52996,53000,53008,53010,53011,53078,53165,53166,53440,53441,53442,53444,53445,53569)
  AND `guid` IN (
  183854,300900,300901,300902,300903,300904,300905,300906,300907,300908,300910,300911,300912,300913,300914,300915,300916,300919,300920,300921,
  300922,300923,300924,300925,300926,300927,300928,300929,300930,300932,300933,300934,300935,300936,300937,300939,300940,300941,300942,300943,
  300944,300945,300946,300947,300948,300951,300952,300953,300954,300955,300956,300957,300958,300959,300960,300961,300962,300963,300964,300965,
  300966,300967,300969,300970,300971,300972,300973,300974,300975,300976,300977,300978,300979,300980,300981,300982,300983,300984,300985,300986,
  300987,300988,300989,300990,300991,300992,300993,300994,300995,300996,300997,300998,300999,301000,301001,301002,301003,301004,301005,301006,
  301007,301008,301009,301010,301011,301012,301013,301014,301015,301016,301017,301018,301019,301020,301021,301022,301023,301024,301025,301026,
  301027,301029,301030,301031,301032,301036,301037,301038,301039,301040,301041,301042,301043,301044,301045,301046,301047,301048,301049,301050,
  301051,301052,301053,301054,301055,301056,301057,301059,301060,301061,301062,301063,301064,301065,301066,301067,301068,301069,301070,301071,
  301072,301073,301074,301075,301076,301077,301078,301079,301080,301081,301082,301083,301084,301085,301086,301087,301088,301089,301090,301091,
  302702,302704,302761,302769,302811,302812,302813,302814,302815,302816,302817,302818,302819,307962,307963,307965,307966,307967,307968,307969,
  307970,307971,307972,307973,307974,307975,307977,307979,307981,307982,307983,307984,307985,307986,307987,307988,307989,307990,307991,317088,
  317089,317426,318997,318998);

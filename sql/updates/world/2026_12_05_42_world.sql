-- Stranglethorn Vale: one creature per spot (H-X).
--
-- Same entry, same phase and event, 0.0-1.2 yd apart, where both TDBs (12.1.0 = 4.4.2 here) have one:
-- Mosh'Ogg Shaman 679 x4 (mop 15, TDBs 8), Long-tailed Mole 48972, Roach 4076, Brashtide Raider 43716 317939 (0.3 yd from 317865,
-- the Booty Bay attack), Lord Sakrasis 2541 312919 (0.9 yd from the patrolling 91201, which stays).
-- Midsummer (event 1): a second full set of 23 celebrants / fire eaters / bonfire bunnies / bonfire (370208-370417) stands exactly
-- on the 352xxx set, both in event 1: two of everything during the festival. The second set goes with its event and addon rows.
-- Real pairs 1.5-3 yd apart on sniffed spots, or pairs the TDBs have too, stay (Sawblades, Hardwrench Guards, Bloodsail crews,
-- fire bunnies, bruisers, Dread Crew).
DELETE FROM `creature_addon` WHERE `guid` IN (183875,183876,183881,183884,184259,183290,317939,312919);
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((183875,679),(183876,679),(183881,679),(183884,679),(184259,48972),(183290,4076),(317939,43716),(312919,2541));
DELETE FROM `game_event_creature` WHERE `guid` IN (370208,370210,370211,370212,370222,370284,370285,370286,370288,370290,370291,370295,370296,370301,370374,370375,370376,370377,370403,370404,370405,370406,370417);
DELETE FROM `creature_addon` WHERE `guid` IN (370208,370210,370211,370212,370222,370284,370285,370286,370288,370290,370291,370295,370296,370301,370374,370375,370376,370377,370403,370404,370405,370406,370417);
DELETE FROM `creature` WHERE `guid` IN (370208,370210,370211,370212,370222,370284,370285,370286,370288,370290,370291,370295,370296,370301,370374,370375,370376,370377,370403,370404,370405,370406,370417)
  AND `id` IN (16781,16592,25962,25994,26355);

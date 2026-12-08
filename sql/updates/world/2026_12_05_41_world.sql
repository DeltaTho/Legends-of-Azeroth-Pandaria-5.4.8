-- Stranglethorn Vale: statics that are not spawns (H-D).
--
-- Sourced / verified:
-- - Zeppelin crew 25100-25106 (Hammerflange, Cutpipe, Spinshaft, Boltshine, Hatch, Cableclamp, Du'una): a map-0 copy of each
--   stands 76-100 yd up over the sea north of Grom'gol (area 104), 99-197 yd above the floor; the same seven ride the zeppelin
--   (transport map 590, guids 149045-149051). The map-0 copies go.
-- - Enraged Wyvern 9297 (Grom'gol, level 85): wiki "summoned by Wind Rider Masters when they are attacked".
-- - Jungle Panther 31636: wiki "summoned by King Bangalash when he is engaged in combat".
-- None has a pool, event, formation or guid SmartAI row [V].
DELETE FROM `creature_addon` WHERE `guid` IN (182965,182966,182968,182969,182971,182975,183321,300917,373749);
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((182965,25101),(182966,25104),(182968,25103),(182969,25100),(182971,25105),(182975,25102),(183321,25106),(300917,9297),(373749,31636));

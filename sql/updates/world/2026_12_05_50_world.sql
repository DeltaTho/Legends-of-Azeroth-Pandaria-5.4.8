-- Stranglethorn Vale: one gathering node or holiday prop per spot (H-G).
--
-- Six unpooled nodes stand on the spot of a pooled node of the same kind (two nodes at once there): Copper Vein 1731, Iron Deposit
-- 1735 x2, Tin Vein 1732, Stranglekelp 2045 x2; the pooled ones stay. Hallow's End: four props (hanging skull lights 180471 / 180472
-- x2, Apple Bob 180523) doubled at 0.00 yd on another copy in the same event: the doubles go with their event rows.
DELETE FROM `gameobject` WHERE (`guid`,`id`) IN ((184607,1731),(157402,1735),(185177,1735),(159827,1732),(184665,2045),(185759,2045));
DELETE FROM `game_event_gameobject` WHERE `guid` IN (101815,101852,101843,101827);
DELETE FROM `gameobject` WHERE (`guid`,`id`) IN ((101815,180471),(101852,180472),(101843,180472),(101827,180523));

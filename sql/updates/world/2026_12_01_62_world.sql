-- Stonetalon Mountains (Horde), S1 fix round 2 (coverage 1.15): Cliffwalker Post scene statics stand still, as _40 did for the
-- fire triggers. Portal from Orgrimmar 42127, Phasing Controller 42209, Krom'gar Enforcers 42105 / 42125 and the four Kor'kron
-- Honor Guards 42165 without a path wandered 3 yd (a drifting portal and controller). Neither TDB spawns them; ours: idle, as
-- every portal / bunny / guard post. The two 42165 on paths (311310 / 311312) are left alone; S4's scene uses its own summons.
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `id` IN (42127,42209,42105,42125,42165) AND `MovementType`=1;

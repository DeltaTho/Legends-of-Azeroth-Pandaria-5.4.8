-- Stonetalon Mountains (Horde), S1 fix round 2 (coverage 1.10 / 3.4): Grundig Darkcloud 11858 takes faction 2266 as both TDBs.
-- F1 (_50) moved the other Grimtotem kinds 11910 / 11911 / 11913 to 2266 (11912 already was); Grundig alone stayed 16, neutral to
-- the Krom'gar marauders 2265 standing 2-7 yd from his two spawns and to his own camp. 26067's text and comments have the
-- marauders battling the Grimtotem. 16 and 2266 are both hostile to Alliance and Horde players (hostile.py), so his use as the
-- Alliance giver of 25846-25851 is unchanged by this (that pass needs its Force Reaction 77521 design either way).
UPDATE `creature_template` SET `faction`=2266 WHERE `entry`=11858;

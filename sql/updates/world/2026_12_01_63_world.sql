-- Stonetalon Mountains (Horde), S1 fix round 2 (coverage 3.5): Gnome Pilots 35205 are cockpit props of the Gnomebot Pounders.
-- Both TDBs: the 35 pilots are separate statics 3.3 yd above each Pounder, NOT_SELECTABLE and idle (wander 0). mop had them
-- selectable and wandering 3 yd, so with the Pounders now fighting (_16) a pilot stays in the air as a hostile gnome.
-- NOT_SELECTABLE and idle as both TDBs; ours: IMMUNE_TO_PC | IMMUNE_TO_NPC as well, since 35205 (faction 875) is hostile to
-- Horde players and has no AI, and NOT_SELECTABLE alone would let an untargetable gnome start fights (CanStartAttack needs both
-- immunities to stay out).
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|0x2000000|0x100|0x200 WHERE `entry`=35205;
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `id`=35205 AND `MovementType`=1;

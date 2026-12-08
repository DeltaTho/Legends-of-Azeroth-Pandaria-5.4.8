-- Azshara, Shattered Strand: First Come, First Served (24437). The three claim spots stand empty until a flag is planted.
-- Section B4, dossier C3-fishgut-strand (24437 claim 4).
-- Three static Territorial Claim flags 201302 stood 2 yd from the credit bunnies 36951 / 36952 / 36953, inside the
-- blue halos (201386 Beach Side Real Estate, the spell focus of 69648), so every spot looked claimed already. The flag
-- is what 69648 puts down at each cast (SUMMON_OBJECT_WILD 201302).
-- Sourced: Wowhead 2010-11-30 [+9] describes only the halo at an unclaimed spot; neither TDB spawns a flag there
-- (their one 201302 is guid 170688 at 3397.5,-5654.32, which stays).
DELETE FROM `gameobject_addon` WHERE `guid` IN (171018, 171059, 171060);
DELETE FROM `gameobject` WHERE `guid` IN (171018, 171059, 171060) AND `id` = 201302;

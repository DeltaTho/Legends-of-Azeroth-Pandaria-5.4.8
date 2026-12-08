-- Mulgore Protector 51515 x11 patrolling Bloodhoof Village removed with their 7 private paths (81 waypoints).
-- Sourced: dossier D item 3.3. Its 4.1 siblings (51508 Valormok Guard, 51519 Elwynn Guard, 51520, 51521, 51523) have one spawn
-- each; neither TDB spawns 51515; Wowhead MoP Classic has one pin, at (49,18) = (-822.8,-466.3) near Camp Sungraze, none in
-- Bloodhoof. The single Camp Sungraze spawn is a separate item (scope S6, not here).
-- Rechecked 2026-11-30: no formation, pool, event, linked respawn or SmartAI row ties to them; the 7 paths belong to them alone.
DELETE FROM `waypoint_data` WHERE `id` IN (360336,360370,360463,366762,366773,366777,366786);
DELETE FROM `creature_addon` WHERE `guid` IN (360336,360370,360463,360475,360478,360479,360537,366762,366773,366777,366786);
DELETE FROM `creature` WHERE `id`=51515 AND `guid` IN (360336,360370,360463,360475,360478,360479,360537,366762,366773,366777,366786);

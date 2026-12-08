-- Lost Isles: drop creature_movement_override rows left behind by spawns deleted earlier in this pass (LI-P stale/doubles
-- deletes). DBErrors.log after the 2026-12-01 deployment: "Creature (GUID: N) does not exist but has a record in
-- `creature_movement_override`" for 233141 233159 233183 233184 233215. Idempotent: deletes only rows whose spawn is gone.
DELETE o FROM `creature_movement_override` o
LEFT JOIN `creature` c ON c.`guid` = o.`SpawnId`
WHERE o.`SpawnId` IN (233141, 233159, 233183, 233184, 233215) AND c.`guid` IS NULL;

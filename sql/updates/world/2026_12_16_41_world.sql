-- Azshara, 14486 Handling the Goods: the Highborne Tablets 199329-199332 (38 spawns in the Ruins of Eldarath and the
-- Temple of Zin-Malor) come back after 120 s as in both TDBs; they took 300 s here.
-- Sourced: both TDBs (the nine sniffed spawns). Each tablet is a chest that despawns when looted.
UPDATE `gameobject` SET `spawntimesecs` = 120 WHERE `id` IN (199329, 199330, 199331, 199332) AND `map` = 1;

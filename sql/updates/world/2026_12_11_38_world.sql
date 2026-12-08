-- Kezan coverage round (a): the same-entry pairs within 1.5 yd that share a phase bit and that the doubles tool never listed.
--
-- The coverage audit found 47 such pairs after the branch; each was weighed against the retail (TDB 12.1 = 4.4.2) spawns within
-- 3 yd of the pair. Rule [ours]: a pair at <= 0.5 yd is one creature drawn twice (delete one); a pair 0.5-1.5 yd apart is kept
-- where retail has two or more spawns there (retail crowd density: citizens at 228953/228997/229000/229049, 229296/229298,
-- 229983/230792, 230055/230348, 230056/230845, 228949/229057, 228950/229055, 229030/229032, 229910/230719; partygoers 229525/229573,
-- 229527/229712, 229584/229607; Villa Mooks 230647/230651; worm 229215/230626 since retail has two spots there) and deleted
-- where retail has one or none. 30 guids go: citizens 35063/35075 (cowering copies carry 78087 on both members), Black Rats 2110,
-- Roach 4076, Rabbots 49772 (KP-6 made them visible in every chapter), Strand Crabs 6827, Socialites 48949/48962, Partygoer 35185.
-- Checked after all branch files: none has a path, formation, pool, game event, linked respawn or SmartAI row, none carries 90636,
-- and each keeps its partner. Ours: the 1.5 yd / retail-count rule.
DELETE FROM `creature_addon` WHERE `guid` IN (229243,229282,229283,229334,229347,229350,229351,229357,229411,229444,229574,229924,230121,230266,230285,230431,230445,230448,230462,230529,230586,230588,230695,230699,230702,230739,230867,230872,230878,371756);
DELETE FROM `creature` WHERE `map`=648 AND `guid` IN (229243,229282,229283,229334,229347,229350,229351,229357,229411,229444,229574,229924,230121,230266,230285,230431,230445,230448,230462,230529,230586,230588,230695,230699,230702,230739,230867,230872,230878,371756);

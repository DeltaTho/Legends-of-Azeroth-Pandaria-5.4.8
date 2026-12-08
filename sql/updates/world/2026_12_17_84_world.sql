-- Azshara, First Degree Mortar (14471) / In The Face! (14472): the Spitelash Myrmidons of the mortar valley are there
-- only for a player on those quests.
-- Section E, dossier E ("Quest invisibility"), draft E-visibility C1 + C7.
--
-- What the player sees: the valley below the Gallywix Defense Post is empty until First Degree Mortar is accepted;
-- then 66 Spitelash Myrmidons stand in it, seen from the mortars on the ridge and from the valley floor, until In The
-- Face! is handed in, without a gap between the two quests. They do not see (and so do not attack) a player who cannot see them. The two Myrmidons and two
-- Screamers at the north-east group (area 1233) stay visible to everybody: that is the group players could loot.
-- Before, 55 of the 66 stood there for every passer-by and 11 were invisible to everyone, mortar gunners included.
-- Sourced: TDB 12.1.0 creature_template_addon 6196 auras 49414 (Generic Quest Invisibility 1: invisibility type 7),
-- with all 65 sniffed valley spawns under it; Wowhead's map has no valley group (6196 2011-11-18 [+2]) while the
-- lootable group "dropped" (same date [+5]); questers see the valley naga (14471 / 14472 comments).
-- Ours: the detection and its window. 49416 Generic Quest Invisibility Detection 1 (type 7, 1000) by spell_area in
-- area 1221 (Ruins of Eldarath: the valley) and 1233 (Forlorn Ridge: all nine Bilgewater Mortars 36768 stand there),
-- from the accept of 14471 until 14472 is handed in (one window: 14472 also
-- needs 14469 and 14470, and the valley must not empty while the player does those). A player who has handed in
-- both sees an empty valley, the north-east group and the Enslaved Sons, and walks it unattacked; abandoning 14471
-- hides the naga again. Nothing else in the two areas carries type 7 except one
-- Enslaved Son of Arkkoroc walker (242787), which the same players then see.
-- Hidden by invisibility and NOT by phase, on purpose (section C1's contract): the mortar's shell 69281 picks its
-- targets implicitly, which ignores invisibility, and a charmed mortar detects with its gunner; a phase would take
-- the naga out of the shell's reach.
-- Idempotent: absolute UPDATEs; DELETE + INSERT.

-- 1. The aura, as the TDB has it, on the entry: the 53 valley spawns with no addon row of their own take it from here
--    (with the entry's emote 333 and its large visibility distance). 6196 is spawned nowhere else.
UPDATE `creature_template_addon` SET `auras` = '49414' WHERE `entry` = 6196;
--    Spawns with their own addon row do not read the entry's: the 11 pathed ones already carry 49414; these two do not.
UPDATE `creature_addon` SET `auras` = '49414' WHERE `guid` IN (242042, 242150);
--    The north-east pair (area 1233) keep their own aura-less addon rows and stay visible; said here so that nobody
--    drops those rows as redundant.
UPDATE `creature_addon` SET `auras` = NULL WHERE `guid` IN (242175, 242182);

-- 2. The detection. Only this section's own keys are cleared.
DELETE FROM `spell_area` WHERE `spell` = 49416 AND `area` IN (1221, 1233) AND `quest_start` IN (14471, 14472);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,
  `quest_start_status`,`quest_end_status`) VALUES
-- 14471 incomplete, complete or rewarded (74) and 14472 not rewarded (11 = none, complete, incomplete)
(49416,1221,14471,14472,0,0,2,1,74,11),
(49416,1233,14471,14472,0,0,2,1,74,11);

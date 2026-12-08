-- Gilneas, Slaves to No One (24674): the Azshara fishing vendor Zizo Seasizzle (43776) no longer ends it.
--
-- Sourced: both TDBs (4.4.2 and 12.1.0) end the quest at Marcus 37803 only; the completion text is Marcus's; the TDB
-- Zizo spawn carries no quest. mop has a second ender row (43776, 24674), so a Worgen saw the quest's turn-in mark on a
-- Bilgewater Harbor vendor who is hostile to him. It is Zizo's only quest relation: the vendor rows stay, and Marcus
-- stays starter and ender.

DELETE FROM `creature_questender` WHERE `id` = 43776 AND `quest` = 24674;

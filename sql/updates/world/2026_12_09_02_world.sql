-- Camp Narache class notes: Rohaku Stonehoof is their only giver, and the fourteen class quests carry the Class tag.
--
-- Sourced: TDB 4.4.2 and TDB 12.1.0 creature_queststarter: the warrior, hunter, shaman and druid notes (3091 3092 3093 3094)
-- are started by Rohaku Stonehoof 44927 only, at Adana's camp; the Wowhead comment of 2010-12 on Rohaku says the notes come
-- from him. Mop also has Grull Hawkwind 2980 (east of the camp) start them: the vanilla giver, which Wowhead MoP Classic still
-- lists from its Classic data ("Added in patch 1.13.2"). Rohaku keeps all seven notes.
-- Sourced: Wowhead MoP Classic "Type: Class" on all fourteen; mop's own monk pair 31165/31166 already has QuestInfoID 21 (the
-- same as Durotar's 2026_11_27_13 for the Valley of Trials).
DELETE FROM `creature_queststarter` WHERE `id` = 2980 AND `quest` IN (3091, 3092, 3093, 3094);
UPDATE `quest_template` SET `QuestInfoID` = 21 WHERE `ID` IN (3091, 3092, 3093, 3094, 27014, 27015, 27020, 27021, 27023, 27027, 27066, 27067);

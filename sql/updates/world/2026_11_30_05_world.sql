-- Ashenvale, 13803 Blood of the Weak: offered by Kadrak 33837 only; turn-in text as sniffed (dossier A F-A5; plan.md S1).
-- Sourced: both TDBs have 33837 as the only starter and Durak 33760 as the ender (wiki: "Kadrak ... Bring the Blood-Soaked
--   Axe to Durak"); quest_offer_reward of both TDBs (paragraph breaks, emotes 6 and 5 after 1.5 s).
-- mop: an extra starter row let Durak offer the errand to himself as soon as 13712 was rewarded.
DELETE FROM `creature_queststarter` WHERE `id` = 33760 AND `quest` = 13803;

UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `EmoteDelay2` = 1500,
 `RewardText` = 'Tainting the Forest''s Heart?$b$bHow ruthless - an utterly vicious blow....$b$bI adore the idea!' WHERE `ID` = 13803;

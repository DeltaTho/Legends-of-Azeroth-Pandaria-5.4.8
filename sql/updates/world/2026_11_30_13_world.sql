-- Ashenvale, 13798 Rain of Destruction: the reward "Cancel Imp Disguise" (64118) really ends the disguise.
-- Sourced: both TDBs reward 64118. 64118 is a 250 ms AURA_DUMMY with no script and no link, so it cancelled nothing; and this
-- core sends RewardSpell to the client as the reward to show (GossipDef.cpp:573/835/975), so the helper showed on the reward
-- screen. It moves to RewardDisplaySpell, which Player::RewardQuest still casts on the player when RewardSpell is 0
-- (Player.cpp:16902-16905), and spell_linked_spell removes 63704 Imp Disguise from the caster at the end of the cast
-- (Spell.cpp:3902). The spell_area delivery of 63704 (S1's file) also stops fitting at REWARDED; this is the belt to it.
UPDATE `quest_template` SET `RewardSpell`=0, `RewardDisplaySpell`=64118 WHERE `ID`=13798;
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=64118 AND `spell_effect`=-63704;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(64118,-63704,0,'Cancel Imp Disguise - remove Imp Disguise (quest 13798 reward)');

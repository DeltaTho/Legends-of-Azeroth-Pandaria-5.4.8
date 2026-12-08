-- Kezan KB-B1 (14126 Life Savings): the 91847 "Life Savings: Quest Complete" screen effect (permanent aura 260, misc 803)
-- must not outlive the cinematic. It is removed when the movie ends (spell_life_saving_complete), but the poll dies with the
-- session, so a logout during the movie saved it and the player woke on the Lost Isles behind a grey screen for good.
-- Ours (no source covers a disconnect during the cinematic); player_kezan_life_savings also removes an already saved copy at
-- login. Same pattern as 67476 (world 2026_10_26_01). Idempotent.
DELETE FROM `spell_custom_attribute` WHERE `spell`=91847 AND `attribute`='SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`, `attribute`, `comment`) VALUES
(91847, 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB', 'Life Savings: Quest Complete: the cinematic screen effect must not survive a relog (Kezan KB-B1)');

-- Mulgore A-10: War Dance reward text
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- A-10 War Dance reward text: mop lost Baine's narration line (both TDBs)
UPDATE `quest_offer_reward` SET `RewardText`='Welcome back, $n.$B$B<Baine stares off a moment, centering himself.>$B$BWhat was done was not for revenge, or pride. It was simply to protect Thunder Bluff, and all our people, from torment and fear. Today, Mulgore is safe once more.$B$BThe Earth Mother thanks you for all your brave deeds, $n, as do I. You have earned your reward, hero. May you be welcome in Thunder Bluff always.' WHERE `ID`=24540;

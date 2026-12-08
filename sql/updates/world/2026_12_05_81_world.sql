-- Stranglethorn Vale (S5, E-C1): Bad Medicine 26732 gets quest_stranglethorn_bad_medicine, which launches Just Hatched 26738 at the 7th
-- Jungle Remedy inside Northern Stranglethorn (sourced: 26738 comments 2011-02-04 [+11], 2011-01-04 [+3]; hotfix 2010-12-07). Sethman
-- 1422 keeps starting 26738 as the fallback (S4's F7 condition on him is compatible).
UPDATE `quest_template_addon` SET `ScriptName`='quest_stranglethorn_bad_medicine' WHERE `ID`=26732;
-- Azshara, Hand-me-downs (14469): only a player who still needs Military Supplies can take a Dead Soldier's pack.
-- Section E, draft C-sequencing (the click condition; dossier C1 14469 row 3, handed to this section).
--
-- What the player sees: a Dead Soldier 36756 is clickable while Hand-me-downs is in the log and unfinished. For
-- anybody else the click does nothing. Before, every passer-by could click: the soldier's SmartAI (on spellclick ->
-- despawn) took the corpse away for two minutes (2026_12_16_21) and the clicker got nothing, so a player on the quest
-- found the field emptied by others.
-- Sourced: the click spell 69261 creates the quest item, which only the quest can use. Ours: the rule's form, a
-- source-18 condition on the clicker (CONDITION_QUESTTAKEN is true only while the quest is incomplete in this core).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36756 AND `SourceEntry` = 69261;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36756,69261,0,0,9,0,14469,0,0,0,0,0,'','Dead Soldier - Military Supplies click only while Hand-me-downs is incomplete');

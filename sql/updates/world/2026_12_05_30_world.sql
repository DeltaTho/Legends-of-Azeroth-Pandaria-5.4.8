-- Stranglethorn Vale (Cape), Baron Revilgaz's Bloodsail-attack greeting only while the attack is on
-- (internal notes G.md hand-off H-F2 / G-L, F2.md H4; plan S2 G-L, ships with or after S3's F2-E).
-- Why: menu 6685 lists 7965 (default), 13062 (Pirates' Day, event 32) and 16588 ("Looks like you brought the whole fleet with you...")
-- with no condition on 16588; Player::GetGossipTextId keeps the last text whose conditions fit (rows by TextID), so the attack greeting
-- showed to everyone at any time.
-- Condition: the attack phase's own test (phase_definitions 5287 / 1): Doublerum 26678 rewarded, Bloodsail's End 26703 neither rewarded
-- nor complete - the type-28 row is S3's F2-E end (the phase ends when Firallon dies, Qoko 2012-01-26 [+18]). All three quests have
-- AllowableRaces 0, so the negated type-8 row has no other-faction trap.
-- Revilgaz's SmartAI and texts are not touched (S8 adds his text group 0 and SAI id 1).

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=6685 AND `SourceEntry`=16588;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,6685,16588,0,0,8,0,26678,0,0,0,0,0,'','Baron Revilgaz - attack greeting after Doublerum'),
(14,6685,16588,0,0,8,0,26703,0,0,1,0,0,'','Baron Revilgaz - attack greeting until Bloodsail''s End is rewarded'),
(14,6685,16588,0,0,28,0,26703,0,0,1,0,0,'','Baron Revilgaz - attack greeting ends with Firallon dead (Bloodsail''s End complete)');

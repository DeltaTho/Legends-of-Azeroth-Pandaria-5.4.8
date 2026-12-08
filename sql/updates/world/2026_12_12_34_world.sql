-- Lost Isles: Kilag in the Vicious Vale says he is leaving once the plants are mowed (dossier L2 F15, 14236 Weed Whacker).
--
-- Sourced: wiki Weed Whacker notes (talking to Kilag afterwards: "I'm leaving for the next rendezvous point in a few seconds.",
-- npc_text 14863). Gossip menu 10701 held both texts with no condition, so the first (14846) always showed.
-- Ours: the switch point (14236 rewarded).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10701 AND `SourceEntry` IN (14846, 14863);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10701,14846,0,0,8,0,14236,0,0,1,0,0,'','Kilag Gorefang (Vale): first text until Weed Whacker is rewarded'),
(14,10701,14863,0,0,8,0,14236,0,0,0,0,0,'','Kilag Gorefang (Vale): leaving in a few seconds, after Weed Whacker');

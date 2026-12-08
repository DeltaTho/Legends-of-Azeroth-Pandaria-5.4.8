-- Booty Bay: the attack phase ends with Firallon's death; an outside-the-attack phase for the fleet (F2-E + F2-F's definition).
--
-- F2-E. Phase definition (5287,1) (mask 3 = the attack, existing) today holds while Doublerum 26678 is rewarded and Bloodsail's End
-- 26703 is not: the attack lasts until the turn-in. Sourced: it ends when Firallon dies, i.e. when 26703 is complete (Qoko 2012
-- [+18]; jtbalogh 2011 [+6]; Mondoblasto 2011 [+28]). Condition type 28 (QUEST_COMPLETE), not 47: PhaseUpdateData::IsConditionRelated
-- tests (1 << type) in a 32-bit mask, so a type-47 row is never re-checked on a quest change.
-- F2-F (definition only). Definition (5287,2) gives everyone outside the attack 1|4; its conditions are the exact complement of
-- (5287,1): Doublerum not rewarded, OR 26703 complete, OR 26703 rewarded. So in a Cape subzone exactly one of the two applies
-- (flags 0: matching masks are ORed). Bit 4 carries the Wild Shore fleet (2026_12_05_48), hidden in the attack.
-- NOT done (review round 1, W1): moving the 53 level-85 Bruisers 4624 to phaseMask 4. Sourced as wrong in the attack ("ALL BOOTY
-- BAY BRUISERS ... level 35 non-elites for the duration of this quest", 2011-11-13 [+24]), but a creature sees another only when
-- their phase masks intersect (WorldObject::InSamePhase): at mask 4 the Bruisers would see players and pets only, never Rippa or a
-- mob kited into town (phase 1). No mask works: any Bruiser mask with bit 1 is also seen by attack players (mask 3), and phase ids
-- cannot help (an object with phase ids sees phase-less objects only through phase 169, which attack players need too). Lesser
-- harm: the Bruisers stay in phase 1. In the attack the level-85 Bruisers stand beside the level-35 ones (cosmetic: the raiders
-- are phase 2, so neither side sees the other; a 2011 GM called it a bug); outside it they defend the town against everything.
-- Ours: the same "outside the attack" definition for zone 5339 (entry 2). The phase manager keys definitions by the player's zone,
-- and in the open areas 33 / 5287 themselves (outside every subzone: the sea off Booty Bay and the Wild Shore, the coast) the zone
-- is their parent 5339; without it a player there would have mask 1 and not see the Wild Shore fleet (2026_12_05_48) until
-- he crosses into the subzone. An attack-phase player there keeps mask 1 as today (no attack definition
-- reaches 5339). Nothing else in 5339 / 33 / 5287 uses mask 4 [V].
-- Ships with: G-L (S2, Revilgaz's attack greeting uses the same conditions), the fleet file and S8's phase-2 Firallon.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND `SourceGroup`=5287 AND `SourceEntry`=1 AND `ConditionValue1`=26703;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,5287,1,0,0,8,0,26703,0,0,1,0,0,'','Booty Bay attack phase: not after Bloodsail''s End rewarded'),
(25,5287,1,0,0,28,0,26703,0,0,1,0,0,'','Booty Bay attack phase: ends when Bloodsail''s End is complete (Firallon dead)');
DELETE FROM `phase_definitions` WHERE (`zoneId`=5287 AND `entry`=2) OR (`zoneId`=5339 AND `entry`=2);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`terrainswapmap`,`worldMapArea`,`flags`,`comment`) VALUES
(5287,2,5,0,0,0,0,'Booty Bay - not under attack: phase 1+4 (Wild Shore fleet)'),
(5339,2,5,0,0,0,0,'Stranglethorn Vale open areas - not in the Booty Bay attack: phase 1+4');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND `SourceEntry`=2 AND `SourceGroup` IN (5287,5339);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,5287,2,0,0,8,0,26678,0,0,1,0,0,'','Booty Bay normal phase: Doublerum not rewarded'),
(25,5287,2,0,1,28,0,26703,0,0,0,0,0,'','Booty Bay normal phase: or Bloodsail''s End complete'),
(25,5287,2,0,2,8,0,26703,0,0,0,0,0,'','Booty Bay normal phase: or Bloodsail''s End rewarded'),
(25,5339,2,0,0,8,0,26678,0,0,1,0,0,'','STV open areas normal phase: Doublerum not rewarded'),
(25,5339,2,0,1,28,0,26703,0,0,0,0,0,'','STV open areas normal phase: or Bloodsail''s End complete'),
(25,5339,2,0,2,8,0,26703,0,0,0,0,0,'','STV open areas normal phase: or Bloodsail''s End rewarded');

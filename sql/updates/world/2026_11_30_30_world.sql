-- Ashenvale, Keep the Fires Burning (13890). Sourced: quest text and comments (2010-07-09 [+110], 2012-05-12 [+7],
-- 2010-11-25 replies): kill hydras for 10 blubber, melt them into oil at the Zoram'gar forge, climb the lighthouse and use the
-- oil on the fire; "100% drop" / "dropped off every single hydra".
-- 1) The Lighthouse Fire 195024 (type 22, casts 65213 on the user) credits through its SmartAI GOSSIP_HELLO row with no
--    condition, so a click without oil completed the quest. Event and cast now need Mystlash Hydra Oil 46366 (the mechanism
--    is ours: neither TDB has SmartAI on 195024). GameObject::Use casts 65213 with the player as caster (spellCaster = user).
-- 2) LoA's second "Zoram'gar Forge" focus (custom 301009, an Elwynn rock model) sits in the lighthouse fire and let the oil
--    be made on the lighthouse; the forge-building copy 217375 stays.
-- 3) Blubber from every hydra (was -89).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=195024 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=65213;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,195024,1,0,2,0,46366,1,0,0,0,0,'','Lighthouse Fire - kill credit 34329 only with Mystlash Hydra Oil'),
(17,0,65213,0,0,2,0,46366,1,0,0,0,0,'','Throw Oil Aura - needs Mystlash Hydra Oil');

DELETE FROM `gameobject_addon` WHERE `guid`=216774;
DELETE FROM `gameobject` WHERE `guid`=216774 AND `id`=301009;

UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `entry`=3721 AND `item`=46365;

-- Azshara: Nine's Plan 14408 - the lab director comes only when the buzzer is rung.
-- What the player sees (sources: wiki "Nine's Plan" notes; Wowhead quest comments 2010-11-24, 2010-11-27, 2011-08-01):
-- the buzzer in front of the archives sparkles while it still has to be rung; no director stands about beforehand; each
-- ring opens the door for 3 s and brings one Mutant Goblin with two Mutant Tentacles attached; the tentacles can be
-- killed one by one; when the goblin dies, the tentacles still alive break free with the emote and fight on; a player
-- shut inside presses the Emergency Hatch Release to get out.

-- 1. Static copies of the summoned director. 36156 is summoned by event 22597 (68752 Ring Buzzer, SEND_EVENT ->
--    event_scripts command 10, 120 s) and opens the door only on JUST_SUMMONED; neither TDB spawns it. 243923 stood 2.5 yd
--    from the buzzer, hostile and wandering, and dropped the plans without the event; 243949 stood inside the archives.
DELETE FROM `creature_addon` WHERE `guid` IN (243923,243949);
DELETE FROM `creature` WHERE `guid` IN (243923,243949) AND `id` = 36156;

-- 2. Players must not board the director. The condition keeps the 46598 click to Mutant Tentacles (once a tentacle was
--    dead, a player could take its seat); the npc_spellclick_spells row itself stays because Vehicle::InstallAccessory
--    boards the tentacles through Unit::HandleSpellClick. npcflag 0 is TDB parity only: the vehicle kit sets SPELLCLICK
--    again at run time whenever a seat is free.
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 36156;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36156 AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36156,46598,0,0,31,0,3,36157,0,0,0,0,'','Mutant Goblin - only Mutant Tentacles ride it');

-- 3. Only the attached tentacles that are still alive break free (wiki: "If the tentacles are still alive when the goblin
--    dies: <emote>"). Before: minion 1 killed the attached tentacles with the director (Unit::_ExitVehicle "Vehicle just
--    died, we die too") and the death rows 1-2 summoned two new ones every time, also when the player had killed both.
--    With minion 0 a living passenger leaves the dead vehicle alive. Ours: TIMED_OR_DEAD 120 s out of combat, the
--    director's own lifetime, so the tentacles of a director nobody fought do not stand for ever.
UPDATE `vehicle_template_accessory` SET `minion` = 0, `summontype` = 1, `summontimer` = 120000 WHERE `entry` = 36156 AND `accessory_entry` = 36157;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36156;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36156 AND `source_type` = 0 AND `id` IN (1,2);
UPDATE `smart_scripts` SET `link` = 0, `comment` = 'Mutant Goblin - On Death - Say Line 0 (only with a living tentacle)' WHERE `entryorguid` = 36156 AND `source_type` = 0 AND `id` = 0;
--    The emote (BroadcastText 44536) only while a tentacle is alive beside the body (CONDITION_NEAR_CREATURE, value3 0 = alive).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 36156 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,36156,0,0,29,1,36157,8,0,0,0,0,'','Mutant Goblin - death emote only if a Mutant Tentacle is alive within 8 yd');

-- 4. Emergency Hatch Release 201397 inside the archives (both TDBs spawn it at 2575.78,-5909.44,98.28): "There is an
--    emergency button inside which you can press and get out" (Wowhead 2010-11-24 reply). A type 1 button only toggles
--    itself, so nothing opened door 196475 (guid 184343): the SmartAI row opens it. Its auto-close (Data2) was 3, which
--    the core reads as milliseconds (GetAutoCloseTime = Data2 / 1000 = 0 = never): the button stayed pressed after its
--    first use and did nothing until a restart. 3000 = the 3 s of the door itself (ours: the stored 3 read as seconds).
--    The door has a script (go_azshara_secret_lab_archives in zone_azshara_b5.cpp) that opens it on SetData 1 only
--    while it is shut: SmartAI's ACTIVATE_GOBJECT sets the door ready first and then toggles it, so a second ring or
--    the hatch within the 3 s shut it in the player's face. The director's row 3 uses SetData too. When the door
--    shuts, the script gives 96302 back to the players who still need the plans (block 5).
UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_azshara_secret_lab_archives' WHERE `entry` = 196475;
UPDATE `smart_scripts` SET `action_type` = 45, `action_param1` = 1, `action_param2` = 1, `comment` = 'Mutant Goblin - On Summoned - Open Secret Lab Archives door (Set Data 1 1)' WHERE `entryorguid` = 36156 AND `source_type` = 0 AND `id` = 3;
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI', `Data2` = 3000 WHERE `entry` = 201397;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 201397 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(201397,1,0,0,70,0,100,0,2,0,0,0,0,45,1,1,0,0,0,0,14,184343,196475,0,0,0,0,0,0,'Emergency Hatch Release - On Activated - Open Secret Lab Archives door (Set Data 1 1)');

-- 5. Buzzer sparkles: 52052 Door Buzzer Sparkles carries 49414 (Generic Quest Invisibility 1, type 7). Its detection is
--    96302 "See Buzzer Sparkles" (type 7, amount 1000), the aura that 68752 Ring Buzzer removes (effect 2 REMOVE_AURA
--    96302); nothing gave it. Both TDBs flag the quest PLAYER_CAST_ON_ACCEPT with no source spell: the accept gave the
--    detection (inferred from the DBC). Bound here by spell_area in the Secret Lab (4829) while 14408 is incomplete, so
--    an abandon drops it (a plain accept cast would be saved and outlive the abandon). After a ring the sparkles stay off
--    until the door has shut again (the door's script, or the next area or quest update), then mark the buzzer again
--    while the plans are still missing.
--    Flags as both TDBs (0x8 | 0x100000 | 0x400000); the core casts nothing for the flag while SourceSpellID is 0.
UPDATE `quest_template` SET `Flags` = 5242888 WHERE `ID` = 14408;
--    The sparkle bunny 243033 wandered 3 yd; nobody could see it until now. It stays on the buzzer.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 243033 AND `id` = 52052;
DELETE FROM `spell_area` WHERE `spell` = 96302;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(96302,4829,14408,0,0,0,2,1,8,0);

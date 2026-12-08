-- Azshara: Twilight Skies (26388) - the Loudspeaker's countdown and the pre-flight demonstration on the terminus roof.
--
-- With npc_azshara_spear_loudspeaker (src/server/scripts/Kalimdor/zone_azshara_d2.cpp).
--
-- Sourced: the lines are broadcast_text 47302-47356 in id order (Loudspeaker 47302-47307 with sound 22491, Hobart
-- Grapplehammer 47308-47335, Assistant Greely 47336-47356), the whole script as players wrote it down in December
-- 2010. creature_text held only the last two minutes of it (and Greely's "No." and last line under foreign ids).
-- One text group per line: Loudspeaker group = id - 47302, Hobart = id - 47308, Greely = id - 47336.
-- Ours: the seconds between the lines (the script), and that the countdown is tied to the Spear's real arrival.
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_spear_loudspeaker' WHERE `entry` = 47206;

DELETE FROM `creature_text` WHERE `CreatureID` IN (47206,47208,47209);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(47206,0,0,'Zeppelin arrival in six minutes.',12,0,100,0,0,22491,0,47302,0,'Loudspeaker - pre-flight demonstration'),
(47206,1,0,'Zeppelin arrival in five minutes.',12,0,100,0,0,22491,0,47303,0,'Loudspeaker - pre-flight demonstration'),
(47206,2,0,'Zeppelin arrival in four minutes.',12,0,100,0,0,22491,0,47304,0,'Loudspeaker - pre-flight demonstration'),
(47206,3,0,'Zeppelin arrival in three minutes.',12,0,100,0,0,22491,0,47305,0,'Loudspeaker - pre-flight demonstration'),
(47206,4,0,'Zeppelin arrival in two minutes.',12,0,100,0,0,22491,0,47306,0,'Loudspeaker - pre-flight demonstration'),
(47206,5,0,'Zeppelin arrival in one minute. One minute.',12,0,100,0,0,22491,0,47307,0,'Loudspeaker - pre-flight demonstration'),
(47209,0,0,'Boarding the Spear of Durotar, are we? You are to be envied, Horde marine!',12,0,100,1,0,0,0,47308,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,1,0,'You are about to rip the horizon a new sky-hole aboard a sensational new era in aeronautical innovation. ',12,0,100,273,0,0,0,47309,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,2,0,'It''s been recklessly engineered with a merciless disregard for both budgetary concerns and those cumbersome, inefficient "laws of physics."',12,0,100,5,0,0,0,47310,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,3,0,'While you wait for its arrival, my assistant and I will momentarily demonstrate some of the features of this remarkable aircraft.',12,0,100,1,0,0,0,47311,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,4,0,'As you know, air weighs nothing. So to create a lighter-than-air vessel, we had to bend a few rules.',12,0,100,1,0,0,0,47312,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,5,0,'The Spear of Durotar is filled to the bursting point with combustible, super-heated gas.',12,0,100,273,0,0,0,47313,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,6,0,'Bilgewater engineers have taken advantage of its inherent high-altitude instability and resultant low-cost.',12,0,100,1,0,0,0,47314,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,7,0,'We''ve mitigated the explosive instability of the gas by putting it under IMMENSE pressure.',12,0,100,1,0,0,0,47315,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,8,0,'Doing so required the removal of a number of safety valves that kept erupting. ',12,0,100,274,0,0,0,47316,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,9,0,'Oh my, yes. In order to maximize both range and payload, we''ve concocted an unorthodox blend of rocket fuels for the state-of-the-art engines.',12,0,100,25,0,0,0,47317,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,10,0,'It is so energy-dense as to combust at the slightest provocation.',12,0,100,273,0,0,0,47318,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,11,0,'This stuff is so volatile, it probably shouldn''t be moved. Much less... flown.',12,0,100,274,0,0,0,47319,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,12,0,'Your course today will take you directly across the great sea.',12,0,100,1,0,0,0,47320,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,13,0,'An enormous, unforgiving expanse of pounding grey waves, freezing temperatures, and ravenous sea life.',12,0,100,274,0,0,0,47321,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,14,0,'Trust me, friend, a rapid pill-induced death is far preferable to the long, agonizing process of hypothermia and subsequent dismemberment by sharks.',12,0,100,1,0,0,0,47322,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,15,0,'Don''t ask how we know what they taste like.',12,0,100,6,0,0,0,47323,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,16,0,'Should your zeppelin be attacked en-route, panic is inadvisable.',12,0,100,274,0,0,0,47324,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,17,0,'Instead, look for a number of deck-mounted flak cannons positioned for just such an emergency.',12,0,100,1,0,0,0,47325,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,18,0,'Greely, show them how the guns work.',12,0,100,25,0,0,0,47326,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,19,0,'Simply aim and pull the trigger. Or don''t aim. I wash my hands of the whole thing.',12,0,100,1,0,0,0,47327,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,20,0,'Greely, you''re not randomly firing that thing into Bilgewater Port, are you?',12,0,100,6,0,0,0,47328,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,21,0,'In the unlikely event that a catastrophic failure does not instantly kill everyone aboard...',12,0,100,1,0,0,0,47329,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,22,0,'...a number of parachutes will appear along the railings.',12,0,100,273,0,0,0,47330,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,23,0,'Simply grab a nearby parachute to be vaulted clear of the burning zeppelin. Hopefully onto dry land.',12,0,100,1,0,0,0,47331,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,24,0,'Greely, would you like to demonstrate how our parachutes work?',12,0,100,6,0,0,0,47332,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,25,0,'Very well then. I see that the Spear of Durotar has almost arrived.',12,0,100,1,0,0,0,47333,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,26,0,'Your safety and well-being are no longer any concern of mine.',12,0,100,274,0,0,0,47334,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,27,0,'Have fun storming the Highlands!',12,0,100,3,0,0,0,47335,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47208,0,0,'Not a penny was wasted on comfort or personal safety! ',12,0,100,4,0,0,0,47336,0,'Assistant Greely - pre-flight demonstration'),
(47208,1,0,'We bent the crap outta them!',12,0,100,5,0,0,0,47337,0,'Assistant Greely - pre-flight demonstration'),
(47208,2,0,'We passed the savings on to us.',12,0,100,273,0,0,0,47338,0,'Assistant Greely - pre-flight demonstration'),
(47208,3,0,'Ask yourself: what good is a "safety" valve if it keeps going off? That doesn''t sound very safe to me.',12,0,100,6,0,0,0,47339,0,'Assistant Greely - pre-flight demonstration'),
(47208,4,0,'Tell ''em about the engines, boss.',12,0,100,273,0,0,0,47340,0,'Assistant Greely - pre-flight demonstration'),
(47208,5,0,'We call it "Doom Juice."',12,0,100,1,0,0,0,47341,0,'Assistant Greely - pre-flight demonstration'),
(47208,6,0,'Even verbal.',12,0,100,273,0,0,0,47342,0,'Assistant Greely - pre-flight demonstration'),
(47208,7,0,'To ensure a rapid crew response in the event of a fire, fuel storage has been moved away from the crew quarters and placed beneath the passenger compartment.',12,0,100,1,0,0,0,47343,0,'Assistant Greely - pre-flight demonstration'),
(47208,8,0,'In the unlikely event of a water "landing," please reach under your seat cushion where a cyanide capsule has been located for your convenience.',12,0,100,1,0,0,0,47344,0,'Assistant Greely - pre-flight demonstration'),
(47208,9,0,'For those of you allergic to almonds, our cyanide capsules come in an assortment of flavors.',12,0,100,273,0,0,0,47345,0,'Assistant Greely - pre-flight demonstration'),
(47208,10,0,'You''ll also find a complementary bag of peanuts.',12,0,100,1,0,0,0,47346,0,'Assistant Greely - pre-flight demonstration'),
(47208,11,0,'Nothing keeps a fleet of combustible dirigibles safer than randomly flinging molten metal in every conceivable direction!',12,0,100,4,0,0,0,47347,0,'Assistant Greely - pre-flight demonstration'),
(47208,12,0,'With Pleasure!',12,0,100,273,0,0,0,47348,0,'Assistant Greely - pre-flight demonstration'),
(47208,13,0,'I can hit my house from here!',12,0,100,5,0,0,0,47349,0,'Assistant Greely - pre-flight demonstration'),
(47208,14,0,'No.',12,0,100,6,0,0,0,47350,0,'Assistant Greely - pre-flight demonstration'),
(47208,15,0,'Maybe.',12,0,100,0,0,0,0,47351,0,'Assistant Greely - pre-flight demonstration'),
(47208,16,0,'A little.',12,0,100,0,0,0,0,47352,0,'Assistant Greely - pre-flight demonstration'),
(47208,17,0,'We call them "Emergency Rampless Debarkation Devices."',12,0,100,1,0,0,0,47353,0,'Assistant Greely - pre-flight demonstration'),
(47208,18,0,'Oh hells no! Those things are death-traps!',12,0,100,5,0,0,0,47354,0,'Assistant Greely - pre-flight demonstration'),
(47208,19,0,'From all of us at Bilgewater Harbor...',12,0,100,1,0,0,0,47355,0,'Assistant Greely - pre-flight demonstration'),
(47208,20,0,'Have fun storming the Highlands!',12,0,100,3,0,0,0,47356,0,'Assistant Greely - pre-flight demonstration');

-- Arathi Highlands (Alliance, Refuge Pointe and its quest lines): quest texts and emotes. Sourced: TDB 4.4.2, copied as they are
-- (VerifiedBuild 0: the 4.4.2 build numbers do not fit mop's columns). Same as 2026_11_08_31 for the Myzrael chain.
-- quest_details: the talk emotes of 26024 26035-26038 26079 26093 26095 26110 26113 26114 26116 26117 26139 26943 (mop had none).
-- quest_request_items: the progress emotes of 26035 26036 26037 26038 26110 and the TDB's texts (26093 and 26116 as 2026_11_25_00/05).
-- quest_offer_reward: the $B$B paragraph breaks of 26024 26036 26037 26038 26079 26095 26113 26114 26116 26117 and the reward emotes
-- of 26035 26036 26038 26110 26113 26114 26116 26117 28573. Into Arathi 26139 keeps mop's reward row (the TDB has none). Nothing here is ours.
DELETE FROM `quest_details` WHERE `ID` IN (26024,26035,26036,26037,26038,26079,26093,26095,26110,26113,26114,26116,26117,26139,26943);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26024,0,1,0,0,0,0,0,0,0),
(26035,1,1,6,0,0,0,0,0,0),
(26036,1,1,1,0,0,0,0,0,0),
(26037,6,1,1,0,0,0,0,0,0),
(26038,1,1,1,0,0,0,0,0,0),
(26079,0,1,0,0,0,0,0,0,0),
(26093,0,1,0,0,0,0,0,0,0),
(26095,0,1,0,0,0,0,0,0,0),
(26110,1,1,0,0,0,0,0,0,0),
(26113,1,1,0,0,0,0,0,0,0),
(26114,1,1,1,0,0,0,0,0,0),
(26116,6,1,0,0,0,0,0,0,0),
(26117,11,1,6,0,0,0,0,0,0),
(26139,0,1,0,0,0,0,0,0,0),
(26943,1,1,1,5,0,0,0,0,0);
DELETE FROM `quest_request_items` WHERE `ID` IN (26024,26035,26036,26037,26038,26079,26093,26095,26110,26116);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(26024,0,0,'Greetings, $c.  You have a report to make?',0),
(26035,6,6,'Have you had any luck so far?',0),
(26036,1,1,'Our goal is the wand, $N. Focus on that for now.',0),
(26037,6,6,'$N, hello again. Have you found an azure agate yet?',0),
(26038,1,0,'You do this, an'' I''m sure Malin''ll be more than pleased with you.',0),
(26079,0,0,'Hello.  Do you have a report to submit?',0),
(26093,0,0,'This is vital to the survival of Stromgarde, $n. Do not waste time.',0),
(26095,0,0,'Have you retrieved any Stromgarde Badges, $N?  The Syndicate must learn they cannot profit from our dead.',0),
(26110,1,1,'We appreciate your help in looking for that courier, $N.$B$BWhile you were gone, Kin saw an apothecary come out of that same house to the south of here. I''m confident that they''re up to no good--I just need proof of it before we go off and do something rash.$B$BHave you had any luck yet?',0),
(26116,0,1,'You''d best keep with Kinelory. I trust you, but if something happens to her, I won''t be accountable for my actions.',0);
DELETE FROM `quest_offer_reward` WHERE `ID` IN (26024,26035,26036,26037,26038,26079,26093,26095,26110,26113,26114,26116,26117,26542,26943,28573);
INSERT INTO `quest_offer_reward` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`RewardText`,`VerifiedBuild`) VALUES
(26024,0,0,0,0,0,0,0,0,'You took down Marez Cowl?  Well done, $n.  Well done indeed!$B$BMarez menaced our Stromgarde defenders, and it is rumored she was an emissary between the Syndicate and some other, darker power.  We are glad to see that she''ll no longer ply her powers against us.',0),
(26035,5,1,1,0,0,0,0,0,'Not bad. Since it''s clear you''ve got your head on straight, I was hoping you could help us with a more pressing job.',0),
(26036,5,1,1,0,0,0,0,0,'Brilliant, $n. One item down an'' three more to go, based on my list. The other three items are all in Stromgarde.$B$BTake a rest an'' get your strength back--the next phase of my plan''ll require a little more time an'' effort. Come back to me after you''ve gotten a warm meal an'' some rest.',0),
(26037,0,0,0,0,0,0,0,0,'You amaze me, $n. Well done again.$B$BGive me a moment to cast the proper spell an'' you''ll be ready.',0),
(26038,1,1,0,0,0,0,0,0,'Malin couldn''t''ve asked a worthier person to come here an'' aid us, $n. You''ve done a grand job!$B$BHe''ll be pleased to see what an overwhelming success our mission''s been.',0),
(26079,0,0,0,0,0,0,0,0,'Falconcrest and Otto?  Wonderful!$B$BHere is your reward, $n.  I am happy to pay it.',0),
(26093,0,0,0,0,0,0,0,0,'Very good, $n.  The last thing we need with the undead looming is a gang of common thieves distracting us.',0),
(26095,0,0,0,0,0,0,0,0,'Thank you, $n.  We will inform the families of these fallen soldiers that they were killed in battle.$B$BIt will be grim news to bear, but it is better than the uncertainty of a missing loved one.',0),
(26110,1,1,0,0,0,0,0,0,'Apothecaries yet again. You think they''d get the message. Let''s see what it is this time...',0),
(26113,66,1,0,0,0,0,0,0,'Refuge Pointe sent you? Good to know they''re still there.$B$BWe''ve got some interesting things to check into here, $c.',0),
(26114,1,1,0,0,0,0,0,0,'The plague took our friends and family, but it was the Forsaken that took Phin. They''re just as bad as the Scourge. I''ll destroy every one of them with my own hands if I have to.$B$BWhen you''re prepared, come let me know. We''ll get started right away.',0),
(26116,2,1,1,0,0,0,0,0,'You''ve done a great service for us, $n. Thank you.$B$BI hope Kin wasn''t too much of a handful down there. She''s very friendly, but can be just as deadly when you''re her enemy.',0),
(26117,66,1,0,0,0,0,0,0,'I admit I''m impressed, $c. It''s a small comfort amidst all that''s happened here.$B$BYou have fought the undead, struck back against the Horde, and honored the memory of the victims of Southshore. On behalf of the kingdom of Stromgarde, I present you with an official commendation, and this reward.',0),
(26542,1,0,0,0,0,0,0,0,'Welcome to Aerie Peak, $n. On behalf of High Thane Falstad, I thank ye for comin'' to help us.',0),
(26943,0,0,0,0,0,0,0,0,'Never thought I''d see a $r like you down here. Any particular reason you''re risking life and limb?',0),
(28573,1,0,0,0,0,0,0,0,'Would that you were a company, but we''ll have to make do with with what we have.',0);

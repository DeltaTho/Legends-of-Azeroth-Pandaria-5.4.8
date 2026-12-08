-- Kezan K-C1 (walk K1-M1): Megs' "Ooh, I think you're gonna like this, boss!" before her Hot Rod key boss emote.
-- Both lines fire in one tick at the 28349 hand-in, but the auto-accept of 14071 (its accept hook: the key emote, id 201)
-- runs before 28349's reward hook ("Ooh", id 0), so the chat showed them reversed.
-- Sourced: TDB 4.4.2 / 12.1.0 SmartAI 34874 - both on 14071 taken, "Ooh" (say 0) first; wiki Rolling_with_my_Homies "On accept".
-- Here: id 0 moves to 14071 accepted and links to id 201 (the key emote: group 1, as kz-q 2026_12_11_05 sets it), so the order is fixed.
UPDATE smart_scripts SET event_type = 19, event_param1 = 14071, link = 201,
  comment = 'Megs Dreadshredder - On Quest 14071 Accepted - Say Line 0 (then the key emote, id 201)'
  WHERE entryorguid = 34874 AND source_type = 0 AND id = 0;
UPDATE smart_scripts SET event_type = 61, event_param1 = 0, action_param1 = 1,
  comment = 'Megs Dreadshredder - Linked (14071 accepted) - Boss Emote Line 1 (Hot Rod keys)'
  WHERE entryorguid = 34874 AND source_type = 0 AND id = 201;

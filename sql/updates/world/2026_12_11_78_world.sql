-- Kezan walk K4-m6 (14126 Life Savings): the Life Savings Hot Rod 37676 is boarded by its ride spell 66724 "Sassy's Driving"
-- (from 70321), never by a click. Its npc_spellclick_spells row (46598 Ride Vehicle Hardcoded, any user) let another player take
-- the passenger seat in the moments before the summoner boarded. Removed (ours; npc_life_savings_hot_rod also puts out anyone
-- but the summoner). Idempotent.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=37676 AND `spell_id`=46598;

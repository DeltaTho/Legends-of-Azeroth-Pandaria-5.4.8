-- Ashenvale fix round 1 (S5, item 4): 13880 Hot Lava - the Gift of the Earth's 3 s cast. 65115 (the item's instant dummy) names
-- 65132 Gift of the Earth in its base points (3 s cast, ACTIVATE_OBJECT on gameobjects within 5 yd, AreaGroup 1423); the 2011
-- comments describe a cancellable cast. The item now starts 65132 on the fissure and the fissure fills when it lands
-- (spell_hot_lava_gift_of_the_earth_cast).
DELETE FROM `spell_script_names` WHERE `spell_id`=65132;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(65132,'spell_hot_lava_gift_of_the_earth_cast');

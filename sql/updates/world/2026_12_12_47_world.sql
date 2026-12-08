-- Lost Isles: Kilag at the Wild Overlook no longer greets with "Help help! I'm being repressed!" (walk LW2-W1).
--
-- gossip_menu 10708 held two unconditioned texts: 14860 "<Kilag motions you to keep your voice down.>" (BroadcastText 36097) and
-- 15006, an npc_text row "Missing npc_text" with no BroadcastText. Player::GetGossipTextId keeps the last matching row, so 15006
-- won, and the client got BroadcastText 1 ("Help help! I'm being repressed!") for it. Neither TDB has a gossip_menu row for
-- 10708; 14860 is the real line. No other menu uses 15006.
DELETE FROM `gossip_menu` WHERE `MenuID` = 10708 AND `TextID` = 15006;

/*
* This file is part of the Pandaria 5.4.8 Project. See THANKS file for Copyright information
*
* This program is free software; you can redistribute it and/or modify it
* under the terms of the GNU General Public License as published by the
* Free Software Foundation; either version 2 of the License, or (at your
* option) any later version.
*
* This program is distributed in the hope that it will be useful, but WITHOUT
* ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
* FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
* more details.
*
* You should have received a copy of the GNU General Public License along
* with this program. If not, see <http://www.gnu.org/licenses/>.
*/

/* ScriptData
SDName: Stranglethorn_Vale
SD%Complete: 100
SDComment: Quest support: 26729-26731 (Emerine's remote turn-in), 26732 -> 26738 (Just Hatched pop-up)
SDCategory: Stranglethorn Vale
EndScriptData */

/* ContentData
npc_stranglethorn_emerine
quest_stranglethorn_bad_medicine
EndContentData */

// Saving Yenniku 26305 runs on Yenniku's SmartAI (2530; internal notes stranglethorn-vale B-1): the old npc_yenniku (vanilla quest 592,
// retired) outranked that SmartAI and is gone. The priestesses' rituals (See Raptor, Be Raptor) are in zone_stranglethorn_zg_visions.cpp.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "SpellInfo.h"
#include "ObjectMgr.h"
#include "DBCStores.h"
#include "ScriptedGossip.h"
#include "WorldSession.h"

enum Spells
{
    SPELL_GEN_QUEST_INVISIBILITY_1 = 49414,
};

/*######
## Emerine Junis 43885
## The static one stands at the Rebel Camp. Emerine's Telling-Sphere (60273 -> 82269 Summon Emerine, personal, 120 s) summons a copy
## anywhere in Northern Stranglethorn for the turn-in of 26729-26731. The copy shows herself after 500 ms (49414 comes from the
## template addon), greets her summoner (internal notes stranglethorn-vale C dossier E-C2: "Hello again." / "You rang?" / "Need
## something?", broadcast 44309-44311, personal) and goes when he is more than 60 yd away.
######*/

enum EmerineTexts
{
    SAY_EMERINE_GREETING = 0
};

struct npc_stranglethorn_emerine : public ScriptedAI
{
    npc_stranglethorn_emerine(Creature* creature) : ScriptedAI(creature) { }

    TaskScheduler scheduler;
    ObjectGuid summonerGUID;
    bool greeted = false;

    void IsSummonedBy(Unit* summoner) override
    {
        summonerGUID = summoner->GetGUID();
    }

    void Reset() override
    {
        if (me->GetDBTableGUIDLow())
            return;

        // Reset runs again after an evade: start the two tasks afresh rather than doubling them
        scheduler.CancelAll();

        scheduler
            .Schedule(Milliseconds(500), [this](TaskContext /*context*/)
        {
            me->RemoveAurasDueToSpell(SPELL_GEN_QUEST_INVISIBILITY_1); // not phasing quest yet

            // Once she can be seen, and only once: said to the summoner alone (TextRange personal)
            if (!greeted)
                if (Player* owner = ObjectAccessor::GetPlayer(*me, summonerGUID))
                {
                    greeted = true;
                    Talk(SAY_EMERINE_GREETING, owner);
                }
        });

        scheduler
            .Schedule(Seconds(10), [this](TaskContext context)
        {
            // Check if summoner leave us (default remove 2m)
            if (Player* owner = ObjectAccessor::GetPlayer(*me, summonerGUID))
                if (me->GetExactDist2d(owner) > 60.0f)
                    me->DespawnOrUnsummon();

            context.Repeat(Seconds(3));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }
};

/*######
## Bad Medicine 26732: the 7th Jungle Remedy launches Just Hatched 26738
## Sourced (internal notes stranglethorn-vale C dossier E-C1, A1 H2): during Bad Medicine, when the 7th remedy lands, Just Hatched pops up
## (auto-accept, Flags 0x80000) with its start item, the Lashtail Raptor Egg Fragment 58165; hotfix 2010-12-07: only inside Northern
## Stranglethorn, else Corporal Sethman 1422 offers it (he still does: the fallback, also for full bags). Ours: the quest is added
## server-side half a second after Bad Medicine turns complete (not from inside the loot / item-store call that completed it), and
## the details window is shown as the pop-up, and the questgiver hatchling 42736 is summoned (79648, as the egg does); the accept the client may send back is refused by the accept handler harmlessly (the
## quest is already in the log).
######*/

enum BadMedicine
{
    QUEST_JUST_HATCHED              = 26738,
    ZONE_NORTHERN_STRANGLETHORN     = 33,       // also an area: the open jungle reports zone 5339 with area 33
    SPELL_SUMMON_QUESTGIVER_HATCHLING = 79648,  // SUMMON 42736, SummonProperties 2882 (slot 6: a new one replaces the old)
};

class quest_stranglethorn_bad_medicine : public QuestScript
{
public:
    quest_stranglethorn_bad_medicine() : QuestScript("quest_stranglethorn_bad_medicine") { }

    void OnQuestStatusChange(Player* player, Quest const* /*quest*/, QuestStatus oldStatus, QuestStatus newStatus) override
    {
        if (oldStatus != QUEST_STATUS_INCOMPLETE || newStatus != QUEST_STATUS_COMPLETE || !player->IsInWorld())
            return;

        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || player->GetSession()->PlayerLogout()
                || (player->GetZoneId() != ZONE_NORTHERN_STRANGLETHORN && !sDBCManager.IsInArea(player->GetAreaId(), ZONE_NORTHERN_STRANGLETHORN)))
                return;

            Quest const* hatched = sObjectMgr->GetQuestTemplate(QUEST_JUST_HATCHED);
            if (!hatched || player->GetQuestStatus(QUEST_JUST_HATCHED) != QUEST_STATUS_NONE || player->GetQuestRewardStatus(QUEST_JUST_HATCHED))
                return;

            // Every rule a quest giver would apply (level, race, chain, exclusive groups)
            if (!player->CanTakeQuest(hatched, false))
                return;

            // The hatchling hatches and follows (wiki; 2010-11-24 [+42]: even when the pop-up fails on full bags); the egg's own use casts
            // the same summon, whose slot replaces rather than doubles her
            player->CastSpell(player, SPELL_SUMMON_QUESTGIVER_HATCHLING, true);

            // The quest itself needs room for the egg; otherwise Sethman offers it
            if (!player->CanAddQuest(hatched, true))
                return;

            player->AddQuestAndCheckCompletion(hatched, nullptr);
            player->PlayerTalkClass->SendQuestGiverQuestDetails(hatched, player->GetGUID(), true);
        }, 500);
    }
};

void AddSC_stranglethorn_vale()
{
    new creature_script<npc_stranglethorn_emerine>("npc_stranglethorn_emerine");
    new quest_stranglethorn_bad_medicine();
}

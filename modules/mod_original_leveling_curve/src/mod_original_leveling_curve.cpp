/*
* This file is part of the Legends of Azeroth Pandaria Project. See THANKS file for Copyright information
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

/*
 * OriginalLevelingCurve: the experience needed per level as it was before the Cataclysm and Mists of
 * Pandaria reductions, for the levels listed in the world table `player_xp_for_level_original`
 * (sql/updates/world/2026_10_27_05_world.sql). Every other level keeps `player_xp_for_level`.
 *
 * The option is the line `OriginalLevelingCurve = 1` in worldserver.conf, read once, at startup
 * (config/original_leveling_curve.conf.dist describes it).
 */

#include "Config.h"
#include "DatabaseEnv.h"
#include "Log.h"
#include "ObjectMgr.h"
#include "ScriptMgr.h"

class OriginalLevelingCurveWorldScript : public WorldScript
{
public:
    OriginalLevelingCurveWorldScript() : WorldScript("OriginalLevelingCurveWorldScript") { }

    // At startup this runs once, after ObjectMgr::LoadPlayerInfo has filled the experience table and
    // before the world accepts players.
    void OnConfigLoad(bool reload) override
    {
        if (reload)
        {
            // The experience table is only changed at startup
            if (IsEnabledInConfig() != _enabled)
                TC_LOG_ERROR("server.loading", "OriginalLevelingCurve option can't be changed at config reload, using current value (%u).", uint32(_enabled));
            return;
        }

        _enabled = IsEnabledInConfig();
        if (!_enabled)
            return;

        //                                                0    1
        QueryResult result = WorldDatabase.Query("SELECT lvl, xp_for_next_level FROM player_xp_for_level_original");
        if (!result)
        {
            TC_LOG_ERROR("sql.sql", "OriginalLevelingCurve is enabled but `player_xp_for_level_original` is empty, using `player_xp_for_level`.");
            return;
        }

        uint32 count = 0;
        do
        {
            Field* fields = result->Fetch();
            uint8 level = fields[0].GetUInt8();
            uint32 xp = fields[1].GetUInt32();

            if (!xp)
            {
                TC_LOG_ERROR("sql.sql", "Level %u has no experience in `player_xp_for_level_original`, using `player_xp_for_level`.", uint32(level));
                continue;
            }

            // Levels at or above MaxPlayerLevel are not in the table
            if (sObjectMgr->SetXPForLevel(level, xp))
                ++count;
        }
        while (result->NextRow());

        TC_LOG_INFO("server.loading", ">> Using the original leveling curve for %u levels", count);
    }

private:
    static bool IsEnabledInConfig()
    {
        // Quiet: the key is optional in worldserver.conf
        return sConfigMgr->GetBoolDefault("OriginalLevelingCurve", false, true);
    }

    bool _enabled = false;
};

extern void AddSC_mod_original_leveling_curve()
{
    new OriginalLevelingCurveWorldScript();
}

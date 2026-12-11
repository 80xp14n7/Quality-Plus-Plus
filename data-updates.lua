-- ============================================================
-- Quality ++ data-updates.lua
-- ============================================================

require("__More-Quality-Plus-Plus__.prototypes.quality")

----------------------------------------------------------------
-- List ONLY base qualities (these have settings)
----------------------------------------------------------------

local base_qualities = {
  "mythical",
  "masterwork",
  "wondrous",
  "artifactual"
}

----------------------------------------------------------------
-- Apply startup settings to base qualities only
----------------------------------------------------------------

for _, q in ipairs(base_qualities) do
  local proto = data.raw.quality[q]
  if proto then
    local level = settings.startup[q .. "-level"]
    if level then proto.level = level.value end

    local next_prob = settings.startup[q .. "-next-probability"]
    if next_prob then proto.next_probability = next_prob.value end

    local beacon = settings.startup[q .. "-beacon-power-usage-multiplier"]
    if beacon then proto.beacon_power_usage_multiplier = beacon.value end

    local drill = settings.startup[q .. "-mining-drill-resource-drain-multiplier"]
    if drill then proto.mining_drill_resource_drain_multiplier = drill.value end

    local science = settings.startup[q .. "-science-pack-drain-multiplier"]
    if science then proto.science_pack_drain_multiplier = science.value end

    local crafting =
      settings.startup[q .. "-crafting-machine-energy-usage-multiplier"]
    if crafting then
      proto.crafting_machine_energy_usage_multiplier = crafting.value
    end
  end
end

----------------------------------------------------------------
-- Compatibility hooks
----------------------------------------------------------------


require("__More-Quality-Plus-Plus__.prototypes.compatibility.qualitybiolab")
require("__More-Quality-Plus-Plus__.prototypes.compatibility.player-recycling")
require("__More-Quality-Plus-Plus__.prototypes.compatibility.customizable-quality-names")
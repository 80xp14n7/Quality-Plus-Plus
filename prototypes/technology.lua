-- ============================================================
-- Quality ++ prototypes/technology.lua
-- ============================================================

require("__More-Quality-Plus-Plus__.prototypes.quality")

----------------------------------------------------------------
-- Build full quality list
----------------------------------------------------------------

local mod_qualities = {
  "mythical",
  "masterwork",
  "wondrous",
  "artifactual"
}

local extra_count = settings.startup["qpp-extra-quality-count"]
  and settings.startup["qpp-extra-quality-count"].value
  or 0

for i = 1, extra_count do
  table.insert(mod_qualities, "transcendent_" .. i)
end

----------------------------------------------------------------
-- Determine enabled qualities
----------------------------------------------------------------

local enabled = {}

for _, q in ipairs(mod_qualities) do
  if settings.startup["sep-multiplier-header-m-" .. q] then
    -- Base qualities: respect user toggle
    if settings.startup["sep-multiplier-header-m-" .. q].value then
      table.insert(enabled, q)
    end
  else
    -- Procedural qualities: always enabled
    table.insert(enabled, q)
  end
end


----------------------------------------------------------------
-- Build unlock effects
----------------------------------------------------------------

local unlock_effects = {}

for _, q in ipairs(enabled) do
  table.insert(unlock_effects, {
    type = "unlock-quality",
    quality = q
  })
end

----------------------------------------------------------------
-- Inject into legendary-quality technology
----------------------------------------------------------------

local legendary_tech = data.raw.technology["legendary-quality"]
if legendary_tech then
  legendary_tech.effects = legendary_tech.effects or {}

  -- Prevent duplicates (important when reloading)
  local existing = {}
  for _, eff in ipairs(legendary_tech.effects) do
    if eff.type == "unlock-quality" then
      existing[eff.quality] = true
    end
  end

  for _, eff in ipairs(unlock_effects) do
    if not existing[eff.quality] then
      table.insert(legendary_tech.effects, eff)
    end
  end
end

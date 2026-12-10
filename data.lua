-- ============================================================
-- Quality ++ data.lua
-- ============================================================

require("__More-Quality-Plus-Plus__.prototypes.technology")
require("__More-Quality-Plus-Plus__.prototypes.quality")

----------------------------------------------------------------
-- Legendary chaining
----------------------------------------------------------------

local legendary = data.raw.quality["legendary"]
if legendary then
  -- Vanilla normal..epic all use next_probability = 1; the 10x drop per
  -- extra tier comes from chain_probability. Keep legendary consistent so
  -- legendary -> mythical shows the same chance as normal -> uncommon.
  legendary.next_probability = 1
  legendary.chain_probability = 0.1
end

----------------------------------------------------------------
-- UI dropdown threshold
-- Increase dynamically to cover generated qualities
----------------------------------------------------------------

local extra_count = settings.startup["qpp-extra-quality-count"]
  and settings.startup["qpp-extra-quality-count"].value
  or 0

local BASE_QUALITY_COUNT = 18 -- vanilla + base Quality++
local TOTAL_QUALITIES = BASE_QUALITY_COUNT + extra_count

if data.raw["utility-constants"]
and data.raw["utility-constants"].default
and data.raw["utility-constants"].default.quality_selector_dropdown_threshold then
  data.raw["utility-constants"].default.quality_selector_dropdown_threshold =
    math.max(TOTAL_QUALITIES, 18)
end
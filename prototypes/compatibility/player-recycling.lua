-- Compatibility with Player Recycling (PickledCow/player-recycling).
--
-- That mod rolls the player's quality over a hardcoded vanilla list
-- (normal..legendary) in its own control stage, so this file cannot extend
-- its roll to our tiers. What we can guarantee from the data stage:
-- every added quality is unlocked together with legendary-quality (see
-- prototypes/technology.lua), so is_quality_unlocked() checks pass and the
-- added tiers behave like vanilla ones everywhere else.
if not mods["player-recycling"] then
    return
end

-- Make sure all enabled added qualities are unlocked by legendary-quality,
-- mirroring prototypes/technology.lua, in case load order changes anything.
local tech = data.raw.technology["legendary-quality"]
if tech then
    tech.effects = tech.effects or {}
    local existing = {}
    for _, eff in ipairs(tech.effects) do
        if eff.type == "unlock-quality" then
            existing[eff.quality] = true
        end
    end
    for quality_name, _ in pairs(data.raw.quality) do
        if not existing[quality_name]
        and quality_name ~= "normal" and quality_name ~= "uncommon"
        and quality_name ~= "rare" and quality_name ~= "epic"
        and quality_name ~= "legendary" and quality_name ~= "unknown"
        and not data.raw.quality[quality_name].hidden then
            table.insert(tech.effects, { type = "unlock-quality", quality = quality_name })
        end
    end
end

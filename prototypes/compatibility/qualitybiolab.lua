if not mods["QualityBioLab"] then
    return
end

-- QualityBioLab biolabs drain science packs using each quality's
-- science_pack_drain_multiplier. Keep it on the mod's own level-based
-- formula (1 - level/100) for every added quality, including the
-- procedural transcendent tiers, instead of a hardcoded descending list.

local qualities = {"mythical", "masterwork", "wondrous", "artifactual"}

local extra_count = settings.startup["qpp-extra-quality-count"]
  and settings.startup["qpp-extra-quality-count"].value
  or 0
for i = 1, extra_count do
    qualities[#qualities + 1] = "transcendent_" .. i
end

for _, q in ipairs(qualities) do
    local proto = data.raw.quality[q]
    if proto and proto.level then
        proto.science_pack_drain_multiplier = math.max(1 - proto.level / 100, 0)
    end
end

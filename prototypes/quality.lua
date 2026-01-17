-- quality.lua

local EXTRA_COUNT = settings.startup["qpp-extra-quality-count"].value

----------------------------------------------------------------
-- Base qualities
----------------------------------------------------------------

local mod_qualities = {
	"mythical",
	"masterwork",
	"wondrous",
	"artifactual"
}

local quality_defs = {
	mythical = {
		type = "quality",
		name = "mythical",
		level = 6,
		order = "f",
		color = {214, 169, 32, 255},
		next_probability = 0.1,
		subgroup = "qualities",
		icon = "__Quality-Plus-Plus__/graphics/icons/quality-mythical.png",
		beacon_power_usage_multiplier = 1/8,
		mining_drill_resource_drain_multiplier = 1/8,
		science_pack_drain_multiplier = 94/100,
		crafting_machine_energy_usage_multiplier = 2/3,
	},
	masterwork = {
		type = "quality",
		name = "masterwork",
		level = 7,
		order = "g",
		color = {230, 11, 30, 255},
		next_probability = 0.1,
		subgroup = "qualities",
		icon = "__Quality-Plus-Plus__/graphics/icons/quality-masterwork.png",
		beacon_power_usage_multiplier = 1/10,
		mining_drill_resource_drain_multiplier = 1/10,
		science_pack_drain_multiplier = 93/100,
		crafting_machine_energy_usage_multiplier = 1/2,
	},
	wondrous = {
		type = "quality",
		name = "wondrous",
		level = 8,
		order = "h",
		color = {217, 13, 145, 255},
		next_probability = 0.1,
		subgroup = "qualities",
		icon = "__Quality-Plus-Plus__/graphics/icons/quality-wondrous.png",
		beacon_power_usage_multiplier = 1/12,
		mining_drill_resource_drain_multiplier = 1/12,
		science_pack_drain_multiplier = 92/100,
		crafting_machine_energy_usage_multiplier = 1/3,
	},
	artifactual = {
		type = "quality",
		name = "artifactual",
		level = 10,
		order = "i",
		color = {98, 181, 179, 255},
		next_probability = 0.0,
		subgroup = "qualities",
		icon = "__Quality-Plus-Plus__/graphics/icons/quality-artifactual.png",
		beacon_power_usage_multiplier = 1/20,
		mining_drill_resource_drain_multiplier = 1/20,
		science_pack_drain_multiplier = 90/100,
		crafting_machine_energy_usage_multiplier = 1/4,
	},
}

----------------------------------------------------------------
-- Procedural qualities
----------------------------------------------------------------

local BASE_LEVEL = quality_defs.artifactual.level
local BASE_ORDER = string.byte("i")
local BASE_ICON  = quality_defs.artifactual.icon

for i = 1, EXTRA_COUNT do
	local name = "transcendent_" .. i

	mod_qualities[#mod_qualities + 1] = name

	quality_defs[name] = {
		type = "quality",
		name = name,
		level = BASE_LEVEL + i,
		order = string.char(BASE_ORDER + i),
		subgroup = "qualities",
		icon = BASE_ICON,

		next_probability = math.max(0.1 - (i * 0.0005), 0),

		beacon_power_usage_multiplier = 1 / (20 + i),
		mining_drill_resource_drain_multiplier = 1 / (20 + i),
		science_pack_drain_multiplier = math.max(0.90 - (i * 0.0003), 0.80),
		crafting_machine_energy_usage_multiplier = math.max(0.25 - (i * 0.0005), 0.10),

		color = {
			100 + (i * 3) % 155,
			180 - (i * 2) % 120,
			200 + (i * 5) % 55,
			255
		}
	}
end

----------------------------------------------------------------
-- Enable filtering
----------------------------------------------------------------

local enabled = {}
for _, q in ipairs(mod_qualities) do
	if settings.startup["sep-multiplier-header-m-" .. q]
	   and settings.startup["sep-multiplier-header-m-" .. q].value then
		table.insert(enabled, q)
	end
end

----------------------------------------------------------------
-- Register hidden prototypes
----------------------------------------------------------------

for _, q in ipairs(mod_qualities) do
	local def = table.deepcopy(quality_defs[q])
	def.hidden = true
	data:extend{ def }
end

----------------------------------------------------------------
-- Register visible + chain
----------------------------------------------------------------

for idx, q in ipairs(enabled) do
	local def = table.deepcopy(quality_defs[q])
	local next_q = enabled[idx + 1]

	if next_q then
		def.next = next_q
	end

	def.hidden = false
	data:extend{ def }
end

----------------------------------------------------------------
-- Hook into legendary
----------------------------------------------------------------

local first_q = enabled[1]
if first_q and data.raw.quality["legendary"] then
	data.raw.quality["legendary"].next = first_q
end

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

-- chain_probability per mod tier: harmonic scaling chain(k) = (k+1)/(k+2), capped at
-- 0.995, so the cumulative cascade telescopes: P(reach tier k) ~ 0.6/(k+1) of the entry
-- roll. The cap keeps the chain strictly < 1 even at the 32767-tier setting (it binds
-- from k >= 198; at the default 120 tiers the max chain is 129/130 ~ 0.9923), so no roll
-- ever teleports to the top.
local function chainProb(k)
	return math.min((k + 1) / (k + 2), 0.995)
end

local quality_defs = {
	mythical = {
		type = "quality",
		name = "mythical",
		level = 6,
		order = "f",
		color = {214, 169, 32, 255},
		next_probability = 1,
		chain_probability = chainProb(5),
		subgroup = "qualities",
		icon = "__More-Quality-Plus-Plus__/graphics/icons/quality-mythical.png",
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
		next_probability = 1,
		chain_probability = chainProb(6),
		subgroup = "qualities",
		icon = "__More-Quality-Plus-Plus__/graphics/icons/quality-masterwork.png",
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
		next_probability = 1,
		chain_probability = chainProb(7),
		subgroup = "qualities",
		icon = "__More-Quality-Plus-Plus__/graphics/icons/quality-wondrous.png",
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
		next_probability = 1,
		chain_probability = chainProb(8),
		subgroup = "qualities",
		icon = "__More-Quality-Plus-Plus__/graphics/icons/quality-artifactual.png",
		beacon_power_usage_multiplier = 1/20,
		mining_drill_resource_drain_multiplier = 1/20,
		science_pack_drain_multiplier = 90/100,
		crafting_machine_energy_usage_multiplier = 1/4,
	},
}

----------------------------------------------------------------
-- Procedural qualities
----------------------------------------------------------------

-- h, s, v in [0,1], returns r,g,b in [0,255]
function HSVtoRGB(h, s, v)
    local r, g, b

    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)

    i = i % 6

    if i == 0 then r, g, b = v, t, p
    elseif i == 1 then r, g, b = q, v, p
    elseif i == 2 then r, g, b = p, v, t
    elseif i == 3 then r, g, b = p, q, v
    elseif i == 4 then r, g, b = t, p, v
    elseif i == 5 then r, g, b = v, p, q
    end

    return math.floor(r * 255), math.floor(g * 255), math.floor(b * 255)
end

-- Config
-- Golden-ratio conjugate: stepping the hue by this fraction of the color
-- wheel keeps every consecutive color maximally distinct (no repeating
-- sequence), while saturation stays high and value only dips gently so
-- icons remain vivid even at high indices.
local GOLDEN_RATIO_CONJ = 0.6180339887498949
local SATURATION = 0.9
local MIN_VALUE = 0.75
local VALUE_STEP = 0.01
local GROUP_SIZE = 10

-- Get color for transcendent quality index i (1-based)
function getColor(i)
    local h = (i * GOLDEN_RATIO_CONJ) % 1
    local s = SATURATION
    local v = math.max(MIN_VALUE, 1 - VALUE_STEP * math.floor((i - 1) / GROUP_SIZE))

    local r, g, b = HSVtoRGB(h, s, v)
    return {r, g, b, 255}  -- final RGBA
end

local BASE_LEVEL = quality_defs.artifactual.level

-- Level scaling: quality chain index k (0=normal .. 8=artifactual, 9+=transcendent).
-- Every 13 indices, 4 levels are skipped: +1 extra after index == 3 or 7 (mod 13),
-- +2 extra after index == 11 (mod 13). Reproduces: 0,1,2,3,5,6,7,8,10,11,12,13,16,...
local function levelGap(prev_index)
	local m = prev_index % 13
	if m == 11 then return 3 end
	if m == 3 or m == 7 then return 2 end
	return 1
end

-- Naming: indices 9..12 are the fixed specials; from index 13 on, quality k is
-- "<name of index k-13n> Transcendent n" with n = floor((k-13)/13)+1, so the 13-quality
-- cycle repeats as Normal Transcendent 1.., Divine Transcendent 1.., Normal Transcendent 2..
local BASE_NAMES = {
	"normal", "uncommon", "rare", "epic", "legendary",
	"mythical", "masterwork", "wondrous", "artifactual",
}
local SPECIAL_NAMES = {
	[9] = "tier_astral", [10] = "tier_ethereal",
	[11] = "tier_celestial", [12] = "tier_divine",
}

local function chainName(k)
	local special = SPECIAL_NAMES[k]
	if special then
		return {"quality-name." .. special}
	end
	local n = math.floor((k - 13) / 13) + 1
	local prefix_idx = k - 13 * n
	local prefix
	if prefix_idx < 9 then
		prefix = {"quality-name." .. BASE_NAMES[prefix_idx + 1]}
	else
		prefix = {"quality-name." .. SPECIAL_NAMES[prefix_idx]}
	end
	return {"quality-name.transcendent_tier", prefix, tostring(n)}
end

local function getTranscendentIcon(color)
	return {
		{
			icon = "__More-Quality-Plus-Plus__/graphics/icons/quality-transcendent_blank.png",
			icon_size = 64,
			tint = color
		}
	}
end

local prev_level = BASE_LEVEL
for i = 1, EXTRA_COUNT do
	local name = "transcendent_" .. i
	local color = getColor(i)
	local k = 8 + i
	prev_level = prev_level + levelGap(k - 1)

	mod_qualities[#mod_qualities + 1] = name

	quality_defs[name] = {
		type = "quality",
		name = name,
		localised_name = chainName(k),
		level = prev_level,
		order = "z[quality]-" .. string.format("%05d", i),
		subgroup = "qualities",

		icons = getTranscendentIcon(color),

		next_probability = 1,
		chain_probability = chainProb(k),

		beacon_power_usage_multiplier = 1 / math.min(20 + i, 99), -- engine min is 0.01; 1/99 stays strictly above it (float32-safe)
		mining_drill_resource_drain_multiplier = 1 / math.min(20 + i, 99),
		science_pack_drain_multiplier = math.max(0.90 - (i * 0.0003), 0.80),
		crafting_machine_energy_usage_multiplier = math.max(0.25 - (i * 0.0005), 0.10),

		color = color
	}
end
----------------------------------------------------------------
-- Enable filtering
----------------------------------------------------------------

local enabled = {}

for _, q in ipairs(mod_qualities) do
	if quality_defs[q] then
		if settings.startup["sep-multiplier-header-m-"..q] then
			if settings.startup["sep-multiplier-header-m-"..q].value then
				table.insert(enabled, q)
			end
		else
			-- Procedural qualities: always enabled
			table.insert(enabled, q)
		end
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

-- ============================================================
-- Quality ++ settings.lua
-- ============================================================

----------------------------------------------------------------
-- Base qualities
----------------------------------------------------------------

local mod_qualities = {
  "mythical",
  "masterwork",
  "wondrous",
  "artifactual"
}

----------------------------------------------------------------
-- Default values
----------------------------------------------------------------

local default_levels = {
  mythical    = 6,
  masterwork  = 7,
  wondrous    = 8,
  artifactual = 10,
}

local default_next_prob = {
  mythical    = 0.10,
  masterwork  = 0.10,
  wondrous    = 0.10,
  artifactual = 0.00,
}

local default_beacon = {
  mythical    = 1/8,
  masterwork  = 1/10,
  wondrous    = 1/12,
  artifactual = 1/20,
}

local default_drill = {
  mythical    = 1/8,
  masterwork  = 1/10,
  wondrous    = 1/12,
  artifactual = 1/20,
}

local default_science = {
  mythical    = 1 - (default_levels.mythical / 100),
  masterwork  = 1 - (default_levels.masterwork / 100),
  wondrous    = 1 - (default_levels.wondrous / 100),
  artifactual = 1 - (default_levels.artifactual / 100),
}

local default_crafting = {
  mythical    = 2/3,
  masterwork  = 1/2,
  wondrous    = 1/3,
  artifactual = 1/4,
}

----------------------------------------------------------------
-- Global balancing header
----------------------------------------------------------------

data:extend({
  {
    type = "bool-setting",
    name = "sep-multiplier-header",
    setting_type = "startup",
    order = "0-a-0",
    default_value = false,
    allow_blank = true,
    localised_name = {
      "",
      "[font=default-bold]======== Balancing Settings ========[/font]"
    }
  },
  {
    type = "int-setting",
    name = "qpp-extra-quality-count",
    setting_type = "startup",
    order = "0-a-1",
    minimum = 0,
    maximum = 200,
    default_value = 50
  }
})

----------------------------------------------------------------
-- Generate extra qualities (procedural)
----------------------------------------------------------------

local EXTRA_COUNT = settings.startup["qpp-extra-quality-count"].value
local BASE_LEVEL  = default_levels.artifactual

for i = 1, EXTRA_COUNT do
  local q = "transcendent_" .. i

  table.insert(mod_qualities, q)

  default_levels[q]    = BASE_LEVEL + i
  default_next_prob[q] = math.max(0.10 - (i * 0.0005), 0)
  default_beacon[q]    = 1 / (20 + i)
  default_drill[q]     = 1 / (20 + i)
  default_science[q]   = math.max(0.90 - (i * 0.0003), 0.80)
  default_crafting[q]  = math.max(0.25 - (i * 0.0005), 0.10)
end

----------------------------------------------------------------
-- Helpers
----------------------------------------------------------------

local function firstToUpper(str)
  return (str:gsub("^%l", string.upper))
end

----------------------------------------------------------------
-- Per-quality settings
----------------------------------------------------------------

for i, q in ipairs(mod_qualities) do
  data:extend({
    {
      type = "bool-setting",
      name = "sep-multiplier-header-m-" .. q,
      setting_type = "startup",
      order = i .. "-a-" .. q,
      default_value = true,
      allow_blank = true,
      localised_name = {
        "",
        "[font=default-bold]============ " ..
          firstToUpper(q) ..
        " ============[/font]"
      }
    },
    {
      type = "int-setting",
      name = q .. "-level",
      setting_type = "startup",
      order = i .. "-b-" .. q,
      minimum = 1,
      default_value = default_levels[q],
    },
    {
      type = "double-setting",
      name = q .. "-next-probability",
      setting_type = "startup",
      order = i .. "-c-" .. q,
      minimum = 0.0,
      maximum = 1.0,
      default_value = default_next_prob[q],
    },
    {
      type = "double-setting",
      name = q .. "-beacon-power-usage-multiplier",
      setting_type = "startup",
      order = i .. "-d-" .. q,
      minimum = 0.0,
      default_value = default_beacon[q],
    },
    {
      type = "double-setting",
      name = q .. "-mining-drill-resource-drain-multiplier",
      setting_type = "startup",
      order = i .. "-e-" .. q,
      minimum = 0.0,
      maximum = 1.0,
      default_value = default_drill[q],
    },
    {
      type = "double-setting",
      name = q .. "-science-pack-drain-multiplier",
      setting_type = "startup",
      order = i .. "-f-" .. q,
      minimum = 0.0,
      maximum = 1.0,
      default_value = default_science[q],
    },
    {
      type = "double-setting",
      name = q .. "-crafting-machine-energy-usage-multiplier",
      setting_type = "startup",
      order = i .. "-g-" .. q,
      minimum = 0.01,
      default_value = default_crafting[q],
    },
  })
end

----------------------------------------------------------------
-- Customizable Quality Names compatibility
-- (unchanged, safe)
----------------------------------------------------------------

if mods["customizable-quality-names"] then

  local default_names = {
    normal      = "Standard",
    uncommon    = "Improved",
    rare        = "Superior",
    epic        = "Exceptional",
    legendary   = "Flawless",
    mythical    = "Refined",
    masterwork  = "Masterwork",
    wondrous    = "Precise",
    artifactual = "Perfect",
  }

  local qualities = {
    "normal","uncommon","rare","epic","legendary",
    "mythical","masterwork","wondrous","artifactual"
  }

  local quality_settings = {}

  table.insert(quality_settings, {
    type = "bool-setting",
    name = "sep-custom-names",
    setting_type = "startup",
    order = "0-0",
    default_value = false,
    allow_blank = true,
    localised_name = {
      "",
      "[font=default-bold]=== Customizable Quality Names ===[/font]"
    }
  })

  for i, quality_name in ipairs(qualities) do
    table.insert(quality_settings, {
      type = "string-setting",
      name = quality_name .. "-custom-name-compat",
      setting_type = "startup",
      order = "0-" .. tostring(i),
      default_value = default_names[quality_name],
      localised_name = {
        "",
        {"quality-name." .. quality_name},
        " ([img=quality." .. quality_name .. "])"
      }
    })
  end

  table.insert(quality_settings, {
    type = "bool-setting",
    name = "sep-custom-names-end",
    setting_type = "startup",
    order = "0-999",
    default_value = false,
    allow_blank = true,
    localised_name = {
      "",
      "[font=default-bold]===============================[/font]"
    }
  })

  data:extend(quality_settings)
end

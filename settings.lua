-- ============================================================
-- Quality ++ settings.lua
-- ============================================================

----------------------------------------------------------------
-- Base qualities (ONLY declared here)
----------------------------------------------------------------

local mod_qualities = {
  "mythical",
  "masterwork",
  "wondrous",
  "artifactual"
}

----------------------------------------------------------------
-- Default values (constants only)
----------------------------------------------------------------

local default_levels = {
  mythical    = 6,
  masterwork  = 7,
  wondrous    = 8,
  artifactual = 10,
}

-- next_probability is 1 for every quality that has a next tier (vanilla
-- normal..epic all use 1); the 10x drop per extra tier comes from
-- chain_probability = 0.1 on the prototypes, not from this value.
local default_next_prob = {
  mythical    = 1.0,
  masterwork  = 1.0,
  wondrous    = 1.0,
  artifactual = 1.0,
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
-- Global balancing header + quality count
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
    maximum = 32767, -- int16 max
    default_value = 120
  }
})

----------------------------------------------------------------
-- Helpers
----------------------------------------------------------------

local function firstToUpper(str)
  return (str:gsub("^%l", string.upper))
end

----------------------------------------------------------------
-- Base quality settings ONLY
-- (Generated qualities are tuned via formulas later)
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
-- Customizable Quality Names compatibility (unchanged)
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

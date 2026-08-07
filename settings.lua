-- Quality ++ settings.lua --
local mod_qualities = {"mythical","masterwork","wondrous","artifactual"}

local default_level = {
  mythical   = 6,
  masterwork = 7,
  wondrous   = 8,
  artifactual= 10,
}
local default_chain_probability = {
  mythical   = 0.10,
  masterwork = 0.10,
  wondrous   = 0.10,
  artifactual= 0.00,
}
local default_beacon_power_usage_multiplier = {
  mythical   = 1/8,
  masterwork = 1/10,
  wondrous   = 1/12,
  artifactual= 1/20,
}
local default_mining_drill_resource_drain_multiplier = {
  mythical   = 1/8,
  masterwork = 1/10,
  wondrous   = 1/12,
  artifactual= 1/20,
}
local default_science_pack_drain_multiplier = {
  mythical   = 1 - (default_level.mythical / 100),
  masterwork = 1 - (default_level.masterwork / 100),
  wondrous   = 1 - (default_level.wondrous / 100),
  artifactual= 1 - (default_level.artifactual / 100),
}
local default_crafting_machine_energy_usage_multiplier = {
  mythical   = 2/3,
  masterwork = 1/2,
  wondrous   = 1/3,
  artifactual= 1/4,
}
local default_locomotive_power = {
  mythical   = 2.2,
  masterwork = 2.4,
  wondrous   = 2.6,
  artifactual= 3.0,
}
local default_rolling_stock_max_speed = {
  mythical   = 1.18,
  masterwork = 1.21,
  wondrous   = 1.24,
  artifactual= 1.30,
}

data:extend({
  {
    type         = "bool-setting",
    name         = "sep-multiplier-header",
    setting_type = "startup",
    order        = "0-a-0",
    default_value= false,
    allow_blank   = true,
    localised_name = {"", "[font=default-bold]======== Balancing Settings ========[/font]"}
  }
})

local function firstToUpper(str)
  return (str:gsub("^%l", string.upper))
end

for i, q in ipairs(mod_qualities) do
  data:extend({
    {
    type         = "bool-setting",
    name         = "sep-multiplier-header-m-"..q,
    setting_type = "startup",
    order        = i.. "-a-"..q,
    default_value= true,
    allow_blank   = true,
    localised_name = {"", "[font=default-bold]============ ".. firstToUpper(q) .." ============[/font]"}
    },
    {
      type         = "int-setting",
      name         = q.."-level",
      setting_type = "startup",
      order        = i.. "-b-"..q,
      minimum      = 1,
      default_value= default_level[q],
    },
    {
      type         = "double-setting",
      name         = q.."-chain-probability",
      setting_type = "startup",
      order        = i.. "-c-"..q,
      minimum      = 0.0,
      maximum      = 1.0,
      default_value= default_chain_probability[q],
    },
    {
      type         = "double-setting",
      name         = q.."-beacon-power-usage-multiplier",
      setting_type = "startup",
      order        = i.. "-d-"..q,
      minimum      = 0.0,
      default_value= default_beacon_power_usage_multiplier[q],
    },
    {
      type         = "double-setting",
      name         = q.."-mining-drill-resource-drain-multiplier",
      setting_type = "startup",
      order        = i.. "-e-"..q,
      minimum      = 0.0,
      maximum      = 1.0,
      default_value= default_mining_drill_resource_drain_multiplier[q],
    },
    {
      type         = "double-setting",
      name         = q.."-science-pack-drain-multiplier",
      setting_type = "startup",
      order        = i.. "-f-"..q,
      minimum      = 0.0,
      maximum      = 1.0,
      default_value= default_science_pack_drain_multiplier[q],
    },
    {
      type         = "double-setting",
      name         = q.."-crafting-machine-energy-usage-multiplier",
      setting_type = "startup",
      order        = i.. "-g-"..q,
      minimum      = 0.01,
      default_value= default_crafting_machine_energy_usage_multiplier[q],
    },
    {
      type         = "double-setting",
      name         = q.."-locomotive-power-multiplier",
      setting_type = "startup",
      order        = i.. "-h-"..q,
      minimum      = 0.01,
      default_value= default_locomotive_power[q],
    },
    {
      type         = "double-setting",
      name         = q.."-rolling-stock-max-speed-multiplier",
      setting_type = "startup",
      order        = i.. "-i-"..q,
      minimum      = 0.01,
      default_value= default_rolling_stock_max_speed[q],
    },
  })
end

-- Code Credit: https://mods.factorio.com/mod/customizable-quality-names --

if  mods["customizable-quality-names"] then

local default_names = {
  normal     = "Standard",
  uncommon   = "Improved",
  rare       = "Superior",
  epic       = "Exceptional",
  legendary  = "Flawless",
  mythical   = "Refined",
  masterwork = "Masterwork",
  wondrous   = "Precise",
  artifactual= "Perfect",
}

local qualities = {
  "normal","uncommon","rare","epic","legendary",
  "mythical","masterwork","wondrous","artifactual"
}

local quality_settings = {}

local seperator = {
  type = "bool-setting",
  name = "sep-custom-names",
  setting_type = "startup",
  order = "0-0",
  default_value = false,
  allow_blank = true,
  localised_name = {"", "[font=default-bold]=== Customizable Quality Names ===[/font]"}
}
table.insert(quality_settings, seperator)

for i, quality_name in pairs(qualities) do
  local quality_setting = {
    type = "string-setting",
    name = quality_name .. "-custom-name-compat",
    setting_type = "startup",
    order = "0-".. tostring(i),
    default_value = default_names[quality_name],
    localised_name = {"", {"quality-name."..quality_name}, " ([img=quality."..quality_name.."])"}
  }
  table.insert(quality_settings, quality_setting)
end

local ender = {
  type = "bool-setting",
  name = "sep-custom-names-end",
  setting_type = "startup",
  order = "0-999",
  default_value = false,
  allow_blank = true,
  localised_name = {"", "[font=default-bold]===============================[/font]"}
}
table.insert(quality_settings, ender)

data:extend(quality_settings)

end

-- End Code Credit --

local lovector = require "lovector"

require "utilities"

local boop_svg, boops, boops_max, boops_rate
local boops_speed, boops_health, boops_damage

function load_boops()
    boop_svg = lovector.SVG("assets/boop.svg")
    boops = {}
    boops_max = 4
    boops_rate = 300
    boops_speed = 96
    boops_health = 240
    boops_damage = 6
end

local function spawn_boop()
  local temp_b = {}
  temp_b.x, temp_b.y = random_screen_edge(28)
  temp_b.dx, temp_b.dy = 0, 0
  temp_b.speed = boops_speed
  temp_b.facing, temp_b.radius = 0, 16
  temp_b.health, temp_b.damage = boops_health, boops_damage
  table.insert(boops, temp_b)
end

function update_boops(dt, player, ticks)
  if (ticks % boops_rate == 0 and #boops < boops_max) then spawn_boop() end
  
  for i,v in ipairs(boops) do
    remember_transform(v)
    chase_target(v, player, dt)
  end
  
  collide_enemies(boops, player, ticks, 1.1, 1.5)
  
end

function draw_boops(alpha)
  for i,v in ipairs(boops) do
    love.graphics.push()
    love.graphics.translate(lerp(v.previous_x, v.x, alpha), lerp(v.previous_y, v.y, alpha))
    love.graphics.rotate(lerp_angle(v.previous_facing, v.facing, alpha))
    boop_svg:draw(-21, -17)
    love.graphics.pop()
  end  
end


require "utilities"

local weaklings, weaklings_max, weaklings_rate
local weaklings_speed, weaklings_speed_variation, weaklings_health, weaklings_damage

function load_weaklings()
  weaklings = {}
  weaklings_max = 60
  weaklings_rate = 60
  weaklings_speed, weaklings_speed_variation = 60, 36
  weaklings_health = 60
  weaklings_damage = 2
end

local function spawn_weakling()
  local temp_w = {}
  temp_w.x, temp_w.y = random_screen_edge(14)
  temp_w.dx, temp_w.dy = 0, 0
  temp_w.speed = weaklings_speed + love.math.random(0, weaklings_speed_variation)
  temp_w.facing, temp_w.radius = 0, 8
  temp_w.health, temp_w.damage = weaklings_health, weaklings_damage
  table.insert(weaklings, temp_w)
end

function update_weaklings(dt, player, ticks)
  if (ticks % weaklings_rate == 0 and #weaklings < weaklings_max) then spawn_weakling() end
  
  for i,v in ipairs(weaklings) do
    remember_transform(v)
    chase_target(v, player, dt)
  end
  
  collide_enemies(weaklings, player, ticks, 1.6, 1.0)
  
end

function draw_weaklings(alpha)
  for i,v in ipairs(weaklings) do
    love.graphics.push()
    love.graphics.translate(lerp(v.previous_x, v.x, alpha), lerp(v.previous_y, v.y, alpha))
    love.graphics.rotate(lerp_angle(v.previous_facing, v.facing, alpha))
    local whiteness = (v.speed - weaklings_speed) / weaklings_speed_variation * 0.6
    love.graphics.setColor(1.0, 0.2 + whiteness, 0.2 + whiteness, 1.0)
    love.graphics.circle("line", 0, 0, v.radius)
    love.graphics.line(0, 0, 12, 0)
    love.graphics.pop()
  end  
end

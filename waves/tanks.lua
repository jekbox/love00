
local lovector = require "lovector"

require "utilities"

local tank1, tanks, tanks_max, tanks_rate
local tanks_speed, tanks_health, tanks_damage
local tanks_forts = {
  { x = 0.50, y = 0.05 },
  { x = 0.05, y = 0.50 },
  { x = 0.50, y = 0.95 },
  { x = 0.95, y = 0.50 },
}

function load_tanks()
    tank1 = lovector.SVG("assets/tank1.svg")
    tanks = {}
    tanks_max = 4
    tanks_rate = 360
    tanks_speed = 24
    tanks_health = 1280
    tanks_damage = 10
end

local function spawn_tank()
  print("foo")
  local temp_t = {}
  temp_t.x, temp_t.y = random_screen_edge(23)
  temp_t.dx, temp_t.dy = 0, 0
  temp_t.speed = tanks_speed
  temp_t.facing, temp_t.radius = 0, 12
  temp_t.health, temp_t.damage = tanks_health, tanks_damage
  
  -- decide which fort
  temp_t.which_fort = 1
  for i=1,#tanks do
    if (tanks[i].which_fort == temp_t.which_fort) then temp_t.which_fort = temp_t.which_fort + 1 end
  end
  
  table.insert(tanks, temp_t)
end

function update_tanks(dt, player, ticks)
  if (ticks % tanks_rate == 0 and #tanks < tanks_max) then spawn_tank() end
  
  for i,v in ipairs(tanks) do
    remember_transform(v)
    target = {
      x = math.floor(screen_w * tanks_forts[v.which_fort].x + 0.5),
      y = math.floor(screen_h * tanks_forts[v.which_fort].y + 0.5),
    }
    chase_target(v, target, dt)
  end
  
  collide_enemies(tanks, player, ticks, 0.8, 2.0)
  
end

function draw_tanks(alpha)
  for i,v in ipairs(tanks) do
    love.graphics.push()
    love.graphics.translate(lerp(v.previous_x, v.x, alpha), lerp(v.previous_y, v.y, alpha))
    love.graphics.rotate(lerp_angle(v.previous_facing, v.facing, alpha))
    tank1:draw(-17, -12)
    love.graphics.pop()
  end  
end

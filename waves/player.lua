
require "utilities"
local audio = require "audio"

function load_player()
  player = {}
  player.x, player.y = screen_w / 2, screen_h / 2
  player.dx, player.dy = 0, 0
  player.speed = 240
  player.facing, player.aiming = 0, 0
  player.previous_aiming = player.aiming
  player.shot, player.bullets = false, {}
  player.health, player.damage = 960, 12
  player.bullet_radius, player.bullet_speed, player.bullet_life = 4, 12, 60
  player.gun_offset = 24
  player.radius = 12
  player.bullet_effects = {}
  player.points=0
  remember_transform(player)
end

function reset_player()
  player.health = 960
  player.points = 0
end

function update_player(dt, ticks, input)
  remember_transform(player)
  player.previous_aiming = player.aiming
  player.dx, player.dy = input.move_x, input.move_y
  player.x = player.x + player.dx * player.speed * dt
  player.y = player.y + player.dy * player.speed * dt
  
  if (player.dx ~= 0 or player.dy ~= 0) then player.facing = math.atan2(player.dy, player.dx) end
  if (input.aim_x ~= 0 or input.aim_y ~= 0) then player.aiming = math.atan2(input.aim_y, input.aim_x) end
  
  player.shot = false
  if input.fire then
    audio.tap(player.x + math.cos(player.aiming) * player.gun_offset)
    player.shot = true
    table.insert(player.bullets, {x = player.x, y = player.y, angle = player.aiming, start_tick = ticks})
  end
  
  while #player.bullets > 0 and ticks - player.bullets[1].start_tick > player.bullet_life do
    table.remove(player.bullets, 1)
  end
  
  while #player.bullet_effects > 0 and ticks - player.bullet_effects[1].start_tick > 4 do
    table.remove(player.bullet_effects, 1)
  end
  
  if input.reset then reset_player() end
  
  return player
end

local function draw_player_indicator(alpha)
  local x = lerp(player.previous_x, player.x, alpha)
  local y = lerp(player.previous_y, player.y, alpha)
  if x >= 0 and x <= screen_w and y >= 0 and y <= screen_h then return end

  local cx, cy = screen_w / 2, screen_h / 2
  local dx, dy = x - cx, y - cy
  local tx = dx ~= 0 and cx / math.abs(dx) or math.huge
  local ty = dy ~= 0 and cy / math.abs(dy) or math.huge
  local t = math.min(tx, ty)
  local tip_x, tip_y = cx + dx * t, cy + dy * t
  local distance = math.sqrt(dx * dx + dy * dy)
  local ux, uy = dx / distance, dy / distance
  -- Equal offsets along and across the ray put the right angle at the tip.
  local size = 8
  local base_x, base_y = tip_x - ux * size, tip_y - uy * size
  local px, py = -uy * size, ux * size
  love.graphics.setColor(0.6, 0.96, 1.0, 1)
  love.graphics.polygon("fill", tip_x, tip_y, base_x + px, base_y + py, base_x - px, base_y - py)
end

function draw_player(alpha, ticks)
  
  draw_player_indicator(alpha)
  
  -- body
  love.graphics.push()
  love.graphics.translate(lerp(player.previous_x, player.x, alpha), lerp(player.previous_y, player.y, alpha))
  
  love.graphics.push()
  love.graphics.rotate(lerp_angle(player.previous_facing, player.facing, alpha))
  
  love.graphics.setColor(0.6, 0.96, 1.0, 1)
  love.graphics.circle("fill", 0, 0, 12)
  love.graphics.line(0, 0, 24, 0, 24, 0, 0, -12, 24, 0, 0, 12)
  love.graphics.setColor(0.64, 0.32, 1.0, 1)
  love.graphics.circle("fill", 0, 0, 6)
  
  love.graphics.pop()
  love.graphics.rotate(lerp_angle(player.previous_aiming, player.aiming, alpha))
  
  love.graphics.line(0, 1, 24, 1)
  love.graphics.line(0, -1, 24, -1)
  
  love.graphics.setColor(1.0, 0.64, 0.32, 1) -- color for all bullet effects currently
  love.graphics.line(0, 0, 24, 0)
  
  if (player.shot) then -- muzzle flash effect
    love.graphics.circle("fill", 24, 0, 5 + (ticks + 1) % 3)
    love.graphics.circle("line", 24, 0, 7 + ticks % 3)
  end
  
  love.graphics.pop()
  
  -- bullets
  for _, bullet in ipairs(player.bullets) do
    love.graphics.push()
    love.graphics.translate(bullet.x, bullet.y)
    love.graphics.rotate(bullet.angle)
    local age = math.max(0, ticks - bullet.start_tick - 1 + alpha)
    love.graphics.circle("line", age * player.bullet_speed + player.gun_offset, 0, player.bullet_radius)
    love.graphics.pop()
  end
  
  -- bullet hit marker effects
  for _, effect in ipairs(player.bullet_effects) do
    love.graphics.push()
    love.graphics.translate(effect.x, effect.y)
    local age = math.max(0, ticks - effect.start_tick - 1 + alpha)
    love.graphics.circle("line", 0, 0, player.bullet_radius + 3 * age)
    love.graphics.pop()
  end
end


local audio = require "audio"

function remember_transform(obj)
  obj.previous_x, obj.previous_y, obj.previous_facing = obj.x, obj.y, obj.facing
end

function lerp(a, b, alpha)
  return a + (b - a) * alpha
end

function lerp_angle(a, b, alpha)
  local difference = (b - a + math.pi) % (2 * math.pi) - math.pi
  return a + difference * alpha
end

function normalize(x, y)
  local length = math.sqrt(x*x + y*y)
  if (length > 0) then return {x/length, y/length}
  else return {0, 0}
  end
end

function random_screen_edge(margin)
  local rand = love.math.random(0, 100)
  if rand > 50 then
    if rand > 75 then return love.math.random(0, math.floor(screen_w)), -margin end
    return love.math.random(0, math.floor(screen_w)), screen_h + margin
  end
  if rand > 25 then return -margin, love.math.random(0, math.floor(screen_h)) end
  return screen_w + margin, love.math.random(0, math.floor(screen_h))
end

function chase_target(obj, target, dt)
  local chase_x, chase_y = target.x - obj.x, target.y - obj.y
  local length = math.sqrt(chase_x * chase_x + chase_y * chase_y)
  if (length > obj.speed * dt) then obj.facing = math.atan2(chase_y, chase_x) end
  local chase = normalize(chase_x, chase_y)
  obj.x = obj.x + chase[1] * obj.speed * dt
  obj.y = obj.y + chase[2] * obj.speed * dt
end

function collide_bullets(obj, player, ticks)
  local i = 1
  while i <= #player.bullets do
    local bullet = player.bullets[i]
    local distance = player.bullet_speed * (ticks - bullet.start_tick) + player.gun_offset
    local b_x = bullet.x + distance * math.cos(bullet.angle)
    local b_y = bullet.y + distance * math.sin(bullet.angle)
    local displace = {obj.x - b_x, obj.y - b_y}
    local dist = math.sqrt(displace[1] * displace[1] + displace[2] * displace[2])
    if (dist < obj.radius + player.bullet_radius) then
      audio.bff(b_x)
      obj.health = obj.health - player.damage
      if (player.health > 0) then player.points = player.points + 1 end
      table.remove(player.bullets, i)
      table.insert(player.bullet_effects, {x = b_x, y = b_y, start_tick = ticks})
    else
      i = i + 1
    end
  end
end

function collide_player(list, player)
  for i,v in ipairs(list) do
    local displace = {v.x - player.x, v.y - player.y}
    local dist = math.sqrt(displace[1] * displace[1] + displace[2] * displace[2])
    if (dist < v.radius + player.radius) and (player.health > 0) then
      audio.squeak(player.x)
      player.health = player.health - v.damage
    end
  end
end

function collide_enemies(list, player, ticks, pitch, volume)
  local i = 1
  while i <= #list do
    local enemy = list[i]
    collide_bullets(enemy, player, ticks)
    if enemy.health <= 0 then
      audio.crunch(pitch, volume, enemy.x)
      table.remove(list, i)
    else
      i = i + 1
    end
  end
  collide_player(list, player)
end

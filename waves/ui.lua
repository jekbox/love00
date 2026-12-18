local audio = require "audio"
local ui = {}
local icon_canvas, canvas_size, canvas_dpi, canvas_music, canvas_sound
local reset_button = {x = 100, y = 18, width = 150, height = 48}

function ui.load()
  love.graphics.setNewFont(24)
end

-- Use window coordinates for both drawing and touch hit-testing.
local function layout()
  local x, y, w = love.window.getSafeArea()
  local size = math.min(love.graphics.getDimensions()) * 0.065
  local margin = size * 0.25
  return x + w - margin - size * 2, y + margin, size
end

function ui.press(x, y, world_scale, player)
  local left, top, size = layout()
  if y >= top and y <= top + size and x >= left and x <= left + 2 * size then
    if x < left + size then audio.toggle_music() else audio.toggle_sound() end
    return "sound"
  end
  x, y = x / world_scale, y / world_scale
  if player and player.health <= 0 and
    x >= reset_button.x and x <= reset_button.x + reset_button.width and
    y >= reset_button.y and y <= reset_button.y + reset_button.height then
    return "reset"
  end
end

function ui.draw_world(player)
  if player.health <= 0 then
    love.graphics.setColor(0.25, 0.25, 0.25, 0.9)
    love.graphics.rectangle("fill", reset_button.x, reset_button.y, reset_button.width, reset_button.height, 6, 6)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf("Reset", reset_button.x, reset_button.y + 10, reset_button.width, "center")
    love.graphics.setColor(1, 0, 0, 1)
  else
    love.graphics.setColor(0.6, 1, 0.6, 1)
  end
  love.graphics.print("health: " .. math.max(0, player.health), 100, 80)
  if player.health > 0 then love.graphics.setColor(0.6, 1, 1, 1) end
  love.graphics.print("points: " .. player.points, 100, 120)
end

function ui.draw_screen()
  local left, top, size = layout()
  local dpi = love.graphics.getDPIScale()
  local music_on, sound_on = audio.music_enabled(), audio.sound_enabled()
  if not icon_canvas or canvas_size ~= size or canvas_dpi ~= dpi or
    canvas_music ~= music_on or canvas_sound ~= sound_on then
    canvas_size, canvas_dpi, canvas_music, canvas_sound = size, dpi, music_on, sound_on
    icon_canvas = love.graphics.newCanvas(math.ceil(size * 2 * dpi), math.ceil(size * dpi), {dpiscale = 1})
    local previous_canvas = love.graphics.getCanvas()
    love.graphics.push("all")
    love.graphics.setCanvas(icon_canvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.origin()
    love.graphics.scale(size * dpi / 48)
    love.graphics.setLineWidth(2.5)

    local function color(enabled)
      if enabled then love.graphics.setColor(1, 1, 1, 1)
      else love.graphics.setColor(1, 0.2, 0.2, 1) end
    end

    color(music_on)
    love.graphics.circle("fill", 17, 33, 4)
    love.graphics.line(21, 33, 21, 13, 32, 10, 32, 28)
    love.graphics.circle("fill", 28, 28, 4)

    color(sound_on)
    love.graphics.rectangle("fill", 57, 19, 7, 10)
    love.graphics.polygon("fill", 64, 19, 72, 12, 72, 36, 64, 29)
    love.graphics.line(76, 18, 79, 21, 79, 27, 76, 30)
    love.graphics.line(80, 13, 84, 18, 85, 24, 84, 30, 80, 35)
    love.graphics.setCanvas(previous_canvas)
    love.graphics.pop()
  end

  love.graphics.push("all")
  love.graphics.setBlendMode("alpha", "premultiplied")
  love.graphics.setColor(0.4, 0.4, 0.4, 0.4)
  love.graphics.draw(icon_canvas, left, top, 0, 1 / dpi, 1 / dpi)
  love.graphics.setBlendMode("alpha")
  love.graphics.translate(left, top)
  love.graphics.scale(size / 48)
  love.graphics.setColor(1, 0.2, 0.2, 0.4)
  love.graphics.setLineWidth(2.5)
  local function cross(x)
    love.graphics.line(x + 8, 8, x + 40, 40)
    love.graphics.line(x + 40, 8, x + 8, 40)
  end
  if not music_on then cross(0) end
  if not sound_on then cross(48) end
  love.graphics.pop()
end

return ui

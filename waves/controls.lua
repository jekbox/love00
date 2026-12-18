local controls = {}
local mobile = false
local left = {}
local right = {}
local radius = 1
local deadzone = 0.18
local gamepad_aim = false
local last_mouse_x, last_mouse_y

local function reset_stick(stick)
  stick.id = nil
  stick.x, stick.y = 0, 0
end

local function apply_deadzone(x, y)
  local length = math.sqrt(x * x + y * y)
  if length <= deadzone then return 0, 0 end
  local strength = (math.min(length, 1) - deadzone) / (1 - deadzone)
  return x / length * strength, y / length * strength
end

local function stick_vector(stick)
  if not stick.id then return 0, 0 end
  return apply_deadzone((stick.x - stick.cx) / radius, (stick.y - stick.cy) / radius)
end

function controls.load()
  local os = love.system.getOS()
  mobile = os == "Android" or os == "iOS"
end

function controls.resize(width, height)
  radius = math.min(width, height) * 0.12
  controls.reset()
end

function controls.reset()
  reset_stick(left)
  reset_stick(right)
end

function controls.touchpressed(id, x, y)
  if not mobile then return end
  local width = love.graphics.getWidth()
  local stick = x < width / 2 and left or right
  if stick.id then return end
  stick.id, stick.cx, stick.cy, stick.x, stick.y = id, x, y, x, y
end

function controls.touchmoved(id, x, y)
  for _, stick in ipairs({left, right}) do
    if stick.id == id then stick.x, stick.y = x, y end
  end
end

function controls.touchreleased(id)
  for _, stick in ipairs({left, right}) do
    if stick.id == id then reset_stick(stick) end
  end
end

-- Mouse positions are in window coordinates, so convert them to world coordinates.
function controls.read(player_x, player_y, world_scale)
  local input = {reset = love.keyboard.isDown("backspace")}
  if mobile then
    input.move_x, input.move_y = stick_vector(left)
    input.aim_x, input.aim_y = stick_vector(right)
    input.fire = input.aim_x ~= 0 or input.aim_y ~= 0
    return input
  end

  local x, y = 0, 0
  if love.keyboard.isDown("w") then y = y - 1 end
  if love.keyboard.isDown("s") then y = y + 1 end
  if love.keyboard.isDown("a") then x = x - 1 end
  if love.keyboard.isDown("d") then x = x + 1 end
  local direction = normalize(x, y)
  local mouse_x, mouse_y = love.mouse.getPosition()
  input.move_x, input.move_y = direction[1], direction[2]
  input.aim_x, input.aim_y = mouse_x / world_scale - player_x, mouse_y / world_scale - player_y
  input.fire = love.keyboard.isDown("space")

  local gamepad
  for _, joystick in ipairs(love.joystick.getJoysticks()) do
    if joystick:isConnected() and joystick:isGamepad() then gamepad = joystick; break end
  end
  if gamepad then
    local move_x, move_y = apply_deadzone(gamepad:getGamepadAxis("leftx"), gamepad:getGamepadAxis("lefty"))
    local aim_x, aim_y = apply_deadzone(gamepad:getGamepadAxis("rightx"), gamepad:getGamepadAxis("righty"))
    if x == 0 and y == 0 then input.move_x, input.move_y = move_x, move_y end
    if mouse_x ~= last_mouse_x or mouse_y ~= last_mouse_y then gamepad_aim = false end
    if aim_x ~= 0 or aim_y ~= 0 then gamepad_aim = true end
    if gamepad_aim then
      input.aim_x, input.aim_y = aim_x, aim_y
      input.fire = input.fire or aim_x ~= 0 or aim_y ~= 0
    end
    input.reset = input.reset or gamepad:isGamepadDown("start")
  else
    gamepad_aim = false
  end
  last_mouse_x, last_mouse_y = mouse_x, mouse_y
  return input
end

function controls.quit_requested()
  return love.keyboard.isDown("escape")
end

function controls.draw()
  if not mobile then return end
  local safe_x, safe_y, safe_w, safe_h = love.window.getSafeArea()
  local margin = radius * 1.4
  local function draw_stick(stick, default_x)
    local cx = stick.id and stick.cx or default_x
    local cy = stick.id and stick.cy or safe_y + safe_h - margin
    local x, y = stick_vector(stick)
    love.graphics.setColor(1, 1, 1, 0.25)
    love.graphics.circle("fill", cx, cy, radius)
    love.graphics.setColor(1, 1, 1, 0.55)
    love.graphics.circle("fill", cx + x * radius, cy + y * radius, radius * 0.4)
  end
  draw_stick(left, safe_x + margin)
  draw_stick(right, safe_x + safe_w - margin)
  love.graphics.setColor(1, 1, 1, 1)
end

return controls

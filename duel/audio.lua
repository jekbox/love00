local audio = {}

local snd_tap, snd_bff, snd_squeak, snd_crunch, snd_bgm0
local sound_enabled, music_enabled, focused = true, true, false

local function update_music()
  if snd_bgm0 then
    if focused and sound_enabled and music_enabled then snd_bgm0:play() else snd_bgm0:pause() end
  end
end

function audio.load()
  snd_tap = love.audio.newSource("assets/tap.wav", "static")
  snd_tap:setVolume(0.6)
  
  snd_bff = love.audio.newSource("assets/bff.wav", "static")
  snd_bff:setVolume(2.0)
  
  snd_squeak = love.audio.newSource("assets/squeak.wav", "static")
  snd_squeak:setVolume(0.4)
  
  snd_crunch = love.audio.newSource("assets/crunch.wav", "static")

  for _, source in ipairs({snd_tap, snd_bff, snd_squeak, snd_crunch}) do
    source:setRelative(true)
  end
  
  snd_bgm0 = love.audio.newSource("assets/neonlight.ogg", "stream")
  snd_bgm0:setVolume(0.1)
  snd_bgm0:setLooping(true)
end

-- Move around the listener at a constant distance, so only direction changes.
local function pan_sound(source, x)
  local pan = math.max(-1, math.min(1, 2 * x / screen_w - 1))
  source:setPosition(pan, 0, -math.sqrt(1 - pan * pan))
end

local function play_effect(source, x, pitch, variation, volume)
  local randomized_pitch = pitch + love.math.random(0, 100) / variation
  if not sound_enabled then return end
  source:stop()
  pan_sound(source, x)
  source:setPitch(randomized_pitch)
  if volume then source:setVolume(volume) end
  source:play()
end

function audio.tap(x) play_effect(snd_tap, x, 0.1, 1000) end
function audio.bff(x) play_effect(snd_bff, x, 1.6, 500) end
function audio.squeak(x) play_effect(snd_squeak, x, 1.0, 500) end
function audio.crunch(pitch, volume, x) play_effect(snd_crunch, x, pitch, 500, 0.6 * volume) end

function audio.focus(has_focus)
  focused = has_focus
  update_music()
end

function audio.sound_enabled() return sound_enabled end
function audio.music_enabled() return sound_enabled and music_enabled end

function audio.toggle_sound()
  sound_enabled = not sound_enabled
  if not sound_enabled then
    for _, source in ipairs({snd_tap, snd_bff, snd_squeak, snd_crunch}) do source:stop() end
  end
  update_music()
end

function audio.toggle_music()
  if not sound_enabled then return end
  music_enabled = not music_enabled
  update_music()
end

return audio

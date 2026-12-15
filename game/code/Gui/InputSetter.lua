local Button = require "Gui.Button"
local Config = require "System.Config"
local ButtonNames = require "ButtonNames"

---@class InputSetter:Button
---@field inputdevice "keyboard"|"gamepad"
---@field configkey string
local InputSetter = class(Button)
InputSetter.action = "readyToChange"

local ReservedKeys = { "escape" }
local ReservedButtons = { "back", "start", "guide", "dpleft", "dpright", "dpup", "dpdown" }

function InputSetter:keypressed(k)
    self:tryChange("key_", ReservedKeys, k)
end

function InputSetter:gamepadpressed(gp, b)
    self:tryChange("joy_", ReservedButtons, b)
end

-- function InputSetter:gamepadaxis(gp, ax, value)
--     if value >= .5 then
--         self:tryChange("joy_", ReservedButtons, value)
--     end
-- end

function InputSetter:isGamepadInput()
    return self.configkey:find("^joy_")
end

function InputSetter:readyToChange()
    if self:isGamepadInput()
    and love.joystick.getJoystickCount() <= 0 then
        return
    end
    self:setInputFocused(true)
    self:setString("?")
end

local function findExisting(prefix, value)
    local others = Config.matchKeys(prefix)
    for k,v in pairs(others) do
        if v == value then
            return k
        end
    end
end

function InputSetter:tryChange(cfgkeyprefix, reserved, value)
    if self.configkey:find(cfgkeyprefix) == 1
    and not reserved[value] then
        local oldvalue = Config[self.configkey]
        local k = findExisting(cfgkeyprefix, value)
        if k then
            Config[k] = oldvalue
        end

        Config[self.configkey] = value
    end
    self.menu:loadConfigValues()
    self:setInputFocused(false)
end

function InputSetter:setInputFocused(f)
    self.gui.inputfocus = f and self or self.menu
end

function InputSetter:loadConfigValue()
    local b = Config[self.configkey]
    if type(b) ~= "string" then return end

    local bns = self:isGamepadInput() and ButtonNames[Config.joy_namingscheme]
    b = bns and bns[b] or b:upper()
    self:setString(b)
end

return InputSetter
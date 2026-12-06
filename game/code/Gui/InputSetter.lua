local Button = require "Gui.Button"
local Config = require "System.Config"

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

function InputSetter:readyToChange()
    self:setInputFocused(true)
    self:setString("?")
end

function InputSetter:tryChange(cfgkeyprefix, reserved, value)
    if self.configkey:find(cfgkeyprefix) == 1
    and not reserved[value] then
        Config[self.configkey] = value
        self:setString(value)
    else
        self:loadConfigValue()
    end
    self:setInputFocused(false)
end

function InputSetter:setInputFocused(f)
    self.gui.inputfocus = f and self or self.menu
end

function InputSetter:loadConfigValue()
    self:setString(Config[self.configkey])
end

return InputSetter
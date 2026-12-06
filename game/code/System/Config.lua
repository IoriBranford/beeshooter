---@class Config:BaseConfig
local Config = {}
local pl_pretty = require "pl.pretty"
local Platform  = require "System.Platform"
local Window               = require "System.Window"

local filename = "config.lua"

local config ---@type table<string,any>
local defaultconfig

local function fill(t1, t2)
	for k,v2 in pairs(t2) do
		local v1 = t1[k]
		if type(v2) == "table" then
			if type(v1) ~= "table" then
				v1 = {}
				t1[k] = v1
			end
			fill(v1, v2)
		else
			t1[k] = v2
		end
	end
end

function Config.reset()
	---@class BaseConfig
	---@field [string] number|boolean|string|table
	config = {
        debug = false,
        fullscreen = false,
		maximize = true,
        fullscreenexclusive = false,
        fullscreendevice = 1,
        vsync = false,
        usedpiscale = false,
        canvasscaleint = true,
        canvasscalesoft = false,
        musicvolume = 0.5,
        soundvolume = 0.5,
        resizable = true,
        drawstats = false,
        rotation = 0,
		variableupdate = false
	}
	if defaultconfig then
		fill(config, defaultconfig)
	end
end
Config.reset()

function Config.clamp(key, min, max)
	local value = config[key]
	if type(value) == "number" then
		config[key] = math.max(min, math.min(value, max))
	end
end

function Config.load(defaultcfg)
	defaultconfig = defaultcfg
	Config.reset()
	if love.filesystem.getInfo(filename) then
		local fileconfig = love.filesystem.load(filename)()
		local fileversion = fileconfig._version
		if fileconfig._version and fileversion == defaultconfig._version then
			fill(Config, fileconfig)
		else
			local oldfilename = filename.."."..fileversion
			if Platform.supports("saveconfig") then
				local configtext = "return "..pl_pretty.write(fileconfig)
				love.filesystem.write(oldfilename, configtext)
			end
		end
	end
	Config.clamp("fullscreendevice", 1, love.window.getDisplayCount())
end

function Config.getDefault(key)
	return defaultconfig and defaultconfig[key]
end

function Config.parseArgs(args)
	if args.exclusive then
    	Config.fullscreenexclusive = true
	end
	if args.borderless then
    	Config.fullscreenexclusive = false
	end
	if args.display then
	    Config.fullscreendevice = math.floor(args.display)
		Config.clamp("fullscreendevice", 1, love.window.getDisplayCount())
	end
    if args.rotation ~= -1 then
        Config.rotation = args.rotation
    end
    if args.fullscreen then
        Config.fullscreen = true
    elseif args.windowed then
        Config.fullscreen = false
    end

    Config.drawstats = args.drawstats
end

function Config.save()
	if not Platform.supports("saveconfig") then
		return
	end
	local configtext = "return "..pl_pretty.write(config)
	love.filesystem.write(filename, configtext)
end

local apply = {
	fullscreen = function (fs)
		love.window.setFullscreen(fs,
			Config.fullscreenexclusive and "exclusive"
				or "desktop")
	end,
	fullscreendevice = Window.setMonitor,
	fullscreenexclusive = function (exclusive)
		love.window.setFullscreen(Config.fullscreen,
			exclusive and "exclusive" or "desktop")
	end,
	vsync = function(v)
		love.window.setVSync(v and 1 or 0)
	end,
	rotation = function()
    	local _,_, flags = love.window.getMode()
		local neww, newh = Window.calcDisplaySize(flags.minwidth, flags.minheight)
		Window.resize(neww, newh)
	end,
	musicvolume = function(volume)
		local Audio                = require "System.Audio"
		Audio.setMusicVolume(volume)
	end,
	canvasscaleint = function(enabled)
		local Canvas               = require "System.Canvas"
		Canvas.updateTransform(love.graphics.getDimensions())
	end,
	canvasscalesoft = function(enabled)
		local Canvas               = require "System.Canvas"
		Canvas.setFiltered(enabled)
	end,
}

function Config.apply(key)
	if apply[key] then
		local value = config[key]
		local newvalue = apply[key](value)
		config[key] = newvalue ~= nil and newvalue or value
	end
end

function Config.setApply(key, action)
	apply[key] = action
	return config[key]
end

function Config.applyAll()
	for k in pairs(config) do
		Config.apply(k)
	end
end

function Config.matchKeys(pattern)
	local matches
	for k, v in pairs(config) do
		if k:find(pattern) then
			matches = matches or {}
			matches[k] = v
		end
	end
	return matches
end

setmetatable(Config, {
	__index = function(_, k)
		return config[k]
	end,
	__newindex = function(_, k, v)
		if config[k] == nil then
			print("W: Ignoring unknown config variable "..k)
		else
			config[k] = v
		end
	end
})

return Config
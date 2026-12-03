-- --------------------
-- TellMeWhen
-- Originally by NephMakes

-- Other contributions by:
--		Sweetmms of Blackrock, Oozebull of Twisting Nether, Oodyboo of Mug'thol,
--		Banjankri of Blackrock, Predeter of Proudmoore, Xenyr of Aszune

-- Currently maintained by
-- Cybeloras of Aerie Peak
-- --------------------


if not TMW then return end

local TMW = TMW
local L = TMW.L
local print = TMW.print
local issecretvalue = TMW.issecretvalue


local tonumber, tostring, type, pairs, ipairs, tinsert, tremove, sort, select, wipe, next, rawget, rawset, assert, pcall, error, getmetatable, setmetatable, unpack =
	  tonumber, tostring, type, pairs, ipairs, tinsert, tremove, sort, select, wipe, next, rawget, rawset, assert, pcall, error, getmetatable, setmetatable, unpack
local strfind, strmatch, format, gsub, gmatch, strsub, strtrim, strsplit, strlower, strrep, strchar, strconcat, strjoin =
	  strfind, strmatch, format, gsub, gmatch, strsub, strtrim, strsplit, strlower, strrep, strchar, strconcat, strjoin
local math, max, ceil, floor, random, abs =
	  math, max, ceil, floor, random, abs
local _G, tostringall, geterrorhandler, C_Timer =
	  _G, tostringall, geterrorhandler, C_Timer

local GetRuneCooldown =
	  GetRuneCooldown

local GetSpecialization = C_SpecializationInfo and C_SpecializationInfo.GetSpecialization or _G.GetSpecialization
local GetSpecializationInfo = C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo or _G.GetSpecializationInfo
local IsUsableSpell = C_Spell.IsSpellUsable or _G.IsUsableSpell
local GetSpellPowerCost = C_Spell.GetSpellPowerCost or _G.GetSpellPowerCost


---------------------------------
-- TMW.Class.Formatter
---------------------------------

local Formatter = TMW:NewClass("Formatter"){
	OnNewInstance = function(self, fmt)
		self.fmt = fmt
	end,

	Format = function(self, value)
		local type = type(self.fmt)

		if type == "string" then
			return format(self.fmt, value)
		elseif type == "table" then
			return self.fmt[value]
		elseif type == "function" then
			return self.fmt(value)
		else
			return value
		end
	end,

	SetFormattedText = function(self, frame, value)
		frame:SetText(self:Format(value))
	end,
}
Formatter:MakeInstancesWeak()

-- Some commonly used formatters.
Formatter{
	NONE = Formatter:New(TMW.NULLFUNC),
	PASS = Formatter:New(tostring),


	F_0 = Formatter:New("%.0f"),
	F_1 = Formatter:New("%.1f"),
	F_2 = Formatter:New("%.2f"),

	PERCENT = Formatter:New("%s%%"),
	PERCENT100 = Formatter:New(function(value)
		return ("%s%%"):format(value*100)
	end),
	PERCENT100_F0 = Formatter:New(function(value)
		return ("%.0f%%"):format(value*100)
	end),

	PLUSPERCENT = Formatter:New("+%s%%"),

	D_SECONDS = Formatter:New(D_SECONDS),
	S_SECONDS = Formatter:New(L["ANIM_SECONDS"]),
	S_SECONDS_UPS = Formatter:New(function(value)
		if value == 0 then
			return L["UIPANEL_UPDATEINTERVAL_UPS"]:format(0.001, 1000)
		else
			return L["UIPANEL_UPDATEINTERVAL_UPS"]:format(value, ("%d"):format(1/value))
		end
	end),

	PIXELS = Formatter:New(L["ANIM_PIXELS"]),

	COMMANUMBER = Formatter:New(function(k)
		k = gsub(k, "(%d)(%d%d%d)$", "%1,%2", 1)
		local found
		repeat
			k, found = gsub(k, "(%d)(%d%d%d),", "%1,%2,", 1)
		until found == 0

		return k
	end),


	TIME_COLONS = Formatter:New(function(value)
		return TMW:FormatSeconds(value, nil, 1)
	end),

	TIME_COLONS_FORCEMINS = Formatter:New(function(seconds)
		if abs(seconds) == math.huge then
			return tostring(seconds)
		end

		if seconds < 0 then
			error("This function doesn't support negative seconds")
		end
		
		local y =  seconds / 31556925
		local d = (seconds % 31556925) / 86400
		local h = (seconds % 31556925  % 86400) / 3600
		local m = (seconds % 31556925  % 86400  % 3600) / 60
		local s = (seconds % 31556925  % 86400  % 3600  % 60)

		if y >= 0x7FFFFFFE then
			return "OVERFLOW"
		end

		s = tonumber(format("%.1f", s))
		if s < 10 then
			s = "0" .. s
		end


		if y >= 1 then return format("%d:%d:%02d:%02d:%s", y, d, h, m, s) end
		if d >= 1 then return format("%d:%02d:%02d:%s", d, h, m, s) end
		if h >= 1 then return format("%d:%02d:%s", h, m, s) end
		return format("%d:%s", m, s)
	end),

	-- GLOBALS: DAY_ONELETTER_ABBR, HOUR_ONELETTER_ABBR, MINUTE_ONELETTER_ABBR, SECOND_ONELETTER_ABBR, SECONDS_ABBR
	TIME_YDHMS = Formatter:New(function(seconds)
		if abs(seconds) == math.huge then
			return tostring(seconds)
		end

		if seconds < 0 then
			error("This function doesn't support negative seconds")
		end
		
		local y =  seconds / 31556926
		local d = (seconds % 31556926) / 86400
		local h = (seconds % 31556926  % 86400) / 3600
		local m = (seconds % 31556926  % 86400  % 3600) / 60
		local s = (seconds % 31556926  % 86400  % 3600  % 60)
		
		if y >= 0x7FFFFFFE then
			return "OVERFLOW"
		end
		
		
		local str = ""
		
		if y >= 1 then 
			str = str .. format("%dy", y)
		end
		if d >= 1 then 
			local fmt = DAY_ONELETTER_ABBR:gsub(" ", "")
			str = str .. " " .. format(fmt, d)
		end
		if h >= 1 then 
			local fmt = HOUR_ONELETTER_ABBR:gsub(" ", "")
			str = str .. " " .. format(fmt, h)
		end
		if m >= 1 then 
			local fmt = MINUTE_ONELETTER_ABBR:gsub(" ", "")
			str = str .. " " .. format(fmt, m)
		end

		if tonumber(format("%.1f", s)) == s then
			s = tostring(s)
		else
			s = format("%0.1f", s)
		end
		
		local fmt
		if str == "" then
			fmt = SECONDS_ABBR:gsub("%%d", "%%s"):lower()
		else
			fmt = SECOND_ONELETTER_ABBR:gsub("%%d ", "%%s"):lower()
		end
		str = str .. " " .. format(fmt, s)
		
		return str:trim()
	end),

	TIME_0ABSENT = Formatter:New(function(value)
		local s = Formatter.TIME_YDHMS:Format(value)
		if value == 0 then
			s = s .. " ("..L["ICONMENU_ABSENT"]..")"
		end
		return s
	end),
	TIME_0USABLE = Formatter:New(function(value)
		local s = Formatter.TIME_YDHMS:Format(value)
		if value == 0 then
			s = s .. " ("..L["ICONMENU_USABLE"]..")"
		end
		return s
	end),

	BOOL = Formatter:New{[0]=L["TRUE"], [1]=L["FALSE"]},
	BOOL_USABLEUNUSABLE = Formatter:New{[0]=L["ICONMENU_USABLE"], [1]=L["ICONMENU_UNUSABLE"]},
	BOOL_PRESENTABSENT = Formatter:New{[0]=L["ICONMENU_PRESENT"], [1]=L["ICONMENU_ABSENT"]},
}







---------------------------------
-- Function Caching
---------------------------------

local cacheMetatable = {
	__mode = 'kv'
}

function TMW:MakeFunctionCached(obj, method)
	local func
	if type(obj) == "table" and type(method) == "string" then
		func = obj[method]
	elseif type(obj) == "function" then
		func = obj
	else
		error("Usage: TMW:MakeFunctionCached(object/function [, method])")
	end

	local cache = setmetatable({}, cacheMetatable)
	local wrapper = function(...)
		local cachestring = strjoin("\031", tostringall(...))
		
		if cache[cachestring] then
			return cache[cachestring]
		end

		local ret1, ret2 = func(...)
		if ret2 ~= nil then
			error("Cannot cache functions with more than 1 return arg")
		end

		cache[cachestring] = ret1

		return ret1
	end

	if type(obj) == "table" then
		obj[method] = wrapper
	end

	return wrapper, cache
end

function TMW:MakeNArgFunctionCached(argCount, obj, method)
	local func
	if type(obj) == "table" and type(method) == "string" then
		func = obj[method]
		argCount = argCount + 1 -- account for self
	elseif type(obj) == "function" then
		func = obj
	else
		error("Usage: TMW:MakeNArgFunctionCached(argCount, object/function [, method])")
	end

	-- Build up a function that works on the exact number of args expected.
	-- This function stores the return value in a series of nested tables,
	-- thereby requiring no string coersions or concatenations
	-- to form a cache key, making this a fair bit faster
	-- than the more general MakeFunctionCached.
	--[[
		In the following test, NArgFunctionCached performed 3.5x faster than MakeFunctionCached.
		At a 100% hit rate, it was about 3.6x better.
		At a very high miss rate (index = 10000000000), it was 3x better.
		With 4 arguments at high miss rate, it was 2.4x better.
		With 4 arguments at 100% hit rate, it was 4.3x better.


		function Baseline()
			return 1
		end

		local index = 10000
		local f1 = TMW:MakeFunctionCached(Baseline)
		local f2 = TMW:MakeNArgFunctionCached(1, Baseline)

		function Test1()
			f1(floor(random()*index))
		end
		function Test2()
			f2(floor(random()*index))
		end

	]]

	local funcStr = [[
			local cachemeta = { __mode = 'kv' }
			local cache = setmetatable({}, cachemeta)
			local nilKey = {}
			local func = ...
			return function(]]

	for i = 1, argCount do
		if i > 1 then funcStr = funcStr .. "," end
		funcStr = funcStr .. "arg" .. i
	end

	funcStr = funcStr .. [[, ...)
	local next, prev, key = cache
	]]

	for i = 1, argCount do
		funcStr = funcStr .. "\n key = arg" .. i .. " == nil and nilKey or arg" .. i
		funcStr = funcStr .. "\n prev = next; next = prev[key]"
		if i < argCount then
			funcStr = funcStr .. "\n if not next then next = setmetatable({}, cachemeta) prev[key] = next end"
		end
	end

	funcStr = funcStr .. [[
	if next ~= nil then return next end
	local ret = func(]]
	for i = 1, argCount do
		if i > 1 then funcStr = funcStr .. "," end
		funcStr = funcStr .. "arg" .. i
	end
	funcStr = funcStr .. [[, ...)
		prev[key] = ret
		return ret;
	end, cache
	]]

	local wrapper, cache = loadstring(funcStr)(func)

	if type(obj) == "table" then
		obj[method] = wrapper
	end

	return wrapper, cache
end

function TMW:MakeSingleArgFunctionCached(obj, method)
	-- MakeSingleArgFunctionCached is MUCH more efficient than MakeFunctionCached
	-- and should be used whenever there is only 1 input arg
	local func, firstarg
	if type(obj) == "table" and type(method) == "string" then
		func = obj[method]
		firstarg = obj
	elseif type(obj) == "function" then
		func = obj
	else
		error("Usage: TMW:MakeFunctionCached(object/function [, method])", 2)
	end

	local cache = setmetatable({}, cacheMetatable)
	local wrapper = function(arg1In, arg2In)
		local param1, param2 = arg1In, arg2In
		if firstarg and firstarg == arg1In then
			arg1In = arg2In
		elseif arg2In ~= nil then
			error("Cannot MakeSingleArgFunctionCached functions with more than 1 arg", 2)
		end
		
		if cache[arg1In] then
			return cache[arg1In]
		end

		local ret1, ret2 = func(param1, param2)
		if ret2 ~= nil then
			error("Cannot cache functions with more than 1 return arg", 2)
		end

		cache[arg1In] = ret1

		return ret1
	end

	if type(obj) == "table" then
		obj[method] = wrapper
	end

	return wrapper
end







---------------------------------
-- Output & Errors
---------------------------------

local warn = {}
function TMW:ResetWarn()
	for k, v in pairs(warn) do
		-- reset warnings so they can happen again
		if type(k) == "string" then
			warn[k] = nil
		end
	end
end
function TMW:DoInitialWarn()
	for k, v in ipairs(warn) do
		TMW:Print(v)
		warn[k] = true
	end
	
	TMW.Warned = true
	TMW.DoInitialWarn = TMW.NULLFUNC
end

function TMW:Warn(text)
	if warn[text] then
		return
	elseif TMW.Warned then
		TMW:Print(text)
		warn[text] = true
	elseif not TMW.tContains(warn, text) then
		tinsert(warn, text)
	end
end

function TMW:Debug(...)
	if TMW.debug or not TMW.Initialized then
		TMW.print(format(...))
	end
end

function TMW:Error(text, ...)
	text = text or ""
	local success, result = pcall(format, text, ...)
	if success then
		text = result
	end
	geterrorhandler()("TellMeWhen: " .. text)
end

function TMW:Assert(statement, text, ...)
	if not statement then
		text = text or "Assertion Failed!"
		local success, result = pcall(format, text, ...)
		if success then
			text = result
		end
		geterrorhandler()("TellMeWhen: " .. text)
	end
end







---------------------------------
-- Generic String Utilities
---------------------------------

local mult = {
	1,						-- seconds per second
	60,						-- seconds per minute
	60*60,					-- seconds per hour
	60*60*24,				-- seconds per day
	60*60*24*365.242199,	-- seconds per year
}
function TMW.toSeconds(str)
	-- converts a string (e.g. "1:45:37") into the number of seconds that it represents (eg. 6337)
	str = ":" .. str:trim(": ") -- a colon is needed at the beginning so that gmatch will catch the first unit of time in the string (minutes, hours, etc)
	local _, numcolon = str:gsub(":", ":") -- count the number of colons in the string so that we can keep track of what multiplier we are on (since we start with the highest unit of time)
	local seconds = 0
	
	for num in str:gmatch(":([0-9%.]*)") do -- iterate over all units of time and their value
		if tonumber(num) and mult[numcolon] then -- make sure that it is valid (there is a number and it isnt a unit of time higher than a year)
			seconds = seconds + mult[numcolon]*num -- multiply the number of units by the number of seconds in that unit and add the appropriate amount of time to the running count
		end
		numcolon = numcolon - 1 -- decrease the current unit of time that is being worked with (even if it was an invalid unit and failed the above check)
	end
	
	return seconds
end

local function replace(text, find, rep)
	-- using this allows for the replacement of ";	   " to "; " in one external call
	assert(not strfind(rep, find), "RECURSION DETECTED: FIND=".. find.. " REP=".. rep)
	while strfind(text, find) do
		text = gsub(text, find, rep)
	end
	return text
end
function TMW:CleanString(text)
	local frame
	if type(text) == "table" and text.GetText then
		frame = text
		text = text:GetText()
	end
	if not text then error("No text to clean!") end
	text = strtrim(text, "; \t\r\n")-- remove all leading and trailing semicolons, spaces, tabs, and newlines
	text = replace(text, "[^:] ;", "; ") -- remove all spaces before semicolons
	text = replace(text, "; ", ";") -- remove all spaces after semicolons
	text = replace(text, ";;", ";") -- remove all double semicolons

	-- Don't do this on the French client.
	-- https://www.iwillteachyoualanguage.com/learn/french/french-tips/french-punctuation
	if GetLocale() ~= "frFR" then
		text = replace(text, " :", ":") -- remove all single spaces before colons
	end

	text = replace(text, ":  ", ": ") -- remove all double spaces after colons (DONT REMOVE ALL DOUBLE SPACES EVERYWHERE, SOME SPELLS HAVE TYPO'd NAMES WITH 2 SPACES!)
	text = gsub(text, ";", "; ") -- add spaces after all semicolons. Never used to do this, but it just looks so much better (DONT USE replace!).
	if frame then
		frame:SetText(text)
	end
	return text
end

function TMW:CleanPath(path)
	if not path then
		return ""
	end
	
	return path:trim():gsub("\\\\", "/"):gsub("\\", "/"), nil
end

function TMW:SplitNames(input, stringsOnly)
	input = TMW:CleanString(input)
	local tbl = { strsplit(";", input) }
	if #tbl == 1 and tbl[1] == "" then
		tbl[1] = nil
	end

	for a, b in ipairs(tbl) do
		local new = strtrim(b) --remove spaces from the beginning and end of each name
		if not stringsOnly then
			new = tonumber(new) or new -- turn it into a number if it is one
		end
		tbl[a] = new
	end
	return tbl
end

TMW.SplitNamesCached = TMW.SplitNames
TMW:MakeSingleArgFunctionCached(TMW, "SplitNamesCached")


function TMW:FormatSeconds(seconds, skipSmall, keepTrailing)
	local ret = ""

	if abs(seconds) == math.huge then
		return tostring(seconds)
	elseif seconds < 0 then
		ret = "-"
		seconds = -seconds
	end

	local y =  seconds / 31556926
	local d = (seconds % 31556926) / 86400
	local h = (seconds % 31556926  % 86400) / 3600
	local m = (seconds % 31556926  % 86400  % 3600) / 60
	local s = (seconds % 31556926  % 86400  % 3600  % 60)

	local ns
	if skipSmall then
		ns = format("%d", s)
	else
		ns = format("%.1f", s)
		if not keepTrailing then
			ns = tonumber(ns)
		end
	end
	if s < 10 and seconds >= 60 then
		ns = "0" .. ns
	end

	if y >= 0x7FFFFFFE then
		ret = ret .. format("OVERFLOW:%d:%02d:%02d:%s", d, h, m, ns)
	elseif y >= 1 then
		ret = ret .. format("%d:%d:%02d:%02d:%s", y, d, h, m, ns)
	elseif d >= 1 then
		ret = ret .. format("%d:%02d:%02d:%s", d, h, m, ns)
	elseif h >= 1 then
		ret = ret .. format("%d:%02d:%s", h, m, ns)
	elseif m >= 1 then
		ret = ret .. format("%d:%s", m, ns)
	else
		ret = ret .. ns
	end

	return ret
end

function TMW:GetRestrictedTString() 
	return "|TInterface\\AddOns\\TellMeWhen\\Textures\\restricted.png:14:14:0:0:64:64:4:60:4:60:255:209:0|t"
end






---------------------------------
-- Color Utilities
---------------------------------

local flagMap = {
	d = "desaturate"
}

local function parseFlagString(flagString)
	if not flagString or #flagString == 0 then
		return nil
	end
	
	local ret = {}
	for i = 1, #flagString do
		local f = flagString:sub(i,i)
		ret[flagMap[f] or f] = true
	end
	return ret
end

local function parseFlagTable(tbl)
	if not tbl then return "" end
	local ret = ""
	for k, v in pairs(tbl) do
		if v then
			local f = TMW.tContains(flagMap, k)
			if f or #k == 1 then
				ret = ret .. (f or k)
			end
		end
	end
	return ret
end

function TMW:RGBATableToStringWithoutFlags(table)
	if type(table) == "string" then
		return table
	end

	return TMW:RGBAToString(table.r, table.g, table.b, table.a)
end

function TMW:RGBATableToStringWithFallback(table, fallbackStr)
	if type(table) == "string" then
		return table
	elseif not table then
		return fallbackStr
	end

	local r, g, b, a, flags = TMW:StringToRGBA(fallbackStr)
	
	return TMW:RGBAToString(table.r or r, table.g or g, table.b or b, table.a or a, table.flags or flags)
end

local function to8Bit(v)
	return floor(v * 0xFF + 0.5)
end
function TMW:RGBAToString(r, g, b, a, flags)
	return format("%02x%02x%02x%02x%s", to8Bit(a or 1), to8Bit(r), to8Bit(g), to8Bit(b), parseFlagTable(flags))
end

function TMW:StringToRGBA(str)
	if type(str) == "table" then
		return str.r, str.g, str.b, str.a, str.flags
	end

	local a, r, g, b, flagString = str:match("(%x%x)(%x%x)(%x%x)(%x%x)(.*)")

	return tonumber(r, 0x10) / 0xFF, tonumber(g, 0x10) / 0xFF, tonumber(b, 0x10) / 0xFF, tonumber(a, 0x10) / 0xFF, parseFlagString(flagString)
end

function TMW:StringToCachedRGBATable(str)
	local r, g, b, a, flags = TMW:StringToRGBA(str)
	return {r=r,g=g,b=b,a=a, flags=flags}
end
TMW:MakeSingleArgFunctionCached(TMW, "StringToCachedRGBATable")

function TMW:StringToCachedColorMixin(str)
	local r, g, b, a, flags = TMW:StringToRGBA(str)
	local ret = CreateColor(r, g, b, a)
	ret.flags = flags or {}
	return ret
end
TMW:MakeSingleArgFunctionCached(TMW, "StringToCachedColorMixin")


-- Adapted from https://github.com/mjackson/mjijackson.github.com/blob/master/2008/02/rgb-to-hsl-and-rgb-to-hsv-color-model-conversion-algorithms-in-javascript.txt
function TMW:RGBToHSV(r, g, b)
	local max, min = max(r, g, b), min(r, g, b)
	local h, s, v
	v = max

	local d = max - min
	if max == 0 then
		s = 0 else s = d / max
	end

	if max == min then
		h = 0 -- achromatic
	else
		if max == r then
			h = (g - b) / d
			if g < b then
				h = h + 6
			end
		elseif max == g then
			h = (b - r) / d + 2
		elseif max == b then
			h = (r - g) / d + 4
		end
		h = h / 6
	end

	return h, s, v
end

function TMW:HSVToRGB(h, s, v, a)
	local r, g, b

	local i = floor(h * 6)
	local f = h * 6 - i
	local p = v * (1 - s)
	local q = v * (1 - f * s)
	local t = v * (1 - (1 - f) * s)

	i = i % 6

	if i == 0 then r, g, b = v, t, p
	elseif i == 1 then r, g, b = q, v, p
	elseif i == 2 then r, g, b = p, v, t
	elseif i == 3 then r, g, b = p, q, v
	elseif i == 4 then r, g, b = t, p, v
	elseif i == 5 then r, g, b = v, p, q
	end

	return r, g, b, a
end

local getColorsTemp = {}
function TMW:GetColors(colorSettings, enableSetting, ...)
	if not colorSettings then
		error("colorSettings missing")
	end
	for n, settings, length in TMW:Vararg(...) do
		if n == length or settings[enableSetting] then
			if type(colorSettings) == "table" then
				for i = 1, #colorSettings do
					getColorsTemp[i] = settings[colorSettings[i]]
				end

				return unpack(getColorsTemp, 1, #colorSettings)
			else
				return settings[colorSettings]
			end
		end
	end
end

function TMW:ColorStringToCachedHSVATable(str)
	local r, g, b, a, flags = TMW:StringToRGBA(str)
	local h, s, v = TMW:RGBToHSV(r, g, b)
	return {h=h, s=s, v=v, a=a, flags=flags}
end
TMW:MakeSingleArgFunctionCached(TMW, "ColorStringToCachedHSVATable")

function TMW:HSVAToColorString(h, s, v, a, flags)
	local r, g, b = TMW:HSVToRGB(h, s, v)
	return TMW:RGBAToString(r, g, b, a, flags)
end





---------------------------------
-- Table Utilities
---------------------------------

function TMW.map(t, func)
	local new = {}
	for k, v in pairs(t) do
		local newV, newK = func(v, k, t)
		new[newK or k] = newV or v
	end
	return new
end

function TMW.approachTable(t, ...)
	for i=1, select("#", ...) do
		local k = select(i, ...)
		if type(k) == "function" then
			t = k(t)
		else
			t = t[k]
		end
		if not t then return end
	end
	return t
end

function TMW.shallowCopy(t)
	local new = {}
	for k, v in pairs(t) do
		new[k] = v
	end
	return new
end

function TMW.tContains(table, item, returnNum)
	local firstkey
	local num = 0
	for k, v in pairs(table) do
		if v == item then
			if not returnNum then
				-- Return only the key of the first match
				return k
			else
				num = num + 1
				firstkey = firstkey or k
			end
		end
	end

	-- Return the key of the first match and also the total number of matches
	return firstkey, num
end

function TMW.tDeleteItem(table, item, onlyOne)
	local i = 1
	local removed
	while true do
		local tItem = table[i]
		if not tItem then return removed end
		
		if item == tItem then
			tremove(table, i)
			if onlyOne then
				return true
			end
			removed = true
		else
			i = i + 1
		end
	end

	return removed
end

function TMW.tRemoveDuplicates(table)

	local offs = 0

	-- Start at the end of the table so that we don't remove duplicates from the beginning
	for k = #table, 1, -1 do

		-- offs is adjusted each time something is removed so that we don't waste time
		-- searching for nil values when the table is shifted by a duplicate removal
		k = k + offs

		-- If we have reached the beginning of the table, we are done.
		if k <= 0 then
			return table
		end
		
		-- item is the value being searched for
		local item = table[k]

		-- prevIndex tracks the last index where the searched-for value was found
		local prevIndex

		-- Once again start the iteration from the end because we don't want to have to 
		-- deal with index shifting when we remove a value
		for i = #table, 1, -1 do
			if table[i] == item then

				-- We found a match. If there has already been another match, remove that match 
				-- and record this match as being the first one (closes to index 0) in the table.
				if prevIndex then
					tremove(table, prevIndex)
					offs = offs - 1
				end

				-- Queue this match for removal should we find another match closer to the beginning.
				prevIndex = i
			end
		end
	end

	-- Done. Return the table for ease-of-use.
	return table
end

local comp_default = function(a,b) return a < b end
function TMW.binaryInsert(table, value, comp)
	-- http://lua-users.org/wiki/BinaryInsert
	comp = comp or comp_default

	local tableSize = #table
	
	-- Check if we can insert at the end first (common case optimization)
	if tableSize == 0 or not comp(value, table[tableSize]) then
		table[tableSize + 1] = value
		return tableSize + 1
	end

	local iStart, iEnd, iMid, iState =
		  1, tableSize, 1, 0

	while iStart <= iEnd do
		iMid = floor((iStart+iEnd) / 2)

		if comp(value, table[iMid]) then
			iEnd, iState = iMid-1, 0
		else
			iStart, iState = iMid+1, 1
		end
	end
	tinsert(table, iMid + iState, value)
	return (iMid+iState)
end

function TMW.OrderSort(a, b)
	a = a.Order or a.order
	b = b.Order or b.order
	if a and b then
		return a < b
	else
		error("Missing 'order' or 'Order' key for values of OrderedTable")
	end
end
function TMW:SortOrderedTables(parentTable)
	sort(parentTable, TMW.OrderSort)
	return parentTable
end

function TMW:CopyWithMetatable(source, blocker)	
	local dest = {}
	
	for k, v in pairs(source) do
		local keyBlocker = blocker and blocker[k]

		if keyBlocker ~= true then
			if type(v) == "table" then
				dest[k] = TMW:CopyWithMetatable(v, keyBlocker)
			else
				dest[k] = v
			end
		end
	end

	return setmetatable(dest, getmetatable(source))
end

function TMW:CopyInPlaceWithMetatable(source, dest, blocker)
	setmetatable(dest, getmetatable(source))

	for key in pairs(source) do
		local keyBlocker = blocker and blocker[key]

		if keyBlocker ~= true then
			if type(source[key]) == "table" then
				if type(dest[key]) ~= "table" then
					dest[key] = {}
				end

				TMW:CopyInPlaceWithMetatable(source[key], dest[key], keyBlocker)
			else
				dest[key] = source[key]
			end
		end
	end
end

function TMW:CopyTableInPlaceUsingDestinationMeta(src, dest, allowUnmatchedSourceTables)
	-- src and dest must have congruent data structure.
	-- There are no safety checks to ensure this.

	-- Save the original metatable so it doesn't get overwritten.
	local metatemp = getmetatable(src) 
	setmetatable(src, getmetatable(dest))

	for k in pairs(src) do
		if type(dest[k]) == "table" and type(src[k]) == "table" then
			TMW:CopyTableInPlaceUsingDestinationMeta(src[k], dest[k], allowUnmatchedSourceTables)
		elseif allowUnmatchedSourceTables and type(dest[k]) ~= "table" and type(src[k]) == "table" then
			dest[k] = {}
			TMW:CopyTableInPlaceUsingDestinationMeta(src[k], dest[k], allowUnmatchedSourceTables)
		elseif type(src[k]) ~= "table" then
			dest[k] = src[k]
		end
	end

	-- Restore the old metatable
	setmetatable(src, metatemp) 

	return dest
end

function TMW:DeepCompare(t1, t2)
	-- heavily modified version of http://snippets.luacode.org/snippets/Deep_Comparison_of_Two_Values_3

	-- attempt direct comparison
	if t1 == t2 then
		return true
	end

	-- if the values are not the same (they made it through the check above) AND they are not both tables, then they cannot be the same, so exit.
	local ty1 = type(t1)
	if ty1 ~= "table" or ty1 ~= type(t2) then
		return false
	end

	-- compare table values

	-- compare table 1 with table 2
	for k1, v1 in pairs(t1) do
		local v2 = t2[k1]

		-- don't bother calling DeepCompare on the values if they are the same - it will just return true.
		-- Only call it if the values are different (they are either 2 tables, or they actually are different non-table values)
		-- by adding the (v1 ~= v2) check, efficiency is increased by about 300%.
		if v1 ~= v2 and not TMW:DeepCompare(v1, v2) then
			return false
		end
	end

	-- compare table 2 with table 1
	for k2, v2 in pairs(t2) do
		local v1 = t1[k2]

		-- see comments for t1
		if v1 ~= v2 and not TMW:DeepCompare(v1, v2) then
			return false
		end
	end

	return true
end





---------------------------------
-- Iterator Functions
---------------------------------

do -- InNLengthTable
	local states = {}
	local function getstate(k, t)
		local state = wipe(tremove(states) or {})

		state.k = k
		state.t = t

		return state
	end

	local function iter(state)
		state.k = state.k + 1

		if state.k > (state.t.n or #state.t) then -- #t enables iteration over tables that have not yet been upgraded with an n key (i.e. imported data from old versions)
			tinsert(states, state)
			return
		end
	--	return state.t[state.k], state.k --OLD, STUPID IMPLEMENTATION
		return state.k, state.t[state.k]
	end

	--- Iterates over an array-style table that has a key "n" to indicate the length of the table.
	-- Returns (key, value) pairs for each iteration.
	function TMW:InNLengthTable(arg)
		if arg then
			return iter, getstate(0, arg)
		else
			error("Bad argument #1 to 'TMW:InNLengthTable(arg)'. Expected table, got nil.", 2)
		end
	end
end

do -- ordered pairs

	local sortByValues, compareFunc, reverse

	-- An alternative comparison function that can handle mismatched types.
	local function betterCompare(a, b)
		local ta, tb = type(a), type(b)
		if ta ~= tb then
			if reverse then
				return ta > tb
			end
			return ta < tb
		elseif ta == "number" or ta == "string" then
			if reverse then
				return a > b
			end
			return a < b
		elseif ta == "boolean" then
			if reverse then
				return b == true
			end
			return a == true
		else
			if reverse then
				return tostring(a) > tostring(b)
			end
			return tostring(a) < tostring(b)
		end
	end

	local function sorter(a, b)
		if sortByValues then
			a, b = sortByValues[a], sortByValues[b]
		end

		if compareFunc then
			return compareFunc(a, b)
		end

		if reverse then
			return a > b
		end
		return a < b

		--return compare(a, b)
	end

	local iterIndexes = {}
	local tables = {}
	local unused = {}

	local function orderedNext(orderedIndex)
		local t = tables[orderedIndex]

		local i = iterIndexes[orderedIndex]
		local key = orderedIndex[i]
		iterIndexes[orderedIndex] = i + 1

		if key then
			return key, t[key]
		end

		unused[#unused+1] = wipe(orderedIndex)
		tables[orderedIndex] = nil
		iterIndexes[orderedIndex] = nil
		return
	end

	--- Iterates over the table in an ordered fashion, without modifying the table.
	-- @param t [table] The table to iterate over
	-- @param compare [function|nil] The comparison function that will be used for sorting the keys or values of the table. Defaults to regular ascending order.
	-- @param byValues [boolean|nil] True to have the iteration order based on values (values will be passed to the compare function if defined), false/nil to sort by keys.
	-- @param rev [boolean|nil] True to reverse the sorted order of the iteration.
	-- @return Iterator that will return (key, value) for each iteration.
	function TMW:OrderedPairs(t, compare, byValues, rev)
		if not next(t) then
			return TMW.NULLFUNC
		end

		local orderedIndex = tremove(unused) or {}
		local prevType = nil
		for key, value in pairs(t) do
			orderedIndex[#orderedIndex + 1] = key

			-- Determine the types of what we're comparing by.
			-- If we find more than one type, use betterCompare since it handles type mismatches.
			if compare == nil then
				local comparandType = byValues and type(value) or type(key)
				if prevType and prevType ~= comparandType then
					compare = betterCompare
				end
				prevType = comparandType
			end
		end

		reverse = rev
		compareFunc = compare

		if byValues then
			sortByValues = t
		else
			sortByValues = nil
		end

		sort(orderedIndex, sorter)
		tables[orderedIndex] = t
		iterIndexes[orderedIndex] = 1

		return orderedNext, orderedIndex
	end
end







---------------------------------
-- Tooltips
---------------------------------

local function TTOnEnter(self)
	-- GLOBALS: GameTooltip, HIGHLIGHT_FONT_COLOR, NORMAL_FONT_COLOR

	if  (not self.__ttshowchecker or TMW.get(self[self.__ttshowchecker], self))
	and (self.__title or self.__text)
	then
		TMW:TT_Anchor(self)
		if self.__ttMinWidth then
			GameTooltip:SetMinimumWidth(self.__ttMinWidth)
		end

		GameTooltip:AddLine(TMW.get(self.__title, self), HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b, false)
		local text = TMW.get(self.__text, self)
		if text then
			GameTooltip:AddLine(text, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, not self.__noWrapTooltipText)
		end
		GameTooltip:Show()
	end
end
local function TTOnLeave(self)
	GameTooltip:Hide()
end

function TMW:TT_Anchor(f)
	GameTooltip:SetOwner(f, "ANCHOR_NONE")
	GameTooltip:SetPoint("TOPLEFT", f, "BOTTOMRIGHT", 0, 0)
end

function TMW:TT(f, title, text, actualtitle, actualtext, showchecker)
	-- setting actualtitle or actualtext true cause it to use exactly what is passed in for title or text as the text in the tooltip
	-- if these variables arent set, then it will attempt to see if the string is a global variable (e.g. "MAXIMUM")
	-- if they arent set and it isnt a global, then it must be a TMW localized string, so use that

	TMW:ValidateType(2, "TMW:TT()", f, "frame")
	
	f.__title = TMW:TT_Parse(title, actualtitle)
	f.__text = TMW:TT_Parse(text, actualtext)
	
	f.__ttshowchecker = showchecker

	if not f.__ttHooked then
		f.__ttHooked = 1
		f:HookScript("OnEnter", TTOnEnter)
		f:HookScript("OnLeave", TTOnLeave)
	else
		if not f:GetScript("OnEnter") then
			f:HookScript("OnEnter", TTOnEnter)
		end
		if not f:GetScript("OnLeave") then
			f:HookScript("OnLeave", TTOnLeave)
		end
	end
end

function TMW:TT_Parse(text, literal)
	if text then
		return (literal and text) or _G[text] or L[text]
	else
		return text
	end
end

function TMW:TT_Copy(src, dest)
	TMW:TT(dest, src.__title, src.__text, 1, 1, src.__ttshowchecker)
end

function TMW:TT_Update(f)
	if f:IsMouseMotionFocus() and f:IsMouseOver() and f:IsVisible() then
		f:GetScript("OnLeave")(f)
		if not f.IsEnabled or f:IsEnabled() or (f:IsObjectType("Button") and f:GetMotionScriptsWhileDisabled()) then
			f:GetScript("OnEnter")(f)
		end
	end
end







---------------------------------
-- Misc. Utilities
---------------------------------

function TMW.get(value, ...)
	local type = type(value)
	if type == "function" then
		return value(...)
	elseif type == "table" then
		return value[...]
	else
		return value
	end
end

function TMW.NULLFUNC()
	-- Do nothing
end

function TMW.oneUpString(string)
	if string:find("%d+") then
		local num = tonumber(string:match("(%d+)"))
		if num then
			string = string:gsub(("(%d+)"), num + 1, 1)
			return string
		end
	end
	return string .. " 2"
end

TMW.CompareFuncs = {
	-- more efficient than a big elseif chain.
	["=="] = function(a, b) return a == b  end,
	["~="] = function(a, b) return a ~= b end,
	[">="] = function(a, b) return a >= b end,
	["<="] = function(a, b) return a <= b  end,
	["<"] = function(a, b) return a < b  end,
	[">"] = function(a, b) return a > b end,
}

local animator = CreateFrame("Frame")
animator.frames = {}
animator.OnUpdate = function()
	for f in pairs(animator.frames) do
		if TMW.time - f.__animateHeight_startTime > f.__animateHeight_duration then
			animator.frames[f] = nil
			f:SetClipsChildren(f.__animateHeight_wasClipping)
			f:SetHeight(f.__animateHeight_end)
		else
			local pct = (TMW.time - f.__animateHeight_startTime)/f.__animateHeight_duration
			
			f:SetHeight((pct*f.__animateHeight_delta)+f.__animateHeight_start)
		end
	end

	if not next(animator.frames) then
		animator:SetScript("OnUpdate", nil)
	end
end

function TMW:AnimateHeightChange(f, endHeight, duration)
	f.__animateHeight_start = f:GetHeight()
	f.__animateHeight_end = endHeight
	f.__animateHeight_delta = f.__animateHeight_end - f.__animateHeight_start
	f.__animateHeight_startTime = TMW.time
	f.__animateHeight_duration = duration
	f.__animateHeight_wasClipping = f:DoesClipChildren()
	f:SetClipsChildren(true)
	animator.frames[f] = true

	animator:SetScript("OnUpdate", animator.OnUpdate)
end





---------------------------------
-- WoW API Helpers
---------------------------------
---
local UnitGUID, UnitExists = UnitGUID, UnitExists
TMW.UnitGUID = not TMW.clientHasSecrets and UnitGUID or function(unit)
	-- Workaround https://github.com/ascott18/TellMeWhen/issues/2375,
	-- https://github.com/parnic/LibDogTag-Unit-3.0/issues/25,
	-- and other similar issues
	if not UnitExists(unit) then return nil end

	local success, guid = pcall(UnitGUID, unit)
	if not success then return nil end
	return guid
end

local GetMouseFoci = GetMouseFoci
TMW.GetMouseFocus = GetMouseFocus or function()
	return GetMouseFoci()[1]
end

function TMW.GetRuneCooldownDuration()
	-- Round to a precision of 3 decimal points for comparison with returns from GetSpellCooldown
	local _, duration = GetRuneCooldown(1)
	if not duration then return 0 end
	return floor(duration * 1e3 + 0.5) / 1e3
end

if C_SpellBook and C_SpellBook.GetSpellBookItemType then
	TMW.GetSpellBookItemInfo = function(index, book)
		if book == "pet" then
			book = Enum.SpellBookSpellBank.Pet
		else 
			book = Enum.SpellBookSpellBank.Player
		end

		local data = C_SpellBook.GetSpellBookItemInfo(index, book)
		if not data then return end

		-- typeName is for backwards compat
		if data.itemType == Enum.SpellBookItemType.Spell then data.typeName = "SPELL" end
		-- Nothing in TMW uses the other types besides SPELL

		return data
	end
else
	TMW.GetSpellBookItemInfo = function(index, book)
		local type, baseSpellID = GetSpellBookItemInfo(index, book)
		if not type then return end

		return {
			-- Nothing in TMW uses the other types besides SPELL
			-- itemType is for forward compat
			itemType = type == "SPELL" and 1 or -1,
			typeName = type,
			actionID = baseSpellID,
			name = GetSpellBookItemName(index, book)
		}
	end
end

local function spellCostSorter(a, b)
	local hasA = a.requiredAuraID ~= 0 and a.hasRequiredAura
	local hasB = b.requiredAuraID ~= 0 and b.hasRequiredAura
	if hasA ~= hasB then
		return hasA
	end

	hasA = a.hasRequiredAura
	hasB = b.hasRequiredAura
	if hasA ~= hasB then
		return hasA
	end

	return a.requiredAuraId == 0
end

function TMW.GetSpellCost(spell)
	local costs = GetSpellPowerCost(spell)
	if not costs or #costs == 0 then
		return nil, nil
	end

	local cost
	if #costs == 1 then
		cost = costs[1]
	else
		sort(costs, spellCostSorter)

		cost = costs[1]
	end

	if cost.requiredAuraID ~= 0 and not cost.hasRequiredAura then
		return nil, cost
	end

	if cost.cost == 0 and cost.costPercent > 0 then
		-- costPercent is a percentage of max power.
		local maxPower = UnitPowerMax("player", cost.type)

		-- Callers compare and do arithmetic on the cost, so never hand back a secret.
		if issecretvalue(maxPower) then
			return nil, cost
		end

		return maxPower * cost.costPercent / 100, cost
	else
		return cost.cost, cost
	end
end

if GetSpecializationInfoByID then
	TMW.GetSpecializationInfoByID = GetSpecializationInfoByID
else
	local specs = {
		[253]	= {"Beast Mastery", 461112, "DAMAGER"},
		[254]	= {"Marksmanship", 236179, "DAMAGER"},
		[255]	= {"Survival", 461113, "DAMAGER"},
	
		[71]	= {"Arms", 132355, "DAMAGER"},
		[72]	= {"Fury", 132347, "DAMAGER"},
		[73]	= {"Protection", 132341, "TANK"},
	
		[65]	= {"Holy", 135920, "HEALER"},
		[66]	= {"Protection", 236264, "TANK"},
		[70]	= {"Retribution", 135873, "DAMAGER"},
	
		[62]	= {"Arcane", 135932, "DAMAGER"},
		[63]	= {"Fire", 135810, "DAMAGER"},
		[64]	= {"Frost", 135846, "DAMAGER"},
	
		[256]	= {"Discipline", 135940, "HEALER"},
		[257]	= {"Holy", 237542, "HEALER"},
		[258]	= {"Shadow", 136207, "DAMAGER"},
	
		[265]	= {"Affliction", 136145, "DAMAGER"},
		[266]	= {"Demonology", 136172, "DAMAGER"},
		[267]	= {"Destruction", 136186, "DAMAGER"},
	
		[102]	= {"Balance", 136096, "DAMAGER"},
		[103]	= {"Feral", 132115, "DAMAGER"},
		[105]	= {"Restoration", 136041, "HEALER"},
	
		[262]	= {"Elemental", 136048, "DAMAGER"},
		[263]	= {"Enhancement", 237581, "DAMAGER"},
		[264]	= {"Restoration", 136052, "HEALER"},
	
		[259]	= {"Assassination", 236270, "DAMAGER"},
		[260]	= {"Combat", 236286, "DAMAGER"},
		[261]	= {"Subtlety", 132320, "DAMAGER"},
	
		[250]	= {"Blood", 135770, "DAMAGER"},
		[251]	= {"Frost", 135773, "DAMAGER"},
		[252]	= {"Unholy", 135775, "DAMAGER"},
	}
	
	function TMW.GetSpecializationInfoByID(specID)
		local data = specs[specID]
		-- 3rd param is description... I didn't include it because TMW doesn't need it.
		return specID, data[1], nil, data[2], data[3]
	end
end

if GetSpecializationInfoForClassID 
-- in MOP classic beta, it just returns nothing for a lot of classes.
and GetSpecializationInfoForClassID(1,1) 
then
	-- Blizzard added GetSpecializationInfoForClassID in classic era/sod,
	-- but it has an off-by-1 error with the spec index parameter,
	-- using zero-based indexes instead of 1-based indexes


	if not GetSpecializationInfoForClassID(9, 3) and TMW.SpecSystemAtMost(LE_EXPANSION_CLASSIC) then
		function TMW.GetSpecializationInfoForClassID(classID, i)
			if not i then
				return GetSpecializationInfoForClassID(classID, i)
			else
				return GetSpecializationInfoForClassID(classID, i - 1)
			end
		end
	else
		TMW.GetSpecializationInfoForClassID = GetSpecializationInfoForClassID
	end
else
	local classSpecIds = {
		DRUID = TMW.SpecSystemAtLeast(LE_EXPANSION_MISTS_OF_PANDARIA) and {102,103,104,105} or {102,103,105},
		HUNTER = {253,254,255},
		MAGE = {62,63,64},
		PALADIN = {65,66,70},
		PRIEST = {256,257,258},
		ROGUE = {259,260,261},
		SHAMAN = {262,263,264},
		WARLOCK = {265,266,267},
		WARRIOR = {71,72,73},
		DEATHKNIGHT = {250,251,252},
		MONK = {268,270,269},
	}

	function TMW.GetSpecializationInfoForClassID(classID, i) 
		local _, slug = GetClassInfo(classID)
		local specID = classSpecIds[slug][i]
		if not specID then return end
		return TMW.GetSpecializationInfoByID(classSpecIds[slug][i])
	end
end

if C_CreatureInfo and C_CreatureInfo.GetClassInfo then
	local classInfo = {}

	function TMW.GetMaxClassID()
		-- This is hardcoded to 13 (evoker is the 13th class) because
		-- e.g. in classic there are 9 classes but their IDs go to 11.
		-- Everywhere we use this guards against non-existant classes, so its fine.
		return 13
	end
	
	for i = 1, TMW.GetMaxClassID() do
		classInfo[i] = C_CreatureInfo.GetClassInfo(i)
	end

	function TMW.GetClassInfo(classID)
		local info = classInfo[classID]
		if not info then return end
		return info.className, info.classFile, info.classID
	end
else
	TMW.GetClassInfo = GetClassInfo
	TMW.GetMaxClassID = GetNumClasses
end



-- Forever's specs are Classic's three talent trees, even though its talents are trait trees.
if TMW.SpecSystemAtMost(LE_EXPANSION_CATACLYSM) or TMW.isForever then
	-- Cata-and-earlier style specs (pick and choose talents, dual spec):

	local GetTalentTreeRoles = GetTalentTreeRoles
	local GetActiveTalentGroup = GetActiveTalentGroup or (C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup)
	local GetTalentTabInfo = GetTalentTabInfo
	local GetTalentGroupRole = GetTalentGroupRole

	function TMW.GetNumSpecializations()
		return 3
	end
	
	function TMW.GetNumSpecializationsForClassID(classID)
		return 3
	end

	function TMW.GetTalentQueries(specFilter)
		local ret = {}
		if TMW.isForever then
			return pairs(ret)
		end
		for spec = 1, TMW.GetNumSpecializations() do
			if not specFilter or specFilter == spec then
				for i = 1, MAX_NUM_TALENTS do
					local talentInfoQuery = {};
					talentInfoQuery.specializationIndex = spec;
					talentInfoQuery.talentIndex = i;
					ret[#ret + 1] = talentInfoQuery
				end
			end
		end
		return pairs(ret)
	end
	
	function TMW.GetCurrentSpecialization()
		local _, pclass, classID = UnitClass("player")
		
		local biggest = 0
		local spec
		for i = 1, TMW.GetNumSpecializationsForClassID(classID) do
			local _, points
			if select('#', GetTalentTabInfo(i)) >= 8 then
				-- Cata classic and SOD Phase 4
				_, _, _, _, points = GetTalentTabInfo(i)
			else
				-- SOD Phase 3
				_, _, points = GetTalentTabInfo(i)
			end

			if points > biggest then
				biggest = points
				spec = i
			end
		end
	
		return spec
	end
	
	function TMW.GetSpecializationInfo(index)
		local _, pclass, classID = UnitClass("player")
		return TMW.GetSpecializationInfoForClassID(classID, index)
	end
	
	function TMW.GetCurrentSpecializationID()
		local _, pclass, classID = UnitClass("player")
		local spec = TMW.GetCurrentSpecialization()
		if not spec then return end
		return TMW.GetSpecializationInfoForClassID(classID, spec)
	end
	
	function TMW.GetCurrentSpecializationRole()
		-- Watch for PLAYER_SPECIALIZATION_CHANGED for changes to this func's return, and to
	
		if GetTalentTreeRoles then
			-- cataclysm only??
			-- note that for druids, this returns 2 roles (tank and dps) for feral.
			local currentTree = TMW.GetCurrentSpecialization()
			if currentTree then
				return GetTalentTreeRoles(currentTree)
			end
		end

		local activeSpec = GetActiveTalentGroup()
		if not activeSpec or activeSpec == 0 or not GetTalentGroupRole then
			return "DAMAGER"
		end


		return GetTalentGroupRole(activeSpec) or "DAMAGER"
	end

	if TMW.isForever then
		-- Forever's spec APIs only know the class. The three trees are groups in the class's trait tree,
		-- and the spec ID we store for each is its group ID.
		local GetClassSpecInfo = TMW.GetSpecializationInfoForClassID
		local playerClassID = select(3, UnitClass("player"))
		local groupsByClassID = {}

		local function GetGroupsForClassID(classID)
			local groups = groupsByClassID[classID]
			if groups then return groups end

			local classSpecID = GetClassSpecInfo(classID, 1)
			local treeID = classSpecID and C_ClassTalents.GetTraitTreeForSpec(classSpecID)
			if not treeID then return {} end

			groups = C_Traits.GetGroupDisplayInfoByTreeID(treeID)
			if not groups or #groups == 0 then return {} end

			sort(groups, function(a, b) return a.orderIndex < b.orderIndex end)
			groupsByClassID[classID] = groups
			return groups
		end

		local function GetGroups()
			return GetGroupsForClassID(playerClassID)
		end

		function TMW.GetNumSpecializationsForClassID(classID)
			return #GetGroupsForClassID(classID)
		end

		function TMW.GetSpecializationInfoForClassID(classID, index)
			local group = GetGroupsForClassID(classID)[index]
			if not group then return end
			return group.groupID, group.displayName, nil, group.icon
		end

		function TMW.GetNumSpecializations()
			return #GetGroups()
		end

		function TMW.GetSpecializationInfo(index)
			return TMW.GetSpecializationInfoForClassID(playerClassID, index)
		end

		-- Loadouts are saved under the class's real spec ID.
		function TMW.GetLoadoutSpecIDs()
			return { (GetClassSpecInfo(playerClassID, 1)) }
		end

		function TMW.GetCurrentSpecialization()
			local configID = C_ClassTalents.GetActiveConfigID()
			local trees = GetGroups()
			if not configID or #trees == 0 then return end

			local groupIDs = {}
			for i, group in ipairs(trees) do
				groupIDs[i] = group.groupID
			end

			local spentByGroupID = {}
			for _, groupInfo in ipairs(C_Traits.GetGroupCurrencyInfo(configID, groupIDs) or {}) do
				local currencyInfo = groupInfo.currencyInfos and groupInfo.currencyInfos[1]
				spentByGroupID[groupInfo.traitNodeGroupID] = currencyInfo and currencyInfo.spent or 0
			end

			local biggest = 0
			local spec
			for i, group in ipairs(trees) do
				local spent = spentByGroupID[group.groupID] or 0
				if spent > biggest then
					biggest = spent
					spec = i
				end
			end

			return spec
		end

		function TMW.GetCurrentSpecializationID()
			local spec = TMW.GetCurrentSpecialization()
			if not spec then return end
			return TMW.GetSpecializationInfo(spec)
		end

		-- Trees have no role in the API. Keyed by the tree's skill line; anything else is DAMAGER.
		local skillLineRoles = {
			[257] = "TANK", -- Warrior Protection
			[267] = "TANK", -- Paladin Protection
			[594] = "HEALER", -- Paladin Holy
			[613] = "HEALER", -- Priest Discipline
			[56]  = "HEALER", -- Priest Holy
			[374] = "HEALER", -- Shaman Restoration
			[573] = "HEALER", -- Druid Restoration
		}

		function TMW.GetCurrentSpecializationRole()
			local spec = TMW.GetCurrentSpecialization()
			local group = spec and GetGroups()[spec]
			return group and skillLineRoles[group.skillLineID] or "DAMAGER"
		end
	end
else
	-- MOP+ style specs (pick a talent tree):
	local GetSpecialization = C_SpecializationInfo and C_SpecializationInfo.GetSpecialization or _G.GetSpecialization
	local GetNumSpecializationsForClassID = C_SpecializationInfo and C_SpecializationInfo.GetNumSpecializationsForClassID or _G.GetNumSpecializationsForClassID

	TMW.GetNumSpecializations = GetNumSpecializations
	TMW.GetNumSpecializationsForClassID = GetNumSpecializationsForClassID
	TMW.GetCurrentSpecialization = GetSpecialization
	TMW.GetSpecializationInfo = GetSpecializationInfo
	function TMW.GetCurrentSpecializationID()
		return GetSpecializationInfo(GetSpecialization())
	end

	-- Spec IDs that talent loadouts are saved under: the current spec, or with all, every spec.
	function TMW.GetLoadoutSpecIDs(all)
		if not all then
			return { (TMW.GetCurrentSpecializationID()) }
		end

		local ret = {}
		for i = 1, TMW.GetNumSpecializations() do
			ret[i] = TMW.GetSpecializationInfo(i)
		end
		return ret
	end
	function TMW.GetCurrentSpecializationRole()
		-- Watch for PLAYER_SPECIALIZATION_CHANGED for changes to this func's return, and to
		-- UPDATE_SHAPESHIFT_FORM if the player is a warrior.
		local currentSpec = GetSpecialization()
		if not currentSpec then
			return nil
		end

		local _, _, _, _, role = GetSpecializationInfo(currentSpec)
		return role
	end

	if TMW.SpecSystemAtMost(LE_EXPANSION_SHADOWLANDS) then
		-- Mop-shadowlands style talents
		function TMW.GetTalentQueries(specFilter)
			local ret = {}
			for spec = 1, TMW.GetNumSpecializations() do
				if not specFilter or spec == specFilter then
					for tier = 1, MAX_NUM_TALENT_TIERS do
						for column = 1, NUM_TALENT_COLUMNS do
							local talentInfoQuery = {};
							talentInfoQuery.tier = tier;
							talentInfoQuery.column = column;
							talentInfoQuery.specializationIndex = spec;
							ret[#ret + 1] = talentInfoQuery
						end
					end
				end
			end
			return pairs(ret)
		end
	else
		-- Dragonflight+
		function TMW.GetTalentQueries(specFilter)
			local ret = {}
			
			return pairs(ret)
		end
	end
end


if UnitHasEffectivelyTankAura then
	-- Vanilla-era specializations carry no role, so a tank is identified by their stance,
	-- form or aura instead. Blizzard combines the two the same way in
	-- PlayerUtil.IsPlayerEffectivelyTank.
	local GetCurrentSpecializationRole = TMW.GetCurrentSpecializationRole

	function TMW.GetCurrentSpecializationRole()
		-- Never secret: unit identity is only restricted for units that aren't the player,
		-- their pet/vehicle, or a party/raid member.
		if UnitHasEffectivelyTankAura("player") then
			return "TANK"
		end

		return GetCurrentSpecializationRole()
	end
end


do	-- TMW:GetParser()
	local Parser, LT1, LT2, LT3, RT1, RT2, RT3
	function TMW:GetParser()
		if not Parser then
			Parser = CreateFrame("GameTooltip", "TMWParser", nil, "GameTooltipTemplate")
			if GameTooltipDataMixin then
				-- in theory this could use TooltipDataHandlerMixin,
				-- but the blizzard PTR tooltips explode if we dont use GameTooltipDataMixin
				-- because somehow for some reason they need GetUnit?
				Mixin(Parser, GameTooltipDataMixin)
			end

			-- Ensure all lines get eagerly created.
			Parser:SetOwner(UIParent, "ANCHOR_NONE")
			Parser:AddLine("lt1", "rt1")
			Parser:AddLine("lt2", "rt2")
			Parser:AddLine("lt3", "rt3")
		end
		return 
			Parser, 
			TMWParserTextLeft1,
			TMWParserTextLeft2,
			TMWParserTextLeft3,
			TMWParserTextRight1,
			TMWParserTextRight2,
			TMWParserTextRight3
	end
end


-- From Interface/GlueXML/CharacterCreate
local fixedRaceAtlasNames = {
	["highmountaintauren"] = "highmountain",
	["lightforgeddraenei"] = "lightforged",
	["scourge"] = "undead",
	["zandalaritroll"] = "zandalari",
};
function TMW:GetRaceIconInfo(race)
	race = race:lower()
	race = fixedRaceAtlasNames[race] or race
	local gender = UnitSex('player') == 2 and "male" or "female"
	-- TODO: new races only get raceicon128 (haranir). Do 128 icons exist in classic?
	return ("raceicon128-%s-%s"):format(race, gender)
end
TMW:MakeSingleArgFunctionCached(TMW, "GetRaceIconInfo")

if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
	function TMW:TryGetNPCName(id)
		local hyperlink = string.format("unit:Creature-0-0-0-0-%d:0000000000", id)
		local tooltipData = C_TooltipInfo.GetHyperlink(hyperlink)
		if tooltipData and tooltipData.lines and tooltipData.lines[1] then
			return tooltipData.lines[1].leftText
		end
		return nil
	end
else
	function TMW:TryGetNPCName(id)
		local tooltip, LT1 = TMW:GetParser()
		tooltip:SetOwner(UIParent, "ANCHOR_NONE")
		tooltip:SetHyperlink(string.format("unit:Creature-0-0-0-0-%d:0000000000", id))
		return LT1:GetText()
	end
end

-- From Blizzard_TutorialLogic.lua
function TMW:FormatAtlasString(atlasName, trimPercent)
	if not GetAtlasInfo then
		-- Tex coords aren't supported by the new atlas string escape format
		return string.format("|A:%s:0:0:0:0|a", atlasName);
	end
	local filename, width, height, txLeft, txRight, txTop, txBottom = GetAtlasInfo(atlasName);
	trimPercent = trimPercent or 0

	if (not filename) then return; end

	local atlasWidth = width / (txRight - txLeft);
	local atlasHeight = height / (txBottom - txTop);

	local pxLeft	= atlasWidth	* txLeft + (width * trimPercent);
	local pxRight	= atlasWidth	* txRight - (width * trimPercent);
	local pxTop		= atlasHeight	* txTop + (height * trimPercent);
	local pxBottom	= atlasHeight	* txBottom - (height * trimPercent);

	return string.format("|T%s:%d:%d:0:0:%d:%d:%d:%d:%d:%d|t", filename, 0, 0, atlasWidth, atlasHeight, pxLeft, pxRight, pxTop, pxBottom);
end

---------------------------------
-- User-Defined Lua Import Detection
---------------------------------

local detectors = {}
function TMW:RegisterLuaImportDetector(func)
	detectors[func] = true
end

local function recursivelyDetectLua(results, table, ...)
	if type(table) == "table" then
		for func in pairs(detectors) do
			local success, code, name = TMW.safecall(func, table, ...)

			if success and code then
				tinsert(results, {code = code, name = name})
			end
		end

		for a, b in pairs(table) do
			recursivelyDetectLua(results, b, a, ...)
		end
	end
end
function TMW:DetectImportedLua(table)
	local results = {}

	recursivelyDetectLua(results, table)

	if #results == 0 then
		return nil
	end

	return results
end


function TMW:ClickSound()
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
end


-- A rectangular border built from four edge textures. Its methods live on this class
-- rather than being attached to the frame by the TellMeWhen_GenericBorder template's
-- OnLoad handler. That lets a border be built without OnLoad ever running - notably one
-- parented to a forbidden frame (e.g. an AuraButton), where restricted frames never fire
-- script handlers. The edge textures always come from the template's <Layers>; create a
-- border with TMW.Classes.GenericBorder:New("Frame", name, parent, "TellMeWhen_GenericBorder"),
-- or (for frames the XML system builds) let the template's OnLoad TMW:CInit this class.
local GenericBorder = TMW:NewClass("GenericBorder", "Frame")

function GenericBorder:OnNewInstance()
	self:SetBorderSize(1)
	self:SetColor(0, 0, 0, 1)
end

function GenericBorder:SetBorderSize(pixels)
	if not TMW then return end

	self.size = pixels
	self.borderTop:ClearAllPoints()
	self.borderBottom:ClearAllPoints()

	for i, tex in TMW:Vararg(self:GetRegions()) do
		tex:SetShown(pixels ~= 0)
		tex:SetSize(math.abs(pixels), math.abs(pixels))
	end

	-- Negative sizes should make inset borders.
	-- Positive sizes will make outset borders
	if 0 > pixels then
		pixels = 0
	end

	self.borderTop:SetPoint("TOPLEFT", -pixels, pixels)
	self.borderTop:SetPoint("TOPRIGHT", pixels, pixels)

	self.borderBottom:SetPoint("BOTTOMLEFT", -pixels, -pixels)
	self.borderBottom:SetPoint("BOTTOMRIGHT", pixels, -pixels)

end

function GenericBorder:SetColor(r, g, b, a)
	if not TMW then return end
	a = a or 1

	for i, tex in TMW:Vararg(self:GetRegions()) do
		tex:SetColorTexture(r, g, b, a)
	end
end
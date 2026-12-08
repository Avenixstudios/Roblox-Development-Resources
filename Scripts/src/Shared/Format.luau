--!strict
-- Number and time formatting shared by HUD, shops and signs.
-- Taken from one of our games. Format.Abbrev(1234) -> "1.23K", Format.Time(75) -> "1:15".
local Format = {}
local SUFFIX = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc" }

local function trim(s: string): string
	if string.find(s, "%.") then
		s = string.gsub(s, "0+$", "")
		s = string.gsub(s, "%.$", "")
	end
	return s
end

-- 1234 -> "1.23K", 999 -> "999", 12.5 -> "12.5"
function Format.Abbrev(n: number?): string
	local v = tonumber(n) or 0
	local neg = v < 0
	v = math.abs(v)
	local out: string
	if v < 1000 then
		if v >= 100 or v % 1 == 0 then
			out = tostring(math.floor(v))
		else
			out = trim(string.format("%.1f", math.floor(v * 10) / 10))
		end
	else
		local i = math.min(math.floor(math.log10(v) / 3), #SUFFIX - 1)
		local x = v / 10 ^ (3 * i)
		if x >= 100 then
			out = tostring(math.floor(x))
		elseif x >= 10 then
			out = trim(string.format("%.1f", math.floor(x * 10) / 10))
		else
			out = trim(string.format("%.2f", math.floor(x * 100) / 100))
		end
		out ..= SUFFIX[i + 1]
	end
	return (neg and "-" or "") .. out
end

function Format.Cash(n: number?): string
	return "$" .. Format.Abbrev(n)
end

-- Exact value with thousands separators (used in tooltips).
function Format.Commas(n: number?): string
	local v = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(v))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	if string.sub(out, 1, 1) == "," then
		out = string.sub(out, 2)
	end
	return (v < 0 and "-" or "") .. out
end

function Format.Time(seconds: number?): string
	local s = math.max(0, math.floor(tonumber(seconds) or 0))
	if s >= 3600 then
		return string.format("%dh %02dm", s // 3600, (s % 3600) // 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end

function Format.Odds(n: number?): string
	return "1 in " .. Format.Commas(n)
end

return Format

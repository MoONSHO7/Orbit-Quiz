local _, Games = ...

local MAX_INTEGER = 9007199254740990
local MAX_TOKEN_BYTES = 64
local MAX_PACK_ID_BYTES = 48
local MAX_ELAPSED_BYTES = 32
local POINT_SCALE = 10
local MAX_SCORE = math.floor(MAX_INTEGER / POINT_SCALE)

local Codec = { MAX_INTEGER = MAX_INTEGER }
Games.Quiz.ProtocolCodec = Codec

function Codec.Integer(text, minimum, maximum)
    if type(text) ~= "string" or not text:match("^%-?%d+$") then
        return nil
    end
    local value = tonumber(text)
    if value and value % 1 == 0 and value >= minimum and value <= maximum then
        return value
    end
end

function Codec.Token(text)
    return type(text) == "string" and #text > 0 and #text <= MAX_TOKEN_BYTES and text:match("^[%w.%-]+$") ~= nil
end

function Codec.Score(text)
    if type(text) ~= "string" or not (text:match("^%-?%d+$") or text:match("^%-?%d+%.%d$")) then
        return nil
    end
    local value = tonumber(text)
    if value and value >= -MAX_SCORE and value <= MAX_SCORE then
        return value
    end
end

function Codec.TotalScore(text)
    local value = Codec.Score(text)
    return value and value >= 0 and value or nil
end

function Codec.ScoreText(value)
    return string.format("%.1f", value)
end

function Codec.Elapsed(text, duration)
    if not duration or type(text) ~= "string" or #text > MAX_ELAPSED_BYTES then
        return nil
    end
    if not (text:match("^%d+%.?%d*$") or text:match("^%d+%.?%d*[eE][%+%-]?%d+$")) then
        return nil
    end
    local value = tonumber(text)
    if value and value >= 0 and value <= duration then
        return value
    end
end

function Codec.Plain(text, maximum, empty, allowBraces)
    return type(text) == "string"
        and #text <= maximum
        and (empty or text:find("%S"))
        and not text:find(allowBraces and "[%z\1-\31\127|]" or "[%z\1-\31\127|{}]")
end

function Codec.PackId(text)
    return type(text) == "string"
        and #text > 0
        and #text <= MAX_PACK_ID_BYTES
        and text ~= "all"
        and text:match("^[a-z0-9][a-z0-9_%-]*$") ~= nil
end

function Codec.Fields(...)
    local fields = {}
    for index = 1, select("#", ...) do
        local value = select(index, ...)
        fields[index] = type(value) == "number" and string.format("%.0f", value) or value
    end
    return fields
end

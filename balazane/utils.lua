-- utils.lua
local utils = {}

function utils.createLogger(name)
    local logger = {}
    
    function logger.info(msg)
        print("[INFO]["..name.."] " .. msg)
    end
    function logger.warn(msg)
        print("[WARN]["..name.."] " .. msg)
    end
    function logger.error(msg)
        print("[ERROR]["..name.."] " .. msg)
    end
    
    return logger
end

function utils.copyTable(t, deep)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k,v in pairs(t) do
        if deep and type(v) == "table" then
            copy[k] = utils.copyTable(v, true)
        else
            copy[k] = v
        end
    end
    return copy
end

return utils

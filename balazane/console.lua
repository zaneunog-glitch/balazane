-- console.lua
local Console = {}

-- Config
Console.buffer = {}          -- Stores output lines
Console.maxLines = 50        -- Max lines to keep
Console.input = ""           -- Current command
Console.active = false       -- Is console open?
Console.commands = {}        -- Custom API commands

-- Toggle console
function Console.toggle()
    Console.active = not Console.active
end

-- Print message to console
function Console.print(msg)
    table.insert(Console.buffer, tostring(msg))
    if #Console.buffer > Console.maxLines then
        table.remove(Console.buffer, 1)
    end
    print(msg) -- also prints to standard output
end

-- Register a command in the console API
function Console.registerCommand(name, func)
    Console.commands[name] = func
end

-- Execute a command string
function Console.exec(cmd)
    if cmd == "" then return end

    -- Check if command matches API
    local args = {}
    local command, rest = cmd:match("^(%S+)%s*(.-)$")
    if command and Console.commands[command] then
        -- Split arguments by space
        for word in rest:gmatch("%S+") do table.insert(args, word) end
-- Replace your current line 40 with this:
local ok, err = pcall(Console.commands[command], (unpack or table.unpack)(args))
        if not ok then
            Console.print("Error: " .. tostring(err))
        end
    else
        -- Fallback: try raw Lua execution
        local func, err = load("return " .. cmd)
        if not func then func, err = load(cmd) end
        if func then
            local ok, result = pcall(func)
            if ok then Console.print(result) end
        else
            Console.print("Error: " .. tostring(err))
        end
    end
end

function Console.keypressed(key)
    if not Console.active then return end

    if key == "return" then
        Console.print("> " .. Console.input)
        Console.exec(Console.input)
        Console.input = ""
    elseif key == "backspace" then
        -- Safer way to handle backspace without the utf8 library
        if #Console.input > 0 then
            -- This handles standard characters correctly
            Console.input = Console.input:sub(1, -2)
        end
    end
end

-- Handle text input
function Console.textinput(text)
    if Console.active then
        Console.input = Console.input .. text
    end
end

-- Draw console overlay
function Console.draw()
    if not Console.active then return end

    love.graphics.setColor(0,0,0,0.7)
    love.graphics.rectangle("fill",0,0,love.graphics.getWidth(),200)

    love.graphics.setColor(1,1,1,1)
    local startLine = math.max(1, #Console.buffer-15)
    local y = 10
    for i=startLine,#Console.buffer do
        love.graphics.print(Console.buffer[i], 10, y)
        y = y + 15
    end

    love.graphics.print("> "..Console.input.."_", 10, 180)
end

-- Inside console.lua, API command section
Console.registerCommand("addjoker", function(...)
    local args = {...}
    local count = tonumber(args[1]) or 1
    local joker_key = args[2] or 'j_joker' -- Default to standard Joker if no name is given
    
    if BalaZane and BalaZane.addJoker then
        BalaZane.addJoker(count, joker_key)
        Console.print(string.format("Attempting to spawn %d x %s", count, joker_key))
    else
        Console.print("BalaZane loader not found or addJoker not defined.")
    end
end)
Console.registerCommand("addtarot", function(...)
    local args = {...}
    local count = tonumber(args[1]) or 1
    local tarot_key = args[2] or 'c_soul' -- Default to standard Joker if no name is given
    
    if BalaZane and BalaZane.addConsumable then
        BalaZane.addConsumable(count, tarot_key)
        Console.print(string.format("Attempting to spawn %d x %s", count, tarot_key))
    else
        Console.print("BalaZane loader not found or addConsumable not defined.")
    end
end)


return Console

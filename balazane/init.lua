local utils = require("utils")
local logger = utils.createLogger("BalaZane")
local Console = require("console")

BalaZane = {} 
BalaZane.loadedMods = {}

-- Atlas & Joker Registration API
function BalaZane.addJoker(amount, key, edition)
    amount = tonumber(amount) or 1
    key = key or 'j_joker'
    
    if not (G and G.jokers) then return end

    local center = G.P_CENTERS[key]
    if not center then return end

    for i = 1, amount do
        local card = Card(G.jokers.T.x, G.jokers.T.y, G.CARD_W, G.CARD_H, G.P_CARDS.empty, center)
        if edition then card:set_edition(edition, true, true) end
        card:add_to_deck()
        G.jokers:emplace(card)
    end
end

function BalaZane.addConsumable(amount, key, edition)
    amount = tonumber(amount) or 1
    key = key or 'c_soul'
    
    if not (G and G.consumeables) then return end

    local center = G.P_CENTERS[key]
    if not center then return end

    for i = 1, amount do
        local card = Card(G.consumeables.T.x, G.consumeables.T.y, G.CARD_W, G.CARD_H, G.P_CARDS.empty, center)
        if edition then card:set_edition(edition, true, true) end
        card:add_to_deck()
        G.consumeables:emplace(card)
    end
end
function BalaZane.registerAtlas(name, path, width, height)
    if G and G.ASSET_ATLAS then
        -- We use love.graphics.newImage to verify the file exists and load it into memory
        local image = love.graphics.newImage(path)
        G.ASSET_ATLAS[name] = {
            name = name,
            path = path,
            px = width or 71,
            py = height or 95,
            image = image -- Manually attaching the image object helps the engine find it
        }
        logger.info("Atlas " .. name .. " registered successfully.")
    end
end

function BalaZane.autoAtlas(modName, imageName)
    local atlasName = modName .. "_atlas"
    -- UPDATED: Added /balazane prefix to match your AppData structure
    local path = "balazane/mods/" .. modName .. "/" .. (imageName or "assets.png")
    if love.filesystem.getInfo(path) then
        BalaZane.registerAtlas(atlasName, path)
        return atlasName
    end
    return "Joker"
end

function BalaZane.loadAllMods()
    -- We define the absolute path where your mods live
    local mod_root = "C:/Users/zpres/AppData/Roaming/Balatro/balazane/mods/"
    
    -- We use a system command to get the folder list because love.filesystem is restricted
    local i, t, popen = 0, {}, io.popen
    local pfile = popen('dir "'..mod_root..'" /b /ad') -- Gets only folder names
    
    for modName in pfile:lines() do
        local path = mod_root .. modName
        -- Use dofile directly with the full path
        BalaZane.loadMod(path)
    end
    pfile:close()
end

function BalaZane.registerJoker(id, config)
    if G and G.P_CENTERS then
        -- 1. Register the Joker Data
        G.P_CENTERS[id] = {
            name = config.name or "Modded Joker",
            set = "Joker",
            config = config.vars or {extra = 0},
            pos = config.pos or {x = 0, y = 0},
            atlas = config.atlas or 'Joker',
            rarity = config.rarity or 1,
            cost = config.cost or 4,
            discovered = true,
            calculate = config.calculate
        }

        -- 2. Inject Localization (This makes the text appear)
        if G.localization and G.localization.descriptions and G.localization.descriptions.Joker then
            G.localization.descriptions.Joker[id] = {
                name = config.name or "Modded Joker",
                text = config.description or { "This Joker has no description." }
            }
            -- Force the game to refresh the localization table
            init_localization() 
        end
    end
end

-- Hooking Logic
local native_calculate_joker = nil
function BalaZane.applyHooks()
    if Card and Card.calculate_joker and not native_calculate_joker then
        native_calculate_joker = Card.calculate_joker
        function Card:calculate_joker(context)
            if self.config.center and self.config.center.calculate then
                local mod_results = self.config.center.calculate(self, context)
                if mod_results then return mod_results end
            end
            return native_calculate_joker(self, context)
        end
        Console.print("Hooks applied.")
    end
end
function BalaZane.injectUI()
    if not G.FUNCS then return end
    local native_exit_menu = G.FUNCS.exit_overlay_menu
    G.FUNCS.exit_overlay_menu = function()
        native_exit_menu()
        
        if G.OVERLAY_MENU then
            local mod_count = #BalaZane.loadedMods
            
            -- Use G.UIT.O (Overlay) to ensure it sits on the right layer
            local mod_indicator = UIBox{
                definition = {
                    n = G.UIT.ROOT, 
                    config = {align = "tl", padding = 0.05, colour = G.C.BLACK, r = 0.1, shadow = true}, 
                    nodes = {
                        {n = G.UIT.R, nodes = {
                            {n = G.UIT.T, config = {text = " BALAZANE ACTIVE: " .. mod_count .. " ", scale = 0.35, colour = G.C.WHITE}}
                        }}
                    }
                },
                config = {offset = {x=0, y=0}, align = 'tl', parent = G.OVERLAY_MENU}
            }
            -- Instead of add_child, we just tell the UIBox where to live
            table.insert(G.OVERLAY_MENU.children, mod_indicator)
        end
    end
end

-- Loader Logic
function BalaZane.loadMod(modPath)
    -- modPath is now "C:/Users/zpres/.../HelloMod"
    local status, mod = pcall(dofile, modPath .. "/main.lua")
    
    if status and type(mod) == "table" and mod.onEnable then
        local ok, err = pcall(mod.onEnable)
        if ok then
            table.insert(BalaZane.loadedMods, mod)
            Console.print("[INFO] Enabled: " .. (mod.name or modPath))
        else
            Console.print("[ERROR] Failed to enable: " .. tostring(err))
        end
    else
        Console.print("[ERROR] Could not load main.lua at: " .. modPath .. " - Error: " .. tostring(mod))
    end
end

function BalaZane.init()
    if not G then return end
    Console.print("Initializing...")
    BalaZane.applyHooks()
    BalaZane.loadAllMods()
end

return BalaZane
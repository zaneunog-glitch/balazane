-- balazane/mods/HelloMod/main.lua
local HelloMod = {}
HelloMod.name = "Hello World Joker"

function HelloMod.onEnable()
    local myAtlas = BalaZane.autoAtlas("HelloMod", "assets.png")

    BalaZane.registerJoker("j_hello", {
        name = "Hello Joker",
        description = {
            "Gives {C:mult}+5{} Mult",
            "per hand played."
        },
        atlas = myAtlas,
        vars = { mult = 15 },
        calculate = function(card, context)
            if context.joker_main then
                card.ability.mult = (card.ability.mult or 0) + 5
                return {
                    mult_mod = card.ability.mult,
                    message = "+" .. card.ability.mult .. " Mult!"
                }
            end
        end
    })
end

return HelloMod
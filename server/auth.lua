-- ACE - Checks if user is inside one of the authorised groups
local function checkWithAce(src) 
    local playerGroups = GetPlayerPrincipals(src)
    
    -- Iterates through each player group and compares it to the allowed ones
    for _, group in ipairs(playerGroups) do

        -- Iterates through each allowed group to see if it matches
        for _, allowedGroup in ipairs(Config.AceGroups) do
            if group == allowedGroup then
                return true
            end
        end
    end

    return false
end


-- Functions not yet implemented, you can code them on your own

-- local function checkWithOx(src)
--     return true
-- end


-- local function checkWithEs(src)
--     return true
-- end


-- Receives the user source and should return true if the user can access the panel or false otherwise
local function checkWithCustom(src)
    error("Custom auth system is not implemented yet. You can code it in server/auth.lua")
    return false
end


-- Checks if user can bypass auth
local function checkBypass(src)
    local identifiers = GetPlayerIdentifiers(src)

    -- Iterates through each identifier to see if any matches the allowed ones
    for i = 1, #identifiers do
        local identifier = identifiers[i]

        -- Iterates through each allowed identifier and compares
        for j = 1, #Config.AuthBypass do
            if identifier == Config.AuthBypass[j] then return true end
        end
    end
end


-- Checks if a src is allowed to manage markers
function playerIsAllowed(src)
    -- First checks if it is in the bypass whitelist
    if(checkBypass(src)) then return true end

    -- Then checks for other auths systems
    if     Config.Auth == 'ace' then return checkWithAce(src)
    -- elseif Config.Auth == 'es'  then return checkWithEs(src)
    -- elseif Config.Auth == 'ox'  then return checkWithOx(src) 
    else                             return checkWithCustom(src)
    end

end
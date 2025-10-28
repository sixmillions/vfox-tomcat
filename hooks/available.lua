local util = require("util")

--- Return all available versions provided by this plugin
--- @param ctx table Empty table used as context, for future extension
--- @return table Descriptions of available versions and accompanying tool descriptions
function PLUGIN:Available(ctx)
    local i_start, i_end = 3, 11
    if ctx.args[1] and tonumber(ctx.args[1]) >= 3 then
        i_start, i_end = tonumber(ctx.args[1]), tonumber(ctx.args[1])
    end
    local all_versions = {}

    -- Get versions from Apache archive
    for i = i_start, i_end do
        local versions = util:parseVersion("tomcat-" .. i .. "/")
        for _, v in ipairs(versions) do
            table.insert(all_versions, v)
        end
    end

    -- Sort all versions by version number in descending order
    -- TODO: Dynamically get the latest major version instead of hardcoding 11
    
    -- Split version string into number array
    local function splitVersion(version)
        local parts = {}
        for num in version:gmatch("%d+") do
            table.insert(parts, tonumber(num))
        end
        return parts
    end
    
    -- Version comparison function
    local function compareVersions(a, b)
        local v1 = splitVersion(a.version)
        local v2 = splitVersion(b.version)
        -- Compare each part
        local maxLength = math.max(#v1, #v2)
        for i = 1, maxLength do
            local num1 = v1[i] or 0  -- Default to 0 if empty
            local num2 = v2[i] or 0
            if num1 ~= num2 then
                return num1 > num2  -- Descending order (largest first)
            end
        end
        return false  -- Keep original order if versions are equal
    end
    
    -- Sort versions
    table.sort(all_versions, compareVersions)

    return all_versions
end

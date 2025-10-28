local util = require("util")

--- Return all available versions provided by this plugin
--- @param ctx table Empty table used as context, for future extension
--- @return table Descriptions of available versions and accompanying tool descriptions
function PLUGIN:Available(ctx)
    -- Dynamically fetch all available major versions from Apache archive
    local available_majors = util:getMajorVersions()
    
    if #available_majors == 0 then
        error("Failed to fetch Tomcat versions. Please check your network connection.")
    end
    
    -- Determine which major versions to query based on user input
    local majors_to_query = {}
    
    if ctx.args[1] then
        -- Remove 'v' prefix if present (e.g., "v9" -> "9")
        local input_str = ctx.args[1]
        if input_str:match("^v%d") then
            input_str = input_str:sub(2)
        end
        
        local input_major = tonumber(input_str)
        
        -- Validate input is a valid number
        if not input_major then
            error(string.format("Invalid version: '%s'. Please enter a valid number (e.g., 9, 10, 11)", ctx.args[1]))
        end
        
        -- Validate major version using util function
        local is_valid, err_msg = util:validateMajorVersion(input_major, available_majors)
        if not is_valid then
            error(err_msg)
        end
        
        majors_to_query = {input_major}
    else
        -- No argument provided, query all available major versions
        majors_to_query = available_majors
    end
    
    -- Collect all versions from specified major version(s)
    local all_versions = {}
    for _, major in ipairs(majors_to_query) do
        local versions = util:parseVersion("tomcat-" .. major .. "/")
        for _, v in ipairs(versions) do
            table.insert(all_versions, v)
        end
    end
    
    if #all_versions == 0 then
        error("No available versions found")
    end
    
    -- Sort versions in descending order (newest first) using util function
    table.sort(all_versions, function(a, b)
        return util:compareVersions(a, b)
    end)

    return all_versions
end

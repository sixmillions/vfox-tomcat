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
    
    local min_version = 3
    local max_version = available_majors[#available_majors]  -- Get the last (largest) version
    
    -- Determine which major versions to query based on user input
    local majors_to_query = {}
    
    if ctx.args[1] then
        local input_major = tonumber(ctx.args[1])
        
        -- Validate input is a valid number
        if not input_major then
            error(string.format("Invalid version: '%s'. Please enter a valid number (e.g., 9, 10, 11)", ctx.args[1]))
        end
        
        -- Check if version is below minimum supported version
        if input_major < min_version then
            error(string.format("Version %d is too old. Minimum supported version is %d", input_major, min_version))
        end
        
        -- Check if version exceeds maximum available version
        if input_major > max_version then
            error(string.format("Version %d does not exist. Current maximum version is %d", input_major, max_version))
        end
        
        -- Verify the major version actually exists in the available list
        local found = false
        for _, v in ipairs(available_majors) do
            if v == input_major then
                found = true
                break
            end
        end
        
        if not found then
            error(string.format("Tomcat %d does not exist. Available major versions: %s", 
                input_major, table.concat(available_majors, ", ")))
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
    
    -- Split version string into number array for comparison
    -- Example: "11.0.13" -> {11, 0, 13}
    local function splitVersion(version)
        local parts = {}
        for num in version:gmatch("%d+") do
            table.insert(parts, tonumber(num))
        end
        return parts
    end
    
    -- Version comparison function for sorting in descending order (newest first)
    -- Compares by major -> minor -> patch -> ... in numerical order
    local function compareVersions(a, b)
        local v1 = splitVersion(a.version)
        local v2 = splitVersion(b.version)
        
        local maxLength = math.max(#v1, #v2)
        for i = 1, maxLength do
            local num1 = v1[i] or 0  -- Default to 0 if part is missing
            local num2 = v2[i] or 0
            
            if num1 ~= num2 then
                return num1 > num2  -- Descending order
            end
        end
        
        return false  -- Equal versions, maintain original order
    end
    
    -- Sort versions in descending order (newest first)
    table.sort(all_versions, compareVersions)

    return all_versions
end

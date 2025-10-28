local util = require("util")
local http = require("http")

--- Returns some pre-installed information, such as version number, download address, local files, etc.
--- If checksum is provided, vfox will automatically check it for you.
--- @param ctx table
--- @field ctx.version string User-input version
--- @return table Version information
function PLUGIN:PreInstall(ctx)
    -- Normalize version string (remove 'v' prefix if present)
    local v = util:normalizeVersion(ctx.version)
    
    -- Extract major version number (e.g., "9.0.99" -> "9")
    local major = v:match("^(%d+)")
    
    if not major then
        error("Invalid version format: " .. ctx.version .. ". Expected format: 9.0.99 or v9.0.99")
    end
    
    local major_num = tonumber(major)
    
    -- Get available major versions dynamically
    local available_majors = util:getMajorVersions()
    
    -- Validate major version using util function
    local is_valid, err_msg = util:validateMajorVersion(major_num, available_majors)
    if not is_valid then
        error(string.format("Unsupported major version: %d. %s", major_num, err_msg))
    end
    
    -- Try to fetch checksum file (priority: sha512)
    local checksums = {
        {"sha512", util.CHECKSUM_URL:format(major, v, v, "sha512")},
    }
    
    for _, checksum_pair in ipairs(checksums) do
        local checksum_type = checksum_pair[1]
        local url = checksum_pair[2]
        
        local resp, err = http.get({
            url = url
        })
        
        if err == nil and resp.status_code == 200 then
            local result = {
                version = v,
                url = util.FILE_URL:format(major, v, v),
            }
            
            -- Extract checksum value from response body
            -- Format: <checksum> <space>*<filename>
            -- Example: abc123def456 *apache-tomcat-10.0.18.tar.gz
            local checksum_value = resp.body:match("^([a-fA-F0-9]+)")
            if checksum_value then
                result[checksum_type] = checksum_value
            else
                result[checksum_type] = resp.body
            end
            
            return result
        end
    end
    
    -- If no checksums are available, version likely doesn't exist
    error(string.format("Unable to fetch checksum for version %s. Version may not exist or network error occurred.", v))
end
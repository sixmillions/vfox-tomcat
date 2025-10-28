local util = require("util")
local http = require("http")

--- Returns some pre-installed information, such as version number, download address, local files, etc.
--- If checksum is provided, vfox will automatically check it for you.
--- @param ctx table
--- @field ctx.version string User-input version
--- @return table Version information
function PLUGIN:PreInstall(ctx)
    local v = ctx.version
    
    -- Remove 'v' prefix if present (e.g., "v9.0.99" -> "9.0.99")
    if v:match("^v%d") then
        v = v:sub(2)
    end
    
    -- Extract major version number (e.g., "9.0.99" -> "9")
    local major = v:match("^(%d+)")
    
    if not major then
        error("Invalid version format: " .. ctx.version .. ". Expected format: 9.0.99 or v9.0.99")
    end
    
    local major_num = tonumber(major)
    
    -- Get available major versions dynamically
    local available_majors = util:getMajorVersions()
    local min_version = 3
    local max_version = available_majors[#available_majors] or 11
    
    -- Validate major version is within supported range
    if major_num < min_version or major_num > max_version then
        error(string.format("Unsupported major version: %d. Supported versions: %d-%d", 
            major_num, min_version, max_version))
    end
    
    -- Try to fetch checksum file (priority: sha512 > md5 > sha1)
    local checksums = {
        {"sha512", util.CHECKSUM_URL:format(major, v, v, "sha512")},
        --{"md5", util.CHECKSUM_URL:format(major, v, v, "md5")},
        --{"sha1", util.CHECKSUM_URL:format(major, v, v, "sha1")},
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
            result[checksum_type] = checksum_value or resp.body
            
            return result
        end
    end
    
    -- If no checksums are available, return error
    error(string.format("Unable to fetch checksum for version %s. Version may not exist.", v))
end
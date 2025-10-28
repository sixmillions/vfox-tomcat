local html = require("html")
local http = require("http")
local util = {}

-- Constants
util.TOMCAT_URL = "https://archive.apache.org/dist/tomcat/"
util.FILE_URL = "https://archive.apache.org/dist/tomcat/tomcat-%s/v%s/bin/apache-tomcat-%s.tar.gz"
util.CHECKSUM_URL = "https://archive.apache.org/dist/tomcat/tomcat-%s/v%s/bin/apache-tomcat-%s.tar.gz.%s"
util.MIN_SUPPORTED_VERSION = 3
util.HTTP_TIMEOUT = 30

--- Get all available major versions from Apache archive
--- @return table Array of major version numbers, e.g., {3, 4, 5, 6, 7, 8, 9, 10, 11}
function util:getMajorVersions()
    local resp, err = http.get({
        url = util.TOMCAT_URL
    })
    if err ~= nil or resp.status_code ~= 200 then
        error("Failed to fetch major versions: " .. (err or "HTTP " .. resp.status_code))
    end
    
    local versions = {}
    html.parse(resp.body):find("a"):each(function(i, selection)
        local href = selection:attr("href")
        -- Match patterns like "tomcat-11/"
        local major = string.match(href, "^tomcat%-(%d+)/$")
        if major then
            local num = tonumber(major)
            if num and num >= 3 then
                table.insert(versions, num)
            end
        end
    end)
    
    -- Sort versions in ascending order
    table.sort(versions)
    return versions
end

--- Parse version list from a specific major version path
--- @param path string Path to major version directory, e.g., "tomcat-11/"
--- @return table Array of version objects with 'version' and 'note' fields
function util:parseVersion(path)
    local resp, err = http.get({
        url = util.TOMCAT_URL .. path
    })
    if err ~= nil or resp.status_code ~= 200 then
        error("Failed to parse Tomcat version list: " .. (err or "HTTP " .. resp.status_code))
    end
    local result = {}
    html.parse(resp.body):find("a"):each(function(i, selection)
        local href = selection:attr("href")
        local sn = string.match(href, "^v%d")
        local es = string.match(href, "/$")
        if sn and es then
            table.insert(result, {
                -- Remove 'v' prefix and trailing '/'
                -- v11.0.13/ => 11.0.13
                version = string.sub(href, 2, -2),
                note = "",
            })
        end
    end)
    return result
end

--- Split version string into number array for comparison
--- Example: "11.0.13" -> {11, 0, 13}
--- @param version string Version string to split
--- @return table Array of version number parts
function util:splitVersion(version)
    local parts = {}
    for num in version:gmatch("%d+") do
        table.insert(parts, tonumber(num))
    end
    return parts
end

--- Version comparison function for sorting in descending order (newest first)
--- Compares by major -> minor -> patch -> ... in numerical order
--- @param a table Version object with 'version' field
--- @param b table Version object with 'version' field
--- @return boolean True if a > b
function util:compareVersions(a, b)
    local v1 = self:splitVersion(a.version)
    local v2 = self:splitVersion(b.version)
    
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

--- Validate if a major version exists in the available versions list
--- @param major number Major version number to validate
--- @param available_majors table Array of available major version numbers
--- @return boolean, string True if valid, or false with error message
function util:validateMajorVersion(major, available_majors)
    if not major then
        return false, "Invalid version number"
    end
    
    if major < self.MIN_SUPPORTED_VERSION then
        return false, string.format("Version %d is too old. Minimum supported version is %d", 
            major, self.MIN_SUPPORTED_VERSION)
    end
    
    -- Check if major version exists in available list
    for _, v in ipairs(available_majors) do
        if v == major then
            return true
        end
    end
    
    local max_version = available_majors[#available_majors]
    return false, string.format("Tomcat %d does not exist. Available major versions: %s (Max: %d)", 
        major, table.concat(available_majors, ", "), max_version)
end

--- Normalize version string by removing 'v' prefix if present
--- Example: "v9.0.99" -> "9.0.99", "9.0.99" -> "9.0.99"
--- @param version string Version string to normalize
--- @return string Normalized version string
function util:normalizeVersion(version)
    if version:match("^v%d") then
        return version:sub(2)
    end
    return version
end

return util
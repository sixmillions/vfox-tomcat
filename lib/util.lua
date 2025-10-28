local html = require("html")
local http = require("http")
local util = {}


util.TOMCAT_URL = "https://archive.apache.org/dist/tomcat/"
util.FILE_URL = "https://archive.apache.org/dist/tomcat/tomcat-%s/v%s/bin/apache-tomcat-%s.tar.gz"
util.CHECKSUM_URL = "https://archive.apache.org/dist/tomcat/tomcat-%s/v%s/bin/apache-tomcat-%s.tar.gz.%s"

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
        -- https://archive.apache.org/dist/tomcat/tomcat-11/
        url = util.TOMCAT_URL .. path
    })
    if err ~= nil or resp.status_code ~= 200 then
        error("parsing tomcat version download html failed." .. err)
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
return util
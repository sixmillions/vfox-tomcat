local html = require("html")
local http = require("http")
local util = {}


util.TOMCAT_URL = "https://archive.apache.org/dist/tomcat/"
util.FILE_URL = "https://archive.apache.org/dist/tomcat/tomcat-%s/v%s/bin/apache-tomcat-%s.tar.gz"
util.CHECKSUM_URL = "https://archive.apache.org/dist/tomcat/tomcat-%s/v%s/bin/apache-tomcat-%s.tar.gz.%s"

function util:parseVersion(path)
    local resp, err = http.get({
        url = util.TOMCAT_URL .. path
    })
    if err ~= nil or resp.status_code ~= 200 then
        error("paring release info failed." .. err)
    end
    local result = {}
    html.parse(resp.body):find("a"):each(function(i, selection)
        local href = selection:attr("href")
        local sn = string.match(href, "^v%d")
        local es = string.match(href, "/$")
        if sn and es then
            table.insert(result, {
                -- Remove 'v' prefix and trailing '/'
                version = string.sub(string.sub(href, 2), 1, -2),
                note = "",
            })
        end
    end)
    return result
end
return util
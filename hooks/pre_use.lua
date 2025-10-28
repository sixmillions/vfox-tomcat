--- When user invoke `use` command, this function will be called to get the
--- valid version information.
--- @param ctx table Context information
--- @field ctx.version string User-specified version
--- @return table Normalized version information
function PLUGIN:PreUse(ctx)
    local version = ctx.version
    
    -- Remove 'v' prefix if present (e.g., "v9.0.79" -> "9.0.79")
    if version and version:match("^v%d") then
        version = version:sub(2)
        return {
            version = version
        }
    end
    
    -- Return original version if no 'v' prefix
    return {
        version = version
    }
end
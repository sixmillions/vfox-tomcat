--- Each SDK may have different environment variable configurations.
--- This allows plugins to define custom environment variables (including PATH settings)
--- Note: Be sure to distinguish between environment variable settings for different platforms!
--- @param ctx table Context information
--- @field ctx.path string SDK installation directory
--- @return table Array of environment variable key-value pairs
function PLUGIN:EnvKeys(ctx)
    local mainPath = ctx.path
    local binPath = mainPath .. "/bin"
    
    return {
        {
            key = "CATALINA_HOME",  -- Tomcat installation directory
            value = mainPath
        },
        {
            key = "CATALINA_BASE",  -- Tomcat working directory
            value = mainPath
        },
        {
            key = "PATH",           -- Add Tomcat bin directory to PATH
            value = binPath
        }
    }
end

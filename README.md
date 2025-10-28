# vfox-tomcat

Tomcat plugin for vfox.

## Installation

After installing vfox, install the plugin by running:

```bash
vfox add tomcat

# Install via git clone
cd C:\Users\<USER>\.version-fox\plugin
git clone https://github.com/sixmillions/vfox-tomcat.git tomcat
```

## Usage

```bash
# Search all available versions
vfox search tomcat

# Search specific major version
vfox search tomcat 9

# Install a specific version
vfox install tomcat@9.0.99
vfox install tomcat@v9.0.99

# Use a specific version
vfox use tomcat@9.0.80
vfox use tomcat@v9.0.80
```

## Features

- Supports Tomcat versions 3.x to new
- Automatic checksum verification (sha512)
- Sets environment variables: CATALINA_HOME, CATALINA_BASE, PATH

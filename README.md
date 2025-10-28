# vfox-tomcat

Tomcat plugin for vfox.

## Installation

After installing vfox, install the plugin by running:

```bash
# Install via git clone
cd C:\Users\<USER>\.version-fox\plugin
git clone https://github.com/sixmillions/vfox-tomcat.git
```

## Usage

```bash
# Search all available versions
vfox search tomcat

# Search specific major version
vfox search tomcat 8

# Install a specific version
vfox install tomcat@9.0.80

# Use a specific version
vfox use tomcat@9.0.80
```

## Features

- Supports Tomcat versions 3.x to 11.x
- Automatic checksum verification (sha512/md5/sha1)
- Sets environment variables: CATALINA_HOME, CATALINA_BASE, PATH

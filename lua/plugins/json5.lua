-- lua-json5 (old json5X.lua): unix only
local kos = require "kraxli.os"
return {
  "Joakker/lua-json5",
  enabled = kos.is_unix,
  lazy = true,
  build = kos.is_win and "powershell ./install.ps1" or "./install.sh",
}

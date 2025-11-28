-- lightsout.koplugin/_meta.lua
local _ = require("gettext")

return {
    name = "lightsout",
    fullname = _("Lights Out"),
    description = _("Toggle lights to turn them all off. Each tap toggles the light and its four neighbors."),
    version = "1.0.0",
}
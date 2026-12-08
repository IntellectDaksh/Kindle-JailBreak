-- Minimal KOReader Plugin Starter (koreader/plugins/customapp.koplugin/main.lua)
local InfoMessage = require("ui/widget/infomessage")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local _ = require("gettext")

local CustomApp = WidgetContainer:extend{
    name = "customapp",
}

function CustomApp:init()
    self.ui.menu:registerToMainMenu(self)
end

function CustomApp:addToMainMenu(menu_items)
    menu_items.custom_app = {
        text = _("Custom App"),
        callback = function()
            UIManager:show(InfoMessage:new{
                text = _("Edit main.lua to build your own KOReader plugin."),
            })
        end,
    }
end

return CustomApp

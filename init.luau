local AeroTypes = require("./Library.d")

return {
	Library = (require("./Library") :: any) :: AeroTypes.Library,
	Types = require("./Library.d"),
	SaveManager = require("./addons/SaveManager"),
	ThemeManager = require("./addons/ThemeManager"),
}

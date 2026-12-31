---@meta _

---@class horizon.Opts
---@field fg string
---@field bg string
---@field sp string
---@field bold boolean
---@field italic boolean
---@field underline boolean
---@field undercurl boolean
---@field reverse boolean
---@field standout boolean
---@field link string

---@class CustomPalette
---@field ok string
---@field hint string
---@field info string
---@field warn string
---@field error string
---@field error_bg string
---@field warn_bg string
---@field info_bg string
---@field hint_bg string
---@field purple1 string
---@field gray string
---@field gold string
---@field blue string
---@field diff_change string
---@field diff_text string
---@field diff_comment string

---@alias horizon.HighlightDef {[string]: horizon.Opts}

---@alias ThemeData {theme: {[string]: horizon.Opts}, palette: {[string]: { [string]: string }}}

---@alias Theme 'light' | 'dark'

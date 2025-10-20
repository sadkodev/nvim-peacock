local M = {}

--[[ --------------------------------------------------------------------------
-- Color Utility Functions (ColorUtils)
-- Responsible for basic color conversions and manipulations.
-------------------------------------------------------------------------- ]]
local ColorUtils = {}

function ColorUtils.hsl_to_hex(h, s, l)
    s, l = s / 100, l / 100
    local c = (1 - math.abs(2 * l - 1)) * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = l - c / 2

    local r, g, b
    if h < 60 then
        r, g, b = c, x, 0
    elseif h < 120 then
        r, g, b = x, c, 0
    elseif h < 180 then
        r, g, b = 0, c, x
    elseif h < 240 then
        r, g, b = 0, x, c
    elseif h < 300 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end

    return string.format("#%02x%02x%02x",
        math.floor((r + m) * 255),
        math.floor((g + m) * 255),
        math.floor((b + m) * 255))
end

function ColorUtils.hex_to_rgb(hex)
    local r, g, b = hex:match("#(%x%x)(%x%x)(%x%x)")
    return tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
end

function ColorUtils.rgb_to_hsl(r, g, b)
    r, g, b = r / 255, g / 255, b / 255
    local max = math.max(r, g, b)
    local min = math.min(r, g, b)
    local h, s, l = 0, 0, (max + min) / 2

    if max == min then
        h = 0
        s = 0
    else
        local d = max - min
        s = l > 0.5 and d / (2 - max - min) or d / (max + min)
        if max == r then
            h = (g - b) / d + (g < b and 6 or 0)
        elseif max == g then
            h = (b - r) / d + 2
        elseif max == b then
            h = (r - g) / d + 4
        end
        h = h / 6
    end

    return h * 360, s * 100, l * 100
end

function ColorUtils.hex_to_hsl(hex)
    local r, g, b = ColorUtils.hex_to_rgb(hex)
    return ColorUtils.rgb_to_hsl(r, g, b)
end

function ColorUtils.lighten(hex, amount)
    local r, g, b = ColorUtils.hex_to_rgb(hex)
    r = math.min(255, r + amount)
    g = math.min(255, g + amount)
    b = math.min(255, b + amount)
    return string.format("#%02x%02x%02x", r, g, b)
end

function ColorUtils.darken(hex, amount)
    return ColorUtils.lighten(hex, -amount)
end

--[[ --------------------------------------------------------------------------
-- Theme Information Retrieval (ThemeInfo)
-- Responsible for getting base colors and luminance type from Neovim.
-------------------------------------------------------------------------- ]]
local ThemeInfo = {}

function ThemeInfo.get_base_colors_from_theme()
    local normal_hl = vim.api.nvim_get_hl(0, { name = "Normal" })
    local bg = normal_hl.bg and string.format("#%06x", normal_hl.bg) or "#292E42"
    local fg = normal_hl.fg and string.format("#%06x", normal_hl.fg) or "#414868"
    return bg, fg
end

function ThemeInfo.get_theme_luminance_type()
    return vim.o.background -- 'dark' or 'light'
end

--[[ --------------------------------------------------------------------------
-- Accent Color Generation (AccentColorGenerator)
-- Responsible for generating dynamic accent colors based on base theme.
-------------------------------------------------------------------------- ]]
local AccentColorGenerator = {}

function AccentColorGenerator.generate_accent_bg_color(base_hue, base_lum, fg_lum, offset_min, offset_max, sat_min,
                                                       sat_max, is_dark_theme)
    local accent_hue = (base_hue + math.random(offset_min, offset_max)) % 360
    local accent_sat = math.random(sat_min, sat_max)
    local accent_lum
    if is_dark_theme then
        accent_lum = math.random(math.min(90, base_lum + 20), math.min(95, fg_lum - 10))
    else
        accent_lum = math.random(math.max(10, fg_lum + 10), math.max(50, base_lum - 20))
    end
    return ColorUtils.hsl_to_hex(accent_hue, accent_sat, accent_lum)
end

function AccentColorGenerator.get_all_accent_colors(base_bg_h, base_bg_l, base_fg_l, is_dark_theme)
    local accents = {}
    accents.normal = AccentColorGenerator.generate_accent_bg_color(base_bg_h, base_bg_l, base_fg_l, 0, 30, 60, 80,
        is_dark_theme)
    accents.insert = AccentColorGenerator.generate_accent_bg_color(base_bg_h, base_bg_l, base_fg_l, 60, 90, 60, 80,
        is_dark_theme)
    accents.visual = AccentColorGenerator.generate_accent_bg_color(base_bg_h, base_bg_l, base_fg_l, 120, 150, 60, 80,
        is_dark_theme)
    accents.replace = AccentColorGenerator.generate_accent_bg_color(base_bg_h, base_bg_l, base_fg_l, 180, 210, 60, 80,
        is_dark_theme)
    accents.command = AccentColorGenerator.generate_accent_bg_color(base_bg_h, base_bg_l, base_fg_l, 240, 270, 60, 80,
        is_dark_theme)
    accents.inactive = AccentColorGenerator.generate_accent_bg_color(base_bg_h, base_bg_l, base_fg_l, 300, 330, 30, 50,
        is_dark_theme)
    return accents
end

--[[ --------------------------------------------------------------------------
-- Lualine Palette Builder (LualinePaletteBuilder)
-- Responsible for constructing the Lualine theme structure for each mode.
-------------------------------------------------------------------------- ]]
local LualinePaletteBuilder = {}

function LualinePaletteBuilder.build_mode_palette(mode, accent_bg, base_bg_hex, base_fg_hex, is_dark_theme)
    local lighten_amount = is_dark_theme and 10 or -10
    local darken_amount = is_dark_theme and 10 or -10
    local accent_fg_color = is_dark_theme and base_bg_hex or base_fg_hex

    return {
        a = { bg = accent_bg, fg = accent_fg_color },
        b = { bg = ColorUtils.lighten(base_bg_hex, lighten_amount), fg = base_fg_hex },
        c = { bg = base_bg_hex, fg = ColorUtils.darken(base_fg_hex, darken_amount) },
    }
end

function LualinePaletteBuilder.build_inactive_palette(base_bg_hex, is_dark_theme)
    local inactive_fg_lum_offset = is_dark_theme and 20 or -20
    local inactive_bg_lighten_amount = is_dark_theme and 5 or -5
    local inactive_fg_darken_amount = is_dark_theme and 5 or -5

    return {
        a = { bg = base_bg_hex, fg = ColorUtils.lighten(base_bg_hex, inactive_fg_lum_offset) },
        b = { bg = ColorUtils.lighten(base_bg_hex, inactive_bg_lighten_amount), fg = ColorUtils.lighten(base_bg_hex, inactive_fg_lum_offset) },
        c = { bg = base_bg_hex, fg = ColorUtils.darken(ColorUtils.lighten(base_bg_hex, inactive_fg_lum_offset), inactive_fg_darken_amount) },
    }
end

--[[ --------------------------------------------------------------------------
-- Main Palette Generation Function
-- Orchestrates the generation of the full dynamic palette.
-------------------------------------------------------------------------- ]]
function M.generate_dynamic_palette(opts)
    opts = opts or {}
    local base_bg_hex = opts.base_bg_hex
    local base_fg_hex = opts.base_fg_hex
    local is_dark_theme = opts.is_dark_theme

    local base_bg_h, base_bg_l = ColorUtils.hex_to_hsl(base_bg_hex)
    local _, _, base_fg_l = ColorUtils.hex_to_hsl(base_fg_hex)

    local accent_colors = AccentColorGenerator.get_all_accent_colors(base_bg_h, base_bg_l, base_fg_l, is_dark_theme)

    local palette = {}
    local lualine_modes = { "normal", "insert", "visual", "replace", "command" }

    for _, mode in ipairs(lualine_modes) do
        palette[mode] = LualinePaletteBuilder.build_mode_palette(mode, accent_colors[mode], base_bg_hex, base_fg_hex,
            is_dark_theme)
    end

    palette.inactive = LualinePaletteBuilder.build_inactive_palette(base_bg_hex, is_dark_theme)

    return palette
end

-- Expose public functions
M.ColorUtils = ColorUtils
M.ThemeInfo = ThemeInfo
M.generate_dynamic_palette = M.generate_dynamic_palette

return M


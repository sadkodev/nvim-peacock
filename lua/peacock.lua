local M = {}

-- Default configuration
M.config = {
    lualine = {
        enabled = true,
    },
    use_user_colorscheme = false, -- Use the current Neovim colorscheme as a base
    -- Add more configurable components here (e.g., statusline, tabline, etc.)
}

local colors = require("peacock.colors")
local utils = require("peacock.utils")

function M.apply_lualine_theme(theme_palette)
    if not M.config.lualine.enabled then
        return
    end

    -- Ensure lualine is loaded before trying to set up
    if pcall(require, "lualine") then
        require("lualine").setup({
            options = {
                theme = {
                    normal   = theme_palette.normal,
                    insert   = theme_palette.insert,
                    visual   = theme_palette.visual,
                    replace  = theme_palette.replace,
                    command  = theme_palette.command,
                    inactive = theme_palette.inactive,
                },
            },
        })
    else
        vim.notify("Lualine not found. Peacock Lualine theme not applied.", vim.log.levels.WARN)
    end
end

function M.apply_random_theme()
    math.randomseed(utils.seed_from_cwd())
    local generated_colors

    if utils.instance_nvim() <= 1 then
        -- If only one instance, revert to default Lualine theme
        if pcall(require, "lualine") then
            require("lualine").setup({}) -- Reset to default
        end
        return
    end

    local base_bg_hex, base_fg_hex = colors.ThemeInfo.get_base_colors_from_theme()
    local is_dark_theme = (colors.ThemeInfo.get_theme_luminance_type() == 'dark')

    if M.config.use_user_colorscheme then
        generated_colors = colors.generate_dynamic_palette({
            base_bg_hex = base_bg_hex,
            base_fg_hex = base_fg_hex,
            is_dark_theme = is_dark_theme,
        })
    else
        -- Default behavior (Tokyo Night-like with specific defaults)
        generated_colors = colors.generate_dynamic_palette({
            base_bg_hex = "#292E42", -- Default dark background
            base_fg_hex = "#414868", -- Default foreground
            is_dark_theme = true,    -- Assume default is dark
        })
    end

    M.apply_lualine_theme(generated_colors)
    -- Add logic here to apply to other UI elements as they are configured
end

function M.setup(opts)
    M.config = vim.tbl_deep_extend("force", M.config, opts or {})

    M.apply_random_theme()
end

return M

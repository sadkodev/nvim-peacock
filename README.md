# nvim-peacock

A Neovim plugin inspired by VS Code's Peacock, which changes your editor's UI colors based on the current project instance. This helps you quickly identify which Neovim instance you're working in, especially when juggling multiple projects.

## 🌟 Plugin Objective

The main goal of `nvim-peacock` is to enhance the user experience for developers working with multiple projects simultaneously in Neovim. By dynamically assigning a unique color palette (currently focused on the Lualine status bar) to each Neovim instance based on the working directory, the plugin provides an instant visual cue that reduces confusion and improves focus. This is especially useful in environments where you have several terminal windows or Neovim sessions open, each dedicated to a different project.

The plugin's architecture is designed to be modular and extensible, allowing for future integrations with other Neovim UI components (such as the tabline, command line, etc.) and customization of color palettes.

## 📸 Demonstration

<!-- Add your demonstration image here -->
<!-- Example: ![nvim-peacock demo](path/to/your/image.png) -->

## 🚀 Installation

It is recommended to use a plugin manager like `lazy.nvim`.

```lua
-- init.lua or in your lazy.nvim configuration
{
  'sadko/nvim-peacock', -- Ensure this path is correct if you have it locally or if you publish it on GitHub
  config = function()
    require('peacock').setup({
      -- Configuration options (see below)
      lualine = { enabled = true },
    })
  end
}
```

If you have it locally, make sure Neovim can find the plugin by adding the path to your `runtimepath` or by configuring `lazy.nvim` to load it from your local filesystem.

## ⚙️ Configuration

The `nvim-peacock` plugin is configurable. You can pass an options table to the `setup()` function.

```lua
require('peacock').setup({
  lualine = {
    enabled = true,             -- Enable/disable Lualine theming (default: true)
  },
  use_user_colorscheme = false, -- If true, generate colors based on your current Neovim colorscheme's background/foreground (default: false)
  -- Future options for other UI components can be added here
})
```

### Commands

- `:PeacockRandom`: Applies a new random color palette based on the current working directory. This is automatically executed on `VimEnter` and `DirChanged`.

## 🎨 Color Palettes

`nvim-peacock` now offers flexible color palette generation:

-   **Default (Tokyo Night-like):** If `use_user_colorscheme` is `false`, the plugin generates dark color palettes inspired by the "Tokyo Night" style, with a focus on blue-purple tones and guaranteed contrast for readability.
-   **User Colorscheme Based:** When `use_user_colorscheme` is set to `true`, the plugin attempts to extract the base background and foreground colors from your active Neovim colorscheme (`Normal` highlight group). It then generates a random palette that is harmonically related to these base colors, ensuring a consistent look with your chosen theme.

The palette is deterministically generated per working directory, meaning a project will always have the same color theme once it has been generated (unless configuration changes).

Contributions are welcome! If you have ideas for new features, improvements to color palettes, or bug fixes, feel free to open an issue or submit a pull request.

## 🎨 Color Palettes

`nvim-peacock` now offers flexible color palette generation:

-   **Default (Tokyo Night-like):** If `use_user_colorscheme` is `false`, the plugin generates dark color palettes inspired by the "Tokyo Night" style, with a focus on blue-purple tones and guaranteed contrast for readability.
-   **User Colorscheme Based:** When `use_user_colorscheme` is set to `true`, the plugin attempts to extract the base background and foreground colors from your active Neovim colorscheme (`Normal` highlight group). It then generates a random palette that is harmonically related to these base colors, ensuring a consistent look with your chosen theme.

The palette is deterministically generated per working directory, meaning a project will always have the same color theme once it has been generated (unless configuration changes).

Contributions are welcome! If you have ideas for new features, improvements to color palettes, or bug fixes, feel free to open an issue or submit a pull request.

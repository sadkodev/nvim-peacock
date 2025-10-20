local peacock = require("peacock")

vim.api.nvim_create_user_command("PeacockRandom", function()
    peacock.apply_random_theme()
end, { desc = "Apply a random Peacock theme based on current project" })

vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("PeacockAutoTheme", { clear = true }),
    callback = function()
        peacock.apply_random_theme()
    end,
})

vim.api.nvim_create_autocmd("DirChanged", {
    group = vim.api.nvim_create_augroup("PeacockAutoTheme", { clear = false }), -- Do not clear this group, as VimEnter already cleared it
    callback = function()
        peacock.apply_random_theme()
    end,
})

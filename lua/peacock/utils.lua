local M = {}

function M.seed_from_cwd()
    local cwd = vim.loop.cwd() or ""
    local hash = 0
    for i = 1, #cwd do
        hash = (hash * 131 + cwd:byte(i)) % 2 ^ 31
    end
    return hash
end

function M.instance_nvim()
    local h = io.popen("pgrep -x nvim | wc -l")
    if not h then return 0 end
    local out = h:read("*a")
    h:close()
    return tonumber(out) / 2 or 0
end

return M

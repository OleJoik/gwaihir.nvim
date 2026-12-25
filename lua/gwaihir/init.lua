local M = {}

function M.setup(opts)
    vim.validate("opts", opts or {}, "table")
    return M
end

return M

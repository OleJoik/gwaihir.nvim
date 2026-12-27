local M = {}

---@class (exact) GwaihirSetupLogOptions
---@field path? string
---@field level? GwaihirLogLevel

---@class (exact) GwaihirSetupOptions
---@field log? GwaihirSetupLogOptions

---@param opts? GwaihirSetupOptions
---@return table
function M.setup(opts)
    opts = opts or {}
    vim.validate("opts", opts, "table")
    vim.validate("opts.log", opts.log or {}, "table")

    local log_options = opts.log or {}
    local sink = require("gwaihir.file_log_sink").new({
        path = log_options.path,
    })
    local log = require("gwaihir.log").new({
        sink = sink,
        level = log_options.level,
    })
    local ok, err = log:info("Gwaihir initialized")
    if not ok then error("Could not initialize Gwaihir log: " .. err) end

    return M
end

return M

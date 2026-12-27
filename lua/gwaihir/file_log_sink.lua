local M = {}

---@class (exact) GwaihirFileLogSinkOptions
---@field path? string

---@class (exact) GwaihirFileLogSink: GwaihirLogSink
---@field path fun(self: GwaihirFileLogSink): string

local default_path = vim.fs.joinpath(
    vim.fn.stdpath("state"), "gwaihir", "gwaihir.log"
)

---@param opts? GwaihirFileLogSinkOptions
---@return GwaihirFileLogSink
function M.new(opts)
    opts = opts or {}
    local path = opts.path or default_path
    local sink = {}

    function sink:path()
        return path
    end

    function sink:write(entry)
        if vim.fn.mkdir(vim.fs.dirname(path), "p") == -1 then
            return nil, "Could not create log directory"
        end

        local file, open_err = io.open(path, "a")
        if not file then return nil, open_err end
        local written, write_err = file:write(entry)
        local closed, close_err = file:close()
        if not written then return nil, write_err end
        if not closed then return nil, close_err end
        return true
    end

    ---@cast sink GwaihirFileLogSink
    return sink
end

return M

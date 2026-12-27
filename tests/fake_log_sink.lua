local M = {}

---@class (exact) GwaihirFakeLogSink: GwaihirLogSink
---@field entries fun(self: GwaihirFakeLogSink): string[]

---@return GwaihirFakeLogSink
function M.new()
    local captured = {}
    local sink = {}

    function sink:write(entry)
        table.insert(captured, entry)
        return true
    end

    function sink:entries()
        return vim.deepcopy(captured)
    end

    ---@cast sink GwaihirFakeLogSink
    return sink
end

return M

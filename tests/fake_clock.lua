local M = {}

---@class (exact) GwaihirFakeClock: GwaihirClock
---@field set fun(self: GwaihirFakeClock, timestamp: GwaihirTimestamp)

---@param timestamp GwaihirTimestamp
---@return GwaihirFakeClock
function M.new(timestamp)
    local current = timestamp

    local clock = {}

    function clock:now()
        return current
    end

    function clock:set(next_timestamp)
        current = next_timestamp
    end

    ---@cast clock GwaihirFakeClock
    return clock
end

return M

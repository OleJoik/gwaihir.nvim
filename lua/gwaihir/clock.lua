local M = {}

---@alias GwaihirTimestamp string

---@class GwaihirClock
---@field now fun(self: GwaihirClock): GwaihirTimestamp

---@class (exact) GwaihirSystemClock: GwaihirClock

---@return GwaihirSystemClock
function M.new()
    local clock = {}

    function clock:now()
        local seconds, microseconds = vim.uv.gettimeofday()

        if type(seconds) == "table" then
            local time = seconds
            seconds = time.sec or time.tv_sec
            microseconds = time.usec or time.tv_usec
        end

        local milliseconds = math.floor((microseconds or 0) / 1000)
        return os.date("!%Y-%m-%dT%H:%M:%S", seconds)
            .. string.format(".%03dZ", milliseconds)
    end

    return clock
end

return M

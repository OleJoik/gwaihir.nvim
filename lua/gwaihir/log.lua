local M = {}

---@class GwaihirLogSink
---@field write fun(self: GwaihirLogSink, entry: string): boolean?, string?

---@alias GwaihirLogLevel "debug"|"info"|"warn"|"error"

---@class (exact) GwaihirLogOptions
---@field clock? GwaihirClock
---@field sink? GwaihirLogSink
---@field level? GwaihirLogLevel

---@class (exact) GwaihirLogger
---@field debug fun(self: GwaihirLogger, message: any): boolean?, string?
---@field info fun(self: GwaihirLogger, message: any): boolean?, string?
---@field warn fun(self: GwaihirLogger, message: any): boolean?, string?
---@field error fun(self: GwaihirLogger, message: any): boolean?, string?

local priorities = {
    DEBUG = 1,
    INFO = 2,
    WARN = 3,
    ERROR = 4,
}

---@param opts? GwaihirLogOptions
---@return GwaihirLogger
function M.new(opts)
    opts = opts or {}
    local clock = opts.clock or require("gwaihir.clock").new()
    local sink = opts.sink
    local configured_level = opts.level
    if configured_level == nil then configured_level = "info" end
    local threshold = type(configured_level) == "string"
        and priorities[configured_level:upper()]
    if not threshold then
        error("Unsupported log level: " .. tostring(configured_level))
    end
    local log = {}

    local function encode(message)
        return tostring(message)
            :gsub("\\", "\\\\")
            :gsub("\r", "\\r")
            :gsub("\n", "\\n")
    end

    local function write(level, message)
        if priorities[level] < threshold then
            return true
        end

        if not sink then
            return nil, "No log sink configured"
        end

        local entry = clock:now() .. " [" .. level .. "] "
            .. encode(message) .. "\n"
        return sink:write(entry)
    end

    function log:debug(message)
        return write("DEBUG", message)
    end

    function log:info(message)
        return write("INFO", message)
    end

    function log:warn(message)
        return write("WARN", message)
    end

    function log:error(message)
        return write("ERROR", message)
    end

    ---@cast log GwaihirLogger
    return log
end

return M

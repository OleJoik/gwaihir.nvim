local test = require("nvspec")
local describe, it = test.describe, test.it

local NOW = "2023-11-14T22:13:20.123Z"
local MESSAGE = "The eagles are coming"

local function make_log(level)
    local clock = require("tests.fake_clock").new(NOW)
    local sink = require("tests.fake_log_sink").new()
    local log = require("gwaihir.log").new({
        clock = clock, sink = sink, level = level,
    })
    return log, sink
end

local function assert_entry(sink, level)
    local entries = sink:entries()
    assert(#entries == 1)
    assert(entries[1] == NOW .. " [" .. level .. "] " .. MESSAGE .. "\n")
end

describe("gwaihir.log", function()
    it("rejects unsupported configured levels", function()
        local ok, err = pcall(make_log, "trace")

        assert(not ok)
        assert(tostring(err):match("Unsupported log level: trace$"))
    end)

    it("filters debug entries by default", function()
        local log, sink = make_log()
        local ok, err = log:debug(MESSAGE)

        assert(ok, err)
        assert(#sink:entries() == 0)
    end)

    it("writes debug entries when configured", function()
        local log, sink = make_log("debug")
        local ok, err = log:debug(MESSAGE)

        assert(ok, err)
        assert_entry(sink, "DEBUG")
    end)

    it("writes an info entry to its sink", function()
        local log, sink = make_log()
        local ok, err = log:info(MESSAGE)

        assert(ok, err)
        assert_entry(sink, "INFO")
    end)

    it("escapes multiline messages into one line", function()
        local log, sink = make_log()
        assert(log:info("first\\literal\r\nsecond\nthird"))

        local entries = sink:entries()
        assert(#entries == 1)
        assert(entries[1] == NOW .. " [INFO] first\\\\literal\\r\\nsecond\\nthird\n")
    end)

    it("writes a warning entry to its sink", function()
        local log, sink = make_log()
        local ok, err = log:warn(MESSAGE)

        assert(ok, err)
        assert_entry(sink, "WARN")
    end)

    it("writes an error entry to its sink", function()
        local log, sink = make_log()
        local ok, err = log:error(MESSAGE)

        assert(ok, err)
        assert_entry(sink, "ERROR")
    end)

    it("filters entries below its configured level", function()
        local log, sink = make_log("warn")

        assert(log:info("Remain aloft"))
        assert(log:warn("The wind is changing"))
        assert(log:error("Fly, you fools"))

        local entries = sink:entries()
        assert(#entries == 2)
        assert(entries[1]:match("%[WARN%] The wind is changing\n$"))
        assert(entries[2]:match("%[ERROR%] Fly, you fools\n$"))
    end)
end)

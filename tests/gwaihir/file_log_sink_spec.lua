local test = require("nvspec")
local describe, it = test.describe, test.it

describe("gwaihir.file_log_sink", function()
    it("uses Gwaihir's state directory by default", function()
        local sink = require("gwaihir.file_log_sink").new()
        local expected = vim.fs.joinpath(
            vim.fn.stdpath("state"), "gwaihir", "gwaihir.log"
        )

        assert(sink:path() == expected)
    end)

    it("accepts a custom log path", function()
        local custom_path = vim.fn.tempname() .. "/gwaihir.log"
        local sink = require("gwaihir.file_log_sink").new({
            path = custom_path,
        })

        assert(sink:path() == custom_path)
    end)

    it("creates its directory and appends entries", function()
        local directory = vim.fn.tempname()
        local path = vim.fs.joinpath(directory, "gwaihir.log")
        local sink = require("gwaihir.file_log_sink").new({ path = path })

        assert(sink:write("first\n"))
        assert(sink:write("second\n"))

        local file = assert(io.open(path, "rb"))
        local content = file:read("*a")
        file:close()
        vim.fn.delete(directory, "rf")
        assert(content == "first\nsecond\n")
    end)
end)

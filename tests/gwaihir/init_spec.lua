local test = require("nvspec")
local describe, it = test.describe, test.it

describe("gwaihir", function()
    it("logs initialization at info level", function()
        local directory = vim.fn.tempname()
        local path = vim.fs.joinpath(directory, "gwaihir.log")
        local gwaihir = require("gwaihir")

        assert(gwaihir.setup({ log = { path = path } }) == gwaihir)

        local file = assert(io.open(path, "rb"))
        local content = file:read("*a")
        file:close()
        vim.fn.delete(directory, "rf")
        assert(content:match(
            "^%d%d%d%d%-%d%d%-%d%dT%d%d:%d%d:%d%d%.%d%d%dZ %[INFO%] Gwaihir initialized\n$"
        ))
    end)

    it("rejects non-table options", function()
        assert(not pcall(require("gwaihir").setup, "invalid"))
    end)
end)

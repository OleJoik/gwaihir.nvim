local test = require("nvspec")
local describe, it = test.describe, test.it

describe("gwaihir", function()
    it("exposes an idempotent setup function", function()
        local gwaihir = require("gwaihir")

        assert(type(gwaihir.setup) == "function")
        assert(gwaihir.setup() == gwaihir)
        assert(gwaihir.setup({}) == gwaihir)
    end)

    it("rejects non-table options", function()
        assert(not pcall(require("gwaihir").setup, "invalid"))
    end)
end)

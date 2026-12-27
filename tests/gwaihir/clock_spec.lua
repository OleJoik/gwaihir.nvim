local test = require("nvspec")
local describe, it = test.describe, test.it

describe("gwaihir.clock", function()
    it("provides current UTC time", function()
        local timestamp = require("gwaihir.clock").new():now()

        assert(timestamp:match(
            "^%d%d%d%d%-%d%d%-%d%dT%d%d:%d%d:%d%d%.%d%d%dZ$"
        ))
    end)

    it("does not expose mutable controls", function()
        local clock = require("gwaihir.clock").new()

        assert(clock.set == nil, "production clock exposes set()")
    end)
end)

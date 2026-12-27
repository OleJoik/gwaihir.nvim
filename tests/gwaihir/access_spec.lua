local test = require("nvspec")
local describe, it = test.describe, test.it
local Access = require("gwaihir.access")

describe("gwaihir.access", function()
    it("exposes the supported operations", function()
        assert(Access.Operation.READ == "read")
        assert(Access.Operation.EDIT == "edit")
        assert(Access.Operation.CREATE == "create")
        assert(Access.Operation.MOVE == "move")
        assert(Access.Operation.DELETE == "delete")
    end)

    it("rejects unsupported operations consistently", function()
        local access = Access.new({ project_root = "/project" })
        local expected = "unsupported operation: execute"
        local selection = { file = "README.md" }

        ---@diagnostic disable-next-line: param-type-mismatch
        local checked, check_error = access:check("execute", "README.md")
        ---@diagnostic disable-next-line: param-type-mismatch
        local granted, grant_error = access:grant("execute", selection)
        ---@diagnostic disable-next-line: param-type-mismatch
        local revoked, revoke_error = access:revoke("execute", selection)

        assert(checked == nil and check_error == expected)
        assert(granted == nil and grant_error == expected)
        assert(revoked == nil and revoke_error == expected)
    end)

    it("denies every operation by default", function()
        local access = Access.new({ project_root = "/project" })
        for _, operation in pairs(Access.Operation) do
            local allowed = access:check(operation, "README.md")
            assert(not allowed, operation .. " should be denied")
        end
    end)

    it("grants one operation for one file", function()
        local access = Access.new({ project_root = "/project" })
        assert(access:grant(Access.Operation.READ, { file = "README.md" }))

        assert(access:check(Access.Operation.READ, "README.md"))
        assert(not access:check(Access.Operation.EDIT, "README.md"))
        assert(not access:check(Access.Operation.READ, "init.lua"))
    end)

    it("keeps roots and grants independent between instances", function()
        local first = Access.new({ project_root = "/first" })
        local second = Access.new({ project_root = "/second" })
        assert(first:grant(Access.Operation.READ, { file = "README.md" }))

        assert(first.project_root == "/first")
        assert(second.project_root == "/second")
        assert(first:check(Access.Operation.READ, "README.md"))
        assert(not second:check(Access.Operation.READ, "README.md"))
    end)

    it("checks directory grants by path without inspecting files", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant(read, { directory = "granted/folder" }))
        assert(access:check(read, "granted/folder/file.test"))
        assert(not access:check(read, "ungranted/folder/file.test"))

        assert(access:revoke(read, { directory = "granted/folder" }))
        assert(not access:check(read, "granted/folder/file.test"))
    end)
end)

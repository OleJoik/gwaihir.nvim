local test = require("nvspec")
local describe, it = test.describe, test.it
local Access = require("gwaihir.access")
local Operation = Access.Operation

local function other_operations_than(excluded)
    local key
    return function()
        local operation
        repeat
            key, operation = next(Operation, key)
        until key == nil or operation ~= excluded
        return operation
    end
end

describe("gwaihir.access", function()
    local file_operations = { Operation.READ, Operation.EDIT, Operation.MOVE, Operation.DELETE }

    for _, granted in ipairs(file_operations) do
        it(("a file %s grant allows only %s on that file"):format(granted, granted), function()
            local access = Access.new({ project_root = "/project" })
            local path = "README.md"

            assert(access:grant_file(granted, path))
            assert(access:check(granted, path))

            for operation in other_operations_than(granted) do
                assert(not access:check(operation, path), operation .. " should still be denied")
            end
        end)
    end

    for _, granted in pairs(Operation) do
        it(("a directory %s grant allows only %s on descendants"):format(granted, granted), function()
            local access = Access.new({ project_root = "/project" })
            local path = "docs/guides/setup.md"

            assert(access:grant_directory(granted, "docs"))
            assert(access:check(granted, path))

            for operation in other_operations_than(granted) do
                assert(not access:check(operation, path), operation .. " should still be denied")
            end
        end)
    end

    for _, revoked in ipairs(file_operations) do
        it(("revoking file %s access leaves other operations allowed"):format(revoked), function()
            local access = Access.new({ project_root = "/project" })
            local path = "README.md"

            for _, operation in ipairs(file_operations) do
                assert(access:grant_file(operation, path))
            end
            assert(access:check(revoked, path))

            assert(access:revoke_file(revoked, path))
            assert(not access:check(revoked, path), revoked .. " should now be denied")
            for _, operation in ipairs(file_operations) do
                if operation ~= revoked then
                    assert(access:check(operation, path), operation .. " should still be allowed")
                end
            end
        end)
    end

    for _, revoked in pairs(Operation) do
        it(("revoking directory %s access leaves other operations allowed on descendants"):format(revoked), function()
            local access = Access.new({ project_root = "/project" })
            local path = "docs/guides/setup.md"

            for _, operation in pairs(Operation) do
                assert(access:grant_directory(operation, "docs"))
            end
            assert(access:check(revoked, path))

            assert(access:revoke_directory(revoked, "docs"))
            assert(not access:check(revoked, path), revoked .. " should now be denied")
            for operation in other_operations_than(revoked) do
                assert(access:check(operation, path), operation .. " should still be allowed")
            end
        end)
    end
end)

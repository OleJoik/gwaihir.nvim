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
        for _, method in ipairs({
            "check", "grant_file", "grant_directory", "revoke_file", "revoke_directory",
        }) do
            ---@diagnostic disable-next-line: param-type-mismatch
            local ok, err = access[method](access, "execute", "README.md")
            assert(ok == nil and err == expected, method)
        end
    end)

    it("rejects non-string paths without changing permissions", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant_file(read, "README.md"))
        assert(access:grant_directory(read, "lua"))
        local before = access:permissions()

        for _, method in ipairs({
            "grant_file", "grant_directory", "revoke_file", "revoke_directory",
        }) do
            ---@diagnostic disable-next-line: param-type-mismatch
            local ok, err = access[method](access, read, 42)
            assert(ok == nil and err == "path must be a string", method)
            assert(vim.deep_equal(access:permissions(), before), method .. " changed permissions")
        end
    end)

    local function assert_invalid_path(invoke)
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant_directory(read, "folder"))
        local before = access:permissions()

        local ok, err = invoke(access, read)
        assert(ok == nil, "accepted the path")
        assert(type(err) == "string" and err:match("^invalid path:"),
            "did not report an invalid path: " .. tostring(err))
        assert(vim.deep_equal(access:permissions(), before), "changed permissions")
    end

    local function each_invalid_path()
        local invalid_paths = {
            {
                name = "rejects an empty path",
                path = "",
            },
            {
                name = "rejects an absolute path",
                path = "/folder/file",
            },
            {
                name = "rejects a path with a parent traversal segment",
                path = "folder/../file",
            },
            {
                name = "rejects a path with repeated separators",
                path = "folder//file",
            },
            {
                name = "rejects a path with a trailing separator",
                path = "folder/",
            },
            {
                name = "rejects a path with an embedded NUL byte",
                path = "folder/file\0suffix",
            },
            {
                name = "rejects a path with a current-directory segment",
                path = "folder/./file",
            },
            {
                name = "rejects a path combining repeated separators and parent traversal",
                path = "folder//../file",
            },
            {
                name = "rejects a path with backslash separators",
                path = "folder/nested\\file",
            },
            {
                name = "rejects a drive-relative path",
                path = "C:folder/file",
            },
            {
                name = "rejects a UNC path",
                path = "\\\\server\\share\\file",
            },
        }

        local index = 0
        return function()
            index = index + 1
            return invalid_paths[index]
        end
    end

    describe("check", function()
        for case in each_invalid_path() do
            it(case.name, function()
                assert_invalid_path(function(access, read)
                    return access:check(read, case.path)
                end)
            end)
        end
    end)

    describe("grant_file", function()
        for case in each_invalid_path() do
            it(case.name, function()
                assert_invalid_path(function(access, read)
                    return access:grant_file(read, case.path)
                end)
            end)
        end
    end)

    describe("grant_directory", function()
        for case in each_invalid_path() do
            it(case.name, function()
                assert_invalid_path(function(access, read)
                    return access:grant_directory(read, case.path)
                end)
            end)
        end
    end)

    describe("revoke_file", function()
        for case in each_invalid_path() do
            it(case.name, function()
                assert_invalid_path(function(access, read)
                    return access:revoke_file(read, case.path)
                end)
            end)
        end
    end)

    describe("revoke_directory", function()
        for case in each_invalid_path() do
            it(case.name, function()
                assert_invalid_path(function(access, read)
                    return access:revoke_directory(read, case.path)
                end)
            end)
        end
    end)

    it("grants and revokes read access to top-level and nested paths with dot", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ

        assert(access:grant_directory(read, "."))
        assert(access:check(read, "README.md"))
        assert(access:check(read, "folder/nested/file"))

        assert(access:revoke_directory(read, "."))
        assert(not access:check(read, "README.md"))
        assert(not access:check(read, "folder/nested/file"))
    end)

    it("does not grant edit access when granting project-wide read access", function()
        local access = Access.new({ project_root = "/project" })
        assert(access:grant_directory(Access.Operation.READ, "."))

        assert(not access:check(Access.Operation.EDIT, "README.md"))
    end)

    it("reports a project-wide directory grant as dot in permissions", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant_directory(read, "."))

        assert(access:permissions()[read][1].directory == ".")
    end)

    it("rejects dot and parent traversal when checking a project-wide grant", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant_directory(read, "."))

        for _, path in ipairs({ ".", "../outside" }) do
            local allowed, err = access:check(read, path)
            assert(allowed == nil and err == "invalid path: dot segment", path)
        end
    end)

    it("rejects dot as a file grant or revocation path", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant_directory(read, "."))

        for _, method in ipairs({ "grant_file", "revoke_file" }) do
            local ok, err = access[method](access, read, ".")
            assert(ok == nil and err == "invalid path: dot segment", method)
        end
    end)

    it("does not extend a directory grant to a sibling with the same prefix", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant_directory(read, "folder"))

        assert(access:check(read, "folder/nested/file"))
        local allowed, err = access:check(read, "folder-other/file")
        assert(allowed == nil and err == "read access is not permitted for folder-other/file")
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
        local read = Access.Operation.READ
        assert(access:grant_file(read, "README.md"))

        assert(access:check(read, "README.md"))
        assert(not access:check(Access.Operation.EDIT, "README.md"))
        assert(not access:check(read, "init.lua"))

        assert(access:revoke_file(read, "README.md"))
        assert(not access:check(read, "README.md"))
    end)

    it("keeps roots and grants independent between instances", function()
        local first = Access.new({ project_root = "/first" })
        local second = Access.new({ project_root = "/second" })
        assert(first:grant_file(Access.Operation.READ, "README.md"))

        assert(first.project_root == "/first")
        assert(second.project_root == "/second")
        assert(first:check(Access.Operation.READ, "README.md"))
        assert(not second:check(Access.Operation.READ, "README.md"))
    end)

    it("checks directory grants by path without inspecting files", function()
        local access = Access.new({ project_root = "/project" })
        local read = Access.Operation.READ
        assert(access:grant_directory(read, "granted/folder"))
        assert(access:check(read, "granted/folder/file.test"))
        assert(not access:check(read, "ungranted/folder/file.test"))

        assert(access:revoke_directory(read, "granted/folder"))
        assert(not access:check(read, "granted/folder/file.test"))
    end)
end)

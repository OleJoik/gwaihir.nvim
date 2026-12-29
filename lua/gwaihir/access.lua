local M = {}

---@enum GwaihirAccessOperation
M.Operation = {
    READ = "read",
    EDIT = "edit",
    CREATE = "create",
    MOVE = "move",
    DELETE = "delete",
}

---@alias GwaihirAccessSelection { file: string }|{ directory: string }

local operations = {}
for _, operation in pairs(M.Operation) do operations[operation] = true end

local function validate_operation(operation)
    if operations[operation] then return true end
    return nil, "unsupported operation: " .. tostring(operation)
end

local function validate_path(path, allow_root)
    if type(path) ~= "string" then return nil, "path must be a string" end
    if allow_root and path == "." then return true end
    if path == "" then return nil, "invalid path: empty path" end
    if path:find("\0", 1, true) then return nil, "invalid path: NUL byte" end
    if path:find("\\", 1, true) or path:match("^[A-Za-z]:") then
        return nil, "invalid path: use a relative path with forward slashes"
    end
    if path:sub(1, 1) == "/" then return nil, "invalid path: absolute path" end
    if path:sub(-1) == "/" or path:find("//", 1, true) then
        return nil, "invalid path: empty segment"
    end
    for segment in path:gmatch("[^/]+") do
        if segment == "." or segment == ".." then
            return nil, "invalid path: dot segment"
        end
    end
    return true
end

local function matches(selection, path)
    if selection.file then return selection.file == path end
    local directory = selection.directory
    return directory == "." or path == directory
        or path:sub(1, #directory + 1) == directory .. "/"
end

---@param opts { project_root: string }
---@return GwaihirAccess
function M.new(opts)
    local grants = {}
    for operation in pairs(operations) do grants[operation] = {} end
    ---@class GwaihirAccess
    ---@field project_root string
    ---@field permissions fun(self: GwaihirAccess): table<GwaihirAccessOperation, GwaihirAccessSelection[]>
    local access = { project_root = opts.project_root }

    ---@param operation GwaihirAccessOperation
    ---@param path string
    ---@return boolean?
    ---@return string?
    function access:check(operation, path)
        local valid, err = validate_operation(operation)
        if not valid then return nil, err end
        valid, err = validate_path(path)
        if not valid then return nil, err end
        for _, selection in ipairs(grants[operation]) do
            if matches(selection, path) then return true end
        end
        return nil, operation .. " access is not permitted for " .. path
    end

    local function grant(operation, kind, path)
        local valid, err = validate_operation(operation)
        if not valid then return nil, err end
        valid, err = validate_path(path, kind == "directory")
        if not valid then return nil, err end
        grants[operation][#grants[operation] + 1] = { [kind] = path }
        return true
    end

    ---@param operation GwaihirAccessOperation
    ---@param path string
    ---@return boolean?, string?
    function access:grant_file(operation, path)
        return grant(operation, "file", path)
    end

    ---Grant access to a directory and all its descendants. Use "." for the project root.
    ---@param operation GwaihirAccessOperation
    ---@param path string
    ---@return boolean?, string?
    function access:grant_directory(operation, path)
        return grant(operation, "directory", path)
    end

    local function revoke(operation, kind, path)
        local valid, err = validate_operation(operation)
        if not valid then return nil, err end
        valid, err = validate_path(path, kind == "directory")
        if not valid then return nil, err end
        for index, granted in ipairs(grants[operation]) do
            if granted[kind] == path then
                table.remove(grants[operation], index)
                return true
            end
        end
        return true
    end

    ---@param operation GwaihirAccessOperation
    ---@param path string
    ---@return boolean?, string?
    function access:revoke_file(operation, path)
        return revoke(operation, "file", path)
    end

    ---@param operation GwaihirAccessOperation
    ---@param path string
    ---@return boolean?, string?
    function access:revoke_directory(operation, path)
        return revoke(operation, "directory", path)
    end

    function access:permissions()
        return vim.deepcopy(grants)
    end

    return access
end

return M

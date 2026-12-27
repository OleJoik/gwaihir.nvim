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

---@class GwaihirAccess
---@field project_root string
---@field check fun(self: GwaihirAccess, operation: GwaihirAccessOperation, path: string): boolean?, string?
---@field grant fun(self: GwaihirAccess, operation: GwaihirAccessOperation, selection: GwaihirAccessSelection): boolean?, string?
---@field revoke fun(self: GwaihirAccess, operation: GwaihirAccessOperation, selection: GwaihirAccessSelection): boolean?, string?
---@field permissions fun(self: GwaihirAccess): table<GwaihirAccessOperation, GwaihirAccessSelection[]>

local operations = {}
for _, operation in pairs(M.Operation) do operations[operation] = true end

local function validate_operation(operation)
    if operations[operation] then return true end
    return nil, "unsupported operation: " .. tostring(operation)
end

local function matches(selection, path)
    if selection.file then return selection.file == path end
    local directory = selection.directory
    return path == directory
        or path:sub(1, #directory + 1) == directory .. "/"
end

---@param opts { project_root: string }
---@return GwaihirAccess
function M.new(opts)
    local grants = {}
    for operation in pairs(operations) do grants[operation] = {} end
    local access = { project_root = opts.project_root }

    function access:check(operation, path)
        local valid, err = validate_operation(operation)
        if not valid then return nil, err end
        for _, selection in ipairs(grants[operation]) do
            if matches(selection, path) then return true end
        end
        return nil, operation .. " access is not permitted for " .. path
    end

    function access:grant(operation, selection)
        local valid, err = validate_operation(operation)
        if not valid then return nil, err end
        grants[operation][#grants[operation] + 1] = vim.deepcopy(selection)
        return true
    end

    function access:revoke(operation, selection)
        local valid, err = validate_operation(operation)
        if not valid then return nil, err end
        for index, granted in ipairs(grants[operation]) do
            if vim.deep_equal(granted, selection) then
                table.remove(grants[operation], index)
                return true
            end
        end
        return true
    end

    function access:permissions()
        return vim.deepcopy(grants)
    end

    ---@cast access GwaihirAccess
    return access
end

return M

local getinfo = getinfo or debug.getinfo
local Hooked = {}

local Detected, Kill

setthreadidentity(2)

for i, v in getgc(true) do
    if typeof(v) == "table" then
        local DetectFunc = rawget(v, "Detected")
        local KillFunc = rawget(v, "Kill")

        -- Anti-cheat Detected bypass
        if typeof(DetectFunc) == "function" and not Detected then
            Detected = DetectFunc

            local Old; Old = hookfunction(Detected, function(Action, Info, NoCrash)
                return true
            end)

            table.insert(Hooked, Detected)
        end

        -- Anti-cheat Kill bypass
        if rawget(v, "Variables") and rawget(v, "Process") and typeof(KillFunc) == "function" and not Kill then
            Kill = KillFunc
            local Old; Old = hookfunction(Kill, function(Info)
                return
            end)

            table.insert(Hooked, Kill)
        end

        -- Local Logs bypass
        local LogFunc = rawget(v, "Log")
        if typeof(LogFunc) == "function" then
            local Old; Old = hookfunction(LogFunc, function(...)
                return
            end)
            table.insert(Hooked, LogFunc)
        end

        -- Clear Logs table
        local Variables = rawget(v, "Variables")
        if typeof(Variables) == "table" then
            local Logs = rawget(Variables, "Logs")
            if typeof(Logs) == "table" then
                table.clear(Logs)
            end
        end

        -- Service.Log bypass (alternative logging method)
        local Service = rawget(v, "Service")
        if typeof(Service) == "table" then
            local SvcLog = rawget(Service, "Log")
            if typeof(SvcLog) == "function" then
                local Old; Old = hookfunction(SvcLog, function(...)
                    return
                end)
                table.insert(Hooked, SvcLog)
            end

            if rawget(Service, "Logs") and typeof(rawget(Service, "Logs")) == "table" then
                table.clear(Service.Logs)
            end
        end
    end
end

-- Hook debug.info to prevent command logging
local Old; Old = hookfunction(getrenv().debug.info, newcclosure(function(...)
    local LevelOrFunc, Info = ...

    if Detected and LevelOrFunc == Detected then
        return coroutine.yield(coroutine.running())
    end

    return Old(...)
end))

setthreadidentity(8)

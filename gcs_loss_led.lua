-- This script is to prototype loss of Radio Communication between the Pixhawk and GCS
-- After 5 seconds without a GCS heartbeat, turn on an LED
-- The LED represents the emergency shutdown of propulsion power for this prototype
-- Date: 12/2/2026
-- Author: Casey Macias

local relay_index = 0       -- The first relay (Relay 1) in Mission Planner
local timeout_ms = 5000     -- 5000 ms (5s) timeout without a heartbeat
local update_ms = 200       -- Time between checks (200ms or 0.2s)

relay:off(relay_index)      -- Turn LED off using relay_index

local function update()     
    
    local last_heartbeat_ms = gcs:last_seen()   -- Returns a timestamp in milliseconds since the Pixhawk started (When it last received a heartbeat)
    
    if last_heartbeat_ms:tofloat() == 0 then    -- Handle startup: Before receiving first GCS heartbeat, timestamp is 0. Wait until timestamp isn't 0
        relay:off(relay_index)                  -- Keep LED off in startup
        return update, update_ms                -- Schedule another check
    end

    local now_ms = millis()                     -- Get current time since startup (ArduPilot)
    local elapsed_ms = (now_ms - last_heartbeat_ms):tofloat()   -- Calculate elapsed time between current time and last heartbeat. Convert to a float

    if elapsed_ms >= timeout_ms then            -- If the elapsed time is greater than or equal to the set timeout, then turn on LED (meaning connection is lost)
        relay:on(relay_index)
    else
        relay:off(relay_index)                  -- Otherwise, keep it off
    end


    return update, update_ms    -- Tells ArduPilot which function to call next, and how many ms to wait
end

return update, update_ms    -- Schedules first function call
local ProfileLease = {}

function ProfileLease.acquire(store, key, token, clock, duration, isPresent)
    return store:UpdateAsync(key, function(current)
        if not isPresent() then return nil end
        if current ~= nil and typeof(current) ~= "table" then return nil end
        local profile = table.clone(current or {})
        local lease = profile.Lease
        if typeof(lease) == "table" and lease.Token ~= token
            and typeof(lease.Expires) == "number" and lease.Expires > clock() then
            return nil
        end
        profile.Lease = {Token = token, Expires = clock() + duration}
        return profile
    end)
end

function ProfileLease.save(store, key, token, clock, duration, snapshot, release)
    return store:UpdateAsync(key, function(current)
        local lease = typeof(current) == "table" and current.Lease
        if typeof(lease) ~= "table" or lease.Token ~= token then return nil end
        local record = table.clone(current)
        for field, value in pairs(snapshot) do record[field] = value end
        record.Lease = if release then nil else {Token = token, Expires = clock() + duration}
        return record
    end)
end

return ProfileLease

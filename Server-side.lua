local socket = require("socket")

local port = tonumber(arg and arg[1]) or 8080
local server = assert(socket.bind("0.0.0.0", port))
server:settimeout(1)

local function send_response(client, status, content_type, body)
    local response = {
        "HTTP/1.1 " .. status,
        "Content-Type: " .. content_type,
        "Content-Length: " .. tostring(#body),
        "Connection: close",
        "",
        body,
    }
    client:send(table.concat(response, "\r\n"))
end

print(string.format("Lua server listening on http://0.0.0.0:%d", port))

while true do
    local client = server:accept()
    if client then
        client:settimeout(5)
        local request_line = client:receive("*l")

        if request_line then
            local method, path = request_line:match("^(%S+) (%S+) HTTP/%d%.%d$")
            if method == "GET" and path == "/health" then
                send_response(client, "200 OK", "application/json", '{"status":"ok"}')
            elseif method == "GET" and path == "/" then
                send_response(client, "200 OK", "text/plain", "Server is running")
            else
                send_response(client, "404 Not Found", "application/json", '{"error":"not found"}')
            end
        else
            send_response(client, "400 Bad Request", "application/json", '{"error":"bad request"}')
        end

        client:close()
    end
end

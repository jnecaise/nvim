# Run by the Julia DAP adapter in a dedicated environment containing DebugAdapter.
using Sockets
import DebugAdapter
server = listen(ip"127.0.0.1", parse(Int, ARGS[1]))
try
    socket = accept(server)
    try
        run(DebugAdapter.DebugSession(socket))
    finally
        close(socket)
    end
finally
    close(server)
end

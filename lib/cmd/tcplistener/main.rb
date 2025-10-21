require 'socket'
require_relative '../../request/request'

# def get_lines_channel(io, byte_size)
#   queue = Queue.new
#
#   Thread.new do
#     current_line = ''
#
#     while chunk = io.recv(byte_size)
#       while (line_break = chunk.index("\n"))
#         current_line += chunk[0, line_break]
#         queue << current_line
#         current_line = ''
#         chunk = chunk[(line_break + 1)..]
#       end
#
#       current_line += chunk
#     end
#
#     queue << current_line unless current_line.empty?
#   ensure
#     io.close
#     queue << :__EOF__ # signal end of stream
#   end
#
#   queue
# end

sock = Socket.new Socket::AF_INET, Socket::SOCK_STREAM, 0
sockaddr = Socket.sockaddr_in(42_069, 'localhost')
sock.bind(sockaddr)
sock.listen(1)

$stdout.sync = true
puts 'Listening on port 42069'

while true
  client_socket, client_addrinfo = sock.accept
  port, host = Socket.unpack_sockaddr_in(client_addrinfo)
  # client_socket.set_encoding('UTF-8')
  puts "Connection accepted from: #{host}:#{port}"
  req = request_from_reader(client_socket)

  puts "Request line:\n- Method: #{req.method}\n- Target: #{req.target}\n- Version: #{req.version}"
end

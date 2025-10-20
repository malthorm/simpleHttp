require 'socket'

udp_host = 'localhost'
udp_port = 42_069

socket = UDPSocket.new

puts 'Type your messages and hit Enter:'

loop do
  print '> '
  line = $stdin.gets
  break if line.nil?

  line = line.chomp

  begin
    bsize = socket.send(line, 0, udp_host, udp_port)
    puts "(got #{bsize} bytes)"
  rescue StandardError => e
    warn "Error sending packet: #{e.message}"
  end
end

socket.close
puts 'Sockets closes.'

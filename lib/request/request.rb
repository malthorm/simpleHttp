RequestLine = Data.define(:method, :target, :version)
Request = Data.define(:request_line)

class MalformedRequestLine < StandardError; end
class UnsupportedHTTPVersion < StandardError; end

def valid_http_version?(http_version)
  parts = http_version.split('/', 2)
  raise MalformedRequestLine, "Missing protocol/version separator" unless parts.size == 2
  protocol, version = parts
  raise MalformedRequestLine, "Expected 'HTTP', got '#{protocol}'" unless protocol == "HTTP"
  raise UnsupportedHTTPVersion, "Unsupported version #{version}" unless version == "1.1"
  true
end

def valid_http_method?(method)
  raise MalformedRequestLine, "Unsupported HTTP method #{method.inspect}" unless %w[GET POST PUT PATCH DELETE].include?(method)
  true
end


def parse_request_line(raw)
  separator = "\r\n"
  idx = raw.index(separator)
  raise MalformedRequestLine, "No CRLF found" unless idx

  start_line = raw[0, idx]
  rest = raw[(idx + separator.length)..]

  parts = start_line.split(" ")
  raise MalformedRequestLine, "Expected 3 parts, got #{parts.length}" unless parts.length == 3

  method, target, http_version = parts

  valid_http_method?(method)
  valid_http_version?(http_version)

  version = http_version.split("/", 2).last
  rl = RequestLine.new(method:, target:, version:)
  [rl, rest]
end

def request_from_reader(io)
  raw = io.read.to_s
  rl, _rest = parse_request_line(raw)
  Request.new(request_line: rl)
ensure
  io.close
end

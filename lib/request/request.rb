RequestLine = Data.define(:method, :target, :version)

class MalformedRequestLine < StandardError; end
class UnsupportedHTTPVersion < StandardError; end

class Request
  attr_accessor :state, :request_line

  STATE_INITIALIZED = :initialized
  STATE_DONE = :done
  SEPARATOR = "\r\n"

  def initialize
    @state = STATE_INITIALIZED
    @request_line = nil
  end

  # Attempt to parse as much as possible from the given chunk of streamed data
  # Returns [consumed_bytes, error]
  def parse(data)
    return [0, nil] if @state == STATE_DONE
    return [0, nil] unless (idx = data.index(SEPARATOR)) # need more data to parse, do nothing

    start_line = data[0, idx]
    data[(idx + SEPARATOR.length)..]
    parts = start_line.split(' ')
    return [0, nil] if parts.length < 3 # incomplete?

    method, target, http_version = parts
    valid_http_method?(method)
    valid_http_version?(http_version)

    version = http_version.split('/', 2).last
    @request_line = RequestLine.new(method: method, target: target, version: version)
    @state = STATE_DONE

    [idx + 2, nil]
  rescue MalformedRequestLine, UnsupportedHTTPVersion => e
    [0, e]
  end

  def valid_http_method?(method)
    raise MalformedRequestLine, "Unsupported HTTP method #{method.inspect}" unless %w[GET POST PUT PATCH
                                                                                      DELETE].include?(method)

    true
  end

  def valid_http_version?(http_version)
    parts = http_version.split('/', 2)
    raise MalformedRequestLine, 'Missing protocol/version separator' unless parts.size == 2

    protocol, version = parts
    raise MalformedRequestLine, "Expected 'HTTP', got '#{protocol}'" unless protocol == 'HTTP'
    raise UnsupportedHTTPVersion, "Unsupported version #{version}" unless version == '1.1'

    true
  end
end

def request_from_reader(reader)
  request = Request.new
  buffer = +''
  chunk = +''
  chunk_size = 8

  until request.state == Request::STATE_DONE
    buf_len = reader.read(chunk, chunk_size)
    break if buf_len.nil? || buf_len.zero? # no \r\n -> need more data

    buffer << chunk[0, buf_len]
    consumed_bytes, err = request.parse(buffer)
    raise err if err

    # Remove parsed data from buffer
    buffer = buffer[consumed_bytes..] if consumed_bytes
  end

  request
end

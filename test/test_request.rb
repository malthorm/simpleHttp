require 'test_helper'
require 'stringio'
require 'request/request'

class TestRequestFromReader < Minitest::Test
  def test_good_get_request_root
    input = StringIO.new("GET / HTTP/1.1\r\nHost: localhost:42069\r\nUser-Agent: curl\r\nAccept: */*\r\n\r\n")
    request = request_from_reader(input)

    refute_nil request
    assert_equal 'GET', request.request_line.method
    assert_equal '/', request.request_line.target
    assert_equal '1.1', request.request_line.version
  end

  def test_good_get_request_with_path
    input = StringIO.new("GET /coffee HTTP/1.1\r\nHost: localhost:42069\r\nUser-Agent: curl\r\nAccept: */*\r\n\r\n")
    request = request_from_reader(input)

    refute_nil request
    assert_equal 'GET', request.request_line.method
    assert_equal '/coffee', request.request_line.target
    assert_equal '1.1', request.request_line.version
  end

  def test_invalid_request_line
    input = StringIO.new("/coffee HTTP/1.1\r\nHost: localhost:42069\r\nUser-Agent: curl\r\nAccept: */*\r\n\r\n")

    assert_raises(MalformedRequestLine) do
      request_from_reader(input)
    end
  end

  def test_unsupported_http_version
    input = StringIO.new("GET / HTTP/1.0\r\nHost: localhost:42069\r\nUser-Agent: curl\r\nAccept: */*\r\n\r\n")

    assert_raises(UnsupportedHTTPVersion) do
      request_from_reader(input)
    end
  end

  def test_invalid_method
    input = StringIO.new("BREW /coffee HTTP/1.1\r\nHost: localhost\r\n\r\n")
    assert_raises(MalformedRequestLine) { request_from_reader(input) }
  end

  def test_invalid_version_format
    input = StringIO.new("GET / HTTP-1.1\r\nHost: localhost\r\n\r\n")
    assert_raises(MalformedRequestLine) { request_from_reader(input) }
  end

  def test_unsupported_version
    input = StringIO.new("GET / HTTP/2.0\r\nHost: localhost\r\n\r\n")
    assert_raises(UnsupportedHTTPVersion) { request_from_reader(input) }
  end
end

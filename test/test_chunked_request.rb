require 'test_helper'
require 'chunk_reader'
require 'request/request'

class TestRequestParser < Minitest::Test
  def setup
    @base_req = "GET / HTTP/1.1\r\nHost: localhost:42069\r\nUser-Agent: curl\r\nAccept: */*\r\n\r\n"
    @path_req = "GET /coffee HTTP/1.1\r\nHost: localhost:42069\r\nUser-Agent: curl\r\nAccept: */*\r\n\r\n"
  end

  def test_get_request_with_chunk_size3
    reader = ChunkReader.new(@base_req, 3)
    req = request_from_reader(reader)

    refute_nil req.request_line
    assert_equal 'GET', req.request_line.method
    assert_equal '/', req.request_line.target
    assert_equal '1.1', req.request_line.version
  end

  def test_get_request_with_chunk_size1
    reader = ChunkReader.new(@path_req, 1)
    req = request_from_reader(reader)

    refute_nil req.request_line
    assert_equal 'GET', req.request_line.method
    assert_equal '/coffee', req.request_line.target
    assert_equal '1.1', req.request_line.version
  end

  def test_get_request_with_chunk_size8
    reader = ChunkReader.new(@base_req, 8)
    req = request_from_reader(reader)

    refute_nil req.request_line
    assert_equal 'GET', req.request_line.method
    assert_equal '/', req.request_line.target
    assert_equal '1.1', req.request_line.version
  end

  def test_get_request_with_chunk_size1024
    reader = ChunkReader.new(@base_req, 1024)
    req = request_from_reader(reader)

    refute_nil req.request_line
    assert_equal 'GET', req.request_line.method
    assert_equal '/', req.request_line.target
    assert_equal '1.1', req.request_line.version
  end

  def test_invalid_method
    reader = ChunkReader.new("BREW /coffee HTTP/1.1\r\n", 4)
    assert_raises(MalformedRequestLine) { request_from_reader(reader) }
  end

  def test_unsupported_version
    reader = ChunkReader.new("GET / HTTP/2.0\r\n", 4)
    assert_raises(UnsupportedHTTPVersion) { request_from_reader(reader) }
  end
end

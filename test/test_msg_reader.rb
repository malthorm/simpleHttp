require 'test_helper'
require 'stringio'
require 'reader'

class TestReadsIn8ByteChunks < Minitest::Test
  def test_reads_in_8_byte_chunks
    output = StringIO.new
    $stdout = output

    reads_in_8_byte_chunks(@filename, 8)

    $stdout = STDOUT # restore normal output

    # Dynamically build expected output
    expected = @content.scan(/.{1,8}/m).map { |chunk| "read: #{chunk}\n" }.join

    assert_equal expected, output.string
  end
end

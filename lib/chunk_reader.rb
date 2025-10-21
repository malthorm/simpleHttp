# simulate a TCP connection: data doesn't arrive all at once
# it comes in small chunks (packets)
class ChunkReader
  def initialize(data, num_bytes_per_read)
    @data = data
    @num_bytes_per_read = num_bytes_per_read
    @pos = 0
  end

  # Reads up to num_bytes_per_read per call
  def read(buffer = +'', _len = nil)
    return 0 if @pos >= @data.length

    end_index = @pos + @num_bytes_per_read
    end_index = @data.length if end_index > @data.length
    chunk = @data[@pos...end_index]
    @pos = end_index
    buffer.replace(chunk)
    chunk.length
  end
end

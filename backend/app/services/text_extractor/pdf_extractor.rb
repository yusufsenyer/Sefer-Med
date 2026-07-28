class TextExtractor
  class PdfExtractor
    def self.extract(buffer)
      io = StringIO.new(buffer)
      reader = PDF::Reader.new(io)
      reader.pages.map(&:text).join("\n")
    end
  end
end

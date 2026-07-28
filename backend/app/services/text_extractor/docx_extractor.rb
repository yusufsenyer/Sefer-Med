class TextExtractor
  class DocxExtractor
    def self.extract(buffer)
      doc = Docx::Document.new(StringIO.new(buffer))
      doc.paragraphs.map(&:text).join("\n")
    end
  end
end

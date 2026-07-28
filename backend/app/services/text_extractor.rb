class TextExtractor
  class UnsupportedFileError < StandardError; end
  class EmptyFileError < StandardError; end

  MAX_CHARS = 15_000

  METHODS_KEYWORDS = %w[
    methods method methodology study design study population
    material and methods materials and methods patients and methods
    experimental setup experimental design
    variables data collection measurements study definitions
    outcomes outcome measures data sources
  ].freeze

  RESULTS_KEYWORDS = %w[
    results findings outcomes result
  ].freeze

  def self.call(file)
    new(file).call
  end

  def initialize(file)
    @file = file
    @mime_type = file.content_type || "application/octet-stream"
    @buffer = file.read
    @buffer.force_encoding("BINARY")
  end

  def call
    text = extract_text

    if text.nil? || text.strip.empty?
      raise EmptyFileError, "Dosyadan metin çıkarılamadı. Dosya boş veya okunamıyor olabilir."
    end

    text = prioritize_relevant_sections(text) if text.length > MAX_CHARS
    text
  end

  private

  def extract_text
    case @mime_type
    when "application/pdf"
      PdfExtractor.extract(@buffer)
    when "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      DocxExtractor.extract(@buffer)
    when "text/plain"
      @buffer.dup.force_encoding("UTF-8").to_s
    else
      raise UnsupportedFileError,
        "Desteklenmeyen dosya türü: \"#{@mime_type}\". PDF (.pdf), DOCX (.docx) veya TXT (.txt) dosyası yükleyin."
    end
  end

  def prioritize_relevant_sections(text)
    lower = text.downcase

    methods_index = nil
    METHODS_KEYWORDS.each do |kw|
      idx = lower.index(kw)
      next unless idx
      methods_index = idx if methods_index.nil? || idx < methods_index
    end

    return text if methods_index.nil?

    after_methods = lower[(methods_index + 1)..]
    methods_end_index = nil
    RESULTS_KEYWORDS.each do |kw|
      idx = after_methods.index(kw)
      next unless idx
      global_idx = methods_index + 1 + idx
      methods_end_index = global_idx if methods_end_index.nil? || global_idx < methods_end_index
    end

    if methods_end_index.nil?
      section = text[methods_index..]
      return section.length > MAX_CHARS ? section[0, MAX_CHARS] : section
    end

    section = text[methods_index..(methods_end_index + 5000)]
    section.length > MAX_CHARS ? section[0, MAX_CHARS] : section
  end
end

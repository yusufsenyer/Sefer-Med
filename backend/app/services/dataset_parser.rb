class DatasetParser
  class ParseError < StandardError; end

  TARGET_KEYWORDS = %w[target label outcome class y dependent].freeze

  def self.parse(file)
    new(file).parse
  end

  def initialize(file)
    @file = file
    @mime_type = file.content_type || "application/octet-stream"
    @buffer = file.read
    @buffer.force_encoding("BINARY")
  end

  def parse
    case @mime_type
    when "text/csv", "application/vnd.ms-excel"
      parse_csv
    when "application/json"
      parse_json
    when "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
         "application/vnd.ms-excel.sheet.macroEnabled.12"
      parse_xlsx
    else
      raise ParseError, "Desteklenmeyen dosya türü: \"#{@mime_type}\". CSV, JSON veya XLSX dosyası yükleyin."
    end
  rescue ParseError
    raise
  rescue => e
    raise ParseError, "Dosya ayrıştırılamadı: #{e.message}"
  end

  private

  def parse_csv
    rows = CSV.parse(@buffer.dup.force_encoding("UTF-8"), headers: true)
    headers = rows.headers.compact
    total_rows = rows.count
    total_columns = headers.length
    target_column = detect_target_column(headers)

    {
      total_rows: total_rows,
      total_columns: total_columns,
      target_column: target_column,
      columns: headers,
      sample_rows: rows.first(5).map { |r| r.to_h }
    }
  end

  def parse_json
    data = JSON.parse(@buffer.dup.force_encoding("UTF-8"))
    if data.is_a?(Array)
      total_rows = data.length
      headers = data.first&.keys || []
      total_columns = headers.length
      target_column = detect_target_column(headers)
      {
        total_rows: total_rows,
        total_columns: total_columns,
        target_column: target_column,
        columns: headers,
        sample_rows: data.first(5)
      }
    elsif data.is_a?(Hash)
      rows = data.values.first
      if rows.is_a?(Array)
        total_rows = rows.length
        headers = rows.first&.keys || []
        total_columns = headers.length
        target_column = detect_target_column(headers)
        {
          total_rows: total_rows,
          total_columns: total_columns,
          target_column: target_column,
          columns: headers,
          sample_rows: rows.first(5)
        }
      else
        raise ParseError, "JSON formatı anlaşılamadı. Dizi (array of objects) veya { key: [...] } bekleniyor."
      end
    else
      raise ParseError, "JSON formatı anlaşılamadı. Dizi (array of objects) veya { key: [...] } bekleniyor."
    end
  end

  def parse_xlsx
    spreadsheet = Roo::Spreadsheet.open(StringIO.new(@buffer), extension: :xlsx)
    sheet = spreadsheet.sheet(0)
    headers = sheet.row(1).compact.map(&:to_s)
    total_rows = sheet.last_row.to_i - 1
    total_columns = headers.length
    target_column = detect_target_column(headers)

    sample_rows = []
    (2..[sheet.last_row.to_i, 6].min).each do |i|
      row = sheet.row(i)
      sample_rows << headers.each_with_index.map { |h, idx| [h, row[idx].to_s] }.to_h
    end

    {
      total_rows: total_rows,
      total_columns: total_columns,
      target_column: target_column,
      columns: headers,
      sample_rows: sample_rows
    }
  end

  def detect_target_column(headers)
    headers.each do |h|
      normalized = h.to_s.downcase.strip
      return h if TARGET_KEYWORDS.include?(normalized)
    end
    nil
  end
end

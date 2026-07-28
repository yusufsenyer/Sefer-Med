class AnalysisSchema
  class ValidationError < StandardError; end

  SCHEMA = Dry::Schema.Params do
    required(:hasDataset).filled(:bool)
    required(:datasetType).maybe(:string)
    required(:datasetDescription).maybe(:string)
    required(:algorithms).array(:hash) do
      required(:name).filled(:string)
      required(:mentioned_as).filled(:string)
    end
    required(:confidence).filled(:string, included_in?: %w[high medium low])
    required(:rawSummary).filled(:string)
  end

  def self.validate(data)
    result = SCHEMA.call(data)

    unless result.success?
      return { valid: false, errors: result.errors.to_h }
    end

    { valid: true, data: result.to_h }
  end

  def self.validate!(data)
    result = SCHEMA.call(data)
    raise ValidationError, result.errors.to_h.to_s unless result.success?
    result.to_h
  end
end

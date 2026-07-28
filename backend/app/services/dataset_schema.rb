class DatasetSchema
  class ValidationError < StandardError; end

  GENERATE_SCHEMA = Dry::Schema.Params do
    required(:variables).array(:hash) do
      required(:name).filled(:string)
      required(:type).filled(:string, included_in?: %w[numeric categorical boolean text date])
      required(:role).filled(:string, included_in?: %w[feature target exclusion])
    end
    required(:estimated_rows).filled(:integer)
    required(:target_variable).maybe(:string)
    required(:description).filled(:string)
    required(:sample_rows).array(:hash)
  end

  CHAT_RESPONSE_SCHEMA = Dry::Schema.Params do
    required(:message).filled(:string)
    required(:ready_to_finalize).maybe(:bool)
    optional(:ready).maybe(:bool)
    optional(:missing_info).maybe(:array)
  end

  FINALIZE_SCHEMA = Dry::Schema.Params do
    required(:variables).array(:hash) do
      required(:name).filled(:string)
      required(:type).filled(:string, included_in?: %w[numeric categorical boolean text date])
      required(:role).filled(:string, included_in?: %w[feature target exclusion])
    end
    required(:estimated_rows).filled(:integer)
    required(:target_variable).maybe(:string)
    required(:description).filled(:string)
    required(:sample_rows).array(:hash)
  end

  EXTRACT_VARIABLES_SCHEMA = Dry::Schema.Params do
    required(:variables).array(:hash) do
      required(:name).filled(:string)
      required(:type).filled(:string, included_in?: %w[numeric categorical boolean text date])
      required(:role).filled(:string, included_in?: %w[feature target exclusion])
    end
    optional(:message).maybe(:string)
  end

  def self.validate_generate(data)
    GENERATE_SCHEMA.call(data)
  end

  def self.validate_generate!(data)
    result = GENERATE_SCHEMA.call(data)
    raise ValidationError, result.errors.to_h.to_s unless result.success?
    result.to_h
  end

  def self.validate_chat_response(data)
    CHAT_RESPONSE_SCHEMA.call(data)
  end

  def self.validate_chat_response!(data)
    result = CHAT_RESPONSE_SCHEMA.call(data)
    raise ValidationError, result.errors.to_h.to_s unless result.success?
    validated = result.to_h
    if validated[:ready_to_finalize].nil? && validated.key?(:ready)
      validated[:ready_to_finalize] = validated[:ready]
    end
    validated[:ready_to_finalize] = false if validated[:ready_to_finalize].nil?
    validated
  end

  def self.validate_finalize(data)
    FINALIZE_SCHEMA.call(data)
  end

  def self.validate_finalize!(data)
    result = FINALIZE_SCHEMA.call(data)
    raise ValidationError, result.errors.to_h.to_s unless result.success?
    result.to_h
  end

  def self.validate_extract_variables(data)
    EXTRACT_VARIABLES_SCHEMA.call(data)
  end

  def self.validate_extract_variables!(data)
    result = EXTRACT_VARIABLES_SCHEMA.call(data)
    raise ValidationError, result.errors.to_h.to_s unless result.success?
    result.to_h
  end
end

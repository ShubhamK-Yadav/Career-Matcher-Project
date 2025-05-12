# frozen_string_literal: true

# Service to deduplicate attributes in params
class DeduplicatorService
  def self.deduplicate!(params_hash, key)
    return unless params_hash

    seen = Set.new
    params_hash.reject! do |_, attrs|
      value = attrs[key]
      dup = seen.include?(value)
      seen << value
      dup
    end
  end
end

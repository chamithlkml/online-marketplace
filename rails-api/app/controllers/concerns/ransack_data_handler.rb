module RansackDataHandler
  extend ActiveSupport::Concern

  private

  def pagy_hash(pagy)
    pagy.data_hash(data_keys: %i[page last count previous_url next_url last_url])
  end
end

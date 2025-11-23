# frozen_string_literal: true

class RichContentPageView
  include Elasticsearch::Model

  index_name "rich_content_page_views"

  def self.index_name_from_body(body)
    USE_ES_ALIASES ? "#{index_name}-#{body["timestamp"].first(7)}" : index_name
  end

  settings number_of_shards: 1, number_of_replicas: 0

  mapping dynamic: :strict do
    indexes :rich_content_id, type: :long
    indexes :rich_content_external_id, type: :keyword
    indexes :product_id, type: :long
    indexes :purchase_id, type: :long
    indexes :timestamp, type: :date
    indexes :seller_id, type: :long
    indexes :user_id, type: :long
    indexes :ip_address, type: :keyword
    indexes :browser_guid, type: :keyword
    indexes :page_position, type: :integer
    indexes :page_title, type: :keyword
  end
end

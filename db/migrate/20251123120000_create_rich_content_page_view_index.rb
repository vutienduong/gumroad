# frozen_string_literal: true

class CreateRichContentPageViewIndex < ActiveRecord::Migration[6.1]
  def up
    if Rails.env.production? || Rails.env.staging?
      RichContentPageView.__elasticsearch__.create_index!(index: "rich_content_page_views_v1")
      EsClient.indices.put_alias(name: "rich_content_page_views", index: "rich_content_page_views_v1")
    else
      RichContentPageView.__elasticsearch__.create_index!
    end
  end

  def down
    if Rails.env.production? || Rails.env.staging?
      EsClient.indices.delete_alias(name: "rich_content_page_views", index: "rich_content_page_views_v1")
      RichContentPageView.__elasticsearch__.delete_index!(index: "rich_content_page_views_v1")
    else
      RichContentPageView.__elasticsearch__.delete_index!
    end
  end
end

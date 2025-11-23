# frozen_string_literal: true

class CreatorAnalytics::RichContentPageViews
  def initialize(user:, product:, dates: nil)
    @user = user
    @product = product
    @dates = dates

    filters = [{ term: { product_id: @product.id } }]

    if @dates
      filters << { range: { timestamp: { time_zone: @user.timezone_formatted_offset, gte: @dates.first.to_s, lte: @dates.last.to_s } } }
    end

    @query = {
      bool: {
        filter: filters
      }
    }
  end

  def by_rich_content
    sources = [
      { rich_content_external_id: { terms: { field: "rich_content_external_id" } } }
    ]
    paginate(sources:).each_with_object(Hash.new(0)) do |bucket, result|
      result[bucket["key"]["rich_content_external_id"]] = bucket["doc_count"]
    end
  end

  def by_rich_content_and_date
    sources = [
      { rich_content_external_id: { terms: { field: "rich_content_external_id" } } },
      { date: { date_histogram: { time_zone: @user.timezone_formatted_offset, field: "timestamp", calendar_interval: "day", format: "yyyy-MM-dd" } } }
    ]
    paginate(sources:).each_with_object({}) do |bucket, result|
      key = [
        bucket["key"]["rich_content_external_id"],
        bucket["key"]["date"]
      ]
      result[key] = bucket["doc_count"]
    end
  end

  def total_views_by_rich_content
    by_rich_content
  end

  private
    def paginate(sources:)
      after_key = nil
      body = build_body(sources)
      buckets = []
      loop do
        body[:aggs][:composite_agg][:composite][:after] = after_key if after_key
        response_agg = RichContentPageView.search(body).aggregations.composite_agg
        buckets += response_agg.buckets
        break if response_agg.buckets.size < ES_MAX_BUCKET_SIZE
        after_key = response_agg["after_key"]
      end
      buckets
    end

    def build_body(sources)
      {
        query: @query,
        size: 0,
        aggs: { composite_agg: { composite: { size: ES_MAX_BUCKET_SIZE, sources: } } }
      }
    end
end

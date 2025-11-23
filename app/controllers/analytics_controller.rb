# frozen_string_literal: true

class AnalyticsController < Sellers::BaseController
  before_action :set_time_range, only: %i[data_by_date data_by_state data_by_referral]

  after_action :set_dashboard_preference_to_sales, only: :index
  before_action :check_payment_details, only: :index

  layout "inertia", only: [:index]

  def index
    authorize :analytics

    @analytics_props = AnalyticsPresenter.new(seller: current_seller).page_props
    LargeSeller.create_if_warranted(current_seller)

    render inertia: "Analytics/Index",
           props: { analytics_props: @analytics_props }
  end

  def data_by_date
    authorize :analytics, :index?

    if Feature.active?(:use_creator_analytics_web_in_controller)
      data = creator_analytics_web.by_date
    else
      data = CreatorAnalytics::CachingProxy.new(current_seller).data_for_dates(@start_date, @end_date, by: :date)
    end
    render json: data
  end

  def data_by_state
    authorize :analytics, :index?

    if Feature.active?(:use_creator_analytics_web_in_controller)
      data = creator_analytics_web.by_state
    else
      data = CreatorAnalytics::CachingProxy.new(current_seller).data_for_dates(@start_date, @end_date, by: :state)
    end
    render json: data
  end

  def data_by_referral
    authorize :analytics, :index?

    if Feature.active?(:use_creator_analytics_web_in_controller)
      data = creator_analytics_web.by_referral
    else
      data = CreatorAnalytics::CachingProxy.new(current_seller).data_for_dates(@start_date, @end_date, by: :referral)
    end
    render json: data
  end

  def rich_content_page_views
    authorize :analytics, :index?

    product = current_seller.products.find_by_external_id(params[:product_id])
    return render json: { error: "Product not found" }, status: :not_found unless product

    begin
      start_date = params[:start_date] ? Date.parse(params[:start_date]) : 30.days.ago.to_date
      end_date = params[:end_date] ? Date.parse(params[:end_date]) : Date.current
    rescue ArgumentError
      return render json: { error: "Invalid date format" }, status: :bad_request
    end

    analytics = CreatorAnalytics::RichContentPageViews.new(
      user: current_seller,
      product: product,
      dates: (start_date..end_date).to_a
    )

    data = analytics.total_views_by_rich_content
    render json: data
  end

  protected
    def set_time_range
      begin
        end_time = DateTime.parse(strip_timestamp_location(params[:end_time]))
        start_date = Date.parse(strip_timestamp_location(params[:start_time]))
      rescue StandardError
        end_time = DateTime.current
        start_date = end_time.to_date.ago(29.days).to_date
      end
      @start_date = start_date
      @end_date = end_time.to_date
    end

    def creator_analytics_web
      CreatorAnalytics::Web.new(user: current_seller, dates: (@start_date .. @end_date).to_a)
    end

    def set_title
      @title = "Analytics"
    end
end

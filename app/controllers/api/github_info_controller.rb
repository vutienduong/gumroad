# frozen_string_literal: true

class Api::GithubInfoController < ApplicationController
  # GET /api/github_info?owner=antiwork&repo=gumroad&type=issue&number=123
  def show
    owner = params[:owner]
    repo = params[:repo]
    type = params[:type]
    number = params[:number]

    unless owner.present? && repo.present? && type.present? && number.present?
      render json: { error: "Missing required parameters" }, status: :bad_request
      return
    end

    data = case type
           when "issue"
             GithubApiService.fetch_issue(owner, repo, number)
           when "pull_request"
             GithubApiService.fetch_pull_request(owner, repo, number)
           else
             nil
           end

    if data
      render json: data
    else
      render json: { error: "Failed to fetch GitHub data" }, status: :not_found
    end
  end
end

# frozen_string_literal: true

class GithubApiService
  class << self
    def fetch_issue(owner, repo, issue_number)
      Rails.cache.fetch(
        "github_issue_#{owner}/#{repo}/#{issue_number}",
        expires_in: 1.hour,
        race_condition_ttl: 10.seconds
      ) do
        fetch_issue_from_api(owner, repo, issue_number)
      end
    end

    def fetch_pull_request(owner, repo, pr_number)
      Rails.cache.fetch(
        "github_pr_#{owner}/#{repo}/#{pr_number}",
        expires_in: 1.hour,
        race_condition_ttl: 10.seconds
      ) do
        fetch_pr_from_api(owner, repo, pr_number)
      end
    end

    private
      def fetch_issue_from_api(owner, repo, issue_number)
        response = HTTParty.get(
          "https://api.github.com/repos/#{owner}/#{repo}/issues/#{issue_number}",
          headers: {
            "X-GitHub-Api-Version" => "2022-11-28",
            "Accept" => "application/vnd.github+json"
          }
        )

        if response.success?
          parse_issue_response(response.parsed_response)
        else
          Rails.logger.error("GitHub API request failed: status=#{response.code}, message=#{response.message}, body=#{response.body}")
          nil
        end
      end

      def fetch_pr_from_api(owner, repo, pr_number)
        response = HTTParty.get(
          "https://api.github.com/repos/#{owner}/#{repo}/pulls/#{pr_number}",
          headers: {
            "X-GitHub-Api-Version" => "2022-11-28",
            "Accept" => "application/vnd.github+json"
          }
        )

        if response.success?
          parse_pr_response(response.parsed_response)
        else
          Rails.logger.error("GitHub API request failed: status=#{response.code}, message=#{response.message}, body=#{response.body}")
          nil
        end
      end

      def parse_issue_response(data)
        {
          number: data["number"],
          title: data["title"],
          state: data["state"],
          author: data["user"]&.dig("login"),
          created_at: data["created_at"],
          updated_at: data["updated_at"],
          body: data["body"]&.truncate(200),
          labels: data["labels"]&.map { |l| l["name"] },
          url: data["html_url"]
        }
      end

      def parse_pr_response(data)
        {
          number: data["number"],
          title: data["title"],
          state: data["state"],
          author: data["user"]&.dig("login"),
          created_at: data["created_at"],
          updated_at: data["updated_at"],
          body: data["body"]&.truncate(200),
          labels: data["labels"]&.map { |l| l["name"] },
          url: data["html_url"],
          merged: data["merged"],
          draft: data["draft"]
        }
      end
  end
end

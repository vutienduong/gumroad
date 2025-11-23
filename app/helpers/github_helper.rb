# frozen_string_literal: true

module GithubHelper
  # Detects GitHub URLs in text and converts them to references
  # Example: https://github.com/owner/repo/issues/123 -> #123
  # Example: https://github.com/owner/repo/pull/456 -> #456
  def convert_github_urls_to_references(text)
    return text if text.blank?

    text.gsub(github_url_regex) do |match|
      github_info = parse_github_url(match)
      if github_info
        "##{github_info[:number]}"
      else
        match
      end
    end
  end

  # Parses a GitHub URL and returns structured information
  # Returns: { owner:, repo:, type: (:issue or :pull_request), number: }
  def parse_github_url(url)
    return nil unless url.is_a?(String)

    match = url.match(github_url_regex)
    return nil unless match

    {
      owner: match[1],
      repo: match[2],
      type: match[3] == "pull" ? :pull_request : :issue,
      number: match[4].to_i,
      url: url
    }
  end

  # Extracts all GitHub references from text
  def extract_github_references(text)
    return [] if text.blank?

    references = []
    text.scan(github_url_regex) do
      github_info = parse_github_url(Regexp.last_match[0])
      references << github_info if github_info
    end
    references
  end

  private
    def github_url_regex
      %r{https?://github\.com/([^/]+)/([^/]+)/(issues|pull)/(\d+)}
    end
end

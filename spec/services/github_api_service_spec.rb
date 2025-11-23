# frozen_string_literal: true

require "rails_helper"

RSpec.describe GithubApiService do
  describe ".fetch_issue" do
    let(:owner) { "antiwork" }
    let(:repo) { "gumroad" }
    let(:issue_number) { 123 }

    let(:github_response) do
      {
        "number" => 123,
        "title" => "Test Issue",
        "state" => "open",
        "user" => { "login" => "testuser" },
        "created_at" => "2025-01-01T00:00:00Z",
        "updated_at" => "2025-01-02T00:00:00Z",
        "body" => "This is a test issue description that is quite long and should be truncated at some point to avoid overwhelming the user interface with too much text.",
        "labels" => [{ "name" => "bug" }, { "name" => "priority-high" }],
        "html_url" => "https://github.com/antiwork/gumroad/issues/123"
      }
    end

    before do
      allow(HTTParty).to receive(:get).and_return(
        double(
          success?: true,
          parsed_response: github_response
        )
      )
    end

    it "fetches issue data from GitHub API" do
      result = described_class.fetch_issue(owner, repo, issue_number)

      expect(HTTParty).to have_received(:get).with(
        "https://api.github.com/repos/#{owner}/#{repo}/issues/#{issue_number}",
        headers: {
          "X-GitHub-Api-Version" => "2022-11-28",
          "Accept" => "application/vnd.github+json"
        }
      )

      expect(result).to include(
        number: 123,
        title: "Test Issue",
        state: "open",
        author: "testuser",
        labels: ["bug", "priority-high"],
        url: "https://github.com/antiwork/gumroad/issues/123"
      )
    end

    it "truncates long issue bodies" do
      result = described_class.fetch_issue(owner, repo, issue_number)
      expect(result[:body].length).to be <= 200
    end

    it "caches the result" do
      described_class.fetch_issue(owner, repo, issue_number)
      described_class.fetch_issue(owner, repo, issue_number)

      expect(HTTParty).to have_received(:get).once
    end

    it "returns nil on API failure" do
      allow(HTTParty).to receive(:get).and_return(
        double(
          success?: false,
          code: 404,
          message: "Not Found",
          body: "Issue not found"
        )
      )

      result = described_class.fetch_issue(owner, repo, issue_number)
      expect(result).to be_nil
    end
  end

  describe ".fetch_pull_request" do
    let(:owner) { "antiwork" }
    let(:repo) { "gumroad" }
    let(:pr_number) { 456 }

    let(:github_response) do
      {
        "number" => 456,
        "title" => "Test PR",
        "state" => "open",
        "user" => { "login" => "contributor" },
        "created_at" => "2025-01-01T00:00:00Z",
        "updated_at" => "2025-01-02T00:00:00Z",
        "body" => "This is a test pull request",
        "labels" => [{ "name" => "enhancement" }],
        "html_url" => "https://github.com/antiwork/gumroad/pull/456",
        "merged" => false,
        "draft" => true
      }
    end

    before do
      allow(HTTParty).to receive(:get).and_return(
        double(
          success?: true,
          parsed_response: github_response
        )
      )
    end

    it "fetches pull request data from GitHub API" do
      result = described_class.fetch_pull_request(owner, repo, pr_number)

      expect(HTTParty).to have_received(:get).with(
        "https://api.github.com/repos/#{owner}/#{repo}/pulls/#{pr_number}",
        headers: {
          "X-GitHub-Api-Version" => "2022-11-28",
          "Accept" => "application/vnd.github+json"
        }
      )

      expect(result).to include(
        number: 456,
        title: "Test PR",
        state: "open",
        author: "contributor",
        merged: false,
        draft: true,
        labels: ["enhancement"],
        url: "https://github.com/antiwork/gumroad/pull/456"
      )
    end

    it "caches the result" do
      described_class.fetch_pull_request(owner, repo, pr_number)
      described_class.fetch_pull_request(owner, repo, pr_number)

      expect(HTTParty).to have_received(:get).once
    end
  end
end

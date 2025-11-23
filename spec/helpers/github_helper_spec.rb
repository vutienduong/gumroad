# frozen_string_literal: true

require "rails_helper"

RSpec.describe GithubHelper, type: :helper do
  describe "#parse_github_url" do
    it "parses GitHub issue URL correctly" do
      url = "https://github.com/antiwork/gumroad/issues/123"
      result = helper.parse_github_url(url)

      expect(result).to eq({
        owner: "antiwork",
        repo: "gumroad",
        type: :issue,
        number: 123,
        url: url
      })
    end

    it "parses GitHub pull request URL correctly" do
      url = "https://github.com/antiwork/gumroad/pull/456"
      result = helper.parse_github_url(url)

      expect(result).to eq({
        owner: "antiwork",
        repo: "gumroad",
        type: :pull_request,
        number: 456,
        url: url
      })
    end

    it "returns nil for non-GitHub URLs" do
      url = "https://example.com/some/path"
      result = helper.parse_github_url(url)

      expect(result).to be_nil
    end

    it "returns nil for invalid GitHub URLs" do
      url = "https://github.com/antiwork/gumroad"
      result = helper.parse_github_url(url)

      expect(result).to be_nil
    end
  end

  describe "#convert_github_urls_to_references" do
    it "converts GitHub issue URLs to references" do
      text = "See https://github.com/antiwork/gumroad/issues/123 for details"
      result = helper.convert_github_urls_to_references(text)

      expect(result).to eq("See #123 for details")
    end

    it "converts GitHub pull request URLs to references" do
      text = "Check https://github.com/antiwork/gumroad/pull/456"
      result = helper.convert_github_urls_to_references(text)

      expect(result).to eq("Check #456")
    end

    it "converts multiple GitHub URLs in text" do
      text = "See https://github.com/antiwork/gumroad/issues/123 and https://github.com/antiwork/gumroad/pull/456"
      result = helper.convert_github_urls_to_references(text)

      expect(result).to eq("See #123 and #456")
    end

    it "leaves non-GitHub URLs unchanged" do
      text = "Visit https://example.com for more info"
      result = helper.convert_github_urls_to_references(text)

      expect(result).to eq("Visit https://example.com for more info")
    end

    it "handles blank text" do
      expect(helper.convert_github_urls_to_references(nil)).to be_nil
      expect(helper.convert_github_urls_to_references("")).to eq("")
    end
  end

  describe "#extract_github_references" do
    it "extracts all GitHub references from text" do
      text = "See https://github.com/antiwork/gumroad/issues/123 and https://github.com/owner/repo/pull/456"
      result = helper.extract_github_references(text)

      expect(result).to eq([
        {
          owner: "antiwork",
          repo: "gumroad",
          type: :issue,
          number: 123,
          url: "https://github.com/antiwork/gumroad/issues/123"
        },
        {
          owner: "owner",
          repo: "repo",
          type: :pull_request,
          number: 456,
          url: "https://github.com/owner/repo/pull/456"
        }
      ])
    end

    it "returns empty array for text without GitHub URLs" do
      text = "No GitHub URLs here"
      result = helper.extract_github_references(text)

      expect(result).to eq([])
    end

    it "handles blank text" do
      expect(helper.extract_github_references(nil)).to eq([])
      expect(helper.extract_github_references("")).to eq([])
    end
  end
end

import React, { useState, useEffect } from "react";

type GitHubInfo = {
  number: number;
  title: string;
  state: string;
  author: string;
  created_at: string;
  updated_at: string;
  body: string;
  labels: string[];
  url: string;
  merged?: boolean;
  draft?: boolean;
};

type GitHubReference = {
  owner: string;
  repo: string;
  type: "issue" | "pull_request";
  number: number;
  url: string;
};

export const GitHubHoverCard = ({ reference }: { reference: GitHubReference }) => {
  const [info, setInfo] = useState<GitHubInfo | null>(null);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [isHovering, setIsHovering] = useState(false);

  useEffect(() => {
    let timeoutId: number | null = null;

    if (isHovering && !info && !error) {
      // Delay the API call slightly to avoid unnecessary requests when quickly moving the mouse
      timeoutId = window.setTimeout(() => {
        fetchGitHubInfo();
      }, 300);
    }

    return () => {
      if (timeoutId) {
        clearTimeout(timeoutId);
      }
    };
  }, [isHovering, info, error]);

  const fetchGitHubInfo = async () => {
    setIsLoading(true);
    try {
      const response = await fetch(
        `/api/github_info?owner=${encodeURIComponent(reference.owner)}&repo=${encodeURIComponent(
          reference.repo,
        )}&type=${reference.type}&number=${reference.number}`,
      );

      if (!response.ok) {
        throw new Error("Failed to fetch GitHub info");
      }

      const data = await response.json();
      setInfo(data);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Unknown error");
    } finally {
      setIsLoading(false);
    }
  };

  const getStateColor = () => {
    if (!info) return "";
    if (info.merged) return "text-purple-600";
    if (info.state === "open") return "text-green-600";
    if (info.state === "closed") return "text-red-600";
    return "text-gray-600";
  };

  const getStateIcon = () => {
    if (!info) return null;
    if (info.merged) return "✓";
    if (info.state === "open") return "○";
    if (info.state === "closed") return "●";
    return null;
  };

  return (
    <span
      className="relative inline-block"
      onMouseEnter={() => setIsHovering(true)}
      onMouseLeave={() => setIsHovering(false)}
    >
      <a
        href={reference.url}
        target="_blank"
        rel="noopener noreferrer"
        className="text-blue-600 hover:text-blue-800 underline"
      >
        #{reference.number}
      </a>

      {isHovering && (
        <div className="absolute z-50 bottom-full left-0 mb-2 w-80 rounded-lg border border-gray-300 bg-white p-4 shadow-lg">
          {isLoading && <div className="text-sm text-gray-500">Loading...</div>}

          {error && <div className="text-sm text-red-600">Failed to load GitHub info</div>}

          {info && (
            <div className="flex flex-col gap-2">
              <div className="flex items-start gap-2">
                <span className={`font-semibold ${getStateColor()}`}>{getStateIcon()}</span>
                <div className="flex-1">
                  <div className="font-semibold text-gray-900">{info.title}</div>
                  <div className="text-xs text-gray-500">
                    {reference.owner}/{reference.repo}#{info.number}
                  </div>
                </div>
              </div>

              {info.body && <div className="text-sm text-gray-700 line-clamp-3">{info.body}</div>}

              <div className="flex flex-wrap gap-1">
                {info.labels?.map((label) => (
                  <span
                    key={label}
                    className="inline-block rounded bg-gray-200 px-2 py-0.5 text-xs text-gray-700"
                  >
                    {label}
                  </span>
                ))}
              </div>

              <div className="text-xs text-gray-500">
                {reference.type === "pull_request" ? "Pull Request" : "Issue"} •{" "}
                {info.draft && "Draft • "}
                Opened by @{info.author}
              </div>
            </div>
          )}
        </div>
      )}
    </span>
  );
};

// Helper function to parse GitHub URLs from text
export const parseGitHubUrl = (url: string): GitHubReference | null => {
  const regex = /https?:\/\/github\.com\/([^/]+)\/([^/]+)\/(issues|pull)\/(\d+)/;
  const match = url.match(regex);

  if (!match) return null;

  return {
    owner: match[1],
    repo: match[2],
    type: match[3] === "pull" ? "pull_request" : "issue",
    number: parseInt(match[4], 10),
    url,
  };
};

// Component to render text with GitHub references converted to hover cards
export const TextWithGitHubReferences = ({ text }: { text: string }) => {
  if (!text) return null;

  const githubUrlRegex = /(https?:\/\/github\.com\/[^/]+\/[^/]+\/(issues|pull)\/\d+)/g;
  const parts = text.split(githubUrlRegex);

  return (
    <>
      {parts.map((part, index) => {
        const reference = parseGitHubUrl(part);
        if (reference) {
          return <GitHubHoverCard key={index} reference={reference} />;
        }
        return <span key={index}>{part}</span>;
      })}
    </>
  );
};

import * as React from "react";
import { request } from "$app/utils/request";
import { Icon } from "$app/components/Icons";
import { LoadingSpinner } from "$app/components/LoadingSpinner";

type PageViewData = Record<number, number>;

interface PageAnalyticsProps {
  productId: string;
  pages: Array<{ page_id: string; title: string | null; position: number }>;
}

export const PageAnalytics: React.FC<PageAnalyticsProps> = ({ productId, pages }) => {
  const [viewData, setViewData] = React.useState<PageViewData | null>(null);
  const [loading, setLoading] = React.useState(true);
  const [error, setError] = React.useState<string | null>(null);
  const [dateRange, setDateRange] = React.useState<"7d" | "30d" | "all">("30d");

  React.useEffect(() => {
    const fetchAnalytics = async () => {
      setLoading(true);
      setError(null);

      try {
        const startDate =
          dateRange === "7d"
            ? new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString().split("T")[0]
            : dateRange === "30d"
              ? new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().split("T")[0]
              : undefined;

        const url = startDate
          ? Routes.analytics_rich_content_page_views_path(productId, { start_date: startDate })
          : Routes.analytics_rich_content_page_views_path(productId);

        const response = await request({
          url,
          method: "GET",
          accept: "json",
        });

        if (!response.ok) {
          throw new Error("Failed to fetch analytics");
        }

        const data = (await response.json()) as Record<string, number>;
        setViewData(data as PageViewData);
      } catch (e) {
        setError(e instanceof Error ? e.message : "Failed to load analytics");
        // eslint-disable-next-line no-console
        console.error("Failed to fetch page analytics:", e);
      } finally {
        setLoading(false);
      }
    };

    void fetchAnalytics();
  }, [productId, dateRange]);

  if (loading) {
    return (
      <div className="flex items-center justify-center p-4">
        <LoadingSpinner />
      </div>
    );
  }

  if (error) {
    return (
      <div className="rounded border border-error bg-error-light p-4 text-error">
        <Icon name="exclamation-circle" className="mr-2 inline" />
        {error}
      </div>
    );
  }

  if (!viewData || Object.keys(viewData).length === 0) {
    return (
      <div className="rounded border border-border bg-background-secondary p-4 text-muted">
        <Icon name="chart-bar" className="mr-2 inline" />
        No page view data available yet. Views will appear here once customers start viewing your content pages.
      </div>
    );
  }

  // Map rich_content external IDs to pages and get view counts
  const pageViews = pages.map((page) => {
    const views = viewData[page.page_id] || 0;
    return {
      ...page,
      views,
    };
  });

  const maxViews = Math.max(...pageViews.map((p) => p.views), 1);

  return (
    <div className="rounded border border-border bg-background p-4">
      <div className="mb-4 flex items-center justify-between">
        <h3 className="text-lg font-semibold">Page Views Analytics</h3>
        <div className="flex gap-2">
          <button
            className={`rounded px-3 py-1 text-sm ${dateRange === "7d" ? "bg-accent text-white" : "bg-background-secondary"}`}
            onClick={() => setDateRange("7d")}
          >
            7 days
          </button>
          <button
            className={`rounded px-3 py-1 text-sm ${dateRange === "30d" ? "bg-accent text-white" : "bg-background-secondary"}`}
            onClick={() => setDateRange("30d")}
          >
            30 days
          </button>
          <button
            className={`rounded px-3 py-1 text-sm ${dateRange === "all" ? "bg-accent text-white" : "bg-background-secondary"}`}
            onClick={() => setDateRange("all")}
          >
            All time
          </button>
        </div>
      </div>

      <div className="space-y-3">
        {pageViews.map((page, index) => (
          <div key={page.page_id} className="flex items-center gap-3">
            <div className="w-32 truncate text-sm" title={page.title || "Untitled"}>
              {page.title || "Untitled"}
            </div>
            <div className="flex-1">
              <div className="relative h-8 overflow-hidden rounded bg-background-secondary">
                <div
                  className="absolute left-0 top-0 h-full bg-accent transition-all"
                  style={{ width: `${(page.views / maxViews) * 100}%` }}
                />
                <div className="absolute inset-0 flex items-center justify-end px-2 text-sm font-medium">
                  {page.views} {page.views === 1 ? "view" : "views"}
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

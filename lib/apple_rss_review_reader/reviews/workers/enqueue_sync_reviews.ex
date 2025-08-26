defmodule AppleRssReviewReader.Reviews.Workers.EnqueueSyncReviews do
  @moduledoc """
  A worker for enqueuing sync jobs for reviews.

  It's responsible for scheduling the synchronization of reviews from the Apple Store RSS feed.
  This worker runs every hour, as configured in the crontab on `config.exs`
  """

  use Oban.Worker, queue: :default, max_attempts: 3

  @impl Oban.Worker
  def perform(_job) do
    case get_app_ids() do
      [] ->
        {:error, :no_app_ids_configured}

      app_ids when is_list(app_ids) ->
        Enum.each(app_ids, &enqueue_sync_review/1)
    end
  end

  defp enqueue_sync_review(app_id) do
    AppleRssReviewReader.Reviews.Workers.SyncReviews.new(%{"app_id" => app_id})
    |> Oban.insert()
  end

  defp get_app_ids do
    Application.get_env(:apple_rss_review_reader, :app_ids, [])
  end
end

defmodule AppleRssReviewReader.Reviews.Workers.EnqueueSyncReviews do
  @moduledoc """
  A worker for enqueuing sync jobs for reviews.

  It's responsible for scheduling the synchronization of reviews from the Apple Store RSS feed.
  This worker runs every hour, as configured in the crontab on `config.exs`
  """

  use Oban.Worker, queue: :default, max_attempts: 3

  @app_ids ["595068606"]

  @impl Oban.Worker
  def perform(_job) do
    Enum.each(@app_ids, &enqueue_sync_review/1)
  end

  defp enqueue_sync_review(app_id) do
    AppleRssReviewReader.Reviews.Workers.SyncReviews.new(%{"app_id" => app_id})
    |> Oban.insert()
  end
end

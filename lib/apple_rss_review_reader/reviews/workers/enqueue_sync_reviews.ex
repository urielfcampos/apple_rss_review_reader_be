defmodule AppleRssReviewReader.Reviews.Workers.EnqueueSyncReviews do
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

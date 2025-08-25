defmodule AppleRssReviewReader.Reviews.Workers.SyncReviews do
  @moduledoc """
  Main module for syncing reviews from the Apple Store RSS feed

  It fetches the reviews from the Apple Store RSS feed and updates the local database.
  For now it overwrites any reviews in the database with the ones from the feed if they already exist.
  """

  use Oban.Worker, queue: :default, max_attempts: 3

  alias AppleRssReviewReader.AppleStore.Api

  @impl Oban.Worker
  def perform(%{args: %{"app_id" => app_id}}) do
    with {:ok, reviews} <- Api.get_reviews(app_id) do
      sync(reviews["feed"]["entry"], app_id)
    end
  end

  defp sync(reviews, app_id) do
    results =
      Enum.map(reviews, fn review ->
        AppleRssReviewReader.Reviews.create_review(%{
          title: review["title"]["label"],
          content: review["content"]["label"],
          rating: review["im:rating"]["label"],
          author: review["author"]["name"]["label"],
          review_link: review["author"]["uri"]["label"],
          review_id: review["id"]["label"],
          app_id: app_id,
          reviewed_at: convert_time(review["updated"]["label"])
        })
      end)

    # Return :ok for successful completion, or the first error encountered
    case Enum.find(results, fn result -> match?({:error, _}, result) end) do
      nil -> :ok
      error -> error
    end
  end

  defp convert_time(time_string) do
    case DateTime.from_iso8601(time_string) do
      {:ok, datetime, _offset} -> DateTime.shift_zone(datetime, "UTC") |> elem(1)
      {:error, _reason} -> nil
    end
  end
end

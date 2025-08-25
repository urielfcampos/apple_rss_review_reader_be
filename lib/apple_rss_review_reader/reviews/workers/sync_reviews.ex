defmodule AppleRssReviewReader.Reviews.Workers.SyncReviews do
  use Oban.Worker, queue: :default, max_attempts: 3

  alias AppleRssReviewReader.AppleStore.Api

  @impl Oban.Worker
  def perform(%{args: %{"app_id" => app_id}}) do
    with {:ok, reviews} <- Api.get_reviews(app_id) do
      sync(reviews["feed"]["entry"], app_id)
    end
  end

  defp sync(reviews, app_id) do
    Enum.map(reviews, fn review ->
      AppleRssReviewReader.Reviews.create_review(%{
        title: review["title"]["label"],
        content: review["content"]["label"],
        rating: review["im:rating"]["label"],
        author: review["author"]["name"]["label"],
        review_link: review["author"]["uri"]["label"],
        review_id: review["id"]["label"],
        app_id: app_id,
        reviewed_at: convert_time(review["updated"]["label"]) |> dbg()
      })
    end)
  end

  defp convert_time(time_string) do
    case DateTime.from_iso8601(time_string) do
      {:ok, datetime, _offset} -> DateTime.shift_zone(datetime, "UTC") |> elem(1)
      {:error, _reason} -> nil
    end
  end
end

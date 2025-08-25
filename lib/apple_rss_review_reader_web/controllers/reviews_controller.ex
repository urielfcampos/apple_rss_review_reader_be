defmodule AppleRssReviewReaderWeb.ReviewsController do
  @moduledoc """
  A controller for listing reviews.

  It handles the HTTP requests related to reviews, such as fetching and displaying a list of reviews.

  The allowed fields for filtering and sorting reviews are defined in the `allowed_fields/0` function.
  """
  use AppleRssReviewReaderWeb, :controller

  def index(conn, params) do
    reviews =
      params
      |> AppleRssReviewReaderWeb.CastParams.cast(allowed_fields())
      |> AppleRssReviewReader.Reviews.get_reviews()
      |> AppleRssReviewReader.Repo.all()

    render(conn, :index, reviews: reviews)
  end

  defp allowed_fields do
    %{
      app_id: :string,
      author: :string,
      min_rating: :integer,
      max_rating: :integer,
      reviewed_after: :utc_datetime,
      reviewed_before: :utc_datetime
    }
  end
end

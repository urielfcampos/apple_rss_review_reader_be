defmodule AppleRssReviewReaderWeb.ReviewsJSON do
  @moduledoc """
  A View module for rendering review-related JSON responses.
  """

  def index(%{reviews: reviews}) do
    %{data: render_many(reviews, "review.json")}
  end

  defp render_many(reviews, template) do
    Enum.map(reviews, &render_one(template, &1))
  end

  defp render_one("review.json", review) do
    %{
      id: review.id,
      title: review.title,
      content: review.content,
      rating: review.rating,
      author: review.author,
      app_id: review.app_id,
      review_link: review.review_link,
      reviewed_at: review.reviewed_at |> DateTime.to_iso8601()
    }
  end
end

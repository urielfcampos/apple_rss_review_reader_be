defmodule AppleRssReviewReader.AppleStore.Api do
  def get_reviews(app_id) do
    client().get_reviews(app_id)
  end

  defp client do
    Application.get_env(
      :apple_rss_review_reader,
      :apple_store_api_client,
      AppleRssReviewReader.AppleStore.Client
    )
  end
end

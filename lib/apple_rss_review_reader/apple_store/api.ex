defmodule AppleRssReviewReader.AppleStore.Api do
  @base_url "https://itunes.apple.com/us/rss/customerreviews"
  def get_reviews(app_id) do
    req = Req.new(base_url: @base_url)
    url = "/id=#{app_id}/sortBy=mostRecent/page=1/json"

    Req.get!(req, url: url)
    |> handle_response()
  end

  defp handle_response(%Req.Response{status: 200, body: body}) do
    {:ok, :json.decode(body)}
  end

  defp handle_response(%Req.Response{status: status}) do
    {:error, "Failed to fetch reviews: #{status}"}
  end
end

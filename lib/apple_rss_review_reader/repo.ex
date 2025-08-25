defmodule AppleRssReviewReader.Repo do
  use Ecto.Repo,
    otp_app: :apple_rss_review_reader,
    adapter: Ecto.Adapters.Postgres
end

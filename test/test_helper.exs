Mox.defmock(AppleRssReviewReader.AppleStore.MockClient,
  for: AppleRssReviewReader.AppleStore.Behaviour
)

Application.put_env(
  :apple_rss_review_reader,
  :apple_store_api_client,
  AppleRssReviewReader.AppleStore.MockClient
)

ExUnit.start()
Ecto.Adapters.SQL.Sandbox.mode(AppleRssReviewReader.Repo, :manual)

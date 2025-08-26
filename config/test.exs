import Config
config :apple_rss_review_reader, Oban, testing: :manual

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :apple_rss_review_reader, AppleRssReviewReader.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "apple_rss_review_reader_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :apple_rss_review_reader, AppleRssReviewReaderWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "4cQFis0W1+wsjemjNbDmFrUbbYJfUUoa/UsFACGuXz9LELkuYtMO61H+SJlmwAbL",
  server: false

# In test we don't send emails
config :apple_rss_review_reader, AppleRssReviewReader.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

config :apple_rss_review_reader, :app_ids, ["595068606"]

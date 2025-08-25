defmodule AppleRssReviewReader.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      AppleRssReviewReaderWeb.Telemetry,
      AppleRssReviewReader.Repo,
      {DNSCluster,
       query: Application.get_env(:apple_rss_review_reader, :dns_cluster_query) || :ignore},
      {Oban, Application.fetch_env!(:apple_rss_review_reader, Oban)},
      {Phoenix.PubSub, name: AppleRssReviewReader.PubSub},
      # Start a worker by calling: AppleRssReviewReader.Worker.start_link(arg)
      # {AppleRssReviewReader.Worker, arg},
      # Start to serve requests, typically the last entry
      AppleRssReviewReaderWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AppleRssReviewReader.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    AppleRssReviewReaderWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end

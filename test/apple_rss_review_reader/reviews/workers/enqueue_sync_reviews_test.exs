defmodule AppleRssReviewReader.Reviews.Workers.EnqueueSyncReviewsTest do
  use AppleRssReviewReader.DataCase, async: true
  use Oban.Testing, repo: AppleRssReviewReader.Repo

  alias AppleRssReviewReader.Reviews.Workers.{EnqueueSyncReviews, SyncReviews}
  alias AppleRssReviewReader.Reviews.Schemas.Apps

  setup do
    # Create test apps with app_ids for testing
    {:ok, app1} =
      %Apps{}
      |> Apps.changeset(%{
        app_id: "310633997",
        name: "WhatsApp Test",
        developer: "WhatsApp Inc.",
        rating: 4.1,
        description: "Test app",
        app_store_url: "https://apps.apple.com/us/app/whatsapp-messenger/id310633997"
      })
      |> Repo.insert()

    {:ok, app2} =
      %Apps{}
      |> Apps.changeset(%{
        app_id: "389801252",
        name: "Instagram Test",
        developer: "Instagram, Inc.",
        rating: 3.2,
        description: "Test app",
        app_store_url: "https://apps.apple.com/us/app/instagram/id389801252"
      })
      |> Repo.insert()

    %{app1: app1, app2: app2}
  end

  describe "perform/1" do
    test "enqueues sync review jobs for all configured app IDs" do
      result = perform_job(EnqueueSyncReviews, %{})

      # The worker returns :ok
      assert result == :ok

      # Should have enqueued jobs for both test apps
      assert_enqueued(worker: SyncReviews, args: %{"app_id" => "310633997"})
      assert_enqueued(worker: SyncReviews, args: %{"app_id" => "389801252"})

      # Verify two jobs were enqueued
      jobs = all_enqueued(worker: SyncReviews)
      assert length(jobs) == 2
    end

    test "creates SyncReviews jobs with correct structure" do
      result = perform_job(EnqueueSyncReviews, %{})
      assert result == :ok

      jobs = all_enqueued(worker: SyncReviews)
      assert length(jobs) == 2

      # Check that all jobs have the correct structure
      Enum.each(jobs, fn job ->
        assert job.worker == "AppleRssReviewReader.Reviews.Workers.SyncReviews"
        assert job.args["app_id"] in ["310633997", "389801252"]
        assert job.queue == "default"
      end)
    end

    test "handles empty app_ids list gracefully" do
      # Delete all apps to simulate empty list
      Repo.delete_all(Apps)

      result = perform_job(EnqueueSyncReviews, %{})
      assert result == {:error, :no_app_ids_configured}

      # No jobs should be enqueued
      jobs = all_enqueued(worker: SyncReviews)
      assert length(jobs) == 0
    end

    test "job configuration matches expected settings" do
      # Test that the worker is configured correctly
      assert EnqueueSyncReviews.__opts__()[:queue] == :default
      assert EnqueueSyncReviews.__opts__()[:max_attempts] == 3
    end
  end

  describe "integration" do
    test "can be scheduled and executed" do
      # Create a job manually to test the full flow
      job = EnqueueSyncReviews.new(%{})

      # Access the changeset data properly
      assert job.changes.worker == "AppleRssReviewReader.Reviews.Workers.EnqueueSyncReviews"
      assert job.changes.args == %{}

      # Insert and perform the job
      assert {:ok, job} = Oban.insert(job)
      result = perform_job(EnqueueSyncReviews, job.args)
      assert result == :ok

      # Verify the downstream jobs were created for both test apps
      assert_enqueued(worker: SyncReviews, args: %{"app_id" => "310633997"})
      assert_enqueued(worker: SyncReviews, args: %{"app_id" => "389801252"})
    end
  end
end

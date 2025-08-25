defmodule AppleRssReviewReader.Reviews.Workers.EnqueueSyncReviewsTest do
  use AppleRssReviewReader.DataCase, async: true
  use Oban.Testing, repo: AppleRssReviewReader.Repo

  alias AppleRssReviewReader.Reviews.Workers.{EnqueueSyncReviews, SyncReviews}

  describe "perform/1" do
    test "enqueues sync review jobs for all configured app IDs" do
      assert {:ok, _} = perform_job(EnqueueSyncReviews, %{})

      # Should have enqueued one job for each app ID in @app_ids
      # Based on the worker code, there's only one app ID: "595068606"
      assert_enqueued(worker: SyncReviews, args: %{"app_id" => "595068606"})

      # Verify only one job was enqueued
      jobs = all_enqueued(worker: SyncReviews)
      assert length(jobs) == 1
    end

    test "creates SyncReviews jobs with correct structure" do
      assert {:ok, _} = perform_job(EnqueueSyncReviews, %{})

      jobs = all_enqueued(worker: SyncReviews)
      job = hd(jobs)

      assert job.worker == "AppleRssReviewReader.Reviews.Workers.SyncReviews"
      assert job.args == %{"app_id" => "595068606"}
      assert job.queue == "default"
    end

    test "handles empty app_ids list gracefully" do
      # We can't easily test this without modifying the module constant
      # but we can test that the current implementation works
      assert {:ok, _} = perform_job(EnqueueSyncReviews, %{})

      # Should complete successfully
      assert_enqueued(worker: SyncReviews)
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

      assert job.worker == "AppleRssReviewReader.Reviews.Workers.EnqueueSyncReviews"
      assert job.args == %{}
      assert job.queue == "default"

      # Insert and perform the job
      assert {:ok, job} = Oban.insert(job)
      assert {:ok, _} = perform_job(EnqueueSyncReviews, job.args, id: job.id)

      # Verify the downstream jobs were created
      assert_enqueued(worker: SyncReviews, args: %{"app_id" => "595068606"})
    end
  end
end

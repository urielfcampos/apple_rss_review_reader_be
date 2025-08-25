defmodule AppleRssReviewReader.Reviews.Workers.SyncReviewsTest do
  use AppleRssReviewReader.DataCase, async: true
  use Oban.Testing, repo: AppleRssReviewReader.Repo

  import Mox

  alias AppleRssReviewReader.Reviews.Workers.SyncReviews
  alias AppleRssReviewReader.Reviews.Schemas.Reviews
  alias AppleRssReviewReader.AppleStore.MockClient

  setup :verify_on_exit!

  setup do
    app_id = "123456789"

    mock_api_response = %{
      "feed" => %{
        "entry" => [
          %{
            "title" => %{"label" => "Great app!"},
            "content" => %{"label" => "This app is amazing and works perfectly."},
            "im:rating" => %{"label" => "5"},
            "author" => %{
              "name" => %{"label" => "John Doe"},
              "uri" => %{"label" => "https://example.com/review/123"}
            },
            "id" => %{"label" => "review_123"},
            "updated" => %{"label" => "2024-01-01T12:00:00Z"}
          },
          %{
            "title" => %{"label" => "Good app"},
            "content" => %{"label" => "Pretty decent application."},
            "im:rating" => %{"label" => "4"},
            "author" => %{
              "name" => %{"label" => "Jane Smith"},
              "uri" => %{"label" => "https://example.com/review/456"}
            },
            "id" => %{"label" => "review_456"},
            "updated" => %{"label" => "2024-01-02T12:00:00Z"}
          }
        ]
      }
    }

    {:ok, app_id: app_id, mock_api_response: mock_api_response}
  end

  describe "perform/1" do
    test "successfully syncs reviews from Apple Store API", %{
      app_id: app_id,
      mock_api_response: mock_api_response
    } do
      MockClient
      |> expect(:get_reviews, fn ^app_id -> {:ok, mock_api_response} end)

      result = perform_job(SyncReviews, %{"app_id" => app_id})

      # Worker should return :ok on successful completion
      assert result == :ok

      # Verify reviews were created in the database
      reviews = Repo.all(Reviews)
      assert length(reviews) == 2

      # Check first review
      review1 = Enum.find(reviews, &(&1.review_id == "review_123"))
      assert review1.title == "Great app!"
      assert review1.content == "This app is amazing and works perfectly."
      assert review1.rating == 5
      assert review1.author == "John Doe"
      assert review1.review_link == "https://example.com/review/123"
      assert review1.app_id == app_id
      assert review1.reviewed_at == ~U[2024-01-01 12:00:00Z]

      # Check second review
      review2 = Enum.find(reviews, &(&1.review_id == "review_456"))
      assert review2.title == "Good app"
      assert review2.content == "Pretty decent application."
      assert review2.rating == 4
      assert review2.author == "Jane Smith"
      assert review2.review_link == "https://example.com/review/456"
      assert review2.app_id == app_id
      assert review2.reviewed_at == ~U[2024-01-02 12:00:00Z]
    end

    test "handles API error gracefully", %{app_id: app_id} do
      error_message = "Network error"

      MockClient
      |> expect(:get_reviews, fn ^app_id -> {:error, error_message} end)

      # Job should fail with the API error
      assert {:error, ^error_message} = perform_job(SyncReviews, %{"app_id" => app_id})

      # No reviews should be created
      reviews = Repo.all(Reviews)
      assert length(reviews) == 0
    end

    test "replaces existing reviews with same review_id and app_id", %{
      app_id: app_id,
      mock_api_response: mock_api_response
    } do
      # First, create a review manually
      {:ok, _existing_review} =
        create_review(%{
          title: "Old title",
          content: "Old content",
          rating: 3,
          author: "Old Author",
          review_link: "https://old.example.com/review/123",
          app_id: app_id,
          review_id: "review_123",
          reviewed_at: ~U[2023-12-01 12:00:00Z]
        })

      # Mock API response with updated review
      MockClient
      |> expect(:get_reviews, fn ^app_id -> {:ok, mock_api_response} end)

      result = perform_job(SyncReviews, %{"app_id" => app_id})

      # Verify job completed successfully
      assert result == :ok

      # Should still have 2 reviews (1 updated + 1 new)
      reviews = Repo.all(Reviews)
      assert length(reviews) == 2

      # The existing review should be replaced with updated data
      updated_review = Enum.find(reviews, &(&1.review_id == "review_123"))
      assert updated_review != nil
      assert updated_review.title == "Great app!"
      assert updated_review.content == "This app is amazing and works perfectly."
      assert updated_review.rating == 5
      assert updated_review.author == "John Doe"
      assert updated_review.reviewed_at == ~U[2024-01-01 12:00:00Z]
    end

    test "handles invalid datetime format gracefully", %{app_id: app_id} do
      invalid_response = %{
        "feed" => %{
          "entry" => [
            %{
              "title" => %{"label" => "Test Review"},
              "content" => %{"label" => "Test content"},
              "im:rating" => %{"label" => "5"},
              "author" => %{
                "name" => %{"label" => "Test User"},
                "uri" => %{"label" => "https://example.com/review/test"}
              },
              "id" => %{"label" => "review_test"},
              "updated" => %{"label" => "invalid-date-format"}
            }
          ]
        }
      }

      MockClient
      |> expect(:get_reviews, fn ^app_id -> {:ok, invalid_response} end)

      result = perform_job(SyncReviews, %{"app_id" => app_id})

      # Should return an error for the invalid review due to missing reviewed_at
      assert {:error, _changeset} = result
    end

    test "processes empty reviews list", %{app_id: app_id} do
      empty_response = %{
        "feed" => %{
          "entry" => []
        }
      }

      MockClient
      |> expect(:get_reviews, fn ^app_id -> {:ok, empty_response} end)

      result = perform_job(SyncReviews, %{"app_id" => app_id})

      # Should return :ok for empty reviews list
      assert result == :ok
    end

    test "job configuration matches expected settings" do
      # Test that the worker is configured correctly
      assert SyncReviews.__opts__()[:queue] == :default
      assert SyncReviews.__opts__()[:max_attempts] == 3
    end
  end

  describe "convert_time/1" do
    test "converts valid ISO8601 datetime to UTC", %{app_id: app_id} do
      # We can't directly test the private function, but we can test it through the job
      response_with_timezone = %{
        "feed" => %{
          "entry" => [
            %{
              "title" => %{"label" => "Test Review"},
              "content" => %{"label" => "Test content"},
              "im:rating" => %{"label" => "5"},
              "author" => %{
                "name" => %{"label" => "Test User"},
                "uri" => %{"label" => "https://example.com/review/test"}
              },
              "id" => %{"label" => "review_test"},
              "updated" => %{"label" => "2024-01-01T15:30:00-05:00"}
            }
          ]
        }
      }

      MockClient
      |> expect(:get_reviews, fn ^app_id -> {:ok, response_with_timezone} end)

      result = perform_job(SyncReviews, %{"app_id" => app_id})

      # Verify job completed successfully
      assert result == :ok

      reviews = Repo.all(Reviews)
      review = hd(reviews)

      # Should be converted to UTC (15:30 - 5 hours = 20:30 UTC)
      assert review.reviewed_at == ~U[2024-01-01 20:30:00Z]
    end
  end

  describe "integration" do
    test "can be scheduled and executed", %{app_id: app_id, mock_api_response: mock_api_response} do
      # Create a job manually to test the full flow
      job = SyncReviews.new(%{"app_id" => app_id})

      # Access the changeset data properly
      assert job.changes.worker == "AppleRssReviewReader.Reviews.Workers.SyncReviews"
      assert job.changes.args == %{"app_id" => app_id}

      # Mock the API call
      MockClient
      |> expect(:get_reviews, fn ^app_id -> {:ok, mock_api_response} end)

      # Insert and perform the job
      assert {:ok, job} = Oban.insert(job)
      result = perform_job(SyncReviews, job.args)

      # Verify job completed successfully and reviews were synced
      assert result == :ok
    end
  end

  defp create_review(attrs) do
    %Reviews{}
    |> Reviews.changeset(attrs)
    |> Repo.insert()
  end
end

defmodule AppleRssReviewReader.ReviewsTest do
  use AppleRssReviewReader.DataCase

  alias AppleRssReviewReader.Reviews
  alias AppleRssReviewReader.Reviews.Schemas.Reviews, as: ReviewSchema

  @valid_attrs %{
    title: "Great app!",
    content: "This app is amazing and works perfectly.",
    rating: 5,
    author: "John Doe",
    review_link: "https://example.com/review/123",
    app_id: "123456789",
    review_id: "review_123",
    reviewed_at: ~U[2024-01-01 12:00:00Z]
  }

  @invalid_attrs %{
    title: nil,
    content: nil,
    rating: nil,
    author: nil,
    review_link: nil,
    app_id: nil,
    review_id: nil,
    reviewed_at: nil
  }

  describe "get_reviews/1" do
    test "returns all reviews when no filters" do
      {:ok, review1} = Reviews.create_review(@valid_attrs)
      {:ok, review2} = Reviews.create_review(%{@valid_attrs | review_id: "review_456"})

      query = Reviews.get_reviews(%{})
      reviews = Repo.all(query)

      assert length(reviews) == 2
      review_ids = Enum.map(reviews, & &1.review_id)
      assert review1.review_id in review_ids
      assert review2.review_id in review_ids
    end

    test "filters by app_id" do
      {:ok, review1} = Reviews.create_review(@valid_attrs)

      {:ok, _review2} =
        Reviews.create_review(%{@valid_attrs | app_id: "987654321", review_id: "review_456"})

      query = Reviews.get_reviews(%{app_id: "123456789"})
      reviews = Repo.all(query)

      assert length(reviews) == 1
      assert hd(reviews).review_id == review1.review_id
    end

    test "filters by author" do
      {:ok, _review1} = Reviews.create_review(@valid_attrs)

      {:ok, _review2} =
        Reviews.create_review(%{@valid_attrs | author: "Jane Smith", review_id: "review_456"})

      query = Reviews.get_reviews(%{author: "John Doe"})
      reviews = Repo.all(query)

      assert length(reviews) == 1
      assert hd(reviews).author == "John Doe"
    end

    test "filters by min_rating" do
      {:ok, _review1} = Reviews.create_review(@valid_attrs)

      {:ok, _review2} =
        Reviews.create_review(%{@valid_attrs | rating: 3, review_id: "review_456"})

      query = Reviews.get_reviews(%{min_rating: 4})
      reviews = Repo.all(query)

      assert length(reviews) == 1
      assert hd(reviews).rating == 5
    end

    test "filters by max_rating" do
      {:ok, _review1} = Reviews.create_review(@valid_attrs)

      {:ok, _review2} =
        Reviews.create_review(%{@valid_attrs | rating: 2, review_id: "review_456"})

      query = Reviews.get_reviews(%{max_rating: 3})
      reviews = Repo.all(query)

      assert length(reviews) == 1
      assert hd(reviews).rating == 2
    end

    test "filters by reviewed_after" do
      {:ok, review1} = Reviews.create_review(@valid_attrs)

      {:ok, _review2} =
        Reviews.create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2023-01-01 12:00:00Z],
            review_id: "review_456"
        })

      query = Reviews.get_reviews(%{reviewed_after: ~U[2023-12-01 00:00:00Z]})
      reviews = Repo.all(query)

      assert length(reviews) == 1
      assert hd(reviews).review_id == review1.review_id
    end

    test "filters by reviewed_before" do
      {:ok, review1} = Reviews.create_review(@valid_attrs)

      {:ok, _review2} =
        Reviews.create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2025-01-01 12:00:00Z],
            review_id: "review_456"
        })

      query = Reviews.get_reviews(%{reviewed_before: ~U[2024-12-01 00:00:00Z]})
      reviews = Repo.all(query)

      assert length(reviews) == 1
      assert hd(reviews).review_id == review1.review_id
    end

    test "combines multiple filters" do
      {:ok, review1} = Reviews.create_review(@valid_attrs)

      {:ok, _review2} =
        Reviews.create_review(%{
          @valid_attrs
          | app_id: "987654321",
            rating: 3,
            review_id: "review_456"
        })

      {:ok, _review3} =
        Reviews.create_review(%{@valid_attrs | rating: 3, review_id: "review_789"})

      query = Reviews.get_reviews(%{app_id: "123456789", min_rating: 4})
      reviews = Repo.all(query)

      assert length(reviews) == 1
      assert hd(reviews).review_id == review1.review_id
    end

    test "ignores unknown filters" do
      {:ok, _review1} = Reviews.create_review(@valid_attrs)
      {:ok, _review2} = Reviews.create_review(%{@valid_attrs | review_id: "review_456"})

      query = Reviews.get_reviews(%{unknown_field: "value"})
      reviews = Repo.all(query)

      assert length(reviews) == 2
    end

    test "sorts reviews by reviewed_at desc by default" do
      {:ok, _review1} =
        Reviews.create_review(%{@valid_attrs | reviewed_at: ~U[2024-01-01 12:00:00Z]})

      {:ok, _review2} =
        Reviews.create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2024-01-02 12:00:00Z],
            review_id: "review_456"
        })

      {:ok, _review3} =
        Reviews.create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2024-01-03 12:00:00Z],
            review_id: "review_789"
        })

      query = Reviews.get_reviews(%{})
      reviews = Repo.all(query)

      assert length(reviews) == 3
      # Should be sorted by reviewed_at desc (newest first)
      assert Enum.at(reviews, 0).reviewed_at == ~U[2024-01-03 12:00:00Z]
      assert Enum.at(reviews, 1).reviewed_at == ~U[2024-01-02 12:00:00Z]
      assert Enum.at(reviews, 2).reviewed_at == ~U[2024-01-01 12:00:00Z]
    end
  end

  describe "create_review/1" do
    test "creates review with valid attrs" do
      assert {:ok, review} = Reviews.create_review(@valid_attrs)
      assert review.title == @valid_attrs.title
      assert review.content == @valid_attrs.content
      assert review.rating == @valid_attrs.rating
      assert review.author == @valid_attrs.author
      assert review.review_link == @valid_attrs.review_link
      assert review.app_id == @valid_attrs.app_id
      assert review.review_id == @valid_attrs.review_id
      assert review.reviewed_at == @valid_attrs.reviewed_at
    end

    test "returns error changeset with invalid attrs" do
      assert {:error, changeset} = Reviews.create_review(@invalid_attrs)
      assert changeset.errors[:title]
      assert changeset.errors[:content]
      assert changeset.errors[:rating]
      assert changeset.errors[:author]
      assert changeset.errors[:review_link]
      assert changeset.errors[:app_id]
      assert changeset.errors[:reviewed_at]
    end

    test "replaces existing review on conflict" do
      # Create initial review
      assert {:ok, original_review} = Reviews.create_review(@valid_attrs)
      assert original_review.title == "Great app!"

      # Create another review with same review_id and app_id but different title
      updated_attrs = %{@valid_attrs | title: "Updated review!"}
      assert {:ok, updated_review} = Reviews.create_review(updated_attrs)

      assert updated_review.title == "Updated review!"
      assert updated_review.review_id == original_review.review_id
      assert updated_review.app_id == original_review.app_id

      # Should have only one review in database
      query = Reviews.get_reviews(%{})
      reviews = Repo.all(query)
      assert length(reviews) == 1
      assert hd(reviews).title == "Updated review!"
    end

    test "allows different review_ids for same app_id" do
      assert {:ok, _review1} = Reviews.create_review(@valid_attrs)
      assert {:ok, _review2} = Reviews.create_review(%{@valid_attrs | review_id: "review_456"})

      query = Reviews.get_reviews(%{app_id: @valid_attrs.app_id})
      reviews = Repo.all(query)
      assert length(reviews) == 2
    end

    test "allows same review_id for different app_ids" do
      assert {:ok, _review1} = Reviews.create_review(@valid_attrs)
      assert {:ok, _review2} = Reviews.create_review(%{@valid_attrs | app_id: "987654321"})

      all_reviews = Repo.all(ReviewSchema)
      assert length(all_reviews) == 2
    end
  end

  describe "update_review/2" do
    test "updates review with valid attrs" do
      {:ok, review} = Reviews.create_review(@valid_attrs)
      update_attrs = %{title: "Updated title", rating: 4}

      assert {:ok, updated_review} = Reviews.update_review(review, update_attrs)
      assert updated_review.title == "Updated title"
      assert updated_review.rating == 4
      # Other fields should remain unchanged
      assert updated_review.content == @valid_attrs.content
      assert updated_review.author == @valid_attrs.author
    end

    test "returns error changeset with invalid attrs" do
      {:ok, review} = Reviews.create_review(@valid_attrs)
      invalid_update = %{title: nil, rating: nil}

      assert {:error, changeset} = Reviews.update_review(review, invalid_update)
      assert changeset.errors[:title]
      assert changeset.errors[:rating]
    end
  end

  describe "delete_review/1" do
    test "deletes the review" do
      {:ok, review} = Reviews.create_review(@valid_attrs)
      assert {:ok, deleted_review} = Reviews.delete_review(review)
      assert deleted_review.id == review.id

      # Should not exist in database anymore
      assert Repo.get(ReviewSchema, review.id) == nil
    end
  end
end

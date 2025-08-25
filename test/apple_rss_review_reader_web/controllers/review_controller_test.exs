defmodule AppleRssReviewReaderWeb.ReviewsControllerTest do
  use AppleRssReviewReaderWeb.ConnCase

  alias AppleRssReviewReader.Reviews.Schemas.Reviews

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

  setup do
    :ok
  end

  describe "index" do
    test "returns empty list when no reviews exist", %{conn: conn} do
      conn = get(conn, ~p"/api/reviews")
      assert json_response(conn, 200) == %{"data" => []}
    end

    test "returns all reviews when no filters are provided", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)

      {:ok, _review2} =
        create_review(%{@valid_attrs | review_id: "review_456", title: "Another review"})

      conn = get(conn, ~p"/api/reviews")
      response = json_response(conn, 200)

      assert length(response["data"]) == 2
      assert Enum.any?(response["data"], &(&1["title"] == "Great app!"))
      assert Enum.any?(response["data"], &(&1["title"] == "Another review"))
    end

    test "filters reviews by app_id", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)

      {:ok, _review2} =
        create_review(%{@valid_attrs | app_id: "987654321", review_id: "review_456"})

      conn = get(conn, ~p"/api/reviews?app_id=123456789")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["app_id"] == "123456789"
    end

    test "filters reviews by author", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)

      {:ok, _review2} =
        create_review(%{@valid_attrs | author: "Jane Smith", review_id: "review_456"})

      conn = get(conn, ~p"/api/reviews?author=John Doe")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["author"] == "John Doe"
    end

    test "filters reviews by min_rating", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)
      {:ok, _review2} = create_review(%{@valid_attrs | rating: 3, review_id: "review_456"})

      conn = get(conn, ~p"/api/reviews?min_rating=4")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["rating"] == 5
    end

    test "filters reviews by max_rating", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)
      {:ok, _review2} = create_review(%{@valid_attrs | rating: 2, review_id: "review_456"})

      conn = get(conn, ~p"/api/reviews?max_rating=3")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["rating"] == 2
    end

    test "filters reviews by reviewed_after", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)

      {:ok, _review2} =
        create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2023-01-01 12:00:00Z],
            review_id: "review_456"
        })

      conn = get(conn, ~p"/api/reviews?reviewed_after=2023-12-01T00:00:00Z")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["reviewed_at"] == "2024-01-01T12:00:00Z"
    end

    test "filters reviews by reviewed_before", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)

      {:ok, _review2} =
        create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2025-01-01 12:00:00Z],
            review_id: "review_456"
        })

      conn = get(conn, ~p"/api/reviews?reviewed_before=2024-12-01T00:00:00Z")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["reviewed_at"] == "2024-01-01T12:00:00Z"
    end

    test "combines multiple filters", %{conn: conn} do
      {:ok, _review1} = create_review(@valid_attrs)

      {:ok, _review2} =
        create_review(%{@valid_attrs | app_id: "987654321", rating: 3, review_id: "review_456"})

      {:ok, _review3} = create_review(%{@valid_attrs | rating: 3, review_id: "review_789"})

      conn = get(conn, ~p"/api/reviews?app_id=123456789&min_rating=4")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      assert hd(response["data"])["app_id"] == "123456789"
      assert hd(response["data"])["rating"] == 5
    end

    test "returns reviews sorted by reviewed_at desc", %{conn: conn} do
      {:ok, _review1} = create_review(%{@valid_attrs | reviewed_at: ~U[2024-01-01 12:00:00Z]})

      {:ok, _review2} =
        create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2024-01-02 12:00:00Z],
            review_id: "review_456"
        })

      {:ok, _review3} =
        create_review(%{
          @valid_attrs
          | reviewed_at: ~U[2024-01-03 12:00:00Z],
            review_id: "review_789"
        })

      conn = get(conn, ~p"/api/reviews")
      response = json_response(conn, 200)

      assert length(response["data"]) == 3
      # Should be sorted by reviewed_at desc (newest first)
      assert Enum.at(response["data"], 0)["reviewed_at"] == "2024-01-03T12:00:00Z"
      assert Enum.at(response["data"], 1)["reviewed_at"] == "2024-01-02T12:00:00Z"
      assert Enum.at(response["data"], 2)["reviewed_at"] == "2024-01-01T12:00:00Z"
    end

    test "ignores unknown filter parameters", %{conn: conn} do
      {:ok, _review} = create_review(@valid_attrs)

      conn = get(conn, ~p"/api/reviews?unknown_param=value")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
    end

    test "handles invalid parameter types gracefully", %{conn: conn} do
      {:ok, _review} = create_review(@valid_attrs)

      conn = get(conn, ~p"/api/reviews?min_rating=invalid")
      # Should still return reviews, ignoring the invalid parameter
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
    end
  end

  defp create_review(attrs) do
    %Reviews{}
    |> Reviews.changeset(attrs)
    |> AppleRssReviewReader.Repo.insert()
  end
end

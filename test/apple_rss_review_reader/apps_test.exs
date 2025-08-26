defmodule AppleRssReviewReader.AppsTest do
  use AppleRssReviewReader.DataCase

  alias AppleRssReviewReader.Apps
  alias AppleRssReviewReader.Reviews.Schemas.Apps, as: AppSchema

  @valid_attrs %{
    name: "Test App",
    developer: "Test Developer",
    rating: 4.5,
    description: "A great test application",
    icon_url: "https://example.com/icon.png",
    app_store_url: "https://apps.apple.com/app/test-app/id123456789"
  }

  @invalid_attrs %{
    name: nil,
    developer: nil,
    rating: 6.0,
    description: nil,
    icon_url: nil,
    app_store_url: nil
  }

  describe "list_apps/0" do
    test "returns all apps ordered by name" do
      {:ok, _app1} = create_app(%{@valid_attrs | name: "Z App"})
      {:ok, _app2} = create_app(%{@valid_attrs | name: "A App"})
      {:ok, _app3} = create_app(%{@valid_attrs | name: "M App"})

      apps = Apps.list_apps()

      assert length(apps) == 3
      app_names = Enum.map(apps, & &1.name)
      assert app_names == ["A App", "M App", "Z App"]
    end

    test "returns empty list when no apps exist" do
      apps = Apps.list_apps()
      assert apps == []
    end
  end

  describe "get_app!/1" do
    test "returns the app with given id" do
      {:ok, app} = create_app(@valid_attrs)
      found_app = Apps.get_app!(app.id)
      assert found_app.id == app.id
      assert found_app.name == @valid_attrs.name
    end

    test "raises Ecto.NoResultsError when app doesn't exist" do
      assert_raise Ecto.NoResultsError, fn ->
        Apps.get_app!(999)
      end
    end
  end

  describe "create_app/1" do
    test "creates app with valid attrs" do
      assert {:ok, app} = Apps.create_app(@valid_attrs)
      assert app.name == @valid_attrs.name
      assert app.developer == @valid_attrs.developer
      assert app.rating == @valid_attrs.rating
      assert app.description == @valid_attrs.description
      assert app.icon_url == @valid_attrs.icon_url
      assert app.app_store_url == @valid_attrs.app_store_url
    end

    test "returns error changeset with invalid attrs" do
      assert {:error, changeset} = Apps.create_app(@invalid_attrs)
      assert changeset.errors[:name]
      assert changeset.errors[:developer]
      assert changeset.errors[:rating]
    end

    test "validates rating is between 0 and 5" do
      # Test rating too low
      assert {:error, changeset} = Apps.create_app(%{@valid_attrs | rating: -1.0})
      assert changeset.errors[:rating]

      # Test rating too high
      assert {:error, changeset} = Apps.create_app(%{@valid_attrs | rating: 5.1})
      assert changeset.errors[:rating]

      # Test valid ratings
      assert {:ok, _app} = Apps.create_app(%{@valid_attrs | rating: 0.0})
      assert {:ok, _app} = Apps.create_app(%{@valid_attrs | rating: 5.0, name: "Another App"})
      assert {:ok, _app} = Apps.create_app(%{@valid_attrs | rating: 2.5, name: "Third App"})
    end

    test "allows creating app without optional fields" do
      minimal_attrs = %{name: "Minimal App", developer: "Minimal Dev"}
      assert {:ok, app} = Apps.create_app(minimal_attrs)
      assert app.name == "Minimal App"
      assert app.developer == "Minimal Dev"
      assert app.rating == nil
      assert app.description == nil
      assert app.icon_url == nil
      assert app.app_store_url == nil
    end
  end

  describe "update_app/2" do
    test "updates app with valid attrs" do
      {:ok, app} = create_app(@valid_attrs)
      update_attrs = %{name: "Updated App", rating: 3.5}

      assert {:ok, updated_app} = Apps.update_app(app, update_attrs)
      assert updated_app.name == "Updated App"
      assert updated_app.rating == 3.5
      # Other fields should remain unchanged
      assert updated_app.developer == @valid_attrs.developer
      assert updated_app.description == @valid_attrs.description
    end

    test "returns error changeset with invalid attrs" do
      {:ok, app} = create_app(@valid_attrs)
      invalid_update = %{name: nil, rating: 6.0}

      assert {:error, changeset} = Apps.update_app(app, invalid_update)
      assert changeset.errors[:name]
      assert changeset.errors[:rating]
    end
  end

  describe "delete_app/1" do
    test "deletes the app" do
      {:ok, app} = create_app(@valid_attrs)
      assert {:ok, deleted_app} = Apps.delete_app(app)
      assert deleted_app.id == app.id

      # Should not exist in database anymore
      assert_raise Ecto.NoResultsError, fn ->
        Apps.get_app!(app.id)
      end
    end
  end

  defp create_app(attrs) do
    %AppSchema{}
    |> AppSchema.changeset(attrs)
    |> Repo.insert()
  end
end

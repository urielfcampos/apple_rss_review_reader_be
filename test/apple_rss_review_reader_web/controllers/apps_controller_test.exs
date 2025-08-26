defmodule AppleRssReviewReaderWeb.AppsControllerTest do
  use AppleRssReviewReaderWeb.ConnCase

  alias AppleRssReviewReader.Reviews.Schemas.Apps

  @valid_attrs %{
    name: "Test App",
    developer: "Test Developer",
    rating: 4.5,
    description: "A great test application",
    icon_url: "https://example.com/icon.png",
    app_store_url: "https://apps.apple.com/app/test-app/id123456789"
  }

  describe "index" do
    test "returns empty list when no apps exist", %{conn: conn} do
      conn = get(conn, ~p"/api/apps")
      assert json_response(conn, 200) == %{"data" => []}
    end

    test "returns all apps when apps exist", %{conn: conn} do
      {:ok, _app1} = create_app(@valid_attrs)
      {:ok, _app2} = create_app(%{@valid_attrs | name: "Another App", developer: "Another Dev"})

      conn = get(conn, ~p"/api/apps")
      response = json_response(conn, 200)

      assert length(response["data"]) == 2
      assert Enum.any?(response["data"], &(&1["name"] == "Test App"))
      assert Enum.any?(response["data"], &(&1["name"] == "Another App"))
    end

    test "returns apps sorted by name", %{conn: conn} do
      {:ok, _app1} = create_app(%{@valid_attrs | name: "Z App"})
      {:ok, _app2} = create_app(%{@valid_attrs | name: "A App", developer: "A Dev"})
      {:ok, _app3} = create_app(%{@valid_attrs | name: "M App", developer: "M Dev"})

      conn = get(conn, ~p"/api/apps")
      response = json_response(conn, 200)

      assert length(response["data"]) == 3
      app_names = Enum.map(response["data"], & &1["name"])
      assert app_names == ["A App", "M App", "Z App"]
    end

    test "includes all app fields in response", %{conn: conn} do
      {:ok, app} = create_app(@valid_attrs)

      conn = get(conn, ~p"/api/apps")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      app_data = hd(response["data"])

      assert app_data["id"] == app.id
      assert app_data["name"] == @valid_attrs.name
      assert app_data["developer"] == @valid_attrs.developer
      assert app_data["rating"] == @valid_attrs.rating
      assert app_data["description"] == @valid_attrs.description
      assert app_data["icon_url"] == @valid_attrs.icon_url
      assert app_data["app_store_url"] == @valid_attrs.app_store_url
    end

    test "handles apps with nil optional fields", %{conn: conn} do
      minimal_attrs = %{name: "Minimal App", developer: "Minimal Dev"}
      {:ok, _app} = create_app(minimal_attrs)

      conn = get(conn, ~p"/api/apps")
      response = json_response(conn, 200)

      assert length(response["data"]) == 1
      app_data = hd(response["data"])

      assert app_data["name"] == "Minimal App"
      assert app_data["developer"] == "Minimal Dev"
      assert app_data["rating"] == nil
      assert app_data["description"] == nil
      assert app_data["icon_url"] == nil
      assert app_data["app_store_url"] == nil
    end

    test "returns correct content type", %{conn: conn} do
      conn = get(conn, ~p"/api/apps")
      assert get_resp_header(conn, "content-type") == ["application/json; charset=utf-8"]
    end
  end

  defp create_app(attrs) do
    %Apps{}
    |> Apps.changeset(attrs)
    |> AppleRssReviewReader.Repo.insert()
  end
end

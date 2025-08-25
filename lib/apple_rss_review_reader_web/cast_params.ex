defmodule AppleRssReviewReaderWeb.CastParams do
  @moduledoc """
  A module for casting and validating parameters in requests.

  The request parameters are cast to the appropriate types and validated
  against the allowed fields utilizing Ecto Schemaless changesets

  The allowed fields are defined by the controllers in the format {field: type}
  """
  import Ecto.Changeset


  @doc """
  This function casts the incoming request parameters to the allowed fields.

  ## Examples
    iex> AppleRssReviewReaderWeb.CastParams.cast(%{"name" => "John", "age" => "30"}, %{name: :string})
    %{name: "John"}

    iex> AppleRssReviewReaderWeb.CastParams.cast(%{"name" => "John", "age" => "30"}, %{})
    %{}

    iex> AppleRssReviewReaderWeb.CastParams.cast(%{"name" => "John", "age" => "30"}, %{name: :string, age: :integer})
    %{name: "John", age: 30}
  """
  @spec cast(map(), map()) :: map()
  def cast(params, allowed_fields) do
    request = %{}

    allowed_keys = Map.keys(allowed_fields)

    {request, allowed_fields}
    |> cast(params, allowed_keys)
    |> apply_changes()
  end
end

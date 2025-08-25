defmodule AppleRssReviewReader.AppleStore.Behaviour do
  @moduledoc """
  Behaviour for the Apple Store API client.
  """

  @callback get_reviews(String.t()) :: {:ok, map()} | {:error, String.t()}
end

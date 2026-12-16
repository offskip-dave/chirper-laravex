defmodule Database.Factories.ChirpFactory do
  @moduledoc "Factory for App.Models.Chirp"

  use Laravex.Eloquex.Factory, model: App.Models.Chirp

  def definition do
    %{
      "message" => Enum.random(sample_messages()),
      "user_id" => nil
    }
  end

  defp sample_messages do
    [
      "Just shipped something small and it feels great.",
      "Coffee first, then chirps.",
      "Learning Laravex one chirp at a time.",
      "Hello from the feed!"
    ]
  end
end

defmodule App.Models.Chirp do
  @moduledoc "Port of app/Models/Chirp.php"

  defstruct [:id, :user_id, :message, :created_at, :updated_at]

  use Laravex.Eloquex.Model, table: "chirps"

  def fillable, do: ["message", "user_id"]

  def relations do
    [belongs_to(:user, App.Models.User, "user_id")]
  end

  def factory, do: Database.Factories.ChirpFactory
end

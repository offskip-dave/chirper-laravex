defmodule Database.Seeders.DatabaseSeeder do
  @moduledoc "Port of database/seeders/DatabaseSeeder.php"

  def run do
    user =
      Database.Factories.UserFactory.create(%{
        "name" => "Test User",
        "email" => "test@example.com",
        "password" => "password"
      })

    ada =
      Database.Factories.UserFactory.create(%{
        "name" => "Ada Lovelace",
        "email" => "ada@example.com",
        "password" => "password"
      })

    grace =
      Database.Factories.UserFactory.create(%{
        "name" => "Grace Hopper",
        "email" => "grace@example.com",
        "password" => "password"
      })

    App.Models.Chirp.create(%{
      "user_id" => ada.id,
      "message" =>
        "The Analytical Engine weaves algebraic patterns just as the Jacquard loom weaves flowers."
    })

    App.Models.Chirp.create(%{
      "user_id" => grace.id,
      "message" =>
        "The most dangerous phrase in the language is: we have always done it this way."
    })

    App.Models.Chirp.create(%{
      "user_id" => user.id,
      "message" => "Welcome to Chirper. Sign in as test@example.com with password."
    })

    {:ok, user}
  end
end

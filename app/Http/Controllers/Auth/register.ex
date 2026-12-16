defmodule App.Http.Controllers.Auth.Register do
  @moduledoc "Port of app/Http/Controllers/Auth/Register.php"

  use App.Http.Controllers.Controller

  def __invoke__(request) do
    {:ok, validated, _request} =
      Laravex.Validation.validate_request(request, %{
        "name" => "required|string|max:255",
        "email" => "required|string|email|max:255|unique:users",
        "password" => "required|string|min:8|confirmed"
      })

    user =
      App.Models.User.create(%{
        "name" => validated["name"],
        "email" => validated["email"],
        "password" => validated["password"]
      })

    current = Process.get(:laravex_request) || request
    logged_in = Laravex.Auth.Guard.login(user, current)
    Process.put(:laravex_request, logged_in)

    redirect_with("/", %{"success" => "Welcome to Chirper!"})
  end
end

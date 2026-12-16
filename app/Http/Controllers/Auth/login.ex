defmodule App.Http.Controllers.Auth.Login do
  @moduledoc "Port of app/Http/Controllers/Auth/Login.php"

  use App.Http.Controllers.Controller

  def __invoke__(request) do
    {:ok, credentials, _request} =
      Laravex.Validation.validate_request(request, %{
        "email" => "required|email",
        "password" => "required"
      })

    credentials =
      Map.put(credentials, "remember", Laravex.Http.Request.boolean(request, "remember"))

    case Laravex.Auth.Guard.attempt(credentials, request) do
      {:ok, _user, logged_in} ->
        Process.put(:laravex_request, logged_in)

        "/"
        |> redirect_intended()
        |> then(fn response ->
          flash_success(response, "Welcome back!")
        end)

      {:error, :invalid} ->
        remember_email(request)

        back("/login")
        |> with_errors(%{"email" => ["The provided credentials do not match our records."]})
    end
  end

  defp remember_email(request) do
    email = Laravex.Http.Request.input(request, "email", "")
    current = Process.get(:laravex_request) || request
    current = Laravex.Session.Store.put(current, "_old", %{"email" => email})
    Process.put(:laravex_request, current)
  end

  defp flash_success(response, message) do
    Laravex.Support.Helpers.redirect_with(location(response), %{"success" => message})
  end

  defp location(%Laravex.Http.Response{} = response) do
    Laravex.Http.Response.location(response) || "/"
  end
end

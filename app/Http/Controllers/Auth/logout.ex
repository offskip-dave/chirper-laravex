defmodule App.Http.Controllers.Auth.Logout do
  @moduledoc "Port of app/Http/Controllers/Auth/Logout.php"

  use App.Http.Controllers.Controller

  def __invoke__(request) do
    request = Laravex.Auth.Guard.logout(request)
    request = Laravex.Session.Store.invalidate(request)
    request = Laravex.Session.Store.put(request, "_token", Laravex.Support.Helpers.str_random(40))
    Process.put(:laravex_request, request)

    redirect_with("/", %{"success" => "You have been logged out."})
  end
end

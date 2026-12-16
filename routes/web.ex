defmodule Routes.Web do
  @moduledoc "Port of routes/web.php"

  alias App.Http.Controllers.Auth.Login
  alias App.Http.Controllers.Auth.Logout
  alias App.Http.Controllers.Auth.Register
  alias App.Http.Controllers.ChirpController
  alias App.Support.ChirperView
  alias Laravex.Routing.Router

  def register do
    Router.get("/", &ChirpController.index/1)

    Router.group([middleware: ["web", "auth"]], fn ->
      Router.post("/chirps", &ChirpController.store/1)
      Router.get("/chirps/{chirp}/edit", &ChirpController.edit/1)
      Router.put("/chirps/{chirp}", &ChirpController.update/1)
      Router.post("/chirps/{chirp}", &ChirpController.update_or_destroy/1)
      Router.delete("/chirps/{chirp}", &ChirpController.destroy/1)
      Router.post("/logout", &Logout.__invoke__/1, name: "logout")
    end)

    Router.group([middleware: ["web", "guest"]], fn ->
      Router.get(
        "/register",
        fn _request ->
          ChirperView.render("auth/register", %{"title" => "Register"})
        end,
        name: "register"
      )

      Router.post("/register", &Register.__invoke__/1)

      Router.get(
        "/login",
        fn _request ->
          ChirperView.render("auth/login", %{"title" => "Sign In"})
        end,
        name: "login"
      )

      Router.post("/login", &Login.__invoke__/1)
    end)
  end
end

defmodule Tests.Feature.ChirperTest do
  use Laravex.TestCase, async: false

  setup do
    Laravex.Database.Migrator.migrate()
    without_middleware(["csrf"])
    :ok
  end

  test "guests can view the chirp feed" do
    response = get("/")
    assert_status(response, 200)
    assert_see(response, "Latest Chirps")
    assert_see(response, "Sign In")
  end

  test "guests can open login and registration" do
    login = get("/login")
    assert_status(login, 200)
    assert_see(login, "Welcome Back")

    register = get("/register")
    assert_status(register, 200)
    assert_see(register, "Create Account")
  end

  test "guests are redirected away from creating chirps" do
    response = post("/chirps", %{"message" => "Hello"})
    assert_redirected(response, "/login")
  end

  test "a visitor can register, post a chirp, edit it, and delete it" do
    email = "chirper#{System.unique_integer([:positive])}@example.com"

    registered =
      post("/register", %{
        "name" => "Chirp Author",
        "email" => email,
        "password" => "password",
        "password_confirmation" => "password"
      })

    assert_redirected(registered, "/")

    user = App.Models.User.find_by_email(email)
    assert user
    acting_as(user)

    created = post("/chirps", %{"message" => "Hello from Laravex"})
    assert_redirected(created, "/")
    assert_database_has("chirps", %{"message" => "Hello from Laravex", "user_id" => user.id})

    chirp =
      App.Models.Chirp.query()
      |> Laravex.Database.Query.where("message", "Hello from Laravex")
      |> Laravex.Database.Query.first()

    feed = get("/")
    assert_see(feed, "Hello from Laravex")
    assert_see(feed, "Chirp Author")

    edit = get("/chirps/#{chirp["id"]}/edit")
    assert_status(edit, 200)
    assert_see(edit, "Edit Chirp")
    assert_see(edit, "Hello from Laravex")

    updated = put("/chirps/#{chirp["id"]}", %{"message" => "Updated chirp"})
    assert_redirected(updated, "/")
    assert_database_has("chirps", %{"id" => chirp["id"], "message" => "Updated chirp"})

    spoofed =
      post("/chirps/#{chirp["id"]}", %{"_method" => "PUT", "message" => "Updated from the form"})

    assert_redirected(spoofed, "/")
    assert_database_has("chirps", %{"id" => chirp["id"], "message" => "Updated from the form"})

    deleted = post("/chirps/#{chirp["id"]}", %{"_method" => "DELETE"})
    assert_redirected(deleted, "/")
  end

  test "a user cannot edit another user's chirp" do
    owner =
      Database.Factories.UserFactory.create(%{
        "name" => "Owner",
        "email" => "owner#{System.unique_integer([:positive])}@example.com"
      })

    stranger =
      Database.Factories.UserFactory.create(%{
        "name" => "Stranger",
        "email" => "stranger#{System.unique_integer([:positive])}@example.com"
      })

    chirp =
      App.Models.Chirp.create(%{
        "user_id" => owner.id,
        "message" => "Owner only"
      })

    acting_as(stranger)
    response = get("/chirps/#{chirp.id}/edit")
    assert_status(response, 403)

    update = put("/chirps/#{chirp.id}", %{"message" => "Hijacked"})
    assert_status(update, 403)

    destroy = delete("/chirps/#{chirp.id}")
    assert_status(destroy, 403)
    assert_database_has("chirps", %{"id" => chirp.id, "message" => "Owner only"})
  end

  test "chirp messages are required" do
    user =
      Database.Factories.UserFactory.create(%{
        "name" => "Validator",
        "email" => "validator#{System.unique_integer([:positive])}@example.com"
      })

    acting_as(user)
    response = post("/chirps", %{"message" => ""})
    assert_invalid(response)
  end

  test "a user can sign in and sign out" do
    email = "login#{System.unique_integer([:positive])}@example.com"

    Database.Factories.UserFactory.create(%{
      "name" => "Login User",
      "email" => email,
      "password" => "password"
    })

    signed_in = post("/login", %{"email" => email, "password" => "password"})
    assert_redirected(signed_in, "/")

    user = App.Models.User.find_by_email(email)
    acting_as(user)
    signed_out = post("/logout")
    assert_redirected(signed_out, "/")
  end

  test "invalid credentials are rejected" do
    response = post("/login", %{"email" => "missing@example.com", "password" => "wrong-password"})
    assert_redirected(response)
  end
end

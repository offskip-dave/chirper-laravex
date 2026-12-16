defmodule App.Http.Controllers.ChirpController do
  @moduledoc "Port of app/Http/Controllers/ChirpController.php"

  use App.Http.Controllers.Controller

  def index(request) do
    chirps =
      App.Models.Chirp.query()
      |> Laravex.Database.Query.latest()
      |> Laravex.Database.Query.limit(50)
      |> Laravex.Database.Query.get()
      |> Enum.map(&App.Models.Chirp.from_row/1)
      |> then(&App.Models.Chirp.with(&1, [:user]))

    viewer = Laravex.Auth.Guard.user(request)

    App.Support.ChirperView.render("home", %{
      "chirps" => App.Support.ChirperView.present_chirps(chirps, viewer),
      "title" => "Home Feed"
    })
  end

  def store(request) do
    {:ok, validated, _request} =
      Laravex.Validation.validate_request(
        request,
        %{"message" => "required|string|max:255"},
        messages: %{
          "message.required" => "Please write something to chirp!",
          "message.max" => "Chirps must be 255 characters or less."
        }
      )

    user = Laravex.Auth.Guard.user(request)
    relation = App.Models.User.association(user, :chirps)
    Laravex.Eloquex.Relation.HasMany.create(relation, %{"message" => validated["message"]})

    redirect_with("/", %{"success" => "Your chirp has been posted!"})
  end

  def edit(request) do
    chirp = chirp_from(request)
    authorize!(request, "edit", chirp)

    App.Support.ChirperView.render("chirps/edit", %{
      "chirp" => App.Support.ChirperView.present_chirp(chirp),
      "old_message" => chirp.message,
      "title" => "Edit Chirp"
    })
  end

  def update_or_destroy(request) do
    case request |> Laravex.Http.Request.input("_method", "") |> to_string() |> String.upcase() do
      "DELETE" -> destroy(request)
      _ -> update(request)
    end
  end

  def update(request) do
    chirp = chirp_from(request)
    authorize!(request, "update", chirp)

    {:ok, validated, _request} =
      Laravex.Validation.validate_request(request, %{"message" => "required|string|max:255"})

    chirp
    |> Map.put(:message, validated["message"])
    |> App.Models.Chirp.save()

    redirect_with("/", %{"success" => "Chirp updated!"})
  end

  def destroy(request) do
    chirp = chirp_from(request)
    authorize!(request, "delete", chirp)
    App.Models.Chirp.delete(chirp)
    redirect_with("/", %{"success" => "Chirp deleted!"})
  end

  defp chirp_from(request) do
    case Map.get(request.route_params || %{}, "chirp") || Map.get(request.params, "chirp") do
      %App.Models.Chirp{} = chirp -> chirp
      id when not is_nil(id) -> App.Models.Chirp.find_or_fail(id)
      _ -> abort(404, "Chirp not found")
    end
  end

  defp authorize!(request, ability, chirp) do
    user = Laravex.Auth.Guard.user(request)
    Laravex.Auth.Gate.authorize(user, ability, chirp)
  end
end

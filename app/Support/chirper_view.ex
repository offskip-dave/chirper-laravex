defmodule App.Support.ChirperView do
  @moduledoc "Prepare Blade assigns for Chirper pages."

  def render(name, assigns \\ %{}) do
    assigns = Map.merge(shared(), stringify(assigns))
    %Laravex.Http.Response{body: body} = Laravex.View.make(name, assigns)
    Laravex.View.make("layout", Map.put(assigns, "slot", body))
  end

  def present_chirps(chirps, viewer) do
    viewer_id = if viewer, do: viewer.id, else: nil

    Enum.map(chirps, fn chirp ->
      user = Laravex.Database.Model.get_relation(chirp, "user")
      email = if user, do: user.email || "", else: ""
      name = if user, do: user.name || "Anonymous", else: "Anonymous"

      %{
        "id" => chirp.id,
        "message" => chirp.message,
        "user_id" => chirp.user_id,
        "user_name" => name,
        "user_email" => email,
        "avatar_url" => "https://avatars.laravel.cloud/#{URI.encode(email)}?vibe=ocean",
        "created_at_human" => diff_for_humans(chirp.created_at),
        "edited" => edited?(chirp.created_at, chirp.updated_at),
        "can_manage" => not is_nil(viewer_id) and to_string(viewer_id) == to_string(chirp.user_id)
      }
    end)
  end

  def present_chirp(chirp) do
    %{
      "id" => chirp.id,
      "message" => chirp.message,
      "user_id" => chirp.user_id
    }
  end

  defp shared do
    request = Process.get(:laravex_request)
    user = if request, do: Laravex.Auth.Guard.user(request), else: nil

    %{
      "auth_user" => user,
      "auth_name" => if(user, do: user.name, else: ""),
      "auth_id" => if(user, do: user.id, else: ""),
      "authenticated" => not is_nil(user)
    }
  end

  defp stringify(assigns) do
    Map.new(assigns, fn {k, v} -> {to_string(k), v} end)
  end

  defp edited?(created_at, updated_at) do
    with {:ok, created} <- parse_time(created_at),
         {:ok, updated} <- parse_time(updated_at) do
      DateTime.diff(updated, created, :second) > 5
    else
      _ -> false
    end
  end

  defp diff_for_humans(value) do
    case parse_time(value) do
      {:ok, dt} ->
        seconds = DateTime.diff(DateTime.utc_now(), dt, :second)

        cond do
          seconds < 5 -> "just now"
          seconds < 60 -> "#{seconds} seconds ago"
          seconds < 120 -> "1 minute ago"
          seconds < 3600 -> "#{div(seconds, 60)} minutes ago"
          seconds < 7200 -> "1 hour ago"
          seconds < 86_400 -> "#{div(seconds, 3600)} hours ago"
          seconds < 172_800 -> "1 day ago"
          seconds < 2_592_000 -> "#{div(seconds, 86_400)} days ago"
          seconds < 5_184_000 -> "1 month ago"
          true -> "#{div(seconds, 2_592_000)} months ago"
        end

      _ ->
        to_string(value || "")
    end
  end

  defp parse_time(nil), do: :error
  defp parse_time(%DateTime{} = dt), do: {:ok, dt}

  defp parse_time(%NaiveDateTime{} = dt) do
    {:ok, DateTime.from_naive!(dt, "Etc/UTC")}
  end

  defp parse_time(value) when is_binary(value) do
    normalized =
      value
      |> String.replace(" ", "T")
      |> then(fn v ->
        if String.ends_with?(v, "Z") or String.contains?(v, "+"), do: v, else: v <> "Z"
      end)

    case DateTime.from_iso8601(normalized) do
      {:ok, dt, _} -> {:ok, dt}
      _ -> :error
    end
  end

  defp parse_time(_), do: :error
end

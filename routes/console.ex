defmodule Routes.Console do
  @moduledoc "Port of routes/console.php"

  alias Laravex.Console.Router
  alias Laravex.Support.Inspiring

  def register do
    Laravex.Console.Schedule.reset()

    Router.command("inspire", "Display an inspiring quote", fn io ->
      io.writeln.(Inspiring.quote_text())
    end)

    Router.command("chirps:delete-all", "Delete all chirps from the database", fn io ->
      count = App.Models.Chirp.query() |> Laravex.Database.Query.count()

      App.Models.Chirp.query()
      |> Laravex.Database.Query.delete()

      io.writeln.("Successfully deleted #{count} chirps.")
    end)

    Laravex.Console.Schedule.command("chirps:delete-all", "hourly")
  end
end

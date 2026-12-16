defmodule Database.Migrations.CreateChirpsTable do
  @moduledoc "Port of 2025_08_20_154251_create_chirps_table.php"

  def up do
    [
      {:create, "chirps",
       [
         {:id, :bigserial, primary: true},
         {:foreign_id, "user_id", constrained: true, cascade: true},
         {:string, "message", length: 255},
         {:timestamps, true}
       ]}
    ]
    |> Laravex.Database.Migrator.apply()
  end

  def down do
    Laravex.Database.Migrator.drop(["chirps"])
  end
end

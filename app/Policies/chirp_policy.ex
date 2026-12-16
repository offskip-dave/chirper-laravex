defmodule App.Policies.ChirpPolicy do
  @moduledoc "Authorize chirp updates and deletes to the owning user."

  def update(user, chirp), do: owner?(user, chirp)
  def delete(user, chirp), do: owner?(user, chirp)
  def edit(user, chirp), do: owner?(user, chirp)

  defp owner?(nil, _chirp), do: false

  defp owner?(user, chirp) do
    to_string(user.id) == to_string(chirp.user_id)
  end
end

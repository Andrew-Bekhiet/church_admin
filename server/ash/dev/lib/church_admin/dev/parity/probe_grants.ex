defmodule ChurchAdmin.Dev.Parity.ProbeGrants do
  @moduledoc """
  Which permission variants rule 4 probes an actor with. A command may name a
  `grant` (a permission such as `deleteData`) that no seeded actor holds
  together with edit rights; every actor that can edit something (an edit
  grant, or `writeAllData`) and lacks it is then probed a second time, with
  the permission inserted on both twins after the probe's reset, labelled
  `<label> +<permission>`.

  An actor's pattern is the one `write_parity.exs` groups actors by: its
  permissions, ` | `, then its grant shapes (`service,year,edit`).
  """

  @spec variants(String.t() | nil, String.t(), String.t()) :: [{String.t() | nil, String.t()}]
  def variants(nil, _pattern, label), do: [{nil, label}]

  def variants(permission, pattern, label) do
    {permissions, shapes} = parse(pattern)

    if can_edit?(permissions, shapes) and permission not in permissions,
      do: [{nil, label}, {permission, "#{label} +#{permission}"}],
      else: [{nil, label}]
  end

  defp parse(pattern) do
    [permissions, shapes] = String.split(pattern, "|", parts: 2)
    {String.split(permissions), shapes |> String.split() |> Enum.map(&String.split(&1, ","))}
  end

  defp can_edit?(permissions, shapes),
    do: "writeAllData" in permissions or Enum.any?(shapes, &("edit" in &1))
end

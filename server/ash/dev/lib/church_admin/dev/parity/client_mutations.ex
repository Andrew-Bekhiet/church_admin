defmodule ChurchAdmin.Dev.Parity.ClientMutations do
  @moduledoc """
  A client's mutation documents for rule 4, keyed by `{folder under
  gql_definintions, operation name}`, each as the client sends it: the
  operation followed by every fragment it spreads. `from_sources/1` takes the
  client's `.gql`/`.graphql` files as `%{path => text}` (master's, read with
  git); `from_checkout/1` reads this checkout's client.
  """

  @prefix "client/lib/src/core/services/database/gql_definintions/"

  @spec from_checkout(Path.t()) :: %{{String.t(), String.t()} => String.t()}
  def from_checkout(repo_root) do
    repo_root
    |> Path.join("client/lib/**/*.{gql,graphql}")
    |> Path.wildcard()
    |> Enum.map(&Path.relative_to(&1, repo_root))
    |> Enum.filter(&client_document?/1)
    |> Map.new(&{&1, repo_root |> Path.join(&1) |> File.read!()})
    |> from_sources()
  end

  @spec client_document?(Path.t()) :: boolean()
  def client_document?(path),
    do:
      (String.ends_with?(path, ".gql") or String.ends_with?(path, ".graphql")) and
        not String.ends_with?(path, "schema.graphql")

  @spec from_sources(%{Path.t() => String.t()}) :: %{{String.t(), String.t()} => String.t()}
  def from_sources(sources) do
    fragments =
      for {_path, text} <- sources, {name, body} <- definitions(text, "fragment"), into: %{} do
        {name, body}
      end

    for {path, text} <- sources,
        String.starts_with?(path, @prefix),
        {operation, body} <- definitions(text, "mutation"),
        into: %{} do
      folder = path |> String.replace_prefix(@prefix, "") |> Path.dirname()
      {{folder, operation}, Enum.join([body | used_fragments(body, fragments)], "\n")}
    end
  end

  defp definitions(text, keyword) do
    ~r/^#{keyword}\s+(\w+)/m
    |> Regex.scan(text, return: :index, capture: :all)
    |> Enum.map(fn [{start, _}, {name_start, name_length}] ->
      {binary_part(text, name_start, name_length), balanced_block(text, start)}
    end)
  end

  defp balanced_block(text, start) do
    rest = binary_part(text, start, byte_size(text) - start)

    {length, _depth, _parens} =
      rest
      |> String.graphemes()
      |> Enum.reduce_while({0, 0, 0}, fn char, {length, depth, parens} ->
        length = length + byte_size(char)

        case {char, depth, parens} do
          {"(", _, _} -> {:cont, {length, depth, parens + 1}}
          {")", _, _} -> {:cont, {length, depth, parens - 1}}
          {"{", _, _} -> {:cont, {length, depth + 1, parens}}
          {"}", 1, 0} -> {:halt, {length, 0, 0}}
          {"}", _, _} -> {:cont, {length, depth - 1, parens}}
          _other -> {:cont, {length, depth, parens}}
        end
      end)

    binary_part(rest, 0, length)
  end

  defp used_fragments(body, fragments) do
    body
    |> fragment_names(fragments, MapSet.new())
    |> Enum.sort()
    |> Enum.map(&Map.fetch!(fragments, &1))
  end

  defp fragment_names(body, fragments, found) do
    ~r/\.\.\.\s*(\w+)/
    |> Regex.scan(body, capture: :all_but_first)
    |> List.flatten()
    |> Enum.filter(&Map.has_key?(fragments, &1))
    |> Enum.reduce(found, fn name, found ->
      if MapSet.member?(found, name),
        do: found,
        else: fragment_names(Map.fetch!(fragments, name), fragments, MapSet.put(found, name))
    end)
  end
end

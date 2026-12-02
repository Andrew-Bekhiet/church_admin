defmodule ChurchAdmin.Dev.Parity.ProbeGrantsTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.ProbeGrants

  @label "approved/human:u1"

  test "a command without a grant probes each actor as it is" do
    assert ProbeGrants.variants(nil, "approved | service,edit", @label) == [{nil, @label}]
  end

  test "an actor holding an edit grant is also probed with the command's permission" do
    for pattern <- [
          "approved | service,edit",
          "approved | group,edit area",
          "approved | area,edit"
        ] do
      assert ProbeGrants.variants("deleteData", pattern, @label) ==
               [{nil, @label}, {"deleteData", "#{@label} +deleteData"}],
             pattern
    end
  end

  test "an actor holding writeAllData is also probed with the command's permission" do
    assert ProbeGrants.variants(
             "changeDataChecks",
             "approved readAllData writeAllData | ",
             @label
           ) ==
             [{nil, @label}, {"changeDataChecks", "#{@label} +changeDataChecks"}]
  end

  test "an actor without edit, or already holding the permission, gets no variant" do
    for pattern <- [
          "approved | service",
          "approved | service,year,export",
          "approved | ",
          " | ",
          "approved deleteData | service,edit"
        ] do
      assert ProbeGrants.variants("deleteData", pattern, @label) == [{nil, @label}], pattern
    end
  end
end

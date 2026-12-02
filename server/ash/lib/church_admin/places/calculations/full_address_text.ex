defmodule ChurchAdmin.Places.Calculations.FullAddressText do
  @moduledoc """
  The address as one Arabic line: house code, street, side street, district,
  landmark, storey and apartment. Parts that are missing, or empty once the
  words "street" and "district" are stripped from the names, are left out.
  A blank address reads as an empty line; a missing one (a left join through
  `address` that found no row) reads as nil, as master's computed field did.

  An expression, so it sorts and filters in SQL. The house code drops its
  numeric collation so the line sorts as the SQL function's text did.

      calculate :full_address_text, :string, ChurchAdmin.Places.Calculations.FullAddressText,
        public?: true
  """

  use Ash.Resource.Calculation

  import Ash.Expr

  @impl Ash.Resource.Calculation
  def expression(_opts, _context) do
    expr(
      fragment(
        """
        case when ? is null then null else trim(concat_ws(' ',
          ? collate "default",
          'ش ' || nullif(trim(regexp_replace(?, 'شارع|الشارع', '', 'g')), ''),
          'متفرع من ' || nullif(trim(regexp_replace(?, 'شارع|الشارع', '', 'g')), ''),
          'حي ' || nullif(trim(regexp_replace(?, 'حي|الحي|حى|الحى', '', 'g')), ''),
          ?,
          case when ? = 0 then 'الدور الأرضي' else 'الدور ' || (?)::text end,
          'شقة ' || (?)::text
        )) end
        """,
        id,
        house_code,
        street.name,
        substreet_name,
        district.name,
        special_landmark,
        storey_number,
        storey_number,
        apartment_number
      )
    )
  end
end

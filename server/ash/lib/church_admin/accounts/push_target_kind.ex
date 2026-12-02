defmodule ChurchAdmin.Accounts.PushTargetKind do
  @moduledoc "What a device token row holds: an FCM registration token or a Firebase installation ID (FID)."
  use Ash.Type.Enum, values: [:registration_token, :installation_id]
end

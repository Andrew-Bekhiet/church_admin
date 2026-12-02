defmodule ChurchAdmin.Accounts.DeviceToken do
  use Ash.Resource,
    domain: ChurchAdmin.Accounts,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource]

  alias ChurchAdmin.Accounts.Actions.RegisterFirebaseInstallation
  alias ChurchAdmin.Accounts.{PushTargetKind, User}
  alias ChurchAdmin.Authz.Checks.{Approved, System}
  alias ChurchAdmin.Types.Text

  graphql do
    type :device_token

    mutations do
      create :register_fcm_token, :register_fcm_token
      action :register_firebase_installation, :register_firebase_installation
    end
  end

  postgres do
    table "users_fcm_tokens"
    repo ChurchAdmin.Repo
    migration_defaults created_at: ~S[fragment("now()")]
    migration_types kind: :push_target_kind

    unique_index_names [
      {[:token], RegisterFirebaseInstallation.one_owner_per_installation_id_index()}
    ]

    references do
      reference :user, on_delete: :delete, on_update: :update
    end
  end

  actions do
    defaults [:read, :destroy]

    create :register_fcm_token do
      description "Remembers the device token for the acting user; registering it again returns the stored row."
      accept [:token]
      upsert? true
      upsert_condition expr(false)
      return_skipped_upsert? true

      change set_attribute(:uid, actor(:uid))
    end

    create :claim_firebase_installation do
      description "Records the installation ID as the user's, unless the user's row for it came from a later session."
      accept [:uid, :token, :owner_session_started_at]
      upsert? true
      upsert_fields [:kind, :owner_session_started_at]

      upsert_condition expr(
                         is_nil(owner_session_started_at) or
                           owner_session_started_at <= upsert_conflict(:owner_session_started_at)
                       )

      return_skipped_upsert? true

      change set_attribute(:kind, :installation_id)
    end

    action :register_firebase_installation, :boolean do
      description "Takes this device's Firebase installation ID for the acting user from users of older sessions and replaces the user's registration tokens; false when a later session owns it."

      argument :installation_id, :string,
        allow_nil?: false,
        constraints: [allow_empty?: true]

      run RegisterFirebaseInstallation
    end
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy action_type(:read) do
      authorize_if expr(uid == ^actor(:uid))
    end

    policy action(:register_firebase_installation) do
      authorize_if Approved
    end

    policy action(:register_fcm_token) do
      forbid_if expr(is_nil(^actor(:uid)))
      authorize_if expr(uid == ^actor(:uid))
    end
  end

  attributes do
    attribute :uid, :uuid, primary_key?: true, allow_nil?: false, public?: true
    attribute :token, Text, primary_key?: true, allow_nil?: false, public?: true

    attribute :kind, PushTargetKind, allow_nil?: false, default: :registration_token

    attribute :owner_session_started_at, AshPostgres.TimestamptzUsec

    attribute :created_at, AshPostgres.TimestamptzUsec,
      allow_nil?: false,
      default: &DateTime.utc_now/0,
      public?: true
  end

  relationships do
    belongs_to :user, User,
      source_attribute: :uid,
      destination_attribute: :uid,
      define_attribute?: false,
      public?: true
  end
end

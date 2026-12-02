# The commands dev/parity/write_parity.exs probes. Each pairs master's client
# mutation (`document`: {folder under gql_definintions, operation name} and
# the `variables` the master client sends) with the Ash action the branch's
# client calls (`ash`), for one `target` kind: the probe runs it once on a
# target the actor may edit and once on one it may not (`:none` runs once).
# A command naming a `grant` (a permission no seeded actor holds together
# with edit rights) also probes every actor that can edit with the permission
# added after the probe's reset (`ChurchAdmin.Dev.Parity.ProbeGrants`).
# Inputs are fixed so both twins receive the same write.

defmodule ChurchAdmin.Parity.WriteCommands do
  alias ChurchAdmin.Activity.{Call, Confession, Kodas, Visit}
  alias ChurchAdmin.Attendance.AttendanceRecord
  alias ChurchAdmin.Catalog.Tag
  alias ChurchAdmin.DataQuality.Override
  alias ChurchAdmin.Organization.{Class, Group, Service}
  alias ChurchAdmin.People.{Family, Person}
  alias ChurchAdmin.Places.{Area, Store, Street}

  @name "parity probe"
  @day "2026-11-28"
  @moment "2026-11-28T18:30:00Z"
  @unused_address "00000000-0000-4000-8000-000000000000"

  def commands do
    person_commands() ++
      family_commands() ++
      organization_commands() ++ place_commands() ++ attendance_commands() ++ catalog_commands()
  end

  defp person_commands do
    [
      %{
        name: "insertPerson",
        target: :service,
        document: {"persons", "insertPerson"},
        variables:
          &%{
            "newPerson" => %{
              "name" => @name,
              "services" => %{"data" => [%{"serviceId" => &1.target}]}
            }
          },
        ash: &create(Person, &1, :create_person, %{name: @name, services: [&1.target]})
      },
      %{
        name: "updatePerson",
        target: :person,
        document: {"persons", "updatePerson"},
        variables: fn ctx ->
          %{
            "personId" => ctx.target,
            "newPerson" => %{"name" => @name},
            "addressId" => @unused_address,
            "updatePersonsByPk" => true,
            "insertPersonsServices" => false,
            "insertPersonsGroups" => false,
            "insertPersonsHobbies" => false,
            "insertPersonsTags" => false,
            "deletePersonsTags" => false,
            "deletePersonsHobbies" => false,
            "deletePersonsGroups" => false,
            "deletePersonsServices" => false,
            "insertHistoryConfessionHistoryOne" => false,
            "insertHistoryKodasHistoryOne" => false,
            "insertHistoryCallHistoryOne" => false,
            "insertHistoryVisitHistoryOne" => false
          }
        end,
        ash: &update(Person, &1, :update_person, %{name: @name})
      },
      %{
        name: "deletePerson",
        target: :person,
        document: {"persons", "deletePerson"},
        variables: &%{"personId" => &1.target},
        ash: &destroy(Person, &1, :destroy)
      },
      %{
        name: "updatePersonSpiritData",
        target: :person,
        document: {"persons", "updatePersonSpiritData"},
        variables:
          &%{"personId" => &1.target, "lastConfession" => @day, "lastKodas" => "2026-11-29"},
        ash:
          &update(Person, &1, :record_person_spiritual_days, %{
            confession_day: Date.from_iso8601!(@day),
            kodas_day: ~D[2026-11-29]
          })
      },
      %{
        name: "insertPersonLastCall",
        target: :person,
        document: {"history", "insertPersonLastCall"},
        variables: &%{"personId" => &1.target, "lastCall" => @moment},
        ash: &create(Call, &1, :record_call, %{person_id: &1.target, time: moment()})
      },
      %{
        name: "insertPersonLastConfession",
        target: :person,
        document: {"history", "insertPersonLastConfession"},
        variables: &%{"personId" => &1.target, "lastConfession" => @day},
        ash: &create(Confession, &1, :record_confession, %{person_id: &1.target, day: day()})
      },
      %{
        name: "recordKodas",
        target: :person,
        document: {"history", "recordKodas"},
        variables: &%{"personId" => &1.target, "day" => @day},
        ash: &create(Kodas, &1, :record_kodas, %{person_id: &1.target, day: day()})
      },
      %{
        name: "deleteKodas",
        target: :kodas,
        document: {"history", "deleteKodas"},
        variables: &%{"id" => &1.target},
        ash: &destroy(Kodas, &1, :delete_kodas)
      },
      %{
        name: "insertPersonLastVisit",
        target: :person,
        document: {"history", "insertPersonLastVisit"},
        variables: &%{"personId" => &1.target, "lastVisit" => @moment},
        ash:
          &create(Visit, &1, :record_visit, %{
            subject: :persons,
            record_id: &1.target,
            time: moment()
          })
      }
    ]
  end

  defp family_commands do
    [
      %{
        name: "updateFamily",
        target: :family,
        document: {"families", "updateFamily"},
        variables: fn ctx ->
          %{
            "familyId" => ctx.target,
            "newFamily" => %{"name" => @name},
            "addressId" => @unused_address,
            "deleteParents" => [],
            "deleteChildren" => [],
            "addRelatedFamilies" => [],
            "updateFamily" => true,
            "updateAddress" => false,
            "deleteRelatedFamilies" => false,
            "insertRelatedFamilies" => false,
            "insertVisitHistory" => false,
            "insertFatherVisitHistory" => false
          }
        end,
        ash: &update(Family, &1, :update_family, %{name: @name})
      },
      %{
        name: "deleteFamily",
        grant: "deleteData",
        target: :family,
        document: {"families", "deleteFamily"},
        variables: &%{"familyId" => &1.target},
        ash: &destroy(Family, &1, :destroy)
      },
      %{
        name: "insertFamilyLastVisit",
        target: :family,
        document: {"history", "insertFamilyLastVisit"},
        variables: &%{"familyId" => &1.target, "lastVisit" => @moment, "isFatherVisit" => true},
        ash:
          &create(Visit, &1, :record_visit, %{
            subject: :families,
            record_id: &1.target,
            time: moment(),
            is_father_visit: true
          })
      },
      %{
        name: "overrideDataCheck",
        grant: "changeDataChecks",
        target: :family,
        document: {"data_checks", "overrideDataCheck"},
        variables: &%{"familyId" => &1.target, "isComplete" => true},
        ash:
          &create(Override, &1, :override_data_check, %{family_id: &1.target, is_complete: true})
      },
      %{
        name: "clearDataCheckOverride",
        grant: "changeDataChecks",
        target: :overridden_family,
        document: {"data_checks", "clearDataCheckOverride"},
        variables: &%{"familyId" => &1.target},
        ash: &destroy(Override, &1, :clear_data_check_override)
      }
    ]
  end

  defp organization_commands do
    for {kind, resource, folder, entity, update_action} <- [
          {:service, Service, "services", "Service", :update_service},
          {:class, Class, "classes", "Class", :update_class},
          {:group, Group, "groups", "Group", :update_group}
        ],
        command <- [:update, :delete] do
      id_variable = "#{String.downcase(entity)}Id"

      case command do
        :update ->
          %{
            name: "update#{entity}",
            target: kind,
            document: {folder, "update#{entity}"},
            variables: &%{id_variable => &1.target, "new#{entity}" => %{"name" => @name}},
            ash: &update(resource, &1, update_action, %{name: @name})
          }

        :delete ->
          %{
            name: "delete#{entity}",
            grant: "deleteData",
            target: kind,
            document: {folder, "delete#{entity}"},
            variables: &%{id_variable => &1.target},
            ash: &destroy(resource, &1, :destroy)
          }
      end
    end
  end

  defp place_commands do
    [
      %{
        name: "updateArea",
        target: :area,
        document: {"areas", "updateArea"},
        variables:
          &%{"areaId" => &1.target, "newArea" => %{"name" => @name}, "updateLastVisit" => false},
        ash: &update(Area, &1, :update_area, %{name: @name})
      },
      %{
        name: "deleteArea",
        grant: "deleteData",
        target: :area,
        document: {"areas", "deleteArea"},
        variables: &%{"areaId" => &1.target},
        ash: &destroy(Area, &1, :destroy)
      },
      %{
        name: "updateStreet",
        target: :street,
        document: {"streets", "updateStreet"},
        variables:
          &%{
            "streetId" => &1.target,
            "newStreet" => %{"name" => @name},
            "addAreas" => [],
            "removeAreas" => [],
            "updateLastVisit" => false,
            "insertAreasStreets" => false,
            "deleteAreasStreets" => false
          },
        ash: &update(Street, &1, :update_street, %{name: @name})
      },
      %{
        name: "deleteStreet",
        grant: "deleteData",
        target: :street,
        document: {"streets", "deleteStreet"},
        variables: &%{"streetId" => &1.target},
        ash: &destroy(Street, &1, :destroy)
      },
      %{
        name: "insertStreetLastVisit",
        target: :street,
        document: {"history", "insertStreetLastVisit"},
        variables: &%{"streetId" => &1.target, "lastVisit" => @moment},
        ash:
          &create(Visit, &1, :record_visit, %{
            subject: :streets,
            record_id: &1.target,
            time: moment()
          })
      },
      %{
        name: "updateStore",
        target: :store,
        document: {"stores", "updateStore"},
        variables:
          &%{
            "storeId" => &1.target,
            "newStore" => %{"name" => @name},
            "addressId" => @unused_address,
            "updateAddress" => false,
            "updateStore" => true
          },
        ash: &update(Store, &1, :update_store, %{name: @name})
      },
      %{
        name: "deleteStore",
        grant: "deleteData",
        target: :store,
        document: {"stores", "deleteStore"},
        variables: &%{"storeId" => &1.target},
        ash: &destroy(Store, &1, :destroy)
      }
    ]
  end

  defp attendance_commands do
    [
      %{
        name: "markAttendance",
        target: :attendee,
        document: {"meetings", "markAttendance"},
        variables:
          &%{
            "object" => %{
              "meetingId" => &1.target.meeting_id,
              "personId" => &1.target.person_id,
              "datetime" => @moment,
              "asServant" => false
            }
          },
        ash:
          &create(AttendanceRecord, &1, :mark_attendance, %{
            meeting_id: &1.target.meeting_id,
            person_id: &1.target.person_id,
            datetime: moment(),
            as_servant: false
          })
      },
      %{
        name: "updateAttendanceTime",
        target: :attendance,
        document: {"meetings", "updateAttendanceTime"},
        variables: &%{"id" => &1.target, "datetime" => @moment},
        ash: &update(AttendanceRecord, &1, :update_attendance_time, %{datetime: moment()})
      },
      %{
        name: "unmarkAttendance",
        target: :attendance,
        document: {"meetings", "unmarkAttendance"},
        variables: &%{"id" => &1.target},
        ash: &destroy(AttendanceRecord, &1, :unmark_attendance)
      }
    ]
  end

  defp catalog_commands do
    [
      %{
        name: "createTag",
        target: :none,
        document: {"metadata/tags", "createTag"},
        variables: fn _ctx -> %{"object" => %{"name" => @name}} end,
        ash: &create(Tag, &1, :create_tag, %{name: @name})
      }
    ]
  end

  defp day, do: Date.from_iso8601!(@day)
  defp moment, do: @moment |> DateTime.from_iso8601() |> elem(1)

  defp create(resource, ctx, action, params) do
    resource
    |> Ash.Changeset.for_create(action, params, actor: ctx.actor)
    |> Ash.create()
  end

  defp update(resource, ctx, action, params) do
    with {:ok, record} <- fetch(resource, ctx.target) do
      record
      |> Ash.Changeset.for_update(action, params, actor: ctx.actor)
      |> Ash.update()
    end
  end

  defp destroy(resource, ctx, action) do
    with {:ok, record} <- fetch(resource, ctx.target) do
      record
      |> Ash.Changeset.for_destroy(action, %{}, actor: ctx.actor)
      |> Ash.destroy()
    end
  end

  # The branch's client names a record by id; the action's own policies decide
  # whether the actor may change it, so the record is found without them.
  defp fetch(resource, id) do
    case Ash.get(resource, id, authorize?: false) do
      {:ok, record} -> {:ok, record}
      {:error, error} -> {:error, error}
    end
  end
end

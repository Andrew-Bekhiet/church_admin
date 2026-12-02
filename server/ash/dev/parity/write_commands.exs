# The commands dev/parity/write_parity.exs probes. Each pairs master's client
# mutation (`document`: {folder under gql_definintions, operation name} and
# the `variables` the master client sends) with this checkout's client
# mutation (`branch_document` and `branch_variables`), which runs through the
# `/gql` phases as the actor (`ChurchAdmin.Dev.Parity.BranchCommand`), for one
# `target` kind: the probe runs it once on a target the actor may edit and
# once on one it may not (`:none` runs once).
# A command naming a `grant` (a permission no seeded actor holds together
# with edit rights) also probes every actor that can edit with the permission
# added after the probe's reset (`ChurchAdmin.Dev.Parity.ProbeGrants`).
# Inputs are fixed so both twins receive the same write.

defmodule ChurchAdmin.Parity.WriteCommands do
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
        branch_document: {"persons", "createPerson"},
        branch_variables: &%{"input" => %{"name" => @name, "services" => [&1.target]}}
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
        branch_document: {"persons", "updatePerson"},
        branch_variables: &%{"id" => &1.target, "input" => %{"name" => @name}}
      },
      %{
        name: "deletePerson",
        target: :person,
        document: {"persons", "deletePerson"},
        variables: &%{"personId" => &1.target},
        branch_document: {"persons", "deletePerson"},
        branch_variables: &%{"id" => &1.target}
      },
      %{
        name: "updatePersonSpiritData",
        target: :person,
        document: {"persons", "updatePersonSpiritData"},
        variables:
          &%{"personId" => &1.target, "lastConfession" => @day, "lastKodas" => "2026-11-29"},
        branch_document: {"persons", "recordPersonSpiritualDays"},
        branch_variables:
          &%{"id" => &1.target, "input" => %{"confessionDay" => @day, "kodasDay" => "2026-11-29"}}
      },
      %{
        name: "insertPersonLastCall",
        target: :person,
        document: {"history", "insertPersonLastCall"},
        variables: &%{"personId" => &1.target, "lastCall" => @moment},
        branch_document: {"history", "recordCall"},
        branch_variables: &%{"input" => %{"personId" => &1.target, "time" => @moment}}
      },
      %{
        name: "insertPersonLastConfession",
        target: :person,
        document: {"history", "insertPersonLastConfession"},
        variables: &%{"personId" => &1.target, "lastConfession" => @day},
        branch_document: {"history", "recordConfession"},
        branch_variables: &%{"input" => %{"personId" => &1.target, "day" => @day}}
      },
      %{
        name: "recordKodas",
        target: :person,
        document: {"history", "recordKodas"},
        variables: &%{"personId" => &1.target, "day" => @day},
        branch_document: {"history", "recordKodas"},
        branch_variables: &%{"input" => %{"personId" => &1.target, "day" => @day}}
      },
      %{
        name: "deleteKodas",
        target: :kodas,
        document: {"history", "deleteKodas"},
        variables: &%{"id" => &1.target},
        branch_document: {"history", "deleteKodas"},
        branch_variables: &%{"id" => &1.target}
      },
      %{
        name: "insertPersonLastVisit",
        target: :person,
        document: {"history", "insertPersonLastVisit"},
        variables: &%{"personId" => &1.target, "lastVisit" => @moment},
        branch_document: {"history", "recordVisit"},
        branch_variables: &visit_input("PERSONS", &1.target)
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
        branch_document: {"families", "updateFamily"},
        branch_variables: &%{"id" => &1.target, "input" => %{"name" => @name}}
      },
      %{
        name: "deleteFamily",
        grant: "deleteData",
        target: :family,
        document: {"families", "deleteFamily"},
        variables: &%{"familyId" => &1.target},
        branch_document: {"families", "deleteFamily"},
        branch_variables: &%{"id" => &1.target}
      },
      %{
        name: "insertFamilyLastVisit",
        target: :family,
        document: {"history", "insertFamilyLastVisit"},
        variables: &%{"familyId" => &1.target, "lastVisit" => @moment, "isFatherVisit" => true},
        branch_document: {"history", "recordVisit"},
        branch_variables:
          &%{
            "input" => %{
              "subject" => "FAMILIES",
              "recordId" => &1.target,
              "time" => @moment,
              "isFatherVisit" => true
            }
          }
      },
      %{
        name: "overrideDataCheck",
        grant: "changeDataChecks",
        target: :family,
        document: {"data_checks", "overrideDataCheck"},
        variables: &%{"familyId" => &1.target, "isComplete" => true},
        branch_document: {"data_checks", "overrideDataCheck"},
        branch_variables: &%{"input" => %{"familyId" => &1.target, "isComplete" => true}}
      },
      %{
        name: "clearDataCheckOverride",
        grant: "changeDataChecks",
        target: :overridden_family,
        document: {"data_checks", "clearDataCheckOverride"},
        variables: &%{"familyId" => &1.target},
        branch_document: {"data_checks", "clearDataCheckOverride"},
        branch_variables: &%{"id" => &1.target}
      }
    ]
  end

  defp organization_commands do
    for {kind, folder, entity} <- [
          {:service, "services", "Service"},
          {:class, "classes", "Class"},
          {:group, "groups", "Group"}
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
            branch_document: {folder, "update#{entity}"},
            branch_variables: &%{"id" => &1.target, "input" => %{"name" => @name}}
          }

        :delete ->
          %{
            name: "delete#{entity}",
            grant: "deleteData",
            target: kind,
            document: {folder, "delete#{entity}"},
            variables: &%{id_variable => &1.target},
            branch_document: {folder, "delete#{entity}"},
            branch_variables: &%{"id" => &1.target}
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
        branch_document: {"areas", "updateArea"},
        branch_variables: &%{"id" => &1.target, "input" => %{"name" => @name}}
      },
      %{
        name: "deleteArea",
        grant: "deleteData",
        target: :area,
        document: {"areas", "deleteArea"},
        variables: &%{"areaId" => &1.target},
        branch_document: {"areas", "deleteArea"},
        branch_variables: &%{"id" => &1.target}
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
        branch_document: {"streets", "updateStreet"},
        branch_variables: &%{"id" => &1.target, "input" => %{"name" => @name}}
      },
      %{
        name: "deleteStreet",
        grant: "deleteData",
        target: :street,
        document: {"streets", "deleteStreet"},
        variables: &%{"streetId" => &1.target},
        branch_document: {"streets", "deleteStreet"},
        branch_variables: &%{"id" => &1.target}
      },
      %{
        name: "insertStreetLastVisit",
        target: :street,
        document: {"history", "insertStreetLastVisit"},
        variables: &%{"streetId" => &1.target, "lastVisit" => @moment},
        branch_document: {"history", "recordVisit"},
        branch_variables: &visit_input("STREETS", &1.target)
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
        branch_document: {"stores", "updateStore"},
        branch_variables: &%{"id" => &1.target, "input" => %{"name" => @name}}
      },
      %{
        name: "deleteStore",
        grant: "deleteData",
        target: :store,
        document: {"stores", "deleteStore"},
        variables: &%{"storeId" => &1.target},
        branch_document: {"stores", "deleteStore"},
        branch_variables: &%{"id" => &1.target}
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
        branch_document: {"meetings", "markAttendance"},
        branch_variables:
          &%{
            "input" => %{
              "meetingId" => &1.target.meeting_id,
              "personId" => &1.target.person_id,
              "datetime" => @moment,
              "asServant" => false
            }
          }
      },
      %{
        name: "updateAttendanceTime",
        target: :attendance,
        document: {"meetings", "updateAttendanceTime"},
        variables: &%{"id" => &1.target, "datetime" => @moment},
        branch_document: {"meetings", "updateAttendanceTime"},
        branch_variables: &%{"id" => &1.target, "input" => %{"datetime" => @moment}}
      },
      %{
        name: "unmarkAttendance",
        target: :attendance,
        document: {"meetings", "unmarkAttendance"},
        variables: &%{"id" => &1.target},
        branch_document: {"meetings", "unmarkAttendance"},
        branch_variables: &%{"id" => &1.target}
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
        branch_document: {"metadata/tags", "createTag"},
        branch_variables: fn _ctx -> %{"input" => %{"name" => @name}} end
      }
    ]
  end

  defp visit_input(subject, record_id),
    do: %{"input" => %{"subject" => subject, "recordId" => record_id, "time" => @moment}}
end

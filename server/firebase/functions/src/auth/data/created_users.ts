import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { AdminOnEntry } from "../domain/caller_manages_scopes";
import { canonicalEmail } from "../domain/canonical_email";

export async function getAllAvailablePermissions(): Promise<string[]> {
  const data = await hasuraDataOrThrow({
    query: `
      query getAllAvailablePermissions {
        authPermissions {
          name
        }
      }
    `,
    variables: {},
    operationName: "getAllAvailablePermissions",
  });
  const permissions: { name: string }[] = data["authPermissions"];

  return permissions.map((permission) => permission.name);
}

export async function createAdminUser({
  authId,
  email,
  permissions,
}: {
  authId: string;
  email: string;
  permissions: string[];
}): Promise<{ uid: string }> {
  const canonical = canonicalEmail(email);
  const data = await hasuraDataOrThrow({
    query: `
      mutation createAdminUser(
        $authId: String!
        $email: String!
        $name: String!
        $permissions: [AuthUsersPermissionsInsertInput!]!
      ) {
        insertAuthUsersDataOne(
          object: {
            authId: $authId
            email: $email
            name: $name
            permissions: { data: $permissions }
          }
        ) {
          uid
        }
      }
    `,
    variables: {
      authId,
      email: canonical,
      name: canonical,
      permissions: permissions.map((permission) => ({ permission })),
    },
    operationName: "createAdminUser",
  });

  return data["insertAuthUsersDataOne"];
}

export async function createServantPersonOfUser(
  { uid, name }: { uid: string; name: string },
): Promise<void> {
  await hasuraDataOrThrow({
    query: `
      mutation createPerson($uid: uuid!, $name: String!) {
        insertPersonsOne(object: { uid: $uid, name: $name, isServant: true }) {
          id
        }
      }
    `,
    variables: { uid, name },
    operationName: "createPerson",
  });
}

export type CreateUserInput = {
  uid: string;
  name: string;
  email: string | null;
  permissions: string[];
  adminOn: AdminOnEntry[];
  createdBy: string;
  newPerson: { name: string; gender: boolean } | null;
  existingPersonId: string | null;
  invitationExpiresAt: string | null;
};

export async function insertUserWithPermissionsAndAdminOn(
  input: CreateUserInput,
): Promise<{ uid: string; personLinked: boolean }> {
  const linkPerson = input.existingPersonId != null;
  const data = await hasuraDataOrThrow({
    query: `
      mutation insertUserWithPermissionsAndAdminOn(
        $uid: uuid!
        $name: String!
        $email: String
        $permissions: [AuthUsersPermissionsInsertInput!]!
        $adminOn: [AuthUsersAdminOnInsertInput!]!
        $invitation: AuthInvitationsObjRelInsertInput
        $person: PersonsObjRelInsertInput
        $personId: uuid
        $linkPerson: Boolean!
      ) {
        insertAuthUsersDataOne(
          object: {
            uid: $uid
            name: $name
            email: $email
            permissions: { data: $permissions }
            adminOn: { data: $adminOn }
            invitation: $invitation
            person: $person
          }
        ) {
          uid
        }
        updatePersons(
          where: { _and: [{ id: { _eq: $personId } }, { uid: { _isNull: true } }] }
          _set: { uid: $uid }
        ) @include(if: $linkPerson) {
          affectedRows
        }
      }
    `,
    variables: {
      uid: input.uid,
      name: input.name,
      email: input.email,
      permissions: input.permissions.map((permission) => ({ permission })),
      adminOn: input.adminOn,
      invitation: input.invitationExpiresAt
        ? {
          data: {
            expiresAt: input.invitationExpiresAt,
            createdBy: input.createdBy,
          },
        }
        : undefined,
      person: input.newPerson
        ? {
          data: {
            name: input.newPerson.name,
            gender: input.newPerson.gender,
            isServant: true,
          },
        }
        : undefined,
      personId: input.existingPersonId,
      linkPerson,
    },
    operationName: "insertUserWithPermissionsAndAdminOn",
  });

  const uid: string | null = data["insertAuthUsersDataOne"]?.["uid"] ?? null;

  if (!uid) {
    throw new Error("Hasura did not return a uid for the new user");
  }

  const personLinked = !linkPerson ||
    data["updatePersons"]?.["affectedRows"] === 1;

  return { uid, personLinked };
}

export async function deleteUserByUid(uid: string): Promise<void> {
  await hasuraDataOrThrow({
    query: `
      mutation deleteUserByUid($uid: uuid!) {
        deleteAuthUsersDataByPk(uid: $uid) {
          uid
        }
      }
    `,
    variables: { uid },
    operationName: "deleteUserByUid",
  });
}

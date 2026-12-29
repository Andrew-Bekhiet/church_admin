import { randomUUID } from "node:crypto";
import { getApps, initializeApp } from "firebase-admin/app";
import { UserRecord, getAuth } from "firebase-admin/auth";
import { getDatabase } from "firebase-admin/database";
import { getStorage } from "firebase-admin/storage";
import { vi } from "vitest";

type FakedBucket = ReturnType<ReturnType<typeof getStorage>["bucket"]>;
type FakedReference = ReturnType<ReturnType<typeof getDatabase>["ref"]>;

process.env.FIREBASE_CONFIG = JSON.stringify({
  projectId: "test-project",
  storageBucket: "test-bucket",
  databaseURL: "https://test-project.firebaseio.com",
});

if (getApps().length === 0) initializeApp();

export interface FirebaseAccountFixture {
  uid?: string;
  email?: string;
  emailVerified?: boolean;
  customClaims?: Record<string, unknown>;
}

export class FakeFirebaseAuth {
  private readonly accounts = new Map<string, UserRecord>();

  constructor() {
    const auth = getAuth();

    vi.spyOn(auth, "getUser").mockImplementation(async (uid) => this.accountOrThrow(uid));
    vi.spyOn(auth, "listUsers").mockImplementation(async (limit) => ({
      users: [...this.accounts.values()].slice(0, limit),
    }));
    vi.spyOn(auth, "updateUser").mockImplementation(async (uid, changes) =>
      Object.assign(this.accountOrThrow(uid), changes) as UserRecord);
    vi.spyOn(auth, "setCustomUserClaims").mockImplementation(async (uid, customClaims) => {
      Object.assign(this.accountOrThrow(uid), { customClaims });
    });
    vi.spyOn(auth, "deleteUser").mockImplementation(async (uid) => {
      this.accounts.delete(this.accountOrThrow(uid).uid);
    });
  }

  seedAccount(fixture: FirebaseAccountFixture = {}): UserRecord {
    const uid = fixture.uid ?? `auth-${randomUUID()}`;
    const account = {
      email: `${uid}@test.local`,
      emailVerified: true,
      ...fixture,
      uid,
    } as unknown as UserRecord;

    this.accounts.set(uid, account);

    return account;
  }

  accountOf(uid: string): UserRecord | undefined {
    return this.accounts.get(uid);
  }

  private accountOrThrow(uid: string): UserRecord {
    const account = this.accounts.get(uid);

    if (!account) throw Object.assign(new Error("No such user"), { code: "auth/user-not-found" });

    return account;
  }
}

export class FakeStorage {
  readonly deletedPaths: string[] = [];
  private readonly contents = new Map<string, Buffer>();

  constructor() {
    vi.spyOn(getStorage(), "bucket").mockReturnValue(
      { file: (path: string) => this.file(path) } as unknown as FakedBucket,
    );
  }

  put(path: string, content: Buffer): void {
    this.contents.set(path, content);
  }

  private file(path: string) {
    return {
      delete: async () => {
        this.deletedPaths.push(path);
      },
      download: async () => [this.contents.get(path)],
      save: async (content: Buffer) => this.put(path, content),
      getSignedUrl: async ({ action }: { action: string }) => [`signed-${action}:${path}`],
    };
  }
}

export function fakeInvitationAttempts(): void {
  const attemptsByPath = new Map<string, unknown>();

  const referenceTo = (path: string) => ({
    transaction: async (update: (current: unknown) => unknown) => {
      const updated = update(attemptsByPath.get(path) ?? null);

      if (updated !== undefined) attemptsByPath.set(path, updated);

      return { committed: updated !== undefined };
    },
  });

  vi.spyOn(getDatabase(), "ref").mockImplementation(
    (path) => referenceTo(String(path)) as unknown as FakedReference,
  );
}

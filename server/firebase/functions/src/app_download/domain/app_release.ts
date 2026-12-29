export const appPlatforms = ["android", "ios"] as const;

export type AppPlatform = (typeof appPlatforms)[number];

export interface AppReleaseFile {
  name: string;
  size?: string;
  contentType?: string;
}

export interface AppRelease {
  version: string;
  extension: string;
  file: AppReleaseFile;
}

type VersionNumbers = [major: number, minor: number, patch: number];

const EXTENSION_OF_PLATFORM: Record<AppPlatform, string> = { android: "apk", ios: "ipa" };

export function isAppPlatform(platform: unknown): platform is AppPlatform {
  return appPlatforms.some((appPlatform) => appPlatform === platform);
}

export function newestReleaseFor(platform: AppPlatform, files: AppReleaseFile[]): AppRelease | null {
  const extension = EXTENSION_OF_PLATFORM[platform];
  const releases = files.flatMap((file) => {
    const numbers = versionNumbersIn(file.name, extension);

    return numbers ? [{ numbers, file }] : [];
  });
  const [newest, ...others] = releases;

  if (!newest) return null;

  const { numbers, file } = others.reduce(
    (max, release) => (compareVersions(release.numbers, max.numbers) > 0 ? release : max),
    newest,
  );

  return { version: numbers.join("."), extension, file };
}

function versionNumbersIn(fileName: string, extension: string): VersionNumbers | null {
  const match = fileName.match(`app-release-v(\\d+)\\.(\\d+)\\.(\\d+)\\.${extension}`);

  return match && [Number(match[1]), Number(match[2]), Number(match[3])];
}

function compareVersions(a: VersionNumbers, b: VersionNumbers): number {
  return a[0] - b[0] || a[1] - b[1] || a[2] - b[2];
}

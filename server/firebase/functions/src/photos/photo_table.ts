export const publicPhotoTables = [
  "areas",
  "streets",
  "services",
  "users",
] as const;

export const photoTables = [
  ...publicPhotoTables,
  "stores",
  "families",
  "groups",
  "classes",
  "persons",
] as const;

export type PhotoTable = (typeof photoTables)[number];

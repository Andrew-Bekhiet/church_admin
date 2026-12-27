import { PhotoTable, photoTables } from "./photo_table";

const UUID_PATTERN = "[0-9a-fA-F]{8}\\b-[0-9a-fA-F]{4}\\b-[0-9a-fA-F]{4}\\b-[0-9a-fA-F]{4}\\b-[0-9a-fA-F]{12}";

export interface PhotoOwner {
  table: PhotoTable;
  id: string;
}

/** `objectId` is Cloud Storage's: bucket, path and generation, with a slash between them. */
export function photoOwnerOfObject(objectId: string, bucket: string): PhotoOwner | null {
  const photoObjectId = new RegExp(
    `^${bucket.replace(/\./g, "\\.")}\\/(?<table>${photoTables.join("|")})\\/(?<id>${UUID_PATTERN})\\/\\d+$`,
  );
  const { table, id } = objectId.match(photoObjectId)?.groups ?? {};

  return table && id ? { table: table as PhotoTable, id } : null;
}

import { HasuraRefusal } from "../../platform/hasura/hasura_data_or_throw";
import { deletePhotoFile } from "../data/photo_files";
import { photoOwnerNotFound, updatePhotoTime } from "../data/photos";
import { PhotoTable } from "../domain/photo_table";

export async function deletePhotoAndClearItsTime(path: string): Promise<void> {
  await deletePhotoFile(path);

  const [table, id] = path.split("/") as [PhotoTable, string];

  try {
    await updatePhotoTime(table, id, null);
  } catch (e) {
    console.error(e);

    throw e instanceof HasuraRefusal ? photoOwnerNotFound(table, id, e.graphqlErrors) : e;
  }
}

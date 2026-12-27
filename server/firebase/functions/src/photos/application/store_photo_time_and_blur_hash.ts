import { encode } from "blurhash";
import * as sharp from "sharp";
import { downloadPhotoFile } from "../data/photo_files";
import { updatePhotoBlurHash, updatePhotoTime } from "../data/photos";
import { PhotoOwner } from "../domain/photo_object";

const BLUR_HASH_COMPONENTS_PER_SIDE = 5;
const LONGEST_SIDE_HASHED_PX = 32;

export async function storePhotoTimeAndBlurHash(
  { table, id }: PhotoOwner,
  { path, uploadedAt }: { path: string; uploadedAt: Date },
): Promise<void> {
  await updatePhotoTime(table, id, uploadedAt);
  await updatePhotoBlurHash(table, id, await blurHashOf(await downloadPhotoFile(path)));
}

async function blurHashOf(image: Buffer): Promise<string> {
  const { data: pixels, info: { width, height } } = await sharp.default(image)
    .resize({ width: LONGEST_SIDE_HASHED_PX, height: LONGEST_SIDE_HASHED_PX, fit: "inside" })
    .raw()
    .ensureAlpha()
    .toBuffer({ resolveWithObject: true });

  console.log(`Image Size ${width}x${height}`);

  return encode(
    new Uint8ClampedArray(pixels),
    width,
    height,
    BLUR_HASH_COMPONENTS_PER_SIDE,
    BLUR_HASH_COMPONENTS_PER_SIDE,
  );
}

import { storageBucket } from "firebase-functions/params";
import { storage } from "firebase-functions/v2";
import { RESET_VALUE } from "firebase-functions/v2/options";
import { storePhotoTimeAndBlurHash } from "./application/store_photo_time_and_blur_hash";
import { photoOwnerOfObject } from "./domain/photo_object";

export const onPhotoUploaded = storage.onObjectFinalized(
  { bucket: storageBucket, maxInstances: RESET_VALUE },
  async ({ data: object }) => {
    const owner = photoOwnerOfObject(object.id, storageBucket.value());

    if (!owner) {
      console.log(`Object ${object.id} is no photo`);

      return;
    }

    try {
      await storePhotoTimeAndBlurHash(owner, { path: object.name, uploadedAt: new Date(object.updated!) });
    } catch (e) {
      console.error(e);
      throw e;
    }
  },
);

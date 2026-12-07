import { https } from "firebase-functions/v2";

export const sendKhenEtfiPushes = https.onRequest(
  (_req, res) => {
    res.status(200).send();
  },
);

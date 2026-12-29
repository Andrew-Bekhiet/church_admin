import { CallableRequest, HttpsError } from "firebase-functions/v2/https";
import { Refusal } from "../pure/refusal";

export function answeringRefusals<Data, Answer>(
  answer: (request: CallableRequest<Data>) => Promise<Answer>,
): (request: CallableRequest<Data>) => Promise<Answer> {
  return async (request) => {
    try {
      return await answer(request);
    } catch (e) {
      if (!(e instanceof Refusal)) throw e;

      console.error(e);
      throw new HttpsError(e.code, e.message, e.details);
    }
  };
}

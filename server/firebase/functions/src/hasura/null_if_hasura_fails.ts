/** Only for a caller that answers one generic error, or goes on without the value, whatever the reason. */
export async function nullIfHasuraFails<T>(request: Promise<T>): Promise<T | null> {
  try {
    return await request;
  } catch (e) {
    console.error(e);

    return null;
  }
}

import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";

export async function isStudyYearDefined(order: number): Promise<boolean> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiStudyYearDefined($order: smallint!) {
          studyYearsByPk(order: $order) {
            order
          }
        }
      `,
      variables: { order },
      operationName: "khenEtfiStudyYearDefined",
    }),
  );

  return data["studyYearsByPk"] != null;
}

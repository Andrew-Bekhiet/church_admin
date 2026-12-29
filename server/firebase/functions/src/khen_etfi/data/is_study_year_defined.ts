import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";

export async function isStudyYearDefined(order: number): Promise<boolean> {
  const data = await hasuraDataOrThrow({
    query: `
      query khenEtfiStudyYearDefined($order: smallint!) {
        studyYearsByPk(order: $order) {
          order
        }
      }
    `,
    variables: { order },
    operationName: "khenEtfiStudyYearDefined",
  });

  return data["studyYearsByPk"] != null;
}

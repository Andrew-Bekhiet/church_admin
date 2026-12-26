import { type Feature, type FileContent } from "write-excel-file/node";

export interface LiveCount {
  formula: string;
  result: number;
}

/**
 * Phone previews show a formula's stored result instead of calculating it, and
 * write-excel-file stores none.
 */
export function cachedFormulaResults(
  liveCountsBySheetIndex: LiveCount[][],
): Feature<FileContent | string> {
  const resultByFormula = liveCountsBySheetIndex.map((liveCounts) =>
    new Map(liveCounts.map(({ formula, result }) => [`<f>${formula}</f>`, result]))
  );

  return {
    files: {
      transform: {
        "xl/worksheets/sheet{id}.xml": {
          transformElementContent: (tag, content, _index, _options, { sheetIndex }) => {
            const result = tag === "c" && content !== null
              ? resultByFormula[sheetIndex]?.get(content)
              : undefined;

            return result === undefined ? content : `${content}<v>${result}</v>`;
          },
        },
      },
    },
  };
}

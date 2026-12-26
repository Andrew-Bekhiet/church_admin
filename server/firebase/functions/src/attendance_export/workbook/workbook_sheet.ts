import { type Feature, type FileContent, type Sheet } from "write-excel-file/node";
import {
  appendMarkupInsideElement,
  findElement,
  insertElementMarkupAccordingToOrderOfSiblings,
  sanitizeTextContent,
} from "write-excel-file/utility";

export interface LiveCount {
  formula: string;
  result: number;
}

export interface SheetLink {
  /** The cells that open the sheet, such as "A2:E2". */
  range: string;
  targetSheet: string;
}

export interface WorkbookSheet {
  sheet: Sheet<FileContent> & { sheet: string };
  liveCounts?: LiveCount[];
  links?: SheetLink[];
  headerRowsRepeatedOnEachPage?: number;
  /** Percent; a sheet without one is scaled to the width of a single page. */
  printScale?: number;
}

export const PERSONS_SHEET = "المخدومين";
export const SERVANTS_SHEET = "الخدام";
export const LOG_SHEET = "سجل الحضور";

type WorkbookFeature = Feature<FileContent | string>;

/** The library sets margins and A4 only for a sheet with an orientation, and its types forget portrait. */
export const PORTRAIT = "portrait" as "landscape";

const SHEET_FILE = "xl/worksheets/sheet{id}.xml";

/** Phone previews show a formula's stored result instead of calculating it, and the library stores none. */
export function cachedFormulaResults(sheets: WorkbookSheet[]): WorkbookFeature {
  const resultByFormula = sheets.map(({ liveCounts = [] }) =>
    new Map(liveCounts.map(({ formula, result }) => [`<f>${formula}</f>`, result]))
  );

  return {
    files: {
      transform: {
        [SHEET_FILE]: {
          transformElementContent: (tag, content, _index, _options, { sheetIndex }) => {
            const result = tag === "c" && content !== null
              ? resultByFormula[sheetIndex].get(content)
              : undefined;

            return result === undefined ? content : `${content}<v>${result}</v>`;
          },
        },
      },
    },
  };
}

/** Without a reading order, viewers lay out "6:05 م" and "2 أكتوبر 2026" left to right, back to front. */
export const rightToLeftText: WorkbookFeature = {
  files: {
    transform: {
      "xl/styles.xml": {
        transform: (xml) =>
          xml.replace(/<alignment /g, "<alignment readingOrder=\"2\" "),
      },
    },
  },
};

/**
 * The library always marks the bottom-right pane active. A sheet that freezes rows alone has no such pane,
 * and a right-to-left one then opens stuck away from its first columns.
 */
export const activePaneBelowFrozenRows: WorkbookFeature = {
  files: {
    transform: {
      [SHEET_FILE]: {
        transform: (xml) =>
          xml.replace(
            / xSplit="0"( topLeftCell="[A-Z]+\d+") activePane="bottomRight"/,
            "$1 activePane=\"bottomLeft\"",
          ),
      },
    },
  },
};

/** Real links instead of the HYPERLINK function, which some viewers show as plain text. */
export function linksToOtherSheets(sheets: WorkbookSheet[]): WorkbookFeature {
  return {
    files: {
      transform: {
        [SHEET_FILE]: {
          transform: (xml, _options, { sheetIndex }) => {
            const { links = [] } = sheets[sheetIndex];
            if (links.length === 0) return xml;

            const markup = links.map(({ range, targetSheet }) =>
              `<hyperlink ref="${range}" location="${sanitizeTextContent(`'${targetSheet}'!A1`)}"/>`
            );

            return insertElementMarkupAccordingToOrderOfSiblings(
              xml,
              SHEET_FILE,
              "worksheet",
              `<hyperlinks>${markup.join("")}</hyperlinks>`,
            );
          },
        },
      },
    },
  };
}

export function pageScaling(sheets: WorkbookSheet[]): WorkbookFeature {
  return {
    files: {
      transform: {
        [SHEET_FILE]: {
          transform: (xml, _options, { sheetIndex }) => {
            const { printScale } = sheets[sheetIndex];

            return printScale === undefined
              ? insertElementMarkupAccordingToOrderOfSiblings(
                xml.replace("<pageSetup ", "<pageSetup fitToWidth=\"1\" fitToHeight=\"0\" "),
                SHEET_FILE,
                "worksheet",
                "<sheetPr><pageSetUpPr fitToPage=\"1\"/></sheetPr>",
              )
              : xml.replace("<pageSetup ", `<pageSetup scale="${printScale}" `);
          },
        },
      },
    },
  };
}

export function headersRepeatedOnEachPage(sheets: WorkbookSheet[]): WorkbookFeature {
  const printTitles = sheets.map((
    { sheet: { sheet: name }, headerRowsRepeatedOnEachPage: rowsCount },
    sheetIndex,
  ) =>
    rowsCount === undefined ? "" : `<definedName name="_xlnm.Print_Titles" localSheetId="${sheetIndex}">${
      sanitizeTextContent(`'${name}'!$A:$A,'${name}'!$1:$${rowsCount}`)
    }</definedName>`
  );

  return {
    files: {
      transform: {
        "xl/workbook.xml": {
          transform: (xml) =>
            appendMarkupInsideElement(
              xml,
              findElement(xml, "definedNames")!,
              printTitles.join(""),
            ),
        },
      },
    },
  };
}

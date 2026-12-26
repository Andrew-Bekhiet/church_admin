import { type Feature, type FileContent } from "write-excel-file/node";
import {
  appendMarkupInsideElement,
  findElement,
  getSelfClosingTagMarkup,
  insertElementMarkupAccordingToOrderOfSiblings,
  sanitizeTextContent,
} from "write-excel-file/utility";

const A4 = 9;
const SHEET_FILE = "xl/worksheets/sheet{id}.xml";
const WORKBOOK_FILE = "xl/workbook.xml";

export interface PrintLayout {
  orientation: "portrait" | "landscape";
  /** Percent; a sheet without one is scaled to the width of a single page. */
  scale?: number;
  repeatedRowsCount?: number;
  repeatsFirstColumn?: boolean;
}

export interface PrintedSheet {
  sheetName: string;
  printLayout: PrintLayout;
}

export function printLayouts(
  sheets: PrintedSheet[],
): Feature<FileContent | string> {
  return {
    files: {
      transform: {
        [SHEET_FILE]: {
          transform: (xml, _options, { sheetIndex }) =>
            withPageSetup(xml, sheets[sheetIndex].printLayout),
        },
        [WORKBOOK_FILE]: {
          transform: (xml) =>
            withDefinedNames(xml, sheets.map(repeatedTitlesMarkup).join("")),
        },
      },
    },
  };
}

function withPageSetup(xml: string, { orientation, scale }: PrintLayout): string {
  const isFittedToPageWidth = scale === undefined;
  const xmlWithPageSetup = insertElementMarkupAccordingToOrderOfSiblings(
    xml,
    SHEET_FILE,
    "worksheet",
    getSelfClosingTagMarkup("pageSetup", {
      paperSize: A4,
      orientation,
      ...(isFittedToPageWidth ? { fitToWidth: 1, fitToHeight: 0 } : { scale }),
    }),
  );

  return isFittedToPageWidth
    ? insertElementMarkupAccordingToOrderOfSiblings(
      xmlWithPageSetup,
      SHEET_FILE,
      "worksheet",
      "<sheetPr><pageSetUpPr fitToPage=\"1\"/></sheetPr>",
    )
    : xmlWithPageSetup;
}

function withDefinedNames(xml: string, markup: string): string {
  const definedNames = findElement(xml, "definedNames");

  return definedNames
    ? appendMarkupInsideElement(xml, definedNames, markup)
    : insertElementMarkupAccordingToOrderOfSiblings(
      xml,
      WORKBOOK_FILE,
      "workbook",
      `<definedNames>${markup}</definedNames>`,
    );
}

function repeatedTitlesMarkup(
  { sheetName, printLayout: { repeatedRowsCount, repeatsFirstColumn } }: PrintedSheet,
  sheetIndex: number,
): string {
  if (!repeatedRowsCount) return "";

  const repeatedRanges = [
    ...(repeatsFirstColumn ? [`'${sheetName}'!$A:$A`] : []),
    `'${sheetName}'!$1:$${repeatedRowsCount}`,
  ].join(",");

  return `<definedName name="_xlnm.Print_Titles" localSheetId="${sheetIndex}">${
    sanitizeTextContent(repeatedRanges)
  }</definedName>`;
}

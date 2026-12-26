import { type Feature, type FileContent } from "write-excel-file/node";

/** Without a reading order, viewers lay out "6:05 م" and "2 أكتوبر 2026" left to right, back to front. */
export const rightToLeftText: Feature<FileContent | string> = {
  files: {
    transform: {
      "xl/styles.xml": {
        transform: (xml) =>
          xml.replace(/<alignment /g, "<alignment readingOrder=\"2\" "),
      },
    },
  },
};

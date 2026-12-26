import { type CellObject, type Row } from "write-excel-file/node";
import { COMMUNION } from "../domain/attendance_wording";

export const DAY_FORMAT = "[$-C01]d mmmm yyyy";
export const DAY_WITH_WEEKDAY_FORMAT = "[$-C01]dddd d mmmm yyyy";
export const TIME_FORMAT = "[$-C01]h:mm AM/PM";
/** A communion is the number 1 shown as a check mark, so a live count can tell it from "-". */
export const COMMUNION_FORMAT = `"${COMMUNION}"`;
export const DAY_AND_TIME_FORMAT = "[$-C01]d mmmm yyyy h:mm AM/PM";

export const BAND_FILL = "#EEF2F7";
export const HEADER_FILL = "#D9E1EC";
export const PRESENT_FILL = "#E3F1E4";
export const HIDDEN_FILL = "#E6E6E6";
export const MUTED_TEXT = "#595F69";
export const LINK_TEXT = "#0B57A4";

const LINE = "#BFC5CE";
const STRONG_LINE = "#5F6772";

export const DEFAULT_ROW_HEIGHT = 20;

export const BODY_CELL = {
  align: "center",
  alignVertical: "center",
  borderColor: LINE,
  borderStyle: "thin",
  height: DEFAULT_ROW_HEIGHT,
} as const satisfies CellObject;

export const WRAPPED_TEXT = {
  align: "right",
  indent: 1,
  wrap: true,
} as const satisfies CellObject;

export const BAND_CELL = {
  ...BODY_CELL,
  backgroundColor: BAND_FILL,
  fontWeight: "bold",
} as const satisfies CellObject;

export const HEADER_CELL = {
  ...BODY_CELL,
  backgroundColor: HEADER_FILL,
  fontWeight: "bold",
  wrap: true,
} as const satisfies CellObject;

export const LINK_CELL = {
  ...BODY_CELL,
  backgroundColor: BAND_FILL,
  textColor: LINK_TEXT,
  textDecoration: { underline: true },
  fontSize: 13,
  fontWeight: "bold",
  height: 28,
} as const satisfies CellObject;

export const LAST_HEADER_ROW_CELL = {
  ...HEADER_CELL,
  bottomBorderColor: STRONG_LINE,
  bottomBorderStyle: "medium",
} as const satisfies CellObject;

export const FIRST_CELL_OF_DAY = {
  leftBorderColor: STRONG_LINE,
  leftBorderStyle: "medium",
} as const satisfies CellObject;

export function mergedCell(cell: CellObject, columnSpan: number): Row {
  const coveredCells = Array.from({ length: columnSpan - 1 }, () => null);

  return [{ ...cell, columnSpan } as CellObject, ...coveredCells];
}

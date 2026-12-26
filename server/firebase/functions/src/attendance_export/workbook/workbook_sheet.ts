import { type FileContent, type Sheet } from "write-excel-file/node";
import { type LiveCount } from "./cached_formula_results";
import { type PrintLayout } from "./print_layout";

export interface WorkbookSheet {
  sheet: Sheet<FileContent> & { sheet: string };
  liveCounts: LiveCount[];
  printLayout: PrintLayout;
}

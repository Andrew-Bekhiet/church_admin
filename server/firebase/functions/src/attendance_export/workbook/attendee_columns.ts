import { type Attendee } from "../domain/attendance_report";

export interface Column {
  header: string;
  width: number;
}

export interface IdentityColumn<T extends Attendee> extends Column {
  textOf: (attendee: T) => string;
  isWrapped?: boolean;
}

export interface AttendeeColumns<T extends Attendee> {
  identity: IdentityColumn<T>[];
  totals: Column[];
  ofEachDay: Column[];
  daysCount: number;
  headerRowsCount: number;
}

const TOTALS: Column[] = [
  { header: "أيام الحضور", width: 10 },
  { header: "نسبة الحضور", width: 10 },
  { header: "أيام التناول", width: 10 },
];
const NARROWEST_NAME = 24;
const WIDEST_NAME = 30;

export function attendeeColumnsOf<T extends Attendee>(
  attendees: T[],
  columnsAfterName: IdentityColumn<T>[],
  daysCount: number,
): AttendeeColumns<T> {
  const identity = [nameColumnFitting(attendees), ...columnsAfterName];

  if (daysCount === 1) {
    return {
      identity,
      totals: [],
      ofEachDay: [
        { header: "وقت الحضور", width: 14 },
        { header: "التناول", width: 11 },
      ],
      daysCount,
      headerRowsCount: 2,
    };
  }

  return {
    identity,
    totals: TOTALS,
    ofEachDay: [
      { header: "الحضور", width: 10.5 },
      { header: "التناول", width: 8.5 },
    ],
    daysCount,
    headerRowsCount: 3,
  };
}

export function firstDayColumnIndexIn<T extends Attendee>({
  identity,
  totals,
}: AttendeeColumns<T>): number {
  return identity.length + totals.length;
}

export function allColumnsOf<T extends Attendee>({
  identity,
  totals,
  ofEachDay,
  daysCount,
}: AttendeeColumns<T>): Column[] {
  return [
    ...identity,
    ...totals,
    ...Array.from({ length: daysCount }, () => ofEachDay).flat(),
  ];
}

function nameColumnFitting<T extends Attendee>(attendees: T[]): IdentityColumn<T> {
  const longestName = Math.max(0, ...attendees.map(({ name }) => name.length));

  return {
    header: "الاسم",
    width: Math.min(WIDEST_NAME, Math.max(NARROWEST_NAME, longestName + 3)),
    textOf: ({ name }) => name,
    isWrapped: true,
  };
}

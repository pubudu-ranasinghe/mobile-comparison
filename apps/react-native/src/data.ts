export type Entry = {
  id: number;
  cents: number;
  cat: number;
  note: string;
  date: string; // local date, YYYY-MM-DD
  minute: number; // minutes after midnight
};

export const CATEGORIES = [
  { name: 'Food', color: '#E8833A', notes: ['Lunch', 'Groceries', 'Coffee'] },
  { name: 'Transport', color: '#3B82C4', notes: ['Train ticket', 'Fuel', 'Taxi'] },
  { name: 'Shopping', color: '#B45BC9', notes: ['Clothes', 'Books', 'Gift'] },
  { name: 'Home', color: '#2F9E6E', notes: ['Supplies', 'Electricity', 'Internet'] },
  { name: 'Fun', color: '#D9507A', notes: ['Cinema', 'Concert', 'Games'] },
  { name: 'Health', color: '#1F9EA8', notes: ['Pharmacy', 'Gym', 'Dentist'] },
];

export const MAX_CENTS = 9999999;
const WEEKDAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

const pad = (n: number) => (n < 10 ? `0${n}` : `${n}`);

export const isoDate = (d: Date) =>
  `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;

/** Noon avoids daylight saving edges when stepping whole days. */
export function daysBefore(today: string, n: number): Date {
  const [y, m, d] = today.split('-').map(Number);
  return new Date(y, m - 1, d - n, 12);
}

export function money(cents: number): string {
  const whole = String(Math.floor(cents / 100)).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  return `$${whole}.${pad(cents % 100)}`;
}

export const clock = (minute: number) =>
  `${pad(Math.floor(minute / 60))}:${pad(minute % 60)}`;

export function dayLabel(date: string, today: string): string {
  if (date === today) {
    return 'Today';
  }
  if (date === isoDate(daysBefore(today, 1))) {
    return 'Yesterday';
  }
  const d = daysBefore(date, 0);
  return `${WEEKDAYS[d.getDay()]} ${d.getDate()} ${MONTHS[d.getMonth()]}`;
}

/** Newest first: date, then minute, then id. */
export function compare(a: Entry, b: Entry): number {
  if (a.date !== b.date) {
    return a.date < b.date ? 1 : -1;
  }
  return b.minute - a.minute || b.id - a.id;
}

export function seed(count: number, today: string): Entry[] {
  let x = 2027;
  const next = () => {
    x ^= x << 13;
    x ^= x >>> 17;
    x ^= x << 5;
    return x >>> 0;
  };
  const entries: Entry[] = [];
  let date = today;
  for (let i = 0; i < count; i++) {
    const cat = next() % 6;
    const cents = 100 + (next() % 4900);
    const note = CATEGORIES[cat].notes[next() % 3];
    if (i % 12 === 0) {
      date = isoDate(daysBefore(today, i / 12));
    }
    entries.push({ id: i + 1, cents, cat, note, date, minute: 1320 - (i % 12) * 75 });
  }
  return entries.sort(compare);
}

/** Day totals from 6 days ago to today. */
export function week(entries: Entry[], today: string) {
  const days = [6, 5, 4, 3, 2, 1, 0].map(n => {
    const d = daysBefore(today, n);
    return { date: isoDate(d), initial: WEEKDAYS[d.getDay()][0], cents: 0 };
  });
  const byDate = new Map(days.map(d => [d.date, d]));
  for (const e of entries) {
    const day = byDate.get(e.date);
    if (day) {
      day.cents += e.cents;
    }
  }
  return days;
}

export function parse(text: string | null): Entry[] | null {
  if (text === null) {
    return null;
  }
  try {
    const file = JSON.parse(text);
    const valid =
      file.version === 1 &&
      Array.isArray(file.entries) &&
      file.entries.every(
        (e: Entry) =>
          typeof e.id === 'number' &&
          typeof e.cents === 'number' &&
          typeof e.date === 'string' &&
          typeof e.minute === 'number' &&
          typeof e.note === 'string' &&
          CATEGORIES[e.cat] !== undefined,
      );
    return valid ? (file.entries as Entry[]).sort(compare) : null;
  } catch {
    return null;
  }
}

export const serialize = (entries: Entry[]) => JSON.stringify({ version: 1, entries });

export type ListItem =
  | { type: 'header'; key: string; date: string }
  | { type: 'row'; key: string; entry: Entry };

export function toItems(entries: Entry[]): ListItem[] {
  const items: ListItem[] = [];
  let date = '';
  for (const entry of entries) {
    if (entry.date !== date) {
      date = entry.date;
      items.push({ type: 'header', key: date, date });
    }
    items.push({ type: 'row', key: String(entry.id), entry });
  }
  return items;
}

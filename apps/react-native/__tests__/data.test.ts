import { money, parse, seed, serialize, toItems, week } from '../src/data';

const today = '2027-01-01';
const sum = (entries: { cents: number }[]) => entries.reduce((a, e) => a + e.cents, 0);

// The check values from design/pocket-spec.md, section 6.
test('seed matches the shared spec', () => {
  const entries = seed(1000, today);
  const days = week(entries, today).map(d => d.cents);

  expect(days).toEqual([23385, 36022, 31904, 26429, 29774, 24459, 34359]);
  expect(money(sum(days.map(cents => ({ cents }))))).toBe('$2,063.32');
  expect(sum(entries)).toBe(2512248);
  expect(sum(seed(10000, today))).toBe(25456973);
  expect(entries[0]).toMatchObject({ id: 1, cents: 1590, cat: 5, date: today, minute: 1320 });
});

test('file round trip, and bad files are rejected', () => {
  const entries = seed(24, today);
  expect(parse(serialize(entries))).toEqual(entries);
  expect(parse(null)).toBeNull();
  expect(parse('{')).toBeNull();
  expect(parse('{"version":2,"entries":[]}')).toBeNull();
});

test('groups by day', () => {
  expect(toItems(seed(24, today)).map(i => i.type).filter(t => t === 'header')).toHaveLength(2);
});

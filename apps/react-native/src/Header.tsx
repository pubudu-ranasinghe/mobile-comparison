import { memo, useEffect, useState } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import Animated, {
  useAnimatedReaction,
  useAnimatedStyle,
  useSharedValue,
  withSpring,
} from 'react-native-reanimated';
import { scheduleOnRN } from 'react-native-worklets';
import { money, week } from './data';
import { SPRING, Theme } from './theme';

const CHART_HEIGHT = 96;

type Props = {
  days: ReturnType<typeof week>;
  top: number;
  theme: Theme;
  onReseed: () => void;
};

/** The 7-day total, counting to each new value. */
function Total({ cents, color }: { cents: number; color: string }) {
  const value = useSharedValue(cents);
  const [shown, setShown] = useState(cents);

  useEffect(() => {
    value.value = withSpring(cents, { ...SPRING, overshootClamping: true });
  }, [cents, value]);

  useAnimatedReaction(
    () => Math.round(value.value),
    (next, previous) => {
      if (next !== previous) {
        scheduleOnRN(setShown, next);
      }
    },
  );

  return <Text style={[styles.total, { color }]}>{money(shown)}</Text>;
}

function Bar({ height, color }: { height: number; color: string }) {
  const h = useSharedValue(0);

  useEffect(() => {
    h.value = withSpring(height, SPRING);
  }, [height, h]);

  const style = useAnimatedStyle(() => ({ height: Math.max(0, h.value) }));
  return <Animated.View style={[styles.bar, { backgroundColor: color }, style]} />;
}

export const Header = memo(function Header({ days, top, theme, onReseed }: Props) {
  const total = days.reduce((a, d) => a + d.cents, 0);
  const largest = Math.max(...days.map(d => d.cents));

  return (
    <View style={{ paddingTop: top + 16 }}>
      <Pressable onLongPress={onReseed}>
        <Text style={[styles.title, { color: theme.text }]}>Pocket</Text>
      </Pressable>
      <Text style={[styles.caption, { color: theme.secondary }]}>Last 7 days</Text>
      <Total cents={total} color={theme.text} />
      <View style={styles.chart}>
        {days.map((day, i) => (
          <View key={day.date} style={styles.column}>
            <View style={styles.track}>
              <Bar
                height={largest > 0 ? Math.max(4, (day.cents / largest) * CHART_HEIGHT) : 4}
                color={i === days.length - 1 ? theme.accent : theme.barIdle}
              />
            </View>
            <Text style={[styles.initial, { color: theme.secondary }]}>{day.initial}</Text>
          </View>
        ))}
      </View>
    </View>
  );
});

const styles = StyleSheet.create({
  title: { fontSize: 28, fontWeight: 'bold', marginBottom: 12 },
  caption: { fontSize: 13 },
  total: { fontSize: 40, fontWeight: 'bold', fontVariant: ['tabular-nums'] },
  chart: { flexDirection: 'row', gap: 8, marginTop: 16 },
  column: { flex: 1, alignItems: 'stretch', gap: 6 },
  track: { height: CHART_HEIGHT, justifyContent: 'flex-end' },
  bar: { borderRadius: 6 },
  initial: { fontSize: 11, textAlign: 'center' },
});

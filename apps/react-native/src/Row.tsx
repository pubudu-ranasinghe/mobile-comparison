import { memo, useLayoutEffect, useMemo } from 'react';
import { StyleSheet, Text, useWindowDimensions, View } from 'react-native';
import { GestureDetector, usePanGesture } from 'react-native-gesture-handler';
import Animated, {
  useAnimatedStyle,
  useSharedValue,
  withSpring,
} from 'react-native-reanimated';
import { scheduleOnRN } from 'react-native-worklets';
import { CATEGORIES, clock, Entry, money } from './data';
import { SPRING, Theme } from './theme';

export const ROW_HEIGHT = 64;

type Props = {
  entry: Entry;
  theme: Theme;
  isNew: boolean;
  onDelete: (id: number) => void;
};

export const Row = memo(function Row({ entry, theme, isNew, onDelete }: Props) {
  const { width } = useWindowDimensions();
  const x = useSharedValue(0);
  const opacity = useSharedValue(1);
  const { id } = entry;
  const category = CATEGORIES[entry.cat];

  // The list recycles this component, so put it back to rest for each entry.
  useLayoutEffect(() => {
    x.value = 0;
    if (isNew) {
      opacity.value = 0;
      opacity.value = withSpring(1, SPRING);
    } else {
      opacity.value = 1;
    }
  }, [id, isNew, x, opacity]);

  const config = useMemo(
    () => ({
      // Only leftward drags claim the touch; vertical drags scroll the list.
      activeOffsetX: -12,
      failOffsetY: [-12, 12] as [number, number],
      onUpdate: (e: { translationX: number }) => {
        'worklet';
        x.value = Math.min(0, e.translationX);
      },
      onDeactivate: (e: { canceled: boolean }) => {
        'worklet';
        if (!e.canceled && -x.value > width * 0.4) {
          x.value = withSpring(-width, { ...SPRING, overshootClamping: true }, done => {
            if (done) {
              scheduleOnRN(onDelete, id);
            }
          });
        } else {
          x.value = withSpring(0, SPRING);
        }
      },
    }),
    [id, width, onDelete, x],
  );
  const pan = usePanGesture(config);

  const slide = useAnimatedStyle(() => ({ transform: [{ translateX: x.value }] }));
  const behind = useAnimatedStyle(() => ({ opacity: x.value < 0 ? 1 : 0 }));
  const fade = useAnimatedStyle(() => ({ opacity: opacity.value }));

  return (
    <Animated.View style={[styles.frame, fade]}>
      <Animated.View style={[styles.behind, { backgroundColor: theme.danger }, behind]}>
        <Text style={styles.delete}>Delete</Text>
      </Animated.View>
      <GestureDetector gesture={pan}>
        <Animated.View style={[styles.row, { backgroundColor: theme.background }, slide]}>
          <View style={[styles.circle, { backgroundColor: category.color }]}>
            <Text style={styles.letter}>{category.name[0]}</Text>
          </View>
          <View style={styles.middle}>
            <Text numberOfLines={1} style={[styles.note, { color: theme.text }]}>
              {entry.note}
            </Text>
            <Text style={[styles.meta, { color: theme.secondary }]}>
              {category.name} · {clock(entry.minute)}
            </Text>
          </View>
          <Text style={[styles.amount, { color: theme.text }]}>{money(entry.cents)}</Text>
        </Animated.View>
      </GestureDetector>
    </Animated.View>
  );
});

const styles = StyleSheet.create({
  frame: { height: ROW_HEIGHT, marginHorizontal: -20 },
  behind: {
    ...StyleSheet.absoluteFill,
    alignItems: 'flex-end',
    justifyContent: 'center',
    paddingRight: 20,
  },
  delete: { color: '#FFFFFF', fontSize: 16, fontWeight: '600' },
  row: { flex: 1, flexDirection: 'row', alignItems: 'center', paddingHorizontal: 20 },
  circle: {
    width: 40,
    height: 40,
    borderRadius: 20,
    alignItems: 'center',
    justifyContent: 'center',
  },
  letter: { color: '#FFFFFF', fontSize: 17, fontWeight: 'bold' },
  middle: { flex: 1, marginHorizontal: 12 },
  note: { fontSize: 16 },
  meta: { fontSize: 13 },
  amount: { fontSize: 16, fontWeight: '600', fontVariant: ['tabular-nums'] },
});

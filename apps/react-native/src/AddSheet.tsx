import { useEffect, useState } from 'react';
import { BackHandler, Pressable, StyleSheet, Text, View } from 'react-native';
import Animated, {
  useAnimatedStyle,
  useSharedValue,
  withSpring,
} from 'react-native-reanimated';
import { scheduleOnRN } from 'react-native-worklets';
import { CATEGORIES, MAX_CENTS, money } from './data';
import { SPRING, Theme } from './theme';

const KEYS = [
  ['1', '2', '3'],
  ['4', '5', '6'],
  ['7', '8', '9'],
  ['00', '0', '⌫'],
];
// Extra sheet below the screen edge, so the spring's overshoot shows no gap.
const OVERHANG = 40;

function press(cents: number, key: string): number {
  if (key === '⌫') {
    return Math.floor(cents / 10);
  }
  const next = key === '00' ? cents * 100 : cents * 10 + Number(key);
  return next > MAX_CENTS ? cents : next;
}

type Props = {
  theme: Theme;
  bottom: number;
  onSave: (cents: number, cat: number) => void;
  onClosed: () => void;
};

export function AddSheet({ theme, bottom, onSave, onClosed }: Props) {
  const [cents, setCents] = useState(0);
  const [cat, setCat] = useState(0);
  const [closing, setClosing] = useState(false);
  const progress = useSharedValue(0);
  const height = useSharedValue(1000);

  useEffect(() => {
    if (closing) {
      progress.value = withSpring(0, { ...SPRING, overshootClamping: true }, done => {
        if (done) {
          scheduleOnRN(onClosed);
        }
      });
    } else {
      progress.value = withSpring(1, SPRING);
    }
  }, [closing, progress, onClosed]);

  useEffect(() => {
    const back = BackHandler.addEventListener('hardwareBackPress', () => {
      setClosing(true);
      return true;
    });
    return () => back.remove();
  }, []);

  const scrim = useAnimatedStyle(() => ({
    opacity: Math.min(1, Math.max(0, progress.value)),
  }));
  const slide = useAnimatedStyle(() => ({
    transform: [{ translateY: (1 - progress.value) * height.value }],
  }));

  return (
    <View style={styles.overlay} pointerEvents={closing ? 'none' : 'auto'}>
      <Animated.View style={[styles.scrim, scrim]}>
        <Pressable
          accessibilityLabel="Close"
          style={StyleSheet.absoluteFill}
          onPress={() => setClosing(true)}
        />
      </Animated.View>
      <Animated.View
        onLayout={e => {
          height.value = e.nativeEvent.layout.height;
        }}
        style={[
          styles.sheet,
          { backgroundColor: theme.surface, paddingBottom: 20 + bottom + OVERHANG },
          slide,
        ]}>
        <Text style={[styles.amount, { color: theme.text }]}>{money(cents)}</Text>

        <View style={styles.chips}>
          {[0, 3].map(start => (
            <View key={start} style={styles.line}>
              {CATEGORIES.slice(start, start + 3).map((category, i) => {
                const selected = cat === start + i;
                return (
                  <Pressable
                    key={category.name}
                    accessibilityState={{ selected }}
                    onPress={() => setCat(start + i)}
                    style={[
                      styles.chip,
                      { backgroundColor: selected ? category.color : theme.chip },
                    ]}>
                    <Text style={[styles.chipText, { color: selected ? '#FFFFFF' : theme.text }]}>
                      {category.name}
                    </Text>
                  </Pressable>
                );
              })}
            </View>
          ))}
        </View>

        {KEYS.map(line => (
          <View key={line[0]} style={styles.line}>
            {line.map(key => (
              <Pressable
                key={key}
                accessibilityRole="keyboardkey"
                onPress={() => setCents(c => press(c, key))}
                style={({ pressed }) => [styles.key, pressed && { backgroundColor: theme.chip }]}>
                <Text style={[styles.keyText, { color: theme.text }]}>{key}</Text>
              </Pressable>
            ))}
          </View>
        ))}

        <Pressable
          accessibilityRole="button"
          disabled={cents === 0}
          onPress={() => {
            onSave(cents, cat);
            setClosing(true);
          }}
          style={[styles.save, { backgroundColor: theme.accent, opacity: cents === 0 ? 0.4 : 1 }]}>
          <Text style={styles.saveText}>Save</Text>
        </Pressable>
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  overlay: { ...StyleSheet.absoluteFill, justifyContent: 'flex-end' },
  scrim: { ...StyleSheet.absoluteFill, backgroundColor: 'rgba(0,0,0,0.4)' },
  sheet: {
    borderTopLeftRadius: 28,
    borderTopRightRadius: 28,
    paddingTop: 20,
    paddingHorizontal: 20,
    marginBottom: -OVERHANG,
  },
  amount: {
    fontSize: 48,
    fontWeight: 'bold',
    textAlign: 'center',
    fontVariant: ['tabular-nums'],
  },
  chips: { gap: 8, marginVertical: 16 },
  line: { flexDirection: 'row', gap: 8 },
  chip: { flex: 1, height: 40, borderRadius: 20, alignItems: 'center', justifyContent: 'center' },
  chipText: { fontSize: 14, fontWeight: '600' },
  key: { flex: 1, height: 56, borderRadius: 16, alignItems: 'center', justifyContent: 'center' },
  keyText: { fontSize: 24, fontWeight: '500' },
  save: {
    height: 52,
    borderRadius: 16,
    marginTop: 12,
    alignItems: 'center',
    justifyContent: 'center',
  },
  saveText: { color: '#FFFFFF', fontSize: 17, fontWeight: '600' },
});

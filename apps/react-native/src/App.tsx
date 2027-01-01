import { FlashList, FlashListRef } from '@shopify/flash-list';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { AppState, LayoutAnimation, Pressable, StatusBar, StyleSheet, Text, View } from 'react-native';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';
import { SafeAreaProvider, useSafeAreaInsets } from 'react-native-safe-area-context';
import { AddSheet } from './AddSheet';
import {
  compare,
  dayLabel,
  Entry,
  isoDate,
  ListItem,
  parse,
  seed,
  serialize,
  toItems,
  week,
} from './data';
import { Header } from './Header';
import { Row } from './Row';
import NativePocket from './specs/NativePocket';
import { SPRING, Theme, useTheme } from './theme';

function today(): string {
  return isoDate(new Date());
}

/** Today's date, refreshed when the app comes back to the foreground. */
function useToday(): string {
  const [date, setDate] = useState(today);
  useEffect(() => {
    const sub = AppState.addEventListener('change', state => {
      if (state === 'active') {
        setDate(today());
      }
    });
    return () => sub.remove();
  }, []);
  return date;
}

function AddButton({ theme, bottom, right, onPress }: {
  theme: Theme;
  bottom: number;
  right: number;
  onPress: () => void;
}) {
  const scale = useSharedValue(1);
  const style = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));
  return (
    <Animated.View style={[styles.fab, { bottom: bottom + 20, right: right + 20 }, style]}>
      <Pressable
        accessibilityLabel="Add expense"
        accessibilityRole="button"
        onPressIn={() => {
          scale.value = withSpring(0.92, SPRING);
        }}
        onPressOut={() => {
          scale.value = withSpring(1, SPRING);
        }}
        onPress={onPress}
        style={[styles.fabFace, { backgroundColor: theme.accent }]}>
        <Text style={styles.plus}>+</Text>
      </Pressable>
    </Animated.View>
  );
}

function Pocket() {
  const theme = useTheme();
  const insets = useSafeAreaInsets();
  const date = useToday();
  const [entries, setEntries] = useState<Entry[] | null>(null);
  const [adding, setAdding] = useState(false);
  const [newId, setNewId] = useState(0);
  const list = useRef<FlashListRef<ListItem>>(null);
  const current = useRef<Entry[]>([]);
  const reported = useRef(false);

  const show = useCallback((next: Entry[]) => {
    current.current = next;
    setEntries(next);
  }, []);

  const save = useCallback(
    (next: Entry[]) => {
      show(next);
      NativePocket.write(serialize(next));
    },
    [show],
  );

  useEffect(() => {
    NativePocket.read().then(text => {
      const stored = parse(text);
      if (stored) {
        show(stored);
      } else {
        save(seed(1000, today()));
      }
    });
  }, [save, show]);

  const reseed = useCallback(() => {
    setNewId(0);
    save(seed(current.current.length >= 10000 ? 1000 : 10000, today()));
    list.current?.scrollToOffset({ offset: 0, animated: false });
  }, [save]);

  const add = useCallback(
    (cents: number, cat: number) => {
      const now = new Date();
      const entry: Entry = {
        id: current.current.reduce((max, e) => Math.max(max, e.id), 0) + 1,
        cents,
        cat,
        note: 'New expense',
        date: isoDate(now),
        minute: now.getHours() * 60 + now.getMinutes(),
      };
      setNewId(entry.id);
      save([...current.current, entry].sort(compare));
      list.current?.scrollToOffset({ offset: 0, animated: false });
    },
    [save],
  );

  const remove = useCallback(
    (id: number) => {
      // Lets the rows below slide up into the gap.
      list.current?.prepareForLayoutAnimationRender();
      LayoutAnimation.configureNext({
        duration: 350,
        update: { type: 'spring', springDamping: 0.8 },
      });
      save(current.current.filter(e => e.id !== id));
    },
    [save],
  );

  const items = useMemo(() => toItems(entries ?? []), [entries]);
  const days = useMemo(() => week(entries ?? [], date), [entries, date]);

  const renderItem = useCallback(
    ({ item }: { item: ListItem }) =>
      item.type === 'header' ? (
        <Text style={[styles.group, { color: theme.secondary }]}>{dayLabel(item.date, date)}</Text>
      ) : (
        <Row entry={item.entry} theme={theme} isNew={item.entry.id === newId} onDelete={remove} />
      ),
    [theme, date, newId, remove],
  );

  const ready = useCallback(() => {
    if (!reported.current) {
      reported.current = true;
      requestAnimationFrame(() => NativePocket.ready());
    }
  }, []);

  const closed = useCallback(() => setAdding(false), []);

  return (
    <View style={[styles.screen, { backgroundColor: theme.background }]}>
      <StatusBar
        barStyle={theme.dark ? 'light-content' : 'dark-content'}
      />
      {entries && (
        <FlashList
          ref={list}
          data={items}
          renderItem={renderItem}
          keyExtractor={item => item.key}
          getItemType={item => item.type}
          extraData={renderItem}
          maintainVisibleContentPosition={{ disabled: true }}
          onLoad={ready}
          ListHeaderComponent={
            <Header days={days} top={insets.top} theme={theme} onReseed={reseed} />
          }
          contentContainerStyle={{
            paddingLeft: insets.left + 20,
            paddingRight: insets.right + 20,
            paddingBottom: insets.bottom + 96,
          }}
        />
      )}
      <AddButton
        theme={theme}
        bottom={insets.bottom}
        right={insets.right}
        onPress={() => setAdding(true)}
      />
      {adding && (
        <AddSheet theme={theme} bottom={insets.bottom} onSave={add} onClosed={closed} />
      )}
    </View>
  );
}

export default function App() {
  return (
    <GestureHandlerRootView style={styles.screen}>
      <SafeAreaProvider>
        <Pocket />
      </SafeAreaProvider>
    </GestureHandlerRootView>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  group: { fontSize: 13, fontWeight: '600', paddingTop: 24, paddingBottom: 8 },
  fab: { position: 'absolute' },
  fabFace: {
    width: 56,
    height: 56,
    borderRadius: 28,
    alignItems: 'center',
    justifyContent: 'center',
    elevation: 4,
    boxShadow: '0 4px 12px rgba(0,0,0,0.2)',
  },
  plus: { color: '#FFFFFF', fontSize: 30, fontWeight: '400', marginTop: -2 },
});

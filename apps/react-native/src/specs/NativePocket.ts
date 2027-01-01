import type { TurboModule } from 'react-native';
import { TurboModuleRegistry } from 'react-native';

export interface Spec extends TurboModule {
  /** Contents of pocket.json, or null if it is missing or unreadable. */
  read(): Promise<string | null>;
  /** Replaces pocket.json atomically, off the main thread. */
  write(text: string): void;
  /** The first frame with the list is on screen. */
  ready(): void;
}

export default TurboModuleRegistry.getEnforcing<Spec>('NativePocket');

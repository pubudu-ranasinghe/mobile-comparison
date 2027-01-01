import { useColorScheme } from 'react-native';

const light = {
  dark: false,
  background: '#F7F6F3',
  surface: '#FFFFFF',
  text: '#161618',
  secondary: '#6E6E76',
  chip: '#ECEAE5',
  barIdle: '#D9D6CF',
  accent: '#4F5DFF',
  danger: '#E5484D',
};

const dark: typeof light = {
  dark: true,
  background: '#101012',
  surface: '#1C1C1F',
  text: '#F4F4F5',
  secondary: '#9A9AA3',
  chip: '#2A2A2F',
  barIdle: '#3A3A41',
  accent: '#7C86FF',
  danger: '#F2555A',
};

export type Theme = typeof light;

export const useTheme = (): Theme => (useColorScheme() === 'dark' ? dark : light);

/** The one spring: stiffness 300, damping ratio 0.8, mass 1. */
export const SPRING = { stiffness: 300, damping: 2 * 0.8 * Math.sqrt(300), mass: 1 };

module.exports = {
  presets: ['module:@react-native/babel-preset'],
  // Turns the animation and gesture callbacks into UI-thread worklets. Must stay last.
  plugins: ['react-native-worklets/plugin'],
};

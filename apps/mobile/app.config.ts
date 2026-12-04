import type { ExpoConfig, ConfigContext } from 'expo/config';
import { env } from './src/lib/env.ts';

const isProduction = env.EXPO_PUBLIC_APP_ENV === 'prod';

export default ({ config }: ConfigContext): ExpoConfig => ({
  ...config,
  name: isProduction ? 'HotFix' : 'HotFix Development',
  slug: 'hotfix',
  scheme: 'hotfix',
  version: '0.1.0',
  orientation: 'portrait',
  userInterfaceStyle: 'automatic',
  ios: {
    ...config.ios,
    supportsTablet: true,
    bundleIdentifier: isProduction
      ? 'com.hotfix.marketplace'
      : 'com.hotfix.marketplace.dev',
  },
  android: {
    ...config.android,
    package: isProduction
      ? 'com.hotfix.marketplace'
      : 'com.hotfix.marketplace.dev',
  },
  plugins: [
    'expo-router',
    'expo-secure-store',
    'expo-notifications',
    [
      'expo-location',
      {
        locationWhenInUsePermission:
          'Allow HotFix to find nearby service providers.',
      },
    ],
  ],
  extra: {
    ...config.extra,
    appEnvironment: env.EXPO_PUBLIC_APP_ENV,
  },
});

import { QueryClientProvider } from '@tanstack/react-query';
import { Stack } from 'expo-router';
import { AuthSessionProvider } from '../src/features/auth/auth-session-provider';
import { queryClient } from '../src/lib/query-client';

export default function RootLayout() {
  return (
    <AuthSessionProvider>
      <QueryClientProvider client={queryClient}>
        <Stack screenOptions={{ headerShown: false }} />
      </QueryClientProvider>
    </AuthSessionProvider>
  );
}

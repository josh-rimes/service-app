import { Redirect } from 'expo-router';
import { LoadingScreen } from '../src/components/LoadingScreen';
import { useAuthStore } from '../src/features/auth/auth-store';

export default function IndexRoute() {
  const isLoading = useAuthStore((state) => state.isLoading);
  const session = useAuthStore((state) => state.session);

  if (isLoading) {
    return <LoadingScreen />;
  }

  return <Redirect href={session ? '/(tabs)' : '/(auth)/sign-in'} />;
}

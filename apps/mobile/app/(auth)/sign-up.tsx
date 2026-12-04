import { Link } from 'expo-router';
import { Screen } from '../../src/components/Screen';

export default function SignUpScreen() {
  return (
    <Screen
      title="Create your account"
      description="Join HotFix to book and manage local services."
    >
      <Link href="/(auth)/sign-in">Already have an account? Sign in</Link>
    </Screen>
  );
}

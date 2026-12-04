import { Link } from 'expo-router';
import { Screen } from '../../src/components/Screen';

export default function SignInScreen() {
  return (
    <Screen
      title="Welcome to HotFix"
      description="Sign in to find trusted local service providers."
    >
      <Link href="/(auth)/sign-up">Create an account</Link>
    </Screen>
  );
}

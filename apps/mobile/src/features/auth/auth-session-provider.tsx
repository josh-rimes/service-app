import type { PropsWithChildren } from 'react';
import { useEffect } from 'react';
import { supabase } from '../../lib/supabase';
import { useAuthStore } from './auth-store';

export function AuthSessionProvider({ children }: PropsWithChildren) {
  const setIsLoading = useAuthStore((state) => state.setIsLoading);
  const setSession = useAuthStore((state) => state.setSession);

  useEffect(() => {
    if (!supabase) {
      setSession(null);
      setIsLoading(false);
      return;
    }

    let active = true;
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      if (active) {
        setSession(session);
        setIsLoading(false);
      }
    });

    void supabase.auth
      .getSession()
      .then(({ data, error }) => {
        if (!active) {
          return;
        }

        if (error) {
          console.error('Unable to restore the Supabase session.', error);
          setSession(null);
        } else {
          setSession(data.session);
        }
        setIsLoading(false);
      })
      .catch((error: unknown) => {
        console.error('Unable to restore the Supabase session.', error);
        if (active) {
          setIsLoading(false);
        }
      });

    return () => {
      active = false;
      subscription.unsubscribe();
    };
  }, [setIsLoading, setSession]);

  return children;
}

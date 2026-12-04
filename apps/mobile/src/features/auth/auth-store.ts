import type { Session } from '@supabase/supabase-js';
import { create } from 'zustand';

type AuthState = {
  isLoading: boolean;
  session: Session | null;
  setIsLoading: (isLoading: boolean) => void;
  setSession: (session: Session | null) => void;
};

export const useAuthStore = create<AuthState>((set) => ({
  isLoading: true,
  session: null,
  setIsLoading: (isLoading) => set({ isLoading }),
  setSession: (session) => set({ session }),
}));

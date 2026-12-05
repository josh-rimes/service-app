export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export type Database = {
  public: {
    Tables: {
      booking_evidence: {
        Row: {
          booking_id: string;
          caption: string | null;
          created_at: string;
          id: string;
          mime_type: string;
          storage_path: string;
          uploaded_by: string;
        };
        ComputedFields: never;
        Insert: {
          booking_id: string;
          caption?: string | null;
          created_at?: string;
          id?: string;
          mime_type: string;
          storage_path: string;
          uploaded_by: string;
        };
        Update: {
          booking_id?: string;
          caption?: string | null;
          created_at?: string;
          id?: string;
          mime_type?: string;
          storage_path?: string;
          uploaded_by?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'booking_evidence_booking_id_fkey';
            columns: ['booking_id'];
            isOneToOne: false;
            referencedRelation: 'bookings';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'booking_evidence_uploaded_by_fkey';
            columns: ['uploaded_by'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      booking_private_details: {
        Row: {
          access_instructions: string | null;
          address_line_1: string;
          address_line_2: string | null;
          booking_id: string;
          city: string;
          created_at: string;
          postal_code: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          access_instructions?: string | null;
          address_line_1: string;
          address_line_2?: string | null;
          booking_id: string;
          city: string;
          created_at?: string;
          postal_code: string;
          updated_at?: string;
        };
        Update: {
          access_instructions?: string | null;
          address_line_1?: string;
          address_line_2?: string | null;
          booking_id?: string;
          city?: string;
          created_at?: string;
          postal_code?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'booking_private_details_booking_id_fkey';
            columns: ['booking_id'];
            isOneToOne: true;
            referencedRelation: 'bookings';
            referencedColumns: ['id'];
          },
        ];
      };
      bookings: {
        Row: {
          agreed_amount_minor: number;
          agreed_scope: string;
          created_at: string;
          currency: string;
          customer_id: string;
          id: string;
          job_id: string;
          provider_id: string;
          quote_id: string;
          scheduled_at: string | null;
          status: Database['public']['Enums']['booking_status'];
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          agreed_amount_minor: number;
          agreed_scope: string;
          created_at?: string;
          currency: string;
          customer_id: string;
          id?: string;
          job_id: string;
          provider_id: string;
          quote_id: string;
          scheduled_at?: string | null;
          status?: Database['public']['Enums']['booking_status'];
          updated_at?: string;
        };
        Update: {
          agreed_amount_minor?: number;
          agreed_scope?: string;
          created_at?: string;
          currency?: string;
          customer_id?: string;
          id?: string;
          job_id?: string;
          provider_id?: string;
          quote_id?: string;
          scheduled_at?: string | null;
          status?: Database['public']['Enums']['booking_status'];
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'bookings_job_id_customer_id_fkey';
            columns: ['job_id', 'customer_id'];
            isOneToOne: false;
            referencedRelation: 'jobs';
            referencedColumns: ['id', 'customer_id'];
          },
          {
            foreignKeyName: 'bookings_quote_id_job_id_provider_id_fkey';
            columns: ['quote_id', 'job_id', 'provider_id'];
            isOneToOne: false;
            referencedRelation: 'quotes';
            referencedColumns: ['id', 'job_id', 'provider_id'];
          },
        ];
      };
      categories: {
        Row: {
          created_at: string;
          id: string;
          is_active: boolean;
          name: string;
          parent_id: string | null;
          slug: string;
          sort_order: number;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          id?: string;
          is_active?: boolean;
          name: string;
          parent_id?: string | null;
          slug: string;
          sort_order?: number;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          id?: string;
          is_active?: boolean;
          name?: string;
          parent_id?: string | null;
          slug?: string;
          sort_order?: number;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'categories_parent_id_fkey';
            columns: ['parent_id'];
            isOneToOne: false;
            referencedRelation: 'categories';
            referencedColumns: ['id'];
          },
        ];
      };
      conversations: {
        Row: {
          created_at: string;
          customer_id: string;
          id: string;
          job_id: string;
          provider_id: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          customer_id: string;
          id?: string;
          job_id: string;
          provider_id: string;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          customer_id?: string;
          id?: string;
          job_id?: string;
          provider_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'conversations_job_id_customer_id_fkey';
            columns: ['job_id', 'customer_id'];
            isOneToOne: false;
            referencedRelation: 'jobs';
            referencedColumns: ['id', 'customer_id'];
          },
          {
            foreignKeyName: 'conversations_provider_id_fkey';
            columns: ['provider_id'];
            isOneToOne: false;
            referencedRelation: 'provider_profiles';
            referencedColumns: ['user_id'];
          },
        ];
      };
      job_categories: {
        Row: {
          category_id: string;
          created_at: string;
          job_id: string;
        };
        ComputedFields: never;
        Insert: {
          category_id: string;
          created_at?: string;
          job_id: string;
        };
        Update: {
          category_id?: string;
          created_at?: string;
          job_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'job_categories_category_id_fkey';
            columns: ['category_id'];
            isOneToOne: false;
            referencedRelation: 'categories';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'job_categories_job_id_fkey';
            columns: ['job_id'];
            isOneToOne: false;
            referencedRelation: 'jobs';
            referencedColumns: ['id'];
          },
        ];
      };
      jobs: {
        Row: {
          created_at: string;
          customer_id: string;
          description: string;
          id: string;
          location: unknown;
          status: Database['public']['Enums']['job_status'];
          title: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          customer_id: string;
          description: string;
          id?: string;
          location?: unknown;
          status?: Database['public']['Enums']['job_status'];
          title: string;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          customer_id?: string;
          description?: string;
          id?: string;
          location?: unknown;
          status?: Database['public']['Enums']['job_status'];
          title?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'jobs_customer_id_fkey';
            columns: ['customer_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      messages: {
        Row: {
          attachment_path: string | null;
          body: string | null;
          conversation_id: string;
          created_at: string;
          id: string;
          read_at: string | null;
          sender_id: string;
        };
        ComputedFields: never;
        Insert: {
          attachment_path?: string | null;
          body?: string | null;
          conversation_id: string;
          created_at?: string;
          id?: string;
          read_at?: string | null;
          sender_id: string;
        };
        Update: {
          attachment_path?: string | null;
          body?: string | null;
          conversation_id?: string;
          created_at?: string;
          id?: string;
          read_at?: string | null;
          sender_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'messages_conversation_id_fkey';
            columns: ['conversation_id'];
            isOneToOne: false;
            referencedRelation: 'conversations';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'messages_sender_id_fkey';
            columns: ['sender_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      payments: {
        Row: {
          amount_minor: number;
          booking_id: string;
          completion_confirmed_at: string | null;
          created_at: string;
          currency: string;
          disputed_at: string | null;
          id: string;
          payment_intent_id: string | null;
          platform_fee_minor: number;
          release_after: string | null;
          status: Database['public']['Enums']['payment_status'];
          transfer_id: string | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          amount_minor: number;
          booking_id: string;
          completion_confirmed_at?: string | null;
          created_at?: string;
          currency: string;
          disputed_at?: string | null;
          id?: string;
          payment_intent_id?: string | null;
          platform_fee_minor?: number;
          release_after?: string | null;
          status?: Database['public']['Enums']['payment_status'];
          transfer_id?: string | null;
          updated_at?: string;
        };
        Update: {
          amount_minor?: number;
          booking_id?: string;
          completion_confirmed_at?: string | null;
          created_at?: string;
          currency?: string;
          disputed_at?: string | null;
          id?: string;
          payment_intent_id?: string | null;
          platform_fee_minor?: number;
          release_after?: string | null;
          status?: Database['public']['Enums']['payment_status'];
          transfer_id?: string | null;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'payments_booking_id_fkey';
            columns: ['booking_id'];
            isOneToOne: true;
            referencedRelation: 'bookings';
            referencedColumns: ['id'];
          },
        ];
      };
      profiles: {
        Row: {
          account_type: Database['public']['Enums']['account_type'];
          avatar_url: string | null;
          created_at: string;
          display_name: string;
          id: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          account_type: Database['public']['Enums']['account_type'];
          avatar_url?: string | null;
          created_at?: string;
          display_name: string;
          id: string;
          updated_at?: string;
        };
        Update: {
          account_type?: Database['public']['Enums']['account_type'];
          avatar_url?: string | null;
          created_at?: string;
          display_name?: string;
          id?: string;
          updated_at?: string;
        };
        Relationships: [];
      };
      provider_categories: {
        Row: {
          category_id: string;
          created_at: string;
          provider_id: string;
        };
        ComputedFields: never;
        Insert: {
          category_id: string;
          created_at?: string;
          provider_id: string;
        };
        Update: {
          category_id?: string;
          created_at?: string;
          provider_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'provider_categories_category_id_fkey';
            columns: ['category_id'];
            isOneToOne: false;
            referencedRelation: 'categories';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'provider_categories_provider_id_fkey';
            columns: ['provider_id'];
            isOneToOne: false;
            referencedRelation: 'provider_profiles';
            referencedColumns: ['user_id'];
          },
        ];
      };
      provider_profiles: {
        Row: {
          bio: string | null;
          business_name: string;
          created_at: string;
          is_active: boolean;
          service_location: unknown;
          service_radius_m: number | null;
          updated_at: string;
          user_id: string;
          verification_status: Database['public']['Enums']['provider_verification_status'];
        };
        ComputedFields: never;
        Insert: {
          bio?: string | null;
          business_name: string;
          created_at?: string;
          is_active?: boolean;
          service_location?: unknown;
          service_radius_m?: number | null;
          updated_at?: string;
          user_id: string;
          verification_status?: Database['public']['Enums']['provider_verification_status'];
        };
        Update: {
          bio?: string | null;
          business_name?: string;
          created_at?: string;
          is_active?: boolean;
          service_location?: unknown;
          service_radius_m?: number | null;
          updated_at?: string;
          user_id?: string;
          verification_status?: Database['public']['Enums']['provider_verification_status'];
        };
        Relationships: [
          {
            foreignKeyName: 'provider_profiles_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: true;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      quotes: {
        Row: {
          amount_minor: number;
          created_at: string;
          currency: string;
          expires_at: string | null;
          id: string;
          job_id: string;
          provider_id: string;
          scope: string;
          status: Database['public']['Enums']['quote_status'];
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          amount_minor: number;
          created_at?: string;
          currency: string;
          expires_at?: string | null;
          id?: string;
          job_id: string;
          provider_id: string;
          scope: string;
          status?: Database['public']['Enums']['quote_status'];
          updated_at?: string;
        };
        Update: {
          amount_minor?: number;
          created_at?: string;
          currency?: string;
          expires_at?: string | null;
          id?: string;
          job_id?: string;
          provider_id?: string;
          scope?: string;
          status?: Database['public']['Enums']['quote_status'];
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'quotes_job_id_fkey';
            columns: ['job_id'];
            isOneToOne: false;
            referencedRelation: 'jobs';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'quotes_provider_id_fkey';
            columns: ['provider_id'];
            isOneToOne: false;
            referencedRelation: 'provider_profiles';
            referencedColumns: ['user_id'];
          },
        ];
      };
      reviews: {
        Row: {
          body: string | null;
          booking_id: string;
          created_at: string;
          id: string;
          rating: number;
          reviewee_id: string;
          reviewer_id: string;
          status: Database['public']['Enums']['review_status'];
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          body?: string | null;
          booking_id: string;
          created_at?: string;
          id?: string;
          rating: number;
          reviewee_id: string;
          reviewer_id: string;
          status?: Database['public']['Enums']['review_status'];
          updated_at?: string;
        };
        Update: {
          body?: string | null;
          booking_id?: string;
          created_at?: string;
          id?: string;
          rating?: number;
          reviewee_id?: string;
          reviewer_id?: string;
          status?: Database['public']['Enums']['review_status'];
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'reviews_booking_id_fkey';
            columns: ['booking_id'];
            isOneToOne: false;
            referencedRelation: 'bookings';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'reviews_reviewee_id_fkey';
            columns: ['reviewee_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'reviews_reviewer_id_fkey';
            columns: ['reviewer_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
    };
    Views: {
      [_ in never]: never;
    };
    Functions: {
      accept_quote: { Args: { p_quote_id: string }; Returns: string };
      can_manage_job: { Args: { p_job_id: string }; Returns: boolean };
      can_read_job: { Args: { p_job_id: string }; Returns: boolean };
      cancel_booking: { Args: { p_booking_id: string }; Returns: undefined };
      cancel_job: { Args: { p_job_id: string }; Returns: undefined };
      coarsen_marketplace_location: {
        Args: { p_location: unknown };
        Returns: unknown;
      };
      confirm_booking_completion: {
        Args: { p_booking_id: string };
        Returns: undefined;
      };
      is_booking_completed: {
        Args: { p_booking_id: string };
        Returns: boolean;
      };
      is_booking_customer: {
        Args: { p_booking_id: string; p_user_id: string };
        Returns: boolean;
      };
      is_booking_participant: {
        Args: { p_booking_id: string };
        Returns: boolean;
      };
      is_booking_participant_user: {
        Args: { p_booking_id: string; p_user_id: string };
        Returns: boolean;
      };
      is_conversation_participant: {
        Args: { p_conversation_id: string };
        Returns: boolean;
      };
      is_customer: { Args: { p_user_id: string }; Returns: boolean };
      is_provider: { Args: { p_user_id: string }; Returns: boolean };
      publish_job: { Args: { p_job_id: string }; Returns: undefined };
      raise_booking_dispute: {
        Args: { p_booking_id: string };
        Returns: undefined;
      };
      start_booking: { Args: { p_booking_id: string }; Returns: undefined };
      withdraw_quote: { Args: { p_quote_id: string }; Returns: undefined };
    };
    Enums: {
      account_type: 'customer' | 'provider';
      booking_status:
        'confirmed' | 'in_progress' | 'completed' | 'cancelled' | 'disputed';
      job_status:
        | 'draft'
        | 'open'
        | 'quoted'
        | 'accepted'
        | 'in_progress'
        | 'completed'
        | 'cancelled'
        | 'expired';
      payment_status:
        | 'requires_payment'
        | 'processing'
        | 'held'
        | 'released'
        | 'failed'
        | 'requires_refund'
        | 'refunded'
        | 'disputed';
      provider_verification_status: 'pending' | 'verified' | 'rejected';
      quote_status:
        'pending' | 'accepted' | 'declined' | 'withdrawn' | 'expired';
      review_status: 'pending' | 'published' | 'hidden';
    };
    CompositeTypes: {
      [_ in never]: never;
    };
  };
};

type DatabaseWithoutInternals = Omit<Database, '__InternalSupabase'>;

type DefaultSchema = DatabaseWithoutInternals[Extract<
  keyof Database,
  'public'
>];

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema['Tables'] & DefaultSchema['Views'])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Views'])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Views'])[TableName] extends {
      Row: infer R;
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema['Tables'] &
        DefaultSchema['Views'])
    ? (DefaultSchema['Tables'] &
        DefaultSchema['Views'])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R;
      }
      ? R
      : never
    : never;

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema['Tables'] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables']
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'][TableName] extends {
      Insert: infer I;
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema['Tables']
    ? DefaultSchema['Tables'][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I;
      }
      ? I
      : never
    : never;

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema['Tables'] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables']
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'][TableName] extends {
      Update: infer U;
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema['Tables']
    ? DefaultSchema['Tables'][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U;
      }
      ? U
      : never
    : never;

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    keyof DefaultSchema['Enums'] | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions['schema']]['Enums']
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions['schema']]['Enums'][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema['Enums']
    ? DefaultSchema['Enums'][DefaultSchemaEnumNameOrOptions]
    : never;

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema['CompositeTypes']
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions['schema']]['CompositeTypes']
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions['schema']]['CompositeTypes'][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema['CompositeTypes']
    ? DefaultSchema['CompositeTypes'][PublicCompositeTypeNameOrOptions]
    : never;

export const Constants = {
  public: {
    Enums: {
      account_type: ['customer', 'provider'],
      booking_status: [
        'confirmed',
        'in_progress',
        'completed',
        'cancelled',
        'disputed',
      ],
      job_status: [
        'draft',
        'open',
        'quoted',
        'accepted',
        'in_progress',
        'completed',
        'cancelled',
        'expired',
      ],
      payment_status: [
        'requires_payment',
        'processing',
        'held',
        'released',
        'failed',
        'requires_refund',
        'refunded',
        'disputed',
      ],
      provider_verification_status: ['pending', 'verified', 'rejected'],
      quote_status: ['pending', 'accepted', 'declined', 'withdrawn', 'expired'],
      review_status: ['pending', 'published', 'hidden'],
    },
  },
} as const;

export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.1"
  }
  public: {
    Tables: {
      audit_logs: {
        Row: {
          action: string
          actor_id: string | null
          created_at: string
          details: Json | null
          id: string
          record_id: string | null
          table_name: string
        }
        ComputedFields: never
        Insert: {
          action: string
          actor_id?: string | null
          created_at?: string
          details?: Json | null
          id?: string
          record_id?: string | null
          table_name: string
        }
        Update: {
          action?: string
          actor_id?: string | null
          created_at?: string
          details?: Json | null
          id?: string
          record_id?: string | null
          table_name?: string
        }
        Relationships: []
      }
      business_categories: {
        Row: {
          id: string
          name: string
          slug: string
        }
        ComputedFields: never
        Insert: {
          id?: string
          name: string
          slug: string
        }
        Update: {
          id?: string
          name?: string
          slug?: string
        }
        Relationships: []
      }
      business_enquiries: {
        Row: {
          business_id: string
          created_at: string
          id: string
          kind: string
          message: string
          sender_id: string | null
        }
        ComputedFields: never
        Insert: {
          business_id: string
          created_at?: string
          id?: string
          kind?: string
          message: string
          sender_id?: string | null
        }
        Update: {
          business_id?: string
          created_at?: string
          id?: string
          kind?: string
          message?: string
          sender_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "business_enquiries_business_id_fkey"
            columns: ["business_id"]
            isOneToOne: false
            referencedRelation: "businesses"
            referencedColumns: ["id"]
          },
        ]
      }
      businesses: {
        Row: {
          address: string | null
          category_id: string | null
          community_id: string | null
          created_at: string
          description: string | null
          email: string | null
          enquiry_count: number
          featured: boolean
          id: string
          is_demo: boolean
          lat: number | null
          lng: number | null
          name: string
          owner_id: string | null
          phone: string | null
          products: string | null
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          address?: string | null
          category_id?: string | null
          community_id?: string | null
          created_at?: string
          description?: string | null
          email?: string | null
          enquiry_count?: number
          featured?: boolean
          id?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          name: string
          owner_id?: string | null
          phone?: string | null
          products?: string | null
          status?: string
          updated_at?: string
        }
        Update: {
          address?: string | null
          category_id?: string | null
          community_id?: string | null
          created_at?: string
          description?: string | null
          email?: string | null
          enquiry_count?: number
          featured?: boolean
          id?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          name?: string
          owner_id?: string | null
          phone?: string | null
          products?: string | null
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "businesses_category_id_fkey"
            columns: ["category_id"]
            isOneToOne: false
            referencedRelation: "business_categories"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "businesses_community_id_fkey"
            columns: ["community_id"]
            isOneToOne: false
            referencedRelation: "communities"
            referencedColumns: ["id"]
          },
        ]
      }
      communities: {
        Row: {
          center_lat: number | null
          center_lng: number | null
          city: string | null
          country: string | null
          created_at: string
          id: string
          name: string
          region: string | null
        }
        ComputedFields: never
        Insert: {
          center_lat?: number | null
          center_lng?: number | null
          city?: string | null
          country?: string | null
          created_at?: string
          id?: string
          name: string
          region?: string | null
        }
        Update: {
          center_lat?: number | null
          center_lng?: number | null
          city?: string | null
          country?: string | null
          created_at?: string
          id?: string
          name?: string
          region?: string | null
        }
        Relationships: []
      }
      community_assets: {
        Row: {
          asset_type: string
          community_id: string | null
          created_at: string
          created_by: string | null
          description: string | null
          id: string
          is_demo: boolean
          lat: number | null
          lng: number | null
          name: string
          verified: boolean
        }
        ComputedFields: never
        Insert: {
          asset_type?: string
          community_id?: string | null
          created_at?: string
          created_by?: string | null
          description?: string | null
          id?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          name: string
          verified?: boolean
        }
        Update: {
          asset_type?: string
          community_id?: string | null
          created_at?: string
          created_by?: string | null
          description?: string | null
          id?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          name?: string
          verified?: boolean
        }
        Relationships: [
          {
            foreignKeyName: "community_assets_community_id_fkey"
            columns: ["community_id"]
            isOneToOne: false
            referencedRelation: "communities"
            referencedColumns: ["id"]
          },
        ]
      }
      community_events: {
        Row: {
          created_at: string
          created_by: string | null
          description: string | null
          event_date: string | null
          event_type: string
          id: string
          is_demo: boolean
          location: string | null
          organisation_id: string | null
          title: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          created_by?: string | null
          description?: string | null
          event_date?: string | null
          event_type?: string
          id?: string
          is_demo?: boolean
          location?: string | null
          organisation_id?: string | null
          title: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          description?: string | null
          event_date?: string | null
          event_type?: string
          id?: string
          is_demo?: boolean
          location?: string | null
          organisation_id?: string | null
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "community_events_organisation_id_fkey"
            columns: ["organisation_id"]
            isOneToOne: false
            referencedRelation: "organisations"
            referencedColumns: ["id"]
          },
        ]
      }
      community_reports: {
        Row: {
          assigned_to: string | null
          category: string
          community_id: string | null
          created_at: string
          description: string | null
          id: string
          is_demo: boolean
          is_public: boolean
          lat: number | null
          lng: number | null
          location_text: string | null
          priority: string
          reporter_id: string | null
          status: string
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          assigned_to?: string | null
          category?: string
          community_id?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_demo?: boolean
          is_public?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          priority?: string
          reporter_id?: string | null
          status?: string
          title: string
          updated_at?: string
        }
        Update: {
          assigned_to?: string | null
          category?: string
          community_id?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_demo?: boolean
          is_public?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          priority?: string
          reporter_id?: string | null
          status?: string
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "community_reports_community_id_fkey"
            columns: ["community_id"]
            isOneToOne: false
            referencedRelation: "communities"
            referencedColumns: ["id"]
          },
        ]
      }
      consultation_comments: {
        Row: {
          author_id: string
          author_name: string | null
          body: string
          consultation_id: string
          created_at: string
          hidden: boolean
          id: string
        }
        ComputedFields: never
        Insert: {
          author_id: string
          author_name?: string | null
          body: string
          consultation_id: string
          created_at?: string
          hidden?: boolean
          id?: string
        }
        Update: {
          author_id?: string
          author_name?: string | null
          body?: string
          consultation_id?: string
          created_at?: string
          hidden?: boolean
          id?: string
        }
        Relationships: [
          {
            foreignKeyName: "consultation_comments_consultation_id_fkey"
            columns: ["consultation_id"]
            isOneToOne: false
            referencedRelation: "consultations"
            referencedColumns: ["id"]
          },
        ]
      }
      consultations: {
        Row: {
          body: string | null
          created_at: string
          created_by: string | null
          id: string
          is_demo: boolean
          kind: string
          moderation: string
          options: string[]
          status: string
          title: string
        }
        ComputedFields: never
        Insert: {
          body?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          is_demo?: boolean
          kind?: string
          moderation?: string
          options?: string[]
          status?: string
          title: string
        }
        Update: {
          body?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          is_demo?: boolean
          kind?: string
          moderation?: string
          options?: string[]
          status?: string
          title?: string
        }
        Relationships: []
      }
      emergency_incidents: {
        Row: {
          created_at: string
          description: string | null
          dispatch_confirmed: boolean
          escalation_note: string | null
          id: string
          incident_type: string
          is_demo: boolean
          lat: number | null
          lng: number | null
          location_text: string | null
          reporter_id: string | null
          resolution_note: string | null
          responder_id: string | null
          status: string
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          description?: string | null
          dispatch_confirmed?: boolean
          escalation_note?: string | null
          id?: string
          incident_type?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          reporter_id?: string | null
          resolution_note?: string | null
          responder_id?: string | null
          status?: string
          title: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          description?: string | null
          dispatch_confirmed?: boolean
          escalation_note?: string | null
          id?: string
          incident_type?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          reporter_id?: string | null
          resolution_note?: string | null
          responder_id?: string | null
          status?: string
          title?: string
          updated_at?: string
        }
        Relationships: []
      }
      environmental_observations: {
        Row: {
          created_at: string
          id: string
          is_alert: boolean
          is_demo: boolean
          lat: number | null
          lng: number | null
          location_text: string | null
          methodology: string | null
          observation_type: string
          observed_at: string
          reported_by: string | null
          source: string
          title: string
          unit: string | null
          value: number | null
          verification: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          is_alert?: boolean
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          methodology?: string | null
          observation_type?: string
          observed_at?: string
          reported_by?: string | null
          source: string
          title: string
          unit?: string | null
          value?: number | null
          verification?: string
        }
        Update: {
          created_at?: string
          id?: string
          is_alert?: boolean
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          methodology?: string | null
          observation_type?: string
          observed_at?: string
          reported_by?: string | null
          source?: string
          title?: string
          unit?: string | null
          value?: number | null
          verification?: string
        }
        Relationships: []
      }
      funders: {
        Row: {
          contact_email: string | null
          created_at: string
          funder_type: string
          id: string
          is_demo: boolean
          name: string
          user_id: string | null
        }
        ComputedFields: never
        Insert: {
          contact_email?: string | null
          created_at?: string
          funder_type?: string
          id?: string
          is_demo?: boolean
          name: string
          user_id?: string | null
        }
        Update: {
          contact_email?: string | null
          created_at?: string
          funder_type?: string
          id?: string
          is_demo?: boolean
          name?: string
          user_id?: string | null
        }
        Relationships: []
      }
      funding_proposals: {
        Row: {
          amount_requested: number
          created_at: string
          id: string
          is_demo: boolean
          project_id: string | null
          status: string
          submitted_by: string | null
          summary: string | null
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          amount_requested?: number
          created_at?: string
          id?: string
          is_demo?: boolean
          project_id?: string | null
          status?: string
          submitted_by?: string | null
          summary?: string | null
          title: string
          updated_at?: string
        }
        Update: {
          amount_requested?: number
          created_at?: string
          id?: string
          is_demo?: boolean
          project_id?: string | null
          status?: string
          submitted_by?: string | null
          summary?: string | null
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "funding_proposals_project_id_fkey"
            columns: ["project_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id"]
          },
        ]
      }
      job_applications: {
        Row: {
          applicant_id: string
          applicant_name: string | null
          cover_note: string | null
          created_at: string
          cv_path: string | null
          id: string
          job_id: string
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          applicant_id: string
          applicant_name?: string | null
          cover_note?: string | null
          created_at?: string
          cv_path?: string | null
          id?: string
          job_id: string
          status?: string
          updated_at?: string
        }
        Update: {
          applicant_id?: string
          applicant_name?: string | null
          cover_note?: string | null
          created_at?: string
          cv_path?: string | null
          id?: string
          job_id?: string
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "job_applications_job_id_fkey"
            columns: ["job_id"]
            isOneToOne: false
            referencedRelation: "jobs"
            referencedColumns: ["id"]
          },
        ]
      }
      jobs: {
        Row: {
          category: string
          closing_date: string | null
          company: string
          created_at: string
          description: string | null
          employer_id: string | null
          id: string
          is_demo: boolean
          job_type: string
          location: string | null
          requirements: string | null
          salary: string | null
          status: string
          title: string
        }
        ComputedFields: never
        Insert: {
          category?: string
          closing_date?: string | null
          company: string
          created_at?: string
          description?: string | null
          employer_id?: string | null
          id?: string
          is_demo?: boolean
          job_type?: string
          location?: string | null
          requirements?: string | null
          salary?: string | null
          status?: string
          title: string
        }
        Update: {
          category?: string
          closing_date?: string | null
          company?: string
          created_at?: string
          description?: string | null
          employer_id?: string | null
          id?: string
          is_demo?: boolean
          job_type?: string
          location?: string | null
          requirements?: string | null
          salary?: string | null
          status?: string
          title?: string
        }
        Relationships: []
      }
      notification_preferences: {
        Row: {
          email: boolean
          environment: boolean
          funding: boolean
          in_app: boolean
          jobs: boolean
          reports: boolean
          sms: boolean
          updated_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          email?: boolean
          environment?: boolean
          funding?: boolean
          in_app?: boolean
          jobs?: boolean
          reports?: boolean
          sms?: boolean
          updated_at?: string
          user_id: string
        }
        Update: {
          email?: boolean
          environment?: boolean
          funding?: boolean
          in_app?: boolean
          jobs?: boolean
          reports?: boolean
          sms?: boolean
          updated_at?: string
          user_id?: string
        }
        Relationships: []
      }
      notifications: {
        Row: {
          body: string | null
          created_at: string
          id: string
          kind: string
          link: string | null
          read_at: string | null
          title: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          body?: string | null
          created_at?: string
          id?: string
          kind?: string
          link?: string | null
          read_at?: string | null
          title: string
          user_id: string
        }
        Update: {
          body?: string | null
          created_at?: string
          id?: string
          kind?: string
          link?: string | null
          read_at?: string | null
          title?: string
          user_id?: string
        }
        Relationships: []
      }
      organisations: {
        Row: {
          contact_email: string | null
          created_at: string
          description: string | null
          id: string
          is_demo: boolean
          lat: number | null
          lng: number | null
          name: string
          officer_id: string | null
          org_type: string
          phone: string | null
          programmes: string | null
          verified: boolean
        }
        ComputedFields: never
        Insert: {
          contact_email?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          name: string
          officer_id?: string | null
          org_type?: string
          phone?: string | null
          programmes?: string | null
          verified?: boolean
        }
        Update: {
          contact_email?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          name?: string
          officer_id?: string | null
          org_type?: string
          phone?: string | null
          programmes?: string | null
          verified?: boolean
        }
        Relationships: []
      }
      poll_votes: {
        Row: {
          consultation_id: string
          created_at: string
          id: string
          option_index: number
          user_id: string
        }
        ComputedFields: never
        Insert: {
          consultation_id: string
          created_at?: string
          id?: string
          option_index: number
          user_id: string
        }
        Update: {
          consultation_id?: string
          created_at?: string
          id?: string
          option_index?: number
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "poll_votes_consultation_id_fkey"
            columns: ["consultation_id"]
            isOneToOne: false
            referencedRelation: "consultations"
            referencedColumns: ["id"]
          },
        ]
      }
      procurement_opportunities: {
        Row: {
          award_rationale: string | null
          awarded_supplier_id: string | null
          budget_estimate: number | null
          category: string
          created_at: string
          created_by: string | null
          deadline: string | null
          description: string | null
          eligibility: string | null
          id: string
          is_demo: boolean
          location: string | null
          opp_type: string
          status: string
          title: string
        }
        ComputedFields: never
        Insert: {
          award_rationale?: string | null
          awarded_supplier_id?: string | null
          budget_estimate?: number | null
          category?: string
          created_at?: string
          created_by?: string | null
          deadline?: string | null
          description?: string | null
          eligibility?: string | null
          id?: string
          is_demo?: boolean
          location?: string | null
          opp_type?: string
          status?: string
          title: string
        }
        Update: {
          award_rationale?: string | null
          awarded_supplier_id?: string | null
          budget_estimate?: number | null
          category?: string
          created_at?: string
          created_by?: string | null
          deadline?: string | null
          description?: string | null
          eligibility?: string | null
          id?: string
          is_demo?: boolean
          location?: string | null
          opp_type?: string
          status?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "procurement_opportunities_awarded_supplier_id_fkey"
            columns: ["awarded_supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
        ]
      }
      profiles: {
        Row: {
          community_id: string | null
          created_at: string
          full_name: string | null
          id: string
          phone: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          community_id?: string | null
          created_at?: string
          full_name?: string | null
          id: string
          phone?: string | null
          updated_at?: string
        }
        Update: {
          community_id?: string | null
          created_at?: string
          full_name?: string | null
          id?: string
          phone?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "profiles_community_id_fkey"
            columns: ["community_id"]
            isOneToOne: false
            referencedRelation: "communities"
            referencedColumns: ["id"]
          },
        ]
      }
      project_funders: {
        Row: {
          funder_id: string
          project_id: string
        }
        ComputedFields: never
        Insert: {
          funder_id: string
          project_id: string
        }
        Update: {
          funder_id?: string
          project_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "project_funders_funder_id_fkey"
            columns: ["funder_id"]
            isOneToOne: false
            referencedRelation: "funders"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "project_funders_project_id_fkey"
            columns: ["project_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id"]
          },
        ]
      }
      project_milestones: {
        Row: {
          completed_at: string | null
          created_at: string
          due_date: string | null
          id: string
          project_id: string
          status: string
          title: string
        }
        ComputedFields: never
        Insert: {
          completed_at?: string | null
          created_at?: string
          due_date?: string | null
          id?: string
          project_id: string
          status?: string
          title: string
        }
        Update: {
          completed_at?: string | null
          created_at?: string
          due_date?: string | null
          id?: string
          project_id?: string
          status?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "project_milestones_project_id_fkey"
            columns: ["project_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id"]
          },
        ]
      }
      project_transactions: {
        Row: {
          amount: number
          created_at: string
          description: string | null
          funder_id: string | null
          id: string
          is_demo: boolean
          kind: string
          project_id: string
          recorded_by: string | null
          txn_date: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          created_at?: string
          description?: string | null
          funder_id?: string | null
          id?: string
          is_demo?: boolean
          kind: string
          project_id: string
          recorded_by?: string | null
          txn_date?: string
        }
        Update: {
          amount?: number
          created_at?: string
          description?: string | null
          funder_id?: string | null
          id?: string
          is_demo?: boolean
          kind?: string
          project_id?: string
          recorded_by?: string | null
          txn_date?: string
        }
        Relationships: [
          {
            foreignKeyName: "project_transactions_funder_id_fkey"
            columns: ["funder_id"]
            isOneToOne: false
            referencedRelation: "funders"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "project_transactions_project_id_fkey"
            columns: ["project_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id"]
          },
        ]
      }
      projects: {
        Row: {
          budget: number | null
          category: string
          community_id: string | null
          created_at: string
          description: string | null
          end_date: string | null
          id: string
          impact_summary: string | null
          is_demo: boolean
          lat: number | null
          lng: number | null
          location_text: string | null
          manager_id: string | null
          progress: number
          start_date: string | null
          status: string
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          budget?: number | null
          category?: string
          community_id?: string | null
          created_at?: string
          description?: string | null
          end_date?: string | null
          id?: string
          impact_summary?: string | null
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          manager_id?: string | null
          progress?: number
          start_date?: string | null
          status?: string
          title: string
          updated_at?: string
        }
        Update: {
          budget?: number | null
          category?: string
          community_id?: string | null
          created_at?: string
          description?: string | null
          end_date?: string | null
          id?: string
          impact_summary?: string | null
          is_demo?: boolean
          lat?: number | null
          lng?: number | null
          location_text?: string | null
          manager_id?: string | null
          progress?: number
          start_date?: string | null
          status?: string
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "projects_community_id_fkey"
            columns: ["community_id"]
            isOneToOne: false
            referencedRelation: "communities"
            referencedColumns: ["id"]
          },
        ]
      }
      quotations: {
        Row: {
          amount: number
          coi_declared: boolean
          coi_details: string | null
          created_at: string
          id: string
          notes: string | null
          opportunity_id: string
          status: string
          submitted_by: string
          supplier_id: string | null
        }
        ComputedFields: never
        Insert: {
          amount: number
          coi_declared?: boolean
          coi_details?: string | null
          created_at?: string
          id?: string
          notes?: string | null
          opportunity_id: string
          status?: string
          submitted_by: string
          supplier_id?: string | null
        }
        Update: {
          amount?: number
          coi_declared?: boolean
          coi_details?: string | null
          created_at?: string
          id?: string
          notes?: string | null
          opportunity_id?: string
          status?: string
          submitted_by?: string
          supplier_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "quotations_opportunity_id_fkey"
            columns: ["opportunity_id"]
            isOneToOne: false
            referencedRelation: "procurement_opportunities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "quotations_supplier_id_fkey"
            columns: ["supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
        ]
      }
      report_updates: {
        Row: {
          author_id: string | null
          created_at: string
          id: string
          note: string | null
          report_id: string
          status: string | null
        }
        ComputedFields: never
        Insert: {
          author_id?: string | null
          created_at?: string
          id?: string
          note?: string | null
          report_id: string
          status?: string | null
        }
        Update: {
          author_id?: string | null
          created_at?: string
          id?: string
          note?: string | null
          report_id?: string
          status?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "report_updates_report_id_fkey"
            columns: ["report_id"]
            isOneToOne: false
            referencedRelation: "community_reports"
            referencedColumns: ["id"]
          },
        ]
      }
      suppliers: {
        Row: {
          business_id: string | null
          category: string
          contact_email: string | null
          created_at: string
          description: string | null
          id: string
          is_demo: boolean
          name: string
          owner_id: string | null
          phone: string | null
          registration_number: string | null
          status: string
        }
        ComputedFields: never
        Insert: {
          business_id?: string | null
          category?: string
          contact_email?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_demo?: boolean
          name: string
          owner_id?: string | null
          phone?: string | null
          registration_number?: string | null
          status?: string
        }
        Update: {
          business_id?: string | null
          category?: string
          contact_email?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_demo?: boolean
          name?: string
          owner_id?: string | null
          phone?: string | null
          registration_number?: string | null
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "suppliers_business_id_fkey"
            columns: ["business_id"]
            isOneToOne: false
            referencedRelation: "businesses"
            referencedColumns: ["id"]
          },
        ]
      }
      training_courses: {
        Row: {
          capacity: number | null
          category: string
          created_at: string
          created_by: string | null
          description: string | null
          duration: string | null
          id: string
          is_demo: boolean
          location: string | null
          provider: string | null
          start_date: string | null
          title: string
        }
        ComputedFields: never
        Insert: {
          capacity?: number | null
          category?: string
          created_at?: string
          created_by?: string | null
          description?: string | null
          duration?: string | null
          id?: string
          is_demo?: boolean
          location?: string | null
          provider?: string | null
          start_date?: string | null
          title: string
        }
        Update: {
          capacity?: number | null
          category?: string
          created_at?: string
          created_by?: string | null
          description?: string | null
          duration?: string | null
          id?: string
          is_demo?: boolean
          location?: string | null
          provider?: string | null
          start_date?: string | null
          title?: string
        }
        Relationships: []
      }
      training_enrolments: {
        Row: {
          certificate_issued: boolean
          course_id: string
          created_at: string
          id: string
          participant_name: string | null
          sessions_attended: number
          status: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          certificate_issued?: boolean
          course_id: string
          created_at?: string
          id?: string
          participant_name?: string | null
          sessions_attended?: number
          status?: string
          user_id: string
        }
        Update: {
          certificate_issued?: boolean
          course_id?: string
          created_at?: string
          id?: string
          participant_name?: string | null
          sessions_attended?: number
          status?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "training_enrolments_course_id_fkey"
            columns: ["course_id"]
            isOneToOne: false
            referencedRelation: "training_courses"
            referencedColumns: ["id"]
          },
        ]
      }
      user_roles: {
        Row: {
          id: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        ComputedFields: never
        Insert: {
          id?: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        Update: {
          id?: string
          role?: Database["public"]["Enums"]["app_role"]
          user_id?: string
        }
        Relationships: []
      }
      welfare_referrals: {
        Row: {
          assigned_to: string | null
          created_at: string
          details: string | null
          id: string
          is_demo: boolean
          referral_type: string
          status: string
          submitted_by: string | null
          summary: string
        }
        ComputedFields: never
        Insert: {
          assigned_to?: string | null
          created_at?: string
          details?: string | null
          id?: string
          is_demo?: boolean
          referral_type?: string
          status?: string
          submitted_by?: string | null
          summary: string
        }
        Update: {
          assigned_to?: string | null
          created_at?: string
          details?: string | null
          id?: string
          is_demo?: boolean
          referral_type?: string
          status?: string
          submitted_by?: string | null
          summary?: string
        }
        Relationships: []
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      has_role: {
        Args: {
          _role: Database["public"]["Enums"]["app_role"]
          _user_id: string
        }
        Returns: boolean
      }
      is_admin: { Args: { _user_id: string }; Returns: boolean }
      is_coordinator: { Args: { _user_id: string }; Returns: boolean }
      is_project_funder: {
        Args: { _project_id: string; _uid: string }
        Returns: boolean
      }
      is_project_manager: {
        Args: { _project_id: string; _uid: string }
        Returns: boolean
      }
      is_staff: { Args: { _user_id: string }; Returns: boolean }
      notify_user: {
        Args: {
          _body: string
          _kind: string
          _link: string
          _title: string
          _uid: string
        }
        Returns: undefined
      }
      purge_demo_data: { Args: Record<PropertyKey, never>; Returns: number }
    }
    Enums: {
      app_role:
        | "super_admin"
        | "community_admin"
        | "community_manager"
        | "case_coordinator"
        | "business_owner"
        | "employer"
        | "project_manager"
        | "funder_viewer"
        | "org_officer"
        | "resident"
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {
      app_role: [
        "super_admin",
        "community_admin",
        "community_manager",
        "case_coordinator",
        "business_owner",
        "employer",
        "project_manager",
        "funder_viewer",
        "org_officer",
        "resident",
      ],
    },
  },
} as const

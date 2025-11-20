/**
 * TypeScript interfaces matching backend API schemas.
 */

export interface User {
  id: number;
  email: string;
  org_id: number;
  role: string;
}

export interface TokenResponse {
  access_token: string;
  token_type: string;
  user: User;
}

export interface LoginRequest {
  email: string;
  password: string;
}

export interface SignupRequest {
  email: string;
  password: string;
  org_name?: string;
}

export interface ActionItem {
  id: number;
  meeting_id: number;
  description: string;
  assignee_user_id: number | null;
  status: string;
  due_date: string | null;
  priority: string | null;
  created_at: string;
}

export interface Decision {
  id: number;
  meeting_id: number;
  description: string;
  created_at: string;
}

export interface Meeting {
  id: number;
  org_id: number;
  owner_user_id: number;
  title: string | null;
  summary: string | null;
  sentiment_label: string | null;
  sentiment_score: number | null;
  status: string;
  created_at: string;
  processed_at: string | null;
  action_items: ActionItem[];
  decisions: Decision[];
}

export interface MeetingListResponse {
  meetings: Meeting[];
  total: number;
  page: number;
  page_size: number;
}

export interface ActionItemUpdate {
  description?: string;
  assignee_user_id?: number | null;
  status?: string;
  due_date?: string | null;
  priority?: string | null;
}


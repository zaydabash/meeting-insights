/**
 * API client for communicating with the backend.
 */
import axios, { AxiosInstance, AxiosError } from 'axios';
import type {
  LoginRequest,
  SignupRequest,
  TokenResponse,
  User,
  Meeting,
  MeetingListResponse,
  ActionItemUpdate,
} from '../types/api';

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || '';

class ApiClient {
  private client: AxiosInstance;

  constructor() {
    this.client = axios.create({
      baseURL: API_BASE_URL,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    // Add auth token to requests
    this.client.interceptors.request.use((config) => {
      const token = this.getToken();
      if (token) {
        config.headers.Authorization = `Bearer ${token}`;
      }
      return config;
    });

    // Handle auth errors
    this.client.interceptors.response.use(
      (response) => response,
      (error: AxiosError) => {
        if (error.response?.status === 401) {
          this.clearToken();
          window.location.href = '/login';
        }
        return Promise.reject(error);
      }
    );
  }

  private getToken(): string | null {
    return localStorage.getItem('auth_token');
  }

  private setToken(token: string): void {
    localStorage.setItem('auth_token', token);
  }

  private clearToken(): void {
    localStorage.removeItem('auth_token');
  }

  async login(request: LoginRequest): Promise<TokenResponse> {
    const response = await this.client.post<TokenResponse>('/auth/login', request);
    this.setToken(response.data.access_token);
    return response.data;
  }

  async signup(request: SignupRequest): Promise<TokenResponse> {
    const response = await this.client.post<TokenResponse>('/auth/signup', request);
    this.setToken(response.data.access_token);
    return response.data;
  }

  async getCurrentUser(): Promise<User> {
    const response = await this.client.get<User>('/auth/me');
    return response.data;
  }

  async getMeetings(page: number = 1, pageSize: number = 20): Promise<MeetingListResponse> {
    const response = await this.client.get<MeetingListResponse>('/meetings', {
      params: { page, page_size: pageSize },
    });
    return response.data;
  }

  async getMeeting(id: number): Promise<Meeting> {
    const response = await this.client.get<Meeting>(`/meetings/${id}`);
    return response.data;
  }

  async updateActionItem(
    meetingId: number,
    itemId: number,
    update: ActionItemUpdate
  ): Promise<void> {
    await this.client.patch(`/meetings/${meetingId}/action-items/${itemId}`, update);
  }

  logout(): void {
    this.clearToken();
  }

  isAuthenticated(): boolean {
    return this.getToken() !== null;
  }
}

export const apiClient = new ApiClient();


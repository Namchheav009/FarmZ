import type { AxiosInstance } from 'axios';

export function createLiveAdminApi(client: AxiosInstance) {
  return {
    dashboard: () => client.get('/admin/dashboard'),
    users: (params?: Record<string, string>) => client.get('/admin/users', { params }),
    listings: (params?: Record<string, string>) => client.get('/admin/listings', { params }),
    reports: () => client.get('/admin/reports'),
  };
}

export const liveModeNotice = 'LIVE mode requires the configured Spring Boot API; it never falls back to demo data.';

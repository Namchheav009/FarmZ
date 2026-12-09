import axios from 'axios';

const baseURL = import.meta.env.VITE_API_BASE_URL;
export const adminApiClient = axios.create({ baseURL, timeout: 15000, headers: { 'Content-Type': 'application/json' } });
adminApiClient.interceptors.request.use((config) => {
  const token = sessionStorage.getItem('agrilink.admin.accessToken');
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});
let unauthorizedHandler: (() => void) | undefined;
export function setUnauthorizedHandler(handler: () => void) { unauthorizedHandler = handler; }
adminApiClient.interceptors.response.use(response => response, error => {
  if (error?.response?.status === 401 && sessionStorage.getItem('agrilink.admin.mode') === 'LIVE') unauthorizedHandler?.();
  return Promise.reject(error);
});
export function requireLiveApiUrl() {
  if (!baseURL) throw new Error('LIVE mode requires VITE_API_BASE_URL. No demo fallback is available.');
  return baseURL;
}

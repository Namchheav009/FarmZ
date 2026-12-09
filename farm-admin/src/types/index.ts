export type Section = 'Dashboard' | 'Users' | 'Produce listings' | 'Categories' | 'Units' | 'Orders' | 'Payments' | 'Reports' | 'Profile' | 'Settings';
export type Role = 'FARMER' | 'BUYER' | 'ADMIN';
export type OrderStatus = 'REQUESTED' | 'ACCEPTED' | 'DELIVERED' | 'REPORTED' | 'COMPLETED' | 'DECLINED';

export interface AdminUser { id: string; name: string; email: string; role: Role; status: 'ACTIVE' | 'INACTIVE'; location: string; }
export interface Listing { id: string; title: string; farmer: string; category: string; unit: string; price: number; stock: number; status: 'ACTIVE' | 'CLOSED' | 'PENDING'; }
export interface AdminOrder { id: string; buyer: string; product: string; amount: number; status: OrderStatus; paymentRef?: string; }
export interface Issue { id: string; subject: string; reporter: string; status: 'OPEN' | 'RESOLVED'; note: string; }
export interface CatalogItem { id: string; name: string; active: boolean; }
export interface DemoState { users: AdminUser[]; listings: Listing[]; orders: AdminOrder[]; issues: Issue[]; categories: CatalogItem[]; units: CatalogItem[]; }

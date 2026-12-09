import type { DemoState } from '../types';

export const initialDemoState: DemoState = {
  users: [
    { id: 'u1', name: 'Sokha Chan', email: 'sokha@example.test', role: 'FARMER', status: 'ACTIVE', location: 'Kandal' },
    { id: 'u2', name: 'Dara Vann', email: 'dara@example.test', role: 'FARMER', status: 'ACTIVE', location: 'Kampong Cham' },
    { id: 'u3', name: 'Maly Chea', email: 'maly@example.test', role: 'BUYER', status: 'ACTIVE', location: 'Phnom Penh' },
    { id: 'u4', name: 'Nita Long', email: 'nita@example.test', role: 'BUYER', status: 'INACTIVE', location: 'Battambang' },
  ],
  listings: [
    { id: 'l1', title: 'Organic vegetables', farmer: 'Sokha Farm', category: 'Vegetables', unit: 'kg', price: 2.4, stock: 120, status: 'ACTIVE' },
    { id: 'l2', title: 'Fresh tomatoes', farmer: 'Dara Farm', category: 'Vegetables', unit: 'kg', price: 1.8, stock: 80, status: 'PENDING' },
    { id: 'l3', title: 'Jasmine rice', farmer: 'Rice Community', category: 'Grains', unit: 'bag', price: 18, stock: 35, status: 'ACTIVE' },
  ],
  orders: [
    { id: 'AG-2026-0012', buyer: 'Maly Chea', product: 'Organic vegetables', amount: 48, status: 'DELIVERED' },
    { id: 'AG-2026-0011', buyer: 'Nita Long', product: 'Fresh tomatoes', amount: 72, status: 'REPORTED', paymentRef: 'TEST-KHQR-001' },
    { id: 'AG-2026-0008', buyer: 'Maly Chea', product: 'Jasmine rice', amount: 36, status: 'COMPLETED', paymentRef: 'TEST-KHQR-0008' },
  ],
  issues: [{ id: 'ISS-001', subject: 'Quantity confirmation review', reporter: 'Maly Chea', status: 'OPEN', note: '' }],
  categories: [{ id: 'c1', name: 'Vegetables', active: true }, { id: 'c2', name: 'Grains', active: true }],
  units: [{ id: 'kg', name: 'Kilogram (kg)', active: true }, { id: 'bag', name: 'Bag', active: true }],
};

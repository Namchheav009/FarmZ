import type { DemoState } from '../types';

export class DemoAdminStore {
  constructor(private state: DemoState) {}
  snapshot() { return this.state; }
  update(mutator: (state: DemoState) => void) { mutator(this.state); }
  toggleUser(id: string) { const user = this.state.users.find((item) => item.id === id); if (user) user.status = user.status === 'ACTIVE' ? 'INACTIVE' : 'ACTIVE'; }
  moderateListing(id: string, status: 'ACTIVE' | 'CLOSED') { const listing = this.state.listings.find((item) => item.id === id); if (listing) listing.status = status; }
  verifyPayment(id: string) { const order = this.state.orders.find((item) => item.id === id); if (order?.status === 'REPORTED') order.status = 'COMPLETED'; }
  resolveIssue(id: string, note: string) { const issue = this.state.issues.find((item) => item.id === id); if (issue) { issue.status = 'RESOLVED'; issue.note = note; } }
  addCatalog(kind: 'categories' | 'units', name: string) { if (name.trim()) this.state[kind].push({ id: `${kind}-${Date.now()}`, name: name.trim(), active: true }); }
}

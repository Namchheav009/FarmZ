import { ArrowRight, ClipboardList, CreditCard, Flag, RefreshCw, Sprout, Users } from 'lucide-react';
import type { ReactNode } from 'react';
import type { Section } from './types';

export type DashboardOrder = {
  id: string;
  buyer: string;
  detail: string;
  status: string;
  amount: number | null;
  currency: string;
  createdAt?: string;
};

type Queue = { label: string; count: number | undefined; section: Section; icon: ReactNode };
type Shortcut = { label: Section; icon: ReactNode };
type Props = {
  live: boolean;
  totals?: {
    users: number;
    farmers: number;
    buyers: number;
    listings: number;
    orders: number;
    completed: number;
    statuses: Record<string, number>;
  };
  verified?: { count: number; amounts: Record<string, number> };
  queues: Queue[];
  orders?: DashboardOrder[];
  shortcuts: Shortcut[];
  navigate: (section: Section) => void;
  refresh?: () => void;
  refreshing?: boolean;
  loading?: boolean;
  errors?: string[];
};

const number = new Intl.NumberFormat('en');
const date = new Intl.DateTimeFormat('en', {
  day: 'numeric', month: 'short', year: 'numeric', timeZone: 'Asia/Phnom_Penh',
});

function money(amount: number, currency: string) {
  return new Intl.NumberFormat('en', { style: 'currency', currency, currencyDisplay: 'code' }).format(amount);
}

function statusLabel(status: string, live: boolean) {
  if (status === 'REPORTED') return 'TEST payment reported';
  if (status === 'DELIVERED' && !live) return 'Awaiting payment';
  return status.toLowerCase().replace(/_/g, ' ').replace(/^./, first => first.toUpperCase());
}

export function AdminDashboard({
  live, totals, verified, queues, orders, shortcuts, navigate, refresh, refreshing, loading, errors = [],
}: Props) {
  const metrics = [
    { label: 'Users', value: totals?.users, detail: totals && `${number.format(totals.farmers)} farmers / ${number.format(totals.buyers)} buyers`, icon: <Users />, section: 'Users' },
    { label: 'Active listings', value: totals?.listings, detail: 'Produce available in the marketplace', icon: <Sprout />, section: 'Produce listings' },
    { label: 'Orders', value: totals?.orders, detail: totals && `${number.format(totals.completed)} completed`, icon: <ClipboardList />, section: 'Orders' },
    { label: 'Verified TEST payments', value: verified?.count, detail: verified && (Object.entries(verified.amounts).map(([currency, amount]) => money(amount, currency)).join(' / ') || 'No verified TEST payments'), icon: <CreditCard />, section: 'Payments' },
  ] as const;
  const statuses = Object.entries(totals?.statuses ?? {}).filter(([, count]) => count > 0)
    .sort(([left, a], [right, b]) => b - a || left.localeCompare(right));

  return <div className="dashboard">
    <header className="dashboard-intro">
      <div>
        <span className="dashboard-mode">{live ? 'LIVE API' : 'TEST / DEMO'}</span>
        <h1>Marketplace overview</h1>
        <p>Track orders, review issues, and monitor TEST payments.</p>
      </div>
      <div className="dashboard-actions">
        {refresh && <button type="button" className="dashboard-refresh" onClick={refresh} disabled={refreshing}>
          <RefreshCw size={16} aria-hidden="true" /> {refreshing ? 'Refreshing…' : 'Refresh data'}
        </button>}
        <button type="button" className="primary" onClick={() => navigate('Reports')}><Flag size={16} aria-hidden="true" /> Review reports</button>
      </div>
    </header>
    {loading && <p className="dashboard-empty" role="status">Loading marketplace data…</p>}
    {errors.length > 0 && <div className="dashboard-errors" role="status">{errors.map(error => <p key={error}>{error}</p>)}</div>}
    <div className="dashboard-metrics" aria-label="Marketplace totals">
      {metrics.map(metric => <button type="button" className="panel dashboard-metric" key={metric.label} onClick={() => navigate(metric.section)}>
        <span className="dashboard-metric-top"><span className="dashboard-icon">{metric.icon}</span><ArrowRight size={16} aria-hidden="true" /></span>
        <span>{metric.label}</span>
        <strong>{metric.value === undefined ? '—' : number.format(metric.value)}</strong>
        {metric.detail && <small>{metric.detail}</small>}
      </button>)}
    </div>
    <div className="dashboard-columns">
      <section className="panel dashboard-panel" aria-labelledby="dashboard-status">
        <div className="dashboard-panel-heading">
          <h2 id="dashboard-status">Order status</h2>
          <button type="button" className="dashboard-link" onClick={() => navigate('Orders')}>View orders <ArrowRight size={15} /></button>
        </div>
        {!totals ? <p className="dashboard-empty">{loading ? 'Loading order totals…' : 'Order totals are unavailable.'}</p> : statuses.length === 0 ?
          <p className="dashboard-empty">No orders yet.</p> :
          <ul className="dashboard-bars">{statuses.map(([status, count]) => <li key={status}>
            <div><span>{statusLabel(status, live)}</span><strong>{number.format(count)}</strong></div>
            <progress aria-label={statusLabel(status, live)} value={count} max={Math.max(totals.orders, count)} />
          </li>)}</ul>}
      </section>
      <section className="panel dashboard-panel" aria-labelledby="dashboard-queue">
        <div className="dashboard-panel-heading"><h2 id="dashboard-queue">Needs attention</h2></div>
        <ul className="dashboard-queues">{queues.map(queue => <li key={queue.label}>
          <button type="button" onClick={() => navigate(queue.section)}>
            <span className="dashboard-icon">{queue.icon}</span><span>{queue.label}</span>
            <strong aria-label={queue.count === undefined ? 'Unavailable' : undefined}>{queue.count === undefined ? '—' : number.format(queue.count)}</strong>
            <ArrowRight size={15} aria-hidden="true" />
          </button>
        </li>)}</ul>
      </section>
    </div>
    <section className="panel dashboard-panel" aria-labelledby="dashboard-recent">
      <div className="dashboard-panel-heading">
        <h2 id="dashboard-recent">Recent orders</h2>
        <button type="button" className="dashboard-link" onClick={() => navigate('Orders')}>View all <ArrowRight size={15} /></button>
      </div>
      {!orders?.length ? <p className="dashboard-empty">{orders ? 'No orders yet.' : loading ? 'Loading recent orders…' : 'Recent orders are unavailable.'}</p> :
        <div className="table-wrap"><table className="dashboard-table">
          <thead><tr><th scope="col">Order</th><th scope="col">Buyer</th><th scope="col">{live ? 'Farmer' : 'Produce'}</th><th scope="col">Total</th><th scope="col">Status</th>{live && <th scope="col">Created</th>}</tr></thead>
          <tbody>{orders.map(order => <tr key={order.id}>
            <td><strong title={order.id}>{live ? order.id.slice(0, 8) : order.id}</strong></td>
            <td>{order.buyer}</td><td>{order.detail}</td>
            <td>{order.amount === null ? '—' : money(order.amount, order.currency)}</td>
            <td><span className={`badge ${order.status === 'COMPLETED' ? 'success' : ['REPORTED', 'AWAITING_PAYMENT'].includes(order.status) ? 'warning' : 'info'}`}>{statusLabel(order.status, live)}</span></td>
            {live && <td>{order.createdAt ? date.format(new Date(order.createdAt)) : '—'}</td>}
          </tr>)}</tbody>
        </table></div>}
    </section>
    <section className="panel dashboard-panel" aria-labelledby="dashboard-shortcuts">
      <div className="dashboard-panel-heading"><h2 id="dashboard-shortcuts">Admin shortcuts</h2></div>
      <div className="dashboard-shortcuts">{shortcuts.map(shortcut => <button type="button" key={shortcut.label} onClick={() => navigate(shortcut.label)}>
        <span className="dashboard-icon">{shortcut.icon}</span>{shortcut.label}<ArrowRight size={15} aria-hidden="true" />
      </button>)}</div>
    </section>
  </div>;
}

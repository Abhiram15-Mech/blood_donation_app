<aside class="admin-sidebar">
  <h2>Administration</h2>
  <nav aria-label="Admin navigation">
    <a href="/admin" class="{{'active' if active_admin == 'overview' else ''}}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 13h6V4H4v9Zm0 7h6v-5H4v5Zm10 0h6v-9h-6v9Zm0-16v5h6V4h-6Z"/></svg> Overview</a>
    <a href="/admin/users" class="{{'active' if active_admin == 'users' else ''}}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="9" cy="8" r="3"/><path d="M3 20c0-3.3 2.7-5 6-5s6 1.7 6 5M17 11a3 3 0 1 0-1-5.8M21 20c0-2.4-1.3-4.2-3.5-4.8"/></svg> Users</a>
    <a href="/admin/donors" class="{{'active' if active_admin == 'donors' else ''}}"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg> Donors</a>
    <a href="/admin/donations" class="{{'active' if active_admin == 'donations' else ''}}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.8 5.6a5 5 0 0 0-7.1 0L12 7.3l-1.7-1.7a5 5 0 1 0-7.1 7.1l8.8 8.8 8.8-8.8a5 5 0 0 0 0-7.1Z"/></svg> Donations</a>
    <a href="/admin/blood-banks" class="{{'active' if active_admin == 'banks' else ''}}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 21V8l8-5 8 5v13M4 21h16M9 21v-6h6v6"/></svg> Blood banks</a>
    <a href="/admin/inventory" class="{{'active' if active_admin == 'inventory' else ''}}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 7h18v13H3zM3 7l2-4h14l2 4M9 11h6"/></svg> Inventory</a>
    <a href="/admin/requests" class="{{'active' if active_admin == 'requests' else ''}}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 3h9l5 5v13H6zM14 3v6h6M9 13h8M9 17h5"/></svg> Requests</a>
  </nav>
  <p class="sidebar-foot">Administrative actions are protected by server-side role checks.</p>
</aside>

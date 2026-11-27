% rebase("base", title="Admin dashboard — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container admin-shell">
  % include("_admin_nav", active_admin="overview")
  <div class="admin-main">
    <div class="page-head">
      <div>
        <span class="eyebrow">Administration</span>
        <h1>Management dashboard</h1>
        <p>Monitor users, inventory, requests and donations from one place.</p>
      </div>
    </div>

    <div class="stats admin-stats reveal">
      % for label, key in [("Total users", "users"), ("Donors", "donors"), ("Blood banks", "banks"), ("Total requests", "requests")]:
      <div class="stat-card"><span class="stat-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 20V9m5 11V4m5 16v-7m5 7V7"/></svg></span><strong data-counter="{{stats[key]}}">{{stats[key]}}</strong><span>{{label}}</span></div>
      % end
      % for label, key in [("Pending requests", "pending"), ("Completed donations", "donations"), ("Inventory units", "units"), ("Groups in stock", "groups")]:
      <div class="stat-card"><span class="stat-icon"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg></span><strong data-counter="{{stats[key]}}">{{stats[key]}}</strong><span>{{label}}</span></div>
      % end
    </div>

    <div class="content-grid">
      <section class="panel reveal">
        <div class="panel-head"><h2>Blood inventory overview</h2><a class="text-link" href="/admin/inventory">Manage →</a></div>
        <% max_units = max(inventory.values()) if inventory else 1 %>
        <div class="inventory-bars">
          % for group in blood_groups:
          <% units = inventory.get(group, 0) %>
          <div class="bar-row"><span>{{group}}</span><span class="bar-track"><span class="bar-fill" style="width:{{round(units / max_units * 100) if max_units else 0}}%"></span></span><span>{{units}}</span></div>
          % end
        </div>
      </section>

      <section class="panel reveal">
        <div class="panel-head"><h2>Recent registrations</h2><a class="text-link" href="/admin/users">View all →</a></div>
        % if recent_users:
        <div class="table-wrap"><table>
          <thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Joined</th></tr></thead>
          <tbody>
          % for person in recent_users:
            <tr><td>{{person['full_name']}}</td><td>{{person['email']}}</td><td><span class="badge {{'admin' if person['role'] == 'admin' else ''}}">{{person['role']}}</span></td><td>{{person['created_at'][:10] if person['created_at'] else '—'}}</td></tr>
          % end
          </tbody>
        </table></div>
        % else:
        <div class="empty">No registrations yet.</div>
        % end
      </section>
    </div>

    <section class="panel reveal" style="margin-top:20px">
      <div class="panel-head"><h2>Recent blood requests</h2><a class="text-link" href="/admin/requests">Manage requests →</a></div>
      % if requests:
      <div class="table-wrap"><table>
        <thead><tr><th>Patient</th><th>Group</th><th>Units</th><th>Requester</th><th>Priority</th><th>Status</th></tr></thead>
        <tbody>
        % for r in requests:
          <tr><td>{{r['patient_name']}}</td><td>{{r['blood_group']}}</td><td>{{r['units_required']}}</td><td>{{r['requester'] or '—'}}</td><td>{{r['emergency_level']}}</td><td><span class="badge {{'success' if r['status'] in ['Approved', 'Fulfilled'] else 'warning' if r['status'] == 'Pending' else 'danger'}}">{{r['status']}}</span></td></tr>
        % end
        </tbody>
      </table></div>
      % else:
      <div class="empty">No blood requests have been submitted yet.</div>
      % end
    </section>
  </div>
</div>

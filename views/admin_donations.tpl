% rebase("base", title="Admin donations — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container admin-shell">
  % include("_admin_nav", active_admin="donations")
  <div class="admin-main">
    <div class="page-head">
      <div><span class="eyebrow">Administration</span><h1>Donation records</h1><p>All recorded donations across registered blood banks.</p></div>
    </div>
    <section class="panel reveal">
      % if donations:
      <div class="table-wrap"><table>
        <thead><tr><th>Date</th><th>Donor</th><th>Group</th><th>Blood bank</th><th>Units</th><th>Status</th></tr></thead>
        <tbody>
        % for d in donations:
          <tr><td>{{d['donation_date']}}</td><td>{{d['donor_name'] or '—'}}</td><td>{{d['blood_group']}}</td><td>{{d['bank_name']}}</td><td>{{d['units_donated']}}</td><td><span class="badge success">{{d['status']}}</span></td></tr>
        % end
        </tbody>
      </table></div>
      % else:
      <div class="empty">No donation records found.</div>
      % end
    </section>
  </div>
</div>

% rebase("base", title="My requests — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-head">
    <div>
      <span class="eyebrow">My activity</span>
      <h1>Blood requests</h1>
      <p>Track every request you have submitted and its current status.</p>
    </div>
    <a class="btn btn-primary" href="/request-blood">New request</a>
  </div>

  <section class="panel reveal">
    % if requests:
    <div class="table-wrap"><table>
      <thead><tr><th>ID</th><th>Patient</th><th>Group</th><th>Units</th><th>Hospital</th><th>Priority</th><th>Submitted</th><th>Status</th></tr></thead>
      <tbody>
      % for r in requests:
        <tr>
          <td>#{{r['id']}}</td><td>{{r['patient_name']}}</td><td>{{r['blood_group']}}</td><td>{{r['units_required']}}</td>
          <td>{{r['hospital_name'] or '—'}}</td><td>{{r['emergency_level']}}</td><td>{{r['created_at'][:10] if r['created_at'] else '—'}}</td>
          <td><span class="badge {{'success' if r['status'] in ['Approved', 'Fulfilled'] else 'warning' if r['status'] == 'Pending' else 'danger'}}">{{r['status']}}</span></td>
        </tr>
      % end
      </tbody>
    </table></div>
    % else:
    <div class="empty"><p>You have not submitted any blood requests yet.</p><a class="btn btn-outline btn-sm" href="/request-blood">Request blood</a></div>
    % end
  </section>
</div>

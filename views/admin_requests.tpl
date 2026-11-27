% rebase("base", title="Admin requests — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container admin-shell">
  % include("_admin_nav", active_admin="requests")
  <div class="admin-main">
    <div class="page-head">
      <div><span class="eyebrow">Administration</span><h1>Blood requests</h1><p>Review requests and update their status.</p></div>
    </div>
    <section class="panel reveal">
      % if requests:
      <div class="table-wrap"><table>
        <thead><tr><th>Patient</th><th>Group</th><th>Units</th><th>Priority</th><th>Requester</th><th>Status</th><th>Action</th></tr></thead>
        <tbody>
        % for r in requests:
          <tr>
            <td>{{r['patient_name']}}</td><td>{{r['blood_group']}}</td><td>{{r['units_required']}}</td><td>{{r['emergency_level']}}</td>
            <td>{{r['requester'] or '—'}}</td>
            <td><span class="badge {{'success' if r['status'] in ['Approved', 'Fulfilled'] else 'warning' if r['status'] == 'Pending' else 'danger'}}">{{r['status']}}</span></td>
            <td>
              <form method="post" action="/admin/requests/status" class="inline-form">
                <input type="hidden" name="csrf_token" value="{{csrf_token}}">
                <input type="hidden" name="request_id" value="{{r['id']}}">
                <select name="status" aria-label="Status for request {{r['id']}}">
                  % for status in request_statuses:
                  <option value="{{status}}" {{'selected' if r['status'] == status else ''}}>{{status}}</option>
                  % end
                </select>
                <button class="btn btn-outline btn-sm" type="submit">Update</button>
              </form>
            </td>
          </tr>
        % end
        </tbody>
      </table></div>
      % else:
      <div class="empty">No blood requests found.</div>
      % end
    </section>
  </div>
</div>

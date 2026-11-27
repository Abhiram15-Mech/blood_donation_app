% rebase("base", title="Admin donors — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container admin-shell">
  % include("_admin_nav", active_admin="donors")
  <div class="admin-main">
    <div class="page-head">
      <div><span class="eyebrow">Administration</span><h1>Donors</h1><p>Registered donors and their availability.</p></div>
    </div>
    <section class="panel reveal">
      % if donors:
      <div class="table-wrap"><table>
        <thead><tr><th>Name</th><th>Blood</th><th>City</th><th>State</th><th>Availability</th><th>Contact</th></tr></thead>
        <tbody>
        % for donor in donors:
          <tr><td>{{donor['full_name'] or '—'}}</td><td>{{donor['blood_group']}}</td><td>{{donor['city'] or '—'}}</td><td>{{donor['state'] or '—'}}</td><td><span class="badge {{'success' if donor['availability_status'] == 'Available' else 'warning'}}">{{donor['availability_status']}}</span></td><td>{{donor['email'] or '—'}}</td></tr>
        % end
        </tbody>
      </table></div>
      % else:
      <div class="empty">No donors found.</div>
      % end
    </section>
  </div>
</div>

% rebase("base", title="Admin blood banks — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container admin-shell">
  % include("_admin_nav", active_admin="banks")
  <div class="admin-main">
    <div class="page-head">
      <div><span class="eyebrow">Administration</span><h1>Blood banks</h1><p>Registered blood bank directory.</p></div>
    </div>
    <section class="panel reveal">
      % if banks:
      <div class="table-wrap"><table>
        <thead><tr><th>Name</th><th>Registration</th><th>City</th><th>Phone</th><th>Email</th></tr></thead>
        <tbody>
        % for bank in banks:
          <tr><td>{{bank['name']}}</td><td>{{bank['registration_number'] or '—'}}</td><td>{{bank['city'] or '—'}}</td><td>{{bank['phone'] or '—'}}</td><td>{{bank['email'] or '—'}}</td></tr>
        % end
        </tbody>
      </table></div>
      % else:
      <div class="empty">No blood banks found.</div>
      % end
    </section>
  </div>
</div>

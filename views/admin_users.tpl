% rebase("base", title="Admin users — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container admin-shell">
  % include("_admin_nav", active_admin="users")
  <div class="admin-main">
    <div class="page-head">
      <div><span class="eyebrow">Administration</span><h1>Users</h1><p>All registered accounts and their assigned roles.</p></div>
    </div>
    <section class="panel reveal">
      % if users:
      <div class="table-wrap"><table>
        <thead><tr><th>Name</th><th>Email</th><th>Location</th><th>Role</th><th>Joined</th></tr></thead>
        <tbody>
        % for person in users:
          <tr><td>{{person['full_name']}}</td><td>{{person['email']}}</td><td>{{(person['city'] or '—') + ', ' + (person['state'] or '—')}}</td><td><span class="badge {{'admin' if person['role'] == 'admin' else ''}}">{{person['role']}}</span></td><td>{{person['created_at'][:10] if person['created_at'] else '—'}}</td></tr>
        % end
        </tbody>
      </table></div>
      % else:
      <div class="empty">No users found.</div>
      % end
    </section>
  </div>
</div>

% rebase("base", title="Donation history — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">My activity</span>
    <h1>Donation history</h1>
    <p>Only your own recorded donations are shown here.</p>
  </div>
  <section class="panel reveal">
    % if donations:
    <div class="table-wrap"><table>
      <thead><tr><th>Date</th><th>Blood group</th><th>Blood bank</th><th>Units</th><th>Status</th></tr></thead>
      <tbody>
      % for d in donations:
        <tr><td>{{d['donation_date']}}</td><td>{{d['blood_group']}}</td><td>{{d['bank_name']}}</td><td>{{d['units_donated']}}</td><td><span class="badge success">{{d['status']}}</span></td></tr>
      % end
      </tbody>
    </table></div>
    % else:
    <div class="empty"><p>No donation records yet.</p><a class="btn btn-outline btn-sm" href="/donate">Become a donor</a></div>
    % end
  </section>
</div>

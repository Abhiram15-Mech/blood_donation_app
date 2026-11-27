% rebase("base", title="Dashboard — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-head">
    <div>
      <span class="eyebrow">My account</span>
      <h1>Welcome, {{user['full_name'].split()[0]}}</h1>
      <p>Here is your donation and request activity at a glance.</p>
    </div>
    <a class="btn btn-primary" href="/request-blood">Request Blood</a>
  </div>

  <div class="mini-stats reveal">
    <div class="mini-stat"><strong>{{pending_count}}</strong><span>Pending requests</span></div>
    <div class="mini-stat"><strong>{{request_count}}</strong><span>Total requests</span></div>
    <div class="mini-stat"><strong>{{donation_count}}</strong><span>Donations recorded</span></div>
  </div>

  <div class="dashboard-grid" style="margin-top:20px">
    <section class="panel reveal">
      <div class="panel-head"><h2>Donor profile</h2><a class="text-link" href="/donate">Manage →</a></div>
      % if donor:
      <p><span class="badge {{'success' if donor['availability_status'] == 'Available' else 'warning'}}">{{donor['availability_status']}}</span></p>
      <div class="profile-line"><b>Blood group</b><span>{{donor['blood_group']}}</span></div>
      <div class="profile-line"><b>Location</b><span>{{donor['city'] or '—'}}, {{donor['state'] or '—'}}</span></div>
      <div class="profile-line"><b>Last donation</b><span>{{donor['last_donation_date'] or 'Not provided'}}</span></div>
      <p style="margin-top:16px"><a class="btn btn-outline btn-sm" href="/donor-profile">View full profile</a></p>
      % else:
      <p>You have not registered as a donor yet.</p>
      <a class="btn btn-primary" href="/donate">Become a donor</a>
      % end
    </section>

    <section class="panel reveal">
      <div class="panel-head"><h2>Quick actions</h2></div>
      <div class="quick-links">
        <a class="quick-link" href="/find-blood"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="7"/><path d="m16 16 5 5"/></svg> Find a donor</a>
        <a class="quick-link" href="/blood-banks"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 21V8l8-5 8 5v13M4 21h16M9 21v-6h6v6"/></svg> Find a blood bank</a>
        <a class="quick-link" href="/blood-availability"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg> Check availability</a>
        <a class="quick-link" href="/donation-history"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 3h9l5 5v13H6zM14 3v6h6M9 13h8M9 17h5"/></svg> Donation history</a>
        <a class="quick-link" href="/my-requests"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 8v5l3 2"/><circle cx="12" cy="12" r="9"/></svg> My requests</a>
        <a class="quick-link" href="/profile"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-6 8-6s8 2 8 6"/></svg> Edit profile</a>
      </div>
    </section>
  </div>

  <section class="panel reveal">
    <div class="panel-head"><h2>Recent blood requests</h2><a class="text-link" href="/my-requests">View all →</a></div>
    % if requests:
    <div class="table-wrap"><table>
      <thead><tr><th>Patient</th><th>Group</th><th>Units</th><th>City</th><th>Priority</th><th>Status</th></tr></thead>
      <tbody>
      % for r in requests:
        <tr><td>{{r['patient_name']}}</td><td>{{r['blood_group']}}</td><td>{{r['units_required']}}</td><td>{{r['city'] or '—'}}</td><td>{{r['emergency_level']}}</td><td><span class="badge {{'success' if r['status'] in ['Approved', 'Fulfilled'] else 'warning' if r['status'] == 'Pending' else 'danger'}}">{{r['status']}}</span></td></tr>
      % end
      </tbody>
    </table></div>
    % else:
    <div class="empty"><p>No blood requests yet.</p><a class="btn btn-outline btn-sm" href="/request-blood">Submit a request</a></div>
    % end
  </section>

  <section class="panel reveal" style="margin-top:20px">
    <div class="panel-head"><h2>Recent donations</h2><a class="text-link" href="/donation-history">View history →</a></div>
    % if donations:
    <div class="table-wrap"><table>
      <thead><tr><th>Date</th><th>Group</th><th>Blood bank</th><th>Units</th><th>Status</th></tr></thead>
      <tbody>
      % for d in donations:
        <tr><td>{{d['donation_date']}}</td><td>{{d['blood_group']}}</td><td>{{d['bank_name']}}</td><td>{{d['units_donated']}}</td><td><span class="badge success">{{d['status']}}</span></td></tr>
      % end
      </tbody>
    </table></div>
    % else:
    <div class="empty">No donation records yet.</div>
    % end
  </section>
</div>

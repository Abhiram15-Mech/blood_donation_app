% rebase("base", title="Donor profile — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-head">
    <div>
      <span class="eyebrow">Donor profile</span>
      <h1>{{user['full_name']}}</h1>
      <p>Your public donor information and recent donation activity.</p>
    </div>
    <a class="btn btn-primary" href="/donate">{{'Edit profile' if donor else 'Become a donor'}}</a>
  </div>

  <div class="profile-card reveal">
    <div class="avatar" aria-hidden="true"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg></div>
    <div>
      <h2>{{donor['blood_group'] if donor else 'Not registered yet'}}</h2>
      <p>{{(donor['city'] or '—') + ', ' + (donor['state'] or '—') if donor else 'Register as a donor to create your profile.'}}</p>
      % if donor:
      <span class="badge {{'success' if donor['availability_status'] == 'Available' else 'warning'}}">{{donor['availability_status']}}</span>
      % end
    </div>
  </div>

  % if donor:
  <div class="info-grid reveal">
    <div><b>Blood group</b><span>{{donor['blood_group']}}</span></div>
    <div><b>Availability</b><span>{{donor['availability_status']}}</span></div>
    <div><b>Email</b><span>{{donor['email'] or '—'}}</span></div>
    <div><b>Phone</b><span>{{donor['phone'] or '—'}}</span></div>
    <div><b>Last donation</b><span>{{donor['last_donation_date'] or 'Not provided'}}</span></div>
    <div><b>Member since</b><span>{{donor['created_at'][:10] if donor['created_at'] else '—'}}</span></div>
  </div>

  <section class="panel reveal" style="margin-top:22px">
    <div class="panel-head"><h2>Recent donations</h2><a class="text-link" href="/donation-history">View all →</a></div>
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
  % else:
  <div class="empty">Your donor profile has not been created yet.</div>
  % end
</div>

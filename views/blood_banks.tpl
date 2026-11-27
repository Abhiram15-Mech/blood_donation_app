% rebase("base", title="Blood banks — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">Find blood banks</span>
    <h1>Blood banks</h1>
    <p>Browse registered blood banks and see inventory totals for your selected group.</p>
  </div>

  <form class="search-bar" method="get" action="/blood-banks">
    <label>Blood group<select name="blood_group">
      <option value="">Any blood group</option>
      % for group in blood_groups:
      <option value="{{group}}" {{'selected' if selected_group == group else ''}}>{{group}}</option>
      % end
    </select></label>
    <label>City<input name="city" value="{{filters.get('city', '')}}" placeholder="City"></label>
    <label>State<input name="state" value="{{filters.get('state', '')}}" placeholder="State"></label>
    <button class="btn btn-primary" type="submit"><span class="btn-label" data-original="Search banks">Search banks</span></button>
  </form>

  % if banks:
  <div class="cards-grid">
    % for bank in banks:
    <article class="card bank-card reveal">
      <span class="bank-icon" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 21V8l8-5 8 5v13M4 21h16M9 21v-6h6v6"/></svg></span>
      <div>
        <h3>{{bank['name']}}</h3>
        <p>{{bank['address'] or '—'}}, {{bank['city'] or '—'}}, {{bank['state'] or '—'}}</p>
        <p>Phone: {{bank['phone'] or 'Not provided'}}</p>
        <span class="badge">{{(str(bank['requested_group_units']) + ' units of ' + selected_group) if selected_group else (str(bank['total_units']) + ' total units')}}</span>
      </div>
    </article>
    % end
  </div>
  % else:
  <div class="empty">
    % if searched:
    No blood banks match those filters.
    % else:
    No blood banks are registered yet.
    % end
  </div>
  % end
</div>

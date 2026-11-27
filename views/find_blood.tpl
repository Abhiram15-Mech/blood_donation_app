% rebase("base", title="Find donors — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">Find help</span>
    <h1>Find a blood donor</h1>
    <p>Search registered donors by blood group and location. Contact details are shown to signed-in users only.</p>
  </div>

  <form class="search-bar" method="get" action="/find-donors">
    <label>Blood group<select name="blood_group">
      <option value="">All blood groups</option>
      % for group in blood_groups:
      <option value="{{group}}" {{'selected' if filters.get('blood_group') == group else ''}}>{{group}}</option>
      % end
    </select></label>
    <label>City<input name="city" value="{{filters.get('city', '')}}" placeholder="e.g. Visakhapatnam"></label>
    <label>State<input name="state" value="{{filters.get('state', '')}}" placeholder="e.g. Andhra Pradesh"></label>
    <button class="btn btn-primary" type="submit"><span class="btn-label" data-original="Search donors">Search donors</span></button>
  </form>

  % if searched:
  <div class="results-head"><h2>Available donors</h2><span>{{len(donors)}} result(s)</span></div>
  % if donors:
  <div class="cards-grid">
    % for donor in donors:
    <article class="card donor-card reveal">
      <span class="blood-circle" aria-hidden="true">{{donor['blood_group']}}</span>
      <div>
        <h3>{{donor['full_name'] or 'Registered Donor'}}</h3>
        <p>{{donor['city'] or '—'}}, {{donor['state'] or '—'}}</p>
        <span class="badge success">Available</span>
      </div>
      % if can_contact:
      <a class="btn btn-outline btn-sm contact" href="mailto:{{donor['email'] or ''}}">Contact</a>
      % else:
      <a class="btn btn-light btn-sm contact" href="/login">Sign in to contact</a>
      % end
    </article>
    % end
  </div>
  % else:
  <div class="empty">No donors found. Try a different blood group or location.</div>
  % end
  % else:
  <div class="empty">Use the filters above to search the donor registry.</div>
  % end
</div>

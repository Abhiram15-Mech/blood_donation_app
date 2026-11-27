% rebase("base", title="Blood availability — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">Live inventory</span>
    <h1>Blood availability</h1>
    <p>Totals are calculated from registered blood bank inventory.</p>
  </div>

  <div class="availability-grid">
    % for group in blood_groups:
    <% units = availability.get(group, 0) %>
    <article class="card availability-card reveal">
      <span class="blood-circle" aria-hidden="true">{{group}}</span>
      <div>
        <h3>{{units}} {{'unit' if units == 1 else 'units'}}</h3>
        <p class="{{'stock-good' if units >= 5 else 'stock-low' if units > 0 else 'stock-none'}}">{{'Available' if units >= 5 else 'Low stock' if units > 0 else 'Not available'}}</p>
      </div>
    </article>
    % end
  </div>

  <div class="note">
    Inventory shown here is informational only. Real blood availability must be confirmed directly with an authorized blood bank.
    % if last_updated:
    Last inventory update: {{last_updated[:10]}}.
    % end
  </div>
</div>

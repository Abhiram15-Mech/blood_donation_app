% rebase("base", title="Admin inventory — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container admin-shell">
  % include("_admin_nav", active_admin="inventory")
  <div class="admin-main">
    <div class="page-head">
      <div><span class="eyebrow">Administration</span><h1>Blood inventory</h1><p>Update available units for each registered blood bank.</p></div>
    </div>

    <section class="panel reveal">
      <h2>Update inventory</h2>
      <form method="post" action="/admin/inventory/update" class="search-bar">
        <input type="hidden" name="csrf_token" value="{{csrf_token}}">
        <label>Blood bank<select name="blood_bank_id" required>
          % for bank in banks:
          <option value="{{bank['id']}}">{{bank['name']}}</option>
          % end
        </select></label>
        <label>Blood group<select name="blood_group" required>
          % for group in blood_groups:
          <option value="{{group}}">{{group}}</option>
          % end
        </select></label>
        <label>Units<input type="number" min="0" max="1000000" name="units" placeholder="Units" required></label>
        <button class="btn btn-primary" type="submit"><span class="btn-label" data-original="Save">Save</span></button>
      </form>
    </section>

    <section class="panel reveal" style="margin-top:20px">
      <div class="panel-head"><h2>Current inventory</h2><span>{{len(inventory)}} records</span></div>
      % if inventory:
      <div class="table-wrap"><table>
        <thead><tr><th>Blood bank</th><th>Group</th><th>Units</th><th>Last updated</th></tr></thead>
        <tbody>
        % for row in inventory:
          <tr><td>{{row['bank_name']}}</td><td><span class="badge">{{row['blood_group']}}</span></td><td>{{row['units']}}</td><td>{{row['last_updated']}}</td></tr>
        % end
        </tbody>
      </table></div>
      % else:
      <div class="empty">No inventory records found.</div>
      % end
    </section>
  </div>
</div>

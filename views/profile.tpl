% rebase("base", title="My profile — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">Account settings</span>
    <h1>My profile</h1>
    <p>Keep your contact and location details up to date. Your role and email cannot be changed here.</p>
  </div>
  <div class="form-card">
    % if error:
    <div class="alert error" role="alert">{{error}}</div>
    % end
    <form method="post" action="/profile" class="form-grid" novalidate>
      <input type="hidden" name="csrf_token" value="{{csrf_token}}">
      <label>Full name *<input name="full_name" value="{{values.get('full_name', '')}}" required></label>
      <label>Email address<input value="{{values.get('email', '')}}" disabled aria-describedby="email-help"></label>
      <label>Phone number<input name="phone" value="{{values.get('phone', '')}}"></label>
      <label>Gender<select name="gender">
        % for option in ["Prefer not to say", "Male", "Female", "Other"]:
        <option value="{{option}}" {{'selected' if values.get('gender') == option else ''}}>{{option}}</option>
        % end
      </select></label>
      <label>Date of birth<input type="date" name="date_of_birth" value="{{values.get('date_of_birth', '')}}"></label>
      <label>City *<input name="city" value="{{values.get('city', '')}}" required></label>
      <label>State *<input name="state" value="{{values.get('state', '')}}" required></label>
      <input type="hidden" name="email" value="{{values.get('email', '')}}">
      <div class="full"><button class="btn btn-primary" type="submit"><span class="btn-label" data-original="Save changes">Save changes</span></button></div>
    </form>
    <p class="form-foot" id="email-help">Need to change your email? Contact an administrator.</p>
  </div>
</div>

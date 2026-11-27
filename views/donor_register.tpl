% rebase("base", title="Become a donor — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">Donor program</span>
    <h1>{{'Update your donor profile' if donor else 'Become a blood donor'}}</h1>
    <p>Share your blood group and availability so people in need can find help.</p>
  </div>
  <div class="form-card">
    % if error:
    <div class="alert error" role="alert">{{error}}</div>
    % end
    <form method="post" action="/donate" class="form-grid" novalidate>
      <input type="hidden" name="csrf_token" value="{{csrf_token}}">
      <div class="full">
        <span class="field-title">Blood group *</span>
        <div class="group-picker">
          % for group in blood_groups:
          <label class="group-option">
            <input type="radio" name="blood_group" value="{{group}}" {{'checked' if values.get('blood_group') == group else ''}} required>
            <span>{{group}}</span>
          </label>
          % end
        </div>
      </div>
      <label>Gender<select name="gender">
        % for option in ["Prefer not to say", "Male", "Female", "Other"]:
        <option value="{{option}}" {{'selected' if values.get('gender') == option else ''}}>{{option}}</option>
        % end
      </select></label>
      <label>Date of birth<input type="date" name="date_of_birth" value="{{values.get('date_of_birth', '')}}"></label>
      <label>Phone number<input name="phone" value="{{values.get('phone', '')}}"></label>
      <label>Email<input type="email" name="email" value="{{values.get('email', '')}}"></label>
      <label>City<input name="city" value="{{values.get('city', '')}}"></label>
      <label>State<input name="state" value="{{values.get('state', '')}}"></label>
      <label>Last donation date<input type="date" name="last_donation_date" value="{{values.get('last_donation_date', '')}}"></label>
      <label>Availability<select name="availability_status">
        % for option in availability_statuses:
        <option value="{{option}}" {{'selected' if values.get('availability_status') == option else ''}}>{{option}}</option>
        % end
      </select></label>
      <label class="full">Address<textarea name="address" rows="3" placeholder="Street address, landmark">{{values.get('address', '')}}</textarea></label>
      <div class="full"><button class="btn btn-primary" type="submit"><span class="btn-label" data-original="Save donor profile">Save donor profile</span></button></div>
    </form>
  </div>
</div>

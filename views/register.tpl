% rebase("base", title="Create account — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="form-card">
    <div class="section-heading">
      <span class="eyebrow">Join the community</span>
      <h1>Create your account</h1>
      <p>Register to donate, request blood and track your activity.</p>
    </div>

    % if error:
    <div class="alert error" role="alert">{{error}}</div>
    % end

    <form method="post" action="/register" class="form-grid" novalidate>
      <input type="hidden" name="csrf_token" value="{{csrf_token}}">
      <label>Full name *<input name="full_name" value="{{values.get('full_name', '')}}" required autocomplete="name" placeholder="Your full name"></label>
      <label>Email address *<input type="email" name="email" value="{{values.get('email', '')}}" required autocomplete="email" placeholder="you@example.com"></label>
      <label>Phone number<input name="phone" value="{{values.get('phone', '')}}" autocomplete="tel" placeholder="10-digit mobile number"></label>
      <label>Gender<select name="gender">
        % for option in ["Prefer not to say", "Male", "Female", "Other"]:
        <option value="{{option}}" {{'selected' if values.get('gender') == option else ''}}>{{option}}</option>
        % end
      </select></label>
      <label>Date of birth<input type="date" name="date_of_birth" value="{{values.get('date_of_birth', '')}}"></label>
      <label>City *<input name="city" value="{{values.get('city', '')}}" required autocomplete="address-level2" placeholder="Your city"></label>
      <label>State *<input name="state" value="{{values.get('state', '')}}" required autocomplete="address-level1" placeholder="Your state"></label>
      <span></span>
      <label class="password-field">Password *<input type="password" name="password" minlength="6" required autocomplete="new-password" placeholder="At least 6 characters"><button class="password-toggle" type="button" data-password-toggle aria-label="Show password">Show</button></label>
      <label class="password-field">Confirm password *<input type="password" name="confirm_password" minlength="6" required autocomplete="new-password" placeholder="Repeat your password"><button class="password-toggle" type="button" data-password-toggle aria-label="Show password">Show</button></label>
      <span></span>
      <div class="full"><button class="btn btn-primary" type="submit"><span class="btn-label" data-original="Create account">Create account</span></button></div>
    </form>
    <p class="form-foot">Already registered? <a href="/login">Sign in</a></p>
  </div>
</div>

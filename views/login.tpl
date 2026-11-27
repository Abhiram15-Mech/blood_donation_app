% rebase("base", title="Sign in — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="form-card narrow">
    <div class="section-heading">
      <span class="eyebrow">Welcome back</span>
      <h1>Sign in to LifeDrop</h1>
      <p>Access your dashboard, donor profile and blood requests.</p>
    </div>

    % if error:
    <div class="alert error" role="alert">{{error}}</div>
    % end
    % if message:
    <div class="alert success" role="status">{{message}}</div>
    % end

    <form method="post" action="/login" novalidate>
      <input type="hidden" name="csrf_token" value="{{csrf_token}}">
      <input type="hidden" name="next" value="{{next_url}}">
      <label class="field">
        Email address
        <input type="email" name="email" value="{{values.get('email', '')}}" autocomplete="username" required placeholder="you@example.com">
      </label>
      <label class="field password-field">
        Password
        <input type="password" name="password" autocomplete="current-password" required placeholder="Enter your password">
        <button class="password-toggle" type="button" data-password-toggle aria-label="Show password">Show</button>
      </label>
      <button class="btn btn-primary btn-block" type="submit"><span class="btn-label" data-original="Sign in">Sign in</span></button>
    </form>

    <div class="demo-note">
      Use the account you registered with. Administrator access is granted only to the configured admin account and is enforced on the server.
    </div>
    <p class="form-foot">New here? <a href="/register">Create an account</a></p>
  </div>
</div>

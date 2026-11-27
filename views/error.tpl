% rebase("base", title="{{error_title}} — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <section class="form-card narrow reveal" style="text-align:center">
    <div class="avatar" style="margin:0 auto 20px" aria-hidden="true"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg></div>
    <span class="eyebrow">Error {{status}}</span>
    <h1 style="font-size:2.2rem">{{error_title}}</h1>
    <p class="hero-lead" style="margin:0 auto 24px">{{error_message}}</p>
    <a class="btn btn-primary" href="/">Return home</a>
  </section>
</div>

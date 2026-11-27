% rebase("base", title="LifeDrop — Every Drop Counts", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<section class="hero">
  <div class="drop-field" aria-hidden="true">
    <span class="drop drop-1"></span><span class="drop drop-2"></span><span class="drop drop-3"></span><span class="drop drop-4"></span>
  </div>
  <div class="container hero-grid">
    <div>
      <span class="eyebrow">Blood donation • Community • Hope</span>
      <h1>Every Drop Counts. <span>Every Life Matters.</span></h1>
      <p class="hero-lead">Donate blood, save lives and become a reason someone gets another chance at life.</p>
      <div class="hero-actions">
        <a class="btn btn-primary" href="/donate">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg>
          Become a Donor
        </a>
        <a class="btn btn-light" href="/find-blood">
          <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7" fill="none" stroke="currentColor" stroke-width="2"/><path d="m16 16 5 5" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
          Find Blood
        </a>
      </div>
      <div class="hero-trust">
        <span><svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="m12 2 8 4v6c0 5-3.4 8.7-8 10-4.6-1.3-8-5-8-10V6l8-4Z"/></svg> Community driven</span>
        <span><svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M9 16.2 4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4L9 16.2Z"/></svg> Simple to use</span>
        <span><svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M12 21s-8-4.9-8-11a4.5 4.5 0 0 1 8-2.8A4.5 4.5 0 0 1 20 10c0 6.1-8 11-8 11Z"/></svg> Every drop matters</span>
      </div>
    </div>
    <div class="hero-visual" aria-hidden="true">
      <div class="halo"></div>
      <div class="pulse-line">
        <svg viewBox="0 0 600 90" preserveAspectRatio="none"><path d="M0 45h140l18-28 22 58 24-62 26 32h90l18-22 24 44 20-22h198"/></svg>
      </div>
      <div class="hero-heart">
        <svg viewBox="0 0 24 24"><path fill="currentColor" d="M12 21s-8-4.9-8-11a4.5 4.5 0 0 1 8-2.8A4.5 4.5 0 0 1 20 10c0 6.1-8 11-8 11Z"/><path fill="#fff" d="M11 8h2v3h3v2h-3v3h-2v-3H8v-2h3V8Z"/></svg>
      </div>
      <div class="visual-card top">
        <span class="visual-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 12h4l2-5 4 10 2-5h4"/></svg></span>
        <div><strong>Hope in motion</strong><small>Every heartbeat counts</small></div>
      </div>
      <div class="visual-card bottom">
        <span class="visual-icon"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2 4 5v6c0 5 3.4 9 8 11 4.6-2 8-6 8-11V5l-8-3Z"/></svg></span>
        <div><strong>Protected by care</strong><small>Verified blood banks</small></div>
      </div>
    </div>
  </div>
</section>

<section class="container stats" aria-label="LifeDrop live statistics">
  <div class="stat-card reveal">
    <span class="stat-icon"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm0 2c-4 0-7 2-7 5v1h14v-1c0-3-3-5-7-5Z"/></svg></span>
    <strong data-counter="{{stats['donors']}}">{{stats['donors']}}</strong>
    <span>Registered Donors</span>
  </div>
  <div class="stat-card reveal">
    <span class="stat-icon"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg></span>
    <strong data-counter="{{stats['groups']}}">{{stats['groups']}}</strong>
    <span>Available Blood Groups</span>
  </div>
  <div class="stat-card reveal">
    <span class="stat-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 21V8l8-5 8 5v13M4 21h16M9 21v-6h6v6"/></svg></span>
    <strong data-counter="{{stats['banks']}}">{{stats['banks']}}</strong>
    <span>Registered Blood Banks</span>
  </div>
  <div class="stat-card reveal">
    <span class="stat-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.8 5.6a5 5 0 0 0-7.1 0L12 7.3l-1.7-1.7a5 5 0 1 0-7.1 7.1l8.8 8.8 8.8-8.8a5 5 0 0 0 0-7.1Z"/></svg></span>
    <strong data-counter="{{stats['donations']}}">{{stats['donations']}}</strong>
    <span>Successful Donations</span>
  </div>
  <div class="stat-card reveal">
    <span class="stat-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 3h9l5 5v13H6zM14 3v6h6M9 13h8M9 17h5"/></svg></span>
    <strong data-counter="{{stats['requests']}}">{{stats['requests']}}</strong>
    <span>Blood Requests</span>
  </div>
</section>

<section class="section container">
  <div class="section-heading reveal">
    <span class="eyebrow">Know your type</span>
    <h2>Blood groups</h2>
    <p>Choose a group to explore registered blood banks and current inventory for that type.</p>
  </div>
  <div class="blood-grid">
    % for group in blood_groups:
    <a class="blood-card reveal" href="/blood-banks?blood_group={{group}}">
      <span class="blood-circle" aria-hidden="true">{{group}}</span>
      <span><b>{{group}}</b><span>View availability →</span></span>
    </a>
    % end
  </div>
</section>

<section class="section section-soft">
  <div class="container">
    <div class="section-heading reveal">
      <span class="eyebrow">How it works</span>
      <h2>Three simple steps to make a difference</h2>
      <p>From signing up to helping someone in need, LifeDrop keeps the process clear and simple.</p>
    </div>
    <div class="steps">
      <article class="step reveal">
        <span class="step-number">01</span>
        <h3>Register as a donor</h3>
        <p>Create your account and share your blood group, location and availability.</p>
      </article>
      <article class="step reveal">
        <span class="step-number">02</span>
        <h3>Find blood or get requests</h3>
        <p>Search nearby donors and blood banks, or submit a request when you need blood.</p>
      </article>
      <article class="step reveal">
        <span class="step-number">03</span>
        <h3>Donate and save lives</h3>
        <p>Coordinate with a donor or blood bank and give someone another chance at life.</p>
      </article>
    </div>
  </div>
</section>

<section class="container">
  <div class="callout reveal">
    <div>
      <span class="eyebrow" style="color:rgba(255,255,255,.8)">Your gift matters</span>
      <h2>Be Someone's Lifesaver Today</h2>
      <p>One donation can help multiple people. Join the donor community now.</p>
    </div>
    <div class="callout-pulse" aria-hidden="true">
      <svg viewBox="0 0 300 70" preserveAspectRatio="none"><path d="M0 35h70l12-24 16 48 18-56 20 32h44l12-18 16 36 14-18h78"/></svg>
    </div>
    <a class="btn" href="/register">Register as a Donor</a>
  </div>
</section>

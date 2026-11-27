% rebase("base", title="About — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">About LifeDrop</span>
    <h1>Connecting generosity with need</h1>
    <p>LifeDrop is a simple, transparent platform for donors, recipients and blood banks.</p>
  </div>

  <section class="content-card reveal">
    <h2>Our purpose</h2>
    <p>LifeDrop demonstrates how a Python web backend, a SQLite database and a lightweight frontend can work together to make blood donation information easier to find and manage.</p>
    <p>Every feature is designed around one idea: the faster someone finds a donor or blood bank, the better their chance of getting help.</p>
  </section>

  <ul class="feature-list" style="margin-top:22px">
    <li><svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg><h3>Donor registry</h3><p>Volunteers share their blood group and availability.</p></li>
    <li><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M4 21V8l8-5 8 5v13M4 21h16"/></svg><h3>Blood banks</h3><p>Registered banks and inventory are easy to discover.</p></li>
    <li><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M12 21s-8-4.9-8-11a4.5 4.5 0 0 1 8-2.8A4.5 4.5 0 0 1 20 10c0 6.1-8 11-8 11Z"/></svg><h3>Requests</h3><p>Clear request tracking from submission to resolution.</p></li>
  </ul>

  <div class="note" style="margin-top:24px">This is an educational application. Real blood availability, donor eligibility, medical decisions and emergency coordination must always be handled by qualified healthcare professionals and authorized blood banks.</div>
</div>

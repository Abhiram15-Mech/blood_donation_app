<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="LifeDrop connects donors, blood banks and people who need blood. Every drop counts. Every life matters.">
  <meta name="theme-color" content="#C62828">
  <title>{{title or "LifeDrop"}}</title>
  <link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'%3E%3Cpath fill='%23C62828' d='M12 2S5 10.5 5 15a7 7 0 0 0 14 0c0-4.5-7-13-7-13Z'/%3E%3C/svg%3E">
  <link rel="stylesheet" href="/static/css/style.css">
  <script src="/static/js/app.js" defer></script>
</head>
<body>
<a class="skip-link" href="#mainContent">Skip to content</a>
<div class="page-shell">
  <header class="site-header">
    <div class="container nav-inner">
      <a class="brand" href="/" aria-label="LifeDrop home">
        <span class="brand-mark">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg>
        </span>
        <span>LifeDrop</span>
      </a>
      <button class="nav-toggle" id="navToggle" type="button" aria-expanded="false" aria-controls="mainNav" aria-label="Open navigation">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" d="M4 7h16M4 12h16M4 17h16"/></svg>
      </button>
      <nav class="main-nav" id="mainNav" aria-label="Main navigation">
        <a href="/" class="{{'active' if active == 'home' else ''}}">Home</a>
        <a href="/find-blood" class="{{'active' if active == 'find' else ''}}">Find Blood</a>
        <a href="/donate" class="{{'active' if active == 'donate' else ''}}">Donate</a>
        <a href="/blood-banks" class="{{'active' if active == 'banks' else ''}}">Blood Banks</a>
        <a href="/blood-availability" class="{{'active' if active == 'availability' else ''}}">Availability</a>
        % if current_user:
        <a href="/dashboard" class="{{'active' if active == 'dashboard' else ''}}">Dashboard</a>
        % if is_admin:
        <a href="/admin" class="{{'active' if active == 'admin' else ''}}">Admin</a>
        % end
        <form class="nav-logout" method="post" action="/logout">
          <input type="hidden" name="csrf_token" value="{{csrf_token}}">
          <button class="nav-link-button" type="submit">Logout</button>
        </form>
        % else:
        <a href="/login">Sign in</a>
        <a class="nav-cta" href="/register">Join LifeDrop</a>
        % end
      </nav>
    </div>
  </header>

  <main id="mainContent">
    % if flashes:
    <div class="toast-stack" aria-live="polite">
      % for flash in flashes:
      <div class="toast {{flash.get('category', 'info')}}" role="status">
        <span>{{flash.get('message', '')}}</span>
        <button class="toast-close" type="button" aria-label="Dismiss notification">×</button>
      </div>
      % end
    </div>
    % end
    {{!base}}
  </main>

  <footer class="site-footer">
    <div class="container footer-grid">
      <div>
        <h3><span class="brand-mark" aria-hidden="true"><svg viewBox="0 0 24 24"><path fill="currentColor" d="M12 2S5 10.4 5 15a7 7 0 0 0 14 0c0-4.6-7-13-7-13Z"/></svg></span> LifeDrop</h3>
        <p>A community platform for donors, recipients and blood banks. Built to make helping easier.</p>
      </div>
      <div>
        <h4>Explore</h4>
        <a href="/about">About LifeDrop</a>
        <a href="/contact">Contact</a>
        <a href="/blood-availability">Blood availability</a>
        <a href="/find-blood">Find donors</a>
      </div>
      <div>
        <h4>Get involved</h4>
        <a href="/donate">Become a donor</a>
        <a href="/request-blood">Request blood</a>
        <a href="/blood-banks">Find a blood bank</a>
        <p class="copyright-note">For real emergencies, always contact an authorized blood bank or medical service.</p>
      </div>
    </div>
    <div class="copyright">© 2026 LifeDrop. Educational project — not a substitute for medical advice.</div>
  </footer>
</div>
</body>
</html>

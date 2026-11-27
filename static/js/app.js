(function () {
  "use strict";

  var reducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  function initNavigation() {
    var toggle = document.getElementById("navToggle");
    var nav = document.getElementById("mainNav");
    if (!toggle || !nav) return;

    function setOpen(open) {
      nav.classList.toggle("open", open);
      toggle.setAttribute("aria-expanded", open ? "true" : "false");
      toggle.setAttribute("aria-label", open ? "Close navigation" : "Open navigation");
    }

    toggle.addEventListener("click", function () {
      setOpen(!nav.classList.contains("open"));
    });

    nav.querySelectorAll("a").forEach(function (link) {
      link.addEventListener("click", function () { setOpen(false); });
    });

    document.addEventListener("click", function (event) {
      if (!nav.contains(event.target) && !toggle.contains(event.target)) setOpen(false);
    });

    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape") setOpen(false);
    });
  }

  function initReveal() {
    var items = document.querySelectorAll(".reveal");
    if (!items.length) return;
    if (reducedMotion || !("IntersectionObserver" in window)) {
      items.forEach(function (item) { item.classList.add("visible"); });
      return;
    }
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) {
          entry.target.classList.add("visible");
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12, rootMargin: "0px 0px -40px" });
    items.forEach(function (item) { observer.observe(item); });
  }

  function initCounters() {
    var counters = document.querySelectorAll("[data-counter]");
    if (!counters.length) return;
    counters.forEach(function (element) {
      var target = parseInt(element.getAttribute("data-counter"), 10);
      if (isNaN(target)) return;
      if (reducedMotion || !("IntersectionObserver" in window)) {
        element.textContent = target.toLocaleString();
        return;
      }
      element.textContent = "0";
      var observer = new IntersectionObserver(function (entries) {
        if (!entries[0].isIntersecting) return;
        observer.unobserve(element);
        var start = null;
        var duration = 1100;
        function step(timestamp) {
          if (!start) start = timestamp;
          var progress = Math.min((timestamp - start) / duration, 1);
          var eased = 1 - Math.pow(1 - progress, 3);
          element.textContent = Math.round(target * eased).toLocaleString();
          if (progress < 1) window.requestAnimationFrame(step);
        }
        window.requestAnimationFrame(step);
      }, { threshold: 0.4 });
      observer.observe(element);
    });
  }

  function initToasts() {
    document.querySelectorAll(".toast").forEach(function (toast) {
      function dismiss() {
        if (toast.dataset.dismissed) return;
        toast.dataset.dismissed = "true";
        toast.classList.add("is-leaving");
        window.setTimeout(function () { toast.remove(); }, 300);
      }
      var close = toast.querySelector(".toast-close");
      if (close) close.addEventListener("click", dismiss);
      window.setTimeout(dismiss, 5500);
    });
  }

  function initPasswordToggles() {
    document.querySelectorAll("[data-password-toggle]").forEach(function (button) {
      button.addEventListener("click", function () {
        var wrapper = button.closest(".password-field");
        var input = wrapper ? wrapper.querySelector("input") : null;
        if (!input) return;
        var show = input.type === "password";
        input.type = show ? "text" : "password";
        button.textContent = show ? "Hide" : "Show";
        button.setAttribute("aria-label", show ? "Hide password" : "Show password");
        input.focus();
      });
    });
  }

  function initForms() {
    document.querySelectorAll("form").forEach(function (form) {
      form.addEventListener("invalid", function (event) {
        if (event.target.classList) event.target.classList.add("invalid");
      }, true);

      form.addEventListener("input", function (event) {
        if (event.target.classList) event.target.classList.remove("invalid");
      });

      form.addEventListener("submit", function (event) {
        if (!form.checkValidity()) {
          var firstInvalid = form.querySelector(":invalid");
          if (firstInvalid) firstInvalid.focus();
          return;
        }
        var button = form.querySelector("button[type='submit'], button:not([type])");
        if (button && !button.classList.contains("is-loading")) {
          button.classList.add("is-loading");
          button.disabled = true;
          var label = button.querySelector(".btn-label");
          if (label) label.textContent = "Working...";
          window.setTimeout(function () {
            button.classList.remove("is-loading");
            button.disabled = false;
            if (label) label.textContent = label.dataset.original || "Submit";
          }, 8000);
        }
      });
    });
  }

  function init() {
    initNavigation();
    initReveal();
    initCounters();
    initToasts();
    initPasswordToggles();
    initForms();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();

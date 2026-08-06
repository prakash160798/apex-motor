// =========================================================
// Apex Motors — Shared JavaScript
// =========================================================

document.addEventListener('DOMContentLoaded', () => {
  initNavToggle();
  initCategoryFilter();
  initContactForm();
  initNewsletterForm();
  setActiveNavLink();
});

// Mobile nav toggle
function initNavToggle() {
  const toggle = document.querySelector('.nav-toggle');
  const links = document.querySelector('.nav-links');
  if (!toggle || !links) return;

  toggle.addEventListener('click', () => {
    links.classList.toggle('open');
    toggle.textContent = links.classList.contains('open') ? '✕' : '☰';
  });

  links.querySelectorAll('a').forEach((link) => {
    link.addEventListener('click', () => {
      links.classList.remove('open');
      toggle.textContent = '☰';
    });
  });
}

// Highlight the current page in the nav
function setActiveNavLink() {
  const path = window.location.pathname.split('/').pop() || 'index.html';
  document.querySelectorAll('.nav-links a').forEach((link) => {
    const href = link.getAttribute('href');
    if (href === path || (path === '' && href === 'index.html')) {
      link.classList.add('active');
    }
  });
}

// Category / product filter buttons (inventory.html, categories.html)
function initCategoryFilter() {
  const filterButtons = document.querySelectorAll('.filter-btn');
  const products = document.querySelectorAll('[data-category]');
  if (!filterButtons.length || !products.length) return;

  filterButtons.forEach((btn) => {
    btn.addEventListener('click', () => {
      filterButtons.forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');

      const category = btn.dataset.filter;
      products.forEach((card) => {
        if (category === 'all' || card.dataset.category === category) {
          card.style.display = '';
        } else {
          card.style.display = 'none';
        }
      });
    });
  });
}

// Contact form — front-end only validation + success message
function initContactForm() {
  const form = document.querySelector('.contact-form');
  const status = document.querySelector('.form-status');
  if (!form) return;

  form.addEventListener('submit', (e) => {
    e.preventDefault();

    const name = form.querySelector('#name').value.trim();
    const email = form.querySelector('#email').value.trim();
    const message = form.querySelector('#message').value.trim();

    if (!name || !email || !message) {
      showStatus(status, 'Please fill in all fields before sending.', true);
      return;
    }

    // In production this would POST to a backend / Lambda / API Gateway.
    showStatus(status, `Thanks ${name}! Your message has been received — we'll reply to ${email} soon.`, false);
    form.reset();
  });
}

function initNewsletterForm() {
  const form = document.querySelector('.newsletter-form');
  if (!form) return;

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const input = form.querySelector('input[type="email"]');
    if (input && input.value.trim()) {
      input.value = '';
      input.placeholder = "You're subscribed!";
    }
  });
}

function showStatus(el, message, isError) {
  if (!el) return;
  el.textContent = message;
  el.style.display = 'block';
  el.style.color = isError ? '#D62828' : '#1B263B';
}

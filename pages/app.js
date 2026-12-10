// Melprichi Restaurant — Interactive Static App for GitHub Pages (kanja21.github.io/restaurants)

const CAROUSEL_SLIDES = [
  {
    eyebrow: "The Dining Room",
    title: "Twilight Service Around the Hearth",
    caption: "Warm terracotta plaster, oak tables, and live white-oak embers every evening.",
    image: "./images/hero-dining.jpg",
    ctaLabel: "Reserve a Table",
    ctaRoute: "reservations",
  },
  {
    eyebrow: "Wood-Fired Signature",
    title: "Cedar-Planked Mediterranean Sea Bass",
    caption: "Whole-roasted over glowing white oak with charred lemon and herb salsa verde.",
    image: "./images/dish-woodfired.jpg",
    ctaLabel: "Order Now",
    ctaRoute: "menu",
  },
  {
    eyebrow: "Handmade Daily",
    title: "Hand-Rolled Saffron Tagliatelle",
    caption: "Silky saffron pasta tossed with roasted wild chanterelles, burrata, and crispy sage.",
    image: "./images/dish-pasta.jpg",
    ctaLabel: "Explore Menu",
    ctaRoute: "menu",
  },
  {
    eyebrow: "From the Pastry Hearth",
    title: "Caramelized Fig & Thyme Honey Galette",
    caption: "Baked to order in browned-butter pastry with olive oil gelato.",
    image: "./images/dish-dessert.jpg",
    ctaLabel: "View Sweets",
    ctaRoute: "menu",
  },
  {
    eyebrow: "Open Kitchen",
    title: "Cooked Over Seasoned White Oak",
    caption: "Pull up a seat at the Chef's Hearth Counter for our nightly five-course tasting.",
    image: "./images/chef-hearth.jpg",
    ctaLabel: "Read Our Story",
    ctaRoute: "about",
  },
];

const CATEGORIES = [
  { key: "all", label: "All Dishes" },
  { key: "starters", label: "Small Plates" },
  { key: "wood_fired", label: "Wood-Fired Hearth" },
  { key: "mains", label: "Seasonal Mains" },
  { key: "desserts", label: "Sweets" },
  { key: "drinks", label: "Cellar & Elixirs" },
];

const DIETARY_TAGS = [
  { key: "signature", label: "Chef's Signature" },
  { key: "vegetarian", label: "Vegetarian" },
  { key: "gluten-free", label: "Gluten-Free" },
  { key: "spicy", label: "Spiced" },
];

const MENU_ITEMS = [
  {
    id: 1,
    name: "Wood-Fired Sourdough & Whipped Ricotta",
    category: "starters",
    description:
      "Naturally leavened hearth bread brushed with Koroneiki olive oil, served with lemon-thyme ricotta, wildflower honey, and flaky sea salt.",
    priceCents: 16500,
    tags: ["vegetarian", "signature"],
    image: "./images/chef-hearth.jpg",
    featured: false,
    prepMinutes: 10,
  },
  {
    id: 2,
    name: "Charred Spanish Octopus",
    category: "starters",
    description:
      "Oak-grilled tentacle over smoked chickpea puree, pickled fennel, crispy capers, and Calabrian chili oil.",
    priceCents: 26500,
    tags: ["gluten-free", "spicy"],
    image: "./images/dish-woodfired.jpg",
    featured: true,
    prepMinutes: 15,
  },
  {
    id: 3,
    name: "Heirloom Burrata & Roasted Figs",
    category: "starters",
    description:
      "Creamy Pugliese burrata with blistered black mission figs, toasted pistachios, aged balsamic reduction, and basil oil.",
    priceCents: 22000,
    tags: ["vegetarian", "gluten-free"],
    image: "./images/dish-dessert.jpg",
    featured: false,
    prepMinutes: 10,
  },
  {
    id: 4,
    name: "Smoked Eggplant Baba Ganoush",
    category: "starters",
    description:
      "Whole hearth-charred eggplant folded with tahini, pomegranate jewels, za'atar, and warm sesame flatbread.",
    priceCents: 17500,
    tags: ["vegetarian"],
    image: "./images/chef-hearth.jpg",
    featured: false,
    prepMinutes: 10,
  },
  {
    id: 5,
    name: "Cedar-Planked Mediterranean Sea Bass",
    category: "wood_fired",
    description:
      "Whole-roasted branzino finished over glowing white oak embers with blistered heirloom tomatoes, charred lemon, and oregano-caper salsa verde.",
    priceCents: 48500,
    tags: ["signature", "gluten-free"],
    image: "./images/dish-woodfired.jpg",
    featured: true,
    prepMinutes: 25,
  },
  {
    id: 6,
    name: "Hearth-Roasted Half Heritage Chicken",
    category: "wood_fired",
    description:
      "Brined 24 hours in preserved lemon and rosemary, roasted crisp in cast iron with schmaltz-glazed fingerling potatoes and salsa rossa.",
    priceCents: 39000,
    tags: ["gluten-free"],
    image: "./images/chef-hearth.jpg",
    featured: true,
    prepMinutes: 25,
  },
  {
    id: 7,
    name: "Dry-Aged Lamb Chops al Fuoco",
    category: "wood_fired",
    description:
      "Pasture-raised double-cut lamb chops seared over live embers, plated with mint-pistachio gremolata, charred broccolini, and garlic jus.",
    priceCents: 56000,
    tags: ["signature", "gluten-free"],
    image: "./images/dish-woodfired.jpg",
    featured: true,
    prepMinutes: 25,
  },
  {
    id: 8,
    name: "Coal-Roasted Maitake Mushroom Steak",
    category: "wood_fired",
    description:
      "Pressed cluster of wild maitake glazed in black garlic and pomegranate molasses over creamy polenta and crispy shallots.",
    priceCents: 34500,
    tags: ["vegetarian", "gluten-free"],
    image: "./images/dish-pasta.jpg",
    featured: false,
    prepMinutes: 20,
  },
  {
    id: 9,
    name: "Hand-Rolled Saffron Tagliatelle",
    category: "mains",
    description:
      "Silky egg pasta infused with Spanish saffron, tossed with wood-roasted wild chanterelles, creamy burrata, crispy sage, and aged Parmigiano.",
    priceCents: 33500,
    tags: ["vegetarian", "signature"],
    image: "./images/dish-pasta.jpg",
    featured: true,
    prepMinutes: 18,
  },
  {
    id: 10,
    name: "Spiced Nduja & Gulf Prawn Rigatoni",
    category: "mains",
    description:
      "Bronze-die rigatoni folded into smoky Calabrian nduja tomato ragu, fire-kissed wild prawns, sweet basil, and toasted sourdough crumbs.",
    priceCents: 38500,
    tags: ["spicy"],
    image: "./images/dish-pasta.jpg",
    featured: false,
    prepMinutes: 20,
  },
  {
    id: 11,
    name: "Pan-Seared Dayboat Scallops",
    category: "mains",
    description:
      "Caramelized diver scallops resting on roasted fennel veloute with saffron-braised leeks and blood orange oil.",
    priceCents: 46000,
    tags: ["gluten-free"],
    image: "./images/dish-woodfired.jpg",
    featured: false,
    prepMinutes: 20,
  },
  {
    id: 12,
    name: "Caramelized Fig & Thyme Honey Galette",
    category: "desserts",
    description:
      "Flaky browned-butter pastry baked to order with roasted black mission figs, Greek mountain honey, and a quenelle of olive oil gelato.",
    priceCents: 17500,
    tags: ["vegetarian", "signature"],
    image: "./images/dish-dessert.jpg",
    featured: true,
    prepMinutes: 15,
  },
  {
    id: 13,
    name: "Burnt Basque Cheesecake",
    category: "desserts",
    description:
      "Velvety custard-centered cheesecake baked in the residual hearth heat, finished with macerated sour cherries and sea salt.",
    priceCents: 16500,
    tags: ["vegetarian", "gluten-free"],
    image: "./images/dish-dessert.jpg",
    featured: false,
    prepMinutes: 8,
  },
  {
    id: 14,
    name: "Dark Chocolate & Espresso Pots de Crème",
    category: "desserts",
    description:
      "70% Valrhona chocolate custard infused with roasted espresso beans, topped with smoked sea salt caramel and hazelnut tuile.",
    priceCents: 18500,
    tags: ["vegetarian"],
    image: "./images/dish-dessert.jpg",
    featured: false,
    prepMinutes: 8,
  },
  {
    id: 15,
    name: "Smoked Rosemary & Blood Orange Negroni",
    category: "drinks",
    description:
      "Botanical gin, bitter aperitivo, sweet vermouth, and fresh blood orange peel kissed with torched rosemary smoke.",
    priceCents: 19500,
    tags: ["signature", "gluten-free"],
    image: "./images/hero-dining.jpg",
    featured: false,
    prepMinutes: 5,
  },
  {
    id: 16,
    name: "Fig Leaf & Ginger Spritz (Zero-Proof)",
    category: "drinks",
    description:
      "House-steeped fig leaf cordial, cold-pressed ginger, crisp verjus, and sparkling mineral water over hand-cut ice.",
    priceCents: 12500,
    tags: ["vegetarian", "gluten-free"],
    image: "./images/hero-dining.jpg",
    featured: false,
    prepMinutes: 5,
  },
];

const STORAGE_KEYS = {
  cart: "melprichi_cart_v1",
  orders: "melprichi_orders_v1",
  reservations: "melprichi_reservations_v1",
  theme: "melprichi_theme_v1",
};

const state = {
  route: "home",
  carouselIndex: 0,
  carouselTimer: null,
  category: "all",
  dietary: null,
  search: "",
  cart: loadJson(STORAGE_KEYS.cart, []),
  orders: loadJson(STORAGE_KEYS.orders, []),
  reservations: loadJson(STORAGE_KEYS.reservations, []),
  trackQuery: "",
};

function loadJson(key, fallback) {
  try {
    const raw = localStorage.getItem(key);
    return raw ? JSON.parse(raw) : fallback;
  } catch {
    return fallback;
  }
}

function saveJson(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch {
    // Ignore storage quota errors
  }
}

function formatPrice(ngwee) {
  const kwacha = Math.floor(ngwee / 100).toLocaleString("en-US");
  const remainder = ngwee % 100;
  return remainder === 0
    ? `ZMW ${kwacha}`
    : `ZMW ${kwacha}.${String(remainder).padStart(2, "0")}`;
}

function formatCurrency(ngwee) {
  const kwacha = Math.floor(ngwee / 100).toLocaleString("en-US");
  const remainder = ngwee % 100;
  return `ZMW ${kwacha}.${String(remainder).padStart(2, "0")}`;
}

function categoryLabel(key) {
  const found = CATEGORIES.find((c) => c.key === key);
  return found ? found.label : key;
}

function showToast(message) {
  const container = document.getElementById("toast-container");
  if (!container) return;
  const el = document.createElement("div");
  el.className = "toast toast-success";
  el.innerHTML = `<span>${escapeHtml(message)}</span>`;
  container.appendChild(el);
  setTimeout(() => {
    el.style.opacity = "0";
    el.style.transform = "translateY(-6px)";
    el.style.transition = "all 0.25s ease";
    setTimeout(() => el.remove(), 260);
  }, 3400);
}

function escapeHtml(str) {
  return String(str)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

// Theme Management
function resolveSystemTheme() {
  return window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light";
}

function applyTheme(choice) {
  const mode = choice === "system" ? resolveSystemTheme() : choice;
  document.documentElement.setAttribute("data-theme", mode);
  document.documentElement.setAttribute("data-theme-source", choice);
  localStorage.setItem(STORAGE_KEYS.theme, choice);
  document.querySelectorAll("[data-theme-choice]").forEach((btn) => {
    btn.classList.toggle("active", btn.dataset.themeChoice === choice);
  });
}

function initTheme() {
  const saved = localStorage.getItem(STORAGE_KEYS.theme) || "system";
  applyTheme(saved);
  window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change", () => {
    if ((localStorage.getItem(STORAGE_KEYS.theme) || "system") === "system") {
      applyTheme("system");
    }
  });
  document.querySelectorAll("[data-theme-choice]").forEach((btn) => {
    btn.addEventListener("click", () => applyTheme(btn.dataset.themeChoice));
  });
}

// Navigation / Hash Router
function navigate(route) {
  const valid = ["home", "menu", "reservations", "about", "track"];
  const target = valid.includes(route) ? route : "home";
  state.route = target;

  if (window.location.hash !== `#${target}`) {
    history.replaceState(null, "", `#${target}`);
  }

  document.querySelectorAll(".page-view").forEach((view) => {
    view.classList.toggle("active", view.id === `view-${target}`);
  });

  document.querySelectorAll("[data-route]").forEach((link) => {
    link.classList.toggle("active", link.dataset.route === target);
  });

  const drawer = document.getElementById("mobile-drawer");
  if (drawer) drawer.classList.remove("open");

  window.scrollTo({ top: 0, behavior: "smooth" });
}

// Hero Carousel
function renderCarousel() {
  const track = document.getElementById("carousel-track");
  const dots = document.getElementById("carousel-dots");
  if (!track || !dots) return;

  track.innerHTML = CAROUSEL_SLIDES.map(
    (s, i) => `
      <div class="carousel-slide ${i === state.carouselIndex ? "active" : ""}">
        <img src="${s.image}" alt="${escapeHtml(s.title)}" />
      </div>
    `
  ).join("");

  dots.innerHTML = CAROUSEL_SLIDES.map(
    (_, i) => `
      <button
        type="button"
        class="carousel-dot ${i === state.carouselIndex ? "active" : ""}"
        aria-label="Go to slide ${i + 1}"
        data-slide="${i}"
      ></button>
    `
  ).join("");

  dots.querySelectorAll("[data-slide]").forEach((btn) => {
    btn.addEventListener("click", () => {
      goToSlide(Number(btn.dataset.slide));
    });
  });

  updateCarouselCopy();
}

function updateCarouselCopy() {
  const slide = CAROUSEL_SLIDES[state.carouselIndex];
  const track = document.getElementById("carousel-track");
  if (track) {
    track.style.transform = `translate3d(-${state.carouselIndex * 100}%, 0, 0)`;
    track.querySelectorAll(".carousel-slide").forEach((el, idx) => {
      el.classList.toggle("active", idx === state.carouselIndex);
    });
  }

  document.querySelectorAll("#carousel-dots .carousel-dot").forEach((dot, idx) => {
    dot.classList.toggle("active", idx === state.carouselIndex);
  });

  const copyEl = document.getElementById("carousel-copy");
  if (copyEl) {
    copyEl.classList.remove("hero-copy-animate");
    void copyEl.offsetWidth;
    copyEl.classList.add("hero-copy-animate");
  }

  const eyebrow = document.getElementById("carousel-eyebrow");
  const title = document.getElementById("carousel-title");
  const caption = document.getElementById("carousel-caption");
  if (eyebrow) eyebrow.textContent = `${slide.eyebrow} · Melprichi Restaurant`;
  if (title) title.textContent = slide.title;
  if (caption) caption.textContent = slide.caption;
}

function goToSlide(idx) {
  state.carouselIndex = (idx + CAROUSEL_SLIDES.length) % CAROUSEL_SLIDES.length;
  updateCarouselCopy();
  restartCarouselTimer();
}

function restartCarouselTimer() {
  if (state.carouselTimer) clearInterval(state.carouselTimer);
  state.carouselTimer = setInterval(() => {
    state.carouselIndex = (state.carouselIndex + 1) % CAROUSEL_SLIDES.length;
    updateCarouselCopy();
  }, 5000);
}

// Featured Dishes (Home)
function renderFeatured() {
  const grid = document.getElementById("featured-grid");
  if (!grid) return;
  const featured = MENU_ITEMS.filter((item) => item.featured).slice(0, 6);
  grid.innerHTML = featured.map((item) => dishCardHtml(item, true)).join("");
  bindDishButtons(grid);
}

// Menu Filtering & List
function renderMenuFilters() {
  const catWrap = document.getElementById("menu-category-filters");
  const dietWrap = document.getElementById("menu-dietary-filters");

  if (catWrap) {
    catWrap.innerHTML = CATEGORIES.map(
      (cat) => `
        <button
          type="button"
          class="filter-pill ${state.category === cat.key ? "active" : ""}"
          data-cat="${cat.key}"
        >${escapeHtml(cat.label)}</button>
      `
    ).join("");
    catWrap.querySelectorAll("[data-cat]").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.category = btn.dataset.cat;
        renderMenuFilters();
        renderMenuItems();
      });
    });
  }

  if (dietWrap) {
    dietWrap.innerHTML = DIETARY_TAGS.map(
      (tag) => `
        <button
          type="button"
          class="filter-pill ${state.dietary === tag.key ? "active" : ""}"
          data-diet="${tag.key}"
        >${escapeHtml(tag.label)}</button>
      `
    ).join("");
    dietWrap.querySelectorAll("[data-diet]").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.dietary = state.dietary === btn.dataset.diet ? null : btn.dataset.diet;
        renderMenuFilters();
        renderMenuItems();
      });
    });
  }
}

function renderMenuItems() {
  const grid = document.getElementById("menu-items-grid");
  if (!grid) return;

  const q = state.search.trim().toLowerCase();
  const filtered = MENU_ITEMS.filter((item) => {
    const matchCat = state.category === "all" || item.category === state.category;
    const matchDiet = !state.dietary || item.tags.includes(state.dietary);
    const matchSearch =
      !q ||
      item.name.toLowerCase().includes(q) ||
      item.description.toLowerCase().includes(q);
    return matchCat && matchDiet && matchSearch;
  });

  if (filtered.length === 0) {
    grid.innerHTML = `
      <div class="card" style="grid-column: 1 / -1; padding: 3rem; text-align: center; color: var(--text-muted);">
        No dishes matched your current filters. Try clearing your search or selecting "All Dishes".
      </div>
    `;
    return;
  }

  grid.innerHTML = filtered.map((item) => dishCardHtml(item, false)).join("");
  bindDishButtons(grid);
}

function dishCardHtml(item, compactAction) {
  return `
    <article class="card card-hover dish-card">
      <div class="dish-media">
        <img src="${item.image}" alt="${escapeHtml(item.name)}" loading="lazy" />
        <span class="dish-cat-badge">${escapeHtml(categoryLabel(item.category))}</span>
      </div>
      <div class="dish-body">
        <div class="dish-top">
          <h3 class="dish-name">${escapeHtml(item.name)}</h3>
          <span class="dish-price">${formatPrice(item.priceCents)}</span>
        </div>
        <p class="dish-desc">${escapeHtml(item.description)}</p>
        <div class="dish-footer">
          <div class="tag-list">
            ${item.tags.map((t) => `<span class="tag-chip">${escapeHtml(t)}</span>`).join("")}
          </div>
          <button
            type="button"
            class="btn btn-primary btn-sm"
            data-add-item="${item.id}"
          >${compactAction ? "Add & Order" : "+ Add"}</button>
        </div>
      </div>
    </article>
  `;
}

function bindDishButtons(container) {
  container.querySelectorAll("[data-add-item]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const id = Number(btn.dataset.addItem);
      addToCart(id);
    });
  });
}

// Cart & Pickup Order
function addToCart(itemId) {
  const dish = MENU_ITEMS.find((m) => m.id === itemId);
  if (!dish) return;
  const existing = state.cart.find((c) => c.id === itemId);
  if (existing) {
    existing.qty += 1;
  } else {
    state.cart.push({ id: dish.id, name: dish.name, priceCents: dish.priceCents, qty: 1 });
  }
  saveJson(STORAGE_KEYS.cart, state.cart);
  renderCart();
  updateNavBadges();
  showToast(`Added "${dish.name}" to your order.`);
}

function updateCartQty(itemId, delta) {
  const idx = state.cart.findIndex((c) => c.id === itemId);
  if (idx === -1) return;
  state.cart[idx].qty += delta;
  if (state.cart[idx].qty <= 0) {
    state.cart.splice(idx, 1);
  }
  saveJson(STORAGE_KEYS.cart, state.cart);
  renderCart();
  updateNavBadges();
}

function renderCart() {
  const listEl = document.getElementById("cart-items-list");
  const totalEl = document.getElementById("cart-total-amount");
  const submitBtn = document.getElementById("checkout-submit-btn");
  if (!listEl || !totalEl) return;

  if (state.cart.length === 0) {
    listEl.innerHTML = `<p style="font-size: 0.875rem; color: var(--text-muted); margin: 0.5rem 0 1rem;">Your pickup bag is empty. Add dishes from the menu to place an order.</p>`;
    totalEl.textContent = "ZMW 0.00";
    if (submitBtn) submitBtn.disabled = true;
    return;
  }

  const totalCents = state.cart.reduce((sum, item) => sum + item.priceCents * item.qty, 0);
  listEl.innerHTML = state.cart
    .map(
      (item) => `
        <div class="cart-item">
          <div style="min-width: 0;">
            <div style="font-size: 0.86rem; font-weight: 600;">${escapeHtml(item.name)}</div>
            <div style="font-size: 0.78rem; color: var(--text-muted);">${formatPrice(item.priceCents)} each</div>
          </div>
          <div class="qty-controls">
            <button type="button" class="qty-btn" data-qty-dec="${item.id}" aria-label="Decrease">−</button>
            <span style="min-width: 1.25rem; text-align: center; font-size: 0.85rem; font-weight: 600;">${item.qty}</span>
            <button type="button" class="qty-btn" data-qty-inc="${item.id}" aria-label="Increase">+</button>
          </div>
        </div>
      `
    )
    .join("");

  totalEl.textContent = formatCurrency(totalCents);
  if (submitBtn) submitBtn.disabled = false;

  listEl.querySelectorAll("[data-qty-dec]").forEach((btn) =>
    btn.addEventListener("click", () => updateCartQty(Number(btn.dataset.qtyDec), -1))
  );
  listEl.querySelectorAll("[data-qty-inc]").forEach((btn) =>
    btn.addEventListener("click", () => updateCartQty(Number(btn.dataset.qtyInc), 1))
  );
}

function updateNavBadges() {
  const cartCount = state.cart.reduce((sum, item) => sum + item.qty, 0);
  const orderCount = state.orders.length;

  document.querySelectorAll(".cart-count-badge").forEach((el) => {
    el.textContent = String(cartCount);
    el.style.display = cartCount > 0 ? "inline-flex" : "none";
  });

  document.querySelectorAll(".orders-count-badge").forEach((el) => {
    el.textContent = String(orderCount);
    el.style.display = orderCount > 0 ? "inline-flex" : "none";
  });
}

function generateCode(prefix) {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let out = "";
  for (let i = 0; i < 4; i++) {
    out += chars[Math.floor(Math.random() * chars.length)];
  }
  return `${prefix}-${out}`;
}

function handleCheckoutSubmit(event) {
  event.preventDefault();
  if (state.cart.length === 0) return;

  const form = event.target;
  const name = form.customer_name.value.trim();
  const phone = form.customer_phone.value.trim();
  const provider = form.payment_provider.value;
  const notes = form.notes.value.trim();

  if (!name || !phone) {
    showToast("Please enter your name and mobile number.");
    return;
  }

  const totalCents = state.cart.reduce((sum, item) => sum + item.priceCents * item.qty, 0);
  const order = {
    code: generateCode("MEL"),
    customerName: name,
    phone,
    provider,
    notes,
    items: [...state.cart],
    totalCents,
    status: "preparing",
    createdAt: new Date().toLocaleString(),
  };

  state.orders.unshift(order);
  state.cart = [];
  saveJson(STORAGE_KEYS.orders, state.orders);
  saveJson(STORAGE_KEYS.cart, state.cart);
  form.reset();

  renderCart();
  renderOrders();
  updateNavBadges();
  showToast(`Order ${order.code} received! View it in My Orders.`);
  navigate("track");
}

// Reservations
function handleQuickReserve(event) {
  event.preventDefault();
  const form = event.target;
  const resForm = document.getElementById("reservation-form");
  if (resForm) {
    resForm.date.value = form.date.value;
    resForm.time.value = form.time.value;
    resForm.party_size.value = form.party_size.value;
  }
  navigate("reservations");
}

function handleReservationSubmit(event) {
  event.preventDefault();
  const form = event.target;
  const reservation = {
    code: generateCode("RES"),
    date: form.date.value,
    time: form.time.value,
    partySize: form.party_size.value,
    seating: form.seating.value,
    guestName: form.guest_name.value.trim(),
    phone: form.guest_phone.value.trim(),
    email: form.guest_email.value.trim(),
    requests: form.requests.value.trim(),
    createdAt: new Date().toLocaleString(),
  };

  if (!reservation.guestName || !reservation.phone || !reservation.date) {
    showToast("Please fill in your name, phone number, and date.");
    return;
  }

  state.reservations.unshift(reservation);
  saveJson(STORAGE_KEYS.reservations, state.reservations);
  form.reset();
  setDefaultDates();
  renderReservations();
  showToast(`Table confirmed! Reservation code: ${reservation.code}`);
}

function renderReservations() {
  const wrap = document.getElementById("saved-reservations-list");
  if (!wrap) return;

  if (state.reservations.length === 0) {
    wrap.innerHTML = `<p style="font-size: 0.875rem; color: var(--text-muted); margin: 0;">Your confirmed table reservations on this device will appear here.</p>`;
    return;
  }

  wrap.innerHTML = state.reservations
    .map(
      (r) => `
        <div class="card" style="padding: 1.15rem; margin-bottom: 0.75rem;">
          <div style="display: flex; justify-content: space-between; align-items: center; gap: 0.5rem;">
            <strong class="font-editorial" style="font-size: 1.05rem;">${escapeHtml(r.code)} &middot; ${escapeHtml(r.guestName)}</strong>
            <span class="tag-chip" style="background: #4d5e47; color: #faf7f2;">Confirmed</span>
          </div>
          <p style="margin: 0.4rem 0 0; font-size: 0.85rem; color: var(--text-secondary);">
            ${escapeHtml(r.date)} at ${escapeHtml(r.time)} &middot; ${escapeHtml(r.partySize)} guests &middot; ${escapeHtml(r.seating)}
          </p>
          ${r.requests ? `<p style="margin: 0.35rem 0 0; font-size: 0.8rem; color: var(--text-muted);">Note: ${escapeHtml(r.requests)}</p>` : ""}
        </div>
      `
    )
    .join("");
}

// Orders Tracker
function renderOrders() {
  const wrap = document.getElementById("orders-tracker-list");
  if (!wrap) return;

  const q = state.trackQuery.trim().toLowerCase();
  const list = state.orders.filter(
    (o) => !q || o.code.toLowerCase().includes(q) || o.customerName.toLowerCase().includes(q)
  );

  if (list.length === 0) {
    wrap.innerHTML = `
      <div class="card" style="padding: 2.5rem; text-align: center;">
        <p style="margin: 0 0 1rem; color: var(--text-secondary);">No pickup orders found yet on this device.</p>
        <button type="button" class="btn btn-primary" data-route="menu">Browse Menu &amp; Place an Order</button>
      </div>
    `;
    bindRouteButtons(wrap);
    return;
  }

  wrap.innerHTML = list
    .map(
      (o) => `
        <article class="card" style="padding: 1.5rem; margin-bottom: 1rem;">
          <div style="display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 0.75rem;">
            <div>
              <p class="section-eyebrow" style="margin-bottom: 0.15rem;">Order ${escapeHtml(o.code)}</p>
              <h3 class="font-editorial" style="margin: 0; font-size: 1.35rem;">${escapeHtml(o.customerName)} &middot; ${formatCurrency(o.totalCents)}</h3>
              <p style="margin: 0.25rem 0 0; font-size: 0.8rem; color: var(--text-muted);">
                ${escapeHtml(o.provider)} &middot; ${escapeHtml(o.phone)} &middot; ${escapeHtml(o.createdAt)}
              </p>
            </div>
            <button type="button" class="btn btn-outline btn-sm" data-advance-order="${escapeHtml(o.code)}">
              ${o.status === "ready" ? "Mark Completed" : "Simulate Next Stage →"}
            </button>
          </div>
          <ul style="margin: 1rem 0 0; padding-left: 1.1rem; font-size: 0.875rem; color: var(--text-secondary);">
            ${o.items
              .map(
                (it) =>
                  `<li>${it.qty}× ${escapeHtml(it.name)} (${formatPrice(it.priceCents * it.qty)})</li>`
              )
              .join("")}
          </ul>
          <div class="status-steps">
            <div class="status-step done">1. Received</div>
            <div class="status-step ${o.status === "preparing" ? "current" : "done"}">2. Preparing Over Oak</div>
            <div class="status-step ${o.status === "ready" ? "done" : ""}">3. Ready for Pickup</div>
          </div>
        </article>
      `
    )
    .join("");

  wrap.querySelectorAll("[data-advance-order]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const code = btn.dataset.advanceOrder;
      const order = state.orders.find((o) => o.code === code);
      if (!order) return;
      if (order.status === "preparing") {
        order.status = "ready";
        showToast(`Order ${order.code} is ready for pickup!`);
      } else {
        order.status = "preparing";
      }
      saveJson(STORAGE_KEYS.orders, state.orders);
      renderOrders();
    });
  });
}

function bindRouteButtons(root = document) {
  root.querySelectorAll("[data-route]").forEach((el) => {
    el.addEventListener("click", (e) => {
      e.preventDefault();
      navigate(el.dataset.route);
    });
  });
}

function setDefaultDates() {
  const today = new Date().toISOString().split("T")[0];
  document.querySelectorAll('input[type="date"]').forEach((input) => {
    if (!input.value) input.value = today;
    input.min = today;
  });
}

document.addEventListener("DOMContentLoaded", () => {
  initTheme();
  setDefaultDates();
  renderCarousel();
  restartCarouselTimer();
  renderFeatured();
  renderMenuFilters();
  renderMenuItems();
  renderCart();
  renderReservations();
  renderOrders();
  updateNavBadges();
  bindRouteButtons(document);

  const mobileToggle = document.getElementById("mobile-menu-toggle");
  const mobileDrawer = document.getElementById("mobile-drawer");
  if (mobileToggle && mobileDrawer) {
    mobileToggle.addEventListener("click", () => {
      mobileDrawer.classList.toggle("open");
    });
  }

  const searchInput = document.getElementById("menu-search-input");
  if (searchInput) {
    searchInput.addEventListener("input", (e) => {
      state.search = e.target.value;
      renderMenuItems();
    });
  }

  const trackInput = document.getElementById("track-search-input");
  if (trackInput) {
    trackInput.addEventListener("input", (e) => {
      state.trackQuery = e.target.value;
      renderOrders();
    });
  }

  const quickForm = document.getElementById("quick-reserve-form");
  if (quickForm) quickForm.addEventListener("submit", handleQuickReserve);

  const resForm = document.getElementById("reservation-form");
  if (resForm) resForm.addEventListener("submit", handleReservationSubmit);

  const checkoutForm = document.getElementById("checkout-form");
  if (checkoutForm) checkoutForm.addEventListener("submit", handleCheckoutSubmit);

  const yearEl = document.getElementById("footer-year");
  if (yearEl) yearEl.textContent = String(new Date().getFullYear());

  const initialHash = window.location.hash.replace("#", "") || "home";
  navigate(initialHash);

  window.addEventListener("hashchange", () => {
    const h = window.location.hash.replace("#", "") || "home";
    if (h !== state.route) navigate(h);
  });
});

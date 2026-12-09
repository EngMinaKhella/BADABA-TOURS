const $ = (selector, root = document) => root.querySelector(selector);
const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];

$('#year').textContent = new Date().getFullYear();

const menuToggle = $('.menu-toggle');
menuToggle.addEventListener('click', () => {
  const open = menuToggle.getAttribute('aria-expanded') !== 'true';
  menuToggle.setAttribute('aria-expanded', String(open));
  $('.nav').classList.toggle('nav-open', open);
});
$$('.nav a').forEach(link => link.addEventListener('click', () => {
  $('.nav').classList.remove('nav-open');
  menuToggle.setAttribute('aria-expanded', 'false');
}));

$$('.filter').forEach(button => button.addEventListener('click', () => {
  $$('.filter').forEach(item => item.classList.remove('active'));
  button.classList.add('active');
  const category = button.dataset.filter;
  $$('.trip-card').forEach(card => {
    card.hidden = category !== 'all' && card.dataset.category !== category;
  });
}));

$('#quick-search').addEventListener('click', () => {
  const destination = $('#quick-destination').value;
  const type = $('#quick-type').value;
  if (destination) $('select[name="destination"]').value = destination;
  if (type) $('textarea[name="notes"]').value = `نوع الرحلة المفضل: ${type}`;
});

$$('.destination-card').forEach(card => card.addEventListener('click', () => {
  $('select[name="destination"]').value = card.dataset.place;
}));

async function saveInquiry(data) {
  const { supabaseUrl, supabaseAnonKey } = window.BADA_CONFIG || {};
  if (!supabaseUrl || !supabaseAnonKey) return false;
  const response = await fetch(`${supabaseUrl.replace(/\/$/, '')}/rest/v1/inquiries`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      apikey: supabaseAnonKey,
      Authorization: `Bearer ${supabaseAnonKey}`,
      Prefer: 'return=minimal'
    },
    body: JSON.stringify(data)
  });
  if (!response.ok) throw new Error('تعذر حفظ الطلب في قاعدة البيانات');
  return true;
}

$('#inquiry-form').addEventListener('submit', async event => {
  event.preventDefault();
  const form = event.currentTarget;
  const button = $('.form-submit', form);
  const status = $('.form-status', form);
  const data = Object.fromEntries(new FormData(form));
  data.travelers = Number(data.travelers || 1);
  const text = [
    'مرحباً BADABATOURS، عايز أستفسر عن رحلة.',
    `الاسم: ${data.name}`,
    `رقم الموبايل: ${data.phone}`,
    `الوجهة: ${data.destination}`,
    `عدد المسافرين: ${data.travelers}`,
    data.notes ? `تفاصيل: ${data.notes}` : ''
  ].filter(Boolean).join('\n');
  // Open synchronously from the submit gesture so browsers do not block the WhatsApp tab.
  const whatsappTab = window.open('about:blank', '_blank');
  if (whatsappTab) whatsappTab.location.href = `https://wa.me/20109320891?text=${encodeURIComponent(text)}`;
  button.disabled = true;
  button.innerHTML = 'لحظة واحدة…';
  try {
    let saved = false;
    try { saved = await saveInquiry(data); }
    catch (error) { console.warn(error); }
    status.textContent = saved ? 'تم تسجيل طلبك وفتح واتساب لإرسال التفاصيل.' : whatsappTab ? 'واتساب جاهز برسالتك. اضغط إرسال لإتمام التواصل.' : 'المتصفح منع فتح واتساب. استخدم زر واتساب العائم أو أعد المحاولة.';
  } finally {
    button.disabled = false;
    button.innerHTML = 'ابعت طلبك على واتساب <span>←</span>';
  }
});

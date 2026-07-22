const icons = {
  bell:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/><path d="M10 21h4"/></svg>',
  heart:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8z"/></svg>',
  search:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/></svg>',
  pin:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20 10c0 5-8 11-8 11S4 15 4 10a8 8 0 1 1 16 0z"/><circle cx="12" cy="10" r="2"/></svg>',
  bag:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M5 8h14l-1 13H6L5 8z"/><path d="M9 9V6a3 3 0 0 1 6 0v3"/></svg>',
  star:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m12 2 3 6 7 .9-5 4.8 1.3 6.8L12 17l-6.3 3.5L7 13.7 2 8.9 9 8l3-6z"/></svg>',
  ticket:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M3 7h18v4a2 2 0 0 0 0 4v4H3v-4a2 2 0 0 0 0-4V7z"/><path d="M13 7v12"/></svg>',
  calendar:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M8 3v4m8-4v4M3 10h18"/></svg>',
  headset:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 14v-2a8 8 0 0 1 16 0v2"/><path d="M4 14h3v6H5a2 2 0 0 1-2-2v-2a2 2 0 0 1 1-2zm16 0h-3v6h2a2 2 0 0 0 2-2v-2a2 2 0 0 0-1-2zM17 20c-1 2-3 2-5 2"/></svg>',
  chat:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M21 15a4 4 0 0 1-4 4H8l-5 3V7a4 4 0 0 1 4-4h10a4 4 0 0 1 4 4v8z"/></svg>',
  card:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="2" y="5" width="20" height="14" rx="2"/><path d="M2 10h20M6 15h4"/></svg>',
  user:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="8" r="4"/><path d="M4 22a8 8 0 0 1 16 0"/></svg>',
  truck:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M3 6h11v11H3zM14 10h4l3 3v4h-7z"/><circle cx="7" cy="19" r="2"/><circle cx="18" cy="19" r="2"/></svg>',
  box:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m3 7 9-4 9 4-9 4-9-4zM3 7v10l9 4 9-4V7M12 11v10"/></svg>',
  refresh:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20 7v5h-5M4 17v-5h5"/><path d="M6 9a7 7 0 0 1 12-2l2 5M18 15a7 7 0 0 1-12 2l-2-5"/></svg>',
  phone:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.4 19.4 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 2 .7 2.8a2 2 0 0 1-.4 2.1L8.1 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4 13 13 0 0 0 2.8.7 2 2 0 0 1 1.7 2z"/></svg>',
  shield:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg>',
  clipboard:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="4" y="4" width="16" height="18" rx="2"/><path d="M9 2h6v4H9zM8 11h8M8 16h6"/></svg>',
  mail:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/></svg>',
  invoice:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M5 3h14v18l-3-2-4 2-4-2-3 2V3z"/><path d="M8 8h8M8 12h8M8 16h5"/></svg>',
  grid:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/></svg>',
  help:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="10"/><path d="M9.5 9a2.8 2.8 0 1 1 4.5 2.2c-1.2.8-2 1.3-2 2.8M12 18h.01"/></svg>',
  gift:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M3 9h18v12H3zM12 9v12M2 5h20v4H2z"/><path d="M12 5c-2-5-7-3-5 0h5zm0 0c2-5 7-3 5 0h-5z"/></svg>',
  tag:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20 13 11 22l-9-9V2h11l7 7a3 3 0 0 1 0 4z"/><circle cx="7" cy="7" r="2"/></svg>',
  warehouse:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m3 9 9-6 9 6v12H3V9zM7 13h10M7 17h10M7 21v-8"/></svg>'
};

const services = [
  {id:'order',name:'Order Service',category:'shopping',icon:'bag',tone:'green',description:'Place, view, and manage all your orders.',fields:[['Product or item','text','What would you like to order?'],['Quantity','number','1'],['Delivery address','textarea','Enter your delivery address']]},
  {id:'payment',name:'Payment Services',category:'shopping',icon:'card',tone:'blue',description:'Securely manage payments and saved methods.',fields:[['Amount','number','₹ 0.00'],['Payment method','select',['Credit / debit card','UPI','Net banking','Wallet']],['Reference','text','Order or invoice number']]},
  {id:'contact',name:'Contact Services',category:'support',icon:'phone',tone:'orange',description:'Reach the right team quickly and easily.',fields:[['Your name','text','Full name'],['Email or phone','text','How should we reach you?'],['Message','textarea','Tell us how we can help']]},
  {id:'customer-support',name:'Customer Support',category:'support',icon:'headset',tone:'green',description:'Get personal help from our support team.',fields:[['Issue type','select',['Order issue','Payment issue','Account issue','Technical problem','Other']],['Order ID','text','Optional'],['Describe the issue','textarea','Include any useful details']]},
  {id:'delivery',name:'Delivery & Shipping',category:'shopping',icon:'truck',tone:'blue',description:'Shipping options, estimates, and addresses.',fields:[['From postcode','text','110001'],['To postcode','text','400001'],['Package weight','number','Weight in kg']]},
  {id:'booking',name:'Booking & Appointments',category:'shopping',icon:'calendar',tone:'purple',description:'Book and manage appointments in seconds.',fields:[['Service','select',['Personal consultation','Product demo','Installation','Repair visit']],['Date','date',''],['Preferred time','select',['9:00–11:00 AM','11:00 AM–1:00 PM','2:00–4:00 PM','4:00–6:00 PM']]]},
  {id:'catalog',name:'Product Catalog',category:'shopping',icon:'grid',tone:'yellow',description:'Browse products, collections, and offers.',fields:[['Search products','search','Try “wireless headphones”'],['Category','select',['All categories','Electronics','Home & living','Fashion','Health & beauty']]]},
  {id:'registration',name:'Registration & Login',category:'account',icon:'shield',tone:'green',description:'Create an account or securely sign in.',fields:[['Full name','text','Your full name'],['Email address','email','you@example.com'],['Password','password','At least 8 characters']]},
  {id:'order-tracking',name:'Order Tracking',category:'shopping',icon:'pin',tone:'orange',description:'Follow your package from dispatch to door.',fields:[['Order number','text','e.g. NX-4821'],['Email or phone','text','Used when placing the order']]},
  {id:'returns',name:'Returns & Refunds',category:'shopping',icon:'refresh',tone:'rose',description:'Start a return and track your refund.',fields:[['Order number','text','e.g. NX-4821'],['Reason','select',['Wrong item','Damaged item','Changed my mind','Item not as described']],['Details','textarea','Optional details']]},
  {id:'subscription',name:'Subscription Services',category:'account',icon:'clipboard',tone:'purple',description:'Manage plans, renewals, and preferences.',fields:[['Plan','select',['Nexa Basic — ₹299/mo','Nexa Plus — ₹599/mo','Nexa Premium — ₹999/mo']],['Billing cycle','select',['Monthly','Yearly (save 20%)']]]},
  {id:'reviews',name:'Reviews & Ratings',category:'shopping',icon:'star',tone:'yellow',description:'Share feedback and read real experiences.',fields:[['Product or order','text','Search by name or order number'],['Rating','select',['★★★★★ Excellent','★★★★☆ Good','★★★☆☆ Average','★★☆☆☆ Poor','★☆☆☆☆ Very poor']],['Your review','textarea','What did you think?']]},
  {id:'live-chat',name:'Live Chat',category:'support',icon:'chat',tone:'green',description:'Chat with our team in real time.',special:'chat'},
  {id:'notifications',name:'Email & SMS Notifications',category:'account',icon:'mail',tone:'blue',description:'Choose how and when we contact you.',fields:[['Channel','select',['Email and SMS','Email only','SMS only','Push notifications']],['Notification type','select',['Order updates','Offers and rewards','Account security','All notifications']]]},
  {id:'billing',name:'Invoice & Billing',category:'account',icon:'invoice',tone:'orange',description:'View invoices and update billing details.',fields:[['Invoice number','text','e.g. INV-2026-1042'],['Billing email','email','accounts@example.com']]},
  {id:'wishlist',name:'Wishlist',category:'shopping',icon:'heart',tone:'rose',description:'Save favorites and buy whenever you’re ready.',special:'wishlist'},
  {id:'search',name:'Search Service',category:'shopping',icon:'search',tone:'blue',description:'Find any product, order, or service.',fields:[['What are you looking for?','search','Search NexaHub'],['Search in','select',['Everything','Products','Orders','Help articles']]]},
  {id:'faq',name:'FAQ & Help Center',category:'support',icon:'help',tone:'purple',description:'Quick answers to common questions.',special:'faq'},
  {id:'profile',name:'Profile Management',category:'account',icon:'user',tone:'orange',description:'Keep your personal information up to date.',fields:[['Full name','text','Alex Rivera'],['Email','email','alex@example.com'],['Mobile','tel','+91 98765 43210'],['Address','textarea','Your primary address']]},
  {id:'loyalty',name:'Loyalty & Rewards',category:'account',icon:'gift',tone:'yellow',description:'Earn points and unlock member benefits.',special:'rewards'},
  {id:'coupon',name:'Coupons & Discounts',category:'shopping',icon:'tag',tone:'purple',description:'Discover and apply your available offers.',fields:[['Coupon code','text','Enter promo code'],['Order value','number','₹ 0.00']]},
  {id:'inventory',name:'Inventory & Stock',category:'shopping',icon:'warehouse',tone:'green',description:'Check availability before you shop.',fields:[['Product name or SKU','search','e.g. NX-WH100'],['Location','text','Postcode or city']]}
];

const $ = selector => document.querySelector(selector);
const serviceGrid = $('#serviceGrid');
const drawer = $('#serviceDrawer');
const backdrop = $('#drawerBackdrop');
let activeFilter = 'all';

document.querySelectorAll('[data-icon]').forEach(node => node.innerHTML = icons[node.dataset.icon] || icons.box);

function renderServices(query='') {
  const term = query.trim().toLowerCase();
  const visible = services.filter(s => (activeFilter === 'all' || s.category === activeFilter) && `${s.name} ${s.description}`.toLowerCase().includes(term));
  serviceGrid.innerHTML = visible.map(s => `<button class="service-card" data-service="${s.id}"><span class="service-icon tone-${s.tone}">${icons[s.icon]}</span><h3>${s.name}</h3><p>${s.description}</p><span class="card-arrow">→</span></button>`).join('');
  $('#emptyState').hidden = visible.length !== 0;
}

function fieldMarkup(field, index) {
  const [label,type,value] = field;
  const id = `field-${index}`;
  if(type === 'select') return `<div class="field"><label for="${id}">${label}</label><select id="${id}" required>${value.map(v=>`<option>${v}</option>`).join('')}</select></div>`;
  if(type === 'textarea') return `<div class="field"><label for="${id}">${label}</label><textarea id="${id}" placeholder="${value}" required></textarea></div>`;
  return `<div class="field"><label for="${id}">${label}</label><input id="${id}" type="${type}" placeholder="${value}" ${type==='number'?'min="1"':''} required></div>`;
}

function specialMarkup(service) {
  if(service.special === 'chat') return `<div class="chat-window" id="chatWindow"><div class="message agent">Hi Alex! 👋 I’m Maya from NexaHub. How can I help today?</div></div><form class="chat-input" id="chatForm"><input id="chatMessage" aria-label="Chat message" placeholder="Type your message..." required><button class="primary-btn">Send</button></form>`;
  if(service.special === 'wishlist') return `<div class="quick-list" id="wishlistItems"><div class="quick-item"><b>Wireless Headphones</b><span>₹4,999</span></div><div class="quick-item"><b>Travel Backpack</b><span>₹2,299</span></div></div><button class="primary-btn" data-action="browse">Browse products</button>`;
  if(service.special === 'faq') return `<div class="quick-list"><button class="quick-item faq-item"><b>Where is my order?</b><span>+</span></button><button class="quick-item faq-item"><b>How do I return an item?</b><span>+</span></button><button class="quick-item faq-item"><b>When will I receive my refund?</b><span>+</span></button><button class="quick-item faq-item"><b>How do reward points work?</b><span>+</span></button></div>`;
  if(service.special === 'rewards') return `<div class="result-card"><small>GOLD MEMBER</small><h3>2,480 points</h3><p>You’re 520 points away from your next ₹250 reward.</p></div><div class="quick-list"><div class="quick-item"><b>Birthday bonus</b><span>+500 pts</span></div><div class="quick-item"><b>Refer a friend</b><span>+1,000 pts</span></div></div><button class="primary-btn" data-action="redeem">Redeem points</button>`;
  return '';
}

function openService(id) {
  const service = services.find(s => s.id === id);
  if(!service) return;
  $('#drawerIcon').className = `drawer-icon tone-${service.tone}`;
  $('#drawerIcon').innerHTML = icons[service.icon];
  $('#drawerCategory').textContent = service.category;
  $('#drawerTitle').textContent = service.name;
  $('#drawerDescription').textContent = service.description;
  $('#drawerContent').innerHTML = service.special ? specialMarkup(service) : `<form class="service-form" id="serviceForm">${service.fields.map(fieldMarkup).join('')}<button class="primary-btn">${actionLabel(service.id)}</button></form>`;
  drawer.dataset.activeService = service.id;
  drawer.classList.add('open'); backdrop.classList.add('open'); drawer.setAttribute('aria-hidden','false'); document.body.style.overflow='hidden';
  setTimeout(()=>drawer.querySelector('input,select,textarea,button')?.focus(),250);
}

function actionLabel(id) {
  const labels={order:'Place order',payment:'Continue securely',contact:'Send message','customer-support':'Create support request',delivery:'Get shipping estimate',booking:'Confirm appointment',catalog:'Browse products',registration:'Create account','order-tracking':'Track my order',returns:'Start return',subscription:'Choose this plan',reviews:'Submit review',notifications:'Save preferences',billing:'Find invoice',search:'Search now',profile:'Save profile',coupon:'Apply coupon',inventory:'Check availability'};
  return labels[id] || 'Continue';
}

function closeDrawer(){drawer.classList.remove('open');backdrop.classList.remove('open');drawer.setAttribute('aria-hidden','true');document.body.style.overflow='';}
function showToast(message){const toast=$('#toast');toast.textContent=message;toast.classList.add('show');clearTimeout(showToast.timer);showToast.timer=setTimeout(()=>toast.classList.remove('show'),2800)}

document.addEventListener('click', event => {
  const serviceTarget=event.target.closest('[data-service]');
  if(serviceTarget){openService(serviceTarget.dataset.service);return;}
  const filter=event.target.closest('[data-filter]');
  if(filter){activeFilter=filter.dataset.filter;document.querySelectorAll('[data-filter]').forEach(b=>b.classList.toggle('active',b===filter));renderServices($('#globalSearch').value);return;}
  if(event.target.closest('.faq-item')){const item=event.target.closest('.faq-item');const answers={'Where is my order?':'Open Order Tracking and enter your order number. Live delivery updates appear instantly.','How do I return an item?':'Returns can be started within 30 days from the Returns & Refunds service.','When will I receive my refund?':'Most refunds reach the original payment method within 5–7 business days.','How do reward points work?':'Earn one point per ₹10 spent. Gold members receive bonus points and early access.'};const key=item.querySelector('b').textContent;item.outerHTML=`<div class="result-card"><h3>${key}</h3><p>${answers[key]}</p></div>`;}
  const action=event.target.closest('[data-action]');if(action){showToast(action.dataset.action==='redeem'?'Rewards redemption opened':'Product catalog opened');}
});

document.addEventListener('submit', event => {
  event.preventDefault();
  if(event.target.id==='globalSearchForm'){document.querySelector('#services').scrollIntoView();renderServices($('#globalSearch').value);return;}
  if(event.target.id==='chatForm'){const input=$('#chatMessage');if(!input.value.trim())return;$('#chatWindow').insertAdjacentHTML('beforeend',`<div class="message user">${input.value.replace(/[<>]/g,'')}</div>`);input.value='';setTimeout(()=>{$('#chatWindow').insertAdjacentHTML('beforeend','<div class="message agent">Thanks for sharing that. I’m checking it now—one moment please.</div>');$('#chatWindow').scrollTop=$('#chatWindow').scrollHeight},650);return;}
  if(event.target.id==='serviceForm'){const id=drawer.dataset.activeService;if(id==='order-tracking'){$('#drawerContent').insertAdjacentHTML('afterbegin','<div class="result-card"><small>ORDER #NX-4821 · IN TRANSIT</small><h3>Arriving today by 7:00 PM</h3><p>Your package left the local delivery center at 10:42 AM.</p></div>');event.target.querySelector('button').textContent='Refresh tracking';}else{showToast(`${services.find(s=>s.id===id).name}: request saved`);closeDrawer();}}
});

$('#globalSearch').addEventListener('input',e=>renderServices(e.target.value));
document.querySelectorAll('[data-search]').forEach(b=>b.addEventListener('click',()=>{$('#globalSearch').value=b.dataset.search;renderServices(b.dataset.search);document.querySelector('#services').scrollIntoView()}));
$('#clearSearch').addEventListener('click',()=>{$('#globalSearch').value='';activeFilter='all';document.querySelectorAll('[data-filter]').forEach(b=>b.classList.toggle('active',b.dataset.filter==='all'));renderServices()});
$('#drawerClose').addEventListener('click',closeDrawer);backdrop.addEventListener('click',closeDrawer);
document.addEventListener('keydown',e=>{if(e.key==='Escape')closeDrawer();if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='k'){e.preventDefault();$('#globalSearch').focus();}});
$('#announcementClose').addEventListener('click',e=>e.currentTarget.parentElement.remove());
$('#profileButton').addEventListener('click',()=>openService('profile'));$('#wishlistButton').addEventListener('click',()=>openService('wishlist'));$('#notificationButton').addEventListener('click',()=>openService('notifications'));
$('#privacyButton').addEventListener('click',()=>showToast('Privacy preferences are up to date'));
$('#menuButton').addEventListener('click',()=>{document.querySelector('#services').scrollIntoView()});

renderServices();

(() => {
  const cfg = window.REHMAT_CONFIG || {};
  const ready = cfg.SUPABASE_URL?.startsWith('https://') && cfg.SUPABASE_ANON_KEY && !cfg.SUPABASE_URL.includes('YOUR_');
  const db = ready ? window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY) : null;
  const fallbackServices = [
    ['Aadhaar Print & Lamination','Aadhaar document printing and lamination assistance.','₹80','▤'],['PAN Card Services','New PAN applications and correction assistance.','₹300','▣'],['Income Certificate','Help with income certificate applications.','₹250','▧'],['Caste Certificate','Application assistance for caste certificates.','₹300','▤'],['Residence Certificate','Residence certificate application support.','₹300','⌂'],['EPFO Fund Services','Assistance with eligible EPFO claim processes.','₹200','₹'],['E-Shram Card','Registration support for eligible workers.','Contact us','♧'],['Ayushman Card','Guidance with Ayushman card services.','Contact us','✚'],['Voter Card Services','New voter registration and correction assistance.','₹250','▣'],['Passport Size Photos','Passport-size photo printing.','₹50','▧'],['Resume / CV Making','Professional resume preparation.','₹50','▤'],['Photocopy & Scanning','Document photocopy and digital scanning.','Contact us','▧'],['Online Job Forms','Assistance with online recruitment forms.','Contact us','✦'],['Train Ticket Booking','Train ticket booking assistance only.','Contact us','⌁'],['Lamination','A4 and ID-card lamination services.','₹35 onwards','▣'],['Birth Certificate','Guidance with birth certificate applications.','₹400','▤']
  ];
  const iconFor = (s) => s.icon || '✦';
  function renderServices(rows) {
    const grid = document.getElementById('serviceGrid');
    grid.innerHTML = rows.map(s => `<article class="service-card"><div class="service-icon">${escapeHtml(iconFor(s))}</div><h3>${escapeHtml(s.name)}</h3><p>${escapeHtml(s.description || '')}</p><span class="service-price">${escapeHtml(s.price || 'Contact us')}</span><span class="service-arrow">↗</span></article>`).join('');
  }
  function escapeHtml(v='') { return String(v).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])); }
  function applySettings(s={}) {
    const announcement = document.getElementById('announcement'); if (s.announcement) announcement.textContent = s.announcement;
    document.getElementById('phoneText').textContent = s.phone || 'Add your phone number';
    document.getElementById('addressText').textContent = s.address || 'Add your shop address';
    document.getElementById('hoursText').textContent = s.hours || 'Please contact us for timings';
    const number = (s.whatsapp || cfg.WHATSAPP_NUMBER || '').replace(/\D/g,'');
    const href = number ? `https://wa.me/${number}` : 'https://wa.me/';
    document.getElementById('whatsappLink').href = href; document.getElementById('floatingWhatsapp').href = href;
  }
  async function load() {
    document.getElementById('year').textContent = new Date().getFullYear();
    renderServices(fallbackServices.map(([name,description,price,icon],i)=>({id:i,name,description,price,icon})));
    applySettings({whatsapp:cfg.WHATSAPP_NUMBER});
    if (!db) { document.getElementById('noticeList').innerHTML = '<div class="empty-notice">Connect your Supabase project to publish live notices and manage website content from the admin panel.</div>'; return; }
    const [services, notices, settings] = await Promise.all([
      db.from('services').select('*').eq('active',true).order('sort_order'),
      db.from('notices').select('*').eq('published',true).order('created_at',{ascending:false}).limit(5),
      db.from('site_settings').select('*').eq('id',1).maybeSingle()
    ]);
    if (services.data?.length) renderServices(services.data);
    if (settings.data) applySettings(settings.data);
    if (notices.data) document.getElementById('noticeList').innerHTML = notices.data.length ? notices.data.map(n=>`<article class="notice-item"><span class="notice-date">${new Date(n.created_at).toLocaleDateString('en-IN',{day:'2-digit',month:'short',year:'numeric'})}</span><b>${escapeHtml(n.title)}</b><small>${escapeHtml(n.body || '')}${n.link_url ? ` <a href="${escapeHtml(n.link_url)}" target="_blank" rel="noopener">Read more ↗</a>` : ''}</small></article>`).join('') : '<div class="empty-notice">No announcements right now. Please check again soon.</div>';
    const gallery = await db.storage.from('gallery').list('',{limit:12,sortBy:{column:'created_at',order:'desc'}});
    if (gallery.data?.length) document.getElementById('publicGallery').innerHTML = gallery.data.map(f=>{const {data:u}=db.storage.from('gallery').getPublicUrl(f.name);return `<img src="${escapeHtml(u.publicUrl)}" alt="Rehmat Internet Cafe gallery" loading="lazy">`;}).join('');
  }
  document.getElementById('menuToggle').addEventListener('click',()=>document.getElementById('mainNav').classList.toggle('open'));
  document.querySelectorAll('#mainNav a').forEach(a=>a.addEventListener('click',()=>document.getElementById('mainNav').classList.remove('open')));
  load().catch(err=>console.error('Website content could not be loaded:',err));
})();

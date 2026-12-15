const menu=document.querySelector('.menu');
const navWrap=document.querySelector('.nav');
if(menu) menu.addEventListener('click',()=>navWrap.classList.toggle('open'));
document.querySelectorAll('nav a').forEach(a=>a.addEventListener('click',()=>navWrap.classList.remove('open')));

const slides=[...document.querySelectorAll('.slide')];
const title=document.getElementById('slideTitle');
const cards=[
{title:'Secure AI-Powered Platform',one:['🔐','Secure Access','Authorized Login','Role-based business security'],two:['🤖','AIMS Platform','AI-Powered','Intelligence built into operations'],three:['☁️','Flexible Deployment','Local + Cloud','Desktop, server or cloud']},
{title:'AI Operations Center',one:['📊','Inventory Health','Live Risk Score','See priorities immediately'],two:['🧠','AI Operations Brief','Recommended Next Step','Know what action to take'],three:['⚡','Business Snapshot','Live KPIs','Everything within seconds']},
{title:'AI Intelligence Center',one:['📋','Executive Briefing','What Happened','Clear management summary'],two:['💡','Decision Support','Why It Matters','Business impact explained'],three:['🎯','Priority Actions','What To Do Next','Critical-to-positive guidance']},
{title:'Product Master',one:['📦','Product Control','302 Products','Complete master records'],two:['💰','Inventory Value','$224.36','Live valuation visibility'],three:['🔎','Fast Search','SKU · Barcode · Supplier','Find products instantly']},
{title:'Smart Import Wizard',one:['📥','Excel Import','Six Guided Steps','Upload through final import'],two:['🧩','AI Mapping','Smart Data Matching','Reduce manual setup'],three:['✅','Data Quality','Validate Before Import','Clean and verify records']},
{title:'Smart Finder',one:['🔍','Search Options','Name · Code · Barcode','Multiple ways to find items'],two:['📷','AI Identification','Photo + Part Number','Find anything instantly'],three:['🎙️','Future Ready','Voice Search','Planned next-phase capability']},
{title:'Inventory Financial Intelligence',one:['💵','Known Inventory Value','$224.36','Completed-cost valuation'],two:['📈','Cost Completeness','30.1%','See missing cost information'],three:['🧾','Financial Control','Cost Head Analysis','Understand investment concentration']},
{title:'AI Vision',one:['📸','Photo Recognition','Identify a Product','Use a clear part photograph'],two:['🧠','AI Comparison','Verified Images','Match against inventory references'],three:['⚙️','Industrial Identification','Labels + Markings','Improve recognition results']},
{title:'Database Intelligence',one:['🟢','System Health','Operational','Live platform monitoring'],two:['🐘','Database Engine','PostgreSQL','Shared multi-user performance'],three:['🗄️','Deployment Options','SQLite · Server · Cloud','Choose what fits your business']},
{title:'QuickBooks Integration',one:['qb','Accounting Connector','QuickBooks Online','Customer and supplier sync'],two:['🔄','Synchronization','Products + Purchase Orders','Control connected records'],three:['🔌','Future Connectors','Sage · Xero','Built for continued growth']}
];

function setCard(prefix,data){
  const icon=document.getElementById(prefix+'Icon'),label=document.getElementById(prefix+'Label'),value=document.getElementById(prefix+'Value'),detail=document.getElementById(prefix+'Detail');
  if(!icon)return;
  icon.textContent=data[0];label.textContent=data[1];value.textContent=data[2];detail.textContent=data[3];
}
if(slides.length){
  let index=0;
  setInterval(()=>{
    slides[index].classList.remove('active');
    index=(index+1)%slides.length;
    slides[index].classList.add('active');
    const info=cards[index];
    title.textContent=info.title;
    setCard('card1',info.one);setCard('card2',info.two);setCard('card3',info.three);
  },4800);
}

const observer=new IntersectionObserver(entries=>entries.forEach(e=>{if(e.isIntersecting)e.target.classList.add('visible')}),{threshold:.12});
document.querySelectorAll('.reveal').forEach(el=>observer.observe(el));
const year=document.getElementById('year');if(year)year.textContent=new Date().getFullYear();
const form=document.getElementById('demoForm');
if(form&&!form.getAttribute('action'))form.addEventListener('submit',e=>{e.preventDefault();document.getElementById('formNote').textContent='Thank you. This form will be connected to your professional email after the domain is finalized.';e.target.reset();});


// Invoice Professional animated showcase — same visual behavior as AIMS
const invoiceSlides=[...document.querySelectorAll('.invoice-slide')];
const invoiceTitle=document.getElementById('invoiceSlideTitle');
const invoiceCards=[{"title": "Invoice Professional Overview", "one": ["🧾", "One Workspace", "Invoice Professional", "Invoicing, payments, quotes and expenses"], "two": ["✨", "Practical AI", "Review First", "You approve drafts before saving"], "three": ["☁️", "Browser Access", "Work Anywhere", "Open your company workspace online"]}, {"title": "ThinkRight AI Assistant", "one": ["✨", "Natural Language", "Describe the Job", "AI prepares a structured draft"], "two": ["🧠", "Human Review", "You Stay in Control", "Review before anything is saved"], "three": ["⚡", "Less Re-entry", "Create a Draft", "Start from the work you completed"]}, {"title": "AI Receipt Scanning", "one": ["📷", "Expense Capture", "Scan or Upload", "Camera, JPG, PNG and PDF"], "two": ["🧾", "Document Reading", "Review the Details", "Check the extracted expense fields"], "three": ["➕", "Manual Entry", "No Receipt Required", "Enter an expense yourself"]}, {"title": "Create an Invoice", "one": ["🧾", "Clear Documents", "Itemized Work", "Labour, materials or fixed-price jobs"], "two": ["📅", "Billing Details", "Dates & Terms", "Customer, invoice date and due date"], "three": ["📧", "Business Email", "Send to Customers", "Use your connected company mailbox"]}, {"title": "Create an Estimate", "one": ["📝", "Scope of Work", "Readable Bullets", "Keep each work item on its own line"], "two": ["✍️", "Customer Approval", "Electronic Signatures", "Email a private signing link"], "three": ["🔁", "Quote to Invoice", "Reuse the Details", "Convert accepted work without re-entry"]}, {"title": "Customer Management", "one": ["👥", "Billing Contacts", "Keep Details Together", "Company, contact name and address"], "two": ["📧", "Email Recipients", "Primary + Secondary", "Keep billing contacts ready"], "three": ["🧾", "Connected Records", "Quotes & Invoices", "Select saved customers in your work"]}, {"title": "Smart Excel Import", "one": ["📥", "Existing Records", "Import from Excel", "Bring your invoice history with you"], "two": ["🧩", "Guided Mapping", "Analyze & Review", "Recognize common invoice headings"], "three": ["✅", "Duplicate Handling", "Review Before Import", "Skip or replace duplicate invoice numbers"]}, {"title": "Company Users & Roles", "one": ["👥", "Team Access", "Add Company Users", "Keep your team in one workspace"], "two": ["🔐", "Account Roles", "Assign a Role", "Set the role for each company user"], "three": ["🏢", "Company Separation", "Separate Workspaces", "Keep each company’s records together"]}];
function setInvoiceCard(n,data){
  const icon=document.getElementById('invoiceCard'+n+'Icon'),label=document.getElementById('invoiceCard'+n+'Label'),value=document.getElementById('invoiceCard'+n+'Value'),detail=document.getElementById('invoiceCard'+n+'Detail'),box=document.getElementById('invoiceCard'+n);
  if(!icon)return;
  if(box)box.classList.add('changing');
  setTimeout(()=>{icon.textContent=data[0];label.textContent=data[1];value.textContent=data[2];detail.textContent=data[3];if(box)box.classList.remove('changing')},180);
}
if(invoiceSlides.length){
  let invoiceIndex=0, paused=window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const pauseButton=document.querySelector('[data-invoice-pause]');
  const openButton=document.querySelector('[data-invoice-open]');
  const syncPause=()=>{if(pauseButton){pauseButton.textContent=paused?'Play slideshow':'Pause slideshow';pauseButton.setAttribute('aria-pressed',String(paused))}};
  if(pauseButton)pauseButton.addEventListener('click',()=>{paused=!paused;syncPause()});
  syncPause();
  const advanceInvoiceShowcase=()=>{
    if(!paused && !document.hidden){
      invoiceSlides[invoiceIndex].classList.remove('active');
      invoiceIndex=(invoiceIndex+1)%invoiceSlides.length;
      invoiceSlides[invoiceIndex].classList.add('active');
      const info=invoiceCards[invoiceIndex];
      if(invoiceTitle)invoiceTitle.textContent=info.title;
      setInvoiceCard(1,info.one);setInvoiceCard(2,info.two);setInvoiceCard(3,info.three);
    }
    window.setTimeout(advanceInvoiceShowcase,6500);
  };
  window.setTimeout(advanceInvoiceShowcase,6500);
  if(openButton)openButton.addEventListener('click',()=>{
    paused=true;syncPause();
    const image=invoiceSlides[invoiceIndex].querySelector('img');
    openInvoiceImage(image.getAttribute('src'),image.alt);
  });
}

// Homepage unified product tabs
const productTabs=[...document.querySelectorAll('.product-tab')];
const productPanels=[...document.querySelectorAll('.product-panel')];
productTabs.forEach(tab=>tab.addEventListener('click',()=>{
  const name=tab.dataset.product;
  productTabs.forEach(t=>t.classList.toggle('active',t===tab));
  productPanels.forEach(panel=>panel.classList.toggle('active',panel.dataset.panel===name));
}));

// Readable full-size previews of the actual product screenshots.
function openInvoiceImage(src,caption){
  let dialog=document.getElementById('invoiceImageDialog');
  if(!dialog){
    dialog=document.createElement('dialog');dialog.id='invoiceImageDialog';dialog.className='invoice-image-dialog';
    dialog.setAttribute('aria-labelledby','invoiceImageCaption');
    dialog.innerHTML='<div class="invoice-dialog-bar"><p id="invoiceImageCaption"></p><button type="button" class="preview-control">Close preview</button></div><img alt="">';
    document.body.appendChild(dialog);
    dialog.querySelector('button').addEventListener('click',()=>dialog.close());
    dialog.addEventListener('click',event=>{if(event.target===dialog)dialog.close()});
  }
  dialog.querySelector('img').src=src;dialog.querySelector('img').alt=caption;
  dialog.querySelector('p').textContent=caption;dialog.showModal();
}
document.querySelectorAll('[data-invoice-image]').forEach(button=>button.addEventListener('click',()=>openInvoiceImage(button.dataset.invoiceImage,button.dataset.caption)));

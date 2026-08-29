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
if(form)form.addEventListener('submit',e=>{e.preventDefault();document.getElementById('formNote').textContent='Thank you. This form will be connected to your professional email after the domain is finalized.';e.target.reset();});


// Invoice Professional animated showcase — same visual behavior as AIMS
const invoiceSlides=[...document.querySelectorAll('.invoice-slide')];
const invoiceTitle=document.getElementById('invoiceSlideTitle');
const invoiceCards=[
  {title:'Business Dashboard',one:['📊','Business Overview','Live Dashboard','Revenue, cash, expenses and status'],two:['💵','Cash Visibility','Revenue + Net Cash','See business performance quickly'],three:['☁️','Cloud Platform','Work Anywhere','Secure browser-based access']},
  {title:'ThinkRight AI Assistant',one:['✨','Natural Language','Describe the Job','AI prepares a structured draft'],two:['🧠','ThinkRight AI','Human in Control','Review before save or send'],three:['⚡','Faster Workflow','Less Typing','Turn job details into a draft']},
  {title:'AI Receipt Intelligence',one:['📷','Receipt Capture','Camera or Upload','JPG, PNG and PDF supported'],two:['🤖','AI Document Reading','Extract Details','Reduce repetitive data entry'],three:['✅','Review First','You Approve','Nothing is recorded blindly']},
  {title:'Professional Invoicing',one:['🧾','Invoice Workflow','Fast Creation','Customer, labour, material or job'],two:['🔢','Smart Numbering','Automatic','Separate numbering by company'],three:['📧','Customer Delivery','Email Ready','Professional business documents']},
  {title:'Quotes to Invoices',one:['📝','Create Quotes','Professional Estimates','Prepare work before invoicing'],two:['✅','Approval Workflow','Quote to Invoice','Move accepted work forward'],three:['🔁','Reuse Data','No Re-entry','Keep the workflow connected']},
  {title:'Business Reporting',one:['📊','Business Reports','Sales + Expenses','Understand what is happening'],two:['📄','Professional Output','PDF + Print','Share management-ready reports'],three:['📈','Excel Export','Analyze Further','Keep your data portable']},
  {title:'Smart Excel Import',one:['📥','Existing Records','Import History','Bring invoice data into ThinkRight'],two:['🧩','Smart Mapping','Recognize Columns','Match common invoice headings'],three:['✅','Safe Review','Preview First','Verify before final import']}
];
function setInvoiceCard(n,data){
  const icon=document.getElementById('invoiceCard'+n+'Icon'),label=document.getElementById('invoiceCard'+n+'Label'),value=document.getElementById('invoiceCard'+n+'Value'),detail=document.getElementById('invoiceCard'+n+'Detail'),box=document.getElementById('invoiceCard'+n);
  if(!icon)return;
  if(box)box.classList.add('changing');
  setTimeout(()=>{icon.textContent=data[0];label.textContent=data[1];value.textContent=data[2];detail.textContent=data[3];if(box)box.classList.remove('changing')},180);
}
if(invoiceSlides.length){
  let invoiceIndex=0;
  // Give the two strongest AI demonstrations more time on screen.
  const invoiceDurations=[4800,7000,7000,4800,4800,5200,5200];
  const advanceInvoiceShowcase=()=>{
    invoiceSlides[invoiceIndex].classList.remove('active');
    invoiceIndex=(invoiceIndex+1)%invoiceSlides.length;
    invoiceSlides[invoiceIndex].classList.add('active');
    const info=invoiceCards[invoiceIndex];
    if(invoiceTitle)invoiceTitle.textContent=info.title;
    setInvoiceCard(1,info.one);setInvoiceCard(2,info.two);setInvoiceCard(3,info.three);
    window.setTimeout(advanceInvoiceShowcase,invoiceDurations[invoiceIndex]||5000);
  };
  window.setTimeout(advanceInvoiceShowcase,invoiceDurations[0]);
}

// Homepage unified product tabs
const productTabs=[...document.querySelectorAll('.product-tab')];
const productPanels=[...document.querySelectorAll('.product-panel')];
productTabs.forEach(tab=>tab.addEventListener('click',()=>{
  const name=tab.dataset.product;
  productTabs.forEach(t=>t.classList.toggle('active',t===tab));
  productPanels.forEach(panel=>panel.classList.toggle('active',panel.dataset.panel===name));
}));

/* Shared helpers for Attendance & Payroll pages (same keys/format as the rest of the system) */
const USER_KEY="pasan_user",LOG_KEY="pasan_log",EMP_KEY="pasan_employees",ATT_KEY="pasan_attendance",PAY_KEY="pasan_payroll";
const $=id=>document.getElementById(id);
const load=(k,f)=>{try{return JSON.parse(localStorage.getItem(k))??f}catch(e){return f}};
const save=(k,v)=>localStorage.setItem(k,JSON.stringify(v));
const currentUser=()=>load(USER_KEY,null);
const esc=s=>String(s??"").replace(/[&<>"]/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"}[c]));
const peso=n=>"₱ "+Number(n||0).toLocaleString("en-PH",{minimumFractionDigits:2,maximumFractionDigits:2});
const isoDate=d=>{const z=new Date(d.getTime()-d.getTimezoneOffset()*6e4);return z.toISOString().slice(0,10)};
const WORK={start:"08:00",hours:8,breakH:1,otMult:1.25};
const toMin=t=>{if(!t)return null;const[h,m]=t.split(":").map(Number);return h*60+m};
function calc(rec){ // -> {hours, late, ot}
  if(!rec||!rec.in)return{hours:0,late:0,ot:0};
  const late=Math.max(0,toMin(rec.in)-toMin(WORK.start));
  if(!rec.out)return{hours:0,late,ot:0};
  let h=(toMin(rec.out)-toMin(rec.in))/60;if(h>5)h-=WORK.breakH;h=Math.max(0,h);
  return{hours:h,late,ot:Math.max(0,h-WORK.hours)};
}
function logAction(icon,text){const l=load(LOG_KEY,[]),u=currentUser();l.unshift({time:new Date().toISOString(),icon,text,by:u?u.name:"System"});save(LOG_KEY,l.slice(0,300))}
function logout(){if(confirm("Log out of Pasan Hardware?")){logAction("🚪","Logged out");localStorage.removeItem(USER_KEY);location.href="login.html"}}
function toast(m){const t=$("toast");t.textContent="✅ "+m;t.classList.add("show");setTimeout(()=>t.classList.remove("show"),2200)}
function buildHeader(active){
  const u=currentUser();if(!u){location.href="login.html";return}
  const links=[["home","Home"],["products","Product List"],["customers","Customers"],["credit","Credit"],["inventory","Inventory"],["sales","Sales"],["stock_in","Purchases"],["attendance","Attendance"],["payroll","Payroll"],["activity","Activity Log"]];
  const ini=u.name.split(/\s+/).map(w=>w[0]).join("").slice(0,2).toUpperCase();
  $("app-header").innerHTML=`<header><div class="brand"><div class="logo">PH</div><div><h1>Pasan Hardware</h1><span>Inventory Management System</span></div></div>
  <nav>${links.map(([f,n])=>`<a href="${f}.html"${f===active?' class="active"':""}>${n}</a>`).join("")}</nav>
  <div class="user"><div class="user-chip" id="accountChip"><div class="avatar">${esc(ini)}</div><div style="font-size:13px">${esc(u.name)}<br><span style="opacity:.7">${esc(u.role)}</span></div><span style="font-size:10px;opacity:.8">▼</span></div>
  <div class="user-menu" id="userMenu"><div class="user-menu-head"><b>${esc(u.name)}</b><br><span style="opacity:.75;font-size:11px">${esc(u.role)} · @${esc(u.username)}</span></div><button class="user-menu-item" onclick="logout()">🚪 Log Out</button></div></div></header>`;
  $("accountChip").onclick=e=>{e.stopPropagation();$("userMenu").classList.toggle("show")};
  document.addEventListener("click",()=>$("userMenu").classList.remove("show"));
}

(() => {
  'use strict';
  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];
  const panels = $$('.lesson');
  const n = panels.length;
  // Session 10 has independent local progress.
  const KEY = 'dbm-session10-schema-evolution-progress-v2';
  const THEME = 'dbm-session10-schema-evolution-theme-v1';
  let state = { completed: [], values: {} };
  try {
    const saved = JSON.parse(localStorage.getItem(KEY) || 'null');
    if (saved && Array.isArray(saved.completed) && saved.values && typeof saved.values === 'object') {
      state = {completed:[...new Set(saved.completed.filter(i => Number.isInteger(i) && i >= 0 && i < n))],values:saved.values};
    }
  } catch { $('#s6-storage-status').textContent = 'Progress storage unavailable. Keep your own notes.'; }
  const persist = () => {
    try { localStorage.setItem(KEY, JSON.stringify(state)); }
    catch { $('#s6-storage-status').textContent = 'Progress storage unavailable. Keep your own notes.'; }
  };
  let current = 0, timer;
  const toast = message => {
    const el = $('#s6-toast'); el.textContent=message; el.classList.add('show');
    clearTimeout(timer); timer=setTimeout(() => el.classList.remove('show'),2200);
  };
  const setMenu = open => {
    document.body.classList.toggle('nav-open',open);
    $('#s6-menu').setAttribute('aria-expanded',String(open));
    $('#s6-scrim').hidden=!open;
    if(open) $('.step-link.active')?.focus();
  };
  const render = () => {
    $$('.step-link').forEach((el,i)=>{
      el.classList.toggle('active',i===current);
      el.classList.toggle('done',state.completed.includes(i));
      if(i===current)el.setAttribute('aria-current','step'); else el.removeAttribute('aria-current');
    });
    $$('[data-complete]').forEach(el=>{
      const done=state.completed.includes(Number(el.dataset.complete));
      el.setAttribute('aria-pressed',String(done));
      el.textContent=done?'✓ Step complete':'✓ Mark step complete';
    });
    $('#s6-progress-text').textContent=state.completed.length+' / '+n;
    $('#s6-progress').setAttribute('aria-valuenow',String(state.completed.length));
    $('#s6-progress-fill').style.width=(100*state.completed.length/n)+'%';
  };
  const show = (index, updateHash=true, focus=true) => {
    current=Math.max(0,Math.min(n-1,index)); panels.forEach((p,i)=>p.hidden=i!==current);
    render(); setMenu(false);
    if(updateHash){try{history.replaceState(null,'','#step-'+String(current+1).padStart(2,'0'));}catch{location.hash='#step-'+String(current+1).padStart(2,'0');}}
    if(focus){window.scrollTo({top:0,behavior:matchMedia('(prefers-reduced-motion: reduce)').matches?'auto':'smooth'});$('#s6-title-'+current).focus({preventScroll:true});}
  };
  $$('.step-link').forEach(el=>el.addEventListener('click',()=>show(Number(el.dataset.step))));
  $$('[data-prev]').forEach(el=>el.addEventListener('click',()=>show(current-1)));
  $$('[data-next]').forEach(el=>el.addEventListener('click',()=>show(current+1)));
  $$('[data-complete]').forEach(el=>el.addEventListener('click',()=>{
    const i=Number(el.dataset.complete);
    if(state.completed.includes(i)){state.completed=state.completed.filter(x=>x!==i);toast('Step reopened.');}
    else{state.completed.push(i);toast('Step saved as complete.');}
    persist();render();
  }));
  $('#s6-menu').addEventListener('click',()=>setMenu(!document.body.classList.contains('nav-open')));
  $('#s6-close').addEventListener('click',()=>{setMenu(false);$('#s6-menu').focus();});
  $('#s6-scrim').addEventListener('click',()=>{setMenu(false);$('#s6-menu').focus();});
  document.addEventListener('keydown',e=>{
    if(e.key==='Escape'&&document.body.classList.contains('nav-open')){setMenu(false);$('#s6-menu').focus();}
    if(e.key==='Tab'&&document.body.classList.contains('nav-open')){
      const elements=$$('button:not([disabled]),a[href]',$('#s6-sidebar')).filter(el=>el.getClientRects().length);
      if(!elements.length)return;
      const first=elements[0],last=elements.at(-1);
      if(e.shiftKey&&document.activeElement===first){e.preventDefault();last.focus();}
      if(!e.shiftKey&&document.activeElement===last){e.preventDefault();first.focus();}
    }
  });
  window.addEventListener('resize',()=>{if(window.innerWidth>1000)setMenu(false);});
  const theme = mode => {
    document.body.dataset.theme=mode;
    $('#s6-theme').setAttribute('aria-pressed',String(mode==='dark'));
    $('#s6-theme').setAttribute('aria-label','Switch to '+(mode==='dark'?'light':'dark')+' theme');
  };
  try{theme(localStorage.getItem(THEME)==='dark'?'dark':localStorage.getItem(THEME)==='light'?'light':matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light');}catch{theme('light');}
  $('#s6-theme').addEventListener('click',()=>{
    const next=document.body.dataset.theme==='dark'?'light':'dark';theme(next);
    try{localStorage.setItem(THEME,next);}catch{}
  });
  const applyHash = () => {
    if(location.hash==='#sources'){show(n-1,false,false);requestAnimationFrame(()=>$('#sources').scrollIntoView());return;}
    const match=location.hash.match(/^#step-(\d{1,2})$/);
    if(match&&Number(match[1])>=1&&Number(match[1])<=n)show(Number(match[1])-1,false,false);
    else show(0,false,false);
  };
  window.addEventListener('hashchange',applyHash);
  $('#s6-sources-link').addEventListener('click',e=>{e.preventDefault();show(n-1);requestAnimationFrame(()=>$('#sources').scrollIntoView({block:'start'}));});
  $$('[data-save]').forEach(el=>{
    const key=el.dataset.save;
    if(Object.prototype.hasOwnProperty.call(state.values,key)){
      if(el.type==='checkbox')el.checked=!!state.values[key];else el.value=state.values[key];
    }
    el.addEventListener('input',()=>{state.values[key]=el.type==='checkbox'?el.checked:el.value;persist();});
  });
  const dialog=$('#s6-reset-dialog');
  $('#s6-reset').addEventListener('click',()=>{setMenu(false);dialog.showModal();});
  $('#s6-cancel-reset').addEventListener('click',()=>dialog.close());
  $('#s6-confirm-reset').addEventListener('click',()=>{
    state={completed:[],values:{}};
    $$('[data-save]').forEach(el=>{if(el.type==='checkbox')el.checked=false;else el.value='';});
    persist();dialog.close();show(0);toast('Session 10 progress reset.');
  });
  document.addEventListener('click',async e=>{
    const button=e.target.closest('.copy-btn');if(!button)return;
    const code=$('pre code',button.closest('.code-shell'));if(!code)return;
    try{
      if(navigator.clipboard&&window.isSecureContext) await navigator.clipboard.writeText(code.textContent);
      else{const t=document.createElement('textarea');t.value=code.textContent;t.style.position='fixed';t.style.opacity='0';document.body.append(t);t.select();const ok=document.execCommand('copy');t.remove();if(!ok)throw Error('copy');}
      toast('Code copied.');
    }catch{toast('Select and copy the code with your keyboard.');}
  });
  document.addEventListener('click', e => {
    const btn=e.target.closest('[data-correct]');
    if(!btn)return;
    const feedback=btn.closest('.s09-predict').querySelector('.s09-feedback');
    const correct=btn.dataset.correct==='true';
    feedback.textContent=correct?'Correct. You can continue.':'Not quite. Revisit the two operations and try again.';
    feedback.classList.toggle('correct',correct);
    feedback.classList.toggle('incorrect',!correct);
  });
  applyHash();
})();

(() => {
 const root=document.querySelector('.featured-carousel'); if(!root)return;
 const slides=[...root.querySelectorAll('.featured-slide')], dots=[...root.querySelectorAll('[data-slide]')];
 const pause=root.querySelector('[data-pause]'), controls=root.querySelector('.carousel-controls');
 if(slides.length<2)return; controls.hidden=false;
 let current=0, timer=null, stopped=false;
 const reduced=matchMedia('(prefers-reduced-motion: reduce)');
 function show(i){current=(i+slides.length)%slides.length;slides.forEach((s,j)=>s.hidden=j!==current);dots.forEach((d,j)=>d.setAttribute('aria-current',j===current?'true':'false'));}
 function clear(){clearInterval(timer);timer=null;}
 function stop(){stopped=true;clear();pause.textContent='Auto-rotation stopped';pause.disabled=true;root.setAttribute('aria-live','polite');}
 function start(){if(!stopped&&!reduced.matches&&!document.hidden&&!root.matches(':hover')&&!timer)timer=setInterval(()=>show(current+1),Number(root.dataset.interval)||10000);}
 show(0); root.addEventListener('pointerenter',clear);root.addEventListener('pointerleave',start);
 root.addEventListener('focusin',stop);root.addEventListener('click',stop);
 root.querySelector('[data-prev]').addEventListener('click',()=>show(current-1));root.querySelector('[data-next]').addEventListener('click',()=>show(current+1));dots.forEach((d,i)=>d.addEventListener('click',()=>show(i)));
 root.addEventListener('keydown',e=>{if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();stop();show(current+(e.key==='ArrowLeft'?-1:1));}});
 document.addEventListener('visibilitychange',()=>document.hidden?clear():start());reduced.addEventListener('change',()=>{if(reduced.matches)stop();});if(reduced.matches)stop();else start();
})();

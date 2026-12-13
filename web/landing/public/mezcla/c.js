const form = document.querySelector('form');
const submit = form.querySelector('button');
const statusText = form.querySelector('[role=status]');
const signup = document.querySelector('#signup');
const signupHome = document.querySelector('.signup-home');
const done = signup.querySelector('.done');
const closeSignup = () => signup.close();
signup.querySelector('.close').onclick = done.onclick = closeSignup;
signup.addEventListener('click',event=>{
  if(event.target !== signup) return;
  const r = signup.getBoundingClientRect();
  if(event.clientX < r.left || event.clientX > r.right || event.clientY < r.top || event.clientY > r.bottom) closeSignup();
});
signup.addEventListener('close',()=>signupHome.append(form));
function openSignup(){
  signup.querySelector('.signup-slot').append(form);
  signup.showModal();
  (done.hidden ? form.elements.nombre : done).focus({preventScroll:true});
}
for(const link of document.querySelectorAll('[data-signup]')){
  link.setAttribute('aria-haspopup','dialog');
  link.onclick = event=>{
    event.preventDefault();
    openSignup();
  };
}
submit.disabled = false;
form.addEventListener('submit', async event => {
  event.preventDefault();
  if (submit.disabled) return;
  submit.disabled = true;
  statusText.textContent = 'Guardando…';
  const data = Object.fromEntries(new FormData(form));
  // The community comes from the link people arrive with (?utm_source=nova), not from a question.
  const params = new URLSearchParams(location.search);
  const comunidad = (params.get('utm_source') || '').trim().slice(0,100) || undefined;
  try {
    const response = await fetch('/api/alta', {
      method:'POST', headers:{'Content-Type':'application/json'},
      body:JSON.stringify({...data, comunidad, acepto:data.acepto === 'on', rol:'profesional', ciudad:'Madrid', origen:params.get('utm_campaign') || params.get('src') || 'mezcla'}),
      signal:AbortSignal.timeout(12000)
    });
    const result = await response.json();
    if (!response.ok || result.ok !== true) throw new Error();
    form.reset();
    form.classList.add('registered');
    statusText.textContent = 'Ya estás en la waitlist. Te avisaremos por correo cuando abramos en Madrid.';
    signup.querySelector('h2').textContent = '¡Ya estás dentro!';
    signup.querySelector('#signup-info').hidden = true;
    done.hidden = false;
    if(signup.open) done.focus({preventScroll:true});
    for(const link of document.querySelectorAll('[data-signup]')) link.textContent = 'Ya estás en la waitlist';
  } catch {
    statusText.textContent = 'No hemos podido confirmar el alta. Revisa el correo y vuelve a intentarlo.';
  } finally {
    submit.disabled = false;
  }
});

const el = selector => document.querySelector(selector);
const story = el('.story');
const art = el('.open-letter');
const card = el('#carta');
const mesa = el('#mesa');
const reduce = matchMedia('(prefers-reduced-motion: reduce)');
const mobile = matchMedia('(max-width:780px) and (min-height:501px)');
// The same scroll position drives the envelope, route and background in both directions.
const intro = el('.intro');
const journey = el('.journey');
const counter = el('.distance span');
const route = el('.ruta');
const walker = el('.walker');
const lengthOfRoute = route.getTotalLength();
const clamp = x => Math.max(0, Math.min(1, x));
function ease(x){
  const n = clamp(x);
  return n*n*(3-2*n);
}
// Alternate left and right steps along the same curve as the blue marker.
const prints = Array.from({length:16}, (_,i) => {
  const t = (i+.5)/16;
  const point = route.getPointAtLength(lengthOfRoute*t);
  const ahead = route.getPointAtLength(lengthOfRoute*t+1);
  const angle = Math.atan2(ahead.y-point.y,ahead.x-point.x)*180/Math.PI+90;
  const shape = document.createElementNS(route.namespaceURI,'path');
  shape.setAttribute('d','M-6 0 a6 9 0 1 0 12 0 a6 9 0 1 0 -12 0');
  shape.setAttribute('transform',`translate(${point.x} ${point.y}) rotate(${angle}) translate(${i%2?9:-9} 0)`);
  el('.pasos').append(shape);
  return {shape,t};
});
let pending = false;
let lastRoute = -1;
const root = document.documentElement;
const written = {};
const ranges = {};
function setRange(key, px){
  if(ranges[key] === px) return;
  ranges[key] = px;
  root.style.setProperty('--'+key, px+'px');
}
const storyTargets = [story];
const journeyTargets = [journey];
const targets = {opening:[story,el('.sky')],flip:journeyTargets,arrive:journeyTargets,approach:journeyTargets};
function renderScroll(){
  pending = false;
  const cardRect = card.getBoundingClientRect();
  const barRect = journey.getBoundingClientRect();
  const height = Math.min(innerHeight, intro.offsetHeight);
  const position = clamp(1 - cardRect.top / intro.offsetHeight);
  const atBar = clamp(1 - barRect.top / height);
  const still = reduce.matches;
  const extra = journey.offsetHeight - mesa.offsetHeight;
  const flip = still ? 1 : ease((atBar-.38)/.35);
  const travel = still ? 1 : clamp((height*.27-barRect.top)/(height*.27+extra));

  // The envelope opens as a timed animation once you start scrolling, not frame by frame with the scroll:
  // on the iPhone scroll-linked updates always land a frame late and the opening looked jerky.
  // Scroll offsets where the envelope sequence (--p0/--p1) and the map sequence (--b0/--b1) start and end,
  // for the CSS scroll-driven animations. Written only when they change (load, resize, toolbar).
  const cardTop = Math.round(cardRect.top + scrollY);
  const barTop = Math.round(barRect.top + scrollY);
  setRange('p0', Math.max(0, cardTop - intro.offsetHeight));
  setRange('p1', cardTop);
  setRange('ih', intro.offsetHeight);
  setRange('b0', Math.max(0, barTop - Math.round(height)));
  setRange('b1', barTop);
  // Holds for the envelope (--a*) and the map (--m*): same as sticky top:0, done by the CSS scroll-driven animations.
  const artEl = el('.story .art');
  const artBox = getComputedStyle(artEl.parentElement).display === 'contents' ? story : artEl.parentElement;
  const artTop = Math.round(artBox.getBoundingClientRect().top + scrollY);
  const artDistance = Math.max(0, artBox.offsetHeight - artEl.offsetHeight);
  setRange('a0', artTop);
  setRange('a1', artTop + Math.max(1, artDistance));
  setRange('ad', artDistance);
  const mapDistance = Math.max(0, journey.offsetHeight - mesa.offsetHeight);
  setRange('m0', barTop);
  setRange('m1', barTop + Math.max(1, mapDistance));
  setRange('md', mapDistance);
  const open = story.classList.contains('open') ? position > .06 : position > .15;
  story.classList.toggle('open',open);
  root.classList.toggle('opened',open);
  intro.inert = mobile.matches && open;
  card.inert = mobile.matches && !open;
  // Each value goes only to the elements that use it, and only when it changes:
  // writing on <html> restyled the whole page on every scroll frame.
  const set = (key,n) => {
    const value = n.toFixed(4);
    if(written[key] === value) return;
    written[key] = value;
    for(const node of targets[key] ?? storyTargets) node.style.setProperty('--'+key,value);
  };
  set('flip',flip);

  set('arrive',still ? 1 : ease((atBar-.53)/.32));
  set('approach',travel);
  syncFloating();
  if(lastRoute !== travel){
    lastRoute = travel;
    counter.textContent = Math.round((1-travel)*35)*10;
    for(const {shape,t} of prints){
      shape.style.opacity = clamp((travel-t)*25);
    }
    const point = route.getPointAtLength(lengthOfRoute*travel);
    walker.setAttribute('cx',point.x);
    walker.setAttribute('cy',point.y);
  }
}
function queueScroll(){
  if(!pending) requestAnimationFrame(renderScroll);
  pending = true;
}
addEventListener('scroll',queueScroll,{passive:true});
addEventListener('resize',queueScroll);
addEventListener('pageshow',queueScroll);
reduce.addEventListener('change',queueScroll);
const sizes = new ResizeObserver(queueScroll);
for(const node of [intro,card,mesa,journey]) sizes.observe(node);
renderScroll();
for(const link of [art,el('.intro a')]){
  link.onclick = event => {
    event.preventDefault();
    const target = card;
    if(target === card && !mobile.matches) card.focus({preventScroll:true});
    target.scrollIntoView({block:'start'});
  };
}
const finder = el('.finder');
const phones = el('.phones');
const next = el('#paso');
const title = el('.game h2');
const description = el('.game p');
const stages = [
  [title.innerHTML,description.textContent,next.textContent],
  ['Sigue la flecha.', matchMedia('(pointer:coarse)').matches ? 'Desliza el dedo sobre la brújula.' : 'Mueve el cursor para guiar la flecha.', 'Ya nos vemos'],
  ['Ya estáis aquí.', 'Juntad los iPhone para ver vuestros nombres.', 'Juntar los iPhone']
];
const dial = el('.dial');
const bearing = el('.bearing');
const meters = finder.querySelector('span');
const ticks = el('.ticks');
for(let i=0;i<36;i++){
  const tick = document.createElementNS(ticks.namespaceURI,'path');
  tick.setAttribute('d','M100 5v7');
  tick.setAttribute('stroke','#ffffffb3');
  tick.setAttribute('stroke-width','1.6');
  tick.setAttribute('stroke-linecap','round');
  tick.setAttribute('transform',`rotate(${i*10} 100 100)`);
  ticks.append(tick);
}

const searchMs = 2400;
const arrivalMs = 900;
let trackingFrame;
let targetAngle = null;
function aim(event){
  if(step !== 1 || !event.isPrimary || finder.classList.contains('here')) return;
  const box = dial.getBoundingClientRect();
  const dx = event.clientX - box.left - box.width/2;
  const dy = event.clientY - box.top - box.height/2;
  if(Math.hypot(dx,dy)>8) targetAngle = Math.atan2(dx,-dy);
}
window.addEventListener('pointermove',aim,{passive:true});
dial.addEventListener('pointerdown',event=>{
  dial.setPointerCapture(event.pointerId);
  aim(event);
});
function search(){
  const start = performance.now();
  let last = start, beat = start, angle = .55;
  targetAngle = null;
  finder.classList.remove('here');
  meters.textContent = '3 m';
  function tick(now){
    if(step !== 1) return;
    const elapsed = Math.max(0,now-start);
    const progress = clamp(elapsed/searchMs);
    if(progress === 1){
      finder.classList.add('here');
      meters.textContent = '0 m';
      title.textContent = '¡Ya os veis!';
      description.textContent = 'Estáis en la misma mesa.';
      timer = setTimeout(finish,arrivalMs);
      return;
    }
    const tenths = Math.ceil(30*(1-progress));
    meters.textContent = String(tenths/10).replace('.',',')+' m';
    // Shortest arc across north, independent of the screen refresh rate.
    const wanted = targetAngle ?? (reduce.matches ? 0 : .55*Math.cos(elapsed/620));
    const delta = wanted-angle;
    angle += Math.atan2(Math.sin(delta),Math.cos(delta))*(reduce.matches ? 1 : 1-Math.exp(-(now-last)/75));
    bearing.style.transform = `rotate(${angle}rad)`;
    last = now;
    if(!reduce.matches && now>=beat){
      beat = now + 990 - 610*progress;
      dial.animate([{scale:1},{scale:1.025,offset:.24},{scale:1}],{duration:360});
      bearing.animate([{scale:1},{scale:1.08,offset:.24},{scale:1}],{duration:360});
    }
    trackingFrame = requestAnimationFrame(tick);
  }
  trackingFrame = requestAnimationFrame(tick);
}

let step = 0;
let timer;
function change(index){
  const rect = mesa.getBoundingClientRect();
  const inView = rect.top < innerHeight && rect.bottom > 0;
  cancelAnimationFrame(trackingFrame);
  step = index;
  if(!reduce.matches && inView){
    el('.game').animate([{opacity:0,transform:'translateY(12px)'},{opacity:1,transform:'none'}],{duration:350,easing:'ease-out'});
  }
  el('.route-view').hidden = step !== 0;
  description.hidden = step === 0;
  journey.classList.toggle('searching',step !== 0);
  finder.hidden = step !== 1;
  phones.hidden = step !== 2;
  el('.game').hidden = step === 3;
  el('.person').hidden = el('.reveal').hidden = step !== 3;
  if(step === 3) {
    el('.reveal h2').focus({preventScroll:true});
  } else {
    title.innerHTML = stages[index][0];
    description.textContent = stages[index][1];
    next.textContent = stages[index][2];
  }
  if(inView && step === 1 && rect.top < innerHeight*.55){
    journey.scrollIntoView({block:'start',behavior:'instant'});
  }
  if(step === 1) search();
  syncFloating();
  if(step === 2) phones.classList.remove('touch');
}
function finish(){
  clearTimeout(timer);
  timer = null;
  // Arriving at the table goes straight to the reveal: the step of joining the phones made the demo too long.
  change(step === 1 ? 3 : step+1);
}
function advance(){
  if(timer && step !== 1) return;
  if(step < 2 || reduce.matches){
    stopTrip();
    return finish();
  }
  phones.classList.add('touch');
  timer = setTimeout(finish,1150);
}
next.onclick = advance;
phones.onclick = advance;
document.addEventListener('keydown',e => {
  if(e.key === 'Escape' && (timer || step === 1)) finish();
});
el('#otra').onclick = () => {
  change(0);
  next.focus({preventScroll:true});
  toBar();
};
// Give the flip and the walk separate beats. Manual scrolling always takes over.
let frame;
function stopTrip(){ cancelAnimationFrame(frame); }
for(const type of ['wheel','touchstart','pointerdown','keydown','resize']){
  addEventListener(type,stopTrip,{passive:true});
}
function toBar(){
  stopTrip();
  const start = scrollY;
  const delta = journey.getBoundingClientRect().top + journey.offsetHeight - mesa.offsetHeight;
  const begin = performance.now();
  function move(now){
    const t = reduce.matches ? 1 : clamp((now-begin)/1850);
    window.scrollTo({top:start + delta*ease(t),behavior:'instant'});
    if(t<1) frame = requestAnimationFrame(move);
  }
  frame = requestAnimationFrame(move);
}
el('#confirmar').onclick = event => {
  event.preventDefault();
  clearTimeout(timer);
  timer = null;
  change(0);
  mesa.focus({preventScroll:true});
  toBar();
};

// Decode both backgrounds up front: the second one first shows on the first scroll, and decoding it then made that scroll stutter.
const wide = matchMedia('(min-aspect-ratio:1/1)').matches;
for(const name of ['cielo-a','cielo-b']){
  const image = new Image();
  image.src = new URL(`../kith/${name}${wide ? '' : '-movil'}.jpg`, document.baseURI).href;
  image.decode().catch(()=>{});
}

// Under its toolbar and past the end Safari shows the html colour: the sky's blue, or the form's colour once the form reaches the bottom.
function edgeColour(){
  document.documentElement.classList.toggle('at-end', el('#lista').getBoundingClientRect().top < innerHeight);
}
addEventListener('scroll', edgeColour, {passive:true});
edgeColour();

// The letter's own button scrolls up until it reaches the top and then stays pinned there (the pinned copy takes its
// place and size at that exact moment). When the waitlist link under the map arrives, the copy flies down onto it and
// melts into it. Scrolling back reverses both.
var floatState = 'hidden'; // var, not let: renderScroll() calls syncFloating() at load, before this line runs.
var floatFrame = 0;
var floatProgress = 0; // how far the landing flight got (0 at the top, 1 on the link), to reverse it from there
const easeInOut = t => t < .5 ? 4*t*t*t : 1 - Math.pow(-2*t + 2, 3) / 2;
// Box of the link's text, not of the link: on desktop the link is as wide as its column.
function textBox(node){
  const range = document.createRange();
  range.selectNodeContents(node);
  return range.getBoundingClientRect();
}
// Transform that puts the pinned copy (centred at the top) over a given box.
function over(floating, box){
  const restTop = parseFloat(getComputedStyle(floating).top);
  const dx = box.left + box.width/2 - innerWidth/2;
  const dy = box.top + box.height/2 - (restTop + floating.offsetHeight/2);
  return {dx, dy, sx: box.width / floating.offsetWidth, sy: box.height / floating.offsetHeight};
}
const place = (floating, {dx, dy, sx, sy}) => `translate(calc(-50% + ${dx}px), ${dy}px) scale(${sx}, ${sy})`;
function fly(floating, target, ms, onStep, onEnd){
  cancelAnimationFrame(floatFrame);
  const start = performance.now();
  const from = floating.style.transform || 'translate(-50%, 0)';
  floating.style.transition = 'none';
  floating.style.animation = 'none';
  const step = now => {
    const t = reduce.matches ? 1 : clamp((now - start) / ms);
    const e = easeInOut(t);
    floatProgress = e;
    const box = target();
    floating.style.transform = place(floating, {dx: box.dx*e, dy: box.dy*e, sx: 1 + (box.sx-1)*e, sy: 1 + (box.sy-1)*e});
    onStep?.(t);
    if(t < 1) { floatFrame = requestAnimationFrame(step); return; }
    onEnd();
  };
  floatFrame = requestAnimationFrame(step);
}
function settle(floating, show){
  floating.classList.toggle('show', show);
  floating.inert = !show;
  floating.style.transform = '';
  floating.style.opacity = '';
  requestAnimationFrame(() => { floating.style.transition = ''; floating.style.animation = ''; });
}
function syncFloating(){
  const floating = el('.float-cta');
  const cta = el('.letter-cta');
  const skip = el('#mesa .skip');
  const inView = node => {
    if(!node || !node.offsetParent) return false;
    const r = node.getBoundingClientRect();
    return r.bottom > 0 && r.top < innerHeight;
  };
  const restTop = parseFloat(getComputedStyle(floating).top);
  const ctaBox = cta.getBoundingClientRect();
  const ctaShown = story.classList.contains('open') && ctaBox.height > 0;
  const letterGone = ctaShown ? ctaBox.top <= restTop : scrollY > story.offsetHeight;
  const blocked = inView(el('.reveal .btn')) || el('#lista').getBoundingClientRect().top < innerHeight || signup.open;
  const skipBox = skip.offsetParent ? textBox(skip) : null;
  // A little higher to come back than to land, so the pill does not flap at the threshold.
  const line = innerHeight - (floatState === 'landed' || floatState === 'landing' ? 40 : 70);
  const skipArrived = skipBox && skipBox.top < line && skipBox.bottom > 0;
  let next = 'top';
  if(!letterGone || blocked) next = 'hidden';
  else if(skipArrived) next = floatState === 'top' || floatState === 'landing' ? 'landing' : 'landed';
  if(next === floatState) return;
  const previous = floatState;
  floatState = next;
  cancelAnimationFrame(floatFrame);
  if(next === 'top' && (previous === 'landed' || previous === 'landing') && !blocked){
    // Scrolling back up: the link lifts off as the pill and flies back to the top (the landing, reversed).
    const from = previous === 'landed' ? 1 : floatProgress;
    const start = performance.now();
    floating.style.transition = 'none';
    floating.style.animation = 'none';
    floating.classList.add('show');
    floating.inert = false;
    const step = now => {
      const t = reduce.matches ? 1 : clamp((now - start) / 700);
      const k = from * (1 - easeInOut(t));
      floatProgress = k;
      const box = over(floating, textBox(skip));
      floating.style.transform = place(floating, {dx: box.dx*k, dy: box.dy*k, sx: 1 + (box.sx-1)*k, sy: 1 + (box.sy-1)*k});
      // The reverse of the melt: over the first part of the way up the link turns back into the pill.
      const melt = clamp((k - .65) / .35);
      floating.style.opacity = 1 - melt;
      skip.style.opacity = melt;
      skip.style.visibility = melt > 0 ? '' : 'hidden';
      if(t < 1) { floatFrame = requestAnimationFrame(step); return; }
      skip.style.visibility = skip.style.opacity = '';
      settle(floating, true);
    };
    step(start); // first position in this same frame, so the pill never flashes at the top
    return;
  }
  if(next === 'top'){
    skip.style.visibility = skip.style.opacity = '';
    if(previous === 'hidden' && ctaShown && ctaBox.bottom > 0 && !blocked){
      // Take over the letter's button where it is, then ease into the pinned size.
      cta.style.visibility = 'hidden';
      floating.style.transition = 'none';
      floating.style.opacity = '1';
      floating.style.animation = 'none';
      floating.style.transform = place(floating, over(floating, ctaBox));
      floating.classList.add('show');
      floating.inert = false;
      const from = over(floating, ctaBox);
      // Ease from the button's box to the resting pill.
      const start = performance.now();
      const step = now => {
        const t = reduce.matches ? 1 : clamp((now - start) / 450);
        const e = 1 - easeInOut(t);
        floating.style.transform = place(floating, {dx: from.dx*e, dy: from.dy*e, sx: 1 + (from.sx-1)*e, sy: 1 + (from.sy-1)*e});
        if(t < 1) { floatFrame = requestAnimationFrame(step); return; }
        settle(floating, true);
      };
      floatFrame = requestAnimationFrame(step);
      return;
    }
    settle(floating, true);
    return;
  }
  if(next === 'hidden'){
    skip.style.visibility = skip.style.opacity = '';
    if(previous === 'top' && ctaShown && !blocked){
      // Scrolling back: the pill drops back into the letter's button.
      fly(floating, () => over(floating, cta.getBoundingClientRect()), 350, null, () => {
        cta.style.visibility = '';
        floating.style.transition = 'none';
        settle(floating, false);
      });
      return;
    }
    cta.style.visibility = '';
    settle(floating, false);
    return;
  }
  if(next === 'landing'){
    skip.style.visibility = 'hidden';
    fly(floating, () => over(floating, textBox(skip)), 850, t => {
      // Over the last third of the flight the pill fades into the text link it lands on.
      const melt = clamp((t - .65) / .35);
      floating.style.opacity = 1 - melt;
      skip.style.opacity = melt;
      skip.style.visibility = melt > 0 ? '' : 'hidden';
    }, () => {
      floatState = 'landed';
      skip.style.visibility = skip.style.opacity = '';
      floating.style.transition = 'none';
      settle(floating, false);
    });
    return;
  }
  // landed
  skip.style.visibility = skip.style.opacity = '';
  settle(floating, false);
}
signup.addEventListener('close', syncFloating);
signup.addEventListener('toggle', syncFloating);
syncFloating();

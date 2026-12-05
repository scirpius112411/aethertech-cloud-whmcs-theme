(function(){
  'use strict';
  var body=document.body;
  if(!body)return;
  var reduced=window.matchMedia&&window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  function phase(h){return h<5?'deep-night':h<8?'dawn':h<17?'day':h<20?'dusk':'night';}
  function update(){
    var d=new Date(), h=d.getHours()+d.getMinutes()/60, p=phase(h);
    var tz=(Intl.DateTimeFormat().resolvedOptions().timeZone||'local').replace(/\//g,' / ');
    body.dataset.atPhase=p; body.dataset.atTimezone=tz;
    var daylight=Math.max(0,Math.sin((h-6)/12*Math.PI));
    var x=Math.round(8+daylight*84), y=Math.round(72-daylight*48);
    body.style.setProperty('--at-sun-x',x+'%'); body.style.setProperty('--at-sun-y',y+'%');
    body.style.setProperty('--at-sun-alpha',(0.12+daylight*.32).toFixed(2));
    body.classList.add('atmosphere-ready');
  }
  update();
  if(!reduced){setInterval(update,60000); document.addEventListener('visibilitychange',function(){if(!document.hidden)update();});}
})();

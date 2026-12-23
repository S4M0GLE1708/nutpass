// NutPass private trial: a simple passcode screen.
// It keeps casual visitors and search engines out. It is not strong security: the code itself is still public on GitHub.
// Emergency "travel buddy" links (#buddy-...) always open without the passcode.
(function(){
  var H='28e4703c9c190a5d34dea3f985e1f943977a091e47d1db1fec559e053644808c';
  if(location.hash.indexOf('#buddy-')===0)return;
  try{if(localStorage.getItem('np_gate')===H)return}catch(e){}
  var d=document.createElement('div');d.id='npGate';
  d.innerHTML='<div style="max-width:320px;width:100%;display:flex;flex-direction:column;gap:14px;text-align:center">'+
   '<img src="'+(document.currentScript.getAttribute('data-icon')||'icon-192.png')+'" alt="" width="72" height="72" style="margin:0 auto;border-radius:18px">'+
   '<strong style="font-size:26px">NutPass</strong><span style="color:#D7ECEA">Private trial. Enter the passcode once on this device.</span>'+
   '<form id="npGf" style="display:flex;flex-direction:column;gap:10px"><input id="npGi" type="password" autocomplete="current-password" aria-label="Passcode" placeholder="Passcode" style="font:inherit;font-size:18px;padding:14px;border-radius:14px;border:0;text-align:center;background:#fff;color:#0B2A33;-webkit-text-fill-color:#0B2A33;color-scheme:light">'+
   '<button style="font:inherit;font-weight:800;font-size:17px;padding:14px;border-radius:14px;border:0;background:#FFC857;color:#0B2A33">Open</button></form>'+
   '<span id="npGe" aria-live="polite" style="color:#FFB4AC;min-height:20px"></span></div>';
  d.setAttribute('style','position:fixed;inset:0;z-index:2147483647;background:#0F4C5C;color:#fff;display:flex;align-items:center;justify-content:center;padding:24px;font-family:"Hanken Grotesk",system-ui,sans-serif');
  function mount(){document.body.appendChild(d);document.body.style.overflow='hidden';var i=document.getElementById('npGi');i.focus();
    document.getElementById('npGf').addEventListener('submit',function(e){e.preventDefault();
      var t=new TextEncoder().encode('nutpass:'+i.value.trim().toLowerCase());
      crypto.subtle.digest('SHA-256',t).then(function(b){var x=Array.prototype.map.call(new Uint8Array(b),function(v){return('0'+v.toString(16)).slice(-2)}).join('');
        if(x===H){try{localStorage.setItem('np_gate',H)}catch(e){}d.remove();document.body.style.overflow=''}
        else{document.getElementById('npGe').textContent='Wrong passcode. Try again.';i.value=''}})})}
  if(document.body)mount();else document.addEventListener('DOMContentLoaded',mount);
})();

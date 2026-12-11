(function(){
 const endpoint=()=>String(window.ISTORE_API_URL||'').trim();
 const tokenKey='istore_admin_session_v1';
 const ready=()=>/^https:\/\/script\.google\.com\/macros\/s\/[A-Za-z0-9_-]+\/exec$/.test(endpoint());
 function get(action,params={}){
  if(!ready())return Promise.reject(new Error('Chưa cấu hình URL Google Apps Script API.'));
  return new Promise((resolve,reject)=>{
   const callback='__istore_cb_'+Date.now()+'_'+Math.random().toString(36).slice(2);
   const script=document.createElement('script');let timer;
   const cleanup=()=>{clearTimeout(timer);delete window[callback];script.remove()};
   window[callback]=data=>{cleanup();data&&data.ok?resolve(data):reject(new Error(data?.error||'API request failed'))};
   script.onerror=()=>{cleanup();reject(new Error('Không tải được Google Apps Script API. Kiểm tra URL/deployment và quyền truy cập.'))};
   const q=new URLSearchParams({...params,action,callback});
   script.src=endpoint()+'?'+q.toString();timer=setTimeout(()=>{cleanup();reject(new Error('API timeout'))},20000);
   document.head.appendChild(script);
  });
 }
 function post(action,data={},admin=false){
  if(!ready())return Promise.reject(new Error('Chưa cấu hình URL Google Apps Script API.'));
  if(admin&&!sessionToken())return Promise.reject(new Error('Chưa đăng nhập quản trị.'));
  return new Promise((resolve,reject)=>{
   const requestId='req_'+Date.now()+'_'+Math.random().toString(36).slice(2);
   const iframe=document.createElement('iframe');iframe.name='istore_api_'+requestId;iframe.style.display='none';
   const form=document.createElement('form');form.method='POST';form.action=endpoint();form.target=iframe.name;form.style.display='none';
   const payload={...data,action,requestId};if(admin)payload.token=sessionToken();
   const input=document.createElement('input');input.type='hidden';input.name='payload';input.value=JSON.stringify(payload);form.appendChild(input);
   let timer;
   const cleanup=()=>{clearTimeout(timer);window.removeEventListener('message',listener);form.remove();iframe.remove()};
   const listener=e=>{const msg=e.data;if(!msg||msg.requestId!==requestId)return;cleanup();const result=msg.data;if(result&&result.ok)resolve(result);else reject(new Error(result?.error||'API request failed'))};
   window.addEventListener('message',listener);document.body.appendChild(iframe);document.body.appendChild(form);
   timer=setTimeout(()=>{cleanup();reject(new Error('API timeout. Kiểm tra Apps Script execution log.'))},30000);
   form.submit();
  });
 }
 function sessionToken(){return sessionStorage.getItem(tokenKey)||''}
 async function login(password){const r=await post('login',{password});sessionStorage.setItem(tokenKey,r.token);return r}
 function logout(){sessionStorage.removeItem(tokenKey)}
 async function adminBootstrap(){return get('adminBootstrap',{token:sessionToken()})}
 window.IStoreAPI={
  configured:ready, get, post, login, logout, sessionToken, adminBootstrap,
  products:()=>get('products').then(r=>r.products||[]),
  product:sku=>get('product',{sku}).then(r=>r.product),
  reviews:sku=>get('reviews',{sku}).then(r=>r.reviews||[]),
  site:()=>get('site').then(r=>r.site||{}),
  saveProduct:product=>post('saveProduct',{product},true),
  deleteProduct:sku=>post('deleteProduct',{sku},true),
  updateOrder:(id,status)=>post('updateOrder',{id,status},true),
  moderateReview:(id,status,remove=false)=>post('moderateReview',{id,status,remove},true),
  saveSiteDraft:site=>post('saveSiteDraft',{site},true),
  publishSite:site=>post('publishSite',{site},true),
  createOrder:order=>post('createOrder',{order}),
  submitReview:review=>post('submitReview',{review}),
  uploadMedia:file=>post('uploadMedia',{file},true)
 };
})();

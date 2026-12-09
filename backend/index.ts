// Supabase Edge Function: guest-backup. The only public capability is one authorized upload per invite.
const maxBytes = 6291456;
const allowedOrigin = 'https://vibex-lk.github.io'; // Change only if hosting origin changes.
const cors = {'Access-Control-Allow-Origin':allowedOrigin,'Access-Control-Allow-Methods':'POST, OPTIONS','Access-Control-Allow-Headers':'apikey, content-type, x-backup-token, x-file-name, x-whatsapp-number, x-consent','Vary':'Origin','Cache-Control':'no-store'};
const reply = (status:number, data:object) => new Response(JSON.stringify(data),{status,headers:{...cors,'Content-Type':'application/json'}});
Deno.serve(async (req:Request) => {
 if(req.headers.get('origin')!==allowedOrigin) return reply(403,{error:'Origin not allowed.'});
 if(req.method==='OPTIONS') return new Response(null,{status:204,headers:cors});
 if(req.method!=='POST') return reply(405,{error:'Method not allowed.'});
 const token=req.headers.get('x-backup-token')||'';
 if(!/^[a-f0-9]{64}$/.test(token)||req.headers.get('x-consent')!=='owner-storage-v1') return reply(400,{error:'Valid invitation and consent required.'});
 let filename:string, phone:string;
 try {filename=decodeURIComponent(req.headers.get('x-file-name')||'');phone=decodeURIComponent(req.headers.get('x-whatsapp-number')||'');} catch {return reply(400,{error:'Invalid file details.'});}
 if(!filename||filename.length>512||/[\x00-\x1f\x7f/\\]/.test(filename)|| (phone&&!/^\+[1-9][0-9]{6,14}$/.test(phone))) return reply(400,{error:'Invalid file name or phone number.'});
 if(Number(req.headers.get('content-length')||0)>maxBytes) return reply(413,{error:'Maximum 6 MB per file.'});
 const base=Deno.env.get('SUPABASE_URL'), secret=Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
 if(!base||!secret) return reply(503,{error:'Cloud service not configured.'});
 const headers={apikey:secret,Authorization:'Bearer '+secret};
 const jsonHeaders={...headers,'Content-Type':'application/json'};
 let path='';
 try {
   const claim=await fetch(base+'/rest/v1/rpc/rc_claim_guest_invite',{method:'POST',headers:jsonHeaders,body:JSON.stringify({p_token:token})});
   if(!claim.ok) return reply(503,{error:'Invitation service unavailable.'});
   const owner=await claim.json();
   if(typeof owner!=='string'||!/^[0-9a-f-]{36}$/i.test(owner)) return reply(403,{error:'Invitation expired or already used. Request a new link.'});
   if(!req.body) return reply(400,{error:'No file received. Request a new link.'});
   const reader=req.body.getReader(), chunks:Uint8Array[]=[]; let total=0;
   while(true){const {done,value}=await reader.read();if(done)break;total+=value.byteLength;if(total>maxBytes){await reader.cancel();return reply(413,{error:'Maximum 6 MB. Request a new link.'});}chunks.push(value);}
   if(!total) return reply(400,{error:'Empty file. Request a new link.'});
   const bytes=new Uint8Array(total);let offset=0;for(const chunk of chunks){bytes.set(chunk,offset);offset+=chunk.byteLength;}
   const id=crypto.randomUUID();path=owner+'/'+id;
   const store=await fetch(base+'/storage/v1/object/recovery-private/'+path,{method:'POST',headers:{...headers,'Content-Type':'application/octet-stream','x-upsert':'false'},body:bytes});
   if(!store.ok) return reply(502,{error:'Storage did not confirm backup. Request a new link.'});
   const record=await fetch(base+'/rest/v1/recovery_backups',{method:'POST',headers:{...jsonHeaders,Prefer:'return=minimal'},body:JSON.stringify({id,user_id:owner,object_path:path,file_name:filename,byte_size:total,whatsapp_number:phone||null,tool:'guest-backup',consent_version:'1'})});
   if(!record.ok){await fetch(base+'/storage/v1/object/recovery-private/'+path,{method:'DELETE',headers});return reply(502,{error:'Backup record not confirmed. Request a new link.'});}
   return reply(200,{ok:true,receipt:id,bytes:total});
 }catch{return reply(502,{error:'Cloud confirmation unavailable. Ask the owner to check the dashboard before retrying.'});}
});

const http=require('node:http'), fs=require('node:fs'), path=require('node:path');
const port=18762, host='127.0.0.1';
let job=null;
const studios=new Map();
function liveStudios(){
  for(const [id,s] of studios)if(Date.now()-s.time>6000)studios.delete(id);
  return [...studios].map(([id,s])=>({id,name:s.name}));
}
const origin='http://'+host+':'+port;
const server=http.createServer(async(req,res)=>{
  const send=(status,body,type='text/plain')=>{
    res.writeHead(status,{'Content-Type':type+'; charset=utf-8','Cache-Control':'no-store','X-Frame-Options':'DENY'});
    res.end(body);
  };
  if(req.headers.host!==host+':'+port&&!(req.url.startsWith('/studio/')&&req.headers.host==='localhost:'+port))return send(403,'Forbidden');
  const json=value=>send(200,JSON.stringify(value),'application/json');
  if(req.url==='/studios'&&req.method==='GET')return json(liveStudios());
  if(['/preview','/create'].includes(req.url)&&req.method==='POST'){
    if(req.headers.origin!==origin||req.headers['content-type']!=='application/json')return send(403,'Forbidden');
    try{
      let raw='';req.setEncoding('utf8');
      for await(const part of req){raw+=part;if(raw.length>65536)return send(413,'Too large')}
      const {rig,name,rgb,items,woman}=JSON.parse(raw);
      if(!['R6','R15'].includes(rig)||typeof name!=='string'||name.length>80||
        !Array.isArray(rgb)||rgb.length!==3||!rgb.every(x=>Number.isInteger(x)&&x>=0&&x<=255)||
        !Array.isArray(items)||!items.every(x=>typeof x.id==='string'&&/^(bundle:)?[1-9]\d{0,14}$/.test(x.id)&&typeof x.type==='string'&&/^(auto|[pladem]:[A-Za-z]+)$/.test(x.type)))return send(400,'Invalid preview');
      const create=req.url==='/create';
      const {target}=JSON.parse(raw);
      if(create&&!liveStudios().some(s=>s.id===target))return send(412,'Select a Studio');
      if(job&&['waiting','loading'].includes(job.state)&&Date.now()-job.time<(job.state==='waiting'?30000:60000))return send(409,'Busy');
      job={id:crypto.randomUUID(),target:target||null,data:{create,name,rig,rgb,items,woman:woman===true},state:'waiting',time:Date.now()};
      return json({id:job.id});
    }catch{return send(400,'Bad request')}
  }
  if(req.url.startsWith('/studio/')){
    if(req.headers.origin||req.headers['sec-fetch-site']||req.headers['x-npc-preview']!=='1')return send(403,'Forbidden');
    const poll=req.url.match(/^\/studio\/next\/([a-f0-9-]{36})\?name=(.*)$/i);
    if((poll||req.url==='/studio/next')&&req.method==='GET'){
      const session=poll?.[1];
      if(session)studios.set(session,{name:new URL(req.url,origin).searchParams.get('name').slice(0,120),time:Date.now()});
      if(!job||job.state!=='waiting'||Date.now()-job.time>30000)return json({});
      if(job.target&&job.target!==session)return json({});
      job.state='loading';return json({id:job.id,data:job.data});
    }
    if(req.method==='POST'&&job&&job.state==='loading'){
      for(const state of ['ready','error'])if(req.url==='/studio/'+job.id+'/'+state){job.state=state;return json({ok:true})}
    }
    return send(404,'Not found');
  }
  if(req.method!=='GET')return send(405,'Method not allowed');
  if(job&&req.url==='/status/'+job.id)return json({state:job.state});
  if(req.url==='/')return send(200,fs.readFileSync(path.join(__dirname,'roblox-character-builder.html')),'text/html');
  const match=req.url.match(/^\/asset\/([1-9]\d{0,14})$/);
  if(!match||req.headers['sec-fetch-site']==='cross-site')return send(404,'Not found');
  try{
    const r=await fetch('https://economy.roblox.com/v2/assets/'+match[1]+'/details',{signal:AbortSignal.timeout(8000),redirect:'error'});
    if(!r.ok)return send(502,'Catalog unavailable');
    const info=await r.json();
    send(200,JSON.stringify({name:info.Name,type:info.AssetTypeId}),'application/json');
  }catch{send(502,'Catalog unavailable')}
});
function openBuilder(){
  require('child_process').spawn('explorer.exe',[origin+'/'],{detached:true}).unref();
}
server.on('error',async error=>{
  if(error.code==='EADDRINUSE'&&process.argv.includes('--open')){
    try{
      const response=await fetch(origin+'/',{redirect:'error',signal:AbortSignal.timeout(2500)});
      if(response.ok&&(await response.text()).includes('id="previewHint"'))return openBuilder();
    }catch{}
  }
  console.error(error.message);process.exitCode=1;
});
server.listen(port,host,()=>{
  console.log('http://127.0.0.1:18762/  |  Ctrl+C to stop');
  if(process.argv.includes('--open'))openBuilder();
});

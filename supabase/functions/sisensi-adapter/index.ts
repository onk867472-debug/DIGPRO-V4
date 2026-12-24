import { corsHeaders } from "../_shared/cors.ts";
const respond=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...corsHeaders,"content-type":"application/json"}});
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS") return new Response("ok",{headers:corsHeaders});
 if(req.method!=="POST") return respond({error:"Method not allowed"},405);
 // Deliberately disabled until SI-SENSI operator supplies approved API documentation,
 // written authorization, endpoint allowlist, credentials, and data-processing terms.
 const enabled=Deno.env.get("SISENSI_INTEGRATION_ENABLED")==="true";
 if(!enabled) return respond({status:"not_configured",message:"SI-SENSI connector is disabled. No login automation, scraping, or private endpoint access is performed."},409);
 return respond({status:"blocked_pending_implementation",message:"Integration remains unavailable until an approved interface contract is reviewed and implemented."},501);
});

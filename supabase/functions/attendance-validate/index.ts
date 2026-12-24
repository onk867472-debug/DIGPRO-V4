import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders } from "../_shared/cors.ts";

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "content-type": "application/json" } });
const haversine = (lat1:number, lon1:number, lat2:number, lon2:number) => {
  const rad=(v:number)=>v*Math.PI/180, R=6371000;
  const dLat=rad(lat2-lat1), dLon=rad(lon2-lon1), a=Math.sin(dLat/2)**2+Math.cos(rad(lat1))*Math.cos(rad(lat2))*Math.sin(dLon/2)**2;
  return 2*R*Math.asin(Math.sqrt(Math.min(1,Math.max(0,a))));
};
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  const url=Deno.env.get("SUPABASE_URL"), anon=Deno.env.get("SUPABASE_ANON_KEY"), service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if(!url||!anon||!service) return json({error:"Server configuration missing"},500);
  const auth=req.headers.get("Authorization"); if(!auth?.startsWith("Bearer ")) return json({error:"Authentication required"},401);
  const userClient=createClient(url,anon,{global:{headers:{Authorization:auth}}});
  const {data:{user},error:userErr}=await userClient.auth.getUser(); if(userErr||!user) return json({error:"Invalid session"},401);
  let body:any; try{body=await req.json()}catch{return json({error:"Invalid JSON"},400)}
  const {kind,location_id,latitude,longitude,accuracy_m,captured_at,device_label}=body??{};
  if(!["check_in","check_out"].includes(kind)||typeof location_id!=="string"||![latitude,longitude,accuracy_m].every((x:any)=>typeof x==="number"&&Number.isFinite(x))) return json({error:"Invalid attendance payload"},400);
  if(latitude < -90||latitude>90||longitude < -180||longitude>180||accuracy_m<0||accuracy_m>100000) return json({error:"Coordinate or accuracy out of range"},400);
  const captured=new Date(captured_at); if(!captured_at||Number.isNaN(captured.getTime())) return json({error:"captured_at must be ISO timestamp"},400);
  const admin=createClient(url,service);
  const {data:profile,error:profileErr}=await admin.from("profiles").select("user_id,agency_id,org_unit_id,active").eq("user_id",user.id).maybeSingle();
  if(profileErr||!profile?.active||!profile.agency_id) return json({error:"Active employee profile not found"},403);
  const {data:loc,error:locErr}=await admin.from("work_locations").select("id,agency_id,org_unit_id,name,latitude,longitude,radius_m,max_accuracy_m,active").eq("id",location_id).maybeSingle();
  if(locErr||!loc||!loc.active||loc.agency_id!==profile.agency_id) return json({error:"Work location unavailable"},403);
  const {data:policy}=await admin.from("attendance_policies").select("max_fix_age_seconds,boundary_review_m,require_gps,active").eq("agency_id",profile.agency_id).eq("location_id",loc.id).eq("active",true).order("effective_from",{ascending:false}).limit(1).maybeSingle();
  const maxAge=policy?.max_fix_age_seconds??120, boundary=policy?.boundary_review_m??30;
  const age=(Date.now()-captured.getTime())/1000;
  let status="accepted", reason="Location and geofence validated", distance=haversine(latitude,longitude,loc.latitude,loc.longitude), result="inside";
  if(age < -30 || age > maxAge){status="rejected";reason="Location fix is stale or timestamp is in the future";result="uncertain";}
  else if(accuracy_m>loc.max_accuracy_m){status="needs_review";reason="GPS accuracy exceeds configured threshold";result="uncertain";}
  else if(distance+accuracy_m<=loc.radius_m){result="inside";}
  else if(distance-accuracy_m>loc.radius_m){status="rejected";reason="Outside configured work geofence";result="outside";}
  else if(Math.abs(distance-loc.radius_m)<=boundary+accuracy_m){status="needs_review";reason="GPS uncertainty overlaps geofence boundary";result="uncertain";}
  else {status="rejected";reason="Outside configured work geofence";result="outside";}
  const {data:event,error:insertErr}=await admin.from("attendance_events").insert({user_id:user.id,agency_id:profile.agency_id,org_unit_id:profile.org_unit_id,location_id:loc.id,kind,status,captured_at:captured.toISOString(),latitude,longitude,accuracy_m,distance_m:Math.round(distance*100)/100,geofence_result:result,validation_reason:reason,device_label:typeof device_label==="string"?device_label.slice(0,120):null}).select("id,status,kind,server_received_at,distance_m,accuracy_m,geofence_result,validation_reason").single();
  if(insertErr) return json({error:"Could not store attendance event"},500);
  await admin.from("audit_logs").insert({actor_id:user.id,agency_id:profile.agency_id,action:"ATTENDANCE_VALIDATE",table_name:"attendance_events",record_id:event.id,details:{kind,status,distance_m:event.distance_m,geofence_result:result}});
  return json({event,policy:{radius_m:loc.radius_m,max_accuracy_m:loc.max_accuracy_m},notice:"GPS is a location signal, not proof of identity or guaranteed spoofing detection."},200);
});

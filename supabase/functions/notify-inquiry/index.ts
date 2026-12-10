import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
serve(async req=>{
  if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
  if(req.method!=="POST")return new Response("Method not allowed",{status:405,headers:cors});
  const key=Deno.env.get("RESEND_API_KEY"),to=Deno.env.get("INQUIRY_NOTIFY_EMAIL");
  if(!key||!to)return new Response(JSON.stringify({error:"Email notification is not configured"}),{status:503,headers:{...cors,"Content-Type":"application/json"}});
  try{
    const d=await req.json(),hotel=d.type==="hotel_booking";
    const title=hotel?"طلب حجز فندق جديد - BADABATOURS":"طلب اهتمام جديد - BADABATOURS";
    const rows=hotel?[
      ["الضيف",d.guest_name],["الهاتف",d.phone],["البريد",d.guest_email||"—"],["الفندق",d.hotel_name],["الغرفة",d.room_name],["الوجبات",d.meal_plan],["الوصول",d.check_in],["المغادرة",d.check_out],["عدد الضيوف",d.guests],["السعر التقديري",String(d.estimated_total)+" "+String(d.currency)],["رقم الطلب",d.booking_id],["ملاحظات",d.notes||"—"]
    ]:[
      ["الاسم",d.name],["الهاتف",d.phone],["الوجهة",d.destination],["الرحلة",d.trip_title||"استفسار عام"],["المسافرون",Number(d.travelers)||1],["تفاصيل",d.notes||"—"]
    ];
    const html="<h2>"+safe(title)+"</h2>"+rows.map(([k,v])=>"<p><b>"+safe(k)+":</b> "+safe(v)+"</p>").join("")+(hotel?"<p>الحجز غير مؤكد؛ راجع التوافر والسعر ثم تواصل مع العميل.</p>":"");
    const subject=hotel?"طلب حجز فندق: "+safe(d.hotel_name||"شرم الشيخ"):"طلب رحلة جديد من "+safe(d.name||"عميل");
    const r=await fetch("https://api.resend.com/emails",{method:"POST",headers:{Authorization:"Bearer "+key,"Content-Type":"application/json"},body:JSON.stringify({from:"BADABATOURS <onboarding@resend.dev>",to:[to],subject,html})});
    return new Response(await r.text(),{status:r.status,headers:{...cors,"Content-Type":"application/json"}});
  }catch{return new Response(JSON.stringify({error:"Invalid request"}),{status:400,headers:{...cors,"Content-Type":"application/json"}});}
});
function safe(v){return String(v??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));}

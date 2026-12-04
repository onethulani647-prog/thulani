import { createServerFn } from '@tanstack/react-start';
import { requireSupabaseAuth } from '@/integrations/supabase/auth-middleware';
import type { RecordItem, Workspace } from './modules';
export const getWorkspace = createServerFn({method:'GET'}).middleware([requireSupabaseAuth]).handler(async ({context}):Promise<Workspace> => {
 const names = ['community_reports','jobs','businesses','procurement_opportunities','environmental_observations','emergency_incidents','projects','training_courses','welfare_referrals','organisations','consultations','notifications'] as const;
 const keys = ['reports','jobs','businesses','procurement','environment','emergency','projects','education','welfare','organisations','voice','notifications'];
 const results=await Promise.all(names.map(name=>context.supabase.from(name).select('*').order('created_at',{ascending:false}).limit(100)));
 const records:Record<string,RecordItem[]>={}; const errors:string[]=[];
 results.forEach((result,index)=>{const key=keys[index];if(!key)return; if(result.error){errors.push(key);records[key]=[];return;}
 records[key]=(result.data??[]).map(raw=>{ const r=raw as unknown as Record<string,unknown>; return {id:String(r['id']),title:String(r['title']??r['name']??r['subject']??'Record'), description:String(r['description']??r['body']??r['message']??r['company']??r['source']??''), status:String(r['status']??r['verification']??(r['verified']?'verified':'active')),category:String(r['category']??r['observation_type']??r['incident_type']??r['organisation_type']??'General'),created_at:String(r['created_at']??''),is_demo:r['is_demo']===true,value:Number(r['budget']??r['value']??0),progress:Number(r['progress']??0),lat:typeof r['lat']==='number'?r['lat']:null,lng:typeof r['lng']==='number'?r['lng']:null};}); });
 const {data:communities}=await context.supabase.from('communities').select('name,center_lat,center_lng').limit(1);const c=communities?.[0];
 return {records,errors,community:c?.name??'Doornkop / Thulani Snake Park',centre:c?.center_lat!=null&&c.center_lng!=null?[c.center_lat,c.center_lng]:null};
});

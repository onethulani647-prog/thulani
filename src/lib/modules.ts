import { LayoutDashboard, Radar, Map, MessageSquareWarning, BriefcaseBusiness, Store, Handshake, Leaf, Siren, FolderKanban, GraduationCap, HeartHandshake, Building2, MessagesSquare, Sparkles, ChartNoAxesCombined, Bell, Settings } from 'lucide-react';
export const modules = [
 {slug:'dashboard', name:'Executive Dashboard', icon:LayoutDashboard, group:'COMMAND CENTRE'},
 {slug:'intelligence', name:"God’s Eye Intelligence", icon:Radar, group:'COMMAND CENTRE'},
 {slug:'map', name:'Community Digital Map', icon:Map, group:'COMMAND CENTRE'},
 {slug:'reports', name:'Community Reports', icon:MessageSquareWarning, group:'COMMUNITY & ECONOMY'},
 {slug:'jobs', name:'Jobs & Opportunities', icon:BriefcaseBusiness, group:'COMMUNITY & ECONOMY'},
 {slug:'businesses', name:'Business Marketplace', icon:Store, group:'COMMUNITY & ECONOMY'},
 {slug:'procurement', name:'Local Procurement', icon:Handshake, group:'COMMUNITY & ECONOMY'},
 {slug:'environment', name:'Environmental Intelligence', icon:Leaf, group:'COMMUNITY & ECONOMY'},
 {slug:'emergency', name:'Emergency & Safety', icon:Siren, group:'COMMUNITY & ECONOMY'},
 {slug:'projects', name:'Projects & Funding', icon:FolderKanban, group:'DEVELOPMENT & IMPACT'},
 {slug:'education', name:'Education & Skills', icon:GraduationCap, group:'DEVELOPMENT & IMPACT'},
 {slug:'welfare', name:'Community Welfare', icon:HeartHandshake, group:'DEVELOPMENT & IMPACT'},
 {slug:'organisations', name:'Community Organisations', icon:Building2, group:'DEVELOPMENT & IMPACT'},
 {slug:'voice', name:'Community Voice', icon:MessagesSquare, group:'DEVELOPMENT & IMPACT'},
 {slug:'assistant', name:'AI Intelligence Assistant', icon:Sparkles, group:'PLATFORM'},
 {slug:'analytics', name:'Reports & Analytics', icon:ChartNoAxesCombined, group:'PLATFORM'},
 {slug:'notifications', name:'Notifications', icon:Bell, group:'PLATFORM'},
 {slug:'settings', name:'Administration & Settings', icon:Settings, group:'PLATFORM'},
];
export type RecordItem = {id:string; title:string; description:string; status:string; category:string; created_at:string; is_demo:boolean; value:number; progress:number; lat:number|null; lng:number|null};
export type Workspace = {records:Record<string,RecordItem[]>; errors:string[]; community:string; centre:[number,number]|null};
export const emptyWorkspace:Workspace = { records:{}, errors:[], community:'Doornkop / Thulani Snake Park', centre:null };
export function titleFor(slug:string) { return modules.find(m=>m.slug===slug)?.name ?? 'Community'; }
export function cleanTitle(title:string) { return title.replace(/^DEMO\s*[-–:]?\s*/i,''); }

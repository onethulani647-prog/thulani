import { MapContainer, TileLayer, CircleMarker, Popup } from 'react-leaflet';
import type { Workspace } from '@/lib/modules';
export default function CommunityMap({workspace}:{workspace:Workspace}) {
 const centre=workspace.centre??[-26.238,27.855];
 return <MapContainer center={centre} zoom={13} scrollWheelZoom={false} className="community-map"><TileLayer attribution='&copy; OpenStreetMap contributors' url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"/>{Object.entries(workspace.records).flatMap(([key,rows])=>rows.filter(r=>r.lat!=null&&r.lng!=null).map(r=>r.lat!=null&&r.lng!=null?<CircleMarker key={r.id} center={[r.lat,r.lng]} radius={7}><Popup>{r.is_demo?'DEMO · ':''}{r.title}<br/>{key} · {r.status}</Popup></CircleMarker>:null))}</MapContainer>;
}

import { redirect } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';
export default async function AdminLayout({children}:{children:React.ReactNode}){const supabase=await createClient();const {data:{user}}=await supabase.auth.getUser();if(!user)redirect('/login');const {data,error}=await supabase.from('user_roles').select('roles!inner(role_key)').eq('user_id',user.id).eq('is_active',true).eq('roles.role_key','owner').maybeSingle();if(error||!data)redirect('/dashboard');return children;}

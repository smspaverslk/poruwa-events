'use client';
import { FormEvent, useState } from 'react';
import Link from 'next/link';
import { createClient } from '@/lib/supabase/client';

export default function LoginPage() {
 const [email,setEmail]=useState(''); const [password,setPassword]=useState(''); const [busy,setBusy]=useState(false); const [error,setError]=useState('');
 async function submit(e:FormEvent){e.preventDefault();setBusy(true);setError('');try{const supabase=createClient();const {error}=await supabase.auth.signInWithPassword({email,password});if(error)throw error;window.location.assign('/dashboard');}catch(err){setError(err instanceof Error?err.message:'Login failed. Check your details and try again.');}finally{setBusy(false);}}
 return <main className="auth-shell"><section className="auth-card"><Link href="/" className="auth-brand">ප <span>PORUWA EVENTS</span></Link><p className="ws-eyebrow">WELCOME BACK</p><h1>Sign in to your account</h1><p>Manage your invitations and celebrations in one place.</p><form onSubmit={submit}><label>Email address<input type="email" autoComplete="email" required value={email} onChange={e=>setEmail(e.target.value)}/></label><label>Password<input type="password" autoComplete="current-password" required value={password} onChange={e=>setPassword(e.target.value)}/></label><button className="gold-button" disabled={busy}>{busy?'Signing in…':'Sign in'}</button></form>{error&&<p className="auth-error" role="alert">{error}</p>}<p className="auth-foot">New to Poruwa Events? <Link href="/register">Create an account</Link></p></section></main>;
}

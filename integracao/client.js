import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.4/+esm';
import { config } from './config.js';
if (!/^https:\/\/[a-z0-9-]+\.supabase\.co$/.test(config.url) || !config.publishableKey.startsWith('sb_publishable_')) throw new Error('Configure URL e chave publicável do projeto de teste.');
const client = createClient(config.url, config.publishableKey, {auth:{persistSession:false,autoRefreshToken:false,detectSessionInUrl:false}});
export async function entrar(email,password){const {error}=await client.auth.signInWithPassword({email,password});if(error)throw error;return escolas();}
export async function escolas(){const {data,error}=await client.rpc('minhas_escolas');if(error)throw error;return data;}
export async function sair(){const {error}=await client.auth.signOut();if(error)throw error;}

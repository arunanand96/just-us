import { NextResponse } from 'next/server'; import { db } from '@/lib/db';
export const runtime='nodejs';
export async function GET(){try{await db.query('select 1');return NextResponse.json({ok:true,database:'connected'});}catch{return NextResponse.json({ok:false,database:'not_configured_or_unreachable'},{status:503});}}

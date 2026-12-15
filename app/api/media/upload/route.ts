import { NextRequest, NextResponse } from 'next/server';
import { put, del } from '@vercel/blob';
import { db } from '@/lib/db';
import { getSession } from '@/lib/auth';

export const runtime = 'nodejs';

export async function POST(req: NextRequest) {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: 'Sign in required' }, { status: 401 });

  let pathname: string | undefined;
  try {
    const form = await req.formData();
    const file = form.get('audio');
    if (!(file instanceof File)) return NextResponse.json({ error: 'Choose a voice note first.' }, { status: 400 });
    if (!file.type.startsWith('audio/')) return NextResponse.json({ error: 'Invalid audio format.' }, { status: 400 });
    if (file.size < 1 || file.size > 5 * 1024 * 1024) return NextResponse.json({ error: 'Voice note must be under 5 MB.' }, { status: 400 });

    const blob = await put(`moments/${session.coupleId}/${crypto.randomUUID()}`, file, {
      access: 'private',
      addRandomSuffix: false,
      contentType: file.type,
    });
    pathname = blob.pathname;
    const result = await db.query(
      'insert into moments(couple_id,user_id,body,audio_blob_path,audio_mime) values($1,$2,null,$3,$4) returning id,created_at',
      [session.coupleId, session.userId, blob.pathname, file.type],
    );
    return NextResponse.json({ item: result.rows[0] });
  } catch {
    if (pathname) await del(pathname, { access: 'private' }).catch(() => undefined);
    return NextResponse.json({ error: 'Could not save this voice note.' }, { status: 503 });
  }
}

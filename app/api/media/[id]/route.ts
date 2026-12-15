import { NextRequest, NextResponse } from 'next/server';
import { get } from '@vercel/blob';
import { db } from '@/lib/db';
import { getSession } from '@/lib/auth';

export const runtime = 'nodejs';

export async function GET(_req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const session = await getSession();
  if (!session) return new NextResponse('Unauthorized', { status: 401 });
  const { id } = await params;
  const result = await db.query(
    'select audio_blob_path, audio_mime from moments where id=$1 and couple_id=$2 and audio_blob_path is not null',
    [id, session.coupleId],
  );
  if (!result.rowCount) return new NextResponse('Not found', { status: 404 });
  const blob = await get(result.rows[0].audio_blob_path, { access: 'private' });
  if (!blob || blob.statusCode !== 200 || !blob.stream) return new NextResponse('Not found', { status: 404 });
  return new Response(blob.stream, {
    headers: {
      'Content-Type': result.rows[0].audio_mime || 'audio/webm',
      'Cache-Control': 'private, no-store',
      'Content-Disposition': 'inline',
    },
  });
}

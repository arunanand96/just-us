import { getSession } from '@/lib/auth';
import Space from '@/components/space';
import Auth from '@/components/auth';
export default async function Home(){const session=await getSession();return session?<Space name={session.name} timezone={session.timezone} userId={session.userId}/>:<Auth/>;}

import type { Metadata,Viewport } from 'next'; import './globals.css';
export const metadata:Metadata={title:'just us. — a little closer, every day',description:'A private little world for two.',applicationName:'just us'};
export const viewport:Viewport={themeColor:'#f7f3ed',width:'device-width',initialScale:1};
export default function RootLayout({children}:{children:React.ReactNode}){return <html lang="en"><body>{children}</body></html>}

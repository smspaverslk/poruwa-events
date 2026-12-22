import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  metadataBase: new URL(process.env.NEXT_PUBLIC_SITE_URL ?? 'http://localhost:3000'),
  title: 'Poruwa Events | Digital Wedding Invitations',
  description: 'Sri Lankan wedding invitations, beautifully reimagined. Discover elegant digital invitations rooted in tradition and made for your celebration.',
  openGraph: {
    type: 'website',
    siteName: 'Poruwa Events',
    title: 'Poruwa Events | Your love story, beautifully invited.',
    description: 'Sri Lankan tradition. Modern elegance. Create a beautiful digital invitation for your celebration.',
    images: [{ url: '/og-image.png', width: 1200, height: 630, alt: 'Poruwa Events — the art of inviting' }],
  },
  twitter: { card: 'summary_large_image', title: 'Poruwa Events | Digital Wedding Invitations', description: 'Sri Lankan tradition. Modern elegance.', images: ['/og-image.png'] },
  icons: { icon: '/poruwa-logo.png' },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}

import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "SEKAI · 우리 반 커뮤니티",
  description:
    "우리 반을 위한 소통 공간 — 실시간 채팅, 공부 게시판, 시간표, 일정표를 한곳에서.",
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="ko" className="h-full antialiased">
      <body className="flex min-h-full flex-col bg-white text-slate-900">
        {children}
      </body>
    </html>
  );
}

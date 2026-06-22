import {
  MessagesSquare,
  BookOpen,
  CalendarClock,
  CalendarDays,
  Users,
  ShieldCheck,
} from "lucide-react";

const features = [
  {
    icon: MessagesSquare,
    title: "실시간 채팅",
    desc: "공지·자유수다·질문·멘토링 채널에서 디스코드처럼 실시간으로 소통해요.",
  },
  {
    icon: BookOpen,
    title: "공부 게시판",
    desc: "과목별로 토론하고 질문하세요. 답변 채택으로 궁금증을 깔끔하게 해결.",
  },
  {
    icon: CalendarClock,
    title: "시간표",
    desc: "월~금 매일 8교시, 우리 반 시간표를 한눈에 확인해요.",
  },
  {
    icon: CalendarDays,
    title: "일정표",
    desc: "시험·수행평가·행사 일정을 놓치지 않도록 함께 관리해요.",
  },
  {
    icon: Users,
    title: "역할 시스템",
    desc: "학생·멘토·멘티·관리자 역할로 우리 반에 맞게 운영해요.",
  },
  {
    icon: ShieldCheck,
    title: "안전한 가입",
    desc: "관리자 승인을 거쳐 우리 반 친구들만 들어올 수 있어요.",
  },
];

export default function Home() {
  return (
    <main className="flex flex-1 flex-col">
      {/* Hero */}
      <section className="bg-linear-to-b from-sky-50 to-white">
        <div className="mx-auto w-full max-w-5xl px-6 py-24 text-center sm:py-32">
          <span className="inline-flex items-center gap-2 rounded-full border border-sky-200 bg-white px-4 py-1.5 text-sm font-medium text-sky-700 shadow-sm">
            <span className="h-2 w-2 rounded-full bg-sky-500" />
            우리 반 소통 공간
          </span>
          <h1 className="mt-6 text-5xl font-bold tracking-tight sm:text-6xl">
            <span className="bg-linear-to-r from-sky-500 to-sky-700 bg-clip-text text-transparent">
              SEKAI
            </span>
            <span className="text-slate-900"> · 세카이</span>
          </h1>
          <p className="mx-auto mt-6 max-w-2xl text-lg leading-8 text-slate-600">
            채팅, 공부 게시판, 시간표, 일정표까지 — 우리 반의 모든 소통을 한곳에서.
          </p>
          <div className="mt-10 flex items-center justify-center gap-4">
            <a
              href="/login"
              className="rounded-full bg-sky-500 px-6 py-3 text-base font-semibold text-white shadow-sm transition-colors hover:bg-sky-600"
            >
              시작하기
            </a>
            <a
              href="#features"
              className="rounded-full border border-slate-200 bg-white px-6 py-3 text-base font-semibold text-slate-700 transition-colors hover:bg-slate-50"
            >
              기능 둘러보기
            </a>
          </div>
        </div>
      </section>

      {/* Features */}
      <section id="features" className="mx-auto w-full max-w-5xl px-6 py-20">
        <h2 className="text-center text-2xl font-bold text-slate-900 sm:text-3xl">
          무엇을 할 수 있나요?
        </h2>
        <div className="mt-12 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {features.map(({ icon: Icon, title, desc }) => (
            <div
              key={title}
              className="rounded-2xl border border-slate-100 bg-white p-6 shadow-sm transition-shadow hover:shadow-md"
            >
              <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-sky-50 text-sky-600">
                <Icon className="h-6 w-6" />
              </div>
              <h3 className="mt-4 text-lg font-semibold text-slate-900">
                {title}
              </h3>
              <p className="mt-2 text-sm leading-6 text-slate-600">{desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Footer */}
      <footer className="mt-auto border-t border-slate-100 bg-slate-50">
        <div className="mx-auto w-full max-w-5xl px-6 py-8 text-center text-sm text-slate-500">
          SEKAI · 우리 반 커뮤니티
        </div>
      </footer>
    </main>
  );
}

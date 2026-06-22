# SEKAI · 세카이

> 우리 반을 위한 Discord 스타일 소통 공간.
> 실시간 채팅 · 공부 게시판(토론·Q&A) · 시간표 · 일정표 · 역할 관리.

## 기술 스택
- **Next.js 16** (App Router) + **React 19** + **TypeScript**
- **Tailwind CSS v4** (하늘색·하양 테마)
- **Supabase** (PostgreSQL · Auth · Realtime · RLS)

자세한 기획은 [`docs/PLAN.md`](docs/PLAN.md) 참고.

## 빠른 시작
```bash
# 1) 의존성 설치
npm install

# 2) Supabase 설정 (아래 문서 참고)
#    .env.example → .env.local 로 복사 후 값 입력
cp .env.example .env.local

# 3) 개발 서버 실행
npm run dev
# http://localhost:3000
```

> Supabase 프로젝트 생성 · 스키마 적용 · 첫 관리자 지정 방법은
> [`supabase/README.md`](supabase/README.md) 를 따라주세요.
> (환경변수를 넣기 전에도 랜딩 페이지는 정상적으로 열립니다.)

## 프로젝트 구조
```
src/
  app/                  # 페이지 (App Router)
  lib/
    supabase/           # Supabase 클라이언트 (client/server/middleware)
    utils.ts            # cn() 등 유틸
  middleware.ts         # 세션 갱신 (+ 추후 라우팅 보호)
supabase/
  migrations/           # DB 스키마 · 시드 SQL
  README.md             # Supabase 설정 가이드
docs/
  PLAN.md               # 전체 기획서
```

## 역할
| 역할 | 설명 |
|------|------|
| 관리자(admin) | 가입 승인·역할 부여·콘텐츠/시간표/일정 관리 |
| 일반 학생(student) | 채팅·게시판 이용 |
| 멘토(mentor) | 학생 + 멘토 표시·멘티 매칭 |
| 멘티(mentee) | 학생 + 담당 멘토 연결 |

## 개발 로드맵
0. ✅ 셋업 (프로젝트·테마·DB 스키마)
1. ⬜ 인증·역할 (가입/로그인/승인)
2. ⬜ 실시간 채팅
3. ⬜ 공부 게시판 (토론·Q&A)
4. ⬜ 시간표·일정표
5. ⬜ 멘토·마무리
6. ⬜ 배포

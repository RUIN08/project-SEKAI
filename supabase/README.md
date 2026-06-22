# Supabase 설정 가이드

SEKAI는 Supabase(PostgreSQL + 인증 + 실시간)를 백엔드로 사용합니다.

## 1. 프로젝트 생성
1. https://supabase.com 가입 후 **New project** 생성
2. 리전은 `Northeast Asia (Seoul)` 권장
3. 데이터베이스 비밀번호는 안전하게 보관

## 2. 환경변수 설정
1. **Project Settings → API** 이동
2. 프로젝트 루트의 `.env.example` 을 복사해 `.env.local` 로 저장
3. 값 입력:
   - `NEXT_PUBLIC_SUPABASE_URL` ← Project URL
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` ← anon public 키
   - `SUPABASE_SERVICE_ROLE_KEY` ← service_role 키 (비공개)

## 3. 스키마 적용
`supabase/migrations/` 의 SQL을 순서대로 적용합니다.

### 방법 A — 대시보드 (간단)
**SQL Editor** 에서 아래 파일 내용을 순서대로 붙여넣고 실행:
1. `0001_init.sql`  (테이블·권한·트리거)
2. `0002_seed.sql`  (기본 채널·게시판 카테고리)

### 방법 B — Supabase CLI
```bash
npm i -g supabase
supabase link --project-ref <프로젝트-ref>
supabase db push
```

## 4. 첫 관리자(나) 지정
가입 후에는 누구나 `student` / `pending` 상태입니다.
본인 계정을 관리자로 올리려면, 먼저 앱에서 회원가입한 뒤
**SQL Editor** 에서 실행하세요:

```sql
update public.profiles
set role = 'admin', status = 'approved'
where email = '본인이메일@example.com';
```

이후부터는 앱의 관리자 화면에서 다른 학생들을 승인하고 역할을 부여할 수 있습니다.

## 5. 인증 옵션 (선택)
- **Authentication → Providers → Email** 활성화 확인
- 가입 시 메일 인증을 끄려면 **Confirm email** 옵션을 꺼도 됩니다
  (어차피 관리자 승인 단계가 있으므로 무방).

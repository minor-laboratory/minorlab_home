# MinorLab 홈페이지 편집형 리디자인 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 승인된 `prototype-career-home.html`의 편집형 룩앤필과 라이트·다크 모드를 한국어·영어 Jekyll 홈페이지에 적용하면서 동적 앱 목록과 기존 정책·지원 페이지를 보존한다.

**Architecture:** 한국어와 영어 홈페이지가 공유하는 `_includes/home.html`을 만들고 문구는 `_data/translations.yml`에서 공급한다. 홈 전용 스타일과 동작은 `assets/css/home.css`, `assets/js/home.js`로 분리하며, 공용 레이아웃은 `body_class: homepage`일 때만 새 헤더·푸터와 홈 자산을 사용한다. `<head>`의 짧은 초기화 스크립트가 저장된 테마 또는 운영체제 설정을 먼저 적용하고, 헤더 토글 선택은 `localStorage`에 저장한다. 앱 목록은 기존 Supabase 공개 REST 데이터를 읽되 실패하면 홈 화면에 BookLab과 UpNow 기본 카드가 남는다.

**Tech Stack:** Jekyll, Liquid, HTML, CSS, Vanilla JavaScript, Ruby Minitest

**Spec:** `prototype-career-home.html`

## Global Constraints

- GitHub Pages에서 별도 프런트엔드 빌드 도구 없이 동작해야 한다.
- 한국어 `/`와 영어 `/en/`에 동일한 구조와 각 언어 문구를 제공한다.
- `prefers-reduced-motion`을 존중하고 키보드로 모든 링크에 접근할 수 있어야 한다.
- 첫 방문 테마는 `prefers-color-scheme`을 따르고 사용자가 선택한 `light` 또는 `dark` 값은 `localStorage`에 유지한다.
- 페이지 표시 후 테마가 바뀌는 플래시를 막기 위해 저장된 테마를 CSS 로드 전에 적용한다.
- 기존 개인정보처리방침·이용약관·지원 페이지의 기본 레이아웃은 유지한다.
- Supabase 앱 요청 실패 시에도 제품 섹션은 빈 화면이 되지 않아야 한다.

---

### Task 1: 홈 화면 렌더링 계약과 공유 마크업

**Files:**
- Create: `test/homepage_test.rb`
- Create: `_includes/home.html`
- Modify: `index.html`
- Modify: `en/index.html`
- Modify: `_data/translations.yml`
- Modify: `_layouts/default.html`
- Modify: `_includes/header.html`
- Modify: `_includes/footer.html`
- Modify: `_includes/head.html`

**Interfaces:**
- Consumes: `page.lang`, `page.body_class`, `site.data.translations`, `site.supabase`
- Produces: `.home-hero`, `#belief`, `#apps`, `#contact`, `#apps-content`, `#theme-toggle`, `data-apps-endpoint`, `data-apps-key`

- [ ] **Step 1: 실패하는 렌더링 계약 테스트 작성**

```ruby
require "minitest/autorun"

class HomepageTest < Minitest::Test
  def page(path)
    File.read(File.expand_path("../_site/#{path}", __dir__))
  end

  def test_korean_home_uses_editorial_homepage
    html = page("index.html")
    assert_includes html, 'class="homepage"'
    assert_includes html, 'Small habits.'
    assert_includes html, 'id="apps-content"'
    assert_includes html, '/assets/css/home.css'
    assert_includes html, '/assets/js/home.js'
    assert_includes html, 'id="theme-toggle"'
    assert_includes html, 'localStorage.getItem("theme")'
  end

  def test_english_home_is_localized
    html = page("en/index.html")
    assert_includes html, 'lang="en"'
    assert_includes html, 'We notice the small moments'
    assert_includes html, 'href="/"'
  end
end
```

- [ ] **Step 2: 현재 사이트를 빌드하고 테스트 실패 확인**

Run: `bundle exec jekyll build && ruby test/homepage_test.rb`
Expected: FAIL because the current homepage has no `homepage` body class or editorial assets.

- [ ] **Step 3: 공유 홈 마크업과 번역 키 구현**

`_includes/home.html`에 승인된 시안의 hero, marquee, belief, dynamic work, contact 섹션을 Liquid 문구로 구성한다. 두 index 파일에는 언어별 front matter와 `home.html` Liquid include만 남긴다. `default.html`, `header.html`, `footer.html`, `head.html`은 `page.body_class == 'homepage'`일 때만 홈 전용 구조와 자산을 출력한다.

- [ ] **Step 4: 빌드 후 렌더링 계약 테스트 통과 확인**

Run: `bundle exec jekyll build && ruby test/homepage_test.rb`
Expected: 2 tests, 0 failures.

### Task 2: 승인 시안 스타일과 동적 앱 동작

**Files:**
- Create: `assets/css/home.css`
- Create: `assets/js/home.js`
- Modify: `assets/js/main.js`
- Modify: `test/homepage_test.rb`

**Interfaces:**
- Consumes: `#apps[data-apps-endpoint][data-apps-key]`, `#apps-content`, `[data-reveal]`
- Produces: `.home-project`, `.home-project--book`, `.home-project--up`, `.is-visible`, `.is-scrolled`, `html[data-theme="dark"]`

- [ ] **Step 1: 홈 자산과 접근성 계약을 테스트에 추가**

```ruby
def test_homepage_has_progressive_enhancement_contract
  html = page("index.html")
  assert_includes html, "data-apps-endpoint="
  assert_includes html, "data-reveal"
  css = File.read(File.expand_path("../assets/css/home.css", __dir__))
  assert_includes css, "prefers-reduced-motion"
  assert_includes css, 'html[data-theme="dark"]'
  js = File.read(File.expand_path("../assets/js/home.js", __dir__))
  assert_includes js, "IntersectionObserver"
  assert_includes js, 'localStorage.setItem("theme"'
end
```

- [ ] **Step 2: 테스트 실패 확인**

Run: `ruby test/homepage_test.rb`
Expected: FAIL because `assets/css/home.css` and `assets/js/home.js` do not exist.

- [ ] **Step 3: 홈 전용 CSS와 JavaScript 구현**

시안의 색상, 대형 타이포그래피, 제품 그리드, 스크롤 리빌, sticky header를 운영 자산으로 옮긴다. CSS 변수에 라이트·다크 팔레트를 정의하고 `home.js`의 헤더 토글이 `data-theme`, 접근성 레이블, 저장 값을 함께 갱신한다. `home.js`는 DOM API로 앱 카드를 만들고, REST 요청 실패 시 BookLab과 UpNow 기본 데이터를 렌더링한다. `main.js`는 홈페이지에서 기존 앱 로더를 실행하지 않으며 기존 중복 `const formData` 구문 오류를 제거한다.

- [ ] **Step 4: 자산 계약과 JavaScript 구문 검사 통과 확인**

Run: `bundle exec jekyll build && ruby test/homepage_test.rb && node --check assets/js/home.js && node --check assets/js/main.js`
Expected: all commands exit 0 with no failures or syntax errors.

### Task 3: 실제 브라우저 검증과 전달

**Files:**
- Verify: `_site/index.html`
- Verify: `_site/en/index.html`

**Interfaces:**
- Consumes: built Jekyll site served from localhost
- Produces: verification evidence for desktop, mobile, localization, fallback/dynamic cards, and motion

- [ ] **Step 1: 전체 Jekyll 빌드 실행**

Run: `bundle exec jekyll build`
Expected: exit 0.

- [ ] **Step 2: 데스크톱 한국어 홈 검증**

1280×720에서 hero, 내비게이션, 제품 카드 두 개 이상, contact, horizontal overflow 없음, console error 없음, 테마 토글 후 `data-theme` 및 저장 값 변경을 확인한다.

- [ ] **Step 3: 모바일 한국어 홈 검증**

390×844에서 body width가 viewport와 같고, 데스크톱 내비게이션이 축약되며, 프로젝트 카드가 한 열이고, reveal 요소가 스크롤 후 노출되는지 확인한다. 라이트·다크 양쪽에서 텍스트와 컨트롤이 보이는지도 확인한다.

- [ ] **Step 4: 영어 홈 검증**

`/en/`에서 `lang=en`, 영어 belief/contact 문구, 한국어 전환 링크 `/`를 확인한다.

- [ ] **Step 5: 변경 파일만 커밋**

```bash
git add _includes/home.html _includes/head.html _includes/header.html _includes/footer.html _layouts/default.html _data/translations.yml index.html en/index.html assets/css/home.css assets/js/home.js assets/js/main.js test/homepage_test.rb docs/superpowers/plans/2026-08-19-homepage-editorial-redesign.md
git commit -m "feat: MinorLab 홈페이지를 편집형 디자인으로 개편"
```
